{ pkgs, ... }:

{
  # TPM2 automatic unlock for the encrypted ROOT filesystem
  boot.initrd.systemd.enable = true;

  boot.initrd.luks.devices."luks-a2c2e4bb-3fcc-48ff-bada-e0033ccb347c" = {
    device = "/dev/disk/by-uuid/a2c2e4bb-3fcc-48ff-bada-e0033ccb347c";

    crypttabExtraOpts = [
      "tpm2-device=auto"
      "tpm2-pcrs=7"
    ];
  };

  # TPM2 automatic unlock for encrypted SWAP
  boot.initrd.luks.devices."luks-0caa9d90-6631-4746-8d4d-cb967fbe2814" = {
    device = "/dev/disk/by-uuid/0caa9d90-6631-4746-8d4d-cb967fbe2814";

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

