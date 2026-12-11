local A=MortoizesAuctions
local W=A.BrowseWidgets
local label,btn,edit,check,box=W.label,W.button,W.edit,W.check,W.box
function A:ProfessionNeed(row)
 if row.recipeKnown or (row.bookSpell and IsSpellKnown and IsSpellKnown(row.bookSpell)) then return 0 end
 local pending=self.panels.Professions.acquired[row.key] or 0
 return math.max(0,row.quantity-self:Have(row.key,row.scope)-pending)
end

function A:RefreshProfessionProgress(force)
 local p=self.panels and self.panels.Professions
 if not p or not p.route then return end
 local route=self:ProfessionRoute(p.route.value)
 local detected,learned=self:ProfessionSkill(route)
 local skill=p.manualSkill or detected
 if not p.editingSkill then p.start:SetText(skill) end
 p.detectedSkill=detected
 p.skill=skill
 p.learned=learned
 p.materials,p.usedSpells=self:ProfessionShoppingRows(route,skill,p.mode.value,learned,self:RouteChoices(route))
 local cap,goal,known=self:ProfessionGoalLimit(route,learned)
 local parts={route.id,tostring(skill),p.mode.value,tostring(cap),tostring(goal and goal.id),tostring(known)}
 p.byKey={}
 for _,row in ipairs(p.materials) do
  p.byKey[row.key]=row
  parts[#parts+1]=row.key..'='..self:ProfessionNeed(row)
 end
 local signature=table.concat(parts,'|')
 if force or signature~=p.needsSignature then
  p.routeMessage=nil
  p.needsSignature=signature
  local scanning=self.procurement and self.procurement.professionScan
  local refreshPrices=scanning or p.quote~=nil
  if scanning then self:StopSearch() end
  p.quote=nil
  p.quoteProgress=nil
  if refreshPrices and self.view=='Professions' and self.ah and not self:ListBusy() then self:StartProfessionPriceScan(false,nil,nil,nil,p.booksOnly) end
 end
 self:Dirty()
end

function A:ProfessionProgressChanged()
 if self.professionGuide then self.professionGuide.dirty=true;self.professionGuide.farmCache=nil end
 local panel=self.panels and self.panels.Professions
 local active=self.procurement and (self.procurement.professionScan or self.procurement.panel==panel)
 if self.ah and panel and (active or (self.view=='Professions' and self.window:IsShown())) then
  if not self.jobs.professionProgress then
   self:Job('professionProgress',function()
    local bags=A.jobs.bags
    while bags and A.jobs.bags==bags do A:Yield() end
    A:RefreshProfessionProgress()
   end)
  end
 end
end

function A:LoadProfessionSelection()
 local p=self.panels.Professions
 if self.selectedView=='Professions' then self.selected=nil end
 p.manualSkill=nil
 if self.goalPicker and self.goalPicker:IsShown() and self.goalPicker:GetParent()==p then self:ShowProfessionGoalPicker(p,self:ProfessionRoute(p.route.value)) end
 p.table.offset=0
 self:RefreshProfessionProgress(true)
end
function A:RebuildProfessionMaterials()
 self:RefreshProfessionProgress(true)
end

function A:BuildProfessions()
 local p=self.panels.Professions; local character=self.db.characters[self:Character()]
 p.acquired=character and character.professionPending or {}
 if character then character.professionPending=p.acquired end
 p.modeName='materials'
 p.route=self:Choice(p,self:L('Profession / route','Szakma / útvonal'),0,0,250,function()
  local t={}; for _,r in ipairs(A.professionData.routes) do t[#t+1]={r.id,A:ProfessionRouteName(r)} end; return t
 end,self:CurrentProfessionRoute().id,function(id) A:RememberProfessionRoute(id);A:LoadProfessionSelection() end)
 p.start=edit(p,self:L('Current base skill','Jelenlegi alap skill'),260,0,120,'1')
 p.goalButton=btn(p,'',748,-60,96,function() A:ShowProfessionGoalPicker(p,A:ProfessionRoute(p.route.value)) end)
 p.mode=self:Choice(p,self:L('Material estimate','Anyagbecslés'),390,0,180,{{'stocked',self:L('With reserve','Tartalékkal')},{'expected',self:L('Expected','Becsült')}},'stocked',function() A:RebuildProfessionMaterials() end)
 p.detectButton=btn(p,self:L('Refresh','Frissítés'),580,-20,110,function() A:SnapshotBags(false); A:CaptureSkilletRecipes(); A:RequestKnownRecipes(); A:LoadProfessionSelection() end)
 p.start:HookScript('OnEditFocusGained',function(s) p.editingSkill=s:GetText() end)
 p.start:SetScript('OnEnterPressed',function(s) s:ClearFocus() end)
 p.start:HookScript('OnEditFocusLost',function(s)
  local initial=p.editingSkill
  p.editingSkill=nil
  if initial and initial~=s:GetText() then p.manualSkill=A:Integer(s:GetText(),1,450) end
  A:RefreshProfessionProgress()
 end)
 p.guideButton=btn(p,self:L('Profession guide','Szakmaútmutató'),480,-96,122,function()
  local row=A.selectedView=='Professions' and A.selected
  A:ShowProfessionGuideFromAH(p.route.value,p.manualSkill,row and (row.bookSpell or row.spell))
 end)
 btn(p,self:L('Shopping list','Bevásárlólista'),0,-96,130,function() A.selected=nil; p.modeName='materials'; p.table.offset=0; A:Dirty() end)
 btn(p,self:L('Recipes / route','Receptek / útvonal'),135,-96,170,function() A.selected=nil; p.modeName='steps'; p.table.offset=0; A:Dirty() end)
 btn(p,self:L('Alternatives','Alternatív receptek'),310,-96,165,function() A.selected=nil; p.modeName='alternatives'; p.table.offset=0; A:Dirty() end)
 p.workshopButton=btn(p,self:L('Craft queue','Gyártósor'),607,-96,88,function() A:ShowRecipePicker(p.route.value) end)
 p.farmButton=btn(p,self:L('Farm site (Carbonite)','Farmhely (Carbonite)'),700,-96,144,function()
  local row=A.selectedView=='Professions' and A.selected
  if p.modeName=='materials' and row then A:GoToFarm(row.key) end
 end)
 p.missing=check(p,self:L('Missing only','Csak hiányzó'),400,-60,190); p.missing:SetChecked(true); p.missing:SetScript('OnClick',function() p.table.offset=0; A:Dirty() end)
 p.bookScan=btn(p,self:L('Scan recipe prices','Receptárak keresése'),594,-60,148,function()
  A:StartProfessionPriceScan(false,nil,nil,nil,true)
 end)
 p.farm=check(p,self:L('Farm items on AH','Farmanyagok az AH-ból'),0,-60,200)
 p.vendor=check(p,self:L('Vendor items on AH','Vendoranyagok az AH-ból'),205,-60,190)
 p.farm:SetChecked(self.db.settings.professionFarm); p.vendor:SetChecked(self.db.settings.professionVendor)
 for _,setting in ipairs({{p.farm,'professionFarm'},{p.vendor,'professionVendor'}}) do
  local control,key=setting[1],setting[2]
  control:SetScript('OnClick',function()
   if A.trade or (A.procurement and A.procurement.buying) then control:SetChecked(A.db.settings[key]); return end
   local restart=A.procurement and A.procurement.professionScan
   if restart then A:StopSearch() end
   A.db.settings[key]=control:GetChecked() and true or false; p.quote=nil; p.quoteProgress=nil; A:Dirty()
   if restart then A:StartProfessionPriceScan(false,nil,nil,nil,p.booksOnly) end
  end)
 end
 p.table=self:MakeTable(p,-136,{},function(r)
  if r.link and IsShiftKeyDown and IsShiftKeyDown() and HandleModifiedItemClick then HandleModifiedItemClick(r.link) end
 end,{left=0,width=844,widths={248,75,75,75,105,140,112},count=9})
 p.detail=label(p,'',0,-436,844,22)
 for _,row in ipairs(p.table.rows) do row:HookScript('OnEnter',function()
  if row.data and row.data.professionPrice and row.data.professionPrice.kind=='cache' then
   local price=row.data.professionPrice
   GameTooltip:AddLine(A:L('Cached estimate; not a live offer','Cache-becslés; nem élő ajánlat'),1,.8,.2)
   GameTooltip:AddLine(A:L('Observed: ','Megfigyelve: ')..date('%Y-%m-%d %H:%M',price.at or 0),1,1,1)
   GameTooltip:AddLine(A:L('Unit price: ','Darabár: ')..A:Money(price.unit),1,1,1); GameTooltip:Show()
  end
  if row.data and row.data.detail and not row.data.link then GameTooltip:SetOwner(row,'ANCHOR_RIGHT'); GameTooltip:ClearLines(); GameTooltip:AddLine(row.data.name); GameTooltip:AddLine(row.data.detail,1,1,1,true); GameTooltip:Show() end
 end) end
 p.replanButton=btn(p,self:L('Find alternate','Másik recept keresése'),139,-478,185,function()
  local selected=A.selectedView=='Professions' and A.selected
  local target=p.modeName=='steps' and selected and selected.step or nil
  local key=p.modeName=='materials' and selected and selected.key or nil
  local route=A:ProfessionRoute(p.route.value)
  local preferred=p.modeName=='alternatives' and selected and selected.alternativeIndex
  if not target and not key and not preferred then target=A:GuideStep(route,p.skill) end
  A:StartProfessionPriceScan(false,target,key,preferred)
 end)
 p.resetRoute=btn(p,self:L('Original route','Eredeti útvonal'),333,-478,158,function()
  p.quote=nil;p.quoteProgress=nil;A.selected=nil
  A:SaveRouteChoices(A:ProfessionRoute(p.route.value),nil)
  A:RefreshProfessionProgress(true)
 end)
 p.routeStatus=label(p,'',135,-458,705,20)
 p.extra=edit(p,self:L('Extra / item allowed','Többlet / tárgy'),0,-458,120,'0'); p.extra:SetNumeric(true)
 p.quoteButton=btn(p,self:L('Scan prices','Árak keresése'),700,-20,144,function()
  A:StartProfessionPriceScan()
 end)
 p.buyButton=btn(p,self:L('Prepare purchases','Vásárlás előkészítése'),504,-478,340,function()
  local q=A.procurement;if q and q.buying and q.panel==p then return A:BuyClick(A.readyBuy and A.readyBuy.row or q.rows[q.index],false,q) end
  local ok,err=A:BuyMaterialQuote(p.quote,GetMoney(),function(e)
   p.acquired[e.key]=(p.acquired[e.key] or 0)+e.count
   if character then
    character.professionPendingAt=character.professionPendingAt or {}
    character.professionPendingAt[e.key]=A:Now()
   end
   A:Dirty()
  end)
  if not ok then A:Notify(err) else if A.procurement then A.procurement.panel=p end;p.quote=nil end
 end)
 self:LoadProfessionSelection()
end
function A:RenderProfessions()
 local p=self.panels.Professions; local route=self:ProfessionRoute(p.route.value); if not route then return end
 local row=self.selectedView=='Professions' and self.selected
 self:UpdateFarmButton(p.farmButton,p.modeName=='materials' and row and row.key or nil)
 local limit,goal=self:ProfessionGoalLimit(route,p.learned)
 p.goalButton:SetText(self:L('Goal','Cél')..' '..(goal and self:L('recipe','recept') or limit))
 local goalText=self:GoalStatusText(route,p.skill or 1,p.learned)
 local sourceLabels={bound_book=self:L('Bound teaching item','Kötött receptkönyv'),vendor_recipe=self:L('Vendor only (BoP)','Csak vendor (BoP)'),ah_recipe=self:L('Recipe • AH','Recept • AH'),ah_farm=self:L('AH / farm','AH / farm'),vendor=self:L('Vendor','Kereskedő'),farm=self:L('Farm','Farm'),gather=self:L('Gather','Gyűjtés')}
 local locked=self.procurement~=nil or self.trade~=nil
 for _,control in ipairs({p.route,p.mode,p.detectButton}) do if locked then control:Disable() else control:Enable() end end
 for _,control in ipairs({p.farm,p.vendor}) do if self.trade or (self.procurement and self.procurement.buying) then control:Disable() else control:Enable() end end
 -- WotLK EditBox is not a Button: it has no Enable/Disable methods.
 if p.startLocked~=locked then
  p.startLocked=locked
  if locked then p.start:ClearFocus() end
  p.start:EnableMouse(not locked); p.start:EnableKeyboard(not locked)
  if locked then p.start:SetTextColor(.5,.5,.5) else p.start:SetTextColor(1,1,1) end
 end
 local active=self:RouteChoices(route)
 if active then p.resetRoute:Show() else p.resetRoute:Hide() end
 if self:ListBusy() then p.replanButton:Disable();p.resetRoute:Disable() else p.replanButton:Enable();p.resetRoute:Enable() end
 local specific=p.modeName=='alternatives' and self.selectedView=='Professions' and self.selected and self.selected.alternativeIndex
 p.replanButton:SetText(specific and self:L('Check this recipe','Kijelölt recept ellenőrzése') or self:L('Find alternate','Másik recept keresése'))
 local names={}
 for _,id in ipairs(active or {}) do
  local alt=route.alternativeRecipes[id]
  if alt and alt.start<limit and alt['end']>(tonumber(p.start:GetText()) or 1) then names[#names+1]=alt.spell.name end
 end
 p.routeStatus:SetText(p.routeMessage or (#names>0 and self:L('Active alternative: ','Aktív alternatíva: ')..table.concat(names,', ') or goalText))
 local prices=self:ProfessionDisplayPrices()
 local rows={}
 if p.modeName=='materials' then
  for _,r in ipairs(p.materials or {}) do r.link=self:ProfessionItemLink(r); local missing=self:ProfessionNeed(r); if not p.missing:GetChecked() or missing>0 then rows[#rows+1]=r end end
  p.table.headers={self:L('Item','Tárgy'),self:L('Need','Igény'),self:L('Stock','Készlet'),self:L('In mail','Postán'),self:L('Missing','Hiány'),self:L('Source','Forrás'),self:L('Cost','Költség')}
  self:FillTable(p.table,rows,function(r)
   local price=prices.rows[r.key]; local caption=self:Money(price.cost)
   if price.kind=='cache' then caption='~ '..caption
   elseif price.kind=='excluded' then caption=r.source=='vendor_recipe' and '—' or self:L('Excluded','Kihagyva')
   elseif price.kind=='unverified' then caption=self:L('Retry scan','Újra keresendő')
   elseif price.kind=='unavailable' then caption=self:L('Unavailable','Nem elérhető') end
   return {r.link,r.quantity,self:Have(r.key,r.scope),p.acquired[r.key] or 0,self:ProfessionNeed(r),r.recipeKnown and self:L('Learned','Megtanulva') or sourceLabels[r.source] or (A:IsAuctionMaterial(r) and A:L('AH / alternative','AH / alternatív') or r.source),caption}
  end)
 else

  local start=self:Integer(p.start:GetText(),1,450) or 1
  for index,step in ipairs(p.modeName=='steps' and self:GoalRouteSteps(route,self:RouteChoices(route),limit) or route.alternativeRecipes) do
   if step['end']>start and step.start<limit then
    local spell=step.spell; local reagents={}
    for id,n in pairs(spell and spell.reagents or {}) do local item=self.professionData.items[id]; reagents[#reagents+1]=(item and item.name or id)..' x'..n end
    rows[#rows+1]={alternativeIndex=p.modeName=='alternatives' and index or nil,name=self:ProfessionText(step.recipe or (spell and spell.name) or step.type),step=step,range=step.start..'–'..math.min(limit,step['end']),spell=spell and spell.id,kind=step.type or 'craft',known=self:RouteRecipeKnown(spell,route,p.learned),detail=table.concat(reagents,', ')..' | '..self:ProfessionText(step.detail or ''),cd=spell and spell.cd,requires=spell and spell.requires}
   end
  end
  p.table.headers={self:L('Recipe / activity','Recept / tevékenység'),self:L('Skill','Skill'),'Spell ID',self:L('Type','Típus'),self:L('Requires','Feltétel'),'CD',self:L('Details: click','Részlet: katt.')}
  self:FillTable(p.table,rows,function(r) return {r.name,r.range,r.spell or '—',r.known and self:L('Learned','Megtanulva') or self:ProfessionActivity(r.kind),r.requires or '—',r.cd or 0,'…'} end)
 end
 if self:ListBusy() then p.bookScan:Disable() else p.bookScan:Enable() end
 if self.procurement or self.scan or self.trade then p.quoteButton:Disable(); p.buyButton:Disable() else p.quoteButton:Enable(); if p.quote and #p.quote.plans>0 and p.quote.cost<=GetMoney() then p.buyButton:Enable() else p.buyButton:Disable() end end
 local q=self.procurement;local ready=q and q.buying and q.panel==p and self.readyBuy and self.readyBuy.procurement==q and not self.scan and not self.trade
 if ready then p.buyButton:Enable() end
 p.buyButton:SetText(ready and (self:L('Buy stack','Stack megvétele')..' '..q.index..' / '..#q.rows..' — '..self:Money(self.readyBuy.price)) or (q and q.buying and q.panel==p and self:L('Preparing next stack…','Következő stack előkészítése…') or (p.quote and p.quote.complete==false and self:L('Prepare available items','Elérhető tételek előkészítése') or self:L('Prepare purchases','Vásárlás előkészítése'))))
 if p.quote and p.quote.booksOnly and #p.quote.plans>0 and not q then
  p.buyButton:SetText(self:L('Buy recipes','Receptek megvétele')..' — '..self:Money(p.quote.cost))
 end
 local total=prices.total
 if total==0 and prices.unpriced>0 then total=nil end
 local caption=self:L('Total cost','Összköltség')..': '..(prices.cached>0 and '~ ' or '')..self:Money(total)
 if prices.cached>0 then caption=caption..self:L(' • cached estimate: ',' • cache-becslés: ')..prices.cached..self:L(' items',' tétel') end
 if prices.unpriced>0 then caption=caption..self:L(' • incomplete: ',' • hiányos: ')..prices.unpriced..self:L(' unpriced items',' árazatlan tétel') end
 if prices.excluded>0 then caption=caption..' + '..prices.excluded..self:L(' items to source separately',' külön beszerzendő tétel') end
 p.detail:SetText(caption)
end

function A:ProfessionQuoteEntries(rows,booksOnly)
 local entries={}
 for _,row in ipairs(rows) do
  local missing=self:ProfessionNeed(row)
  if missing>0 and (not booksOnly or row.source=='ah_recipe') and self:ProfessionAuctionMaterial(row) then
   local entry=self:Copy(row)
   entry.auctionAllowed=true
   entry.quantity=self:Have(row.key,row.scope)+missing
   entries[#entries+1]=entry
  end
 end
 return entries
end

function A:StartProfessionPriceScan(forceFresh,targetStep,targetKey,preferred,booksOnly)
 if self:ListBusy() then return end
 local p=self.panels.Professions
 p.booksOnly=booksOnly
 local entries=self:ProfessionQuoteEntries(p.materials,booksOnly)
 local route=self:ProfessionRoute(p.route.value)
 local skill=p.skill or 1
 local current=self:GuideStep(route,skill)
 if not booksOnly and not preferred and not targetStep and not targetKey and current and current.spell
  and not self:AlternativeSource(current.spell,route,p.learned) then targetStep=current end
 p.quote=nil;p.quoteProgress=nil;p.routeMessage=nil
 local function finished(quote,why)
  p.quote=quote
  if not quote then if why then A:Notify(why) end;return end
  quote.professionPlan=true;quote.goalRevision=p.goalRevision or 0;quote.booksOnly=booksOnly
  if not booksOnly and not next(quote.unverified or {}) and (preferred or targetStep or targetKey or next(quote.unavailable)) then
   A:FindProfessionDetour(route,skill,quote,targetStep,targetKey,forceFresh,nil,preferred)
  end
  A:Dirty()
 end
 if #entries==0 then
  if preferred or targetStep or targetKey then finished({plans={},unavailable={},extra=0,cost=0,complete=true,at=self:Now()})
  elseif booksOnly then self:Notify(self:L('No missing tradable recipe books on this route.','Ezen az útvonalon nincs hiányzó, AH-ban megvehető recept.'))
  else self:Notify(self:L('No missing AH materials.','Nincs hiányzó AH-alapanyag.')) end
  return
 end
 p.quoteProgress={plans={},cost=0,total=#entries}
 local function progress(_,job)
  p.quoteProgress={plans=job.plans,unavailable=job.unavailable,unverified=job.unverified,cost=job.cost,total=#entries}
  A:Dirty()
 end
 local ok,err=self:QuoteMaterials(entries,tonumber(p.extra:GetText()),finished,progress,true,not forceFresh,nil,true)
 if not ok then self:Notify(err) end
end
