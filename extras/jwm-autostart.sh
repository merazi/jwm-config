#!/usr/bin/env bash
# Autostart tray applets for JWM. Guarded to avoid duplicates on restart.
set -euo pipefail

start_once() {
	# Accept separate arguments ("start_once pasystray --volume-max=100") as
	# well as a single command string ("start_once 'pasystray --volume-max=100'").
	local -a argv
	if (($# == 1)); then
		read -r -a argv <<<"$1"
	else
		argv=("$@")
	fi
	((${#argv[@]})) || return 0

	local cmd="${argv[0]}"
	# Match on the executable name even when an absolute path is given.
	cmd="${cmd##*/}"
	pgrep -x "$cmd" >/dev/null 2>&1 || "${argv[@]}" &
}

start_once nm-applet
start_once cbatticon
start_once pasystray --volume-max=80
