-- Frozen own PerformanceS37 adapter; no upstream implementation copied.
local A=MortoizesAuctions
function A:CaptureSkilletRecipes()
 self:InvalidateNativeRecipeCapture()
 if not self.db or not self:HasSkillet() then return end
 local data=Skillet.db and Skillet.db.server and Skillet.db.server.recipes
 data=data and data[UnitName('player')];if type(data)~='table' then return end
 local learned=self:LearnedRecipeProfessions();local db=self.db.nativeRecipes or {};local key=self:Character()
 local record=db[key] or {recipes={},at=self:Now()};local size=self:Count(record.recipes);local visited=0;local changed=false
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
      if not existing then for _,v in pairs(record.recipes) do if v.profession==profession and v.name==recipe.name and (v.link or ''):match('item:%d+')==recipe.link:match('item:%d+') then existing=v;break end end end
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
       if valid then record.recipes[id]=r;size=size+1;changed=true end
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
