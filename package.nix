
{ pkgs, unstable, ... }:

{
  environment.systemPackages = with unstable; [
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
    glib.dev

    # Desktop applications
    resources
    ptyxis
    vlc
    onlyoffice-desktopeditors
    ente-auth

    # CLI utilities
    ani-cli
    ani-skip
    fastfetch
    wget
    aria2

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
   ];
}
