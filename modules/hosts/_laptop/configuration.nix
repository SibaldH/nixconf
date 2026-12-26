{ config, pkgs, ... }: {
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;

    loader.systemd-boot.enable = true;
    loader.efi.efiSysMountPoint = "/boot";
    loader.efi.canTouchEfiVariables = true;
  };

  users.users.${config.nixconf.user}.openssh.authorizedKeys.keys = [
    "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIGjeuKwziaxBWqm61zq8AVscZVR1PjC31I3KH5+bkzmiAAAABHNzaDo= sibald.hulselmans@protonmail.com"
    "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIBSijHOhlukmFBWE9C+QC/uoqi/lK94ET3InHM3ekp7YAAAABHNzaDo= yubikey-green-github"
  ];

  nixconf = {
    user = "jay";
    fullName = "Sibald Hulsemlans";
    email = "sibald.hulselmans@protonmail.com";
    hostName = "laptop";
  };

}
