-- @noindex
-- Watches REAPER for things worth reacting to: saves, edits, new markers, recordings and renders.
-- (Which tool has focus is Watch.lua's job.)

local S = {}
S.__index = S

local CHECK = 0.25   -- seconds between looking for a save
local RUN_EVERY = 0.5   -- a run of changes counts again after this long, when not playing

-- Clicking around changes the project too, but isn't editing. Either the undo point says so
-- (in English), or there's no new one, and nothing but the selection is different.
function S:only_selected(p)
  local name = reaper.Undo_CanUndo2(p) or ""
  local size = reaper.CountTracks(p) .. " " .. reaper.CountMediaItems(p)
  local selected = ("%d %s %d %s"):format(reaper.CountSelectedTracks(p), reaper.GetSelectedTrack(p, 0),
    reaper.CountSelectedMediaItems(p), reaper.GetSelectedMediaItem(p, 0))
  local same = name == self.undo and size == self.size and selected ~= self.selected
  self.undo, self.size, self.selected = name, size, selected
  name = name:lower()
  return same or name:find("selection") ~= nil or name:find("^select ") ~= nil or name:find("^unselect ") ~= nil
end

function S.new() return setmetatable({rendering = false, next_check = 0}, S) end

-- Call every frame. Returns what just happened: {saved = true, edited = true, rendered = seconds
-- it took, recorded = seconds, marked = "marker" or "region"}.
-- Afterward: rendering, and play, which is GetPlayState without a render's "playing".
function S:update(now)
  local e = {}

  local project = reaper.EnumProjects(0x40000000)
  if project then
    if not self.rendering then self.render_t = now end
    self.rendering, self.project, self.ending = true, project, nil
  elseif self.rendering then self.rendering, self.ending = false, now - self.render_t end

  self.play = reaper.GetPlayState()
  -- A recording goes on in its own tab while looking at another one
  local tape = self.tape
  if tape and reaper.ValidatePtr(tape, "ReaProject*") and reaper.GetPlayStateEx(tape) & 4 == 4 then self.play = 5 end
  if self.rendering then self.play = 0
  elseif self.ending then
    -- A finished render stops right away and leaves its stats. A cancelled one keeps
    -- "playing" until its window closes, and only then are the stats cleared.
    if self.play & 1 == 0 then
      if reaper.ValidatePtr(self.project, "ReaProject*") then
        local _, stats = reaper.GetSetProjectInfo_String(self.project, "RENDER_STATS", "", false)
        if stats ~= "" then e.rendered = self.ending end
      end
      self.ending = nil
    end
    self.play = 0
  end

  if self.play & 4 == 4 then
    if not self.tape then self.tape, self.record_t = reaper.EnumProjects(-1), now end
  elseif self.tape then self.tape, e.recorded = nil, now - self.record_t end

  if now >= self.next_check then
    self.next_check = now + CHECK
    -- Saving makes a project clean without changing it. Another tab, or an edit, starts over.
    local p, path = reaper.EnumProjects(-1)
    local dirty, change = reaper.IsProjectDirty(p) ~= 0, reaper.GetProjectStateChangeCount(p)
    local same = p == self.tab
    if same and change == self.change and self.dirty and not dirty then e.saved = true end
    -- Quick edits in a row change it at every check too, so a run of changes counts once at
    -- the start, then again for each new undo point or track or item count, or every
    -- RUN_EVERY. Automation written during playback changes it constantly: only the first counts.
    local moving = same and change ~= self.change
    if moving then
      local undo, size = self.undo, self.size
      if not self:only_selected(p) then
        local new = self.undo ~= undo or self.size ~= size
        local again = now - (self.edit_t or -1e9) >= RUN_EVERY and self.play & 1 == 0
        if not self.moving or new or again then e.edited, self.edit_t = true, now end
      end
    end
    self.moving = moving
    -- More markers than before, which scripts can add without changing the count above.
    -- Opening a project into this tab brings its own.
    local _, markers, regions = reaper.CountProjectMarkers(p)
    if same and path == self.path then
      e.marked = regions > self.regions and "region" or markers > self.markers and "marker" or nil
    end
    self.path, self.markers, self.regions = path, markers, regions
    self.tab, self.change, self.dirty = p, change, dirty
  end
  return e
end

return S
