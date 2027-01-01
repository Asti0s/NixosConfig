{den, ...}: {
  den = {
    hosts.x86_64-linux.vm = {
      users.asti0s = {};
      settings.disk.device = "/dev/vda";
    };

    aspects.vm = {
      includes = with den; [
        batteries.hostname
        aspects.core
        aspects.locale-fr
        aspects.disk.with-impermanence
      ];

      nixos = {
        system.stateVersion = "27.05";

        boot.loader = {
          systemd-boot.enable = true;
          efi.canTouchEfiVariables = true;
        };

        systemd.services.NetworkManager-wait-online.enable = false;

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
