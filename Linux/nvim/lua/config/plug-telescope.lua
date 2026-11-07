local status_ok, telescope = pcall(require, "telescope")
if not status_ok then
    vim.notify('telescope broken in config/plug-telescope.lua', 'error')
    return
end

local action_status_ok, actions = pcall(require, "telescope.actions")
if not action_status_ok then
    vim.notify('telescope broken in config/plug-telescope.lua', 'error')
    return
end

local icons_status_ok, icons = pcall(require, "config.plug-cmp.icons")
if not icons_status_ok then
    vim.notify('icons broken in config/plug-telescope.lua', 'error')
    return
end

telescope.setup {
    defaults = {
        mappings = {
            i = {
                ['<C-j>'] = actions.preview_scrolling_down,
                ['<C-k>'] = actions.preview_scrolling_up,
                ['<C-l>'] = actions.preview_scrolling_right,
                ['<C-h>'] = actions.preview_scrolling_left,
                ["<C-T>"] = function(prompt_bufnr)
                    local action_state = require("telescope.actions.state")
                    local picker = action_state.get_current_picker(prompt_bufnr)
                    local selections = picker:get_multi_selection()

                    if vim.tbl_isempty(selections) then
                        actions.select_tab(prompt_bufnr)
                        return
                    end

                    actions.close(prompt_bufnr)

                    for _, entry in ipairs(selections) do
                        vim.cmd("tabnew " .. entry.path)
                    end
                end,
            },
            n = {
                ['<C-j>'] = actions.preview_scrolling_down,
                ['<C-k>'] = actions.preview_scrolling_up,
                ['<C-l>'] = actions.preview_scrolling_right,
                ['<C-h>'] = actions.preview_scrolling_left,
                ["<C-T>"] = function(prompt_bufnr)
                    local actions = require("telescope.actions")
                    local action_state = require("telescope.actions.state")
                    local picker = action_state.get_current_picker(prompt_bufnr)
                    local selections = picker:get_multi_selection()

                    if vim.tbl_isempty(selections) then
                        actions.select_tab(prompt_bufnr)
                        return
                    end

                    actions.close(prompt_bufnr)

                    for _, entry in ipairs(selections) do
                        vim.cmd("tabnew " .. entry.path)
                    end
                end,
            },
        },
        prompt_prefix = icons.ui.Telescope .. " ",
        selection_caret = " ",
        path_display = { "smart" },
        sorting_strategy = "ascending",

        layout_config = {
            horizontal = {
                preview_cutoff = 0,
                preview_width = 0.7,
                width = 0.95
            },
            prompt_position = "top"
        },
    },
    pickers = {
        find_files = {
            previewer = true
        },
        git_files = {
            previewer = true
        },
        oldfiles = {
            previewer = true
        },
        live_grep = {
            previewer = true
        },
        buffers = {
            previewer = true
        },
        lsp_document_symbols = {
            previewer = true
        },
        colorscheme = {
            theme = "dropdown"
        },
        help_tags = {
            theme = "dropdown"
        },
        grep_string = {
            theme = "dropdown",
            search_dirs = vim.fn.expand("%:p")
        }
    },
}
