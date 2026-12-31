{ lib, ... }:
let
  apps = {
    "org.pwmt.zathura-pdf-mupdf.desktop" = [
      "application/pdf"
      "application/epub+zip"
    ];
    "imv.desktop" = [
      "image/png"
      "image/jpeg"
      "image/gif"
      "image/webp"
      "image/avif"
      "image/heic"
      "image/bmp"
      "image/tiff"
      "image/svg+xml"
    ];
    "mpv.desktop" = [
      "video/mp4"
      "video/x-matroska"
      "video/webm"
      "video/quicktime"
      "video/x-msvideo"
      "audio/mpeg"
      "audio/flac"
      "audio/ogg"
      "audio/opus"
      "audio/aac"
      "audio/x-wav"
      "audio/mp4"
    ];
    "libreoffice.desktop" = [
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      "application/vnd.openxmlformats-officedocument.presentationml.presentation"
      "application/vnd.oasis.opendocument.text"
      "application/vnd.oasis.opendocument.spreadsheet"
      "application/vnd.oasis.opendocument.presentation"
      "application/msword"
      "application/vnd.ms-excel"
      "application/vnd.ms-powerpoint"
      "application/rtf"
    ];
    "micro.desktop" = [
      "text/plain"
      "text/markdown"
      "text/csv"
      "text/x-log"
      "text/xml"
      "application/xml"
      "application/json"
      "application/toml"
      "application/x-yaml"
      "application/yaml"
      "application/x-zerosize"
      "application/x-desktop"
      "text/x-nix"
      "text/x-python"
      "text/x-shellscript"
      "application/x-shellscript"
      "text/javascript"
      "application/javascript"
      "application/x-typescript"
      "text/css"
      "text/x-csrc"
      "text/x-chdr"
      "text/x-c++src"
      "text/x-c++hdr"
      "text/x-java"
      "text/x-kotlin"
      "text/x-rust"
      "text/x-go"
      "text/x-lua"
      "text/x-tex"
      "text/x-makefile"
      "text/x-diff"
      "text/x-patch"
      "application/sql"
    ];
    "firefox.desktop" = [
      "text/html"
      "x-scheme-handler/http"
      "x-scheme-handler/https"
      "x-scheme-handler/mailto"
    ];
    "org.gnome.FileRoller.desktop" = [
      "application/zip"
      "application/vnd.rar"
      "application/x-7z-compressed"
      "application/x-tar"
      "application/gzip"
      "application/x-xz"
      "application/x-bzip2"
      "application/zstd"
      "application/x-compressed-tar"
      "application/x-xz-compressed-tar"
      "application/x-bzip2-compressed-tar"
      "application/x-zstd-compressed-tar"
      "application/x-cd-image"
      "application/vnd.android.package-archive"
    ];
    "thunar.desktop" = [ "inode/directory" ];
    "discord.desktop" = [ "x-scheme-handler/discord" ];
  };
in
{
  xdg.mimeApps = {
    enable = true;
    defaultApplications = lib.mkMerge (
      lib.mapAttrsToList (app: types: lib.genAttrs types (_: app)) apps
    );
  };

  # Show them under "Open with" too
  xdg.desktopEntries = {
    micro.mimeType = apps."micro.desktop";
    libreoffice.mimeType = apps."libreoffice.desktop";
  };
}
