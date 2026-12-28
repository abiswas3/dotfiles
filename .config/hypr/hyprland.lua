-- This is an example Hyprland Lua config file.
-- Refer to the wiki for more information.
-- https://wiki.hypr.land/Configuring/Start/

-- Please note not all available settings / options are set here.
-- For a full list, see the wiki

-- You can (and should!!) split this configuration into multiple files
-- Create your files separately and then require them like this:
-- require("myColors")

------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = "auto",
})

hl.monitor({
  output = "DP-1",
  mode = "3440x1440@60",
  position = "0x0",
  scale = "1",
})

hl.monitor({
  output = "eDP-1",
  mode = "preferred",
  position = "3440x0",
  scale = "1",
  disabled = false,
})

-----------------------
---- LAPTOP LID ----
-----------------------
-- Goal: when I close the laptop lid, the laptop panel (eDP-1) should be turned
-- OFF completely, so Hyprland has only one monitor (the Dell, DP-1) and the
-- workspace that lived on the laptop screen is no longer "active" anywhere.
-- When I open the lid, the panel comes back on.
--
-- Background:
--   * The lid is a "switch" input device. `hyprctl devices` lists it under
--     "Switches" as "Lid Switch". The name below must match that exactly.
--   * Without these binds, closing the lid does nothing in Hyprland: eDP-1
--     stays enabled, and the system does not suspend either, because
--     systemd-logind ignores the lid while an external monitor is connected.
--   * `switch:on:...`  = the switch turned ON  = lid CLOSED.
--     `switch:off:...` = the switch turned OFF = lid OPEN.
--     (This is the usual meaning on laptops. If it's backwards on another
--     machine, swap the two binds.)
--   * { locked = true } makes the bind work even when the screen is locked
--     (hyprlock), otherwise the lid would be ignored on the lock screen.
--   * Docs/discussion I based this on:
--       https://forum.hypr.land/t/disabling-a-monitor-with-the-new-lua-config/1600
--       https://forum.hypr.land/t/recovery-from-zero-monitors-clamshell-mode-setup/1658
--
-- Known catch: reloading the config (saving this file) re-applies the monitor
-- rules at the top, which turns eDP-1 back on, even if the lid is closed.
-- Closing and reopening the lid fixes it.
--
-- Safety: this only ever disables eDP-1 (the laptop panel), never DP-1, so the
-- Dell always stays on. Don't use this on a laptop with no external monitor,
-- because then closing the lid would leave zero monitors.

-- Lid CLOSED -> turn the laptop panel off.
hl.bind("switch:on:Lid Switch", function()
  hl.monitor({
    output = "eDP-1",
    disabled = true,
  })
end, { locked = true })

-- Lid OPEN -> turn the laptop panel back on.
-- These values must match the eDP-1 block in the MONITORS section above,
-- so the panel returns to the same place: right of the Dell (x = 3440).
hl.bind("switch:off:Lid Switch", function()
  hl.monitor({
    output = "eDP-1",
    mode = "preferred",
    position = "3440x0",
    scale = "1",
    disabled = false,
  })
end, { locked = true })

---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal = "kitty"
local fileManager = "nemo"
local browser = "chromium --force-device-scale-factor=1.25"
-- local music = "spotify"
-- local notion = browser .. " --app=https://notion.so"
-- local ai = browser .. " --app=https://chatgpt.com"

-- rofi
local launcher = "rofi -show drun -show-icons -theme ~/.config/rofi/themes/launcher.rasi"
local runner = "rofi -show run"
local calculator = "rofi -show calc -modi calc -no-show-match -no-sort"
local emojiSearch = "rofi -modi emoji -show emoji"
local clipboardHistory = "cliphist list | rofi -dmenu | cliphist decode | wl-copy"

-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
hl.on("hyprland.start", function()
  hl.exec_cmd("waybar")
  hl.exec_cmd("wpaperd -d")
  hl.exec_cmd("systemctl --user start hyprpolkitagent") -- GUI auth prompts
  hl.exec_cmd("hypridle")                               -- idle -> lock/dpms
  hl.exec_cmd("wl-paste --watch cliphist store")        -- clipboard history (Alt+Shift+C)
  -- hl.exec_cmd("hyprctl setcursor Bibata-Modern-Ice 30")
  -- hl.exec_cmd("playerctld daemon")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "30")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")

-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
  general = {
    gaps_in = 5,
    gaps_out = 10,

    border_size = 3,

    col = {
      active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
      inactive_border = "rgba(595959aa)",
    },

    -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
    resize_on_border = false,

    -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
    allow_tearing = false,

    -- keep same outer gaps for single/maximized windows
    float_gaps = -1,

    layout = "dwindle",
  },

  decoration = {
    rounding = 10,
    rounding_power = 2,

    -- Change transparency of focused and unfocused windows
    active_opacity = 1,
    inactive_opacity = 1,

    shadow = {
      enabled = true,
      range = 4,
      render_power = 3,
      color = 0xee1a1a1a,
    },

    blur = {
      enabled = false,
      size = 3,
      passes = 1,
      vibrancy = 0.1696,
    },
  },

  animations = {
    enabled = true,
  },
})

-- Default curves and animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

-- Default springs
hl.curve("easy", { type = "spring", mass = 1, stiffness = 71.2633, dampening = 15.8273644 })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, spring = "easy", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })

-- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
  dwindle = {
    preserve_split = true, -- You probably want this
  },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
  master = {
    new_status = "master",
  },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
hl.config({
  scrolling = {
    fullscreen_on_one_column = true,
  },
})

----------------
----  MISC  ----
----------------

hl.config({
  misc = {
    force_default_wallpaper = 0,   -- Set to 0 or 1 to disable the anime mascot wallpapers
    disable_hyprland_logo = false, -- If true disables the random hyprland logo / anime girl background. :(
  },
})

---------------
---- INPUT ----
---------------

hl.config({
  input = {
    kb_layout = "us",
    kb_variant = "",
    kb_model = "",
    kb_options = "ctrl:nocaps",
    kb_rules = "",

    repeat_rate = 25,
    repeat_delay = 300,

    follow_mouse = 1,

    sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

    touchpad = {
      natural_scroll = false,
      scroll_factor = 0.7,         -- make scrolling with touchpad slower
      clickfinger_behavior = true, -- 2-finger physical click = right-click (Mac-like)
    },
  },
})

hl.gesture({
  fingers = 3,
  direction = "horizontal",
  action = "workspace",
})

-- Example per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
  name = "epic-mouse-v1",
  sensitivity = -0.5,
})

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "ALT"           -- swapped with Super: Alt is now the main modifier
local secondMod = "ALT + SHIFT" -- Alt + SHIFT as the second modifier
local cmdMod = "SUPER"

-- Example binds, see https://wiki.hypr.land/Configuring/Basics/Binds/ for more
hl.bind(mainMod .. " + B", hl.dsp.window.close())
hl.bind(mainMod .. " + Q", hl.dsp.window.close())

-- macOS-style app shortcuts
hl.bind(cmdMod .. " + C", hl.dsp.send_shortcut({ mods = "CTRL", key = "C", window = "activewindow" }))
hl.bind(cmdMod .. " + SHIFT + C", hl.dsp.send_shortcut({ mods = "CTRL + SHIFT", key = "C", window = "activewindow" }))
hl.bind(cmdMod .. " + V", hl.dsp.send_shortcut({ mods = "CTRL", key = "V", window = "activewindow" }))
hl.bind(cmdMod .. " + X", hl.dsp.send_shortcut({ mods = "CTRL", key = "X", window = "activewindow" }))
hl.bind(cmdMod .. " + Z", hl.dsp.send_shortcut({ mods = "CTRL", key = "Z", window = "activewindow" }))
hl.bind(cmdMod .. " + R", hl.dsp.send_shortcut({ mods = "CTRL", key = "R", window = "activewindow" }))
hl.bind(cmdMod .. " + SHIFT + R", hl.dsp.send_shortcut({ mods = "CTRL + SHIFT", key = "R", window = "activewindow" }))
hl.bind(cmdMod .. " + left", hl.dsp.send_shortcut({ mods = "", key = "Home", window = "activewindow" }))
hl.bind(cmdMod .. " + right", hl.dsp.send_shortcut({ mods = "", key = "End", window = "activewindow" }))

-- Reload Hyprland config (like i3's mod+shift+r)
hl.bind(secondMod .. " + R", hl.dsp.exec_cmd("hyprctl reload"))

-- rofi menus
hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd(launcher))
hl.bind(secondMod .. " + Space", hl.dsp.exec_cmd(runner))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd(calculator))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(emojiSearch))
hl.bind(secondMod .. " + C", hl.dsp.exec_cmd(clipboardHistory))

-- apps
-- hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + F", hl.dsp.exec_cmd(fileManager))
-- hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(music))
-- hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(ai))

-- hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + v", hl.dsp.layout("togglesplit"))                       -- dwindle only
hl.bind(secondMod .. " + v", hl.dsp.layout("swapsplit"))                       -- swap the two halves of the current split
hl.bind(secondMod .. " + Return", hl.dsp.layout("movetoroot active unstable")) -- promote focused window in the Dwindle tree

-- Alt+Tab: rofi window switcher (clean self-contained theme)
hl.bind(mainMod .. " + Tab", hl.dsp.exec_cmd("~/.config/rofi/scripts/window-switcher.sh"))

-- Move focus with mainMod + arrow keys
-- hl.bind(mainMod .. " + h", hl.dsp.focus({ direction = "left" }))
-- hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "right" }))

local function workspaceIsScrolling()
  return hl.get_active_workspace().tiled_layout == "scrolling"
end

hl.bind(mainMod .. " + l", function()
  if workspaceIsScrolling() then
    hl.dispatch(hl.dsp.layout("focus r"))
  else
    hl.dispatch(hl.dsp.focus({ direction = "right" }))
  end
end)

hl.bind(mainMod .. " + h", function()
  if workspaceIsScrolling() then
    hl.dispatch(hl.dsp.layout("focus l"))
  else
    hl.dispatch(hl.dsp.focus({ direction = "left" }))
  end
end)

local function workspaceIsMonocle()
  return hl.get_active_workspace().tiled_layout == "monocle"
end

hl.bind(mainMod .. " + j", function()
  if workspaceIsMonocle() then
    hl.dispatch(hl.dsp.layout("cyclenext"))
  else
    hl.dispatch(hl.dsp.focus({ direction = "down" }))
  end
end)

hl.bind(mainMod .. " + k", function()
  if workspaceIsMonocle() then
    hl.dispatch(hl.dsp.layout("cycleprev"))
  else
    hl.dispatch(hl.dsp.focus({ direction = "up" }))
  end
end)

-- Move window  with secondMod + arrow keys
-- hl.bind(secondMod .. " + h", hl.dsp.window.move({ direction = "left" }))
-- hl.bind(secondMod .. " + l", hl.dsp.window.move({ direction = "right" }))
hl.bind(secondMod .. " + k", hl.dsp.window.move({ direction = "up" }))
hl.bind(secondMod .. " + j", hl.dsp.window.move({ direction = "down" }))

hl.bind(secondMod .. " + l", function()
  if workspaceIsScrolling() then
    hl.dispatch(hl.dsp.layout("swapcol r"))
  else
    hl.dispatch(hl.dsp.window.move({ direction = "right" }))
  end
end)

hl.bind(secondMod .. " + h", function()
  if workspaceIsScrolling() then
    hl.dispatch(hl.dsp.layout("swapcol l"))
  else
    hl.dispatch(hl.dsp.window.move({ direction = "left" }))
  end
end)

-- Toggle window maximization
hl.bind(secondMod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
-- toggle floating
hl.bind(secondMod .. " + T", hl.dsp.window.float({ action = "toggle" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
  local key = i % 10 -- 10 maps to key 0
  hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
  hl.bind(secondMod .. " + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Submaps

-- power binds
hl.bind(secondMod .. " + P", hl.dsp.submap("⏻"))

hl.define_submap("⏻", function()
  -- sleep
  hl.bind("s", function()
    hl.dispatch(hl.dsp.exec_cmd("systemctl suspend"))
    hl.dispatch(hl.dsp.submap("reset"))
  end)

  -- lock
  hl.bind("l", function()
    hl.dispatch(hl.dsp.exec_cmd("loginctl lock-session"))
    hl.dispatch(hl.dsp.submap("reset"))
  end)

  -- shutdown (hyprshutdown not installed; use systemctl directly, like waybar's power-menu.sh)
  hl.bind("p", hl.dsp.exec_cmd("systemctl poweroff"))

  -- reboot
  hl.bind("r", hl.dsp.exec_cmd("systemctl reboot"))

  -- logout
  hl.bind("SHIFT + l", hl.dsp.exec_cmd("loginctl terminate-user $USER"))

  -- Use `reset` to go back to the global submap
  hl.bind("escape", hl.dsp.submap("reset"))
end)

-- wallpaper binds
hl.bind(secondMod .. " + W", hl.dsp.submap(""))

hl.define_submap("", function()
  -- next wallpaper
  hl.bind("l", hl.dsp.exec_cmd("wpaperctl next"))

  -- previous wallpaper
  hl.bind("h", hl.dsp.exec_cmd("wpaperctl previous"))

  -- Use `reset` to go back to the global submap
  hl.bind("escape", hl.dsp.submap("reset"))
end)

-- resize submap: mainMod + R, then hjkl to resize the focused tile (hold to repeat), Esc/Return to exit
hl.bind(mainMod .. " + R", hl.dsp.submap("resize"))

hl.define_submap("resize", function()
  local step = 40 -- pixels per press

  -- l/h = wider/narrower, j/k = taller/shorter
  hl.bind("l", hl.dsp.window.resize({ x = step, y = 0, relative = true }), { repeating = true })
  hl.bind("h", hl.dsp.window.resize({ x = -step, y = 0, relative = true }), { repeating = true })
  hl.bind("j", hl.dsp.window.resize({ x = 0, y = step, relative = true }), { repeating = true })
  hl.bind("k", hl.dsp.window.resize({ x = 0, y = -step, relative = true }), { repeating = true })

  -- Use `reset` to go back to the global submap
  hl.bind("escape", hl.dsp.submap("reset"))
  hl.bind("Return", hl.dsp.submap("reset"))
end)

-- Laptop multimedia keys for volume and LCD brightness
hl.bind(
  "XF86AudioRaiseVolume",
  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
  { locked = true, repeating = true }
)
hl.bind(
  "XF86AudioLowerVolume",
  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
  { locked = true, repeating = true }
)
hl.bind(
  "XF86AudioMute",
  hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
  { locked = true, repeating = true }
)
hl.bind(
  "XF86AudioMicMute",
  hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
  { locked = true, repeating = true }
)

-- Keyboard volume controls (no media keys on this board): mainMod (Alt) + = / - / m
hl.bind(
  mainMod .. " + equal",
  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
  { locked = true, repeating = true }
)
hl.bind(
  mainMod .. " + minus",
  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
  { locked = true, repeating = true }
)
hl.bind(mainMod .. " + m", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- Screenshots (grim + slurp), matching the old i3 Print-key scheme
-- Print        -> select a region, copy to clipboard
-- SHIFT+Print  -> whole screen, copy to clipboard
-- CTRL+Print   -> select a region, save to ~/Pictures/Screenshots/
hl.bind("Print", hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("grim - | wl-copy"))
hl.bind(
  "CTRL + Print",
  hl.dsp.exec_cmd(
    'mkdir -p ~/Pictures/Screenshots && grim -g "$(slurp)" ~/Pictures/Screenshots/"$(date +%Y-%m-%d_%H-%M-%S)".png'
  )
)

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- Workspace rules
hl.workspace_rule({
  workspace = "2",
  layout = "dwindle",
})

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

hl.window_rule({
  -- Ignore maximize requests from all apps. You'll probably like this.
  name = "suppress-maximize-events",
  match = { class = ".*" },

  suppress_event = "maximize",
})

hl.window_rule({
  -- Fix some dragging issues with XWayland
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
  name = "ghostty",
  match = { class = "com.mitchellh.ghostty" },

  -- opacity = "0.9 override 0.8 override",
})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Hyprland-run windowrule
hl.window_rule({
  name = "move-hyprland-run",
  match = { class = "hyprland-run" },

  move = "20 monitor_h-120",
  float = true,
})
