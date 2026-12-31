# Focus and title events carry the title, the others need the whole tree
tree() {
  swaymsg -t get_tree | jq -r '
    [.. | objects | select(.focused? == true and (.type == "con" or .type == "floating_con"))]
    | first | .name // ""'
}

tree
swaymsg -t subscribe -m '["window", "workspace"]' |
  jq --unbuffered -r '
    if .container and (.change == "focus" or .change == "title") then
      if .container.focused then .container.name // "" | gsub("\n"; " ") else empty end
    else "\u001f" end' |
  while IFS= read -r title; do
    if [[ $title == $'\x1f' ]]; then tree; else printf '%s\n' "$title"; fi
  done
