{
  description = "Dylan House's NixOS main flake configuration. Includes the noctalia suite.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    umbriel.url = "github:noctalia-dev/umbriel/cachix";
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    luciole.url = "github:noctalia-dev/luciole/cachix";

    noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter";
    noctalia-greeter.inputs.nixpkgs.follows = "nixpkgs";

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    helium-flake = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };
   };

  outputs =
    { self, nixpkgs, home-manager, ... }@inputs:
    let
  
      username = "dylan";
      hostname = "nixos";
    in
    {
      nixosConfigurations.${hostname} = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit username hostname; };
        modules = [
          ./configuration.nix

          inputs.helium-flake.nixosModules.default
          inputs.umbriel.nixosModules.default
          inputs.noctalia.nixosModules.default
          inputs.luciole.nixosModules.default
          inputs.noctalia-greeter.nixosModules.default
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit username hostname; };
            home-manager.users.${username} = import ./home.nix;
            home-manager.backupFileExtension = "backup";
          }
        ];
      };
    };
}
