-- @description Schtyle theme
-- @author Stephen Schappler
-- @version 1.0.4
-- @changelog
--   New big meter layouts for the track panel and mixer. Track panel layouts are no longer missing from the Track layout menu (to make room, colored faders have no 150% version any more)
-- @provides
--   [theme] Schtyle.ReaperThemeZip
--   [main] Schtyle Buttons/Schtyle transport button *.lua
--   [nomain] Schtyle Buttons/Schtyle Button States.lua
--   [nomain] Schtyle Buttons/Schtyle Buttons.lua
--   [nomain] Schtyle Buttons/icons.lua
--   [nomain] Schtyle Buttons/tab.lua
--   [nomain] Schtyle Buttons/icons/*.png
-- @about
--   # Schtyle
--   A dark, minimal REAPER 7 theme. All artwork is original, at 100, 150 and 200%.
--
--   After installing, choose Schtyle under Options > Themes. This script, Schtyle Settings, also opens from the cog at the right end of the transport:
--   track colors, which controls show on tracks and in the mixer, and up to 12 transport buttons with your own actions.
--
--   The settings window needs the "Schapps ReaImGUI Theme" package from this repository. The theme works without it.
-- @link https://www.stephenschappler.com

local here = ({reaper.get_action_context()})[2]:match("^(.*[/\\])")
local common = here .. "../Common/"
if not reaper.file_exists(common .. "ReaImGuiCheck.lua") then common = here .. "../SPS Scripts/Common/" end -- opened from Scripts/Cockos
if not reaper.file_exists(common .. "ReaImGuiCheck.lua") then
  reaper.MB("This script requires the latest \"Schapps ReaImGUI Theme\" package.\n\nInstall or update it via Extensions > ReaPack > Browse packages.", "Missing Dependency", 0)
  return
end
local ImGui = dofile(common .. "ReaImGuiCheck.lua")("0.10")
if not ImGui then return end
local theme = dofile(common .. "ReaImGuiTheme.lua")

if reaper.set_action_options then -- running it again (the transport's cog) closes the window instead of asking
  reaper.set_action_options(1 | 4)
  reaper.atexit(function() reaper.set_action_options(8) end)
end
local ctx = ImGui.CreateContext("Schtyle Settings")
local NEVER, ALWAYS, SELECTED, ARMED = 0, 1, 2, 3
local COLOR_MODES = {
  {0, "Full", "The whole panel takes the track color"},
  {1, "Tint", "A hint of the track color, with a solid strip by the number"},
  {2, "Strip", "Neutral panel, color only on the strip by the number"},
}
-- label, parameter, image. Order follows the track panel, from the meter outwards.
local GROUPS = {
  {"Buttons, from the meter outwards", {
    {"Solo", "vis_solo", "track_solo_off"}, {"Mute", "vis_mute", "track_mute_off"}, {"FX", "vis_fx", "track_fx_empty"},
    {"Routing", "vis_routing", "track_io"}, {"Envelopes", "vis_envelope", "track_env"}, {"Width", "vis_width"}, {"Pan", "vis_pan"},
    {"FX power", "vis_fxpower", "track_fxon_h"}, {"Polarity", "vis_polarity", "track_phase_norm"}, {"Fixed lanes", "vis_lanes", "sch_lanes"},
    {"Input FX", "vis_inputfx", "track_fx_in_empty"}, {"Record mode", "vis_recmode", "track_recmode_in"},
  }},
  {"Beside and below the name", {
    {"Record arm", "vis_recarm", "track_recarm_off"}, {"Record monitoring", "vis_monitor", "track_monitor_on"},
    {"Volume", "vis_volume"}, {"Volume value", "vis_volume_value"}, {"Input selector", "vis_input"},
  }},
}
local MIXER_GROUPS = {
  {"FX, pan", {
    {"FX", "vis_m_fx", "track_fx_empty"}, {"FX power", "vis_m_fxpower", "track_fxon_h"}, {"Pan", "vis_m_pan"}, {"Width", "vis_m_width"},
  }},
  {"Recording", {
    {"Record arm", "vis_m_recarm", "track_recarm_off"}, {"Record monitoring", "vis_m_monitor", "track_monitor_on"},
    {"Record mode", "vis_m_recmode", "track_recmode_in"}, {"Input selector", "vis_m_input"},
  }},
  {"Beside the fader", {
    {"Mute", "vis_m_mute", "track_mute_off"}, {"Solo", "vis_m_solo", "track_solo_off"}, {"Routing", "vis_m_routing", "track_io"},
    {"Input FX", "vis_m_inputfx", "track_fx_in_empty"}, {"Polarity", "vis_m_polarity", "track_phase_norm"}, {"Envelopes", "vis_m_envelope", "track_env"},
  }},
}

-- ---- theme parameters, always looked up by name because their order can change between versions
local params, theme_dir = {}, nil
local last_theme
local buttons -- the Transport tab
-- The track icon column is an image, which can't follow a setting, so Strip has its own copy of layout A.
-- Only swaps the default layout, and leaves any other choice (such as B) alone.
local function matchLayout()
  if not params.color_mode then return end
  local _, now = reaper.ThemeLayout_GetLayout("tcp", -1)
  local strip = params.color_mode.value == 2
  if strip and (now == "" or now == "A") then reaper.ThemeLayout_SetLayout("tcp", "A Strip")
  elseif not strip and now == "A Strip" then reaper.ThemeLayout_SetLayout("tcp", "") end
end
local function readTheme()
  params, theme_dir, buttons = {}, nil, nil
  last_theme = reaper.GetLastColorThemeFile()
  local dir, name = last_theme:match("^(.*[/\\])(.-)%.[^.]*$")
  if not name or not name:match("^Schtyle") then return end
  theme_dir = dir .. name .. "/200/"
  if not reaper.file_exists(theme_dir .. "sch_ti_button.png") then -- the theme is a zip: use the copies that come with the scripts
    theme_dir = reaper.GetResourcePath() .. "/Scripts/SPS Scripts/Themes/Schtyle Buttons/icons/"
  end
  for i = 0, 1000 do
    local ok, desc, value, default, min, max = reaper.ThemeLayout_GetParameter(i)
    if not ok then break end
    params[ok] = {index = i, desc = desc, value = value, default = default, min = min, max = max}
  end
  matchLayout()
end
local function set(name, value, save)
  local p = params[name]
  p.value = value
  reaper.ThemeLayout_SetParameter(p.index, value, save ~= false)
  reaper.ThemeLayout_RefreshAll()
end
local function resetAll()
  for name, p in pairs(params) do
    p.value = p.default
    reaper.ThemeLayout_SetParameter(p.index, p.default, true)
  end
  reaper.ThemeLayout_RefreshAll()
  matchLayout()
  if buttons then buttons.reset() end
  reaper.ThemeLayout_SetLayout("trans", "")
end

-- ---- widgets
local images = {}
local function icon(name)
  if images[name] == nil then
    local path = name and theme_dir and theme_dir .. name .. ".png"
    local img = path and reaper.file_exists(path) and ImGui.CreateImage(path) or false
    if img then ImGui.Attach(ctx, img) end
    images[name] = img
  end
  return images[name]
end
local function slider(label, name, fmt)
  local p = params[name]
  ImGui.SetNextItemWidth(ctx, 190)
  local changed, v = ImGui.SliderInt(ctx, label, p.value, p.min, p.max, fmt)
  if changed then set(name, math.max(p.min, math.min(p.max, v)), false) end
  if ImGui.IsItemDeactivatedAfterEdit(ctx) then set(name, p.value) end
  if ImGui.IsItemClicked(ctx, ImGui.MouseButton_Right) then set(name, p.default) end
  ImGui.SetItemTooltip(ctx, "Right-click to reset. Double-click to type a value.")
end
local function checkbox(label, name)
  local changed, v = ImGui.Checkbox(ctx, label, params[name].value == 1)
  if changed then set(name, v and 1 or 0) end
end

local function listsAndColor()
  ImGui.SeparatorText(ctx, "Track color")
  for i, m in ipairs(COLOR_MODES) do
    if i > 1 then ImGui.SameLine(ctx) end
    if ImGui.RadioButton(ctx, m[2], params.color_mode.value == m[1]) then set("color_mode", m[1]) matchLayout() end
    ImGui.SetItemTooltip(ctx, m[3])
  end
  ImGui.BeginDisabled(ctx, params.color_mode.value ~= 1)
  slider("Tint strength", "tint_strength", "%d%%")
  ImGui.EndDisabled(ctx)
  slider("Selected track brightness", "select_strength", "%d%%")
  slider("Folder indent", "indent_size", "%d px")
  ImGui.SeparatorText(ctx, "Lists and meter")
  checkbox("FX list", "fxlist_show")
  ImGui.BeginDisabled(ctx, params.fxlist_show.value == 0)
  slider("FX list width", "fxlist_width", "%d px")
  ImGui.EndDisabled(ctx)
  checkbox("Send list", "sendlist_show")
  ImGui.BeginDisabled(ctx, params.sendlist_show.value == 0)
  slider("Send list width", "sendlist_width", "%d px")
  ImGui.EndDisabled(ctx)
  checkbox("Meter", "vis_meter")
end

local function controls(id, groups, note)
  if ImGui.BeginTable(ctx, id, 6, theme.TableFlags | ImGui.TableFlags_SizingFixedFit) then
    ImGui.TableSetupColumn(ctx, "", 0, 28)
    ImGui.TableSetupColumn(ctx, "Show", 0, 130)
    for _, h in ipairs{"Never", "Always", "Selected", "Armed"} do ImGui.TableSetupColumn(ctx, h, 0, 58) end
    theme.TableHeadersRow(ctx)
    ImGui.PushStyleColor(ctx, ImGui.Col_FrameBg, 0x4A4A4AFF) -- the theme's default vanishes on striped rows
    for _, group in ipairs(groups) do
      ImGui.TableNextRow(ctx)
      ImGui.TableSetColumnIndex(ctx, 1)
      ImGui.TextDisabled(ctx, group[1])
      for _, c in ipairs(group[2]) do
        ImGui.TableNextRow(ctx)
        ImGui.TableSetColumnIndex(ctx, 0)
        local img = c[3] and icon(c[3])
        if img then ImGui.SetCursorPosY(ctx, ImGui.GetCursorPosY(ctx) + (ImGui.GetFrameHeight(ctx) - 20) / 2) end
        if img then ImGui.Image(ctx, img, 24, 20, 0, 0, 1 / 3, 1) end -- first of the button's three frames
        ImGui.TableSetColumnIndex(ctx, 1)
        ImGui.AlignTextToFramePadding(ctx)
        ImGui.Text(ctx, c[1])
        for v = NEVER, ARMED do
          ImGui.TableSetColumnIndex(ctx, 2 + v)
          if ImGui.RadioButton(ctx, "##" .. c[2] .. v, params[c[2]].value == v) then set(c[2], v) end
        end
      end
    end
    ImGui.PopStyleColor(ctx)
    ImGui.EndTable(ctx)
  end
  ImGui.TextDisabled(ctx, note)
end
local open_tab = reaper.GetExtState("Schtyle", "tab") -- another script can ask for a tab
reaper.DeleteExtState("Schtyle", "tab", false)
local function tabs()
  if not ImGui.BeginTabBar(ctx, "tabs") then return end
  if ImGui.BeginTabItem(ctx, "Track panel") then
    controls("vis", GROUPS, "The rest closes up when one is set to Never. Selected and Armed keep their place.")
    ImGui.EndTabItem(ctx)
  end
  if ImGui.BeginTabItem(ctx, "Mixer") then
    checkbox("Meter scale and peak level (also in the track panel's Meter layouts)", "mcp_scale")
    controls("vis_m", MIXER_GROUPS, "A row closes up when everything in it is set to Never.")
    ImGui.EndTabItem(ctx)
  end
  local tab = reaper.GetResourcePath() .. "/Scripts/SPS Scripts/Themes/Schtyle Buttons/tab.lua"
  if params.trans_btn_1 and ImGui.BeginTabItem(ctx, "Transport", nil, open_tab == "Transport" and ImGui.TabItemFlags_SetSelected or 0) then
    open_tab = nil
    if not buttons then buttons = dofile(tab)(ImGui, ctx, params, set, theme_dir) end
    buttons.draw()
    ImGui.EndTabItem(ctx)
  end
  ImGui.EndTabBar(ctx)
end

local function notLoaded()
  ImGui.Text(ctx, "The Schtyle theme isn't loaded.")
  local base = reaper.GetResourcePath() .. "/ColorThemes/Schtyle.ReaperTheme"
  for _, path in ipairs{base, base .. "Zip"} do
    if reaper.file_exists(path) then
      if ImGui.Button(ctx, "Load Schtyle") then reaper.OpenColorThemeFile(path) end
      return
    end
  end
end

local FLAGS = ImGui.WindowFlags_NoCollapse | ImGui.WindowFlags_AlwaysAutoResize
local function loop()
  if reaper.GetLastColorThemeFile() ~= last_theme then readTheme() images = {} end
  local nc, nv = theme.Push(ctx)
  local visible, open = ImGui.Begin(ctx, "Schtyle Settings", true, FLAGS)
  if visible then
    if theme_dir and params.color_mode then
      -- a child window, so its section lines stop at the column edge
      ImGui.PushStyleColor(ctx, ImGui.Col_ChildBg, 0)
      if ImGui.BeginChild(ctx, "left", 350, 0, ImGui.ChildFlags_AutoResizeY) then
        listsAndColor()
        ImGui.Dummy(ctx, 0, 6)
        if ImGui.Button(ctx, "Reset everything") then resetAll() end
        ImGui.EndChild(ctx)
      end
      ImGui.PopStyleColor(ctx)
      ImGui.SameLine(ctx, 0, 24)
      ImGui.BeginGroup(ctx)
      tabs()
      ImGui.EndGroup(ctx)
    else
      notLoaded()
    end
    ImGui.End(ctx)
  end
  theme.Pop(ctx, nc, nv)
  if open then reaper.defer(loop) end
end
reaper.defer(loop)
