
{ config, pkgs, lib, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./package.nix
    ./security.nix
    ./github.nix
    ./net.nix
    ./cloudstream-desktop.nix
    ./niri_dms.nix
    ./sticky.nix
    ./charge-config.nix
  ];

  #virt-mangager config (uncomment on enabling virtmanager)
 # myModules.virtManager = {
  #  enable = true;
   # user = "l-av"; # <-- Replace with your NixOS username
 # };
    # Secure Boot / Lanzaboote
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
  };

  boot.loader.systemd-boot.configurationLimit = 2;
  
  #plymouth
  boot.plymouth.enable = true;
    # Enable Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Optional: GUI Bluetooth manager (useful alongside DMS)
  services.blueman.enable = true;


  # Keep stable kernel initially
  boot.kernelPackages = pkgs.linuxPackages_latest;
  # Swap is already configured in hardware-configuration.nix

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Kolkata";

  i18n.defaultLocale = "en_IN";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_IN";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_IN";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_IN";
  };

  # NIRI / DMS
  # Dux Greeter
  services.displayManager.dux-greeter = {
    enable = true;

  compositor.name = "niri";

  # Copy your DMS appearance and settings to the greeter
  configHome = "/home/l-av";
};
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };
  #polkit and pkexec
  security.polkit = {
    enable = true;
    enablePkexecWrapper = true;
    adminIdentities = [ "unix-user:l-av" ];
  };
  # Printing
  services.printing.enable = true;

  # PipeWire
  services.pulseaudio.enable = false;

  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  # Laptop power management
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;
  services.thermald.enable = true;

  # Storage and removable devices
  services.udisks2.enable = true;
  services.gvfs.enable = true;

  # Authentication and desktop integration
  programs.dconf.enable = true;

  # Firmware updates
  services.fwupd.enable = true;
  # User
  users.users."l-av" = {
    isNormalUser = true;
    description = "Anant Vijay";

    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  # Allow proprietary packages where needed
  nixpkgs.config.allowUnfree = true;

  # Nix / flakes
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    auto-optimise-store = true;
  };

  # Automatic store garbage collection
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Keep system generations until manually cleaned
  # No automatic generation deletion.

  system.stateVersion = "26.05";
}
