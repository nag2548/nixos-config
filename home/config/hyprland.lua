-- Hyprland 0.57+ Lua config. Keep in sync with home/desktop/umbriel.nix and
-- home/config/niri.kdl where Hyprland has an equivalent.

local mod = "SUPER"

------------------
---- MONITORS ----
------------------
-- Fallback for every other output (e.g. the laptop panel): native mode, no
-- fractional scaling.
hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = 1,
})
hl.monitor({
  output = "DP-2",
  mode = "2560x1440@165.08",
  position = "1920x0",
  scale = 1,
})
hl.monitor({
  output = "HDMI-A-1",
  mode = "1920x1080@60",
  position = "0x360",
  scale = 1,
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
-- Short animations: speed is in 100ms units, lower is faster.
hl.animation({ leaf = "global", enabled = true, speed = 2, bezier = "default" })

hl.config({
  general = {
    layout = "scrolling",
    gaps_in = 2,
    gaps_out = 4,
    border_size = 3,
    col = {
      active_border = "rgb(cba6f7)",
      inactive_border = "rgb(45475a)",
    },
  },
  decoration = {
    rounding = 10,
    blur = {
      enabled = true,
      size = 3,
      passes = 1,
    },
    shadow = { enabled = true },
  },
  animations = { enabled = true },
  scrolling = {
    -- A lone column otherwise goes fullscreen and cannot be resized.
    fullscreen_on_one_column = false,
    column_width = 0.5,
    explicit_column_widths = "0.333, 0.5, 0.667, 1.0",
  },
  misc = {
    disable_hyprland_logo = true,
    force_default_wallpaper = 0,
  },
  cursor = {
    hide_on_key_press = true,
  },
  xwayland = {
    force_zero_scaling = true,
  },
  input = {
    kb_layout = "us",
    kb_variant = "intl",
    kb_options = "caps:escape",
    numlock_by_default = true,
    follow_mouse = 0,
    touchpad = { tap_to_click = true },
  },
})

---------------------
---- KEYBINDINGS ----
---------------------
local function bind(keys, dispatcher, opts)
  hl.bind(mod .. " + " .. keys, dispatcher, opts)
end
local function run(cmd)
  return hl.dsp.exec_cmd(cmd)
end

-- Keybinds mirror home/desktop/umbriel.nix. Not ported (no Hyprland
-- equivalent): cheatsheet (Mod+/), overview (Mod+O), shortcuts-inhibit
-- (Mod+Shift+Escape), window height resize for tiled windows.

-- Launchers
bind("Return", run("kitty"))
bind("T", run("vicinae vicinae://launch/applications/kitty"))
bind("B", run("vicinae vicinae://launch/applications/firefox"))
bind("E", run("vicinae vicinae://launch/applications/org.gnome.Nautilus"))
bind("SHIFT + SPACE", run("1password --quick-access"))
bind("SPACE", run("vicinae toggle"))
bind("V", run("vicinae vicinae://launch/clipboard/history"))
bind("comma", run("noctalia msg settings-toggle"))
hl.bind("ALT + Tab", run("noctalia msg window-switcher"))
bind("CTRL + Q", run("noctalia msg session lock"))

-- Session and window state
bind("Q", hl.dsp.window.close())
bind("Escape", hl.dsp.exit())
bind("F", hl.dsp.window.fullscreen({ mode = "maximized" }))
-- Edge to edge: fullscreen geometry, but the app is not told it is fullscreen.
bind("M", hl.dsp.window.fullscreen_state({ internal = 2, client = 0 }))
bind("SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind("G", hl.dsp.window.float({ action = "toggle" }))
bind("SHIFT + G", hl.dsp.window.cycle_next({ floating = true }))
bind("P", hl.dsp.window.pin())
bind("F1", hl.dsp.window.cycle_next())

-- Minimize: park the window on a special workspace and toggle it back.
bind("W", hl.dsp.window.move({ workspace = "special:minimized", follow = false }))
bind("SHIFT + W", hl.dsp.workspace.toggle_special("minimized"))

-- Screenshots
hl.bind("Print", run("noctalia msg screenshot-fullscreen"))
bind("Print", run("noctalia msg screenshot-region"))
bind("SHIFT + Print", run("noctalia msg screenshot-annotate"))
local shots = "--annotate --directory '~/Pictures/Screenshots'"
bind("0", hl.dsp.submap("screencapture"))
hl.define_submap("screencapture", "reset", function()
  hl.bind("1", run("noctalia msg screenshot-region " .. shots))
  hl.bind("2", run("noctalia msg screenshot-window " .. shots))
  hl.bind("3", run("noctalia msg screenshot-fullscreen " .. shots))
  hl.bind("4", run("noctalia msg screenshot-region --no-annotate --copy-to-clipboard --no-save-to-file"))
  hl.bind("Escape", hl.dsp.submap("reset"))
end)

-- The scrolling layout ignores the generic directional dispatchers for tiled
-- windows, so route those through its layout messages and keep the generic
-- ones for floating windows.
local function floating()
  local w = hl.get_active_window()
  return w ~= nil and w.floating
end
local dirs = { left = "l", right = "r", up = "u", down = "d" }

-- Focus left/right
local function focus_dir(name)
  return function()
    if floating() then
      hl.dispatch(hl.dsp.focus({ direction = name }))
    else
      hl.dispatch(hl.dsp.layout("focus " .. dirs[name]))
    end
  end
end
-- Focus up/down, falling through to the next/previous workspace at the edge
local function focus_or_workspace(name, rel)
  return function()
    if floating() then
      hl.dispatch(hl.dsp.focus({ direction = name }))
      return
    end
    local before = hl.get_active_window()
    hl.dispatch(hl.dsp.layout("focus " .. dirs[name]))
    local after = hl.get_active_window()
    if before == nil or after == nil or before.address == after.address then
      hl.dispatch(hl.dsp.focus({ workspace = rel }))
    end
  end
end
-- Move the column left/right; move the window up/down within its column and
-- fall through to the next/previous workspace at the edge.
local function pos(w)
  local at = w.at
  if type(at) == "table" then
    return tostring(at.x or at[1]) .. "," .. tostring(at.y or at[2])
  end
  return tostring(at)
end
local function move_dir(name, rel)
  return function()
    if not floating() and (name == "left" or name == "right") then
      hl.dispatch(hl.dsp.layout("swapcol " .. dirs[name]))
      return
    end
    local w = hl.get_active_window()
    if w == nil or rel == nil then
      hl.dispatch(hl.dsp.window.move({ direction = name }))
      return
    end
    local before = pos(w)
    hl.dispatch(hl.dsp.window.move({ direction = name }))
    local after = hl.get_active_window()
    if after == nil or pos(after) == before then
      hl.dispatch(hl.dsp.window.move({ workspace = rel }))
    end
  end
end
-- Swap with the neighbour
local function swap_dir(name)
  return function()
    if not floating() and (name == "left" or name == "right") then
      hl.dispatch(hl.dsp.layout("swapcol " .. dirs[name]))
    else
      hl.dispatch(hl.dsp.window.swap({ direction = name }))
    end
  end
end

for key, dir in pairs({
  left = "left",
  right = "right",
  up = "up",
  down = "down",
  H = "left",
  L = "right",
  K = "up",
  J = "down",
}) do
  if dir == "up" then
    bind(key, focus_or_workspace(dir, "e-1"))
  elseif dir == "down" then
    bind(key, focus_or_workspace(dir, "e+1"))
  else
    bind(key, focus_dir(dir))
  end
  bind("CTRL + " .. key, move_dir(dir, dir == "up" and "r-1" or dir == "down" and "r+1" or nil))
  bind("ALT + " .. key, swap_dir(dir))
  -- Monitors
  bind("SHIFT + " .. key, hl.dsp.focus({ monitor = dir }))
  bind("SHIFT + CTRL + " .. key, hl.dsp.window.move({ monitor = dir }))
end

-- Consume the window into / expel it from the neighbouring column
bind("bracketleft", hl.dsp.window.move({ direction = "left" }))
bind("bracketright", hl.dsp.window.move({ direction = "right" }))

-- Resize: column width in the scrolling layout, plain resize when floating.
local function resize(dx, dy, col)
  return function()
    if floating() then
      hl.dispatch(hl.dsp.window.resize({ x = dx, y = dy, relative = true }))
    else
      hl.dispatch(hl.dsp.layout("colresize " .. col))
    end
  end
end
bind("minus", resize(-100, 0, "-0.1"))
bind("equal", resize(100, 0, "+0.1"))
bind("SHIFT + minus", resize(0, -100, "-0.1"))
bind("SHIFT + equal", resize(0, 100, "+0.1"))
bind("R", hl.dsp.layout("colresize +conf"))
bind("SHIFT + R", hl.dsp.layout("colresize -conf"))

-- Workspaces (e+1/e-1 step through existing workspaces only; Mod+1..9 creates)
for i = 1, 9 do
  bind(tostring(i), hl.dsp.focus({ workspace = i }))
  bind("CTRL + " .. i, hl.dsp.window.move({ workspace = i }))
end
bind("mouse_down", hl.dsp.focus({ workspace = "e+1" }))
bind("mouse_up", hl.dsp.focus({ workspace = "e-1" }))
bind("CTRL + mouse_down", hl.dsp.window.move({ workspace = "e+1" }))
bind("CTRL + mouse_up", hl.dsp.window.move({ workspace = "e-1" }))
bind("mouse_right", hl.dsp.focus({ direction = "right" }))
bind("mouse_left", hl.dsp.focus({ direction = "left" }))

-- Scratchpads: a special workspace per pad, spawned on first use.
local function scratchpad(name, class, cmd)
  return function()
    local exists = false
    for _, w in ipairs(hl.get_windows()) do
      if w.class == class then
        exists = true
      end
    end
    if exists then
      hl.dispatch(hl.dsp.workspace.toggle_special(name))
    else
      hl.dispatch(hl.dsp.exec_cmd(cmd))
    end
  end
end
hl.bind("ALT + SPACE", scratchpad("terminal", "scratchpad-terminal", "kitty --class scratchpad-terminal"))
hl.bind("ALT + M", scratchpad("music", "sone", "sone"))

-- Mouse move / resize
bind("mouse:272", hl.dsp.window.drag(), { mouse = true })
bind("mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Media, volume and brightness keys, routed through Noctalia
local locked = { locked = true }
local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", run("noctalia msg volume-up"), held)
hl.bind("XF86AudioLowerVolume", run("noctalia msg volume-down"), held)
hl.bind("XF86MonBrightnessUp", run("noctalia msg brightness-up"), held)
hl.bind("XF86MonBrightnessDown", run("noctalia msg brightness-down"), held)
hl.bind("XF86AudioMute", run("noctalia msg volume-mute"), locked)
hl.bind("XF86AudioMicMute", run("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), locked)
hl.bind("XF86AudioPlay", run("noctalia msg media toggle"), locked)
hl.bind("XF86AudioPause", run("noctalia msg media pause"), locked)
hl.bind("XF86AudioStop", run("noctalia msg media stop"), locked)
hl.bind("XF86AudioNext", run("noctalia msg media next"), locked)
hl.bind("XF86AudioPrev", run("noctalia msg media previous"), locked)

--------------------------------
---- WINDOWS AND LAYERS ----
--------------------------------
hl.window_rule({
  name = "ignore-maximize-requests",
  match = { class = ".*" },
  suppress_event = "maximize",
})

hl.window_rule({
  name = "noctalia",
  match = { class = "^dev\\.noctalia\\.Noctalia$" },
  float = true,
  size = "1020 900",
})

hl.window_rule({
  name = "picture-in-picture",
  match = { title = "^(Picture-in-Picture|Picture in picture)$" },
  float = true,
  pin = true,
})

hl.window_rule({
  name = "messengers",
  match = { class = "^(signal|com\\.github\\.dagmoller\\.whatsapp-electron|org\\.telegram\\.desktop)$" },
  float = true,
  size = "monitor_w*0.5 monitor_h*0.8",
  no_screen_share = true,
})

hl.window_rule({
  name = "onepassword",
  match = { class = "^com\\.onepassword\\.OnePassword$" },
  float = true,
  size = "monitor_w*0.5 monitor_h*0.6",
  no_screen_share = true,
})

hl.window_rule({
  name = "nautilus",
  match = { class = "^org\\.gnome\\.Nautilus$" },
  float = true,
  size = "monitor_w*0.5 monitor_h*0.6",
})

hl.window_rule({
  name = "scratchpad-terminal",
  match = { class = "^scratchpad-terminal$" },
  workspace = "special:terminal",
  float = true,
  size = "monitor_w*0.88 monitor_h*0.88",
  center = true,
})

hl.window_rule({
  name = "scratchpad-music",
  match = { class = "^sone$" },
  workspace = "special:music",
  float = true,
  size = "monitor_w*0.8 monitor_h*0.8",
  center = true,
})

hl.layer_rule({
  name = "noctalia-blur",
  match = { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd)$" },
  blur = true,
  ignore_alpha = 0.5,
})
