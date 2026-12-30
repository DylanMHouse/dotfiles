{ config, pkgs, ... }:

{
  packages = [ pkgs.opencode ];

  xdg.config.files."opencode/opencode.jsonc".source =
    "${config.directory}/nixos-dotfiles/config/opencode/opencode.jsonc";
}
