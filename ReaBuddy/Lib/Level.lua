-- @noindex
-- The friendship level: a heart with the number on it and how far it is to the next one.
-- Used over the shop's tabs and at the top of the menu.

local COLOR, HEART_W, BAR_H = 0xD6486AFF, 36, 8

return function(ctx, ImGui, theme, progress)
  local L = {H = 36}

  -- Text in bold. place gets its size, and returns where it goes. Returns its width
  function L.bold(dl, s, scale, color, place)
    theme.PushBoldFont(ctx, ImGui.GetFontSize(ctx) * scale)
    local tw, th = ImGui.CalcTextSize(ctx, s)
    local tx, ty = place(tw, th)
    ImGui.DrawList_AddText(dl, tx, ty, color, s)
    theme.PopBoldFont(ctx)
    return tw
  end

  -- An item of its own, w wide and L.H high
  function L.draw(w)
    local x, y = ImGui.GetCursorScreenPos(ctx)
    local dl = ImGui.GetWindowDrawList(ctx)
    local level, into, needs = progress.level_at(progress.data.friendship)

    -- The heart is a square on its corner, with a circle on each of the upper sides
    local s = HEART_W / 1.707
    local d, q = s * 0.707, s * 0.3535
    local cx, cy = x + HEART_W / 2, y + L.H / 2 + s * 0.07
    ImGui.DrawList_AddQuadFilled(dl, cx, cy - d, cx + d, cy, cx, cy + d, cx - d, cy, COLOR)
    ImGui.DrawList_AddCircleFilled(dl, cx - q, cy - q, s / 2, COLOR)
    ImGui.DrawList_AddCircleFilled(dl, cx + q, cy - q, s / 2, COLOR)
    L.bold(dl, tostring(level), 1.15, 0xFFFFFFFF, function(tw, th) return cx - tw / 2, cy - s * 0.12 - th / 2 end)

    local left, right = x + HEART_W + 8, x + w - 4
    local count = ("%d / %d"):format(into, needs)
    local count_x = right - ImGui.CalcTextSize(ctx, count)
    ImGui.DrawList_AddText(dl, count_x, y + 2, 0xA0A0A0FF, count)
    for _, label in ipairs{("Friendship level %d"):format(level), ("Level %d"):format(level)} do   -- the longest that fits
      if left + ImGui.CalcTextSize(ctx, label) + 8 <= count_x then
        ImGui.DrawList_AddText(dl, left, y + 2, 0xE6E6E6FF, label)
        break
      end
    end
    local by = y + ImGui.GetTextLineHeight(ctx) + 6
    ImGui.DrawList_AddRectFilled(dl, left, by, right, by + BAR_H, 0x44474DFF, BAR_H / 2)
    if into > 0 then   -- never shorter than its round ends
      ImGui.DrawList_AddRectFilled(dl, left, by, left + math.max(BAR_H, (right - left) * into / needs), by + BAR_H, COLOR, BAR_H / 2)
    end
    ImGui.Dummy(ctx, w, L.H)
    if ImGui.IsItemHovered(ctx) then
      ImGui.SetTooltip(ctx, ("%d more friendship to level %d. Spending points doesn't lower it."):format(needs - into, level + 1))
    end
  end

  return L
end
