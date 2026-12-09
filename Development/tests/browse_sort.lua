local A=MortoizesAuctions
INIT();drain();A:Event('AUCTION_HOUSE_SHOW');drain();A:ShowWindow('Buy')
local p=A.panels.Buy
local checks=0
local function check(ok,message) assert(ok,message);checks=checks+1 end
local function settle()
 for i=1,4 do A:Render();drain() end
end
local n=5000
LIST={};A.results={};ITEMINFO={}
for i=1,n do
 local id=301+(i*73)%109
 ITEMINFO[id]={itemLevel=100+id%33,requiredLevel=40+id%40}
 local qty=i%5+1
 local price=i%23==0 and 0 or (1+(i*37)%5001)*qty
 LIST[i]=offer(id,qty,price,'Seller'..tostring(1+i%77))
 A.results[i]=A:ReadRow('list',i)
 A.results[i].browseHistory={average=10+id%99,averageDays=1}
end
A:InvalidateBrowser();settle()
p.table.offset=30
local selected=A:GetBrowserView().rows[31];A.selected=selected;A.selectedView='Buy';A:Render()
local initialOffset=p.table.offset
local metadata,draws,blank,changes,ticks=0,0,0,0,0
local read=A.BrowserMetadata
function A:BrowserMetadata(...) metadata=metadata+1;return read(self,...) end
local fill=A.FillTable
function A:FillTable(t,...)
 if t==p.table then draws=draws+1 end
 return fill(self,t,...)
end
local function signature()
 local ids={}
 for i,r in ipairs(p.table.rows) do if r:IsShown() and r.data then ids[i]=r.data.index else return '' end end
 return table.concat(ids,',')
end
local previous=signature()
check(previous~='','initial visible page')
p.table.headerCells[8].scripts.OnClick()
repeat
 A:Render()
 local current=signature()
 if current=='' then blank=blank+1 end
 if current~=previous then previous=current;changes=changes+1 end
 if not next(A.jobs) then break end
 A:Tick(.016);advance(.016);ticks=ticks+1
 assert(ticks<5000,'sort did not complete')
until false
for _,r in ipairs(A.debugLog) do check(r[2]~='job-error',r[3]) end
local result={ticks=ticks,metadata=metadata,table_draws=draws,blank=blank,changes=changes,offers=n}
if BASELINE then return result end
check(blank==0 and changes==1,'exactly one visible transition and no empty frames')
check(draws==1,'only the completed order is painted')
check(metadata==0,'a header click never reloads item metadata')
check(A.selected==selected and p.table.offset==initialOffset,'selected auction and current page survive sorting')
local function key(r,field)
 if field=='unit' then return r.buyout>0 and r.buyout/r.count or nil end
 if field=='buyout' then return r.buyout>0 and r.buyout or nil end
 return r[field]
end
local function ordered(field)
 local view=A:GetBrowserView();local last,prev,missing=nil,nil,false
 check(#view.rows==n and view.field==field,'published full view for '..field)
 for i,r in ipairs(view.rows) do
  local k=key(r,field)
  if k==nil then missing=true else
   assert(not missing,'unpriced offers must be last')
   if last~=nil then
    assert(view.descending and k<=last or not view.descending and k>=last,'sort order '..field)
   end
  end
  if prev and k==last then assert(prev.index<r.index,'ties preserve source order') end
  last=k;prev=r
 end
 checks=checks+1
end
ordered('owner')
for c,field in ipairs(p.table.columns) do
 p.table.headerCells[c].scripts.OnClick();settle();ordered(field)
 p.table.headerCells[c].scripts.OnClick();settle();ordered(field)
end
p.table.headerCells[4].scripts.OnClick();A:Tick(.016)
p.table.headerCells[1].scripts.OnClick();p.table.headerCells[2].scripts.OnClick();settle();ordered('count')
check(metadata==0,'all subsequent sorts reused the filtered rows')
result.checks=checks
return result
