{ pkgs, ... }:

{
  packages = [
    pkgs.krita
    pkgs.kitty
    pkgs.tor-browser
    pkgs.tmux
    pkgs.helix
    pkgs.pandoc
    pkgs.typst
    pkgs.snakefmt
    pkgs.wineWow64Packages.stable
    pkgs.euro-office-desktopeditors
    pkgs.stremio-linux-shell
    (pkgs.callPackage ../bham-vpn/package.nix { })
    (pkgs.callPackage ../mlux/package.nix { })
    (pkgs.callPackage ../nextflow-ls/package.nix { })
  ];
}
