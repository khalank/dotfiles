$env.config.hooks.env_change.PATH = [
	{|_, new|
		load-env {
			PATH: (
				$new
				| split row (char env_sep)
				| compact --empty
				| path expand
				| uniq
			)
		}
	}
]
$env.config.hooks.env_change.Path = [
	{|_, new|
		load-env {
			Path: (
				$new
				| split row (char env_sep)
				| compact --empty
				| path expand
				| uniq
			)
		}
	}
]
