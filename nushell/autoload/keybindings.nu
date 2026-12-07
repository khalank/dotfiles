$env.config.keybindings = $env.config.keybindings ++ [
	{
		name: 'cd_dir'
		modifier: 'alt'
		keycode: 'char_c'
		mode: [emacs]
		event: {send: 'ExecuteHostCommand', cmd: 'bk from-cmdline'}
	}
	{
		name: 'hotkeys_complete'
		modifier: 'alt'
		keycode: 'char_z'
		mode: [emacs]
		event: {send: 'ExecuteHostCommand', cmd: 'complete-from-hotkeys'}
	}
]
