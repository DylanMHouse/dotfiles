{
  description = "Dylan House's NixOS main flake configuration. Includes the noctalia suite.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    hjem.url = "github:feel-co/hjem";
    hjem.inputs.nixpkgs.follows = "nixpkgs";

    agenix.url = "github:ryantm/agenix";
    agenix.inputs.nixpkgs.follows = "nixpkgs";

    umbriel.url = "github:noctalia-dev/umbriel/cachix";
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    luciole.url = "github:noctalia-dev/luciole/cachix";

    noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter";
    noctalia-greeter.inputs.nixpkgs.follows = "nixpkgs";

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    shells = {
      url = "path:./shells";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { self, nixpkgs, ... }@inputs:
    let
      username = "dylan";

      mkHost = hostname: nixpkgs.lib.nixosSystem {
        specialArgs = { inherit username hostname inputs; };
        modules = [
          ./hosts/${hostname}
          ./hjem.nix
          inputs.umbriel.nixosModules.default
          inputs.noctalia.nixosModules.default
          inputs.luciole.nixosModules.default
          inputs.noctalia-greeter.nixosModules.default
          inputs.agenix.nixosModules.default
          inputs.hjem.nixosModules.default
        ];
      };
    in
    {
      nixosConfigurations = {
        desktop = mkHost "desktop";
        laptop = mkHost "laptop";
      };

      devShells = inputs.shells.devShells;
    };
}
