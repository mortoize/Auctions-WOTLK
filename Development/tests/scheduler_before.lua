local A=MortoizesAuctions
function A:Job(key,fn)
 self.jobs[key]=coroutine.create(fn); if self.driver then self.driver:Show() end
end
function A:Tick(elapsed)
 if self.ListPricingTick then self:ListPricingTick() end
 if self.MarketWatchTick then self:MarketWatchTick() end
 if self.BrowserTick then self:BrowserTick() end
 if self.scan then self:ScanTick(); if not self.progressDrawAt or GetTime()>=self.progressDrawAt then self.progressDrawAt=GetTime()+.25; self:Dirty() end end
 if self.trade then self:TradeTick() end
 if self.OfferPageTick then self:OfferPageTick() end
 if self.mailOpen and self.mailDue and GetTime()>=self.mailDue then self.mailDue=nil; self:ReadMail() end
 local start=debugprofilestop and debugprofilestop() or GetTime()*1000
 local ready={}; for key in pairs(self.jobs) do ready[#ready+1]=key end
 for _,key in ipairs(ready) do
  local co=self.jobs[key]
  if co then
   local ok,err=coroutine.resume(co)
   if not ok then self.jobs[key]=nil; self:Trace('job-error',err); self:Notify(err)
   elseif coroutine.status(co)=='dead' and self.jobs[key]==co then self.jobs[key]=nil end
  end
  local now=debugprofilestop and debugprofilestop() or GetTime()*1000
  if now-start>=self.db.settings.budget then break end
 end
 if self.dirty and self.window and self.window:IsShown() and (not self.drawAt or GetTime()>=self.drawAt) then
  self.dirty=false; self.drawAt=GetTime()+0.2; self:Render()
 end
 if not self.scan and not self.trade and not next(self.jobs) and not self.mailDue and not self.browserRetry and not (self.listPriceDue and self.ah and self.view=='Lists') and not self:MarketWatchActive() and not (self.dirty and self.window and self.window:IsShown()) then self.driver:Hide() end
end
