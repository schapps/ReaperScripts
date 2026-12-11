-- @noindex
-- Shared helpers for the Rolling Recorder scripts: finding the JSFX, reading
-- its status through gmem, and asking it to insert audio into the project.
-- dofile() this; it returns the RR table.

local RR = {}

RR.GMEM_NAME = "RollingRecorder"
RR.FX_FILE   = "Rolling Recorder.jsfx"   -- matched against fx_ident
RR.FX_NAME   = "Rolling Recorder"        -- fallback: matched against the FX name
RR.FX_ADD    = "JS: Rolling Recorder"

-- gmem slots, mirrored from the JSFX @init
RR.G = {
  EXPORT = 0, EXPORT_TYPE = 1, TRACK = 2, SECS_REQ = 3, WRITEHEAD = 4,
  HEARTBEAT = 5, REG_START = 6, REG_LEN = 7, PV_ON = 10, PV_START = 11,
  PV_POS = 12, PAUSE = 13, CLEAR = 14, STATE = 15, SECS = 16, NCH = 17,
  SRATE = 18, FRAMES = 19, TOTAL = 20, MAXSECS = 21, EXPORT_DONE = 22,
  DISP_BINS = 23, ALLOC_ID = 24, SPEC_ON = 25, DET_BINS = 26, DISP = 64,
}
RR.MAX_CH = 8
-- Per-bin frequency colors follow the peaks (see G_FREQ in the JSFX)
function RR.freq_base(bins) return RR.G.DISP + (RR.MAX_CH + 1) * bins end
function RR.tonal_base(bins) return RR.G.DISP + (RR.MAX_CH + 1) * bins * 2 end
-- Detail peaks for zoomed views: lane l, bin b at det_base(bins) + l * DET_MAX + b
RR.DET_MAX = 32768
function RR.det_base(bins) return RR.G.DISP + (RR.MAX_CH + 1) * bins * 3 end

-- JSFX slider indices (0-based param index)
RR.P_LENGTH, RR.P_CHANNELS, RR.P_SILENCE, RR.P_HOLD = 0, 1, 2, 3

RR.STATE_RECORDING, RR.STATE_PAUSED, RR.STATE_SILENCE, RR.STATE_BUSY = 0, 1, 2, 3

reaper.gmem_attach(RR.GMEM_NAME)
local G = RR.G
local gr, gw = reaper.gmem_read, reaper.gmem_write

function RR.check_dependencies(title)
  local missing = {}
  if not reaper.APIExists("JS_Window_Show") then missing[#missing + 1] = "js_ReaScriptAPI" end
  if not reaper.APIExists("BR_GetMouseCursorContext") then missing[#missing + 1] = "SWS Extension" end
  if #missing > 0 then
    reaper.MB(title .. " needs " .. table.concat(missing, " and ") ..
      ".\n\nInstall them via Extensions > ReaPack > Browse packages (js_ReaScriptAPI) and sws-extension.org (SWS).",
      "Missing Dependency", 0)
    return false
  end
  return true
end

local MONITOR = 0x1000000

local function is_recorder(track, fx)
  local ok, ident = reaper.TrackFX_GetNamedConfigParm(track, fx, "fx_ident")
  if ok and ident:find(RR.FX_FILE, 1, true) then return true end
  local _, name = reaper.TrackFX_GetFXName(track, fx, "")
  return name:find(RR.FX_NAME, 1, true) ~= nil
end

-- Every Rolling Recorder instance in the current project plus the monitor
-- chain, best candidate first (monitor, then master, then tracks).
function RR.find_instances()
  local list = {}
  local function scan(track, count, base, kind, prio)
    for i = 0, count - 1 do
      local fx = base + i
      if is_recorder(track, fx) then
        list[#list + 1] = {
          track = track, fx = fx, kind = kind, prio = prio,
          enabled = not reaper.TrackFX_GetOffline(track, fx),
        }
      end
    end
  end
  local master = reaper.GetMasterTrack(0)
  scan(master, reaper.TrackFX_GetRecCount(master), MONITOR, "monitor", 1)
  scan(master, reaper.TrackFX_GetCount(master), 0, "master", 2)
  for t = 0, reaper.CountTracks(0) - 1 do
    local tr = reaper.GetTrack(0, t)
    scan(tr, reaper.TrackFX_GetCount(tr), 0, "track", 3)
  end
  table.sort(list, function(a, b) return a.prio < b.prio end)
  return list
end

-- The single active instance. All instances share one gmem namespace, so
-- if more than one is online, the extras are taken offline.
function RR.locate()
  local active
  for _, inst in ipairs(RR.find_instances()) do
    if inst.enabled then
      if active then
        reaper.TrackFX_SetOffline(inst.track, inst.fx, true)
      else
        active = inst
      end
    end
  end
  return active
end

function RR.add_to_monitor_fx()
  local master = reaper.GetMasterTrack(0)
  local idx = reaper.TrackFX_AddByName(master, RR.FX_ADD, true, -1)
  if idx < 0 then return nil end
  local fx = idx | MONITOR
  reaper.TrackFX_Show(master, fx, 2)
  return RR.locate()
end

function RR.get_param(inst, p)
  return (reaper.TrackFX_GetParam(inst.track, inst.fx, p))
end

function RR.set_param(inst, p, value)
  reaper.TrackFX_SetParam(inst.track, inst.fx, p, value)
end

-- export_buffer_to_project only works from @gfx, which only runs while the
-- JSFX window is open, so open it floating and hide it.
function RR.wake(inst)
  reaper.TrackFX_Show(inst.track, inst.fx, 3)
  local hwnd = reaper.TrackFX_GetFloatingWindow(inst.track, inst.fx)
  if hwnd then reaper.JS_Window_Show(hwnd, "HIDE") end
end

function RR.show_window(inst)
  reaper.TrackFX_Show(inst.track, inst.fx, 3)
  local hwnd = reaper.TrackFX_GetFloatingWindow(inst.track, inst.fx)
  if hwnd then reaper.JS_Window_Show(hwnd, "SHOW") end
end

function RR.same(a, b)
  return a ~= nil and b ~= nil and a.track == b.track and a.fx == b.fx
end

function RR.status()
  return {
    state     = gr(G.STATE),
    secs      = gr(G.SECS),
    max_secs  = gr(G.MAXSECS),
    nch       = math.floor(gr(G.NCH)),
    srate     = gr(G.SRATE),
    frames    = math.floor(gr(G.FRAMES)),
    total     = math.floor(gr(G.TOTAL)),
    heartbeat = gr(G.HEARTBEAT),
    paused    = gr(G.PAUSE) ~= 0,
    pv_pos    = gr(G.PV_POS),
    bins      = math.floor(gr(G.DISP_BINS)),
    det_bins  = math.floor(gr(G.DET_BINS)),
    alloc_id  = gr(G.ALLOC_ID),
  }
end

function RR.set_paused(on) gw(G.PAUSE, on and 1 or 0) end

function RR.preview(ring_frame)
  if ring_frame then
    gw(G.PV_START, ring_frame)
    gw(G.PV_ON, 1)
  else
    gw(G.PV_ON, 0)
  end
end

function RR.clear(inst)
  gw(G.CLEAR, 1)
  RR.wake(inst)
end

-- The GUI's selection, shared with the Insert Selection action through a
-- non-persistent ExtState. Stored as absolute frames (since the buffer was
-- cleared) plus the buffer's alloc id, so a stale selection can be detected.
local SEL_EXT, SEL_KEY = "SPS_RollingRecorder", "selection"

function RR.publish_selection(sel, alloc_id)
  local v = sel and string.format("%d,%d,%s", sel.a, sel.len, tostring(alloc_id)) or ""
  if v ~= RR._last_published then
    RR._last_published = v
    reaper.SetExtState(SEL_EXT, SEL_KEY, v, false)
  end
end

-- Returns ring start frame and length of the GUI's current selection, or nil
-- and a message. Trims off any part the record head has written over.
function RR.get_selection()
  local a, len, id = reaper.GetExtState(SEL_EXT, SEL_KEY):match("^(%-?%d+),(%d+),(.+)$")
  if not a then return nil, "Make a selection in the Rolling Recorder window first." end
  a, len = tonumber(a), tonumber(len)
  local st = RR.status()
  if tostring(st.alloc_id) ~= id or st.frames <= 0 then return nil, "The Rolling Recorder buffer was cleared." end
  local oldest = st.total - math.min(st.total, st.frames)
  if a + len <= oldest then return nil, "The selected audio has already been recorded over." end
  if a < oldest then len = a + len - oldest; a = oldest end
  return a - math.floor(a / st.frames) * st.frames, len
end

-- The most recent sound behind the record head, found the same way the
-- window's click-select does: walk back from the head through the
-- all-channel peak bins to the first one louder than the click-select
-- threshold, then on to a quiet stretch at least 50 ms long. Returns ring
-- start frame and length, or nil and a message.
function RR.find_last_sound()
  local st = RR.status()
  local F, bins = st.frames, st.bins
  if F <= 0 or bins <= 0 or st.total <= 0 then return nil, "The Rolling Recorder buffer is empty." end
  local db = tonumber(reaper.GetExtState(SEL_EXT, "click_db")) or -60
  local thresh = 10 ^ (db / 20)
  local base = G.DISP + RR.MAX_CH * bins
  local bin_frames = F / bins
  local hb = math.floor((st.total % F) / bin_frames)
  local avail = math.floor(math.min(st.total, F) / bin_frames) - 1  -- whole bins behind the head
  local function loud(j) return gr(base + (hb - j) % bins) > thresh end

  local j1 = 1
  while j1 <= avail and not loud(j1) do j1 = j1 + 1 end
  if j1 > avail then return nil, "No sound found in the Rolling Recorder buffer." end
  local gap = math.max(1, math.ceil(0.05 / (bin_frames / st.srate)))
  local j2, quiet, j = j1, 0, j1
  while j < avail do
    j = j + 1
    if loud(j) then j2, quiet = j, 0 else
      quiet = quiet + 1
      if quiet >= gap then break end
    end
  end
  local start = math.floor(((hb - j2) % bins) * bin_frames)
  return start, math.floor((j2 - j1 + 1) * bin_frames)
end

-- track, or a new track at the end of the project (selected) if track is nil.
function RR.track_or_new(track)
  if track then return track end
  reaper.Undo_BeginBlock()
  local idx = reaper.CountTracks(0)
  reaper.InsertTrackAtIndex(idx, true)
  track = reaper.GetTrack(0, idx)
  reaper.GetSetMediaTrackInfo_String(track, "P_NAME", "Rolling Recorder", true)
  reaper.SetOnlyTrackSelected(track)
  reaper.TrackList_AdjustWindows(false)
  reaper.Undo_EndBlock("Rolling Recorder: insert new track", -1)
  return track
end


local function ensure_channels(track, nch)
  local cur = reaper.GetMediaTrackInfo_Value(track, "I_NCHAN")
  if cur < nch then reaper.SetMediaTrackInfo_Value(track, "I_NCHAN", nch) end
end

-- kind: "playthrough" | "seconds" (a = seconds) | "region" (a = ring start
-- frame, b = length in frames). Inserts at the edit cursor on track; for
-- "region", a nil track means a new track. Returns true, or false and a message.
function RR.export(track, kind, a, b)
  if not track and kind ~= "region" then return false, "Select a track to insert on." end
  local inst = RR.locate()
  if not inst then return false, "The Rolling Recorder JSFX isn't running. Add it to the Monitor FX chain." end
  track = RR.track_or_new(track)
  if kind == "playthrough" then
    gw(G.EXPORT_TYPE, 1)
  elseif kind == "seconds" then
    gw(G.SECS_REQ, a)
    gw(G.EXPORT_TYPE, 2)
  else
    gw(G.REG_START, a)
    gw(G.REG_LEN, b)
    gw(G.EXPORT_TYPE, 3)
  end
  ensure_channels(track, math.max(2, math.floor(gr(G.NCH))))
  gw(G.TRACK, reaper.GetMediaTrackInfo_Value(track, "IP_TRACKNUMBER"))
  gw(G.EXPORT, 1)
  RR.wake(inst)
  return true
end

return RR
