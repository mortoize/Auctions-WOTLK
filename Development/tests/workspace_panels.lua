local A=MortoizesAuctions;local E=ElvUI[1]
local checks=0;local function check(v,label) assert(v,label);checks=checks+1 end
local function visible(f)
 while f do if not f:IsShown() then return false end;f=f:GetParent() end;return true
end
INIT();drain()
local r=A.uiPositions.auction
E.db.movers[r.name]='TOPLEFT,UIParent,TOPLEFT,280,-130';E:SetMoversPositions()
A:Event('AUCTION_HOUSE_SHOW');ShowUIPanel(AuctionFrame);drain()
check(GetUIPanel('doublewide')==AuctionFrame and visible(A.window),'native doublewide auction slot and content visible')
local x,y=A:UIRect(AuctionFrame);check(x==280 and y==130,'native ShowUIPanel cannot reset saved auction position')
for i=1,3 do UpdateUIPanelPositions(AuctionFrame) end
x,y=A:UIRect(AuctionFrame);check(x==280 and y==130 and not CALLS.closed,'repeated original panel reflow retains profile anchor without closing AH')
local closed=0;function CloseTradeSkill() closed=closed+1 end
A.liveWorkshop='Cooking';A:OpenTool('recipes','auction');local f=A.recipePicker
A:DetachTool('recipes');check(f:GetParent()==UIParent and visible(f),'detached recipes have independent ancestry while AH is open')
A:CloseWindow()
check(not GetUIPanel('doublewide') and not AuctionFrame:IsShown() and CALLS.closed==1,'native HideUIPanel releases auction slot and closes AH exactly once')
check(visible(f) and closed==0 and A.liveWorkshop,'detached live workshop survives native AH closure')
f:Hide();check(closed==1,'explicit recipe close retains native CloseTradeSkill behavior')
ShowUIPanel(AuctionFrame);A:Event('AUCTION_HOUSE_SHOW');A:SetToolAttached('recipes',true);A:OpenTool('recipes','auction')
A.liveWorkshop='Cooking';A:OpenTool('guide','auction')
check(closed==1 and not f:IsShown() and visible(A.professionGuide),'attached replacement is presentation-only in native UIPanel flow')
HideUIPanel(AuctionFrame);check(not visible(A.professionGuide) and closed==1,'AH-origin guide closes without closing profession')
ShowUIPanel(AuctionFrame);A:Event('AUCTION_HOUSE_SHOW');A:OpenTool('recipes','launcher')
HideUIPanel(AuctionFrame)
check(visible(f) and f:GetParent()==UIParent and not GetUIPanel('doublewide'),'launcher recipe remains independent without reentrant native panel opening')
ShowUIPanel(AuctionFrame);A:Event('AUCTION_HOUSE_SHOW');A:OpenTool('disenchant','auction')
COMBAT=true;HideUIPanel(AuctionFrame)
check(A.pendingWorkspaceClose and A.disenchantWindow:IsShown(),'combat AH closure defers protected companion presentation changes')
COMBAT=false;A:WorkspaceTick();check(not A.disenchantWindow:IsShown() and not A.pendingWorkspaceClose,'companion closure completes after combat')
ShowUIPanel(AuctionFrame);A:Event('AUCTION_HOUSE_SHOW');COMBAT=true;A:OpenTool('guide','auction');HideUIPanel(AuctionFrame)
COMBAT=false;A:WorkspaceTick();check(not A.professionGuide:IsShown() and not A.pendingWorkspace,'closed AH invalidates its deferred open')
f:Hide();A.liveWorkshop='Cooking';COMBAT=true;A:ShowRecipePicker('185',true);A:EndWorkshopSession()
COMBAT=false;A:WorkspaceTick();check(not f:IsShown() and not A.pendingWorkspace,'closed profession invalidates deferred automatic browser open')
return checks
