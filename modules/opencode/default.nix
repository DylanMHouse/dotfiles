{ config, pkgs, ... }:

{
  packages = [
    pkgs.opencode
    pkgs.opencode-desktop
  ];

  xdg.config.files."opencode/opencode.jsonc".source =
    "${config.directory}/nixos-dotfiles/config/opencode/opencode.jsonc";
}
