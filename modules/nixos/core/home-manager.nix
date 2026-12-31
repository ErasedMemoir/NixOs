{
  inputs,
  config,
  lib,
  ...
}:
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;

    backupFileExtension = "hmBackup";
    overwriteBackup = true;

    extraSpecialArgs = { inherit inputs; };

    sharedModules = [ { home.stateVersion = config.system.stateVersion; } ];

    # users/<name> is optional
    users.${config.my.user}.imports = map inputs.import-tree (
      lib.filter lib.pathExists [
        "${inputs.self}/modules/home"
        "${inputs.self}/users/${config.my.user}"
      ]
    );
  };

  # The activation at boot runs on a temporary session bus, where gvfsd would
  # start and crash
  systemd.services = lib.mapAttrs' (
    name: _: lib.nameValuePair "home-manager-${name}" { environment.GIO_USE_VFS = "local"; }
  ) config.home-manager.users;
}
