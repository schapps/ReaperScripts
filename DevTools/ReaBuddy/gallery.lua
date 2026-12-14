-- Shows characters side by side in a window in REAPER. For Polygons, which sheet and media can't
-- draw: their 3D is worked out by ReaImGui. Use it through ./gallery.
local lib = reaper.GetResourcePath() .. "/Scripts/SPS Scripts/ReaBuddy/Lib/"
package.path = reaper.ImGui_GetBuiltinPath() .. "/?.lua"
local ImGui = require "imgui" "0.10"
local Characters = dofile(lib .. "Characters.lua")(lib)
local Motion, Accessories = dofile(lib .. "Motion.lua"), dofile(lib .. "Accessories.lua")

local function get(k) return reaper.GetExtState("SPS_ReaBuddy_Gallery", k) end
local COLS, W, H, SCALE, LABEL = tonumber(get("cols")), tonumber(get("w")), tonumber(get("h")), tonumber(get("scale")), get("label")
local ZOOM = tonumber(get("zoom"))   -- of the text
local ctx = ImGui.CreateContext("ReaBuddy gallery")
local font = ImGui.CreateFont("Helvetica")
ImGui.Attach(ctx, font)

local list = {}
for line in get("list"):gmatch("[^;]+") do   -- character, skin, accessories (slot=id) and pose (name:number)
  local e = {worn = {}}
  for word in line:gmatch("%S+") do
    local slot, item = word:match("^(%a+)=(.+)$")
    local key, v = word:match("^([%a_]+):(.+)$")
    if slot then e.worn[slot] = item
    elseif key then e.pose = e.pose or {}; e.pose[key] = tonumber(v)
    elseif not e.char then e.id, e.char = word, assert(Characters[word], "no character " .. word)
    else for _, s in ipairs(e.char.skins) do if s.id == word then e.skin = s end end; assert(e.skin, e.id .. " has no skin " .. word) end
  end
  e.skin = e.skin or e.char.skins[1]
  e.D = dofile(lib .. "Draw.lua")(ImGui)
  local motion = Motion.new(e.char)
  for _ = 1, 60 do motion:update(1 / 60, {}) end
  e.p = setmetatable(e.pose or {}, {__index = motion.pose})
  e.c = setmetatable({hat = Accessories.hides_hair(e.worn)}, {__index = e.char.colors(e.D, e.skin)})
  list[#list + 1] = e
end
local rows = math.ceil(#list / COLS)

local function loop()
  ImGui.SetNextWindowSize(ctx, COLS * W, rows * H)
  ImGui.SetNextWindowPos(ctx, 40, 40)
  ImGui.PushStyleVar(ctx, ImGui.StyleVar_WindowPadding, 0, 0)
  ImGui.PushStyleVar(ctx, ImGui.StyleVar_WindowBorderSize, 0)
  ImGui.PushStyleVar(ctx, ImGui.StyleVar_WindowRounding, 0)
  ImGui.PushStyleColor(ctx, ImGui.Col_WindowBg, 0x282828FF)
  local shown, open = ImGui.Begin(ctx, "ReaBuddy gallery", true, ImGui.WindowFlags_NoDecoration | ImGui.WindowFlags_NoMove | ImGui.WindowFlags_NoSavedSettings)
  if shown then
    local x0, y0 = ImGui.GetWindowPos(ctx)
    local dl = ImGui.GetWindowDrawList(ctx)
    for k, e in ipairs(list) do
      local row = (k - 1) // COLS
      local n = math.min(COLS, #list - row * COLS)   -- a short last row is centered
      local x, y = x0 + COLS * W / 2 + ((k - 1) % COLS - (n - 1) / 2) * W, y0 + row * H + H - 40 * ZOOM
      local D = e.D
      D.begin(dl); D.translate(x, y); D.scale(SCALE)
      e.char.draw(D, e.c, e.p, true, function(spot) Accessories.draw(D, e.worn, spot, e.p, e.char, e.c) end)
      local text = LABEL == "skin" and e.skin.name or LABEL == "name" and e.char.name
      if text then
        ImGui.PushFont(ctx, font, 14 * ZOOM)
        ImGui.DrawList_AddText(dl, x - ImGui.CalcTextSize(ctx, text) / 2, y + 17 * ZOOM, 0xDDDDDDFF, text)
        ImGui.PopFont(ctx)
      end
    end
    ImGui.End(ctx)
  end
  ImGui.PopStyleColor(ctx); ImGui.PopStyleVar(ctx, 3)
  if open and get("list") ~= "" then reaper.defer(loop) end
end
loop()
