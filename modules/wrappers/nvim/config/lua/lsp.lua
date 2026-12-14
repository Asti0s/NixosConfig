vim.lsp.enable({ "lua_ls", "rust_analyzer", "nixd" })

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
