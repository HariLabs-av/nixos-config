
{ config, lib, pkgs, ... }:

{
  # Tailscale
  services.tailscale.enable = true;
    # Configure the NixOS Firewall
  networking.firewall = {
    enable = true;

    # Trust the Tailscale interface (allows all Tailscale IPs automatically)
    trustedInterfaces = [ "tailscale0" ];

    # Allow Tailscale's UDP port for direct peer-to-peer connections
    allowedUDPPorts = [ config.services.tailscale.port ];

    # Allow Valent / KDE Connect ports on your local network
    allowedTCPPortRanges = [
      { from = 1714; to = 1764; }
    ];
    allowedUDPPortRanges = [
      { from = 1714; to = 1764; }
    ];
  };
  
}

