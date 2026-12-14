-- Tests for the skins and finishes. No REAPER needed:
--   lua DevTools/ReaBuddy/test_skins.lua
local here = arg[0]:match("^(.*[/\\])") or "./"
local lib = here .. "../../ReaBuddy/Lib/"
reaper = {}
local ok, bad = 0, 0
local function is(name, a, b) if a == b then ok = ok + 1 else bad = bad + 1; print("FAIL", name, a, b) end end

local Characters = dofile(lib .. "Characters.lua")(lib)
local special, count = {}, 0   -- id -> price, or "present"
for _, s in ipairs(Characters.bear.skins) do if s.special then special[s.id] = s.price or "present"; count = count + 1 end end
is("special skins", count, 13); is("rainbow isn't sold", special.rainbow, "present")

for _, id in ipairs(Characters.order) do
  local ids, names, mine, doubles, other, late = {}, {}, 0, 0, 0, true
  for _, s in ipairs(Characters[id].skins) do
    if ids[s.id] or names[s.name] then doubles = doubles + 1 end
    ids[s.id], names[s.name] = true, true
    if s.special then
      mine = mine + 1
      if special[s.id] ~= (s.price or "present") then other = other + 1 end
    elseif mine > 0 then late = false end
  end
  is(id .. " has no doubles", doubles, 0); is(id .. " has every special skin", mine, count)
  is(id .. " has the same prices", other, 0); is(id .. " has the free ones first", late, true)
end

-- A finish is told apart by its color number, so nothing plain may use the same one
local Finish = dofile(lib .. "Finish.lua")
local a = Finish.gradient{0x445566FF, {{0, 0x000000FF}, {1, 0xFFFFFFFF}}}
local b = Finish.gradient{0x445566FF, {{0, 0x000000FF}, {1, 0xFFFFFFFF}}}
is("not the plain color", a ~= 0x445566FF, true); is("two of one color", a ~= b, true)

print(("%d passed, %d failed"):format(ok, bad))
os.exit(bad == 0 and 0 or 1)
