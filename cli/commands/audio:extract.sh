# usage: audio:extract <video> [output] [--force]
# summary: Extract a video's audio as a speech-optimized file for mobile podcast players.
# shellcheck shell=bash

cli_name=${cli_name:?}

usage() {
	cat <<EOF
Usage: $cli_name audio:extract <video> [output] [--force]

Extract the audio from a video into a small, speech-optimized file suited to
listen in a podcast player on a mobile phone.

The audio is downmixed to mono, filtered to remove rumble, and normalized to
-16 LUFS (the usual loudness target for podcasts), so it sounds consistent with
other episodes and is easy to hear in noisy places.

Arguments
  <video>   Input video file.
  [output]  Output file. Defaults to the input name with an .m4a extension.
            The format follows the extension:
              .m4a  AAC, 64 kbps mono (default; best quality for its size)
              .mp3  MP3, 64 kbps mono (for players without AAC support)

Options
  --force   Overwrite the output file if it already exists.
EOF
	exit "${1:-1}"
}

validate_flags --help --force -- "$@"
if has_flag --help "$@"; then
	usage 0
fi

mapfile -t args < <(strip_flags "$@")
if [[ "${#args[@]}" -lt 1 || "${#args[@]}" -gt 2 ]]; then
	usage 1
fi

command -v ffmpeg >/dev/null || die "ffmpeg is not installed."

input=${args[0]}
title=$(basename "$input")
title=${title%.*}
output=${args[1]:-$(dirname "$input")/${title}.m4a}

[[ -f "$input" ]] || die "File not found: ${input}"
[[ "$(readlink -f "$input")" != "$(readlink -f "$output")" ]] || die "Output file can't be the same as the input file."

case "${output,,}" in
*.m4a) codec_args=(-c:a aac -b:a 64k -movflags +faststart) ;;
*.mp3) codec_args=(-c:a libmp3lame -b:a 64k -id3v2_version 3) ;;
*) die 2 "Unsupported output format: ${output}"$'\n'"Use an .m4a or .mp3 extension." ;;
esac

if [[ -e "$output" ]] && ! has_flag --force "$@"; then
	die "${output} already exists. Use --force to overwrite it."
fi

filters='highpass=f=80,loudnorm=I=-16:TP=-1.5:LRA=11'

# Write to a temporary file first, so a failed conversion doesn't leave a
# truncated output behind (or destroy the existing one when using --force).
tmp_output="$(dirname "$output")/.$(basename "$output").partial.${output##*.}"
trap 'rm -f "$tmp_output"' EXIT

info "🎙️  Converting ${input} -> ${output}..."

ffmpeg -hide_banner -loglevel error -stats -y \
	-i "$input" \
	-map 0:a:0 -vn -sn -dn \
	-map_metadata -1 -metadata title="$title" \
	-af "$filters" -ac 1 -ar 44100 \
	"${codec_args[@]}" \
	"$tmp_output"

mv "$tmp_output" "$output"

info "🎉 Done! $(du -h "$output" | cut -f1) written to ${output}"
