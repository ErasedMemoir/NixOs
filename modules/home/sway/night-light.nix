# The settings panel stores a strength from 0 to 99, or 100 to follow the sun
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  start = pkgs.writeShellScript "night-light" ''
    # Sun times at the city of the time zone, listed as +DDMM+DDDMM
    sun=(-S 07:00 -s 19:00)
    position='([+-][0-9]{2})([0-9]{2})[0-9]*([+-][0-9]{3})([0-9]{2})[0-9]*'
    if [[ $(<${pkgs.tzdata}/share/zoneinfo/zone.tab) =~ $position$'\t'"${toString osConfig.time.timeZone}"([[:space:]]|$) ]]; then
      printf -v latitude '%s.%02d' "''${BASH_REMATCH[1]}" $((10#''${BASH_REMATCH[2]} * 100 / 60))
      printf -v longitude '%s.%02d' "''${BASH_REMATCH[3]}" $((10#''${BASH_REMATCH[4]} * 100 / 60))
      sun=(-l "$latitude" -L "$longitude")
    fi

    wlsunset=(${lib.getExe pkgs.wlsunset} "''${sun[@]}")
    level=$(cat "${config.xdg.stateHome}/night-light" 2>/dev/null || true)

    if [[ $level =~ ^[0-9]+$ ]] && ((level < 100)); then
      # Same temperature all day, but wlsunset wants the high one higher
      temp=$((6500 - level * 45))
      exec "''${wlsunset[@]}" -T $((temp + 1)) -t "$temp"
    fi
    exec "''${wlsunset[@]}" -T 6500 -t 2500
  '';
in
{
  systemd.user.services.night-light = {
    Unit = {
      Description = "Night light";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      # Restarted by the settings panel at every change
      StartLimitIntervalSec = 0;
    };
    Service = {
      ExecStart = "${start}";
      Restart = "on-failure";
      RestartSec = 2;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
