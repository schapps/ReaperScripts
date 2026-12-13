-- Tests for friendship, points, buying and the save file. No REAPER needed:
--   lua DevTools/ReaBuddy/test_progress.lua
local here=arg[0]:match('^(.*[/\\])') or './'
local P=dofile(here..'../../ReaBuddy/Lib/Progress.lua')
local path=os.tmpname(); os.remove(path); local ok,bad=0,0
local function is(n,a,b) if a==b then ok=ok+1 else bad=bad+1 print('FAIL',n,a,b) end end
local clock=os.time{year=2026,month=12,day=12,hour=14}
local function run(p,secs,f,t0) for s=1,secs do p:update(1,t0+s,f(s)) end return t0+secs end
local p=P.new(path,0); is('start',p.level,1); is('no save when clean',(p:save() or io.open(path)),nil)
-- one action, then idle: only two minutes count
local t=run(p,600,function(s) return {change=s>=2 and 2 or 1,cursor=0} end,0); is('idle stops',p.data.friendship,2)
is('carry',p.active<1,true)
t=run(p,3600,function(s) return {change=s,cursor=0} end,t); is('hour of work',p.data.friendship,62); is('level 2',p.level,2); is('leveled',p.leveled,2)
local f0=p.data.friendship; t=run(p,7200,function() return {change=3600,cursor=0,playing=true} end,t); is('lone playback limited',p.data.friendship-f0>=14 and p.data.friendship-f0<=18,true)
for _=1,9 do p:earn('pet',clock) end is('pet cap',p.data.today.pet,10)
for _=1,9 do p:earn('render',clock) end is('render cap',p.data.today.render,15)
is('next day, 2am still same day',p:earn('pet',clock+12*3600),0); is('next day',p:earn('pet',clock+20*3600),2); is('reset',p.data.today.render,nil)
is('no present yet or yes',p:present()~=nil,p.level>=3)
p:add(200); is('present',p:present().id,'skin:rainbow'); is('points match',p.data.points,p.data.friendship)
p:unlock('skin:rainbow'); is('opened',p:present(),nil)
local q=P.new(path,0); is('reload friendship',q.data.friendship,p.data.friendship); is('reload unlocked',q:has('skin:rainbow'),true); is('reload day',q.data.day,p.data.day); is('reload today',q.data.today.pet,2)
q:add(1); q:save(); local f=io.open(path,'w'); f:write('version=1\nfriendship=9'); f:close()
local r=P.new(path,0); is('broken -> backup',r.data.friendship,p.data.friendship); is('broken kept',io.open(path..'.broken')~=nil,true)
do -- buying
  local lvl,fr,pt=r.level,r.data.friendship,r.data.points
  is('too expensive',r:buy('wear:x',pt+1),false); is('points kept',r.data.points,pt); is('not owned',r:has('wear:x'),false)
  is('buy',r:buy('wear:x',40),true); is('points spent',r.data.points,pt-40); is('friendship kept',r.data.friendship,fr); is('level kept',r.level,lvl)
  is('not twice',r:buy('wear:x',40),false); is('not charged twice',r.data.points,pt-40)
  local z=P.new(path,0); is('purchase saved',z:has('wear:x'),true); is('spend saved',z.data.points,pt-40)
end
r:add(1); r:save(); is('saves after recovery',P.new(path,0).data.friendship,p.data.friendship+1)
f=io.open(path,'w'); f:write('version=9\nfriendship=500\npoints=3\nend=1\n'); f:close()
local n=P.new(path,0); n:add(5); is('no buying on a newer save',n:buy('wear:y',1),false); n:save(); is('newer save untouched',P.new(path,0).data.friendship,500)
is('levels',table.concat({P.level_at(59),P.level_at(60),(P.level_at(150))},','),'1,2,3')
for _,e in ipairs{'','.bak','.broken','.tmp'} do os.remove(path..e) end
print(ok..' passed, '..bad..' failed')
