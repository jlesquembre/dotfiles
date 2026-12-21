-- Hyprland Lua config
-- Ported from home-manager/sway.nix keybindings.

local mod = "SUPER"
local monitors = require("lib.monitors")
local windows = require("lib.windows")

-- Keyboard layout
hl.config({
  general = {
    layout = "master",
    border_size = 1,
    gaps_in = 2,
    gaps_out = 2,
  },
  input = {
    kb_layout = "isodev",
  },
  binds = {
    movefocus_cycles_groupfirst = true,
    workspace_back_and_forth = true,
  },
  group = {
    auto_group = true,
    insert_after_current = true,
    focus_removed_window = true,
    groupbar = {
      enabled = true,
      height = 20,
      font_size = 11,
      gradients = false,
      indicator_height = 3,
      text_color = "rgba(ffffffff)",
      ["col.active"] = "rgba(89b4faff)",
      ["col.inactive"] = "rgba(585b70ff)",
      ["col.locked_active"] = "rgba(f38ba8ff)",
      ["col.locked_inactive"] = "rgba(313244ff)",
    },
  },
})

-- Auto-group browser windows so new windows open as tabs/groups.
hl.window_rule({
  match = { class = "^google-chrome$" },
  group = "set",
})
hl.window_rule({
  match = { class = "^chromium-browser$" },
  group = "set",
})

-- Keep mpv startup/render transition immediate and avoid compositor effects.
hl.window_rule({
  match = { class = "^mpv$" },
  no_anim = true,
  no_blur = true,
  opaque = true,
})

-- Make animations snappier (higher speed = shorter/faster animations).
hl.curve("quick", { type = "bezier", points = { { 0.15, 0.0 }, { 0.1, 1.0 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1.0 } } })

hl.animation({ leaf = "global", enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "quick" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "quick" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "almostLinear", style = "fade" })

-- 1. Launchers / terminals
hl.bind(mod .. " + SPACE", hl.dsp.exec_cmd("ghostty -e fish"), { description = "Open Ghostty (fish)" })
hl.bind(mod .. " + SHIFT + SPACE", hl.dsp.exec_cmd("alacritty"), { description = "Open Alacritty" })
hl.bind(mod .. " + D", hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"), { description = "Toggle launcher" })
hl.bind(
  mod .. " + SLASH",
  hl.dsp.exec_cmd("noctalia msg panel-toggle kenn/keybind-cheatsheet:cheatsheet"),
  { description = "Toggle keybind cheatsheet" }
)

-- 2. Workspaces
hl.bind(mod .. " + 1", hl.dsp.focus({ workspace = "1" }), { description = "Focus workspace 1" })
hl.bind(mod .. " + 2", hl.dsp.focus({ workspace = "2" }), { description = "Focus workspace 2" })
hl.bind(mod .. " + 3", hl.dsp.focus({ workspace = "3" }), { description = "Focus workspace 3" })
hl.bind(mod .. " + 4", hl.dsp.focus({ workspace = "4" }), { description = "Focus workspace 4" })
hl.bind(mod .. " + 5", hl.dsp.focus({ workspace = "5" }), { description = "Focus workspace 5" })
hl.bind(mod .. " + 6", hl.dsp.focus({ workspace = "6" }), { description = "Focus workspace 6" })
hl.bind(mod .. " + 7", hl.dsp.focus({ workspace = "7" }), { description = "Focus workspace 7" })
hl.bind(mod .. " + 8", hl.dsp.focus({ workspace = "8" }), { description = "Focus workspace 8" })
hl.bind(mod .. " + 9", hl.dsp.focus({ workspace = "9" }), { description = "Focus workspace 9" })
hl.bind(mod .. " + 0", hl.dsp.focus({ workspace = "10" }), { description = "Focus workspace 10" })

hl.bind(mod .. " + SHIFT + 1", function()
  windows.move_current_tab_to_workspace("1")
end, { description = "Send window/tab to workspace 1" })
hl.bind(mod .. " + SHIFT + 2", function()
  windows.move_current_tab_to_workspace("2")
end, { description = "Send window/tab to workspace 2" })
hl.bind(mod .. " + SHIFT + 3", function()
  windows.move_current_tab_to_workspace("3")
end, { description = "Send window/tab to workspace 3" })
hl.bind(mod .. " + SHIFT + 4", function()
  windows.move_current_tab_to_workspace("4")
end, { description = "Send window/tab to workspace 4" })
hl.bind(mod .. " + SHIFT + 5", function()
  windows.move_current_tab_to_workspace("5")
end, { description = "Send window/tab to workspace 5" })
hl.bind(mod .. " + SHIFT + 6", function()
  windows.move_current_tab_to_workspace("6")
end, { description = "Send window/tab to workspace 6" })
hl.bind(mod .. " + SHIFT + 7", function()
  windows.move_current_tab_to_workspace("7")
end, { description = "Send window/tab to workspace 7" })
hl.bind(mod .. " + SHIFT + 8", function()
  windows.move_current_tab_to_workspace("8")
end, { description = "Send window/tab to workspace 8" })
hl.bind(mod .. " + SHIFT + 9", function()
  windows.move_current_tab_to_workspace("9")
end, { description = "Send window/tab to workspace 9" })
hl.bind(mod .. " + SHIFT + 0", function()
  windows.move_current_tab_to_workspace("10")
end, { description = "Send window/tab to workspace 10" })

-- 3. Session / power
hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd("systemctl suspend"), { description = "Suspend system" })
hl.bind(mod .. " + SHIFT + B", hl.dsp.exec_cmd("noctalia msg session lock"), { description = "Lock session" })

-- Noctalia-themed confirmations (same actions).
hl.bind(
  mod .. " + O",
  hl.dsp.exec_cmd(
    'sh -lc \'ans=$(printf "No\\nYes" | noctalia dmenu -p "Reboot system?"); [ "$ans" = "Yes" ] && noctalia msg session reboot\''
  ),
  { description = "Reboot system (confirm)" }
)
hl.bind(
  mod .. " + SHIFT + O",
  hl.dsp.exec_cmd(
    'sh -lc \'ans=$(printf "No\\nYes" | noctalia dmenu -p "Power off system?"); [ "$ans" = "Yes" ] && noctalia msg session shutdown\''
  ),
  { description = "Power off system (confirm)" }
)

-- 4. Apps / tools
hl.bind(mod .. " + I", hl.dsp.exec_cmd("wdisplays"), { description = "Open display settings" })
-- Monitor profiles (replaces kanshi), see lib/monitors.lua.
local monitor_profiles = {
  { match = "Dell Inc. DELL S2722QC 54PYLD3", scale = 1.5, internal = false },
  { match = "Goldstar Company Ltd LG HDR 4K 0x0000972A", scale = 1.7, internal = false },
  { match = "Goldstar Company Ltd LG ULTRAWIDE 0x00003BCB", internal = false },
  { match = "HDMI-A-2", internal = false },
}

monitors.setup(monitor_profiles)

hl.bind(mod .. " + SHIFT + I", monitors.toggle_external_only, { description = "Toggle external-only vs all monitors" })
hl.bind(mod .. " + S", hl.dsp.exec_cmd("pavucontrol"), { description = "Open audio mixer" })
hl.bind(mod .. " + P", hl.dsp.exec_cmd("pass-menu"), { description = "Open password picker" })
hl.bind(mod .. " + SHIFT + P", hl.dsp.exec_cmd("pass-menu --otp"), { description = "Open OTP picker" })
hl.bind(
  mod .. " + U",
  hl.dsp.exec_cmd("noctalia msg panel-toggle clipboard"),
  { description = "Toggle clipboard panel" }
)
hl.bind(
  mod .. " + C",
  hl.dsp.exec_cmd(
    'sh -lc \'mkdir -p "$HOME/_screenshots" && grim -g "$(slurp)" - | satty --filename - --fullscreen --output-filename "$HOME/_screenshots/screenshot__\'\'$(date +%F_%H%M%S).png"\''
  ),
  { description = "Take region screenshot" }
)

-- 5. Tab/group workflow
hl.bind(mod .. " + T", function()
  windows.group_if_not_grouped("r")
end, { description = "Toggle group / detach current" })

-- Move only the focused tab/window out of its group.
hl.bind(
  mod .. " + SHIFT + T",
  hl.dsp.window.move({ out_of_group = true }),
  { description = "Move current out of group" }
)

-- Tab navigation
hl.bind(mod .. " + W", hl.dsp.group.next(), { description = "Focus next tab" })
hl.bind(mod .. " + SHIFT + W", hl.dsp.group.prev(), { description = "Focus previous tab" })
hl.bind(mod .. " + comma", hl.dsp.group.prev(), { description = "Focus previous tab" })
hl.bind(mod .. " + period", hl.dsp.group.next(), { description = "Focus next tab" })
hl.bind(mod .. " + SHIFT + comma", hl.dsp.group.move_window({ forward = false }), { description = "Move tab backward" })
hl.bind(mod .. " + SHIFT + period", hl.dsp.group.move_window({ forward = true }), { description = "Move tab forward" })

-- 6. Window focus (sway-like hjkl + arrow keys)
hl.bind(mod .. " + H", hl.dsp.focus({ direction = "left" }), { description = "Focus window left" })
hl.bind(mod .. " + J", hl.dsp.focus({ direction = "down" }), { description = "Focus window down" })
hl.bind(mod .. " + K", hl.dsp.focus({ direction = "up" }), { description = "Focus window up" })
hl.bind(mod .. " + L", hl.dsp.focus({ direction = "right" }), { description = "Focus window right" })
hl.bind(mod .. " + left", hl.dsp.focus({ direction = "left" }), { description = "Focus window left" })
hl.bind(mod .. " + down", hl.dsp.focus({ direction = "down" }), { description = "Focus window down" })
hl.bind(mod .. " + up", hl.dsp.focus({ direction = "up" }), { description = "Focus window up" })
hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }), { description = "Focus window right" })

-- Keep Sway muscle memory: move window with Mod+Shift+H/J/K/L (and arrow keys)
hl.bind(mod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left" }), { description = "Move window left" })
hl.bind(mod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down" }), { description = "Move window down" })
hl.bind(mod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }), { description = "Move window up" })
hl.bind(mod .. " + SHIFT + L", hl.dsp.window.move({ direction = "right" }), { description = "Move window right" })
hl.bind(mod .. " + SHIFT + left", hl.dsp.window.move({ direction = "left" }), { description = "Move window left" })
hl.bind(mod .. " + SHIFT + down", hl.dsp.window.move({ direction = "down" }), { description = "Move window down" })
hl.bind(mod .. " + SHIFT + up", hl.dsp.window.move({ direction = "up" }), { description = "Move window up" })
hl.bind(mod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }), { description = "Move window right" })

-- Move focused window INTO an existing group in a direction
hl.bind(mod .. " + CTRL + H", hl.dsp.window.move({ into_group = "l" }), { description = "Move window into left group" })
hl.bind(
  mod .. " + CTRL + J",
  hl.dsp.window.move({ into_group = "d" }),
  { description = "Move window into lower group" }
)
hl.bind(
  mod .. " + CTRL + K",
  hl.dsp.window.move({ into_group = "u" }),
  { description = "Move window into upper group" }
)
hl.bind(
  mod .. " + CTRL + L",
  hl.dsp.window.move({ into_group = "r" }),
  { description = "Move window into right group" }
)
hl.bind(
  mod .. " + CTRL + left",
  hl.dsp.window.move({ into_group = "l" }),
  { description = "Move window into left group" }
)
hl.bind(
  mod .. " + CTRL + down",
  hl.dsp.window.move({ into_group = "d" }),
  { description = "Move window into lower group" }
)
hl.bind(
  mod .. " + CTRL + up",
  hl.dsp.window.move({ into_group = "u" }),
  { description = "Move window into upper group" }
)
hl.bind(
  mod .. " + CTRL + right",
  hl.dsp.window.move({ into_group = "r" }),
  { description = "Move window into right group" }
)

-- 7. Mouse window move/resize (hold Mod and drag)
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Drag window with mouse" })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize window with mouse" })

-- 8. Media / brightness keys
hl.bind(
  "XF86AudioRaiseVolume",
  hl.dsp.exec_cmd("noctalia msg volume-up"),
  { repeating = true, description = "Raise volume" }
)
hl.bind(
  "XF86AudioLowerVolume",
  hl.dsp.exec_cmd("noctalia msg volume-down"),
  { repeating = true, description = "Lower volume" }
)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("noctalia msg volume-mute"), { description = "Toggle mute" })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("noctalia msg mic-mute"), { description = "Toggle microphone mute" })
hl.bind(
  "XF86MonBrightnessUp",
  hl.dsp.exec_cmd("noctalia msg brightness-up"),
  { repeating = true, description = "Raise brightness" }
)
hl.bind(
  "XF86MonBrightnessDown",
  hl.dsp.exec_cmd("noctalia msg brightness-down"),
  { repeating = true, description = "Lower brightness" }
)
