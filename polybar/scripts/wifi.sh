#!/bin/sh
# SSID colored by signal strength. Pure-shell parsing, one external call (iw).
#   >= -60 dBm green | >= -72 dBm yellow | below that red
# Requires: iw

GREEN="#7fbf7f"
YELLOW="#d9b84a"
RED="#d86a6a"
DIM="#666666"

# Find the wireless interface via sysfs (no fork)
iface=
for d in /sys/class/net/*/wireless; do
    [ -d "$d" ] || continue
    iface=${d#/sys/class/net/}; iface=${iface%%/*}
    break
done
[ -n "$iface" ] || { echo "%{F$DIM}no wifi%{F-}"; exit 0; }

# Link down? Skip calling iw entirely
read -r state < "/sys/class/net/$iface/operstate"
[ "$state" = "up" ] || { echo "%{F$RED}disconnected%{F-}"; exit 0; }

link=$(iw dev "$iface" link 2>/dev/null)
ssid=; sig=
while IFS= read -r line; do
    case $line in
        *SSID:*)   ssid=${line#*SSID: } ;;
        *signal:*) sig=${line#*signal: }; sig=${sig%% *}; sig=${sig%%.*} ;;
    esac
done <<EOT
$link
EOT

[ -n "$ssid" ] || { echo "%{F$RED}disconnected%{F-}"; exit 0; }

if   [ "${sig:--100}" -ge -60 ]; then c=$GREEN
elif [ "${sig:--100}" -ge -72 ]; then c=$YELLOW
else c=$RED
fi

echo "%{F$c}$ssid%{F-}"
