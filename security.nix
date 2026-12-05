
{ config, pkgs, ... }:

{
  # TPM2 automatic unlock for encrypted ROOT filesystem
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

  # Fingerprint daemon enabled, but not globally injected into every PAM service.
  services.fprintd = {
    enable = true;
    enablePam = false;
  };

  security.pam.services = {
    # DMS Greeter uses greetd -> login PAM.
    login = {
      fprintAuth = true;

      # Password before fingerprint.
      rules.auth.fprintd.order =
        config.security.pam.services.login.rules.auth.unix.order + 10;
    };

    # Polkit authentication.
    "polkit-1" = {
      fprintAuth = true;

      # Password before fingerprint.
      rules.auth.fprintd.order =
        config.security.pam.services."polkit-1".rules.auth.unix.order + 10;
    };

    # Sudo: password only.
    sudo.fprintAuth = false;
  };

  # Secure Boot management tool
  environment.systemPackages = [
    pkgs.sbctl
  ];
}
