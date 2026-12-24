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

  users.users.${config.nixconf.user}.openssh.authorizedKeys.keys = [
    "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIGjeuKwziaxBWqm61zq8AVscZVR1PjC31I3KH5+bkzmiAAAABHNzaDo= sibald.hulselmans@protonmail.com"
    "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIBSijHOhlukmFBWE9C+QC/uoqi/lK94ET3InHM3ekp7YAAAABHNzaDo= yubikey-green-github"
  ];

  nixconf = {
    user = "jay";
    hostName = "homeserver";
    tailnet = "tail928606.ts.net";
    domain = "a-cote.be";
  };
}
