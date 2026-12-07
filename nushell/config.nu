$env.PROMPT_COMMAND = {||
	const sep = char path_sep | str escape-regex
	const rgx = '([^s]{0,3})[^s]*s' | str replace --all s $sep
	const rpl = "\e[34m$1/\e[94m"
	$env.PWD | str replace $nu.home-dir ~ | str replace -ar $rgx $rpl | $in + "\e[m"
}
$env.PROMPT_COMMAND_RIGHT = ''

$env.config = {
	color_config: {separator: '#808080'}
	completions: {use_ls_colors: false}
	history: {
		file_format: 'sqlite'
		isolation: true
		path: $'($nu.cache-dir)/history.sqlite3'
	}
	keybindings: ($env.config.keybindings ++ [
		{
			name: 'clear_scrollback'
			modifier: 'control'
			keycode: 'char_l'
			mode: [emacs]
			event: {send: 'ClearScrollback'}  # more effective than ClearScreen
		}
		{
			name: 'insert_last_token'
			modifier: 'alt'
			keycode: 'char__'
			mode: [emacs]
			event: [{edit: 'InsertString', value: '!$'}, {send: 'Enter'}]
		}
	])
	max_last_result_size: 10MB
	menus: ($env.config.menus ++ [
		{  # Override the default completion menu
			name: 'completion_menu'
			marker: '| '
			input_mode: 'cursor_prefix'
			type: {
				layout: 'ide'
				border: false
				correct_cursor_pos: true
				max_completion_width: (term size).columns  # less truncation cases
			}
			style: {}
		}
	])
	show_banner: false
	table: {
		header_on_separator: true
		trim: {methodology: 'truncating', truncating_suffix: '>'}
	}
}

source (if ($nu.loginshell-path | path exists) { $nu.loginshell-path })
