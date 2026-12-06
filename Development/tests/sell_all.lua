local A=MortoizesAuctions;INIT();drain();AuctionFrame:Show();A:Event('AUCTION_HOUSE_SHOW');drain();A:ShowWindow('Sell')
local checks=0;local function check(v,label) assert(v,label);checks=checks+1 end
local function eq(a,b,label) check(a==b,(label or '')..' expected '..tostring(b)..' got '..tostring(a)) end
local p=A.panels.Sell;local id=36931;local posts={}
local native=StartAuction
function StartAuction(...) posts[#posts+1]={...};native(...);SELL=nil end
function GetAuctionSellItemInfo()
 if not SELL then return end
 local total=0;for bag=0,4 do for _,r in ipairs(BAGS[bag] or {}) do if r.id==SELL.id and not r.locked then total=total+(r.count or 0) end end end
 return GetItemInfo(SELL.id),1,SELL.count,1,true,100,100,20,total
end
local function stock(q,keep,packing)
 A.trade=nil;A:ClearSellSelection();BAGS={[0]={}};posts={};SELL=nil;COMBAT=false;CURSOR=nil
 while q>0 do local n=math.min(q,20);q=q-n;BAGS[0][#BAGS[0]+1]={id=id,count=n} end
 A.db.rules[tostring(id)]={keep=keep or 0,stack=20,normal=10000,duration=2}
 p.packing:SetValue(packing or 'stack')
 A:SelectSellItem({key=tostring(id),bag=0,slot=1});A:StopSearch();drain();A:Render()
 p.priceMode:SetValue('unit');p.bid:SetText('1.00');p.buy:SetText('2.00')
end
local function consume(q)
 for _,r in ipairs(BAGS[0]) do if r.id==id then local n=math.min(q,r.count);r.count=r.count-n;q=q-n end end
 assert(q==0,'fixture stock exhausted')
end
local function tick(dt) advance(dt or .2);A:TradeTick() end
local function ack(n) A:Event('AUCTION_MULTISELL_UPDATE',n,n) end
stock(47)
check(p.all:GetChecked(),'new selection defaults to all')
eq(tonumber(p.stack:GetText()),20);eq(tonumber(p.stacks:GetText()),3,'full stacks and remainder counted')
eq(p.stacks.mouseEnabled,false);eq(p.stacks.keyboardEnabled,false)
A:Render();check(not p.postButton.disabled and p.postButton:GetText():find('47',1,true),'whole stock enabled despite partial final stack')
check(p.receipt:GetText():find('2 × 20 + 1 × 7',1,true),'remainder explicitly displayed')
p.postButton.scripts.OnClick();eq(#posts,1);eq(posts[1][4],20);eq(posts[1][5],2,'full-stack native batch')
eq(posts[1][1],200000);eq(posts[1][2],400000,'per-auction price for full stack')
local first=A.trade.entry
tick();eq(#posts,1,'no continuation without confirmation')
ack(2);tick();eq(#posts,1,'acknowledgment alone cannot continue')
consume(40);tick();eq(first.state,'confirmed');eq(first.stack,20);eq(first.count,40)
check(A.trade and A.trade.phase=='next','keep transaction busy between batches')
tick();eq(#posts,2);eq(posts[2][4],7);eq(posts[2][5],1,'exact remainder batch')
eq(posts[2][1],70000);eq(posts[2][2],140000,'remainder keeps unit price')
local tail=A.trade.entry
check(tail~=first and tail.postGroup==first.postGroup and tail.stack==7,'separate uniform ledger entries preserve invoice quantities')
A:Event('AUCTION_MULTISELL_UPDATE',2,2);eq(tail.posted,0,'late full-batch update cannot confirm tail')
consume(7);tick();check(A.trade,'bag update alone cannot confirm tail')
ack(1);tick();eq(A.trade,nil);eq(A.sell,nil);eq(tail.state,'confirmed');eq(A:PostBagCount(tostring(id)),0)
tick(22);eq(#posts,2,'completed sequence never repeats')
stock(47,5);eq(tonumber(p.stacks:GetText()),3)
p.postButton.scripts.OnClick();consume(40);ack(2);tick();tick();eq(posts[2][4],2,'reserve removed before remainder plan')
consume(2);ack(1);tick();eq(A:PostBagCount(tostring(id)),5,'reserve retained')
stock(7,0,'single');eq(tonumber(p.stack:GetText()),1);eq(tonumber(p.stacks:GetText()),7,'all singles are proposed')
p.postButton.scripts.OnClick();eq(posts[1][4],1);eq(posts[1][5],7)
consume(7);ack(7);tick();eq(A.trade,nil)
stock(7);p.all:SetChecked(false);p.all.scripts.OnClick();eq(tonumber(p.stacks:GetText()),1);check(p.stacks.mouseEnabled and p.stacks.keyboardEnabled,'manual count remains editable')
p.stack:SetText('2');p.stacks:SetText('3');p.postButton.scripts.OnClick();eq(posts[1][4],2);eq(posts[1][5],3,'custom subset still posts normally');check(not A.trade.postAll,'manual post keeps original controller')
A.trade=nil;stock(9);check(p.all:GetChecked(),'next product selection restores all by default')
-- Quantity changes update the proposal without overwriting a manual unit price.
stock(7);p.priceMode:SetValue('stack');p.manualBid=true;A.sellDirty=true;p.bid:SetText('7');p.buy:SetText('14')
BAGS[0][1].count=5;A:Render();eq(p.stack:GetText(),'5');eq(p.bid:GetText(),'5.00');eq(p.buy:GetText(),'10.00','automatic size adjustment retains per-item pricing')
stock(40);p.priceMode:SetValue('stack');p.manualBid=true;A.sellDirty=true;p.bid:SetText('20');p.buy:SetText('40')
p.packing:SetValue('single');A:SetSellPacking('single');eq(p.stacks:GetText(),'40');eq(p.buy:GetText(),'2.00')
p.packing:SetValue('stack');A:SetSellPacking('stack');eq(p.stacks:GetText(),'2');eq(p.buy:GetText(),'40.00')
A:SetSellAll(false);p.stack:SetText('5');p.stacks:SetText('8');p.packing:SetValue('single');A:SetSellPacking('single');A:SetSellAll(true)
p.packing:SetValue('stack');A:SetSellPacking('stack');eq(p.stack:GetText(),'5');eq(p.stacks:GetText(),'8','all toggle preserves previous custom packing')
-- Failure, timeout, player stop and foreign actions must not submit a new batch.
stock(47);p.postButton.scripts.OnClick();A:Event('AUCTION_MULTISELL_UPDATE',1,2);A:Event('AUCTION_MULTISELL_FAILURE');tick(25);eq(#posts,1);eq(A.trade,nil);eq(A.db.ledger[#A.db.ledger].state,'partial')
stock(47);p.postButton.scripts.OnClick();consume(40);tick(21);eq(#posts,1);eq(A.trade,nil);eq(A.db.ledger[#A.db.ledger].state,'uncertain','no acknowledgment is never retried')
stock(47);p.postButton.scripts.OnClick();ack(2);tick(21);eq(#posts,1);eq(A.db.ledger[#A.db.ledger].state,'uncertain','no bag proof is never retried')
stock(47);p.postButton.scripts.OnClick();consume(40);ack(2);tick();A.window.stopButton.scripts.OnClick();tick();eq(#posts,1);eq(A.trade,nil);eq(A.db.ledger[#A.db.ledger].state,'confirmed','stopping does not change already confirmed entry')
stock(47);p.postButton.scripts.OnClick();consume(40);ack(2);tick();COMBAT=true;tick();eq(#posts,1);eq(A.trade,nil,'combat aborts continuation');COMBAT=false
stock(47);p.postButton.scripts.OnClick();consume(40);ack(2);tick();A.db.rules[tostring(id)].keep=7;tick();eq(#posts,1);eq(A.trade,nil,'changed reserve is rechecked')
stock(47);p.postButton.scripts.OnClick();consume(40);ack(2);tick();CURSOR='item';tick();eq(#posts,1);eq(A.trade,nil,'cursor interference stops continuation');CURSOR=nil
stock(47);p.postButton.scripts.OnClick();consume(40);ack(2);tick();BAGS[0][3].locked=true;tick();eq(#posts,1);check(A.trade,'temporary native item lock waits without resending')
BAGS[0][3].locked=false;tick();eq(#posts,2,'unlocked remainder resumes');consume(7);ack(1);tick();eq(A.trade,nil)
stock(47);p.postButton.scripts.OnClick();consume(40);ack(2);tick();BAGS[0][3].id=42;tick();eq(#posts,1);eq(A.trade,nil,'reused slot never posts another product')
stock(47);p.postButton.scripts.OnClick();consume(40);ack(2);tick();A:Event('AUCTION_HOUSE_CLOSED');tick();eq(#posts,1);eq(A.trade,nil,'AH close cancels sequence');A.ah=true
stock(47);p.postButton.scripts.OnClick();StartAuction(1,2,2,1,1);tick();eq(#posts,2);eq(A.trade,nil,'foreign posting invalidates our sequence')
-- More than 1000 singles are split into bounded native calls.
stock(1007,0,'single');eq(p.stacks:GetText(),'1007');p.postButton.scripts.OnClick();eq(posts[1][5],1000)
for progress=250,1000,250 do
 consume(250);advance(15);A:Event('AUCTION_MULTISELL_UPDATE',progress,1000);A:TradeTick();check(A.trade,'ongoing native progress extends batch deadline')
end
tick();eq(posts[2][5],7);consume(7);ack(7);tick();eq(A.trade,nil)
stock(47);p.buy:SetText('0');p.postButton.scripts.OnClick();eq(posts[1][2],0);consume(40);ack(2);tick();tick();eq(posts[2][2],0,'bid-only remainder preserves zero buyout');consume(7);ack(1);tick();eq(A.trade,nil)
local money=MONEY;stock(47);MONEY=1;p.postButton.scripts.OnClick();eq(#posts,0,'entire deposit checked before first batch');eq(A.trade,nil);MONEY=money
return {checks=checks,all_default=true,remainder=true,manual_preserved=true,confirmed_batches=true}
