local A=MortoizesAuctions
local E=ElvUI[1]
local S=E:GetModule('Skins')
local function label(p,t,x,y,w,h)
 local f=p:CreateFontString(nil,'OVERLAY','GameFontNormal'); f:SetPoint('TOPLEFT',x,y); f:SetWidth(w); f:SetHeight(h or 20); f:SetJustifyH('LEFT'); f:SetText(t)
 A:UIFont(f)
 return f
end
local function btn(p,t,x,y,w,fn) return A:CreateButton(p,t,x,y,w,fn) end
local function edit(p,t,x,y,w,value)
 label(p,t,x,y,w); local e=CreateFrame('EditBox',nil,p,'InputBoxTemplate'); e:SetSize(w,24); e:SetPoint('TOPLEFT',x,y-20); e:SetAutoFocus(false); e:SetMaxLetters(120); e:StripTextures(); S:HandleEditBox(e); if A.EnhanceEdit then A:EnhanceEdit(e) end; e:SetText(value or '')
 A:UIFont(e)
 e:SetScript('OnEscapePressed',function(s) s:ClearFocus() end); return e
end
local function check(p,t,x,y,w)
 local c=CreateFrame('CheckButton',nil,p,'UICheckButtonTemplate'); c:SetSize(22,22); c:SetPoint('TOPLEFT',x,y); S:HandleCheckBox(c); label(p,t,x+25,y-2,w-25); return c
end
local function box(p,x,y,w,h)
 local f=CreateFrame('Frame',nil,p); f:SetPoint('TOPLEFT',x,y); f:SetSize(w,h);A:UIFrame(f); f:EnableMouse(true); f:HookScript('OnShow',function() A:RepairFrameLevels(f) end); return f
end
local function value(e) return e:GetText() end
A.BrowseWidgets={label=label,button=btn,edit=edit,check=check,box=box}
function A:Choice(p,title,x,y,w,choices,initial,changed)
 label(p,title,x,y,w); local b=btn(p,'',x,y-20,w,function() end)
 local suffix='  v'
 if b.workshopTheme then
  suffix=''
  local arrow=b:CreateTexture(nil,'OVERLAY');arrow:SetTexture(E.Media.Textures.ArrowUp);arrow:SetTexCoord(0,1,1,0)
  arrow:SetSize(12,12);arrow:SetPoint('RIGHT',-5,0)
  b.captionText:ClearAllPoints();b.captionText:SetPoint('TOPLEFT',7,-2);b.captionText:SetPoint('BOTTOMRIGHT',-20,2);b.captionText:SetJustifyH('LEFT')
 end
 b.choices=choices; b.value=initial
 function b:Entries() return type(self.choices)=='function' and self.choices() or self.choices end
 function b:SetValue(v)
  self.value=v
  for _,entry in ipairs(self:Entries()) do if entry[1]==v then self:SetText(entry[2]..suffix); return end end
  self:SetText(A:L('Select…','Válassz…')..suffix)
 end
 b:SetValue(initial)
 b:SetScript('OnClick',function()
  local host=p; while host and not host.choiceHost do host=host:GetParent() end; host=host or A.window or UIParent
  if not A.choiceMenu then
   local menu=box(host,0,0,280,350); menu:SetFrameStrata('DIALOG'); menu:SetFrameLevel(host:GetFrameLevel()+60); menu.rows={}
   for i=1,12 do local row=btn(menu,'',5,-5-(i-1)*27,270,function() end); menu.rows[i]=row end
   menu.hint=label(menu,A:L('Mouse wheel: more • click: choose','Görgő: továbbiak • kattintás: választás'),6,-330,270)
   menu:EnableMouseWheel(true); menu:SetScript('OnMouseWheel',function(_,d) menu.offset=math.max(0,math.min(math.max(0,#menu.entries-12),menu.offset-d*3)); A:DrawChoices() end)
   A.choiceMenu=menu
  end
  local m=A.choiceMenu
  if m:IsShown() and m.owner==b then m:Hide(); return end
  m:SetParent(host); m:SetFrameLevel(host:GetFrameLevel()+60)
  m.owner=b; m.entries=b:Entries(); m.offset=0; m:SetWidth(math.max(230,w)); m:SetHeight(math.min(12,#m.entries)*27+28)
  for _,row in ipairs(m.rows) do row:SetWidth(math.max(230,w)-10) end
  m.hint:ClearAllPoints(); m.hint:SetPoint('BOTTOMLEFT',6,2); m.hint:SetWidth(math.max(230,w)-12); m.changed=changed; m:ClearAllPoints()
  local side=x>=500 and 'RIGHT' or 'LEFT'
  if y<-300 then m:SetPoint('BOTTOM'..side,b,'TOP'..side,0,2) else m:SetPoint('TOP'..side,b,'BOTTOM'..side,0,-2) end
  m:Show(); A:DrawChoices()
 end)
 return b
end
function A:DrawChoices()
 local m=self.choiceMenu
 self:RepairFrameLevels(m)
 for i,row in ipairs(m.rows) do local e=m.entries[m.offset+i]
  if e then row:SetText(e[2]); row:Show(); row:SetScript('OnClick',function() local previous=m.owner.value; m.owner:SetValue(e[1]); m:Hide(); if m.changed and previous~=e[1] then m.changed(e[1]) end end) else row:Hide() end
 end
end
function A:ChooseCategory(node)
 local p=self.panels.Buy
 if not node.class then p.expandedClass=nil; p.expandedSubclass=nil
 elseif not node.subclass then
  p.expandedClass=p.expandedClass~=node.class and node.class or nil; p.expandedSubclass=nil
 elseif not node.invType then
  local same=p.expandedClass==node.class and p.expandedSubclass==node.subclass
  p.expandedClass=node.class; p.expandedSubclass=not same and node.subclass or nil
 else p.expandedClass=node.class; p.expandedSubclass=node.subclass end
 p.category=self:Copy(node); self:DrawCategories()
end
function A:DrawCategories()
 local p=self.panels.Buy; local entries=self:Categories()
 p.categoryOffset=math.max(0,math.min(p.categoryOffset or 0,math.max(0,#entries-#p.categoryRows)))
 local offset=p.categoryOffset
 for i,b in ipairs(p.categoryRows) do local e=entries[offset+i]
  if e then
   local selected=(p.category.class==e.class and p.category.subclass==e.subclass and p.category.invType==e.invType)
   b:SetText(''); b.label:ClearAllPoints(); b.label:SetPoint('TOPLEFT',6+e.depth*10,-2); b.label:SetWidth(140-e.depth*10)
   local marker=e.expandable and (e.expanded and '- ' or '+ ') or ''
   b.label:SetText(selected and A:ColorText('blue',marker..e.name) or marker..e.name)
   A:UISelection(b,selected);b:Show()
   b:SetScript('OnClick',function() A:ChooseCategory(e) end)
  else b:Hide() end
 end
 local c=p.category; local path={}
 if c.class then path[#path+1]=select(c.class,GetAuctionItemClasses()) end
 if c.subclass then path[#path+1]=select(c.subclass,GetAuctionItemSubClasses(c.class)) end
 if c.slot then path[#path+1]=_G[c.slot] or c.slot end
 for i,name in ipairs(path) do path[i]=self:CategoryLabel(name) end
 p.path:SetText(#path>0 and table.concat(path,' > ') or self:L('All categories','Minden kategória'))
end
function A:ReadBrowseForm()
 local p=self.panels.Buy; local f={}; local q={name=value(p.name)}
 local key=self:Key(q.name)
 if key then q.link=q.name; q.key=key; q.name=GetItemInfo(q.link); if not q.name then return nil,self:L('Item name not cached yet.','A tárgynév még nincs a cache-ben.') end end
 f.name=q.name; f.key=q.key; f.quality=p.quality.value>=0 and p.quality.value or nil
 q.quality=f.quality; q.usable=p.usable:GetChecked() and true or nil; f.usable=q.usable
 for _,k in ipairs({'class','subclass','invType'}) do q[k]=p.category[k] end
 f.slot=p.category.slot
 if q.class then f.classLabel=select(q.class,GetAuctionItemClasses()) end
 if q.subclass then f.subclassLabel=select(q.subclass,GetAuctionItemSubClasses(q.class)) end
 for _,spec in ipairs({{'reqMin',p.min,1,80},{'reqMax',p.max,1,80},{'itemMin',p.itemMin,1,500},{'itemMax',p.itemMax,1,500},{'stackCount',p.stackCount,1,1000},{'statMin1',p.statMin1,1,10000},{'statMin2',p.statMin2,1,10000},{'referenceMax',p.referenceMax,1,1000}}) do
  if value(spec[2])~='' then f[spec[1]]=self:Integer(value(spec[2]),spec[3],spec[4]); if not f[spec[1]] then return nil,self:L('Invalid number: ','Érvénytelen szám: ')..spec[1] end end
 end
 for _,prefix in ipairs({'req','item','stack'}) do if f[prefix..'Min'] and f[prefix..'Max'] and f[prefix..'Min']>f[prefix..'Max'] then return nil,self:L('Minimum exceeds maximum: ','A minimum nagyobb a maximumnál: ')..prefix end end
 for _,k in ipairs({'unitMax','stackPriceMax'}) do if value(p[k])~='' then f[k]=self:ParseMoney(value(p[k])); if not f[k] then return nil,self:L('Invalid gold amount.','Érvénytelen aranyösszeg.') end; if f[k]==0 then f[k]=nil end end end
 f.stat1=p.stat1.value; f.stat2=p.stat2.value; f.statMin1=f.statMin1 or 1; f.statMin2=f.statMin2 or 1
 f.stackMin=f.stackCount; f.stackMax=f.stackCount; f.stackMode='any'; f.seller=value(p.seller); f.buyOnly=p.buyOnly:GetChecked() and true or nil; f.noOwn=p.noOwn:GetChecked() and true or nil; f.exactName=p.exactName:GetChecked() and true or nil
 -- Warmane server level semantics are not trusted. Filter required character
 -- level from GetItemInfo locally, independently of item level.
 q.minLevel=nil; q.maxLevel=nil
 return {query=q,filter=f,category=self:Copy(p.category),priceBasis=p.ratioMode}
end
function A:ApplyBrowse(search)
 local form,err=self:ReadBrowseForm(); if not form then return self:Notify(err) end
 local p=self.panels.Buy
 if search and self.scan then return self:Notify(self:L('Stop the current scan before starting another.','Új keresés előtt állítsd le a futó scant.')) end
 p.applied=form.filter; self:InvalidateBrowser(); p.table.offset=0; self:BrowseTab('offers')
 if self.choiceMenu then self.choiceMenu:Hide() end
 if search then self.browseQueryOwn=true; self:StartScan(form.query); self.browseQueryOwn=nil end
end
function A:LoadBrowseForm(form)
 local p=self.panels.Buy; local f=form.filter or {}; local q=form.query or {}
 local basis=form.priceBasis or (f.referenceMax and 'history')
 if basis=='average' or basis=='history' or basis=='current' then p.ratioMode=basis;p.ratioChoice:SetValue(basis) end
 p.name:SetText(q.link or q.name or ''); p.category=self:Copy(form.category or {})
 p.expandedClass=p.category.class; p.expandedSubclass=p.category.subclass
 p.quality:SetValue(f.quality or -1); p.min:SetText(f.reqMin or ''); p.max:SetText(f.reqMax or '')
 for _,k in ipairs({'itemMin','itemMax','statMin1','statMin2','referenceMax','seller'}) do p[k]:SetText(f[k] or '') end
 for _,k in ipairs({'unitMax','stackPriceMax'}) do p[k]:SetText(f[k] and A:GoldInput(f[k]) or '') end
 p.stat1:SetValue(f.stat1 or ''); p.stat2:SetValue(f.stat2 or ''); p.stackCount:SetText(f.stackCount or (f.stackMin==f.stackMax and f.stackMin) or (f.stackMode=='single' and 1) or '')
 for _,k in ipairs({'buyOnly','noOwn','exactName'}) do p[k]:SetChecked(f[k]) end
 p.usable:SetChecked(q.usable); p.categoryOffset=0; self:DrawCategories()
end
function A:BrowseTab(key)
 local p=self.panels.Buy; p.subtab=key
 for name,f in pairs(p.pages) do if name==key then f:Show() else f:Hide() end end
 for name,b in pairs(p.tabs) do b:SetText(name==key and self:ColorText('blue',b.caption) or b.caption);self:UISelection(b,name==key) end
 if self.choiceMenu then self.choiceMenu:Hide() end
end
function A:CreatePriceBasisChoice(parent,x,y,width)
 local p=self.panels.Buy
 local basis=self.db.settings.browsePriceBasis
 if basis~='history' and basis~='current' then basis='average' end
 p.ratioMode=basis
 local choices={}
 for _,mode in ipairs({'average','history','current'}) do choices[#choices+1]={mode,self:BrowseBasisLabel(mode)} end
 return self:Choice(parent,self:L('Price % basis','Ár % alapja'),x,y,width,choices,basis,function(value)
  p.ratioMode=value;self.db.settings.browsePriceBasis=value;p.table.offset=0;self:InvalidateBrowser(true)
 end)
end
function A:BuildBuy()
 local p=self.panels.Buy; p.category={}; p.applied={}; p.sortField='unit'; p.sortDescending=false
 self.db.searches=self.db.searches or {}; p.tabs={}; p.pages={}
 for i,t in ipairs({{'offers','Offers','Ajánlatok'},{'filters','Equipment / price filters','Felszerelés / árszűrők'},{'saved','Saved searches','Mentett keresések'},{'planner','Stack planner','Stacktervező'}}) do
  local key=t[1]; local b=btn(p,self:L(t[2],t[3]),(i-1)*214,0,206,function() A:BrowseTab(key) end); b.caption=self:L(t[2],t[3]); p.tabs[key]=b
 end
 local main=CreateFrame('Frame',nil,p); main:SetAllPoints(); p.pages.offers=main
 -- Leave the tab strip uncovered; all search sections are separate visible boxes.
 local search=box(main,0,-32,856,94)
 p.name=edit(search,self:L('Name / item link','Név / tárgylink'),8,-3,260); p.name:SetMaxLetters(400)
 p.name:HookScript('OnEditFocusGained',function(s) A.itemEdit=s end); p.name:HookScript('OnEditFocusLost',function(s) if A.itemEdit==s then A.itemEdit=nil end end); p.name:SetScript('OnEnterPressed',function(s) s:ClearFocus(); A:ApplyBrowse(true) end)
 local qualities={{-1,self:L('Any quality','Minden minőség')}}; for i=0,6 do qualities[#qualities+1]={i,self:L(({'Poor','Common','Uncommon','Rare','Epic','Legendary','Artifact'})[i+1],({'Silány','Közönséges','Szokatlan','Ritka','Epikus','Legendás','Ereklye'})[i+1])} end
 p.quality=self:Choice(search,self:L('Quality','Minőség'),278,-3,145,qualities,-1)
 btn(search,self:L('Search','Keresés'),435,-23,130,function() A:ApplyBrowse(true) end)
 btn(search,self:L('Reset','Alaphelyzet'),575,-23,125,function() A:LoadBrowseForm({}); p.applied={}; A:InvalidateBrowser() end)
 p.usable=check(search,self:L('Usable','Használható'),712,-23,135)
 p.min=edit(search,self:L('Char. min','Kar. min.'),8,-47,70); p.max=edit(search,self:L('Char. max','Kar. max.'),86,-47,70)
 p.stackCount=edit(search,self:L('Items per stack (blank = any)','Darab / stack (üres = mind)'),166,-47,200); p.stackCount:SetNumeric(true); p.stackCount:SetMaxLetters(4)
 p.stackCount:SetScript('OnTextChanged',function(_,user) if user then A:ApplyStackFilter() end end)
 p.stackCount:SetScript('OnEnterPressed',function(f) f:ClearFocus(); A:ApplyStackFilter() end)
 p.ratioChoice=self:CreatePriceBasisChoice(search,386,-47,314)
 btn(search,self:L('Filter','Szűrés'),712,-67,135,function() A:ApplyBrowse(false) end)
 p.path=label(main,'',0,-130,850,20)
 p.sidebar=box(main,0,-154,164,364); label(p.sidebar,self:L('CATEGORIES','KATEGÓRIÁK'),8,-6,150)
 p.categoryRows={}; for i=1,15 do p.categoryRows[i]=btn(p.sidebar,'',5,-28-(i-1)*21,154,function() end); p.categoryRows[i]:SetHeight(21); p.categoryRows[i].label=label(p.categoryRows[i],'',6,-2,140,18) end
 label(p.sidebar,self:L('Wheel: more categories','Görgő: továbbiak'),8,-345,148,18)
 p.sidebar:EnableMouseWheel(true); p.sidebar:SetScript('OnMouseWheel',function(_,d) p.categoryOffset=math.max(0,math.min(math.max(0,#A:Categories()-15),(p.categoryOffset or 0)-d*3)); A:DrawCategories() end)
 p.table=self:MakeTable(main,-154,{},nil,{left=174,width=682,count=8,widths={160,30,40,40,90,90,60,72},columns={'name','count','requiredLevel','itemLevel','unit','buyout','ratio','owner'},sort=function(field)
  A:SortBrowseBy(field)
 end})
 p.buyButton=btn(main,self:L('Buy','Kivásárlás'),174,-426,130,function() if A.selectedView=='Buy' then A:BuyClick(A.selected,false) end end)
 p.bidButton=btn(main,self:L('Bid','Licitálás'),312,-426,110,function() if A.selectedView=='Buy' then A:BuyClick(A.selected,true) end end)
 btn(main,self:L('Only this item','Csak ez a tárgy'),430,-426,145,function() if A.selectedView=='Buy' and A.selected then p.applied.key=A.selected.key; A:InvalidateBrowser() end end)
 btn(main,self:L('All','Összes'),583,-426,95,function() p.applied.key=nil; A:InvalidateBrowser() end)
 btn(main,self:L('Stack planner','Stacktervező'),686,-426,170,function() A:BrowseTab('planner') end)
 local detail=box(main,174,-458,682,60); p.comparison=label(detail,'',6,-4,670,52); p.comparison:SetJustifyV('TOP')
 p.progress=label(main,'',490,-397,360,22)
 local saved=box(p,0,-34,856,484); p.pages.saved=saved
 label(saved,self:L('SAVED SEARCHES — reuse a complete set of conditions','MENTETT KERESÉSEK — teljes feltételrendszer újrahasználata'),12,-12,830)
 p.saved=self:Choice(saved,self:L('Load search','Keresés betöltése'),12,-55,390,function() local t={{'',next(A.db.searches) and A:L('Select…','Válassz…') or A:L('No saved searches','Nincs mentett keresés')}}; for _,k in ipairs(A:Keys(A.db.searches)) do t[#t+1]={k,k} end; return t end,'',function(name) if A.db.searches[name] then A:LoadBrowseForm(A.db.searches[name]); p.savedName:SetText(name); A:BrowseTab('offers') end end)
 p.savedName=edit(saved,self:L('Save current conditions as','Aktuális feltételek mentése néven'),12,-115,390)
 btn(saved,self:L('Save','Mentés'),12,-180,185,function() local form,err=A:ReadBrowseForm(); if not form then return A:Notify(err) end; local name=value(p.savedName):sub(1,64); if name=='' then return end; if not A.db.searches[name] and A:Count(A.db.searches)>=30 then return A:Notify('30 saved searches maximum') end; A.db.searches[name]=form; p.saved:SetValue(name); A:Notify(A:L('Search saved.','Keresés mentve.')) end)
 btn(saved,self:L('Delete','Törlés'),209,-180,193,function() local name=p.saved.value; if A.db.searches[name] then A.db.searches[name]=nil; p.saved:SetValue('') end end)
 self:BuildAdvancedSearch(p); p.pages.filters=p.advanced; self:BuildPlanner(p); self:DrawCategories(); self:BrowseTab('offers')
end
function A:ApplyStackFilter()
 local p=self.panels.Buy; local raw=value(p.stackCount); local count=raw~='' and self:Integer(raw,1,1000) or nil
 if raw~='' and not count then return end
 p.applied.stackCount=count; p.applied.stackMin=count; p.applied.stackMax=count; p.applied.stackMode='any'
 self:InvalidateBrowser(true); p.table.offset=0
end
function A:BuildAdvancedSearch(p)
 local f=box(p,0,-34,856,484); p.advanced=f; f:SetFrameLevel(p:GetFrameLevel()+40)
 label(f,self:L('SEARCH CRITERIA — all selected conditions must match','KERESÉSI FELTÉTELEK — minden megadott feltételnek teljesülnie kell'),12,-10,755)
 local stats={}; for _,s in ipairs(self.statChoices) do stats[#stats+1]={s[1],s[2]} end
 p.stat1=self:Choice(f,self:L('Required stat','Kötelező stat'),12,-38,230,stats,''); p.statMin1=edit(f,self:L('Minimum','Minimum'),250,-38,70,'1')
 p.stat2=self:Choice(f,self:L('Second stat (AND)','Második stat (ÉS)'),350,-38,230,stats,''); p.statMin2=edit(f,self:L('Minimum','Minimum'),590,-38,70,'1')
 p.itemMin=edit(f,self:L('Min. item level (ilvl)','Min. tárgyszint (ilvl)'),12,-94,230); p.itemMax=edit(f,self:L('Max. item level (ilvl)','Max. tárgyszint (ilvl)'),350,-94,230)
 p.unitMax=edit(f,self:L('Unit cap (gold)','Darabár plafon (g)'),12,-150,150); p.stackPriceMax=edit(f,self:L('Stack cap (gold)','Stackár plafon (g)'),174,-150,150)
 A:BindGoldInput(p.unitMax); A:BindGoldInput(p.stackPriceMax)
 p.referenceMax=edit(f,self:L('Max % reference','Max. referencia %'),336,-150,150); p.seller=edit(f,self:L('Seller name contains','Eladó neve tartalmazza'),498,-150,260)
 p.buyOnly=check(f,self:L('Buyout offers only','Csak kivásárolható'),12,-209,200); p.noOwn=check(f,self:L('Hide own / known alts','Saját / ismert alt kizárva'),230,-209,250); p.exactName=check(f,self:L('Exact item name','Pontos tárgynév'),500,-209,220)
 label(f,self:L('Defense rating means an item stat. Item level and required character level are different.','A Defense rating tárgystat. Az item level és a viseléshez szükséges karakterszint külön adat.'),12,-246,755,35)
 btn(f,self:L('Search AH','Keresés az AH-ban'),12,-300,205,function() A:ApplyBrowse(true) end)
 btn(f,self:L('Filter loaded offers','Beolvasott ajánlatok szűrése'),230,-300,300,function() A:ApplyBrowse(false) end)
 btn(f,self:L('Close','Bezárás'),625,-300,140,function() A:BrowseTab('offers') end)
 f:Hide()
end
function A:BuildPlanner(p)
 local f=box(p,0,-34,856,484); p.planner=f; p.pages.planner=f
 p.quantity=edit(f,self:L('Wanted quantity','Kért darab'),12,-12,135,'1'); p.extra=edit(f,self:L('Allowed extra','Engedett többlet'),159,-12,135,'0')
 p.maxUnit=edit(f,self:L('Unit cap (g; 0=none)','Darabár plafon (g; 0=nincs)'),306,-12,195,'0'); p.budget=edit(f,self:L('Budget (g; 0=none)','Keret (g; 0=nincs)'),513,-12,255,'0')
 A:BindGoldInput(p.maxUnit); A:BindGoldInput(p.budget)
 btn(f,self:L('Calculate best stacks','Legjobb stackek tervezése'),12,-80,235,function()
  if A.resultTruncated then return A:Notify(A:L('Narrow the search before planning: only part of the offer list is retained.','Tervezés előtt szűkítsd a keresést: a találati lista egy részét őrizzük.')) end
  if not A.selected or A.selectedView~='Buy' or A.scan then return A:Notify(A:L('Finish scanning and select an offer.','Fejezd be a scant és jelölj ki ajánlatot.')) end
  local cap,budget=A:ParseMoney(value(p.maxUnit)),A:ParseMoney(value(p.budget)); if not cap or not budget then return A:Notify(A:L('Invalid gold limit.','Érvénytelen aranykorlát.')) end
  local started,err=A:PlanPurchase(A:GetBrowserView().rows,A.selected.key,tonumber(value(p.quantity)),tonumber(value(p.extra)),cap,budget,function(plan,why) A.plan=plan; A:Notify(plan and (plan.quantity..' / '..A:Money(plan.cost)) or why) end)
  if not started then A:Notify(err) end
 end)
 btn(f,self:L('Buy next planned stack','Terv következő stackje'),260,-80,260,function() if A.plan and A.plan.rows[1] then A:BuyClick(A.plan.rows[1],false) end end)
 btn(f,self:L('Close','Bezárás'),628,-80,140,function() f:Hide() end)
 p.planInfo=label(f,'',12,-121,755,55); f:Hide()
end
function A:RenderBuy()
 local p=self.panels.Buy; local view=self:GetBrowserView(); local fields={'name','count','requiredLevel','itemLevel','unit','buyout','ratio','owner'}
 local selected=self.selectedView=='Buy' and self.selected
 local preparing=self.jobs.browseLocate or (self.scan and self.scan.query.browseLocate)
 p.buyButton:SetText(preparing and self:L('Checking offer…','Ellenőrzés…') or self:L('Buyout','Megveszem'))
 local canAct=selected and not preparing and not self.scan and self:CanTrade()
 if canAct and selected.buyout>0 then p.buyButton:Enable() else p.buyButton:Disable() end
 if canAct and not selected.high then p.bidButton:Enable() else p.bidButton:Disable() end
 if p.drawnView~=view or p.drawnOffset~=p.table.offset or p.drawnSelection~=selected then
  local basis=view.basis or p.ratioMode
  local headers={self:L('Item','Tárgy'),self:L('Qty','Db'),self:L('Req.','Kar.'),'ilvl',self:L('Unit price','Darabár'),self:L('Stack price','Stackár'),(basis=='current' and 'Min %' or basis=='history' and self:L('Med %','Med %') or self:L('Avg %','Átlag %')),self:L('Seller','Eladó')}
  for i,field in ipairs(fields) do if view.field==field then headers[i]=headers[i]..(view.descending and ' v' or ' ^') end end
  p.table.headers=headers
  self:FillTable(p.table,view.rows,function(r)
   local ratio=r.ratio and ((r.ratio<100 and '|cff55dd88' or r.ratio>100 and '|cffff8855' or '|cffdddddd')..string.format('%.0f%%',r.ratio)..'|r') or '—'
   return {r.link or r.name,r.count,r.requiredLevel or '?',r.itemLevel or '?',self:Money(r.buyout>0 and r.buyout/r.count or nil),self:Money(r.buyout>0 and r.buyout or nil),ratio,r.owner}
  end)
  p.drawnView=view;p.drawnOffset=p.table.offset;p.drawnSelection=selected
 end
 p.progress:SetText(#view.rows..self:L(' shown / ',' látható / ')..(self.resultTruncated and (self.resultRead or view.scanned) or view.scanned)..self:L(' read',' beolvasott')..(self.resultTruncated and self:L(' | limited list',' | korlátos lista') or '')..(view.unknown>0 and (' | '..view.unknown..self:L(' missing data',' adata hiányzik')) or '')..(self.scan and self:L(' • scanning',' • scan folyamatban') or ''))
 p.comparison:SetText(self:ComparisonText(self.selectedView=='Buy' and self.selected or nil,view))
 p.planInfo:SetText(self.plan and (self:L('Remaining plan: ','Hátralévő terv: ')..self.plan.quantity..' / '..self:Money(self.plan.cost)..'\n'..self:L('Each stack requires a fresh confirmation.','Minden stack külön, friss megerősítést kér.')) or self:L('Whole-stack planning uses currently filtered offers. No automatic spending.','Az egész stackes terv az aktuálisan szűrt ajánlatokból készül. Nincs automatikus költés.'))
end
