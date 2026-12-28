{
  den,
  lib,
  ...
}: {
  den = {
    hosts.x86_64-linux.vm = {
      users.asti0s = {};
      settings = {
        disk.device = "/dev/vda";
        secrets = {
          storageFolder = ./secrets;
          agePubKeyFile = ./age.pub;
        };
      };
    };

    aspects.vm = {
      includes = with den; [
        batteries.hostname
        aspects.disk.with-impermanence
        aspects.secrets.for-host
        aspects.nix-store-optimization
        aspects.nix-experimental-features
        aspects.nixpkgs-allow-unfree
        aspects.locale-fr
      ];

      nixos = {
        system.stateVersion = "27.05";

        boot.loader = {
          systemd-boot.enable = true;
          efi.canTouchEfiVariables = true;
        };

        virtualisation.vmVariantWithDisko.virtualisation = {
          graphics = false;
          qemu.forceAccel = true;
          memorySize = 8192;
          cores = 8;
        };
      };
    };
  };
}
