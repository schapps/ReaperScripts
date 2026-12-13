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

-- Points for each thing, and the most it can give in a day
local EARN = {
  render = {points = 5, cap = 15},
  record = {points = 2, cap = 10},
  pet    = {points = 2, cap = 10},
}

-- What reaching a level gives, as a present to open. id: goes in the save file.
P.REWARDS = {
  [3] = {id = "skin:rainbow", name = "Rainbow fur"},
}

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

-- Save file: key=value lines, with a last line that proves it was written completely
local function parse(path)
  local f = io.open(path, "r")
  if not f then return nil, false end
  local text = f:read("a"); f:close()
  if not text:find("\nend=1%s*$") then return nil, true end
  local d = {unlocked = {}, today = {}}
  for key, val in text:gmatch("([%w_:%.]+)=([^\r\n]*)") do
    local group, name = key:match("^(%a+)%.(.+)$")
    if group == "unlocked" then d.unlocked[name] = true
    elseif group == "today" then d.today[name] = tonumber(val) or 0
    elseif key == "day" then d.day = val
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
  self.data = d or {version = VERSION, friendship = 0, points = 0, unlocked = {}, today = {}}
  -- Saved by a newer ReaBuddy: use it, but don't risk losing what this one can't read
  self.read_only = self.data.version > VERSION
  self.level = P.level_at(self.data.friendship)
  return self
end

function P:save()
  if self.read_only or not self.dirty then return end
  local d = self.data
  local out = {"version=" .. VERSION, ("friendship=%d"):format(d.friendship), ("points=%d"):format(d.points), "day=" .. (d.day or "")}
  for k, v in pairs(d.today) do out[#out + 1] = ("today.%s=%d"):format(k, v) end
  for k in pairs(d.unlocked) do out[#out + 1] = "unlocked." .. k .. "=1" end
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
  d.friendship, d.points = d.friendship + n, d.points + n
  self.dirty = true
  local level = P.level_at(d.friendship)
  if level > self.level then
    self.level, self.leveled = level, level   -- the main script clears leveled once it's shown
    self:save()
  end
end

-- Something worth points happened: "render", "record" or "pet". clock: os.time()
function P:earn(what, clock)
  local d, e = self.data, EARN[what]
  local day = os.date("%Y-%m-%d", clock - DAY_STARTS)
  if d.day ~= day then d.day, d.today = day, {} end
  local had = d.today[what] or 0
  local n = math.min(e.points, e.cap - had)
  if n <= 0 then return 0 end
  d.today[what] = had + n
  self:add(n)
  return n
end

-- now: seconds. i: {change, cursor: values that differ when the user does something,
-- playing, recording}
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

-- The level that gives something, for showing on locked items
function P.level_for(id)
  for level, r in pairs(P.REWARDS) do if r.id == id then return level end end
end

return P
