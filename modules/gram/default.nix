{ config, pkgs, ... }:

let
  rWithLanguageServer = pkgs.rWrapper.override {
    packages = with pkgs.rPackages; [
      languageserver
      lintr
    ];
  };
in
{
  packages = [
    pkgs.gram
    pkgs.go
    pkgs.gopls
    pkgs.rustc
    pkgs.cargo
    pkgs.rust-analyzer
    pkgs.bash-language-server
    pkgs.shellcheck
    pkgs.shfmt
    pkgs.python3
    pkgs.basedpyright
    pkgs.ruff
    rWithLanguageServer
  ];

  xdg.config.files."gram/settings.jsonc".source =
    "${config.directory}/nixos-dotfiles/config/gram/settings.jsonc";
}
