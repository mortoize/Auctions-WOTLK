local A=MortoizesAuctions
INIT();drain()
local n=0;local function ok(v,m) assert(v,m);n=n+1 end
local function eq(a,b,m) ok(a==b,(m or '')..' expected '..tostring(b)..' got '..tostring(a)) end
A.Confirm=function() error('Unexpected second confirmation') end
local E=ElvUI[1];local closed=false;local shown=A.ShowProfessionGuide
E.Config_CloseWindow=function() closed=true end
A.ShowProfessionGuide=function(self) ok(closed,'options closed before guide opens');return shown(self) end
E.Options.args.mortoizesAuctions.args.professionGuide.func();ok(A.professionGuide:IsShown());ok(not A.ah,'EC opens guide outside AH')
A.professionGuide:Hide();closed=false;E.Config_CloseWindow=nil;E.Libs={AceConfigDialog={Close=function(_,name) eq(name,'ElvUI');closed=true end}}
E.Options.args.mortoizesAuctions.args.professionGuide.func();ok(A.professionGuide:IsShown(),'existing guide reopened')
A.ShowProfessionGuide=shown
local calls=0;local set=GameTooltip.SetHyperlink
GameTooltip.SetHyperlink=function(self,raw) calls=calls+1;assert(raw:match('^item:%d+'),'Unknown link type');self.hyperlink=raw end
ok(not A:ShowItemTooltip(UIParent,{link=''}));eq(calls,0)
ok(not A:ShowItemTooltip(UIParent,{link='garbage'}));eq(calls,0)
ok(A:ShowItemTooltip(UIParent,{link='',key='36931'}));eq(GameTooltip.hyperlink,'item:36931')
ok(A:ShowItemTooltip(UIParent,{link=link(36931)}));ok(GameTooltip.hyperlink:match('^item:36931:'))
ok(not A:ShowItemTooltip(UIParent,{link='|Hspell:1|h[Test]|h'}))
GameTooltip.SetHyperlink=function() error('Client rejected item') end;ok(not A:ShowItemTooltip(UIParent,{link='item:36931'}),'native rejection contained')
GameTooltip.SetHyperlink=set
AuctionFrame:Show();A:Event('AUCTION_HOUSE_SHOW');drain()
LIST={offer(200,1,500)};TOTAL=1;A:StartScan({name='Item200'});readyPage();drain();local target=A.results[1]
A:BuyClick(target,true);ok(CALLS.buy,'bid submits without a second click');eq(CALLS.buy[3],100)
A:TradingEvent('CHAT_MSG_SYSTEM',ERR_AUCTION_BID_PLACED)
A:BuyClick(target,false);eq(CALLS.buy[3],500,'buyout submits after fresh validation')
-- Native purchase rejections must not masquerade as a 20-second timeout.
ERR_ITEM_NOT_FOUND='Item not found.'
A:TradingEvent('UI_ERROR_MESSAGE',ERR_ITEM_NOT_FOUND);eq(A.trade,nil,'server rejection ends pending trade')
local failed=A.db.ledger[#A.db.ledger];eq(failed.state,'failed');eq(failed.reason,ERR_ITEM_NOT_FOUND);eq(failed.lastError,ERR_ITEM_NOT_FOUND)
drain();A:BuyClick(target,false);ok(A.trade)
A:TradingEvent('UI_ERROR_MESSAGE','Unrelated spell cooldown');ok(A.trade,'unrelated errors do not prove failure')
CLOCK=CLOCK+21;A:TradeTick();local unknown=A.db.ledger[#A.db.ledger];eq(unknown.state,'uncertain');ok(unknown.reason:find('Unrelated spell cooldown',1,true),'timeout retains diagnostic message')
return n
