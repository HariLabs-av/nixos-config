{ config, lib, pkgs, ... }:

let
  cfg = config.myModules.virtManager;
in
{
  options.myModules.virtManager = {
    enable = lib.mkEnableOption "Virt-Manager and QEMU/KVM virtualisation";

    user = lib.mkOption {
      type = lib.types.str;
      default = "your-username"; # <-- Change this to your actual username
      description = "User to add to the libvirtd and kvm groups";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.virt-manager.enable = true;

    virtualisation = {
      libvirtd = {
        enable = true;
        qemu = {
          package = pkgs.qemu_kvm;
          runAsRoot = true;
          swtpm.enable = true;
        };
      };
      spiceUSBRedirection.enable = true;
    };

    # Required for Spice OpenGL 3D acceleration
    hardware.graphics.enable = true;

    users.users.${cfg.user}.extraGroups = [ "libvirtd" "kvm" ];
  };
}
