local A=MortoizesAuctions;local E=ElvUI[1]
local checks=0
local function check(v,message) assert(v,message);checks=checks+1 end
local function close(a,b) return math.abs(a-b)<.05 end
local function sameRect(a,b)
 local x,y=A:UIRect(a);local bx,by=A:UIRect(b);return close(x,bx) and close(y,by)
end
MortoizesAuctionsDB={settings={RecipesIconAngle=90,GuideIconAngle=240,DisenchantIconAngle=275}}
INIT();drain()
local b=A.launcher;local r=A.uiPositions.launcher;local mover=r.anchor.mover
check(b and b:GetName()=='MortoizesAuctionsMinimapRecipes','stable Carbonite ordering name')
check(not MortoizesAuctionsMinimapGuide and not MortoizesAuctionsMinimapDisenchant,'only one launcher frame')
check(b:GetWidth()==32 and b.highlightBlend=='ADD','32px shared artwork and highlight')
check(not ElvUIMoverNudgeWindow and not NativeCoordFrame:IsShown(),'native popup stays lazy')
local bx,by=A:UIRect(b);local mx,my,mw,mh=A:UIRect(Minimap)
check(close(bx+16,mx+mw/2) and close(by+16,my),'legacy Recipes angle seeds initial position')
b.scripts.OnDragStart(b);NativeCoordFrame:GetScript('OnUpdate')(NativeCoordFrame)
check(ElvUIMoverNudgeWindow and PopupCreates==1 and mover.moving,'cold drag initializes popup before native coordinate tick')
mover:ClearAllPoints();mover:SetPoint('TOPLEFT',UIParent,'TOPLEFT',140,-80)
b.scripts.OnClick(b,'LeftButton');check(not A.recipePicker,'drag cannot open a tool')
b.scripts.OnDragStop(b)
check(E.db.movers[r.name] and not NativeCoordFrame:IsShown() and sameRect(b,r.anchor),'native drag saves profile and remains anchored')
check(A.db.settings.RecipesIconAngle==90 and A.db.settings.GuideIconAngle==240,'legacy placement fields preserved')
advance(.2)
local routes={};local oldToggle=A.ToggleTool;local oldHelp=A.OpenHelp;local oldOptions=A.OpenAuctionsOptions
A.ToggleTool=function(_,key,origin) routes[#routes+1]=key..':'..origin end
A.OpenHelp=function() routes[#routes+1]='help' end;A.OpenAuctionsOptions=function(_,page) routes[#routes+1]='options:'..page end
for _,row in ipairs({{'LeftButton',false,false,false,'recipes:launcher'},{'RightButton',false,false,false,'guide:launcher'},{'MiddleButton',false,false,false,'disenchant:launcher'},{'LeftButton',true,false,false,'disenchant:launcher'},{'LeftButton',false,true,false,'help'},{'LeftButton',false,false,true,'options:layout'}}) do
 SHIFT,CTRL,ALT=row[2],row[3],row[4];b.scripts.OnClick(b,row[1]);check(routes[#routes]==row[5],'gesture '..row[5])
end
local n=#routes;SHIFT=true;CTRL=true;b.scripts.OnClick(b,'LeftButton');SHIFT=false;CTRL=false;ALT=true;b.scripts.OnClick(b,'RightButton');ALT=false
check(#routes==n,'combined modifiers and unassigned clicks are inert')
A.ToggleTool=oldToggle;A.OpenHelp=oldHelp;A.OpenAuctionsOptions=oldOptions
local dock=CreateFrame('Frame','TestCarboniteDock',UIParent)
MortoizeCarboniteRevisited={MinimapDock={enabled=true,items={[b]={}}}}
b:SetParent(dock);b:ClearAllPoints();b:SetPoint('TOPLEFT',dock,'TOPLEFT',3,-4);A:SyncLauncherPosition()
check(E.DisabledMovers[r.name] and not E.CreatedMovers[r.name],'Carbonite collection disables own mover')
local point={b:GetPoint()};E:SetMoversPositions();A:WorkspaceTick()
check(select(2,b:GetPoint())==point[2] and select(4,b:GetPoint())==point[4],'profile switch does not fight dock anchors')
b.scripts.OnDragStart(b);check(not NativeCoordFrame:IsShown(),'docked drag does not enter native movement')
MortoizeCarboniteRevisited.MinimapDock.items[b]=nil;b:SetParent(Minimap);A:SyncLauncherPosition()
check(E.CreatedMovers[r.name] and sameRect(b,r.anchor),'release restores profile anchor')
E.db.movers[r.name]='TOPLEFT,UIParent,TOPLEFT,205,-115';E:SetMoversPositions()
local x,y=A:UIRect(b);check(close(x,205) and close(y,115),'native profile overrides legacy angle')
A.db.settings.launcherEnabled=false;A:SyncLauncherPosition();check(not b:IsShown(),'shared visibility off')
A.db.settings.launcherEnabled=true;A:SyncLauncherPosition();check(b:IsShown(),'shared visibility on')
local closed=0;function CloseTradeSkill() closed=closed+1 end
function ShowUIPanel(f) f:Show();f:ClearAllPoints();f:SetPoint('TOPLEFT',UIParent,'TOPLEFT',16,-88) end
AuctionFrame:Show();A:Event('AUCTION_HOUSE_SHOW');drain()
check(AuctionFrame:IsShown() and A.window:GetParent()==AuctionFrame and not CALLS.closed,'real auction host lifecycle retained')
local ar=A.uiPositions.auction;local am=ar.anchor.mover
E.db.movers[ar.name]='TOPLEFT,UIParent,TOPLEFT,100,-90';E:SetMoversPositions()
check(sameRect(AuctionFrame,ar.anchor),'native AH profile position applied')
AuctionFrame:ClearAllPoints();AuctionFrame:SetPoint('TOPLEFT',UIParent,'TOPLEFT',16,-88)
check(sameRect(AuctionFrame,ar.anchor),'UIPanel reposition cannot reset own anchor')
A:ShowWindow('Sell');check(CALLS.sellTab==true,'native sell slot state retained');A:ShowWindow('Buy')
A:OpenTool('recipes','auction');local f=A.recipePicker
check(A.workspaceAttached=='recipes' and A.workspaceSide=='right' and f:GetParent()==UIParent,'recipes attach right beside AH')
check(not f:GetScript('OnDragStart') and not A.window:GetScript('OnDragStart'),'native movers own tool and AH dragging')
check(E.DisabledMovers[A.uiPositions.recipes.name],'attached recipe mover disabled')
local fx,fy,fw,fh=A:UIRect(f);local ax,ay,aw,ah=A:UIRect(AuctionFrame)
check(close(fx,ax+aw+8) and close(fy,ay),'attached panel has eight UI units gap')
A.liveWorkshop='Cooking';local selection=f.catalog[f.profession.value][2].index;f.selectedIndex=selection;f.offset=0
local queue=A:CraftQueue(A:ProfessionRoute('185'));queue[1]={id=2538,count=4}
A.dePending={started=GetTime(),key='test'}
A:OpenTool('guide','auction')
check(not f:IsShown() and A.professionGuide:IsShown() and A.workspaceAttached=='guide','one attached view replaces previous presentation')
check(closed==0 and A.liveWorkshop and queue[1].count==4 and A.dePending,'replacement preserves trade, queue and pending disenchant')
A:OpenTool('recipes','auction')
check(f.selectedIndex==selection and f.offset==0 and queue[1].count==4,'resuming browser preserves selection, scroll and queue')
local learned={id=2540,name='Roasted Boar Meat',output=2681,min=1,max=1,reagents={{769,'Chunk of Boar Meat',1}}}
NATIVE_RECIPES.Cooking[#NATIVE_RECIPES.Cooking+1]=learned
A:OpenTool('guide','auction');A:OpenTool('recipes','auction')
local found=false;for _,row in ipairs(f.catalog.Cooking) do if row.index==2540 then found=true end end
check(found and f.selectedIndex==selection,'launcher resume refreshes native recipe data without resetting selection')
A.dePending=nil
A:OpenTool('disenchant','auction');check(A.disenchantWindow:IsShown() and not f:IsShown(),'disenchant participates in shared companion slot')
A:OpenTool('guide','launcher');local guide=A.professionGuide
A:SetCompanionAuto(false);check(not A.workspaceAttached and guide:IsShown(),'auto attachment can be disabled without hiding active tool')
A:SetCompanionAuto(true);check(A.workspaceAttached=='guide','auto attachment can restore current visible tool')
am:ClearAllPoints();am:SetPoint('TOPLEFT',UIParent,'TOPLEFT',1000,-90);A:LayoutWorkspace();check(A.workspaceSide=='left','left side used when right side lacks space')
UIParent:SetSize(1280,720);am:ClearAllPoints();am:SetPoint('TOPLEFT',UIParent,'TOPLEFT',200,-90);A:WorkspaceTick();check(A.workspaceSide=='floating','narrow screen floats without shrinking')
check(guide:GetScale()==1 and guide:GetWidth()==780,'fallback keeps preferred size and text scale')
local gx,gy,gw,gh=A:UIRect(guide);check(gx>=0 and gy>=0 and gx+gw<=1280 and gy+gh<=720,'floating panel fits available viewport')
UIParent:SetSize(2560,1440);am:ClearAllPoints();am:SetPoint('TOPLEFT',UIParent,'TOPLEFT',100,-90);A.db.settings.scale=.8;AuctionFrame:SetScale(.8);A:AnchorAuctionPosition();guide:SetScale(1.2);A:LayoutWorkspace()
gx,gy,gw,gh=A:UIRect(guide);ax,ay,aw,ah=A:UIRect(AuctionFrame)
check(close(gx,ax+aw+8) and close(gy,ay),'different effective scales preserve physical gap')
guide:SetDetails(false);A:WorkspaceTick();local _,_,_,compactHeight=A:UIRect(guide)
check(close(compactHeight,213*1.2) and A.workspaceAttached=='guide','compact view remains attached at preferred scale')
guide.attachButton.scripts.OnClick(guide.attachButton,'LeftButton')
check(not A.workspaceAttached and A.db.settings.companionDetached.guide and E.CreatedMovers[A.uiPositions.guide.name],'chain detaches and enables own profile mover')
guide:SetScale(.9);A.uiPositionDriver:GetScript('OnUpdate')(A.uiPositionDriver,.3)
check(close(A.uiPositions.guide.anchor.mover:GetWidth(),780*.9),'visible standalone mover tracks scale changes')
guide.attachButton.scripts.OnClick(guide.attachButton,'LeftButton')
check(A.workspaceAttached=='guide' and not A.db.settings.companionDetached.guide,'chain reattaches')
local hostCloses=CALLS.closed or 0;HideUIPanel(AuctionFrame)
check(guide:IsShown() and not A.workspaceAttached and (CALLS.closed or 0)==hostCloses+1,'launcher-origin companion remains standalone after native AH close')
check(closed==0,'AH closing never closes a retained profession session')
AuctionFrame:Show();A:Event('AUCTION_HOUSE_SHOW');A:OpenTool('guide','auction');HideUIPanel(AuctionFrame)
check(not guide:IsShown(),'AH-origin attached presentation closes with AH')
AuctionFrame:Show();A:Event('AUCTION_HOUSE_SHOW');A:OpenTool('guide','auction');A:DetachTool('guide');HideUIPanel(AuctionFrame)
check(guide:IsShown(),'explicitly detached tool survives AH close')
guide:Hide();COMBAT=true;A:OpenTool('guide','launcher');check(not guide:IsShown() and A.pendingWorkspace,'tool opening defers in combat')
COMBAT=false;A:WorkspaceTick();check(guide:IsShown() and not A.pendingWorkspace,'deferred tool resumes')
COMBAT=true;A:ShowProfessionGuideFromAH('197',55);check(A.pendingWorkspace and A.pendingWorkspace.args[1]=='197','deferred contextual guide keeps route arguments')
COMBAT=false;A:WorkspaceTick();check(guide.route.value=='197' and guide.skill:GetText()=='55','contextual guide arguments restored after combat')
guide:Hide();A:MovePosition('auction')
check(am:IsShown() and not mover:IsShown() and ar.preview and ar.preview:IsShown(),'AH-only native move mode has inert closed-AH preview')
check(not A.ah and not AuctionFrame:IsShown() and not A.scan and not A.trade,'preview performs no auction operation')
E:ToggleMoveMode();check(not ar.preview:IsShown(),'preview disappears when native movement ends')
local normalStrata=AuctionFrame:GetFrameStrata();A:MovePosition('auction');AuctionFrame:Show();A:Event('AUCTION_HOUSE_SHOW');E:ToggleMoveMode()
check(AuctionFrame:GetFrameStrata()==normalStrata and A.window:GetFrameStrata()==normalStrata,'opening AH during preview restores both host and content strata')
AuctionFrame:Show();A:Event('AUCTION_HOUSE_SHOW');A:MovePosition('auction')
local hx,hy=A:UIRect(A.window.stopButton)
check(NativeHit(hx+10,UIParent:GetHeight()-hy-10)==am,'native mover intercepts toolbar input above content')
E:ToggleMoveMode()
check(not am:IsShown() and A.window.stopButton:IsShown(),'ordinary controls return after mover closes')
check(ElvUIMoverNudgeWindow:GetFrameStrata()=='FULLSCREEN_DIALOG','nudge controls remain above mover overlay')
local opt=A:BuildLayoutOptions();check(opt.args.auction.args.move and opt.args.launcherEnabled and opt.args.companionAuto,'layout operations exposed in EC')
return {checks=checks,shared_launcher=true,native_movers=true,companion_state_preserved=true,scaled_geometry=true}
