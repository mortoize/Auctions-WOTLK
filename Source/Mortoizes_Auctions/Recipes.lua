-- Native, character-local snapshots: no Skillet or server recipe database required.
local A=MortoizesAuctions
local function itemLink(id) return 'item:'..id..':0:0:0:0:0:0:0' end
local professions={[2259]='Alchemy',[2018]='Blacksmithing',[7411]='Enchanting',[4036]='Engineering',[45357]='Inscription',[25229]='Jewelcrafting',[2108]='Leatherworking',[3908]='Tailoring',[2550]='Cooking',[3273]='First Aid',[2575]='Mining'}
function A:NativeProfessionName(name)
 if not name then return end
 if name=='Smelting' or (GetSpellInfo and GetSpellInfo(2656)==name) then return 'Mining' end
 for spell,english in pairs(professions) do if name==english or (GetSpellInfo and GetSpellInfo(spell)==name) then return english end end
end
-- Read the same base rank for live captures and for the closed-profession browser.
function A:RecipeProfessionRank(profession)
 local localized
 for spell,english in pairs(professions) do
  if english==profession then localized=GetSpellInfo and GetSpellInfo(spell);break end
 end
 for i=1,(GetNumSkillLines and GetNumSkillLines() or 0) do
  local name,header,_,rank,_,_,cap=GetSkillLineInfo(i)
  if not header and (name==profession or name==localized) then return rank,cap end
 end
end
function A:LearnedRecipeProfessions()
 local out={}
 if GetNumSkillLines and GetSkillLineInfo then
  for i=1,GetNumSkillLines() do local name,header=GetSkillLineInfo(i);local profession=not header and self:NativeProfessionName(name);if profession then out[profession]=true end end
 else
  local own=self.db.nativeRecipes and self.db.nativeRecipes[self:Character()]
  for _,r in pairs(own and own.recipes or {}) do out[r.profession]=true end
 end
 return out
end
function A:OwnRecipes()
 local own=self.db.nativeRecipes and self.db.nativeRecipes[self:Character()]
 return own and own.recipes or {}
end
function A:RecipeByID(id)
 return self:OwnRecipes()[tonumber(id) or id]
end
local function captureKnownRecipes(self,work)
 if not self.db or not GetTradeSkillLine or not GetNumTradeSkills or not GetTradeSkillRecipeLink or not GetTradeSkillInfo or not GetTradeSkillNumReagents or not GetTradeSkillReagentInfo or not GetTradeSkillReagentItemLink or not GetTradeSkillItemLink or not GetTradeSkillNumMade then return true end
 if IsTradeSkillLinked and IsTradeSkillLinked() then return true end
 local profession=self:NativeProfessionName(GetTradeSkillLine());if not profession then return true end
 if GetNumSkillLines and not self:LearnedRecipeProfessions()[profession] then return true end
 local count=GetNumTradeSkills();if count>5000 then return true end
 local db=self.db.nativeRecipes or {};local key=self:Character();local record=db[key] or {recipes={},at=self:Now()}
 if work then
  local copy={};for k,v in pairs(db) do copy[k]=v;if not work:Step() then return false end end;db=copy
  copy={};for k,v in pairs(record) do copy[k]=v end;record=copy
  copy={};for k,v in pairs(record.recipes) do copy[k]=v;if not work:Step() then return false end end;record.recipes=copy
 end
 local rank=self:RecipeProfessionRank(profession)
 local route=self:WorkshopRoute(profession)
 local aliases={}
 for oldID,old in pairs(record.recipes) do
  if type(oldID)=='string' and old.source=='Skillet' and old.profession==profession then
   local key=old.name..'/'..((old.link or ''):match('item:%d+') or '')
   aliases[key]=aliases[key] or {};table.insert(aliases[key],oldID)
  end
  if work and not work:Step() then return false end
 end
 local group='Other';local found=false;local complete=true;local size=self:Count(record.recipes)
 for i=1,count do
  local name,kind=GetTradeSkillInfo(i)
  if kind=='header' then group=name
  elseif name then
   local link=GetTradeSkillRecipeLink(i);local id=type(link)=='string' and tonumber(link:match('enchant:(%d+)') or link:match('spell:(%d+)'))
   local reagentCount=GetTradeSkillNumReagents(i)
   if id and reagentCount and reagentCount<=8 then
    local outputLink=GetTradeSkillItemLink(i);local outputID=type(outputLink)=='string' and tonumber(outputLink:match('item:(%d+)'))
    local low,high=GetTradeSkillNumMade(i)
    local r={id=id,name=name:sub(1,160),profession=profession,group=(group or 'Other'):sub(1,100),reagents={},outputs={},link=outputLink or link,texture=GetTradeSkillIcon and GetTradeSkillIcon(i)}
    local valid=type(outputLink)=='string' and (outputID or outputLink:find('enchant:',1,true))~=nil
    if outputID then
     low=self:Integer(low,1,2000);high=self:Integer(high,1,2000)
     if not low or not high or high<low then valid=false else r.outputs={{outputID,low,high}};r.nummade=low;r.maxmade=high end
    end
    for j=1,reagentCount do
     local reagentName,_,needed=GetTradeSkillReagentInfo(i,j);local reagentLink=GetTradeSkillReagentItemLink(i,j)
     local item=type(reagentLink)=='string' and tonumber(reagentLink:match('item:(%d+)'));needed=self:Integer(needed,1,2000)
     if not item or not reagentName or not needed then valid=false;break end
     r.reagents[#r.reagents+1]={item,needed,reagentName:sub(1,160)}
     r[#r+1]={link=itemLink(item),name=reagentName:sub(1,160),needed=needed}
    end
    if valid and (record.recipes[id] or size<3000) then
     r.nativeIndex=i;r.spellLink=link
     r.description=GetTradeSkillDescription and GetTradeSkillDescription(i)
     local cooldown=GetTradeSkillCooldown and GetTradeSkillCooldown(i)
     if cooldown and cooldown>0 then r.cooldownUntil=self:Now()+cooldown end
     if GetTradeSkillTools then
      local tools={GetTradeSkillTools(i)};local names={}
      for j=1,#tools,2 do names[#names+1]=tools[j] end
      r.tools=table.concat(names,', ')
     end
     r.nativeProfession=route and route.skillLineId
     r.difficulty=kind
     r.difficultyRank=rank
     if work then
      local currentName,currentKind=GetTradeSkillInfo(i)
      if currentName~=name or currentKind~=kind or GetTradeSkillRecipeLink(i)~=link then work:Changed();return false end
     end
     local previous=record.recipes[id]
     if not previous then size=size+1 end
     local alias=r.name..'/'..((r.link or ''):match('item:%d+') or '')
     for _,oldID in ipairs(aliases[alias] or {}) do record.recipes[oldID]=nil;size=size-1 end
     aliases[alias]=nil
     record.recipes[id]=r;found=true
    else complete=false end
   else complete=false end
  end
  if work and not work:Step(true) then return false end
 end
 if work and not work:Valid() then work:Changed();return false end
 if found then
  record.at=self:Now();db[key]=record
  local function sizeAll()
   local n=0
   for _,v in pairs(db) do
    if work then for _ in pairs(v.recipes) do n=n+1;if not work:Step() then return end end
    else n=n+self:Count(v.recipes) end
   end
   return n
  end
  while true do
   local total=sizeAll();if not total then return false end
   if self:Count(db)<=8 and total<=12000 then break end
   local oldest,at;for k,v in pairs(db) do if k~=key and (not at or v.at<at) then oldest=k;at=v.at end end
   if not oldest then break end;db[oldest]=nil
  end
  if work and not work:Valid() then work:Changed();return false end
  self.crafterIndex=nil;self.db.nativeRecipes=db
  if work then work.map=db;work.record=record;work.recipes=record.recipes end
 end
 if not work and self.recipePicker and self.recipePicker:IsShown() then self.recipePicker.catalog=self:RecipeCatalog();self:RenderRecipePicker() end
 return complete and count>0
end
function A:ExpandCraftHeaders()
 if not GetNumTradeSkills or not ExpandTradeSkillSubClass or (IsTradeSkillLinked and IsTradeSkillLinked()) then return end
 for i=1,GetNumTradeSkills() do
  local _,kind,_,open=GetTradeSkillInfo(i)
  if kind=='header' and not open then ExpandTradeSkillSubClass(0);return end
 end
end
local function higherItemLevel(a,b)
 local left,right=a.itemLevel or -1,b.itemLevel or -1
 if left~=right then return left>right end
 if a.name~=b.name then return a.name<b.name end
 return tostring(a.index)<tostring(b.index)
end

local function teachingBooks(id,recipe)
 if type(id)=='number' then return A.bookForRecipe[id] end
 local output=recipe.outputs and recipe.outputs[1]
 local spell=output and A.taughtSpellForOutput[output[1]]
 if spell and GetSpellInfo and GetSpellInfo(spell)==recipe.name then return A.bookForRecipe[spell] end
end
function A:RecipeCatalog()
 local out={};for name in pairs(self:LearnedRecipeProfessions()) do out[name]={} end
 for id,r in pairs(self:OwnRecipes()) do
  local rows=out[r.profession]
  if rows then
   local books=teachingBooks(id,r)
   local multiple=type(books)=='table'
   local book=multiple and books[1] or books
   local level=book and self.bookItemLevel[book]
   local low=multiple and self.bookItemLevel[books[#books]] or level
   rows[#rows+1]={index=id,name=r.name,group=r.group or 'Other',link=r.link,texture=r.texture,recipe=r,
    book=book,itemLevel=level,levelText=level and (low~=level and low..'–'..level or tostring(level)) or '—'}
  end
 end
 for _,rows in pairs(out) do table.sort(rows,higherItemLevel) end
 return out
end
function A:SelectedRecipe()
 local f=self.recipePicker;return f and self:RecipeByID(f.selectedIndex)
end
function A:RecipeMaterials(crafts,queue,ordered)
 local required,produced,names={},{},{}
 if #crafts==0 or #crafts>500 then return nil,'invalid-queue' end
 for _,craft in ipairs(crafts) do
  local r=self:RecipeByID(craft.id);local count=self:Integer(craft.count,1,2000)
  if not r or not count then return nil,'invalid-recipe' end
  for _,v in ipairs(r.reagents) do
   local need=v[2]*count
   if ordered then
    local covered=math.min(need,produced[v[1]] or 0)
    need=need-covered;produced[v[1]]=(produced[v[1]] or 0)-covered
   end
   required[v[1]]=(required[v[1]] or 0)+need;names[v[1]]=v[3]
  end
  if queue then for _,v in ipairs(r.outputs) do produced[v[1]]=(produced[v[1]] or 0)+v[2]*count end end
 end
 local entries={}
 for _,id in ipairs(self:Keys(required)) do
  local quantity=math.max(0,required[id]-(not ordered and produced[id] or 0))
  if quantity>2000 then return nil,self:L('A material exceeds the 2000-item list limit.','Egy anyag meghaladja a lista 2000 darabos korlátját.') end
  if quantity>0 then entries[#entries+1]={key=tostring(id),link=itemLink(id),name=names[id] or tostring(id),quantity=quantity,cap=0,scope='bags'} end
 end
 if #entries==0 then return nil,self:L('No external materials are required.','Nincs külső alapanyagigény.') end
 return entries
end
function A:SaveImportedMaterials(entries,signature,title,recipe)
 if self.scan or self.procurement or self.trade then return self:Notify(self:L('Stop the current acquisition before importing.','Importálás előtt állítsd le a futó beszerzést.')) end
 local name=title:sub(1,64);local owner=self:Character()
 local oldName='Skillet queue - '..UnitName('player')
 local function matches(list,candidate)
  if not list or ((list.importOwner or list.skilletOwner)~=owner and candidate~=oldName) then return false end
  if recipe then local previous=self:ListRecipe(list);return previous and previous.identity==recipe.identity end
  return (list.importSignature or list.skilletSignature)==signature
 end
 local previous,old
 -- Prefer the canonical name; deterministic selection for older duplicate imports.
 if matches(self.db.lists[name],name) then previous=name;old=self.db.lists[name]
 else
  local names=self:Keys(self.db.lists);table.sort(names)
  for _,candidate in ipairs(names) do if matches(self.db.lists[candidate],candidate) then previous=candidate;old=self.db.lists[candidate];break end end
 end
 if old then
  if recipe then
   local prior=self:ListRecipe(old)
   local by={};for _,row in ipairs(old) do by[row.key]=row end
   for _,row in ipairs(entries) do
    local was=by[row.key]
    if was then row.cap=was.cap;row.scope=was.scope end
   end
   local generated=prior.name:sub(1,48)..' ×'..prior.count
   if previous~=generated then name=previous end
  elseif signature:match('^auctions%-queue/') then
   local by={};for _,row in ipairs(old) do by[row.key]=row end
   for _,row in ipairs(entries) do
    local prior=by[row.key];if prior then row.cap=prior.cap;row.scope=prior.scope end
   end
   name=previous
  else entries=self:Copy(old) end
 end
 local base=name;local suffix=1
 while self.db.lists[name] and name~=previous do suffix=suffix+1;name=base:sub(1,54)..' ('..suffix..')' end
 entries.importSignature=signature;entries.importOwner=owner
 if recipe then entries.recipe=recipe end
 if previous and previous~=name and not self.db.lists[name] then
  self.db.lists[name]=entries;self.db.lists[previous]=nil
 elseif not self:SaveList(name,entries) then return self:Notify(self:L('Shopping list limit reached.','Elérted a bevásárlólisták korlátját.')) end
 self.lastImportedListName=name;self.lastSkilletListName=name
 self:SnapshotBags(false)
 if self.ah then
  self:ShowWindow('Lists');local p=self.panels.Lists;p.name:SetText(name);p.selector:SetValue(name);p.quote=nil;p.quoteProgress=nil;p.table.offset=0
  local first=entries[1];if first then p.item:SetText(self:DisplayItem(first));p.qty:SetText(first.quantity);p.cap:SetText(self:GoldInput(first.cap));p.scope:SetValue(first.scope or 'bags') end
  self:Dirty();local started,why=self:StartListPriceScan();if not started then self:Notify(why) end
 else self:Notify(self:L('Saved for the auction house: ','Elmentve az aukciós beszerzéshez: ')..name) end
 return true
end

function A:RecipeIdentity(r)
 return r.profession..':'..r.name..':'..((r.link or ''):match('item:%d+') or (r.link or ''):match('enchant:%d+') or '')
end
function A:ImportRecipe(id,count)
 id=tonumber(id) or id;count=self:Integer(count,1,2000)
 local r=self:RecipeByID(id);if not r or not count or not self:LearnedRecipeProfessions()[r.profession] then return end
 local entries,why=self:RecipeMaterials({{id=id,count=count}})
 if not entries then return self:Notify(why) end
 return self:SaveImportedMaterials(entries,'recipe:'..self:RecipeIdentity(r),r.name,{id=id,identity=self:RecipeIdentity(r),name=r.name,link=r.link,count=count,reagents=self:Copy(r.reagents),nummade=r.nummade,maxmade=r.maxmade})
end
function A:ListRecipe(list)
 if not list then return end
 if list.recipe then
  for _,reagent in ipairs(list.recipe.reagents or {}) do
   for _,row in ipairs(list) do if row.key==tostring(reagent[1]) then row.quantity=reagent[2]*list.recipe.count;row.fromRecipeList=true;row.recipeCredit=nil end end
  end
  return list.recipe
 end
 -- Recover older imports from their stable recipe identity, never the first reagent.
 local identity,count=(list.importSignature or ''):match('^recipe:(.*):(%d+)$')
 if not identity or list.importOwner~=self:Character() then return end
 for id,r in pairs(self:OwnRecipes()) do
  if self:RecipeIdentity(r)==identity then
   list.recipe={id=id,identity=identity,name=r.name,link=r.link,count=tonumber(count),reagents=self:Copy(r.reagents),nummade=r.nummade,maxmade=r.maxmade}
   return self:ListRecipe(list)
  end
 end
end
function A:NormalizeRecipeListName(p)
 local name=p.name:GetText();local list=self.db.lists[name];local recipe=self:ListRecipe(list)
 if not recipe or list.importOwner~=self:Character() then return end
 local generated=recipe.name:sub(1,48)..' ×'..recipe.count
 local target=recipe.name:sub(1,64)
 if name~=generated or self.db.lists[target] then return end
 if self:ListBusy() then return end
 self.db.lists[target]=list;self.db.lists[name]=nil
 p.name:SetText(target);p.selector:SetValue(target);p.quote=nil;p.quoteProgress=nil;p.recipeList=nil
 if self.lastImportedListName==name then self.lastImportedListName=target end
end
function A:ResizeRecipeList(p)
 if self:ListBusy() then return end
 local name=p.name:GetText();local list=self.db.lists[name];local recipe=self:ListRecipe(list)
 if p.recipeList~=list then return end
 local count=self:Integer(p.crafts:GetText(),1,2000)
 if not recipe then return end
 if not count then p.crafts:SetText(recipe.count);return end
 if count==recipe.count then if self.ah and not p.quote then self:QueueListPricing() end;return end
 local entries={};local old={};for _,row in ipairs(list) do old[row.key]=row end
 for _,reagent in ipairs(recipe.reagents or {}) do
  local key=tostring(reagent[1]);local total=reagent[2]*count
  if total>2000 then p.crafts:SetText(recipe.count);return self:Notify(self:L('A material exceeds the 2000-item list limit.','Egy anyag meghaladja a lista 2000 darabos korlátját.')) end
  local row=self:Copy(old[key] or {key=key,link=itemLink(reagent[1]),name=reagent[3],cap=0,scope='bags'})
  row.recipeCredit=nil;row.quantity=total;entries[#entries+1]=row
 end
 if #entries==0 then return end
 entries.recipe=self:Copy(recipe);entries.recipe.count=count
 entries.importOwner=list.importOwner;entries.importSignature='recipe:'..recipe.identity
 local target=name
 self.db.lists[target]=entries
 p.recipeList=nil
 p.quote=nil;p.quoteProgress=nil;p.table.offset=0;self.selected=nil
 self.lastImportedListName=target;self:SnapshotBags(false);self:Dirty()
 if self.ah then local ok,why=self:StartListPriceScan();if not ok then self:Notify(why) end end
end
-- Only our native event route yields. Public/manual captures retain their exact
-- synchronous return contract, including wrappers installed by other addons.
local synchronousCapture=function(self)
 self:InvalidateNativeRecipeCapture()
 return captureKnownRecipes(self)
end
A.CaptureKnownRecipes=synchronousCapture
local events=CreateFrame('Frame')
local captureEpoch=0
local activeCapture
local hooks={}
local setters={'SetTradeSkillSubClassFilter','SetTradeSkillInvSlotFilter','TradeSkillOnlyShowMakeable','ExpandTradeSkillSubClass','CollapseTradeSkillSubClass','CloseTradeSkill','SetTradeSkillItemNameFilter'}
local getters={'GetTradeSkillLine','IsTradeSkillLinked','GetNumTradeSkills','GetTradeSkillRecipeLink','GetTradeSkillInfo','GetTradeSkillNumReagents','GetTradeSkillReagentInfo','GetTradeSkillReagentItemLink','GetTradeSkillItemLink','GetTradeSkillNumMade','GetTradeSkillIcon','GetTradeSkillDescription','GetTradeSkillCooldown','GetTradeSkillTools','GetNumSkillLines','GetSkillLineInfo','GetSpellInfo'}
local function cancelCapture(retry)
 captureEpoch=captureEpoch+1
 local work=activeCapture
 activeCapture=nil
 if work and A.jobs.nativeRecipes==work.co then A.jobs.nativeRecipes=nil end
 if work and retry then events.pending=events.pending or .05 end
end
-- Both own recipe writers invalidate a private draft, even when updating fields
-- in place. No revision or coroutine is persisted in the recipe book.
function A:InvalidateNativeRecipeCapture() cancelCapture(true) end
local function installCaptureHooks()
 if type(hooksecurefunc)~='function' then return false end
 for i,name in ipairs(setters) do
  local fn=_G[name]
  if type(fn)~='function' then
   if i<=6 then return false end
  elseif hooks[name]~=fn then
   -- A replaced setter has unknown ownership. A new job must stay synchronous.
   if hooks[name] then return false end
   hooksecurefunc(name,function()
    if name=='CloseTradeSkill' then cancelCapture(false);events.closed=true;events.pending=nil;events.openWorkshop=nil
    else cancelCapture(true) end
   end)
   hooks[name]=_G[name]
  end
 end
 return true
end
local function newCapture()
 if A.CaptureKnownRecipes~=synchronousCapture or not installCaptureHooks() then return end
 if not A.db or type(GetNumTradeSkills)~='function' or type(GetTradeSkillLine)~='function' or type(IsTradeSkillLinked)~='function' then return end
 for i=4,10 do if type(_G[getters[i]])~='function' then return end end
 if IsTradeSkillLinked() then return end
 local raw=GetTradeSkillLine();local profession=A:NativeProfessionName(raw)
 if not profession then return end
 local map=A.db.nativeRecipes;local key=A:Character();local record=map and map[key]
 local rank,cap=A:RecipeProfessionRank(profession)
 local work={epoch=captureEpoch,db=A.db,map=map,key=key,record=record,recipes=record and record.recipes,
  raw=raw,profession=profession,count=GetNumTradeSkills(),rank=rank,cap=cap,owners={},steps=0}
 for _,name in ipairs(getters) do work.owners[name]=_G[name] or false end
 for _,name in ipairs(setters) do work.owners[name]=_G[name] or false end
 work.search=TradeSkillFrameEditBox;work.searchGetter=work.search and work.search.GetText
 work.searchText=work.searchGetter and work.search:GetText()
 function work:Changed()
  if activeCapture==self then cancelCapture(true) end
 end
 function work:Owned()
  if activeCapture~=self or captureEpoch~=self.epoch or A.jobs.nativeRecipes~=self.co or A.db~=self.db or A:Character()~=self.key then return false end
  if A.CaptureKnownRecipes~=synchronousCapture or A.db.nativeRecipes~=self.map or (self.map and self.map[self.key])~=self.record or (self.record and self.record.recipes)~=self.recipes then return false end
  for name,owner in pairs(self.owners) do if (_G[name] or false)~=owner then return false end end
  if TradeSkillFrameEditBox~=self.search or (self.search and self.search.GetText)~=self.searchGetter then return false end
  return true
 end
 function work:Valid()
  if not self:Owned() then return false end
  if self.searchGetter and self.search:GetText()~=self.searchText then return false end
  if IsTradeSkillLinked() or GetTradeSkillLine()~=self.raw or A:NativeProfessionName(self.raw)~=self.profession or GetNumTradeSkills()~=self.count then return false end
  local currentRank,currentCap=A:RecipeProfessionRank(self.profession)
  -- Native getters may reenter the event/filter or book writer callbacks.
  return currentRank==self.rank and currentCap==self.cap and self:Owned()
 end
 function work:Step(row)
  if activeCapture~=self or captureEpoch~=self.epoch then return false end
  self.steps=self.steps+1
  if self.steps>=(row and 64 or 512) or (debugprofilestop and debugprofilestop()-self.started>=2) then
   if not self:Valid() then self:Changed();return false end
   self.steps=0;A:Yield();self.started=debugprofilestop and debugprofilestop() or 0
   if not self:Valid() then self:Changed();return false end
  end
  return true
 end
 return work
end
local function finishCapture(captured,epoch)
 if epoch~=captureEpoch then return end
 if events.openWorkshop and GetTradeSkillLine and not (IsTradeSkillLinked and IsTradeSkillLinked()) then
  local route=A:WorkshopRoute(A:NativeProfessionName(GetTradeSkillLine()))
  if route then
   events.openWorkshop=nil;A.liveWorkshop=route.baseProfession or route.name
   A:InstallProfessionPresenters();A:ShowRecipePicker(route.id,true)
  end
 end
 A:ProfessionProgressChanged()
 if (not captured or events.openWorkshop) and (events.retries or 0)<4 then
  events.retries=(events.retries or 0)+1;events.pending=.5
 else events.openWorkshop=nil end
end
for _,event in ipairs({'TRADE_SKILL_SHOW','TRADE_SKILL_UPDATE','SKILL_LINES_CHANGED'}) do events:RegisterEvent(event) end
events:RegisterEvent('TRADE_SKILL_CLOSE')
events:SetScript('OnEvent',function(_,event)
 cancelCapture(false)
 local epoch=captureEpoch
 A.liveGoalRecipes=nil
 if event=='TRADE_SKILL_CLOSE' then
  events.closed=true;events.openWorkshop=nil;events.pending=nil;A:EndWorkshopSession();return
 end
 if not A.initialized then return end
 if event=='TRADE_SKILL_SHOW' then
  events.closed=nil
  local own=A:OpenWorkshopProfession()
  if epoch~=captureEpoch then return end
  if not own then A:EndWorkshopSession() end
  local name=GetTradeSkillLine and GetTradeSkillLine()
  if epoch~=captureEpoch then return end
  if (IsTradeSkillLinked and IsTradeSkillLinked()) or (not own and name and name~='' and name~='UNKNOWN' and name~=UNKNOWN) then
   A.configWorkshop=nil
   if A.recipePicker and A.recipePicker:IsShown() then A.recipePicker:Hide() end
   events.openWorkshop=nil
  else events.openWorkshop=true end
  A.liveWorkshop=own
  A:InstallProfessionPresenters()
 end
 if epoch~=captureEpoch then return end
 events.pending=events.pending or .05;events.retries=0
end)
function A:CancelWorkshopOpening() events.openWorkshop=nil end
local function beginCapture(nativeEvent)
   if events.openWorkshop then A:ExpandCraftHeaders() end
   if events.closed then return end
   local epoch=captureEpoch
   local work=newCapture()
   if epoch~=captureEpoch or events.closed then return end
   if work then
    activeCapture=work
    A:Job('nativeRecipes',function()
     work.started=debugprofilestop and debugprofilestop() or 0
     if not work:Valid() then work:Changed();return end
     local captured=captureKnownRecipes(A,work)
     if not work:Valid() then work:Changed();return end
     activeCapture=nil
     A.jobs.nativeRecipes=nil
     if A.recipePicker and A.recipePicker:IsShown() then A.recipePicker.catalog=A:RecipeCatalog();A:RenderRecipePicker() end
     finishCapture(captured,work.epoch)
    end)
    work.co=A.jobs.nativeRecipes
    -- Present the existing book immediately, with a reading status. Native
    -- controls stay usable; closing this host cancels via native close/session.
    if nativeEvent and events.openWorkshop then
     local route=A:WorkshopRoute(work.profession)
     if route then
      events.openWorkshop=nil;A.liveWorkshop=route.baseProfession or route.name
      A:InstallProfessionPresenters();A:ShowRecipePicker(route.id,true)
     end
    end
   else
    local captured=A:CaptureKnownRecipes()
    if nativeEvent then finishCapture(captured,captureEpoch) end
    return captured
   end
end
-- Own UI refreshes consume the existing book immediately, then the ordinary
-- current-view notifications consume the atomic completed book. No delayed
-- callback retains or retargets the initiating frame/route/selection.
function A:RequestKnownRecipes()
 if events.closed then return self:CaptureKnownRecipes() end
 if activeCapture and activeCapture:Valid() then return end
 if activeCapture then cancelCapture(false) end
 events.pending=nil;events.retries=0
 return beginCapture(false)
end
events:SetScript('OnUpdate',function(_,dt)
 if activeCapture and A.jobs.nativeRecipes~=activeCapture.co then
  -- Core owns resume/error handling. Drop an errored or externally cancelled
  -- draft here as well; it must not retain an abandoned private recipe graph.
  cancelCapture(false)
  if A.recipePicker and A.recipePicker:IsShown() then A:RenderRecipePicker() end
  if (events.retries or 0)<4 then events.retries=(events.retries or 0)+1;events.pending=.5 end
 end
 if events.closed then events.pending=nil;return end
 if events.pending then events.pending=events.pending-dt
  if events.pending<=0 then
   events.pending=nil
   beginCapture(true)
  end
 end
end)

-- Gross replacement cost: owned materials are valuable too. No scans or purchase plans here.
function A:CraftPrice(key)
 local _,it,_,market=self:TooltipReference(tostring(key))
 if it and it.available and it.minimum and it.minimum>0 and it.lastSeen and self:Now()-it.lastSeen<=self.db.settings.days*86400 then
  return it.minimum,it.lastSeen,it.coverage~='complete',market
 end
end
function A:RecipeCost(recipe)
 if not recipe or #(recipe.outputs or {})~=1 or #(recipe.reagents or {})==0 then return end
 local output=recipe.outputs[1];local low,high=tonumber(output[2]),tonumber(output[3] or output[2])
 if not low or low<=0 or not high or high<low then return end
 local cost={recipe=recipe,output=tostring(output[1]),total=0,missing=0,oldest=self:Now(),partial=false,markets={}}
 for _,reagent in ipairs(recipe.reagents) do
  local unit,at,partial,market=self:CraftPrice(reagent[1])
  if unit then cost.markets[market]=true;cost.total=cost.total+unit*reagent[2];cost.oldest=math.min(cost.oldest,at);cost.partial=cost.partial or partial
  else cost.missing=cost.missing+1 end
 end
 if cost.missing==0 then cost.unitLow=cost.total/high;cost.unitHigh=cost.total/low end
 local at,partial,market
 cost.buy,at,partial,market=self:CraftPrice(cost.output)
 if at then cost.markets[market]=true;cost.oldest=math.min(cost.oldest,at);cost.partial=cost.partial or partial end
 return cost
end
function A:CraftCostForItem(key)
 -- Character-local learned recipes only; bounded at 3000 by recipe capture.
 local id=tostring(key):match('^%d+');if not id or id~=tostring(key) then return end
 local learned=self:LearnedRecipeProfessions();local best
 for _,recipe in pairs(self:OwnRecipes()) do
  if learned[recipe.profession] and #(recipe.outputs or {})==1 and tostring(recipe.outputs[1][1])==id then
   local cost=self:RecipeCost(recipe)
   if cost and (not best or cost.missing<best.missing or (cost.missing==best.missing and cost.total/recipe.outputs[1][2]<best.total/best.recipe.outputs[1][2])) then best=cost end
  end
 end
 return best
end
function A:CraftCostText(cost)
 if not cost then return self:L('No item cost estimate','Nincs tárgyköltség-becslés'),'' end
 if cost.missing>0 then return self:L('Materials: missing prices: ','Alapanyag: hiányzó árak: ')..cost.missing,self:L('Known subtotal / craft: ','Ismert részösszeg / craft: ')..self:Money(cost.total) end
 local range=self:Money(math.ceil(cost.unitLow))
 if cost.unitHigh~=cost.unitLow then range=range..' – '..self:Money(math.ceil(cost.unitHigh)) end
 local detail=self:L('Finished item: no price','Késztermék: nincs ár')
 if cost.buy then
  detail=self:L('Buy / item: ','Készen / db: ')..self:Money(cost.buy)
  if cost.buy>cost.unitHigh then detail=detail..self:L(' | Craft saves at least ',' | Craft előnye legalább ')..self:Money(math.floor(cost.buy-cost.unitHigh))
  elseif cost.buy<cost.unitLow then detail=detail..self:L(' | Buying saves at least ',' | Vétel előnye legalább ')..self:Money(math.floor(cost.unitLow-cost.buy))
  else detail=detail..self:L(' | Equal / yield-dependent',' | Azonos / kihozatalfüggő') end
 end
 return self:L('Materials / item: ','Alapanyag / db: ')..range,detail
end
function A:AddCraftCostTooltip(tip,key)
 local cost=self:CraftCostForItem(key);if not cost then return end
 local first,second=self:CraftCostText(cost)
 tip:AddLine(self:L('Craft or buy • ','Craft vagy vétel • ')..cost.recipe.name,1,.82,0)
 tip:AddLine(first,.9,.9,.9,true);tip:AddLine(second,.9,.9,.9,true)
 tip:AddLine(self:L('Cached AH estimate; oldest price: ','Mentett AH-becslés; legrégebbi ár: ')..math.floor((self:Now()-cost.oldest)/60)..self:L(' min',' perc')..(cost.partial and self:L('; partial sample','; részleges minta') or ''),.6,.7,.8,true)
 local markets=self:Keys(cost.markets);table.sort(markets)
 tip:AddLine(self:L('Price cache: ','Árcache: ')..table.concat(markets,', '),.6,.7,.8,true)
 tip:AddLine(self:L('Gross materials, including owned stock. No procs, cooldown or vendor discounts.','Teljes alapanyagérték, saját készlettel együtt. Proc, cooldown és vendorár-kedvezmény nélkül.'),.6,.7,.8,true)
end
