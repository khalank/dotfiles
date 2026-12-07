# Scan a directory recursively and generate the checksum of all regular files.
export def scan-dir [
	--exclude(-e): list<string>  # Patterns to exclude from the scan
	--force(-f)  # Force writing to the file
	--output(-o): path  # Save the result to a file
	--sorted(-s)  # Sort the result by paths
	dir: directory = '.'  # Directory to scan
]: nothing -> list<record<checksum: string, path: string>> {
	let dir = $dir | path expand
	cd $dir
	glob --no-dir --no-symlink --exclude=$exclude **/*
	| path relative-to $dir
	| hash-files --force=$force --sorted=$sorted --output=$output
}

# Generate the checksum of all regular files.
export def hash-files [
	--force(-f)  # Force writing to the file
	--output(-o): path  # Save the result to a file
	--sorted(-s)  # Sort the result by paths
	...files: path  # additional paths to hash
]: [
	nothing -> list<record<checksum: string, path: string>>
	list<string> -> list<record<checksum: string, path: string>>
] {
	append $files
	| where {|p| (($p | path type) == 'file') and ($p != $output) }
	| each {|p| {
		checksum: (open --raw $p | hash sha256)
		path: (
			if ($p | str starts-with $env.PWD) {
				$p | path relative-to $env.PWD
			} else {
				$p
			}
			| str replace --all '\' '/'  # better compatibility
		)
	}}
	| if $sorted { sort-by --ignore-case --natural path } else { $in }
	| if ($output | is-not-empty) {
		each {|r| $r.checksum + ' *' + $r.path }
		| save --progress --force=$force $output
	} else {
		$in
	}
}

def complete-sha256-file [token, place, buffer] {
	{
		options: {completion_algorithm: 'substring'},
		completions: (ls *.sha256{,sum} | where name has $token.text | get name)
	}
}

# Check all checksums listed in a file.
export def check-file [
	file: path@complete-sha256-file  # File containing the checksums
	--sorted(-s)  # Sort the result by paths
	--verbose(-v)  # List all checksums, even the valid ones
]: nothing -> list<record<path: string, valid: bool>> {
	cd ($file | path dirname)  # paths are often relative to the checksum file
	open --raw $file
	| lines
	| parse --regex '(?i)^(?P<checksum>[0-9a-f]{64}) [* ](?P<path>.+)$'
	| each {|r| {
		path: $r.path
		valid: (try { (open --raw $r.path | hash sha256) == $r.checksum })
	}}
	| if $sorted { sort-by --ignore-case --natural path } else { $in }
	| if $verbose {
		$in
	} else {
		where valid != true  # 'where not value' would exclude 'null' values
	}
}
