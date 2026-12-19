{
  den,
  inputs,
  lib,
  ...
}: {
  den = {
    hosts.x86_64-linux.vm.users.asti0s.classes = ["hjem"];

    aspects.vm = {
      includes = with den; [
        batteries.hostname
        aspects.nix-store-optimization
        aspects.nix-experimental-features
        aspects.nixpkgs-allow-unfree
        aspects.locale-fr
      ];

      nixos = {
        imports = [inputs.nix-secrets.nixosModules.default];

        system.stateVersion = "27.05";

        virtualisation.vmVariant.virtualisation = {
          graphics = false;
          qemu.forceAccel = true;
          memorySize = 9192;
          cores = 8;
          diskSize = 20480;
        };

        security.nix-secrets = {
          enable = true;
          storage = ./secrets;
          identityPaths = ["/var/lib/sops-nix/key"];
          recipientAliases.vm = lib.trim (builtins.readFile ./age.pub);
          defaultRecipients = ["vm"];
        };
      };
    };
  };
}
