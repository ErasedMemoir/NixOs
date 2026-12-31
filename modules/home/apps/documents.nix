{ pkgs, ... }:
{
  # Large and rarely used, downloaded on first use
  xdg.desktopEntries.libreoffice = {
    name = "LibreOffice";
    genericName = "Office Suite";
    exec = "${pkgs.writeShellScript "libreoffice" ''
      notify() { ${pkgs.libnotify}/bin/notify-send LibreOffice "$1"; }
      notify "Opening (the first time it is downloaded)"
      if ! nix build --no-link nixpkgs#libreoffice; then
        notify "Download failed"
        exit 1
      fi
      exec nix shell nixpkgs#libreoffice -c libreoffice "$@"
    ''} %U";
    icon = "libreoffice-startcenter";
    categories = [ "Office" ];
  };

  programs.zathura = {
    enable = true;
    options = {
      font = "JetBrainsMono Nerd Font 11";
      selection-clipboard = "clipboard";
      default-bg = "#000000";
      default-fg = "#ffffff";
      statusbar-bg = "#000000";
      statusbar-fg = "#888888";
      inputbar-bg = "#000000";
      inputbar-fg = "#ffffff";
    };
  };

  programs.imv = {
    enable = true;
    settings.options.background = "000000";
  };
}
