def convert-event [
	event: record<type: string, key_type: string, code: string, modifiers: list<string>>
]: nothing -> oneof<string, list<string>> {
	let code = match $event.key_type {
		'f' => { 'f' + $event.code | str lowercase }
		_ => { $event.code | str lowercase }
	}
	match $event.modifiers {
		[] => { $code }
		$m => { ($m | str substring 13..<(-1) | sort) ++ [$code] }
	}
}

def any-starts-with [prefix: list]: list -> bool {
	any {|elements| ($elements | first ($prefix | length)) == $prefix }
}

export def listen [--timeout(-t): duration = 2sec ...expected: list]: nothing -> list {
	let has_expected = ($expected | length) > 0
	generate {|recorded = []|
		let event = try { input listen --timeout $timeout --types [key] }
		if $event == null {
			return {}
		}
		let key = convert-event $event
		let recorded = $recorded ++ [$key]
		if $recorded in $expected {
			return {out: $key}
		}
		if $has_expected and not ($expected | any-starts-with $recorded) {
			return {out: $key}
		}
		{out: $key, next: $recorded}
	}
}
