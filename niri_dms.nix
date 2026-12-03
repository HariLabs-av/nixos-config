
{ pkgs, ... }:

{
  # Niri compositor
  programs.niri = {
    enable = true;
    package = pkgs.niri;
  };

  # DMS / Dux Shell
  programs.dux-shell = {
    enable = true;

    systemd = {
      enable = true;
      restartIfChanged = true;
    };
  };
}

