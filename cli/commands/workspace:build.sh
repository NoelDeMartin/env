# usage: workspace:build
# summary: Build all projects in the workspace.
# shellcheck shell=bash

cli_name=${cli_name:?}
workspace_file=""
workspace_paths=()

usage() {
	cat <<EOF
Usage: $cli_name workspace:build

Run "vpr --cache build" in every project listed in the workspace file in the current
directory.
EOF
	exit "${1:-1}"
}

validate_flags --help -- "$@"
if has_flag --help "$@"; then
	usage 0
fi

mapfile -t args < <(strip_flags "$@")
if [[ "${#args[@]}" -gt 0 ]]; then
	die 2 "Unexpected argument(s): ${args[*]}"
fi

if ! command -v vpr >/dev/null 2>&1; then
	die "vpr is not installed or not in PATH."
fi

if ! resolve_workspace_file; then
	die "No .code-workspace file found in the current directory."
fi

read_workspace_paths

info "🔨 Building workspace (${workspace_file})..."

for path in "${workspace_paths[@]}"; do
	[[ "$path" == "./" || "$path" == "." ]] && continue

	if [[ ! -d "$path" ]]; then
		warn "⚠️  ${path} does not exist, skipping."
		continue
	fi

	info "📦 Building ${path}..."
	(
		cd -- "$path" || exit
		vpr --cache build || die "Failed to build ${path}."
	)
done

info "🎉 All done!"
