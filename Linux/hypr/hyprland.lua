----------------------------------
---- VARIABLES & DEFAULT APPS ----
----------------------------------
local terminal    = "ghostty"
local fileManager = "dolphin"
local menu        = "rofi -show drun"
local browser     = "zen-browser"
local mail        = "thunderbird"

local mainMod     = "SUPER"

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------
--- Set static SSH Auth Socket path for gcr-ssh-agent
hl.env("SSH_AUTH_SOCK", "/run/user/1000/gcr/ssh")

-- Export ssh-agent socket to DBus & systemd environment
hl.exec_cmd("dbus-update-activation-environment --systemd SSH_AUTH_SOCK")

-- Export custom config path to all child applications
hl.env("XDG_CONFIG_HOME", "/home/jordan/.config/Linux")

hl.env("LC_TIME", "de_DE.utf8")

-- Wayland & GTK/Qt runtime variables
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
hl.env("GDK_BACKEND", "wayland,x11,*")

-- for libadwaita gtk4 apps you can use this command:
local gtk4_theme = "gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'"   -- for GTK4 apps

-- for gtk3 apps you need to install adw-gtk3 theme (in arch linux sudo pacman -S adw-gtk-theme)
local gtk3_theme = "gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3'"   -- for GTK3 apps

-- for kde apps you need to install: sudo pacman -S qt5ct qt6ct kvantum kvantum breeze-icons   
-- you will need to set dark theme for qt apps from kde more difficult thans with gnome :D:
local env_qt_theme_var = "QT_QPA_PLATFORMTHEME"   -- for Qt apps# Them
local qt_theme = "qt6ct"

hl.on("hyprland.start", function ()
  hl.exec_cmd(gtk4_theme)
  hl.exec_cmd(gtk3_theme)
end)

hl.env(env_qt_theme_var, qt_theme)

-- Java GUI rendering fix
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1")

-- Cursor size fix so the cursor remains visible when scaled
hl.env("XCURSOR_SIZE", "32")
hl.env("HYPRCURSOR_SIZE", "32")

------------------
---- MONITORS ----
------------------
-- Use "preferred" for DP-7 to wake up the screen
hl.monitor({ output = "eDP-1",   mode = "2400x1350@120",  position = "159x2700",  scale = "1.0", bitdepth = 10, cm = "hdredid", sdrsaturation = 1.0, sdrbrightness = 3.5 })
hl.monitor({ output = "DP-7",    mode = "preferred",      position = "1279x4050", scale = "1.0" })
hl.monitor({ output = "DP-8",    mode = "2560x1440@60",   position = "3839x3056", scale = "1.0", transform = 1 })
hl.monitor({ output = "DVI-I-1", mode = "1280x750@60",    position = "2559x3056", scale = "1.0" })

-- Move active window to an adjacent screen/direction
hl.bind(mainMod .. " + E",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + I", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + comma",  hl.dsp.window.move({ monitor = "l" }))
hl.bind(mainMod .. " + period", hl.dsp.window.move({ monitor = "r" }))
hl.bind(mainMod .. " + U",    hl.dsp.window.move({ monitor = "u" }))
hl.bind(mainMod .. " + Y",  hl.dsp.window.move({ monitor = "d" }))

-------------------------
---- WORKSPACE RULES ----
-------------------------
-- eDP-1 (Laptop Monitor) -> Workspaces 1, 2, 3
hl.workspace_rule({ workspace = "1", monitor = "eDP-1", default = true })
hl.workspace_rule({ workspace = "2", monitor = "eDP-1" })
hl.workspace_rule({ workspace = "3", monitor = "eDP-1" })

-- DP-7 (Primary Bottom) -> Workspaces 4, 5, 6
hl.workspace_rule({ workspace = "4", monitor = "DP-7", default = true })
hl.workspace_rule({ workspace = "5", monitor = "DP-7" })
hl.workspace_rule({ workspace = "6", monitor = "DP-7" })

-- DP-8 (Far Right) -> Workspaces 7, 8, 9
hl.workspace_rule({ workspace = "7", monitor = "DP-8", default = true })
hl.workspace_rule({ workspace = "8", monitor = "DP-8" })
hl.workspace_rule({ workspace = "9", monitor = "DP-8" })

-- DVI-I-1 (Top Right) -> Workspaces 10, 11, 12
hl.workspace_rule({ workspace = "10", monitor = "DVI-I-1", default = true })

----------------------
---- WINDOW RULES ----
----------------------
-- Float and center satty
hl.window_rule({
    match = { class = "com.gabm.satty" },
    float = true,
    center = true
})

-- eDP-1 Apps
hl.window_rule({ match = { class = "org.gnome.World.PikaBackup" }, workspace = "1" })
hl.window_rule({ match = { class = "brave-browser" },            workspace = "2" })
hl.window_rule({ match = { class = "audacious" },                workspace = "3" })

-- DP-7 Apps
hl.window_rule({ match = { class = "com.mitchellh.ghostty" },     workspace = "4", focus_on_activate = true })
-- Route ONLY the main OBS Studio window to Workspace 4
hl.window_rule({
    match = {
        class = "com.obsproject.Studio",
        title = "^OBS%s"
    },
    workspace = "4"
})
hl.window_rule({ match = { class = "zen" },                      workspace = "5" })
hl.window_rule({ match = { class = "com.nitrokey.nitrokey-app2" },workspace = "6" })

-- DP-8 Apps
hl.window_rule({ match = { class = "md.obsidian.Obsidian" },     workspace = "7" })
hl.window_rule({ match = { class = "org.mozilla.Thunderbird" },              workspace = "7" })
hl.window_rule({ match = { class = "brave-ekepocedlaepmobdkcjaogggehkpjpna-Default" }, workspace = "8" })
hl.window_rule({ match = { class = "org.pulseaudio.pavucontrol" },           workspace = "9" })
hl.window_rule({ match = { class = "blueman-manager" },                      workspace = "9" })

-------------------
---- AUTOSTART ----
-------------------
hl.on("hyprland.start", function()
    -- Core daemons
    hl.exec_cmd("gnome-keyring-daemon --start --components=pkcs11,secrets")
    hl.exec_cmd("swaync")
    hl.exec_cmd("waybar")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("pika-backup-monitor")
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")

    -- Delayed launches & scripts
    hl.exec_cmd("sleep 3 && /home/jordan/github_repos/Random-Scripts/ethernet.sh")
    hl.exec_cmd("sleep 4 && /home/jordan/.local/bin/nitrokeyapp", { workspace = "6 silent" })
    hl.exec_cmd("sleep 5 && /usr/bin/ghostty", { workspace = "4 silent" })
    hl.exec_cmd("sleep 6 && /usr/bin/thunderbird", { workspace = "7 silent" })
    hl.exec_cmd("sleep 7 && /home/jordan/github_repos/Random-Scripts/list_backup_directory.sh")
    hl.exec_cmd("sleep 8 && /usr/bin/pavucontrol", { workspace = "9 silent" })
    hl.exec_cmd("sleep 9 && /usr/bin/audacious", { workspace = "3 silent" })
    hl.exec_cmd("sleep 10 && /usr/bin/brave", { workspace = "2 silent" })
    hl.exec_cmd("sleep 11 && /usr/bin/zen-browser", { workspace = "5 silent" })
    hl.exec_cmd("sleep 12 && /usr/bin/obsidian", { workspace = "7 silent" })
    hl.exec_cmd("sleep 13 && pika-backup", { workspace = "1 silent" })
    hl.exec_cmd("sleep 14 && /opt/brave-bin/brave --profile-directory=Default --app-id=ekepocedlaepmobdkcjaogggehkpjpna", { workspace = "8 silent" })
end)

-----------------------------------
---- LOOK AND FEEL (DEFAULTS) ----
-----------------------------------
hl.config({
    general = {
        border_size = 2,
        gaps_in     = 5,
        gaps_out    = 20,

        col = {
            -- Active window border: blue-cyan gradient
            active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },

        layout = "dwindle",
    },
    input = {
        kb_layout = "us",
        kb_variant = "altgr-intl",
    },
    decoration = {
        rounding       = 10,
        rounding_power = 2,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled = true,
            size    = 3,
            passes  = 1,
        },
    },
})

-------------------------
---- KEYBINDINGS --------
-------------------------
-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Core Window Management
hl.bind(mainMod .. " + Q",         hl.dsp.window.close())
hl.bind(mainMod .. " + Space",     hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + V",         hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true }) -- Hold SUPER + Left Mouse Button to drag/move a floating window
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true }) -- Hold SUPER + Right Mouse Button to resize a floating window

-- Capture region screenshot in native physical resolution and send to Swappy
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd('hyprshot -m region --raw | satty --filename -'))

-- Focus Navigation (Arrow Keys)
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Custom Application Binds
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Z", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("brave"))
hl.bind(mainMod .. " + J", hl.dsp.exec_cmd("/opt/brave-bin/brave --profile-directory=Default --app-id=ekepocedlaepmobdkcjaogggehkpjpna"))
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd("obsidian"))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("obs"))
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("pika-backup"))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(mail))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("/home/jordan/.local/bin/nitrokeyapp"))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("audacious"))
