{ config, ... }:

let
  dotfiles = "${config.directory}/nixos-dotfiles/config";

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
  xdg.config.files = builtins.mapAttrs (name: subpath: {
    source = "${dotfiles}/${subpath}";
  }) configs;
}
