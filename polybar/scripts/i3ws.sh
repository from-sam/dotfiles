#!/bin/sh

ACTIVE="#ffffff"
OCC="#9a9a9a"
EMPTY="#4d4d4d"

render() {
    # One jq call: first word = focused workspace, rest = existing ones
    set -- $(i3-msg -t get_workspaces | jq -r \
        '([.[] | select(.focused) | .num][0] | tostring) + " " + (map(.num | tostring) | join(" "))')
    [ $# -gt 0 ] || return
    focused=$1; shift
    existing=" $* "

    out=""
    for n in 1 2 3 4 5; do
        if [ "$n" = "$focused" ]; then
            seg="%{F$ACTIVE} $n %{F-}"
        else
            case "$existing" in
                *" $n "*) seg="%{F$OCC} $n %{F-}" ;;
                *)        seg="%{F$EMPTY} $n %{F-}" ;;
            esac
        fi
        out="$out%{A1:i3-msg workspace number $n:}$seg%{A}"
    done
    printf '%s\n' "$out"
}

# Clean up the i3-msg subscriber when Polybar stops/restarts this script
trap 'exit' TERM INT HUP
trap 'pkill -P $$ 2>/dev/null' EXIT

render
i3-msg -t subscribe -m '["workspace"]' | while read -r _; do render; done &
wait
