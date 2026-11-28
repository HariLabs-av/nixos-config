{ pkgs, lib, nexnotch, ... }:

let
  nexnotch-pkg = pkgs.stdenvNoCC.mkDerivation {
    pname = "nexnotch";
    version = "main";
    src = nexnotch;
    nativeBuildInputs = [ pkgs.glib ];

    buildPhase = ''
      runHook preBuild
      glib-compile-schemas --strict schemas/
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p $out/share/gnome-shell/extensions/nexnotch@nexvar
      cp -r extension.js metadata.json notch.js prefs.js \
            modules/ schemas/ stylesheet.css SUBMISSION.md \
            $out/share/gnome-shell/extensions/nexnotch@nexvar/
      runHook postInstall
    '';
  };
in
{
  environment.systemPackages = [ nexnotch-pkg ];
}   
