-- @noindex
-- The settings window. Changes apply right away and are saved once the mouse lets go.
--
-- It has an ImGui context of its own: the buddy's ignores the keyboard, and typing a color
-- needs it.

local HOURS = {21, 22, 23, 0, 1, 2}   -- bedtimes to pick from
local function clock(h) return ("%d %s"):format((h - 1) % 12 + 1, h >= 12 and "pm" or "am") end

-- host: {
--   prefs         {size, opacity (0.2 to 1), solid, breaks, late, bedtime, clipping, groove, focus, short_break,
--                 long_break (minutes), dock_bg = 0xRRGGBB}, read and changed here
--   save(key)     keeps one of them
--   DOCK_BG       the default background
--   docked()      whether it's docked now
--   can_fade      whether js_ReaScriptAPI is there to make it see-through
--   dock(on)
-- }
return function(ImGui, theme, host)
  local S = {open = false}
  local prefs = host.prefs
  local ctx
  local unsaved = {}

  local function set(key, value) prefs[key] = value; unsaved[key] = true end
  function S.flush()
    for key in pairs(unsaved) do host.save(key); unsaved[key] = nil end
  end

  local function checkbox(label, key)
    local changed, on = ImGui.Checkbox(ctx, label, prefs[key])
    if changed then set(key, on) end
  end

  local function minutes(label, key, least, most)
    local changed, n = ImGui.SliderInt(ctx, label, math.floor(prefs[key]), least, most, "%d min", ImGui.SliderFlags_AlwaysClamp)
    if changed then set(key, n) end
  end

  local function contents()
    local docked = host.docked()
    ImGui.PushItemWidth(ctx, 150)

    ImGui.SeparatorText(ctx, "Window")
    ImGui.BeginDisabled(ctx, docked)   -- docked, it fills the docker
    local changed, size = ImGui.SliderDouble(ctx, "Size", prefs.size, 0.5, 2.5, "%.1fx")
    if changed then set("size", size) end
    ImGui.BeginDisabled(ctx, not host.can_fade)
    local moved, pct = ImGui.SliderInt(ctx, "Opacity", math.floor(prefs.opacity * 100 + 0.5), 20, 100, "%d%%", ImGui.SliderFlags_AlwaysClamp)
    if moved then set("opacity", pct / 100) end
    ImGui.EndDisabled(ctx)
    if ImGui.IsItemHovered(ctx, ImGui.HoveredFlags_AllowWhenDisabled) then
      ImGui.SetTooltip(ctx, host.can_fade and "Lower it to see REAPER behind your buddy while it's floating"
        or "Needs js_ReaScriptAPI. Install it from ReaPack")
    end
    ImGui.BeginDisabled(ctx, not host.can_fade or prefs.opacity >= 1)
    checkbox("Solid while it reacts", "solid")
    ImGui.EndDisabled(ctx)
    if ImGui.IsItemHovered(ctx, ImGui.HoveredFlags_AllowWhenDisabled) then
      ImGui.SetTooltip(ctx, "Fades in when it reacts, talks or is under the mouse,\nthen back to the opacity above")
    end
    ImGui.EndDisabled(ctx)
    local toggled, on = ImGui.Checkbox(ctx, "Docked", docked)
    if toggled then host.dock(on) end
    local picked, color = ImGui.ColorEdit3(ctx, "Docked background", prefs.dock_bg, ImGui.ColorEditFlags_DisplayHex)
    if picked then set("dock_bg", color & 0xFFFFFF) end
    ImGui.SameLine(ctx)
    ImGui.BeginDisabled(ctx, prefs.dock_bg == host.DOCK_BG)
    if ImGui.Button(ctx, "Reset") then set("dock_bg", host.DOCK_BG) end
    ImGui.EndDisabled(ctx)

    ImGui.SeparatorText(ctx, "Focus timer")
    minutes("Focus", "focus", 5, 90)
    minutes("Break", "short_break", 1, 30)
    minutes("Long break", "long_break", 1, 60)
    if ImGui.IsItemHovered(ctx) then ImGui.SetTooltip(ctx, "After every 4th round") end

    ImGui.SeparatorText(ctx, "Reactions")
    checkbox("Winces when the master clips", "clipping")
    if ImGui.IsItemHovered(ctx) then ImGui.SetTooltip(ctx, "When the master goes over 0 dB during playback.\nAt most every 20 seconds") end
    checkbox("Grooves to the project tempo", "groove")
    if ImGui.IsItemHovered(ctx) then ImGui.SetTooltip(ctx, "Sways and nods on the beat during playback.\nOff by default: many projects never set a tempo") end

    ImGui.SeparatorText(ctx, "Breaks and late nights")
    checkbox("Remind me to take breaks", "breaks")
    checkbox("Gets sleepy late at night", "late")
    ImGui.BeginDisabled(ctx, not prefs.late)
    if ImGui.BeginCombo(ctx, "Bedtime", clock(prefs.bedtime)) then
      for _, h in ipairs(HOURS) do
        if ImGui.Selectable(ctx, clock(h), h == prefs.bedtime) then set("bedtime", h) end
      end
      ImGui.EndCombo(ctx)
    end
    ImGui.EndDisabled(ctx)

    ImGui.PopItemWidth(ctx)
    if next(unsaved) and not ImGui.IsAnyItemActive(ctx) then S.flush() end
  end

  function S.draw()
    if not S.open then
      if ctx then S.flush(); ctx = nil end   -- unused contexts are cleaned up by ReaImGui
      return
    end
    ctx = ctx or ImGui.CreateContext("ReaBuddy Settings")
    local cc, vc = theme.Push(ctx)
    local visible, open = ImGui.Begin(ctx, "ReaBuddy Settings", true, ImGui.WindowFlags_NoCollapse | ImGui.WindowFlags_AlwaysAutoResize)
    if visible then contents(); ImGui.End(ctx) end
    theme.Pop(ctx, cc, vc)
    S.open = open
  end

  return S
end
