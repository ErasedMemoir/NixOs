# Lock at 5 min, screen off at 6, sleep at 15, unless audio is playing or a
# window is fullscreen
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  lock = "${config.programs.swaylock.package}/bin/swaylock -f";
  sleep = if osConfig.boot.resumeDevice != "" then "suspend-then-hibernate" else "suspend";
in
{
  programs.swaylock = {
    enable = true;
    # Black, with a grey ring while typing
    settings = {
      ignore-empty-password = true;
      font = "JetBrainsMono Nerd Font";
      indicator-radius = 100;
      indicator-thickness = 6;
      color = "000000";
      inside-color = "000000";
      inside-clear-color = "000000";
      inside-ver-color = "000000";
      inside-wrong-color = "000000";
      inside-caps-lock-color = "000000";
      ring-color = "333333";
      ring-clear-color = "333333";
      ring-ver-color = "888888";
      ring-wrong-color = "888888";
      ring-caps-lock-color = "333333";
      key-hl-color = "ffffff";
      bs-hl-color = "888888";
      caps-lock-key-hl-color = "ffffff";
      caps-lock-bs-hl-color = "888888";
      line-color = "000000";
      line-clear-color = "000000";
      line-ver-color = "000000";
      line-wrong-color = "000000";
      line-caps-lock-color = "000000";
      separator-color = "000000";
      text-color = "ffffff";
      text-clear-color = "ffffff";
      text-ver-color = "ffffff";
      text-wrong-color = "ffffff";
      text-caps-lock-color = "ffffff";
    };
  };

  services.swayidle = {
    enable = true;
    events = {
      before-sleep = lock;
      inherit lock;
    };
    timeouts = [
      {
        timeout = 300;
        command = lock;
      }
      {
        timeout = 360;
        command = "${pkgs.sway}/bin/swaymsg 'output * dpms off'";
        resumeCommand = "${pkgs.sway}/bin/swaymsg 'output * dpms on'";
      }
      {
        timeout = 900;
        command = "${pkgs.systemd}/bin/systemctl ${sleep}";
      }
    ];
  };

  wayland.windowManager.sway.config.window.commands = [
    {
      criteria.all = true;
      command = "inhibit_idle fullscreen";
    }
  ];

  systemd.user.services.audio-idle-inhibit = {
    Unit = {
      Description = "Keep the session awake while audio plays";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${lib.getExe pkgs.wayland-pipewire-idle-inhibit} --quiet";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
