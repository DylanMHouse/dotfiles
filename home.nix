{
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
in
{
  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "26.11";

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

  # Shell aliases (nrs, btw, ...) live in config/fish/config.fish.
}
