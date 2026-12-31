{ pkgs, ... }:
{
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd sway";
      user = "greeter";
    };
  };

  environment.variables = {
    NIXOS_OZONE_WL = "1";
    # Discord crashes looking for speech-dispatcher
    NIXOS_SPEECH = "False";
  };

  programs.dconf.enable = true;

  # 0.7 GB of voices for screen readers
  services.speechd.enable = false;
}
