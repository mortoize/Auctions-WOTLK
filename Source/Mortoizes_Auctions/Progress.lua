local A=MortoizesAuctions
function A:ProgressState()
 local s=self.scan; local c=self.commitProgress
 local q=self.procurement
 if q then
  local total=q.buying and #q.rows or #q.entries; local done=math.max(0,q.index-1)
  if q.buying and self.readyBuy and self.readyBuy.procurement==q and not self.trade and not self.scan then return total>0 and done/total or 0,self:L('Click Buy stack: ','Kattints a Stack megvétele gombra: ')..(self.readyBuy.row.name or '')..' ×'..self.readyBuy.row.count..' | '..self:Money(self.readyBuy.price),'working' end
  local caption=q.buying and self:L('Acquisition','Beszerzés') or self:L('Quoting materials','Anyagok árazása')
  return total>0 and math.min(.99,done/total) or 0,caption..' | '..done..' / '..total..(q.buying and (' | '..self:Money(q.spent)..' / '..self:Money(q.budget)) or ''),'working'
 end
 if c then
  local fraction=c.total>0 and c.done/c.total or 0
  return math.min(.99,fraction),string.format(self:L('Saving prices: %d / %d items','Ármentés: %d / %d tárgy'),c.done,c.total),'working'
 end
 if s then
  local done=s.processed or 0; local total=s.total
  local mode=s.query.browseLocate and self:L('Checking selected offer','Kijelölt ajánlat ellenőrzése') or s.query.marketWatch and self:L('Market refresh (up to 100 offers)','Piacfrissítés (legfeljebb 100 ajánlat)') or s.query.fast and self:L('Experimental getAll','Kísérleti getAll') or s.query.full and self:L('Full scan (paged)','Teljes scan (lapozott)') or self:L('Search','Keresés')
  if not total then return 0,mode..self:L(' — waiting for server response',' — szerverválaszra vár')..' ('..math.max(0,self:Now()-s.started)..'s)','waiting' end
  local fraction=total>0 and math.min(.99,done/total) or 0
  return fraction,string.format('%s | %d / %d | ~%.0f%%',mode,done,total,fraction*100),'working'
 end
 if self.view=='Buy' and self.jobs.browserSort and self.browserSortProgress then
  return self.browserSortProgress,string.format(self:L('Sorting offers… %d%%','Ajánlatok rendezése… %d%%'),self.browserSortProgress*100),'working'
 end
 if self.operationResult then return 1,self.operationResult.text,self.operationResult.state end
 local last=self.scanProgress
 if last then
  if last.reason=='found' then return 1,self:L('Offer verification finished.','Az ajánlat ellenőrzése befejeződött.'),'complete' end
  if last.complete and last.rowsTruncated then return 1,self:L('All pages read; offer list capped — narrow your search','Minden oldal beolvasva; találati lista korlátos — szűkítsd a keresést'),'partial' end
  if last.complete then return 1,self:L('Scan and price save complete','Beolvasás és ármentés kész')..' | '..last.processed..self:L(' offers',' ajánlat'),'complete' end
  local reasons={paused=self:L('Paused','Szünetel'),closed=self:L('AH closed','AH bezárva'),cancelled=self:L('Stopped','Leállítva'),foreign=self:L('Query changed','Lekérdezés megváltozott'),timeout=self:L('Timed out','Időtúllépés'),limit=self:L('Data limit','Adatkorlát'),complete=self:L('Missing data','Hiányzó adat')}
  return last.total and last.total>0 and math.min(.99,last.processed/last.total) or 0,(reasons[last.reason] or self:L('Incomplete','Hiányos'))..' | '..last.processed..self:L(' read; partial result',' beolvasott; részleges eredmény'),'partial'
 end
 return 0,self:L('Ready — Shift-click an item to fill the search','Készenlét — Shift-kattintás egy tárgyra: kereső kitöltése'),'idle'
end
function A:BuildScanProgress(f)
 local bar=CreateFrame('StatusBar',nil,f); bar:SetPoint('TOPLEFT',12,-598); bar:SetSize(856,18)
 bar:SetStatusBarTexture('Interface\\Buttons\\WHITE8X8'); bar:SetMinMaxValues(0,1); bar:SetValue(0)
 bar.bg=bar:CreateTexture(nil,'BACKGROUND'); bar.bg:SetAllPoints(); bar.bg:SetTexture(unpack(ElvUI[1].media.backdropcolor))
 bar.text=bar:CreateFontString(nil,'OVERLAY','GameFontNormal'); bar.text:SetAllPoints(); bar.text:SetJustifyH('CENTER');self:UIFont(bar.text)
 f.scanBar=bar
 f.status=f:CreateFontString(nil,'OVERLAY','GameFontNormal'); f.status:SetPoint('TOPLEFT',14,-619); f.status:SetSize(850,16); f.status:SetJustifyH('LEFT'); f.status:SetWordWrap(false)
 self:UIFont(f.status)
end
function A:RenderScanProgress()
 local bar=self.window and self.window.scanBar; if not bar then return end
 local fraction,caption,state=self:ProgressState(); bar:SetValue(fraction); bar.text:SetText(caption)
 if state=='complete' then bar:SetStatusBarColor(.15,.48,.28) elseif state=='partial' then bar:SetStatusBarColor(.55,.32,.10) else bar:SetStatusBarColor(.10,.35,.50) end
end
-- Post-hooks preserve the game's chat/link handling and do not replace protected functions.
function A:InsertSearchLink(link)
 if not self:Key(link) or not self.ah or not self.window or not self.window:IsShown() or (self.view~='Buy' and self.view~='Market') then return false end
 if ChatEdit_GetActiveWindow then local chat=ChatEdit_GetActiveWindow(); if chat and chat:IsShown() then return false end end
 if ChatFrameEditBox and ChatFrameEditBox:IsShown() then return false end
 if self.view=='Market' then
  local p=self.panels.Market;local name=GetItemInfo(link) or link:match('|h%[(.-)%]|h')
  p.filter:SetText(name or self:Key(link));p.historyKey=nil;p.table.offset=0;p.filter:SetFocus();p.filter:HighlightText();self:Dirty();return true
 end
 if self.itemEdit and self.itemEdit~=self.panels.Buy.name and self.itemEdit:IsShown() then return false end
 local p=self.panels.Buy
 self:LoadBrowseForm({query={link=link}}); self:BrowseTab('offers')
 p.name:SetFocus(); p.name:HighlightText(); self.itemEdit=p.name
 self:Notify(self:L('Item inserted. Press Enter or Search.','Tárgy beillesztve. Enter vagy Keresés.'))
 return true
end
