{
  description = "NixOS laptop configuration - stable system, unstable applications";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Add this:
    nexnotch = {
      url = "github:Ibrahimss02/NexNotch/main";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, nixpkgs-unstable, lanzaboote, nexnotch, ... }:
    let
      system = "x86_64-linux";
      unstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        inherit system;

        specialArgs = {
          inherit unstable nexnotch;
        };

        modules = [
          lanzaboote.nixosModules.lanzaboote
          ./configuration.nix
        ];
      };
    };
}   
