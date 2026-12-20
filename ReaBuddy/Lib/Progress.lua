-- @noindex
-- Friendship: earning it, levels, what's unlocked, and the save file. No REAPER calls, so
-- it can be tested with a fake clock; the main script passes in what's going on.
--
-- Two numbers grow together. Friendship never goes down and sets the level. Points are for
-- spending. Nothing is ever taken away for being absent.

local P = {}
P.__index = P

local VERSION = 1
local SAVE_EVERY = 180       -- seconds
local ACTIVE_FOR = 120       -- an action keeps the next two minutes counting
local PLAY_ALONE = 900       -- playback by itself stops counting after this long
local DAY_STARTS = 5 * 3600  -- working past midnight still belongs to the day before
local WELCOME = 200          -- points to spend from the start, enough for any buddy
local POINTS = 3             -- points for each friendship earned, so the shop fills faster than the levels

-- Friendship for each thing, and the most it can give in a day (points are POINTS times this).
-- spend: gives points to spend instead, exactly this many, and no friendship
local EARN = {
  render = {points = 5, cap = 15},
  record = {points = 2, cap = 10},
  pet    = {points = 2, cap = 10},
  save   = {points = 2, cap = 40, spend = true},
}

-- What reaching a level gives, as a present to open. id: goes in the save file.
P.REWARDS = {
  [3] = {id = "skin:rainbow", name = "Rainbow fur"},
}

-- Presents for things done along the way. goal is in the units of P:progress. The
-- golden ones (wear:gold_...) count toward the golden crown.
P.MILESTONES = {
  {id = "wear:gold_cans", name = "Golden headphones", stat = "renders", goal = 100, unit = "renders", hint = "Finish 100 renders", thanks = "For 100 renders"},
  {id = "wear:gold_reels", name = "Golden tape reels", stat = "recorded", goal = 10, unit = "hours", hint = "Record for 10 hours", thanks = "For 10 hours of recording"},
  {id = "wear:miner", name = "Miner's helmet", stat = "nights", goal = 10, unit = "nights", hint = "Work late 10 nights", thanks = "For 10 late nights"},
  {id = "wear:gold_floppy", name = "Golden floppy disk", stat = "saves", goal = 1000, unit = "saves", hint = "Save your work 1000 times", thanks = "For 1000 saves"},
  {id = "wear:gold_shades", name = "Golden shades", stat = "minutes", goal = 100, unit = "hours", hint = "Work together for 100 hours", thanks = "For 100 hours together"},
  {id = "wear:gold_hourglass", name = "Golden hourglass", stat = "rounds", goal = 100, unit = "rounds", hint = "Finish 100 focus rounds", thanks = "For 100 focus rounds"},
  {id = "wear:gold_flag", name = "Golden flag", stat = "marks", goal = 1000, unit = "added", hint = "Add 1000 markers or regions", thanks = "For 1000 markers and regions"},
  {id = "wear:gold_scissors", name = "Golden scissors", stat = "edits", goal = 5000, unit = "edits", hint = "Make 5000 edits", thanks = "For 5000 edits"},
  {id = "wear:gold_paw", name = "Golden paw medallion", stat = "pets", goal = 1000, unit = "pets", hint = "Pet your buddy 1000 times", thanks = "For 1000 pets"},
  {id = "wear:gold_glove", name = "Golden glove", stat = "fives", goal = 50, unit = "high fives", hint = "Give 50 high fives", thanks = "For 50 high fives"},
  {id = "wear:gold_bowtie", name = "Golden bow tie", stat = "wardrobe", goal = 50, unit = "owned", hint = "Own 50 accessories", thanks = "For owning 50 accessories"},
  {id = "wear:gold_wings", name = "Golden wings", stat = "level", goal = 20, unit = "levels", hint = "Reach friendship level 20", thanks = "For friendship level 20"},
  {id = "wear:cake", name = "Birthday cake", stat = "days", goal = 365, unit = "days", hint = "A year together", thanks = "For a year together"},
}

-- The last one: for having all the other golden ones
local golden = {}
for _, m in ipairs(P.MILESTONES) do if m.id:find("^wear:gold_") then golden[#golden + 1] = m.id end end
P.MILESTONES[#P.MILESTONES + 1] = {id = "wear:gold_crown", name = "Golden crown", stat = "golden", goal = #golden, unit = "golden items",
  hint = "Get every other golden item", thanks = "You have everything golden!"}

-- Friendship needed to get from this level to the next
local function cost(level) return 60 + 30 * (level - 1) end

-- level, friendship into it, friendship it takes
function P.level_at(friendship)
  local level = 1
  while friendship >= cost(level) do
    friendship = friendship - cost(level)
    level = level + 1
  end
  return level, friendship, cost(level)
end

-- A loadout: {name, char, skin, emote, worn = {slot = accessory id, or id.color}}. This is everything but
-- its name as text, for the save file and for telling whether two are the same.
function P.look(l)
  local worn = {}
  for slot, id in pairs(l.worn) do worn[#worn + 1] = slot .. ":" .. id end
  table.sort(worn)
  return table.concat({l.char, l.skin, l.emote, table.concat(worn, ",")}, "|")
end

local function read_loadout(text)
  local char, skin, emote, worn, name = text:match("^([^|]*)|([^|]*)|([^|]*)|([^|]*)|(.*)$")
  if not char then return end
  local l = {name = name, char = char, skin = skin, emote = emote, worn = {}}
  for slot, id in worn:gmatch("([%w_]+):([%w_.]+)") do l.worn[slot] = id end
  return l
end

local NAME_LENGTH = 40
-- A name that's safe to save, or nil if there's nothing left of it
local function clean(name)
  name = name:gsub("%c", " "):match("^%s*(.-)%s*$")
  if utf8.len(name) and utf8.len(name) > NAME_LENGTH then name = name:sub(1, utf8.offset(name, NAME_LENGTH + 1) - 1) end
  return name ~= "" and name or nil
end

-- Save file: key=value lines, with a last line that proves it was written completely
local function parse(path)
  local f = io.open(path, "r")
  if not f then return nil, false end
  local text = f:read("a"); f:close()
  if not text:find("\nend=1%s*$") then return nil, true end
  local d = {unlocked = {}, today = {}, count = {}, loadouts = {}}
  for key, val in text:gmatch("([%w_:%.]+)=([^\r\n]*)") do
    local group, name = key:match("^(%a+)%.(.+)$")
    if group == "unlocked" then d.unlocked[name] = true
    elseif group == "today" then d.today[name] = tonumber(val) or 0
    elseif group == "count" then d.count[name] = tonumber(val) or 0
    elseif group == "loadout" then d.loadouts[#d.loadouts + 1] = read_loadout(val)   -- in order
    elseif key == "day" or key == "night" then d[key] = val
    else d[key] = tonumber(val) end
  end
  if not (d.version and d.friendship and d.points) then return nil, true end
  return d, true
end

function P.new(path, now)
  local self = setmetatable({path = path, active = 0, since_save = 0, last_action = -1e9, last_touch = now or 0}, P)
  local d, exists = parse(path)
  if not d then
    if exists then os.rename(path, path .. ".broken") end   -- keep it, never write over it
    d = parse(path .. ".bak")
  end
  self.data = d or {version = VERSION, friendship = 0, points = WELCOME, welcome = 1, unlocked = {}, today = {}, count = {}, loadouts = {}}
  -- Saved by a newer ReaBuddy: use it, but don't risk losing what this one can't read
  self.read_only = self.data.version > VERSION
  if not self.data.welcome and not self.read_only then   -- saved before there was a welcome present: give it once
    self.data.points, self.data.welcome, self.dirty = self.data.points + WELCOME, 1, true
  end
  self.level = P.level_at(self.data.friendship)
  return self
end

function P:save()
  if self.read_only or not self.dirty then return end
  local d = self.data
  local out = {"version=" .. VERSION, ("friendship=%d"):format(d.friendship), ("points=%d"):format(d.points), "day=" .. (d.day or "")}
  for k, v in pairs(d.today) do out[#out + 1] = ("today.%s=%d"):format(k, v) end
  for k, v in pairs(d.count) do out[#out + 1] = ("count.%s=%d"):format(k, v // 1) end   -- seconds can be fractions
  if d.first then out[#out + 1] = ("first=%d"):format(d.first) end
  if d.night then out[#out + 1] = "night=" .. d.night end
  if d.welcome then out[#out + 1] = "welcome=1" end
  for k in pairs(d.unlocked) do out[#out + 1] = "unlocked." .. k .. "=1" end
  for i, l in ipairs(d.loadouts) do out[#out + 1] = ("loadout.%d=%s|%s"):format(i, P.look(l), l.name) end
  out[#out + 1] = "end=1\n"
  local f = io.open(self.path .. ".tmp", "w")
  if not f then return end
  local ok = f:write(table.concat(out, "\n"))
  ok = f:close() and ok
  if not ok then return end
  -- Windows can't rename over an existing file, so step the old one aside first
  local old = io.open(self.path, "r")
  if old then
    old:close()
    os.remove(self.path .. ".bak")
    os.rename(self.path, self.path .. ".bak")
  end
  if os.rename(self.path .. ".tmp", self.path) then self.dirty, self.since_save = false, 0 end
end

function P:add(n)
  local d = self.data
  d.friendship, d.points = d.friendship + n, d.points + n * POINTS
  self.dirty = true
  local level = P.level_at(d.friendship)
  if level > self.level then
    self.level, self.leveled = level, level   -- the main script clears leveled once it's shown
    self:save()
  end
end

-- Something worth points happened: "render", "record", "pet" or "save". clock: os.time()
function P:earn(what, clock)
  local d, e = self.data, EARN[what]
  local day = os.date("%Y-%m-%d", clock - DAY_STARTS)
  if d.day ~= day then d.day, d.today = day, {} end
  local had = d.today[what] or 0
  local n = math.min(e.points, e.cap - had)
  if n <= 0 then return 0 end
  d.today[what] = had + n
  if e.spend then d.points, self.dirty = d.points + n, true else self:add(n) end
  return n
end

-- Adds to a lifetime total: "renders", "saves", "recorded" (seconds), "nights", "minutes"
-- (active ones), "rounds" (of the focus timer), "marks" (markers and regions), "edits", "pets" or "fives"
function P:count(what, n)
  local c = self.data.count
  c[what] = (c[what] or 0) + n
  self.dirty = true
end

-- Call with os.time() now and then: the first one starts the time together
function P:together(clock)
  self.clock = clock
  if not self.data.first then self.data.first, self.dirty = clock, true end
end

-- How far along a milestone is, in whole units
function P:progress(m)
  local d = self.data
  if m.stat == "days" then return d.first and math.max(0, ((self.clock or d.first) - d.first) // 86400) or 0 end
  if m.stat == "level" then return self.level end
  if m.stat == "wardrobe" then
    local n = 0
    for id in pairs(d.unlocked) do if id:find("^wear:") then n = n + 1 end end
    return n
  elseif m.stat == "golden" then
    local n = 0
    for _, id in ipairs(golden) do if d.unlocked[id] then n = n + 1 end end
    return n
  end
  return (d.count[m.stat] or 0) // (m.stat == "recorded" and 3600 or m.stat == "minutes" and 60 or 1)
end

function P.milestone(id)
  for _, m in ipairs(P.MILESTONES) do if m.id == id then return m end end
end

-- now: seconds. i: {change, cursor: values that differ when the user does something,
-- playing, recording, late: os.time() when it's past bedtime}
function P:update(dt, now, i)
  if i.change ~= self.change or i.cursor ~= self.cursor then
    if self.change then self.last_touch, self.last_action = now, now end
    self.change, self.cursor = i.change, i.cursor
  end
  if i.recording or (i.playing and now - self.last_touch < PLAY_ALONE) then self.last_action = now end
  if now - self.last_action < ACTIVE_FOR then
    self.active = self.active + dt
    if self.active >= 60 then
      self.active = self.active - 60
      self:add(1)
      self:count("minutes", 1)
      if i.late then   -- counts once a night
        local night = os.date("%Y-%m-%d", i.late - DAY_STARTS)
        if self.data.night ~= night then self.data.night = night; self:count("nights", 1) end
      end
    end
  end
  self.since_save = self.since_save + dt
  if self.since_save > SAVE_EVERY then self.since_save = 0; self:save() end
end

function P:has(id) return self.data.unlocked[id] == true end

-- The next present waiting to be opened, or nil. Worked out from the level, so rewards
-- added later reach people who are already past them.
function P:present()
  for level = 2, self.level do
    local r = P.REWARDS[level]
    if r and not self:has(r.id) then return r end
  end
  for _, m in ipairs(P.MILESTONES) do
    if not self:has(m.id) and self:progress(m) >= m.goal then return m end
  end
end

function P:unlock(id)
  self.data.unlocked[id] = true
  self.dirty = true
  self:save()
end

-- Spends points on something. Friendship, and so the level, stays as it is.
function P:buy(id, price)
  local d = self.data
  if self.read_only or self:has(id) or d.points < price then return false end
  d.points = d.points - price
  self:unlock(id)
  return true
end

-- Loadouts. look: a loadout without a name. They're saved right away.
function P:find_loadout(look)
  local text = P.look(look)
  for _, l in ipairs(self.data.loadouts) do if P.look(l) == text then return l end end
end

local function set_look(l, look)
  l.char, l.skin, l.emote, l.worn = look.char, look.skin, look.emote, {}
  for slot, id in pairs(look.worn) do l.worn[slot] = id end
end

-- name: gets a number if there's one already
function P:add_loadout(look, name)
  if self.read_only then return end
  local list, taken, n = self.data.loadouts, {}, 1
  for _, l in ipairs(list) do taken[l.name] = true end
  local l = {name = clean(name) or "Loadout"}
  local first = l.name
  while taken[l.name] do n = n + 1; l.name = first .. " " .. n end
  set_look(l, look)
  list[#list + 1] = l
  self.dirty = true
  self:save()
  return l
end

-- Either can be nil to leave it as it is
function P:change_loadout(l, look, name)
  if self.read_only then return end
  if look then set_look(l, look) end
  l.name = name and clean(name) or l.name
  self.dirty = true
  self:save()
end

function P:remove_loadout(l)
  if self.read_only then return end
  for i, other in ipairs(self.data.loadouts) do
    if other == l then table.remove(self.data.loadouts, i) break end
  end
  self.dirty = true
  self:save()
end

-- The level that gives something, for showing on locked items
function P.level_for(id)
  for level, r in pairs(P.REWARDS) do if r.id == id then return level end end
end

return P
