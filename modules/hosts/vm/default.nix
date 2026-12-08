{
  inputs,
  config,
  ...
}: let
  hostConfig = {config, ...}: {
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

    imports = [inputs.self.wrappers.pi.install];

    wrappers.pi = {
      enable = true;
      openrouterApiKeyFile = config.sops.secrets.OPENROUTER_API_KEY.path;
      tinyfishApiKeyFile = config.sops.secrets.TINYFISH_API_KEY.path;
      exaApiKeyFile = config.sops.secrets.EXA_API_KEY.path;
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
      ])
      ++ [
        inputs.sops-nix.nixosModules.sops
        hostConfig
      ];
  };
}
