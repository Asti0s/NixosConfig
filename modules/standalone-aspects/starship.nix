{
  config,
  inputs,
  ...
}: let
  flakeConfig = config;
in {
  flake.wrappers.starship = {
    imports = [inputs.nix-wrapper-modules.wrapperModules.starship];
    preset = [
      "nerd-font-symbols"
    ];
  };

  flake.aspects.starship = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = [
        (flakeConfig.flake.wrappers.starship.wrap {inherit pkgs;})
      ];
    };
  };
}
