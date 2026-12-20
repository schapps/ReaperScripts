-- Tests for friendship, points, buying and the save file. No REAPER needed:
--   lua DevTools/ReaBuddy/test_progress.lua
local here=arg[0]:match('^(.*[/\\])') or './'
local P=dofile(here..'../../ReaBuddy/Lib/Progress.lua')
local path=os.tmpname(); os.remove(path); local ok,bad=0,0
local function is(n,a,b) if a==b then ok=ok+1 else bad=bad+1 print('FAIL',n,a,b) end end
local clock=os.time{year=2026,month=12,day=12,hour=14}
local function run(p,secs,f,t0) for s=1,secs do p:update(1,t0+s,f(s)) end return t0+secs end
local p=P.new(path,0); is('start',p.level,1); is('no save when clean',(p:save() or io.open(path)),nil)
is('welcome points',p.data.points,200); is('welcome is not friendship',p.data.friendship,0)
do -- a save from before the welcome present gets it once, and one from a newer ReaBuddy is left alone
  local old=os.tmpname()
  local function write(text) local f=io.open(old,'w'); f:write(text); f:close() end
  write('version=1\nfriendship=500\npoints=30\nday=\nend=1\n')
  local o=P.new(old,0); is('old save: welcome',o.data.points,230); is('old save: friendship kept',o.data.friendship,500)
  o:save(); is('old save: once',P.new(old,0).data.points,230)
  write('version=99\nfriendship=5\npoints=5\nday=\nend=1\n')
  is('newer save untouched',P.new(old,0).data.points,5)
  os.remove(old); os.remove(old..'.bak')
end
-- one action, then idle: only two minutes count
local t=run(p,600,function(s) return {change=s>=2 and 2 or 1,cursor=0} end,0); is('idle stops',p.data.friendship,2)
is('carry',p.active<1,true)
t=run(p,3600,function(s) return {change=s,cursor=0} end,t); is('hour of work',p.data.friendship,62); is('level 2',p.level,2); is('leveled',p.leveled,2)
local f0=p.data.friendship; t=run(p,7200,function() return {change=3600,cursor=0,playing=true} end,t); is('lone playback limited',p.data.friendship-f0>=14 and p.data.friendship-f0<=18,true)
for _=1,9 do p:earn('pet',clock) end is('pet cap',p.data.today.pet,10)
for _=1,9 do p:earn('render',clock) end is('render cap',p.data.today.render,15)
is('next day, 2am still same day',p:earn('pet',clock+12*3600),0); is('next day',p:earn('pet',clock+20*3600),2); is('reset',p.data.today.render,nil)
do -- saving: points to spend, no friendship, up to 40 a day
  local file=os.tmpname(); os.remove(file)
  local s=P.new(file,0)
  is('save',s:earn('save',clock),2); is('save: points',s.data.points,202); is('save: no friendship',s.data.friendship,0)
  for _=1,30 do s:earn('save',clock) end
  is('save cap',s.data.points,240); is('save: past the cap',s:earn('save',clock),0)
  s:save(); local again=P.new(file,0); is('save cap survives a restart',again:earn('save',clock),0); is('save points kept',again.data.points,240)
  is('save: next day',again:earn('save',clock+20*3600),2)
  os.remove(file); os.remove(file..'.bak')
end
is('no present yet or yes',p:present()~=nil,p.level>=3)
p:add(200); is('present',p:present().id,'skin:rainbow'); is('points are three times friendship',p.data.points,p.data.friendship*3+200)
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
do -- milestones
  local q=P.new(path,0); local at=q.data.points
  local function next_id() local m=q:present(); return m and m.id end
  q:together(clock); is('nothing earned yet',next_id(),nil)
  q:count('renders',99); is('99 renders',next_id(),nil); q:count('renders',1); is('100 renders',next_id(),'wear:gold_cans')
  q:unlock('wear:gold_cans'); is('opened once',next_id(),nil)
  q:count('recorded',35999); is('just under 10 hours',next_id(),nil); is('whole hours',q:progress(P.milestone('wear:gold_reels')),9)
  q:count('recorded',1.5); is('10 hours',next_id(),'wear:gold_reels'); q:unlock('wear:gold_reels')
  q:count('saves',999); is('999 saves',next_id(),nil); q:count('saves',1); is('1000 saves',next_id(),'wear:gold_floppy'); q:unlock('wear:gold_floppy')
  local late=os.time{year=2026,month=12,day=12,hour=23}
  local function work(clk,t0) for s=1,180 do q:update(1,t0+s,{change=t0+s,cursor=0,late=clk}) end end
  work(late,1e6); is('a late night',q.data.count.nights,1); work(late+3*3600,2e6); is('same night, 2 am',q.data.count.nights,1)
  work(nil,3e6); is('daytime',q.data.count.nights,1); work(late+86400,4e6); is('next night',q.data.count.nights,2)
  q:together(clock+364*86400); is('day 364',next_id(),nil); q:together(clock+365*86400); is('a year',next_id(),'wear:cake')
  q:save(); local z=P.new(path,0); is('totals saved',z.data.count.renders,100); is('start saved',z.data.first,clock); is('night saved',z.data.night,q.data.night)
  is('earned ones cost nothing',q.data.points>=at,true)
  for _,m in ipairs(P.MILESTONES) do is('complete '..m.id,m.name~=nil and m.hint~=nil and m.thanks~=nil,true) end
  for _,e in ipairs{'','.bak'} do os.remove(path..e) end; r.dirty=true; r:save()
end
do -- golden ones, and the crown for having them all
  local file=os.tmpname(); os.remove(file); local q=P.new(file,0)
  local function next_id() local m=q:present(); return m and m.id end
  local golden={'gold_cans','gold_reels','gold_floppy'}
  for _,m in ipairs{{'minutes',5999,'gold_shades'},{'rounds',99,'gold_hourglass'},{'marks',999,'gold_flag'},{'edits',4999,'gold_scissors'},{'pets',999,'gold_paw'},{'fives',49,'gold_glove'}} do
    q:count(m[1],m[2]); is('not yet: '..m[3],next_id(),nil); q:count(m[1],1); is('earned: '..m[3],next_id(),'wear:'..m[3]); q:unlock('wear:'..m[3]); golden[#golden+1]=m[3]
  end
  for k=1,43 do q.data.unlocked['wear:x'..k]=true end; q.data.unlocked['char:fox']=true
  is('49 accessories',q:progress(P.milestone('wear:gold_bowtie')),49); is('not yet: bow tie',next_id(),nil)
  q.data.unlocked['wear:x44']=true; is('50 accessories',next_id(),'wear:gold_bowtie'); q:unlock('wear:gold_bowtie')
  q:unlock('skin:rainbow'); local need=0; for l=1,19 do need=need+60+30*(l-1) end
  q:add(need-1); is('level 19',q.level,19); is('not yet: wings',next_id(),nil); q:add(1); is('level 20',next_id(),'wear:gold_wings'); q:unlock('wear:gold_wings')
  for k=1,3 do is('no crown yet '..k,next_id(),nil); q:unlock('wear:'..golden[k]) end
  local crown=P.milestone('wear:gold_crown'); is('all of them',q:progress(crown),crown.goal); is('how many',crown.goal,11); is('crown',next_id(),'wear:gold_crown')
  q:unlock('wear:gold_crown'); is('nothing left',next_id(),nil); is('reloaded',P.new(file,0):progress(P.milestone('wear:gold_shades')),100)
  for s=0,180 do q:update(1,s,{change=s,cursor=0}) end; is('active minutes count',q.data.count.minutes,6003)
  for _,e in ipairs{'','.bak'} do os.remove(file..e) end
end
do -- loadouts
  local path=os.tmpname(); os.remove(path); local q=P.new(path,0)
  local look={char='punk_shark',skin='grey',emote='disco',worn={head='wizard',hand='wand'}}
  is('nothing saved yet',q:find_loadout(look),nil)
  local a=q:add_loadout(look,'Punk shark'); look.worn.head=nil   -- keeps its own copy
  is('kept a copy',a.worn.head,'wizard'); is('different now',q:find_loadout(look),nil)
  local b=q:add_loadout(look,'Punk shark'); is('numbered',b.name,'Punk shark 2')
  local c=q:add_loadout({char='bear',skin='brown',emote='twirl',worn={}},'  a=b | c\nend=1 é  ')
  is('cleaned name',c.name,'a=b | c end=1 é')
  local z=P.new(path,0).data.loadouts; is('all reloaded',#z,3); is('order',z[2].name,'Punk shark 2'); is('odd name',z[3].name,c.name)
  for i,l in ipairs{a,b,c} do is('same look '..i,P.look(z[i]),P.look(l)) end
  q:change_loadout(a,nil,'   '); is('blank name ignored',a.name,'Punk shark'); q:change_loadout(a,nil,('é'):rep(60)); is('long name cut',utf8.len(a.name),40)
  q:change_loadout(a,{char='fox',skin='red',emote='wave',worn={neck='scarf'}}); is('updated',a.char..a.worn.neck..tostring(a.worn.head),'foxscarfnil'); is('name kept',utf8.len(a.name),40)
  q:change_loadout(a,{char='fox',skin='red',emote='wave',worn={neck='scarf.blue',head='beanie'}}); z=P.new(path,0).data.loadouts; is('color saved',z[1].worn.neck..z[1].worn.head,'scarf.bluebeanie')
  is('another color is another look',q:find_loadout{char='fox',skin='red',emote='wave',worn={neck='scarf',head='beanie'}},nil)
  q:remove_loadout(b); z=P.new(path,0).data.loadouts; is('removed',#z,2); is('the right one',z[1].char..z[2].char,'foxbear')
  for i=1,12 do q:add_loadout(look,'n'..i) end; z=P.new(path,0).data.loadouts; is('order past ten',z[14].name,'n12')
  q.read_only=true; is('not on a newer save',q:add_loadout(look,'x'),nil); is('unchanged',#q.data.loadouts,14)
  for _,e in ipairs{'','.bak'} do os.remove(path..e) end
end
do -- every accessory is either sold or earned, with its own id
  local A=dofile(here..'../../ReaBuddy/Lib/Accessories.lua'); local seen,slots={},{}
  for _,s in ipairs(A.SLOTS) do slots[s]=true end
  for _,a in ipairs(A.list) do
    is('sold or earned: '..a.id,(a.price~=nil)~=(P.milestone('wear:'..a.id)~=nil),true); is('slot: '..a.id,slots[a.slot],true); is('one '..a.id,seen[a.id],nil); seen[a.id]=true
  end
  for _,a in ipairs(A.list) do if a.colors then   -- every color can be worn, and belongs to the same item
    local ids={}; is('enough to pick from: '..a.id,#a.colors>1 and #a.colors<=6,true); is('its own color is plain: '..a.id,A.dyed(a.id,a.colors[1].id),a.id)
    for i,c in ipairs(a.colors) do
      is('complete: '..a.id..'.'..c.id,c.name~=nil and c.fill~=nil,true); is('one '..a.id..'.'..c.id,ids[c.id],nil); ids[c.id]=true
      local w=A.by_id[A.dyed(a.id,c.id)]; is('same item: '..a.id..'.'..c.id,w.id,a.id); is('that color: '..a.id..'.'..c.id,w.color,c); is('same slot',w.slot,a.slot)
    end
  end end
  is('no such color',A.dyed('bowtie','plaid'),'bowtie'); is('only the one',A.dyed('crown','red'),'crown'); is('never picked',A.dyed('bowtie',''),'bowtie'); is('headphones in color keep the hair',A.hides_hair{head='cans.blue'},false)
  for _,id in ipairs{'cans','gold_cans'} do is(id..' keeps the hair',A.hides_hair{head=id},false) end
  local last; for _,a in ipairs(A.list) do is('golden ones last: '..a.id,last=='Golden' and a.group~='Golden',false); last=a.group end
  for _,m in ipairs(P.MILESTONES) do is('exists: '..m.id,seen[m.id:sub(6)],true) end
end
r:add(1); r:save(); is('saves after recovery',P.new(path,0).data.friendship,p.data.friendship+1)
f=io.open(path,'w'); f:write('version=9\nfriendship=500\npoints=3\nend=1\n'); f:close()
local n=P.new(path,0); n:add(5); is('no buying on a newer save',n:buy('wear:y',1),false); n:save(); is('newer save untouched',P.new(path,0).data.friendship,500)
is('levels',table.concat({P.level_at(59),P.level_at(60),(P.level_at(150))},','),'1,2,3')
for _,e in ipairs{'','.bak','.broken','.tmp'} do os.remove(path..e) end
print(ok..' passed, '..bad..' failed')
