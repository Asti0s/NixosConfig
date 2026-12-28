{
  den,
  inputs,
  lib,
  ...
}: {
  den.schema.aspect.options.with-impermanence = lib.mkOption {
    type = lib.types.attrs;
    default = {};
  };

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

    with-impermanence = {
      includes = [
        (den.batteries.user-attributes {
          attributes = [
            "preserveHome"
            "preserve"
          ];
        })
      ];

      preserve.directories = [
        "/etc/nixos"
        "/var/log"
        "/var/lib/systemd"
      ];

      os = {
        host,
        preserve,
        preserveHome,
        lib,
        ...
      }: {
        imports = [
          inputs.disko.nixosModules.disko
          inputs.preservation.nixosModules.default
        ];

        fileSystems = {
          "/nix".neededForBoot = true;
          "/persistent".neededForBoot = true;
        };

        disko.devices = {
          nodev = {
            "/" = {
              fsType = "tmpfs";
              mountOptions = [
                "size=25%"
                "mode=755"
              ];
            };
          };

          disk.main = {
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
                    passwordFile = "${./luks-password.txt}";
                    settings.allowDiscards = true;
                    content = {
                      type = "btrfs";
                      extraArgs = ["-f"];
                      subvolumes = {
                        "/persistent" = {
                          mountpoint = "/persistent";
                          mountOptions = [
                            "subvol=persistent"
                            "compress=zstd"
                            "noatime"
                          ];
                        };
                        "/nix" = {
                          mountpoint = "/nix";
                          mountOptions = [
                            "subvol=nix"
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

        preservation = {
          enable = true;

          preserveAt."/persistent" = {
            directories = lib.unique (
              [
                {
                  directory = "/var/lib/nixos";
                  inInitrd = true;
                }
              ]
              ++ lib.concatMap (entry: entry.directories) preserve
            );
            files = lib.unique (
              [
                {
                  file = "/etc/machine-id";
                  inInitrd = true;
                }
              ]
              ++ lib.concatMap (entry: entry.files) preserve
            );

            users = lib.mapAttrs (_login: entries: {
              directories = lib.unique (lib.concatMap (entry: entry.directories) entries);
              files = lib.unique (lib.concatMap (entry: entry.files) entries);
            }) (lib.groupBy (entry: entry.login) preserveHome);
          };
        };
      };
    };
  };
}
