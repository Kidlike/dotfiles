#!/usr/bin/env bash

[ -e "$1" ] || exit 0
dir="$1"
[ -d "$dir" ] || dir="$(dirname -- "$1")"
xdg-open "$dir" >/dev/null 2>&1
