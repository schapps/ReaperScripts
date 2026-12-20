-- @noindex
-- Pictures for the menu and the shop's tabs, from the theme's Font Awesome. A feature has the
-- same one, in the same color, everywhere.

local ICONS = {
  shop     = {"\u{f290}", 0xF3D37AFF},   -- fa-bag-shopping, gold like the points
  loadout  = {"\u{f553}", 0x7FB8F0FF},   -- fa-shirt
  buddy    = {"\u{f1b0}", 0xE0A070FF},   -- fa-paw
  outfit   = {"\u{f8c0}", 0x93D08AFF},   -- fa-hat-cowboy
  skin     = {"\u{f53f}", 0xC79BF2FF},   -- fa-palette
  emote    = {"\u{f587}", 0xF59AB5FF},   -- fa-face-grin-stars
  timer    = {"\u{f2f2}", 0xF08A6CFF},   -- fa-stopwatch
  dock     = {"\u{f0db}", 0x74CFC0FF},   -- fa-table-columns
  settings = {"\u{f013}", 0xB4BAC2FF},   -- fa-gear
  night    = {"\u{f186}", 0xA3A8F5FF},   -- fa-moon
  close    = {"\u{f00d}", 0xB4BAC2FF},   -- fa-xmark
  owned    = {"\u{f00c}", 0x93D08AFF},   -- fa-check
  locked   = {"\u{f023}", 0x9AA0A8FF},   -- fa-lock
}

return function(ctx, ImGui, theme)
  local I = {}

  local function slot() return ImGui.GetFontSize(ctx) * 1.3 end   -- all the same width, so words line up

  -- The text of an item, with room for a picture on the left and a gap after it
  function I.label(text, gap)
    return (" "):rep(math.ceil((slot() + (gap or 8)) / ImGui.CalcTextSize(ctx, " "))) .. text
  end

  -- x, y is where the item's text starts. Draw it after the item, or its highlight covers it
  function I.draw(dl, name, x, y, color)
    local glyph, own = table.unpack(ICONS[name])
    local size, width = ImGui.GetFontSize(ctx), slot()
    theme.PushIconFont(ctx, size)
    local w, h = ImGui.CalcTextSize(ctx, glyph)   -- they sit a little high in the font
    ImGui.DrawList_AddText(dl, x + (width - w) / 2, y + (size - h) / 2 + size * 0.12, color or own, glyph)
    theme.PopIconFont(ctx)
  end

  return I
end
