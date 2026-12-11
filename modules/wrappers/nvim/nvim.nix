{inputs, ...}: {
  flake.wrappers.nvim = {pkgs, ...}: {
    imports = [inputs.nix-wrapper-modules.wrapperModules.neovim];

    specs = {
      whichkey = {
        data = pkgs.vimPlugins.which-key-nvim;
      };
      mini-icons = {
        data = pkgs.vimPlugins.mini-icons;
      };
      guess-ident = {
        data = pkgs.vimPlugins.guess-indent-nvim;
      };
      gitsigns = {
        data = pkgs.vimPlugins.gitsigns-nvim;
      };
      lualine = {
        data = pkgs.vimPlugins.lualine-nvim;
      };
      notifications = {
        data = with pkgs.vimPlugins; [fidget-nvim nvim-notify];
      };
      treesitter = {
        data = with pkgs.vimPlugins; [nvim-treesitter.withAllGrammars nvim-treesitter-textobjects];
      };
    };

    runtimePkgs = with pkgs; [gitMinimal];

    hosts = {
      python3.nvim-host.enable = false;
      node.nvim-host.enable = false;
      ruby.nvim-host.enable = false;
    };

    settings = {
      config_directory = ./config;

      aliases = [
        "v"
        "vi"
        "vim"
      ];
    };
  };
}
