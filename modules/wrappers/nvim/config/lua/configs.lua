-- Globals
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.no_plugin_maps = true
vim.g.have_nerd_font = true

-- Appearance
vim.o.termguicolors = true
vim.o.number = true
vim.o.relativenumber = true
vim.o.cursorline = true
vim.o.signcolumn = "yes"
vim.o.winborder = "rounded"
vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Editing
vim.o.expandtab = true
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.softtabstop = 4
vim.o.breakindent = true
vim.o.clipboard = "unnamedplus" -- Share systel clipboard
vim.o.undofile = true
vim.o.confirm = true
vim.o.mouse = "a"
vim.o.autocomplete = true
vim.o.completeopt = "menuone,noselect,fuzzy,popup"
vim.o.complete = ".,w,b,u,t,o"

-- Search
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.inccommand = "split"

-- Layout
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.scrolloff = 10

-- Performance
vim.o.updatetime = 250 -- Faster CursorHold (diagnostics, reference highlights)

-- Diagnostics
vim.diagnostic.config({
  update_in_insert = false,
  severity_sort = true,
  float = { source = "if_many" },
  underline = true,
  virtual_text = false,
  virtual_lines = true,
})

-- Curly underlines for every severity
for _, sev in ipairs({ "Error", "Warn", "Info", "Hint", "Ok" }) do
  vim.cmd(("hi DiagnosticUnderline%s gui=undercurl"):format(sev))
end
