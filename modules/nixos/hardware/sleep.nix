# Hibernation needs boot.resumeDevice and resume_offset in the host file
{ config, lib, ... }:
let
  hibernate = config.boot.resumeDevice != "";
in
{
  services.logind.settings.Login.HandleLidSwitch =
    if hibernate then "suspend-then-hibernate" else "suspend";

  systemd.sleep.settings.Sleep.HibernateDelaySec = "2h";

  services.upower.criticalPowerAction = lib.mkIf hibernate "Hibernate";
}
