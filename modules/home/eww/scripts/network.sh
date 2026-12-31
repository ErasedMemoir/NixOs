# Name last, nmcli escapes the ":" in it
connection=$(nmcli -t -f TYPE,DEVICE,NAME connection show --active |
  grep -E '^(802-11-wireless|802-3-ethernet):' | head -n 1 || true)
IFS=: read -r type device name <<<"$connection"
name=${name//\\:/:}
signal=$(nmcli -t -f IN-USE,SIGNAL device wifi list --rescan no 2>/dev/null | awk -F: '$1 == "*" { print $2; exit }' || true)
local_ip=""
[[ -n ${device:-} ]] && local_ip=$(ip -4 -o addr show dev "$device" scope global | awk '{ split($4, a, "/"); print a[1]; exit }')

case $(warp-cli --accept-tos status 2>/dev/null || true) in
  *"Status update: Connected"*) warp="connected" ;;
  *"Status update: Connecting"*) warp="connecting" ;;
  *"Status update: Disconnected"*) warp="disconnected" ;;
  *"Registration Missing"*) warp="not registered" ;;
  *) warp="unavailable" ;;
esac

# "none" without a Bluetooth adapter
bluetooth=none bt_devices=""
case $(busctl --system get-property org.bluez /org/bluez/hci0 org.bluez.Adapter1 Powered 2>/dev/null) in
  "b true")
    bluetooth=on
    bt_devices=$(timeout 2 bluetoothctl devices Connected 2>/dev/null | cut -d ' ' -f 3- | paste -sd ',' || true)
    ;;
  "b false") bluetooth=off ;;
esac

# Airplane mode is every radio blocked
airplane=false
soft=$(rfkill -n -o SOFT 2>/dev/null || true)
[[ -n $soft ]] && ! grep -qw unblocked <<<"$soft" && airplane=true

jq -n -c \
  --arg name "${name:-}" --arg type "${type:-}" --arg signal "$signal" --arg local_ip "$local_ip" \
  --arg warp "$warp" --arg bluetooth "$bluetooth" --arg bt_devices "$bt_devices" --argjson airplane "$airplane" \
  '{
    name: $name,
    kind: (if $type == "802-11-wireless" then "wifi" elif $type == "802-3-ethernet" then "ethernet" else "" end),
    signal: $signal,
    local_ip: $local_ip,
    warp: $warp,
    bluetooth: $bluetooth,
    bt_devices: ($bt_devices | gsub(","; ", ")),
    airplane: $airplane
  }'
