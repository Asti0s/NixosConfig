local hl_group = vim.api.nvim_create_augroup("lsp-highlight", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    local nmap = function(keys, func, desc)
      vim.keymap.set("n", keys, func, { buf = args.buf, desc = desc })
    end

    -- Keybinds
    if client and client:supports_method("textDocument/definition", args.buf) then
      nmap("gd", vim.lsp.buf.definition, "[g]oto [d]efinition")
    end
    if client and client:supports_method("textDocument/declaration", args.buf) then
      nmap("gD", vim.lsp.buf.declaration, "[g]oto [D]eclaration")
    end

    -- Add inlay hints
    if client and client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
    end

    -- Highlight references of the word the cursor is on
    if client and client:supports_method("textDocument/documentHighlight", args.buf) then
      vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
        buf = args.buf,
        group = hl_group,
        callback = vim.lsp.buf.document_highlight,
      })

      vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
        buf = args.buf,
        group = hl_group,
        callback = vim.lsp.buf.clear_references,
      })

      vim.api.nvim_create_autocmd("LspDetach", {
        buf = args.buf,
        group = hl_group,
        callback = function(args2)
          vim.lsp.util.buf_clear_references(args2.buf)
          vim.api.nvim_clear_autocmds({ group = hl_group, buf = args2.buf })
        end,
      })
    end
  end,
})
