# Pre-Turing GPUs also need `hardware.nvidia.open = false` and a legacy driver,
# hybrid laptops `hardware.nvidia.prime`, both in the host file
{
  config,
  lib,
  pkgs,
  ...
}:
let
  hasNvidiaGpu = lib.any (gpu: (gpu.vendor.hex or "") == "10de") (
    config.hardware.facter.report.hardware.graphics_card or [ ]
  );
in
lib.mkIf hasNvidiaGpu {
  # The driver can lag behind the latest kernel
  boot.kernelPackages = pkgs.linuxPackages;

  # Needed on Wayland too
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    open = lib.mkDefault true;

    modesetting.enable = true;

    # Keep the video memory across suspend
    powerManagement.enable = true;
  };

  home-manager.sharedModules = [
    { wayland.windowManager.sway.extraOptions = [ "--unsupported-gpu" ]; }
  ];
}
