{config, lib, pkgs, unstable, ...}:

{
  
  # Tailscale
  services.tailscale.enable = true;

  # GSConnect for GNOME
  programs.kdeconnect = {
    enable = true;
    package = pkgs.gnomeExtensions.gsconnect;
  };

  # GSConnect / KDE Connect communication
  networking.firewall = {
    allowedTCPPortRanges = [
      { from = 1714; to = 1764; }
    ];

    allowedUDPPortRanges = [
      { from = 1714; to = 1764; }
    ];
};
}

