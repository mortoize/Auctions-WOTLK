local function __m(value) local L=_G["Mortoizes_Auctions_DocumentationLocale"];return L and L:Source(value)or value end
local A=MortoizesAuctions
local E=ElvUI[1]
local function sortedKeys(t) local keys=A:Keys(t);table.sort(keys);return keys end
-- Blizzard_TradeSkillUI is load-on-demand and may be absent at the AH.
local difficulty={
 optimal={1,.5,.25,'High','Magas'},
 medium={1,1,0,'Moderate','Közepes'},
 easy={.25,.75,.25,'Low','Alacsony'},
 trivial={.5,.5,.5,'None','Nincs'},
}
local function recipeSkill(recipe,rank,cap)
 if rank and cap and cap>0 and rank>=cap then return difficulty.trivial,'cap' end
 if recipe.difficultyRank and rank and recipe.difficultyRank~=rank then return nil,'unknown' end
 return difficulty[recipe.difficulty],recipe.skillSource
end
local function skillText(recipe,rank,cap)
 local info,source=recipeSkill(recipe,rank,cap)
 if source=='cap' then return A:L('Skill cap reached','Elérted a szakmaszint határát')..' ('..rank..'/'..cap..')' end
 if not info then return A:L('Skill-up chance unknown. Open this profession to refresh.','A skillup-esélyhez nyisd meg a szakmaablakot.') end
 local prefix=source=='Skillet' and A:L('Skill-up chance (Skillet snapshot)','Skillup-esély (Skillet-mentés)') or A:L('Skill-up chance','Skillup-esély')
 return prefix..' • '..A:L(info[4],info[5])
end
function A:RenderRecipePicker()
 local f=self.recipePicker;if not f or not f.ready then return end
 local enchanting=f.profession.value=='Enchanting'
 local actionCount=#f.actions:Entries()
 if f.disenchant then if enchanting and actionCount==2 then f.disenchant:Show() else f.disenchant:Hide() end end
 self:WorkshopAppearance(f)
 if actionCount>(enchanting and 2 or 1) then f.actions:Show() else f.actions:Hide() end
 local search=f.search:GetText():lower();local filtered={};local groups={};local matches={}
 f.collapsed=f.collapsed or {};f.collapsed[f.profession.value]=f.collapsed[f.profession.value] or {}
 if f.lastSearch~=search then f.searchCollapsed={};f.lastSearch=search end
 local collapsed=search~='' and f.searchCollapsed or f.collapsed[f.profession.value]
 local rows=f.catalog[f.profession.value] or {}
 if f.skillRows~=rows then
  f.skillRows=rows;f.rank,f.cap=self:RecipeProfessionRank(f.profession.value)
 end
 if f.rank and f.cap and f.cap>0 then
  f.rankBar:SetMinMaxValues(0,f.cap);f.rankBar:SetValue(f.rank);f.rankBar:Show()
 else f.rankBar:Hide() end
 local grouped=f.grouped:GetChecked()
 local mode=f.sort.value
 local reverse=self.db.settings.recipeReverse~=false
 if f.sortedRows~=rows or f.lastMode~=mode or f.lastReverse~=reverse then
  f.waitingItemInfo=self:SortWorkshopRows(rows,mode,reverse);f.sortedRows=rows;f.lastMode=mode;f.lastReverse=reverse
 end
 f.direction:SetText(reverse and self:L('Descending','Csökkenő') or self:L('Ascending','Növekvő'))
 if f.history and #f.history>0 then f.back:Enable() else f.back:Disable() end
 local currentRoute=self:WorkshopRoute(f.profession.value,f.routeId)
 for _,row in ipairs(rows) do
  local matchesSearch=search=='' or row.name:lower():find(search,1,true) or row.group:lower():find(search,1,true) or tostring(row.index)==search
  if not matchesSearch then
   for _,reagent in ipairs(row.recipe.reagents or {}) do
    if (reagent[3] or ''):lower():find(search,1,true) then matchesSearch=true;break end
   end
   if not matchesSearch and self.db.settings.searchRecipeDetails and row.recipe.description then matchesSearch=row.recipe.description:lower():find(search,1,true) end
  end
  local filter=f.recipeFilter.value
  local skill=(recipeSkill(row.recipe,f.rank,f.cap) or difficulty.trivial)~=difficulty.trivial
  local bankFilter=filter=='bank' or filter=='bankSkill'
  if matchesSearch and (filter=='all' or (filter=='ready' and currentRoute and self:AvailableCrafts(currentRoute,row.index)>0)
      or (filter=='skill' and skill) or (bankFilter and (filter=='bank' or skill) and self:WorkshopCraftCount(row.recipe,'bank')>0)) then
   matches[#matches+1]=row
   if grouped then
    local group=groups[row.group] or {header=true,name=row.group,first=#matches,rows={}}
    group.rows[#group.rows+1]=row;groups[row.group]=group
   end
  end
 end
 local ordered={};for _,group in pairs(groups) do ordered[#ordered+1]=group end
 table.sort(ordered,function(a,b) return a.first<b.first end)
 for _,group in ipairs(ordered) do
  group.collapsed=collapsed[group.name];filtered[#filtered+1]=group
  if not group.collapsed then for _,row in ipairs(group.rows) do filtered[#filtered+1]=row end end
 end
 if not grouped then filtered=matches end
 f.filtered=filtered;f.offset=math.min(f.offset or 0,math.max(0,#filtered-5))
 self:SyncScrollbar(f.scroll,math.max(0,#filtered-5),f.offset)
 f.listTitle:SetText(self:L('RECIPES','RECEPTEK')..'  |  '..#matches..(f.rank and f.cap and ('   '..f.rank..'/'..f.cap) or ''))
 local selectedVisible=false
 for _,row in ipairs(matches) do if row.index==f.selectedIndex then selectedVisible=true;break end end
 if not selectedVisible then
  f.selectedIndex=nil
  for _,row in ipairs(filtered) do
   if not row.header then f.selectedIndex=row.index;break end
  end
 end
 for i,button in ipairs(f.rows) do
  local row=filtered[f.offset+i]
  if button.data and not button.data.header and button.data~=row then self:WorkshopRowCallback('rowHidden',button,button.data.recipe) end
  button.data=row
  if row then
   button.nameText:SetText(row.header and ((row.collapsed and '+ ' or '- ')..row.name..' ('..#row.rows..')') or self:WorkshopRowName(row,currentRoute))
   local tone=row.recipe and recipeSkill(row.recipe,f.rank,f.cap)
   if row.header then self:UIFont(button.nameText,nil,'gold')
   elseif tone then button.nameText:SetTextColor(tone[1],tone[2],tone[3])
   else self:UIFont(button.nameText,nil,'body') end
   button.ilvlLabel:SetText(row.header and '' or row.levelText)
   button.nameText:ClearAllPoints();button.nameText:SetPoint('TOPLEFT',row.header and 6 or 26,-2)
   if row.header then button.icon:Hide() else button.icon:SetTexture(row.texture or 'Interface\\Icons\\INV_Misc_Book_09');button.icon:Show() end
   local selected=not row.header and row.index==f.selectedIndex
   local base=E.media.backdropcolor;local accent=self.uiColors.blue
   if selected then
    button.marker:Show();button:SetBackdropColor(base[1]*.68+accent[1]*.32,base[2]*.68+accent[2]*.32,base[3]*.68+accent[3]*.32,1)
   else button.marker:Hide();button:SetBackdropColor(base[1],base[2],base[3],1) end
   if not row.header then self:WorkshopRowCallback('rowShown',button,row.recipe) end
   button:Show()
  else button:Hide() end
 end
 local recipe=self:SelectedRecipe();local count=self:Integer(f.count:GetText(),1,2000)
 f.selectedTitle:SetText(recipe and recipe.name or self:L('No matching recipes','Nincs találó recept'))
 local output=recipe and recipe.nummade and (tostring(recipe.nummade*(count or 0))..(recipe.maxmade~=recipe.nummade and ('–'..recipe.maxmade*(count or 0)) or '')..self:L(' items',' db')) or self:L('Enchant / variable result','Enchant / változó eredmény')
 if recipe and recipe.yieldEstimated then output=self:L('Up to ','Legfeljebb ')..(recipe.maxmade*(count or 0))..self:L(' (cached)',' (mentett)') end
 f.output:SetText(recipe and (self:L('Output: ','Elkészül: ')..output) or '')
 f.knowledge:SetText(recipe and skillText(recipe,f.rank,f.cap) or '')
 local cost=self:RecipeCost(recipe);local costText,buyText=self:CraftCostText(cost)
 if f.cost then f.cost:SetText(recipe and (costText..'\n'..buyText..'\n'..self:L('Cached AH estimate • includes owned materials','Mentett AH-becslés • saját anyagokkal együtt')) or '') end
 local ready=recipe and count and #recipe>0 and not self:ListBusy()
 local carbonite=self:CarboniteMap() and MortoizeCarboniteRevisited.FarmAtlas
 f.materialTitle:SetText(self:L('Materials • click for recipe · right-click for farm','Anyagok • kattintás: recept · jobb klikk: farmhely'))
 for i,button in ipairs(f.materialRows) do
  local reagent=recipe and recipe[i];button.data=reagent
  if reagent then
   local have=GetItemCount and GetItemCount(reagent.link,false) or 0
   local need=(reagent.needed or 0)*(count or 0)
   local extra=self:WorkshopExtraText('reagentLabel',recipe,reagent)
   button.nameText:SetText((reagent.name or (GetItemInfo and GetItemInfo(reagent.link)) or '?')..(extra~='' and (' '..extra) or ''))
   local mapped=carbonite and self:HasFarmSites(self:Key(reagent.link))
   button.nameText:SetTextColor(mapped and .45 or .9,mapped and 1 or .9,mapped and .65 or .9)
   button.amount:SetText((have>=need and __m('|cff66dd88') or __m('|cffffc066'))..have..' / '..need..__m('|r'));button:Show()
  else button:Hide() end
 end
 if ready then f.import:Enable() else f.import:Disable() end
 if self.jobs.nativeRecipes then f.status:SetText(self:L('Reading','Olvasás'))
 elseif #(f.catalog[f.profession.value] or {})==0 then f.status:SetText(self:L('Open this profession once to read its recipes.','Nyisd meg egyszer ezt a szakmát a receptek beolvasásához.'))
 elseif #filtered==0 then f.status:SetText(self:L('No matching recipes.','Nincs találó recept.'))
 else f.status:SetText(self:L('Learned recipes • bags checked live','Megtanult receptek • friss táskakészlet')) end
 self:RenderWorkshop(f)
end
function A:ShowRecipePicker(routeId,captured)
 if not captured then
  if self.CaptureSkilletRecipes then self:CaptureSkilletRecipes() end
  self:RequestKnownRecipes()
 end
 local catalog=self:RecipeCatalog()
 local selected=routeId and self:ProfessionRoute(routeId)
 if not selected and GetTradeSkillLine and not (IsTradeSkillLinked and IsTradeSkillLinked()) then selected=self:WorkshopRoute(self:NativeProfessionName(GetTradeSkillLine())) end
 if not selected then
  local previous=self:CurrentProfessionRoute();if catalog[previous.baseProfession or previous.name] then selected=previous end
 end
 if selected then local name=selected.baseProfession or selected.name;catalog[name]=catalog[name] or {};self:RememberProfessionRoute(selected.id) end
 if not next(catalog) then for _,r in ipairs(self.professionData.routes) do catalog[r.baseProfession or r.name]={} end end
 local f=self.recipePicker
 if not f then
  local W=self.BrowseWidgets
  f=CreateFrame('Frame','MortoizesAuctionsRecipePicker',UIParent);self.recipePicker=f;f.choiceHost=true;f.catalog=catalog
  f.workshopTheme=true
  f:SetSize(718,640);f:SetFrameStrata('DIALOG');f:SetClampedToScreen(true);f:SetTemplate('Default');f:EnableMouse(true)
  f.title=W.label(f,self:L('Recipe browser','Receptböngésző'),12,-8,125)
  self:UIFont(f.title,14,'gold')
  f.disenchant=W.button(f,self:L('Disenchant','Bontás'),291,-562,97,function() A:ShowDisenchant() end)
  local rule=f:CreateTexture(nil,'ARTWORK');rule:SetTexture(E.media.blankTex);rule:SetPoint('TOPLEFT',12,-33);rule:SetSize(694,1)
  rule:SetVertexColor(unpack(E.media.bordercolor))
  f.close=CreateFrame('Button',nil,f,'UIPanelCloseButton');f.close:SetSize(30,30);f.close:SetPoint('TOPRIGHT',-3,-2)
  E:GetModule('Skins'):HandleCloseButton(f.close);f.close:SetScript('OnClick',function() f:Hide() end)
  f.profession=self:Choice(f,self:L('Profession','Szakma'),12,-38,376,function()
   local choices={};for _,name in ipairs(sortedKeys(f.catalog)) do choices[#choices+1]={name,name} end;return choices
  end,'',function() f.selectedIndex=nil;f.offset=0;A:RenderRecipePicker() end)
  f.rankBar=CreateFrame('StatusBar',nil,f)
  f.rankBar:SetPoint('TOPLEFT',12,-84);f.rankBar:SetSize(376,3);f.rankBar:SetStatusBarTexture(E.media.normTex)
  f.rankBar:SetStatusBarColor(unpack(E.media.rgbvaluecolor))
  f.search=W.edit(f,self:L('Search recipes','Recept vagy anyag'),12,-90,193,'')
  f.recipeFilter=self:Choice(f,self:L('Show','Szűrés'),214,-90,174,{{'all',self:L('Learned','Megtanult')},{'ready',self:L('Craftable now','Most gyártható')},{'skill',self:L('Skill-ups','Skillt adhat')},{'bank',self:L('With bank stock','Banki készlettel')},{'bankSkill',self:L('Bank stock + skill-ups','Bankkal, skillt adhat')}},'all',function() f.offset=0;A:RenderRecipePicker() end)
  f.search:SetScript('OnTextChanged',function() f.offset=0;A:RenderRecipePicker() end)
  f.search:SetScript('OnEnterPressed',function(s) s:ClearFocus() end)
  f.listTitle=W.label(f,'',12,-145,155);self:UIFont(f.listTitle,nil,'gold')
  f.grouped=W.check(f,self:L('Group recipes','Csoportosítás'),168,-140,120)
  f.grouped:SetChecked(self.db.settings.groupRecipes~=false)
  f.grouped:SetScript('OnClick',function()
   A.db.settings.groupRecipes=f.grouped:GetChecked() and true or false
   f.offset=0;A:RenderRecipePicker()
  end)
  W.label(f,self:L('Recipe ilvl','Recept ilvl'),292,-145,72):SetJustifyH('RIGHT')
  f.list=W.box(f,12,-166,376,125)
  f.rows={}
  for i=1,5 do
   local button=W.button(f.list,'',3,-3-(i-1)*23,352,function() end);button:SetHeight(23);f.rows[i]=button
   button.marker=button:CreateTexture(nil,'ARTWORK')
   button.marker:SetTexture(E.media.blankTex);button.marker:SetVertexColor(unpack(self.uiColors.blue))
   button.marker:SetSize(2,19);button.marker:SetPoint('LEFT',1,0);button.marker:Hide()
   button.icon=button:CreateTexture(nil,'ARTWORK');button.icon:SetSize(18,18);button.icon:SetPoint('LEFT',3,0)
   button.nameText=W.label(button,'',26,-2,274,20);button.nameText:SetWordWrap(false)
   button.ilvlLabel=W.label(button,'',303,-2,43,20);button.ilvlLabel:SetJustifyH('RIGHT')
   button:SetScript('OnClick',function() if button.data then
    if button.data.header then
     local collapsed=f.search:GetText()~='' and f.searchCollapsed or f.collapsed[f.profession.value]
     collapsed[button.data.name]=not collapsed[button.data.name]
    elseif IsShiftKeyDown and IsShiftKeyDown() then A:LinkWorkshopRecipe(button.data.recipe);return
    else f.selectedIndex=button.data.index end
    A:RenderRecipePicker()
   end end)
   button:SetScript('OnEnter',function(b) if b.data then
    if not b.data.book or not A:ShowItemTooltip(b,{key=tostring(b.data.book)}) then
     GameTooltip:SetOwner(b,'ANCHOR_RIGHT');GameTooltip:AddLine(b.data.name)
    end
    if b.data.recipe and not b.data.book then GameTooltip:AddLine(A:L('No known teaching item','Nincs ismert recepttárgy'),.8,.8,.8) end
    if b.data.recipe and A.db.settings.showRecipeTooltip then
     local r=b.data.recipe;GameTooltip:AddLine(skillText(r,f.rank,f.cap),1,.82,0,true)
     if r.description and r.description~='' then GameTooltip:AddLine(r.description,1,1,1,true) end
     if r.tools and r.tools~='' then GameTooltip:AddLine(r.tools,.8,.8,.8,true) end
     for _,v in ipairs(r.reagents or {}) do GameTooltip:AddDoubleLine(v[3],tostring(v[2])) end
    end
    GameTooltip:Show()
   end end)
   button:SetScript('OnLeave',function() GameTooltip:Hide() end)
  end
  f.scroll=self:RowScrollbar(f.list,360,-3,115,function(v) f.offset=v;A:RenderRecipePicker() end)
  f.list:EnableMouseWheel(true);f.list:SetScript('OnMouseWheel',function(_,d) f.offset=math.max(0,math.min(math.max(0,#(f.filtered or {})-5),(f.offset or 0)-d*3));A:RenderRecipePicker() end)
  f.selectedTitle=W.label(f,'',12,-300,376,24);self:UIFont(f.selectedTitle,14,'blue')
  f.count=W.edit(f,self:L('Crafts','Craftok'),12,-333,82,'1');f.count:SetNumeric(true);f.count:SetMaxLetters(4)
  f.count:SetScript('OnTextChanged',function() A:RenderRecipePicker() end)
  f.count:SetScript('OnEnterPressed',function(s) s:ClearFocus() end)
  f.output=W.label(f,'',110,-353,278,24)
  f.knowledge=W.label(f,'',12,-382,376,20)
  f.materialTitle=W.label(f,'',12,-405,376)
  f.materialRows={}
  for i=1,8 do
   local button=W.button(f,'',12+((i-1)%2)*192,-427-math.floor((i-1)/2)*23,184,function() end);button:SetHeight(22);f.materialRows[i]=button
   button.nameText=W.label(button,'',4,-1,110,20);button.nameText:SetWordWrap(false);button.amount=W.label(button,'',116,-1,66,20)
   if button.RegisterForClicks then button:RegisterForClicks('LeftButtonUp','RightButtonUp') end
   button:SetScript('OnClick',function(b,which)
    if not b.data then return end
    local key=A:Key(b.data.link)
    if IsControlKeyDown and IsControlKeyDown() then A:ShowWorkshopDetails(f,A:SelectedRecipe(),key);return end
    local row=which~='RightButton' and A.db.settings.followReagents~=false and A:RecipeProducer(f,key)
    if row then A:FollowRecipe(f,row) elseif A:CarboniteMap() then A:GoToFarm(key,b.data.name) end
   end)
   button:SetScript('OnEnter',function(b)
    if b.data and A:ShowItemTooltip(b,b.data) then
     if A.db.settings.followReagents~=false and A:RecipeProducer(f,A:Key(b.data.link)) then GameTooltip:AddLine(A:L('Click to open the learned recipe.','Kattintás a megtanult recepthez.'),1,.82,0,true) end
     GameTooltip:AddLine(A:L('Ctrl-click for a note and stock.','Ctrl-kattintás a jegyzethez és készlethez.'),1,.82,0,true)
     A:AddFarmTooltip(A:Key(b.data.link))
     if A:CarboniteMap() then
      local mapped=A:HasFarmSites(A:Key(b.data.link))
      GameTooltip:AddLine(mapped and A:L('Right-click for the farm site.','Jobb kattintás a farmhelyhez.') or A:L('No verified farm site.','Nincs ellenőrzött farmhely.'),1,.82,0,true)
     end
     GameTooltip:Show()
    end
   end)
   button:SetScript('OnLeave',function() GameTooltip:Hide() end)
  end
  f.cost=W.label(f,'',12,-520,376,40);f.cost:SetJustifyV('TOP')
  f.import=W.button(f,self:L('Add materials to shopping list','Anyagok a bevásárlólistára'),12,-591,376,function()
   if A:ImportRecipe(f.selectedIndex,f.count:GetText()) then
    f.status:SetText(A.ah and A:L('Imported • prices updating on Lists','Importálva • árfrissítés a Listákon') or A:L('Saved to shopping lists','Bevásárlólistára mentve'))
   end
  end)
  f.status=W.label(f,'',12,-620,376,17)
  f:SetScript('OnHide',function() A:StopWorkshopDrag(f);A:WorkshopClosedByPlayer();if f.details then f.details:Hide() end;if A.choiceMenu and A.choiceMenu:GetParent()==f then A.choiceMenu:Hide() end;GameTooltip:Hide() end)
  f:RegisterEvent('BAG_UPDATE');f:RegisterEvent('SKILL_LINES_CHANGED');f:SetScript('OnEvent',function(_,event) if event=='SKILL_LINES_CHANGED' then f.skillRows=nil end;if f:IsShown() then f.bagDirty=true end end)
  f:SetScript('OnUpdate',function(_,dt)
   if E.GUIFrame and E.GUIFrame:IsShown() then A:WatchWorkshopOptions();if not f:IsShown() then return end end
   if f.waitingItemInfo then
    f.itemElapsed=(f.itemElapsed or 0)+dt
    if f.itemElapsed>=2 then f.itemElapsed=0;f.sortedRows=nil;f.bagDirty=true end
   end
   if f.costRevision~=(A.revision or 0) then f.costRevision=A.revision or 0;f.bagDirty=true end;if f.bagDirty then f.elapsed=(f.elapsed or 0)+dt;if f.elapsed>=.15 then f.elapsed=0;f.bagDirty=nil;A:RenderRecipePicker() end end end)
  f:SetMovable(true);f:RegisterForDrag('LeftButton')
  f:SetScript('OnDragStart',function(s) s:StartMoving();s.draggingWorkshop=true end)
  f:SetScript('OnDragStop',function(s) A:StopWorkshopDrag(s) end)
  self:BuildRecipeTools(f);self:BuildWorkshop(f)
  table.insert(UISpecialFrames,'MortoizesAuctionsRecipePicker');f.ready=true
 end
 f.catalog=catalog
 if self.ah and self.panels and self.panels.Buy and self.panels.Buy.advanced then self.panels.Buy.advanced:Hide() end
 if not self:PlaceWorkshop(f) then return end
 if selected then f.routeId=selected.id;f.profession:SetValue(selected.baseProfession or selected.name);f.offset=0;f.selectedIndex=nil end
 if not catalog[f.profession.value] then f.profession:SetValue(sortedKeys(catalog)[1]);f.selectedIndex=nil;f.offset=0 end
 f:Show();self:RenderRecipePicker();self:WatchWorkshopOptions()
end
