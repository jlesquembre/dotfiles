-- Monitor profiles (replaces kanshi).
--
-- Usage:
--   local monitors = require("lib.monitors")
--   monitors.setup({ { match = "<description or output name>", scale = 1.5, internal = false }, ... })
--   hl.bind(..., monitors.toggle_external_only)
--
-- The first profile whose `match` is found in an external monitor's
-- description (or equals its name) wins. Unknown externals keep the internal
-- panel on. toggle_external_only() overrides the profile's internal-panel
-- state until the external set changes.

local M = {}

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

local profiles = {}

local function find_profile(m)
  for _, p in ipairs(profiles) do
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

function M.toggle_external_only()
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

-- Applies profiles for the current outputs and watches hotplug events.
-- Call once per config load.
function M.setup(p)
  profiles = p or {}
  apply_monitor_profiles()
  hl.on("monitor.added", on_hotplug)
  hl.on("monitor.removed", on_hotplug)
end

return M
