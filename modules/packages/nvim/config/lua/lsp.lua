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

    -- Add completions
    if client and client:supports_method("textDocument/completion", args.buf) then
      vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
    end

    -- Add inlay hints
    if client and client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
    end
  end,
})

--------------------------------
-- Python
--------------------------------

vim.lsp.config("ruff", {
  init_options = {
    settings = {
      lint = { enable = true },
      organizeImports = true,
    },
  },
})

vim.lsp.enable({ "ruff", "ty" })

--------------------------------
-- Nix
--------------------------------

vim.lsp.config("nil_ls", {
  cmd = { "nil" },
  filetypes = { "nix" },
  root_markers = { "flake.nix", ".git" },
  on_attach = function(client)
    client.server_capabilities.completionProvider = nil
    client.server_capabilities.documentFormattingProvider = false
  end,
})

vim.lsp.config("nixd", {
  cmd = { "nixd" },
  filetypes = { "nix" },
  root_markers = { "flake.nix", ".git" },
  on_attach = function(client)
    client.server_capabilities.codeActionProvider = nil
    client.server_capabilities.definitionProvider = false
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.hoverProvider = false
    client.server_capabilities.renameProvider = false
    client.server_capabilities.referencesProvider = false
    client.handlers["textDocument/publishDiagnostics"] = function() end
  end,
})

vim.lsp.enable({ "nixd", "nil_ls" })

--------------------------------
-- JSON
--------------------------------

vim.lsp.config("jsonls", {
  settings = {
    json = {
      validate = { enable = true },
    },
  },
})

vim.lsp.enable("jsonls")

--------------------------------
-- Lua
--------------------------------

vim.lsp.config("lua_ls", {
  on_init = function(client)
    if client.workspace_folders then
      local path = client.workspace_folders[1].name
      if
        path ~= vim.fn.stdpath("config")
        and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
      then
        return
      end
    end

    client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings, {
      runtime = {
        version = "LuaJIT",
        path = { "lua/?.lua", "lua/?/init.lua" },
      },
      diagnostics = { globals = { "vim" } },
      workspace = {
        checkThirdParty = false,
        library = {
          vim.env.VIMRUNTIME,
          vim.api.nvim_get_runtime_file("lua/lspconfig", false)[1],
        },
      },
      telemetry = { enable = false },
    })
  end,
})

vim.lsp.enable("lua_ls")

--------------------------------
-- Rust
--------------------------------

vim.lsp.config("rust_analyzer", {
  settings = {
    ["rust-analyzer"] = {
      check = { command = "clippy", workspace = false },
      cargo = { features = "all" },
      inlayHints = {
        bindingModeHints = { enable = true },
        closureReturnTypeHints = { enable = "with_block" },
      },
    },
  },
})

vim.lsp.enable("rust_analyzer")
