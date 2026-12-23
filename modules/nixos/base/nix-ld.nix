{ ... }:
{
  flake.nixosModules.base-nix-ld =
    { pkgs, ... }:
    {
      # Lets prebuilt (non-Nix) binaries run, e.g. Python wheels that
      # OrcaSlicer's plugin system downloads from PyPI via uv.
      programs.nix-ld = {
        enable = true;
        libraries = with pkgs; [
          stdenv.cc.cc.lib # libstdc++, libgcc_s
          zlib
          openssl
          glib
          libGL
        ];
      };
    };
}
