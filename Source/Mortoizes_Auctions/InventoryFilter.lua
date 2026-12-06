local A=MortoizesAuctions
-- Binding is a property of the bag instance, not just its item ID (BoE can
-- already be soulbound). Cache only until the next BAG_UPDATE event.
function A:CanAuctionBagItem(bag,slot)
 local link=GetContainerItemLink(bag,slot); if not link then return false end
 self.auctionableCache=self.auctionableCache or {}
 local key=bag..':'..slot..':'..link
 local cached=self.auctionableCache[key]; if cached~=nil then return cached end
 if not GetItemInfo(link) then return nil end
 if not self.bindingTip then self.bindingTip=CreateFrame('GameTooltip','MortoizesAuctionsBindingTip',UIParent,'GameTooltipTemplate') end
 local tip=self.bindingTip; tip:SetOwner(UIParent,'ANCHOR_NONE'); tip:ClearLines(); tip:SetBagItem(bag,slot)
 local count=tip:NumLines(); if not count or count==0 then tip:Hide(); return nil end
 local allowed=true
 for i=2,count do
  local left=_G['MortoizesAuctionsBindingTipTextLeft'..i]; local right=_G['MortoizesAuctionsBindingTipTextRight'..i]
  for _,region in ipairs({left or false,right or false}) do
   local text=region and region:GetText()
   if text and ((ITEM_SOULBOUND and text==ITEM_SOULBOUND) or (ITEM_BIND_ON_PICKUP and text==ITEM_BIND_ON_PICKUP) or (ITEM_BIND_QUEST and text==ITEM_BIND_QUEST) or (ITEM_BIND_TO_ACCOUNT and text==ITEM_BIND_TO_ACCOUNT) or (ITEM_BNETACCOUNTBOUND and text==ITEM_BNETACCOUNTBOUND)) then allowed=false end
  end
 end
 tip:Hide(); self.auctionableCache[key]=allowed; return allowed
end

-- AH "usable" includes recipe books the character has already learned.
-- Read the client-localized native tooltip for books outside the route catalog as well.
local tooltipSides={'Left','Right'}
function A:BrowseRecipeKnown(row)
 if not self.bookSpells then
  self.bookSpells={}
  for spell,book in pairs(self.routeBooks) do self.bookSpells[book[1]]=spell end
  for spell,books in pairs(self.boundRouteBooks) do
   for _,id in ipairs(books) do self.bookSpells[id]=spell end
  end
 end
 local spell=self.bookSpells[tonumber(row.key:match('^%d+'))]
 if spell and IsSpellKnown and IsSpellKnown(spell) then return true end
 if not self.recipeKnownTip then self.recipeKnownTip=CreateFrame('GameTooltip','MortoizesAuctionsRecipeKnownTip',UIParent,'GameTooltipTemplate') end
 local tip=self.recipeKnownTip
 local link=row.link and (row.link:match('|H(item:[^|]+)|h') or row.link:match('^(item:[%d:%-]+)$'))
 if not link then return nil end
 tip:SetOwner(UIParent,'ANCHOR_NONE');tip:ClearLines();tip:SetHyperlink(link)
 local known
 for i=2,(tip:NumLines() or 0) do
  for _,side in ipairs(tooltipSides) do
   local region=_G['MortoizesAuctionsRecipeKnownTipText'..side..i]
   local text=region and region:GetText()
   if text and text~='' then
    text=text:gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r','')
    if text==(ITEM_SPELL_KNOWN or 'Already known') then tip:Hide();return true end
    if text~=RETRIEVING_ITEM_INFO then known=false end
   end
  end
 end
 tip:Hide()
 if known==nil and spell and self:OwnRecipes()[spell] then return true end
 return known
end
function A:BrowseSkillsChanged()
 local p=self.panels and self.panels.Buy
 if self.ah and p and p.applied and p.applied.usable then self:InvalidateBrowser(true) end
end
