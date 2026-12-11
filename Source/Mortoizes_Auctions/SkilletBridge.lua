-- Optional queue adapter. Recipe reagents and yields always come from native profession snapshots.
local A=MortoizesAuctions
function A:HasSkillet()
 return type(Skillet)=='table' and type(Skillet.stitch)=='table' and type(Skillet.stitch.DecodeRecipe)=='function' and type(Skillet.GetPlayerQueues)=='function'
end
function A:CaptureSkilletRecipes()
 self:InvalidateNativeRecipeCapture()
 if not self.db or not self:HasSkillet() then return end
 local data=Skillet.db and Skillet.db.server and Skillet.db.server.recipes
 data=data and data[UnitName('player')];if type(data)~='table' then return end
 local learned=self:LearnedRecipeProfessions();local db=self.db.nativeRecipes or {};local key=self:Character()
 local record=db[key] or {recipes={},at=self:Now()};local size=self:Count(record.recipes);local visited=0;local changed=false
 -- Build only when a decoded recipe misses its direct ID. Unique identities
 -- avoid a full book scan for each row; ambiguous names keep the original
 -- live pairs-order choice, including after insertions resize the table.
 local byName,ambiguous,unindexedBook
 local function indexRecipe(r)
  if type(r)~='table' or getmetatable(r)~=nil then unindexedBook=true;return end
  if type(r.profession)~='string' or type(r.name)~='string' then return end
  local names=byName[r.profession];if not names then names={};byName[r.profession]=names end
  local outputs=names[r.name];if not outputs then outputs={};names[r.name]=outputs end
  local link=r.link or ''
  if type(link)~='string' then outputs.unindexed=true;return end
  local output=link:match('item:%d+') or false
  local previous=outputs[output]
  outputs[output]=previous and previous~=r and ambiguous or r
 end
 local function findRecipe(profession,recipe)
  if not byName then
   byName={};ambiguous={}
   for _,r in pairs(record.recipes) do indexRecipe(r) end
  end
  if not unindexedBook then
   local names=byName[profession];local outputs=names and names[recipe.name]
   if not outputs then return end
   local existing=outputs[recipe.link:match('item:%d+') or false]
   if existing~=ambiguous and not outputs.unindexed then return existing end
  end
  for _,v in pairs(record.recipes) do
   if v.profession==profession and v.name==recipe.name and (v.link or ''):match('item:%d+')==recipe.link:match('item:%d+') then return v end
  end
 end
 for profession,recipes in pairs(data) do
  if type(profession)=='string' and type(recipes)=='table' and learned[profession] then
   for _,encoded in pairs(recipes) do
    visited=visited+1;if visited>5000 then break end
    if type(encoded)=='string' then
     local ok,recipe=pcall(Skillet.stitch.DecodeRecipe,Skillet.stitch,encoded)
     if ok and type(recipe)=='table' and type(recipe.name)=='string' and type(recipe.link)=='string' and #recipe<=8 then
      local spell=tonumber(recipe.link:match('enchant:(%d+)') or recipe.link:match('spell:(%d+)'))
      local output=tonumber(recipe.link:match('item:(%d+)'))
      local id=spell or ('skillet:'..profession..':'..recipe.name:sub(1,160)..':'..tostring(output))
      local existing=record.recipes[id]
      if not existing then existing=findRecipe(profession,recipe) end
      if existing and (not existing.difficulty or existing.skillSource=='Skillet') and recipe.difficulty then
       existing.difficulty=recipe.difficulty;existing.skillSource='Skillet'
      end
      if not existing and size<3000 and (spell or output) then
       local groups=self.db.skilletGroups and self.db.skilletGroups[key..'|'..profession]
       local group=groups and groups.groups[recipe.name..'|'..(recipe.link:match('item:%d+') or recipe.link:match('enchant:%d+') or '')]
       if not group and output then local _,_,_,_,_,class,subclass=GetItemInfo(recipe.link);group=subclass or class end
       local r={id=id,name=recipe.name:sub(1,160),profession=profession,group=group or 'Other',source='Skillet',link=recipe.link:sub(1,400),texture=recipe.texture,reagents={},outputs={}}
       r.difficulty=recipe.difficulty;r.skillSource='Skillet'
       local valid=true
       for _,v in ipairs(recipe) do
        local item=type(v.link)=='string' and tonumber(v.link:match('item:(%d+)'));local amount=self:Integer(v.needed,1,2000)
        if not item or not amount or type(v.name)~='string' then valid=false;break end
        r.reagents[#r.reagents+1]={item,amount,v.name:sub(1,160)};r[#r+1]={link=v.link:sub(1,400),name=v.name:sub(1,160),needed=amount}
       end
       if output then
        local made=self:Integer(recipe.nummade,1,2000)
        if not made then valid=false else r.outputs={{output,1,made}};r.nummade=1;r.maxmade=made;r.yieldEstimated=made>1 end
       end
       if valid then record.recipes[id]=r;if byName then indexRecipe(r) end;size=size+1;changed=true end
      end
     end
    end
   end
  end
 end
 if changed then
  record.at=self:Now();db[key]=record
  local function total() local n=0;for _,v in pairs(db) do n=n+self:Count(v.recipes) end;return n end
  while self:Count(db)>8 or total()>12000 do
   local oldest,at;for k,v in pairs(db) do if k~=key and (not at or v.at<at) then oldest=k;at=v.at end end
   if not oldest then break end;db[oldest]=nil
  end
  self.crafterIndex=nil;self.db.nativeRecipes=db
 end
end
function A:ResolveSkilletRecipe(profession,recipe)
 if type(recipe)~='table' or not self:LearnedRecipeProfessions()[profession] then return end
 local direct=type(recipe.link)=='string' and tonumber(recipe.link:match('enchant:(%d+)') or recipe.link:match('spell:(%d+)'))
 local r=direct and self:RecipeByID(direct)
 if r and r.profession==profession then return direct end
 local output=type(recipe.link)=='string' and tonumber(recipe.link:match('item:(%d+)'))
 local found
 for id,row in pairs(self:OwnRecipes()) do
  if row.profession==profession and row.name==recipe.name then
   local matches=not output
   for _,v in ipairs(row.outputs) do if v[1]==output then matches=true end end
   if matches then if found then return nil end;found=id end
  end
 end
 return found
end
function A:ReadSkilletMaterials(mode)
 if mode~='queue' or not self:HasSkillet() then return nil,self:L('Compatible Skillet queue is not available.','Nem érhető el kompatibilis Skillet gyártási sor.') end
 self:CaptureSkilletRecipes()
 local queues=Skillet:GetPlayerQueues();if type(queues)~='table' then return nil,'invalid-queue' end
 local crafts,signature={}, {'skillet-queue'}
 for _,profession in ipairs(self:Keys(queues)) do
  for _,entry in ipairs(queues[profession]) do
   if #crafts>=500 then return nil,'invalid-queue' end
   local count=self:Integer(entry.numcasts,1,2000)
   local recipe=Skillet.stitch:DecodeRecipe(entry.recipe)
   local id=self:ResolveSkilletRecipe(profession,recipe)
   if not id or not count then return nil,self:L('Open the profession to read this queue recipe first: ','Nyisd meg a szakmát ennek a sorreceptnek a beolvasásához: ')..tostring(recipe and recipe.name or '?') end
   crafts[#crafts+1]={id=id,count=count};signature[#signature+1]=self:RecipeIdentity(self:RecipeByID(id))..':'..count
  end
 end
 local entries,why=self:RecipeMaterials(crafts,true)
 if not entries then return nil,why end
 return entries,table.concat(signature,'\n'),'Skillet: '..self:L('Crafting queue','Gyártási sor')..' ('..#crafts..')'
end
function A:ImportSkillet(mode)
 if not self.db then return end
 if self.scan or self.procurement or self.trade then return self:Notify(self:L('Stop the current acquisition before importing.','Importálás előtt állítsd le a futó beszerzést.')) end
 local ok,entries,signature,title=pcall(self.ReadSkilletMaterials,self,mode)
 if not ok then return self:Notify(self:L('Skillet queue could not be read.','A Skillet gyártási sora nem olvasható.')) end
 if not entries then return self:Notify(signature) end
 return self:SaveImportedMaterials(entries,signature,title)
end
function A:InstallSkilletBridge()
 if not self:HasSkillet() then return end
 if not self.skilletHooked and hooksecurefunc and type(Skillet.CreateTradeSkillWindow)=='function' then
  self.skilletHooked=true;hooksecurefunc(Skillet,'CreateTradeSkillWindow',function() A:InstallSkilletBridge() end)
 end
 if not SkilletFrame or self.skilletBar then return end
 local f=CreateFrame('Frame',nil,SkilletFrame);self.skilletBar=f
 f:SetPoint('TOPLEFT',SkilletFrame,'BOTTOMLEFT',0,-2);f:SetSize(410,32);f:SetTemplate('Default')
 self.BrowseWidgets.button(f,self:L('Auctions: import crafting queue','Auctions: gyártási sor importálása'),4,-4,402,function() A:ImportSkillet('queue') end)
end
local events=CreateFrame('Frame');events:RegisterEvent('ADDON_LOADED');events:RegisterEvent('TRADE_SKILL_SHOW')
events:SetScript('OnEvent',function() if A.initialized then A:InstallSkilletBridge() end end)
