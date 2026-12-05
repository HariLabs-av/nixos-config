{ config, pkgs, inputs, ... }:

{
  # ── Dux Files ──────────────────────────────────────────────────────
  imports = [ inputs.dux-files.nixosModules.dux-files ];

  programs.dux-files = {
    enable = true;
    systemd.enable = true;
    portal = {
      enable = true;
      preferred = true;
    };
  };

  # ── Dux Search ─────────────────────────────────────────────────────
  programs.dux-search.enable = true;

  # ── Dux Calendar ───────────────────────────────────────────────────
  programs.dux-calendar = {
    enable = true;
    systemd.enable = true;
  };

  # ── All packages in ONE block ─────────────────────────────────────
  environment.systemPackages = with pkgs; [
    dux-gop
        (stdenv.mkDerivation {
      pname = "dux-edit";
      version = "0.2.2";
      src = fetchurl {
        url = "https://github.com/duxlabs-dev/dux-edit/releases/download/v0.2.2/dux-edit-linux-amd64.tar.gz";
        sha256 = "9rwh0P56lISUQydBIqAoPSV4J3AahURWj0hxCtD13AU=";
      };
      unpackPhase = "tar xzf $src";
      installPhase = ''
        mkdir -p $out/bin
        install -Dm755 dux-edit-linux-amd64 $out/bin/dux-edit
        ln -s $out/bin/dux-edit $out/bin/dedit
      '';
    })   
    bubblewrap
    ffmpegthumbnailer
    poppler-utils
    gvfs
    ripgrep
    fd
  ];
}   