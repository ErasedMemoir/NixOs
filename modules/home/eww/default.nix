# Bar, panels and volume/brightness popup
{
  config,
  lib,
  pkgs,
  ...
}:
let
  script =
    name: runtimeInputs:
    pkgs.writeShellApplication {
      name = "eww-${name}";
      inherit runtimeInputs;
      text = builtins.readFile ./scripts/${name}.sh;
    };

  scripts = pkgs.symlinkJoin {
    name = "eww-scripts";
    paths = with pkgs; [
      (script "workspaces" [
        sway
        jq
      ])
      (script "window-title" [
        sway
        jq
      ])
      (writeScriptBin "eww-volume" ''
        #!${lib.getExe' wireplumber "wpexec"}
        ${builtins.readFile ./scripts/volume.lua}
      '')
      (script "network" [
        networkmanager
        iproute2
        cloudflare-warp
        systemd
        bluez
        util-linux
        coreutils
        gawk
        gnugrep
        jq
      ])
      (script "warp-toggle" [
        cloudflare-warp
        coreutils
        eww
      ])
      (script "sysinfo" [
        coreutils
        jq
      ])
      (script "battery" [
        coreutils
        jq
      ])
      (script "settings" [
        systemd
        coreutils
        mako
        gnugrep
        jq
      ])
      (script "set" [
        systemd
        mako
        bluez
        util-linux
        wireplumber
        coreutils
        gnugrep
        eww
        jq
      ])
      (script "audio-devices" [
        pipewire
        jq
      ])
      (script "tool" [
        foot
        util-linux
        networkmanager
        bluetui
      ])
      (script "panel" [
        eww
        jq
        gnugrep
        util-linux
        coreutils
      ])
      (script "osd" [
        eww
        wireplumber
        brightnessctl
        coreutils
        gawk
        gnugrep
      ])
    ];
  };
in
{
  home.packages = [ scripts ];

  programs.eww = {
    enable = true;
    yuckConfig = builtins.readFile ./eww.yuck;
    scssConfig = builtins.readFile ./eww.scss;
    systemd.enable = true;
  };

  # Restart on switch when the config or a script changes
  systemd.user.services.eww.Unit.X-Restart-Triggers = [
    config.xdg.configFile."eww/eww.yuck".source
    config.xdg.configFile."eww/eww.scss".source
    scripts
  ];

  systemd.user.services.eww.Service = {
    ExecStartPost = "${pkgs.writeShellScript "eww-open-bar" ''
      until ${lib.getExe pkgs.eww} ping >/dev/null 2>&1; do sleep 0.1; done
      # Fails without a screen, eww opens the bar when one appears
      ${lib.getExe pkgs.eww} open bar || true
    ''}";
  };
}
