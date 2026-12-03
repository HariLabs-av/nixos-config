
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
    jdk25
    python3

    # C / C++ toolchain
    gcc
    clang
    clang-tools
    gdb
    cmake
    ninja
    pkg-config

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
    gnome-text-editor
    simple-scan
    snapshot
    gnome-characters
    gnome-font-viewer
    gnome-logs
    gvfs
    # CLI utilities
    alacritty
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
    bitwarden-cli
    jq
    wl-clipboard
    libsecret
    gnome-keyring
    wtype
    brightnessctl
   ];
}
