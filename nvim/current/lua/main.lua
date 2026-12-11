-- # NVim Settings
-- ## Global Options
vim.opt.mouse:append("a")
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.textwidth = 119
vim.opt.colorcolumn = "+1"
vim.opt.linebreak = true
vim.opt.laststatus = 3
vim.opt.cmdheight = 0
vim.opt.termguicolors = true
vim.opt.autochdir = true
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.smoothscroll = true
vim.opt.showmatch = false
vim.opt.sessionoptions = "buffers,curdir,folds,globals,tabpages,winpos,winsize"
vim.opt.iskeyword:append('-')
vim.opt.list = false
vim.opt.signcolumn = "yes"
vim.opt.fixeol = false
vim.opt.fillchars = "foldopen:,foldclose:,fold: ,foldsep: ,eob:~,diff:╱"
vim.opt.completeopt = "menu,menuone,noselect,popup"
vim.go.showcmd = true
vim.go.hlsearch = true
vim.go.incsearch = true
vim.go.inccommand = "split"
vim.go.ignorecase = true
vim.go.smartcase = true
vim.go.ruler = true
vim.go.wildmenu = true
vim.go.title = true
vim.go.listchars = "tab:▏ ,trail:▓"
--vim.go.listchars = "tab:▒░,trail:▓,nbsp:░"
vim.g.mapleader = "|"

-- ## Window Options
vim.wo.number = true
vim.wo.relativenumber = true
vim.wo.scrolloff = 3
vim.wo.cursorline = true
vim.o.winborder = "rounded"
vim.o.pumborder = "rounded"
vim.o.diffopt = "internal,filler,closeoff,algorithm:patience,indent-heuristic,linematch:40"
vim.o.undofile = true
vim.o.conceallevel = 2
vim.o.showtabline = 1
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_netrwSettings = 1
vim.g.loaded_netrwFileHandlers = 1
vim.g.loaded_tutor_mode_plugin = 1

-- ## Miscellaneous Options
vim.o.updatetime = 250 -- CursorHold interval for LSP, Diagnostics, etc.

-- ## Cmd Options
vim.cmd.syntax("off")
-- ### Enable builtin plugins
vim.cmd.packadd("nvim.undotree") -- Enable Undotree
vim.cmd.packadd("cfilter")       -- Enable CFilter/Lfilter


-- # Extra Settings
-- ## Diagnostics
vim.diagnostic.config {
    float = {
        border = "single",
        focusable = true
    },
    jump = {
        on_jump = function()
            vim.diagnostic.open_float({ border = "single", focusable = true })
        end
    },

    virtual_lines = {
        current_line = true,
        severity = { min = vim.diagnostic.severity.HINT },
        format = function(diagnostic)
            return string.format("%s: %s", diagnostic.source, diagnostic.message)
        end
    }
}

-- ## Folding
vim.opt.foldenable = true
vim.opt.foldcolumn = "0"
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"

-- ## Grep Configuration
if vim.fn.executable("rg") == 1 then
    vim.o.grepprg = "rg --vimgrep --smart-case"
    vim.o.grepformat = "%f:%l:%c:%m"
end

-- ## Treesitter parser to filetype custom mapping
local ts_filetypes = {
    markdown = { "octo" },
    git_config = { "gitconfig" },
    ssh_config = { "sshconfig" },
    bash = { "sh" },
    ini = { "conf" },
}

for lang, fts in pairs(ts_filetypes) do
    vim.treesitter.language.register(lang, fts)
end
