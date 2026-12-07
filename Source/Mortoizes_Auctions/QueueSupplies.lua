local function __m(value) local L=_G["Mortoizes_Auctions_DocumentationLocale"];return L and L:Source(value)or value end
local A=MortoizesAuctions
local W=A.BrowseWidgets
local driver=CreateFrame('Frame')
driver:Hide()
local operation
local function sortedKeys(t)
 local keys=A:Keys(t);table.sort(keys);return keys
end
function A:QueueSupplyRows(all)
 local own=self:Character();local realm=GetRealmName()..'/'
 local rows={};local incomplete=false
 for _,owner in ipairs(sortedKeys(self.db.characters)) do
  if owner==own or (all and owner:sub(1,#realm)==realm) then
   local char=self.db.characters[owner]
   local queues=char.craftQueues or {}
   local queue={}
   for _,skill in ipairs(sortedKeys(queues)) do
    for _,e in ipairs(queues[skill]) do queue[#queue+1]=e end
   end
   if #queue>0 then
    local saved=self.db.nativeRecipes and self.db.nativeRecipes[owner]
    local entries=saved and self:PlanQueueMaterials(queue,saved.recipes,self:QueueStock(char),self.db.settings.queueComponents~=false)
    if not entries then incomplete=true end
    for _,row in ipairs(entries or {}) do
     row.owner=owner;row.bags=(char.bags or {})[row.key] or 0;row.bank=(char.bank or {})[row.key] or 0
     row.missing=math.max(0,row.quantity-row.bags)
     row.incoming=owner==own and self:QueueIncoming(row.key) or 0
     if row.missing>0 then rows[#rows+1]=row end
    end
   end
  end
 end
 table.sort(rows,function(a,b) if a.owner~=b.owner then return a.owner<b.owner elseif a.name~=b.name then return a.name<b.name else return a.key<b.key end end)
 return rows,incomplete
end
local function bagSpace(key,total)
 local emptyBag,emptySlot
 local space=0;local stack=select(8,GetItemInfo('item:'..key)) or 1
 local itemFamily=GetItemFamily and GetItemFamily('item:'..key) or 0
 for b=0,4 do
  local family=0
  if b>0 then
   family=GetContainerNumFreeSlots and select(2,GetContainerNumFreeSlots(b)) or -1
  end
  for s=1,GetContainerNumSlots(b) do
   local link=GetContainerItemLink(b,s)
   local fits=family==0 or (family>0 and bit and bit.band(itemFamily,family)~=0)
   if not link and fits then
    space=space+stack
    if not emptyBag then emptyBag,emptySlot=b,s end
   end
   if link and A:Key(link)==key then
    local _,n,locked=GetContainerItemInfo(b,s)
    if n and n<stack and not locked then
     if not total then return b,s,stack-n end
     space=space+stack-n
    end
   end
  end
 end
 if total then return space end
 return emptyBag,emptySlot,stack
end
local function bankMove(rows)
 if not A.bankOpen or not GetCursorInfo or GetCursorInfo() then return end
 local needs={}
 for _,row in ipairs(rows) do needs[row.key]=row end
 for index=0,7 do
  local bag=index==0 and -1 or index+4
  for slot=1,GetContainerNumSlots(bag) do
   local key=A:Key(GetContainerItemLink(bag,slot))
   local row=needs[key]
   if row and (not row.sourceBag or (row.sourceBag==bag and row.sourceSlot==slot and row.sourceLink==GetContainerItemLink(bag,slot))) then
    local _,n,locked=GetContainerItemInfo(bag,slot)
    if n and n>0 and not locked then
     local b,s,capacity=bagSpace(key,false);local qty=math.min(n,row.missing,capacity)
     if b and qty>0 and (qty==n or SplitContainerItem) then
      if qty<n then SplitContainerItem(bag,slot,qty) else PickupContainerItem(bag,slot) end
      if GetCursorInfo()=='item' then PickupContainerItem(b,s) end
      if GetCursorInfo() then ClearCursor();return end
      return {key=key,before=row.bags,qty=qty,sourceBag=bag,sourceSlot=slot,sourceCount=n}
     end
    end
   end
  end
 end
end
local function merchantBuy(rows,automatic)
 if not A.supplyMerchant or not GetMerchantNumItems or not BuyMerchantItem then return end
 local needs={}
 for _,row in ipairs(rows) do needs[row.key]=row end
 for i=1,GetMerchantNumItems() do
  local key=A:Key(GetMerchantItemLink(i))
  local row=needs[key]
  if row then
   local need=row.missing-row.bank-row.incoming
   local name,_,price,bundle,stock,_,extended=GetMerchantItemInfo(i)
   if need>0 and name and price and price>=0 and bundle and bundle>0 and stock and (stock==-1 or not automatic) and (not extended or extended==0) then
    local stack=select(8,GetItemInfo('item:'..key)) or bundle
    local packs=math.min(math.ceil(need/bundle),math.max(1,math.floor(stack/bundle)))
    packs=math.min(packs,math.floor(bagSpace(key,true)/bundle))
    if price>0 then packs=math.min(packs,math.floor(GetMoney()/price)) end
    if stock>=0 then packs=math.min(packs,math.floor(stock/bundle)) end
    if packs>0 then BuyMerchantItem(i,packs);return {key=key,before=row.bags,qty=packs*bundle} end
   end
  end
 end
end
local function stop(message)
 operation=nil;driver:Hide()
 if A.queueSupplies then A.queueSupplies.dirty=true;A.queueSupplies.message=message end
end
local function advance()
 local op=operation
 if not op then return end
 if (InCombatLockdown and InCombatLockdown()) or (op.kind=='bank' and not A.bankOpen) or (op.kind=='vendor' and not A.supplyMerchant) then stop();return end
 A:SnapshotBags(false)
 local char=A.db.characters[A:Character()];if not char then stop();return end
 local bags=char.bags or {}
 if op.pending then
  local p=op.pending
  local confirmed=(bags[p.key] or 0)>=p.before+p.qty
  if confirmed and p.sourceBag then
   local _,n=GetContainerItemInfo(p.sourceBag,p.sourceSlot)
   confirmed=A:Key(GetContainerItemLink(p.sourceBag,p.sourceSlot))~=p.key or (n and n<=p.sourceCount-p.qty)
  end
  if not confirmed then
   if GetTime()>=op.deadline then stop(A:L('Inventory change unconfirmed. Check bags before retrying.','A készletváltozás nincs visszaigazolva. Újrapróbálás előtt ellenőrizd a táskát.')) end
   return
  end
  op.pending=nil
  if op.custom then local done=op.done;stop();if done then done() end;return end
 end
 if op.kind=='bank' then A:SnapshotBags(true) end
 local rows=A:QueueSupplyRows(false)
 if op.kind=='bank' then op.pending=bankMove(rows) else op.pending=merchantBuy(rows,op.automatic) end
 if not op.pending then stop(A:L('No more available materials to collect here.','Itt nincs több átvehető alapanyag.'));return end
 op.deadline=GetTime()+5
end
driver:RegisterEvent('BAG_UPDATE')
driver:RegisterEvent('PLAYERBANKSLOTS_CHANGED')
driver:RegisterEvent('ITEM_LOCK_CHANGED')
driver:SetScript('OnEvent',function() if operation then driver.observed=true end end)
driver:SetScript('OnUpdate',function(_,dt)
 if operation and not driver.observed and operation.deadline and GetTime()<operation.deadline then return end
 driver.elapsed=(driver.elapsed or 0)+dt
 if driver.elapsed>=.3 then driver.elapsed=0;driver.observed=nil;advance() end
end)
function A:StartQueueSupply(kind,automatic)
 if operation or (kind=='bank' and not self.bankOpen) or (kind=='vendor' and not self.supplyMerchant) then return end
 if self.queueSupplies then self.queueSupplies.dirty=true;self.queueSupplies.message=nil end
 operation={kind=kind,automatic=automatic};driver.observed=nil;driver.elapsed=0;driver:Show();advance()
end
function A:QueueSupplyBusy() return operation~=nil end
function A:MoveQueueBankRow(row,done)
 if operation or not self.bankOpen or (InCombatLockdown and InCombatLockdown()) then return false end
 self:SnapshotBags(false);row=self:Copy(row)
 local char=self.db.characters[self:Character()] or {};row.bags=(char.bags or {})[row.key] or 0
 local pending=bankMove({row});if not pending then return false end
 operation={kind='bank',custom=true,pending=pending,done=done,deadline=GetTime()+5}
 driver.observed=nil;driver.elapsed=0;driver:Show();return true
end
function A:RenderQueueSupplies()
 local f=self.queueSupplies;if not f or not f:IsShown() then return end
 local rows,incomplete=self:QueueSupplyRows(f.all:GetChecked());f.offset=math.min(f.offset,math.max(0,#rows-9))
 for i,b in ipairs(f.rows) do
  local r=rows[f.offset+i];b.row=r
  if r then
   b:SetText(r.owner:match('/(.+)$')..'   '..r.name..__m('    ×')..r.missing..'   ('..r.bank..' / '..r.incoming..')');b:Show()
  else b:Hide() end
 end
 f.status:SetText(f.message or (incomplete and self:L('Open the profession to refresh missing recipes.','Nyisd meg a szakmát a hiányzó receptek frissítéséhez.') or #rows==0 and self:L('All queued materials are in bags.','A sor minden anyaga a táskában van.') or ''))
 if self.bankOpen and not operation then f.withdraw:Enable() else f.withdraw:Disable() end
 if self.supplyMerchant and not operation then f.buy:Enable() else f.buy:Disable() end
end
function A:ShowQueueSupplies(context)
 local f=self.queueSupplies
 if not f then
  f=CreateFrame('Frame','MortoizesAuctionsQueueSupplies',UIParent);self.queueSupplies=f;f.workshopTheme=true
  f:SetSize(456,394);f:SetFrameStrata('DIALOG');f:SetClampedToScreen(true);f:SetTemplate('Default');f:EnableMouse(true)
  f:SetPoint('RIGHT',UIParent,'RIGHT',-12,0);f:SetMovable(true);f:RegisterForDrag('LeftButton')
  f:SetScript('OnDragStart',function(s) s:StartMoving() end);f:SetScript('OnDragStop',function(s) s:StopMovingOrSizing() end)
  W.label(f,self:L('Craft queue supplies','Gyártósor beszerzése'),10,-10,320)
  W.button(f,'X',416,-6,28,function() f:Hide() end)
  f.all=W.check(f,self:L('All characters on this realm','A szerver összes karaktere'),10,-38,320);f.all:SetChecked(self.db.settings.allQueueSupplies)
  f.all:SetScript('OnClick',function() A.db.settings.allQueueSupplies=f.all:GetChecked() and true or false;f.offset=0;A:RenderQueueSupplies() end)
  W.label(f,self:L('Character · material · missing (bank / incoming)','Karakter · anyag · hiány (bank / úton)'),12,-70,432)
  f.offset=0;f.rows={}
  for i=1,9 do
   local b=W.button(f,'',10,-93-(i-1)*23,435,function() end);b:SetHeight(22);f.rows[i]=b
   b:SetScript('OnEnter',function(s) if s.row then A:ShowItemTooltip(s,s.row) end end);b:SetScript('OnLeave',function() GameTooltip:Hide() end)
  end
  f:EnableMouseWheel(true);f:SetScript('OnMouseWheel',function(_,d) f.offset=math.max(0,f.offset-d*3);A:RenderQueueSupplies() end)
  f.withdraw=W.button(f,self:L('Get from bank','Kivétel a bankból'),10,-308,210,function() A:StartQueueSupply('bank') end)
  f.buy=W.button(f,self:L('Buy from merchant','Vásárlás a kereskedőtől'),229,-308,215,function() A:StartQueueSupply('vendor') end)
  f.status=W.label(f,'',12,-342,432,43)
  f:SetScript('OnUpdate',function() if f.dirty then f.dirty=nil;A:RenderQueueSupplies() end end)
  f:SetScript('OnHide',function() stop() end)
  table.insert(UISpecialFrames,'MortoizesAuctionsQueueSupplies')
 end
 self:SnapshotBags(false);f.context=context;f.message=nil;f:Show();self:RenderQueueSupplies()
end
function A:QueueSupplyEvent(event)
 local f=self.queueSupplies
 if event=='MERCHANT_SHOW' or event=='MERCHANT_CLOSED' then self.supplyMerchant=event=='MERCHANT_SHOW' end
 if event=='BANKFRAME_CLOSED' or event=='MERCHANT_CLOSED' or event=='AUCTION_HOUSE_CLOSED' then
  local context=event=='BANKFRAME_CLOSED' and 'bank' or event=='MERCHANT_CLOSED' and 'vendor' or 'ah'
  if operation and operation.kind==context then stop() end
  if f and f.context==context then f:Hide() end
 elseif event=='MERCHANT_SHOW' or event=='BANKFRAME_OPENED' or event=='AUCTION_HOUSE_SHOW' then
  local context=event=='MERCHANT_SHOW' and 'vendor' or event=='BANKFRAME_OPENED' and 'bank' or 'ah'
  local setting=({vendor='showVendorSupplies',bank='showBankSupplies',ah='showAHSupplies'})[context]
  if self.db.settings[setting]~=false or (context=='vendor' and self.db.settings.vendorAutobuy) then
   self:SnapshotBags(false)
   local rows=self:QueueSupplyRows(self.db.settings.allQueueSupplies)
   if #rows>0 then
    if self.db.settings[setting]~=false then self:ShowQueueSupplies(context) end
    if context=='vendor' and self.db.settings.vendorAutobuy then self:StartQueueSupply('vendor',true) end
   end
  end
 end
 if f and (event=='MERCHANT_SHOW' or event=='BANKFRAME_OPENED' or event=='BAG_UPDATE' or event=='PLAYERBANKSLOTS_CHANGED' or event=='MERCHANT_UPDATE' or event=='PLAYER_MONEY' or event=='BANKFRAME_CLOSED' or event=='MERCHANT_CLOSED') then f.dirty=true end
end
