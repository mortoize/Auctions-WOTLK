local function __m(value) local L=_G["Mortoizes_Auctions_DocumentationLocale"];return L and L:Source(value)or value end
local A=MortoizesAuctions
local W=A.BrowseWidgets
local label,btn,edit,check,box=W.label,W.button,W.edit,W.check,W.box
local function val(e) return e:GetText() end
local rescalePrices
local function scaledGold(text,factor)
 local copper=A:ParseMoney(text)
 if not copper or (copper>0 and copper*factor<100) then return '' end
 return A:GoldInput(copper*factor)
end
-- Fit the editable proposal to current sellable stock before showing/posting it.
function A:NormalizeSellQuantity(available,maxStack)
 if not self.sell then return end
 local p=self.panels.Sell;local requested=self:Integer(p.stack:GetText(),1,1000);local all=p.all:GetChecked()
 local count=self:Integer(p.stacks:GetText(),1,all and 1000000 or 1000)
 if not requested or (not all and not count) then return end
 if not available then available,maxStack=self:SellAvailability() end
 if not available or available<1 then return end
 local stack=p.packing.value=='single' and 1 or math.min(all and (p.allStackSize or requested) or requested,maxStack,available)
 local stacks=all and math.ceil(available/stack) or math.min(count,math.floor(available/stack))
 local bid,buy=val(p.bid),val(p.buy)
 if requested~=stack then p.stack:SetText(stack) end
 if count~=stacks then p.stacks:SetText(stacks) end
 if all and requested~=stack and p.priceMode.value=='stack' and (self.sellDirty or not p.recommended) then rescalePrices(p,bid,buy,stack/requested) end
 return stack,stacks
end
function A:SetSellAll(enabled)
 local p=self.panels.Sell;p.all:SetChecked(enabled)
 if enabled then
  p.allStackSize=p.packing.value=='single' and (p.previousStack or p.allStackSize) or self:Integer(val(p.stack),1,1000) or p.allStackSize
  self:NormalizeSellQuantity()
 else p.stacks:SetText(1) end
 p.stacks:EnableKeyboard(not enabled);p.stacks:EnableMouse(not enabled)
 local shade=enabled and .55 or 1;p.stacks:SetTextColor(shade,shade,shade)
 if enabled then p.stacks:ClearFocus() end
 self:Dirty()
end
function A:SellFormPrices()
 local p=self.panels.Sell; local stack=self:Integer(val(p.stack),1,1000); local stacks=self:Integer(val(p.stacks),1,p.all:GetChecked() and 1000000 or 1000)
 if p.packing.value=='single' then stack=1 end
 local bid,buy=self:ParseMoney(val(p.bid)),self:ParseMoney(val(p.buy))
 if p.priceMode.value=='unit' and stack then bid=bid and bid*stack; buy=buy and buy*stack end
 return stack,stacks,bid,buy,p.duration.value
end
function A:UpdateStartingBid()
 local p=self.panels and self.panels.Sell
 if not self.sell or not p or not p.bid or p.manualBid then return end
 local buyout=self:ParseMoney(val(p.buy))
 if not buyout or buyout<=0 then p.bid:SetText(''); return end

 -- Both fields use whole silver in the chosen price basis.
 local bid=math.floor(buyout*(100-self.db.settings.bidDiscount)/10000)*100
 local quantity=p.priceMode.value=='stack' and self:Integer(val(p.stack),1,1000) or 1
 local minimum=math.ceil(self:Rule(self.sell.key).minimum*quantity/100)*100
 bid=math.min(buyout,math.max(100,minimum,bid))
 p.bid:SetText(self:GoldInput(bid))
end
rescalePrices=function(p,bid,buy,factor)
 p.buy:SetText(scaledGold(buy,factor))
 if p.manualBid then p.bid:SetText(scaledGold(bid,factor)) else A:UpdateStartingBid() end
end
function A:SetSellPrice(unit)
 local p=self.panels.Sell; local stack=self:Integer(val(p.stack),1,1000) or 1
 local amount=p.priceMode.value=='unit' and unit or unit*stack
 local rule=self.sell and self:Rule(self.sell.key)
 local multiplier=p.priceMode.value=='unit' and 1 or stack
 amount=math.floor(amount/100)*100
 if rule and amount<rule.minimum*multiplier then amount=math.ceil(rule.minimum*multiplier/100)*100 end
 if (unit>0 and amount==0) or (rule and rule.maximum>0 and amount>rule.maximum*multiplier) then
  p.bid:SetText(''); p.buy:SetText(''); p.reason=self:L('No valid price at two-decimal precision','Két tizedessel nincs érvényes ár'); return
 end
 p.buy:SetText(self:GoldInput(amount)); self:UpdateStartingBid()
end
-- Changing packaging preserves the displayed total and the price per item.
function A:SetSellPacking(mode)
 local p=self.panels.Sell
 if p.all:GetChecked() then
  self:NormalizeSellQuantity()
  local single=mode=='single';p.stack:EnableKeyboard(not single);p.stack:EnableMouse(not single)
  local shade=single and .55 or 1;p.stack:SetTextColor(shade,shade,shade)
  if single then p.stack:ClearFocus() end
  self:Dirty();return
 end
 local oldSize=self:Integer(val(p.stack),1,1000)
 local oldCount=self:Integer(val(p.stacks),1,1000)
 local single=mode=='single'
 local total=oldSize and oldCount and oldSize*oldCount
 local size=1
 if single then
  p.previousStack=oldSize
 elseif total then
  local preferred=p.previousStack or (self.sell and self:Rule(self.sell.key).stack) or 1
  size=math.min(total,preferred)
  if total%size~=0 then size=1 end
 end
 local count=total and total/size
 local bid,buy=val(p.bid),val(p.buy)
 p.stack:SetText(size)
 p.stacks:SetText(count and count<=1000 and count or '')
 if count and count>1000 then self:Notify(self:L('Enter up to 1000 auctions per batch.','Egy feladáshoz legfeljebb 1000 aukciót adj meg.')) end
 if single then p.stack:ClearFocus() end
 p.stack:EnableKeyboard(not single);p.stack:EnableMouse(not single)
 local shade=single and .55 or 1
 p.stack:SetTextColor(shade,shade,shade)
 if self.sell and p.recommended and not self.sellDirty then
  self:SetSellPrice(p.recommended)
 elseif p.priceMode.value=='stack' and oldSize and oldSize~=size then
  rescalePrices(p,bid,buy,size/oldSize)
 end
 self:NormalizeSellQuantity()
 self:Dirty()
end

function A:ClearSellSelection()
 self.sell=nil;self.sellDirty=false;self.sellScan=nil
 self.sellScanToken=(self.sellScanToken or 0)+1;self.jobs.sellSort=nil
 if self.selectedView=='Sell' then self.selected=nil;self.selectedView=nil end
 if self.scan and self.scan.query.sell then
  self.scan.callback=nil;self:StopScan('cancelled')
 end
 local p=self.panels and self.panels.Sell
 if p and p.postButton then
  p.competition={};p.competitionAt=nil;p.competitionComplete=false
  p.manualBid=nil;p.recommended=nil;p.reason=nil;p.priceSummary=nil;p.previousStack=nil
  p.bid:SetText('');p.buy:SetText('');p.postButton:Disable()
  if p.rules:IsShown() then p.rules:Hide() end
 end
 self:Dirty()
end

function A:SelectSellItem(row)
 local ok,why=self:CanTrade();if not ok then return self:Notify(why) end
 if (self.scan and self.scan.query.sell) or (self.sellScan and not self.scan and self.jobs.commit) then self:StopSearch() end
 self.sellScan=nil;self.sellScanToken=(self.sellScanToken or 0)+1;self.jobs.sellSort=nil
 if not self:LoadSell(row.bag,row.slot,row.key) then return end
 if not self.sell or self.sell.key~=row.key then return end
 local p=self.panels.Sell; local rule=self:Rule(self.sell.key)
 -- The loaded native sell slot supplies the real item cap (e.g. 1000 ammo).
 -- A legacy/default rule.stack=20 must not cap a fresh selection.
 p.recommended=nil;local available,maxStack=self:SellAvailability();p.allStackSize=math.max(1,maxStack or rule.stack);p.previousStack=math.min(p.allStackSize,math.max(1,available or 1))
 p.stack:SetText(p.packing.value=='single' and 1 or p.previousStack);p.stacks:SetText(1)
 p.all:SetChecked(true);self:NormalizeSellQuantity();p.stacks:EnableKeyboard(false);p.stacks:EnableMouse(false);p.stacks:SetTextColor(.55,.55,.55)
 p.keep:SetText(rule.keep); p.duration:SetValue(rule.duration); p.minimum:SetText(A:GoldInput(rule.minimum)); p.normal:SetText(A:GoldInput(rule.normal)); p.maximum:SetText(A:GoldInput(rule.maximum))
 p.undercut:SetText(rule.undercut); p.percent:SetChecked(rule.percent); p.fallback:SetChecked(rule.below=='normal'); p.reference:SetChecked(rule.absent=='reference')
 p.competition={}; p.competitionAt=nil; p.competitionComplete=false; p.priceSummary=nil; p.reason=nil; p.recommended=nil; p.autoBasis=self.db.settings.sellStrategy or 'minimum'; p.strategy:SetValue(p.autoBasis)
 p.manualBid=nil; self.sellDirty=false; self:SetSellPrice(rule.normal or 0)
 self:RefreshSellOffers()
end
function A:AutoPriceSell(force,basis)
 local p=self.panels.Sell; if not self.sell or not p.competitionComplete then return end
 if basis then p.autoBasis=basis; self.db.settings.sellStrategy=basis end
 if p.strategy then p.strategy:SetValue(p.autoBasis or 'minimum') end
 if p.autoBasis=='manual' then self.sellDirty=true; p.recommended=nil; p.reason=self:L('Manual pricing','Kézi árazás'); self:Dirty(); return end
 local summary=p.priceSummary or self:CompetitorSummary(self.sell.key,p.competition)
 local selected=summary[p.autoBasis=='match' and 'minimum' or (p.autoBasis or 'minimum')]
 local price,why=self:Recommend(self.sell.key,p.competition,selected,p.autoBasis=='minimum' or p.autoBasis==nil)
 p.recommended=price; p.reason=why
 if price and selected and p.autoBasis=='average' then p.reason=self:L('Weighted average price','Súlyozott átlagár')
 elseif price and selected and p.autoBasis=='maximum' then p.reason=self:L('Maximum offer price','Legmagasabb kínálati ár')
 elseif price and selected and p.autoBasis=='match' then p.reason=self:L('Match lowest offer','Legalacsonyabb ár követése') end
 if force and price then self.sellDirty=false; p.manualBid=nil end
 if price and not self.sellDirty then self:SetSellPrice(price) end
 self:Dirty()
end
function A:RefreshSellOffers()
 local p=self.panels.Sell; if not self.sell then return end
 if self.scan or self.trade or self.procurement or self.jobs.commit then return end
 self.sellScanToken=(self.sellScanToken or 0)+1;local token=self.sellScanToken
 local sell=self:Copy(self.sell)
 local started=self:StartScan({name=GetItemInfo(sell.link),key=sell.key,link=sell.link,sell=true},function(s,reason)
  if A.sellScanToken~=token or not A.sell or A.sell.key~=sell.key then return end
  A.sellScan=nil
  p.competition=s.rows; p.competitionAt=A:Now(); p.competitionComplete=reason=='complete' and s.missing==0 and not s.rowsTruncated
  p.priceSummary=A:CompetitorSummary(sell.key,s.rows)
  if p.competitionComplete then A:AutoPriceSell(false)
  else p.recommended=nil; p.reason=A:L('Partial search: no automatic repricing.','Részleges keresés: nincs automatikus átárazás.') end
  A:SortRows(p.competition,'unit',false,function(rows) if A.sellScanToken==token and A.sell and A.sell.key==sell.key then p.competition=rows; A:Dirty() end end,'sellSort')
  A:Dirty()
 end)
 if started then self.sellScan=token end
end
function A:BuildSell()
 local p=self.panels.Sell
 local page=CreateFrame('Frame',nil,p); page:SetAllPoints(); p.tradePage=page
 p.bagPanel=box(page,0,0,186,518); p.filter=edit(p.bagPanel,self:L('BAG ITEMS','TÁSKATÁRGYAK'),8,-6,170)
 p.filter:SetScript('OnTextChanged',function() A:Dirty() end)
 p.bags=self:MakeTable(p.bagPanel,-60,{self:L('Item','Tárgy'),self:L('Qty','Db')},function(row) A:SelectSellItem(row) end,{left=5,width=170,widths={128,28},count=15})
 p.loaded=label(page,self:L('Select an item on the left','Válassz tárgyat balra'),198,0,480,26)
 local prices=box(page,198,-30,658,110); p.priceBox=prices
 label(prices,self:L('Fresh offers','Friss kínálat'),8,-4,120)
 label(prices,self:L('Unit price','Darabár'),145,-4,215)
 p.stackPriceTitle=label(prices,self:L('For your stack','A saját stackedre'),380,-4,265)
 p.summaryCells={}
 for i,t in ipairs({{'minimum','Minimum','Minimum'},{'average','Weighted avg.','Súlyozott átlag'},{'maximum','Maximum','Maximum'}}) do
  local key=t[1]; local y=-26-(i-1)*26
  local choose=btn(prices,self:L(t[2],t[3]),8,y,125,function() A:AutoPriceSell(true,key) end)
  p.summaryCells[key]={label(prices,'—',145,y-3,215),label(prices,'—',380,y-3,265),choose}
 end
 p.stack=edit(page,self:L('Items/auction','Db/aukció'),198,-148,80,'20'); p.stacks=edit(page,self:L('Auctions','Aukciók száma'),288,-148,110,'1')
 p.duration=self:Choice(page,self:L('Duration','Időtartam'),408,-148,95,{{1,'12 h'},{2,'24 h'},{3,'48 h'}},2)
 p.packing=self:Choice(page,self:L('Post as','Feladás módja'),513,-148,165,{{'stack',self:L('Stacks','Stackenként')},{'single',self:L('Singles','Darabonként')}},'stack',function(mode) A:SetSellPacking(mode) end)
 p.priceMode=self:Choice(page,self:L('Price basis','Ár alapja'),688,-148,168,{{'stack',self:L('Price per auction','Aukciónkénti ár')},{'unit',self:L('Unit price','Egységár')}},'stack',function(v)
  local n=A:Integer(val(p.stack),1,1000) or 1
  rescalePrices(p,val(p.bid),val(p.buy),v=='unit' and 1/n or n)
 end)
 btn(page,self:L('Pricing rules','Árazási szabály'),688,0,168,function() p.tradePage:Hide(); p.rules:Show(); if A.choiceMenu then A.choiceMenu:Hide() end end)
 local offer=box(page,198,-195,658,50)
 p.bid=edit(offer,self:L('Starting bid (gold)','Kezdőlicit (arany)'),8,-2,147,'')
 p.buy=edit(offer,self:L('Buyout price (gold)','Kivásárlási ár (arany)'),165,-2,170,'')
 p.stack:SetScript('OnTextChanged',function(_,user)
  if user and p.all:GetChecked() then p.allStackSize=A:Integer(val(p.stack),1,1000);A:NormalizeSellQuantity() end
  if not A.sellDirty and p.recommended then A:SetSellPrice(p.recommended) else A:UpdateStartingBid() end
  A:Dirty()
 end)
 p.stacks:SetScript('OnTextChanged',function() A:Dirty() end)
 for _,input in ipairs({p.stack,p.stacks}) do input:HookScript('OnEditFocusLost',function() A:NormalizeSellQuantity() end);input:SetScript('OnEnterPressed',function(e) e:ClearFocus();A:NormalizeSellQuantity() end) end
 btn(offer,self:L('Auto price','Automatikus ár'),345,-22,135,function() A:AutoPriceSell(true,p.autoBasis=='manual' and 'minimum' or nil) end)
 p.postButton=btn(offer,self:L('Post auctions','Feladás'),490,-22,160,function()
  A:NormalizeSellQuantity()
  if p.all:GetChecked() then A:PreparePostAll(A:SellFormPrices()) else A:PreparePost(A:SellFormPrices()) end
 end)
 p.strategy=self:Choice(page,self:L('Pricing strategy','Árazási stratégia'),198,-246,315,{
  {'minimum',self:L('Undercut lowest','Legalacsonyabb alá vágás')},
  {'match',self:L('Match lowest','Legalacsonyabb ár követése')},
  {'average',self:L('Weighted average','Súlyozott átlag')},
  {'maximum',self:L('Maximum offer','Legmagasabb kínálat')},
  {'manual',self:L('Manual','Kézi')}},self.db.settings.sellStrategy or 'minimum',function(v) p.autoBasis=v; A.db.settings.sellStrategy=v; if v=='manual' then A.sellDirty=true; p.recommended=nil; p.reason=A:L('Manual pricing','Kézi árazás'); A:Dirty() else A:AutoPriceSell(true,v) end end)
 p.age=label(page,'',533,-286,323,14)
 btn(page,self:L('Refresh prices','Árak frissítése'),533,-258,145,function() A:RefreshSellOffers() end)
 p.all=check(page,self:L('Post all','Összes eladása'),688,-258,168);p.all:SetChecked(true)
 p.all:SetScript('OnClick',function() A:SetSellAll(p.all:GetChecked() and true or false) end)
 p.all:SetScript('OnEnter',function(s) GameTooltip:SetOwner(s,'ANCHOR_TOP');GameTooltip:SetText(A:L('Post every available item of this variant, keeping your reserve. Full stacks and the remainder are posted in confirmed batches. Uncheck for a custom auction count.','A kiválasztott változat minden elérhető darabját feladja, a megtartandó mennyiség kivételével. A teljes stackek és a maradék visszaigazolt részletekben kerülnek fel. Egyedi aukciószámhoz kapcsold ki.'));GameTooltip:Show() end)
 p.all:SetScript('OnLeave',function() GameTooltip:Hide() end)
 p.competition={}; p.sortField='unit'; p.sortDescending=false
 p.table=self:MakeTable(page,-300,{},nil,{left=198,width=658,widths={150,38,110,110,130,110},columns={'owner','count','unit','buyout','nextBid','timeLeft'},count=4,sort=function(field)
  if p.sortField==field then p.sortDescending=not p.sortDescending else p.sortField=field; p.sortDescending=false end
  A:SortRows(p.competition,field,p.sortDescending,function(rows) p.competition=rows; A:Dirty() end,'sellSort')
 end})
 p.receipt=label(page,'',198,-465,658,52); p.receipt:SetJustifyV('TOP')
 local f=box(p,0,0,856,518); p.rules=f
 f:HookScript('OnHide',function() page:Show(); p.loaded:Show() end)
 f:HookScript('OnShow',function() page:Hide(); p.loaded:Hide() end)
 label(f,self:L('ITEM PRICING RULE — prices below are per item','TÁRGYÁRAZÁSI SZABÁLY — az alábbi árak darabonként értendők'),12,-8,705)
 p.minimum=edit(f,self:L('Minimum (g)','Minimum (g)'),12,-38,165,'0'); p.normal=edit(f,self:L('Normal (g)','Normál (g)'),189,-38,165,'0'); p.maximum=edit(f,self:L('Maximum (g)','Maximum (g)'),366,-38,165,'0')
 p.keep=edit(f,self:L('Keep in bags','Táskában megtartandó'),12,-94,165,'0'); p.undercut=edit(f,self:L('Undercut (c or %)','Alávágás (c vagy %)'),189,-94,165,'1'); p.percent=check(f,self:L('Percentage','Százalék'),366,-115,200)
 p.fallback=check(f,self:L('Below minimum: use normal','Minimum alatt: normálár'),12,-158,340)
 p.reference=check(f,self:L('No competitor: historical reference','Konkurens nélkül: történeti referencia'),365,-158,355)
 label(f,self:L('Group rules are managed in ElvUI settings. Own known characters are excluded from competition.','A csoportszabályokat az ElvUI-beállításokban találod. Saját ismert karakter nem konkurencia.'),12,-200,705,35)
 btn(f,self:L('Save item rule','Tárgyszabály mentése'),12,-252,300,function()
  if not A.sell then return end
  local r={minimum=A:ParseMoney(val(p.minimum)),normal=A:ParseMoney(val(p.normal)),maximum=A:ParseMoney(val(p.maximum)),keep=tonumber(val(p.keep)),stack=tonumber(val(p.stack)),duration=p.duration.value,undercut=tonumber(val(p.undercut)),percent=p.percent:GetChecked() and true or false,below=p.fallback:GetChecked() and 'normal' or 'skip',absent=p.reference:GetChecked() and 'reference' or 'normal'}
  if A:SaveRule(A.sell.key,r) then f:Hide(); A:Notify(A:L('Item rule saved.','Tárgyszabály mentve.')) else A:Notify(A:L('Invalid rule or capacity reached.','Érvénytelen szabály vagy elért korlát.')) end
 end)
 btn(f,self:L('Back to selling','Vissza az eladáshoz'),555,-252,165,function() f:Hide(); if A.choiceMenu then A.choiceMenu:Hide() end end); f:Hide(); p.loaded:Show()
 for _,field in ipairs({p.bid,p.buy,p.minimum,p.normal,p.maximum}) do A:BindGoldInput(field) end
 p.bid:HookScript('OnTextChanged',function(_,user)
  if user then p.manualBid=val(p.bid)~=''; A.sellDirty=true end
  A:Dirty()
 end)
 p.buy:HookScript('OnTextChanged',function(_,user)
  if user then A.sellDirty=true; A:UpdateStartingBid() end
  A:Dirty()
 end)
end
function A:RenderSell()
 local p=self.panels.Sell; local rows,byKey={},{}; local filter=val(p.filter):lower()
 local selectedCount=0
 for bag=0,4 do for slot=1,GetContainerNumSlots(bag) do
  local link=GetContainerItemLink(bag,slot); local key=self:Key(link)
  local _,count,locked=GetContainerItemInfo(bag,slot)
  if self.sell and key==self.sell.key then selectedCount=selectedCount+(count or 0) end
  if key and count and count>0 and self:CanAuctionBagItem(bag,slot) and (filter=='' or (GetItemInfo(link) or link):lower():find(filter,1,true)) then
   local r=byKey[key]
   if not r then r={key=key,link=link,count=0,bag=bag,slot=slot,locked=locked}; byKey[key]=r; rows[#rows+1]=r end
   r.count=r.count+(count or 0); if not locked then r.bag=bag; r.slot=slot; r.locked=false end
  end
 end end
 local total,maxStack=self:SellSlotLimits()
 if self.sell and not self.trade and (selectedCount==0 or not total) then self:ClearSellSelection() end
 local reserve=self.sell and self:Rule(self.sell.key).keep or 0
 local available=total and math.max(0,math.min(total,selectedCount-reserve))
 if p.all:GetChecked() and self.sell and not self.trade and available then self:NormalizeSellQuantity(available,maxStack) end
 local stack,stacks,bid,buy,duration=self:SellFormPrices()
 local quantity=p.all:GetChecked() and available or (stack and stacks and stack*stacks)
 if self.sell and not self.scan and not self.trade and not self.procurement and stack and stacks and bid and bid>0 and bid<=2000000000 and buy and buy<=2000000000 and (buy==0 or buy>=bid)
  and available and quantity and quantity>0 and stack<=maxStack and available>=quantity then p.postButton:Enable() else p.postButton:Disable() end
 p.postButton:SetText(self.sell and stack and stacks and (self:L('Post','Feladás')..' ('..(p.all:GetChecked() and ((quantity or '?')..self:L(' items',' db')) or (stacks..__m(' × ')..stack))..')') or self:L('Post auctions','Feladás'))
 self:FillTable(p.bags,rows,function(r) return {r.link,r.count} end)
 p.table.headers={self:L('Seller','Eladó'),self:L('Qty','Db'),self:L('Unit price','Darabár'),self:L('Stack price','Stackár'),self:L('Next bid','Következő licit'),self:L('Time band','Idősáv')}
 for _,r in ipairs(p.competition) do r.nextBid=math.max(r.minBid,r.bid+(r.bid>0 and r.increment or 0)) end
 self:FillTable(p.table,p.competition,function(r) return {r.owner,r.count,self:Money(r.buyout>0 and r.buyout/r.count or nil),self:Money(r.buyout>0 and r.buyout or nil),self:Money(r.nextBid),r.timeLeft} end)
 local stackSize=self:Integer(val(p.stack),1,1000)
 p.stackPriceTitle:SetText(stackSize and (stackSize..self:L(' items / stack',' db / stack')) or self:L('Invalid stack size','Érvénytelen darabszám'))
 for key,cells in pairs(p.summaryCells) do local unit=p.priceSummary and p.priceSummary[key]; cells[1]:SetText(self:Money(unit)); cells[2]:SetText(self:Money(unit and stackSize and unit*stackSize)); if p.competitionComplete and unit then cells[3]:Enable() else cells[3]:Disable() end end
 p.loaded:SetText(self.sell and self.sell.link or self:L('Select an item on the left','Válassz tárgyat balra'))
 p.age:SetText(p.competitionAt and (self:L('Competitor data: ','Konkurenciaadat: ')..math.floor((self:Now()-p.competitionAt)/60)..self:L(' min old; ',' perce; ')..(p.competitionComplete and self:L('complete','teljes') or self:L('partial','részleges'))) or self:L('No competitor scan for the selected item yet.','A kijelölt tárgyról még nincs konkurenciascan.'))
 if not self.sell then p.receipt:SetText(self:L('Inventory and competitors stay visible together. Select an item to begin.','A táskakészlet és a konkurencia egyszerre látható. Kezdéshez válassz tárgyat.')); return end
 local deposit
 if stack and stacks and GetAuctionSellItemInfo() then local ok,n=pcall(function()
  if p.all:GetChecked() and available then local _,_,d=A:PostAllAmounts(stack,bid,buy,duration,available);return d end
  return CalculateAuctionDeposit(duration,stack)*stacks
 end); if ok then deposit=n end end
 local packing=(stacks or '?')..' × '..(stack or '?')
 local tail=stack and available and p.all:GetChecked() and available%stack or 0
 if tail>0 then packing=math.floor(available/stack)..' × '..stack..' + 1 × '..tail end
 local reason=self.sellDirty and self:L('Manual pricing','Kézi árazás') or p.reason or self:L('Configured price','Beállított ár')
 if tail>0 and bid and buy then reason=reason..' | '..self:L('Remainder bid/buyout: ','Maradék licit/buyout: ')..self:Money(self:PostRemainderPrice(bid,tail,stack))..' / '..self:Money(self:PostRemainderPrice(buy,tail,stack)) end
 if self.trade and self.trade.postAll then local plan=self.trade.postAll;reason=self:L('Posting all: ','Összes feladása: ')..plan.completed..' / '..plan.total..self:L(' items',' db') end
 local reference=self:Reference(self.sell.key)
 p.receipt:SetText(reason..'\n'..
  self:L('Per auction — Starting bid ','Aukciónként — Kezdőlicit ')..self:Money(bid)..'  |  '..self:L('Buyout ','Kivásárlás ')..(buy==0 and self:L('Bid only','Csak licit') or self:Money(buy))..'  |  '..self:L('Total deposit ','Letét összesen ')..self:Money(deposit)..'\n'..
  packing..' | '..self:L('Bags: ','Táskában: ')..selectedCount..' | '..self:L('Reserve: ','Megtartandó: ')..reserve..' | '..self:L('Reference/item ','Referencia/db ')..self:Money(reference))
end
