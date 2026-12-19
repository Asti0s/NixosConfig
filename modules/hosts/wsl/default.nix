{den, ...}: {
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

      wsl = {
        system.stateVersion = "27.05";
      };
    };
  };
}
