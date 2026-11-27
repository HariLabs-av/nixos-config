{ config, pkgs, ... }:

{
  virtualisation.libvirtd = {
    enable = true;
    qemu.swtpm.enable = true;   

  };

  virtualisation.spiceUSBRedirection.enable = true;

  users.groups.libvirtd.members = [ "l-av" ];
  users.groups.kvm.members = [ "l-av" ];

  environment.systemPackages = with pkgs; [
    gnome-boxes
    dnsmasq
  ];
}   
