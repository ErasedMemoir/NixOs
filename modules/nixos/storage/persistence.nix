# State of a single feature is declared in its module
{ inputs, config, ... }:
{
  imports = [ inputs.preservation.nixosModules.preservation ];

  fileSystems."/data".neededForBoot = true;

  preservation = {
    enable = true;

    preserveAt."/data" = {
      commonMountOptions = [
        "x-gvfs-hide"
        "x-gdu.hide"
      ];

      files = [
        {
          file = "/etc/machine-id";
          inInitrd = true;
        }

        # A symlink, systemd creates it at first boot
        {
          file = "/var/lib/systemd/random-seed";
          how = "symlink";
          inInitrd = true;
          configureParent = true;
        }
      ];

      directories = [
        {
          directory = "/etc/nixos";
          user = config.my.user;
        }

        "/var/lib/nixos"
        "/var/lib/systemd/timers"
        "/var/lib/systemd/backlight"
        "/var/lib/systemd/rfkill"
        "/var/lib/systemd/coredump"

        "/var/cache"
        "/var/log"
      ];
    };
  };

  # Persisted above
  systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];
}
