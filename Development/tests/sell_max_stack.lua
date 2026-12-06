local A=MortoizesAuctions;INIT();drain();AuctionFrame:Show();A:Event('AUCTION_HOUSE_SHOW');drain();A:ShowWindow('Sell')
local checks=0;local function check(v,label) assert(v,label);checks=checks+1 end
local function eq(a,b,label) check(a==b,(label or '')..' expected '..tostring(b)..' got '..tostring(a)) end
local p=A.panels.Sell;local id=52021;local nativeCap=1000;local calls={}
ITEMINFO=ITEMINFO or {};ITEMINFO[id]={name='Iceblade Arrow',maxStack=1000,class='Projectile',subclass='Arrow'}
function GetAuctionSellItemInfo()
 if not SELL then return end
 local total=0;for bag=0,4 do for _,row in ipairs(BAGS[bag] or {}) do if row.id==SELL.id then total=total+row.count end end end
 return GetItemInfo(SELL.id),1,SELL.count,1,true,100,100,nativeCap,total
end
local native=StartAuction
function StartAuction(...) calls[#calls+1]={...};native(...);SELL=nil end
local function selectItem(q,cap,keep,oldRuleStack,mode)
 A.trade=nil;A:ClearSellSelection();BAGS={[0]={}};SELL=nil;calls={};nativeCap=cap
 local first=math.min(q,cap,100);BAGS[0][1]={id=id,count=first};q=q-first
 while q>0 do local n=math.min(q,cap);BAGS[0][#BAGS[0]+1]={id=id,count=n};q=q-n end
 A.db.rules[tostring(id)]={keep=keep or 0,stack=oldRuleStack or 20,normal=10000,duration=2}
 p.packing:SetValue(mode or 'stack')
 A:SelectSellItem({key=tostring(id),bag=0,slot=1});A:StopSearch();drain();A:Render()
end
local function consume(q)
 for _,row in ipairs(BAGS[0]) do local n=math.min(q,row.count);row.count=row.count-n;q=q-n end
 assert(q==0)
end
local function tick() advance(.2);A:TradeTick() end
selectItem(3456,1000)
eq(p.stack:GetText(),'1000','native maximum replaces old 20')
eq(p.stacks:GetText(),'4','three full stacks plus remainder')
eq(BAGS[0][1].count,100,'selected bag stack is smaller than native maximum')
eq(p.allStackSize,1000,'default preference is the native maximum, not the bag-slot count')
check(p.receipt:GetText():find('3 × 1000 + 1 × 456',1,true),'UI displays complete ammunition split')
eq(A.db.rules[tostring(id)].stack,20,'legacy setting is preserved without capping default')
p.priceMode:SetValue('unit');p.bid:SetText('0.01');p.buy:SetText('0.02');p.postButton.scripts.OnClick()
eq(#calls,1);eq(calls[1][4],1000);eq(calls[1][5],3,'three native full stacks')
eq(calls[1][1],100000);eq(calls[1][2],200000,'unit prices use actual full-stack quantity')
consume(3000);A:Event('AUCTION_MULTISELL_UPDATE',3,3);tick();tick()
eq(#calls,2);eq(calls[2][4],456);eq(calls[2][5],1,'exact ammunition remainder')
eq(calls[2][1],45600);eq(calls[2][2],91200,'remainder prices stay proportional')
consume(456);A:Event('AUCTION_MULTISELL_UPDATE',1,1);tick();eq(A.trade,nil);eq(A:PostBagCount(tostring(id)),0)
selectItem(3456,1000,256)
eq(p.stack:GetText(),'1000');eq(p.stacks:GetText(),'4');check(p.receipt:GetText():find('3 × 1000 + 1 × 200',1,true),'keep reduces remainder')
selectItem(750,1000)
eq(p.stack:GetText(),'750','insufficient stock uses one partial stack');eq(p.allStackSize,1000,'native preference survives short stock')
BAGS[0][2].count=BAGS[0][2].count+500;A:Render();eq(p.stack:GetText(),'1000','new stock can fill the preferred native maximum');eq(p.stacks:GetText(),'2')
-- User edits remain stable until a new selection; no forced reset during render.
p.stack:SetText('250');p.stack:GetScript('OnTextChanged')(p.stack,true);A:Render()
eq(p.stack:GetText(),'250');eq(p.stacks:GetText(),'5','manual packaging is retained')
p.packing:SetValue('single');A:SetSellPacking('single');eq(p.stack:GetText(),'1');eq(p.stacks:GetText(),'1250')
p.packing:SetValue('stack');A:SetSellPacking('stack');eq(p.stack:GetText(),'250','return from singles retains current custom size')
A:SelectSellItem({key=tostring(id),bag=0,slot=1});A:StopSearch();drain();A:Render();eq(p.stack:GetText(),'1000','fresh selection restores maximum')
selectItem(3456,1000,0,1,'single');eq(p.stack:GetText(),'1','explicit singles remain singles');eq(p.stacks:GetText(),'3456')
p.packing:SetValue('stack');A:SetSellPacking('stack');eq(p.stack:GetText(),'1000','singles do not discard maximum for next stack mode')
selectItem(1000,500);eq(p.stack:GetText(),'500','native sell-slot cap wins over different cached GetItemInfo max');eq(p.stacks:GetText(),'2')
for _,cap in ipairs({1,5,20,200,1000}) do
 selectItem(cap*2+1,cap,0,20)
 eq(tonumber(p.stack:GetText()),cap,'native cap '..cap)
 eq(tonumber(p.stacks:GetText()),3,'all quantities covered for native cap '..cap)
end
selectItem(3456,1000);A:SetSellAll(false);p.stack:SetText('100');p.stacks:SetText('2');p.postButton.scripts.OnClick()
eq(calls[1][4],100);eq(calls[1][5],2,'custom subset still uses the manual controller');check(not A.trade.postAll,'manual posting unchanged')
return {checks=checks,max_stack=1000,full_auctions=3,remainder=456,keep_and_manual_preserved=true}
