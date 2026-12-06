local A=MortoizesAuctions
function A:DefaultDERule()
 return {name=self:L('Low-level greens','Alacsony szintű zöldek'),enabled=true,priority=0,
  qualities={[2]=true},minLevel=1,maxLevel=200,kind='any',binding='any',bags=true,bank=false,keep=0,always={}}
end
local function config()
 local char=A.db.characters[A:Character()]
 if not char then A:SnapshotBags(false);char=A.db.characters[A:Character()] end
 if not char then return end
 if not char.disenchant then
  char.disenchant={enabled=false,autoLoot=true,protectSets=true,never={},rules={A:DefaultDERule()}}
 end
 return char.disenchant
end
function A:DEConfig() return config() end
function A:DECapability()
 local rank=0
 if GetNumSkillLines and GetSkillLineInfo then
  for i=1,GetNumSkillLines() do
   local name,header,_,value=GetSkillLineInfo(i)
   if not header and self:NativeProfessionName(name)=='Enchanting' then rank=tonumber(value) or 0 end
  end
 end
 local spell=GetSpellInfo and GetSpellInfo(13262)
 local known=IsSpellKnown and IsSpellKnown(13262)
 if not IsSpellKnown and spell and GetSpellName then
  for i=1,1024 do local name=GetSpellName(i,BOOKTYPE_SPELL or 'spell');if not name then break end;if name==spell then known=true;break end end
 end
 return rank,known and spell or nil
end
function A:BuildDEIndex()
 if self.deIndex or self.jobs.deIndex then return end
 self:Job('deIndex',function()
  local index={};local work=0;local clock=debugprofilestop or function() return GetTime()*1000 end;local start=clock()
  for _,group in ipairs(A.disenchantData.groups) do
   for part in group[3]:gmatch('[^,]+') do
    local first,last=part:match('^(%d+)%-(%d+)$');first=tonumber(first or part);last=tonumber(last) or first
    for id=first,last do
     index[id]=group;work=work+1
     if work%128==0 and (work%4096==0 or clock()-start>=A.db.settings.budget*.6) then A:Yield();start=clock() end
    end
   end
  end
  A.deIndex=index;A:RequestDERefresh()
 end)
end
function A:DEQueueReservations()
 local char=self.db.characters[self:Character()] or {};local queue={}
 for _,entries in pairs(char.craftQueues or {}) do for _,entry in ipairs(entries) do queue[#queue+1]=entry end end
 if #queue==0 then return {} end
 local entries=self:PlanQueueMaterials(queue,self:OwnRecipes(),self:QueueStock(char),self.db.settings.queueComponents~=false)
 if not entries then return nil end
 local reserved={};for _,entry in ipairs(entries) do reserved[entry.key]=(reserved[entry.key] or 0)+entry.quantity end
 return reserved
end
local weaponSlots={INVTYPE_WEAPON=true,INVTYPE_2HWEAPON=true,INVTYPE_WEAPONMAINHAND=true,INVTYPE_WEAPONOFFHAND=true,INVTYPE_RANGED=true,INVTYPE_RANGEDRIGHT=true,INVTYPE_THROWN=true}
local function setItems()
 local out={}
 if GetNumEquipmentSets and GetEquipmentSetInfo and GetEquipmentSetItemIDs then
  for i=1,GetNumEquipmentSets() do
   local name=GetEquipmentSetInfo(i)
   if name then for _,id in pairs(GetEquipmentSetItemIDs(name) or {}) do if id and id>0 then out[id]=true end end end
  end
 end
 return out
end
function A:DERow(bag,slot)
 local link=GetContainerItemLink(bag,slot);local key=self:Key(link)
 if not key then return end
 local _,count,locked=GetContainerItemInfo(bag,slot)
 local name,_,quality,level,_,_,_,_,equip=GetItemInfo(link)
 local id=tonumber(key:match('^%d+'));local data=self.deIndex and self.deIndex[id]
 return {bag=bag,slot=slot,link=link,key=key,id=id,name=name or link,count=count or 0,locked=locked,
  quality=quality,level=level,kind=weaponSlots[equip] and 'weapon' or 'armor',data=data,bank=bag==-1 or bag>=5}
end
function A:DEEvaluate()
 local cfg=config();local rank,spell=self:DECapability()
 local out={rows={},candidates={},bank={},rank=rank,spell=spell}
 if not cfg then return out end
 if not self.deIndex then self:BuildDEIndex();out.reason=self:L('Preparing disenchant reference…','Bontási referencia előkészítése…');return out end
 local reserved=self:DEQueueReservations()
 local protected=cfg.protectSets and setItems() or {}
 local rules={}
 for i,rule in ipairs(cfg.rules) do if rule.enabled then rules[#rules+1]={rule=rule,index=i} end end
 table.sort(rules,function(a,b) if a.rule.priority==b.rule.priority then return a.index<b.index end;return a.rule.priority>b.rule.priority end)
 local total,used,observed={},{},{}
 local bags={0,1,2,3,4}
 if self.bankOpen then bags[#bags+1]=-1;for i=5,11 do bags[#bags+1]=i end end
 for _,bag in ipairs(bags) do for slot=1,GetContainerNumSlots(bag) do
  local row=self:DERow(bag,slot)
  if row and spell and row.quality and row.quality>=2 and row.quality<=4 and row.level and row.data and row.data[1]<=rank then
   observed[#observed+1]=row;total[row.key]=(total[row.key] or 0)+row.count
  end
 end end
 for _,row in ipairs(observed) do
  local why,chosen
  if not cfg.enabled then why=self:L('Helper disabled','Segéd kikapcsolva')
  elseif not spell then why=self:L('Disenchant not learned','A Disenchant nincs megtanulva')
  elseif not reserved then why=self:L('Craft queue cannot be verified','A gyártósor nem ellenőrizhető')
  elseif not row.name or not row.level or not row.data then why=self:L('Eligibility unknown','Bontási jogosultság ismeretlen')
  elseif row.data[1]>rank then why=self:L('Enchanting skill too low','Kevés az Enchanting skill')
  elseif row.locked then why=self:L('Item locked','Zárolt tárgy')
  elseif cfg.never[row.key] or cfg.never[tostring(row.id)] then why=self:L('Never list','Soha lista')
  elseif protected[row.id] then why=self:L('Equipment set','Felszerelésszett')
  else
   for _,entry in ipairs(rules) do
    local rule=entry.rule
    local source=row.bank and rule.bank or not row.bank and rule.bags
    local always=(rule.always or {})[row.key] or (rule.always or {})[tostring(row.id)]
    if source and (always or ((rule.qualities or {})[row.quality] and row.level>=rule.minLevel and row.level<=rule.maxLevel and (rule.kind=='any' or row.kind==rule.kind))) then
     local binding=true
     if rule.binding~='any' then
      local tradable=self:CanAuctionBagItem(row.bag,row.slot)
      binding=tradable~=nil and ((rule.binding=='unbound' and tradable) or (rule.binding=='bound' and not tradable))
     end
     if binding then chosen=rule;break end
    end
   end
   if not chosen then why=self:L('No matching rule','Nincs illeszkedő szabály')
   elseif (used[row.key] or 0)+1>math.max(0,(total[row.key] or 0)-math.max(chosen.keep or 0,(reserved or {})[row.key] or 0)) then why=self:L('Kept / reserved for crafting','Megtartott / gyártáshoz foglalt') end
  end
  row.reason=why;row.rule=chosen and chosen.name
  if not why then
   used[row.key]=(used[row.key] or 0)+1
   out.rows[#out.rows+1]=row
   local target=row.bank and out.bank or out.candidates;target[#target+1]=row
  end
 end
 if not cfg.enabled then out.reason=self:L('Enable the helper to select items.','A kijelöléshez engedélyezd a segédet.')
 elseif not spell then out.reason=self:L('Disenchant is not learned on this character.','Ez a karakter nem ismeri a Disenchant képességet.')
 elseif not reserved then out.reason=self:L('Craft queue cannot be verified. Refresh your professions.','A gyártósor nem ellenőrizhető. Frissítsd a szakmáidat.')
 elseif #rules==0 then out.reason=self:L('No active rule. Open Rules to add or enable one.','Nincs aktív szabály. A Szabályok alatt hozz létre vagy engedélyezz egyet.')
 elseif #out.rows==0 then out.reason=self:L('No disenchantable item meets your rules and protections.','Nincs a szabályoknak és védelmeknek megfelelő bontható tárgy.') end
 return out
end
function A:RequestDERefresh()
 self.deRefreshAt=GetTime()+.15
 if self.deDriver then self.deDriver:Show() end
end
function A:DEInvalidateAction()
 self.dePrepared=nil
 local button=self.disenchantWindow and self.disenchantWindow.cast
 if button and not (InCombatLockdown and InCombatLockdown()) then
  button:SetAttribute('type',nil);button:SetAttribute('spell',nil);button:SetAttribute('target-bag',nil);button:SetAttribute('target-slot',nil)
 end
end
function A:DEBlockReason(row)
 if InCombatLockdown and InCombatLockdown() then return self:L('Paused in combat','Harc közben szünetel') end
 if self.dePending then return self:L('Waiting for this disenchant and its loot.','A folyamatban lévő bontásra és lootjára vár.') end
 if not row then return self:L('No eligible item selected.','Nincs megfelelő kijelölt tárgy.') end
 if row.bank then return self:L('Prepare the bank item into bags first.','Előbb készítsd a banki tárgyat a táskába.') end
 if self.trade then return self:L('Finish the auction transaction first.','Előbb fejezd be az aukciós műveletet.') end
 local craft=self.ActiveCraftQueue and self:ActiveCraftQueue()
 if craft and (craft.cast or craft.armed) then return self:L('Pause the craft queue before disenchanting.','Bontás előtt szüneteltesd a gyártósort.') end
 if self.QueueSupplyBusy and self:QueueSupplyBusy() then return self:L('Waiting for the inventory transfer.','A készletmozgatás befejezésére vár.') end
 if GetCursorInfo and GetCursorInfo() then return self:L('Clear the item from your cursor first.','Előbb tedd le a kurzoron lévő tárgyat.') end
 if (UnitCastingInfo and UnitCastingInfo('player')) or (UnitChannelInfo and UnitChannelInfo('player')) or (SpellIsTargeting and SpellIsTargeting()) then return self:L('Finish the current spell first.','Előbb fejezd be az aktuális varázslatot.') end
end
function A:DEPrepareAction(row,spell)
 if InCombatLockdown and InCombatLockdown() then return end
 self:DEInvalidateAction()
 local button=self.disenchantWindow and self.disenchantWindow.cast
 if not button or self:DEBlockReason(row) then return end
 self.dePrepared={row=row,spell=spell}
 button:SetAttribute('unit','none');button:SetAttribute('spell',spell)
 button:SetAttribute('target-bag',row.bag);button:SetAttribute('target-slot',row.slot);button:SetAttribute('type','spell')
end
local function sameSlot(a,b)
 return a and b and a.bag==b.bag and a.slot==b.slot and a.link==b.link and a.count==b.count
end
function A:DEPreClick(button,mouseButton,down)
 if down then return end
 if InCombatLockdown and InCombatLockdown() then return end
 local prepared=self.dePrepared
 local blocked=self:DEBlockReason(self.deSelected)
 if mouseButton and mouseButton~='LeftButton' then blocked=self:L('Use the left mouse button.','A bal egérgombot használd.') end
 if blocked then self:DEInvalidateAction();self.deMessage=blocked;self:RequestDERefresh();return end
 self.auctionableCache=nil
 local displayed=self.deSelected;local current=self:DEEvaluate();local row
 for _,candidate in ipairs(current.candidates) do
  if sameSlot(displayed,candidate) and prepared and sameSlot(prepared.row,candidate) and prepared.spell==current.spell then row=candidate;break end
 end
 if not row then self:DEInvalidateAction();self.deMessage=self:L('The selected item changed. Review the refreshed selection.','A kijelölt tárgy változott. Ellenőrizd a friss kijelölést.');self:RequestDERefresh();return end
 self.deMessage=nil
 self.dePending={row=row,spell=current.spell,started=GetTime(),loot={}}
end
function A:DEPostClick()
 -- The inherited secure OnClick has now used the prepared spell and slot.
 self:DEInvalidateAction();self:RequestDERefresh()
end
function A:DEPendingTick()
 local pending=self.dePending
 if pending and not pending.sent and not pending.succeeded and GetTime()-pending.started>=1.5
  and not (UnitCastingInfo and UnitCastingInfo('player')) and not (UnitChannelInfo and UnitChannelInfo('player')) then
  self.dePending=nil;self:DEInvalidateAction()
  self.deMessage=self:L('The spell did not start. Check the game error, then click again.','A varázslat nem indult el. Ellenőrizd a játék hibaüzenetét, majd kattints újra.')
  self:RequestDERefresh()
 end
end
function A:DEBankWithdraw()
 if not self.bankOpen or self.dePending or (InCombatLockdown and InCombatLockdown()) then return end
 self.auctionableCache=nil
 local state=self:DEEvaluate();local row
 for _,candidate in ipairs(state.bank) do
  local selected=self.deSelected
  if selected and candidate.bag==selected.bag and candidate.slot==selected.slot and candidate.link==selected.link then row=candidate;break end
 end
 row=row or state.bank[1]
 if not row or not self.MoveQueueBankRow then return end
 local char=self.db.characters[self:Character()] or {}
 return self:MoveQueueBankRow({key=row.key,missing=1,bags=(char.bags or {})[row.key] or 0,
  sourceBag=row.bag,sourceSlot=row.slot,sourceLink=row.link},function() A:RequestDERefresh() end)
end
function A:DECollectLoot()
 local pending=self.dePending
 if not pending or not pending.succeeded or not pending.lootOpened or pending.lootClosed then return end
 local row=pending.row
 local link=GetContainerItemLink(row.bag,row.slot);local _,count=GetContainerItemInfo(row.bag,row.slot)
 if self:Key(link)==row.key and (count or 0)>=row.count then return end
 local allowed={};for _,entry in ipairs(self.disenchantData.loot[row.data[2]] or {}) do allowed[tostring(entry[1])]=true end
 local known=true
 for i=1,GetNumLootItems() do
  local key=self:Key(GetLootSlotLink(i));local _,_,n=GetLootSlotInfo(i)
  if key then pending.loot[key]=n or 1;if not allowed[key] then known=false end else known=false end
 end
 if known and config().autoLoot then for i=GetNumLootItems(),1,-1 do LootSlot(i) end end
end
function A:DEFinishLoot()
 local pending=self.dePending
 if not pending or not pending.succeeded or not pending.lootClosed then return end
 local link=GetContainerItemLink(pending.row.bag,pending.row.slot)
 local _,count=GetContainerItemInfo(pending.row.bag,pending.row.slot)
 if self:Key(link)~=pending.row.key or (count or 0)<pending.row.count then
  local cfg=config();cfg.log=cfg.log or {};cfg.log[#cfg.log+1]={key=pending.row.key,at=self:Now(),loot=pending.loot}
  if #cfg.log>100 then table.remove(cfg.log,1) end
  self.dePending=nil;self.deAdvanceAfter=pending.row;self.deSelected=nil;self.deMessage=nil;self:DEInvalidateAction();self:RequestDERefresh()
 end
end
function A:DEEvent(event,unit,spell,rank,lineID,spellID)
 local pending=self.dePending
 local own=pending and unit=='player' and spell==pending.spell and (not tonumber(spellID) or tonumber(spellID)<=0 or tonumber(spellID)==13262)
 if own and event~='UNIT_SPELLCAST_START' and pending.lineID and tonumber(lineID) and tonumber(lineID)>0 and tonumber(lineID)~=pending.lineID then own=false end
 if event=='PLAYER_REGEN_DISABLED' then self:DEInvalidateAction()
 elseif event=='UNIT_SPELLCAST_START' or event=='UNIT_SPELLCAST_SENT' then
  if own then pending.sent=true;if event=='UNIT_SPELLCAST_START' and tonumber(lineID) and tonumber(lineID)>0 then pending.lineID=tonumber(lineID) end end
 elseif event=='UNIT_SPELLCAST_SUCCEEDED' then
  if own then pending.succeeded=true;self:DEInvalidateAction() end
 elseif event=='UNIT_SPELLCAST_FAILED' or event=='UNIT_SPELLCAST_INTERRUPTED' then
  if own then self.dePending=nil;self:DEInvalidateAction();self.deMessage=self:L('Disenchant stopped. Click to retry.','A bontás leállt. Újrapróbáláshoz kattints.') end
 elseif event=='UI_ERROR_MESSAGE' and pending then
  self.deMessage=type(unit)=='string' and unit or type(spell)=='string' and spell or nil
  if not pending.succeeded then self.dePending=nil;self:DEInvalidateAction() end
 elseif event=='LOOT_OPENED' and pending then
  pending.lootOpened=true
 elseif event=='LOOT_CLOSED' and pending and pending.lootOpened then
  pending.lootClosed=true
 end
 if event=='LOOT_OPENED' or event=='BAG_UPDATE' or event=='UNIT_SPELLCAST_SUCCEEDED' then self:DECollectLoot() end
 self:DEFinishLoot()
 if event=='BAG_UPDATE' or event=='ITEM_LOCK_CHANGED' or event=='PLAYERBANKSLOTS_CHANGED' or event=='BANKFRAME_OPENED' or event=='BANKFRAME_CLOSED' or event=='SPELLS_CHANGED' or event=='CHAT_MSG_SKILL' or event=='LOOT_CLOSED' or event:find('UNIT_SPELLCAST_',1,true) or event=='PLAYER_REGEN_ENABLED' or event=='UI_ERROR_MESSAGE' then
  self.auctionableCache=nil;self:RequestDERefresh()
 end
end

