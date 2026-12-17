-- @noindex
-- Watches REAPER for things worth reacting to: saves, edits, new markers, recordings and renders.
-- (Which tool has focus is Watch.lua's job.)

local S = {}
S.__index = S

local CHECK = 0.25   -- seconds between looking for a save
local RUN_EVERY = 0.5   -- a run of changes counts again after this long, when not playing
local PAN_HOLD = 1.5    -- seconds it keeps reacting after a track's pan or fader stops moving
local KNOB_HOLD = 2     -- and after an FX parameter stops moving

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

-- The last touched FX parameter: a name for it, and its value (0..1). Nothing if it's moving by
-- itself, with parameter modulation, or with automation while playing.
local function touched_param(playing)
  local track, take, fx, parm, name
  if reaper.GetTouchedOrFocusedFX then
    local ok, t, item, tk, f, p = reaper.GetTouchedOrFocusedFX(0)
    if not ok then return end
    track = t < 0 and reaper.GetMasterTrack(0) or reaper.GetTrack(0, t)
    if item >= 0 then
      local it = reaper.GetMediaItem(0, item)
      take = it and reaper.GetMediaItemTake(it, tk)
      if not take then return end
    end
    fx, parm, name = f, p, ("%d %d %d %d %d"):format(t, item, tk, f, p)
  else
    local ok, t, f, p = reaper.GetLastTouchedFX()
    if not ok or t >> 16 ~= 0 then return end   -- take FX: only the newer call says which take
    track = t == 0 and reaper.GetMasterTrack(0) or reaper.GetTrack(0, t - 1)
    fx, parm, name = f, p, ("%d %d %d"):format(t, f, p)
  end
  if not track then return end
  local get, cfg = reaper.TrackFX_GetParamNormalized, reaper.TrackFX_GetNamedConfigParm
  local owner = track
  if take then get, cfg, owner = reaper.TakeFX_GetParamNormalized, reaper.TakeFX_GetNamedConfigParm, take end
  local _, mod = cfg(owner, fx, "param." .. parm .. ".mod.active")
  if mod == "1" then return end
  if playing then
    local env = take and reaper.TakeFX_GetEnvelope(take, fx, parm, false) or not take and reaper.GetFXEnvelope(track, fx, parm, false)
    if env and reaper.CountEnvelopePoints(env) > 0 then return end
  end
  return name, get(owner, fx, parm)
end

-- Call every frame. Returns what just happened: {saved = true, edited = true, rendered = seconds
-- it took, recorded = seconds, marked = "marker" or "region", muted, soloed, phased = a track was
-- muted, soloed, or had its polarity flipped}.
-- Afterward: rendering, and play, which is GetPlayState without a render's "playing". pan: where
-- the last touched track was just panned to, -1 left .. 1 right, or nil if it isn't being panned.
-- fader: how far its volume was just moved, in dB, or nil. width: what its width was just set to,
-- -1 .. 1 (100%), or nil. knob: the FX parameter being turned, {value = 0..1, up = true or false},
-- or nil. zoom: how far the arrange view was just zoomed, in doublings (in is more than 0), or nil.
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

  -- Panning. Switching to another track isn't, and neither is automation, which leaves the knob alone.
  local track = reaper.GetLastTouchedTrack()
  if track then
    local pan = reaper.GetMediaTrackInfo_Value(track, "D_PAN")
    if reaper.GetMediaTrackInfo_Value(track, "I_PANMODE") == 6 then   -- dual pan: the middle of the two
      pan = (reaper.GetMediaTrackInfo_Value(track, "D_DUALPANL") + reaper.GetMediaTrackInfo_Value(track, "D_DUALPANR")) / 2
    end
    local width = reaper.GetMediaTrackInfo_Value(track, "D_WIDTH")
    local db = 20 * math.log(math.max(reaper.GetMediaTrackInfo_Value(track, "D_VOL"), 1e-6), 10)
    if track ~= self.pan_track then
      self.pan_track, self.pan_was, self.pan_t, self.db_was, self.db_from, self.db_t = track, pan, nil, db, db, nil
      self.width_was, self.width_t = width, nil
    else
      if math.abs(pan - self.pan_was) > 0.001 then self.pan_was, self.pan_t = pan, now end
      if math.abs(width - self.width_was) > 0.001 then self.width_was, self.width_t = width, now end
      if math.abs(db - self.db_was) > 0.01 then   -- a new move starts from where it was left
        if not self.db_t or now - self.db_t >= PAN_HOLD then self.db_from = self.db_was end
        self.db_was, self.db_t = db, now
      end
    end
  end
  self.pan = self.pan_t and now - self.pan_t < PAN_HOLD and self.pan_was or nil

  -- Zooming the arrange view, from where the zoom started. Switching projects isn't zooming.
  local zoom, proj = reaper.GetHZoomLevel(), reaper.EnumProjects(-1)
  if proj ~= self.zoom_proj then self.zoom_proj, self.zoom_was, self.zoom_t = proj, zoom, nil end
  if math.abs(zoom / self.zoom_was - 1) > 1e-3 then
    if not self.zoom_t or now - self.zoom_t >= PAN_HOLD then self.zoom_from = self.zoom_was end
    self.zoom_was, self.zoom_t = zoom, now
  end
  self.zoom = self.zoom_t and now - self.zoom_t < PAN_HOLD and math.log(zoom / self.zoom_from, 2) or nil

  -- Muting, soloing and flipping polarity, on any track. Adding or removing tracks isn't.
  if now >= (self.scan_t or 0) then
    self.scan_t = now + 0.1
    local n, muted, soloed, phase = reaper.CountTracks(0), 0, 0, {}
    for k = 0, n - 1 do
      local tr = reaper.GetTrack(0, k)
      if reaper.GetMediaTrackInfo_Value(tr, "B_MUTE") == 1 then muted = muted + 1 end
      if reaper.GetMediaTrackInfo_Value(tr, "I_SOLO") > 0 then soloed = soloed + 1 end
      phase[k + 1] = reaper.GetMediaTrackInfo_Value(tr, "B_PHASE") == 1 and "1" or "0"
    end
    phase = table.concat(phase)
    if n == self.tracks and proj == self.tracks_proj then
      e.muted = muted > self.muted or nil
      e.soloed = soloed > self.soloed or nil
      e.phased = phase ~= self.phase or nil
    end
    self.tracks, self.tracks_proj, self.muted, self.soloed, self.phase = n, proj, muted, soloed, phase
  end

  -- Turning an FX parameter. Touching another one isn't, until it moves.
  local param, value = touched_param(self.play & 1 == 1)
  if param and param == self.param and math.abs(value - self.param_was) > 1e-4 then
    self.knob_up, self.knob_t = value > self.param_was, now
  end
  if param then self.param, self.param_was = param, value end
  self.knob = self.knob_t and now - self.knob_t < KNOB_HOLD and {value = self.param_was, up = self.knob_up} or nil
  self.width = self.width_t and now - self.width_t < PAN_HOLD and self.width_was or nil
  self.fader = self.db_t and now - self.db_t < PAN_HOLD and self.db_was - self.db_from or nil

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
