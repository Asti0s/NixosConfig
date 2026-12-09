{
  inputs,
  config,
  ...
}: let
  hostConfig = {
    system.stateVersion = "27.05";
    nixpkgs.hostPlatform = "x86_64-linux";
    networking.hostName = "vm";

    users.users.asti0s = {
      isNormalUser = true;
      uid = 1000;
      extraGroups = [
        "wheel"
        "networkmanager"
      ];
      initialPassword = "changeme";
    };

    sops = {
      age.keyFile = "/var/lib/sops-nix/key";
      useSystemdActivation = true;
      defaultSopsFormat = "json";
      defaultSopsFile = ./secrets/secrets.json;
      secrets = {
        OPENROUTER_API_KEY.owner = "asti0s";
        TINYFISH_API_KEY.owner = "asti0s";
        EXA_API_KEY.owner = "asti0s";
      };
    };
  };
in {
  flake.nixosConfigurations.vm = inputs.nixpkgs.lib.nixosSystem {
    modules =
      (with config.flake.modules.nixos; [
        base
        nix-store-optimization
        swap
        zsh
        nvim
        pi
      ])
      ++ [
        inputs.sops-nix.nixosModules.sops
        hostConfig
      ];
  };
}
