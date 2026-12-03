{ pkgs, ... }:

let
  niri-float-sticky = pkgs.buildGoModule rec {
    pname = "niri-float-sticky";
    version = "0.0.8";

    src = pkgs.fetchFromGitHub {
      owner = "probeldev";
      repo = "niri-float-sticky";
      rev = "v${version}";
      # Run `sudo nixos-rebuild switch` once; Nix will print the exact sha256 hash to paste here
      hash = "sha256-iNd10SZgO+DY+VSqTfDYx19SU2styiG7AC+yLwb9yj8=";
    };

    vendorHash = "sha256-GqbY3qkPjMxyW9RTsN9hkgM3Bda6A8rb2kR4YQW1nFI=";
  };
in
{
  # Install the binary system-wide
  environment.systemPackages = [
    niri-float-sticky
  ];

  # Run automatically as a background service inside your Niri graphical session
  systemd.user.services.niri-float-sticky = {
    description = "Sticky floating windows daemon for Niri";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${niri-float-sticky}/bin/niri-float-sticky";
      Restart = "on-failure";
      RestartSec = 2;
    };
  };
}
