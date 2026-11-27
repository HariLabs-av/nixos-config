{ pkgs, lib, ... }:

let
  version = "0.1.10";
  appimage = pkgs.fetchurl {
    url = "https://github.com/AMRGAMAL-1/CloudStream-Desktop-Linux/releases/download/linux-v${version}/CloudStream-Desktop-${version}-linux-x86_64.AppImage";
    hash = "sha256-F0qkBYJk7eYq8mjgK05XbgDaHvWxwSryfHt8semrdkE=";
  };

  cloudstreamDesktop = pkgs.appimageTools.wrapType2 {
    pname = "cloudstream-desktop-bin";
    inherit version;
    src = appimage;
    extraPkgs = p: [ p.gtk3 p.webkitgtk_4_1 p.mpv ];
  };

  desktopEntry = pkgs.makeDesktopItem {
    name = "cloudstream-desktop";
    desktopName = "CloudStream Desktop";
    exec = "cloudstream-desktop-bin";
    terminal = false;
    categories = [ "AudioVideo" "Video" ];
  };
in
{
  environment.systemPackages = [ cloudstreamDesktop desktopEntry ];
}
