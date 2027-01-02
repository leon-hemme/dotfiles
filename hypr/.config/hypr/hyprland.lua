-- HOST-SPECIFIC SETTINGS
local function readHostname()
    local f = io.open("/etc/hostname", "r")
    if not f then
        return ""
    end
    local name = f:read("l") or ""
    f:close()
    return (name:gsub("%s+", ""))
end

local hostname = readHostname()
local hostType = hostname:match("^([^-]+)-") or hostname
local configDir = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/hypr"
local host = {}
local colors = require("colors")
local hostFile = io.open(configDir .. "/hosts/" .. hostType .. ".lua", "r")
if hostFile then
    hostFile:close()
    host = require("hosts/" .. hostType) or {}
end

-- MY PROGRAMS
local terminal = "alacritty"
local fileManager = "thunar"
local browser = "librewolf"
local statusBar = os.getenv("HOME") .. "/.config/waybar/launch.sh"
local screenshotRegion = "hyprshot -m region -z -s --clipboard-only"
local screenshotEdit = "hyprshot -m region -z -s --raw | satty --filename - "
    .. '--output-filename "$HOME/Pictures/screenshots/screenshot-%Y-%m-%d_%H-%M-%S.png" '
    .. "--copy-command wl-copy --early-exit"

-- AUTOSTART
hl.on("hyprland.start", function()
    hl.exec_cmd("solaar --window=hide")
    if host.primary_monitor then
        hl.exec_cmd("xrandr --output " .. host.primary_monitor .. " --primary")
    end
    hl.exec_cmd("nm-applet")
    hl.exec_cmd(statusBar)
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd(configDir .. "/scripts/nightlight start")
    hl.exec_cmd("hyprlauncher -d")
    hl.exec_cmd("hyprctl setcursor Adwaita 32")
    hl.exec_cmd("sh -c 'cliphist wipe; exec wl-paste --watch cliphist -max-items 100 store'")
end)

-- ENVIRONMENT VARIABLES
-- QT
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")

-- Toolkit backends
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("CLUTTER_BACKEND", "wayland")

-- XDG
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- Electron apps
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- Cursor
hl.env("HYPRCURSOR_SIZE", "32")
hl.env("XCURSOR_SIZE", "32")
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("HYPRCURSOR_THEME", "Adwaita")

-- Default editor
hl.env("EDITOR", "nvim")

-- LOOK AND FEEL
hl.config({
    general = {
        gaps_in = 0,
        gaps_out = 1,
        border_size = 2,
        col = {
            active_border = { colors = { "rgba(" .. colors.magenta .. "ff)" } },
            inactive_border = "rgba(" .. colors.bg_hl .. "ff)",
        },
        resize_on_border = false,
        allow_tearing = false,
        layout = "dwindle",
    },

    decoration = {
        rounding = 3,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        shadow = {
            enabled = false,
        },
        blur = {
            enabled = false,
        },
    },

    animations = {
        enabled = false,
    },
})

hl.config({
    dwindle = {
        preserve_split = true,
    },
})

hl.config({
    misc = {
        force_default_wallpaper = 0,
        background_color = "rgba(" .. colors.bg .. "ff)",
        disable_hyprland_logo = false,
        middle_click_paste = false,
    },
})

-- INPUT
hl.config({
    input = {
        kb_layout = "us",
        kb_variant = "altgr-intl",
        follow_mouse = 1,
        sensitivity = 1.0,
        force_no_accel = true,

        touchpad = {
            natural_scroll = true,
        },
    },
})

-- KEYBINDINGS
local mainMod = "SUPER"
local mouseLeft = "mouse:272"
local mouseRight = "mouse:273"

local function bind(keys, action, description, options)
    local opts = { description = description }
    for name, value in pairs(options or {}) do
        opts[name] = value
    end
    hl.bind(keys, action, opts)
end

local function run(keys, command, description, options)
    bind(keys, hl.dsp.exec_cmd(command), description, options)
end

-- General
bind(mainMod .. " + Q", hl.dsp.window.close(), "Close window")
bind(mainMod .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }), "Toggle floating")
run(mainMod .. " + V", "nwg-clipman", "Clipboard history")
run(mainMod .. " + M", "hyprshutdown -t 'Logging out...'", "Log out")
run(
    mainMod .. " + CONTROL + M",
    "hyprshutdown -t 'Shutting down...' --post-cmd 'shutdown now'",
    "Shut down"
)
run(
    mainMod .. " + CONTROL + SHIFT + M",
    "hyprshutdown -t 'Rebooting...' --post-cmd 'reboot'",
    "Reboot"
)
run(mainMod .. " + R", "hyprlauncher", "Launcher")
run(mainMod .. " + RETURN", terminal, "Terminal")
run(mainMod .. " + B", browser, "Browser")
run(mainMod .. " + F", fileManager, "Files")
run(mainMod .. " + CONTROL + L", "hyprlock", "Lock")
run(mainMod .. " + A", "swaync-client -t -sw", "Notifications")
run(mainMod .. " + N", configDir .. "/scripts/nightlight toggle", "Toggle night light")
run(mainMod .. " + P", configDir .. "/scripts/power-profile-next", "Next power profile")
run("PRINT", screenshotRegion, "Screenshot of a region to the clipboard")
run("SHIFT + PRINT", screenshotEdit, "Screenshot of a region to the editor")

-- Moving window focus
bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }), "Focus left")
bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }), "Focus down")
bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }), "Focus up")
bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }), "Focus right")

-- Switching workspaces + moving windows to workspaces
for i = 1, 9 do
    bind(mainMod .. " + " .. i, hl.dsp.focus({ workspace = i }), "Go to workspace")
    bind(
        mainMod .. " + SHIFT + " .. i,
        hl.dsp.window.move({ workspace = i }),
        "Move window to workspace"
    )
end

bind(mainMod .. " + TAB", hl.dsp.focus({ workspace = "previous" }), "Previous workspace")
bind(
    mainMod .. " + mouse_down",
    hl.dsp.focus({ workspace = "m+1" }),
    "Next workspace on this monitor"
)
bind(
    mainMod .. " + mouse_up",
    hl.dsp.focus({ workspace = "m-1" }),
    "Previous workspace on this monitor"
)

-- Special workspace
bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"), "Show scratchpad")
bind(
    mainMod .. " + SHIFT + S",
    hl.dsp.window.move({ workspace = "special:magic" }),
    "Move window to scratchpad"
)

-- Move/resize windows
bind(mainMod .. " + " .. mouseLeft, hl.dsp.window.drag(), "Move window", { mouse = true })
bind(mainMod .. " + " .. mouseRight, hl.dsp.window.resize(), "Resize window", { mouse = true })

-- Audio and brightness
local locked = { locked = true }
local lockedRepeat = { locked = true, repeating = true }

run("XF86MonBrightnessUp", "brightnessctl -e4 -n2 set 5%+", "Brightness up", lockedRepeat)
run("XF86MonBrightnessDown", "brightnessctl -e4 -n2 set 5%-", "Brightness down", lockedRepeat)
run(
    "XF86AudioRaiseVolume",
    "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+",
    "Volume up",
    lockedRepeat
)
run(
    "XF86AudioLowerVolume",
    "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-",
    "Volume down",
    lockedRepeat
)
run("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", "Mute speakers", locked)
run("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", "Mute microphone", locked)
run("XF86AudioNext", "playerctl next", "Next track", locked)
run("XF86AudioPause", "playerctl play-pause", "Play / pause", locked)
run("XF86AudioPlay", "playerctl play-pause", "Play / pause", locked)
run("XF86AudioPrev", "playerctl previous", "Previous track", locked)

-- WINDOWS AND WORKSPACES

hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name = "fix-xwayland-drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})

hl.window_rule({
    name = "float-satty",
    match = { class = "com.gabm.satty" },
    float = true,
    center = true,
})

if host.workspace_monitor then
    for i = 1, 9 do
        hl.workspace_rule({
            workspace = tostring(i),
            monitor = host.workspace_monitor(i),
            persistent = true,
        })
    end
end

if host.primary_monitor then
    hl.config({ cursor = { default_monitor = host.primary_monitor } })
end
