
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # Browsers
    brave

    # IDEs
    intellij-idea
    pycharm
    vscodium

    # Java / Python
    jdk27
    python3
    # Desktop applications
    resources
    ptyxis
    vlc
    onlyoffice-desktopeditors
    ente-auth
    # GTK applications
    nautilus
    gnome-disk-utility
    baobab
    loupe
    papers
    file-roller
    simple-scan
    snapshot
    gnome-characters
    gnome-font-viewer
    gnome-logs
    gvfs
    # CLI utilities
    ani-cli
    ani-skip
    fastfetch
    wget
    aria2
    papirus-icon-theme
    bibata-cursors
    # Git
    git
    #joystick 
    antimicrox
    jstest-gtk
    sdl-jstest
    #other
    unzip
    zip
    mpv
    android-tools
    pavucontrol
    # Bitwarden Dankbar dependencies
    wl-clipboard
    libsecret
    gnome-keyring
    wtype
    brightnessctl
    power-profiles-daemon
    fwupd
    valent
    trayscale  
    cargo 
   ];
}
