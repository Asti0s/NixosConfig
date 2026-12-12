-- A huge thanks to kickstart.nvim for the amazing documentation
-- https://github.com/nvim-lua/kickstart.nvim

-- Basic nvim options
do
  -- Wizardry to make startup faster
  vim.loader.enable()

  -- Leader key
  vim.g.mapleader = " "
  vim.g.maplocalleader = " "

  -- Skip bundled ftplugin keymaps
  vim.g.no_plugin_maps = true

  -- I wont explain that
  vim.g.have_nerd_font = true

  -- Force wrapped lines to keep the same indent
  vim.o.breakindent = true

  -- Line numbers
  vim.o.number = true
  vim.o.relativenumber = true

  -- Enable mouse in all modes
  vim.o.mouse = "a"

  -- Needed for `sp`/guisp colors (diagnostic undercurls, etc.) to be sent
  vim.o.termguicolors = true

  -- Make clipboard shared between ov and nvim
  vim.o.clipboard = "unnamedplus"

  -- Enable unro & redo after closing a file
  vim.o.undofile = true

  -- Makes cursor hold faster
  vim.o.updatetime = 250

  -- Makes search case insensitive
  vim.o.ignorecase = true
  -- Makes search case sensitive only when an uppercase is added
  vim.o.smartcase = true

  -- Makes the gutter always visible
  vim.o.signcolumn = "yes"

  -- Why do i even have to specify that behavior !!
  vim.o.splitright = true
  vim.o.splitbelow = true

  -- Makes spaces, tabs and NBSP visibles
  vim.o.list = true
  vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

  -- Live preview of substitutions
  vim.o.inccommand = "split"

  -- Highlights the line the cursor is on
  vim.o.cursorline = true

  -- Minimal number of lines to keep visible above and bellow the cursor
  vim.o.scrolloff = 10

  -- Asks before discarding unsave buffers instead of failing
  vim.o.confirm = true

  -- Makes the borders rounded:
  vim.o.winborder = "rounded"
end

-- Keymaps and autocmds
do
  -- Clear highlight on search when pressing <Esc>
  -- Why do i even have to configure that -_-
  vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

  -- Toggle inlay hints
  vim.keymap.set("n", "<leader>th", function()
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
  end, { desc = "[t]oggle inlay [h]ints" })

  vim.diagnostic.config({
    update_in_insert = false,
    severity_sort = true,
    float = { source = "if_many" },
    underline = true,

    -- Text shows up underneath the line
    virtual_text = false,
    virtual_lines = true,
  })

  -- Force diagnostic underline to be curly
  for _, sev in ipairs({ "Error", "Warn", "Info", "Hint", "Ok" }) do
    vim.cmd(("hi DiagnosticUnderline%s gui=undercurl"):format(sev))
  end

  -- CTRL+<hjkl> to navigate between windows
  vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
  vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
  vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
  vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })
end
