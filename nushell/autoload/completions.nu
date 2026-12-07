use cmdline.nu
use hotkeys.nu

# Trigger completions using hotkeys (e.g. `<Alt-z> u f`).
def complete-from-hotkeys []: nothing -> nothing {
	let select = {||
		fzf --border horizontal --height 33% --preview 'preview {}'
		| lines
		| each {|p| '`' + $p + '`' }
		| str join ' '
	}
	let generators = [
		[combo block];
		[[c]   {|ctx| fd --max-depth=1 $ctx.last_token | do $select }]
		[[d]   {|ctx| fd --type=dir $ctx.last_token | do $select }]
		[[f]   {|ctx| fd --type=file $ctx.last_token | do $select }]
		[[p]   {|ctx| fd $ctx.last_token | do $select }]
		[[u c] {|ctx| fd --unrestricted --max-depth=1 $ctx.last_token | do $select }]
		[[u d] {|ctx| fd --unrestricted --type=dir $ctx.last_token | do $select }]
		[[u f] {|ctx| fd --unrestricted --type=file $ctx.last_token | do $select }]
		[[u p] {|ctx| fd --unrestricted $ctx.last_token | do $select }]
	]
	let combo = hotkeys listen ...$generators.combo
	let compgen = $generators | where combo == $combo | get 0?.block
	if $compgen != null { cmdline complete --last-cmd $compgen }
}
