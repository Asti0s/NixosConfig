require("conform").setup({
  formatters_by_ft = {
    lua = { "stylua" },
    rust = { "rustfmt" },
    nix = { "alejandra" },
    json = { "prettier" },
    jsonc = { "prettier" },
    python = { "ruff_organize_imports", "ruff_fix", "ruff_format" },
  },
  format_on_save = { lsp_format = "fallback", timeout_ms = 1000 },
})
