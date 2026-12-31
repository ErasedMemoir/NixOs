{
  hardware.enableAllFirmware = true;

  services.fwupd.enable = true;

  # A random delay is drawn again at every reload, the refresh could start in
  # the middle of a switch and make it fail
  systemd.timers.fwupd-refresh.timerConfig.FixedRandomDelay = true;

  preservation.preserveAt."/data".directories = [ "/var/lib/fwupd" ];
}
