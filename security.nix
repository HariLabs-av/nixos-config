
{ pkgs, ... }:

{
  # TPM2 automatic unlock for the encrypted ROOT filesystem
  boot.initrd.systemd.enable = true;

  boot.initrd.luks.devices."luks-e05ae5c6-86d5-4bbf-a9f2-dc97e38050e8" = {
    device = "/dev/disk/by-uuid/e05ae5c6-86d5-4bbf-a9f2-dc97e38050e8";

    crypttabExtraOpts = [
      "tpm2-device=auto"
    ];
  };
    # TPM2 automatic unlock for encrypted SWAP
  boot.initrd.luks.devices."luks-b7c3d97a-c824-4ec9-b16b-1b2646db98b6" = {
    device = "/dev/disk/by-uuid/b7c3d97a-c824-4ec9-b16b-1b2646db98b6";

    crypttabExtraOpts = [
      "tpm2-device=auto"
      "tpm2-pcrs=7"
    ];
  };

  # Fingerprint authentication
  services.fprintd.enable = true;

  # Allow fingerprint authentication for supported Polkit prompts
  security.pam.services.polkit-1.fprintAuth = true;

  # Keep sudo password authentication
  security.pam.services.sudo.fprintAuth = false;

  # Secure Boot management tool
  environment.systemPackages = [
    pkgs.sbctl
  ];
}

