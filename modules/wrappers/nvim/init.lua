-- A huge thanks to kickstart.nvim for the amazing documentation
-- https://github.com/nvim-lua/kickstart.nvim

-- Basic nvim options
do
        -- Wizardry to make startup faster
        vim.loader.enable()

        -- Leader key
        vim.g.mapleader = " "
        vim.g.maplocalleader = " "

        -- I wont explain that
        vim.g.have_nerd_font = true

        -- Force wrapped lines to keep the same indent
        vim.o.breakindent = true

        -- Line numbers
        vim.o.number = true
        vim.o.relativenumber = true

        -- Enable mouse in all modes
        vim.o.mouse = "a"

        -- Needed for `sp`/guisp colors (diagnostic undercurls, etc.) to be sent
        vim.o.termguicolors = true

        -- Make clipboard shared between ov and nvim
        vim.schedule(function()
                vim.o.clipboard = "unnamedplus"
        end)

        -- Enable unro & redo after closing a file
        vim.o.undofile = true

        -- Makes search case insensitive
        vim.o.ignorecase = true
        -- Makes search case sensitive only when an uppercase is added
        vim.o.smartcase = true

        -- Makes the gutter always visible
        vim.o.signcolumn = "yes"

        -- Why do i even have to specify that behavior !!
        vim.o.splitright = true
        vim.o.splitbelow = true

        -- Makes spaces, tabs and NBSP visibles
        vim.o.list = true
        vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

        -- Live preview of substitutions
        vim.o.inccommand = "split"

        -- Highlights the line the cursor is on
        vim.o.cursorline = true

        -- Minimal number of lines to keep visible above and bellow the cursor
        vim.o.scrolloff = 10

        -- Asks before discarding unsave buffers instead of failing
        vim.o.confirm = true
end

-- Keymaps and autocmds
do
        -- Clear highlight on search when pressing <Esc>
        -- Why do i even have to configure that -_-
        vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

        vim.diagnostic.config({
                update_in_insert = true,
                severity_sort = true,
                float = { source = "if_many" },
                underline = true,

                -- Text shows up underneath the line
                virtual_text = false,
                virtual_lines = true,

                -- Auto open the float while jumping
                jump = {
                        on_jump = function(_, bufnr)
                                vim.diagnostic.open_float({
                                        bufnr = bufnr,
                                        scope = "cursor",
                                        focus = false,
                                })
                        end,
                },
        })

        -- Force diagnostic underline to be curly
        for _, sev in ipairs({ "Error", "Warn", "Info", "Hint", "Ok" }) do
                vim.cmd(("hi DiagnosticUnderline%s gui=undercurl"):format(sev))
        end

        -- Open quickfix list
        vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Open diagnostic [Q]uickfix list" })

        -- CTRL+<hjkl> to navigate between windows
        vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
        vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
        vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
        vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })
end
