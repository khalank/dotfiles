const CURRENT_SCRIPT = path self

export-env {
	load-env {
		ESCDELAY: 0  # delay to wait after fzf is closed via the Esc key
		FZF_DEFAULT_COMMAND: (
			$env.FZF_DEFAULT_COMMAND?
			| default 'fd --hidden --no-require-git --path-separator=/'
		)
	}
	if not $nu.is-interactive {
		# Useful when --preview run nushell commands (ls)
		$env.config.color_config.separator = '#808080'
		$env.config.table.header_on_separator = true
		$env.config.use_ansi_coloring = true
	}
}

export alias bat = ^bat --color=always --sanitize=always
export alias fd = ^fd --hidden --no-require-git --path-separator=/
export alias fzf = ^fzf --with-shell $'nu --config ($CURRENT_SCRIPT) --commands'

# ----------------------------------------------------------------------------------------

def preview-archive [p: path] {
	let p = $p | str replace --regex '^~' $nu.home-dir
	^tar -tf $p
}

def preview-dir [p: directory] {
	let p = $p | str replace --regex '^~' $nu.home-dir
	ls --all --short-names $p | sort-by --ignore-case type name
}

def preview-file [p: path] {
	let p = $p | str replace --regex '^~' $nu.home-dir
	match ($p | path parse | rename d s e) {
		{e: 'gz', s: $s} if $s ends-with '.tar' => { preview-archive $p }
		{e: 'tar'} => { preview-archive $p }
		{e: 'zip'} => { preview-archive $p }
		$_ => { bat --number -- $p }
	}
}

# ----------------------------------------------------------------------------------------

export def preview [p: path] {
	match ($p | path type) {
		'dir' => { preview-dir $p}
		'file' => { preview-file $p }
		$t => { $'ERROR: `($t)` path type is not supported' }
	}
}

export def --wrapped select-paths [...args] {
	fd ...$args | fzf --preview 'preview {}' | lines
}

export def --wrapped edit-files [...args] {
	let selection = select-paths --type=f ...$args
	if $selection != [] { nvim ...$selection }
}

export def --wrapped grep-files [...args] {
	let args = $args | compact --empty
	if $args == [] {
		return 'At least one argument must be provided.'
	}
	let fzf_opts = r#'
		--bind='alt-p:change-preview-window(25%|75%|)'
		--delimiter=:
		--preview-window='50%,bottom,border-top,+{2}/2'
		--preview='bat --number --highlight-line={2} -- {1}'
	'#
	let selection = with-env {FZF_DEFAULT_OPTS: $fzf_opts} {
		rg --color=always --column --no-heading --with-filename ...$args
		| fzf
	}
	if $selection != '' { $selection | nvim -q - }
}
