-- @noindex
-- Decides how the buddy reacts to what's going on. One reaction at a time: when moments
-- overlap, the more important one wins and the other is dropped. No REAPER calls, so it can
-- be tested with a fake clock: see DevTools/ReaBuddy/test_brain.lua.

local B = {}
B.__index = B

-- Most important first. Recording comes before everything and allows nothing.
local LEVEL, BELL, RENDER, GREET, SAVE, CUE, BREAK, LATE = 3, 3.5, 4, 5, 6, 7, 8, 9

local GREET_EVERY = 3600      -- seconds, so restarting the script doesn't repeat it
local THUMBS_EVERY = 600      -- other saves get a nod
local WATCH_AFTER = 1         -- renders shorter than this aren't worth watching
local DOTS_AFTER = 20
local PARTY_OVER = 5          -- shorter renders get a short cheer
local PARTY_EVERY = 60        -- and so do ones right after a party, like a render queue
local FIVE_OVER, FIVE_FOR = 20, 20   -- after a party for a render this long, holds up a paw for this long
local CURIOUS_AFTER, CURIOUS_EVERY = 2.5, 45
local CLAP_OVER = 5           -- seconds of recording, the same as for points
local FOCUS_EDITS, FOCUS_WITHIN, FOCUS_FOR = 20, 60, 8   -- this many edits in this long, until this long without one
local SWEAT_AFTER, SWEAT_EVERY = 6, 40
local CLIPPED_EVERY = 20     -- a wince when the master clips, no more often than this
local KEYS_NOTES, KEYS_WITHIN, KEYS_FOR = 3, 2, 4   -- this many notes in this long, until this long without one
local RUB_EVERY, NOD_EVERY = {180, 360}, {240, 480}   -- late at night, somewhere between these

function B.new() return setmetatable({until_t = -1, rank = 99, edits = {}, played = {}}, B) end

-- Whether a reaction is still playing. The late night ones don't count: they're the buddy's own.
function B:reacting(now) return now < self.until_t and self.rank < LATE end

-- It got its high five
function B:fived() self.five, self.five_t = false, nil end

-- now: seconds. i: {
--   opened             the script just started; clock and greeted: os.time now and last greeting
--   recording, hands   hands: picked up, petted, or doing something the user asked for
--   leveled, present   just reached a level; a present is waiting to be opened
--   rendering, rendered   rendered: seconds it took, on the frame it finished
--   fives              may ask for a high five after a long render
--   recorded           seconds it recorded, on the frame it stopped
--   saved, edited      on the frame it happened
--   marked             "marker" or "region", on the frame one was added
--   flags              how many flags for those are still up
--   bell               the focus timer ran out: "focus" or "break", until that's been announced
--   settling           just started a round
--   tool               activity for the focused tool, from Watch.lua
--   clipped            the master just went over 0 dB
--   muted, soloed, phased   a track was just muted, soloed, or had its polarity flipped
--   notes              how many notes were played on a MIDI keyboard this frame
--   clip               what it's playing now
--   asleep, woke, due, stage   see Rest.lua. busy: playing, recording or rendering
-- }
-- Returns what to start this frame: {clip, show, confetti, greeted, level, rested, bell, plant, stop}. stop
-- means drop whatever reaction is still going; rested, that the break reminder was shown; bell,
-- to announce it; plant, the flag to put up. Afterward: activity, for Motion, and hold, an
-- expression that stays for as long as it's set; five, that it's holding up a paw for a high five.
function B:update(now, i)
  local out = {}
  local blocked = i.recording or i.hands
  if i.leveled then self.level_waiting = true end
  if blocked and now < self.until_t then out.stop, self.until_t = true, -1 end

  local function react(rank, length)
    if blocked or (now < self.until_t and self.rank <= rank) then return false end
    self.rank, self.until_t, self.later = rank, now + length, nil
    return true
  end

  -- The second half of a reaction, unless something came in between
  if blocked then self.later = nil end
  if self.later and now >= self.later.t then out.show, self.later = self.later.show, self.later.next end

  -- Good news waits for a quiet moment
  if self.level_waiting and now >= self.until_t and react(LEVEL, 2) then
    out.level, self.level_waiting = true, nil
  end

  -- So does the focus timer
  if i.bell and not i.asleep and now >= self.until_t and react(BELL, i.bell == "focus" and 2.8 or 2.2) then
    out.bell, out.clip = i.bell, i.bell == "focus" and "stretch" or "wave"
  end

  if i.rendering then self.render_t = self.render_t or now else self.render_t = nil end
  if i.rendered then
    local party = i.rendered >= PARTY_OVER and now - (self.party_t or -1e9) >= PARTY_EVERY
    if react(RENDER, party and 3.4 or 1.5) then
      if party then out.clip, out.show, out.confetti, self.party_t = "proud", "sparkles", true, now
        if i.fives and i.rendered >= FIVE_OVER then self.five_t = now + 3.4 end   -- after the dance
      else out.clip = "cheer" end
    end
  end

  if i.recorded and i.recorded > CLAP_OVER and react(RENDER, 2.6) then
    out.clip, self.later = "clap", {t = now + 0.7, show = "star"}   -- once the headphones are out of the way
  end

  if i.opened and i.clock - (i.greeted or 0) >= GREET_EVERY and react(GREET, 2.2) then
    out.clip, out.show, out.greeted = "wave", "sparkles", true
  end

  if i.woke and react(CUE, 2.8) then out.clip, out.show = "stretch", "surprise" end

  if i.saved and not i.asleep then
    if now - (self.thumbs_t or -1e9) >= THUMBS_EVERY then
      if react(SAVE, 1.9) then out.clip, out.show, self.thumbs_t = "thumbs", "star", now end
    elseif react(SAVE, 0.7) then out.clip = "nod" end
  end

  if i.marked and not i.asleep then   -- one is planted, and the next few join it by themselves
    if (i.flags or 0) > 0 then out.plant = not blocked and i.marked or nil
    elseif react(CUE, 1.5) then out.plant, out.clip = i.marked, "plant" end
  end

  if i.clipped and not i.asleep and now - (self.clipped_t or -1e9) >= CLIPPED_EVERY and react(CUE, 1.4) then
    out.clip, out.show, self.clipped_t = "wince", "clipped", now
  end

  if i.phased and not i.asleep and react(CUE, 1.1) then out.clip = "tumble" end   -- head over heels
  if i.muted and not i.asleep and react(CUE, 1.6) then out.clip = "shh" end
  if i.soloed and not i.asleep and react(CUE, 2.6) then out.clip = "spotlight" end

  if i.clip == "startle" and self.clip ~= "startle" and react(CUE, 1) then out.show = "surprise" end
  self.clip = i.clip

  -- A burst of edits
  if i.edited and not i.recording and not i.rendering then
    self.edits[#self.edits + 1] = now
    while now - self.edits[1] > FOCUS_WITHIN do table.remove(self.edits, 1) end
    if not self.focused and #self.edits >= FOCUS_EDITS then self.focused, self.sweat_t = true, now + SWEAT_AFTER end
  end
  if self.focused and now - self.edits[#self.edits] >= FOCUS_FOR then self.focused, self.edits = false, {} end

  -- Playing a MIDI keyboard. One note could be a button on a controller, so it takes a few.
  for _ = 1, i.notes or 0 do self.played[#self.played + 1] = now end
  while self.played[1] and now - self.played[1] > KEYS_WITHIN and (not self.keys or #self.played > 1) do table.remove(self.played, 1) end
  if not self.keys and #self.played >= KEYS_NOTES then self.keys = true end
  if self.keys and now - self.played[#self.played] >= KEYS_FOR then self.keys, self.played = false, {} end

  -- What it's doing in the meantime
  local watching = self.render_t and now - self.render_t >= WATCH_AFTER
  self.activity = i.present and "gift" or self.keys and "keys" or watching and "await" or i.tool or self.focused and "focus" or i.settling and "notes" or nil
  if i.recording or i.asleep then self.activity = nil end
  if self.activity == "focus" and not blocked and now >= self.sweat_t then
    self.sweat_t = now + SWEAT_EVERY
    if react(CUE, 1.6) then out.show = "sweat" end
  end
  if self.activity == "search" and not blocked then
    self.curious_t = self.curious_t or now + CURIOUS_AFTER
    if now >= self.curious_t then
      self.curious_t = now + CURIOUS_EVERY
      if react(CUE, 2) then out.show = "question" end
    end
  elseif self.activity ~= "search" then self.curious_t = nil end
  self.hold = not blocked and self.activity == "await" and now - self.render_t >= DOTS_AFTER and "dots"
    or not blocked and i.asleep and "zzz" or nil

  -- A paw up for a high five. Anything else comes first, and if nobody takes it, it just puts it down.
  if self.five_t and (i.recording or i.rendering or i.asleep or i.present or now >= self.five_t + FIVE_FOR) then self.five_t = nil end
  self.five = self.five_t ~= nil and now >= self.five_t and now >= self.until_t and not blocked and not self.keys
  if self.five then self.activity = nil end

  -- Things that can wait until nothing else is going on
  local quiet = not (blocked or self.five_t or i.busy or i.asleep or i.clip or self.later) and now >= self.until_t
    and (self.activity == nil or self.activity == "gift")
  if i.due and quiet and react(BREAK, 6) then out.clip, out.show, out.rested, quiet = "stretch", "tea", true, false end
  local function now_and_then(key, stage, every)
    if (i.stage or 0) < stage then self[key] = nil return false end
    self[key] = self[key] or now + every[1] * 0.5 + math.random() * (every[2] - every[1]) * 0.5
    if now < self[key] or not quiet or self.activity or not react(LATE, 2.4) then return false end
    self[key], quiet = now + every[1] + math.random() * (every[2] - every[1]), false
    return true
  end
  if now_and_then("rub_t", 2, RUB_EVERY) then out.clip = "rub" end
  if now_and_then("nod_t", 3, NOD_EVERY) then
    out.clip, self.until_t, self.later = "nodoff", now + 6.4, {t = now + 1.6, show = "zzz", next = {t = now + 4.3, show = "surprise"}}
  end
  return out
end

return B
