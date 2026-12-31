# Many monitors report 60 Hz as preferred, use the highest rate they have at
# the same resolution
{ pkgs, ... }:
let
  bestMode = pkgs.writeShellApplication {
    name = "sway-best-mode";
    runtimeInputs = with pkgs; [
      sway
      jq
    ];
    text = ''
      apply() {
        swaymsg -t get_outputs -r | jq -r '
          .[] | select(.active) | .current_mode as $now
          | (.modes | map(select(.width == $now.width and .height == $now.height) | .refresh) | max) as $best
          | select($best > $now.refresh)
          | "output \(.name | @json) mode \($now.width)x\($now.height)@\($best / 1000)Hz"
        ' | while read -r command; do swaymsg "$command" >/dev/null; done
      }

      # Again when a monitor is connected
      apply
      swaymsg -t subscribe -m '["output"]' | while read -r _; do apply; done
    '';
  };
in
{
  wayland.windowManager.sway.config.startup = [ { command = "${bestMode}/bin/sway-best-mode"; } ];
}
