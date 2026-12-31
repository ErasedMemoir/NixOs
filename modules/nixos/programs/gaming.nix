{ pkgs, ... }:
{
  boot = {
    # Used by Proton, not loaded on demand
    kernelModules = [ "ntsync" ];

    # Some Windows games use split locks
    kernel.sysctl."kernel.split_lock_mitigate" = 0;
  };

  programs = {
    steam = {
      enable = true;
      # Stable stops following new releases
      extraCompatPackages = [ pkgs.unstable.proton-ge-bin ];
    };

    gamemode.enable = true;
  };
}
