{
  disko.devices.disk.main = {
    # Everything on this disk is erased during installation.
    device = "/dev/disk/by-id/nvme-Sandisk_Optimus_GX_7100_500GB_26430T800482";
    type = "disk";

    content = {
      type = "gpt";

      partitions = {
        ESP = {
          size = "1G";
          type = "EF00";

          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };

        swap = {
          size = "8G";
          content.type = "swap";
        };

        root = {
          size = "100%";

          content = {
            type = "btrfs";

            subvolumes =
              let
                mountOptions = [
                  "compress=zstd"
                  "noatime"
                ];
              in
              {
                "@" = {
                  mountpoint = "/";
                  inherit mountOptions;
                };
                "@home" = {
                  mountpoint = "/home";
                  inherit mountOptions;
                };
                "@nix" = {
                  mountpoint = "/nix";
                  inherit mountOptions;
                };
              };
          };
        };
      };
    };
  };
}
