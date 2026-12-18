-- ## Autocommands
-- ### Show the break character if `number` option is enabled
vim.api.nvim_create_autocmd("OptionSet", {
    pattern = "number",
    command = "if v:option_new | set showbreak= | else | set showbreak=↪ | endif",
})

-- ### Set formatoptions to adjust comment formatting and wrapping, enable auto-wrapping on textwidth
vim.api.nvim_create_autocmd("BufEnter", {
    callback = function()
        vim.opt.formatoptions = vim.opt.formatoptions - { "c", "r", "o", "t" }
    end
})

-- ### Show a notification when starting and stopping recording
vim.api.nvim_create_autocmd("RecordingEnter", {
    callback = function()
        vim.notify("Recording into register '" .. vim.fn.reg_recording() .. "'", vim.log.levels.INFO, {
            key = "macro_recording",
            ttl = math.huge,
            annote = "Macro"
        })
    end
})
vim.api.nvim_create_autocmd("RecordingLeave", {
    callback = function()
        vim.notify("Recording stopped", vim.log.levels.INFO, {
            key = "macro_recording",
            ttl = 0,
            annote = "Macro"
        })
    end
})

-- ### Fix weird yaml indent shifts
vim.api.nvim_create_autocmd("FileType", {
    pattern = "yaml",
    command = "setlocal indentexpr=",
})

-- ### Close NvimTree if it's the last window open when quitting Neovim
vim.api.nvim_create_autocmd("QuitPre", {
    callback = function()
        local tree_wins = {}
        local floating_wins = {}
        local wins = vim.api.nvim_list_wins()
        for _, w in ipairs(wins) do
            local bufname = vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(w))
            if bufname:match("NvimTree_") ~= nil then
                table.insert(tree_wins, w)
            end
            if vim.api.nvim_win_get_config(w).relative ~= "" then
                table.insert(floating_wins, w)
            end
        end
        if 1 == #wins - #floating_wins - #tree_wins then
            for _, w in ipairs(tree_wins) do
                vim.api.nvim_win_close(w, true)
            end
        end
    end
})

-- ### Use LspAttach autocommand to only map the following keys after the language server attaches to the current
-- buffer
vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('UserLspConfig', {}),
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if not client then return end

        -- Check if blink.cmp is loaded, if not try to load it. If loading fails, notify the user and exit the
        -- callback.
        if not package.loaded['blink.cmp'] then
            local success, _ = pcall(function()
                vim.cmd.packadd('blink.lib')
                vim.cmd.packadd('blink.cmp')
            end)
            if not success then
                vim.notify("Failed to load blink.cmp for LSP capabilities", vim.log.levels.ERROR)
                return
            end
        end

        local my_caps = require('blink.cmp').get_lsp_capabilities()
        client.capabilities = vim.tbl_deep_extend('force', client.capabilities or {}, my_caps)

        -- Buffer local mappings.
        -- See `:help vim.lsp.*` for documentation on any of the below functions
        local opts = function(desc)
            return { buffer = ev.buf, desc = desc }
        end

        vim.keymap.set('n', 'K', function() vim.lsp.buf.hover({ max_width = 80 }) end,
            opts("Display symbol information"))
        vim.keymap.set('n', '<space>ld', vim.lsp.buf.definition, opts("Jump to the symbol definition"))
        vim.keymap.set('n', '<space>lt', vim.lsp.buf.type_definition, opts("Jump to the symbol type definition"))
        vim.keymap.set('n', '<space>li', vim.lsp.buf.implementation, opts("Jump to the symbol implementation"))
        vim.keymap.set('n', '<space>lr', vim.lsp.buf.references, opts("Jump to the symbol references"))
        vim.keymap.set('n', '<space>ln', vim.lsp.buf.rename, opts("Rename all symbol references"))
        vim.keymap.set({ 'n', 'v' }, '<space>lc', vim.lsp.buf.code_action, opts("Select an available code action"))
        vim.keymap.set('n', '<space>f', function() vim.lsp.buf.format { async = true } end,
            opts("Format code with the attached language"))
        vim.keymap.set('i', '<C-s>',
            function() vim.lsp.buf.signature_help({ title = 'Signature', max_width = 100 }) end,
            opts("Show the signature help for the symbol"))
    end,
})


-- FIXME: Validate and remove if 0.13 handles it well
-- -- ### Disable line wrapping in markdown files (excluding floating windows)
-- vim.api.nvim_create_autocmd("FileType", {
--     pattern = { "markdown", "markdown_inline" },
--     callback = function()
--         -- Ensure it's a regular window and NOT a floating/popup window
--         if vim.fn.win_gettype() ~= "popup" then
--             vim.opt_local.wrap = false
--         end
--     end,
-- })

-- ### Disable conceal in JSON files to prevent hiding of characters like quotes and brackets, which can make editing
-- more difficult
vim.api.nvim_create_autocmd("FileType", {
    pattern = { "json", "jsonc", "json5" },
    callback = function()
        vim.opt_local.conceallevel = 0
    end,
})

-- ### Stop Copilot LSP on exit to prevent potential issues with hanging processes
vim.api.nvim_create_autocmd("VimLeavePre", {
    callback = function()
        local clients = vim.lsp.get_clients({ name = "copilot" })

        for _, client in ipairs(clients) do
            client.stop(client, true)
        end

        local copilot_client = package.loaded["copilot.client"]
        if copilot_client and type(copilot_client.teardown) == "function" then
            pcall(copilot_client.teardown)
        end
    end,
    desc = "Graceful Copilot teardown",
})

-- ### Zoom in the split under the cursor when it's focused using Ctrl-W z, then zoom out when the same key combination
-- is used again
vim.api.nvim_create_autocmd("WinEnter", {
    callback = function()
        if vim.fn.winnr('$') == 1 then
            vim.cmd("wincmd z")
        end
    end,
    desc = "Zoom in the split under the cursor when it's focused",
})

-- ### Resize splits if window got resized
vim.api.nvim_create_autocmd({ "VimResized" }, {
    callback = function()
        local current_tab = vim.fn.tabpagenr()
        vim.cmd("tabdo wincmd =")
        vim.cmd("tabnext " .. current_tab)
    end,
})

-- ### Package Updates with rebuilds
vim.api.nvim_create_autocmd('PackChanged', {
    group = vim.api.nvim_create_augroup('pack_build_hooks', { clear = true }),
    callback = function(ev)
        local data = ev.data or {}
        local name = (data.spec and data.spec.name) or ev.match
        local kind = data.kind

        if kind ~= 'install' and kind ~= 'update' then
            return
        end

        if name == 'nvim-treesitter' then
            if not data.active then
                vim.cmd.packadd('nvim-treesitter')
            end
            vim.cmd('TSUpdate')
        elseif name == 'CopilotChat.nvim' or name == 'CopilotChat' then
            vim.system({ 'make', 'tiktoken' }, { cwd = data.path })
        elseif name == 'blink.cmp' then
            if not data.active then
                vim.cmd.packadd('blink.lib')
                vim.cmd.packadd('blink.cmp')
            end
            require('blink.cmp').build()
        end
    end,
})

-- ### Make TS install a parser for each new filetype. To only use specific filetypes change pattern to a list of
-- preferred filetypes (not languages).
vim.api.nvim_create_autocmd("FileType", {
    pattern = { "*" },
    callback = function(args)
        local ft = vim.bo[args.buf].filetype
        local lang = vim.treesitter.language.get_lang(ft)

        -- Check if nvim-treesitter is loaded, if not try to load it. If loading fails, notify the user and exit the
        -- callback.
        if not package.loaded['nvim-treesitter'] then
            local success, _ = pcall(function()
                vim.cmd.packadd('nvim-treesitter')
            end)
            if not success then
                vim.notify("Failed to load nvim-treesitter", vim.log.levels.ERROR)
                return
            end
        end

        if lang ~= nil and not vim.treesitter.language.add(lang) then
            local available = vim.g.ts_available
                or require("nvim-treesitter").get_available()
            if not vim.g.ts_available then
                vim.g.ts_available = available
            end
            if vim.tbl_contains(available, lang) then
                require("nvim-treesitter").install(lang)
            end
        end

        if lang ~= nil and vim.treesitter.language.add(lang) then
            vim.treesitter.start(args.buf, lang)
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            vim.wo.foldmethod = "expr"
            vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
        end
    end,
})

-- ### Lazy Load Octo plugin on typing `Octo` command
vim.api.nvim_create_user_command('Octo', function(opts)
    local misc = require('mini.misc')
    misc.safely('now', function()
        require("octo").setup({
            picker = "default" -- which is 'artio'
        })
    end)

    vim.cmd('Octo ' .. opts.args)
end, {
    nargs = '*', -- Accepts any number of arguments
    complete = function()
        -- Optional: Provides basic completion before the plugin loads
        return { 'pr', 'issue', 'repo', 'gist' }
    end
})
