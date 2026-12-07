#!/bin/sh
# Lock with hyprlock, using each monitor's current hyprpaper wallpaper as the
# blurred background. Arguments are passed to hyprlock (e.g. --grace 5).
links="$HOME/.cache/hyprlock"
mkdir -p "$links"
hyprctl hyprpaper listactive | while IFS= read -r line; do
    mon=${line%%: *}
    img=${line#*: }
    [ -f "$img" ] && ln -sfn "$img" "$links/$mon"
done
pidof hyprlock >/dev/null || exec hyprlock "$@"
