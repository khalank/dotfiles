$env.config.abbreviations = $env.config.abbreviations | merge {

	# Go to the last directory with a numeric prefix (e.g. YYYYMMDD-abcde)
	cdn: 'cd (glob [0-9]*/ | sort --natural | last | default .)'

	# Create a temporary directory and cd into it
	gt: 'cd (mktemp --directory)'

	# Use nvim for diffs between two directories
	nvimdiff: 'nvim -c "packadd nvim.difftool" -d'

	# Wrappers around `hash sha256` to support multiple files
	sc: 'sha256 check-file --verbose'
	sh: 'sha256 hash-files --force --sorted --output'
	ss: 'sha256 scan-dir --force --sorted --output checksums.sha256'

	# 'toolkit.nu' files are used as .env and tasks runner
	tka: 'overlay use --prefix toolkit.nu as tk'
	tkd: 'overlay hide --keep-env [PWD] tk'

	# Explore code/files using bat, fd, fzf, and rg
	zf: 'fz edit-files'
	zg: 'fz grep-files'

}
