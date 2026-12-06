local A=MortoizesAuctions
local W=A.BrowseWidgets
local label,btn,edit,check,box=W.label,W.button,W.edit,W.check,W.box
function A:RowScrollbar(parent,x,y,height,changed)
 local s=CreateFrame('Slider',nil,parent); s:SetPoint('TOPLEFT',x,y); s:SetSize(12,height); s:SetOrientation('VERTICAL'); s:SetMinMaxValues(0,0); s:SetValueStep(1)
 s:SetThumbTexture('Interface\\Buttons\\UI-ScrollBar-Knob'); s:SetTemplate('Default')
 s:SetScript('OnValueChanged',function(_,v) if not s.updating then changed(math.floor(v+.5)) end end)
 return s
end
function A:SyncScrollbar(s,max,value)
 if not s then return end
 s.updating=true; s:SetMinMaxValues(0,math.max(0,max)); s:SetValue(math.min(value,math.max(0,max))); s.updating=nil
end
function A:ApplyLocalFilters()
 self:RefreshPresetStats()
 local p=self.panels.Buy; local form,err=self:ReadBrowseForm(); if not form then return self:Notify(err) end
 local f=form.filter
 -- Editing a local filter never silently applies an unsent server query.
 for _,key in ipairs({'name','key','quality','usable','reqMin','reqMax','classLabel','subclassLabel','slot'}) do f[key]=p.applied[key] end
 p.applied=f; self:InvalidateBrowser(true); p.table.offset=0
end
function A:ResetServerSearch()
 local p=self.panels.Buy; p.name:SetText(''); p.serverMin:SetText(''); p.serverMax:SetText(''); p.quality:SetValue(-1); p.usable:SetChecked(false)
 p.category={}; p.expandedClass=nil; p.expandedSubclass=nil; p.categoryOffset=0; self:DrawCategories()
end
function A:BrowseTab(key)
 local p=self.panels.Buy
 if key=='filters' then if self.recipePicker then self.recipePicker:Hide() end; if p.advanced:IsShown() then p.advanced:Hide() else p.advanced:Show(); self:RepairFrameLevels(p.advanced) end; return end
 if key=='planner' then key='offers' end
 p.subtab=key
 for name,page in pairs(p.pages) do if name==key then page:Show() else page:Hide() end end
 if key~='offers' then p.advanced:Hide() end
 if self.choiceMenu then self.choiceMenu:Hide() end
end
function A:BuildBuy()
 local p=self.panels.Buy; p.category={}; p.applied={}; p.sortField='unit'; p.sortDescending=false; p.pages={}; p.tabs={}
 self.db.searches=self.db.searches or {}
 local main=CreateFrame('Frame',nil,p); main:SetAllPoints(); p.pages.offers=main
 local search=box(main,0,0,856,88)
 p.name=edit(search,self:L('Name / item link','Név / tárgylink'),8,-3,265); p.name:SetMaxLetters(400)
 p.name:HookScript('OnEditFocusGained',function(s) A.itemEdit=s end); p.name:HookScript('OnEditFocusLost',function(s) if A.itemEdit==s then A.itemEdit=nil end end)
 p.name:SetScript('OnEnterPressed',function(s) s:ClearFocus(); A:ApplyBrowse(true) end)
 local qualities={{-1,self:L('Any quality','Minden minőség')}}
 for i=0,6 do qualities[#qualities+1]={i,self:L(({'Poor','Common','Uncommon','Rare','Epic','Legendary','Artifact'})[i+1],({'Silány','Közönséges','Szokatlan','Ritka','Epikus','Legendás','Ereklye'})[i+1])} end
 p.quality=self:Choice(search,self:L('Quality','Minőség'),283,-3,148,qualities,-1)
 p.serverMin=edit(search,self:L('Level min','Szint min.'),442,-3,64); p.serverMax=edit(search,self:L('Level max','Szint max.'),515,-3,64)
 p.usable=check(search,self:L('Usable','Használható'),592,-23,150)
 btn(search,self:L('Search','Keresés'),8,-57,130,function() A:ApplyBrowse(true) end)
 p.resetButton=btn(search,self:L('Reset','Alaphelyzet'),146,-57,130,function() A:ResetServerSearch() end)
 p.filterButton=btn(search,self:L('Detailed filters','Részletes szűrők'),284,-57,180,function() A:BrowseTab('filters') end)
 btn(search,self:L('Saved searches','Mentett keresések'),472,-57,180,function() A:BrowseTab('saved') end)
 p.cheapestOnly=check(search,self:L('Cheapest per item','Legolcsóbb / tárgy'),663,-56,183)
 p.cheapestOnly:SetScript('OnClick',function() A:ApplyLocalFilters() end)
 p.path=label(main,'',0,0,1); p.path:Hide()
 p.sidebar=box(main,0,-98,164,420); label(p.sidebar,self:L('CATEGORIES','KATEGÓRIÁK'),7,-5,145)
 p.categoryRows={}
 for i=1,17 do local b=btn(p.sidebar,'',4,-28-(i-1)*22,140,function() end); b:SetHeight(22); b.label=label(b,'',5,-2,130,18); p.categoryRows[i]=b end
 p.categoryScroll=self:RowScrollbar(p.sidebar,148,-28,375,function(v) p.categoryOffset=v; A:DrawCategories() end)
 p.sidebar:EnableMouseWheel(true); p.sidebar:SetScript('OnMouseWheel',function(_,d) p.categoryOffset=math.max(0,math.min(math.max(0,#A:Categories()-17),(p.categoryOffset or 0)-d*3)); A:DrawCategories() end)
 p.table=self:MakeTable(main,-98,{},function(row) A:SelectBrowseOffer(row) end,{left=174,width=670,count=11,headerHeight=52,widths={155,54,38,38,95,95,60,125},columns={'name','count','requiredLevel','itemLevel','unit','buyout','ratio','owner'},sort=function(field)
  A:SortBrowseBy(field)
 end})
 p.stackCount=edit(main,'',334,-104,48); p.stackCount:SetNumeric(true); p.stackCount:SetMaxLetters(4)
 p.stackCount:SetScript('OnTextChanged',function(_,user) if user then A:ApplyStackFilter() end end)
 p.stackCount:SetScript('OnEnterPressed',function(s) s:ClearFocus(); A:ApplyStackFilter() end)
 p.buyButton=btn(main,self:L('Buyout','Megveszem'),690,-484,154,function() if A.selectedView=='Buy' then A:BuyClick(A.selected,false) end end)
 p.bidButton=btn(main,self:L('Bid','Licit'),600,-484,82,function() if A.selectedView=='Buy' then A:BuyClick(A.selected,true) end end)
 p.comparison=label(main,'',174,-465,418,52); p.progress=label(main,'',174,-441,670,20); p.progress:Hide()
 p.planInfo=label(main,'',0,0,1); p.planInfo:Hide()
 local saved=box(p,0,0,856,518); p.pages.saved=saved
 p.saved=self:Choice(saved,self:L('Saved search','Mentett keresés'),12,-12,390,function() local t={{'',A:L('No saved searches','Nincs mentett keresés')}}; for _,k in ipairs(A:Keys(A.db.searches)) do t[#t+1]={k,k} end; return t end,'',function(name) if A.db.searches[name] then A:LoadBrowseForm(A.db.searches[name]); A:BrowseTab('offers') end end)
 p.savedName=edit(saved,self:L('Save as','Mentés néven'),12,-72,390)
 btn(saved,self:L('Save','Mentés'),12,-135,185,function() local form,err=A:ReadBrowseForm(); local name=p.savedName:GetText():sub(1,64); if not form then return A:Notify(err) end; if name=='' or (not A.db.searches[name] and A:Count(A.db.searches)>=30) then return end; A.db.searches[name]=form; p.saved:SetValue(name) end)
 btn(saved,self:L('Delete','Törlés'),209,-135,193,function() A.db.searches[p.saved.value]=nil; p.saved:SetValue('') end)
 btn(saved,self:L('Back','Vissza'),660,-12,180,function() A:BrowseTab('offers') end)
 self:BuildAdvancedSearch(p); self:DrawCategories(); self:BrowseTab('offers')
end
function A:ShowStatSection(section)
 local p=self.panels.Buy
 p.statSection=section
 if section=='preset' then p.presetStatsPage:Show(); p.customStatsPage:Hide() else p.presetStatsPage:Hide(); p.customStatsPage:Show() end
 self:RefreshPresetStats()
end
function A:RefreshPresetStats()
 local p=self.panels and self.panels.Buy
 if not p or not p.presetStatLabels then return end
 local profile
 for _,r in ipairs(self.filterPresets or {}) do if r.id==p.preset.value then profile=r; break end end
 local names={}; for _,r in ipairs(self.statChoices) do names[r[1]]=r[2] end
 for i,region in ipairs(p.presetStatLabels) do
  local stat=profile and profile.stats[i]
  region:SetText(stat and ((names[stat] or stat)..' > 0') or '')
 end
 p.presetStatsHint:SetText(profile and self:L('At least ONE of these stats is required:','Az alábbiak közül legalább EGY szükséges:') or self:L('Select a GearLens preset above.','Válassz fent egy GearLens sablont.'))
 local count=0; for _,row in ipairs(p.statRows or {}) do if row.stat.value~='' then count=count+1 end end
 p.customStatsTab:SetText(self:L('Required','Kötelező')..' ('..count..')')
 p.presetStatsTab:SetText(self:L('Preset stats','Sablon statjai')..(profile and (' ('..#profile.stats..')') or ''))
 for key,button in pairs({preset=p.presetStatsTab,custom=p.customStatsTab}) do
  self:UISelection(button,key==p.statSection)
 end
end
function A:BuildAdvancedSearch(p)
 local f=box(p,0,0,310,518); f:ClearAllPoints(); f:SetPoint('TOPLEFT',self.window,'TOPRIGHT',8,-74); p.advanced=f; f:SetFrameLevel(p:GetFrameLevel()+40)
 label(f,self:L('LOCAL FILTERS','HELYI SZŰRŐK'),10,-6,225); btn(f,'X',278,-3,24,function() f:Hide() end)
 local stats={}; for _,s in ipairs(self.statChoices) do stats[#stats+1]={s[1],s[2]} end
 p.preset=self:Choice(f,self:L('GearLens stat preset (any useful stat)','GearLens statsablon (bármely hasznos stat)'),10,-32,290,function() local out={{'',A:L('Custom','Egyedi')}}; for _,r in ipairs(A.filterPresets or {}) do out[#out+1]={r.id,r.name} end; return out end,'',function(v) A:ShowStatSection(v~='' and 'preset' or 'custom'); A:ApplyLocalFilters() end)
 p.statRows={}
 p.presetStatsTab=btn(f,self:L('Preset stats','Sablon statjai'),10,-78,140,function() A:ShowStatSection('preset') end)
 p.customStatsTab=btn(f,self:L('Required','Kötelező'),160,-78,140,function() A:ShowStatSection('custom') end)
 p.presetStatsPage=CreateFrame('Frame',nil,f); p.presetStatsPage:SetAllPoints(f)
 p.customStatsPage=CreateFrame('Frame',nil,f); p.customStatsPage:SetAllPoints(f)
 p.presetStatsHint=label(p.presetStatsPage,'',10,-104,290,22)
 p.presetStatLabels={}
 for i=1,10 do p.presetStatLabels[i]=label(p.presetStatsPage,'',10+((i-1)%2)*150,-133-math.floor((i-1)/2)*24,140,24) end
 label(p.customStatsPage,self:L('Additional required stats (AND)','További kötelező statok (ÉS)'),10,-104,205)
 label(p.customStatsPage,self:L('At least','Legalább'),223,-104,77)
 for i=1,4 do
  local y=-112-(i-1)*32
  local choice=self:Choice(p.customStatsPage,'',10,y,205,stats,'',function() A:ApplyLocalFilters() end)
  local amount=edit(p.customStatsPage,'',223,y,77,'1')
  amount:HookScript('OnTextChanged',function(_,user) if user then A:ApplyLocalFilters() end end)
  p.statRows[i]={stat=choice,amount=amount}; if i<=2 then p['stat'..i]=choice; p['statMin'..i]=amount end
 end
 self:ShowStatSection('custom')
 p.min=p.serverMin; p.max=p.serverMax
 p.itemMin=edit(f,self:L('ilvl min','ilvl min'),10,-266,140); p.itemMax=edit(f,self:L('ilvl max','ilvl max'),160,-266,140)
 p.unitMax=edit(f,self:L('Unit cap (g)','Darabár max (g)'),10,-311,140); p.stackPriceMax=edit(f,self:L('Stack cap (g)','Stackár max (g)'),160,-311,140)
 p.referenceMax=edit(f,self:L('Reference % max','Referencia % max'),10,-356,140); p.seller=edit(f,self:L('Seller','Eladó'),160,-356,140)
 p.ratioChoice=self:CreatePriceBasisChoice(f,10,-401,140)
 p.buyOnly=check(f,self:L('Buyout only','Kivásárolható'),160,-416,140); p.noOwn=check(f,self:L('Hide own','Saját kizárva'),160,-451,140); p.exactName=check(f,self:L('Exact name','Pontos név'),10,-451,140)
 for _,e in ipairs({p.itemMin,p.itemMax,p.unitMax,p.stackPriceMax,p.referenceMax,p.seller}) do e:HookScript('OnTextChanged',function(_,user) if user then A:ApplyLocalFilters() end end) end
 for _,c in ipairs({p.buyOnly,p.noOwn,p.exactName}) do c:SetScript('OnClick',function() A:ApplyLocalFilters() end) end
 for _,e in ipairs({p.unitMax,p.stackPriceMax}) do self:BindGoldInput(e) end
 btn(f,self:L('Clear local filters','Helyi szűrők törlése'),10,-484,290,function()
  for _,e in ipairs({p.stackCount,p.itemMin,p.itemMax,p.unitMax,p.stackPriceMax,p.referenceMax,p.seller}) do e:SetText('') end
  p.preset:SetValue(''); for _,row in ipairs(p.statRows) do row.stat:SetValue(''); row.amount:SetText('1') end
  for _,c in ipairs({p.buyOnly,p.noOwn,p.exactName,p.cheapestOnly}) do c:SetChecked(false) end
  A:ShowStatSection('custom'); A:ApplyLocalFilters()
 end)
 f:Hide()
end
local drawCategories=A.DrawCategories
function A:DrawCategories()
 drawCategories(self)
 local p=self.panels.Buy; self:SyncScrollbar(p.categoryScroll,#self:Categories()-#p.categoryRows,p.categoryOffset or 0)
end
local read=A.ReadBrowseForm
function A:ReadBrowseForm()
 local form,err=read(self); if not form then return nil,err end
 local p=self.panels.Buy
 for _,pair in ipairs({{'minLevel',p.serverMin},{'maxLevel',p.serverMax}}) do
  local value=pair[2]:GetText()
  if value~='' then form.query[pair[1]]=self:Integer(value,1,80); if not form.query[pair[1]] then return nil,self:L('API level must be 1–80.','Az API szint 1–80 lehet.') end end
 end
 if form.query.minLevel and form.query.maxLevel and form.query.minLevel>form.query.maxLevel then return nil,'min-level-exceeds-max' end
 form.filter.cheapestOnly=p.cheapestOnly:GetChecked() and true or nil
 form.filter.stats={}; form.filter.preset=p.preset and p.preset.value or ''
 for _,row in ipairs(p.statRows or {}) do if row.stat.value~='' then
  local amount=self:Integer(row.amount:GetText(),1,10000); if not amount then return nil,self:L('Invalid stat minimum.','Érvénytelen statminimum.') end
  form.filter.stats[#form.filter.stats+1]={stat=row.stat.value,min=amount}
 end end
 return form
end
local load=A.LoadBrowseForm
function A:LoadBrowseForm(form)
 load(self,form); local p=self.panels.Buy; local f=form.filter or {}; local q=form.query or {}; p.serverMin:SetText(q.minLevel or f.reqMin or ''); p.serverMax:SetText(q.maxLevel or f.reqMax or '')
 p.cheapestOnly:SetChecked(f.cheapestOnly==true)
 if p.preset then p.preset:SetValue(f.preset or '') end
 for i,row in ipairs(p.statRows or {}) do local r=f.stats and f.stats[i]; if r then row.stat:SetValue(r.stat); row.amount:SetText(r.min) elseif i>2 then row.stat:SetValue(''); row.amount:SetText('1') end end
 self:ShowStatSection(p.preset.value~='' and 'preset' or 'custom')
end
local matches=A.MatchesBrowse
function A:MatchesBrowse(row,f,info)
 if f.usable then
  if row.usable==false then return false end
  if not row.usable or not info then return nil end
  if info.class==select(9,GetAuctionItemClasses()) then
   if not info.recipeChecked then
    info.recipeKnown=self:BrowseRecipeKnown(row)
    info.recipeChecked=true
   end
   if info.recipeKnown==nil then return nil end
   if info.recipeKnown then return false end
  end
  local _,class=UnitClass('player')
  local eligible=self:EquipmentAllowed(info,class,nil,true)
  if eligible~=true then return eligible end
 end
 local result=matches(self,row,f,info); if result~=true then return result end
 if (f.stats and #f.stats>0) or (f.preset and f.preset~='') then
  if not info or not info.stats then return nil end
  for _,r in ipairs(f.stats or {}) do if (info.stats[r.stat] or 0)<r.min then return false end end
  if f.preset and f.preset~='' then
   local matched=false; local profile
   for _,r in ipairs(self.filterPresets or {}) do if r.id==f.preset then profile=r; break end end
   if profile then local eligible=self:EquipmentAllowed(info,profile.class,profile,false); if eligible~=true then return eligible end end
   if profile then for _,stat in ipairs(profile.stats) do if (info.stats[stat] or 0)>0 then matched=true; break end end; if not matched then return false end end
  end
 end
 return true
end
function A:QueueListPricing()
 self.listPriceDue=GetTime()+.35;self:Dirty()
end
function A:ListPricingTick()
 if not self.listPriceDue or GetTime()<self.listPriceDue or not self.ah or self.view~='Lists' or not self.window or not self.window:IsShown() then return end
 local p=self.panels.Lists
 if self.procurement and self.procurement.listPanel==p and self.procurement.listName~=p.name:GetText() then self:StopSearch();self.listPriceDue=GetTime() end
 if self:ListBusy() then return end
 self.listPriceDue=nil
 local list=self.db.lists[p.name:GetText()];if not list or (#list==0 and not list.queueSkill) then return end
 self:StartListPriceScan()
end
function A:StartListPriceScan(force)
 local p=self.panels and self.panels.Lists
 if not p or not self.ah then return nil,'closed' end
 if self.scan or self.procurement or self.trade or self.jobs.commit then return nil,'busy' end
 local name=p.name:GetText();local source=self.db.lists[name] or {}
 if not self:RefreshQueueShoppingList(source) then p.quote=nil;return nil,'list-changed' end
 self:ListRecipe(source);local entries=self:Copy(source)
 if #entries==0 then p.quote=nil;p.quoteProgress=nil;return nil,'empty' end
 self.listPriceDue=nil
 p.quote=nil;p.quoteProgress={plans={},unavailable={},cost=0};p.quotedMarket=self.marketKey or self:MarketKey();p.quotedList=name;p.quotedSource=self:Copy(entries)
 local ok,err=self:QuoteMaterials(entries,tonumber(p.extra:GetText()),function(q,why)
  p.quote=q;if q then p.quoteProgress=q end;if why then A:Notify(why) end;A:Dirty()
 end,function(_,job) p.quoteProgress=job;A:Dirty() end,true,false,force and 'refresh' or 'auto')
 if ok and self.procurement then p.quoteProgress=self.procurement;self.procurement.listPanel=p;self.procurement.listName=name end
 self:Dirty();return ok,err
end
function A:BuildListAcquisition(p)
 p.extra=edit(p,self:L('Extra / item','Többlet / tárgy'),7,-470,120,'0');p.extra:SetNumeric(true)
 p.extra:HookScript('OnTextChanged',function(_,user) if user then A:QueueListPricing() end end)
 p.quoteButton=btn(p,self:L('Refresh list prices','Listaárak frissítése'),140,-490,343,function()
  local ok,err=A:StartListPriceScan(true);if not ok then A:Notify(err) end
 end)
 p.buyAll=btn(p,self:L('Prepare purchases','Vásárlás előkészítése'),493,-490,341,function()
  local q=A.procurement;if q and q.buying and q.panel==p and q.listName==p.name:GetText() then return A:BuyClick(A.readyBuy and A.readyBuy.row or q.rows[q.index],false,q) end
  local list=A.db.lists[p.name:GetText()] or {}; local old=p.quotedSource or {}
  if not A:RefreshQueueShoppingList(list) then return A:Notify('list-changed') end
  if p.quotedMarket~=(A.marketKey or A:MarketKey()) or p.name:GetText()~=p.quotedList or #list~=#old then return A:Notify('list-changed') end
  for i,e in ipairs(list) do local was=old[i]; for _,k in ipairs({'key','quantity','cap','scope'}) do if e[k]~=was[k] then return A:Notify('list-changed') end end end
  local ok,err=A:BuyMaterialQuote(p.quote,GetMoney(),function(e)
   -- Reduce this explicit shopping target after a confirmed purchase. The next
   -- quote cannot repurchase items that are still on their way by mail.
   for _,item in ipairs(list) do if item.key==e.key then
    if list.recipe or item.queueDemand then
     A:RecordListPurchase(item.key,e.count)
    else item.quantity=math.max(A:Have(item.key,item.scope),item.quantity-e.count) end
    break
   end end
   A:Dirty()
  end)
  if not ok then A:Notify(err) else if A.procurement then A.procurement.panel=p;A.procurement.listName=p.name:GetText() end;p.quote=nil end
 end)
end
function A:RenderListAcquisition(p)
 if self:HasSkillet() then p.skilletQueue:Show() else p.skilletQueue:Hide() end
 local busy=self:ListBusy();local list=self.db.lists[p.name:GetText()] or {}
 local recipe=self:ListRecipe(list)
 if recipe then
  p.itemEditor:Hide();p.recipeEditor:Show();p.recipeName:SetText(recipe.name)
  if p.recipeList~=list then p.crafts:SetText(recipe.count);p.recipeList=list end
  local lo=(recipe.nummade or 1)*recipe.count;local hi=(recipe.maxmade or recipe.nummade or 1)*recipe.count
  p.recipeYield:SetText(self:L('Produces: ','Elkészül: ')..lo..(hi~=lo and ('–'..hi) or '')..self:L(' items',' db'))
  p.crafts:EnableMouse(not busy);p.crafts:EnableKeyboard(not busy)
 else p.recipeEditor:Hide();p.itemEditor:Show();p.recipeList=nil end
 local function enable(button,yes) if yes then button:Enable() else button:Disable() end end
 enable(p.quoteButton,not busy and #list>0)
 local q=self.procurement;local ready=q and q.buying and q.panel==p and q.listName==p.name:GetText() and self.readyBuy and self.readyBuy.procurement==q and not self.scan and not self.trade
 p.buyAll:SetText(ready and (self:L('Buy stack','Stack megvétele')..' '..q.index..' / '..#q.rows..' — '..self:Money(self.readyBuy.price)) or (q and q.buying and q.panel==p and q.listName==p.name:GetText() and self:L('Preparing next stack…','Következő stack előkészítése…') or (p.quote and p.quote.complete==false and self:L('Prepare available items','Elérhető tételek előkészítése') or self:L('Prepare purchases','Vásárlás előkészítése'))))
 enable(p.buyAll,ready or (not busy and p.quote and #p.quote.plans>0 and p.quotedList==p.name:GetText() and p.quotedMarket==(self.marketKey or self:MarketKey()) and p.quote.cost<=GetMoney()))
 local selected=self:SelectedListItem(p)
 self:UpdateFarmButton(p.farmButton,selected and selected.key)
 enable(p.searchSelected,not busy and selected)
 enable(p.removeSelected,not busy and selected and not recipe)
 enable(p.updateRecipe,not busy)
 enable(p.saveItem,not busy);enable(p.newList,not busy);enable(p.deleteList,not busy and self.db.lists[p.name:GetText()])
 enable(p.skilletQueue,not busy)

end
function A:RenderShoppingList(p)
 self:NormalizeRecipeListName(p)
 local name=p.name:GetText();local list=self.db.lists[name] or {};local market=self.marketKey or self:MarketKey()
 local quote=p.quotedList==name and p.quotedMarket==market and (p.quote or p.quoteProgress)
 local plans,unavailable,original={},{},{}
 if quote then
  for _,plan in ipairs(quote.plans or {}) do plans[plan.entry.key]=plan end
  unavailable=quote.unavailable or {}
  for _,entry in ipairs(p.quotedSource or {}) do original[entry.key]=entry end
 end
 local observations=self.listResultsName==name and self.listResultsMarket==market and self.listResults or {}
 local function format(row)
  local have=self:Have(row.key,row.scope);local need=self:AcquisitionMissing(row)
  local unit,cost,state,estimate
  local was=original[row.key];local plan=plans[row.key]
  local matches=was and was.quantity==row.quantity and was.cap==row.cap and was.scope==row.scope
  if plan and plan.need~=need then plan=nil end
  local pending,seen=0,0
  if row.fromRecipeList then pending,seen=self:ListIncoming(row.key);if row.queueDemand then pending=self:QueueIncoming(row.key) end end
  local price=quote and quote.prices and quote.prices[row.key]
  if need==0 then
   cost=0
   state=have>=row.quantity and self:L('In stock','Rendelkezésre áll') or self:L('Awaiting delivery','Kézbesítésre vár')
   local observation=price or observations[row.key]
   if observation then unit=observation.unit else unit=self:ProfessionCachedUnit(row.key) end
  elseif matches and plan then
   local quantity=0;for _,offer in ipairs(plan.rows or {}) do quantity=quantity+offer.count end
   cost=plan.cost;unit=quantity>0 and cost/quantity or nil;state=self:L('Quoted','Árazva')
  elseif matches and unavailable[row.key] then unit=price and price.unit;state=self:L('Unavailable','Nem elérhető')
  elseif price or observations[row.key] then
   local observation=price or observations[row.key]
   unit=observation.unit
   if unit then cost=math.ceil(unit*need);estimate=true;state=observation.complete and self:L('Scanned','Beolvasva') or self:L('Partial scan','Részleges scan')
   else state=observation.complete and self:L('No buyout','Nincs ajánlat') or self:L('Incomplete','Hiányos') end
  else
   unit=self:ProfessionCachedUnit(row.key)
   if unit then cost=math.ceil(unit*need);estimate=true;state=self:L('Cached estimate','Cache-becslés')
   else state=self:L('Waiting','Várakozik') end
  end
  if matches and self.procurement==quote then
   local current=quote.entries and quote.entries[quote.index]
   if current and current.key==row.key and not plan and not unavailable[row.key] then state=self:L('Scanning…','Keresés…') end
  end
  if self.listRefresh and self.listResultsName==name and self.scan and self.scan.query.key==row.key then state=self:L('Scanning…','Keresés…') end
  if seen>0 then state=state..self:L(' • in mailbox: ',' • postán: ')..seen end
  if pending>seen then state=state..self:L(' • in transit: ',' • úton: ')..(pending-seen) end
  return {self:DisplayItem(row),row.quantity,have,unit and self:Money(unit) or '—',cost and ((estimate and '~ ' or '')..self:Money(cost)) or '—',self:Money(row.cap),state},cost,estimate
 end
 local display={};local allTotal,allUnknown,allEstimated=0,0,0
 for _,row in ipairs(list) do
  local values,cost,estimate=format(row);display[row]=values
  allTotal=allTotal+(cost or 0);if cost==nil then allUnknown=allUnknown+1 end;if estimate then allEstimated=allEstimated+1 end
 end
 self:FillTable(p.table,list,function(row) return display[row] end)
 p.names:SetText(self:L('Missing materials: ','Hiányzó anyagok: ')..self:Money(allTotal)..(allEstimated>0 and self:L(' • includes estimates',' • becslést is tartalmaz') or '')..(allUnknown>0 and (' • '..allUnknown..self:L(' unpriced',' árazatlan')) or ''))
 if p.quote and p.quotedList==name and p.quote.cost>GetMoney() then p.names:SetText(p.names:GetText()..self:L(' • Not enough money',' • Nincs elég pénz')) end
 self:RenderListAcquisition(p)
end

function A:ListBusy()
 return self.scan or self.procurement or self.trade or self.jobs.commit
end
function A:SelectedListItem(p)
 if self.selectedView~='Lists' or p.selectionList~=p.name:GetText() then return end
 for _,row in ipairs(self.db.lists[p.name:GetText()] or {}) do if row==self.selected then return row end end
end
function A:CanPauseSearch()
 return self.scan and not self.procurement and not self.trade and not self.listRefresh and not self.scan.query.private and not self.scan.query.find
end
function A:RenderActionButtons()
 local f=self.window;if not f then return end
 local function enable(button,yes) if yes then button:Enable() else button:Disable() end end
 enable(f.scanButton,self.ah and not self:ListBusy())
 enable(f.pauseButton,self:CanPauseSearch() or (self.paused and not self:ListBusy()))
 f.pauseButton:SetText(self.paused and self:L('Resume','Folytatás') or self:L('Pause','Szünet'))
 enable(f.stopButton,self.scan or self.procurement or self.jobs.commit or self.jobs.planner or self.paused or (self.trade and self.trade.kind=='post'))
 local picker=self.recipePicker
 if picker and picker.ready then
  local r=self:SelectedRecipe();enable(picker.import,not self:ListBusy() and r and #r>0 and self:Integer(picker.count:GetText(),1,2000))
 end
end
