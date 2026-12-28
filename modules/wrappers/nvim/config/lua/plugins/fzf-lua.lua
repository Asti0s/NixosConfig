local fzf = require("fzf-lua")

fzf.setup({
  previewers = { bat = { command = "bat", args = "--color=always --style=numbers,changes --theme gruvbox-dark" } },
  winopts = { preview = { default = "bat" } },
})
fzf.register_ui_select()

vim.keymap.set("n", "<leader>ff", fzf.files, { desc = "[f]iles" })
vim.keymap.set("n", "<leader>fg", fzf.live_grep, { desc = "[g]rep" })
vim.keymap.set("n", "<leader>fb", fzf.buffers, { desc = "[b]uffers" })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local buf = event.buf

    vim.keymap.set("n", "grr", fzf.lsp_references, { buf = buf, desc = "[g]oto [r]eferences" })
    vim.keymap.set("n", "gri", fzf.lsp_implementations, { buf = buf, desc = "[g]oto [i]mplementation" })
    vim.keymap.set("n", "grd", fzf.lsp_definitions, { buf = buf, desc = "[g]oto [d]efinition" })
    vim.keymap.set("n", "gO", fzf.lsp_document_symbols, { buf = buf, desc = "Open Document Symbols" })
    vim.keymap.set("n", "grt", fzf.lsp_typedefs, { buf = buf, desc = "[g]oto [t]ype Definition" })
  end,
})
