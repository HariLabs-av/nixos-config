{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # Browsers
    brave
    adw-gtk3 
    # IDEs
    intellij-idea
    pycharm
    vscodium

    # Java / Python
    jdk27
    python3
    # Desktop applications
    resources
    ghostty
    vlc
    onlyoffice-desktopeditors
    ente-auth
    # GTK applications
    gnome-disk-utility
    baobab
    loupe
    file-roller
    simple-scan
    snapshot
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
    wl-clipboard
    libsecret
    wtype
    brightnessctl
    fwupd
    valent
    trayscale  
    xwayland-satellite
   ];
}
