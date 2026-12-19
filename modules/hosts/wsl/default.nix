{
  den,
  inputs,
  ...
}: {
  den = {
    hosts.x86_64-linux.wsl = {
      users.jeune_cadre_dynamique.classes = ["hjem"];
      wsl.enable = true;
    };

    aspects.wsl = {
      includes = with den; [
        batteries.hostname
        aspects.nix-store-optimization
        aspects.nix-experimental-features
        aspects.nixpkgs-allow-unfree
        aspects.locale-fr
      ];

      nixos = {
        imports = with inputs; [
          nixos-wsl.nixosModules.default
          nix-secrets.nixosModules.default
        ];

        system.stateVersion = "27.05";
      };
    };
  };
}
