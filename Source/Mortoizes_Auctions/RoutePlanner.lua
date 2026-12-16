local A=MortoizesAuctions

local function recipeInterval(step)
 return step.spell.id..'/'..step.start..'/'..step['end']
end

function A:RouteChoices(route)
 local owner=self.db.characters[self:Character()]
 local saved=owner and owner.routeChoices and owner.routeChoices[route.id]
 if not saved then return end
 local cache=self.routeChoiceCache
 if cache and cache.route==route and cache.saved==saved then return cache.choices end
 local wanted,choices={},{}
 for _,key in ipairs(saved) do wanted[key]=true end
 for index,step in ipairs(route.alternativeRecipes) do
  if wanted[recipeInterval(step)] then choices[#choices+1]=index end
 end
 table.sort(choices,function(a,b) return route.alternativeRecipes[a].start<route.alternativeRecipes[b].start end)
 if #choices==0 then return end
 self.routeChoiceCache={route=route,saved=saved,choices=choices}
 return choices
end

local function copyRange(step,first,last)
 local part={}
 for k,v in pairs(step) do part[k]=v end
 part.start,part['end']=first,last
 return part
end

-- Choices are disjoint intervals. Preserve all untouched portions of the primary route.
function A:RouteSteps(route,choices)
 if not choices or #choices==0 then return route.steps end
 local cached=self.routeStepCache
 if cached and cached.route==route and cached.choices==choices then return cached.steps end
 local steps={}
 local lastSource
 local function append(source,first,last)
  if first>=last then return end
  if lastSource==source then steps[#steps]['end']=last
  else steps[#steps+1]=copyRange(source,first,last);lastSource=source end
 end
 for _,base in ipairs(route.steps) do
  local cursor=base.start
  for _,idx in ipairs(choices) do
   local alt=route.alternativeRecipes[idx]
   if alt and alt.start<base['end'] and alt['end']>cursor then
    append(base,cursor,alt.start)
    local stop=math.min(alt['end'],base['end'])
    append(alt,math.max(cursor,alt.start),stop)
    cursor=stop
   end
  end
  append(base,cursor,base['end'])
 end
 self.routeStepCache={route=route,choices=choices,steps=steps}
 return steps
end

-- Packed route strings are immutable content keys, not route identities.
-- At most32 x8192 input bytes; no SavedVariables or stale choice/stock cache.
local castCache,castKeys,castNext={},{},1
local function counts(text)
 local entry=castCache[text]
 if not entry then
  entry={{},{}};local i=0
  for expected,stocked in text:gmatch('(%d+):(%d+)')do
   i=i+1;entry[1][i]=tonumber(expected);entry[2][i]=tonumber(stocked)
  end
  local old=castKeys[castNext];if old then castCache[old]=nil end
  castCache[text]=entry;castKeys[castNext]=text;castNext=castNext%32+1
 end
 return entry
end
local function casts(route,step,skill,mode,primary)
 local key=step.spell.id..'/'..step['end']
 local packed=(primary and route.primaryCounts[key]) or route.detourCounts[key]
 local offset=skill-packed[1]
 if type(packed[2])=='string'and #packed[2]<=8192 and type(offset)=='number'and offset>=0 and offset%1==0 then
  local value=counts(packed[2])[mode=='expected'and 1 or 2][offset+1]
  if value~=nil then return value end
  error('Missing route craft count')
 end
 for expected,stocked in packed[2]:gmatch('(%d+):(%d+)') do
  if offset==0 then return tonumber(mode=='expected' and expected or stocked) end
  offset=offset-1
 end
 error('Missing route craft count')
end

-- Replay in skill order. Produced stock exists only after the craft. Owned stock
-- can also cover a component acquired before this plan or made on another route.
function A:RouteMaterials(route,steps,skill,mode,used,primary,limit)
 limit=limit or 450
 if skill>=limit then return {} end
 local segments=1
 if limit<450 then
  local cursor,risky=skill,0
  for _,step in ipairs(steps) do
   if cursor<step['end'] then
    if step.spell and step.spell.y<step['end'] then risky=risky+1 end
    cursor=cursor+3*math.ceil((step['end']-cursor)/3)
   end
  end
  segments=math.max(1,risky)
 end
 local required,produced,producers,tools={},{},{},{}
 local craftedReagents=self.professionData.craftedReagents
 local claimed={}
 local owner=self.db.characters[self:Character()] or {}
 local panel=self.panels and self.panels.Professions
 local pending=(panel and panel.acquired) or owner.professionPending or {}
 local function available(id)
  return self:Have(id,'bank')+(pending[id] or 0)-(claimed[id] or 0)
 end
 local function add(t,id,n) t[id]=(t[id] or 0)+n end
 local function register(spell)
  for id in pairs(spell.out) do producers[id]=producers[id] or spell end
 end
 local function output(spell,count)
  for id,yield in pairs(spell.out) do add(produced,id,count*yield[1]) end
 end
 for _,spell in ipairs(route.components) do register(spell) end
 for _,step in ipairs(steps) do
  if step.spell and step['end']<=skill then register(step.spell) end
 end

 local function acquire(id,amount)
  local planned=math.min(produced[id] or 0,amount)
  produced[id]=(produced[id] or 0)-planned
  local missing=amount-planned
  if missing==0 then return end
  if craftedReagents[id] then
   local own=math.min(available(id),missing)
   if own>0 then
    add(claimed,id,own)
    -- Show the covered units as gross demand. ProfessionNeed subtracts stock once.
    add(required,id,own)
    missing=missing-own
   end
  end
  if missing==0 then return end
  local make=producers[id]
  if not make or make.requires>skill then add(required,id,missing);return end
  local count=math.ceil(missing/make.out[id][1])
  used[make.id]=make
  for mat,n in pairs(make.reagents) do acquire(mat,n*count) end
  output(make,count)
  produced[id]=produced[id]-missing
 end
 local function craft(spell,count,guaranteed)
  used[spell.id]=spell
  for mat,n in pairs(spell.reagents) do acquire(mat,n*count) end
  for _,id in ipairs(spell.tools or {}) do tools[tostring(id)]=true end
  output(spell,guaranteed)
 end
 local aux={}
 local profession=route.baseProfession or route.name
 local needsResearch=false
 if profession=='Inscription' and skill<400 then
  for _,step in ipairs(steps) do
   if step.spell and step.spell.id==56977 and step['end']>skill then needsResearch=true;break end
  end
 end
 -- A higher runed rod replaces its predecessors. It remains available to the next upgrade.
 local ownedRod=0
 if profession=='Enchanting' then
  for i,a in ipairs(route.auxiliary) do
   for id in pairs(a.spell.out) do if available(id)>0 then ownedRod=i end end
  end
 end
 for i,a in ipairs(route.auxiliary) do
  local done=profession=='Enchanting' and (i<=ownedRod or a.skill<skill)
      or profession=='Engineering' and a.skill<skill
      or profession=='Inscription' and not needsResearch
      or profession=='Alchemy' and skill>=435
  if not done then aux[#aux+1]=a end
 end
 local auxIndex=1
 if skill<450 then for _,id in ipairs(route.sharedTools) do add(required,tostring(id),1) end end
 for _,step in ipairs(steps) do
  if step['end']>skill then
   local guaranteed=math.ceil((step['end']-skill)/3)
   if step.spell then
    while aux[auxIndex] and aux[auxIndex].skill<=skill do
     local spell=aux[auxIndex].spell
     local item=next(spell.out)
     if not item or available(item)+(produced[item] or 0)<1 then craft(spell,1,1) end
     auxIndex=auxIndex+1
    end
    local count=limit<450 and self:GoalCraftCount(step.spell,skill,step['end'],segments,mode) or casts(route,step,skill,mode,primary)
    craft(step.spell,count,guaranteed)
    register(step.spell)
   end
   skill=math.min(450,skill+guaranteed*3)
  end
 end
 for id in pairs(tools) do required[id]=math.max(1,required[id] or 0) end
 local rows={}
 for key,quantity in pairs(required) do
  local info=self.professionData.items[key]
  rows[#rows+1]={key=key,itemId=tonumber(key),name=info.name,source=info.source,sourceDetail=info.sourceDetail,
   scope=craftedReagents[key] and 'bank' or 'bags',cap=0,quantity=quantity}
 end
 return rows
end

function A:SaveRouteChoices(route,choices)
 local char=self.db.characters[self:Character()]
 if not char then return end
 char.routeChoices=char.routeChoices or {}
 local saved
 if choices then
  saved={}
  for _,i in ipairs(choices) do saved[#saved+1]=recipeInterval(route.alternativeRecipes[i]) end
 end
 char.routeChoices[route.id]=saved
 self.routeChoiceCache=nil
 if self.professionGuide then self.professionGuide.dirty=true end
end

-- A book in the bank, a learned spell, a friendly trainer or a tradable book can enable a substitute.
function A:AlternativeSource(spell,route,learned)
 if self:RouteRecipeKnown(spell,route,learned) then return true end
 for _,id in ipairs(self.boundRouteBooks[spell.id] or {}) do
  if self:Have(tostring(id),'bank')>0 then return true end
 end
 if self.routeBooks[spell.id] then return true end
 for _,source in ipairs(self.recipeSources[spell.id] or {}) do
  if source.kind=='trainer' or (source.kind=='vendor' and self.vendorOnlyBooks[spell.id]) then
   local side=self.vendorData[source.index].faction
   if side=='Neutral' or side==UnitFactionGroup('player') then return true end
  end
 end
 return false
end

local function overlaps(a,b)
 return a.start<b['end'] and b.start<a['end']
end

local function withAlternative(route,active,index)
 local candidate=route.alternativeRecipes[index]
 local choices={}
 for _,i in ipairs(active or {}) do
  if i==index then return end
  if not overlaps(route.alternativeRecipes[i],candidate) then choices[#choices+1]=i end
 end
 choices[#choices+1]=index
 table.sort(choices,function(a,b) return route.alternativeRecipes[a].start<route.alternativeRecipes[b].start end)
 return choices
end

-- Identify the steps that actually consume the blocked reagent or require its book.
local function usesRequirement(route,steps,alt,key,skill,onlyReplacement)
 local producers={}
 local function record(spell)
  for id in pairs(spell.out) do producers[id]=producers[id] or spell end
 end
 for _,part in ipairs(route.components) do record(part) end
 local function uses(spell,visited)
  if not spell or visited[spell.id] then return false end
  visited[spell.id]=true
  local book=A.routeBooks[spell.id]
  if (book and tostring(book[1])==key) or spell.reagents[key] then return true end
  for id in pairs(spell.reagents) do if uses(producers[id],visited) then return true end end
  return false
 end
 for _,step in ipairs(steps) do
  if step['end']>skill and overlaps(step,alt) and (not onlyReplacement or step.spell==alt.spell)
      and uses(step.spell,{}) then return true end
  if step.spell then record(step.spell) end
 end
 return false
end

local function needs(rows)
 local result={}
 for _,r in ipairs(rows) do result[r.key]=A:ProfessionNeed(r) end
 return result
end

-- Probe a replacement with normal stack planning. Only publish a route and its quote together.
-- Completed negative AH results are actionable. Transport errors and cancelled scans are not.
function A:FindProfessionDetour(route,skill,original,target,key,forceFresh,tried,preferred)
 local p=self.panels.Professions
 local before=needs(p.materials)
 local unavailable=original.unavailable
 local candidates={}
 tried=tried or {}
 local active=self:RouteChoices(route)
 local limit=self:ProfessionGoalLimit(route,p.learned)
 local currentSteps=self:GoalRouteSteps(route,active,limit)
 local function addCandidate(index,alt)
  if tried[index] or alt.start>=limit or alt['end']<=skill or (preferred and index~=preferred) then return end
  if target and (not overlaps(target,alt) or alt.start>math.max(skill,target.start) or target.spell and target.spell.id==alt.spell.id) then return end
  local first=math.max(skill,alt.start)
  if (alt.spell.requires or 0)>first or (alt.spell.gray or 0)<alt['end'] then return end
  local choices=withAlternative(route,active,index)
  if not choices or not self:AlternativeSource(alt.spell,route,p.learned) then return end
  if key and not usesRequirement(route,currentSteps,alt,key,skill) then return end
  if not key and not target and not preferred then
   local relevant=false
   for missing in pairs(unavailable) do
    if usesRequirement(route,currentSteps,alt,missing,skill) then relevant=true;break end
   end
   if not relevant then return end
  end
  local rows,used=self:ProfessionShoppingRows(route,skill,p.mode.value,p.learned,choices)
  for id,spell in pairs(used) do
   if not (p.usedSpells and p.usedSpells[id]) and not self:AlternativeSource(spell,route,p.learned) then return end
  end
  local after=needs(rows)
  if key and ((after[key] or 0)>0 or (before[key] or 0)==0) then return end
  local improved=0
  for missing in pairs(unavailable) do
   if (after[missing] or 0)<(before[missing] or 0) and usesRequirement(route,currentSteps,alt,missing,skill) then improved=improved+1 end
  end
  if improved==0 and not target and not key and not preferred then return end
  for _,r in ipairs(rows) do
   if after[r.key]>0 and not self:ProfessionAuctionMaterial(r) then
    if after[r.key]>(before[r.key] or 0) then return end
    if r.source~='vendor' and usesRequirement(route,self:GoalRouteSteps(route,choices,limit),alt,r.key,skill,true) then return end
   end
  end
  candidates[#candidates+1]={index=index,choices=choices,improved=improved,
   known=self:RouteRecipeKnown(alt.spell,route,p.learned),rows=rows,needs=after}
 end
 for index,alt in ipairs(route.alternativeRecipes or {}) do addCandidate(index,alt) end
 table.sort(candidates,function(a,b)
  if a.improved~=b.improved then return a.improved>b.improved end
  if a.known~=b.known then return a.known end
  return a.index<b.index
 end)
 local position=0
 local function probe()
  position=position+1
  local candidate=candidates[position]
  if not candidate then
   p.quote=original
   local blocked=key or self:Keys(unavailable)[1]
   local item=blocked and p.byKey[blocked]
   local name=preferred and route.alternativeRecipes[preferred].spell.name or target and target.spell and target.spell.name or item and item.name
   p.routeMessage=self:L('No verified alternative','Nincs igazolt alternatíva')..(name and ' – '..name or '.')
   self.operationResult={text=p.routeMessage,state='partial'}
   self:Notify(p.routeMessage)
   return
  end
  tried[candidate.index]=true
  local alt=route.alternativeRecipes[candidate.index]
  p.routeMessage=self:L('Checking alternative: ','Alternatíva ellenőrzése: ')..alt.spell.name
  p.quote=nil
  local function checked(quote,reason)
   if not quote then p.routeMessage=nil;if reason then self:Notify(reason) end;self:Dirty();return end
   if next(quote.unverified or {}) then
    p.quote=original;p.quoteProgress=nil
    p.routeMessage=self:L('Could not verify the alternative. Refresh prices to retry.','Az alternatíva árát nem sikerült ellenőrizni. Próbáld újra az árkeresést.')
    self:Notify(p.routeMessage);return
   end
   local current=needs(self:ProfessionShoppingRows(route,skill,p.mode.value,p.learned,candidate.choices))
   local function differs(first,second)
    for id,n in pairs(first) do if n~=(second[id] or 0) then return true end end
   end
   if differs(current,candidate.needs) or differs(candidate.needs,current) then
    p.quote=nil;p.quoteProgress=nil
    self:StartProfessionPriceScan(forceFresh,target,key,preferred)
    return
   end
   for item in pairs(quote.unavailable) do
    if not unavailable[item] or usesRequirement(route,self:GoalRouteSteps(route,candidate.choices,limit),alt,item,skill,true) then probe();return end
   end
   if (not target and not key and not preferred) and self:Count(quote.unavailable)>=self:Count(unavailable) then probe();return end
   -- All increased quantities must be covered even when an unrelated original blocker remains.
   for _,row in ipairs(candidate.rows) do
    if quote.unavailable[row.key] and self:ProfessionNeed(row)>(before[row.key] or 0) then probe();return end
   end
   self:SaveRouteChoices(route,candidate.choices)
   p.quote=nil;p.quoteProgress=nil
   self:RefreshProfessionProgress()
   quote.professionPlan=true;quote.goalRevision=p.goalRevision or 0;p.quote=quote
   p.routeMessage=self:L('Alternative: ','Alternatíva: ')..alt.start..'–'..alt['end']..' '..alt.spell.name
   self.operationResult={text=p.routeMessage,state=quote.complete and 'complete' or 'partial'}
   self:Notify(p.routeMessage)
   if next(quote.unavailable) then self:FindProfessionDetour(route,skill,quote,nil,nil,forceFresh,tried) end
  end
  local entries=self:ProfessionQuoteEntries(candidate.rows)
  if #entries==0 then checked({plans={},unavailable={},cost=0,extra=0,at=self:Now(),complete=true});return end
  local ok,err=self:QuoteMaterials(entries,tonumber(p.extra:GetText()),checked,nil,true,not forceFresh,nil,true)
  if not ok then p.quote=original;p.routeMessage=nil;self:Notify(err) end
 end
 probe()
end
