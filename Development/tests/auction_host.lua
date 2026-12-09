local A=MortoizesAuctions
INIT(); drain()
local checks=0
local function ok(v,msg) assert(v,msg); checks=checks+1 end
A:ShowWindow(); ok(not A.window,'no detached trading window outside AH')
-- Blizzard host opens first; adapter must replace content without closing the AH.
AuctionFrame:Show(); A:Event('AUCTION_HOUSE_SHOW'); drain()
ok(A.window:GetParent()==AuctionFrame,'real AuctionFrame is parent')
ok(AuctionFrame:IsShown() and not CALLS.closed,'host retained; no accidental CloseAuctionHouse')
ok(not AuctionFrameBrowse:IsShown() and not AuctionFrameAuctions:IsShown() and not AuctionFrameTab1:IsShown(),'native controls replaced')
ok(not AuctionFrame.backdrop:IsShown() and not AuctionFrame.art:IsShown(),'old artwork hidden')
ok(AuctionFrame:GetWidth()==880 and AuctionFrame.attributes['UIPanelLayout-width']==880,'UIPanel dimensions match content')
ok(A.window.scale==1,'single host scale')
AuctionFrameBrowse:Show(); ok(not AuctionFrameBrowse:IsShown(),'native event cannot resurrect old panel')
A:ShowWindow('Sell'); ok(CALLS.sellTab==true,'native sell state follows sell tab')
A:ShowWindow('Buy'); ok(CALLS.sellTab==false,'native sell state cleared on buy tab')
local frames=#FRAMES; A:CloseWindow()
ok(CALLS.closed==1 and not A.ah and not A.window:IsShown(),'close button closes real AH once')
AuctionFrame:Show(); A:Event('AUCTION_HOUSE_SHOW'); drain()
ok(A.window:IsShown() and A.view=='Buy','reopen returns to integrated buy tab')
ok(#FRAMES==frames,'reopen reuses controls')
A.window:Hide(); ok(CALLS.closed==2 and not AuctionFrame:IsShown(),'ESC on content closes the host')
AuctionFrame:Show(); A:Event('AUCTION_HOUSE_SHOW'); drain()
A:Confirm('test',function() error('stale confirmation executed') end)
HideUIPanel(AuctionFrame)
ok(not A.confirm:IsShown() and A.confirm.action==nil,'native close cancels confirmation')
ok(not A.ah and not A.window:IsShown(),'native close cleans runtime state')
-- Reverse event order: AUCTION_HOUSE_SHOW can arrive before the LoD host is shown.
A:Event('AUCTION_HOUSE_SHOW'); AuctionFrame:Show(); drain()
ok(A.window:GetParent()==AuctionFrame and A.window:IsShown(),'reverse opening order')
local option=ElvUI[1].Options.args.mortoizesAuctions.args.scale
option.set(nil,.8); ok(AuctionFrame.scale==.8 and A.window.scale==1,'settings scale host, not two windows')
ok(not ElvUI[1].Options.args.mortoizesAuctions.args.autoOpen,'old optional-popup behavior removed')
return checks
