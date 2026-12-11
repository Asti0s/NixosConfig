local treesitter = require("nvim-treesitter")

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
