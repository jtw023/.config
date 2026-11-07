local status_ok_av, claude = pcall(require, "claudecode")
if not status_ok_av then
    vim.notify('ClaudeCode broken in config/plug-claude.lua', 'error')
    return
end

claude.setup({
    terminal_cmd = "/home/jordan/.local/bin/claude",
    terminal = {
        split_side = "right",
        split_width_percentage = 0.55,
        diff_split_width_percentage = 0.10,
        provider = "snacks",
    },
    diff_opts = {
        layout = "vertical",
        open_in_new_tab = true,
        hide_terminal_in_new_tab = true,
        keep_terminal_focus = false,
    },
})
