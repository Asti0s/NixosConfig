local tb = require("telescope.builtin")

vim.keymap.set("n", "<leader>ff", tb.find_files, { desc = "[f]iles" })
vim.keymap.set("n", "<leader>fg", tb.live_grep, { desc = "[g]rep" })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local buf = event.buf

    vim.keymap.set("n", "grr", tb.lsp_references, { buf = buf, desc = "[g]oto [r]eferences" })
    vim.keymap.set("n", "gri", tb.lsp_implementations, { buf = buf, desc = "[g]oto [i]mplementation" })
    vim.keymap.set("n", "grd", tb.lsp_definitions, { buf = buf, desc = "[g]oto [d]efinition" })
    vim.keymap.set("n", "gO", tb.lsp_document_symbols, { buf = buf, desc = "Open Document Symbols" })
    vim.keymap.set("n", "grt", tb.lsp_type_definitions, { buf = buf, desc = "[g]oto [t]ype Definition" })
  end,
})

vim.keymap.set("n", "<leader>/", function()
  tb.current_buffer_fuzzy_find(require("telescope.themes").get_dropdown({
    winblend = 10,
    previewer = false,
  }))
end, { desc = "[/]" })

require("telescope").setup({
  extensions = {
    ["ui-select"] = { require("telescope.themes").get_dropdown() },
  },
})

require("telescope").load_extension("fzf")
require("telescope").load_extension("ui-select")
