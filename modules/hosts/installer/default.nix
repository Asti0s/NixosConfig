{
  inputs,
  config,
  ...
}: let
  hostConfig = {
    nixpkgs.hostPlatform = "x86_64-linux";
    users.users.nixos.openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIEPIzhrZcsQ9K3WY+/Y7Tv0ovDLXyCDrTuJoUYagClb perso@infra"
    ];
  };
in {
  flake.nixosConfigurations.installer = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      config.flake.modules.nixos.base
      "${inputs.nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
      hostConfig
    ];
  };
}
