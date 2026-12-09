local function __m(value) local L=_G["Mortoizes_Auctions_DocumentationLocale"];return L and L:Source(value)or value end
local A=MortoizesAuctions
local E=ElvUI[1]
local S=E:GetModule('Skins')
-- Raw item payloads are identifiers, not display text. Preserve saved names
-- until the client item cache can supply a complete, quality-coloured hyperlink.
function A:DisplayItem(row)
 local raw=row.link or (row.key and ('item:'..row.key))
 if type(raw)=='string' and raw:find('|Hitem:',1,true) and raw:find('|h[',1,true) then return raw end
 local cachedName,cachedLink
 if raw then cachedName,cachedLink=GetItemInfo(raw) end
 if type(cachedLink)=='string' and cachedLink:find('|Hitem:',1,true) and cachedLink:find('|h[',1,true) then return cachedLink end
 local name=row.name or cachedName
 local payload=type(raw)=='string' and raw:match('(item:[%d:%-]+)')
 if name and payload then return '|H'..payload..'|h['..name:gsub('|','')..']|h' end
 return name or self:L('Item #','Tárgy #')..tostring(row.key or '?')
end
local function text(parent,value,x,y,width,size)
 local f=parent:CreateFontString(nil,'OVERLAY','GameFontNormal'); f:SetPoint('TOPLEFT',x,y); f:SetWidth(width or 150); f:SetJustifyH('LEFT');A:UIFont(f,size); f:SetText(value or ''); return f
end
-- Original client can leave child controls below elevated popup backgrounds.
-- Repair only our tree, at open/attach boundaries, never on every render tick.
function A:RepairFrameLevels(parent)
 local level=parent:GetFrameLevel()
 for _,child in ipairs({parent:GetChildren()}) do
  if child==parent.backdrop or child==parent.shadow then
   child:SetFrameLevel(math.max(0,level-1))
  else
   if child:GetFrameLevel()<level+2 then child:SetFrameLevel(level+2) end
   self:RepairFrameLevels(child)
  end
 end
end
function A:BindGoldInput(e)
 e:HookScript('OnTextChanged',function(s)
  local raw=s:GetText(); local clean=raw:gsub(',', '.'):match('^(%d*%.?%d?%d?)')
  if clean and clean~=raw then s:SetText(clean) end
 end)
end
function A:CreateButton(parent,caption,x,y,width,action)
 local b=CreateFrame('Button',nil,parent); b:SetSize(width or 110,24); b:SetPoint('TOPLEFT',x,y)
 b.workshopTheme=true;S:HandleButton(b)
 local font=b:CreateFontString(nil,'OVERLAY','GameFontNormal'); font:SetPoint('TOPLEFT',4,-2); font:SetPoint('BOTTOMRIGHT',-4,2); font:SetJustifyH('CENTER'); font:SetJustifyV('MIDDLE'); font:SetWordWrap(false)
 A:UIFont(font)
 b:SetFontString(font); b.captionText=font; b:SetText(caption or ''); b:SetScript('OnClick',action)
 local L=_G["Mortoizes_Auctions_DocumentationLocale"];if L then L:FitButton(b,font)end
 -- Custom captions are not automatically dimmed by the native Button state.
 local enable,disable=b.Enable,b.Disable
 b.Enable=function(self) enable(self);self:SetAlpha(1);A:UIFont(font) end
 b.Disable=function(self) disable(self);self:SetAlpha(.4) end
 return b
end
local function button(parent,label,x,y,w,fn) return A:CreateButton(parent,label,x,y,w,fn) end
local function edit(parent,label,x,y,w,default)
 text(parent,label,x,y,w); local e=CreateFrame('EditBox',nil,parent,'InputBoxTemplate'); e:SetSize(w,24); e:SetPoint('TOPLEFT',x,y-18); e:SetAutoFocus(false); e:SetMaxLetters(200); e:SetText(default or ''); e:StripTextures(); S:HandleEditBox(e); if A.EnhanceEdit then A:EnhanceEdit(e) end; e:SetScript('OnEscapePressed',function(s) s:ClearFocus() end); return e
end
local function check(parent,label,x,y,default)
 local b=CreateFrame('CheckButton',nil,parent,'UICheckButtonTemplate'); b:SetSize(22,22); b:SetPoint('TOPLEFT',x,y); S:HandleCheckBox(b); text(parent,label,x+25,y-4,220); b:SetChecked(default); return b
end
local function val(e) return e and e:GetText() or '' end
local function number(e,default) return tonumber(val(e)) or default end
local function panel(frame) local p=CreateFrame('Frame',nil,frame); p:SetPoint('TOPLEFT',12,-74); p:SetPoint('BOTTOMRIGHT',-12,42); p:Hide(); return p end
function A:Confirm(message,fn)
 if not self.confirm then
  local f=CreateFrame('Frame','MortoizesAuctionsConfirm',self.window or UIParent); f:SetSize(856,518); f:SetPoint('TOPLEFT',12,-74); f:SetTemplate('Default'); f:EnableMouse(true)
  text(f,self:L('REVIEW AND CONFIRM','ELLENŐRZÉS ÉS MEGERŐSÍTÉS'),18,-18,800)
  f.message=text(f,'',18,-64,800); f.message:SetHeight(260); f.message:SetJustifyV('TOP')
  button(f,self:L('Confirm','Megerősítés'),18,-360,300,function() local action=f.action; f.action=nil; f:Hide(); if A.window and A.ah then A:ShowWindow(A.view) end; if action then action() end end)
  button(f,self:L('Back / cancel','Vissza / mégse'),338,-360,300,function() f.action=nil; f:Hide(); if A.window and A.ah then A:ShowWindow(A.view) end end)
  self.confirm=f
 end
 if self.choiceMenu then self.choiceMenu:Hide() end
 for _,p in pairs(self.panels or {}) do p:Hide() end
 self.confirm:SetParent(self.window or UIParent); self.confirm:ClearAllPoints(); if self.window then self.confirm:SetPoint('TOPLEFT',12,-74) else self.confirm:SetPoint('CENTER') end
 self.confirm.message:SetText(message); self.confirm.action=fn; self:RepairFrameLevels(self.confirm); self.confirm:Show()
end
function A:ShowItemTooltip(owner,row)
 local link=row and row.link
 local raw=type(link)=='string' and (link:match('|H(item:[^|]+)|h') or link:match('^(item:[%d:%-]+)$'))
 if not raw and row and type(row.key)=='string' and row.key:match('^%d+[%d:%-]*$') then raw='item:'..row.key end
 if not raw or not self:Key(raw) then GameTooltip:Hide();return false end
 GameTooltip:SetOwner(owner,'ANCHOR_RIGHT')
 local ok=pcall(GameTooltip.SetHyperlink,GameTooltip,raw)
 if not ok then GameTooltip:Hide();return false end
 return true
end
function A:MakeTable(p,top,headers,click,style)
 style=style or {}; local left=style.left or 8; local count=style.count or 10; local headerHeight=style.headerHeight or 28
 local t={rows={},offset=0,headers=headers,click=click,headerCells={},columns=style.columns}; t.info=text(p,'',left,top,style.width or 840)
 local widths=style.widths or {280,80,150,150,170}; local x=5
 for c,w in ipairs(widths) do
  if style.sort then local field=style.columns[c]; t.headerCells[c]=button(p,'',left+x,top,w-3,function() style.sort(field) end)
  else t.headerCells[c]=text(p,'',left+x,top-4,w-3) end
  x=x+w
 end
 for i=1,count do
  local r=CreateFrame('Button',nil,p); r:SetHeight(25); r:SetWidth(style.width or 840); r:SetPoint('TOPLEFT',left,top-headerHeight-(i-1)*26); r:EnableMouse(true)
  r.bg=r:CreateTexture(nil,'BACKGROUND'); r.bg:SetAllPoints(); r.bg:SetTexture(1,1,1,i%2==0 and 0.035 or 0.015)
  r.cells={}; local x=5
  for c,w in ipairs(widths) do r.cells[c]=text(r,'',x,-5,w-4); r.cells[c]:SetWordWrap(false); x=x+w end
  r:SetScript('OnClick',function(_,mouse) if r.data then if IsShiftKeyDown and IsShiftKeyDown() and A:InsertSearchLink(r.data.link) then return end; A.selected=r.data; A.selectedView=A.view; if click then click(r.data,mouse) end; A:Dirty() end end)
  r:SetScript('OnEnter',function() if r.data and A:ShowItemTooltip(r,r.data) then if A.view=='Lists' or A.view=='Professions' then A:AddFarmTooltip(r.data.key) end; if IsShiftKeyDown and IsShiftKeyDown() and GameTooltip_ShowCompareItem then GameTooltip_ShowCompareItem(GameTooltip) end; GameTooltip:Show() end end)
  r:SetScript('OnLeave',function() GameTooltip:Hide() end)
  t.rows[i]=r
 end
 button(p,'<',left,top-headerHeight-count*26,40,function() t.offset=math.max(0,t.offset-count); A:Dirty() end)
 button(p,'>',left+46,top-headerHeight-count*26,40,function() if t.offset+count<(t.count or 0) then t.offset=t.offset+count end; A:Dirty() end)
 t.page=text(p,'',left+94,top-headerHeight-5-count*26,(style.width or 840)-100)
 p:EnableMouseWheel(true); p:SetScript('OnMouseWheel',function(_,delta) t.offset=math.max(0,math.min(math.max(0,(t.count or 0)-1),t.offset-delta*3)); A:Dirty() end)
 if self.RowScrollbar then t.scrollbar=self:RowScrollbar(p,left+(style.width or 840)-10,top-headerHeight,count*26-3,function(v) t.offset=v; A:Dirty() end) end
 return t
end
function A:FillTable(t,rows,format)
 if self.SyncScrollbar then self:SyncScrollbar(t.scrollbar,#rows-#t.rows,t.offset) end
 t.count=#rows; if t.offset>=#rows then t.offset=math.max(0,#rows-#t.rows) end
 local headers=t.headers
 if type(headers)=='string' then
  local str=headers:find('  ',1,true) and headers:gsub('%s%s+','|') or headers:gsub('%s*/%s*','|')
  headers={}; for label in (str..'|'):gmatch('(.-)|') do headers[#headers+1]=label end
 end
 for i,cell in ipairs(t.headerCells) do cell:SetText(headers[i] or '') end
 for i,r in ipairs(t.rows) do
  local data=rows[t.offset+i]; r.data=data
  if data then local values=format(data); for c,cell in ipairs(r.cells) do cell:SetText(values[c] or '') end; r:Show()
   local selected=self.selectedView==self.view and self.selected and (self.selected==data or (data.index and self.selected.index==data.index and self:SameOffer(self.selected,data)) or (data.bag and self.selected.key==data.key and self.selected.bag==data.bag and self.selected.slot==data.slot))
   if self.view=='Sell' and data.bag and self.sell and data.key==self.sell.key then selected=true end
   local color=selected and self.uiColors.blue or E.media.textcolor or {.9,.9,.9}
   r.bg:SetTexture(color[1],color[2],color[3],selected and 0.25 or (i%2==0 and 0.035 or 0.015))
  else r:Hide() end
 end
 t.page:SetText(string.format(__m('%d–%d / %d'),math.min(t.offset+1,#rows),math.min(t.offset+#t.rows,#rows),#rows))
end
function A:CreateWindow()
 local f=CreateFrame('Frame','MortoizesAuctionsWindow',self.auctionHost); self.window=f; f:SetFrameLevel(self.auctionHost:GetFrameLevel()+10)
 f:SetSize(880,640); f:SetPoint('CENTER');self:UIFrame(f); f:SetFrameStrata('HIGH'); f:SetMovable(true); f:EnableMouse(true); f:SetClampedToScreen(true)
 f:SetScale(self.db.settings.scale or math.min(1,(UIParent:GetWidth()-30)/880,(UIParent:GetHeight()-30)/640))
 if not E.CreateMover then
  f:RegisterForDrag('LeftButton');f:SetScript('OnDragStart',function() if A.auctionHost then A.auctionHost:StartMoving() end end);f:SetScript('OnDragStop',function() if A.auctionHost then A.auctionHost:StopMovingOrSizing() end end)
 end
 text(f,self.title..'  '..self.version,16,-12,250)

 f.moveButton=button(f,'',270,-8,24,function() A:MovePosition('auction') end)
 local moveIcon=f.moveButton:CreateTexture(nil,'ARTWORK');moveIcon:SetPoint('TOPLEFT',4,-4);moveIcon:SetPoint('BOTTOMRIGHT',-4,4);moveIcon:SetTexture('Interface\\AddOns\\Mortoizes_Auctions\\Textures\\move.tga')
 f.moveButton:SetScript('OnEnter',function(s) GameTooltip:SetOwner(s,'ANCHOR_TOP');GameTooltip:SetText(A:L('Move auction window with ElvUI','Aukciós ablak mozgatása az ElvUI-val'));GameTooltip:Show() end)
 f.moveButton:SetScript('OnLeave',function() GameTooltip:Hide() end)
 f.skilletButton=button(f,self:L('Recipes','Receptek'),300,-8,140,function() A:ToggleTool('recipes','auction') end)

 f.scanButton=button(f,self:L('Full scan','Teljes scan'),450,-8,115,function() A:StartFullScan() end)
 f.pauseButton=button(f,self:L('Pause / resume','Szünet / folytat'),573,-8,125,function() if A:CanPauseSearch() then A:StopSearch(true) elseif A.paused and not A:ListBusy() then A:ResumeScan() end end)
 f.stopButton=button(f,self:L('Stop','Leállítás'),706,-8,120,function() if A.trade and A.trade.kind=='post' then A:StopPosting() else A:StopSearch() end end)
 button(f,'X',840,-8,28,function() A:CloseWindow() end)
 f:SetScript('OnShow',function() A:Dirty() end)
 f:SetScript('OnHide',function()
  A.selected=nil; if A.confirm then A.confirm.action=nil; A.confirm:Hide() end
  -- ESC may hide this named content frame; close the real AH in that case too.
  if A.auctionHost and A.auctionHost:IsShown() then A:CloseWindow() end
 end)
 table.insert(UISpecialFrames,'MortoizesAuctionsWindow')
 local tabs={{'Buy','Buy','Vásárlás'},{'Sell','Sell','Eladás'},{'Owned','My auctions','Aukcióim'},{'Market','Market','Piac'},{'Lists','Lists','Listák'},{'Professions','Professions','Szakmák'},{'Ledger','Ledger','Napló'},{'Data','Data','Adatok'}}
 self.panels={}; self.mainTabs={}
 for i,tab in ipairs(tabs) do
  local key=tab[1]; self.panels[key]=panel(f)
  local b=button(f,self:L(tab[2],tab[3]),12+(i-1)*107,-40,101,function() A:ShowWindow(key) end); b.caption=self:L(tab[2],tab[3]); self.mainTabs[key]=b
 end
 self:BuildScanProgress(f)
 self:BuildBuy(); self:BuildSell(); self:BuildOwned(); self:BuildMarket(); self:BuildLedger(); self:BuildLists(); self:BuildData(); self:BuildProfessions()
end
function A:ShowWindow(view)
 if view=='Help' then return self:OpenHelp() end
 self.jobs.browseLocate=nil
 if self.scan and self.scan.query.browseLocate then self.scan.callback=nil;self:StopScan('cancelled') end
 if view and view~='Market' and self.scan and self.scan.query.marketWatch then self:StopSearch() end
 if self.confirm then self.confirm.action=nil; self.confirm:Hide() end
 if self.choiceMenu then self.choiceMenu:Hide() end
 self:InstallAuctionHost()
 if not self.ah or not self.auctionHost then return self:Notify(self:L('Open the auction house to use its integrated controls.','Az integrált kezelőfelülethez nyisd meg az aukciósházat.')) end
 if InCombatLockdown and InCombatLockdown() then self.wantWindow=true; return end
 if not self.window then self:CreateWindow() end
 if self.itemEdit then self.itemEdit:ClearFocus(); self.itemEdit=nil end
 self:AttachAuctionContent()
 self.view=view or self.view or 'Buy'; self.selected=nil; self.selectedView=nil
 for key,p in pairs(self.panels) do if key==self.view then p:Show() else p:Hide() end end
 for key,b in pairs(self.mainTabs) do
  b:SetText(key==self.view and self:ColorText('blue',b.caption) or b.caption)
  self:UISelection(b,key==self.view)
 end
 if self.panels.Buy.advanced and self.view~='Buy' then self.panels.Buy.advanced:Hide() end
 self:SyncAuctionTab(self.view); self.window:Show(); self:Dirty()
 if self.workspaceAttached then self:LayoutWorkspace() end
 if self.view=='Professions' then self:CaptureSkilletRecipes(); self:RefreshProfessionProgress() end
 if self.view=='Lists' then self:QueueListPricing() end
end
function A:BuildOwned()
 local p=self.panels.Owned; p.bids=check(p,self:L('Show my bids','Saját licitek'),8,0); p.bids:SetScript('OnClick',function() A.selected=nil; p.serverPage=0; p.table.offset=0; if A.ah then GetOwnerAuctionItems(0); GetBidderAuctionItems(0) end; A:Dirty() end)
 button(p,self:L('Refresh','Frissítés'),258,0,155,function() if A.ah then p.serverPage=0; p.table.offset=0; GetOwnerAuctionItems(0); GetBidderAuctionItems(0) end end)
 p.table=self:MakeTable(p,-37,{
  self:L('Item','Tárgy'),self:L('Qty','Db'),self:L('Starting bid','Kezdőlicit'),
  self:L('Current bid','Aktuális licit'),self:L('Buyout price','Kivásárlási ár'),self:L('Time band','Idősáv')
 },nil,{widths={235,45,145,145,145,85}})
 local function page(delta)
  if not A.ah then return end
  local list=p.bids:GetChecked() and 'bidder' or 'owner'; local _,total=GetNumAuctionItems(list)
  p.serverPage=math.max(0,math.min(math.max(0,math.ceil((total or 0)/50)-1),(p.serverPage or 0)+delta)); p.table.offset=0; A.selected=nil
  if list=='owner' then GetOwnerAuctionItems(p.serverPage) else GetBidderAuctionItems(p.serverPage) end
 end
 button(p,self:L('Previous server page','Előző szerveroldal'),430,0,189,function() page(-1) end)
 button(p,self:L('Next server page','Következő szerveroldal'),628,0,206,function() page(1) end)
 button(p,self:L('Cancel selected auction','Kijelölt aukció visszavonása'),7,-353,258,function() if not p.bids:GetChecked() and A.selectedView=='Owned' then A:PrepareCancel(A.selected) end end)
 text(p,self:L('Time bands are not exact expiry times. Cancelling does not prove the item has returned to your bags.','Az idősáv nem pontos lejárati idő. A visszavonás nem jelenti, hogy a tárgy már visszakerült a táskádba.'),7,-390,826):SetHeight(80)
end
function A:BuildMarket()
 local p=self.panels.Market; p.filter=edit(p,self:L('Filter stored items','Tárolt tárgyak szűrése'),7,0,222); p.filter:SetScript('OnTextChanged',function()
  p.historyKey=nil;p.table.offset=0;A.marketView=nil;A.jobs.marketView=nil;A.jobs.marketSort=nil
  if A.scan and A.scan.query.marketWatch then local auto=p.autoRefresh:GetChecked();A:StopSearch();p.autoRefresh:SetChecked(auto) end
  A.marketWatchDue=GetTime()+1;A:Dirty()
 end)
 p.clearFilter=button(p,'X',239,-18,26,function() p.filter:SetText('');p.filter:ClearFocus();p.historyKey=nil;p.table.offset=0;A.marketView=nil;A.jobs.marketView=nil;A.jobs.marketSort=nil;A:Dirty() end)
 p.filter:SetScript('OnEnterPressed',function(e) e:ClearFocus() end)
 p.basis=self:Choice(p,self:L('Price reference','Árviszonyítás'),284,0,220,{{'none',self:L('No price filter','Nincs árszűrés')},{'minimum',self:L('Previous minimum','Előző minimum')},{'average',self:L('Previous weighted average','Előző súlyozott átlag')}},'none',function() p.table.offset=0;A:Dirty() end)
 p.percent=edit(p,self:L('Below %','Ez alatt %'),520,0,80,'90');p.percent:SetMaxLetters(4);p.percent:SetScript('OnTextChanged',function() p.table.offset=0;A:Dirty() end)
 p.autoRefresh=check(p,self:L('Auto refresh (60s)','Auto frissítés (60s)'),620,-19,false);p.autoRefresh:SetScript('OnClick',function() A.marketWatchDue=0;A:Dirty() end)
 p.table=self:MakeTable(p,-53,self:L('Item                                                    Days            Reference (approx.)          Last minimum               Age / coverage','Tárgy                                                   Nap             Referencia (közelítő)         Utolsó minimum             Kor / lefedettség'))
 button(p,self:L('Search selected item','Kijelölt tárgy keresése'),7,-369,241,function() if A.selectedView=='Market' and A.selected and A.selected.key then local r=A.selected; A:ShowWindow('Buy'); A.panels.Buy.name:SetText(r.link or r.name); A:StartScan({name=r.name,key=r.key,link=r.link}) end end)
 button(p,self:L('Daily history / back','Napi történet / vissza'),267,-369,241,function() if p.historyKey then p.historyKey=nil elseif A.selectedView=='Market' and A.selected then p.historyKey=A.selected.key end; p.table.offset=0; A:Dirty() end)
 text(p,self:L('Auto refresh reads only the last two auction pages (up to 100 offers), after one count query. Posting order is approximate. This table shows stored price summaries; a small sample is not a complete market minimum.','Az automatikus frissítés csak az utolsó két aukciós oldalt olvassa (legfeljebb 100 ajánlat), egy külön oldalszám-lekérés után. A friss feladások sorrendje közelítő. A táblázat a tárolt árösszesítéseket mutatja; a kis minta nem teljes piaci minimum.'),7,-406,826):SetHeight(90)
end
function A:BuildLedger()
 local p=self.panels.Ledger; p.filter=edit(p,self:L('Filter name / kind / character','Név / típus / karakter szűrés'),7,0,344); p.filter:SetScript('OnTextChanged',function() A:Dirty() end)
 p.table=self:MakeTable(p,-53,self:L('Item / operation                                        Qty             Price                        State                      Date','Tárgy / művelet                                         Db              Ár                           Állapot                    Dátum'))
 p.summary=text(p,'',7,-369,826); p.summary:SetHeight(110)
end
function A:BuildLists()
 local p=self.panels.Lists; p.name=edit(p,self:L('List name','Lista neve'),7,0,258,__m('Default'))
 p.itemEditor=CreateFrame('Frame',nil,p);p.itemEditor:SetAllPoints(p)
 p.item=edit(p.itemEditor,self:L('Item link or ID','Tárgylink vagy ID'),7,-49,249); p.qty=edit(p.itemEditor,self:L('Wanted','Kért db'),267,-49,86,'1'); p.cap=edit(p.itemEditor,self:L('Unit cap (g)','Darabár plafon (g)'),370,-49,129,'0'); p.scope=self:Choice(p.itemEditor,self:L('Stock scope','Készlet hatóköre'),516,-47,155,{{'bags',self:L('Bags','Táskák')},{'bank',self:L('Bags + bank','Táskák + bank')},{'all',self:L('All characters','Összes karakter')}},'bags')
 A:BindGoldInput(p.cap)
 p.item:HookScript('OnEditFocusGained',function(s) A.itemEdit=s end); p.item:HookScript('OnEditFocusLost',function(s) if A.itemEdit==s then A.itemEdit=nil end end)
 p.saveItem=button(p.itemEditor,self:L('Save item','Tétel mentése'),679,-64,155,function()
  if A:ListBusy() or A:ListRecipe(A.db.lists[val(p.name)]) then return end
  local raw=val(p.item); local id=tonumber(raw); local link=id and select(2,GetItemInfo(id)) or raw; local key=A:Key(link or id); local qty=A:Integer(number(p.qty),1,2000); local cap=A:ParseMoney(val(p.cap)); if not key or not qty or not cap then return A:Notify(A:L('Invalid item, quantity or price.','Érvénytelen tárgy, mennyiség vagy ár.')) end
  if p.scope.value~='bags' and p.scope.value~='bank' and p.scope.value~='all' then return A:Notify('Scope: bags / bank / all') end
  local list=A:Copy(A.db.lists[val(p.name)] or {}); local found=false
  for _,e in ipairs(list) do if e.key==key then e.quantity=qty; e.cap=cap; e.scope=p.scope.value; e.link=link; found=true end end
  if not found then list[#list+1]={key=key,link=link,quantity=qty,cap=cap,scope=p.scope.value} end
  p.quote=nil;p.quoteProgress=nil;A.selected=nil
  A:Notify(A:SaveList(val(p.name),list) and A:L('List saved.','Lista mentve.') or 'list-limit');A:QueueListPricing()
 end)
 p.recipeEditor=CreateFrame('Frame',nil,p);p.recipeEditor:SetAllPoints(p);p.recipeEditor:Hide()
 text(p.recipeEditor,self:L('Recipe','Recept'),7,-49,249)
 p.recipeName=button(p.recipeEditor,'',7,-67,249,function() end)
 p.recipeName:SetScript('OnEnter',function(owner) local r=A:ListRecipe(A.db.lists[p.name:GetText()]);if r then A:ShowItemTooltip(owner,{link=r.link}) end end)
 p.recipeName:SetScript('OnLeave',function() GameTooltip:Hide() end)
 p.crafts=edit(p.recipeEditor,self:L('Crafts','Craftok'),267,-49,86,'1');p.crafts:SetMaxLetters(4)
 p.crafts:SetScript('OnEnterPressed',function(s) A:ResizeRecipeList(p);s:ClearFocus() end)
 p.crafts:HookScript('OnEditFocusLost',function() A:ResizeRecipeList(p) end)
 p.recipeYield=text(p.recipeEditor,'',370,-68,295)
 p.updateRecipe=button(p.recipeEditor,self:L('Update materials','Anyagok frissítése'),679,-64,155,function() A:ResizeRecipeList(p) end)
 p.selector=self:Choice(p,'',284,5,172,function() local entries={{'',A:L('Choose list','Lista kiválasztása')}}; for _,name in ipairs(A:Keys(A.db.lists)) do entries[#entries+1]={name,name} end; return entries end,'',function(name) if A.db.lists[name] then p.name:SetText(name); p.table.offset=0; p.quote=nil;p.quoteProgress=nil;A:QueueListPricing() end end)
 p.newList=button(p,self:L('New list','Új lista'),464,-15,198,function()
  if A:ListBusy() then return end
  local base=A:L('New list','Új lista');local name=base;local i=1
  while A.db.lists[name] do i=i+1;name=base..' '..i end
  if not A:SaveList(name,{}) then return A:Notify('list-limit') end
  p.name:SetText(name);p.selector:SetValue(name);p.item:SetText('');p.qty:SetText('1');p.cap:SetText('0');p.scope:SetValue('bags');p.quote=nil;p.quoteProgress=nil;p.table.offset=0;A.selected=nil;A:Dirty()
 end)
 p.deleteList=button(p,self:L('Delete list','Lista törlése'),671,-15,163,function() if A:ListBusy() then return end;local name=val(p.name);A.db.lists[name]=nil;p.quote=nil;p.quoteProgress=nil;A.selected=nil;A:Dirty() end)
 p.table=self:MakeTable(p,-102,{self:L('Item','Tárgy'),self:L('Wanted','Kell'),self:L('Stock','Készlet'),self:L('Unit price','Darabár'),self:L('Missing cost','Hiány ára'),self:L('Unit cap','Árplafon'),self:L('Status','Állapot')},function(row) p.selectionList=p.name:GetText();if A:ListRecipe(A.db.lists[p.name:GetText()]) then return end;p.item:SetText(A:DisplayItem(row)); p.qty:SetText(row.quantity); p.cap:SetText(A:GoldInput(row.cap)); p.scope:SetValue(row.scope or 'bags') end,{widths={210,44,54,110,115,110,185}})
 p.searchSelected=button(p,self:L('Search selected','Kijelölt keresése'),7,-418,180,function()
  if A:ListBusy() or not A:SelectedListItem(p) then return end; local e=A:Copy(A.selected); local link=e.link or A:ItemLink(e.key); local name=(link and GetItemInfo(link)) or e.name; if not name then return end
  A:ShowWindow('Buy'); A.panels.Buy.name:SetText(link); A.panels.Buy.unitMax:SetText(A:GoldInput(e.cap)); A:StartScan({name=name,key=e.key,link=link})
 end)
 p.farmButton=button(p,self:L('Farm site (Carbonite)','Farmhely (Carbonite)'),195,-418,202,function()
  local row=A:SelectedListItem(p)
  if row then A:GoToFarm(row.key,row.name) end
 end)
 p.removeSelected=button(p,self:L('Remove selected','Kijelölt törlése'),405,-418,174,function() if A:ListBusy() or not A:SelectedListItem(p) or A:ListRecipe(A.db.lists[val(p.name)]) then return end; local list=A.db.lists[val(p.name)] or {}; for i,e in ipairs(list) do if e.key==A.selected.key then table.remove(list,i); break end end;p.quote=nil;p.quoteProgress=nil; A.selected=nil; A:Dirty() end)
 p.professionGoal=button(p,self:L('Profession shopping goal','Szakmás bevásárlási cél'),587,-447,247,function()
  A:ShowWindow('Professions')
  local prof=A.panels.Professions
  local route=A:CurrentProfessionRoute()
  if prof.route.value~=route.id then prof.route:SetValue(route.id);A:LoadProfessionSelection() end
  A:ShowProfessionGoalPicker(prof,A:ProfessionRoute(prof.route.value))
 end)
 p.names=text(p,'',7,-451,569); p.names:SetHeight(18)
 self:BuildListAcquisition(p)
 p.skilletQueue=button(p,self:L('Import Skillet queue','Skillet-sor importálása'),587,-418,247,function() A:ImportSkillet('queue') end)
 if not self:HasSkillet() then p.skilletQueue:Hide() end
end
function A:BuildData()
 local p=self.panels.Data; p.summary=text(p,'',7,0,826); p.summary:SetHeight(145)
 button(p,self:L('Run maintenance','Karbantartás indítása'),7,-156,258,function() A:Maintain() end)
 local actions={{'cache','Clear search cache','Keresési cache ürítése'},{'market','Clear current market','Aktuális piac ürítése'},{'history','Clear all market history','Minden piaci adat ürítése'},{'ledger','Clear ledger and summaries','Napló és összesítések törlése'}}
 for i,x in ipairs(actions) do local kind=x[1]; button(p,self:L(x[2],x[3]),8,-156-i*33,344,function() A:Purge(kind) end) end
 button(p,self:L('ElvUI settings','ElvUI beállítások'),387,-189,258,function() E:ToggleOptionsUI() end)
 p.log=text(p,'',387,-238,439); p.log:SetHeight(230); p.log:SetJustifyV('TOP')
end
function A:CachedView(kind,filter)
 local marketPanel=kind=='market' and self.panels.Market
 local basis=marketPanel and marketPanel.basis.value or 'none';local threshold=marketPanel and tonumber(marketPanel.percent:GetText())
 local token=table.concat({basis,threshold or '',self.revision or 0,filter,self.marketKey or self:MarketKey(),math.floor(self:Now()/5)},'|')
 local cache=self[kind..'View']
 if cache and cache.token==token then return cache end
 if not self.jobs[kind..'View'] and not self.jobs[kind..'Sort'] then
  local revision=self.revision or 0
  self:Job(kind..'View',function()
   while A.jobs.maintenance or A.jobs.mail or A.jobs.commit do A:Yield() end
   local out={rows={},income=0,outgo=0,fees=0,ai=0,ao=0,token=token}; local n=0
   if kind=='market' then
    local m=A:Market(false)
    for _,key in ipairs(A:Keys(m and m.items)) do
     local it=m.items[key]
     if it then
     local lookup=it.link and it.link~='' and it.link or ('item:'..key)
     local name,displayLink=GetItemInfo(lookup)
     name=name or (it.link or ''):match('%[([^%]]+)%]') or A:L('Loading item…','Tárgy betöltése…')
     displayLink=displayLink or ((it.link or ''):find('|Hitem:',1,true) and it.link) or ''
     local ratio,reference=A:MarketRatio(it,basis)
     if (filter=='' or name:lower():find(filter,1,true) or key==filter) and (basis=='none' or (threshold and threshold>0 and ratio and ratio<threshold)) then local value,_,days=A:Reference(key); out.rows[#out.rows+1]={key=key,link=displayLink,name=name,value=basis=='none' and value or reference,ratio=ratio,n=days,minimum=it.minimum,age=math.floor((A:Now()-(it.lastSeen or it.lastChecked))/3600),coverage=it.coverage} end
     n=n+1; if n%32==0 then A:Yield() end
     end
    end
   else
    for _,r in ipairs(A.db.ledger) do
     if filter=='' or ((r.link or r.name or '')..' '..r.kind..' '..r.character):lower():find(filter,1,true) then out.rows[#out.rows+1]=r end
     if r.state=='confirmed' then if r.kind=='sale' then out.income=out.income+(r.price or 0)-(r.fee or 0); out.fees=out.fees+(r.fee or 0) elseif r.kind=='buy' then out.outgo=out.outgo+(r.price or 0) end end
     n=n+1; if n%128==0 then A:Yield() end
    end
    for _,key in ipairs(A:Keys(A.db.summaries)) do local s=A.db.summaries[key]; if s then out.ai=out.ai+s.income; out.ao=out.ao+s.outgo end; n=n+1; if n%128==0 then A:Yield() end end
   end
   A:SortRows(out.rows,kind=='market' and 'name' or 'id',kind=='ledger',function(rows)
    if revision==(A.revision or 0) and not A.jobs.maintenance and not A.jobs.mail and not A.jobs.commit then out.rows=rows; A[kind..'View']=out end
    A:Dirty()
   end,kind..'Sort')
  end)
 end
 return cache or {rows={},income=0,outgo=0,fees=0,ai=0,ao=0}
end
function A:Render()
 if not self.window then return end
 self:RenderScanProgress();self:RenderActionButtons()
 self.window.status:SetText((self.ah and __m('|cff80ff80AH|r ') or __m('|cffffcc00Offline|r '))..(self.status or '')..(self.trade and (' | '..self.trade.kind..__m(' pending')) or ''))
 local p=self.panels[self.view]; if not p then return end
 if self.view=='Professions' then
  self:RenderProfessions()
 elseif self.view=='Buy' then
  self:RenderBuy()
 elseif self.view=='Sell' then
  self:RenderSell()
 elseif self.view=='Owned' then
  local rows={}; local list=p.bids:GetChecked() and 'bidder' or 'owner'; if self.ah then for i=1,(GetNumAuctionItems(list) or 0) do local r=self:ReadRow(list,i); if r then rows[#rows+1]=r end end end
  self:FillTable(p.table,rows,function(r) return {r.link,r.count,self:Money(r.minBid),self:Money(r.bid>0 and r.bid or nil),self:Money(r.buyout>0 and r.buyout or nil),r.timeLeft} end)
 elseif self.view=='Market' then
  if p.historyKey then
   local _,it=self:Reference(p.historyKey); local rows={}
   if it then for i=#it.days,1,-1 do rows[#rows+1]=it.days[i] end end
   p.table.headers=self:L('Date / approximate offer median / minimum / auction count / quantity','Dátum / közelítő kínálati medián / minimum / aukciószám / darab')
   self:FillTable(p.table,rows,function(r) return {date('!%Y-%m-%d',r[1]*86400),self:Money(r[2]),self:Money(r[3]),r[4],r[5]} end)
  else
   p.table.headers=p.basis.value=='none' and self:L('Item / days / approximate reference / last minimum / age and coverage','Tárgy / nap / közelítő referencia / utolsó minimum / kor és lefedettség') or self:L('Item / price % / previous reference / current minimum / age and coverage','Tárgy / ár % / előző referencia / aktuális minimum / kor és lefedettség')
   local rows=self:CachedView('market',val(p.filter):lower()).rows
   self:FillTable(p.table,rows,function(r) return {r.link~='' and r.link or r.name,p.basis.value=='none' and r.n or (r.ratio and string.format('%.1f%%',r.ratio) or '—'),self:Money(r.value),self:Money(r.minimum),r.age..self:L('h / ',' ó / ')..self:TextToken(r.coverage)} end)
  end
 elseif self.view=='Ledger' then
  local cache=self:CachedView('ledger',val(p.filter):lower()); local rows=cache.rows; local income,outgo,fees=cache.income,cache.outgo,cache.fees
  self:FillTable(p.table,rows,function(r) return {self:TextToken(r.kind)..' '..(r.link or r.name or ''),r.count or '?',self:Money(r.price),self:TextToken(r.state),date('%Y-%m-%d %H:%M',r.at)} end)
  local ai,ao=cache.ai,cache.ao
  p.summary:SetText(self:L('Confirmed detailed sales net of fee / purchases / fees: ','Igazolt részletes eladás díj után / vétel / díjak: ')..self:Money(income)..' / '..self:Money(outgo)..' / '..self:Money(fees)..'\n'..self:L('Archived sales / purchases: ','Összesített eladás / vétel: ')..self:Money(ai)..' / '..self:Money(ao)..'\n'..self:L('These totals are not profit. Unknown acquisition costs, failed deposits and unresolved invoice matches remain explicit.','Ezek az összegek nem profitot jelentenek. Az ismeretlen beszerzési költség, elveszett letét és bizonytalan levélkapcsolat külön marad.'))
 elseif self.view=='Lists' then
  self:RenderShoppingList(p)
 elseif self.view=='Data' then
  local clean=self.db.lastClean; p.summary:SetText(self:StorageSummary()..'\n'..self:L('Markets / characters / mail dedup marks: ','Piacok / karakterek / levélazonosítók: ')..self:Count(self.db.markets)..' / '..self:Count(self.db.characters)..' / '..self:Count(self.db.mailMarks)..'\n'..self:L('Last cleanup: ','Utolsó takarítás: ')..(clean and date('%Y-%m-%d %H:%M',clean.at)..' / '..clean.removed or '—')..'\n'..self:L('Retention: ','Megőrzés: ')..self.db.settings.days..self:L('d prices; ',' nap árak; ')..self.db.settings.ledgerDays..self:L('d ledger; ',' nap napló; ')..self.db.settings.months..self:L('m summaries\n',' hó összesítés\n')..self:L('Counts are exact; addon memory is client-reported. SavedVariables disk size is not available in-game.','A rekordszám pontos; a memóriát a kliens jelenti. A SavedVariables fájlmérete játékból nem olvasható.'))
  local log={}; for i=math.max(1,#self.debugLog-11),#self.debugLog do local r=self.debugLog[i]; log[#log+1]=r[2]..': '..r[3] end; p.log:SetText(table.concat(log,'\n'))
 end
end
