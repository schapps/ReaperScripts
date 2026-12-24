-- @noindex
-- Shared by the Schtyle transport buttons, the background script, and Schtyle Settings.
local M = {MAX = 12, DEFAULT = {"40078", "50124", "40271"}}
local EXT = "Schtyle"
M.dir = reaper.GetResourcePath() .. "/Scripts/SPS Scripts/Themes/Schtyle Buttons/"

-- Actions are kept as text: a number for REAPER's own, "_RS..." or "_NAME" for scripts and extensions.
function M.load()
  local text, t = reaper.GetExtState(EXT, "buttons"), {}
  if text == "" then
    for i = 1, M.MAX do t[i] = M.DEFAULT[i] or "" end
  else
    for a in (text .. "|"):gmatch("(.-)|") do t[#t + 1] = a end
    for i = #t + 1, M.MAX do t[i] = "" end
  end
  return t
end
function M.save(t) reaper.SetExtState(EXT, "buttons", table.concat(t, "|", 1, M.MAX), true) end
function M.reset() reaper.DeleteExtState(EXT, "buttons", true) end

function M.command(action) -- 0 when empty or no longer installed
  if not action or action == "" then return 0 end
  return tonumber(action) or reaper.NamedCommandLookup(action)
end

function M.statesOn() return reaper.GetExtState(EXT, "states") ~= "0" end
function M.setStates(on) reaper.SetExtState(EXT, "states", on and "1" or "0", true) if on then M.watch() end end
function M.clockAuto() return reaper.GetExtState(EXT, "clock") ~= "0" end
function M.setClockAuto(on) reaper.SetExtState(EXT, "clock", on and "1" or "0", true) if on then M.watch() end end
function M.needed() return M.statesOn() or M.clockAuto() end
function M.beat() reaper.SetExtState(EXT, "beat", tostring(reaper.time_precise()), false) end
function M.watching()
  local t = tonumber(reaper.GetExtState(EXT, "beat"))
  return t ~= nil and math.abs(reaper.time_precise() - t) < 2
end
function M.watch()
  if M.watching() or not M.needed() then return end
  local id = reaper.AddRemoveReaScript(true, 0, M.dir .. "Schtyle Button States.lua", true)
  if id ~= 0 then reaper.Main_OnCommand(id, 0) end
end

function M.run(n)
  local action = M.load()[n]
  local id = M.command(action)
  if id ~= 0 then
    reaper.Main_OnCommand(id, 0)
  elseif action == "" then
    reaper.MB("Transport button " .. n .. " has no action yet. Choose one in Schtyle Settings, on the Transport tab.", "Schtyle", 0)
  else
    reaper.MB("The action for transport button " .. n .. " is no longer installed. Choose another in Schtyle Settings, on the Transport tab.", "Schtyle", 0)
  end
  M.watch()
end

-- ---- start with REAPER: one marked line at the top of __startup.lua
local STARTUP, MARK = reaper.GetResourcePath() .. "/Scripts/__startup.lua", "-- added by Schtyle Settings"
local LINE = 'do local f = reaper.GetResourcePath() .. "/Scripts/SPS Scripts/Themes/Schtyle Buttons/Schtyle Button States.lua" if reaper.file_exists(f) then dofile(f) end end ' .. MARK
local function read()
  local f = io.open(STARTUP, "rb")
  if not f then return "" end
  local s = f:read("a")
  f:close()
  return s
end
function M.startsWithReaper() return read():find(MARK, 1, true) ~= nil end
function M.setStartsWithReaper(on)
  if on == M.startsWithReaper() then return true end
  local s = read()
  if on then
    s = LINE .. "\n" .. s
  else
    local a, b = s:find(LINE .. "\n", 1, true)
    if not a then return false end -- edited by hand: leave it alone
    s = s:sub(1, a - 1) .. s:sub(b + 1)
  end
  local f = io.open(STARTUP, "wb")
  if not f then return false end
  f:write(s)
  f:close()
  return true
end
return M
