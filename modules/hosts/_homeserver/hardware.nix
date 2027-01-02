{
  config,
  lib,
  modulesPath,
  ...
}:
{
  # HP ProDesk 400 G3 DM
  imports = [
    # Redistributable firmware, needed by the USB WiFi adapter (rtw88)
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ahci"
    "nvme"
    "usbhid"
    "usb_storage"
    "sd_mod"
  ];

  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
