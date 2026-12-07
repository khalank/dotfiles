export def index-of-last-cmd [buffer: string]: nothing -> number {
	ast --flatten $buffer
	| reverse
	| where shape in [shape_external shape_internalcall]
	| first
	| get span?.start
}

export def get-context [
	--last-cmd(-l), --tokenizer(-t): closure, buffer?: string, cursor?: int
]: nothing -> record {
	let buffer = $buffer | default {|| commandline }
	let cursor = $cursor | default {|| commandline get-cursor }
	let prefix = $buffer | str substring ..<$cursor

	let command_start = if $last_cmd {
		index-of-last-cmd $prefix | default 0
	} else {
		0
	}
	let command = $prefix | str substring $command_start..

	let all_tokens = if $tokenizer == null {
		$command | str trim --left | split row --regex '\s+'
	} else {
		do $tokenizer $command
	}
	let last_token = $all_tokens | last

	{
		buffer: $buffer
		cursor: $cursor
		prefix: ($buffer | str substring ..<($cursor - ($last_token | str length)))
		suffix: ($buffer | str substring $cursor..)
		all_tokens: $all_tokens
		last_token: $last_token
	}
}

export def complete [
	--last-cmd(-l), --tokenizer(-t): closure, compgen: closure
]: nothing -> nothing {
	let ctx = get-context --last-cmd=$last_cmd --tokenizer $tokenizer
	let result = do $compgen $ctx
	if ($result | is-not-empty) {
		commandline edit ($ctx.prefix + $result)
		commandline edit --append $ctx.suffix
	}
}
