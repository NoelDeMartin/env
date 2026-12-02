#!/bin/bash

set -e
echo "Authenticating GitHub CLI..."

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOCAL_ENV_FILE="$SCRIPT_DIR/../local/.env"

if ! command -v gh >/dev/null 2>&1; then
	echo "GitHub CLI (gh) is not installed, skipping."
	exit 0
fi

if gh auth status >/dev/null 2>&1; then
	echo "GitHub CLI is already authenticated."
	exit 0
fi

if [ -f "$LOCAL_ENV_FILE" ]; then
	set -a
	# shellcheck disable=SC1090
	. "$LOCAL_ENV_FILE"
	set +a
fi

if [ "${GH_AUTH_SKIPPED:-}" = "1" ] || [ "${GH_AUTH_SKIPPED:-}" = "true" ]; then
	echo "GitHub CLI authentication was previously skipped."
	exit 0
fi

read -rsp "GitHub read-only token (leave empty to skip): " gh_token
echo ""

if [ -n "$gh_token" ]; then
	printf '%s\n' "$gh_token" | gh auth login --hostname github.com --git-protocol ssh --skip-ssh-key --with-token
	unset gh_token
	echo "GitHub CLI authenticated!"
else
	mkdir -p "$(dirname "$LOCAL_ENV_FILE")"
	if [ -f "$LOCAL_ENV_FILE" ] && [ -s "$LOCAL_ENV_FILE" ] && [ -n "$(tail -c1 "$LOCAL_ENV_FILE")" ]; then
		echo "" >>"$LOCAL_ENV_FILE"
	fi
	echo "GH_AUTH_SKIPPED=1" >>"$LOCAL_ENV_FILE"
	echo "Skipping GitHub CLI authentication (saved to $LOCAL_ENV_FILE)."
fi
