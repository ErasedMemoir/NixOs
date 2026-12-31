# Media keys act on the last active player
{ pkgs, ... }:
{
  home.packages = [ pkgs.playerctl ];

  services.playerctld.enable = true;
}
