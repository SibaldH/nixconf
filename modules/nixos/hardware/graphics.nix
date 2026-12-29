{ ... }: {
  flake.nixosModules.hardware-graphics =
    { ... }:
    {
      hardware.graphics = {
        enable = true;
        enable32Bit = true;
      };
      hardware.cpu.amd.updateMicrocode = true;
      hardware.amdgpu.opencl.enable = true;
      hardware.enableRedistributableFirmware = true;
    };
}
