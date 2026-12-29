{
  inputs,
  pkgs,
  config,
  username,
  ...
}:

let
  dotfiles = "${config.home.homeDirectory}/nixos-dotfiles/config";
  create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;

    configs = {
    umbriel = "umbriel";
    noctalia = "noctalia";
    kitty = "kitty";
    fish = "fish";
    helix = "helix";
    tmux = "tmux";
  };

  rLibs = with pkgs.rPackages; [
    tidyverse
    rmarkdown
    knitr
    data_table
    devtools
    futurize
    DESeq2
    Seurat
    bambu
  ];

  myRstudio = pkgs.rstudioWrapper.override { packages = rLibs; };
  myR       = pkgs.rWrapper.override       { packages = rLibs; };
in
{
  imports = [
    inputs.zen-browser.homeModules.beta
  ];
  
  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "26.11";

  home.sessionVariables = {
    NXF_HOME = "${config.xdg.dataHome}/nextflow";
    NXF_TEMP = "${config.xdg.dataHome}/nextflow/temp";
    NXF_WORK = "${config.xdg.dataHome}/nextflow/work";
    R_LIBS_USER = "${config.xdg.dataHome}/R"; # Get rid of R dir in home.
  };


  xdg.configFile = builtins.mapAttrs (name: subpath: {
    source = create_symlink "${dotfiles}/${subpath}";
  }) configs;

  programs.git = {
    enable = true;
    settings.user = {
      email = "d.housexyz@proton.me";
      name = "Dylan House";
    };
  };

  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
  };

    programs.discord = {
    enable = true;
  };

  accounts.calendar = {
    basePath = ".local/share/calendars";
    accounts.personal = {
      primary = true;
      local = { type = "filesystem"; fileExt = ".ics"; };
      khal = { enable = true; type = "calendar"; };
    };
  };
  programs.khal.enable = true;

  programs.zathura = {
    enable = true;
    package = pkgs.zathura.override {
      plugins = with pkgs.zathuraPkgs; [
        zathura_pdf_mupdf
        zathura_djvu
        zathura_ps
        zathura_cb
      ];
    };
    extraConfig = ''
      set sandbox none
      set statusbar-h-padding 0
      set statusbar-v-padding 0
      set page-padding 1
      set selection-clipboard clipboard
      map u scroll half-up
      map d scroll half-down
      map D toggle_page_mode
      map r reload
      map R rotate
      map K zoom in
      map J zoom out
      map i recolor
      map p print
      map g goto top
      map [fullscreen] u scroll half-up
      map [fullscreen] d scroll half-down
      map [fullscreen] D toggle_page_mode
      map [fullscreen] r reload
      map [fullscreen] R rotate
      map [fullscreen] K zoom in
      map [fullscreen] J zoom out
      map [fullscreen] i recolor
      map [fullscreen] p print
      map [fullscreen] g goto top
      '';
  };

  home.packages = [
    myRstudio
    myR
  ];

  # Shell aliases (nrs, btw, ...) live in config/fish/config.fish.
}
