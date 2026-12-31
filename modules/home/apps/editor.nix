# micro with language servers, a file tree and fuzzy search
{ lib, pkgs, ... }:
let
  plugin =
    name: url: hash:
    pkgs.fetchzip { inherit name url hash; };

  # mlsp is configured by its own config.lua
  mlsp = pkgs.runCommand "micro-mlsp" { } ''
    cp -r ${
      pkgs.fetchFromGitHub {
        owner = "Andriamanitra";
        repo = "mlsp";
        rev = "3312ee0549c9220df071690d6124262a469ec933";
        hash = "sha256-oL0guka66Z26durhauecITkvtqhOsYoj57ZW6HnitDQ=";
      }
    } $out
    chmod -R u+w $out
    cp ${./micro/mlsp.lua} $out/config.lua
  '';

  # Help page with every key, opened by F1
  keys = pkgs.runCommand "micro-keys" { } ''
    mkdir -p $out/help
    cp ${./micro/keys.md} $out/help/keys.md
    cat > $out/keys.lua <<'EOF'
    VERSION = "1.0.0"
    local config = import("micro/config")
    function init()
        config.AddRuntimeFile("keys", config.RTHelp, "help/keys.md")
    end
    EOF
  '';

  plugins = {
    inherit mlsp keys;
    filemanager =
      plugin "micro-filemanager"
        "https://github.com/micro-editor/updated-plugins/releases/download/v1.0.0/filemanager-3.5.1.zip"
        "sha256-OCv82yLFnFBjkEe8eTutIOTWFNrOnLuQ5XcaLZBpL/g=";
    # No top-level folder in this archive
    fzf = pkgs.fetchzip {
      name = "micro-fzf";
      url = "https://github.com/micro-editor/updated-plugins/releases/download/v1.0.0/fzf-1.1.1.zip";
      hash = "sha256-8/1HdxyQnoLmOVGF8QTtoLJxf6LAfIHL8BeyemXXda0=";
      stripRoot = false;
    };
    editorconfig =
      plugin "micro-editorconfig"
        "https://github.com/micro-editor/plugin-channel/releases/download/plugins/editorconfig-micro-1.0.0.zip"
        "sha256-ZNq2QH4TnmJkkV6aSoNNGUAB/M7wJuTNVU1539mLAOk=";
    detectindent =
      plugin "micro-detectindent"
        "https://github.com/micro-editor/plugin-channel/releases/download/plugins/micro-detectindent-1.1.1.zip"
        "sha256-XSNsfrw1xdfwnJfFI3n2DC7a6MK0X0GyB27m5+8HMl8=";
  };

  # Only on micro's PATH
  tools = with pkgs; [
    fzf
    wl-clipboard

    nil
    nixfmt
    texlab
    ruff
    basedpyright
    bash-language-server
    shellcheck
    shfmt
    typescript-language-server
    vscode-langservers-extracted
    yaml-language-server
    taplo
    kotlin-language-server
  ];

  micro = pkgs.symlinkJoin {
    name = "micro-${pkgs.micro.version}";
    paths = [ pkgs.micro ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/micro --prefix PATH : ${lib.makeBinPath tools}
    '';
    meta.mainProgram = "micro";
  };
in
{
  programs.micro = {
    enable = true;
    package = micro;
    settings = {
      colorscheme = "system";
      truecolor = "on";
      clipboard = "external";
      mouse = true;
      softwrap = true;
      wordwrap = true;
      cursorline = true;
      diffgutter = true;
      scrollbar = true;
      matchbrace = true;
      hlsearch = true;
      tabstospaces = true;
      tabsize = 4;
      rmtrailingws = true;
      eofnewline = true;
      savecursor = true;
      saveundo = true;
      reload = "auto";
      mkparents = true;
      keymenu = true;
      # Errors come from the language servers
      linter = false;
      pluginchannels = [ ];
      "filemanager.showignored" = false;
      statusformatl = "$(filename) $(modified)($(line),$(col)) | $(opt:filetype) | lsp: $(mlsp.status)";
      statusformatr = "F1: all keys";
    };
  };

  # Same keys as VS Code where possible
  xdg.configFile = {
    "micro/bindings.json".text = builtins.toJSON {
      "F1" = "command:help keys";
      "Ctrl-p" = "command:fzf";
      "F3" = "FindNext";
      "Shift-F3" = "FindPrevious";
      "Ctrl-b" = "lua:filemanager.toggle_tree";
      "F2" = "command:lsp rename";
      "F12" = "command:lsp goto-definition";
      "Alt-r" = "command:lsp find-references";
      "Alt-k" = "command:lsp hover";
      "Alt-f" = "command:lsp format";
      "Alt-e" = "command:lsp diagnostic-info";
      "Alt-s" = "command:lsp document-symbols";
    };
    "micro/colorschemes/system.micro".source = ./micro/system.micro;
  }
  // lib.mapAttrs' (name: src: lib.nameValuePair "micro/plug/${name}" { source = src; }) plugins;

  xdg.desktopEntries.micro = {
    name = "micro";
    genericName = "Text Editor";
    exec = "foot --app-id=micro micro %F";
    icon = "micro";
    categories = [
      "Development"
      "TextEditor"
      "Utility"
    ];
  };
}
