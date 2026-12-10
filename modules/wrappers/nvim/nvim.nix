{inputs, ...}: {
  flake.wrappers.nvim = {pkgs, ...}: {
    imports = [inputs.nix-wrapper-modules.wrapperModules.neovim];

    specs = {
      whichkey = {
        data = pkgs.vimPlugins.which-key-nvim;
        config = ''
          require("which-key").setup{
            delay = 0,
            icons = { mappings = vim.g.have_nerd_font },
            spec = {
              { "<leader>s", group = "[S]earch", mode = { "n", "v" } },
              { "<leader>t", group = "[T]oggle" },
              { "<leader>h", group = "[H]unk", mode = { "n", "v" } },
            },
          }
        '';
      };
      mini-icons = {
        data = pkgs.vimPlugins.mini-icons;
        config = ''
          if vim.g.have_nerd_font then
            require("mini.icons").setup()
            MiniIcons.mock_nvim_web_devicons()
          end
        '';
      };
      guess-ident = {
        data = pkgs.vimPlugins.guess-indent-nvim;
        config = ''
          require('guess-indent').setup {}
        '';
      };
      gitsigns = {
        data = pkgs.vimPlugins.gitsigns-nvim;
        config = ''
          local gitsigns = require("gitsigns")
          gitsigns.setup{
            current_line_blame_opts = {
              delay = 0,
            },

            on_attach = function(bufnr)
              vim.keymap.set('n', ']c', function()
                if vim.wo.diff then
                  vim.cmd.normal { ']c', bang = true }
                else
                  gitsigns.nav_hunk 'next'
                end
              end, { desc = "Jump to next git [c]hange" })

              vim.keymap.set('n', '[c', function()
                if vim.wo.diff then
                  vim.cmd.normal { '[c', bang = true }
                else
                  gitsigns.nav_hunk 'prev'
                end
              end, { desc = "Jump to previous git [c]hange"})

              --- Staging
              vim.keymap.set('n', '<leader>hs', gitsigns.stage_hunk, { desc = 'git [s]tage hunk', buf = bufnr })
              vim.keymap.set('v', '<leader>hs', function() gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' } end, { desc = 'git [s]tage hunk', buf = bufnr })
              vim.keymap.set('n', '<leader>hS', gitsigns.stage_buffer, { desc = 'git [S]tage buffer', buf = bufnr })

              --- Reset
              vim.keymap.set('n', '<leader>hr', gitsigns.reset_hunk, { desc = 'git [r]eset hunk', buf = bufnr })
              vim.keymap.set('v', '<leader>hr', function() gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' } end, { desc = 'git [r]eset hunk', buf = bufnr })
              vim.keymap.set('n', '<leader>hR', gitsigns.reset_buffer, { desc = 'git [R]eset buffer', buf = bufnr })

              --- Blame
              vim.keymap.set('n', '<leader>hb', function() gitsigns.blame_line { full = true } end, { desc = 'git [b]lame line', buf = bufnr })
              vim.keymap.set('n', '<leader>tb', gitsigns.toggle_current_line_blame, { desc = '[T]oggle git show [b]lame line', buf = bufnr })

              --- Diff
              vim.keymap.set('n', '<leader>hd', gitsigns.diffthis, { desc = 'git [d]iff against index', buf = bufnr })
              vim.keymap.set('n', '<leader>tw', gitsigns.toggle_word_diff, { desc = '[T]oggle git intra-line [w]ord diff', buf = bufnr })

              --- Preview
              vim.keymap.set('n', '<leader>hp', gitsigns.preview_hunk, { desc = 'git [p]review hunk', buf = bufnr })
            end
          }
        '';
      };
      lualine = {
        data = pkgs.vimPlugins.lualine-nvim;
        config = ''
          require("lualine").setup{
            options = {
              icons_enabled = vim.g.have_nerd_font,
            }
          }
        '';
      };
    };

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
