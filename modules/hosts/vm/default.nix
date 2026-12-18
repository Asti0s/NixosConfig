{den, inputs, lib, ...}: {
  den = {
    hosts.x86_64-linux.vm.users.asti0s.classes = ["hjem"];

    aspects.vm = {
      includes = [den.batteries.hostname];

      nixos = {
        imports = [inputs.nix-secrets.nixosModules.default];

        system.stateVersion = "27.05";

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
