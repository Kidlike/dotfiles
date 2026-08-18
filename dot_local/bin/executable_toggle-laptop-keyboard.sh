#!/usr/bin/env bash

SYSFS_PATH=/devices/platform/i8042/serio0/input/input3
DEV_PATH="/sys/${SYSFS_PATH}/inhibited"
case "$1" in
    disable)
        echo 1 | sudo tee "$DEV_PATH"
        ;;
    enable)
        echo 0 | sudo tee "$DEV_PATH"
        ;;
    toggle)
        cur=$(cat "$DEV_PATH")
        new="1"
        if [ "$cur" = "1" ]; then $new="0"; fi
        echo $new | sudo tee "$DEV_PATH"
        ;;
    *)
        echo "Usage: $0 {enable|disable|toggle}" >&2
        exit 1
        ;;
esac
