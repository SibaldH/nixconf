{ pkgs, ... }: {
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;

    loader.systemd-boot.enable = true;
    loader.efi.efiSysMountPoint = "/boot";
    loader.efi.canTouchEfiVariables = true;
    loader.systemd-boot.configurationLimit = 10;
  };

  # nixos-hardware's Framework module enables this by default; fingerprint login isn't wanted.
  services.fprintd.enable = false;

  # Compressed swap in RAM, used before the disk swap partition (higher priority).
  zramSwap = {
    enable = true;
    memoryPercent = 25;
  };

  services.journald.settings.Journal.SystemMaxUse = "500M";

  sops.defaultSopsFile = ../../../secrets/laptop.yaml;

  nixconf = {
    user = "jay";
    fullName = "Sibald Hulsemlans";
    gitName = "SibaldH";
    email = "sibald.hulselmans@protonmail.com";
    hostName = "laptop";
  };

}
