{
  pkgs,
  config,
  username,
  ...
}:

let
  dotfiles = "${config.home.homeDirectory}/nixos-dotfiles/config";
  create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;

  # Folders in ./config, linked into ~/.config. They are symlinks to this
  # repo, not copies: edits apply without a rebuild, and Noctalia's settings
  # panel saves straight into config/noctalia.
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

  home.packages = [
    myRstudio
    myR
  ];

  # Shell aliases (nrs, btw, ...) live in config/fish/config.fish.
}
