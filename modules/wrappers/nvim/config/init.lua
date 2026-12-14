-- Wizardry to make startup faster
vim.loader.enable()

-- Core configuration
require("configs")
require("keymaps")
require("lsp")
require("autocmds")

-- Plugins
require("plugins.gitsigns")
require("plugins.guess-indent")
require("plugins.conform")
require("plugins.lint")
require("plugins.lualine")
require("plugins.mini-icons")
require("plugins.nvim-notify")
require("plugins.fidget")
require("plugins.fzf-lua")
require("plugins.treesitter")
require("plugins.treesitter-textobjects")
require("plugins.which-key")
require("plugins.theme")
