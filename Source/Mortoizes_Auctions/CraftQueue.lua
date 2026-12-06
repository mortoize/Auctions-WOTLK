local A=MortoizesAuctions
local driver=CreateFrame('Frame')
local difficulty={optimal=3,medium=2,easy=1}
local session,liveCache
local tradeClosed=false
local liveRevision=0
local function profession(route) return route.baseProfession or route.name end
local function spellID(link)
 return type(link)=='string' and tonumber(link:match('enchant:(%d+)') or link:match('spell:(%d+)'))
end
function A:CraftQueue(route)
 local owner=self.db.characters[self:Character()]
 if not owner then owner={};self.db.characters[self:Character()]=owner end
 owner.craftQueues=owner.craftQueues or {}
 local key=route.skillLineId
 owner.craftQueues[key]=owner.craftQueues[key] or {}
 return owner.craftQueues[key]
end
local function changed()
 if A.queueSupplies then A.queueSupplies.dirty=true end
 if A.workshop and A.workshop:IsShown() then A.workshop.dirty=true end
 if A.professionGuide then A.professionGuide.dirty=true end
end
function A:QueueChanged()
 changed()
 if self.disenchantWindow then self:RequestDERefresh() end
 if self.ah and self.view=='Lists' then
  local p=self.panels and self.panels.Lists
  local list=p and self.db.lists[p.name:GetText()]
  if list and list.queueSkill then self:QueueListPricing() end
 end
end
function A:QueueCraft(route,id,count)
 local recipe=self:RecipeByID(id)
 count=self:Integer(count,1,2000)
 if not recipe or type(id)~='number' or recipe.profession~=profession(route) or not count then return false end
 local q=self:CraftQueue(route)
 if #q>=500 then return false end
 q[#q+1]={id=id,count=count};self:QueueChanged();return true
end
function A:EditCraftQueue(route,index,action)
 if session and session.route.skillLineId==route.skillLineId and session.mode=='manual' and (session.armed or session.cast) then return false end
 local q=self:CraftQueue(route)
 if action=='clear' then for i=#q,1,-1 do q[i]=nil end;self:QueueChanged();return true end
 if not q[index] then return false end
 if action=='remove' then table.remove(q,index)
 elseif action=='up' and index>1 then q[index],q[index-1]=q[index-1],q[index]
 elseif action=='down' and index<#q then q[index],q[index+1]=q[index+1],q[index]
 else return false end
 self:QueueChanged();return true
end
function A:ExportCraftQueue(route)
 local q=self:CraftQueue(route)
 self:SnapshotBags(false)
 local entries=self:QueueShoppingEntries(q)
 if not entries then return self:Notify(self:L('Queue exceeds shopping limits or needs a profession rescan.','A sor túllépi a bevásárlási korlátot vagy újra kell olvasni a szakmát.')) end
 if #entries==0 then return self:Notify(self:L('No external materials to export.','Nincs exportálható külső anyag.')) end
 entries.queueSkill=route.skillLineId
 self:SaveImportedMaterials(entries,'auctions-queue/'..route.skillLineId,self:L('Craft queue','Gyártósor')..' - '..profession(route))
end

local function toolsAvailable(...)
 for i=1,select('#',...),2 do
  local tool,have=select(i,...)
  if tool and (not have or have==0) then return false end
 end
 return true
end
local function liveCatalog(route)
 if tradeClosed or not GetTradeSkillLine or not GetTradeSkillRecipeLink or not GetTradeSkillInfo or not GetNumTradeSkills
 or (IsTradeSkillLinked and IsTradeSkillLinked()) or A:NativeProfessionName(GetTradeSkillLine())~=profession(route) then return end
 local count=GetNumTradeSkills()
 if liveCache and liveCache.route==route and liveCache.count==count then return liveCache.rows,liveCache.byID,liveCache.byOutput end
 local rows,byID,byOutput={},{},{}
 for index=1,count do
  local name,kind,available=GetTradeSkillInfo(index)
  local id=name and kind~='header' and spellID(GetTradeSkillRecipeLink(index))
  if id then
   local output=GetTradeSkillItemLink and GetTradeSkillItemLink(index)
   local item=output and tonumber(output:match('item:(%d+)'))
   local row={id=id,index=index,name=name,score=difficulty[kind] or 0,available=tonumber(available) or 0,item=item}
   if GetTradeSkillCooldown and (GetTradeSkillCooldown(index) or 0)>0 then row.block='cooldown'
   elseif GetTradeSkillTools and not toolsAvailable(GetTradeSkillTools(index)) then row.block='tool' end
   rows[#rows+1]=row;byID[id]=row
   if item then byOutput[item]=byOutput[item] or {};table.insert(byOutput[item],row) end
  end
 end
 liveCache={route=route,count=count,rows=rows,byID=byID,byOutput=byOutput}
 return rows,byID,byOutput
end
function A:LiveCraftCount(route,id)
 local _,byID=liveCatalog(route)
 local row=byID and byID[id]
 if byID then return row and not row.block and row.available or 0 end
end
function A:AvailableCrafts(route,id)
 return self:LiveCraftCount(route,id) or 0
end
local function craftable(row,byOutput,visiting)
 if row.block then return nil,row.block end
 if row.available>0 then return row end
 if A.db.settings.queueComponents==false or visiting[row.id] or not GetTradeSkillNumReagents then return nil,'materials' end
 visiting[row.id]=true
 for j=1,GetTradeSkillNumReagents(row.index) or 0 do
  local _,_,need,have=GetTradeSkillReagentInfo(row.index,j)
  if need and have and have<need then
   local link=GetTradeSkillReagentItemLink(row.index,j)
   local item=link and tonumber(link:match('item:(%d+)'))
   local nextCraft
   for _,producer in ipairs(byOutput[item] or {}) do
    nextCraft=craftable(producer,byOutput,visiting)
    if nextCraft then break end
   end
   if not nextCraft then visiting[row.id]=nil;return nil,'materials' end
   visiting[row.id]=nil;return nextCraft
  end
 end
 visiting[row.id]=nil;return nil,'materials'
end
function A:NextCraft(route,mode)
 local rank,learned=self:ProfessionSkill(route)
 local cap,target,known=self:ProfessionGoalLimit(route,learned)
 local step
 if mode=='goal' then
  if known then return nil,'done' end
  if target and (target.invalid or self:GetProfessionGoal(route)==0) then return nil,'rankUnknown' end
  if rank>=cap then return nil,target and 'learnTarget' or 'done',target end
  if not learned then return nil,'profession' end
  local _,currentCap=self:RecipeProfessionRank(profession(route))
  if currentCap and currentCap>0 and rank>=currentCap then return nil,'rank' end
  if route.skillLineId==393 or route.skillLineId==182 or route.skillLineId==356 then return nil,'gather' end
  step=self:GuideStep(route,rank)
 end
 local entry=mode=='manual' and self:CraftQueue(route)[1]
 if mode=='manual' and not entry then return nil,'empty' end
 local rows,byID,byOutput=liveCatalog(route)
 if not rows then return nil,'open',step and step.spell end
 if mode=='manual' then
  if not byID[entry.id] then return nil,'recipe',self:RecipeByID(entry.id) end
  local craft,why=craftable(byID[entry.id],byOutput,{})
  return craft,why or 'ready',self:RecipeByID(entry.id)
 end
 local preferred=step and step.spell and byID[step.spell.id]
 local reason
 if preferred and preferred.score>0 then
  local craft
  craft,reason=craftable(preferred,byOutput,{})
  if craft then return craft,'ready',step.spell end
 end
 -- Only recipes in the player's open spell list can consume stock. Prefer the
 -- current route, then its substitutes, then an available skill-up the player knows.
 local alternatives={}
 for _,alt in ipairs(route.alternativeRecipes or {}) do
  if alt.start<=rank and rank<alt['end'] then alternatives[alt.spell.id]=true end
 end
 local best,priority
 for _,row in ipairs(rows) do
  if row.score>0 and row.available>0 and not row.block then
   local weight=(alternatives[row.id] and 10 or 0)+row.score
   if not best or weight>priority or (weight==priority and row.id<best.id) then best,priority=row,weight end
  end
 end
 if best then return best,'ready' end
 -- An alternative skill-up can be reachable through a known intermediate too.
 local requested
 for _,row in ipairs(rows) do
  if row.score>0 and row~=preferred then
   local weight=(alternatives[row.id] and 10 or 0)+row.score
   if not best or weight>priority or (weight==priority and row.id<requested.id) then
    local craft=craftable(row,byOutput,{})
    if craft then best,priority,requested=craft,weight,row end
   end
  end
 end
 if best then return best,'ready',requested end
 return nil,reason or (step and step.spell and 'recipe' or 'gather'),step and step.spell
end

function A:CraftPreview(route,first,state,requested)
 local rows={}
 local rank,learned=self:ProfessionSkill(route)
 local cap,target,known=self:ProfessionGoalLimit(route,learned)
 if known or (target and target.invalid) then return rows end
 local steps=self:GoalRouteSteps(route,self:RouteChoices(route),cap)
 if first then rows[1]={id=first.id,name=first.name,hint=self:CraftStateText('ready')} end
 for _,step in ipairs(steps) do
  if step['end']>rank and #rows<6 then
   local spell=step.spell
   local start=math.max(rank,step.start)
   local hint=start..'–'..step['end']
   local last=rows[#rows]
   if spell and last and last.id==spell.id then last.hint=last.hint..' • '..hint
   else
    rows[#rows+1]={id=spell and spell.id,name=spell and spell.name or step.recipe or self:CraftStateText('gather'),hint=hint}
   end
  end
 end
 if target and #rows<6 then rows[#rows+1]={id=target.id,name=target.name,hint=self:L('Learn','Tanulás')} end
 return rows
end

local labels={
 ready={'Ready','Indítható'}, casting={'Crafting','Gyártás folyamatban'},waiting={'Updating skill and bags','Skill és táska frissítése'},
 open={'Open your own profession','Nyisd meg a saját szakmádat'},recipe={'Learn the recipe or show it in the profession list','Tanuld meg vagy jelenítsd meg a receptet a szakmalistában'},
 rank={'Learn the next profession rank','Tanuld meg a következő szakmarangot'},profession={'Learn this profession','Tanuld meg a szakmát'},
 rankUnknown={'Set the learning rank or choose another goal','Adj meg tanulási skillt vagy válassz másik célt'},
 learnTarget={'Learn the target recipe','Tanuld meg a célreceptet'},done={'Goal reached','Cél teljesítve'},empty={'Queue complete','A gyártósor üres'},
 tool={'Required tool or workstation missing','Hiányzó eszköz vagy munkaállomás'},cooldown={'Recipe on cooldown','A recept újratöltődik'},
 materials={'Missing materials','Hiányzó alapanyagok'},gather={'Gather to gain skill','Gyűjtéssel növelheted a skillt'},
 combat={'Paused in combat','Harc miatt szünetel'},paused={'Paused','Szünetel'},interrupted={'Interrupted. Press Resume to retry.','Megszakadt. Újraindítás a Folytatás gombbal.'},
 confirm={'Press Resume to start the craft','A gyártás indításához kattints a Folytatásra'},target={'Choose the item to enchant','Válaszd ki a módosítandó tárgyat'}
}
function A:ActiveCraftQueue() return session end
function A:CraftState(route)
 if session and session.route.id==route.id then return session end
end
function A:CraftStateText(state)
 local label=labels[state] or labels.ready
 return self:L(label[1],label[2])
end
local function schedule(seconds)
 if session then session.due=math.min(session.due or math.huge,GetTime()+seconds);driver:Show() end
end
local function attempt()
 local s=session
 if not s or not s.armed or s.cast then return end
 if s.awaiting and select(3,A:ProfessionGoalLimit(s.route)) then s.awaiting=nil end
 if s.awaiting and s.awaiting.revision==liveRevision and A:ProfessionSkill(s.route)==s.awaiting.rank then
  if GetTime()<s.awaiting.refreshBy then schedule(s.awaiting.refreshBy-GetTime());return end
  s.armed=false;s.status='confirm';changed();return
 end
 s.awaiting=nil
 liveCache=nil
 local row,why,requested=A:NextCraft(s.route,s.mode)
 s.next=row or requested;s.status=why
 if why~='open' then s.reopen=nil end
 if InCombatLockdown and InCombatLockdown() then s.status='combat';s.armed=false
 elseif why=='open' and s.reopen then
  s.reopen=nil
  local name=A:ProfessionSpellName(s.route)
  if CastSpellByName and name then pcall(CastSpellByName,name) end
 elseif why=='done' or why=='empty' then s.armed=false
 elseif row then
  if (UnitCastingInfo and UnitCastingInfo('player')) or (UnitChannelInfo and UnitChannelInfo('player')) or (SpellIsTargeting and SpellIsTargeting()) then s.status='waiting'
  elseif DoTradeSkill then
   local q=A:CraftQueue(s.route)
   local batch=1
   if StopTradeSkillRepeat and row.item then
    if s.mode=='manual' and q[1] and q[1].id==row.id then batch=math.min(q[1].count,row.available)
    elseif s.mode=='goal' and requested and row.id==requested.id then
     local skill=A:ProfessionSkill(s.route);local step=A:GuideStep(s.route,skill)
     local _,rankCap=A:RecipeProfessionRank(profession(s.route))
     local limit=math.min(A:ProfessionGoalLimit(s.route),step and step['end'] or 450,rankCap or 450)
     batch=math.min(row.available,math.max(1,math.floor((limit-skill)/3)))
    end
   end
   local spellName,spellRank
   if GetSpellInfo then spellName,spellRank=GetSpellInfo(row.id) end
   s.cast={remaining=batch,id=row.id,name=row.name,spellName=spellName,spellRank=spellRank,rank=A:ProfessionSkill(s.route),revision=liveRevision,entry=s.mode=='manual' and q[1] or nil,deadline=GetTime()+5}
   s.status='casting'
   local ok=pcall(DoTradeSkill,row.index,batch)
   if not ok then s.cast=nil;s.armed=false;s.status='confirm'
   elseif s.cast and SpellIsTargeting and SpellIsTargeting() then s.status='target';s.cast.deadline=GetTime()+60 end
   driver:Show()
  else s.armed=false;s.status='confirm' end
 end
 changed()
end
function A:StartCraftQueue(route,mode)
 if mode~='manual' and mode~='goal' then return end
 if self.dePending then return self:Notify(self:L('Finish disenchanting and collecting its loot first.','Előbb fejezd be a bontást és a loot átvételét.')) end
 if session and session.cast then return end
 if GetTradeSkillLine and self:NativeProfessionName(GetTradeSkillLine())==profession(route) then self:ExpandCraftHeaders() end
 session={route=route,mode=mode,armed=true,reopen=true}
 attempt()

end
function A:PauseCraftQueue()
 if not session then return end
 if session.cast and session.cast.remaining>1 and StopTradeSkillRepeat then StopTradeSkillRepeat();session.cast.remaining=1 end
 session.armed=false;session.due=nil;session.status='paused';changed()
end
function A:CraftGoalChanged(route)
 if session and session.mode=='goal' and session.route.skillLineId==route.skillLineId then
  self:PauseCraftQueue()
 end
end
local function wake()
 if session and session.armed and not session.cast then schedule(.35) end
end
function A:CraftEvent(event,unit,name,rank,lineID,id)
 if event:find('UNIT_SPELLCAST_',1,true) and (unit~='player' or not session or not (session.armed or session.cast)) then return end
 liveCache=nil
 if event=='BAG_UPDATE' or event=='TRADE_SKILL_UPDATE' or event=='SKILL_LINES_CHANGED' or event=='CHAT_MSG_SKILL' then liveRevision=liveRevision+1 end
 if event=='TRADE_SKILL_SHOW' then tradeClosed=false elseif event=='TRADE_SKILL_CLOSE' then tradeClosed=true end
 local s=session
 if not s then changed();return end
 if event=='TRAINER_CLOSED' and s.armed and s.mode=='goal' then s.reopen=true end
 if event=='PLAYER_REGEN_DISABLED' then self:PauseCraftQueue();s.status='combat';return end
 if event=='TRADE_SKILL_CLOSE' then s.status='open';s.due=nil;changed();return end
 if event:find('UNIT_SPELLCAST_',1,true) then
  if unit~='player' then return end
  local cast=s.cast
  if not cast then if event=='UNIT_SPELLCAST_STOP' or event=='UNIT_SPELLCAST_CHANNEL_STOP' then wake() end;return end
  local eventID=tonumber(id)
  if eventID and eventID>0 then
   if eventID~=cast.id then return end
  elseif type(name)~='string' or (name~=cast.name and name~=cast.spellName) or (cast.spellRank and cast.spellRank~='' and rank and rank~='' and cast.spellRank~=rank) then return end
  if event~='UNIT_SPELLCAST_START' and cast.lineID and lineID and lineID~=0 and cast.lineID~=lineID then return end
  if event=='UNIT_SPELLCAST_START' then
   cast.lineID=lineID and lineID~=0 and lineID or nil;cast.deadline=GetTime()+120
  elseif event=='UNIT_SPELLCAST_SUCCEEDED' then
   if lineID and lineID~=0 and lineID==s.lastLine then return end
   local receipt=lineID and lineID~=0 and lineID or cast.lineID
   if not receipt and cast.remaining>1 and StopTradeSkillRepeat then
    -- Some Wrath clients omit cast IDs. End this native batch so a duplicated
    -- anonymous success cannot be charged to the next craft in the same batch.
    StopTradeSkillRepeat();cast.remaining=1
   end
   s.lastLine=receipt;cast.lineID=nil;cast.remaining=cast.remaining-1;cast.deadline=GetTime()+5
   if cast.remaining<=0 then s.cast=nil end
   local q=self:CraftQueue(s.route)
   if cast.entry and q[1]==cast.entry and cast.entry.id==cast.id then
    cast.entry.count=cast.entry.count-1;if cast.entry.count<=0 then table.remove(q,1) end;self:QueueChanged()
   end
   if s.armed and not s.cast then
    s.status='waiting'
    if s.mode=='goal' then cast.refreshBy=GetTime()+5;s.awaiting=cast end
    wake()
   end
  elseif event=='UNIT_SPELLCAST_INTERRUPTED' or event=='UNIT_SPELLCAST_FAILED' then
   if cast.remaining>1 and StopTradeSkillRepeat then StopTradeSkillRepeat() end
   s.cast=nil;s.armed=false;s.status='interrupted'
  end
 else
  if event=='SPELLS_CHANGED' or event=='TRADE_SKILL_UPDATE' or event=='TRADE_SKILL_SHOW' then self.liveGoalRecipes=nil end
  if s.mode=='goal' and s.armed and s.cast and s.cast.remaining>0 and StopTradeSkillRepeat then
   local skill,learned=self:ProfessionSkill(s.route)
   local limit,goal,known=self:ProfessionGoalLimit(s.route,learned)
   if known or skill>=limit then
    StopTradeSkillRepeat();s.cast.remaining=1;s.armed=false;s.status=known and 'done' or goal and 'learnTarget' or 'done'
   end
  end
  wake()
 end
 changed()
end
for _,event in ipairs({'TRADE_SKILL_SHOW','TRADE_SKILL_CLOSE','TRADE_SKILL_UPDATE','BAG_UPDATE','SKILL_LINES_CHANGED','CHAT_MSG_SKILL','SPELLS_CHANGED','TRAINER_CLOSED','PLAYER_REGEN_DISABLED','UNIT_SPELLCAST_START','UNIT_SPELLCAST_STOP','UNIT_SPELLCAST_CHANNEL_STOP','UNIT_SPELLCAST_SUCCEEDED','UNIT_SPELLCAST_FAILED','UNIT_SPELLCAST_INTERRUPTED'}) do driver:RegisterEvent(event) end
driver:SetScript('OnEvent',function(_,...) A:CraftEvent(...) end)
driver:SetScript('OnUpdate',function()
 local s=session
 if s and s.cast and GetTime()>=s.cast.deadline then
  if s.cast.remaining>1 and StopTradeSkillRepeat then StopTradeSkillRepeat() end
  s.armed=false;s.cast=nil;s.status='confirm';changed()
 elseif s and s.due and GetTime()>=s.due then s.due=nil;attempt() end
 if not session or not (session.cast or session.due) then driver:Hide() end
end)
driver:Hide()
