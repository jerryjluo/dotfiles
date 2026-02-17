local wezterm = require 'wezterm'
local act = wezterm.action
local config = wezterm.config_builder()

local prev_workspace = nil
local current_workspace = nil

config.default_prog = { '/opt/homebrew/bin/fish' }

config.color_scheme = 'Catppuccin Mocha'
config.font_size = 20
config.command_palette_font_size = 22
config.command_palette_rows = 10
config.window_decorations = "RESIZE"

config.use_fancy_tab_bar = false
config.tab_max_width = 32
config.colors = {
    tab_bar = {
        background = '#11111b',
        active_tab = {
            bg_color = '#cba6f7',
            fg_color = '#11111b',
            intensity = 'Bold',
        },
        inactive_tab = {
            bg_color = '#181825',
            fg_color = '#bac2de',
        },
        inactive_tab_hover = {
            bg_color = '#313244',
            fg_color = '#cdd6f4',
        },
        new_tab = {
            bg_color = '#181825',
            fg_color = '#585b70',
        },
        new_tab_hover = {
            bg_color = '#313244',
            fg_color = '#cdd6f4',
        },
    },
}

config.harfbuzz_features = { 'calt=0', 'clig=0', 'liga=0' }

config.max_fps = 144
config.animation_fps = 144

-- Define the Leader key
config.leader = { key = 'a', mods = 'CTRL', timeout_milliseconds = 1000 }

config.keys = {
    { key = "Enter", mods = "SHIFT",  action = wezterm.action { SendString = "\x1b\r" } },

    -- Cmd+LeftArrow -> Ctrl+O (navigate back)
    { key = 'LeftArrow', mods = 'CMD', action = act.SendKey { key = 'o', mods = 'CTRL' } },
    -- Cmd+RightArrow -> Ctrl+I (navigate forward)
    { key = 'RightArrow', mods = 'CMD', action = act.SendKey { key = 'i', mods = 'CTRL' } },

    -- Split Horizontally (Right) using Leader + |
    {
        key = '|',
        mods = 'LEADER',
        action = wezterm.action.SplitHorizontal { domain = 'CurrentPaneDomain' },
    },
    -- Split Vertically (Down) using Leader + -
    {
        key = '-',
        mods = 'LEADER',
        action = wezterm.action.SplitVertical { domain = 'CurrentPaneDomain' },
    },
    -- Cycle to next workspace
    { key = 'n', mods = 'LEADER', action = act.SwitchWorkspaceRelative(1) },
    -- Cycle to previous workspace
    { key = 'p', mods = 'LEADER', action = act.SwitchWorkspaceRelative(-1) },
    -- Navigate to the last used workspace
    { key = 'l',     mods = 'LEADER', action = wezterm.action_callback(function(window, pane)
        if prev_workspace then
            window:perform_action(act.SwitchToWorkspace { name = prev_workspace }, pane)
        end
    end) },

    -- Leader + s to show a searchable list of all Workspaces
    {
        key = 's',
        mods = 'LEADER',
        action = act.ShowLauncherArgs { flags = 'FUZZY|WORKSPACES' },
    },
    -- Leader + W to prompt for a name and create a NEW workspace
    {
        key = 'w',
        mods = 'LEADER',
        action = act.PromptInputLine {
            description = wezterm.format {
                { Attribute = { Intensity = 'Bold' } },
                { Foreground = { AnsiColor = 'Fuchsia' } },
                { Text = 'Enter name for new workspace' },
            },
            action = wezterm.action_callback(function(window, pane, line)
                if line then
                    window:perform_action(
                        act.SwitchToWorkspace {
                            name = line,
                        },
                        pane
                    )
                end
            end),
        },
    },
    {
        key = 'e',
        mods = 'LEADER',
        action = wezterm.action.QuickSelect,
    },
    -- Show pane IDs using Leader + i
    {
        key = 'i',
        mods = 'LEADER',
        action = act.PaneSelect { show_pane_ids = true },
    },
    -- Kill current pane using Leader + x
    {
        key = 'x',
        mods = 'LEADER',
        action = act.CloseCurrentPane { confirm = true },
    },
    -- Scroll back to the previous prompt (Cmd + UpArrow)
    {
        key = 'k',
        mods = 'LEADER',
        action = wezterm.action.ScrollToPrompt(-1),
    },
    -- Scroll forward to the next prompt (Cmd + DownArrow)
    {
        key = 'j',
        mods = 'LEADER',
        action = wezterm.action.ScrollToPrompt(1),
    },
    {
        key = 'o',
        mods = 'LEADER',
        action = act.QuickSelectArgs {
            label = 'open url',       -- Label that appears in the quick select prompt
            patterns = {
                'https?://(?:[^\\s()]|\\([^\\s()]*\\))+',  -- URLs, handles balanced parens
                'localhost:\\d+\\S*', -- localhost:3000
                '(?:~?/|\\.{1,2}/|[\\w][\\w.-]*/)[^\\s]*\\.(?:md|py|pyi|ts|tsx|js|jsx|json|yml|yaml|toml|txt|sh|lua|sql|html|css|xml|rs|kt|swift|c|cpp|h|hpp|java|proto|conf)', -- text files (absolute, ~/, ./, ../, or relative like app/foo.py)
            },
            action = wezterm.action_callback(function(window, pane)
                local url = window:get_selection_text_for_pane(pane)
                if url:find("^localhost") then
                    url = "http://" .. url
                elseif not url:match("^https?://") and (url:match("^~?/") or url:match("^%.%.?/") or url:match("^%w[^%s]*/[^%s]*%.%w+$")) then
                    -- Open text files in the most recently used Cursor window
                    local path = url:gsub("^~", wezterm.home_dir)
                    -- Resolve relative paths against the pane's CWD
                    if not path:match("^/") then
                        local cwd_url = pane:get_current_working_dir()
                        if cwd_url then
                            local cwd = cwd_url.file_path
                            path = cwd .. '/' .. path
                        end
                    end
                    wezterm.log_info('opening in cursor: ' .. path)
                    wezterm.run_child_process({ '/usr/local/bin/cursor', '-r', path })
                    return
                end
                wezterm.log_info('opening: ' .. url)
                wezterm.open_with(url)
            end),
        },
    },
}

config.quick_select_patterns = {
    -- The standard default patterns (URL, Git Hash, etc.) are included automatically
    -- unless you overwrite them completely. If you just want to ADD, do this:

    -- Match 'stash@{n}'
    -- pattern: stash followed by @, then { number }
    [[stash@\{\d+\}]],
}

-- Define the Unix Domain (The "Server")
config.unix_domains = {
    {
        name = 'unix',
    },
}

-- Auto-connect on startup
-- This checks if the server is running. If not, it starts it.
-- If it is, it connects to it.
config.default_gui_startup_args = { 'connect', 'unix' }

wezterm.on('format-tab-title', function(tab, tabs, panes, config, hover, max_width)
    local pane = tab.active_pane
    local mux_pane_id = pane.user_vars.WEZTERM_PANE or tostring(pane.pane_id)
    local title = string.format(' %d:%s %s ', tab.tab_index + 1, mux_pane_id, pane.title)

    if tab.tab_index < #tabs and tab.tab_index > 0 then
        title = '│' .. title
    end

    return title
end)

wezterm.on('update-status', function(window, pane)
    -- Get the current workspace name
    local stat = window:active_workspace()

    -- Track workspace changes for leader+l toggle
    if stat ~= current_workspace then
        prev_workspace = current_workspace
        current_workspace = stat
    end

    -- Set a default color (e.g., blue)
    -- local workspace_color = '#3c1361' -- Dark Purple background
    local workspace_color = 'green' -- Dark Purple background
    local text_color = '#ffffff'    -- White text


    -- Format the string
    -- We use "Powerline" style separators for a fancy look,
    -- or just brackets for simplicity.
    window:set_left_status(wezterm.format({
        -- Background styling for the label
        { Attribute = { Intensity = 'Bold' } },
        { Background = { Color = workspace_color } },
        { Foreground = { Color = text_color } },

        -- Padding and Text
        { Text = '  ' .. stat .. '  ' },
    }))
end)

return config
