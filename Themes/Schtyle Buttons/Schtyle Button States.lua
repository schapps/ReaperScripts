-- @noindex
-- Runs in the background for what a theme can't do alone: turns the transport buttons light blue while their action is on,
-- and fits the clock's box to the time format.
local M = dofile(reaper.GetResourcePath() .. "/Scripts/SPS Scripts/Themes/Schtyle Buttons/Schtyle Buttons.lua")
if M.watching() or not M.needed() then return end
if (({reaper.get_action_context()})[2] or ""):find("Schtyle Button States", 1, true) then reaper.set_action_options(1) end

local theme, params, text, actions, clock
local function find()
  theme, params, clock = reaper.GetLastColorThemeFile(), {}, nil
  if not theme:match("Schtyle[^/\\]*$") then return end
  for i = 0, 1000 do
    local name = reaper.ThemeLayout_GetParameter(i)
    if not name then break end
    local n = name:match("^trans_on_(%d+)$")
    if n then params[tonumber(n)] = i end
    if name == "trans_clock_width" then clock = i end
  end
end
local function update(off)
  if reaper.GetLastColorThemeFile() ~= theme then find() end
  local now = reaper.GetExtState("Schtyle", "buttons")
  if now ~= text then text, actions = now, M.load() end
  local changed
  for n, i in pairs(params) do
    local id = off and 0 or M.command(actions[n])
    local on = id ~= 0 and reaper.GetToggleCommandStateEx(0, id) == 1 and 1 or 0
    local name, _, value = reaper.ThemeLayout_GetParameter(i)
    if name ~= "trans_on_" .. n then theme = nil break end -- the theme was rebuilt: look the numbers up again
    if value ~= on then
      reaper.ThemeLayout_SetParameter(i, on, false)
      changed = true
    end
  end
  if changed then reaper.ThemeLayout_RefreshAll() end
end

-- ---- clock. Formats are packed as REAPER does it: first in the low byte, second + 1 above it.
local TIME, BEATS, SECONDS, SAMPLES, TIMECODE, FRAMES = 0, 2, 3, 4, 5, 8
local KIND = {[1] = BEATS, [2] = BEATS, [6] = BEATS, [7] = BEATS, [10] = BEATS, [SECONDS] = SECONDS, [SAMPLES] = SAMPLES, [TIMECODE] = TIMECODE, [FRAMES] = FRAMES}
local ALONE = {[SECONDS] = "000.000", [SAMPLES] = "00000000", [FRAMES] = "00000", [BEATS] = "000.0.00", [TIMECODE] = "00:00:00:00", [TIME] = "00:00.000"} -- at least this long
local function config(name)
  local _, v = reaper.get_config_var_string(name)
  return tonumber(v) or -1
end
local function pixels(s) -- text width in the clock's font
  local digits = select(2, s:gsub("%d", ""))
  return digits * 9 + (#s - digits) * 4.5
end
local function part(kind, t) return math.max(pixels(reaper.format_timestr_pos(t, "", kind)), pixels(ALONE[kind])) end
local key, widest = nil, 0
local function fitClock()
  if not clock then return end
  local mode = config("projtimemode2")
  if mode < 0 then mode = config("projtimemode") end -- the transport follows the ruler
  local states = reaper.GetToggleCommandState(40532) == 1
  local first, second = mode & 255, (mode >> 8) - 1
  if second < 0 and (first == 1 or first == 7) then second = 0 end -- "beats / time" in one
  local width = 236 -- the play state sits at the far end of the clock, so it needs all of it
  if not states then
    local project = reaper.EnumProjects(-1)
    local t = math.max(reaper.GetProjectLength(project), reaper.GetCursorPosition(), reaper.GetPlayPosition())
    width = part(KIND[first] or TIME, t) + (second >= 0 and 13.5 + part(KIND[second] or TIME, t) or 0) + 22
    width = math.min(236, math.ceil(width / 4) * 4)
  end
  -- within one format it only grows, so moving the cursor around never makes the buttons jump back and forth
  local now = mode .. tostring(states) .. tostring(reaper.EnumProjects(-1))
  if now ~= key then key, widest = now, 0 end
  widest = math.max(widest, width)
  local name, _, value = reaper.ThemeLayout_GetParameter(clock)
  if name ~= "trans_clock_width" then theme = nil return end
  if value ~= widest then
    reaper.ThemeLayout_SetParameter(clock, widest, true) -- saved, so it's right from the start next time
    reaper.ThemeLayout_RefreshAll()
  end
end
local last = 0
local function loop()
  if not M.needed() then update(true) reaper.DeleteExtState("Schtyle", "beat", false) return end
  local t = reaper.time_precise()
  if t - last >= 0.1 then
    last = t
    M.beat()
    update(not M.statesOn())
    if M.clockAuto() then fitClock() else key = nil end
  end
  reaper.defer(loop)
end
loop()
