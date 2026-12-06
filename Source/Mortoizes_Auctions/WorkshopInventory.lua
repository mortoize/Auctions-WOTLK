local A=MortoizesAuctions
-- Bagnon Forever 1.1.2 has realm-local player and per-container queries.
-- Its snapshots fill gaps in the display. Purchases and casts observe Auctions / live stock.
local function bagnonStock(characters,link)
 local external={}
 for _,name in ipairs(BagnonDB:GetPlayerList()) do
  local owner=GetRealmName()..'/'..name
  local exists=characters[owner] or {}
  local r={}
  if not exists.bags then
   r.bags=0
   for bag=0,4 do r.bags=r.bags+BagnonDB:GetItemCount(link,bag,name) end
  end
  if not exists.bank then
   r.bank=BagnonDB:GetItemCount(link,-1,name)
   for bag=5,11 do r.bank=r.bank+BagnonDB:GetItemCount(link,bag,name) end
  end
  if (r.bags or 0)+(r.bank or 0)>0 then external[owner]=r end
 end
 return external
end
function A:WorkshopStock(key)
 self.workshopStockCache=self.workshopStockCache or {}
 local cached=self.workshopStockCache[key]
 if cached then return cached end
 local stock={bags=0,bank=0,all=0,owners={}}
 local own=self:Character();local realm=GetRealmName()..'/'
 local chars=self.db.characters
 local function add(owner,bags,bank,bagSource,bankSource)
  if bags+bank==0 then return end
  local r=stock.owners[owner] or {bags=0,bank=0};stock.owners[owner]=r
  if bags>0 then r.bags=bags;r.bagSource=bagSource end
  if bank>0 then r.bank=bank;r.bankSource=bankSource end
  if owner==own then stock.bags=stock.bags+bags;stock.bank=stock.bank+bags+bank end
  stock.all=stock.all+bags+bank
 end
 for owner,c in pairs(chars) do
  if owner:sub(1,#realm)==realm then add(owner,(c.bags or {})[key] or 0,(c.bank or {})[key] or 0,c.bagsAt,c.bankAt) end
 end
 local available=BagnonDB and BagnonDB.GetPlayerList and BagnonDB.GetItemCount
 if available then
  local link=self:ItemLink(key)
  if not link then return stock end
  local ok,external=pcall(bagnonStock,chars,link)
  if not ok then return stock end
  for owner,r in pairs(external) do add(owner,r.bags or 0,r.bank or 0,'Bagnon','Bagnon') end
 end
 self.workshopStockCache[key]=stock;return stock
end
