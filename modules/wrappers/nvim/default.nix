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
      };
      lualine = {
        data = pkgs.vimPlugins.lualine-nvim;
      };
      notifications = {
        data = with pkgs.vimPlugins; [
          fidget-nvim
          nvim-notify
        ];
      };
      treesitter = {
        data = with pkgs.vimPlugins; [
          (nvim-treesitter.withPlugins (
            p:
              with p; [
                # Code
                c
                cpp
                rust
                lua
                python
                bash
                nix
                javascript
                typescript
                tsx
                html
                css
                scss
                sql
                prisma
                glsl
                hlsl
                slang
                asm
                solidity

                # Build tools & editor config
                vim
                make
                just
                dockerfile
                cmake

                # Data formats
                json
                json5
                csv
                toml
                xml
                yaml

                # Meta, version control & doc
                regex
                comment
                printf
                diff
                gitignore
                markdown
                markdown_inline
                mermaid
                latex
              ]
          ))
          nvim-treesitter-textobjects
        ];
      };
      theme = {
        data = with pkgs.vimPlugins; [gruvbox-nvim];
      };
      fzf-lua = {
        data = pkgs.vimPlugins.fzf-lua;
        runtimePkgs = with pkgs; [
          fzf
          ripgrep
          fd
          bat
        ];
      };
      languages = {
        data = with pkgs.vimPlugins; [
          nvim-lspconfig
          conform-nvim
          nvim-lint
        ];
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
          nil
          alejandra
          statix
          deadnix
          # JSON
          vscode-json-languageserver
          prettier
          # Python
          ruff
          ty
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
