local runFile = vim.api.nvim_create_augroup("Run_File", { clear = true })
local compileFile = vim.api.nvim_create_augroup("Compile_File", { clear = true })
local nvimOptions = vim.api.nvim_create_augroup("Nvim_Options", { clear = true })
local formatNvim = vim.api.nvim_create_augroup("Format_Nvim", { clear = true })
local CodeCompanion = vim.api.nvim_create_augroup("CodeCompanion", { clear = true })
local expandKey = vim.api.nvim_create_augroup("Expand_Key", { clear = true })

local lint = require("lint")
vim.list_extend(lint.linters.sqlfluff.args, { "--config", "/home/jordan/bitbucket_repos/reflex_etl/rollups/.sqlfluff" })

vim.api.nvim_create_autocmd("BufEnter", {
    pattern = "*(proposed)*",
    callback = function()
        pcall(vim.cmd, "tab split")
    end,
    group = CodeCompanion,
    desc = "Open Claude diffs in a new tab"
})
local claude_labels = {
    thinking = "⏳ LLM: Thinking...",
    waiting = "❓ LLM: Needs Input",
    review = "📝 LLM: Review Diff",
    ready = "✔️ LLM: Ready",
    started = "✔️ LLM: Ready",
    idle = "💤 LLM: Not Started",
}

local claude_notify = { waiting = true, review = true, ready = true }

--- Set the lualine LLM status and send a desktop notification for some states.
---
--- Called by Claude Code hooks via --remote-expr. States listed in
--- claude_notify also send a Ghostty desktop notification (OSC 777), titled
--- "Claude Code: " plus g:claude_label, else the session's AI title from the
--- transcript, else the basename of Neovim's working directory. Clicking it
--- focuses this Neovim's Ghostty tab; swaync's claude-critical rule keeps it
--- on screen.
--- The terminal title is set to that name plus Neovim's PID, and the
--- notification is skipped when the active window shows that title, meaning
--- this session's tab is already in view. "idle" restores the default title.
---
--- Args:
---     state: Key of claude_labels ("thinking", "waiting", "review", "ready",
---         "started", "idle").
---     transcript: Optional path to the session transcript, from the hook's
---         transcript_path field. Used to read the latest aiTitle.
---
--- Returns:
---     An empty string, so --remote-expr prints nothing.
function _G.ClaudeStatus(state, transcript)
    vim.schedule(function()
        _G.codecompanion_status = claude_labels[state] or state
        pcall(vim.cmd, "redrawstatus")
        if transcript and transcript ~= "" then
            local out = vim.fn.systemlist({
                "grep", "-o", '"aiTitle":"[^"]*"', transcript,
            })
            if vim.v.shell_error == 0 and #out > 0 then
                vim.g.claude_title = out[#out]:match('"aiTitle":"(.*)"$')
            end
        end
        if state == "idle" then
            vim.g.claude_title = nil
        end
        local name = vim.g.claude_label or vim.g.claude_title
            or vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
        local title = name .. " · " .. vim.fn.getpid()
        if state == "idle" then
            vim.o.titlestring = ""
        else
            vim.o.title = true
            vim.o.titlestring = (title:gsub("%%", "%%%%"))
        end
        if claude_notify[state] then
            local ok, win = pcall(vim.json.decode,
                vim.fn.system({ "hyprctl", "activewindow", "-j" }))
            if not (ok and type(win) == "table" and win.title == title) then
                local summary = ("Claude Code: " .. name):gsub("[;%c]", " ")
                pcall(vim.api.nvim_ui_send, "\27]777;notify;" .. summary
                    .. ";" .. claude_labels[state] .. "\7")
            end
        end
    end)
    return ""
end

vim.api.nvim_create_autocmd("User", {
    pattern = "ClaudeCodeDiffOpened",
    callback = function() _G.ClaudeStatus("review") end,
    group = CodeCompanion
})
vim.api.nvim_create_autocmd({"BufWritePost"}, {
    pattern = "*.sql",
    callback = function()
        -- You can call `try_lint` with a linter name or a list of names to always
        -- run specific linters, independent of the `linters_by_ft` configuration
        lint.try_lint("sqlfluff")
    end,
    group = formatNvim
})
vim.api.nvim_create_autocmd({"BufEnter", "BufWinEnter"}, {
    pattern = "*.c",
    command = [[nmap <Leader><S-c> :w \| :!gcc -o %:t:r %<CR>]],
    group = compileFile
})
vim.api.nvim_create_autocmd({"BufEnter", "BufWinEnter"}, {
    pattern = "*.c",
    command = [[nmap <S-r> :lua require("nvterm.terminal").send("cd " .. vim.fn.expand('%:h') .. " && ./" .. vim.fn.expand('%:t:r'), "float")<CR>]],
    group = runFile
})
vim.api.nvim_create_autocmd({"BufEnter", "BufWinEnter"}, {
    pattern = "*.py",
    command = [[nmap <S-r> :w \| :!time python3 %<CR>]],
    group = runFile
})
vim.api.nvim_create_autocmd({"BufEnter", "BufWinEnter"}, {
    pattern = "*.js",
    command = [[nmap <S-r> :w \| :!time node %<CR>]],
    group = runFile
})
vim.api.nvim_create_autocmd({"BufEnter", "BufWinEnter"}, {
    pattern = "*.sh",
    command = [[nmap <S-r> :w \| :!time sh %<CR>]],
    group = runFile
})
-- Run SQL file in normal mode
vim.api.nvim_create_autocmd({"BufEnter", "BufWinEnter"}, {
    pattern = "*.sql",
    command = [[nmap <S-r> <Leader><S-s>]],
    group = runFile
})
-- Run SQL file in visual mode
vim.api.nvim_create_autocmd({"BufEnter", "BufWinEnter"}, {
    pattern = "*.sql",
    command = [[vmap <S-r> <Leader><S-s>]],
    group = runFile
})
vim.api.nvim_create_autocmd({"BufEnter", "BufWinEnter"}, {
    pattern = "*.sql",
    command = "lua vim.api.nvim_buf_set_option(0, 'commentstring', '--> %s')",
    group = nvimOptions
})
vim.api.nvim_create_autocmd({"BufEnter", "BufWinEnter"}, {
    pattern = "*.sqlfluff",
    command = "lua vim.api.nvim_buf_set_option(0, 'commentstring', '# %s')",
    group = nvimOptions
})
vim.api.nvim_create_autocmd({"BufRead", "BufEnter", "BufWinEnter"}, {
    pattern = "/home/jordan/bitbucket_repos/jordanw/Datateam/*.sql",
    command = [[ :set undofile ]],
    group = nvimOptions
})
vim.api.nvim_create_autocmd({"BufRead", "BufEnter", "BufWinEnter"}, {
    pattern = "/home/jordan/bitbucket_repos/jordanw/SQL/*.sql",
    command = [[ :set undofile ]],
    group = nvimOptions
})
vim.api.nvim_create_autocmd({"FileType"}, {
    pattern = { "sql", "mysql", "plsql" },
    command = "lua require('cmp').setup.buffer({ sources = {{ name = 'luasnip', max_item_count = 10 }, { name = 'vim-dadbod-completion', max_item_count = 10 }, { name = 'nvim_lua', max_item_count = 10 }, { name = 'path', max_item_count = 4 }, { name = 'calc', max_item_count = 4 }, { name = 'buffer', max_item_count = 4 }, { name = 'spell', max_item_count = 4 }}})",
    group = nvimOptions
})
vim.api.nvim_create_autocmd({"BufEnter", "BufWinEnter"}, {
    pattern = "*.sql",
    callback = function()
        vim.keymap.set('n', '<Leader>=', function()
            vim.cmd("silent! write")
            vim.fn.system({
                "sqlfluff", "fix",
                "--config", "/home/jordan/bitbucket_repos/reflex_etl/rollups/.sqlfluff",
                vim.fn.expand("%")
            })
            vim.cmd("edit")
            vim.cmd("silent! write")
        end, { buffer = true, silent = true })
    end,
    group = formatNvim
})
vim.api.nvim_create_autocmd({"BufEnter", "BufWinEnter"}, {
    pattern = { "*.lua", "*.zig" },
    callback = function()
        vim.keymap.set('n', '<Leader>=', function()
            vim.lsp.buf.format()
            vim.cmd("silent! write")
        end, { buffer = true, silent = true })
    end,
    group = formatNvim
})
vim.api.nvim_create_autocmd({"BufEnter", "BufWinEnter"}, {
    pattern = { "*.py" },
    callback = function()
        vim.keymap.set('n', '<Leader>=', function()
            vim.fn.system("/usr/bin/autopep8 --in-place " .. vim.fn.expand("%"))
            vim.cmd("edit")
            -- vim.cmd("silent! write")
        end, { buffer = true, silent = true })
    end,
    group = formatNvim
})
vim.api.nvim_create_autocmd({"BufEnter", "BufWinEnter"}, {
    pattern = { "*.sql", "*.lua" },
    command = [[:iab tod --> TODO:| :iab rem --> REMOVE:| :iab fi --> FIX:| :iab inp --> INPROGRESS:| :iab que --> QUESTION:| :iab cav --> CAVEAT:| :iab rol /**\  =======================================================*//*<CR>    ROLLUP_KEYS:<CR>    * INDEX FIELD: Primary Key<CR>* MERGE FIELD: Field To Update Row<CR>* ROLLUP LOAD TYPE:<CR>    * merge - Insert/replace regardless of merge field<CR>* updateRecords - Insert/replace if new merge field is greater<CR>* refresh - Replace table in Redshift with rollup results<ESC>o<ESC>i        * TABLE NAME: 'Descriptive Table Name'<CR>* PERIODICITY: How Often To Run Query<CR>* LOOK BACK WINDOW: Run Query For Last X Hours<CR>* BACKFILL: 'Date To Backfill To'<ESC>o<ESC>i*//*  =======================================================\**/<ESC>13k/:<CR>| :iab tit --> TITLE:| :iab lin --> LINK:| :iab abo --> ABOUT:| :iab tem /**\  =======================================================*//*<CR>    AUTHOR: Jordan Walters<CR>DATE:<CR>TITLE:<CR>ABOUT:<CR>ROLLUP_KEYS:<CR>    * INDEX FIELD: Primary Key<CR>* MERGE FIELD: Field To Update Row<CR>* ROLLUP LOAD TYPE:<CR>    * merge - Insert/replace regardless of merge field<CR>* updateRecords - Insert/replace if new merge field is greater<CR>* refresh - Replace table in Redshift with rollup results<ESC>o<ESC>i        * TABLE NAME: 'Descriptive Table Name'<CR>* PERIODICITY: How Often To Run Query<CR>* LOOK BACK WINDOW: Run Query For Last X Hours<CR>* BACKFILL: 'Date To Backfill To'<ESC>o<ESC>i*//*  =======================================================\**/<ESC>16k/:<CR>]],
    group = expandKey
})
-- vim.api.nvim_create_autocmd({"BufLeave", "BufWinLeave"}, {
--     pattern = "*.md",
--     command = [[ :silent ! osascript $HOME/github_repos/Random-Scripts/markdown_close.scpt ]],
--     group = onLeave
-- })
