# usage: podcast:audio <input> [output]
# summary: Extract an audio file from a media file for podcast playback.
# shellcheck shell=bash

cli_name=${cli_name:?}

usage() {
	cat <<EOF
Usage: $cli_name podcast:audio [--force] <input> [output]

Extract an MP3 audio file from an input media file using ffmpeg, suitable for
podcast players.

If [output] is omitted, writes <input_stem>.mp3 next to the input file.

Options:
  --force  Overwrite the output file if it already exists
  --help   Show this help message
EOF
	exit "${1:-1}"
}

validate_flags --help --force -- "$@"
if has_flag --help "$@"; then
	usage 0
fi

force=false
if has_flag --force "$@"; then
	force=true
fi

mapfile -t args < <(strip_flags "$@")
if [[ "${#args[@]}" -lt 1 || "${#args[@]}" -gt 2 ]]; then
	usage 1
fi

input=${args[0]}
output=${args[1]:-}

if ! command -v ffmpeg >/dev/null 2>&1; then
	die "ffmpeg is not installed or not in PATH."
fi

if [[ ! -f "$input" ]]; then
	die "Input file not found: $input"
fi

if [[ -z "$output" ]]; then
	dir=$(dirname -- "$input")
	base=$(basename -- "$input")
	if [[ "$base" == *.* && "$base" != .* ]]; then
		stem=${base%.*}
	else
		stem=$base
	fi

	if [[ "$dir" == "." && "$input" != ./* ]]; then
		output="${stem}.mp3"
	else
		output="${dir}/${stem}.mp3"
	fi
fi

if [[ -e "$output" ]]; then
	if [[ "$input" -ef "$output" ]]; then
		die "Output path cannot be the same as input file: $output"
	fi
	if [[ "$force" != true ]]; then
		die "Output file already exists: $output (use --force to overwrite)"
	fi
fi

overwrite_flag=-n
if [[ "$force" == true ]]; then
	overwrite_flag=-y
fi

info "🎧 Extracting podcast audio..."
info "   Input:  $input"
info "   Output: $output"

ffmpeg "$overwrite_flag" -hide_banner -loglevel error -stats \
	-i "$input" \
	-vn \
	-c:a libmp3lame \
	-b:a 128k \
	"$output" || die "ffmpeg failed to extract audio from: $input"

info "✅ Created $output"
