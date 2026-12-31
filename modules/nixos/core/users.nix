{ config, lib, ... }:
let
  user = config.my.user;
in
{
  options.my.user = lib.mkOption {
    type = lib.types.str;
    description = "Login name of the main user, set in hosts/<name>.";
  };

  config = {
    users = {
      mutableUsers = false;

      users.${user} = {
        uid = 1000;
        isNormalUser = true;
        extraGroups = [
          "wheel"
          "networkmanager"
        ];

        # Without this file the account is locked
        hashedPasswordFile = "/data/secrets/${user}.hash";
      };
    };

    security.sudo.extraConfig = "Defaults lecture=never,pwfeedback";
  };
}
