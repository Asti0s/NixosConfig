vim.lsp.enable({ "lua_ls", "rust_analyzer", "nixd" })

require("conform").setup({
  formatters_by_ft = {
    lua = { "stylua" },
    rust = { "rustfmt" },
    nix = { "alejandra" },
  },
  format_on_save = { lsp_format = "fallback" },
})

require("lint").linters_by_ft = {
  nix = { "statix", "deadnix" },
}

local flake = "/home/asti0s/NixosConfig"
vim.lsp.config("nixd", {
  root_markers = { "flake.nix", ".git" },
  settings = {
    nixd = {
      nixpkgs = { expr = ("import (builtins.getFlake %q).inputs.nixpkgs { }"):format(flake) },
      formatting = { command = { "alejandra" } },
    },
  },
})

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

    client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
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
      format = { enable = false },
    })
  end,
})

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

local hl_group = vim.api.nvim_create_augroup("lsp-highlight", { clear = true })
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    local nmap = function(keys, func, desc)
      vim.keymap.set("n", keys, func, { buf = args.buf, desc = desc })
    end

    if client and client:supports_method("textDocument/definition", args.buf) then
      nmap("gd", vim.lsp.buf.definition, "[g]oto [d]efinition")
    end
    if client and client:supports_method("textDocument/declaration", args.buf) then
      nmap("gD", vim.lsp.buf.declaration, "[g]oto [D]eclaration")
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

vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost" }, {
  callback = function()
    require("lint").try_lint()
  end,
})
