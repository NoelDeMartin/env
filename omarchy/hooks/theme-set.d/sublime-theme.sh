#!/bin/bash

set -e

SETTINGS="$HOME/.config/sublime-text/Packages/User/Preferences.sublime-settings"
COLORS_FILE="$HOME/.local/state/omarchy/current/theme/colors.toml"

if [ ! -f "$SETTINGS" ] || [ ! -f "$COLORS_FILE" ]; then
	exit 0
fi

MODE="$(omarchy-theme-color --file "$COLORS_FILE" mode)"

if [ "$MODE" = "light" ]; then
	THEME="Default.sublime-theme"
	SCHEME="Celeste.sublime-color-scheme"
else
	THEME="Default Dark.sublime-theme"
	SCHEME="Mariana.sublime-color-scheme"
fi

sed -i -E \
	-e "s/(\"theme\"[[:space:]]*:[[:space:]]*)\"[^\"]*\"/\1\"$THEME\"/" \
	-e "s/(\"color_scheme\"[[:space:]]*:[[:space:]]*)\"[^\"]*\"/\1\"$SCHEME\"/" \
	"$SETTINGS"
