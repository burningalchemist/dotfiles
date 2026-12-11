-- # Custom functions

-- ## Float input prompt
---@ diagnostic disable: unused-function,unused-local
local function float_input(opts, on_confirm)
    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].buftype = "prompt"
    vim.bo[buf].bufhidden = "wipe"

    -- Keymaps for prompt buffer
    vim.keymap.set({ "i", "n" }, "<CR>", "<CR><ESC><CMD>close!<CR><CMD>stopinsert<CR>", { buffer = buf, silent = true })
    vim.keymap.set("n", "u", "<CMD>undo<CR>", { buffer = buf, silent = true })
    for _, key in ipairs({ "<esc>", "q" }) do
        vim.keymap.set("n", key, "<CMD>close!<CR>", { buffer = buf, silent = true })
    end

    vim.fn.prompt_setprompt(buf, " ")
    vim.fn.prompt_setcallback(buf, function(input)
        vim.defer_fn(function() on_confirm(input) end, 10)
    end)

    local default_text = opts.default or ""
    local win_opts = {
        col = 0,
        focusable = true,
        height = 1,
        relative = "cursor",
        row = 1,
        style = "minimal",
        width = math.max(30, #default_text + 2),
        title = { { opts.prompt, "FloatTitle" } },
        title_pos = "left",
    }

    local win = vim.api.nvim_open_win(buf, true, win_opts)
    vim.cmd("startinsert")

    vim.defer_fn(function()
        vim.api.nvim_buf_set_text(buf, 0, 1, 0, 1, { default_text })
        vim.api.nvim_win_set_cursor(win, { 1, #default_text + 1 })
        vim.cmd("startinsert")
    end, 10)
end

-- ## Count instances and files in a workspace edit
local function count(edit)
    local files, instances = 0, 0
    if edit.documentChanges then
        for _, f in pairs(edit.documentChanges) do
            files = files + 1
            instances = instances + #f.edits
        end
    elseif edit.changes then
        for _, f in pairs(edit.changes) do
            files = files + 1
            instances = instances + #f
        end
    end
    return instances, files
end


local active_rgqf ---@type vim.SystemObj?

---@param search_term string
local function rgqf(search_term)
  if not search_term or search_term == "" then
    return
  end

  local cwd = vim.fn.getcwd()
  if cwd == vim.fn.expand("$HOME") or cwd == "/" then
    vim.notify("Search blocked: Refusing to search home/root directory.", vim.log.levels.WARN)
    return
  end

  if active_rgqf and active_rgqf.pid then
    pcall(active_rgqf.kill, active_rgqf, 9)
    active_rgqf = nil
  end

  local qf_title = "Ripgrep to qflist: " .. search_term
  vim.fn.setqflist({}, " ", { title = qf_title, items = {} })

  local proc ---@type vim.SystemObj
  proc = vim.system({
    "rg",
    "--vimgrep",
    "--smart-case",
    "--no-heading",
    "--no-messages",
    "--",
    search_term,
    ".",
  }, { cwd = cwd, text = true }, function(res)
    if active_rgqf ~= proc then
      return
    end
    active_rgqf = nil

    vim.schedule(function()
      if res.code == 0 or res.code == 1 then
        local lines = vim.split(res.stdout or "", "\n", { trimempty = true })
        vim.fn.setqflist({}, "r", { title = qf_title, lines = lines })

        if #lines > 0 then
          vim.cmd("copen")
        end
        vim.notify(string.format("Found %d matches.", #lines), vim.log.levels.INFO)
      else
        vim.notify(
          string.format("Ripgrep failed (Code %d): %s", res.code, res.stderr or ""),
          vim.log.levels.ERROR
        )
      end
    end)
  end)

  active_rgqf = proc
end

-- Exported function to prompt user for a search term and call rgqf
function RgSearch()
    vim.ui.input({ prompt = "Ripgrep term: " }, function(input)
        if input then
            rgqf(input)
        end
    end)
end

function Yank_history()
    local regs = { '"', "0", "1", "2", "3", "4", "5", "6", "7", "8", "9" }
    local items, seen = {}, {}

    for _, r in ipairs(regs) do
        local text = vim.fn.getreg(r)
        if text ~= "" and not seen[text] then
            seen[text] = true
            table.insert(items, { reg = r, text = text })
        end
    end

    vim.ui.select(items, {
        prompt = "Yank History:",
        format_item = function(item)
            local preview = item.text:gsub("\n", " ↵ "):sub(1, 80)
            return string.format('[%s] %s', item.reg, preview)
        end,
    }, function(choice)
        if choice then
            vim.fn.setreg('"', choice.text)
            vim.api.nvim_put(vim.split(choice.text, "\n"), "c", true, true)
        end
    end)
end
