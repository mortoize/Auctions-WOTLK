local A=MortoizesAuctions
INIT();drain();AuctionFrame:Show();A:Event('AUCTION_HOUSE_SHOW');drain();A:ShowWindow('Sell')
local n=0;local function ok(v,m) assert(v,m);n=n+1 end
local function eq(a,b,m) ok(a==b,(m or '')..' expected '..tostring(b)..' got '..tostring(a)) end
local p=A.panels.Sell;local id=36931
BAGS[0]={{id=id,count=1}};A:SnapshotBags(false)
A:SelectSellItem({key=tostring(id),link=link(id),bag=0,slot=1});A:StopSearch();drain()
A:SetSellAll(false) -- Existing subset/manual-quantity regression.
eq(tonumber(p.stack:GetText()),1,'one Ametrine defaults to one item');eq(tonumber(p.stacks:GetText()),1)
p.stack:SetText('20');p.stacks:SetText('10');A:NormalizeSellQuantity();eq(tonumber(p.stack:GetText()),1);eq(tonumber(p.stacks:GetText()),1)
p.priceMode:SetValue('unit');p.bid:SetText('10');p.buy:SetText('12');local size,count,bid,buy=A:SellFormPrices();eq(size,1);eq(count,1);eq(bid,100000);eq(buy,120000)
A:PreparePost(size,count,bid,buy,2);ok(A.trade,'one click starts one-item sale');eq(CALLS.post[4],1);eq(CALLS.post[5],1);A.trade=nil
-- Bag cache must not make newly acquired stock look unavailable.
BAGS[0][1].count=7;p.stack:SetText('20');p.stacks:SetText('1');A:NormalizeSellQuantity();eq(tonumber(p.stack:GetText()),7);eq(A:Have(tostring(id),'bags'),7)
A.db.rules[tostring(id)]={keep=2};p.stack:SetText('20');A:NormalizeSellQuantity();eq(tonumber(p.stack:GetText()),5,'reserve retained')
p.priceMode:SetValue('stack');p.bid:SetText('50');p.buy:SetText('60');size,count,bid,buy=A:SellFormPrices();eq(size,5);eq(bid,500000);eq(buy,600000,'manual stack price is not multiplied')
BAGS[0][1].count=20;A.db.rules[tostring(id)]={keep=0};p.stack:SetText('5');p.stacks:SetText('20');A:NormalizeSellQuantity();eq(tonumber(p.stacks:GetText()),4,'stack count capped to stock')
local originalDeposit=CalculateAuctionDeposit
CalculateAuctionDeposit=function(duration,quantity) return math.max(100,quantity*10) end
A:PreparePost(5,4,100,200,2);ok(A.trade,'posting starts without confirmation');eq(A.trade.entry.deposit,400,'minimum deposit applied to each auction');A.trade=nil
CalculateAuctionDeposit=originalDeposit
-- Exercise the same selectors, edits and Post button used by the Sell tab.
local function choose(field,index)
 field.scripts.OnClick();A.choiceMenu.rows[index].scripts.OnClick()
end
local function typeAmount(field,value)
 field:SetText(value);field.scripts.OnTextChanged(field,true)
end
local function selectStock(quantity)
 BAGS[0]={{id=id,count=quantity}}
 A:Event('BAG_UPDATE',0);drain();A:Render()
 p.bags.rows[1].scripts.OnClick();A:StopSearch();drain();A:Render()
 A:SetSellAll(false)
end
selectStock(20)
typeAmount(p.bid,'24.60');typeAmount(p.buy,'46.80')
choose(p.packing,2)
eq(p.packing.value,'single');eq(tonumber(p.stack:GetText()),1);eq(tonumber(p.stacks:GetText()),20)
eq(p.stack.mouseEnabled,false);eq(p.stack.keyboardEnabled,false)
eq(p.bid:GetText(),'1.23');eq(p.buy:GetText(),'2.34')
choose(p.packing,1)
eq(tonumber(p.stack:GetText()),20);eq(tonumber(p.stacks:GetText()),1)
eq(p.bid:GetText(),'24.60');eq(p.buy:GetText(),'46.80');eq(p.stack.mouseEnabled,true)
choose(p.priceMode,2);choose(p.packing,2)
eq(p.bid:GetText(),'1.23');eq(p.buy:GetText(),'2.34')
p.competitionComplete=true;A:AutoPriceSell(false,'average')
eq(p.bid:GetText(),'1.23');eq(p.buy:GetText(),'2.34','market refresh keeps manual buyout')
p.filter:SetText('does not match');A:Render();ok(A.sell,'bag filter does not clear sale');p.filter:SetText('')
A:Render();eq(p.postButton.disabled,false);ok(p.postButton:GetText():find('20 × 1',1,true))
ok(p.receipt:GetText():find(A:Money(12300),1,true));ok(p.receipt:GetText():find(A:Money(23400),1,true))
p.postButton.scripts.OnClick()
eq(CALLS.post[1],12300,'starting bid per auction');eq(CALLS.post[2],23400,'buyout per auction')
eq(CALLS.post[4],1);eq(CALLS.post[5],20,'20 single auctions')
A:Event('AUCTION_MULTISELL_UPDATE',20,20);eq(A.sell,nil);eq(A.trade,nil);eq(A.selected,nil)
eq(p.bid:GetText(),'');eq(p.buy:GetText(),'');eq(#p.competition,0)
BAGS[0][1].count=0;A:Event('BAG_UPDATE',0);drain();A:Render()
eq(p.bags.count,0);eq(p.bags.rows[1].data,nil);eq(p.postButton.disabled,true)
selectStock(7);eq(tonumber(p.stack:GetText()),1);eq(tonumber(p.stacks:GetText()),1)
typeAmount(p.bid,'3.45');typeAmount(p.buy,'2.00');A:Render();eq(p.postButton.disabled,true,'buyout below bid')
typeAmount(p.buy,'0');A:Render();eq(p.postButton.disabled,false)
p.postButton.scripts.OnClick();eq(CALLS.post[1],34500);eq(CALLS.post[2],0);eq(CALLS.post[4],1);eq(CALLS.post[5],1)
BAGS[0][1].count=6;A:Event('BAG_UPDATE',0);drain();A:Render();ok(A.trade,'bag refresh does not finish a pending post')
A:Event('CHAT_MSG_SYSTEM',ERR_AUCTION_STARTED);A:Render()
eq(A.sell,nil);eq(p.bags.rows[1].data.count,6,'remaining stock stays listed');eq(p.postButton.disabled,true)
selectStock(6);A:Render();local old=p.bags.rows[1].data
BAGS[0][1]={id=42,count=6};A:SelectSellItem(old);eq(A.sell,nil,'reused bag slot rejected')
selectStock(6);typeAmount(p.bid,'1.20');typeAmount(p.buy,'2.40');p.stacks:SetText('3')
p.postButton.scripts.OnClick();eq(CALLS.post[4],1);eq(CALLS.post[5],3)
A:Event('AUCTION_MULTISELL_UPDATE',1,3);BAGS[0][1].count=5;A:Event('AUCTION_MULTISELL_FAILURE');A:Render()
eq(A.trade,nil);eq(A.sell,nil);eq(p.bags.rows[1].data.count,5,'partial sale keeps unsold items')
selectStock(1);SELL=nil;A:Render();eq(p.postButton.disabled,true);eq(A.sell,nil,'empty native slot invalidates form')

-- Own auctions and bids display whole-auction amounts, including a bid-only listing.
local owned=A.panels.Owned
OWNER={offer(id,20,468000,nil,275000),offer(42,1,0)}
OWNER[1].minBid=246000;OWNER[2].minBid=34500;OWNER[2].bid=nil
A:ShowWindow('Owned');A:Event('AUCTION_OWNED_LIST_UPDATE');A:Render()
local cells=owned.table.rows[1].cells
eq(owned.table.count,2);eq(cells[3]:GetText(),A:Money(246000));eq(cells[4]:GetText(),A:Money(275000));eq(cells[5]:GetText(),A:Money(468000))
cells=owned.table.rows[2].cells
eq(cells[3]:GetText(),A:Money(34500));eq(cells[4]:GetText(),'—');eq(cells[5]:GetText(),'—')
BIDDER={offer(101,8,160000,nil,110000)};BIDDER[1].minBid=80000
owned.bids:SetChecked(true);owned.bids.scripts.OnClick();A:Event('AUCTION_BIDDER_LIST_UPDATE');A:Render()
cells=owned.table.rows[1].cells
eq(owned.table.count,1);eq(cells[3]:GetText(),A:Money(80000));eq(cells[4]:GetText(),A:Money(110000));eq(cells[5]:GetText(),A:Money(160000))
return n
