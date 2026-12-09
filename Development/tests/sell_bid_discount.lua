local A=MortoizesAuctions
MortoizesAuctionsDB={schema=1,settings={undercut=200}}
INIT();drain()
local n=0
local function eq(actual,expected,message)
 assert(actual==expected,(message or '')..' expected '..tostring(expected)..' got '..tostring(actual))
 n=n+1
end
local info={'mortoizesAuctions','bidDiscount'}
A:InsertOptions()
local option=ElvUI[1].Options.args.mortoizesAuctions.args.bidDiscount
eq(option.get(info),10,'adds default to existing settings')
eq(A.db.settings.undercut,200,'market undercut remains independent')
option.set(info,0);A:InitStorage();eq(option.get(info),0,'zero survives reload')
option.set(info,99);A:InitStorage();eq(option.get(info),99,'custom value survives reload')
A.db.settings.bidDiscount='bad';A:InitStorage();eq(option.get(info),10,'invalid saved discount')
AuctionFrame:Show();A:Event('AUCTION_HOUSE_SHOW');drain();A:ShowWindow('Sell')
local p=A.panels.Sell
local function typePrice(field,text)
 field:SetText(text);field.scripts.OnTextChanged(field,true)
end
local function choose(field,index)
 field.scripts.OnClick();A.choiceMenu.rows[index].scripts.OnClick()
end
BAGS[0]={{id=36931,count=20}}
LIST={offer(36931,1,50000)};TOTAL=1
A:SelectSellItem({key='36931',bag=0,slot=1})
A:SetSellAll(false)
readyPage();drain()
eq(p.buy:GetText(),'99.60','20 items at the competitor price less the market undercut')
eq(p.bid:GetText(),'89.64','discount from the final buyout, once')
typePrice(p.buy,'100');eq(p.bid:GetText(),'90.00','manual buyout uses discount')
option.set(info,25);eq(p.bid:GetText(),'75.00','open form immediately reprices the bid')
typePrice(p.bid,'63.21');typePrice(p.buy,'90');option.set(info,5)
eq(p.bid:GetText(),'63.21','explicit bid survives edits and settings changes')
A:AutoPriceSell(false);eq(p.bid:GetText(),'63.21','scan preserves the explicit bid')
typePrice(p.buy,'0');eq(p.bid:GetText(),'63.21','bid-only sale')
local _,_,bid,buy=A:SellFormPrices();eq(bid,632100);eq(buy,0)
typePrice(p.bid,'');typePrice(p.buy,'80')
eq(p.bid:GetText(),'76.00','clear manual bid to follow the next buyout')
typePrice(p.bid,'1');A:AutoPriceSell(true,'match')
eq(p.buy:GetText(),'100.00');eq(p.bid:GetText(),'95.00','explicit automatic reprice')
option.set(info,0);eq(p.bid:GetText(),p.buy:GetText())
option.set(info,10)
p.stack:SetText('10');typePrice(p.buy,'0.20')
choose(p.priceMode,2);eq(p.buy:GetText(),'0.02');eq(p.bid:GetText(),'0.01')
choose(p.priceMode,1);eq(p.buy:GetText(),'0.20');eq(p.bid:GetText(),'0.18','recalculate from the displayed rounded buyout')
choose(p.packing,2);eq(p.buy:GetText(),'0.02');eq(p.bid:GetText(),'0.01')
option.set(info,99);typePrice(p.buy,'0.01');eq(p.bid:GetText(),'0.01','minimum representable positive bid')
option.set(info,10);typePrice(p.buy,'12,349')
eq(p.buy:GetText(),'12.34');eq(p.bid:GetText(),'11.10','derive from normalized input with silver precision')
A.db.rules['36931']={minimum=96000};typePrice(p.buy,'10');eq(p.bid:GetText(),'9.60','configured floor')
typePrice(p.buy,'9');eq(p.bid:GetText(),'9.00','manual buyout below the minimum')
A.db.rules['36931']=nil
typePrice(p.buy,'100');p.stacks:SetText('2');A:Render()
eq(p.postButton.disabled,false);p.postButton.scripts.OnClick()
eq(CALLS.post[1],900000);eq(CALLS.post[2],1000000);eq(CALLS.post[4],1);eq(CALLS.post[5],2)
A:Event('AUCTION_MULTISELL_UPDATE',2,2);eq(A.sell,nil)
BAGS[0][2]={id=42,count=1};A.db.rules['42']={normal=200000}
A:SelectSellItem({key='36931',bag=0,slot=1});typePrice(p.bid,'3')
A:SelectSellItem({key='42',bag=0,slot=2})
eq(p.buy:GetText(),'20.00');eq(p.bid:GetText(),'18.00','new item starts from its own fallback and discount')
typePrice(p.buy,'');eq(p.bid:GetText(),'')
A:StopSearch();drain();A:Render();eq(p.postButton.disabled,true,'empty derived bid cannot be submitted')
return n
