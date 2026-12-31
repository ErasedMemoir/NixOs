# Enabled by Facter, turned on from the net panel
{ config, lib, ... }:
lib.mkIf config.hardware.bluetooth.enable {
  hardware.bluetooth.powerOnBoot = false;

  # Pairing keys
  preservation.preserveAt."/data".directories = [
    {
      directory = "/var/lib/bluetooth";
      mode = "0700";
    }
  ];
}
