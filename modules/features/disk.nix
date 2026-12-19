{
  inputs,
  lib,
  ...
}: {
  den.aspects.disk = {
    settings = {
      device = lib.mkOption {
        type = lib.types.str;
        description = "Disk device, e.g. /dev/vda in the VM, /dev/disk/by-id/… on hardware";
      };
      imageSize = lib.mkOption {
        type = lib.types.str;
        default = "20G";
      };
    };

    os = {host, ...}: {
      imports = [inputs.disko.nixosModules.disko];

      disko.devices.disk.main = {
        type = "disk";
        device = host.settings.disk.device;
        imageSize = host.settings.disk.imageSize;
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
                mountOptions = ["umask=0077"];
              };
            };
            luks = {
              size = "100%";
              content = {
                type = "luks";
                name = "crypted";
                settings.allowDiscards = true;
                content = {
                  type = "btrfs";
                  extraArgs = ["-f"];
                  subvolumes = {
                    "@" = {
                      mountpoint = "/";
                      mountOptions = [
                        "compress=zstd"
                        "noatime"
                      ];
                    };
                    "@nix" = {
                      mountpoint = "/nix";
                      mountOptions = [
                        "compress=zstd"
                        "noatime"
                      ];
                    };
                  };
                };
              };
            };
          };
        };
      };
    };
  };
}
