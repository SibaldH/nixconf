{ ... }:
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
  };
}
