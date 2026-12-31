# Toggle a panel and close the others, "none" closes them all
panels=(network info settings audio)
target=$1

# A click must not start a second daemon
eww ping >/dev/null 2>&1 || exit 0

# One click at a time, eww must not inherit the lock
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/eww-panel.lock"
flock -w 2 9 || exit 0
run() { timeout 2 eww "$@" 9>&-; }

# Right margin that centers the panel under its button
x() {
  local center width=320
  case $1 in
    network) center=366 ;;
    info) center=301 ;;
    settings) center=237 ;;
    audio) center=150 width=260 ;;
  esac
  run get battery | jq -e .present >/dev/null || center=$((center - 101))
  echo "$((center - width / 2 < 8 ? 8 : center - width / 2))px"
}

open=$(run active-windows)

for panel in "${panels[@]}"; do
  if grep -q ": $panel$" <<<"$open"; then
    run update "reveal_$panel=false"
    run close "$panel"
  fi
done

if [[ $target != none ]] && ! grep -q ": $target$" <<<"$open"; then
  run update "reveal_$target=true"
  run open "$target" --arg "x=$(x "$target")"
  case $target in
    network | settings) run update "$target=$("eww-$target")" ;;
    audio) run update "audio_devices=$(eww-audio-devices)" ;;
  esac
fi
