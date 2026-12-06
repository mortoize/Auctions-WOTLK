local A=MortoizesAuctions
A.statChoices={
 {'','Any stat','Bármely stat'},
 {'ITEM_MOD_DEFENSE_SKILL_RATING_SHORT','Defense rating','Védelem (def)'},
 {'ITEM_MOD_STAMINA_SHORT','Stamina','Állóképesség'}, {'ITEM_MOD_STRENGTH_SHORT','Strength','Erő'},
 {'ITEM_MOD_AGILITY_SHORT','Agility','Ügyesség'}, {'ITEM_MOD_INTELLECT_SHORT','Intellect','Intelligencia'},
 {'ITEM_MOD_SPIRIT_SHORT','Spirit','Lélek'}, {'ITEM_MOD_DODGE_RATING_SHORT','Dodge rating','Kitérés'},
 {'ITEM_MOD_PARRY_RATING_SHORT','Parry rating','Hárítás'}, {'ITEM_MOD_BLOCK_RATING_SHORT','Block rating','Blokkolás'},
 {'ITEM_MOD_BLOCK_VALUE_SHORT','Block value','Blokkolási érték'}, {'ITEM_MOD_HIT_RATING_SHORT','Hit rating','Találat'},
 {'ITEM_MOD_CRIT_RATING_SHORT','Critical strike rating','Kritikus találat'}, {'ITEM_MOD_HASTE_RATING_SHORT','Haste rating','Gyorsaság'},
 {'ITEM_MOD_EXPERTISE_RATING_SHORT','Expertise rating','Szakértelem'}, {'ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT','Armor penetration','Páncélátütés'},
 {'ITEM_MOD_ATTACK_POWER_SHORT','Attack power','Támadóerő'}, {'ITEM_MOD_SPELL_POWER_SHORT','Spell power','Varázserő'},
 {'ITEM_MOD_MANA_REGENERATION_SHORT','Mana / 5 sec','Mana / 5 mp'}, {'ITEM_MOD_RESILIENCE_RATING_SHORT','Resilience','Ellenállóképesség'},
}
local categoryHU={Weapon='Fegyver',Armor='Páncél',Container='Tároló',Consumable='Fogyóeszköz',Glyph='Glifa',['Trade Goods']='Alapanyagok',Projectile='Lőszer',Quiver='Tegez',Recipe='Recept',Gem='Drágakő',Miscellaneous='Egyéb',Quest='Küldetés',Cloth='Szövet',Leather='Bőr',Mail='Lánc',Plate='Lemez',Shield='Pajzs',Shields='Pajzsok',Head='Fej',Neck='Nyak',Shoulder='Váll',Back='Hát',Chest='Mellkas',Wrist='Csukló',Hands='Kéz',Waist='Derék',Legs='Láb',Feet='Lábfej',Finger='Gyűrű',Trinket='Ékszer',Red='Piros',Blue='Kék',Yellow='Sárga',Purple='Lila',Green='Zöld',Orange='Narancs',Meta='Meta',Simple='Egyszerű',Prismatic='Prizmatikus',Other='Egyéb',Bag='Táska',Parts='Alkatrészek',Devices='Eszközök',Explosives='Robbanóanyagok',Jewelcrafting='Ékszerészet',Metal='Fém',['Metal & Stone']='Fém és kő',Herb='Gyógynövény',Enchanting='Bűvölés',Materials='Anyagok',Cooking='Főzés',Alchemy='Alkímia',Blacksmithing='Kovácsolás',Engineering='Mérnökség',Tailoring='Szabóság',Leatherworking='Bőrművesség',Book='Könyv',Potion='Ital',Elixir='Elixír',Flask='Flaska',['Food & Drink']='Étel és ital',Scroll='Tekercs',Bandage='Kötszer',Mount='Hátas',Pet='Kisállat',Reagent='Reagens',Junk='Ócskaság'}
function A:CategoryLabel(name)
 return name
end
function A:Categories()
 local out={{name=self:L('All categories','Minden kategória'),depth=0}}
 local p=self.panels and self.panels.Buy
 local expandedClass=p and p.expandedClass; local expandedSubclass=p and p.expandedSubclass
 for class,name in ipairs({GetAuctionItemClasses()}) do
  out[#out+1]={name=self:CategoryLabel(name),class=class,depth=0,expandable=true,expanded=expandedClass==class}
  if expandedClass==class then
   for sub,subname in ipairs({GetAuctionItemSubClasses(class)}) do
    local types={GetAuctionInvTypes(class,sub)}; local children=false
    for i=2,#types,2 do if types[i] then children=true; break end end
    out[#out+1]={name=self:CategoryLabel(subname),class=class,subclass=sub,depth=1,expandable=children,expanded=expandedSubclass==sub}
    if expandedSubclass==sub then
     -- Original 3.3.5 returns pairs: inventory token, display flag. Query uses PAIR INDEX.
     for i=1,#types,2 do if types[i+1] then out[#out+1]={name=self:CategoryLabel(_G[types[i]] or types[i]),class=class,subclass=sub,invType=(i+1)/2,slot=types[i],depth=2} end end
    end
   end
  end
 end
 return out
end
function A:InvalidateBrowser(keepVisible)
 self.browserRevision=(self.browserRevision or 0)+1; self.browserRetry=nil; self.browserAttempts=0
 self.jobs.browser=nil;self.jobs.browserSort=nil;self.browserPrepared=nil;self.browserSortProgress=nil
 if not keepVisible then
  self.browserView=nil
  if self.panels and self.panels.Buy then self.panels.Buy.drawnView=nil end
 end
 self.selected=nil;self:Dirty()
end
function A:BrowserMetadata(row,cache,needStats)
 if cache[row.key] then return cache[row.key] end
 local name,_,quality,itemLevel,requiredLevel,class,subclass,maxStack,slot=GetItemInfo(row.link)
 if not name then return nil end
 local stats=needStats~=false and GetItemStats and GetItemStats(row.link) or nil
 local info={quality=quality,itemLevel=itemLevel,requiredLevel=requiredLevel,class=class,subclass=subclass,maxStack=maxStack,slot=slot,stats=stats}
 cache[row.key]=info; return info
end
function A:MatchesBrowse(row,f,info)
 if f.key and row.key~=f.key then return false end
 if f.exactName and f.name~='' and row.name:lower()~=f.name:lower() then return false end
 if f.quality and row.quality~=f.quality then return false end
 if f.buyOnly and row.buyout<=0 then return false end
 if f.noOwn and (row.owner==UnitName('player') or self.db.characters[GetRealmName()..'/'..row.owner]) then return false end
 if f.seller and f.seller~='' and not row.owner:lower():find(f.seller:lower(),1,true) then return false end
 if f.stackMin and row.count<f.stackMin or f.stackMax and row.count>f.stackMax then return false end
 if f.stackMode=='single' and row.count~=1 then return false end
 if f.unitMax and (row.buyout<=0 or row.buyout/row.count>f.unitMax) then return false end
 if f.stackPriceMax and (row.buyout<=0 or row.buyout>f.stackPriceMax) then return false end
 if f.referenceMax then
  if row.buyout<=0 then return false end
  if not row.reference then return false end
  if row.buyout/row.count/row.reference*100>f.referenceMax then return false end
 end
 local need=f.classLabel or f.subclassLabel or f.itemMin or f.itemMax or f.reqMin or f.reqMax or f.slot or f.stackMode=='full' or (f.stat1 and f.stat1~='') or (f.stat2 and f.stat2~='')
 if need and not info then return nil end
 if info then
  if f.classLabel and info.class~=f.classLabel or f.subclassLabel and info.subclass~=f.subclassLabel then return false end
  if f.slot and info.slot~=f.slot then return false end
  if f.itemMin and (not info.itemLevel or info.itemLevel<f.itemMin) or f.itemMax and (not info.itemLevel or info.itemLevel>f.itemMax) then return false end
  if f.reqMin and (not info.requiredLevel or info.requiredLevel<f.reqMin) or f.reqMax and (not info.requiredLevel or info.requiredLevel>f.reqMax) then return false end
  if f.stackMode=='full' and row.count~=info.maxStack then return false end
  for i=1,2 do local stat=f['stat'..i]
   if stat and stat~='' then
    if not info.stats then return nil end
    if (info.stats[stat] or 0)<(f['statMin'..i] or 1) then return false end
   end
  end
 end
 return true
end
local function cheaperOffer(row,current)
 local buy=row.buyout>0;local otherBuy=current.buyout>0
 if buy~=otherBuy then return buy end
 local price=buy and row.buyout or row.nextBid
 local otherPrice=otherBuy and current.buyout or current.nextBid
 local left,right=price*current.count,otherPrice*row.count
 if left~=right then return left<right end
 return price<otherPrice
end

function A:SortBrowseBy(field)
 local p=self.panels.Buy
 if p.sortField==field then p.sortDescending=not p.sortDescending else p.sortField=field;p.sortDescending=false end
 self.jobs.browserSort=nil;self.browserSortProgress=nil
 self:GetBrowserView()
 self:Dirty()
end

function A:SortBrowseView(data)
 local p=self.panels.Buy
 local field=p.sortField or 'unit';local descending=p.sortDescending==true
 self.browserSortProgress=0
 local visible=self.browserView
 local reverse=visible and visible.token==data.token and visible.field==field and visible.descending~=descending
 self:SortRows(reverse and visible.rows or data.rows,field,descending,function(rows)
  self.browserSortProgress=nil
  if data~=self.browserPrepared or field~=p.sortField or descending~=(p.sortDescending==true) then return end
  self.browserView={rows=rows,minima=data.minima,scanned=data.scanned,unknown=data.unknown,token=data.token,
   field=field,descending=descending,basis=data.basis}
  if data.unknown>0 and not data.retryScheduled and (self.browserAttempts or 0)<5 then
   data.retryScheduled=true;self.browserRetry=GetTime()+1
  end
  if data.best and self.selectedView=='Buy' and self.selected and data.best[self.selected.key]~=self.selected then self.selected=nil end
  if self.view=='Buy' then self.drawAt=nil end
  self:Dirty()
 end,'browserSort',function(fraction) self.browserSortProgress=fraction;self:Dirty() end,reverse)
end

local emptyView={rows={},unknown=0,scanned=0,minima={}}
function A:GetBrowserView()
 local p=self.panels.Buy; local source=self.scan and not self.scan.query.private and not self.scan.query.full and not self.scan.query.find and self.scan.rows or self.results or {}
 local token=tostring(source)..':'..#source..':'..(self.browserRevision or 0)
 if self.browserView and self.browserView.token==token and self.browserView.field==p.sortField
  and self.browserView.descending==(p.sortDescending==true) then return self.browserView end
 if not self.jobs.browser and not self.jobs.browserSort then
  if self.browserPrepared and self.browserPrepared.token==token then
   self:SortBrowseView(self.browserPrepared)
   return self.browserView or emptyView
  end
  local revision=self.browserRevision or 0; local filter=self:Copy(p.applied or {}); local count=#source
  local ratioMode=p.ratioMode or 'average'
  self:Job('browser',function()
   local result={rows={},unknown=0,scanned=count,token=token,minima={},basis=ratioMode,best=filter.cheapestOnly and {} or nil}; local cache,refs={},{}
   local clock=debugprofilestop
   local started=clock and clock() or 0
   local function checkpoint(i)
    if i%512==0 or (clock and clock()-started>=A.db.settings.budget*.75) then
     A:Yield();started=clock and clock() or 0
    end
   end
   local needStats=(filter.stats and #filter.stats>0) or (filter.preset and filter.preset~='')
     or (filter.stat1 and filter.stat1~='') or (filter.stat2 and filter.stat2~='')
   for i=1,count do local row=source[i]
    if row and row.buyout>0 then result.minima[row.key]=math.min(result.minima[row.key] or math.huge,row.buyout/row.count) end
    if i%64==0 then checkpoint(i) end
   end
   local positions={}
   for i=1,count do local row=source[i]
    if row then
     local info=A:BrowserMetadata(row,cache,not not needStats); row.itemLevel=info and info.itemLevel; row.requiredLevel=info and info.requiredLevel
     local prior=row.browseHistory or refs[row.key]
     if not prior then prior=A:BrowseHistory(row.key);refs[row.key]=prior end
     row.ratioBasis=ratioMode
     row.referenceDays=prior[ratioMode..'Days']
     if ratioMode=='current' then row.reference=result.minima[row.key] else row.reference=prior[ratioMode] end
     row.ratio=row.buyout>0 and row.reference and row.reference>0 and row.buyout/row.count/row.reference*100 or nil
     row.nextBid=math.max(row.minBid,row.bid+(row.bid>0 and row.increment or 0))
     local match=A:MatchesBrowse(row,filter,info)
     if match then
      if result.best then
       local best=result.best[row.key]
       if not best then positions[row.key]=#result.rows+1 end
       if not best or cheaperOffer(row,best) then result.best[row.key]=row;result.rows[positions[row.key]]=row end
      else result.rows[#result.rows+1]=row end
     elseif match==nil then result.unknown=result.unknown+1 end
    end
    if i%8==0 then checkpoint(i) end
   end
   if revision~=(A.browserRevision or 0) then return end
   A.browserPrepared=result
   A:SortBrowseView(result)
  end)
 end
 return self.browserView or emptyView
end
function A:BrowserTick()
 if self.browserRetry and not self.jobs.browser and not self.jobs.browserSort and GetTime()>=self.browserRetry then
  self.browserRetry=nil; self.browserAttempts=(self.browserAttempts or 0)+1; self.browserRevision=(self.browserRevision or 0)+1; self:Dirty()
 end
end
function A:BrowseBasisLabel(basis)
 if basis=='current' then return self:L('Current minimum','Aktuális minimum') end
 if basis=='history' then return self:L('Historical median','Történeti medián') end
 return self:L('Historical average','Történeti átlag')
end
function A:ComparisonText(row)
 if not row then return self:L('Select an offer.','Jelölj ki egy ajánlatot.') end
 local text=(row.link or row.name)..' ×'..row.count
 if row.buyout<=0 then return text..'\n'..self:L('Bid only','Csak licit') end
 text=text..'\n'..self:L('Pay: ','Fizetendő: ')..self:Money(row.buyout)
 if not row.ratio then return text..'\n'..self:L('No earlier price for this comparison.','Ehhez az összevetéshez még nincs korábbi ár.') end
 local label=self:BrowseBasisLabel(row.ratioBasis)
 local days=row.referenceDays and ' ('..row.referenceDays..self:L('d)',' nap)') or ''
 return text..'\n'..label..days..'  '..self:Money(row.reference)..string.format('  (%+.1f%%)',row.ratio-100)
end

-- Original 3.3.5 auction subclass order; the same mapping is used by GearLens LiveItems.
local weaponKinds={0,1,2,3,4,5,6,7,8,10,13,14,15,16,18,19,20}
local armorKinds={0,1,2,3,4,6,7,8,9,10}
local weaponSlots={INVTYPE_WEAPON=true,INVTYPE_WEAPONMAINHAND=true,INVTYPE_WEAPONOFFHAND=true,INVTYPE_2HWEAPON=true,INVTYPE_RANGED=true,INVTYPE_RANGEDRIGHT=true,INVTYPE_THROWN=true}
function A:EquipmentAllowed(info,class,profile,own)
 if not info or not class or not self.classWeapons[class] then return nil end
 if own and info.requiredLevel and UnitLevel and info.requiredLevel>UnitLevel('player') then return false end
 local slot=info.slot
 if not slot then return nil end
 if slot=='' then if profile then return false else return true end end
 local weapon=weaponSlots[slot]
 local kinds=weapon and weaponKinds or armorKinds
 local sub
 for i,label in ipairs({GetAuctionItemSubClasses(weapon and 1 or 2)}) do if label==info.subclass then sub=kinds[i]; break end end
 if slot=='INVTYPE_SHIELD' then sub=6 elseif slot=='INVTYPE_HOLDABLE' then sub=0 end
 if sub==nil then return nil end
 if weapon then
  local allowed=false; for _,id in ipairs(self.classWeapons[class]) do if id==sub then allowed=true; break end end
  if not allowed then return false end
  local ranged=slot=='INVTYPE_RANGED' or slot=='INVTYPE_RANGEDRIGHT' or slot=='INVTYPE_THROWN'
  if profile and not ranged then
   local rule=profile.weaponRule
   if rule=='daggers' and sub~=15 then return false end
   if (rule=='twohand' or rule=='feral') and slot~='INVTYPE_2HWEAPON' then return false end
   if rule=='shield' and slot=='INVTYPE_2HWEAPON' then return false end
  end
 elseif sub>=1 and sub<=4 then
  local limit=self.classArmor[class]
  if own and UnitLevel and UnitLevel('player')<40 and (limit==3 or limit==4) then limit=limit-1 end
  if sub>limit then return false end
 elseif sub==6 then
  if class~='WARRIOR' and class~='PALADIN' and class~='SHAMAN' then return false end
 elseif sub==7 and class~='PALADIN' then return false
 elseif sub==8 and class~='DRUID' then return false
 elseif sub==9 and class~='SHAMAN' then return false
 elseif sub==10 and class~='DEATHKNIGHT' then return false end
 return true
end
