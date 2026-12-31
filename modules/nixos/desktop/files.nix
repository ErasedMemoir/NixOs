{ pkgs, ... }:
{
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman # removable media
    ];
  };

  services = {
    gvfs.enable = true;
    tumbler.enable = true;
  };
}
