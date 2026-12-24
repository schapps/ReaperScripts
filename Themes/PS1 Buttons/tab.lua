-- @noindex
-- The Transport tab of PS1 Settings: which buttons show, their icons and their actions.
return function(ImGui, ctx, params, set, theme_dir)
  local M = dofile(reaper.GetResourcePath() .. "/Scripts/SPS Scripts/Themes/PS1 Buttons/PS1 Buttons.lua")
  local ICONS = dofile(M.dir .. "icons.lua")
  local COPIES = 3 -- how often one icon can be used; each use needs its own code: icon number + 100 per copy
  local NUMBER = {}
  for i, name in ipairs(ICONS) do NUMBER[name] = i end
  local SUGGEST = {["40078"] = "mixer", ["50124"] = "folder", ["40271"] = "fx", ["40364"] = "metronome", ["1157"] = "snap", ["40145"] = "grid",
    ["1155"] = "ripple", ["1135"] = "lock", ["40041"] = "crossfade", ["1156"] = "link", ["40070"] = "envelope", ["40251"] = "matrix", ["40326"] = "region",
    ["40906"] = "tracks", ["40377"] = "keys", ["40279"] = "layout", ["40605"] = "list", ["40029"] = "undo", ["40030"] = "redo", ["40026"] = "save",
    ["40015"] = "render", ["40157"] = "marker", ["40295"] = "fit", ["40340"] = "solo", ["40339"] = "mute", ["40012"] = "split", ["40362"] = "glue", ["41588"] = "glue"}
  local GREY, GREEN, BLUE = 0xDCD7CDFF, 0x4FD88AFF, 0x2A62A8FF
  local slots, sel, filter, list, shown = {}, 1, "", nil, nil
  local startup = M.startsWithReaper()

  local function load()
    slots = {}
    local actions = M.load()
    for n = 1, M.MAX do
      local code = params["trans_btn_" .. n].value
      if code > 0 then slots[#slots + 1] = {icon = (code - 1) % 100 + 1, action = actions[n], gap = params["trans_gap_" .. n].value == 1} end
    end
    sel = math.max(1, math.min(sel, #slots))
  end
  local function save()
    local used, actions = {}, {}
    for n = 1, M.MAX do
      local s, code = slots[n], 0
      if s then
        used[s.icon] = (used[s.icon] or 0) + 1
        code = s.icon + 100 * (used[s.icon] - 1)
      end
      actions[n] = s and s.action or ""
      if params["trans_btn_" .. n].value ~= code then set("trans_btn_" .. n, code) end
      local gap = s and s.gap and 1 or 0
      if params["trans_gap_" .. n].value ~= gap then set("trans_gap_" .. n, gap) end
    end
    M.save(actions)
    M.watch()
  end
  local function uses(icon)
    local n = 0
    for _, s in ipairs(slots) do if s.icon == icon then n = n + 1 end end
    return n
  end
  local function freeIcon(want)
    if want and uses(want) < COPIES then return want end
    for _, name in ipairs{"star", "bolt", "heart", "tag"} do if uses(NUMBER[name]) < COPIES then return NUMBER[name] end end
    return NUMBER.script
  end

  local function actionName(action)
    if action == "" then return "No action yet" end
    local id = M.command(action)
    local name = id ~= 0 and reaper.kbd_getTextFromCmd(id, 0) or ""
    return name ~= "" and name or "No longer installed: " .. action
  end
  local function allActions()
    list = {}
    local i = 0
    while true do
      local id, name = reaper.kbd_enumerateActions(0, i)
      if not id or id == 0 then break end
      if name ~= "" and not name:find("^Script: PS1 transport button") and not name:find("^Script: PS1 Button States") then
        list[#list + 1] = {id = id, name = name, low = name:lower()}
      end
      i = i + 1
    end
    table.sort(list, function(a, b) return a.low < b.low end)
  end
  local function search()
    shown = {}
    local words = {}
    for w in filter:lower():gmatch("%S+") do words[#words + 1] = w end
    for _, a in ipairs(list) do
      local ok = true
      for _, w in ipairs(words) do if not a.low:find(w, 1, true) then ok = false break end end
      if ok then shown[#shown + 1] = a end
    end
  end
  local function choose(s, id)
    local named = reaper.ReverseNamedCommandLookup(id)
    local new = named and "_" .. named or tostring(id)
    local old = SUGGEST[s.action]
    -- follow the action with the icon, unless the user picked their own
    if s.action == "" or old and NUMBER[old] == s.icon then
      local want = SUGGEST[new] and NUMBER[SUGGEST[new]]
      if want and uses(want) < COPIES then s.icon = want end
    end
    s.action = new
    save()
  end

  local images = {}
  local function image(i)
    if images[i] == nil then
      local path = theme_dir .. "ps1_ti_" .. ICONS[i] .. ".png"
      images[i] = reaper.file_exists(path) and ImGui.CreateImage(path) or false
      if images[i] then ImGui.Attach(ctx, images[i]) end
    end
    return images[i]
  end
  -- the icon is a hole in the image, so its color goes behind it, as in the theme
  local function iconButton(id, icon, w, h, selected, color)
    local clicked = ImGui.InvisibleButton(ctx, id, w, h)
    local x, y = ImGui.GetItemRectMin(ctx)
    local dl, img = ImGui.GetWindowDrawList(ctx), image(icon)
    ImGui.DrawList_AddRectFilled(dl, x + w * .2, y + h * .143, x + w * .8, y + h * .857, color or GREY)
    if img then ImGui.DrawList_AddImage(dl, img, x, y, x + w, y + h) end
    if ImGui.IsItemHovered(ctx) then ImGui.DrawList_AddRectFilled(dl, x, y, x + w, y + h, 0xFFFFFF22, 3) end
    if selected then ImGui.DrawList_AddRect(dl, x, y, x + w, y + h, BLUE, 3, 0, 2) end
    return clicked
  end

  local function slotRow()
    local move
    for n, s in ipairs(slots) do
      if n > 1 then ImGui.SameLine(ctx, 0, s.gap and 16 or 5) end
      local id = M.command(s.action)
      local on = id ~= 0 and reaper.GetToggleCommandStateEx(0, id) == 1
      if iconButton("slot" .. n, s.icon, 42, 39, n == sel, on and GREEN or GREY) then sel = n end
      if ImGui.BeginDragDropSource(ctx) then
        ImGui.SetDragDropPayload(ctx, "PS1_SLOT", tostring(n))
        ImGui.Text(ctx, actionName(s.action))
        ImGui.EndDragDropSource(ctx)
      else
        ImGui.SetItemTooltip(ctx, actionName(s.action) .. "\nDrag to reorder.")
      end
      if ImGui.BeginDragDropTarget(ctx) then
        local ok, from = ImGui.AcceptDragDropPayload(ctx, "PS1_SLOT")
        if ok then move = {tonumber(from), n} end
        ImGui.EndDragDropTarget(ctx)
      end
    end
    if #slots < M.MAX then
      if #slots > 0 then ImGui.SameLine(ctx, 0, 5) end
      if ImGui.Button(ctx, "+", 42, 39) then
        slots[#slots + 1] = {icon = freeIcon(), action = "", gap = false}
        sel = #slots
        save()
      end
      ImGui.SetItemTooltip(ctx, "Add a button")
    end
    if move and move[1] ~= move[2] then
      table.insert(slots, move[2], table.remove(slots, move[1]))
      sel = move[2]
      save()
    end
  end

  local function iconGrid(s)
    for i in ipairs(ICONS) do
      if (i - 1) % 8 > 0 then ImGui.SameLine(ctx, 0, 4) end
      local full = i ~= s.icon and uses(i) >= COPIES
      ImGui.BeginDisabled(ctx, full)
      if iconButton("icon" .. i, i, 30, 28, i == s.icon, full and 0x77726AFF or GREY) then s.icon = i save() end
      ImGui.EndDisabled(ctx)
      if full and ImGui.IsItemHovered(ctx, ImGui.HoveredFlags_AllowWhenDisabled) then ImGui.SetTooltip(ctx, "Already used on three buttons") end
    end
  end

  local clipper, scrolled
  local function actionList(s)
    if not list then allActions() search() end
    ImGui.SetNextItemWidth(ctx, 360)
    local changed, v = ImGui.InputTextWithHint(ctx, "##filter", "Search actions and scripts", filter)
    if changed then filter = v search() end
    if ImGui.BeginChild(ctx, "actions", 360, 154, ImGui.ChildFlags_Borders) then
      if not ImGui.ValidatePtr(clipper, "ImGui_ListClipper*") then clipper = ImGui.CreateListClipper(ctx) end
      local current = M.command(s.action)
      if scrolled ~= sel and filter == "" then -- show this button's action when another button is picked
        for i, a in ipairs(shown) do
          if a.id == current then ImGui.SetScrollY(ctx, math.max(0, i - 3) * ImGui.GetTextLineHeightWithSpacing(ctx)) break end
        end
      end
      scrolled = sel
      ImGui.ListClipper_Begin(clipper, #shown)
      while ImGui.ListClipper_Step(clipper) do
        local a, b = ImGui.ListClipper_GetDisplayRange(clipper)
        for i = a + 1, b do
          local row = shown[i]
          if ImGui.Selectable(ctx, row.name .. "##" .. row.id, row.id == current) then choose(s, row.id) end
          if ImGui.IsItemHovered(ctx, ImGui.HoveredFlags_DelayNormal) then
            ImGui.SetTooltip(ctx, reaper.GetToggleCommandStateEx(0, row.id) >= 0 and row.name .. "\nThe button lights up while this is on." or row.name)
          end
        end
      end
      if #shown == 0 then ImGui.TextDisabled(ctx, "No actions match.") end
      ImGui.EndChild(ctx)
    end
  end

  load()
  local tab = {reload = load}
  tab.reset = function() M.reset() load() end
  tab.draw = function()
    local _, layout = reaper.ThemeLayout_GetLayout("trans", -1)
    local plain = layout:find("^Plain") ~= nil
    ImGui.AlignTextToFramePadding(ctx)
    ImGui.Text(ctx, "Play, stop and record")
    ImGui.SameLine(ctx, 0, 16)
    if ImGui.RadioButton(ctx, "Controller symbols", not plain) and plain then reaper.ThemeLayout_SetLayout("trans", "") end
    ImGui.SetItemTooltip(ctx, "Triangle plays, circle records, square stops.")
    ImGui.SameLine(ctx)
    if ImGui.RadioButton(ctx, "Plain", plain) and not plain then reaper.ThemeLayout_SetLayout("trans", "Plain") end
    ImGui.SetItemTooltip(ctx, "Ordinary filled icons. Also in REAPER's own layout menu, as the transport layout Plain.")
    ImGui.Dummy(ctx, 0, 4)
    slotRow()
    ImGui.Dummy(ctx, 0, 4)
    local s = slots[sel]
    if s then
      ImGui.Text(ctx, "Button " .. sel .. ": " .. actionName(s.action))
      ImGui.BeginGroup(ctx)
      iconGrid(s)
      ImGui.EndGroup(ctx)
      ImGui.SameLine(ctx, 0, 16)
      ImGui.BeginGroup(ctx)
      actionList(s)
      ImGui.EndGroup(ctx)
      local changed, v = ImGui.Checkbox(ctx, "Space before this button", s.gap)
      if changed then s.gap = v save() end
      ImGui.SameLine(ctx, 0, 16)
      if ImGui.Button(ctx, "Remove button") then
        table.remove(slots, sel)
        sel = math.max(1, math.min(sel, #slots))
        save()
      end
      ImGui.SameLine(ctx)
    end
    if ImGui.Button(ctx, "Reset buttons") then
      for n = 1, M.MAX do
        for _, p in ipairs{"trans_btn_" .. n, "trans_gap_" .. n} do set(p, params[p].default) end
      end
      tab.reset()
    end
    ImGui.SetItemTooltip(ctx, "Back to mixer, media explorer and FX browser")
    ImGui.SeparatorText(ctx, "Done by a small script in the background")
    local changed, v = ImGui.Checkbox(ctx, "Light up buttons while their action is on", M.statesOn())
    if changed then M.setStates(v) end
    changed, v = ImGui.Checkbox(ctx, "Fit the clock to its contents", M.clockAuto())
    if changed then
      M.setClockAuto(v)
      params.trans_clock_width.value = select(3, reaper.ThemeLayout_GetParameter(params.trans_clock_width.index)) -- carry on from the fitted width
    end
    ImGui.SetItemTooltip(ctx, "Follows the time format. The clock keeps its full width while REAPER shows the play state as text.")
    if not M.clockAuto() then
      local p = params.trans_clock_width
      ImGui.SameLine(ctx, 0, 16)
      ImGui.SetNextItemWidth(ctx, 190)
      changed, v = ImGui.SliderInt(ctx, "Clock width", p.value, p.min, p.max, "%d px")
      if changed then set("trans_clock_width", math.max(p.min, math.min(p.max, v))) end
      if ImGui.IsItemClicked(ctx, ImGui.MouseButton_Right) then set("trans_clock_width", p.default) end
      ImGui.SetItemTooltip(ctx, "Right-click to reset. Double-click to type a value.")
    end
    ImGui.BeginDisabled(ctx, not M.needed())
    changed, v = ImGui.Checkbox(ctx, "Start with REAPER", startup)
    if changed then
      M.setStartsWithReaper(v)
      startup = M.startsWithReaper()
    end
    ImGui.SetItemTooltip(ctx, "Adds one line to Scripts/__startup.lua. Unticking removes it.\nWithout this, the script starts the first time you click a transport button or open this tab.")
    ImGui.EndDisabled(ctx)
  end
  M.watch()
  return tab
end
