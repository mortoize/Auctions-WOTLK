local nativeTableSort=table.sort
local A=MortoizesAuctions
local W=A.BrowseWidgets
local defaults={showVendorSupplies=true,showBankSupplies=false,showAHSupplies=false,vendorAutobuy=false,
 followReagents=true,queueComponents=true,workshopTooltips=true,showCraftCounts=false,showBankAltCounts=false,showRequiredLevel=false,showDifficultyText=false,
 showRecipeNotes=true,showRecipeCrafters=true,showRecipeStock=true,showRecipeTooltip=true,workshopScale=100,workshopOpacity=100}
for k,v in pairs(defaults) do A.defaults[k]=v end
local difficulty={trivial=0,easy=1,medium=2,optimal=3}
local function output(recipe)
 local item=recipe and recipe.outputs and recipe.outputs[1]
 return item and item[1]
end
function A:SortWorkshopRows(rows,mode,reverse)
 local values={};local missing=false
 for _,row in ipairs(rows) do
  local r=row.recipe
  if mode:sub(1,4)=='ext/' then
   local value=self:CallWorkshopExtension(mode:sub(5),'sortKey',r)
   if type(value)=='string' or (type(value)=='number' and value==value) then values[row]=value end
  elseif mode=='name' then values[row]=row.name:lower()
  elseif mode=='difficulty' then values[row]=difficulty[r.difficulty]
  elseif mode=='native' then values[row]=r.nativeIndex
  elseif mode=='required' or mode=='quality' then
   local id=output(r)
   if id and GetItemInfo then
    local _,_,quality,_,required=GetItemInfo(id)
    if mode=='required' then values[row]=required else values[row]=quality end
    if quality==nil then missing=true end
   end
  else values[row]=row.itemLevel end
 end
 local function less(a,b)
  local x,y=values[a],values[b]
  if x~=y then
   if x==nil then return false elseif y==nil then return true end
   if type(x)~=type(y) then return type(x)<type(y) end
   if reverse then return x>y end
   return x<y
  end
  if a.name~=b.name then return a.name<b.name end
  return tostring(a.index)<tostring(b.index)
 end
 -- Catalogs already arrive in descending book order. Check that the entire
 -- dense plain list is strictly ordered before avoiding a redundant sort.
 -- Equal keys retain native table.sort's original unstable tie behavior.
 local sorted=mode=='book' and reverse==true and type(table.sort)=='function' and table.sort==nativeTableSort and getmetatable(rows)==nil
 if sorted then
  for i=1,#rows do
   local row=rows[i]
   if type(row)~='table' or getmetatable(row)~=nil then sorted=false;break end
   local value=values[row];local key=row.index;local keyType=type(key)
   if type(row.name)~='string' or (keyType~='string' and keyType~='number')
    or (keyType=='number' and (key~=key or key==math.huge or key==-math.huge))
    or (value~=nil and (type(value)~='number' or value~=value or value==math.huge or value==-math.huge))
    or (i>1 and not less(rows[i-1],row)) then sorted=false;break end
  end
 end
 if not sorted then table.sort(rows,less) end
 return missing
end
function A:RecipeProducer(f,key)
 for _,row in ipairs(f.catalog[f.profession.value] or {}) do
  if tostring(output(row.recipe))==key then return row end
 end
 for _,name in ipairs(self:SortedKeys(f.catalog)) do
  if name~=f.profession.value then
   for _,row in ipairs(f.catalog[name]) do if tostring(output(row.recipe))==key then return row end end
  end
 end
end
function A:SortedKeys(catalog)
 local names=self:Keys(catalog);table.sort(names);return names
end
local function reveal(f,id)
 A:RenderRecipePicker()
 for i,row in ipairs(f.filtered) do
  if row.index==id then f.offset=math.max(0,i-3);break end
 end
 A:RenderRecipePicker()
end
function A:FollowRecipe(f,row)
 f.history=f.history or {}
 if #f.history>=30 then table.remove(f.history,1) end
 table.insert(f.history,{profession=f.profession.value,route=f.routeId,id=f.selectedIndex,query=f.search:GetText(),filter=f.recipeFilter.value,offset=f.offset})
 f.profession:SetValue(row.recipe.profession);f.routeId=nil
 f.recipeFilter:SetValue('all');f.search:SetText('')
 f.collapsed[row.recipe.profession]=f.collapsed[row.recipe.profession] or {}
 f.collapsed[row.recipe.profession][row.group]=nil
 f.selectedIndex=row.index;reveal(f,row.index)
end
function A:PreviousRecipe(f)
 local old=f.history and table.remove(f.history)
 if not old then return end
 f.profession:SetValue(old.profession);f.routeId=old.route;f.recipeFilter:SetValue(old.filter)
 f.search:SetText(old.query);f.selectedIndex=old.id;f.offset=old.offset;self:RenderRecipePicker()
end
function A:LinkWorkshopRecipe(recipe)
 if not recipe then return end
 local link=recipe.spellLink or (type(recipe.id)=='number' and GetSpellLink and GetSpellLink(recipe.id)) or recipe.link
 if not link then return end
 if ChatEdit_InsertLink and ChatEdit_InsertLink(link) then return end
 if ChatFrame_OpenChat then ChatFrame_OpenChat(link) end
end
local function noteKey(r)
 return output(r) and tostring(output(r)) or 'recipe/'..r.id
end
function A:IndexWorkshopCrafters()
 local realm=GetRealmName()..'/'
 local native=self.db.nativeRecipes
 if not self.crafterIndex or self.crafterIndexRealm~=realm or self.crafterIndexDB~=native then
  self.crafterIndex={};self.crafterIndexRealm=realm;self.crafterIndexDB=native
  for owner,record in pairs(native or {}) do
   if owner:sub(1,#realm)==realm then
    for _,r in pairs(record.recipes) do
     local item=output(r)
     if item then
      local owners=self.crafterIndex[item] or {};self.crafterIndex[item]=owners;owners[owner:sub(#realm+1)]=true
     end
    end
   end
  end
 end
end
function A:WorkshopItemText(key,tooltip)
 local lines={}
 local compact=tooltip and self.db.settings.itemTooltipDetail=='compact'
 local notes=self.db.workshopNotes or {}
 if notes[key] and (not tooltip or self.db.settings.showRecipeNotes) then lines[#lines+1]=notes[key] end
 if not tonumber(key) then return table.concat(lines,'\n') end
 local realm=GetRealmName()..'/'
 local crafters=self:WorkshopCrafters(key)
 if #crafters>0 and (not tooltip or self.db.settings.showRecipeCrafters) then lines[#lines+1]=self:L('Crafters','Készítők')..' • '..(compact and tostring(#crafters)or table.concat(crafters,', ')) end
 if tooltip and not self.db.settings.showRecipeStock then return table.concat(lines,'\n') end
 local stock=self:WorkshopStock(key);local owners=stock.owners
 if compact then
  if next(owners)then
   local bags,bank,oldest,unknown=0,0,nil,false
   for _,c in pairs(owners)do
    bags=bags+c.bags;bank=bank+c.bank
    for _,field in ipairs({'bagSource','bankSource'})do
     local amount=field=='bagSource'and c.bags or c.bank
     if amount>0 then local stamp=c[field];if type(stamp)=='number'then oldest=math.min(oldest or stamp,stamp)else unknown=true end end
    end
   end
   lines[#lines+1]=self:L('Known saved stock','Ismert mentett készlet')..' • '..self:L('bags','táska')..' '..bags..' / '..self:L('bank','bank')..' '..bank
   lines[#lines+1]=(oldest and date('%m-%d %H:%M',oldest)or self:L('Unknown freshness','Ismeretlen frissesség'))..(unknown and self:L('; partly unknown','; részben ismeretlen')or'')..self:L('; details in Workshop','; részletek a Műhelyben')
  end
  return table.concat(lines,'\n')
 end
 local function stamp(source)
  if type(source)=='number' then return ' ('..date('%m-%d %H:%M',source)..')' end
  return source and (' ('..source..')') or ''
 end
 for _,owner in ipairs(self:SortedKeys(owners)) do
  local c=owners[owner]
  lines[#lines+1]=owner:sub(#realm+1)..' • '..self:L('bags','táska')..' '..c.bags..stamp(c.bagSource)..' / '..self:L('bank','bank')..' '..c.bank..stamp(c.bankSource)
 end
 return table.concat(lines,'\n')
end
local function detailText(r,key)
 local lines={}
 local extra=A:WorkshopExtraText('details',r);if extra~='' then lines[#lines+1]=extra end
 if r.description and r.description~='' then lines[#lines+1]=r.description end
 if r.tools and r.tools~='' then lines[#lines+1]=A:L('Requires','Szükséges')..' • '..r.tools end
 local remaining=(r.cooldownUntil or 0)-A:Now()
 if remaining>0 then lines[#lines+1]=A:L('Cooldown','Újrahasználat')..' • '..math.ceil(remaining/60)..' min' end
 local id=output(r)
 if id and GetItemInfo then
  local _,_,quality,level,required=GetItemInfo(id)
  if level then lines[#lines+1]=A:L('Output ilvl','Termék ilvl')..' '..level..' / '..A:L('required level','szükséges szint')..' '..(required or 0)..' / '..(_G['ITEM_QUALITY'..tostring(quality)..'_DESC'] or tostring(quality or '?')) end
 end
 lines[#lines+1]=A:WorkshopItemText(key)
 return table.concat(lines,'\n')
end
function A:ShowWorkshopDetails(f,r,key)
 if not r then return end
 local p=f.details
 if not p then
  p=W.box(f,100,-75,495,440);f.details=p;p.choiceHost=true;p:SetFrameLevel(f:GetFrameLevel()+55)
  p.choices={};p.title=W.label(p,'',12,-12,438)
  W.button(p,'X',455,-8,27,function() p:Hide() end)
  p.item=self:Choice(p,self:L('Item or recipe','Tárgy vagy recept'),12,-38,467,function() return p.choices end,'',function() A:ShowWorkshopDetails(f,p.recipe,p.item.value) end)
  local scroll=CreateFrame('ScrollFrame',nil,p);p.scroll=scroll
  scroll:SetPoint('TOPLEFT',12,-92);scroll:SetSize(467,244)
  local content=CreateFrame('Frame',nil,scroll);p.detailContent=content;content:SetSize(467,244);scroll:SetScrollChild(content)
  p.text=W.label(content,'',0,0,462,244);p.text:SetJustifyV('TOP')
  scroll:EnableMouseWheel(true);scroll:SetScript('OnMouseWheel',function(_,d)
   p.scrollOffset=math.max(0,math.min(p.detailContent:GetHeight()-244,p.scrollOffset-35*d));scroll:SetVerticalScroll(p.scrollOffset)
  end)
  p.note=W.edit(p,self:L('Personal note','Saját jegyzet'),12,-343,465,'');p.note:SetMaxLetters(256)
  p.share=W.button(p,self:L('Link item','Tárgylink'),12,-398,143,function()
   local link=tonumber(p.key) and A:ItemLink(p.key)
   if link then A:LinkWorkshopRecipe({link=link}) else A:LinkWorkshopRecipe(p.recipe) end
  end)
  p.save=W.button(p,self:L('Save note','Jegyzet mentése'),312,-398,165,function()
   local notes=A.db.workshopNotes or {};A.db.workshopNotes=notes
   local value=p.note:GetText():match('^%s*(.-)%s*$')
   if value=='' then notes[p.key]=nil else notes[p.key]=value end
   p.note:ClearFocus();A:ShowWorkshopDetails(f,p.recipe,p.key)
  end)
 end
 p.recipe=r;p.choices={{noteKey(r),r.name}}
 for _,v in ipairs(r.reagents or {}) do p.choices[#p.choices+1]={tostring(v[1]),v[3]} end
 p.key=key or noteKey(r);p.item:SetValue(p.key);p.title:SetText(r.name)
 p.note:SetText((self.db.workshopNotes or {})[p.key] or '')
 p.text:SetText(detailText(r,p.key))
 local height=math.max(244,p.text.GetStringHeight and p.text:GetStringHeight()+6 or 244)
 p.text:SetHeight(height);p.detailContent:SetHeight(height);p.scrollOffset=0;p.scroll:SetVerticalScroll(0);p:Show();self:RepairFrameLevels(p)
end
function A:WorkshopCraftCount(r,scope)
 local count
 for _,v in ipairs(r.reagents or {}) do
  local quantity=self:WorkshopStock(tostring(v[1]))[scope]
  local available=math.floor(quantity/v[2]);count=math.min(count or available,available)
 end
 return count or 0
end
function A:WorkshopRowName(row,route)
 local r=row.recipe;local extra=self:WorkshopExtraText('recipeLabel',r)
 local name=extra~='' and (row.name..' '..extra) or row.name
 if self.db.settings.showRequiredLevel and output(r) then
  local level=select(5,GetItemInfo(output(r)));if level and level>0 then name=level..'  '..name end
 end
 if self.db.settings.showCraftCounts or self.db.settings.showBankAltCounts then
  local count=self:WorkshopCraftCount(r,'bags')
  local native=route and self:LiveCraftCount(route,r.id)
  local text=tostring(native or count)
  if self.db.settings.showBankAltCounts then text=text..'/'..self:WorkshopCraftCount(r,'bank')..'/'..self:WorkshopCraftCount(r,'all') end
  name=name..' ['..text..']'
 end
 if self.db.settings.showDifficultyText then
  local labels={optimal=self:L('Orange','Narancs'),medium=self:L('Yellow','Sárga'),easy=self:L('Green','Zöld'),trivial=self:L('Gray','Szürke')}
  if labels[r.difficulty] then name=name..' · '..labels[r.difficulty] end
 end
 return name
end
function A:WorkshopAppearance(f)
 local scale=math.min((self.db.settings.workshopScale or 100)/100,(UIParent:GetWidth()-12)/718,(UIParent:GetHeight()-12)/640)
 if scale>0 then
  f:SetScale(scale)
  local host=self.liveProfessionFrame
  if host and f:GetParent()==host then host:SetSize(f:GetWidth()*scale,f:GetHeight()*scale) end
 end
 local c=ElvUI[1].media.backdropcolor;f:SetBackdropColor(c[1],c[2],c[3],(self.db.settings.workshopOpacity or 100)/100)
end
function A:BuildRecipeTools(f)
 f.rescan=W.button(f,self:L('Rescan','Újraolvasás'),12,-562,88,function()
  local name=GetTradeSkillLine and A:NativeProfessionName(GetTradeSkillLine())
  if name~=f.profession.value or (IsTradeSkillLinked and IsTradeSkillLinked()) then f.status:SetText(A:L('Open your profession to rescan.','Az újraolvasáshoz nyisd meg a szakmádat.'));return end
  A:ExpandCraftHeaders();A:RequestKnownRecipes()
 end)
 f.professionLink=W.button(f,self:L('Link profession','Szakmalink'),104,-562,91,function()
  if GetTradeSkillListLink and GetTradeSkillLine and A:NativeProfessionName(GetTradeSkillLine())==f.profession.value and not (IsTradeSkillLinked and IsTradeSkillLinked()) then
   local link=GetTradeSkillListLink()
   if link then A:LinkWorkshopRecipe({link=link});return end
  end
  f.status:SetText(A:L('Open this profession to share it.','A megosztáshoz nyisd meg ezt a szakmát.'))
 end)
 f.options=W.button(f,self:L('Options','Beállítások'),199,-562,89,function()
  local E=ElvUI[1];E:MortoizeOpenOptions('mortoizesAuctions,workshop');A:WatchWorkshopOptions()
 end)
 f.back=W.button(f,self:L('Back','Vissza'),139,-6,56,function() A:PreviousRecipe(f) end)
 f.detailsButton=W.button(f,self:L('Details / note','Adatok / jegyzet'),200,-6,116,function() A:ShowWorkshopDetails(f,A:SelectedRecipe()) end)
 f.chat=W.button(f,self:L('Link','Link'),322,-6,55,function() A:LinkWorkshopRecipe(A:SelectedRecipe()) end)
 f.actions=self:Choice(f,'',291,-542,97,function()
  local actions={{'',A:L('Actions','Műveletek')}}
  if f.profession.value=='Enchanting' then actions[#actions+1]={'disenchant',A:L('Disenchant','Bontás')} end
  for _,id in A:WorkshopExtensions() do local e=A:WorkshopExtension(id);if e.action then actions[#actions+1]={id,e.label} end end
  return actions
 end,'',function(id) if id~='' then
  if id=='disenchant' then A:ShowDisenchant() else A:CallWorkshopExtension(id,'action',A:SelectedRecipe(),f) end
  f.actions:SetValue('')
 end end)
 f.sort=self:Choice(f,'',400,14,177,function()
  local choices={
  {'book',self:L('Recipe book ilvl','Receptkönyv ilvl')},{'native',self:L('Profession order','Szakma sorrendje')},{'name',self:L('Name','Név')},
  {'difficulty',self:L('Difficulty','Nehézség')},{'required',self:L('Required level','Szükséges szint')},{'quality',self:L('Item quality','Tárgyminőség')}
  }
  for _,id in A:WorkshopExtensions() do local e=A:WorkshopExtension(id);if e.sortKey then choices[#choices+1]={'ext/'..id,e.label} end end
  return choices
 end,self.db.settings.recipeSort or 'book',function(mode)
  A.db.settings.recipeSort=mode;A.db.settings.recipeReverse=mode~='name' and mode~='native';f.offset=0;A:RenderRecipePicker()
 end)
 f.direction=W.button(f,'',584,-6,72,function() A.db.settings.recipeReverse=A.db.settings.recipeReverse==false;f.offset=0;A:RenderRecipePicker() end)
end
