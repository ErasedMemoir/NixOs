{ pkgs, ... }:
{
  home.packages = with pkgs; [
    pulsemixer
    file-roller
    rar
  ];
}
