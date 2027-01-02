{ config, ... }:
{
  # Boots under both BIOS and UEFI; disko fills in the GRUB device
  # from the EF02 partition in disko.nix.
  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    efiInstallAsRemovable = true;
  };

  services.qemuGuest.enable = true;

  sops.defaultSopsFile = ../../../secrets/testserver.yaml;

  nixconf = {
    user = "jay";
    hostName = "testserver";
    tailnet = "tail928606.ts.net";
    domain = "a-cote.be";

    # Setting this replaces the default, so keep the YubiKeys in the list.
    sftpKeys = config.nixconf.sshKeys ++ [
      # FileZilla can't use the YubiKeys, so it has its own key.
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM1EIa3/qmLUiWqWob4i72rbTNhkXWM7PR1rJzVko938 filezilla"
    ];
  };
}
