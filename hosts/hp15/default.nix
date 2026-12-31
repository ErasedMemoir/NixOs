# HP Laptop 15-fd0xxx
{
  networking.hostName = "hp15";

  my.user = "erased";
  users.users.erased.description = "Erased";

  time.timeZone = "Europe/Rome";
  console.keyMap = "it";
  services.xserver.xkb.layout = "it";

  services.udev = {
    # Duplicate scancodes of the brightness and mic mute keys
    extraHwdb = ''
      evdev:atkbd:dmi:*:svnHP:pnHPLaptop15-fd0xxx:*
       KEYBOARD_KEY_82=unknown
       KEYBOARD_KEY_ab=unknown
    '';

    extraRules = ''
      ACTION=="add", SUBSYSTEM=="sound", KERNEL=="controlC*", ATTRS{id}=="sofhdadsp", TAG+="systemd", ENV{SYSTEMD_WANTS}+="mic-mute-led.service"
    '';
  };

  # The mic mute LED waits for every attached control to be off, leave only the
  # internal microphone
  systemd.services.mic-mute-led = {
    serviceConfig.Type = "oneshot";
    script = ''
      card=$(readlink /proc/asound/sofhdadsp)
      echo "iface=MIXER,name='Capture Switch'" > "/sys/class/sound/ctl-led/mic/$card/detach"
    '';
  };

  # Hibernation, offset from `btrfs inspect-internal map-swapfile -r /data/swapfile`
  boot.resumeDevice = "/dev/disk/by-partlabel/disk-main-system";
  boot.kernelParams = [ "resume_offset=19796107" ];

  hardware.facter.reportPath = ./facter.json;

  # Release of the first install, do not change
  system.stateVersion = "26.05";
}
