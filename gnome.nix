
{ pkgs, ... }:

{
  # Remove unwanted GNOME applications
  environment.gnome.excludePackages = with pkgs; [
    epiphany
    showtime
    malcontent
    gnome-tour
    gnome-contacts
    gnome-music
    decibels
    gnome-console
    gnome-usage
    gnome-system-monitor
    seahorse
  ];

  # Stable GNOME desktop customization tools
  environment.systemPackages = with pkgs; [
    gnome-tweaks
    dconf-editor
    gnome-extension-manager

    # Appearance
    papirus-icon-theme
    bibata-cursors
  ];

  # GNOME desktop preferences
  services.desktopManager.gnome.extraGSettingsOverrides = ''
    [org.gnome.desktop.interface]
    color-scheme='prefer-dark'
    icon-theme='Papirus-Dark'
    cursor-theme='Bibata-Modern-Ice'
    cursor-size=26
  '';

  services.desktopManager.gnome.extraGSettingsOverridePackages = [
    pkgs.gsettings-desktop-schemas
  ];

  programs.dconf.enable = true;
}

