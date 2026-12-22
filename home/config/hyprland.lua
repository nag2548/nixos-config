-- Hyprland 0.57+ Lua config. Keep in sync with home/desktop/umbriel.nix and
-- home/config/niri.kdl where Hyprland has an equivalent.

local mod = "SUPER"

------------------
---- MONITORS ----
------------------
-- Fallback for every other output (e.g. the laptop panel): native mode, no
-- fractional scaling.
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})
hl.monitor({
    output   = "DP-2",
    mode     = "2560x1440@165.08",
    position = "1920x0",
    scale    = 1,
})
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "1920x1080@60",
    position = "0x360",
    scale    = 1,
})

-------------------
---- AUTOSTART ----
-------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("noctalia")
    hl.exec_cmd("1password --silent")
end)

hl.env("XCURSOR_THEME", "catppuccin-mocha-dark-cursors")
hl.env("XCURSOR_SIZE", "24")

-----------------------
---- LOOK AND FEEL ----
-----------------------
hl.config({
    general = {
        layout      = "scrolling",
        gaps_in     = 2,
        gaps_out    = 4,
        border_size = 3,
        col = {
            active_border   = "rgb(cba6f7)",
            inactive_border = "rgb(45475a)",
        },
    },
    decoration = {
        rounding = 10,
        blur = {
            enabled = true,
            size    = 3,
            passes  = 1,
        },
        shadow = { enabled = true },
    },
    animations = { enabled = true },
    misc = {
        disable_hyprland_logo   = true,
        force_default_wallpaper = 0,
    },
    cursor = {
        hide_on_key_press = true,
    },
    xwayland = {
        force_zero_scaling = true,
    },
    input = {
        kb_layout          = "us",
        kb_variant         = "intl",
        kb_options         = "caps:escape",
        numlock_by_default = true,
        follow_mouse       = 1,
        touchpad = { tap_to_click = true },
    },
})

---------------------
---- KEYBINDINGS ----
---------------------
local function bind(keys, dispatcher, opts)
    hl.bind(mod .. " + " .. keys, dispatcher, opts)
end
local function run(cmd) return hl.dsp.exec_cmd(cmd) end

bind("T",     run("vicinae vicinae://launch/applications/kitty"))
bind("B",     run("vicinae vicinae://launch/applications/firefox"))
bind("E",     run("vicinae vicinae://launch/applications/org.gnome.Nautilus"))
bind("SHIFT + SPACE", run("1password --quick-access"))
bind("SPACE", run("vicinae toggle"))
bind("V",     run("vicinae vicinae://launch/clipboard/history"))
bind("comma", run("noctalia msg settings-toggle"))
hl.bind("ALT + Tab", run("noctalia msg window-switcher"))
bind("CTRL + Q", run("noctalia msg session lock"))

bind("Q", hl.dsp.window.close())
bind("F", hl.dsp.window.fullscreen({ mode = "maximized" }))
bind("SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind("G", hl.dsp.window.float({ action = "toggle" }))
bind("P", hl.dsp.window.pin())
bind("Escape", hl.dsp.exit())

-- Minimize: park the window on a special workspace and toggle it back.
bind("W", hl.dsp.window.move({ workspace = "special:minimized", follow = false }))
bind("SHIFT + W", hl.dsp.workspace.toggle_special("minimized"))

hl.bind("Print", run("noctalia msg screenshot-fullscreen"))
bind("Print", run("noctalia msg screenshot-region"))
bind("SHIFT + Print", run("noctalia msg screenshot-annotate"))

-- Focus
for key, dir in pairs({ left = "left", right = "right", up = "up", down = "down",
                        H = "left", L = "right", K = "up", J = "down" }) do
    bind(key, hl.dsp.focus({ direction = dir }))
    bind("CTRL + " .. key, hl.dsp.window.move({ direction = dir }))
    bind("SHIFT + " .. key, hl.dsp.focus({ monitor = dir }))
    bind("SHIFT + CTRL + " .. key, hl.dsp.window.move({ monitor = dir }))
end

-- Workspaces
for i = 1, 9 do
    bind(tostring(i), hl.dsp.focus({ workspace = i }))
    bind("CTRL + " .. i, hl.dsp.window.move({ workspace = i }))
end
-- Next / previous workspace (same chords as niri)
for key, rel in pairs({ Page_Down = "r+1", U = "r+1", Page_Up = "r-1", I = "r-1" }) do
    bind(key, hl.dsp.focus({ workspace = rel }))
    bind("CTRL + " .. key, hl.dsp.window.move({ workspace = rel }))
end
bind("mouse_down", hl.dsp.focus({ workspace = "r+1" }))
bind("mouse_up",   hl.dsp.focus({ workspace = "r-1" }))
bind("CTRL + mouse_down", hl.dsp.window.move({ workspace = "r+1" }))
bind("CTRL + mouse_up",   hl.dsp.window.move({ workspace = "r-1" }))

-- Mouse move / resize
bind("mouse:272", hl.dsp.window.drag(),   { mouse = true })
bind("mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Media, volume and brightness keys, routed through Noctalia
local locked = { locked = true }
local held   = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume",  run("noctalia msg volume-up"), held)
hl.bind("XF86AudioLowerVolume",  run("noctalia msg volume-down"), held)
hl.bind("XF86MonBrightnessUp",   run("noctalia msg brightness-up"), held)
hl.bind("XF86MonBrightnessDown", run("noctalia msg brightness-down"), held)
hl.bind("XF86AudioMute",    run("noctalia msg volume-mute"), locked)
hl.bind("XF86AudioMicMute", run("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), locked)
hl.bind("XF86AudioPlay",    run("noctalia msg media toggle"), locked)
hl.bind("XF86AudioPause",   run("noctalia msg media pause"), locked)
hl.bind("XF86AudioStop",    run("noctalia msg media stop"), locked)
hl.bind("XF86AudioNext",    run("noctalia msg media next"), locked)
hl.bind("XF86AudioPrev",    run("noctalia msg media previous"), locked)

--------------------------------
---- WINDOWS AND LAYERS ----
--------------------------------
hl.window_rule({
    name  = "ignore-maximize-requests",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name  = "noctalia",
    match = { class = "^dev\\.noctalia\\.Noctalia$" },
    float = true,
    size  = "1020 900",
})

hl.window_rule({
    name  = "picture-in-picture",
    match = { title = "^(Picture-in-Picture|Picture in picture)$" },
    float = true,
    pin   = true,
})

hl.window_rule({
    name  = "messengers",
    match = { class = "^(signal|com\\.github\\.dagmoller\\.whatsapp-electron|org\\.telegram\\.desktop)$" },
    float = true,
    size  = "monitor_w*0.5 monitor_h*0.8",
})

hl.window_rule({
    name  = "onepassword",
    match = { class = "^com\\.onepassword\\.OnePassword$" },
    float = true,
    size  = "monitor_w*0.5 monitor_h*0.6",
})

hl.window_rule({
    name  = "nautilus",
    match = { class = "^org\\.gnome\\.Nautilus$" },
    float = true,
    size  = "monitor_w*0.5 monitor_h*0.6",
})

hl.layer_rule({
    name        = "noctalia-blur",
    match       = { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd)$" },
    blur        = true,
    ignore_alpha = 0.5,
})
