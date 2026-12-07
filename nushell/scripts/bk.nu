const CONFIG_FILE = if $nu.os-info.name == 'windows' {
	$'($nu.cache-dir)/bookmarks.tsv'  # on Windows $nu.data-dir == $nu.config-dir
} else {
	$'($nu.data-dir)/bookmarks.tsv'
}

export def file []: nothing -> string {
	$CONFIG_FILE
}

export def pick [pattern?: string = '']: nothing -> string {
	let dirs = open $CONFIG_FILE | where tag == $pattern or name =~ ('(?i)' + $pattern)
	match ($dirs | length) {
		0 => { '.' }
		1 => { $dirs.0.name }
		_ => {
			$dirs
			| tui search --focus
			| tui select --display name
			| tui run
			| get selected.name?
			| default '.'
		}
	}
}

export def --env from-cmdline []: nothing -> nothing {
	let buffer = commandline
	let cursor = commandline get-cursor
	let pattern = $buffer | str substring ..<$cursor | split row ' ' | last

	cd (pick $pattern)

	let prefix = $buffer | str substring ..<($cursor - ($pattern | str length))
	let suffix = $buffer | str substring $cursor..
	commandline edit --replace $prefix
	commandline edit --append $suffix
}

export def --env main [pattern?: string = '']: nothing -> nothing {
	cd (pick $pattern)
}
