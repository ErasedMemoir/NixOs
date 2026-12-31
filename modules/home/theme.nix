{ pkgs, ... }:
{
  home.pointerCursor = {
    enable = true;
    package = pkgs.adwaita-icon-theme;
    name = "Adwaita";
    size = 32;

    gtk.enable = true;
    x11.enable = true;
    sway.enable = true;
  };

  qt = {
    enable = true;
    platformTheme.name = "gtk3";
  };

  # Dark GTK4 apps, portals and Firefox
  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
  };
}
