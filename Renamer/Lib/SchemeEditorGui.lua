-- @noindex
-- SchemeEditorGui: ImGui-facing half of the scheme-editing feature. Renders
-- the dropdown combos plus their right-click context menus (dropdown-level
-- "Add Item...", "Rename Selected...", per-item "Move Up"/"Move Down") and
-- the Add Item / Rename Item popups.
-- Depends on SchemeEditor.lua (the pure logic/file-I/O module) and on the
-- main script's `acendan` helper table, both injected via init() since
-- dofile'd chunks don't share the main script's `local` variables.

local SchemeEditorGui = {}

local Editor, Helpers

function SchemeEditorGui.init(scheme_editor, helpers)
  Editor = scheme_editor
  Helpers = helpers
end

-- Opens a form popup as a MODAL. A plain BeginPopup is closed by Dear ImGui
-- whenever the app loses focus (switching to another app and back), which
-- threw away half-filled forms; modals survive that. Centered on the window
-- that opened it, no title bar (each form draws its own heading), and
-- Escape still dismisses it like the old popups did, unless a text field
-- is being edited.
local function BeginFormModal(ctx, id)
  if not reaper.ImGui_IsPopupOpen(ctx, id) then return false end
  local x, y = reaper.ImGui_GetWindowPos(ctx)
  local w, h = reaper.ImGui_GetWindowSize(ctx)
  reaper.ImGui_SetNextWindowPos(ctx, x + w * 0.5, y + h * 0.5, reaper.ImGui_Cond_Appearing(), 0.5, 0.5)
  local visible = reaper.ImGui_BeginPopupModal(ctx, id, nil,
    reaper.ImGui_WindowFlags_NoTitleBar() | reaper.ImGui_WindowFlags_AlwaysAutoResize())
  if visible and reaper.ImGui_IsWindowFocused(ctx) and not reaper.ImGui_IsAnyItemActive(ctx) and
      reaper.ImGui_IsKeyPressed(ctx, reaper.ImGui_Key_Escape()) then
    reaper.ImGui_CloseCurrentPopup(ctx)
  end
  return visible
end

-- Data-driven action lists so future actions (Delete, Rename, Sort, ...)
-- are just new entries here, not a restructure of the rendering code.
SchemeEditorGui.LIST_ACTIONS = {
  { label = "Add Item...", handler = function(field)
      field.__new_value_input = ""
      field.__new_short_input = ""
      field.__new_item_error  = nil
      field.__open_add_item_popup = true
    end },
  { label = "Rename Selected...",
    enabled = function(field) return field.selected and field.value[field.selected] ~= nil end,
    handler = function(field)
      local i = field.selected
      field.__rename_index       = i
      field.__rename_value_input = tostring(field.value[i])
      field.__rename_short_input = field.short and tostring(field.short[i] or "") or ""
      field.__rename_item_error  = nil
      field.__open_rename_item_popup = true
    end },
}

SchemeEditorGui.ITEM_ACTIONS = {
  { label = "Move Up", enabled = function(i, n, field) return i > 1 and not Editor.WantsAlphabetize(field) end,
    handler = function(field, source_path, i) return Editor.CommitMoveItem(field, source_path, i, -1) end },
  { label = "Move Down", enabled = function(i, n, field) return i < n and not Editor.WantsAlphabetize(field) end,
    handler = function(field, source_path, i) return Editor.CommitMoveItem(field, source_path, i, 1) end },
}

-- Ambient (non-interactive) notice shown at the top of a wildcard-backed
-- field's menus/popup: this list is a shared `$name` definition reused by
-- other field(s) in the scheme, so editing it here has a wider blast radius
-- than a normal per-field list.
local function DrawWildcardWarning(ctx, field)
  if not field.__wildcard_key then return end
  reaper.ImGui_TextColored(ctx, 0xFFAA00FF, "Shared list ($" .. field.__wildcard_key .. ")")
  reaper.ImGui_TextDisabled(ctx, "Changes here affect every field using $" .. field.__wildcard_key .. ".")
  reaper.ImGui_Separator(ctx)
end

-- Right-click menu attached to the dropdown control itself (whole-list
-- actions). Must be called immediately after the widget it should attach
-- to (the combo box, or the filter InputText), before any other widget is
-- drawn, since BeginPopupContextItem binds to "the last item".
local function DrawListContextMenu(ctx, field, title)
  if not field.__value_line then return end
  if reaper.ImGui_BeginPopupContextItem(ctx, "ListCtx_" .. title) then
    DrawWildcardWarning(ctx, field)
    for _, action in ipairs(SchemeEditorGui.LIST_ACTIONS) do
      local en = not action.enabled or action.enabled(field)
      if not en then reaper.ImGui_BeginDisabled(ctx) end
      if reaper.ImGui_MenuItem(ctx, action.label) then action.handler(field) end
      if not en then reaper.ImGui_EndDisabled(ctx) end
    end
    reaper.ImGui_EndPopup(ctx)
  end
end

-- Right-click menu attached to one option row (per-item actions). Must be
-- called immediately after that row's Selectable(), before the next one.
local function DrawItemContextMenu(ctx, field, source_path, title, i)
  if not field.__value_line then return nil end
  local reload_requests = nil
  if reaper.ImGui_BeginPopupContextItem(ctx, "ItemCtx_" .. title .. "_" .. i) then
    DrawWildcardWarning(ctx, field)
    for _, action in ipairs(SchemeEditorGui.ITEM_ACTIONS) do
      local en = action.enabled(i, #field.value, field)
      if not en then reaper.ImGui_BeginDisabled(ctx) end
      if reaper.ImGui_MenuItem(ctx, action.label) then
        local ok, err, rr = action.handler(field, source_path, i)
        if ok then
          reload_requests = rr
        else
          Helpers.msg(err, "The Last Renamer")
        end
      end
      if not en then reaper.ImGui_EndDisabled(ctx) end
    end
    if Editor.WantsAlphabetize(field) then
      reaper.ImGui_TextDisabled(ctx, "Alphabetized list")
    end
    reaper.ImGui_EndPopup(ctx)
  end
  return reload_requests
end

-- Validates a value/short-code pair typed into the Add/Rename popups.
-- skip_index excludes the item being renamed from the duplicate check (so a
-- case-only rename is allowed). Returns trimmed value, trimmed short, err.
local function ValidateItemInput(field, value_input, short_input, skip_index)
  local trimmed_value = (value_input or ""):match("^%s*(.-)%s*$")
  local trimmed_short = (short_input or ""):match("^%s*(.-)%s*$")
  local err = nil
  if trimmed_value == "" then
    err = "Value cannot be blank."
  else
    for i, existing in ipairs(field.value) do
      if i ~= skip_index and tostring(existing):lower() == trimmed_value:lower() then
        err = "\"" .. trimmed_value .. "\" already exists in this list."
        break
      end
    end
  end
  if not err and field.short and trimmed_short == "" then
    err = "Short code cannot be blank."
  end
  return trimmed_value, trimmed_short, err
end

-- Popup opened by the "Add Item..." menu entry - ported from the former
-- "+"-button popup, now triggered via field.__open_add_item_popup instead.
local function DrawAddItemPopup(ctx, field, source_path, title)
  if field.__open_add_item_popup then
    field.__open_add_item_popup = nil
    reaper.ImGui_OpenPopup(ctx, "AddItem_" .. title)
  end

  local reload_requests = nil
  if BeginFormModal(ctx, "AddItem_" .. title) then
    reaper.ImGui_Text(ctx, "Add option to \"" .. field.field .. "\"")
    DrawWildcardWarning(ctx, field)

    local rv
    rv, field.__new_value_input = reaper.ImGui_InputText(ctx, "New Value##" .. title,
      field.__new_value_input or "")
    if field.short then
      rv, field.__new_short_input = reaper.ImGui_InputText(ctx, "Short Code##" .. title,
        field.__new_short_input or "")
    end

    local trimmed_value, trimmed_short, err = ValidateItemInput(field,
      field.__new_value_input, field.__new_short_input)

    if err then
      reaper.ImGui_TextColored(ctx, 0xFF0000FF, err)
    elseif field.__new_item_error then
      reaper.ImGui_TextColored(ctx, 0xFF0000FF, field.__new_item_error)
    end

    local can_submit = not err
    if not can_submit then reaper.ImGui_BeginDisabled(ctx) end
    if reaper.ImGui_Button(ctx, "Save") then
      local ok, save_err, rr = Editor.CommitAddItem(field, source_path, trimmed_value,
        field.short and trimmed_short or nil)
      if ok then
        field.__new_item_error = nil
        reload_requests = rr
        reaper.ImGui_CloseCurrentPopup(ctx)
      else
        field.__new_item_error = save_err
      end
    end
    if not can_submit then reaper.ImGui_EndDisabled(ctx) end

    reaper.ImGui_SameLine(ctx)
    if reaper.ImGui_Button(ctx, "Cancel") then
      reaper.ImGui_CloseCurrentPopup(ctx)
    end

    reaper.ImGui_EndPopup(ctx)
  end
  return reload_requests
end

-- Popup opened by the "Rename Selected..." menu entry. Edits the value (and
-- short code, if any) at field.__rename_index in place.
local function DrawRenameItemPopup(ctx, field, source_path, title)
  if field.__open_rename_item_popup then
    field.__open_rename_item_popup = nil
    reaper.ImGui_OpenPopup(ctx, "RenameItem_" .. title)
  end

  local reload_requests = nil
  if BeginFormModal(ctx, "RenameItem_" .. title) then
    local i = field.__rename_index
    local old_value = i and field.value[i]
    if old_value == nil then
      reaper.ImGui_CloseCurrentPopup(ctx)
      reaper.ImGui_EndPopup(ctx)
      return nil
    end

    reaper.ImGui_Text(ctx, "Rename \"" .. tostring(old_value) .. "\" in \"" .. field.field .. "\"")
    DrawWildcardWarning(ctx, field)

    local rv
    if reaper.ImGui_IsWindowAppearing(ctx) then reaper.ImGui_SetKeyboardFocusHere(ctx) end
    rv, field.__rename_value_input = reaper.ImGui_InputText(ctx, "New Value##rename_" .. title,
      field.__rename_value_input or "", reaper.ImGui_InputTextFlags_AutoSelectAll())
    if field.short then
      rv, field.__rename_short_input = reaper.ImGui_InputText(ctx, "Short Code##rename_" .. title,
        field.__rename_short_input or "")
    end

    local trimmed_value, trimmed_short, err = ValidateItemInput(field,
      field.__rename_value_input, field.__rename_short_input, i)
    local unchanged = trimmed_value == tostring(old_value) and
        (not field.short or trimmed_short == tostring(field.short[i] or ""))

    if err then
      reaper.ImGui_TextColored(ctx, 0xFF0000FF, err)
    elseif field.__rename_item_error then
      reaper.ImGui_TextColored(ctx, 0xFF0000FF, field.__rename_item_error)
    end

    local can_submit = not err and not unchanged
    if not can_submit then reaper.ImGui_BeginDisabled(ctx) end
    local submit = reaper.ImGui_Button(ctx, "Save") or
        (can_submit and reaper.ImGui_IsKeyPressed(ctx, reaper.ImGui_Key_Enter()))
    if submit then
      local ok, save_err, rr = Editor.CommitRenameItem(field, source_path, i, trimmed_value,
        field.short and trimmed_short or nil)
      if ok then
        field.__rename_item_error = nil
        reload_requests = rr
        reaper.ImGui_CloseCurrentPopup(ctx)
      else
        field.__rename_item_error = save_err
      end
    end
    if not can_submit then reaper.ImGui_EndDisabled(ctx) end

    reaper.ImGui_SameLine(ctx)
    if reaper.ImGui_Button(ctx, "Cancel") then
      reaper.ImGui_CloseCurrentPopup(ctx)
    end

    reaper.ImGui_EndPopup(ctx)
  end
  return reload_requests
end

-- Tallest a dropdown's list may grow before it scrolls: 2/3 of the
-- script's window (Dear ImGui's default stops at 8 items), but never
-- less than those 8 items' worth.
local function MaxListHeight(ctx)
  local _, window_h = reaper.ImGui_Viewport_GetSize(reaper.ImGui_GetWindowViewport(ctx))
  local eight = 8 * reaper.ImGui_GetTextLineHeightWithSpacing(ctx)
  return math.max(eight, window_h * 2 / 3)
end

-- Returns rv, rownum, rowtext, reload_requests. rv/rownum/rowtext mirror the
-- old acendan.ImGui_ComboBox; reload_requests is a non-nil array of
-- {path, new_value} entries when an Add/Move action just wrote to disk and
-- the caller (LoadField) should schedule a scheme reload (usually one entry,
-- but a shared $wildcard list can affect more than one field at once).
function SchemeEditorGui.ComboBox(ctx, field, source_path)
  local ret, reload_requests = nil, nil
  local title = field.field

  -- The combo sizes its list to its items, up to this height.
  reaper.ImGui_SetNextWindowSizeConstraints(ctx, 0, 0, math.huge, MaxListHeight(ctx))
  if reaper.ImGui_BeginCombo(ctx, title, field.value[field.selected]) then
    for i, value in ipairs(field.value) do
      local is_selected = field.selected == i
      if reaper.ImGui_Selectable(ctx, value, is_selected) then
        ret = { i, value }
      end
      if is_selected then reaper.ImGui_SetItemDefaultFocus(ctx) end
      local rr = DrawItemContextMenu(ctx, field, source_path, title, i)
      if rr then reload_requests = rr end
    end
    reaper.ImGui_EndCombo(ctx)
  end

  DrawListContextMenu(ctx, field, title)
  local rr_add = DrawAddItemPopup(ctx, field, source_path, title)
  if rr_add then reload_requests = rr_add end
  local rr_rename = DrawRenameItemPopup(ctx, field, source_path, title)
  if rr_rename then reload_requests = rr_rename end

  reaper.ImGui_SameLine(ctx)
  reaper.ImGui_PushItemFlag(ctx, reaper.ImGui_ItemFlags_NoTabStop(), true)
  if Helpers.ImGui_SmallIconButton(Helpers.Icons.REMOVE, "clear_" .. title, "Clear selection.") then
    ret = { 0, "" }
  end
  reaper.ImGui_PopItemFlag(ctx)

  if ret then return true, ret[1], ret[2], reload_requests end
  return nil, nil, nil, reload_requests
end

function SchemeEditorGui.AutoFillComboBox(ctx, field, source_path, filter)
  assert(filter, "AutoFillComboBox: filter is nil. Please create a filter with ImGui_TextFilter_Create()")
  local title = field.field
  local items, selected = field.value, field.selected
  local ret, reload_requests = nil, nil

  local rv, str = reaper.ImGui_InputText(ctx, title .. "##" .. title .. "_filter",
    reaper.ImGui_TextFilter_Get(filter), reaper.ImGui_InputTextFlags_EscapeClearsAll())
  if rv and reaper.ImGui_IsItemActive(ctx) then reaper.ImGui_TextFilter_Set(filter, str) end

  -- Attached here, immediately after the filter InputText, while it's still
  -- "the last item" - must come before any other widget is drawn below.
  DrawListContextMenu(ctx, field, title)
  local rr_add = DrawAddItemPopup(ctx, field, source_path, title)
  if rr_add then reload_requests = rr_add end
  local rr_rename = DrawRenameItemPopup(ctx, field, source_path, title)
  if rr_rename then reload_requests = rr_rename end

  local tabbed = reaper.ImGui_IsKeyPressed(ctx, reaper.ImGui_Key_Tab()) and
      not reaper.ImGui_IsKeyDown(ctx, reaper.ImGui_Mod_Shift())
  local arrowed = reaper.ImGui_IsKeyPressed(ctx, reaper.ImGui_Key_DownArrow()) or
      reaper.ImGui_IsKeyPressed(ctx, reaper.ImGui_Key_UpArrow())
  local filteractive = reaper.ImGui_IsItemActive(ctx)
  local filterfocused = reaper.ImGui_IsItemFocused(ctx)
  local clicked = false
  local focused = false
  if filteractive then reaper.ImGui_OpenPopup(ctx, title .. "_popup") end
  local visible_items = {}
  local x_l, y_hi = reaper.ImGui_GetItemRectMin(ctx)
  local x_r, y_lo = reaper.ImGui_GetItemRectMax(ctx)
  -- Measured here, in the main window: the popup can be a window of its own.
  -- As tall as the items that pass the filter, up to MaxListHeight and
  -- the room left below the box.
  local shown = 0
  for _, item in ipairs(items) do
    if reaper.ImGui_TextFilter_PassFilter(filter, item) then shown = shown + 1 end
  end
  local _, pad_y = reaper.ImGui_GetStyleVar(ctx, reaper.ImGui_StyleVar_FramePadding())
  local _, vp_y = reaper.ImGui_Viewport_GetPos(reaper.ImGui_GetWindowViewport(ctx))
  local _, vp_h = reaper.ImGui_Viewport_GetSize(reaper.ImGui_GetWindowViewport(ctx))
  local line_h = reaper.ImGui_GetTextLineHeightWithSpacing(ctx)
  local room = vp_y + vp_h - y_lo - 4 * pad_y
  local list_h = math.min(math.max(shown, 1) * line_h + 2 * pad_y, MaxListHeight(ctx),
    math.max(room, 4 * line_h))
  reaper.ImGui_SetNextWindowPos(ctx, x_l, y_lo, reaper.ImGui_Cond_Always(), 0, 0)
  if reaper.ImGui_BeginPopup(ctx, title .. "_popup", Helpers.ImGui_AutoFillComboFlags) then
    if not filterfocused and reaper.ImGui_IsWindowFocused(ctx) then reaper.ImGui_SetNextWindowFocus(ctx) end
    if arrowed and not reaper.ImGui_IsAnyItemFocused(ctx) then
      reaper.ImGui_SetWindowFocusEx(ctx, title .. "_popup")
    end
    if reaper.ImGui_BeginListBox(ctx, "##" .. title .. "_listbox", 0, list_h) then
      for i, item in ipairs(items) do
        if reaper.ImGui_TextFilter_PassFilter(filter, item) then
          visible_items[#visible_items + 1] = item
          if reaper.ImGui_Selectable(ctx, item, item == items[selected]) then
            ret = { i, item }
            clicked = true
          end
          if arrowed and not focused and not reaper.ImGui_IsAnyItemFocused(ctx) and
              reaper.ImGui_IsItemVisible(ctx) then
            reaper.ImGui_SetKeyboardFocusHere(ctx, -1)
            focused = true
          end
          local rr_item = DrawItemContextMenu(ctx, field, source_path, title, i)
          if rr_item then reload_requests = rr_item end
        end
      end
      reaper.ImGui_EndListBox(ctx)
    end
    if tabbed or clicked then reaper.ImGui_CloseCurrentPopup(ctx) end
    reaper.ImGui_EndPopup(ctx)
  end
  if tabbed and #visible_items > 0 then
    local first_visible_item = visible_items[1]
    ret = { Helpers.tableContainsVal(items, first_visible_item), first_visible_item }
  end
  reaper.ImGui_SameLine(ctx)
  reaper.ImGui_PushItemFlag(ctx, reaper.ImGui_ItemFlags_NoTabStop(), true)
  if Helpers.ImGui_SmallIconButton(Helpers.Icons.REMOVE, "clear_" .. title, "Clear selection.") then
    ret = { 0, "" }
    reaper.ImGui_TextFilter_Clear(filter)
  end
  reaper.ImGui_PopItemFlag(ctx)
  if filteractive and (tabbed or clicked) then reaper.ImGui_SetKeyboardFocusHere(ctx) end
  if ret then
    reaper.ImGui_TextFilter_Set(filter, ret[2])
    return true, ret[1], ret[2], reload_requests
  end
  return nil, nil, nil, reload_requests
end

return SchemeEditorGui
