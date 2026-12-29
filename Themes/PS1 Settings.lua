-- @description PS1 theme
-- @author Stephen Schappler
-- @version 1.0.4
-- @changelog
--   New big meter layouts for the track panel and mixer. Track panel layouts are no longer missing from the Track layout menu (to make room, colored faders have no 150% version any more)
-- @provides
--   [theme] PS1.ReaperThemeZip
--   [theme] PS1 Light.ReaperThemeZip
--   [main] PS1 Buttons/PS1 transport button *.lua
--   [nomain] PS1 Buttons/PS1 Button States.lua
--   [nomain] PS1 Buttons/PS1 Buttons.lua
--   [nomain] PS1 Buttons/icons.lua
--   [nomain] PS1 Buttons/tab.lua
--   [nomain] PS1 Buttons/icons/*.png
-- @about
--   # PS1
--   A REAPER 7 theme inspired by the first PlayStation: warm grey plastic, controller buttons and memory cards.
--   Two versions, PS1 and PS1 Light (a lighter arrange view). A fan-made theme, not affiliated with or endorsed by Sony.
--
--   After installing, choose PS1 or PS1 Light under Options > Themes. This script, PS1 Settings, also opens from the cog at the right end of the transport:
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
local ctx = ImGui.CreateContext("PS1 Settings")
local NEVER, ALWAYS, SELECTED, ARMED = 0, 1, 2, 3
local COLOR_MODES = {
  {0, "Full", "The whole panel takes the track color"},
  {1, "Tint", "A hint of the track color, with a solid strip by the number"},
  {2, "Strip", "Neutral panel, color only on the strip by the number"},
}
-- label, parameter, image. Order follows the track panel, from the meter outwards.
local GROUPS = {
  {"From the meter out", {
    {"Solo", "vis_solo", "track_solo_off"}, {"Mute", "vis_mute", "track_mute_off"}, {"FX", "vis_fx", "track_fx_empty"},
    {"Routing", "vis_routing", "track_io"}, {"Envelopes", "vis_envelope", "track_env"}, {"Width", "vis_width"}, {"Pan", "vis_pan"},
    {"FX power", "vis_fxpower", "track_fxon_h"}, {"Polarity", "vis_polarity", "track_phase_norm"}, {"Fixed lanes", "vis_lanes", "ps1_lanes"},
    {"Input FX", "vis_inputfx", "track_fx_in_empty"}, {"Record mode", "vis_recmode", "track_recmode_in"},
  }},
  {"By the name", {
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
  if not name or not name:match("^PS1") then return end
  theme_dir = dir .. "PS1/200/" -- all versions share one image folder
  if not reaper.file_exists(theme_dir .. "ps1_ti_button.png") then -- the theme is a zip: use the copies that come with the scripts
    theme_dir = reaper.GetResourcePath() .. "/Scripts/SPS Scripts/Themes/PS1 Buttons/icons/"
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

-- The two versions differ in colors only, but REAPER saves settings per theme file, so they are carried over.
local SCREENS = {{"PS1", "Dark", "Dark arrange view."}, {"PS1 Light", "Light", "Arrange view in a warm grey, closer to the panels."}}
local function useScreen(path)
  local keep = {}
  for name, p in pairs(params) do keep[name] = p.value end
  reaper.OpenColorThemeFile(path)
  if reaper.GetLastColorThemeFile() ~= path then return end
  readTheme()
  for name, value in pairs(keep) do
    local p = params[name]
    if p and p.value ~= value then
      p.value = value
      reaper.ThemeLayout_SetParameter(p.index, value, not name:match("^trans_on_"))
    end
  end
  matchLayout()
  reaper.ThemeLayout_RefreshAll()
end
local function screen()
  local dir, now, ext = last_theme:match("^(.*[/\\])(.-)(%.[^.]*)$")
  ImGui.SeparatorText(ctx, "Screen")
  for i, s in ipairs(SCREENS) do
    if i > 1 then ImGui.SameLine(ctx) end
    local path = dir .. s[1] .. ext
    ImGui.BeginDisabled(ctx, not reaper.file_exists(path))
    if ImGui.RadioButton(ctx, s[2], now == s[1]) and now ~= s[1] then useScreen(path) end
    ImGui.EndDisabled(ctx)
    ImGui.SetItemTooltip(ctx, s[3])
  end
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
  checkbox("Green light on selected tracks", "vis_led")
end

local function controls(id, groups, note)
  if ImGui.BeginTable(ctx, id, 6, theme.TableFlags | ImGui.TableFlags_SizingFixedFit) then
    ImGui.TableSetupColumn(ctx, "", 0, 28)
    ImGui.TableSetupColumn(ctx, "Show", 0, 130)
    for _, h in ipairs{"Never", "Always", "Selected", "Armed"} do ImGui.TableSetupColumn(ctx, h, 0, 58) end
    theme.TableHeadersRow(ctx)
    ImGui.PushStyleColor(ctx, ImGui.Col_FrameBg, 0xDAD5CCFF)
    for _, group in ipairs(groups) do
      ImGui.TableNextRow(ctx)
      ImGui.TableSetColumnIndex(ctx, 1)
      ImGui.TextDisabled(ctx, group[1])
      for _, c in ipairs(group[2]) do
        ImGui.TableNextRow(ctx)
        ImGui.TableSetColumnIndex(ctx, 0)
        local img = c[3] and icon(c[3])
        if img then ImGui.SetCursorPosY(ctx, ImGui.GetCursorPosY(ctx) + (ImGui.GetFrameHeight(ctx) - 20) / 2) end
        if img then ImGui.Image(ctx, img, ImGui.Image_GetSize(img) / 6, 20, 0, 0, 1 / 3, 1) end -- first of the button's three frames, at 200%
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
local open_tab = reaper.GetExtState("PS1", "tab") -- another script can ask for a tab
reaper.DeleteExtState("PS1", "tab", false)

-- ---- the window looks like the hardware: warm grey plastic, dark buttons. Pushed on top of the shared theme's colors.
local SKIN = {WindowBg = 0xB3AEA5FF, ChildBg = 0, PopupBg = 0xC9C4BBFF, Text = 0x2B2927FF, TextDisabled = 0x5F5B54FF, Border = 0x8B867DFF, Separator = 0x8B867DFF,
  FrameBg = 0xD6D1C8FF, FrameBgHovered = 0xE2DDD4FF, FrameBgActive = 0xEEE9E0FF, Button = 0xC6C1B8FF, ButtonHovered = 0xDAD5CCFF, ButtonActive = 0x98938AFF,
  CheckMark = 0x2A62A8FF, SliderGrab = 0x383637FF, SliderGrabActive = 0x2A62A8FF, Header = 0x2A62A844, HeaderHovered = 0x2A62A833, HeaderActive = 0x2A62A866,
  TitleBg = 0x383637FF, TitleBgActive = 0x383637FF, Tab = 0xA19C93FF, TabHovered = 0xDAD5CCFF, TabSelected = 0xCDC8BFFF, TabSelectedOverline = 0xEE7A30FF,
  TabDimmed = 0xA19C93FF, TabDimmedSelected = 0xCDC8BFFF, TableHeaderBg = 0xA19C93FF, TableRowBg = 0, TableRowBgAlt = 0x0000000F, TableBorderLight = 0x9A958CFF, TableBorderStrong = 0x8B867DFF,
  ScrollbarBg = 0xB3AEA5FF, ScrollbarGrab = 0x77726AFF, ScrollbarGrabHovered = 0x5F5B55FF, ScrollbarGrabActive = 0x383637FF, ResizeGrip = 0, NavCursor = 0x2A62A8FF}
local function pushSkin()
  local n = 0
  for name, color in pairs(SKIN) do
    ImGui.PushStyleColor(ctx, ImGui["Col_" .. name], color)
    n = n + 1
  end
  return n
end

-- ---- the four buttons at the top. They do nothing... unless pressed in the right order.
local TRIANGLE, CIRCLE, CROSS, SQUARE = 1, 2, 3, 4
local SHAPES = {0x45C9A5FF, 0xF0554FFF, 0x93AEF0FF, 0xEC9FCBFF}
local CODE = {TRIANGLE, CIRCLE, CROSS, SQUARE}
local entered, demo_start = {}, nil
local function shape(dl, k, x, y, r, w)
  local c = SHAPES[k]
  if k == CIRCLE then ImGui.DrawList_AddCircle(dl, x, y, r, c, 0, w)
  elseif k == TRIANGLE then ImGui.DrawList_AddTriangle(dl, x, y - r * 1.05, x + r * 1.05, y + r * .75, x - r * 1.05, y + r * .75, c, w)
  elseif k == SQUARE then ImGui.DrawList_AddRect(dl, x - r * .9, y - r * .9, x + r * .9, y + r * .9, c, 0, 0, w)
  else
    r = r * .9
    ImGui.DrawList_AddLine(dl, x - r, y - r, x + r, y + r, c, w)
    ImGui.DrawList_AddLine(dl, x + r, y - r, x - r, y + r, c, w)
  end
end
local function press(k)
  entered[#entered + 1] = k
  if #entered > #CODE then table.remove(entered, 1) end
  for i, want in ipairs(CODE) do if entered[i] ~= want then return end end
  entered, demo_start = {}, reaper.time_precise()
end
local function faceButtons()
  for k = 1, 4 do
    if k > 1 then ImGui.SameLine(ctx, 0, 8) end
    if ImGui.InvisibleButton(ctx, "face" .. k, 32, 32) then press(k) end
    local x, y = ImGui.GetItemRectMin(ctx)
    local dl, down = ImGui.GetWindowDrawList(ctx), ImGui.IsItemActive(ctx)
    ImGui.DrawList_AddCircleFilled(dl, x + 16, y + 16, 16, 0x0000002A)
    ImGui.DrawList_AddCircleFilled(dl, x + 16, y + 16, 15, down and 0x211F20FF or ImGui.IsItemHovered(ctx) and 0x4E4B4CFF or 0x383637FF)
    shape(dl, k, x + 16, y + 16, 7, 1.75)
  end
end
-- A little technical demo: a few polygons, no perspective correction, and corners that snap to whole (big) pixels.
local V = {{0, 1.5, 0}, {1, 0, 0}, {0, 0, 1}, {-1, 0, 0}, {0, 0, -1}, {0, -1.5, 0}}
local F = {{1, 2, 3}, {1, 3, 4}, {1, 4, 5}, {1, 5, 2}, {6, 3, 2}, {6, 4, 3}, {6, 5, 4}, {6, 2, 5}}
local function techDemo()
  if not demo_start then return end
  local t = reaper.time_precise() - demo_start
  if t > 12 then demo_start = nil return end
  local x0, y0 = ImGui.GetCursorScreenPos(ctx)
  local w, h, px = 350, 190, 3
  ImGui.Dummy(ctx, w, h)
  local dl = ImGui.GetWindowDrawList(ctx)
  ImGui.DrawList_AddRectFilled(dl, x0, y0, x0 + w, y0 + h, 0x141213FF, 3)
  local function snap(v) return math.floor(v / px + .5) * px end
  local a, b, size, p = t * 1.7, .45 + .2 * math.sin(t), 46 * math.min(1, t * 1.5), {}
  for i, v in ipairs(V) do
    local x, z = v[1] * math.cos(a) - v[3] * math.sin(a), v[1] * math.sin(a) + v[3] * math.cos(a)
    local y = v[2] * math.cos(b) - z * math.sin(b)
    z = v[2] * math.sin(b) + z * math.cos(b)
    local k = size * 4 / (4 + z)
    p[i] = {snap(x0 + w / 2 + x * k), snap(y0 + 88 - y * k), z}
  end
  for i, f in ipairs(F) do
    local q, r, s = p[f[1]], p[f[2]], p[f[3]]
    local facing = (r[1] - q[1]) * (s[2] - q[2]) - (r[2] - q[2]) * (s[1] - q[1])
    if i <= 4 and facing < 0 or i > 4 and facing < 0 then
      local light = .45 + .55 * math.min(1, math.abs(facing) / (size * size * 1.6))
      local step = math.floor(light * 8) / 8 -- not many shades to go around
      local color = SHAPES[(i - 1) % 4 + 1]
      local cr, cg, cb = (color >> 24 & 255) * step, (color >> 16 & 255) * step, (color >> 8 & 255) * step
      ImGui.DrawList_AddTriangleFilled(dl, q[1], q[2], r[1], r[2], s[1], s[2], math.floor(cr) << 24 | math.floor(cg) << 16 | math.floor(cb) << 8 | 255)
    end
  end
  local text = t < 3 and "Loading..." or "Congratulations! You found the tech demo."
  ImGui.DrawList_AddText(dl, x0 + (w - ImGui.CalcTextSize(ctx, text)) / 2, y0 + h - 24, 0xDCD7CDFF, text)
end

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
  local tab = reaper.GetResourcePath() .. "/Scripts/SPS Scripts/Themes/PS1 Buttons/tab.lua"
  if params.trans_btn_1 and ImGui.BeginTabItem(ctx, "Transport", nil, open_tab == "Transport" and ImGui.TabItemFlags_SetSelected or 0) then
    open_tab = nil
    if not buttons then buttons = dofile(tab)(ImGui, ctx, params, set, theme_dir) end
    buttons.draw()
    ImGui.EndTabItem(ctx)
  end
  ImGui.EndTabBar(ctx)
end

local function notLoaded()
  ImGui.Text(ctx, "Please insert the PS1 disc.")
  ImGui.TextDisabled(ctx, "The PS1 theme isn't loaded.")
  local base = reaper.GetResourcePath() .. "/ColorThemes/PS1.ReaperTheme"
  for _, path in ipairs{base, base .. "Zip"} do
    if reaper.file_exists(path) then
      if ImGui.Button(ctx, "Load PS1") then reaper.OpenColorThemeFile(path) end
      return
    end
  end
end

local FLAGS = ImGui.WindowFlags_NoCollapse | ImGui.WindowFlags_AlwaysAutoResize
local function loop()
  if reaper.GetLastColorThemeFile() ~= last_theme then readTheme() images = {} end
  local nc, nv = theme.Push(ctx)
  local skin = pushSkin()
  ImGui.PushStyleColor(ctx, ImGui.Col_Text, 0xDCD7CDFF) -- the title bar is dark
  local visible, open = ImGui.Begin(ctx, "PS1 Settings", true, FLAGS)
  ImGui.PopStyleColor(ctx)
  if visible then
    if theme_dir and params.color_mode then
      -- a child window, so its section lines stop at the column edge
      ImGui.PushStyleColor(ctx, ImGui.Col_ChildBg, 0)
      if ImGui.BeginChild(ctx, "left", 350, 0, ImGui.ChildFlags_AutoResizeY) then
        faceButtons()
        ImGui.Dummy(ctx, 0, 2)
        screen()
        listsAndColor()
        ImGui.Dummy(ctx, 0, 6)
        if ImGui.Button(ctx, "Reset everything") then resetAll() end
        techDemo()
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
  ImGui.PopStyleColor(ctx, skin)
  theme.Pop(ctx, nc, nv)
  if open then reaper.defer(loop) end
end
reaper.defer(loop)
