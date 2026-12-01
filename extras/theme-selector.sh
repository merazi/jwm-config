#!/usr/bin/env bash
# Pick a JWM theme with rofi. The choice is saved in ~/.config/jwm/theme.xml,
# which jwmrc includes; install.sh leaves that file alone on updates.
set -euo pipefail

themes_dir="$HOME/.config/jwm/themes"
theme_file="$HOME/.config/jwm/theme.xml"

# Most themes use the matching icon folder; neutral-dark reuses the xp icons.
icon_folder() {
	case "$1" in
		neutral-dark) printf 'xp\n' ;;
		*) printf '%s\n' "$1" ;;
	esac
}

[[ -d "$themes_dir" ]] || {
	echo "Theme directory not found: $themes_dir (run install.sh first)" >&2
	exit 1
}

mapfile -t themes < <(
	find "$themes_dir" -maxdepth 1 -type f -name '*.xml' -printf '%f\n' |
		sed 's/\.xml$//' |
		sort
)
((${#themes[@]})) || {
	echo "No themes found in $themes_dir" >&2
	exit 1
}

current=""
if [[ -f "$theme_file" ]]; then
	current="$(sed -n 's|.*/themes/\([^/<]*\)\.xml.*|\1|p' "$theme_file" | head -n1)"
fi

selected_row=0
for i in "${!themes[@]}"; do
	if [[ "${themes[$i]}" == "$current" ]]; then
		selected_row=$i
		break
	fi
done

choice="$(printf '%s\n' "${themes[@]}" | rofi -dmenu -p Theme -selected-row "$selected_row")" || exit 0
[[ -n "$choice" ]] || exit 0

# rofi can return typed text that isn't in the list; never write arbitrary paths.
valid=false
for theme in "${themes[@]}"; do
	if [[ "$theme" == "$choice" ]]; then
		valid=true
		break
	fi
done
if [[ "$valid" != true ]]; then
	echo "Unknown theme: $choice" >&2
	exit 1
fi

icons="$(icon_folder "$choice")"
tmp="$(mktemp "${theme_file}.XXXXXX")"
backup=""
if [[ -f "$theme_file" ]]; then
	backup="$(mktemp "${theme_file}.bak.XXXXXX")"
	cp -f -- "$theme_file" "$backup"
fi
cleanup() {
	[[ -n "$tmp" ]] && rm -f -- "$tmp"
	[[ -n "$backup" ]] && rm -f -- "$backup"
	return 0
}
trap cleanup EXIT

cat >"$tmp" <<EOF
<?xml version="1.0"?>
<JWM>
	<Include>\$HOME/.config/jwm/themes/${choice}.xml</Include>
	<IconPath>
		\$HOME/.config/jwm/icons/${icons}
	</IconPath>
</JWM>
EOF

mv -f -- "$tmp" "$theme_file"
tmp=""
if ! jwm -p >/dev/null 2>&1; then
	if [[ -n "$backup" ]]; then
		mv -f -- "$backup" "$theme_file"
	else
		rm -f -- "$theme_file"
	fi
	echo "Theme '$choice' failed validation; previous theme restored." >&2
	exit 1
fi
rm -f -- "$backup"
backup=""
jwm -restart
