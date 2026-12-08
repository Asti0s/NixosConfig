{inputs, ...}: {
  flake.wrappers.nvim = {
    imports = [inputs.nix-wrapper-modules.wrapperModules.neovim];

    settings = {
      config_directory = ./.;

      aliases = [
        "v"
        "vi"
        "vim"
      ];
    };
  };
}
