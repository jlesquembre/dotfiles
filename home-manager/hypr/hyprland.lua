-- Hyprland Lua config
-- Ported from home-manager/sway.nix keybindings.

local mod = "SUPER"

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

local function move_current_tab_to_workspace(workspace)
  local win = hl.get_active_window()
  if not win or not win.address then
    return
  end

  local selector = "address:" .. tostring(win.address)
  hl.dispatch(hl.dsp.window.move({ window = selector, out_of_group = true }))
  hl.dispatch(hl.dsp.window.move({ window = selector, workspace = workspace, follow = false }))
end

hl.bind(mod .. " + SHIFT + 1", function()
  move_current_tab_to_workspace("1")
end, { description = "Send window/tab to workspace 1" })
hl.bind(mod .. " + SHIFT + 2", function()
  move_current_tab_to_workspace("2")
end, { description = "Send window/tab to workspace 2" })
hl.bind(mod .. " + SHIFT + 3", function()
  move_current_tab_to_workspace("3")
end, { description = "Send window/tab to workspace 3" })
hl.bind(mod .. " + SHIFT + 4", function()
  move_current_tab_to_workspace("4")
end, { description = "Send window/tab to workspace 4" })
hl.bind(mod .. " + SHIFT + 5", function()
  move_current_tab_to_workspace("5")
end, { description = "Send window/tab to workspace 5" })
hl.bind(mod .. " + SHIFT + 6", function()
  move_current_tab_to_workspace("6")
end, { description = "Send window/tab to workspace 6" })
hl.bind(mod .. " + SHIFT + 7", function()
  move_current_tab_to_workspace("7")
end, { description = "Send window/tab to workspace 7" })
hl.bind(mod .. " + SHIFT + 8", function()
  move_current_tab_to_workspace("8")
end, { description = "Send window/tab to workspace 8" })
hl.bind(mod .. " + SHIFT + 9", function()
  move_current_tab_to_workspace("9")
end, { description = "Send window/tab to workspace 9" })
hl.bind(mod .. " + SHIFT + 0", function()
  move_current_tab_to_workspace("10")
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
-- Monitor profiles (replaces kanshi). The first profile whose `match` is found
-- in an external monitor's description (or equals its name) wins. Unknown
-- externals keep the internal panel on. Mod+Shift+I overrides the profile's
-- internal-panel state until the next hotplug.
local monitor_profiles = {
  { match = "Dell Inc. DELL S2722QC 54PYLD3", scale = 1.5, internal = false },
  { match = "Goldstar Company Ltd LG HDR 4K 0x0000972A", scale = 1.7, internal = false },
  { match = "Goldstar Company Ltd LG ULTRAWIDE 0x00003BCB", internal = false },
  { match = "HDMI-A-2", internal = false },
}

-- Runtime monitor changes are applied via config reload: a monitor that was
-- disabled when Hyprland first connected it (startup, resume) cannot be
-- re-enabled by hl.monitor() at runtime in 0.57.2, only by a reload.
-- State survives reloads in a runtime file: line 1 = sorted external output
-- names, line 2 = internal override ("on", "off" or empty). Enabling/disabling
-- eDP also fires monitor.added/removed, so hotplug only counts when the
-- external set changes.
local state_file = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/hypr-monitor-state"

local function read_state()
  local f = io.open(state_file, "r")
  if not f then
    return nil, nil
  end
  local sig = f:read("l")
  local ov = f:read("l")
  f:close()
  if ov == "on" then
    return sig, true
  elseif ov == "off" then
    return sig, false
  end
  return sig, nil
end

local function write_state(sig, override)
  local f = io.open(state_file, "w")
  if f then
    f:write(sig, "\n", override == nil and "" or (override and "on" or "off"), "\n")
    f:close()
  end
end

local function find_profile(m)
  for _, p in ipairs(monitor_profiles) do
    if m.name == p.match or (m.description or ""):find(p.match, 1, true) then
      return p
    end
  end
  return nil
end

local function scan_monitors()
  local internal, externals, names = nil, {}, {}
  for _, m in ipairs(hl.get_monitors({ all = true }) or {}) do
    if m.name:match("^eDP") then
      internal = m
    else
      table.insert(externals, m)
      table.insert(names, m.name)
    end
  end
  table.sort(names)
  return internal, externals, table.concat(names, ",")
end

-- Declares rules for the current outputs. Runs on every config (re)load.
local function apply_monitor_profiles()
  local internal, externals, sig = scan_monitors()

  local internal_on = true
  for _, m in ipairs(externals) do
    local p = find_profile(m)
    hl.monitor({
      output = m.name,
      mode = "preferred",
      position = p and "0x0" or "auto",
      scale = p and p.scale or "auto",
    })
    if p and p.internal == false then
      internal_on = false
    end
  end

  local saved_sig, override = read_state()
  if saved_sig ~= sig or #externals == 0 then
    override = nil
  end
  write_state(sig, override)
  if override ~= nil then
    internal_on = override
  end

  if internal then
    hl.monitor({
      output = internal.name,
      disabled = not internal_on,
      mode = "preferred",
      position = "auto",
      scale = "auto",
    })
  end
end

local function toggle_external_only()
  local internal, externals, sig = scan_monitors()
  if not internal or #externals == 0 then
    return
  end
  write_state(sig, not internal.enabled)
  hl.dispatch(hl.dsp.reload_config())
end

local function on_hotplug(m)
  local external_event = type(m) == "userdata" or type(m) == "table"
  external_event = external_event and m.name ~= nil and not m.name:match("^eDP")
  local _, _, sig = scan_monitors()
  local saved_sig = read_state()
  if external_event or sig ~= saved_sig then
    hl.dispatch(hl.dsp.reload_config())
  end
end

apply_monitor_profiles()
hl.on("monitor.added", on_hotplug)
hl.on("monitor.removed", on_hotplug)

hl.bind(mod .. " + SHIFT + I", toggle_external_only, { description = "Toggle external-only vs all monitors" })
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
-- Mod+T behavior:
-- - not grouped: create/join a group in `direction`
-- - grouped with >1 members: move only current window out
-- - grouped with 1 member: toggle to dissolve the singleton group
local function group_if_not_grouped(direction)
  local win = hl.get_active_window()
  if not win then
    return
  end

  if win.group ~= nil then
    local members = win.group.members or {}
    if #members <= 1 then
      hl.dispatch(hl.dsp.group.toggle())
    else
      hl.dispatch(hl.dsp.window.move({ out_of_group = true }))
    end
  else
    hl.dispatch(hl.dsp.group.toggle())
  end
end

hl.bind(mod .. " + T", function()
  group_if_not_grouped("r")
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

-- 6. Window focus (sway-like hjkl)
hl.bind(mod .. " + H", hl.dsp.focus({ direction = "left" }), { description = "Focus window left" })
hl.bind(mod .. " + J", hl.dsp.focus({ direction = "down" }), { description = "Focus window down" })
hl.bind(mod .. " + K", hl.dsp.focus({ direction = "up" }), { description = "Focus window up" })
hl.bind(mod .. " + L", hl.dsp.focus({ direction = "right" }), { description = "Focus window right" })

-- Keep Sway muscle memory: move window with Mod+Shift+H/J/K/L
hl.bind(mod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left" }), { description = "Move window left" })
hl.bind(mod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down" }), { description = "Move window down" })
hl.bind(mod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }), { description = "Move window up" })
hl.bind(mod .. " + SHIFT + L", hl.dsp.window.move({ direction = "right" }), { description = "Move window right" })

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
