-- @description ReaBuddy: Open Shop and Wardrobe
-- @author Stephen Schappler
-- @version 0.1
-- @noindex
-- Opens the shop without right-clicking the buddy. The shop belongs to ReaBuddy.lua, which is
-- the only one to write the save file, so this asks it to open the window, starting it first
-- if it isn't running. @noindex keeps it out of ReaPack until release.

local EXT = "SPS_ReaBuddy"
local main = ({reaper.get_action_context()})[2]:match("^(.*[/\\])") .. "ReaBuddy.lua"

reaper.SetExtState(EXT, "open_shop", "1", false)

-- The buddy writes the time here every frame, so an old one means it's closed or crashed.
-- Only start it when it's closed: running its action again would close it.
local alive = tonumber(reaper.GetExtState(EXT, "alive"))
if not alive or math.abs(reaper.time_precise() - alive) > 2 then
  local id = reaper.AddRemoveReaScript(true, 0, main, true)   -- the same id if it's already in the list
  if id ~= 0 then reaper.Main_OnCommand(id, 0)
  else
    reaper.DeleteExtState(EXT, "open_shop", false)
    reaper.MB("Couldn't start ReaBuddy. It should be here:\n\n" .. main, "ReaBuddy", 0)
  end
end
reaper.defer(function() end)   -- no undo point
