{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  powerEntries = [
    "Lock"
    "Suspend"
  ]
  ++ lib.optional (osConfig.boot.resumeDevice != "") "Hibernate"
  ++ [
    "Logout"
    "Reboot"
    "Shutdown"
  ];
in
{
  home.packages = [ pkgs.brightnessctl ];

  wayland.windowManager.sway = {
    enable = true;

    wrapperFeatures.gtk = true;

    # greetd starts sway without a login shell
    extraSessionCommands = ''
      vars="${config.home.profileDirectory}/etc/profile.d/hm-session-vars.sh"
      if [ -f "$vars" ]; then . "$vars"; fi
    '';

    config = {
      modifier = "Mod4"; # Super
      terminal = "foot";
      menu = "rofi -show drun";
      defaultWorkspace = "workspace number 1";

      input = {
        "type:keyboard" = {
          xkb_layout = osConfig.services.xserver.xkb.layout;
          xkb_variant = ''"${osConfig.services.xserver.xkb.variant}"'';
        };
        "type:touchpad" = {
          tap = "enabled";
          natural_scroll = "enabled";
        };
      };

      output."*".bg = "${./wallpaper.png} fill";

      # eww draws the bar
      bars = [ ];

      gaps.inner = 6;

      window = {
        border = 2;
        titlebar = false;

        # nmtui and bluetui, opened from the bar
        commands = [
          {
            criteria.app_id = "panel-tool";
            command = "floating enable, resize set 900 600";
          }
        ];
      };

      colors = {
        focused = {
          border = "#888888";
          background = "#888888";
          text = "#ffffff";
          indicator = "#888888";
          childBorder = "#888888";
        };
        focusedInactive = {
          border = "#333333";
          background = "#333333";
          text = "#888888";
          indicator = "#333333";
          childBorder = "#333333";
        };
        unfocused = {
          border = "#000000";
          background = "#000000";
          text = "#888888";
          indicator = "#000000";
          childBorder = "#000000";
        };
        urgent = {
          border = "#ffffff";
          background = "#ffffff";
          text = "#000000";
          indicator = "#ffffff";
          childBorder = "#ffffff";
        };
      };

      keybindings =
        let
          mod = config.wayland.windowManager.sway.config.modifier;
        in
        lib.mkOptionDefault {
          "${mod}+Shift+r" = "reload";
          "${mod}+Escape" = "exec loginctl lock-session";

          "${mod}+Shift+e" = "exec ${pkgs.writeShellScript "powermenu" ''
            chosen=$(printf '%s\n' ${lib.escapeShellArgs powerEntries} | rofi -dmenu -i -theme-str 'listview {lines: ${toString (lib.length powerEntries)}; require-input: false;} inputbar { enabled: false; }')
            # Stop the session services before sway
            leave() { systemctl --user stop graphical-session.target; }
            case "$chosen" in
              "Lock") loginctl lock-session ;;
              "Suspend") systemctl suspend ;;
              "Hibernate") systemctl hibernate ;;
              "Logout") leave; swaymsg exit ;;
              "Reboot") leave; systemctl reboot ;;
              "Shutdown") leave; systemctl poweroff ;;
            esac
          ''}";

          # Mod+f, b and v are taken below
          "${mod}+Shift+f" = "fullscreen toggle";
          "${mod}+Shift+b" = "splith";
          "${mod}+Shift+v" = "splitv";
          "${mod}+b" = "exec firefox";
          "${mod}+c" = "exec discord";
          "${mod}+f" = "exec thunar";

          "--locked XF86AudioRaiseVolume" =
            "exec wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+ && eww-osd volume";
          "--locked XF86AudioLowerVolume" =
            "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- && eww-osd volume";
          "--locked XF86AudioMute" = "exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && eww-osd volume";
          "--locked XF86AudioMicMute" = "exec wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle && eww-osd mic";
          "--locked XF86AudioPlay" = "exec playerctl play-pause";
          "--locked XF86AudioPause" = "exec playerctl play-pause";
          "--locked XF86AudioNext" = "exec playerctl next";
          "--locked XF86AudioPrev" = "exec playerctl previous";
          "--locked XF86MonBrightnessUp" = "exec brightnessctl set 5%+ && eww-osd brightness";
          "--locked XF86MonBrightnessDown" = "exec brightnessctl set 5%- && eww-osd brightness";

          "${mod}+v" = "exec cliphist list | rofi -dmenu -display-columns 2 | cliphist decode | wl-copy";
          "${mod}+Shift+s" = ''exec grim -g "$(slurp)" - | wl-copy -t image/png'';
          "Print" = ''exec grim -g "$(slurp)" - | swappy -f -'';
        };
    };
  };
}
