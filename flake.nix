
{
  description = "NixOS laptop configuration - unstable system with Niri and DMS";

  inputs = {
    # Active system package set and NixOS modules
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Retained for possible future use
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.05";

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nixpkgs-stable, lanzaboote, ... }:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        inherit system;

        modules = [
          lanzaboote.nixosModules.lanzaboote
          ./configuration.nix
        ];
      };
    };
}

