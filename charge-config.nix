{ pkgs, ... }:

let
  # Change this value to your desired max charge percentage (e.g., 60 or 80)
  chargeLimit = "80";
in
{
  systemd.services.asus-battery-threshold = {
    description = "Set ASUS battery charge control end threshold";
    # Run on boot and whenever resuming from suspend/hibernation
    wantedBy = [ "multi-user.target" "post-resume.target" ];
    after = [ "multi-user.target" "post-resume.target" ];
    
    serviceConfig = {
      Type = "oneshot";
      Restart = "on-failure";
      RestartSec = 5;
    };

    script = ''
      for bat in /sys/class/power_supply/BAT*; do
        if [ -f "$bat/charge_control_end_threshold" ]; then
          echo ${chargeLimit} > "$bat/charge_control_end_threshold"
        fi
      done
    '';
  };
}
