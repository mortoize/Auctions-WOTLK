local A=MortoizesAuctions

-- Cold builds only when choosing a recipe for this route. The stored goal is just a spell ID.
local catalog={}
function A:RememberProfessionRoute(id)
 local owner=self.db.characters[self:Character()]
 if owner and self:ProfessionRoute(id) then owner.selectedProfessionRoute=id end
end
function A:CurrentProfessionRoute()
 local owner=self.db.characters[self:Character()]
 local saved=owner and self:ProfessionRoute(owner.selectedProfessionRoute)
 local name=GetTradeSkillLine and not (IsTradeSkillLinked and IsTradeSkillLinked()) and self:NativeProfessionName(GetTradeSkillLine())
 if saved and (not name or (saved.baseProfession or saved.name)==name) then return saved end
 return self:WorkshopRoute(name) or self:ProfessionRoute('185')
end
function A:GoalRecipes(route)
 if catalog[route] then return catalog[route] end
 local result={}
 for id,data in pairs((self.recipeGoals or {})[route.skillLineId] or {}) do
  result[id]={id=id,name=data[2],requires=data[1],source=data[3],bookID=data[4],bookName=data[5],auctionBook=data[6],books=data[7]}
 end
 local function add(spell)
  if spell and spell.requires and spell.requires>=1 and spell.requires<=450 then
   local existing=result[spell.id]
   if existing and existing.requires==0 then existing.requires=spell.requires end
  end
 end
 for _,step in ipairs(route.steps) do add(step.spell) end
 for _,step in ipairs(route.alternativeRecipes or {}) do add(step.spell) end
 for _,spell in ipairs(route.components or {}) do add(spell) end
 for _,step in ipairs(route.auxiliary or {}) do add(step.spell) end
 for id,offer in pairs(self.trainerGoals[route.skillLineId] or {}) do
  result[id]={id=id,requires=offer[1],name=offer[2],source='trainer',fee=offer[3],teachers=offer[4]}
 end
 catalog[route]=result
 return result
end

function A:CharacterGoalRecipe(route,id)
 local recipe=self:GoalRecipes(route)[id]
 if recipe then return recipe end
 if self.nonRecipeSpells[id] then return end
 for _,recipes in pairs(self.recipeGoals) do if recipes[id] then return end end
 local own=self:RecipeByID(id)
 if type(id)=='number' and own and own.nativeProfession==route.skillLineId and own.source~='Skillet' and own.profession==(route.baseProfession or route.name) then
  return {id=id,name=own.name,requires=0,native=true}
 end
end

local raceMask={Human=1,Orc=2,Dwarf=4,NightElf=8,Scourge=16,Tauren=32,Gnome=64,Troll=128,BloodElf=512,Draenei=1024}
local function allowedBook(book)
 local race=UnitRace and select(2,UnitRace('player'))
 local mask=raceMask[race]
 return not mask or book[4]<=0 or math.floor(book[4]/mask)%2==1
end
function A:GoalTeachingItem(recipe)
 if not recipe.books then return end
 local best,priority
 local owner=self.db.characters[self:Character()] or {}
 for _,book in ipairs(recipe.books) do
  if allowedBook(book) then
   local key=tostring(book[1])
   local owned=self:Have(key,'bank')+(owner.professionPending and owner.professionPending[key] or 0)>0
   local score=owned and 0 or book[3] and 1 or 2
   if not best or score<priority then best,priority=book,score end
  end
 end
 return best
end
function A:GetProfessionGoal(route)
 local owner=self.db and self.db.characters and self.db.characters[self:Character()]
 local saved=owner and owner.professionGoals and owner.professionGoals[route.skillLineId]
 if type(saved)=='table' then
  if saved.spell then
   local recipe=self:CharacterGoalRecipe(route,saved.spell)
   if recipe then
    local book=self:GoalTeachingItem(recipe)
    return self:Integer(saved.rank,1,450) or (book and book[5]>0 and book[5]) or recipe.requires,recipe
   end
   -- Keep an obsolete goal suspended until the player replaces it.
   return 0,{id=saved.spell,name=self:L('Choose another goal','Válassz új célt'),requires=0,invalid=true}
  elseif self:Integer(saved.skill,1,450) then return self:Integer(saved.skill,1,450) end
 end
 return 450
end

local function linkSpell(link)
 return type(link)=='string' and tonumber(link:match('enchant:(%d+)') or link:match('spell:(%d+)'))
end
function A:GoalRecipeKnown(id,learned)
 if IsSpellKnown and IsSpellKnown(id) then return true end
 if not learned or not GetTradeSkillRecipeLink or not GetNumTradeSkills or (IsTradeSkillLinked and IsTradeSkillLinked()) then return false end
 local count=GetNumTradeSkills() or 0
 if count==0 then return false end
 local line=GetTradeSkillLine and GetTradeSkillLine()
 local cache=self.liveGoalRecipes
 if not cache or cache.count~=count or cache.line~=line then
  cache={count=count,line=line,known={}}
  for i=1,count do
   local spell=linkSpell(GetTradeSkillRecipeLink(i))
   if spell then cache.known[spell]=true end
  end
  self.liveGoalRecipes=cache
 end
 return cache.known[id]==true
end

function A:ProfessionGoalLimit(route,learned)
 local limit,recipe=self:GetProfessionGoal(route)
 if not recipe then return limit end
 if recipe.invalid then return 1,recipe,false end
 if learned==nil then learned=select(2,self:ProfessionSkill(route)) end
 if self:GoalRecipeKnown(recipe.id,learned) then return 1,recipe,true end
 if learned and (recipe.teachers or recipe.source=='trainer') then
  -- Live trainer availability includes realm-specific requirements and bonuses.
  if self.goalTrainerOpen and GetNumTrainerServices and GetTrainerServiceItemLink then
   for i=1,GetNumTrainerServices() do
    if linkSpell(GetTrainerServiceItemLink(i))==recipe.id then
     local _,_,state=GetTrainerServiceInfo(i)
     if state=='used' then return 1,recipe,true end
     if state=='available' then return 1,recipe,false end
    end
   end
  end
  -- Engineering Specialization is a permanent Gnome passive. Equipment and buffs do not qualify.
  if route.skillLineId==202 and IsSpellKnown and IsSpellKnown(20593) then limit=math.max(1,limit-15) end
 end
 return math.max(1,limit),recipe,false
end

function A:SaveProfessionGoal(route,kind,value,rank)
 local number=tonumber(value)
 if not number or number%1~=0 then return false end
 if kind=='skill' then
  if not self:Integer(number,1,450) then return false end
 elseif kind~='recipe' or not self:CharacterGoalRecipe(route,number) then return false end
 if rank and (kind~='recipe' or self:CharacterGoalRecipe(route,number).requires~=0 or not self:Integer(rank,1,450) or tonumber(rank)%1~=0) then return false end
 local key=self:Character()
 local owner=self.db.characters[key] or {}
 self.db.characters[key]=owner
 owner.professionGoals=owner.professionGoals or {}
 owner.professionGoals[route.skillLineId]=kind=='skill' and {skill=number} or {spell=number,rank=tonumber(rank)}
 if self.CraftGoalChanged then self:CraftGoalChanged(route) end
 local p=self.panels and self.panels.Professions
 if p and p.route and self:ProfessionRoute(p.route.value).skillLineId==route.skillLineId then
  -- A submitted bid keeps its receipt handler. Future clicks check the goal again.
  local job=self.procurement
  if job and (job.professionScan or (job.buying and job.panel==p and not self.trade)) then self:StopSearch() end
  p.goalRevision=(p.goalRevision or 0)+1
  p.quote=nil;p.quoteProgress=nil
  self:RefreshProfessionProgress(true)
 end
 local guide=self.professionGuide
 if guide then guide.farmCache=nil;guide.dirty=true end
 return true
end

local lastSteps
function A:GoalRouteSteps(route,choices,limit)
 local steps=self:RouteSteps(route,choices)
 if limit==450 then return steps end
 if lastSteps and lastSteps.source==steps and lastSteps.limit==limit then return lastSteps.steps end
 local out={}
 for _,step in ipairs(steps) do
  if step.start>=limit then break end
  if step['end']<=limit then out[#out+1]=step
  else
   local partial={}
   for key,value in pairs(step) do partial[key]=value end
   partial['end']=limit
   out[#out+1]=partial
   break
  end
 end
 lastSteps={source=steps,limit=limit,steps=out}
 return out
end

-- Match the importer's independent-craft probability model on the actual +3 skill lattice.
local counts,size={},0
function A:GoalCraftCount(spell,first,last,segments,mode)
 local key=table.concat({spell.id,first,last,segments},'/')
 local cached=counts[key]
 if not cached then
  local chance,mass={}, {[0]=1}
  local expected=0
  for rank=first,last-1,3 do
   local p=rank<spell.y and 1 or (spell.gray-rank)/(spell.gray-spell.y)
   expected=expected+1/p
   chance[#chance+1]=rank<spell.y and p or math.min(p,rank>=spell.g and .25 or .75)
   mass[#chance]=0
  end
  local attempts,n=0,#chance
  while mass[n]<1-.05/segments do
   for i=n,1,-1 do
    mass[i]=mass[i-1]*chance[i]+mass[i]*(i==n and 1 or 1-chance[i+1])
   end
   mass[0]=mass[0]*(1-chance[1])
   attempts=attempts+1
  end
  cached={expected=math.ceil(expected-1e-9),stocked=attempts}
  if size>=2048 then counts={};size=0 end
  counts[key]=cached;size=size+1
 end
 return mode=='expected' and cached.expected or cached.stocked
end

function A:GoalRecipeSources(spell)
 if not spell or self.recipeSources[spell] then return self.recipeSources[spell] or {} end
 local groups=self.goalTeacherGroups
 for _,offers in pairs(self.trainerGoals) do
  local offer=offers[spell]
  if offer then
   self.goalSourceCache=self.goalSourceCache or {}
   local group=offer[4]
   if not self.goalSourceCache[group] then
    local npcs,rows={},{}
    for _,id in ipairs(groups[group]) do npcs[id]=true end
    for index,v in ipairs(self.vendorData) do
     if npcs[v.id] then rows[#rows+1]={index=index,kind='trainer'} end
    end
    self.goalSourceCache[group]=rows
   end
   return self.goalSourceCache[group]
  end
 end
 for _,entries in pairs(self.recipeGoals or {}) do
  local row=entries[spell]
  if row and (row[4] or row[7]) then
   self.goalVendorCache=self.goalVendorCache or {}
   if self.goalVendorCache[spell] then return self.goalVendorCache[spell] end
   local ids,sources={},{}
   if row[4] then ids[1]=row[4]
   else for _,book in ipairs(row[7]) do if allowedBook(book) then ids[#ids+1]=book[1] end end end
   for i,v in ipairs(self.vendorData) do
    for _,id in ipairs(ids) do
     if v.items[id]~=nil then sources[#sources+1]={index=i,kind='vendor',item=id};break end
    end
   end
   self.goalVendorCache[spell]=sources
   return sources
  end
 end
 return {}
end
