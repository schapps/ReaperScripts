-- @noindex
-- Which tool is the user working in right now? Goes by the focused window, not by what's
-- open, so a script that just sits in a docker does nothing. Works for floating and docked
-- windows. Needs js_ReaScriptAPI; without it there are simply no reactions.

-- Window title (plain text, any case) -> what the buddy does (see Props.lua)
local TOOLS = {
  {title = "the last renamer", activity = "notes"},
  {title = "media explorer", activity = "search"},
  {title = "nvk_search", activity = "search"},   -- and its variants, like "nvk_SEARCH - FX"
  {title = "create subproject", activity = "box"},
  {title = "subproject manager", activity = "box"},
  {title = "color palette", activity = "paint"},   -- rodilab_Color palette
  {title = "dynamic split items", activity = "split"},
}

local CHECK  = 0.2   -- seconds between checks
local SETTLE = 0.6   -- focused at least this long before reacting
local LINGER = 4     -- keeps going this long after, so hopping to the arrange view and back is calm

-- ReaStart is an extension whose windows have no titles, so they're recognized by its
-- toggle actions. Floating, the dashboard is an untitled window outside any docker.
-- Docked, the Project Health Monitor looks the same, so the docker each one lives in
-- (saved in reaper.ini) tells them apart.
local function toggled(name)
  local id = reaper.NamedCommandLookup(name)
  return id ~= 0 and reaper.GetToggleCommandStateEx(0, id) == 1
end

local function docker_of(ident)
  local f = io.open(reaper.get_ini_file(), "r")
  if not f then return end
  local text = f:read("a"); f:close()
  return tonumber(text:match("\n" .. ident .. "=%S+ (%d+)"))
end

local function is_reastart(h)
  if reaper.JS_Window_GetTitle(h) ~= "" or reaper.JS_Window_GetClassName(h) == "reaper_imgui_context" then return false end
  if not toggled("_REASTART_TOGGLE_WINDOW") then return false end
  local docker = reaper.DockIsChildOfDock(h)
  if docker < 0 then
    -- REAPER's own untitled parts have a class name or a control ID
    return reaper.JS_Window_GetParent(h) == reaper.GetMainHwnd()
      and reaper.JS_Window_GetClassName(h) == "" and (reaper.JS_Window_GetLong(h, "ID") or 0) == 0
  end
  if not toggled("_REASTART_PROJECT_HEALTH") then return true end
  return docker == docker_of("reastart_dashboard") and docker ~= docker_of("reastart_project_health")
end

return function(own_title)
  local self = {activity = nil}
  local next_check, seen, seen_t, last_t = 0, nil, 0, 0
  local last_h, last_found

  -- The activity for a focused window; "own" if that's the buddy itself
  local function identify(h)
    local main = reaper.GetMainHwnd()
    if h and h ~= main and is_reastart(h) then return "search" end
    for _ = 1, 12 do
      -- Stop at REAPER's main window: its title has the project's name in it
      if not h or h == main then return nil end
      local title = reaper.JS_Window_GetTitle(h)
      if title == own_title then return "own" end
      title = title:lower()
      for _, tool in ipairs(TOOLS) do
        if title:find(tool.title, 1, true) then return tool.activity end
      end
      h = reaper.JS_Window_GetParent(h)
    end
  end

  -- Only looks again when the focus moves
  local function focused()
    local h = reaper.JS_Window_GetFocus()
    if h ~= last_h then last_h, last_found = h, identify(h) end
    return last_found
  end

  function self.update(now)
    if not reaper.JS_Window_GetFocus or now < next_check then return self.activity end
    next_check = now + CHECK
    local found = focused()
    if found == "own" then found = self.activity end   -- petting the buddy changes nothing
    if found ~= seen then seen, seen_t = found, now end
    if found then
      if now - seen_t >= SETTLE or found == self.activity then self.activity, last_t = found, now end
    elseif now - last_t > LINGER then self.activity = nil end
    return self.activity
  end

  return self
end
