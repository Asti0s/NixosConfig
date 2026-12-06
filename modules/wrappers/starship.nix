{ inputs, ... }: {
  flake.wrappers.starship = {
    imports = [ inputs.nix-wrapper-modules.wrapperModules.starship ];
    preset = [
      "nerd-font-symbols"
    ];
  };
}
