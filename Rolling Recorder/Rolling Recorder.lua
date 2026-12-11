-- @description Rolling Recorder
-- @author Stephen Schappler
-- @version 1.11
-- @about
--   Always-on rolling recorder: a JSFX on the Monitor FX chain keeps the last
--   N seconds of audio, and this window shows it with a sweeping record head so you can drag
--   any part of it into the project. Based on BirdBird's Global Sampler.
--
--   - Buffer length and channel count (2/4/6/8) are configurable.
--   - Optionally pauses recording during digital silence, so the buffer
--     only holds audio you actually played.
--
--   Setup: add "JS: Rolling Recorder" to the Monitor FX chain (the window
--   offers to do it). Requires Schapps ReaImGUI Theme, js_ReaScriptAPI and SWS.
-- @link https://www.stephenschappler.com
-- @provides
--   [effect] Rolling Recorder.jsfx
--   [nomain] Lib/RollingRecorderCore.lua
--   [main] Rolling Recorder - Insert Last Playthrough.lua
--   [main] Rolling Recorder - Insert Last X Seconds.lua
--   [main] Rolling Recorder - Insert Selection at Edit Cursor.lua
--   [main] Rolling Recorder - Insert Last Sound.lua
-- @changelog
--   12/10/26 v1.11 - Add Insert Last Sound action: inserts the most recent sound before the record head at the edit cursor.
--   12/10/26 v1.10 - Open settings from the right-click menu; add Minimal display mode (hides the top bar).
--   12/03/26 v1.09 - Add Rainbow, Bubbles, Embers, Confetti, Notes, Stars and Petals record head effects, and an option for particles to react to audio.
--   12/03/26 v1.08 - Waveform time zoom (mouse wheel) and scroll; waveform height moves to Ctrl/Cmd+wheel. Fix crash after switching projects.
--   12/03/26 v1.07 - Add Hearts, Snowflakes and Shapes record head effects.
--   12/03/26 v1.06 - Spectral waveform matches REAPER's spectral peaks: dominant-frequency color, tint fades in for tonal sounds; add tint threshold setting.
--   12/03/26 v1.05 - Add Spectral waveform option: colors the waveform by frequency content.
--   12/02/26 v1.04 - Add Insert Selection at Edit Cursor action; dragging below the last track makes a new track.
--   12/02/26 v1.03 - Add Normalize waveform display option.
--   12/02/26 v1.02 - Add optional record head effects (Trail, Glow, Pulse, Sparkles) in settings.
--   12/02/26 v1.01 - Fix window popping out of its dock when a window set is loaded.
--   12/01/26 v1.0 - Initial release: configurable buffer length and channel
--                   count, pause on silence, fixed waveform view with a sweeping record head,
--                   click a sound to select it, customizable colors.

local script_path = ({reaper.get_action_context()})[2]
local script_dir  = script_path:match("^(.*[/\\])")

local imgui_check = script_dir .. "../Common/ReaImGuiCheck.lua"
if not reaper.file_exists(imgui_check) then
  reaper.MB("This script requires the latest \"Schapps ReaImGUI Theme\" package.\n\nInstall or update it via Extensions > ReaPack > Browse packages.", "Missing Dependency", 0)
  return
end
local ImGui = dofile(imgui_check)("0.10")
if not ImGui then return end
local theme = dofile(script_dir .. "../Common/ReaImGuiTheme.lua")

local RR = dofile(script_dir .. "Lib/RollingRecorderCore.lua")
if not RR.check_dependencies("Rolling Recorder") then return end

-- ============================================================
-- Settings (view-only; recording settings live in the JSFX sliders)
-- ============================================================
local EXT = "SPS_RollingRecorder"
local function get_ext(key, default)
  local v = reaper.GetExtState(EXT, key)
  if v == "" then return default end
  return tonumber(v) or default
end
local function set_ext(key, v) reaper.SetExtState(EXT, key, tostring(v), true) end

local zoom  = get_ext("zoom", 1)
local normalize_wave = get_ext("normalize", 0) == 1
local norm_gain, norm_t = 1, nil
local spectral = get_ext("spectral", 0) == 1
local spec_thresh = get_ext("spec_tonal", 0.75)
local split = get_ext("split", 0) == 1
local click_db = get_ext("click_db", -60)
local HEAD_FX = {"None", "Trail", "Glow", "Pulse", "Sparkles", "Hearts", "Snowflakes", "Shapes", "Rainbow",
  "Bubbles", "Embers", "Confetti", "Notes", "Stars", "Petals"}
local head_fx = math.max(1, math.min(#HEAD_FX, math.floor(get_ext("head_fx", 1))))
local head_fx_size = get_ext("head_fx_size", 40)
local head_fx_react = get_ext("head_fx_react", 0) == 1
local minimal = get_ext("minimal", 0) == 1
local PARTICLE_KINDS  -- the particle effects, defined with their drawing code below

-- Canvas colors (0xRRGGBBAA). Waveform and selection default to the shared
-- theme's accent colors until the user picks their own.
local COLORS = {
  {key = "col_bg",   label = "Background",  default = function() return 0x1A1A1AFF end},
  {key = "col_head", label = "Record head", default = function() return 0xE05555FF end},
  {key = "col_wave", label = "Waveform",    default = function() return theme.GetAccentColor() end},
  {key = "col_sel",  label = "Selection",   default = function()
    return (theme.GetSecondaryAccentColor() & 0xFFFFFF00) | 0x40 end, alpha = true},
}
local custom_colors = {}
for _, c in ipairs(COLORS) do
  local v = reaper.GetExtState(EXT, c.key)
  custom_colors[c.key] = v ~= "" and math.tointeger(tonumber(v)) or nil
end
-- Solid colors are always drawn opaque.
local function normalize(c, v)
  if not c.alpha then v = (v & 0xFFFFFF00) | 0xFF end
  return v
end
local function color(key)
  for _, c in ipairs(COLORS) do
    if c.key == key then return custom_colors[key] and normalize(c, custom_colors[key]) or c.default() end
  end
end

-- Blend RGB from a to b by t (0..1), keeping a's alpha.
local function mix(a, b, t)
  local function ch(shift)
    local x, y = (a >> shift) & 0xFF, (b >> shift) & 0xFF
    return math.floor(x + (y - x) * t + 0.5) << shift
  end
  return ch(24) | ch(16) | ch(8) | (a & 0xFF)
end

-- Lighten (amount > 0) or darken (< 0) a color's RGB, keeping its alpha.
local function shade(col, amount)
  local function ch(shift)
    local v = (col >> shift) & 0xFF
    return math.max(0, math.min(255, math.floor(v + amount + 0.5))) << shift
  end
  return ch(24) | ch(16) | ch(8) | (col & 0xFF)
end
local dock_id = get_ext("dock", 0)

-- ============================================================
-- State
-- ============================================================
local TITLE = "Rolling Recorder"
local ctx = ImGui.CreateContext(TITLE)
local WIN_FLAGS = ImGui.WindowFlags_NoCollapse
  | ImGui.WindowFlags_NoScrollbar | ImGui.WindowFlags_NoScrollWithMouse

local inst, next_locate = nil, 0
local alive, last_heartbeat, heartbeat_time = false, -1, 0
local sel            -- {a = absolute start frame, len = frames}
local drag           -- {mode = "select"|"move"|"preview", anchor, x0, y0}
local last_alloc_id
local len_edit       -- in-progress text of the length field
local status_msg, status_until = nil, 0
local open_settings  -- set by the right-click menu: open the settings popup at window level

local function flash(msg)
  status_msg, status_until = msg, reaper.time_precise() + 4
end

local function fmt_time(s)
  if s >= 60 then return string.format("%d:%02d", math.floor(s / 60), math.floor(s % 60)) end
  if s >= 10 then return string.format("%.0fs", s) end
  return string.format("%.1fs", s)
end

local function wmod(n, m) return n - math.floor(n / m) * m end

-- Insert ring region [ring_start, +len) on track at the edit cursor,
-- keeping the arrange view where it is.
local function insert_region(track, ring_start, len)
  local v0, v1 = reaper.GetSet_ArrangeView2(0, false, 0, 0)
  local ok, err = RR.export(track, "region", ring_start, len)
  reaper.GetSet_ArrangeView2(0, true, 0, 0, v0, v1)
  if not ok then flash(err) end
end

local function insert_kind(kind, a)
  local ok, err = RR.export(reaper.GetSelectedTrack(0, 0), kind, a)
  if not ok then flash(err) end
end

local function ask_seconds()
  local ok, s = reaper.GetUserInputs("Insert Last X Seconds", 1, "Seconds", get_ext("last_secs", 10))
  local n = ok and tonumber(s)
  if n and n > 0 then
    set_ext("last_secs", n)
    insert_kind("seconds", n)
  end
end

-- ============================================================
-- Toolbar
-- ============================================================
local STATE_LABEL = {
  [RR.STATE_RECORDING] = {"REC", 0xE05555FF},
  [RR.STATE_PAUSED]    = {"PAUSED", 0xD0A040FF},
  [RR.STATE_SILENCE]   = {"SILENCE", 0x8A8A8AFF},
  [RR.STATE_BUSY]      = {"BUSY", 0x8A8A8AFF},
}

local function tooltip(text)
  if ImGui.IsItemHovered(ctx, ImGui.HoveredFlags_DelayShort) then ImGui.SetTooltip(ctx, text) end
end

local HELP_LINES = {
  "Click a sound: select it (up to the silence on each side)",
  "Drag on the waveform: select",
  "Drag a selection onto a track: insert it there",
  "Drag a selection below the last track: insert it on a new track",
  "Click a selection: clear it",
  "Alt+click and hold: preview from that point",
  "Mouse wheel: zoom in time around the mouse",
  "Shift+wheel or middle-drag: scroll (double middle-click: zoom out)",
  "Ctrl/Cmd+wheel: waveform height",
  "Right-click: insert menu",
}

local function section(label)
  ImGui.Spacing(ctx)
  ImGui.TextDisabled(ctx, label)
  ImGui.Separator(ctx)
end

local function draw_settings_popup(st)
  if not ImGui.BeginPopup(ctx, "settings") then return end
  local W = 160

  section("Recording")
  ImGui.BeginDisabled(ctx, not inst)
  ImGui.SetNextItemWidth(ctx, W)
  local req_len = inst and RR.get_param(inst, RR.P_LENGTH) or 60
  local changed, txt = ImGui.InputText(ctx, "Length (seconds)", len_edit or string.format("%d", req_len),
    ImGui.InputTextFlags_CharsDecimal)
  if changed then len_edit = txt end
  if ImGui.IsItemDeactivated(ctx) then
    local n = tonumber(len_edit or "")
    if n and inst then RR.set_param(inst, RR.P_LENGTH, math.max(1, math.min(600, math.floor(n + 0.5)))) end
    len_edit = nil
  end
  tooltip(string.format("Buffer length in seconds (1-600). Changing it clears the buffer.\nLongest that fits at %d channels: %s",
    st.nch, fmt_time(st.max_secs)))

  ImGui.SetNextItemWidth(ctx, W)
  local req_nch = inst and math.floor(RR.get_param(inst, RR.P_CHANNELS) + 0.5) or 2
  if ImGui.BeginCombo(ctx, "Channels", tostring(req_nch)) then
    for n = 2, RR.MAX_CH, 2 do
      if ImGui.Selectable(ctx, tostring(n), n == req_nch) and n ~= req_nch then
        RR.set_param(inst, RR.P_CHANNELS, n)
      end
    end
    ImGui.EndCombo(ctx)
  end
  tooltip("Number of input channels to record. Changing it clears the buffer.")

  local sil = inst and RR.get_param(inst, RR.P_SILENCE) >= 0.5
  local sc, sv = ImGui.Checkbox(ctx, "Pause on silence", sil or false)
  if sc and inst then RR.set_param(inst, RR.P_SILENCE, sv and 1 or 0) end
  tooltip("Stop recording during digital silence, so the buffer only holds audio.")

  ImGui.BeginDisabled(ctx, not sil)
  ImGui.SetNextItemWidth(ctx, W)
  local hold = inst and RR.get_param(inst, RR.P_HOLD) or 250
  local hc, hv = ImGui.SliderInt(ctx, "Silence hold (ms)", math.floor(hold), 10, 5000)
  if hc and inst then RR.set_param(inst, RR.P_HOLD, hv) end
  tooltip("How long the silence has to last before recording pauses.")
  ImGui.EndDisabled(ctx)
  ImGui.EndDisabled(ctx)

  section("Colors")
  local flags = ImGui.ColorEditFlags_NoInputs
  for _, c in ipairs(COLORS) do
    local label = c.label .. "##" .. c.key
    local cc, cv
    if c.alpha then
      cc, cv = ImGui.ColorEdit4(ctx, label, color(c.key),
        flags | ImGui.ColorEditFlags_AlphaBar | ImGui.ColorEditFlags_AlphaPreviewHalf)
    else
      -- ColorEdit3 works in 0xRRGGBB; we store 0xRRGGBBAA
      cc, cv = ImGui.ColorEdit3(ctx, label, color(c.key) >> 8, flags)
      if cc then cv = ((math.tointeger(cv) or math.floor(cv)) << 8) | 0xFF end
    end
    if cc then
      cv = math.tointeger(cv) or math.floor(cv)
      custom_colors[c.key] = cv
      set_ext(c.key, cv)
    end
    if custom_colors[c.key] then
      ImGui.SameLine(ctx)
      if ImGui.SmallButton(ctx, "Reset##" .. c.key) then
        custom_colors[c.key] = nil
        reaper.DeleteExtState(EXT, c.key, true)
      end
    end
  end

  section("View")
  local mc, mv = ImGui.Checkbox(ctx, "Minimal display mode", minimal)
  if mc then minimal = mv; set_ext("minimal", mv and 1 or 0) end
  tooltip("Hide the top status bar and show only the waveform.\nRight-click the waveform to open settings or pause recording.")
  ImGui.SetNextItemWidth(ctx, W)
  local tc, tv = ImGui.SliderInt(ctx, "Click-select silence (dB)", math.floor(click_db), -96, -20)
  if tc then click_db = tv; set_ext("click_db", tv) end
  tooltip("Clicking a sound selects it up to the nearest stretch quieter than this.")
  ImGui.SetNextItemWidth(ctx, W)
  local zc, zv = ImGui.SliderDouble(ctx, "Waveform zoom", zoom, 0.25, 16, "%.2fx", ImGui.SliderFlags_Logarithmic)
  if zc then zoom = zv; set_ext("zoom", zv) end
  local nc, nv = ImGui.Checkbox(ctx, "Normalize waveform", normalize_wave)
  if nc then normalize_wave = nv; set_ext("normalize", nv and 1 or 0) end
  tooltip("Scale the waveform so the loudest audio in the buffer fills the height,\nso quiet recordings are still easy to see. Waveform zoom applies on top.")
  local sc, sv = ImGui.Checkbox(ctx, "Spectral waveform", spectral)
  if sc then spectral = sv; set_ext("spectral", sv and 1 or 0) end
  tooltip("Color the waveform by frequency content, like REAPER's spectral peaks:\nblue and magenta for lows, red and yellow for low mids, green and cyan for highs.")
  ImGui.BeginDisabled(ctx, not spectral)
  ImGui.SetNextItemWidth(ctx, W)
  local stc, stv = ImGui.SliderDouble(ctx, "Spectral tint threshold", spec_thresh, 0.5, 0.95, "%.2f")
  if stc then spec_thresh = stv; set_ext("spec_tonal", stv) end
  tooltip("How tonal a sound must be to get tinted, as in REAPER's spectral peaks.\nNoisy or hissy sounds stay the waveform color; steady tones get full color.\nLower it to tint more, raise it to tint less. 0.75 is close to REAPER's default.")
  ImGui.EndDisabled(ctx)
  local c, v = ImGui.Checkbox(ctx, "Show channels separately", split)
  if c then split = v; set_ext("split", v and 1 or 0) end
  ImGui.SetNextItemWidth(ctx, W)
  if ImGui.BeginCombo(ctx, "Record head effect", HEAD_FX[head_fx]) then
    for i, name in ipairs(HEAD_FX) do
      if ImGui.Selectable(ctx, name, i == head_fx) then head_fx = i; set_ext("head_fx", i) end
    end
    ImGui.EndCombo(ctx)
  end
  tooltip("Trail: fades out behind the head. Glow: soft halo. Pulse: a glow that breathes.\nSparkles: twinkling particles drifting off behind the head.\nHearts: little hearts floating up. Snowflakes: flakes drifting down.\nShapes: colored triangles, circles, crosses and squares.\nRainbow: a wavy rainbow trail behind the head.\nBubbles: rising bubbles that pop. Embers: glowing sparks drifting up.\nConfetti: tumbling colored paper. Notes: music notes floating up.\nStars: spinning stars. Petals: pink petals drifting down.")
  ImGui.BeginDisabled(ctx, head_fx == 1)
  ImGui.SetNextItemWidth(ctx, W)
  local ec, ev = ImGui.SliderInt(ctx, "Effect size (px)", math.floor(head_fx_size), 5, 200)
  if ec then head_fx_size = ev; set_ext("head_fx_size", ev) end
  ImGui.EndDisabled(ctx)
  ImGui.BeginDisabled(ctx, not PARTICLE_KINDS[HEAD_FX[head_fx]])
  local rc, rv = ImGui.Checkbox(ctx, "Particles react to audio", head_fx_react)
  if rc then head_fx_react = rv; set_ext("head_fx_react", rv and 1 or 0) end
  ImGui.EndDisabled(ctx)
  tooltip("Particle effects follow the level at the record head: loud sounds\nthrow out bursts of bigger, faster particles, silence makes none.")

  section("Buffer")
  ImGui.BeginDisabled(ctx, not inst)
  if ImGui.MenuItem(ctx, "Clear buffer") then RR.clear(inst); sel = nil end
  if ImGui.MenuItem(ctx, "Show JSFX") then RR.show_window(inst) end
  ImGui.EndDisabled(ctx)

  section("Mouse")
  for _, line in ipairs(HELP_LINES) do ImGui.TextDisabled(ctx, line) end

  ImGui.EndPopup(ctx)
end

local function draw_toolbar(st)
  local enabled = inst ~= nil and alive
  local row_y = ImGui.GetCursorPosY(ctx)
  local frame_h = ImGui.GetFrameHeight(ctx)

  -- Status chip, centered on the row
  local lbl = enabled and STATE_LABEL[math.floor(st.state)] or {"OFFLINE", 0x8A8A8AFF}
  local _, text_h = ImGui.CalcTextSize(ctx, lbl[1])
  ImGui.SetCursorPosY(ctx, row_y + math.floor((frame_h - (text_h + 4)) / 2))
  theme.Chip(ctx, lbl[1], lbl[2], lbl[2])
  if enabled and st.state == RR.STATE_SILENCE then tooltip("Recording resumes when signal comes back.") end

  -- Buffer info (fixed slot after the chip so it doesn't shift with the chip's label)
  local chip_slot = ImGui.CalcTextSize(ctx, "SILENCE") + 10
  if enabled then
    ImGui.SameLine(ctx, chip_slot + ImGui.GetStyleVar(ctx, ImGui.StyleVar_WindowPadding) + 8)
    ImGui.SetCursorPosY(ctx, row_y)
    ImGui.AlignTextToFramePadding(ctx)
    local filled = math.min(st.total, st.frames) / math.max(st.srate, 1)
    ImGui.TextDisabled(ctx, string.format("%.1f kHz  %d ch  %s / %s",
      st.srate / 1000, st.nch, fmt_time(filled), fmt_time(st.secs)))
    local req_len = inst and RR.get_param(inst, RR.P_LENGTH) or st.secs
    if req_len - st.secs > 0.5 then
      tooltip(string.format("Buffer limited to %s at %d channels.", fmt_time(st.secs), st.nch))
    end
  end

  -- Pause + settings, right-aligned
  local btn = theme.IconButtonSize(ctx)
  local gap = ImGui.GetStyleVar(ctx, ImGui.StyleVar_ItemSpacing)
  ImGui.SameLine(ctx)
  ImGui.SetCursorPos(ctx, ImGui.GetCursorPosX(ctx) + ImGui.GetContentRegionAvail(ctx) - (btn * 2 + gap), row_y)

  ImGui.BeginDisabled(ctx, not enabled)
  local icon = st.paused and theme.Icons.PLAY or theme.Icons.PAUSE
  if theme.IconButton(ctx, icon .. "##pause") then RR.set_paused(not st.paused) end
  tooltip(st.paused and "Resume recording" or "Pause recording")
  ImGui.EndDisabled(ctx)

  ImGui.SameLine(ctx)
  ImGui.SetCursorPosY(ctx, row_y) -- SameLine would use the chip's (centered, lower) y
  if theme.IconButton(ctx, theme.Icons.SETTINGS .. "##settings") then ImGui.OpenPopup(ctx, "settings") end
  tooltip("Settings")
end

-- ============================================================
-- Waveform canvas
-- ============================================================
local peaks = {}  -- [lane][bin] read from gmem each frame
local freqs = {}  -- [lane][bin] frequency color: 0 = none, else 1 + 0..1 low->high
local tonals = {}  -- [lane][bin] tonality 0..1 (white noise ~0.5, steady tones ~1)

-- Time zoom: the visible part of the ring, as fractions 0..1 of it
local view_lo, view_span = 0, 1
local pan              -- middle-drag pan in progress: {x, lo}

-- Detail peaks for zoomed views, cached per lane. Only the bins the record
-- head wrote since the last frame are read again.
local det = {lanes = {}}
local function update_detail(st, lanes)
  local DB, F, T = st.det_bins, st.frames, st.total
  if DB <= 0 then return nil end
  if det.alloc ~= st.alloc_id or det.DB ~= DB or det.F ~= F or T < (det.T or 0) then
    det = {lanes = {}, alloc = st.alloc_id, DB = DB, F = F, T = T}
  end
  local base = RR.det_base(st.bins)
  local full = T - det.T >= F
  local b_from, b_to = math.floor(wmod(det.T, F) * DB / F), math.floor(wmod(T, F) * DB / F)
  for _, c in ipairs(lanes) do
    local t = det.lanes[c]
    local b0 = base + c * RR.DET_MAX
    if not t or full then
      t = t or {}
      det.lanes[c] = t
      for b = 0, DB - 1 do t[b] = reaper.gmem_read(b0 + b) end
    elseif T > det.T then
      local b = b_from
      while true do
        t[b] = reaper.gmem_read(b0 + b)
        if b == b_to then break end
        b = (b + 1) % DB
      end
    end
  end
  det.T = T
  return det.lanes
end

local function read_lanes(dst, base, lanes, bins)
  for l = 1, #lanes do
    local t = dst[l] or {}
    dst[l] = t
    local b0 = base + lanes[l] * bins
    for b = 0, bins - 1 do t[b] = reaper.gmem_read(b0 + b) end
  end
end
local function read_peaks(lanes, bins)
  read_lanes(peaks, RR.G.DISP, lanes, bins)
  if spectral then
    read_lanes(freqs, RR.freq_base(bins), lanes, bins)
    read_lanes(tonals, RR.tonal_base(bins), lanes, bins)
  end
end

-- Spectral palette matching REAPER's default spectral peaks: a hue wheel on a
-- log frequency axis, cyan-blue at 14 Hz turning ~40 degrees per octave
-- (blue, magenta, red ~280 Hz, yellow, green, cyan ~8 kHz). Index 0..SPEC_N-1
-- spans the JSFX's F_LO..F_HI (14 Hz to 14.3 kHz, 10 octaves).
local SPEC_N = 256
local SPEC_OCTAVES = 10
local SPEC = {}
do
  local function hsv(h, s, v)
    local i = math.floor(h * 6)
    local f = h * 6 - i
    local p, q, t = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
    local r, g, b
    i = i % 6
    if i == 0 then r, g, b = v, t, p elseif i == 1 then r, g, b = q, v, p
    elseif i == 2 then r, g, b = p, v, t elseif i == 3 then r, g, b = p, q, v
    elseif i == 4 then r, g, b = t, p, v else r, g, b = v, p, q end
    local function c(x) return math.floor(x * 255 + 0.5) end
    return (c(r) << 24) | (c(g) << 16) | (c(b) << 8) | 0xFF
  end
  for i = 0, SPEC_N - 1 do
    local oct = i / (SPEC_N - 1) * SPEC_OCTAVES
    SPEC[i] = hsv(((185 + 40.3 * oct) % 360) / 360, 0.95, 1)
  end
end

-- Find the sound around ring bin `b`: walk the all-channel peak bins out to
-- the first stretch quieter than click_db (at least MIN_GAP_SECS long) on
-- each side, never crossing the record head's bin. Returns the bin offsets
-- (left <= 0 <= right) relative to b, or nil if b itself is silent.
local MIN_GAP_SECS = 0.05

local function find_sound(b, head_bin, bins, bin_secs)
  local base = RR.G.DISP + RR.MAX_CH * bins
  local thresh = 10 ^ (click_db / 20)
  local function loud(k) return reaper.gmem_read(base + (b + k) % bins) > thresh end
  if not loud(0) or b == head_bin then return nil end
  local gap = math.max(1, math.ceil(MIN_GAP_SECS / bin_secs))
  local function walk(dir)
    local last_loud, quiet, k = 0, 0, 0
    while math.abs(k) < bins - 1 do
      k = k + dir
      if (b + k) % bins == head_bin then break end
      if loud(k) then last_loud, quiet = k, 0 else
        quiet = quiet + 1
        if quiet >= gap then break end
      end
    end
    return last_loud
  end
  return walk(-1), walk(1)
end

-- Horizontal gradient from alpha a0 at xa to a1 at xb, in rgb (0xRRGGBB00).
-- Wraps around the canvas edges, since the record head does too.
local function hgrad(dl, x0, x1, y0, y1, xa, xb, rgb, a0, a1)
  local w = x1 - x0
  if xa > xb then xa, xb, a0, a1 = xb, xa, a1, a0 end
  local wrap = view_span >= 1 and w or 0  -- zoomed in, the canvas edges aren't the ring's
  for shift = -wrap, wrap, math.max(wrap, 1) do
    local l, r = xa + shift, xb + shift
    if r > x0 and l < x1 then
      local ca, cb = rgb | math.floor(a0 + 0.5), rgb | math.floor(a1 + 0.5)
      ImGui.DrawList_AddRectFilledMultiColor(dl, l, y0, r, y1, ca, cb, cb, ca)
    end
  end
end

-- Particle effects: particles live in canvas-relative pixels, so they survive resizes.
local particles, particle_t, particle_acc, particle_kind = {}, nil, 0, nil
local react_level = 0  -- smoothed 0..1 level at the head, for "react to audio"

-- Shapes mode: triangle, circle, cross, square, each with a fixed color
local SHAPE_COLORS = {0x1BA88DFF, 0xEB5A70FF, 0x5F83CCFF, 0xCB80BAFF}
local CONFETTI_COLORS = {0x1BA88D00, 0xEB5A7000, 0x5F83CC00, 0xCB80BA00, 0xF2C14E00, 0xF28C3A00}
local PETAL_COLORS = {0xF7B6C800, 0xF29BB400, 0xFAD1DC00, 0xE88AA600}
local EMBER_STOPS = {0xFFE27AFF, 0xFF8A20FF, 0xD0301AFF, 0x50140AFF}  -- young to old

local function draw_shape(dl, px, py, s, shape, c)
  local t = math.max(1, s * 0.32)
  if shape == 1 then
    ImGui.DrawList_AddTriangle(dl, px, py - s, px + s * 0.95, py + s * 0.7, px - s * 0.95, py + s * 0.7, c, t)
  elseif shape == 2 then
    ImGui.DrawList_AddCircle(dl, px, py, s * 0.85, c, 0, t)
  elseif shape == 3 then
    local d = s * 0.8
    ImGui.DrawList_AddLine(dl, px - d, py - d, px + d, py + d, c, t)
    ImGui.DrawList_AddLine(dl, px - d, py + d, px + d, py - d, c, t)
  else
    local d = s * 0.75
    ImGui.DrawList_AddRect(dl, px - d, py - d, px + d, py + d, c, 0, 0, t)
  end
end

local function draw_heart(dl, px, py, s, c)
  -- two lobes meeting at a notch, tapering to a point; s is the half-width
  local r, cy = s * 0.5, py - s * 0.25
  ImGui.DrawList_PathLineTo(dl, px, py + s)
  ImGui.DrawList_PathArcTo(dl, px - r, cy, r, math.pi * 0.75, math.pi * 2)
  ImGui.DrawList_PathArcTo(dl, px + r, cy, r, math.pi * 1.02, math.pi * 2.25)
  ImGui.DrawList_PathFillConcave(dl, c)
end

local function draw_snowflake(dl, px, py, s, rot, c)
  for k = 0, 5 do
    local a = rot + k * math.pi / 3
    local dx, dy = math.cos(a), math.sin(a)
    ImGui.DrawList_AddLine(dl, px, py, px + dx * s, py + dy * s, c)
    if s > 3 then  -- bigger flakes get little V branches on each arm
      local bx, by, b = px + dx * s * 0.55, py + dy * s * 0.55, s * 0.35
      for _, off in ipairs({0.6, -0.6}) do
        ImGui.DrawList_AddLine(dl, bx, by, bx + math.cos(a + off) * b, by + math.sin(a + off) * b, c)
      end
    end
  end
end

local function draw_star(dl, px, py, s, rot, c)
  for k = 0, 9 do
    local a = rot + k * math.pi / 5 - math.pi / 2
    local r = k % 2 == 0 and s or s * 0.45
    ImGui.DrawList_PathLineTo(dl, px + math.cos(a) * r, py + math.sin(a) * r)
  end
  ImGui.DrawList_PathFillConcave(dl, c)
end

-- Eighth note, or two beamed eighths when `pair`; s is the note head radius
local function draw_note(dl, px, py, s, pair, c)
  local t, stem = math.max(1, s * 0.35), s * 3.2
  local heads = pair and {px - s * 1.3, px + s * 1.3} or {px}
  for _, hx in ipairs(heads) do
    ImGui.DrawList_AddCircleFilled(dl, hx, py, s, c)
    ImGui.DrawList_AddLine(dl, hx + s * 0.85, py, hx + s * 0.85, py - stem, c, t)
  end
  local sx, ty = heads[1] + s * 0.85, py - stem
  if pair then
    ImGui.DrawList_AddLine(dl, sx, ty, heads[2] + s * 0.85, ty, c, t * 1.6)
  else
    ImGui.DrawList_AddBezierQuadratic(dl, sx, ty, sx + s * 1.4, ty + s * 0.8, sx + s * 0.9, ty + s * 2.2, c, t)
  end
end

-- Rotated rectangle: half-length hl along angle a, half-width hw across it
local function draw_rot_rect(dl, px, py, hl, hw, a, c)
  local ax, ay = math.cos(a), math.sin(a)
  local nx, ny = -ay, ax
  ImGui.DrawList_AddQuadFilled(dl,
    px + ax * hl + nx * hw, py + ay * hl + ny * hw, px + ax * hl - nx * hw, py + ay * hl - ny * hw,
    px - ax * hl - nx * hw, py - ay * hl - ny * hw, px - ax * hl + nx * hw, py - ay * hl + ny * hw, c)
end

-- Teardrop petal pointing along angle a; s is its half-length
local function draw_petal(dl, px, py, s, a, c)
  local ax, ay = math.cos(a), math.sin(a)
  local nx, ny = -ay, ax
  local bx, by = px - ax * s * 0.8, py - ay * s * 0.8
  ImGui.DrawList_PathLineTo(dl, px + ax * s, py + ay * s)
  ImGui.DrawList_PathBezierQuadraticCurveTo(dl, px + nx * s * 1.1 - ax * s * 0.3, py + ny * s * 1.1 - ay * s * 0.3, bx, by)
  ImGui.DrawList_PathBezierQuadraticCurveTo(dl, px - nx * s * 1.1 - ax * s * 0.3, py - ny * s * 1.1 - ay * s * 0.3, px + ax * s, py + ay * s)
  ImGui.DrawList_PathFillConvex(dl, c)
end

-- Each kind: rate (particles per second per 100px of canvas height), life/vy/r as
-- {min, random extra}, tint (lightens the record head color), and draw(dl, p, px, py, fade, rgb).
PARTICLE_KINDS = {
  Sparkles = {rate = 40, life = {0.5, 0.8}, vy = {-10, 20}, r = {0.8, 1.6}, tint = 70,
    draw = function(dl, p, px, py, fade, rgb)
      local twinkle = 0.55 + 0.45 * math.sin(p.age * 18 + p.ph)
      local a = math.floor(0xF0 * fade * twinkle)
      ImGui.DrawList_AddCircleFilled(dl, px, py, p.r, rgb | a)
      if p.r > 1.6 then  -- bigger ones get a little 4-point glint
        local l, ga = p.r * 3 * fade, a // 2
        ImGui.DrawList_AddLine(dl, px - l, py, px + l, py, rgb | ga)
        ImGui.DrawList_AddLine(dl, px, py - l, px, py + l, rgb | ga)
      end
    end},
  Hearts = {rate = 10, life = {0.9, 0.9}, vy = {-35, 20}, r = {3.5, 3.0}, tint = 30,
    draw = function(dl, p, px, py, fade, rgb)
      local pop = math.min(1, p.age / 0.15)  -- grow in quickly
      draw_heart(dl, px + math.sin(p.age * 5 + p.ph) * 3, py, p.r * pop, rgb | math.floor(0xE0 * fade))
    end},
  Snowflakes = {rate = 16, life = {1.0, 1.2}, vy = {10, 25}, r = {2.5, 4.0}, tint = 160,
    draw = function(dl, p, px, py, fade, rgb)
      draw_snowflake(dl, px + math.sin(p.age * 3 + p.ph) * 4, py, p.r, p.ph + p.age * p.spin, rgb | math.floor(0xE0 * fade))
    end},
  Shapes = {rate = 12, life = {0.9, 0.9}, vy = {-15, 30}, r = {3.5, 2.5}, tint = 0,
    draw = function(dl, p, px, py, fade)
      local pop = math.min(1, p.age / 0.15)
      local c = (SHAPE_COLORS[p.shape] & 0xFFFFFF00) | math.floor(0xF0 * fade)
      draw_shape(dl, px, py, p.r * pop, p.shape, c)
    end},
  Bubbles = {rate = 10, life = {0.9, 0.8}, vy = {-35, 15}, r = {2.5, 3.5}, tint = 110,
    draw = function(dl, p, px, py, fade, rgb)
      px = px + math.sin(p.age * 6 + p.ph) * 2.5
      local u = p.age / p.life
      if u > 0.85 then  -- pop: a quick ring that spreads and vanishes
        local q = (u - 0.85) / 0.15
        ImGui.DrawList_AddCircle(dl, px, py, p.r * (1 + q), rgb | math.floor(0xC0 * (1 - q)), 0, 1)
      else
        local pop = math.min(1, p.age / 0.15)
        ImGui.DrawList_AddCircle(dl, px, py, p.r * pop, rgb | 0xB0, 0, 1.2)
        ImGui.DrawList_AddCircleFilled(dl, px, py, p.r * pop, rgb | 0x18)
        ImGui.DrawList_AddCircleFilled(dl, px - p.r * 0.35, py - p.r * 0.35, math.max(0.7, p.r * 0.22) * pop, 0xFFFFFFC0)
      end
    end},
  Embers = {rate = 30, life = {0.6, 0.8}, vy = {-45, 25}, r = {0.8, 1.4}, tint = 0,
    draw = function(dl, p, px, py, fade)
      px = px + math.sin(p.age * 4 + p.ph) * 2
      local u = (p.age / p.life) * (#EMBER_STOPS - 1)
      local i = math.min(#EMBER_STOPS - 1, math.floor(u) + 1)
      local rgb = mix(EMBER_STOPS[i], EMBER_STOPS[i + 1], u - (i - 1)) & 0xFFFFFF00
      local flicker = 0.6 + 0.4 * math.sin(p.age * 25 + p.ph)
      local a = 0xF0 * math.min(1, fade * 1.5) * flicker
      ImGui.DrawList_AddCircleFilled(dl, px, py, p.r * 2.4, rgb | math.floor(a * 0.18))
      ImGui.DrawList_AddCircleFilled(dl, px, py, p.r, rgb | math.floor(a))
    end},
  Confetti = {rate = 14, life = {1.0, 0.8}, vy = {15, 30}, r = {3.0, 2.0}, tint = 0,
    draw = function(dl, p, px, py, fade)
      px = px + math.sin(p.age * 2.5 + p.ph) * 5
      local flip = math.cos(p.age * (7 + math.abs(p.spin) * 3) + p.ph)  -- tumbling end over end
      local c = CONFETTI_COLORS[p.ci % #CONFETTI_COLORS + 1] | math.floor(0xF0 * fade * (0.65 + 0.35 * math.abs(flip)))
      draw_rot_rect(dl, px, py, p.r, math.max(0.4, p.r * 0.55 * math.abs(flip)), p.ph + p.age * p.spin * 1.5, c)
    end},
  Notes = {rate = 8, life = {1.0, 0.8}, vy = {-35, 15}, r = {1.8, 1.2}, tint = 40,
    draw = function(dl, p, px, py, fade, rgb)
      local pop = math.min(1, p.age / 0.15)
      draw_note(dl, px + math.sin(p.age * 4 + p.ph) * 4, py, p.r * pop, p.shape > 3, rgb | math.floor(0xE0 * fade))
    end},
  Stars = {rate = 12, life = {0.8, 0.8}, vy = {-12, 24}, r = {2.5, 3.0}, tint = 90,
    draw = function(dl, p, px, py, fade, rgb)
      local grow = math.min(1, p.age / 0.12) * (0.4 + 0.6 * fade)  -- shrink as it fades
      draw_star(dl, px, py, p.r * grow, p.ph + p.age * p.spin * 1.5, rgb | math.floor(0xF0 * fade))
    end},
  Petals = {rate = 10, life = {1.1, 0.9}, vy = {12, 20}, r = {2.5, 2.0}, tint = 0,
    draw = function(dl, p, px, py, fade)
      px = px + math.sin(p.age * 2.2 + p.ph) * 6
      local c = PETAL_COLORS[p.ci % #PETAL_COLORS + 1] | math.floor(0xE8 * fade)
      draw_petal(dl, px, py, p.r, p.ph + math.sin(p.age * 2.2 + p.ph) * 0.8, c)
    end},
}

-- level: peak amplitude at the record head, or nil when not reacting to audio
local function draw_particles(kind_name, dl, x0, x1, y0, y1, hx, recording, col, size, level)
  local kind = PARTICLE_KINDS[kind_name]
  if particle_kind ~= kind_name then particles, particle_acc, particle_kind = {}, 0, kind_name end
  local w, h = x1 - x0, y1 - y0
  local now = reaper.time_precise()
  local dt = particle_t and math.min(0.1, now - particle_t) or 0
  particle_t = now

  -- Reacting: rate, size and speed follow the level (-48..0 dB); jumps up at once
  -- so hits throw out a burst, falls back over ~0.25 s
  local rate_k, big = 1, 1
  if level then
    local l = level > 0 and math.max(0, math.min(1, 1 + 20 * math.log(level, 10) / 48)) or 0
    react_level = l > react_level and l or react_level + (l - react_level) * math.min(1, dt * 4)
    rate_k, big = 3 * react_level * react_level, 0.7 + 0.7 * react_level
  end

  if recording then
    particle_acc = particle_acc + dt * kind.rate * rate_k * h / 100
    while particle_acc >= 1 and #particles < 400 do
      particle_acc = particle_acc - 1
      local life = kind.life[1] + math.random() * kind.life[2]
      particles[#particles + 1] = {
        x = hx - x0, y = math.random() * h, age = 0, life = life,
        vx = -size * big * (0.4 + math.random() * 0.8) / life,
        vy = (kind.vy[1] + math.random() * kind.vy[2]) * big,
        r = (kind.r[1] + math.random() * kind.r[2]) * big, ph = math.random() * 6.28,
        spin = (math.random() - 0.5) * 3, shape = math.random(4), ci = math.random(12),
      }
    end
    particle_acc = math.min(particle_acc, 1)
  end

  local rgb = shade(col, kind.tint) & 0xFFFFFF00
  local i = 1
  while i <= #particles do
    local p = particles[i]
    p.age = p.age + dt
    if p.age >= p.life then
      particles[i] = particles[#particles]; particles[#particles] = nil
    else
      p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
      local px, py = x0 + (view_span >= 1 and wmod(p.x, w) or p.x), y0 + p.y
      kind.draw(dl, p, px, py, 1 - p.age / p.life, rgb)
      i = i + 1
    end
  end
end

-- Rainbow mode: stacked color bands trailing behind the head, fading out with a gentle wave
local RAINBOW = {0xFF3B3000, 0xFF950000, 0xFFD60A00, 0x34C75900, 0x0A84FF00, 0xAF52DE00}

-- Rect from xa to xb with color ct on top and cb on bottom (0xRRGGBB00), alpha a0 at xa
-- to a1 at xb. Wraps around the canvas edges like hgrad.
local function hvgrad(dl, x0, x1, ya, yb, xa, xb, ct, cb, a0, a1)
  local w = x1 - x0
  local wrap = view_span >= 1 and w or 0
  local ia, ib = math.floor(a0 + 0.5), math.floor(a1 + 0.5)
  for shift = -wrap, wrap, math.max(wrap, 1) do
    local l, r = xa + shift, xb + shift
    if r > x0 and l < x1 then
      ImGui.DrawList_AddRectFilledMultiColor(dl, l, ya, r, yb, ct | ia, ct | ib, cb | ib, cb | ia)
    end
  end
end

local RAINBOW_BLEND = 0.6  -- share of each band spent blending into its neighbors

local function draw_rainbow(dl, x0, x1, y0, y1, hx, size, amt)
  local h, n = y1 - y0, #RAINBOW
  local band = h / n
  local amp = math.min(band * 0.35, 4)
  local half = band * RAINBOW_BLEND / 2  -- blend zone reaches this far each side of a boundary
  local t = reaper.time_precise()
  local cols = math.max(1, math.ceil(size / 4))
  local cw = size / cols
  for k = 0, cols - 1 do  -- column 0 touches the head
    local xl, xr = hx - (k + 1) * cw, hx - k * cw
    local a1 = 0x80 * amt * (1 - k / cols)
    local a0 = 0x80 * amt * (1 - (k + 1) / cols)
    local off = amp * math.sin(t * 6 - k * cw * 0.12)
    local y = y0
    for i = 1, n do
      local c = RAINBOW[i]
      if i < n then
        local edge = y0 + i * band + off
        hvgrad(dl, x0, x1, y, edge - half, xl, xr, c, c, a0, a1)
        hvgrad(dl, x0, x1, edge - half, edge + half, xl, xr, c, RAINBOW[i + 1], a0, a1)
        y = edge + half
      else
        hvgrad(dl, x0, x1, y, y1, xl, xr, c, c, a0, a1)
      end
    end
  end
end

local function draw_head_fx(dl, x0, x1, y0, y1, hx, recording, level)
  if head_fx == 1 then return end
  local rgb = color("col_head") & 0xFFFFFF00
  local size = head_fx_size
  local amt = recording and 1 or 0.35
  local name = HEAD_FX[head_fx]
  if PARTICLE_KINDS[name] then
    draw_particles(name, dl, x0, x1, y0, y1, hx, recording, color("col_head"), size, head_fx_react and level or nil)
  elseif name == "Rainbow" then
    draw_rainbow(dl, x0, x1, y0, y1, hx, size, amt)
  elseif name == "Trail" then
    hgrad(dl, x0, x1, y0, y1, hx - size, hx, rgb, 0, 0x50 * amt)
  else
    if name == "Pulse" then
      amt = amt * (0.55 + 0.45 * math.sin(reaper.time_precise() * 2 * math.pi * 0.8))
    end
    local half = size / 2
    -- two layers: a wide faint halo plus a tighter, brighter core
    hgrad(dl, x0, x1, y0, y1, hx - half, hx, rgb, 0, 0x30 * amt)
    hgrad(dl, x0, x1, y0, y1, hx, hx + half, rgb, 0x30 * amt, 0)
    hgrad(dl, x0, x1, y0, y1, hx - half / 4, hx, rgb, 0, 0x40 * amt)
    hgrad(dl, x0, x1, y0, y1, hx, hx + half / 4, rgb, 0x40 * amt, 0)
  end
end

local function draw_canvas(st)
  local dl = ImGui.GetWindowDrawList(ctx)
  local x0, y0 = ImGui.GetCursorScreenPos(ctx)
  local w, h = ImGui.GetContentRegionAvail(ctx)
  w, h = math.max(w, 50), math.max(h, 30)
  ImGui.InvisibleButton(ctx, "##wave", w, h, ImGui.ButtonFlags_MouseButtonLeft | ImGui.ButtonFlags_MouseButtonRight)
  local hovered, active = ImGui.IsItemHovered(ctx), ImGui.IsItemActive(ctx)
  local x1, y1 = x0 + w, y0 + h

  local bg = color("col_bg")
  ImGui.DrawList_AddRectFilled(dl, x0, y0, x1, y1, bg, 3)
  ImGui.DrawList_AddRect(dl, x0, y0, x1, y1, shade(bg, 37), 3)

  if not inst or not alive then
    if ImGui.IsItemClicked(ctx, ImGui.MouseButton_Right) then open_settings = true end
    local msg = not inst and "Add the Rolling Recorder JSFX to the Monitor FX chain to start recording."
      or "The Rolling Recorder JSFX isn't processing audio (is the audio device running?)."
    local tw, th = ImGui.CalcTextSize(ctx, msg)
    ImGui.DrawList_AddText(dl, x0 + (w - tw) / 2, y0 + h / 2 - th - 6, 0xA0A0A0FF, msg)
    if not inst then
      local bw = 150
      ImGui.SetCursorScreenPos(ctx, x0 + (w - bw) / 2, y0 + h / 2 + 4)
      if theme.PrimaryButton(ctx, "Add to Monitor FX", bw) then
        if not RR.add_to_monitor_fx() then flash("Couldn't add \"" .. RR.FX_ADD .. "\". Is the JSFX installed?") end
        next_locate = 0
      end
    end
    return
  end

  local F, T, bins = st.frames, st.total, st.bins
  if F <= 0 or bins <= 0 then return end
  -- Fixed layout: the canvas is the ring buffer, left to right, and the
  -- record head sweeps across it. Audio left of the head is the newest,
  -- audio right of it the oldest. Selections are kept as absolute frame
  -- numbers (frames since the buffer was cleared) so they can tell when
  -- the head has overwritten them.
  local oldest = T - math.min(T, F)
  local head = T % F
  -- Time zoom shows ring fractions view_lo .. view_lo + view_span
  local min_span = math.min(1, w / (math.max(st.det_bins, bins) * 3))  -- ~3 px per detail bin
  view_span = math.max(min_span, math.min(1, view_span))
  view_lo = math.max(0, math.min(1 - view_span, view_lo))
  local lo, span = view_lo, view_span
  local function ring_at(x) return math.max(0, math.min(F - 1, (lo + (x - x0) / w * span) * F)) end
  local function abs_of_ring(r) return T - wmod(head - r, F) end  -- most recent frame stored at ring index r
  local function abs_at(x) return abs_of_ring(ring_at(x)) end
  local function x_of_ring(r) return x0 + (r / F - lo) / span * w end
  local head_x = x_of_ring(head)
  local function clamp_abs(a) return math.max(oldest, math.min(T, a)) end

  local wave_col = color("col_wave")
  local sel_col = color("col_sel")
  local sel_edge = (sel_col & 0xFFFFFF00) | 0xC0
  local bg_rgb = bg & 0xFFFFFF00
  local mx, my = ImGui.GetMousePos(ctx)
  local mods = ImGui.GetKeyMods(ctx)

  -- Trim (or drop) a selection the record head has written over
  if sel then
    if sel.a + sel.len <= oldest then sel = nil
    elseif sel.a < oldest then sel.len = sel.a + sel.len - oldest; sel.a = oldest end
  end

  ImGui.DrawList_PushClipRect(dl, x0 + 1, y0 + 1, x1 - 1, y1 - 1, true)

  -- Not-yet-recorded part of the buffer (only before the first full pass)
  if T < F and head_x < x1 then ImGui.DrawList_AddRectFilled(dl, math.max(x0, head_x), y0, x1, y1, shade(bg, -6)) end

  -- Waveform
  local lanes = {}
  if split then for c = 0, st.nch - 1 do lanes[#lanes + 1] = c end else lanes[1] = RR.MAX_CH end
  read_peaks(lanes, bins)

  -- Normalize: scale so the loudest recorded peak fills the lane. Gets
  -- smaller instantly (no clipping) and grows back gradually, so the view
  -- doesn't jump when a loud sound is overwritten.
  local gain = zoom
  if normalize_wave then
    local m = 0
    local last_bin = T < F and math.floor(head / F * bins) or bins - 1
    for l = 1, #lanes do
      local t = peaks[l]
      for b = 0, last_bin do if t[b] > m then m = t[b] end end
    end
    local target = m > 0.001 and 0.95 / m or 1  -- ignore anything below -60 dB
    local now = reaper.time_precise()
    local dt = norm_t and math.min(0.1, now - norm_t) or 1
    norm_t = now
    if target < norm_gain then norm_gain = target
    else norm_gain = norm_gain + (target - norm_gain) * math.min(1, dt * 2) end
    gain = zoom * norm_gain
  end
  local lane_h = h / #lanes
  -- Zoomed in past one display bin per pixel: draw from the detail peaks
  local dlanes = span * bins / w < 1 and update_detail(st, lanes)
  local N = dlanes and st.det_bins or bins
  local last_px = math.floor(w - 1)
  if T < F then last_px = math.min(last_px, math.floor(head_x - x0)) end
  for l = 1, #lanes do
    local t = dlanes and dlanes[lanes[l]] or peaks[l]
    local fq = spectral and freqs[l]
    local tn = spectral and tonals[l]
    local cy = y0 + (l - 0.5) * lane_h
    local half = lane_h / 2 - 2
    ImGui.DrawList_AddLine(dl, x0, cy, x1, cy, shade(bg, 20))
    for i = 0, last_px do
      local b0 = math.floor((lo + i / w * span) * N)
      local b1 = math.max(b0, math.ceil((lo + (i + 1) / w * span) * N) - 1)
      local p, pb = 0, b0 % N
      for bk = b0, math.min(b1, N - 1) do
        local v = t[bk]
        if v > p then p, pb = v, bk end
      end
      if dlanes then pb = math.floor(pb * bins / N) end  -- spectral data is per display bin
      local hh = math.min(1, p * gain) * half
      if hh >= 0.5 then
        local col = wave_col
        if fq then
          -- Color of the loudest bin under this pixel
          local f = fq[pb]
          if f >= 1 then
            -- Tint fades in above the threshold, on the curve measured from REAPER
            local a = math.max(0, math.min(1, (tn[pb] - spec_thresh) / (1 - spec_thresh))) ^ 1.2
            if a >= 1 then col = SPEC[math.floor((f - 1) * (SPEC_N - 1) + 0.5)]
            elseif a > 0 then col = mix(wave_col, SPEC[math.floor((f - 1) * (SPEC_N - 1) + 0.5)], a) end
          end
        end
        ImGui.DrawList_AddLine(dl, x0 + i + 0.5, cy - hh, x0 + i + 0.5, cy + hh, col)
      end
    end
    if split and l > 1 then
      ImGui.DrawList_AddLine(dl, x0, y0 + (l - 1) * lane_h, x1, y0 + (l - 1) * lane_h, shade(bg, 25))
    end
  end

  -- Fade just ahead of the head: the oldest audio, next to be overwritten
  if T >= F then
    local fade_w = math.min(60, w * 0.1)
    ImGui.DrawList_AddRectFilledMultiColor(dl, head_x, y0, head_x + fade_w, y1,
      bg_rgb | 0xC0, bg_rgb, bg_rgb, bg_rgb | 0xC0)
  end

  -- Level at the head (peak of the last ~60 ms, all channels) for "react to audio"
  local head_level
  if head_fx_react then
    local hb, base = math.floor(head / F * bins), RR.G.DISP + RR.MAX_CH * bins
    local n = math.max(1, math.ceil(0.06 * st.srate * bins / F))
    head_level = 0
    for k = 0, math.min(n, bins - 1) do
      head_level = math.max(head_level, reaper.gmem_read(base + (hb - k) % bins))
    end
  end
  draw_head_fx(dl, x0, x1, y0, y1, head_x, st.state == RR.STATE_RECORDING, head_level)

  -- Selection (may wrap past the right edge back to the left)
  if sel then
    local r0 = wmod(sel.a, F)
    local r1 = r0 + sel.len
    local function sel_rect(a, b)
      local sx0, sx1 = x_of_ring(a), x_of_ring(b)
      ImGui.DrawList_AddRectFilled(dl, sx0, y0, sx1, y1, sel_col)
    end
    if r1 <= F then sel_rect(r0, r1) else sel_rect(r0, F); sel_rect(0, r1 - F) end
    local ex0, ex1 = x_of_ring(r0), x_of_ring(wmod(r1, F))
    ImGui.DrawList_AddLine(dl, ex0, y0, ex0, y1, sel_edge)
    ImGui.DrawList_AddLine(dl, ex1, y0, ex1, y1, sel_edge)
  end

  -- Preview playhead
  if st.pv_pos >= 0 then
    local px = x_of_ring(st.pv_pos)
    ImGui.DrawList_AddLine(dl, px, y0, px, y1, 0xFFFFFFCC, 1.5)
  end

  -- Zoomed in: a thin strip along the bottom shows where the view is in the buffer
  if span < 1 then
    local sy = y1 - 4
    ImGui.DrawList_AddRectFilled(dl, x0, sy, x1, y1, shade(bg, 15))
    ImGui.DrawList_AddRectFilled(dl, x0 + lo * w, sy, x0 + (lo + span) * w, y1, shade(bg, 70))
    local hx = x0 + head / F * w
    ImGui.DrawList_AddLine(dl, hx, sy, hx, y1, color("col_head"), 2)
  end

  ImGui.DrawList_PopClipRect(dl)

  -- Record head
  if head_x >= x0 and head_x <= x1 then ImGui.DrawList_AddLine(dl, head_x, y0, head_x, y1, st.state == RR.STATE_RECORDING and color("col_head") or ((color("col_head") & 0xFFFFFF00) | 0x60), 2) end

  -- ---------------- Mouse ----------------
  local mouse_abs = abs_at(mx)
  local in_sel = sel and hovered and mouse_abs >= sel.a and mouse_abs <= sel.a + sel.len

  if ImGui.IsItemActivated(ctx) and ImGui.IsMouseDown(ctx, ImGui.MouseButton_Left) then
    if mods & ImGui.Mod_Alt ~= 0 then
      drag = {mode = "preview"}
      RR.preview(wmod(clamp_abs(mouse_abs), F))
    elseif in_sel then
      drag = {mode = "move", x0 = mx, y0 = my, t0 = reaper.time_precise()}
    else
      drag = {mode = "select", anchor = clamp_abs(mouse_abs), anchor_left = mx < head_x, x0 = mx}
      sel = nil
    end
  end

  if drag and active then
    if drag.mode == "select" then
      -- Don't let a selection cross the record head: on one side is the
      -- newest audio, on the other the oldest, so they aren't continuous.
      local x = math.max(x0, math.min(x1, mx))
      if drag.anchor_left and x > head_x then x = head_x - 0.5
      elseif not drag.anchor_left and x < head_x then x = head_x + 0.5 end
      local a = clamp_abs(abs_at(x))
      local lo, hi = math.min(a, drag.anchor), math.max(a, drag.anchor)
      if (hi - lo) / F / span * w >= 2 then sel = {a = math.floor(lo), len = math.floor(hi - lo)} else sel = nil end
    elseif drag.mode == "move" then
      ImGui.SetMouseCursor(ctx, ImGui.MouseCursor_Hand)
      if not hovered then
        local window = reaper.BR_GetMouseCursorContext()
        if window == "arrange" then
          reaper.SetEditCurPos(reaper.SnapToGrid(0, reaper.BR_GetMouseCursorContext_Position()), false, false)
          local tr = reaper.BR_GetMouseCursorContext_Track()
          if tr then reaper.SetOnlyTrackSelected(tr) end
        end
      end
    end
  end

  if drag and ImGui.IsItemDeactivated(ctx) then
    if drag.mode == "preview" then
      RR.preview(nil)
    elseif drag.mode == "select" and not sel and math.abs(mx - drag.x0) < 3 then
      -- Plain click: select the sound under the mouse
      local bin_frames = F / bins
      local b = math.floor(ring_at(drag.x0) / bin_frames)
      local l, r = find_sound(b, math.floor(head / bin_frames), bins, bin_frames / st.srate)
      if l then
        local a0 = abs_of_ring(b * bin_frames) + l * bin_frames
        local a1 = abs_of_ring(b * bin_frames) + (r + 1) * bin_frames
        a0, a1 = clamp_abs(a0), clamp_abs(a1)
        if a1 > a0 then sel = {a = math.floor(a0), len = math.floor(a1 - a0)} end
      end
    elseif drag.mode == "move" then
      local moved = math.abs(mx - drag.x0) + math.abs(my - drag.y0)
      if moved < 4 then
        sel = nil
      elseif not hovered and sel then
        local window = reaper.BR_GetMouseCursorContext()
        local tr = reaper.BR_GetMouseCursorContext_Track()
        if window == "arrange" then
          -- Dropped on empty space below the tracks: insert_region makes a new one
          reaper.SetEditCurPos(reaper.SnapToGrid(0, reaper.BR_GetMouseCursorContext_Position()), false, false)
          if tr then reaper.SetOnlyTrackSelected(tr) end
          insert_region(tr, wmod(sel.a, F), sel.len)
        end
      end
    end
    drag = nil
  end

  if hovered and not drag then
    if mods & ImGui.Mod_Alt ~= 0 then
      ImGui.SetMouseCursor(ctx, ImGui.MouseCursor_Hand)
    elseif in_sel then
      ImGui.SetMouseCursor(ctx, ImGui.MouseCursor_ResizeAll)
    else
      ImGui.SetMouseCursor(ctx, ImGui.MouseCursor_TextInput)
    end
    local wheel, wheel_h = ImGui.GetMouseWheel(ctx)
    if wheel ~= 0 and mods & (ImGui.Mod_Ctrl | ImGui.Mod_Super) ~= 0 then
      -- Ctrl/Cmd+wheel: waveform height
      zoom = math.max(0.25, math.min(16, zoom * 1.15 ^ wheel))
      set_ext("zoom", zoom)
    elseif wheel ~= 0 and mods & ImGui.Mod_Shift ~= 0 then
      wheel_h = wheel_h + wheel
    elseif wheel ~= 0 then
      -- Wheel: time zoom, keeping the spot under the mouse in place
      local u = lo + (mx - x0) / w * span
      view_span = math.max(min_span, math.min(1, span * 1.25 ^ -wheel))
      view_lo = u - (mx - x0) / w * view_span
    end
    if wheel_h ~= 0 then view_lo = view_lo - wheel_h * span * 0.1 end
    if ImGui.IsMouseClicked(ctx, ImGui.MouseButton_Middle) then pan = {x = mx, lo = lo} end
    if ImGui.IsMouseDoubleClicked(ctx, ImGui.MouseButton_Middle) then view_lo, view_span, pan = 0, 1, nil end
  end
  -- Middle-drag: scroll
  if pan then
    if ImGui.IsMouseDown(ctx, ImGui.MouseButton_Middle) then
      view_lo = pan.lo - (mx - pan.x) / w * span
      ImGui.SetMouseCursor(ctx, ImGui.MouseCursor_ResizeEW)
    else
      pan = nil
    end
  end

  -- Right-click menu
  if ImGui.IsItemClicked(ctx, ImGui.MouseButton_Right) then ImGui.OpenPopup(ctx, "wave_menu") end
  if ImGui.BeginPopup(ctx, "wave_menu") then
    if ImGui.MenuItem(ctx, "Insert selection at edit cursor", nil, false, sel ~= nil) then
      insert_region(reaper.GetSelectedTrack(0, 0), wmod(sel.a, F), sel.len)
    end
    if ImGui.MenuItem(ctx, "Insert last playthrough at edit cursor") then insert_kind("playthrough") end
    if ImGui.MenuItem(ctx, "Insert last X seconds at edit cursor...") then ask_seconds() end
    ImGui.Separator(ctx)
    if ImGui.MenuItem(ctx, "Zoom to selection", nil, false, sel ~= nil) then
      view_span = math.min(1, sel.len / F * 1.2)
      view_lo = (wmod(sel.a, F) / F) - view_span * (1 / 12)
    end
    if ImGui.MenuItem(ctx, "Zoom out to whole buffer", nil, false, span < 1) then view_lo, view_span = 0, 1 end
    if ImGui.MenuItem(ctx, "Clear selection", nil, false, sel ~= nil) then sel = nil end
    ImGui.Separator(ctx)
    if ImGui.MenuItem(ctx, st.paused and "Resume recording" or "Pause recording") then RR.set_paused(not st.paused) end
    if ImGui.MenuItem(ctx, "Settings...") then open_settings = true end
    ImGui.EndPopup(ctx)
  end
end

-- ============================================================
-- Main loop
-- ============================================================
local function update_instance(now)
  -- A project switch or track deletion invalidates the cached track pointer: look again now
  if inst and not reaper.ValidatePtr2(0, inst.track, "MediaTrack*") then inst, next_locate = nil, 0 end
  if now >= next_locate then
    local found = RR.locate()
    -- New or re-enabled instance: open its window hidden so @gfx (exports) runs
    if found and not RR.same(found, inst) then RR.wake(found) end
    inst = found
    next_locate = now + 1
  end
  local st = RR.status()
  if st.heartbeat ~= last_heartbeat then
    last_heartbeat, heartbeat_time = st.heartbeat, now
  end
  alive = inst ~= nil and now - heartbeat_time < 1
  if st.alloc_id ~= last_alloc_id then
    last_alloc_id = st.alloc_id
    sel = nil
  end
  return st
end

local function publish(st) RR.publish_selection(sel, st.alloc_id) end

local function loop()
  local now = reaper.time_precise()
  local st = update_instance(now)

  local cc, vc = theme.Push(ctx)
  ImGui.SetNextWindowSize(ctx, 900, 220, ImGui.Cond_FirstUseEver)
  if dock_id ~= 0 then ImGui.SetNextWindowDockID(ctx, dock_id, ImGui.Cond_Once) end
  local visible, open = ImGui.Begin(ctx, TITLE, true, WIN_FLAGS)
  if visible then
    local d = ImGui.GetWindowDockID(ctx)
    if d ~= dock_id then dock_id = d; set_ext("dock", d) end

    if not minimal then draw_toolbar(st) end
    if status_msg and now < status_until then
      ImGui.TextColored(ctx, 0xE0A050FF, status_msg)
    end
    draw_canvas(st)
    -- Opened here, at window level, so the toolbar button and the right-click menu share one popup
    if open_settings then ImGui.OpenPopup(ctx, "settings"); open_settings = nil end
    draw_settings_popup(st)
    ImGui.End(ctx)
  end
  theme.Pop(ctx, cc, vc)
  publish(st)
  reaper.gmem_write(RR.G.SPEC_ON, spectral and 1 or 0)

  if open then
    reaper.defer(loop)
  end
end

reaper.atexit(function() RR.preview(nil); RR.publish_selection(nil) end)
reaper.defer(loop)
