# Empty root at every boot, names must match disko.nix
{ pkgs, ... }:
{
  boot.initrd.systemd.services.reset-root = {
    requiredBy = [ "initrd.target" ];

    after = [
      "systemd-hibernate-resume.service"
      "initrd-root-device.target"
    ];
    before = [ "sysroot.mount" ];

    unitConfig.DefaultDependencies = false;
    serviceConfig.Type = "oneshot";

    path = with pkgs; [
      util-linuxMinimal
      btrfs-progs
    ];

    script = ''
      mount -t btrfs /dev/disk/by-partlabel/disk-main-system /tmp
      # Missing if a boot stopped between delete and create
      if [ -e /tmp/root ]; then
        btrfs subvolume delete --recursive /tmp/root
      fi
      btrfs subvolume create /tmp/root
      umount /tmp
    '';
  };
}
