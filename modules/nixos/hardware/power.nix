# The profile is set by power-policy.nix
{
  services = {
    power-profiles-daemon.enable = true;

    upower.enable = true;

    # Follows the power profile
    scx-loader = {
      enable = true;
      config = {
        default_sched = "scx_lavd";
        scheds.scx_lavd.auto_mode = [ "--autopower" ];
      };
    };

    bpftune.enable = true;
  };

  preservation.preserveAt."/data".directories = [
    "/var/lib/power-profiles-daemon"
    "/var/lib/upower"
  ];
}
