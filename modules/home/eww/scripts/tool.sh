# Run a terminal program in a floating window
eww-panel none
setsid -f foot --app-id=panel-tool "$@"
