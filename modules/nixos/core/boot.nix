{ lib, pkgs, ... }:
{
  boot = {
    loader = {
      timeout = 1;
      efi.canTouchEfiVariables = true;

      limine = {
        enable = true;
        style.wallpapers = [ ];

        # Keys are created at install and enrolled if in Setup Mode
        secureBoot = {
          enable = true;
          autoGenerateKeys = true;
          autoEnrollKeys.enable = true;
        };
      };
    };

    # nvidia.nix switches to LTS
    kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;

    kernelParams = [ "preempt=full" ];

    zswap.enable = true;

    # No readahead, swapped pages are mostly in zswap
    kernel.sysctl."vm.page-cluster" = 0;
  };

  environment.systemPackages = [ pkgs.sbctl ];

  preservation.preserveAt."/data".directories = [ "/var/lib/sbctl" ];
}
