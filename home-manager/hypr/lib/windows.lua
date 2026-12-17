-- Window / tab helpers.

local M = {}

-- Pull the active window out of its group (if any) and send it to
-- `workspace` without following it.
function M.move_current_tab_to_workspace(workspace)
  local win = hl.get_active_window()
  if not win or not win.address then
    return
  end

  local selector = "address:" .. tostring(win.address)
  hl.dispatch(hl.dsp.window.move({ window = selector, out_of_group = true }))
  hl.dispatch(hl.dsp.window.move({ window = selector, workspace = workspace, follow = false }))
end

-- Group toggle:
-- - not grouped: create/join a group in `direction`
-- - grouped with >1 members: move only current window out
-- - grouped with 1 member: toggle to dissolve the singleton group
function M.group_if_not_grouped(direction)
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

return M
