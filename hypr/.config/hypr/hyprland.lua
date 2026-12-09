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
    master = {
        new_status = "master",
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

-- General
hl.bind(mainMod .. " + Q", hl.dsp.window.close(), { description = "Close window" })
hl.bind(
    mainMod .. " + SHIFT + F",
    hl.dsp.window.float({ action = "toggle" }),
    { description = "Toggle floating" }
)
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("nwg-clipman"), { description = "Clipboard history" })
hl.bind(
    mainMod .. " + M",
    hl.dsp.exec_cmd("hyprshutdown -t 'Logging out...'"),
    { description = "Log out" }
)
hl.bind(
    mainMod .. " + CONTROL + M",
    hl.dsp.exec_cmd("hyprshutdown -t 'Shutting down...' --post-cmd 'shutdown now'"),
    { description = "Shut down" }
)
hl.bind(
    mainMod .. " + CONTROL + SHIFT + M",
    hl.dsp.exec_cmd("hyprshutdown -t 'Rebooting...' --post-cmd 'reboot'"),
    { description = "Reboot" }
)
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("hyprlauncher"), { description = "Launcher" })
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal), { description = "Terminal" })
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser), { description = "Browser" })
hl.bind(mainMod .. " + F", hl.dsp.exec_cmd(fileManager), { description = "Files" })
hl.bind(mainMod .. " + CONTROL + L", hl.dsp.exec_cmd("hyprlock"), { description = "Lock" })
hl.bind(
    "PRINT",
    hl.dsp.exec_cmd(screenshotRegion),
    { description = "Screenshot of a region to the clipboard" }
)
hl.bind(
    "SHIFT + PRINT",
    hl.dsp.exec_cmd(screenshotEdit),
    { description = "Screenshot of a region to the editor" }
)

-- Moving window focus
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }), { description = "Focus left" })
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }), { description = "Focus down" })
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }), { description = "Focus up" })
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }), { description = "Focus right" })

-- Switching workspaces + moving windows to workspaces
for i = 1, 9 do
    hl.bind(
        mainMod .. " + " .. i,
        hl.dsp.focus({ workspace = i }),
        { description = "Go to workspace" }
    )
    hl.bind(
        mainMod .. " + SHIFT + " .. i,
        hl.dsp.window.move({ workspace = i }),
        { description = "Move window to workspace" }
    )
end

hl.bind(
    mainMod .. " + TAB",
    hl.dsp.focus({ workspace = "previous" }),
    { description = "Previous workspace" }
)
hl.bind(
    mainMod .. " + mouse_down",
    hl.dsp.focus({ workspace = "m+1" }),
    { description = "Next workspace on this monitor" }
)
hl.bind(
    mainMod .. " + mouse_up",
    hl.dsp.focus({ workspace = "m-1" }),
    { description = "Previous workspace on this monitor" }
)

-- Special workspace
hl.bind(
    mainMod .. " + S",
    hl.dsp.workspace.toggle_special("magic"),
    { description = "Show scratchpad" }
)
hl.bind(
    mainMod .. " + SHIFT + S",
    hl.dsp.window.move({ workspace = "special:magic" }),
    { description = "Move window to scratchpad" }
)

-- Move/resize windows
hl.bind(
    mainMod .. " + " .. mouseLeft,
    hl.dsp.window.drag(),
    { mouse = true, description = "Move window" }
)
hl.bind(
    mainMod .. " + " .. mouseRight,
    hl.dsp.window.resize(),
    { mouse = true, description = "Resize window" }
)

-- Audio and brightness
hl.bind(
    "XF86MonBrightnessUp",
    hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),
    { locked = true, repeating = true, description = "Brightness up" }
)
hl.bind(
    "XF86MonBrightnessDown",
    hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),
    { locked = true, repeating = true, description = "Brightness down" }
)
hl.bind(
    "XF86AudioRaiseVolume",
    hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
    { locked = true, repeating = true, description = "Volume up" }
)
hl.bind(
    "XF86AudioLowerVolume",
    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
    { locked = true, repeating = true, description = "Volume down" }
)
hl.bind(
    "XF86AudioMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
    { locked = true, description = "Mute speakers" }
)
hl.bind(
    "XF86AudioMicMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
    { locked = true, description = "Mute microphone" }
)
hl.bind(
    "XF86AudioNext",
    hl.dsp.exec_cmd("playerctl next"),
    { locked = true, description = "Next track" }
)
hl.bind(
    "XF86AudioPause",
    hl.dsp.exec_cmd("playerctl play-pause"),
    { locked = true, description = "Play / pause" }
)
hl.bind(
    "XF86AudioPlay",
    hl.dsp.exec_cmd("playerctl play-pause"),
    { locked = true, description = "Play / pause" }
)
hl.bind(
    "XF86AudioPrev",
    hl.dsp.exec_cmd("playerctl previous"),
    { locked = true, description = "Previous track" }
)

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

hl.window_rule({
    name = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move = "20 monitor_h-120",
    float = true,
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
