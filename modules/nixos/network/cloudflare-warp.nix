{ config, ... }:
{
  services.cloudflare-warp.enable = true;

  systemd.services.cloudflare-warp = {
    # Needs /etc/resolv.conf at start
    wants = [ "resolvconf.service" ];
    after = [ "resolvconf.service" ];

    # Already in /var/log/cloudflare-warp
    serviceConfig = {
      StandardOutput = "null";
      StandardError = "journal";
    };
  };

  preservation.preserveAt."/data".directories = [ config.services.cloudflare-warp.rootDir ];
}
