vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    local buf, filetype = args.buf, args.match
    local language = vim.treesitter.language.get_lang(filetype)

    if not language then
      return
    end
    if not vim.api.nvim_buf_is_valid(buf) then
      return
    end
    if not vim.treesitter.language.add(language) then
      return
    end

    vim.treesitter.start(buf, language)

    local has_indent_query = vim.treesitter.query.get(language, "indents") ~= nil
    if has_indent_query then
      vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

require("nvim-treesitter-textobjects").setup({
  select = {
    lookahead = true,
    selection_modes = {
      ["@function.outer"] = "V",
      ["@class.outer"] = "V",
      ["@conditional.outer"] = "V",
      ["@loop.outer"] = "V",
      ["@comment.outer"] = "V",
    },
  },
  move = { set_jumps = true },
})

local sel = require("nvim-treesitter-textobjects.select")
local mv = require("nvim-treesitter-textobjects.move")
local map = vim.keymap.set
local xo = { "x", "o" }
local nxo = { "n", "x", "o" }

-- select
map(xo, "af", function()
  sel.select_textobject("@function.outer", "textobjects")
end, { desc = "outer [f]unction" })

map(xo, "if", function()
  sel.select_textobject("@function.inner", "textobjects")
end, { desc = "inner [f]unction" })

map(xo, "ac", function()
  sel.select_textobject("@class.outer", "textobjects")
end, { desc = "outer [c]lass" })

map(xo, "ic", function()
  sel.select_textobject("@class.inner", "textobjects")
end, { desc = "inner [c]lass" })

map(xo, "aa", function()
  sel.select_textobject("@parameter.outer", "textobjects")
end, { desc = "outer [a]rgument" })

map(xo, "ia", function()
  sel.select_textobject("@parameter.inner", "textobjects")
end, { desc = "inner [a]rgument" })

map(xo, "al", function()
  sel.select_textobject("@loop.outer", "textobjects")
end, { desc = "outer [l]oop" })

map(xo, "il", function()
  sel.select_textobject("@loop.inner", "textobjects")
end, { desc = "inner [l]oop" })

-- move
map(nxo, "]]", function()
  mv.goto_next_start("@function.outer", "textobjects")
end, { desc = "next function [s]tart" })

map(nxo, "[[", function()
  mv.goto_previous_start("@function.outer", "textobjects")
end, { desc = "prev function [s]tart" })

map(nxo, "][", function()
  mv.goto_next_end("@function.outer", "textobjects")
end, { desc = "next function [e]nd" })

map(nxo, "[]", function()
  mv.goto_previous_end("@function.outer", "textobjects")
end, { desc = "prev function [e]nd" })
