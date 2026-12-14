-- @description Schapps Renamer - a fork of The Last Renamer
-- @author Aaron Cendan, modified by Stephen Schappler
-- @version 1.39
-- @about
--   # The Last Renamer (schapps fork)
--   Based on acendan_The Last Renamer v2.32 by Aaron Cendan
--   Self-contained: no external utility library dependency.
-- @provides
--   [main] .
--   Schemes/*.{yaml}
--   Meta/*.{yaml}
--   Lib/*.{lua}
-- @changelog
--   v1.39 Fixed the Predictive Naming tab's layout breaking when the window was made very short, for example docked in a thin docker
--   v1.38 Dropdown lists grow to fit their items, up to 2/3 of the window's height, instead of scrolling after 8 items (also the list under the box with Autofill on)
--   v1.37 Dropdowns can be alphabetized (Visual Editor field form > Options > Alphabetize, or `alphabetize: true` in the scheme): the list is kept in alphabetical order, with numbers counting up naturally (Item 2 before Item 10), and each item's short code moves with it. New and renamed items move into place when the field is saved or when they're added from the main window's right-click menu. Move Up/Down is turned off for these lists. A dropdown using a shared $wildcard sorts the wildcard itself, keeping every field's short codes lined up, and Manage Wildcards keeps it sorted too.
--   v1.36 Linked dropdowns can be set to "Hide if linked" (Visual Editor field form, or `hidelinked: true` in the scheme): the field disappears from the list but still follows its link group and adds its own short code to the name. If the group's pick isn't one of its items, a warning shows where the field would be. A group always keeps at least one dropdown visible.
--   v1.35 Presets are now saved in their own file per scheme (Presets/<scheme title>.ini next to the script) instead of reaper-extstate.ini. Existing presets are moved over automatically the first time each scheme is opened. The file uses the same format as Export Presets, so it can be backed up, shared or imported directly. Overwrite now replaces the selected preset where it is instead of moving it to the end of the list.
--   v1.34 Text fields can now take `zeroes` (pads an all-digit entry, e.g. 300 -> 0000300) and their own `maxchars` limit, also settable in the Visual Editor
--   v1.33 Files target: the file list is now always kept in alphabetical order, including when files are added a few at a time and after renaming. Numbers sort naturally (take2 before take10), like Finder/Explorer.
--   v1.32 Fixed: with "Auto Clear Fields" on, the script failed to open with "attempt to index a nil value". Auto Clear now actually resets the fields to their defaults when the scheme loads.
--   v1.31 Settings > Export Script: the path can now be typed in, and relative paths (e.g. .\Scripts\My Script.lua) are resolved from the REAPER resource folder. Browse stores scripts inside the resource folder as relative paths. A missing script is flagged in red.
--   v1.30 The clear buttons next to dropdowns and the Predictive Naming name box now use the same x icon as the Visual Editor
--   v1.29 New "Files" target: rename audio (or any) files on disk. Pick Target > Files and a pane opens on the right; drag files or folders in from Finder/Explorer (or use + to pick several), then rename them with your scheme like items. The pane previews each file's current and new name, flags problems in red (empty names, two files getting the same name, a name that already exists), and refuses the whole batch until they're fixed. Extensions are kept. Takes in the open project that use a renamed file are pointed at the new name. "Undo Rename" (top right of the pane) puts the names back (REAPER's own Undo can't touch files on disk). Capture Name and Auto Populate read the selected file's name. The divider between the naming fields and the pane can be dragged.
--   v1.28 Visual Editor: the Enumeration "Singles" checkbox is now "Number single items (e.g. _01)", with a tooltip explaining it
--         Fixed: with overlap grouping on, a single stack of overlapping items still got a number when "Number single items" was off
--   v1.27 Visual Editor: clearer node connections. Each parent has its own vertical trunk with a branch into each child, and the condition label (e.g. "Feet") sits on that branch right next to its child. A parent's first child shares its row. Hovering or selecting a node highlights its connections.
--   v1.26 Dropdowns can be linked: give them the same link group (Visual Editor field form, or `link:` in the scheme) and picking an item in one picks the item with the same name in the others, each writing its own short code
--         Visual Editor: fixed a crash ("attempt to call a nil value (field 'FindSharedShorts')") when ticking "Use an existing $wildcard" in the field form
--   v1.25 Visual Editor: middle-mouse drag pans the canvas (works over nodes too)
--         Visual Editor: fixed an "ImGui_EndChild: Assertion failed" error after collapsing or shrinking the window, which kept coming back on every reopen
--   v1.24 Visual Editor: "Show when parent is" (field form and Move to...) has an "All" checkbox that ticks or clears every option at once
--         Manage Wildcards: list items can be reordered with ^/v; Save List moves every field's short codes with their items and keeps each field's selected item
--         Manage Wildcards: each wildcard is a collapsible section (remembered between runs), and the Close button stays pinned at the bottom while the list scrolls
--         Visual Editor: move up / move down / remove buttons on list rows (field options, Manage Wildcards, Root Settings) use proper icons instead of ^ v x
--   v1.23 Fixed dropdowns turning into text fields in schemes where one $wildcard name starts with another (e.g. $Character and $CharacterSEType); it could appear or vanish whenever the scheme reloaded, such as after adding a field. Wildcards defined further down the file, written as "$Name : [...]", or containing a % now load correctly too.
--   v1.22 Visual Editor: picking a $wildcard for a dropdown now prefills the short codes other fields already use for it
--   v1.21 Visual Editor: editing a dropdown that uses a shared $wildcard now keeps the wildcard link. Its item names are greyed out (edit them via Manage Wildcards) and you can give each item a short code for this field only, when creating or editing the field.
--         Fields sharing a $wildcard list keep their own short codes lined up with it when items are added, moved, or removed (main-window right-click menu or Manage Wildcards); a new item's code starts as its own name.
--         Edit/Add Field, Add/Rename Item, Manage Wildcards and the other editor forms no longer vanish when you switch to another app and come back.
--         Edit/Add Field form: Save/Cancel stay pinned at the bottom while the rest scrolls; Items/Options, "Show when parent is" and Settings are collapsible sections (remembered between runs), and the parent's options are laid out in columns.
--         New icon button next to Settings opens the Visual Editor for the current scheme.
--   v1.20 Fixed the script (including the Visual Editor) quitting when the main window was briefly hidden or minimized, e.g. on alt-tab
--   v1.19 Friendlier ReaImGui check: if ReaImGui is missing or too old, the script now says which, explains how to install/update it, and offers to open ReaPack to it (shared check in Schapps ReaImGUI Theme v1.34).
--   v1.18 Now uses the shared theme's Push/Pop, so the accent color and fonts from Theme Settings apply here too
--   v1.17 Right-clicking a dropdown now offers "Rename Selected..." to rename the selected option (and its short code) in place
--         Respect Overlaps now numbers each overlapping item group separately (01, 02, 03...)
--   v1.16 Fixing bug with Capture Name and enumeration
--   v1.15 Export button (both naming modes) now uses theme.SecondaryButton
--         instead of a one-off hardcoded color (ReaImGuiTheme.lua v1.30).
--   v1.14 DrawTabAccent now delegates to the shared theme.DrawTabAccent
--         (ReaImGuiTheme.lua v1.29) instead of its own duplicate.
--   v1.13 Fixed unresolved merge conflict markers in SchemeStructureEditor.lua that broke script loading
--   v1.12 Visual pass to match the other Schapps ReaImGui scripts'
--         shared theme (Common/ReaImGuiTheme.lua), on both naming
--         modes
--   v1.11 UI/UX improvements
--   v1.10 Adding P4 support to check out the yaml file if it is in a p4 managed directory
--   v1.9 Fixing bug for entry display when dropdown lists are super long
--   v1.8 Visual Editor: the create/edit field form can now use an existing $wildcard directly for a new dropdown ("Use an existing $wildcard" checkbox), instead of creating a literal field and linking it afterward
--   v1.7 Visual Editor: new "Link to $wildcard..." right-click action points a field's own dropdown value at an already-existing shared wildcard (the inverse of "Extract to $wildcard...")
--   v1.6 Visual Editor: dropdown options in the create/edit field form can now be reordered with Up/Down buttons
--   v1.5 Visual Editor: drag and drop support

-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- ~~~~~~~ SCRIPT PATH & IMGUI ~~~~~~
-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
local script_path = ({ reaper.get_action_context() })[2]:match("(.+[/\\])")

-- ReaImGui check, shared via the Schapps ReaImGUI Theme package
local imgui_check = script_path .. "../Common/ReaImGuiCheck.lua"
if not reaper.file_exists(imgui_check) then
  reaper.MB("This script requires the latest \"Schapps ReaImGUI Theme\" package.\n\nInstall or update it via Extensions > ReaPack > Browse packages.", "Missing Dependency", 0)
  return
end
if not dofile(imgui_check)("0.10.0.1") then return end

-- Shared ReaImGUI theme (Common/ReaImGuiTheme.lua): base style, fonts,
-- and widgets. Loaded here, before the acendan style helpers below
-- capture it as an upvalue.
local theme_path = script_path .. "Common/ReaImGuiTheme.lua"
if not reaper.file_exists(theme_path) then
  theme_path = script_path .. "../Common/ReaImGuiTheme.lua"
end
local theme = dofile(theme_path)

-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- ~~~~~~~ INLINED UTILITIES ~~~~~~~~
-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
local acendan = {}

-- Debug & Messages
function acendan.dbg(...)
  local args = {...}
  local str = ""
  for i = 1, #args do
    if type(args[i]) == "table" then
      str = str .. "[" .. table.concat(args[i], ", ") .. "]" .. "\n"
    else
      str = str .. tostring(args[i]) .. "\t"
    end
  end
  reaper.ShowConsoleMsg(str .. "\n")
end

function acendan.msg(msg, title)
  local title = title or "Info"
  reaper.MB(tostring(msg), title, 0)
end

-- OS / Path
function acendan.getOS()
  local win = string.find(reaper.GetOS(), "Win") ~= nil
  local sep = win and '\\' or '/'
  return win, sep
end

function acendan.pathBuilder(prefix, paths)
  local _, sep = acendan.getOS()
  local full = prefix
  for _, subpath in ipairs(paths) do
    full = full .. sep .. subpath
  end
  return full
end

-- String helpers
function acendan.stringStarts(str, start)
  return str:sub(1, #start) == start
end

function acendan.stringEnds(str, ending)
  return ending == "" or str:sub(-#ending) == ending
end

function acendan.encapsulate(str)
  if str:find("%s") then
    str = '"' .. str .. '"'
  end
  return str
end

function acendan.uncapsulate(str)
  if acendan.stringStarts(str, '"') and acendan.stringEnds(str, '"') then
    str = str:sub(2, -2)
  end
  return str
end

-- Table helpers
function acendan.tableLength(t)
  local i = 0
  for _ in pairs(t) do i = i + 1 end
  return i
end

function acendan.tableContainsVal(t, val)
  for index, value in ipairs(t) do
    if value == val then return index end
  end
  return false
end

function acendan.tableCountOccurrences(t, val)
  local occurrences = 0
  for _, value in ipairs(t) do
    if value == val then occurrences = occurrences + 1 end
  end
  return occurrences
end

-- File / Directory helpers
function acendan.fileExists(filename)
  return reaper.file_exists(filename)
end

function acendan.directoryExists(folder)
  local ok, err, code = os.rename(folder .. "/", folder .. "/")
  if not ok then
    if code == 13 then return true end
  end
  return ok, err
end

function acendan.promptForFile(message, start_dir, start_file, exts, allow_mult)
  if reaper.JS_Dialog_BrowseForSaveFile then
    local ret, file = reaper.JS_Dialog_BrowseForOpenFiles(message, start_dir or "", start_file or "", exts or "",
      allow_mult or false)
    if ret and file ~= "" then return file end
    return nil
  else
    acendan.msg(
      "Please install JS_ReaScript REAPER extension, available in Reapack extension, under ReaTeam Extensions repository.",
      "Missing JS API")
    return nil
  end
end

-- Media item selection helpers
function acendan.saveSelectedItems(items_table)
  for i = 1, reaper.CountSelectedMediaItems(0) do
    items_table[i] = reaper.GetSelectedMediaItem(0, i - 1)
  end
end

function acendan.restoreSelectedItems(items_table)
  reaper.Main_OnCommand(40289, 0) -- Unselect all media items
  for i = 1, acendan.tableLength(items_table) do
    reaper.SetMediaItemSelected(items_table[i], true)
  end
end

-- NVK folder item helpers
function acendan.isFolderItem(item)
  return select(2,
    reaper.GetSetMediaItemTakeInfo_String(reaper.GetActiveTake(item), 'P_EXT:nvk_take_source_type_v2', '', false)) ==
    'EMPTY'
end

function acendan.isTopLevelFolderItem(item, others)
  local track = reaper.GetMediaItem_Track(item)
  local parent = reaper.GetMediaTrackInfo_Value(track, "P_PARTRACK")
  local item_start = reaper.GetMediaItemInfo_Value(item, "D_POSITION")
  local item_len = reaper.GetMediaItemInfo_Value(item, "D_LENGTH")
  local item_end = item_start + item_len
  if parent == 0 then return true end
  for _, other in ipairs(others) do
    local other_is_nvk = acendan.isFolderItem(other)
    local other_track = reaper.GetMediaItem_Track(other)
    local other_start = reaper.GetMediaItemInfo_Value(other, "D_POSITION")
    local other_len = reaper.GetMediaItemInfo_Value(other, "D_LENGTH")
    local other_end = other_start + other_len
    if other_is_nvk and parent == other_track and item_start >= other_start - 0.01 and item_end <= other_end + 0.01 then
      return false
    end
  end
  return true
end

-- Region / Marker helpers
function acendan.getRegionManagerListAndItemCount()
  local title = reaper.JS_Localize('Region/Marker Manager', 'common')
  local manager = reaper.JS_Window_Find(title, true)
  if not manager then
    reaper.Main_OnCommand(40326, 0)
    manager = reaper.JS_Window_Find(title, true)
  end
  if manager then
    reaper.DockWindowActivate(manager)
    local lv = reaper.JS_Window_FindChildByID(manager, 1071)
    local item_cnt = reaper.JS_ListView_GetItemCount(lv)
    return lv, item_cnt
  else
    reaper.MB("Unable to get Region/Marker Manager!", "Error", 0)
    return
  end
end

function acendan.getRegionsAndMarkerInManagerOrder(lv, cnt)
  local regions = {}
  local marker = {}
  for i = 0, cnt - 1 do
    local rgnMrkString_TEMP = reaper.JS_ListView_GetItemText(lv, i, 1)
    if rgnMrkString_TEMP:match("R%d") then
      local RGN_Index = string.gsub(rgnMrkString_TEMP, "R", "")
      regions[i] = tonumber(RGN_Index)
    elseif rgnMrkString_TEMP:match("M%d") then
      local MRK_Index = string.gsub(rgnMrkString_TEMP, "M", "")
      marker[i] = tonumber(MRK_Index)
    end
  end
  return regions, marker
end

function acendan.getSelectedRegions()
  local rgn_list, item_count = acendan.getRegionManagerListAndItemCount()
  if not rgn_list then return end
  local regionOrderInManager, _ = acendan.getRegionsAndMarkerInManagerOrder(rgn_list, item_count)
  if item_count == 0 then return end

  local indexSelRgn = {}
  local keys = {}
  for posInRgnMgn, markerNum in pairs(regionOrderInManager) do
    local sel = reaper.JS_ListView_GetItemState(rgn_list, posInRgnMgn)
    if sel > 1 then
      table.insert(keys, posInRgnMgn)
    end
  end
  table.sort(keys)
  for _, posInRgnMgn in ipairs(keys) do
    indexSelRgn[#indexSelRgn + 1] = regionOrderInManager[posInRgnMgn]
  end
  return indexSelRgn
end

function acendan.deleteProjectMarkers(delrgns, pos, contains, tolerance)
  tolerance = tolerance or 0.01
  local _, num_markers, num_regions = reaper.CountProjectMarkers(0)
  local num_total = num_markers + num_regions
  if num_markers > 0 then
    local del_mkrs = {}
    local i = 0
    while i < num_total do
      local _, isrgn, mkpos, _, name, markrgnindexnumber, _ = reaper.EnumProjectMarkers3(0, i)
      if (isrgn == delrgns) and (math.abs(mkpos - pos) < 0.01) and name:find(contains) then
        del_mkrs[#del_mkrs + 1] = markrgnindexnumber
      end
      i = i + 1
    end
    for _, mkr in ipairs(del_mkrs) do
      reaper.DeleteProjectMarker(0, mkr, false)
    end
  end
end

-- ImGui style tables (defined after require 'imgui')
--
-- The base palette, style vars, and body font all come from theme.Push
-- (Common/ReaImGuiTheme.lua), so the configured accent color and fonts
-- apply here like every other Schapps ReaImGui script. These tables only
-- hold what this script layers on top: colors for slots the shared theme
-- doesn't set, and the flattened active tab (overline in the accent color,
-- read fresh each frame so a Theme Settings change applies live).
acendan.ImGui_Styles = {}
acendan.ImGui_Styles.colors = {
  { reaper.ImGui_Col_DragDropTarget,       0xCDA4DEFF },
  { reaper.ImGui_Col_TextSelectedBg,       0xD8BFD864 },
  { reaper.ImGui_Col_TabSelected,          0x282828FF },
  { reaper.ImGui_Col_TabSelectedOverline,  function() return theme.GetAccentColor() end },
  { reaper.ImGui_Col_PlotLines,            0xB19CD9FF },
  { reaper.ImGui_Col_PlotLinesHovered,     0xB19CD9FF },
  { reaper.ImGui_Col_PlotHistogram,        0xB19CD932 },
  { reaper.ImGui_Col_PlotHistogramHovered, 0xB19CD932 },
  { reaper.ImGui_Col_DockingPreview,       1123734963 },
  { reaper.ImGui_Col_TableBorderLight,     993737727  },
  { reaper.ImGui_Col_TableBorderStrong,    1330597887 },
  { reaper.ImGui_Col_TableHeaderBg,        858993663  },
}
-- Style vars multiplied by the UI-scale slider, on top of theme.Push's
-- own values for them.
acendan.ImGui_Styles.scalable = {
  reaper.ImGui_StyleVar_WindowPadding(),
  reaper.ImGui_StyleVar_FramePadding(),
  reaper.ImGui_StyleVar_ItemSpacing(),
}

-- Hacky ChildWindow flag for autofill combo
if not reaper.ImGui_WindowFlags_ChildWindow then
  reaper.ImGui_WindowFlags_ChildWindow = function() return 1 << 24 end
end
acendan.ImGui_AutoFillComboFlags = reaper.ImGui_WindowFlags_ChildWindow() | reaper.ImGui_WindowFlags_NoMove()

-- ImGui settings persistence (ExtState)
function acendan.ImGui_GetSetting(key, default)
  return reaper.HasExtState("acendan_imgui", key) and reaper.GetExtState("acendan_imgui", key) or default
end

function acendan.ImGui_GetSettingBool(key, default)
  return acendan.ImGui_GetSetting(key, default and "true" or "false") == "true"
end

function acendan.ImGui_SetSetting(key, value)
  return reaper.SetExtState("acendan_imgui", key, value, true)
end

function acendan.ImGui_SetSettingBool(key, value)
  return acendan.ImGui_SetSetting(key, tostring(value))
end

-- ImGui color helper
function acendan.ImGui_HSV(h, s, v, a)
  local r, g, b = reaper.ImGui_ColorConvertHSVtoRGB(h, s, v)
  return reaper.ImGui_ColorConvertDouble4ToU32(r, g, b, a or 1.0)
end

-- ImGui scale.
function acendan.ImGui_GetScale()
  return acendan.ImGui_GetSetting("ui_scale", 1.0)
end

function acendan.ImGui_SetScale(scale)
  acendan.ImGui_SetSetting("ui_scale", scale or acendan.ImGui_GetScale())
end

function acendan.ImGui_ScaleSlider(flags)
  local scale = acendan.ImGui_GetSetting("ui_scale", 1.0)
  local rv, scale = reaper.ImGui_SliderDouble(ctx, "UI Scale", scale, 0.5, 3.0, "%.2f",
    flags or reaper.ImGui_SliderFlags_AlwaysClamp())
  if rv then
    acendan.ImGui_SetSetting("ui_scale", scale)
    return true
  end
  acendan.ImGui_Tooltip("Adjust the scale of the GUI elements.\n\nCtrl+Click to type in values.")
  return false
end

-- ImGui style push/pop
function acendan.ImGui_PushStyles()
  local styles = acendan.ImGui_Styles
  styles.theme_colors, styles.theme_vars = theme.Push(ctx)
  styles.pushed_colors = 0
  for _, value in ipairs(styles.colors) do
    if value[1] then
      local color = value[2]
      if type(color) == "function" then color = color() end
      reaper.ImGui_PushStyleColor(ctx, value[1](), color)
      styles.pushed_colors = styles.pushed_colors + 1
    end
  end
  local scale = acendan.ImGui_GetScale()
  for _, style_var in ipairs(styles.scalable) do
    local x, y = reaper.ImGui_GetStyleVar(ctx, style_var)
    reaper.ImGui_PushStyleVar(ctx, style_var, x * scale, y * scale)
  end
end

function acendan.ImGui_PopStyles()
  local styles = acendan.ImGui_Styles
  reaper.ImGui_PopStyleVar(ctx, #styles.scalable)
  reaper.ImGui_PopStyleColor(ctx, styles.pushed_colors)
  theme.Pop(ctx, styles.theme_colors, styles.theme_vars)
end

-- The shared theme's configured monospace font (Theme Settings script).
function acendan.ImGui_PushMonoFont(size)
  theme.PushMonoFont(ctx, size)
end

-- ImGui widgets
function acendan.ImGui_HelpMarker(desc, wrap_pos)
  wrap_pos = wrap_pos or 18.0
  reaper.ImGui_SameLine(ctx)
  reaper.ImGui_TextDisabled(ctx, '(?)')
  acendan.ImGui_Tooltip(desc, wrap_pos)
end

function acendan.ImGui_Tooltip(desc, wrap_pos)
  wrap_pos = wrap_pos or 18.0
  if reaper.ImGui_IsItemHovered(ctx) then
    if reaper.ImGui_BeginTooltip(ctx) then
      reaper.ImGui_PushTextWrapPos(ctx, reaper.ImGui_GetFontSize(ctx) * wrap_pos)
      reaper.ImGui_Text(ctx, desc)
      reaper.ImGui_PopTextWrapPos(ctx)
      reaper.ImGui_EndTooltip(ctx)
    end
  end
end

-- Small square icon button (a Font Awesome glyph from the shared theme),
-- as tall as an InputText row so it lines up beside one. Used for the
-- move up / move down / remove buttons on list rows. Unlike
-- theme.IconButton, the glyph is drawn with ImGui_GetColor, which applies
-- the current style alpha, so it dims inside BeginDisabled like the
-- button does. `id` must be unique within the current ID scope.
acendan.Icons = {
  UP     = theme.Icons.CHEVRON_UP,
  DOWN   = theme.Icons.CHEVRON_DOWN,
  REMOVE = theme.Icons.CLOSE,
}

function acendan.ImGui_SmallIconButtonSize()
  return reaper.ImGui_GetFrameHeight(ctx)
end

-- `size` (optional) overrides the default frame-height square.
function acendan.ImGui_SmallIconButton(icon, id, tooltip, size)
  size = size or reaper.ImGui_GetFrameHeight(ctx)
  local glyph_size = math.floor(reaper.ImGui_GetFontSize(ctx) * 0.75 + 0.5)
  local clicked = reaper.ImGui_Button(ctx, "##" .. id, size, size)
  if tooltip then acendan.ImGui_Tooltip(tooltip) end
  local x0, y0 = reaper.ImGui_GetItemRectMin(ctx)
  theme.PushIconFont(ctx, glyph_size)
  local gw, gh = reaper.ImGui_CalcTextSize(ctx, icon)
  reaper.ImGui_DrawList_AddText(reaper.ImGui_GetWindowDrawList(ctx),
    x0 + (size - gw) * 0.5, y0 + (size - gh) * 0.5,
    reaper.ImGui_GetColor(ctx, reaper.ImGui_Col_Text()), icon)
  theme.PopIconFont(ctx)
  return clicked
end

function acendan.ImGui_Button(label, callback, color)
  local col_normal, col_hover, col_active
  if type(color) == "table" then
    -- RGB mode: color = {r, g, b} in 0-255
    local r, g, b = color[1] / 255, color[2] / 255, color[3] / 255
    col_normal = reaper.ImGui_ColorConvertDouble4ToU32(r, g, b, 1.0)
    col_hover  = reaper.ImGui_ColorConvertDouble4ToU32(math.min(r * 1.3, 1), math.min(g * 1.3, 1), math.min(b * 1.3, 1), 1.0)
    col_active = reaper.ImGui_ColorConvertDouble4ToU32(math.min(r * 1.6, 1), math.min(g * 1.6, 1), math.min(b * 1.6, 1), 1.0)
  else
    -- Hue mode: color = hue in 0-1
    col_normal = acendan.ImGui_HSV(color, 0.5, 0.5, 1.0)
    col_hover  = acendan.ImGui_HSV(color, 0.7, 0.7, 1.0)
    col_active = acendan.ImGui_HSV(color, 0.8, 0.8, 1.0)
  end
  reaper.ImGui_PushID(ctx, 0)
  reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_Button(),        col_normal)
  reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_ButtonHovered(), col_hover)
  reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_ButtonActive(),  col_active)
  if reaper.ImGui_Button(ctx, label) then
    reaper.PreventUIRefresh(1)
    reaper.Undo_BeginBlock()
    callback()
    reaper.Undo_EndBlock(label, -1)
    reaper.PreventUIRefresh(-1)
    reaper.UpdateArrange()
  end
  reaper.ImGui_PopStyleColor(ctx, 3)
  reaper.ImGui_PopID(ctx)
end

-- YAML loader (uses script-relative Lib/yaml.lua)
acendan.loadYaml = function(filename)
  local _, sep = acendan.getOS()
  local yamllib = script_path .. "Lib" .. sep .. "yaml.lua"
  if not yaml and reaper.file_exists(yamllib) then dofile(yamllib) end
  if not yaml then
    acendan.msg("Failed to load YAML library!\n\nExpected: " .. yamllib, "The Last Renamer")
    return nil
  end
  if not reaper.file_exists(filename) then return nil end

  local function readAll(file)
    local f = io.open(file, "rb")
    local content = f:read("*all")
    f:close()
    return content
  end
  local content = readAll(filename)

  -- Replace $wildcards. Pass 1 collects every "$name: value" definition
  -- (column 0) wherever it sits in the file; pass 2 replaces each $name
  -- reference with its value. Each reference is matched as a WHOLE name
  -- ("%$([%w_]+)" is greedy), so $Character never eats the start of
  -- $CharacterSEType - the old per-wildcard gsub did, depending on pairs()
  -- order, turning that dropdown into a text field. The replacement is a
  -- function, so a '%' in a wildcard's items is taken literally. Unknown
  -- names are left as they are.
  local lines, wildcards = {}, {}
  for line in content:gmatch("([^\r\n]*)\r?\n?") do
    if line:sub(1, 1) == "$" and line:find(":") then
      local wc_key, wc_val = line:match("^%$([%w_]+)%s*:%s*(.-)%s*$")
      if wc_key then wildcards[wc_key] = wc_val end
    elseif #line > 0 then
      lines[#lines + 1] = line
    end
  end
  for i, line in ipairs(lines) do
    lines[i] = line:gsub("%$([%w_]+)", function(name) return wildcards[name] end)
  end
  content = table.concat(lines, "\r\n") .. "\r\n"

  return yaml.eval(content)
end

-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- ~~~~~~~~~~~~ CONSTANTS ~~~~~~~~~~~
-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

local WIN, SEP = acendan.getOS()
local SCRIPT_NAME = ({ reaper.get_action_context() })[2]:match("([^/\\_]+)%.lua$")
local SCRIPT_DIR  = ({ reaper.get_action_context() })[2]:sub(1,
  ({ reaper.get_action_context() })[2]:find(SEP .. "[^" .. SEP .. "]*$"))

-- Fallback size for the very first launch ever (before any resize has been
-- persisted) - see wgt.window_w/window_h in Init()/Main(), which track and
-- restore whatever size the user last manually resized the window to,
-- shared uniformly across both naming modes (no per-mode auto-sizing - the
-- window is plainly resizable, same size regardless of which tab is active,
-- and simply remembers the user's own last resize across sessions).
local WINDOW_SIZE  = { width = 500, height = 700 }
local FILES_PANE_WIDTH     = 460   -- default width of the Files target's pane (unscaled px)
local FILES_PANE_MIN_WIDTH = 260
local NAMING_MIN_WIDTH     = 320   -- the naming side never gets narrower than this
local SPLITTER_WIDTH       = 8
local WINDOW_FLAGS = reaper.ImGui_WindowFlags_NoCollapse()
local CONFIG_FLAGS = reaper.ImGui_ConfigFlags_DockingEnable() | reaper.ImGui_ConfigFlags_NavEnableKeyboard()
local SLIDER_FLAGS = reaper.ImGui_SliderFlags_AlwaysClamp()
local FLT_MIN, FLT_MAX = reaper.ImGui_NumericLimits_Float()
local DBL_MIN, DBL_MAX = reaper.ImGui_NumericLimits_Double()

local SCHEMES_DIR = SCRIPT_DIR .. "Schemes" .. SEP
local BACKUPS_DIR = SCRIPT_DIR .. "Backups" .. SEP
local PRESETS_DIR = SCRIPT_DIR .. "Presets" .. SEP
local META_DIR    = SCRIPT_DIR .. "Meta" .. SEP

local META_MKR_PREFIX = "#META"

-- Tab bar sizing/accent, used by Main()'s BeginTabBar block and by
-- TabItem/NamingModeTabItem below. TabFramePadding() must wrap the whole
-- BeginTabBar/EndTabBar block, not just each BeginTabItem call -- the tab
-- bar reserves its own overall height (and centers each label within a
-- tab) using whatever padding is active when it's built, so padding
-- pushed only around individual BeginTabItem calls left the bar itself
-- reserving its old (smaller) height, and the taller pills overflowed
-- into the content below. COMPACT_FRAME_PADDING is pushed back around
-- each tab's own content so buttons/fields inside match the padding
-- used everywhere else in the app (acendan.ImGui_Styles.vars' own
-- FramePadding, which now matches the shared theme).
local TAB_HEIGHT = 26 -- matches Smart Export Selected Items' preset tabs

-- Frame padding {10, y} where y is whatever's needed to make a tab pill
-- exactly TAB_HEIGHT tall, given the current font's actual line height
-- (computed at runtime rather than hardcoded, so it stays exact
-- regardless of font/scale).
local function TabFramePadding()
  local pad_y = math.max(0, (TAB_HEIGHT - reaper.ImGui_GetTextLineHeight(ctx)) / 2)
  return 10, pad_y
end

local COMPACT_FRAME_PADDING = { 10, 6 }

-- Smart-Export-style 3px colored left-edge accent on whichever tab was
-- most recently submitted via BeginTabItem -- delegates to the shared
-- theme.DrawTabAccent (ReaImGuiTheme.lua), which works the same way
-- regardless of the reaper.ImGui_* vs ImGui.* binding style calling it,
-- since both operate on the same underlying ctx.
local function DrawTabAccent(color)
  theme.DrawTabAccent(ctx, color)
end

-- Scheme-editor modules (dofile'd once at startup, not inside Main()/defer -
-- dofile always re-executes, no require-style memoization/caching). These
-- can't see this script's `local acendan`, so it's injected explicitly.
local P4Integration             = dofile(script_path .. "Lib" .. SEP .. "P4Integration.lua")
local SchemeEditor              = dofile(script_path .. "Lib" .. SEP .. "SchemeEditor.lua")
local SchemeEditorGui           = dofile(script_path .. "Lib" .. SEP .. "SchemeEditorGui.lua")
local SchemeStructureEditor     = dofile(script_path .. "Lib" .. SEP .. "SchemeStructureEditor.lua")
local SchemeStructureEditorGui  = dofile(script_path .. "Lib" .. SEP .. "SchemeStructureEditorGui.lua")
local SchemeVisualizer          = dofile(script_path .. "Lib" .. SEP .. "SchemeVisualizer.lua")
-- Quick Naming's two modules are dofile'd here (with the others) but their
-- init() calls are deferred to the bottom of this file - unlike the modules
-- above, they depend on local functions (TryMatchField, SplitBySep,
-- Capitalize, PreviewRename, ...) that aren't defined yet at this point in
-- the script, since Lua executes top-to-bottom and those are declared much
-- further down.
local NamePredictor             = dofile(script_path .. "Lib" .. SEP .. "NamePredictor.lua")
local QuickNamingGui            = dofile(script_path .. "Lib" .. SEP .. "QuickNamingGui.lua")
-- Also init()'d at the bottom of this file, for the same reason.
local FilesPane                 = dofile(script_path .. "Lib" .. SEP .. "FilesPane.lua")
SchemeEditorGui.init(SchemeEditor, acendan)
P4Integration.init({
  msg         = acendan.msg,
  get_enabled = function() return GetPreviousValue("opt_enable_p4", false) == "true" end,
})
SchemeEditor.init({
  backups_dir     = BACKUPS_DIR,
  sep             = SEP,
  dir_exists      = acendan.directoryExists,
  msg             = acendan.msg,
  ensure_writable = P4Integration.EnsureWritable,
})
SchemeStructureEditor.init(SchemeEditor)
SchemeStructureEditorGui.init(SchemeStructureEditor, acendan)
SchemeVisualizer.init(acendan, SchemeStructureEditorGui)

-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- ~~~~~~~~~~~~ FUNCTIONS ~~~~~~~~~~~
-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

function Init()
  wgt = {}
  wgt.schemes  = FetchSchemes()
  wgt.scheme   = GetPreviousValue("scheme", wgt.schemes[1])
  wgt.data     = nil
  wgt.meta     = nil
  wgt.name     = ""
  wgt.preset   = {}
  wgt.history  = {}
  wgt.dragdrop = {}
  wgt.serialize = {}
  wgt.values   = {}
  wgt.last_selected_item = nil
  wgt.naming_mode          = GetPreviousValue("opt_naming_mode", "scheme")
  wgt.naming_mode_restored = false
  -- Whatever the user last manually resized the window to (any session),
  -- shared uniformly across both naming modes - see the size-tracking
  -- block near the top of Main(), right after Begin(), which keeps these
  -- in sync with the window's actual live size and persists on change.
  wgt.window_w = tonumber(GetPreviousValue("opt_window_w", WINDOW_SIZE.width))
  wgt.window_h = tonumber(GetPreviousValue("opt_window_h", WINDOW_SIZE.height))

  wgt.targets = {}
  wgt.targets.Regions = { "Selected", "All", "Time Selection", "Edit Cursor" }
  wgt.targets.Items   = { "Selected", "All" }
  wgt.targets.Tracks  = { "Selected", "All" }
  wgt.targets.Files   = { "Selected", "All" }
  wgt.files_pane_w    = tonumber(GetPreviousValue("opt_files_pane_w", FILES_PANE_WIDTH))
  -- Reopening with the Files target: start wide enough for its pane.
  if GetPreviousValue("target", nil) == "Files" then
    wgt.window_w = math.max(wgt.window_w, WINDOW_SIZE.width + wgt.files_pane_w)
  end

  if not LoadScheme(wgt.scheme) then wgt.scheme = nil end

  ctx = reaper.ImGui_CreateContext(SCRIPT_NAME, CONFIG_FLAGS)
  local scale = acendan.ImGui_GetScale()
  reaper.ImGui_SetNextWindowSize(ctx, wgt.window_w * scale, wgt.window_h * scale)
  acendan.ImGui_SetScale(scale)
end

function LoadField(field)
  local unskippable = (field.skip and field.skip == false) or not field.skip
  local meta = field.meta and true or false
  local sep = (wgt.name == "" or meta) and "" or field.separator and field.separator or wgt.data.separator
  local value = ""
  local wildcard_help = ""
  local serialize = meta and wgt.meta.serialize or wgt.serialize
  local root = meta and wgt.meta.fields or wgt.data.fields
  local hidden = false

  if meta and not field.value then return end

  if type(field.value) == "number" or field.numwild then
    local rv, str = reaper.ImGui_InputText(ctx, field.field, tostring(field.value))
    if rv then
      if tonumber(str) then
        field.value = tonumber(str)
        field.numwild = false
      elseif str == "$num" then
        field.value = str
        field.numwild = true
      end
      AppendSerializedField(serialize, field.field, field.value)
    end
    if not meta then
      wgt.enumeration = {
        start    = field.value,
        zeroes   = field.zeroes or 1,
        singles  = field.singles or false,
        wildcard = "$enum",
        sep      = sep
      }
      value = field.numwild and "$num" or wgt.enumeration.wildcard
      wildcard_help = wildcard_help .. "$num: Use project number from renaming target.\n"
    end

  elseif type(field.value) == "string" then
    local rv, str = reaper.ImGui_InputTextWithHint(ctx, field.field, field.hint, field.value)
    if rv then
      field.value = TruncateChars(str, field.maxchars)
      AppendSerializedField(serialize, field.field, field.value)
    end
    if field.maxchars then
      acendan.ImGui_Tooltip("Up to " .. field.maxchars .. " characters.")
    end
    if not meta then
      -- `zeroes` on a text field pads an all-digit entry the same way a
      -- number field's zeroes pads the count ("300" with zeroes: 6 ->
      -- "0000300"); anything else is used as typed.
      value = (field.zeroes and field.value:match("^%d+$")) and PadZeroes(field.value, field.zeroes) or field.value
      wildcard_help = wildcard_help .. "$name: Use original name from renaming target.\n"
    end

  elseif type(field.value) == "table" and IsHiddenLinked(root, field) then
    -- "Hide if linked": not drawn, but still follows its group and adds its
    -- own short code to the name. Only speaks up when the group's pick isn't
    -- one of its items, since it then silently drops out of the name.
    hidden = true
    if not field.selected then field.selected = field.default or 0 end
    local text = field.selected and field.value[field.selected]
    if text == nil then
      local group_text = LinkedGroupText(root, field)
      if group_text then
        reaper.ImGui_TextColored(ctx, 0xFFFF00BB, ('%s (hidden) has no "%s"'):format(field.field, group_text))
        acendan.ImGui_Tooltip(field.field .. " is linked to this group and hidden from the list, but it doesn't " ..
          "have this item, so it's left out of the name.\n\nAdd the item to " .. field.field ..
          " in the Visual Editor, or untick its \"Hide if linked\" box to pick something by hand.")
      end
    end
    if not meta then
      value = (field.selected and field.short) and field.short[field.selected] or text or ""
    end

  elseif type(field.value) == "table" then
    if not field.selected then field.selected = field.default or 0 end
    if not field.filter then
      field.filter = reaper.ImGui_CreateTextFilter(field.value[field.selected] or "")
      reaper.ImGui_Attach(ctx, field.filter)
    end
    local source_path = meta and wgt.meta.__scheme_path or wgt.data.__scheme_path
    local rv, rownum, rowtext, reload_requests
    if GetPreviousValue("opt_autofill", false) == "true" then
      rv, rownum, rowtext, reload_requests = SchemeEditorGui.AutoFillComboBox(ctx, field, source_path, field.filter)
    else
      rv, rownum, rowtext, reload_requests = SchemeEditorGui.ComboBox(ctx, field, source_path)
    end
    if rv then
      field.selected = rownum
      AppendSerializedField(serialize, field.field, field.selected)
      if field.link ~= nil then
        PropagateLinkedSelection(meta and wgt.meta.fields or wgt.data.fields, field, serialize)
      end
    end
    if reload_requests then
      wgt.__pending_reload = { is_meta = meta, requests = reload_requests }
    end
    if not meta then
      value = (field.selected and field.short) and field.short[field.selected] or
          (field.selected) and field.value[field.selected] or ""
    end

  elseif type(field.value) == "boolean" then
    local rv, bool = reaper.ImGui_Checkbox(ctx, field.field, field.value)
    if rv then
      field.value = bool
      AppendSerializedField(serialize, field.field, field.value)
    end
    if not meta then
      -- Defensive fallback to "" for a missing btrue/bfalse: every
      -- hand-authored scheme sets both explicitly (even as ""), but a
      -- scheme missing one (e.g. authored elsewhere, or hand-edited)
      -- should just contribute nothing to the name, not crash the script
      -- with "attempt to concatenate a nil value" below.
      value = (field.value and (field.btrue or "")) or (field.bfalse or "")
    end
  end

  if unskippable and value ~= "" and not meta then
    if field.capitalization then value = Capitalize(value, field.capitalization) end
    wgt.name = wgt.name .. sep .. value
    wgt.values[#wgt.values + 1] = value
  end

  local empty_short = (field.selected and field.short) and field.short[field.selected] == "" or false
  if field.required and value == "" and not empty_short then
    if not hidden then
      reaper.ImGui_SameLine(ctx)
      reaper.ImGui_TextColored(ctx, 0xFF0000FF, "*")
    end
    if wgt.required == "" then wgt.required = field.field end
  end
  if hidden then return end

  if field.help and wildcard_help ~= "" then
    acendan.ImGui_HelpMarker(field.help .. "\n\nWildcards\n" .. wildcard_help)
  elseif field.help then
    acendan.ImGui_HelpMarker(field.help)
  elseif wildcard_help ~= "" then
    acendan.ImGui_HelpMarker("Wildcards\n" .. wildcard_help)
  end
end

-- Dropdowns sharing the same `link:` group name pick the same item: when
-- `src` changes, every other dropdown in that group (anywhere in the scheme,
-- visible or not) selects the item with the same text, or clears if it has
-- no such item. Matched by text, not index, so a shorter list (e.g. just the
-- enemies) can link to a full one. Each field keeps its own short codes.
function PropagateLinkedSelection(root, src, serialize)
  local group = tostring(src.link)
  local text = src.selected and src.value[src.selected]
  text = text ~= nil and tostring(text) or nil
  local function walk(fields)
    for _, f in ipairs(fields or {}) do
      if f ~= src and f.link ~= nil and tostring(f.link) == group and type(f.value) == "table" then
        local idx = 0
        if text then
          for i, v in ipairs(f.value) do
            if tostring(v) == text then idx = i; break end
          end
        end
        f.selected = idx
        if f.filter then reaper.ImGui_TextFilter_Set(f.filter, f.value[idx] or "") end
        AppendSerializedField(serialize, f.field, f.selected)
      end
      walk(f.fields)
    end
  end
  walk(root)
end

-- Calls fn(f) for every other dropdown in `field`'s link group.
local function EachLinkedPeer(root, field, fn)
  local group = tostring(field.link)
  local function walk(fields)
    for _, f in ipairs(fields or {}) do
      if f ~= field and f.link ~= nil and tostring(f.link) == group and type(f.value) == "table" then
        if fn(f) then return true end
      end
      if walk(f.fields) then return true end
    end
  end
  return walk(root) or false
end

-- A `hidelinked` dropdown is hidden from the list as long as its link group
-- has at least one dropdown that isn't hidden, so the group can always be
-- picked from somewhere.
function IsHiddenLinked(root, field)
  if not field.hidelinked or field.link == nil then return false end
  return EachLinkedPeer(root, field, function(f) return not f.hidelinked end)
end

-- The item currently picked in `field`'s link group (from a dropdown that
-- has a selection), or nil if nothing in the group is picked.
function LinkedGroupText(root, field)
  local text
  EachLinkedPeer(root, field, function(f)
    local v = f.selected and f.value[f.selected]
    if v ~= nil then text = tostring(v); return true end
  end)
  return text
end

function PassesIDCheck(field, parent)
  if field.id == nil then return true end
  if not parent then return false end
  if type(field.id) == "table" then
    for i, id in ipairs(field.id) do
      if parent.value[parent.selected] == id then return true end
    end
    return false
  end
  if type(field.id) == "boolean" then
    return parent.value == field.id
  end
  return parent.value[parent.selected] == field.id
end

function LoadFields(fields, parent, path)
  path = path or {}
  for i, field in ipairs(fields) do
    if PassesIDCheck(field, parent) then
      field.__path = { table.unpack(path) }
      field.__path[#field.__path + 1] = i
      LoadField(field)
      if field.fields then LoadFields(field.fields, field, field.__path) end
    end
  end
end

function LoadTargets()
  if not wgt.target then wgt.target = GetPreviousValue("target", nil) end
  if not wgt.mode   then wgt.mode   = GetPreviousValue("mode",   nil) end

  if reaper.ImGui_BeginCombo(ctx, "Target", wgt.target) then
    for target, modes in pairs(wgt.targets) do
      if reaper.ImGui_Selectable(ctx, target, wgt.target == target) then
        wgt.target = target
        SetCurrentValue("target", target)
        wgt.mode = nil
        DeleteCurrentValue("mode")
        -- Make room for the Files pane if the window is too narrow for it.
        if target == "Files" and wgt.window_w < WINDOW_SIZE.width + wgt.files_pane_w then
          wgt.__pending_resize = { WINDOW_SIZE.width + wgt.files_pane_w, wgt.window_h }
        end
      end
    end
    reaper.ImGui_EndCombo(ctx)
  end
  if wgt.target then
    if reaper.ImGui_BeginCombo(ctx, "Mode", wgt.mode) then
      for i, mode in ipairs(wgt.targets[wgt.target]) do
        if reaper.ImGui_Selectable(ctx, mode, wgt.mode == mode) then
          wgt.mode = mode
          SetCurrentValue("mode", mode)
        end
      end
      reaper.ImGui_EndCombo(ctx)
    end
  end

  if wgt.target == "Items" then
    if not wgt.overlap then wgt.overlap = GetPreviousValue("opt_overlap", false) == "true" end
    local rv, overlap = reaper.ImGui_Checkbox(ctx, "Respect Overlaps", wgt.overlap)
    if rv then
      wgt.overlap = overlap
      SetCurrentValue("opt_overlap", overlap)
    end
    acendan.ImGui_Tooltip("If checked, items that overlap each other on the same track share a number; each overlapping group gets the next number.")
  end

  if wgt.target == "Items" and wgt.mode == "Selected" and GetPreviousValue("opt_nvk_only", false) == "true" then
    reaper.ImGui_SameLine(ctx)
    reaper.ImGui_TextColored(ctx, 0x13BD99FF, "NVK")
    acendan.ImGui_Tooltip(
      "Only NVK Folder Items will be targeted when set to 'Items - Selected'.\n\nDisable this option in Settings if you want to target standard media items.")
  end
end

function ValidateFields(preview_name)
  wgt.invalid = nil
  if wgt.required ~= "" then
    wgt.invalid = "Missing field: " .. wgt.required; return
  end
  if wgt.name == "" then
    wgt.invalid = "Generated name is blank!"; return
  end
  if not wgt.target then
    wgt.invalid = "Please set a renaming target!"; return
  end
  if wgt.target and not wgt.mode then
    wgt.invalid = "Please set a renaming mode for target: " .. wgt.target; return
  end
  if wgt.data.maxchars and preview_name and #preview_name > wgt.data.maxchars then
    wgt.invalid = "Name length (" .. #preview_name .. ") exceeds max num characters (" .. wgt.data.maxchars .. ")."; return
  end
  if not wgt.data.dupes and #wgt.values > 0 then
    local dupes_tbl = {}
    for _, value in ipairs(wgt.values) do
      if wgt.data.separator and value:find(wgt.data.separator) then
        for part in value:gmatch("[^" .. wgt.data.separator .. "]+") do
          dupes_tbl[#dupes_tbl + 1] = part:lower()
        end
      else
        dupes_tbl[#dupes_tbl + 1] = value:lower()
      end
    end
    for _, value in ipairs(dupes_tbl) do
      if acendan.tableCountOccurrences(dupes_tbl, value:lower()) > 1 then
        wgt.invalid = "Duplicate field found: " .. value; return
      end
    end
  end
end

function FindField(fields, field)
  local field_name = field:match("([^:]+)")
  local field_ids = {}
  for id in field:gmatch(":(%w+)") do
    field_ids[#field_ids + 1] = id
  end
  for _, f in ipairs(fields) do
    if f.field == field_name then
      if #field_ids == 0 then return f end
      if f.id then
        for _, id in ipairs(field_ids) do
          if type(f.id) == "table" and acendan.tableContainsVal(f.id, id) or f.id == id then return f end
        end
      end
    end
    if f.fields then
      local find_field = FindField(f.fields, field)
      if find_field then return find_field end
    end
  end
end

function ClickLoadPreset()
  local preset = wgt.preset.presets[wgt.preset.idx]
  for field, value in pairs(preset) do
    if field ~= "preset" then
      local find_field = FindField(wgt.data.fields, field)
      if find_field then SetFieldValue(find_field, value) end
    end
  end
  wgt.serialize = {}
end

function LoadPresets()
  reaper.ImGui_SameLine(ctx)
  -- Auto-sized via theme.IconButtonSize, the same call Smart Export
  -- Selected Items' Browse/Wildcards buttons use -- NOT a hardcoded
  -- pixel guess. As long as the ambient FramePadding matches the shared
  -- theme's here (it does: TabFramePadding is already popped by this
  -- point, leaving acendan.ImGui_Styles.vars' own {10, 6}), this
  -- produces the exact same size as those buttons, guaranteed by using
  -- the identical formula rather than two hand-kept-in-sync numbers.
  local icon_size = reaper.ImGui_GetFontSize(ctx)
  local btn_gap = 6
  local presets_w = theme.IconButtonSize(ctx, icon_size)
  local history_w = theme.IconButtonSize(ctx, icon_size)
  local total_w = presets_w + history_w + btn_gap
  reaper.ImGui_SetCursorPosX(ctx, reaper.ImGui_GetCursorPosX(ctx) + reaper.ImGui_GetContentRegionAvail(ctx) - total_w)
  if theme.IconButton(ctx, theme.Icons.FILE_LINES .. "##presets_icon", nil, nil, icon_size) then
    RecallPresets()
    reaper.ImGui_OpenPopup(ctx, "PresetPopup")
  end
  if reaper.ImGui_IsItemHovered(ctx) then reaper.ImGui_SetTooltip(ctx, "Presets") end
  if reaper.ImGui_BeginPopup(ctx, "PresetPopup") then
    local items = {}
    for _, preset in ipairs(wgt.preset.presets) do
      items[#items + 1] = preset.preset
    end
    if reaper.ImGui_BeginListBox(ctx, "##PresetsList", -FLT_MIN,
        5 * reaper.ImGui_GetTextLineHeightWithSpacing(ctx)) then
      for n, v in ipairs(items) do
        local is_selected = wgt.preset.idx == n
        if reaper.ImGui_Selectable(ctx, v .. "##" .. tostring(n), is_selected,
            reaper.ImGui_SelectableFlags_AllowDoubleClick()) then
          wgt.preset.idx = n
          if reaper.ImGui_IsMouseDoubleClicked(ctx, reaper.ImGui_MouseButton_Left()) then
            ClickLoadPreset()
            reaper.ImGui_CloseCurrentPopup(ctx)
          end
        end
        if is_selected then reaper.ImGui_SetItemDefaultFocus(ctx) end
      end
      reaper.ImGui_EndListBox(ctx)
    end

    local enabled = wgt.preset.idx and wgt.preset.idx > 0
    if not enabled then reaper.ImGui_BeginDisabled(ctx) end
    acendan.ImGui_Button("Load", ClickLoadPreset, 0.42)
    acendan.ImGui_Tooltip(
      "Loads the selected preset into the naming fields.\n\nPro Tip: Double-click a preset to load and close this menu.")

    reaper.ImGui_SameLine(ctx)
    acendan.ImGui_Button("Overwrite", function()
      local preset = wgt.preset.presets[wgt.preset.idx].preset
      StorePreset(preset, nil, nil, nil, wgt.preset.idx)
    end, 0.15)
    acendan.ImGui_Tooltip("Overwrites the selected preset with the current naming fields.")

    reaper.ImGui_SameLine(ctx)
    acendan.ImGui_Button("Delete", function()
      DeletePreset(wgt.preset.idx)
      wgt.preset.idx = nil
    end, 0)
    if not enabled then reaper.ImGui_EndDisabled(ctx) end
    acendan.ImGui_Tooltip("Permanently deletes the selected preset.")

    reaper.ImGui_Separator(ctx)
    local rv, new_preset = reaper.ImGui_InputTextWithHint(ctx, "##new_preset", "Preset Name", wgt.preset.new)
    if rv then wgt.preset.new = new_preset end
    reaper.ImGui_SameLine(ctx)
    local enabled = wgt.preset.new and wgt.preset.new ~= ""
    if not enabled then reaper.ImGui_BeginDisabled(ctx) end
    acendan.ImGui_Button("Save", function()
      StorePreset(wgt.preset.new)
      wgt.preset.new = ""
    end, 0.42)
    acendan.ImGui_Tooltip("Saves the current naming fields as a new preset.")
    if not enabled then reaper.ImGui_EndDisabled(ctx) end

    reaper.ImGui_EndPopup(ctx)
  end
end

function ClickLoadHistory()
  local history = wgt.history.presets[wgt.history.idx]
  for field, value in pairs(history) do
    if field ~= "history" then
      local find_field = FindField(wgt.data.fields, field)
      if find_field then SetFieldValue(find_field, value) end
    end
  end
  wgt.serialize = {}
end

function LoadHistory()
  -- Explicit 6px gap (matching LoadPresets' total_w math and the
  -- Settings/Documentation row) rather than the default ItemSpacing.x
  -- (10) SameLine would otherwise use -- LoadPresets right-aligns this
  -- pair assuming a 6px gap between them, so the actual gap must match
  -- or the pair ends up a few px short of flush with the right edge.
  reaper.ImGui_SameLine(ctx, 0, 6)
  -- Auto-sized via theme.IconButtonSize -- see LoadPresets above.
  local icon_size = reaper.ImGui_GetFontSize(ctx)
  if theme.IconButton(ctx, theme.Icons.CLOCK .. "##history_icon", nil, nil, icon_size) then
    reaper.ImGui_OpenPopup(ctx, "HistoryPopup")
  end
  if reaper.ImGui_IsItemHovered(ctx) then reaper.ImGui_SetTooltip(ctx, "History") end
  if reaper.ImGui_BeginPopup(ctx, "HistoryPopup") then
    local items = {}
    for _, history in ipairs(wgt.history.presets) do
      items[#items + 1] = history.history
    end
    if reaper.ImGui_BeginListBox(ctx, "##HistoryList", 300, 5 * reaper.ImGui_GetTextLineHeightWithSpacing(ctx)) then
      for n, v in ipairs(items) do
        local is_selected = wgt.history.idx == n
        if reaper.ImGui_Selectable(ctx, v .. "##" .. tostring(n), is_selected,
            reaper.ImGui_SelectableFlags_AllowDoubleClick()) then
          wgt.history.idx = n
          if reaper.ImGui_IsMouseDoubleClicked(ctx, reaper.ImGui_MouseButton_Left()) then
            ClickLoadHistory()
            reaper.ImGui_CloseCurrentPopup(ctx)
          end
        end
        acendan.ImGui_Tooltip(v)
        if is_selected then reaper.ImGui_SetItemDefaultFocus(ctx) end
      end
      reaper.ImGui_EndListBox(ctx)
    end

    local enabled = wgt.history.idx and wgt.history.idx > 0
    if not enabled then reaper.ImGui_BeginDisabled(ctx) end
    acendan.ImGui_Button("Load", ClickLoadHistory, 0.42)
    acendan.ImGui_Tooltip(
      "Loads the selected history into the naming fields.\n\nPro Tip: Double-click a history to load and close this menu.")
    if not enabled then reaper.ImGui_EndDisabled(ctx) end

    reaper.ImGui_EndPopup(ctx)
  end
end

function TabNaming()
  if not LoadScheme(wgt.scheme) then
    wgt.load_failed = wgt.load_failed or
        (wgt.scheme and "Failed to load scheme:  " .. wgt.scheme or "Failed to load scheme!")
    reaper.ImGui_TextColored(ctx, 0xFFFF00BB,
      wgt.load_failed .. "\n\nPlease select a new scheme in the Settings tab.")
    wgt.scheme = nil
    return
  end
  wgt.load_failed = nil
  wgt.name     = ""
  wgt.required = ""
  wgt.values   = {}

  reaper.ImGui_AlignTextToFramePadding(ctx)
  reaper.ImGui_Text(ctx, wgt.data.title)
  reaper.ImGui_PushItemFlag(ctx, reaper.ImGui_ItemFlags_NoTabStop(), true)
  LoadPresets()
  LoadHistory()
  reaper.ImGui_PopItemFlag(ctx)
  local ext_app_btn = GetPreviousValue("opt_ext_app_btn", "None")
  if ext_app_btn == "Open Minori" then
    local localappdata = os.getenv("LOCALAPPDATA")
    if localappdata then
      if reaper.ImGui_Button(ctx, "Open Minori") then
        reaper.ExecProcess('"' .. localappdata .. '\\Programs\\Minori\\Minori.exe"', -1)
      end
    end
  elseif ext_app_btn == "Open Minoru" then
    if reaper.ImGui_Button(ctx, "Open Minoru") then
      reaper.ExecProcess('"C:\\Program Files\\Minoru\\Minoru.exe"', -1)
    end
  end
  reaper.ImGui_SeparatorText(ctx, "Naming Scheme")
  LoadFields(wgt.data.fields)

  local capture_label = "Capture Name"
  Button(capture_label, function()
    if wgt.target == "Files" then
      local file = FilesPane.FirstSelected()
      if file then AutoFillFromName(file.base, true) end
    else
      local sel_item = reaper.GetSelectedMediaItem(0, 0)
      if sel_item then AutoFillFromItem(sel_item, true) end
    end
  end, "Captures the name of the currently selected item (or file, with the Files target) and populates the naming fields.\n\nUse this when Auto Populate is off, or to force-capture a name that doesn't match the current scheme.")

  reaper.ImGui_SameLine(ctx)
  local clear_label = "Clear All Fields"
  Button(clear_label, function()
    ClearFields(wgt.data.title, wgt.data.fields)
    SetScheme(wgt.scheme)
  end, "Clears out all fields, restoring them to their default state.")
  if not wgt.data then return end

  reaper.ImGui_Spacing(ctx)
  reaper.ImGui_SeparatorText(ctx, "Targets")
  LoadTargets()

  local preview_name = SanitizeName(wgt.name, wgt.enumeration, {}, true)
  ValidateFields(preview_name)
  -- Feeds the Files pane's New Name column (Quick Naming does the same
  -- through its own preview table).
  if wgt.target == "Files" then
    PreviewRename(wgt.target, wgt.mode, wgt.name, wgt.enumeration or DefaultEnumeration())
  end
  reaper.ImGui_SetCursorPosY(ctx, reaper.ImGui_GetCursorPosY(ctx) + 20)
  -- The shared theme's PrimaryButton owns its own (bold, 1.3x) font, unlike
  -- the other buttons here which get their "big" look from a manual 1.5x
  -- font push -- this is the one script-wide "main action" button, matching
  -- the Rename/Render/Create buttons in the other Schapps ReaImGui scripts.
  if wgt.invalid then reaper.ImGui_BeginDisabled(ctx) end
  if theme.PrimaryButton(ctx, "Rename", nil, nil, nil, theme.Icons.PENCIL) then
    reaper.PreventUIRefresh(1)
    reaper.Undo_BeginBlock()
    ApplyName()
    reaper.Undo_EndBlock("Rename", -1)
    reaper.PreventUIRefresh(-1)
    reaper.UpdateArrange()
  end
  if wgt.invalid then reaper.ImGui_EndDisabled(ctx) end
  acendan.ImGui_Tooltip("Applies your name to the given target!\n\nPro Tip: You can press the 'Enter' key to trigger renaming from any of the fields above.")

  local has_export = HasExportScript()
  reaper.ImGui_SameLine(ctx, 0, 10)
  if not has_export then reaper.ImGui_BeginDisabled(ctx) end
  -- Secondary action button next to Rename -- same shape (bold font,
  -- 1.3x size, dark text), Secondary-accent fill instead of Primary.
  if theme.SecondaryButton(ctx, "Export", nil, nil, theme.Icons.EXPORT) then
    reaper.PreventUIRefresh(1)
    reaper.Undo_BeginBlock()
    RunExportScript()
    reaper.Undo_EndBlock("Export", -1)
    reaper.PreventUIRefresh(-1)
    reaper.UpdateArrange()
  end
  acendan.ImGui_Tooltip("Runs the export script configured in the Settings tab.")
  if not has_export then reaper.ImGui_EndDisabled(ctx) end

  if wgt.invalid then
    reaper.ImGui_TextColored(ctx, 0xFFFF00BB, wgt.invalid)
  elseif wgt.error then
    reaper.ImGui_TextColored(ctx, 0xFF0000FF, wgt.error)
  elseif reaper.ImGui_IsWindowFocused(ctx) and reaper.ImGui_IsKeyReleased(ctx, reaper.ImGui_Key_Enter()) then
    -- Scoped to this window's own focus: IsKeyReleased alone is unscoped
    -- (true regardless of which floating window has focus), which would
    -- otherwise let pressing Enter while typing in another floating window
    -- (e.g. the Scheme Visual Editor) ALSO fire this tab's rename using its
    -- own (unrelated) wgt.name. Naming Mode tabs (Scheme Naming/Quick
    -- Naming) share this same window and only ever run one at a time, so
    -- they're already mutually exclusive without needing this guard.
    ApplyName()
  end

  reaper.ImGui_SetCursorPosY(ctx, reaper.ImGui_GetCursorPosY(ctx) + 20)
  reaper.ImGui_SeparatorText(ctx, "Name Preview")

  local row_x, row_y = reaper.ImGui_GetCursorPosX(ctx), reaper.ImGui_GetCursorPosY(ctx)
  local avail_w = select(1, reaper.ImGui_GetContentRegionAvail(ctx))
  local copy_icon_size = reaper.ImGui_GetFontSize(ctx)
  local copy_w = theme.IconButtonSize(ctx, copy_icon_size)

  -- Wrap before the reserved icon-button column on the right, not the
  -- full window width, so a long preview name can't run under the button.
  reaper.ImGui_PushTextWrapPos(ctx, row_x + avail_w - copy_w - 8)
  -- 13px literal, matching Smart Export Selected Items' own mono_font
  -- pushes exactly, rather than GetFontSize(ctx) (whatever the ambient
  -- default happens to be here, which may not actually be 13).
  acendan.ImGui_PushMonoFont(13)
  reaper.ImGui_TextColored(ctx, 0xFFFFFFFF, preview_name)
  reaper.ImGui_PopFont(ctx)
  reaper.ImGui_PopTextWrapPos(ctx)
  if wgt.data and wgt.data.maxchars then
    reaper.ImGui_SameLine(ctx)
    reaper.ImGui_TextDisabled(ctx, "(" .. #preview_name .. "/" .. wgt.data.maxchars .. ")")
  end

  reaper.ImGui_SetCursorPos(ctx, row_x + avail_w - copy_w, row_y)
  if theme.IconButton(ctx, theme.Icons.COPY .. "##copy_preview", nil, nil, copy_icon_size) then
    if wgt.name and wgt.name ~= "" then
      reaper.CF_SetClipboard(SanitizeName(wgt.name, nil, {}, true))
    end
  end
  acendan.ImGui_Tooltip("Copies the generated name to your clipboard.\n\nUnfortunately, this can not resolve wildcards or enumeration.")
end

function ClearFields(title, fields)
  for i, field in ipairs(fields) do
    DeleteCurrentValue(title .. " - " .. field.field)
    if field.fields then ClearFields(title, field.fields) end
  end
end

function TabMetadata()
  if not ValidateMeta() then return end

  reaper.ImGui_Text(ctx, "Metadata")
  acendan.ImGui_HelpMarker(
    "Metadata fields are optional, and will be placed as a META marker after your target.\n\n'Add new metadata' setting must be enabled in the Render window!")
  LoadFields(wgt.meta.fields)

  reaper.ImGui_Spacing(ctx)
  reaper.ImGui_SeparatorText(ctx, "Targets")
  LoadTargets()

  local unsupported = wgt.target == "Tracks" or wgt.target == "Files"
  local disabled = not wgt.target or unsupported or not wgt.mode
  if disabled then reaper.ImGui_BeginDisabled(ctx) end

  Button("Apply Metadata", ApplyMetadata,
    "Applies your metadata to the given target!\n\nPro Tip: You can press the 'Enter' key to trigger metadata application from any of the fields above.",
    0.42)

  if disabled then
    reaper.ImGui_SameLine(ctx)
    local warning = wgt.target and
        ((unsupported or wgt.mode) and "Unsupported metadata target: " .. wgt.target or
          "Please select a mode for: " .. wgt.target) or "Please select a target."
    reaper.ImGui_TextColored(ctx, 0xFFFF00BB, warning)
    reaper.ImGui_EndDisabled(ctx)
  elseif wgt.meta.error then
    reaper.ImGui_SameLine(ctx)
    reaper.ImGui_TextColored(ctx, 0xFF0000FF, wgt.meta.error)
  elseif reaper.ImGui_IsWindowFocused(ctx) and reaper.ImGui_IsKeyReleased(ctx, reaper.ImGui_Key_Enter()) then
    -- Scoped to this window's own focus - see the matching comment in
    -- TabNaming() for why this can't be a bare IsKeyReleased check anymore.
    ApplyMetadata()
  end

  reaper.ImGui_Spacing(ctx)
  reaper.ImGui_Separator(ctx)
  Button("Clear All Fields", function()
    ClearFields("Metadata", wgt.meta.fields)
    wgt.meta = nil
  end, "Clears out all fields, restoring them to their default state.")
end

function TabSettings()
  reaper.ImGui_SeparatorText(ctx, "Scheme")

  if reaper.ImGui_BeginCombo(ctx, "Scheme", wgt.scheme) then
    for i, scheme in ipairs(wgt.schemes) do
      if reaper.ImGui_Selectable(ctx, scheme, wgt.scheme == scheme) then
        SetScheme(scheme)
      end
    end
    reaper.ImGui_EndCombo(ctx)
  end

  Button("Validate Scheme", function()
    if wgt.scheme and ValidateScheme(wgt.scheme) then
      acendan.msg("Scheme is valid!", "The Last Renamer")
    end
  end, "Check the selected scheme for YAML formatting errors.")

  reaper.ImGui_SameLine(ctx)
  Button("Visual Editor", function()
    wgt.show_visual_editor = true
  end, "Opens a node-graph view of the current scheme's field structure.")

  Button("Add Shared Scheme", function()
    local shared_scheme = acendan.promptForFile("Select a shared scheme to import", "", "",
      "YAML Files (*.yaml)\0*.yaml\0\0")
    if shared_scheme then
      local shared_scheme_name = shared_scheme:match("[^/\\]+$")
      if shared_scheme:find(SCHEMES_DIR) then
        acendan.msg("Shared scheme must be outside of the schemes directory!", "The Last Renamer")
        return
      end
      local shared_schemes_table = GetSharedSchemes()
      for _, scheme in ipairs(shared_schemes_table) do
        if scheme == shared_scheme then
          acendan.msg("Shared scheme already exists!", "The Last Renamer")
          return
        end
      end
      shared_schemes_table[#shared_schemes_table + 1] = shared_scheme
      SetCurrentValue("shared_schemes", table.concat(shared_schemes_table, ";"))
      wgt.schemes = FetchSchemes()
      SetScheme("Shared: " .. shared_scheme_name)
    else
      acendan.msg("No shared scheme selected!", "The Last Renamer")
    end
  end,
    "Import a shared scheme from a YAML file outside of the schemes directory (for example, a file used by multiple team members via Perforce).\n\nNote: Shared Schemes can not have hyphens in their filename.")

  reaper.ImGui_SameLine(ctx)
  Button("Remove Shared Scheme", function()
    if not wgt.scheme:find("Shared: ") then
      acendan.msg("Selected scheme is not a shared scheme!", "The Last Renamer")
      return
    end
    local shared_scheme_name = wgt.scheme:match("Shared: ([^/\\]+)")
    local shared_schemes_table = GetSharedSchemes()
    for i, scheme in ipairs(shared_schemes_table) do
      if scheme:find(shared_scheme_name) then
        table.remove(shared_schemes_table, i)
        break
      end
    end
    SetCurrentValue("shared_schemes", table.concat(shared_schemes_table, ";"))
    wgt.schemes = FetchSchemes()
    SetScheme(wgt.schemes[1])
  end, "Removes the selected shared scheme from the schemes list.", 0)

  reaper.ImGui_Spacing(ctx)
  reaper.ImGui_Text(ctx, "File System")
  Button("Open Schemes Folder", function()
    reaper.CF_ShellExecute(SCHEMES_DIR)
  end, "Open the folder containing your schemes in a file browser.")

  reaper.ImGui_SameLine(ctx)
  Button("Rescan Folder", function()
    wgt.schemes = FetchSchemes()
  end, "Rescan the schemes directory for new scheme files.")

  reaper.ImGui_Spacing(ctx)
  reaper.ImGui_SeparatorText(ctx, "Perforce")

  local enable_p4 = GetPreviousValue("opt_enable_p4", false)
  local rv, enable_p4 = reaper.ImGui_Checkbox(ctx, "Enable Perforce Integration", enable_p4 == "true" and true or false)
  if rv then SetCurrentValue("opt_enable_p4", enable_p4) end
  acendan.ImGui_Tooltip(
    "When enabled, before writing to a scheme file tracked in Perforce, prompts to automatically check it out (p4 edit) first.\n\nRequires the Perforce command-line client (p4) to be installed and configured. Has no effect if Perforce isn't detected for a given file.")

  reaper.ImGui_Spacing(ctx)
  reaper.ImGui_SeparatorText(ctx, "Options")

  local auto_clear = GetPreviousValue("opt_auto_clear", false)
  local rv, auto_clear = reaper.ImGui_Checkbox(ctx, "Auto Clear Fields", auto_clear == "true" and true or false)
  if rv then SetCurrentValue("opt_auto_clear", auto_clear) end
  acendan.ImGui_Tooltip("Automatically clear all fields when loading scheme (opening tool or switching scheme).")

  local auto_close = GetPreviousValue("opt_auto_close_on_rename", false)
  local rv, auto_close = reaper.ImGui_Checkbox(ctx, "Auto Close on Rename", auto_close == "true" and true or false)
  if rv then SetCurrentValue("opt_auto_close_on_rename", auto_close) end
  acendan.ImGui_Tooltip(
    "Automatically close the window after a successful rename, from either Scheme Naming or Predictive Naming.")

  local enable_meta = GetPreviousValue("opt_enable_meta", false)
  local rv, enable_meta = reaper.ImGui_Checkbox(ctx, "Enable Metadata Tab", enable_meta == "true" and true or false)
  if rv then SetCurrentValue("opt_enable_meta", enable_meta) end
  acendan.ImGui_Tooltip(
    "Enable the metadata tab for adding metadata to your renaming targets.\n\nRequires 'Add new metadata' setting in the Render window!")

  local autofill = GetPreviousValue("opt_autofill", false)
  local rv, autofill = reaper.ImGui_Checkbox(ctx, "Enable Autofill Dropdowns", autofill == "true" and true or false)
  if rv then SetCurrentValue("opt_autofill", autofill) end
  acendan.ImGui_Tooltip(
    "Experimental - Overrides standard dropdowns with custom dropdowns that auto-fill with tab while typing.\n\nMay be buggy!")

  local nvk_only = GetPreviousValue("opt_nvk_only", false)
  local rv, nvk_only = reaper.ImGui_Checkbox(ctx, "NVK Folder Items", nvk_only == "true" and true or false)
  if rv then SetCurrentValue("opt_nvk_only", nvk_only) end
  acendan.ImGui_Tooltip("Only target NVK Folder Items when set to 'Items - Selected'. If unsure, leave unchecked.")

  local auto_populate = GetPreviousValue("opt_auto_populate", false)
  local rv, auto_populate = reaper.ImGui_Checkbox(ctx, "Auto Populate from Selected Item", auto_populate == "true" and true or false)
  if rv then
    SetCurrentValue("opt_auto_populate", auto_populate)
    wgt.last_selected_item = nil -- reset so it re-evaluates on next frame
  end
  acendan.ImGui_Tooltip("When enabled, selecting an item in Reaper will automatically parse its name and populate the naming fields based on the current scheme.")

  local ext_app_options = { "None", "Open Minori", "Open Minoru" }
  local ext_app_btn = GetPreviousValue("opt_ext_app_btn", "None")
  if reaper.ImGui_BeginCombo(ctx, "External App Button", ext_app_btn) then
    for _, option in ipairs(ext_app_options) do
      if reaper.ImGui_Selectable(ctx, option, ext_app_btn == option) then
        SetCurrentValue("opt_ext_app_btn", option)
      end
    end
    reaper.ImGui_EndCombo(ctx)
  end
  acendan.ImGui_Tooltip("Show a button in the main panel to open an external app.")

  acendan.ImGui_ScaleSlider()

  local num_hist = tonumber(GetPreviousValue("opt_num_hist", 10))
  local rv, num_hist = reaper.ImGui_SliderInt(ctx, "History Count", num_hist, 1, 50)
  if rv then SetCurrentValue("opt_num_hist", num_hist) end
  acendan.ImGui_Tooltip("Number of history entries to store for each scheme.")

  reaper.ImGui_Spacing(ctx)
  reaper.ImGui_SeparatorText(ctx, "Export Script")

  local export_path = GetPreviousValue("opt_export_script", nil)
  if not export_path or export_path == "false" then export_path = "" end
  reaper.ImGui_SetNextItemWidth(ctx, -1)
  local rv_path, typed = reaper.ImGui_InputTextWithHint(ctx, "##export_script", "None configured", export_path)
  if rv_path then SetCurrentValue("opt_export_script", typed) end
  acendan.ImGui_Tooltip("Path to the Lua script the Export button runs.\n\n" ..
    "Relative paths (e.g. .\\Scripts\\My Script.lua) are resolved from the REAPER resource folder:\n" ..
    reaper.GetResourcePath())
  if export_path ~= "" and not reaper.file_exists(ResolveExportScriptPath(export_path)) then
    reaper.ImGui_TextColored(ctx, 0xFF6060FF, "Script not found: " .. ResolveExportScriptPath(export_path))
  end

  if reaper.ImGui_Button(ctx, "Browse...") then
    local path = acendan.promptForFile("Select export script", "", "", "Lua Scripts (*.lua)\0*.lua\0\0")
    if path then SetCurrentValue("opt_export_script", MakeExportScriptPathRelative(path)) end
  end
  acendan.ImGui_Tooltip("Select the Reaper Lua script to run when the Export button is clicked.\n" ..
    "Scripts inside the REAPER resource folder are stored as relative paths.")

  if export_path and export_path ~= "" and export_path ~= "false" then
    reaper.ImGui_SameLine(ctx)
    if reaper.ImGui_Button(ctx, "Clear") then
      SetCurrentValue("opt_export_script", "")
    end
    acendan.ImGui_Tooltip("Remove the configured export script.")
  end

  reaper.ImGui_Spacing(ctx)
  reaper.ImGui_SeparatorText(ctx, "Backup")

  Button("Export Presets", function()
    local presets = {}
    while true do
      local preset = GetPresetSlot("Preset", #presets + 1)
      if not preset then break end
      presets[#presets + 1] = { title = wgt.data.title .. " - Preset" .. tostring(#presets + 1), preset = preset }
    end
    if #presets == 0 then
      acendan.msg("No presets found for scheme: " .. wgt.data.title, "The Last Renamer")
      return
    end

    local start_ini_path = acendan.encapsulate(BACKUPS_DIR .. "TheLastRenamer_" .. wgt.scheme:gsub("yaml", "ini"))
    local ini_path = start_ini_path
    if not acendan.directoryExists(BACKUPS_DIR) then
      reaper.RecursiveCreateDirectory(BACKUPS_DIR, 0)
      if not acendan.directoryExists(BACKUPS_DIR) then
        acendan.msg("Error creating backups directory:\n\n" .. BACKUPS_DIR, "The Last Renamer")
        return
      end
    end
    local i = 1
    while acendan.fileExists(ini_path) do
      ini_path = start_ini_path:gsub(".ini", "_" .. tostring(i) .. ".ini")
      i = i + 1
    end

    local file, err = io.open(ini_path, "w")
    if not file or err then
      acendan.msg("Error creating ini file:\n\n" .. tostring(err), "The Last Renamer")
      return
    end
    file:write("[The Last Renamer]\n")
    for _, preset in ipairs(presets) do
      file:write(preset.title .. "=" .. preset.preset .. "\n")
    end
    file:close()

    reaper.CF_SetClipboard(ini_path)
    acendan.msg(tostring(#presets) .. " preset(s) exported to:\n\n" .. ini_path .. "\n\nPath copied to clipboard.",
      "The Last Renamer")
  end, "Exports all presets for the selected scheme to an ini file.")

  reaper.ImGui_SameLine(ctx)
  Button("Import Presets", function()
    if #wgt.dragdrop == 0 then
      acendan.msg("No preset files found to import! Please drag-drop preset .ini files below.", "The Last Renamer")
      return
    end

    local presets = {}
    for _, file in ipairs(wgt.dragdrop) do
      for _, preset in ipairs(ReadPresetFile(file, wgt.data.title) or {}) do
        presets[#presets + 1] = { title = wgt.data.title .. " - Preset" .. tostring(#presets + 1), preset = preset }
      end
    end

    if GetPreviousValue("opt_overwrite", false) == "true" then
      if GetPresetSlot("Preset", 1) then
        preset_store.list = {}
        SavePresetStore()
      end
      wgt.preset.presets = {}
    end

    for _, preset in ipairs(presets) do
      StorePreset(preset.title, nil, nil, preset.preset)
    end
    acendan.msg(tostring(#presets) .. " preset(s) imported from " .. tostring(#wgt.dragdrop) .. " files!",
      "The Last Renamer")
  end, "Imports presets from ini file(s) drag-dropped below. Only imports presets for the active scheme.")

  reaper.ImGui_SameLine(ctx)
  local overwrite = GetPreviousValue("opt_overwrite", false)
  local rv, overwrite = reaper.ImGui_Checkbox(ctx, "Overwrite?", overwrite == "true" and true or false)
  if rv then SetCurrentValue("opt_overwrite", overwrite) end
  acendan.ImGui_Tooltip(
    "If unchecked, imported presets will be added to existing ones. If checked, will erase pre-existing presets on import.\n\nIf you enable this, back up existing ones with the Export button first!")

  if reaper.ImGui_BeginChild(ctx, '##drop_files', 300, 50, reaper.ImGui_ChildFlags_FrameStyle()) then
    if #wgt.dragdrop == 0 then
      reaper.ImGui_Text(ctx, 'Drag-drop preset file(s) to import...')
    else
      reaper.ImGui_Text(ctx, ('Ready to import %d file(s):'):format(#wgt.dragdrop))
      reaper.ImGui_SameLine(ctx)
      if reaper.ImGui_SmallButton(ctx, 'Clear') then wgt.dragdrop = {} end
    end
    for _, file in ipairs(wgt.dragdrop) do
      reaper.ImGui_Bullet(ctx)
      reaper.ImGui_TextWrapped(ctx, file:match('[^/\\]+$'))
    end
    reaper.ImGui_EndChild(ctx)
  end

  if reaper.ImGui_BeginDragDropTarget(ctx) then
    local rv, count = reaper.ImGui_AcceptDragDropPayloadFiles(ctx)
    if rv then
      wgt.dragdrop = {}
      for i = 0, count - 1 do
        local filename
        rv, filename = reaper.ImGui_GetDragDropPayloadFile(ctx, i)
        if rv and filename:match("%.ini$") then
          table.insert(wgt.dragdrop, filename)
        end
      end
    end
    reaper.ImGui_EndDragDropTarget(ctx)
  end
end

-- Windows drawn alongside (not inside) the main window each frame.
function DrawSecondaryWindows()
  if wgt.show_visual_editor then
    local editor_open, editor_reload = SchemeVisualizer.DrawWindow(ctx, wgt.data)
    if not editor_open then wgt.show_visual_editor = false end
    if editor_reload then wgt.__pending_reload = editor_reload end
  end
end

function Main()
  -- Apply a pending add/move write-back: reload the scheme/meta fresh from
  -- disk (so the edited option list and its source-location scan take
  -- effect) and re-select whichever field(s) need it. Done here, at the
  -- start of the frame, rather than inside the menu/popup's own handler,
  -- since that handler runs mid-way through this frame's LoadFields
  -- recursion - reassigning wgt.data/wgt.meta there wouldn't affect the
  -- fields/field locals already bound for the remainder of this frame's render.
  if wgt.__pending_reload then
    local p = wgt.__pending_reload
    wgt.__pending_reload = nil
    if p.is_meta then
      StoreSettings("Metadata", wgt.meta.serialize)
      wgt.meta = nil
      ValidateMeta()
    else
      StoreSettings()
      wgt.data = nil
      LoadScheme(wgt.scheme)
    end
    local root = p.is_meta and (wgt.meta and wgt.meta.fields) or (wgt.data and wgt.data.fields)
    if root then
      -- Usually one request; a shared $wildcard list can produce several,
      -- one per field whose selection needs re-resolving after the edit.
      for _, req in ipairs(p.requests) do
        local field = SchemeEditor.LookupFieldByPath(root, req.path)
        if field and req.clear then
          -- Its selected item was removed from a shared list.
          field.selected = nil
          DeleteCurrentValue((p.is_meta and "Metadata" or wgt.data.title) .. " - " .. field.field)
        elseif field and req.new_value then
          local idx = acendan.tableContainsVal(field.value, req.new_value)
          if idx then
            field.selected = idx
            local title = p.is_meta and "Metadata" or wgt.data.title
            SetCurrentValue(title .. " - " .. field.field, idx)
          end
        end
      end
    end
  end

  -- Auto-fill fields from the selected item's take name (or, with the
  -- Files target, the first selected file's name) when the selection changes
  if wgt.data and GetPreviousValue("opt_auto_populate", false) == "true" then
    if wgt.target == "Files" then
      local file = FilesPane.FirstSelected()
      local path = file and file.path
      if path ~= wgt.last_selected_file then
        wgt.last_selected_file = path
        if file then AutoFillFromName(file.base) end
      end
    else
      local sel_item = reaper.GetSelectedMediaItem(0, 0)
      if sel_item ~= wgt.last_selected_item then
        wgt.last_selected_item = sel_item
        if sel_item then AutoFillFromItem(sel_item) end
      end
    end
  end

  if wgt.__pending_resize then
    local scale = acendan.ImGui_GetScale()
    reaper.ImGui_SetNextWindowSize(ctx, wgt.__pending_resize[1] * scale, wgt.__pending_resize[2] * scale)
    wgt.__pending_resize = nil
  end

  acendan.ImGui_PushStyles()

  -- acendan.ImGui_Styles.vars now pushes FramePadding{10,6} (matching
  -- the shared theme) and no longer sets WindowTitleAlign at all, which
  -- leaves ImGui's own default ({0.0, 0.5} = left-aligned) in effect --
  -- both are what give the native title bar the right height/alignment,
  -- matching every other Schapps ReaImGui script's title bar.
  local rv, open = reaper.ImGui_Begin(ctx, "THE LAST RENAMER - SCHAPPS EDITION", true, WINDOW_FLAGS)
  -- rv is false whenever ImGui decides the main window isn't visible this
  -- frame (e.g. its OS viewport is minimized/hidden, or it's docked in an
  -- inactive docker tab) - which can happen transiently on alt-tab. That
  -- must NOT end the defer loop, or the whole script (Visual Editor
  -- included) silently quits. Skip drawing the main window's contents but
  -- keep the secondary window and the defer loop running.
  if not rv then
    acendan.ImGui_PopStyles()
    DrawSecondaryWindows()
    if open then reaper.defer(Main) end
    return
  end

  -- Tracks whatever size the user has manually resized the window to (no
  -- per-mode auto-sizing - the window is plainly resizable, same size
  -- regardless of which naming-mode tab is active) and persists it on
  -- change, so the next launch reopens at that same size. The >1 threshold
  -- avoids spurious extstate writes from float rounding jitter when the
  -- size hasn't actually changed.
  local win_w, win_h = reaper.ImGui_GetWindowSize(ctx)
  local scale = acendan.ImGui_GetScale()
  local unscaled_w, unscaled_h = win_w / scale, win_h / scale
  if math.abs(unscaled_w - wgt.window_w) > 1 or math.abs(unscaled_h - wgt.window_h) > 1 then
    wgt.window_w, wgt.window_h = unscaled_w, unscaled_h
    SetCurrentValue("opt_window_w", unscaled_w)
    SetCurrentValue("opt_window_h", unscaled_h)
  end

  -- Settings and "?" used to be trailing tab items; they're now icon
  -- buttons weighted to the right of this row instead (Settings toggles
  -- wgt.show_settings, replacing the tab bar with TabSettings() below,
  -- the same way selecting the Settings tab used to).
  local top_row_x, top_row_y = reaper.ImGui_GetCursorPosX(ctx), reaper.ImGui_GetCursorPosY(ctx)
  local avail_w = select(1, reaper.ImGui_GetContentRegionAvail(ctx))

  if not wgt.show_settings then
    reaper.ImGui_PushStyleVar(ctx, reaper.ImGui_StyleVar_FramePadding(), TabFramePadding())
    if reaper.ImGui_BeginTabBar(ctx, "TabBar") then
      local do_restore_naming_mode = not wgt.naming_mode_restored

      NamingModeTabItem("scheme", "Scheme Naming", TabNaming, do_restore_naming_mode, theme.GetAccentColor())
      NamingModeTabItem("quick", "Predictive Naming",
          function() QuickNamingGui.DrawTabContent(ctx, wgt) end, do_restore_naming_mode, 0xF789D4FF)

      TabItem("Metadata", TabMetadata, "opt_enable_meta", 0xE8C24DFF)

      reaper.ImGui_EndTabBar(ctx)
      wgt.naming_mode_restored = true
    end
    reaper.ImGui_PopStyleVar(ctx, 1)
  end

  do
    -- Auto-sized via theme.IconButtonSize -- see LoadPresets above for
    -- why this (not a hardcoded pixel size) is what actually guarantees
    -- matching Smart Export Selected Items' icon buttons.
    local icon_size = reaper.ImGui_GetFontSize(ctx)
    local editor_w = theme.IconButtonSize(ctx, icon_size)
    local settings_w = theme.IconButtonSize(ctx, icon_size)
    local info_w = theme.IconButtonSize(ctx, icon_size)
    local ICON_GAP = 6
    -- fa-diagram-project; defined here rather than in theme.Icons so this
    -- doesn't need a newer Schapps ReaImGUI Theme.
    local ICON_DIAGRAM = "\u{f542}"
    reaper.ImGui_SetCursorPos(ctx,
      top_row_x + avail_w - editor_w - ICON_GAP - settings_w - ICON_GAP - info_w, top_row_y)
    if theme.IconButton(ctx, ICON_DIAGRAM .. "##visual_editor_icon", nil, nil, icon_size) then
      wgt.show_visual_editor = not wgt.show_visual_editor
    end
    if reaper.ImGui_IsItemHovered(ctx) then
      reaper.ImGui_SetTooltip(ctx, "Visual Editor" .. (wgt.scheme and (" - " .. tostring(wgt.scheme)) or ""))
    end
    reaper.ImGui_SameLine(ctx, 0, ICON_GAP)
    if theme.IconButton(ctx, theme.Icons.SETTINGS .. "##settings_icon", nil, nil, icon_size) then
      wgt.show_settings = not wgt.show_settings
    end
    if reaper.ImGui_IsItemHovered(ctx) then reaper.ImGui_SetTooltip(ctx, "Settings") end
    reaper.ImGui_SameLine(ctx, 0, ICON_GAP)
    if theme.IconButton(ctx, theme.Icons.INFO .. "##info_icon", nil, nil, icon_size) then
      reaper.CF_ShellExecute("https://github.com/acendan/reascripts/wiki/The-Last-Renamer")
    end
    if reaper.ImGui_IsItemHovered(ctx) then reaper.ImGui_SetTooltip(ctx, "Documentation") end
  end

  if wgt.show_settings then
    TabSettings()
  end

  if reaper.ImGui_IsKeyDown(ctx, reaper.ImGui_Key_Escape()) and
      not reaper.ImGui_IsPopupOpen(ctx, "", reaper.ImGui_PopupFlags_AnyPopupId()) then
    open = false
  end

  -- Set by ApplyName() above (via TabNaming's Rename button, mid-frame,
  -- inside the TabBar block) when "Auto Close on Rename" is enabled and the
  -- rename succeeded - consumed here, right before End(), same as the
  -- Escape-key check just above.
  if wgt.__pending_close then
    wgt.__pending_close = false
    open = false
  end

  reaper.ImGui_End(ctx)
  acendan.ImGui_PopStyles()

  DrawSecondaryWindows()

  if open then reaper.defer(Main) else return end
end

-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- ~~~~~~~~~~~~ UTILITIES ~~~~~~~~~~~
-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

function FetchSchemes()
  local schemes = {}
  if SCHEMES_DIR ~= nil then
    local file_idx = 0
    repeat
      schemes[#schemes + 1] = reaper.EnumerateFiles(SCHEMES_DIR, file_idx)
      file_idx = file_idx + 1
    until not reaper.EnumerateFiles(SCHEMES_DIR, file_idx)
  else
    acendan.msg("Schemes directory not found: " .. SCHEMES_DIR)
    return schemes
  end
  local shared_schemes_table = GetSharedSchemes()
  for _, shared_scheme in ipairs(shared_schemes_table) do
    local shared_scheme_name = shared_scheme:match("[^/\\]+$")
    schemes[#schemes + 1] = "Shared: " .. shared_scheme_name
  end
  if #schemes == 0 then
    acendan.msg("No schemes found in: " .. SCHEMES_DIR)
  end
  return schemes
end

function SetScheme(scheme)
  wgt.scheme = scheme
  wgt.data   = nil
  SetCurrentValue("scheme", scheme)
end

function LoadScheme(scheme)
  if wgt.data then return true end
  wgt.data = ValidateScheme(scheme)
  if not wgt.data then return false end
  -- Auto clear wipes the saved values before they're recalled, so the fields
  -- keep their scheme defaults (same as the Clear All Fields button).
  if GetPreviousValue("opt_auto_clear", false) == "true" then
    ClearFields(wgt.data.title, wgt.data.fields)
  end
  RecallSettings(wgt.data.title, wgt.data.fields)

  wgt.preset.presets = nil
  RecallPresets()

  wgt.history.presets = nil
  RecallHistories()

  return true
end

function ValidateScheme(scheme)
  if not scheme then return nil end
  local scheme_path = ""
  if scheme:find("Shared: ") then
    local shared_schemes_table = GetSharedSchemes()
    for _, shared_scheme in ipairs(shared_schemes_table) do
      local shared_scheme_name = shared_scheme:match("[^/\\]+$")
      if scheme:find(shared_scheme_name) then
        scheme_path = shared_scheme
        break
      end
    end
  else
    scheme_path = SCHEMES_DIR .. scheme
  end
  local status, result = pcall(acendan.loadYaml, scheme_path)
  if not status then
    acendan.msg("Error loading scheme: " .. scheme .. "\n\n" .. tostring(result), "The Last Renamer")
    return nil
  end
  if result then
    result.__scheme_path = scheme_path
    pcall(SchemeEditor.AttachSourceLocations, result.fields, scheme_path)
  end
  return result
end

function ValidateMeta()
  if wgt.meta then return true end
  local meta_path = META_DIR .. "meta.yaml"
  local status, result = pcall(acendan.loadYaml, meta_path)
  if not status then
    reaper.ImGui_TextColored(ctx, 0xFF0000FF, "Error loading metadata!\n\n" .. tostring(result))
    return false
  end
  wgt.meta = result
  wgt.meta.__scheme_path = meta_path
  pcall(SchemeEditor.AttachSourceLocations, wgt.meta.fields, meta_path)
  wgt.meta.serialize = {}
  RecallSettings("Metadata", wgt.meta.fields, wgt.meta.serialize)
  return true
end

function GetPreviousValue(key, default)
  return HasValue(key) and reaper.GetExtState(SCRIPT_NAME, key) or default
end

function SetCurrentValue(key, value)
  reaper.SetExtState(SCRIPT_NAME, key, tostring(value), true)
end

function DeleteCurrentValue(key)
  reaper.DeleteExtState(SCRIPT_NAME, key, true)
end

function HasValue(key)
  return reaper.HasExtState(SCRIPT_NAME, key)
end

-- ~~~~~~~~~~~~ PRESET FILES ~~~~~~~~~~~~
-- Presets live in Presets/<scheme title>.ini next to the script, one file per
-- scheme, in the same format as Settings > Export Presets (so a preset file
-- is also a valid import/backup file):
--   [The Last Renamer]
--   <title> - Preset1=preset=Name||Field=Value||...
-- History stays in ExtState. Older versions kept presets in ExtState too;
-- those are moved into the file the first time the scheme loads.
local preset_store = { title = nil, list = {} }

function PresetFilePath(title)
  local safe = tostring(title):gsub('[<>:"/\\|%?%*%c]', "_")
  return PRESETS_DIR .. safe .. ".ini"
end

-- Reads every "<title> - PresetN=..." entry from an ini file, in N order.
-- Returns nil if the file can't be opened.
function ReadPresetFile(path, title)
  local file = io.open(path, "r")
  if not file then return nil end
  local prefix = title .. " - Preset"
  local found = {}
  for line in file:lines() do
    line = line:gsub("\r$", "")
    if line:sub(1, #prefix) == prefix then
      local n, value = line:sub(#prefix + 1):match("^(%d+)=(.*)$")
      if n and value ~= "" then
        found[#found + 1] = { n = tonumber(n), value = value }
      end
    end
  end
  file:close()
  table.sort(found, function(a, b) return a.n < b.n end)
  local list = {}
  for _, entry in ipairs(found) do list[#list + 1] = entry.value end
  return list
end

function WritePresetFile(path, title, list)
  if not acendan.directoryExists(PRESETS_DIR) then
    reaper.RecursiveCreateDirectory(PRESETS_DIR, 0)
  end
  local file, err = io.open(path, "w")
  if not file then return false, err end
  file:write("[The Last Renamer]\n")
  for i, value in ipairs(list) do
    file:write(title .. " - Preset" .. i .. "=" .. value .. "\n")
  end
  file:close()
  return true
end

-- Moves presets saved in ExtState by older versions into the preset file.
-- The ExtState copies are only deleted once the file reads back intact.
function MigrateExtStatePresets(title, path, list)
  local legacy = {}
  while true do
    local value = GetPreviousValue(title .. " - Preset" .. (#legacy + 1), nil)
    if not value then break end
    legacy[#legacy + 1] = value
  end
  if #legacy == 0 then return list end
  local merged = { table.unpack(list) }
  for _, value in ipairs(legacy) do merged[#merged + 1] = value end
  if not WritePresetFile(path, title, merged) then return list end
  local check = ReadPresetFile(path, title)
  if not check or #check ~= #merged then return list end
  for i = 1, #legacy do DeleteCurrentValue(title .. " - Preset" .. i) end
  return check
end

-- (Re)reads the current scheme's preset file into preset_store.
function LoadPresetStore()
  local title = wgt.data.title
  local path  = PresetFilePath(title)
  local list  = ReadPresetFile(path, title) or {}
  preset_store.title = title
  preset_store.list  = MigrateExtStatePresets(title, path, list)
end

function SavePresetStore()
  local ok, err = WritePresetFile(PresetFilePath(preset_store.title), preset_store.title, preset_store.list)
  if not ok then
    acendan.msg("Error saving presets to:\n\n" .. PresetFilePath(preset_store.title) .. "\n\n" .. tostring(err),
      "The Last Renamer")
  end
end

-- Serialized preset/history string for slot i ("Preset" reads the preset
-- file, anything else, i.e. "History", reads ExtState).
function GetPresetSlot(prefix, i)
  if prefix == "Preset" then
    if preset_store.title ~= wgt.data.title then LoadPresetStore() end
    return preset_store.list[i]
  end
  return GetPreviousValue(wgt.data.title .. " - " .. prefix .. i, nil)
end

function StoreSettings(title, serialize)
  title     = title     or wgt.data.title
  serialize = serialize or wgt.serialize
  for i = 1, #serialize do
    local field, value = table.unpack(serialize[i])
    SetCurrentValue(title .. " - " .. field, value)
  end
end

function RecallSettings(title, fields, serialize)
  serialize = serialize or wgt.serialize
  for i, field in ipairs(fields) do
    local prev = GetPreviousValue(title .. " - " .. field.field, nil)
    if prev then SetFieldValue(field, prev) end
    if field.fields then RecallSettings(title, field.fields) end
  end
  serialize = {}
end

function GetFieldValue(field, short)
  short = short == nil or short
  if type(field.value) == "table" then
    if field.selected then
      if field.short and short then
        return field.short[field.selected]
      else
        return field.value[field.selected]
      end
    end
  else
    return tostring(field.value)
  end
  return ""
end

function SetFieldValue(field, value)
  if type(field.value) == "table" then
    field.selected = tonumber(value)
    if field.filter then reaper.ImGui_TextFilter_Set(field.filter, field.value[field.selected]) end
  elseif type(field.value) == "number" then
    if type(value) == "number" then
      field.value = tonumber(value)
    elseif value == "$num" then
      field.numwild = true
      field.value   = value
    end
  elseif type(field.value) == "boolean" then
    field.value = value == "true" and true or false
  elseif type(field.value) == "string" then
    field.value = value
  end
end

function StoreHistory()
  local prefix = "History"
  local i      = 1
  local max    = tonumber(GetPreviousValue("opt_num_hist", 10))
  local history = {}
  while true do
    local prev = GetPreviousValue(wgt.data.title .. " - " .. prefix .. i, nil)
    if not prev then break end
    if i >= max then
      DeleteCurrentValue(wgt.data.title .. " - " .. prefix .. i)
    else
      history[#history + 1] = prev
    end
    i = i + 1
  end

  for i, hist in ipairs(history) do
    SetCurrentValue(wgt.data.title .. " - " .. prefix .. tostring(i + 1), hist)
  end
  DeleteCurrentValue(wgt.data.title .. " - " .. prefix .. "1")

  StorePreset(wgt.name, prefix, wgt.history)

  wgt.history.presets = nil
  RecallHistories()
end

-- `slot` (presets only) replaces that preset in place instead of appending.
function StorePreset(preset, prefix, settings, preserialized, slot)
  prefix   = prefix   or "Preset"
  settings = settings or wgt.preset
  local function SerializeFields(fields)
    for _, field in ipairs(fields) do
      local name = tostring(field.field)
      if field.id ~= nil then
        if type(field.id) == "table" then
          for _, id in ipairs(field.id) do
            name = name .. ":" .. acendan.encapsulate(tostring(id))
          end
        else
          name = name .. ":" .. acendan.encapsulate(tostring(field.id))
        end
      end
      if type(field.value) == "table" then
        if field.selected then
          settings.buf = settings.buf .. name .. "=" .. acendan.encapsulate(tostring(field.selected)) .. "||"
        end
      else
        local valstr = tostring(field.value)
        if valstr ~= "" then
          settings.buf = settings.buf .. name .. "=" .. acendan.encapsulate(tostring(field.value)) .. "||"
        end
      end
      if field.fields then SerializeFields(field.fields) end
    end
  end

  if preserialized then
    settings.buf = preserialized
  else
    settings.buf = prefix:lower() .. "=" .. preset .. "||"
    SerializeFields(wgt.data.fields)
  end
  if slot and prefix == "Preset" and GetPresetSlot(prefix, slot) then
    preset_store.list[slot] = settings.buf
    SavePresetStore()
    settings.presets[slot] = RecallPreset(slot, prefix)
    return
  end
  local i = 1
  while GetPresetSlot(prefix, i) do i = i + 1 end
  if prefix == "Preset" then
    preset_store.list[i] = settings.buf
    SavePresetStore()
  else
    SetCurrentValue(wgt.data.title .. " - " .. prefix .. i, settings.buf)
  end

  settings.presets[#settings.presets + 1] = RecallPreset(#settings.presets + 1, prefix)
end

function RecallPresets(prefix, settings)
  prefix   = prefix   or "Preset"
  settings = settings or wgt.preset
  if settings.presets then return end
  settings.presets = {}
  if prefix == "Preset" then LoadPresetStore() end
  local i = 1
  while true do
    local preset = GetPresetSlot(prefix, i)
    if not preset then break end
    settings.presets[#settings.presets + 1] = RecallPreset(i, prefix)
    i = i + 1
  end
end

function RecallHistories()
  if wgt.history.presets then return end
  wgt.history.presets = {}
  local prefix = "History"
  local i      = 1
  while true do
    local history = GetPreviousValue(wgt.data.title .. " - " .. prefix .. i, nil)
    if not history then break end
    wgt.history.presets[#wgt.history.presets + 1] = RecallPreset(i, prefix)
    i = i + 1
  end
end

function RecallPreset(idx, prefix)
  local function DeserializePreset(preset)
    local fields = {}
    for field, value in preset:gmatch('([^=]+)=([^|]+)||') do
      fields[acendan.uncapsulate(field)] = acendan.uncapsulate(value)
    end
    return fields
  end
  local preset = GetPresetSlot(prefix, idx)
  if not preset then return nil end
  return DeserializePreset(preset)
end

function DeletePreset(idx)
  if not GetPresetSlot("Preset", idx) then return end
  table.remove(preset_store.list, idx)
  SavePresetStore()
  if wgt.preset.presets[idx] then table.remove(wgt.preset.presets, idx) end
end

function Capitalize(str, capitalization)
  local lowstr = str:lower()
  if lowstr == "$name" or lowstr == "$enum" then return lowstr end
  if not capitalization or capitalization == "" then return str end
  local caps = capitalization:lower()
  if caps:find("title") then
    return str:gsub("(%a)([%w']*)", function(first, rest) return first:upper() .. rest:lower() end)
  elseif caps:find("pascal") then
    return str:gsub("(%a)([%w']*)", function(first, rest) return first:upper() .. rest end):gsub("[ _]", "")
  elseif caps:find("up") then
    return str:upper()
  elseif caps:find("low") then
    return str:lower()
  else
    return str
  end
end

function GetSharedSchemes()
  local shared_schemes = GetPreviousValue("shared_schemes", "")
  local shared_schemes_table = {}
  for shared_scheme in shared_schemes:gmatch("[^;]+") do
    shared_schemes_table[#shared_schemes_table + 1] = shared_scheme
  end
  return shared_schemes_table
end

function AppendSerializedField(serialize, field, value)
  for i, entry in ipairs(serialize) do
    if entry[1] == field then
      table.remove(serialize, i)
      break
    end
  end
  serialize[#serialize + 1] = { field, value }
end

-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- ~~~~~~~~~~~ AUTOFILL ~~~~~~~~~~~~~
-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

-- Split a string by a literal separator string (not a Lua pattern)
local function SplitBySep(str, sep)
  local escaped = sep:gsub("([^%w])", "%%%1")
  local parts = {}
  for part in (str .. sep):gmatch("(.-)" .. escaped) do
    if part ~= "" then parts[#parts + 1] = part end
  end
  return parts
end

-- Normalize a display value for name-matching: replace spaces with the separator,
-- lowercase. This mirrors how SanitizeName collapses spaces via wgt.data.find/replace.
local function NormalizeValue(val, sep)
  return val:gsub(" ", sep):lower()
end

-- Try to match one or more consecutive name parts starting at idx against a
-- dropdown candidate (val or short). Returns the number of parts consumed, or 0.
-- Uses longest-match so "Battle Rifle" beats "Battle" when both are present.
local function MatchDropdownOptions(options, parts, idx, sep)
  local best_i, best_n = nil, 0
  for i, val in ipairs(options) do
    if val ~= "" then
      local normalized = NormalizeValue(val, sep)
      local n = #SplitBySep(normalized, sep)  -- how many parts this option spans
      if n > best_n and idx + n - 1 <= #parts then
        local candidate = table.concat(parts, sep, idx, idx + n - 1):lower()
        if candidate == normalized then
          best_i, best_n = i, n
        end
      end
    end
  end
  return best_i, best_n
end

-- Try to match parts[idx...] against a field.
-- Returns match_type, match_value, parts_consumed  — or nil if no match.
local function TryMatchField(field, parts, idx)
  local sep = wgt.data.separator

  if type(field.value) == "table" then
    -- Try full dropdown values (longest match wins)
    local best_i, best_n = MatchDropdownOptions(field.value, parts, idx, sep)
    -- Try short/abbreviated values (longest match wins, only beats full if longer)
    if field.short then
      local si, sn = MatchDropdownOptions(field.short, parts, idx, sep)
      if si and sn > best_n then best_i, best_n = si, sn end
    end
    if best_i then return "selected", best_i, best_n end
    return nil

  elseif type(field.value) == "string" then
    -- Don't consume pure-numeric parts (e.g. "01", "003") — leave them for enumeration fields,
    -- unless this is a zero-padded text field (an ID number typed by hand)
    if parts[idx]:match("^%d+$") and not field.zeroes then return nil end
    return "string", parts[idx], 1

  elseif type(field.value) == "number" or field.numwild then
    local num = tonumber(parts[idx])   -- tonumber handles "01" -> 1, "010" -> 10
    if num then return "number", num, 1 end
    return nil

  elseif type(field.value) == "boolean" then
    local p = parts[idx]:lower()
    if field.btrue  and field.btrue:lower()  == p then return "boolean", true,  1 end
    if field.bfalse and field.bfalse:lower() == p then return "boolean", false, 1 end
    return "boolean", false, 0  -- keyword absent: default to false, consume no parts
  end
end

-- Apply a matched value to a field
local function ApplyFieldMatch(field, match_type, match_val)
  if match_type == "selected" then
    field.selected = match_val
    if field.filter then
      reaper.ImGui_TextFilter_Set(field.filter, field.value[match_val])
    end
  elseif match_type == "string" then
    field.value = match_val
  elseif match_type == "number" then
    field.value   = match_val
    field.numwild = false
  elseif match_type == "boolean" then
    field.value = match_val
  end
end

-- Every visible field under `fields`, in the same depth-first order
-- FillFields itself walks them. Shared by CollectFollowingFields below.
local function CollectVisibleFields(fields, parent, out)
  for _, f in ipairs(fields) do
    if PassesIDCheck(f, parent) then
      out[#out + 1] = f
      if f.fields then CollectVisibleFields(f.fields, f, out) end
    end
  end
end

-- Every visible field FillFields will reach AFTER the one at `index` --
-- crucially including the ones in ENCLOSING levels, not just later
-- siblings. That distinction is the whole point: a scheme's tail fields
-- (User Input / Loop / Enumeration) commonly live at the TOP level while
-- the greedy text field that precedes them is nested inside an id-gated
-- branch (e.g. Badlands' "Material Name", a child of Main Category).
-- Scanning siblings alone, every remaining sibling of such a field is
-- gated to some OTHER branch and so reserves nothing, and the greedy
-- field swallows the entire rest of the name -- enumeration token,
-- boolean keyword and all.
--
-- `ancestors` is the stack of levels FillFields descended through to get
-- here, innermost last; we walk it back outwards so the returned order
-- matches the real traversal order.
local function CollectFollowingFields(fields, index, parent, ancestors)
  local out = {}
  local function rest(list, from, p)
    for j = from, #list do
      local f = list[j]
      if PassesIDCheck(f, p) then
        out[#out + 1] = f
        if f.fields then CollectVisibleFields(f.fields, f, out) end
      end
    end
  end
  rest(fields, index + 1, parent)
  for a = #ancestors, 1, -1 do
    local frame = ancestors[a]
    rest(frame.fields, frame.index + 1, frame.parent)
  end
  return out
end

-- Copy of `ancestors` with one more level pushed on. Copied rather than
-- mutated-and-popped so sibling recursions can't see each other's frames.
local function PushFrame(ancestors, fields, index, parent)
  local out = {}
  for i = 1, #ancestors do out[i] = ancestors[i] end
  out[#out + 1] = { fields = fields, index = index, parent = parent }
  return out
end

-- Count how many parts the fields in `following` will consume, scanning
-- from the END of parts. Used to reserve space for later fields so a
-- greedy text field doesn't swallow them.
local function CountTrailingParts(following, parts, from_idx)
  local count = 0
  for i = #following, 1, -1 do
    local f = following[i]
    local part_idx = #parts - count
    if part_idx < from_idx then break end
    if type(f.value) == "boolean" then
      if f.btrue and f.btrue ~= "" and parts[part_idx]:lower() == f.btrue:lower() then
        count = count + 1
      end
      -- else: boolean absent, takes 0 parts
    else
      count = count + 1
    end
  end
  return count
end

-- Is this name part unmistakably some LATER field's token rather than
-- text the user typed? Two shapes qualify, and only two:
--
--   * a boolean field's keyword ("lp" for Badlands' Loop), which is a
--     fixed literal declared by the scheme -- if it's in the name at all,
--     it's that checkbox, not prose;
--   * a pure-numeric part when a later Enumeration field exists, i.e.
--     the "_01" tail Rename() appends.
--
-- Used to hand parts BACK after the reservation math above, which can
-- still overshoot: reservation works on counts, so it can't tell that the
-- single part it left for a greedy field is itself a later field's token
-- (Badlands' empty "User Input" sitting between Material Name and Loop
-- would otherwise be forced to take "lp", since the greedy branch always
-- claims at least one part). Without this, capturing
-- "IMP_..._Dirt_lp_01" and renaming again yields "..._Dirt_lp_01_lp_01",
-- stacking both tokens on every pass.
--
-- Deliberately NOT extended to dropdown options: those are free-text-ish
-- words ("Metal", "Water") that a Material Name or User Input could
-- legitimately contain, so releasing them would lose real typing.
local function ClaimedByLaterField(following, part)
  local lower   = part:lower()
  local numeric = part:match("^%d+$") ~= nil
  for _, f in ipairs(following) do
    if type(f.value) == "boolean" then
      if f.btrue and f.btrue ~= "" and f.btrue:lower() == lower then return true end
      if f.bfalse and f.bfalse ~= "" and f.bfalse:lower() == lower then return true end
    elseif numeric and (type(f.value) == "number" or f.numwild or (type(f.value) == "string" and f.zeroes)) then
      return true
    end
  end
  return false
end

-- Recursively walk fields in order, consuming name parts as they match.
-- state.idx is shared across all recursive calls via the table reference.
local function FillFields(fields, parent, parts, state, ancestors)
  ancestors = ancestors or {}
  for i, field in ipairs(fields) do
    if state.idx > #parts then return end
    if not PassesIDCheck(field, parent) then
      if field.fields then
        FillFields(field.fields, field, parts, state, PushFrame(ancestors, fields, i, parent))
      end
    else
      local match_type, match_val, n

      if type(field.value) == "string" and not field.zeroes then
        -- Greedy text field: consume all parts not reserved by later fields
        local following = CollectFollowingFields(fields, i, parent, ancestors)
        local trailing = CountTrailingParts(following, parts, state.idx)
        local available = #parts - state.idx + 1
        n = math.max(1, available - trailing)
        -- Then give back any tail part that is plainly a later field's own
        -- token rather than typed text (see ClaimedByLaterField). Allowed
        -- to reach 0: a text field the name has nothing for captures as
        -- empty and consumes nothing, leaving those parts for the fields
        -- they actually belong to.
        while n > 0 and ClaimedByLaterField(following, parts[state.idx + n - 1]) do
          n = n - 1
        end
        local val = n > 0 and table.concat(parts, wgt.data.separator, state.idx, state.idx + n - 1) or ""
        if not val:match("^%d+$") then
          match_type, match_val = "string", val
        end
      else
        match_type, match_val, n = TryMatchField(field, parts, state.idx)
      end

      if match_type then
        ApplyFieldMatch(field, match_type, match_val)
        state.idx = state.idx + (n or 0)
      end
      if field.fields then
        FillFields(field.fields, field, parts, state, PushFrame(ancestors, fields, i, parent))
      end
    end
  end
end

-- Quick Naming's counterpart to AutoFillFromItem below - that one parses a
-- selected item's name into the scheme's own per-field values, which only
-- makes sense for Scheme Naming's structured fields. Quick Naming has just
-- one free-type text box, so its own "Capture Name" button only needs the
-- raw take name itself, unparsed, for the user to drop in and edit further.
function GetSelectedItemName()
  if wgt.target == "Files" then
    local file = FilesPane.FirstSelected()
    return file and file.base or nil
  end
  local item = reaper.GetSelectedMediaItem(0, 0)
  if not item then return nil end
  local take = reaper.GetActiveTake(item)
  if not take then return nil end
  local _, name = reaper.GetSetMediaItemTakeInfo_String(take, "P_NAME", "", false)
  return name ~= "" and name or nil
end

-- Does the active scheme have an Enumeration field of its own? Used by
-- StripEnumerationSuffix below. Mirrors LoadField's own "is this the
-- enumeration field" test (`type(field.value) == "number" or
-- field.numwild`) and LoadFields' PassesIDCheck-gated walk, so it sees
-- exactly the fields the user currently sees -- a numeric field hidden
-- behind an unselected parent id can't lay claim to anything.
local function HasEnumerationField(fields, parent)
  for _, field in ipairs(fields) do
    if PassesIDCheck(field, parent) then
      if type(field.value) == "number" or field.numwild then return true end
      if type(field.value) == "string" and field.zeroes then return true end -- padded number typed by hand
      if field.fields and HasEnumerationField(field.fields, field) then return true end
    end
  end
  return false
end

-- Drops a trailing pure-numeric part ("01", "002", "7") off a captured
-- name's parts. Scheme Naming's counterpart to QuickNamingGui's own
-- StripTrailingEnumeration, and there for the same reason: Rename()
-- appends an enumeration token even when the scheme declares no
-- Enumeration field (see the fallback `enumeration` table it builds in
-- exactly that case), but on the way back in that token has no field of
-- its own to land in -- the greedy text field swallows it instead, so
-- capturing "Foo_Bar_01" and renaming again yields "Foo_Bar_01_01",
-- compounding a token on every pass.
--
-- Only when the scheme has NO Enumeration field of its own, though. When
-- it has one, a trailing number is legitimately THAT field's value:
-- CountTrailingParts already reserves a part for it so the greedy text
-- field can't take it, and re-renaming reuses it as the start value
-- rather than stacking a second token -- nothing to strip there.
--
-- Strips at most one token, same as QuickNamingGui's version, and never
-- the last remaining part, so an item named just "01" still captures.
local function StripEnumerationSuffix(parts)
  if #parts < 2 then return end
  if not parts[#parts]:match("^%d+$") then return end
  if HasEnumerationField(wgt.data.fields, nil) then return end
  table.remove(parts)
end

function AutoFillFromItem(item, force)
  local take = reaper.GetActiveTake(item)
  if not take then return end
  local _, name = reaper.GetSetMediaItemTakeInfo_String(take, "P_NAME", "", false)
  AutoFillFromName(name, force)
end

function AutoFillFromName(name, force)
  if not wgt.data or not wgt.data.fields or not wgt.data.separator then return end
  if not name or name == "" then return end

  local parts = SplitBySep(name, wgt.data.separator)
  if #parts == 0 then return end
  StripEnumerationSuffix(parts)

  -- Guard: skip autofill if the name doesn't match the scheme's first meaningful field.
  -- This prevents overwriting fields when the user selects unprocessed items.
  -- Bypassed when force=true (manual "Capture Name" button).
  if not force then
    local gate_passed = false
    for _, field in ipairs(wgt.data.fields) do
      if PassesIDCheck(field, nil) and type(field.value) ~= "boolean" then
        local match_type = TryMatchField(field, parts, 1)
        gate_passed = (match_type ~= nil)
        break
      end
    end
    if not gate_passed then return end
  end

  local state = { idx = 1 }
  FillFields(wgt.data.fields, nil, parts, state)
  wgt.serialize = {}
end

-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- ~~~~~~~~~~~~~ IMGUI ~~~~~~~~~~~~~~
-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

function Button(name, callback, help, color)
  if color then
    acendan.ImGui_Button(name, callback, color)
  elseif reaper.ImGui_Button(ctx, name, color) then
    callback()
  end
  if help then acendan.ImGui_Tooltip(help) end
end

function TabItem(name, tab, setting, accent_color)
  if setting and GetPreviousValue(setting, false) ~= "true" then return end
  local began = reaper.ImGui_BeginTabItem(ctx, name)
  DrawTabAccent(accent_color)
  if began then
    reaper.ImGui_PushStyleVar(ctx, reaper.ImGui_StyleVar_FramePadding(), COMPACT_FRAME_PADDING[1], COMPACT_FRAME_PADDING[2])
    tab()
    reaper.ImGui_PopStyleVar(ctx, 1)
    reaper.ImGui_EndTabItem(ctx)
  end
end

-- Like TabItem() above, but for one of the two mutually-exclusive naming-
-- mode tabs (Scheme Naming / Quick Naming). `do_restore` is a single
-- snapshot of "has the remembered mode already been restored this launch",
-- taken ONCE per frame by the caller before either naming-mode tab runs -
-- so only the one matching wgt.naming_mode ever forces itself selected via
-- TabItemFlags_SetSelected, and only on that one-shot frame. Every frame
-- after that, do_restore is false, so this never re-fights whatever the
-- user actually clicks - selection is then driven purely by BeginTabItem's
-- own click-driven return value. Persisting to wgt.naming_mode/
-- opt_naming_mode is ALSO gated on `not do_restore` (see below) - never
-- write back on the restore frame itself, only on genuine later clicks.
function NamingModeTabItem(mode_key, name, tab, do_restore, accent_color)
  local flags = (do_restore and wgt.naming_mode == mode_key) and
      reaper.ImGui_TabItemFlags_SetSelected() or reaper.ImGui_TabItemFlags_None()
  -- p_open must be `false` (not nil) to skip the close button while still
  -- reaching the `flags` argument - passing nil for an in/out bool ref
  -- parameter isn't the same as omitting it in this API (confirmed against
  -- other real ReaImGui scripts' BeginTabItem calls with flags).
  local began = reaper.ImGui_BeginTabItem(ctx, name, false, flags)
  DrawTabAccent(accent_color)
  if began then
    -- Gated on `not do_restore`: on the one-shot restore frame, Dear
    -- ImGui's tab bar may report a DIFFERENT tab as active than the one
    -- SetSelected asked for (e.g. its own "first registered tab wins"
    -- default winning a same-frame race before the override fully lands) -
    -- if that happened and this branch weren't gated, it would treat that
    -- mismatch as a genuine user click and immediately overwrite/persist
    -- the just-loaded wgt.naming_mode back to the WRONG value, permanently
    -- erasing the remembered mode on every single launch. Only real,
    -- post-restore clicks (do_restore already false by then) should ever
    -- update or persist the mode.
    if not do_restore and wgt.naming_mode ~= mode_key then
      wgt.naming_mode = mode_key
      SetCurrentValue("opt_naming_mode", mode_key)
    end
    reaper.ImGui_PushStyleVar(ctx, reaper.ImGui_StyleVar_FramePadding(), COMPACT_FRAME_PADDING[1], COMPACT_FRAME_PADDING[2])
    if wgt.target == "Files" then
      WithFilesPane(tab)
    else
      tab()
    end
    reaper.ImGui_PopStyleVar(ctx, 1)
    reaper.ImGui_EndTabItem(ctx)
  end
end

-- Files target: the naming tab on the left, the Files pane on the right,
-- with a draggable divider between them (its width is remembered).
function WithFilesPane(tab)
  local scale = acendan.ImGui_GetScale()
  local avail_w = select(1, reaper.ImGui_GetContentRegionAvail(ctx))
  local split_w = SPLITTER_WIDTH * scale
  local max_w = math.max(FILES_PANE_MIN_WIDTH * scale, avail_w - split_w - NAMING_MIN_WIDTH * scale)
  local pane_w = math.min(math.max(wgt.files_pane_w * scale, FILES_PANE_MIN_WIDTH * scale), max_w)

  if reaper.ImGui_BeginChild(ctx, "##naming_side", avail_w - pane_w - split_w, 0) then
    tab()
  end
  reaper.ImGui_EndChild(ctx)

  reaper.ImGui_SameLine(ctx, 0, 0)
  local x, y = reaper.ImGui_GetCursorScreenPos(ctx)
  local _, h = reaper.ImGui_GetContentRegionAvail(ctx)
  reaper.ImGui_InvisibleButton(ctx, "##files_splitter", split_w, h)
  local active = reaper.ImGui_IsItemActive(ctx)
  local hovered = reaper.ImGui_IsItemHovered(ctx)
  if active or hovered then
    reaper.ImGui_SetMouseCursor(ctx, reaper.ImGui_MouseCursor_ResizeEW())
  end
  if active then
    local dx = reaper.ImGui_GetMouseDelta(ctx)
    wgt.files_pane_w = math.min(math.max(pane_w - dx, FILES_PANE_MIN_WIDTH * scale), max_w) / scale
  elseif reaper.ImGui_IsItemDeactivated(ctx) then
    SetCurrentValue("opt_files_pane_w", math.floor(wgt.files_pane_w))
  end
  local line_col = reaper.ImGui_GetStyleColor(ctx, (active or hovered)
    and reaper.ImGui_Col_SeparatorHovered() or reaper.ImGui_Col_Separator())
  local draw_list = reaper.ImGui_GetWindowDrawList(ctx)
  reaper.ImGui_DrawList_AddLine(draw_list, x + split_w / 2, y, x + split_w / 2, y + h, line_col, 1)

  reaper.ImGui_SameLine(ctx, 0, 0)
  if reaper.ImGui_BeginChild(ctx, "##files_pane", pane_w, 0) then
    FilesPane.Draw(ctx, wgt.mode)
  end
  reaper.ImGui_EndChild(ctx)
end

-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- ~~~~~~~~ RENAMING ~~~~~~~~~
-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~

function ApplyName()
  reaper.Undo_BeginBlock()
  wgt.error = Rename(wgt.target, wgt.mode, wgt.name, wgt.enumeration)
  reaper.Undo_EndBlock("The Last Renamer - " .. wgt.data.title, -1)
  StoreSettings()
  StoreHistory()
  -- Rename() returns nil on success, an error string on failure (see its
  -- own comment below) - only close on an actual successful rename. `open`
  -- is a local inside Main()'s own render frame, not reachable from here
  -- directly, so this just raises a flag Main() checks and clears right
  -- before its own reaper.ImGui_End(ctx), same "flag now, consume at the
  -- top/end of the next check in Main()" convention wgt.__pending_reload
  -- already uses elsewhere in this file.
  if not wgt.error and GetPreviousValue("opt_auto_close_on_rename", false) == "true" then
    wgt.__pending_close = true
  end
end

-- Quick Naming's counterpart to ApplyName(): commits the free-typed name
-- (already carrying its auto-appended enumeration token, see
-- QuickNamingGui.BuildFullName) via the same Rename() path the classic tab
-- uses, so both surfaces share identical rename/undo/numbering behavior.
function ApplyQuickName(target, mode, name, enumeration)
  reaper.Undo_BeginBlock()
  wgt.quick.error = Rename(target, mode, name, enumeration)
  reaper.Undo_EndBlock("The Last Renamer - Predictive Naming", -1)
  -- Rename() returns nil on success. Quick Naming no longer has its own
  -- sub-window to close now that it's a tab in the shared main window, so
  -- this closes the WHOLE window via the same wgt.__pending_close flag
  -- ApplyName() uses (consumed once in Main() right before its End()) -
  -- mirroring the classic tab's behavior exactly.
  if not wgt.quick.error and GetPreviousValue("opt_auto_close_on_rename", false) == "true" then
    wgt.__pending_close = true
  end
end

-- Shared by both tabs' Export buttons (see TabNaming and
-- QuickNamingGui.DrawTabContent) so the button's enabled/disabled state and
-- click behavior can't drift between the two.
function HasExportScript()
  local export_path = GetPreviousValue("opt_export_script", nil)
  return export_path and export_path ~= "" and export_path ~= "false"
end

local function IsAbsolutePath(path)
  return path:match("^[/\\]") or path:match("^%a:[/\\]")
end

local function NormalizeSeparators(path)
  if reaper.GetOS():find("Win") then return (path:gsub("/", "\\")) end
  return (path:gsub("\\", "/"))
end

-- Relative export script paths (".\Scripts\x.lua", "Scripts/x.lua") are
-- resolved from the REAPER resource folder so the setting works across
-- machines and portable installs.
function ResolveExportScriptPath(path)
  if not path or path == "" then return path end
  if IsAbsolutePath(path) then return NormalizeSeparators(path) end
  local rel = path:gsub("^%.[/\\]+", "")
  return NormalizeSeparators(reaper.GetResourcePath() .. "/" .. rel)
end

-- Browse picks an absolute path; store it relative when it lives inside the
-- resource folder.
function MakeExportScriptPathRelative(path)
  local res = NormalizeSeparators(reaper.GetResourcePath()):gsub("[/\\]+$", "")
  local norm = NormalizeSeparators(path)
  local win = reaper.GetOS():find("Win")
  local a, b = norm:sub(1, #res), res
  if win then a, b = a:lower(), b:lower() end
  local sep = norm:sub(#res + 1, #res + 1)
  if a == b and (sep == "/" or sep == "\\") then
    return "." .. norm:sub(#res + 1)
  end
  return path
end

function RunExportScript()
  local export_path = ResolveExportScriptPath(GetPreviousValue("opt_export_script", nil))
  if reaper.file_exists(export_path) then
    local cmd_id = reaper.AddRemoveReaScript(true, 0, export_path, false)
    if cmd_id and cmd_id > 0 then
      reaper.Main_OnCommandEx(cmd_id, 0, 0)
    end
  else
    acendan.msg("Export script not found:\n\n" .. export_path, "Export")
  end
end

-- Numbering used when the scheme has no Enumeration field of its own.
function DefaultEnumeration()
  return {
    start    = 1,
    zeroes   = 1,
    singles  = false,
    wildcard = "$enum",
    sep      = wgt.data.separator
  }
end

function Rename(target, mode, name, enumeration)
  if not target or not mode then
    return "Missing renaming target!"
  elseif not name then
    return "Attempting rename with empty name!"
  elseif not enumeration then
    if FindField(wgt.data.fields, "Enumeration") then
      return "Missing enumeration!"
    else
      enumeration = DefaultEnumeration()
    end
  end

  if target == "Files" then
    return FilesPane.Apply(mode, name, enumeration)
  end

  if target == "Regions" then
    local _, num_markers, num_regions = reaper.CountProjectMarkers(0)
    if num_regions > 0 then
      return ProcessRegions(mode, num_markers + num_regions, name, enumeration)
    end
  elseif target == "Items" then
    local num_items = reaper.CountMediaItems(0)
    if num_items > 0 then
      return ProcessItems(mode, num_items, name, enumeration)
    end
  elseif target == "Tracks" then
    local num_tracks = reaper.CountTracks(0)
    if num_tracks > 0 then
      return ProcessTracks(mode, num_tracks, name, enumeration)
    end
  end

  return "Project has no " .. target .. " to rename!"
end

-- Dry-run counterpart to Rename(): computes what each target's new name
-- would be (via the same Process*/SanitizeName path, with preview=true so
-- nothing is actually mutated) without applying it. Used by Quick Naming's
-- live "Current Name / New Name" table.
--
-- Runs even when `name` is blank (SanitizeName("") just yields "") rather
-- than short-circuiting to an empty result, so the table still lists every
-- matched target's Current Name (New Name blank) the moment a target/mode
-- is chosen - before the user has typed anything - mirroring nvk.tools'
-- "Rename N items" table, which populates from selection alone.
function PreviewRename(target, mode, name, enumeration)
  if not target or not mode then return {}, "Missing renaming target!" end
  name = name or ""

  local result
  if target == "Files" then
    return FilesPane.Plan(mode, name, enumeration, true)
  elseif target == "Regions" then
    local _, num_markers, num_regions = reaper.CountProjectMarkers(0)
    result = num_regions > 0 and ProcessRegions(mode, num_markers + num_regions, name, enumeration, false, true)
        or "Project has no Regions to rename!"
  elseif target == "Items" then
    local num_items = reaper.CountMediaItems(0)
    result = num_items > 0 and ProcessItems(mode, num_items, name, enumeration, false, true)
        or "Project has no Items to rename!"
  elseif target == "Tracks" then
    local num_tracks = reaper.CountTracks(0)
    result = num_tracks > 0 and ProcessTracks(mode, num_tracks, name, enumeration, true)
        or "Project has no Tracks to rename!"
  else
    return {}, "Missing renaming target!"
  end

  if type(result) == "table" then return result, nil end
  return {}, result
end

function SanitizeName(name, enumeration, wildcards, skipincrement)
  local function GetEnumeration(enumeration)
    if not enumeration or (enumeration.num == 1 and not enumeration.singles) then
      return ""
    elseif type(enumeration.start) == "string" then
      return enumeration.sep
    end
    local num_str = PadZeroes(enumeration.start, enumeration.zeroes)
    if not skipincrement then
      enumeration.start = enumeration.start + 1
    end
    return enumeration.sep .. num_str
  end

  local wild = name
  for _, wildcard in ipairs(wildcards) do
    wild = wild:gsub(wildcard.find, wildcard.replace)
  end

  if enumeration then
    wild = wild:gsub(enumeration.sep .. enumeration.wildcard, GetEnumeration(enumeration))
  end

  local stripped = wild:match("^%s*(.-)%s*$")
  local illegal = wgt.data.illegal or { ":", "*", "?", "\"", "<", ">", "|", "\\", "/" }
  for _, char in ipairs(illegal) do
    stripped = stripped:gsub(char, "")
  end

  if wgt.data.find and wgt.data.replace then
    for _, char in ipairs(wgt.data.find) do
      stripped = stripped:gsub(char, wgt.data.replace)
    end
  end
  return stripped
end

-- Cuts `str` to at most `max` characters (UTF-8 aware); no limit when max is nil.
function TruncateChars(str, max)
  max = tonumber(max)
  if not max or max < 0 or (utf8.len(str) or #str) <= max then return str end
  local cut = utf8.offset(str, max + 1)
  return cut and str:sub(1, cut - 1) or str:sub(1, max)
end

function PadZeroes(num, zeroes)
  local num_str = tostring(num)
  local num_len = string.len(num_str)
  local pad     = (zeroes and zeroes or 1) - num_len + 1
  if pad > 0 then
    for j = 1, pad do num_str = "0" .. num_str end
  end
  return num_str
end

function ProcessRegions(mode, num_mkrs_rgns, name, enumeration, meta, preview)
  local error = nil
  local queue = {}

  if mode == "Time Selection" then
    local start_time_sel, end_time_sel = reaper.GetSet_LoopTimeRange(0, 0, 0, 0, 0)
    if start_time_sel ~= end_time_sel then
      local i = 0
      while i < num_mkrs_rgns do
        local _, isrgn, pos, rgnend, rgnname, markrgnindexnumber, color = reaper.EnumProjectMarkers3(0, i)
        if isrgn then
          if pos >= start_time_sel and rgnend <= end_time_sel then
            local wildcards = { { find = "$name", replace = rgnname }, { find = "$num", replace = PadZeroes(markrgnindexnumber) } }
            queue[#queue + 1] = { i, pos, rgnend, color, markrgnindexnumber, wildcards, rgnname }
          end
        end
        i = i + 1
      end
    else
      error = "You haven't made a time selection!"
    end
  elseif mode == "All" then
    local i = 0
    while i < num_mkrs_rgns do
      local _, isrgn, pos, rgnend, rgnname, markrgnindexnumber, color = reaper.EnumProjectMarkers3(0, i)
      if isrgn then
        local wildcards = { { find = "$name", replace = rgnname }, { find = "$num", replace = PadZeroes(markrgnindexnumber) } }
        queue[#queue + 1] = { i, pos, rgnend, color, markrgnindexnumber, wildcards, rgnname }
      end
      i = i + 1
    end
  elseif mode == "Edit Cursor" then
    local _, regionidx = reaper.GetLastMarkerAndCurRegion(0, reaper.GetCursorPosition())
    if regionidx ~= nil then
      local _, isrgn, pos, rgnend, rgnname, markrgnindexnumber, color = reaper.EnumProjectMarkers3(0, regionidx)
      if isrgn then
        local wildcards = { { find = "$name", replace = rgnname }, { find = "$num", replace = PadZeroes(markrgnindexnumber) } }
        queue[#queue + 1] = { regionidx, pos, rgnend, color, markrgnindexnumber, wildcards, rgnname }
      end
    end
  elseif mode == "Selected" then
    local sel_rgn_table = acendan.getSelectedRegions()
    if sel_rgn_table then
      for _, regionidx in pairs(sel_rgn_table) do
        local i = 0
        while i < num_mkrs_rgns do
          local _, isrgn, pos, rgnend, rgnname, markrgnindexnumber, color = reaper.EnumProjectMarkers3(0, i)
          if isrgn and markrgnindexnumber == regionidx then
            local wildcards = { { find = "$name", replace = rgnname }, { find = "$num", replace = PadZeroes(markrgnindexnumber) } }
            queue[#queue + 1] = { i, pos, rgnend, color, markrgnindexnumber, wildcards, rgnname }
            break
          end
          i = i + 1
        end
      end
    else
      error = "No regions selected!\n\nPlease go to View > Region/Marker Manager to select regions."
    end
  end

  if #queue > 0 then
    if meta then return queue end
    enumeration.num = #queue
    local rows = preview and {} or nil
    for _, item in ipairs(queue) do
      local i, pos, rgnend, color, markrgnindexnumber, wildcards, rgnname = table.unpack(item)
      local new_name = SanitizeName(name, enumeration, wildcards)
      if preview then
        rows[#rows + 1] = { current = rgnname, new = new_name }
      else
        reaper.SetProjectMarkerByIndex(0, i, true, pos, rgnend, markrgnindexnumber, new_name, color)
      end
    end
    if preview then return rows end
  else
    error = "No regions to rename (" .. mode .. ")!"
  end

  return error
end

-- Clusters queued items that overlap (directly or via a chain) on the same track.
-- Returns a table mapping queue index -> group id; non-overlapping items get their own group.
function GetOverlapGroups(queue)
  local by_track = {}
  for idx, item_data in ipairs(queue) do
    local track = reaper.GetMediaItem_Track(item_data[1])
    by_track[track] = by_track[track] or {}
    table.insert(by_track[track], idx)
  end

  local group_of, next_group = {}, 0
  for _, indices in pairs(by_track) do
    table.sort(indices, function(a, b) return queue[a][4] < queue[b][4] end)
    local group_end = nil
    for _, idx in ipairs(indices) do
      local item_start, item_end = queue[idx][4], queue[idx][5]
      if not group_end or item_start >= group_end then
        next_group = next_group + 1
        group_end  = item_end
      else
        group_end = math.max(group_end, item_end)
      end
      group_of[idx] = next_group
    end
  end
  return group_of
end

function ProcessItems(mode, num_items, name, enumeration, meta, preview)
  local error         = nil
  local queue         = {}
  local ini_sel_items = {}

  if mode == "Selected" then
    if GetPreviousValue("opt_nvk_only", false) == "true" then
      acendan.saveSelectedItems(ini_sel_items)
      for _, item in ipairs(ini_sel_items) do
        if not acendan.isFolderItem(item) or not acendan.isTopLevelFolderItem(item, ini_sel_items) then
          reaper.SetMediaItemSelected(item, false)
        end
      end
      if reaper.CountSelectedMediaItems(0) == 0 then
        acendan.restoreSelectedItems(ini_sel_items)
        ini_sel_items = {}
      end
    end

    local num_sel_items = reaper.CountSelectedMediaItems(0)
    if num_sel_items > 0 then
      for i = 0, num_sel_items - 1 do
        local item       = reaper.GetSelectedMediaItem(0, i)
        local item_start = reaper.GetMediaItemInfo_Value(item, "D_POSITION")
        local item_end   = item_start + reaper.GetMediaItemInfo_Value(item, "D_LENGTH")
        local take       = reaper.GetActiveTake(item)
        local _, item_name = reaper.GetSetMediaItemTakeInfo_String(take, "P_NAME", "", false)
        local item_num   = math.floor(reaper.GetMediaItemInfo_Value(item, "IP_ITEMNUMBER") + 1)
        if take ~= nil then
          local wildcards = { { find = "$name", replace = item_name }, { find = "$num", replace = PadZeroes(item_num) } }
          queue[#queue + 1] = { item, take, wildcards, item_start, item_end, item_num, item_name }
        end
      end
    else
      error = "No items selected!"
    end

    if #ini_sel_items > 0 then acendan.restoreSelectedItems(ini_sel_items) end

  elseif mode == "All" then
    for i = 0, num_items - 1 do
      local item       = reaper.GetMediaItem(0, i)
      local item_start = reaper.GetMediaItemInfo_Value(item, "D_POSITION")
      local item_end   = item_start + reaper.GetMediaItemInfo_Value(item, "D_LENGTH")
      local take       = reaper.GetActiveTake(item)
      local _, item_name = reaper.GetSetMediaItemTakeInfo_String(take, "P_NAME", "", false)
      local item_num   = math.floor(reaper.GetMediaItemInfo_Value(item, "IP_ITEMNUMBER") + 1)
      if take ~= nil then
        local wildcards = { { find = "$name", replace = item_name }, { find = "$num", replace = PadZeroes(item_num) } }
        queue[#queue + 1] = { item, take, wildcards, item_start, item_end, item_num, item_name }
      end
    end
  end

  if #queue > 0 then
    if meta then return queue end
    local rows = preview and {} or nil
    local group_of   = wgt.overlap and GetOverlapGroups(queue) or nil
    -- "Singles" counts renaming targets: with overlap grouping, a stack of
    -- overlapping items is one target, so count groups rather than items.
    if group_of then
      local seen, count = {}, 0
      for _, g in pairs(group_of) do
        if not seen[g] then seen[g] = true; count = count + 1 end
      end
      enumeration.num = count
    else
      enumeration.num = #queue
    end
    local group_nums = {}
    for idx, item_data in ipairs(queue) do
      local item, take, wildcards, item_start, item_end, item_num, item_name = table.unpack(item_data)

      -- Each overlap group takes the next number the first time it's seen;
      -- later members of the same group reuse that number without incrementing.
      local new_name
      local group = group_of and group_of[idx]
      if group and group_nums[group] and type(enumeration.start) == "number" then
        local next_start = enumeration.start
        enumeration.start = group_nums[group]
        new_name = SanitizeName(name, enumeration, wildcards, true)
        enumeration.start = next_start
      else
        if group then group_nums[group] = enumeration.start end
        new_name = SanitizeName(name, enumeration, wildcards)
      end
      if preview then
        rows[#rows + 1] = { current = item_name, new = new_name }
      else
        reaper.GetSetMediaItemTakeInfo_String(take, "P_NAME", new_name, true)
      end
    end
    if preview then return rows end
  else
    error = "No items to rename (" .. mode .. ")!"
  end

  return error
end

function ProcessTracks(mode, num_tracks, name, enumeration, preview)
  local error = nil
  local queue = {}

  if mode == "Selected" then
    local num_sel_tracks = reaper.CountSelectedTracks(0)
    if num_sel_tracks > 0 then
      for i = 0, num_sel_tracks - 1 do
        local track     = reaper.GetSelectedTrack(0, i)
        local _, track_name = reaper.GetSetMediaTrackInfo_String(track, "P_NAME", "", false)
        local track_num = math.floor(reaper.GetMediaTrackInfo_Value(track, "IP_TRACKNUMBER"))
        local wildcards = { { find = "$name", replace = track_name }, { find = "$num", replace = PadZeroes(track_num) } }
        queue[#queue + 1] = { track, wildcards, track_name }
      end
    else
      error = "No tracks selected!"
    end
  elseif mode == "All" then
    for i = 0, num_tracks - 1 do
      local track     = reaper.GetTrack(0, i)
      local _, track_name = reaper.GetSetMediaTrackInfo_String(track, "P_NAME", "", false)
      local track_num = math.floor(reaper.GetMediaTrackInfo_Value(track, "IP_TRACKNUMBER"))
      local wildcards = { { find = "$name", replace = track_name }, { find = "$num", replace = PadZeroes(track_num) } }
      queue[#queue + 1] = { track, wildcards, track_name }
    end
  end

  if #queue > 0 then
    enumeration.num = #queue
    local rows = preview and {} or nil
    for _, item in ipairs(queue) do
      local track, wildcards, track_name = table.unpack(item)
      local new_name = SanitizeName(name, enumeration, wildcards)
      if preview then
        rows[#rows + 1] = { current = track_name, new = new_name }
      else
        reaper.GetSetMediaTrackInfo_String(track, "P_NAME", new_name, true)
      end
    end
    if preview then return rows end
  else
    error = "No tracks to rename (" .. mode .. ")!"
  end

  return error
end

-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- ~~~~~~~~~~~~~~ META ~~~~~~~~~~~~~~
-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

function ApplyMetadata()
  wgt.meta.error = nil

  local marker = GenerateMetadataMarker()
  if not marker or marker == "" then
    wgt.meta.error = "No metadata to apply!"
    return
  end

  StoreSettings("Metadata", wgt.meta.serialize)

  reaper.Undo_BeginBlock()

  if wgt.target == "Regions" then
    local _, num_markers, num_regions = reaper.CountProjectMarkers(0)
    if num_regions > 0 then
      local queue = ProcessRegions(wgt.mode, num_markers + num_regions, nil, nil, true)
      if type(queue) == "table" then
        for _, rgn in ipairs(queue) do
          local _, _, rgnend, _, idx, _ = table.unpack(rgn)
          SetMetadataMarker(marker, rgnend, idx)
        end
      else
        wgt.meta.error = queue
      end
    else
      wgt.meta.error = "No regions to apply metadata to!"
    end
  elseif wgt.target == "Items" then
    local num_items = reaper.CountMediaItems(0)
    if num_items > 0 then
      local queue = ProcessItems(wgt.mode, num_items, nil, nil, true)
      if type(queue) == "table" then
        for _, item in ipairs(queue) do
          local _, _, _, _, item_end, item_num = table.unpack(item)
          SetMetadataMarker(marker, item_end, item_num)
        end
      else
        wgt.meta.error = queue
      end
    else
      wgt.meta.error = "No items to apply metadata to!"
    end
  end

  reaper.Undo_EndBlock("The Last Renamer - Metadata", -1)
end

function GenerateMetadataMarker()
  local function SetRenderMetadata(marker, meta, key, val)
    if val == "" then return marker end
    for _, metaspec in ipairs(meta) do
      reaper.GetSetProjectInfo_String(0, "RENDER_METADATA", metaspec .. "|$marker(" .. key .. ")[;]", true)
    end
    return marker .. key .. "=" .. tostring(val) .. ";"
  end

  local function GenerateMarkerString(fields, marker, parent)
    for _, field in ipairs(fields) do
      if field.value and PassesIDCheck(field, parent) and not field.skip then
        marker = SetRenderMetadata(marker, field.meta, field.field, GetFieldValue(field))
      end
      if field.fields then
        marker = GenerateMarkerString(field.fields, marker, field)
      end
    end
    return marker
  end

  local function ResolveMetaRefs(fields, marker, refs)
    if not fields or not refs then return marker end
    for _, field in ipairs(fields) do
      if type(field.id) == "table" then
        for _, id in ipairs(field.id) do
          local find_field = FindField(refs, id)
          if find_field then
            marker = SetRenderMetadata(marker, field.meta, field.field, GetFieldValue(find_field, field.short))
          end
        end
      else
        local field_name = field.id:match("([^:]+)")
        for id in field.id:gmatch(":(%w+)") do
          local find_field = FindField(refs, id)
          if find_field then
            field_name = field_name .. ":" .. GetFieldValue(find_field, field.short)
          end
        end
        local find_field = FindField(refs, field_name)
        if find_field then
          marker = SetRenderMetadata(marker, field.meta, field.field, GetFieldValue(find_field, field.short))
        end
      end
    end
    return marker
  end

  local function ApplyHardCodedFields(hardcoded)
    if not hardcoded then return end
    for _, field in ipairs(hardcoded) do
      if field.hard then
        for _, metaspec in ipairs(field.meta) do
          reaper.GetSetProjectInfo_String(0, "RENDER_METADATA", metaspec .. "|" .. field.hard, true)
        end
      end
    end
  end

  local marker = META_MKR_PREFIX .. ";"
  marker = GenerateMarkerString(wgt.meta.fields, marker, nil)
  marker = ResolveMetaRefs(wgt.meta.refs, marker, wgt.data and wgt.data.fields or nil)
  ApplyHardCodedFields(wgt.meta.hardcoded)
  return marker
end

function SetMetadataMarker(marker, pos, num)
  acendan.deleteProjectMarkers(false, pos, META_MKR_PREFIX)
  reaper.AddProjectMarker(0, false, pos, 0, marker, num and num or -1)
  reaper.AddProjectMarker(0, false, pos + 0.001, 0, META_MKR_PREFIX, num and num or -1)
end

-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- ~~~~~~~~ QUICK NAMING INIT ~~~~~~~
-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- Deferred until here (see the comment where these two are dofile'd, near
-- the other Lib modules) because they depend on TryMatchField/SplitBySep/
-- Capitalize/PreviewRename/LoadTargets/FindField/PadZeroes/ApplyQuickName,
-- all defined above this point but not yet at the top of the file.
NamePredictor.init({
  TryMatchField = TryMatchField,
  SplitBySep    = SplitBySep,
  Capitalize    = Capitalize,
})
QuickNamingGui.init(NamePredictor, {
  PreviewRename        = PreviewRename,
  ApplyQuickName       = ApplyQuickName,
  LoadTargets          = LoadTargets,
  FindField            = FindField,
  PadZeroes            = PadZeroes,
  GetSelectedItemName  = GetSelectedItemName,
  HasExportScript      = HasExportScript,
  RunExportScript      = RunExportScript,
}, acendan, theme)
FilesPane.init({
  SanitizeName     = SanitizeName,
  PadZeroes        = PadZeroes,
  GetPreviousValue = GetPreviousValue,
  SetCurrentValue  = SetCurrentValue,
  win              = WIN,
  sep              = SEP,
}, acendan, theme)

-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- ~~~~~~~~~~~~~~ MAIN ~~~~~~~~~~~~~~
-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
Init()
Main()
