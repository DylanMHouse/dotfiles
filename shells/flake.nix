{
  description = "Development shells for Dylan's NixOS dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    poetry2nix = {
      url = "github:nix-community/poetry2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, poetry2nix, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      mkPythonShell =
        pkgs:
        let
          poetry2nixLib = poetry2nix.lib.mkPoetry2Nix { inherit pkgs; };
          pythonEnv = poetry2nixLib.mkPoetryEnv {
            projectDir = ./python;
            python = pkgs.python314;
          };
        in
        pkgs.mkShell {
          packages = [
            pythonEnv
            pkgs.poetry
            pkgs.fish
          ];

          env.POETRY_VIRTUALENVS_CREATE = "false";

          shellHook = ''
            echo "Python $(python --version | cut -d' ' -f2) | $(poetry --version)"
            if [[ $- == *i* ]]; then
              exec ${pkgs.fish}/bin/fish
            fi
          '';
        };

      mkRustShell =
        pkgs:
        pkgs.mkShell {
          packages = with pkgs; [
            rustc
            cargo
            rustfmt
            clippy
            rust-analyzer
            pkg-config
            openssl
            fish
          ];

          shellHook = ''
            echo "Rust $(rustc --version | cut -d' ' -f2) | Cargo $(cargo --version | cut -d' ' -f2)"
            if [[ $- == *i* ]]; then
              exec ${pkgs.fish}/bin/fish
            fi
          '';
        };

      mkGoShell =
        pkgs:
        pkgs.mkShell {
          packages = with pkgs; [
            go
            gopls
            delve
            golangci-lint
            gotools
            gofumpt
            pkg-config
            fish
          ];

          shellHook = ''
            echo "Go $(go version | cut -d' ' -f3)"
            if [[ $- == *i* ]]; then
              exec ${pkgs.fish}/bin/fish
            fi
          '';
        };
    in
    {
      devShells = forAllSystems (pkgs: {
        default = mkPythonShell pkgs;
        python = mkPythonShell pkgs;
        rust = mkRustShell pkgs;
        go = mkGoShell pkgs;
      });
    };
}
