const CP_PRESERVE = if $nu.os-info.name == 'windows' {
	[mode timestamps context link links xattr]
} else {
	[mode timestamps context link links xattr ownership]
}

# Wrapper around `cp` using most flags and all `--preserve` attributes.
export def --wrapped acp [--help(-h), ...args]: nothing -> nothing {
	cp --all --interactive --preserve $CP_PRESERVE --progress --recursive --verbose ...$args
}

# Wrapper around `mv` using `--all --progress --verbose`.
# Returned `message` is shortened to `'moved'` when possible.
export def --wrapped amv [--help(-h), ...args]: nothing -> table {
	mv --all --progress --verbose ...$args
	| str replace --regex '^(mv-verbose-)?renamed.*' 'moved' message
}

# Wrapper around `rm` using most flags and shows what will be removed first.
export def --wrapped arm [--help(-h), --yes(-y), ...args]: nothing -> table {
	let args = (
		$args
		| each --flatten {|a| try { ls --all --directory $a } }
		| sort-by name
		| tee { print }
		| get name
	)
	if $args == [] { return 'Nothing to remove.' }
	rm --all --force --interactive-once=(not $yes) --permanent --recursive --verbose ...$args
}

# Wrapper around `ls` using `--all` then sort by type and name.
export def --wrapped l [--help(-h), ...args]: nothing -> table {
	ls --all ...($args | default --empty [.])
	| sort-by --ignore-case --natural type name
}

# Make a directory and cd to it.
export def --env mkcd [dir: oneof<glob, directory>]: nothing -> nothing {
	cd (mkdir --verbose $dir | get 0.path)
}

# Create a directory with a `'%Y%m%d'` date formatted name and an optional suffix.
export def mkday [root?: directory, --suffix(-s): string = '']: nothing -> string {
	let date = date now | format date '%Y%m%d'
	let name = $date + '-' + $suffix | str trim --char '-'
	let path = $root | default $env.PWD | path join $name | path expand
	mkdir --verbose $path | get 0.path
}
