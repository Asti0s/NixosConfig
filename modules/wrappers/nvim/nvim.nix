{inputs, ...}: {
  flake.wrappers.nvim = {
    pkgs,
    options,
    config,
    ...
  }: {
    imports = [inputs.nix-wrapper-modules.wrapperModules.neovim];

    specMods = {
      options.runtimePkgs =
        options.runtimePkgs
        // {
          description = "runtimepkgs for specs";
        };
    };
    runtimePkgs = config.specCollect (acc: v: acc ++ (v.runtimePkgs or [])) [];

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
        runtimePkgs = with pkgs; [gitMinimal];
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
      theme = {
        data = with pkgs.vimPlugins; [gruvbox-nvim];
      };
      fzf-lua = {
        data = pkgs.vimPlugins.fzf-lua;
        runtimePkgs = with pkgs; [fzf ripgrep fd bat];
      };
      languages = {
        data = with pkgs.vimPlugins; [nvim-lspconfig conform-nvim nvim-lint];
        runtimePkgs = with pkgs; [
          # Lua
          lua-language-server
          stylua
          # Rust
          rust-analyzer
          cargo
          clippy
          rustfmt
          rustc
          # Nix
          nixd
          alejandra
          statix
          deadnix
          # JSON
          vscode-json-languageserver
          prettier
        ];
      };
    };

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
