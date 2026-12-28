local wk = require("which-key")

wk.setup({
  delay = 0,
  icons = { mappings = vim.g.have_nerd_font },
})

wk.add({
  { "<leader>t", group = "[t]oggle" },
  { "<leader>h", group = "[h]unk", mode = { "n", "v" } },
  { "<leader>f", group = "[f]ind" },
  { "gr", group = "LSP", mode = { "n", "x" } },
})
