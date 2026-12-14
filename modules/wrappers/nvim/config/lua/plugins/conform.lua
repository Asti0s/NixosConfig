require("conform").setup({
  formatters_by_ft = {
    lua = { "stylua" },
    rust = { "rustfmt" },
    nix = { "alejandra" },
  },
  format_on_save = { lsp_format = "fallback" },
})
