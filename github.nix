
{ pkgs, ... }:

let
  configDir = "/home/l-av/nixos-config";

  nixosConfigSync = pkgs.writeShellApplication {
    name = "nixos-config-sync";

    runtimeInputs = [
      pkgs.git
      pkgs.openssh
      pkgs.nixos-rebuild
    ];

    text = ''
      set -euo pipefail

      CONFIG_DIR="${configDir}"

      if [ ! -d "$CONFIG_DIR/.git" ]; then
        echo "Error: $CONFIG_DIR is not a Git repository."
        exit 1
      fi

      echo "==> Rebuilding NixOS..."

      sudo nixos-rebuild switch --flake "$CONFIG_DIR#nixos" "$@"

      echo "==> Rebuild successful."

      cd "$CONFIG_DIR"

      git add -A

      if ! git diff --cached --quiet; then
        git commit -m "NixOS configuration: successful system switch"
      fi

      echo "==> Pushing configuration to GitHub..."

      git push

      echo "==> Configuration backup completed."
    '';
  };
in
{
  environment.systemPackages = [
    nixosConfigSync
  pkgs.git
    pkgs.openssh
  ];
}

