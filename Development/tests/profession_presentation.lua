local A=MortoizesAuctions
local E=ElvUI[1]
local checks=0
local function ok(v,msg) assert(v,msg);checks=checks+1 end
local function eq(v,w,msg) ok(v==w,msg..' expected '..tostring(w)..' got '..tostring(v)) end
local function event(name,...)
 local n=#FRAMES
 for i=1,n do local f=FRAMES[i]
  if f.registered and f.registered[name] and f.scripts.OnEvent then f.scripts.OnEvent(f,name,...) end
 end
end
local function flush()
 for _,f in ipairs(FRAMES) do
  if f.registered and f.registered.TRADE_SKILL_SHOW and f.scripts.OnUpdate then f.scripts.OnUpdate(f,.3) end
 end
end
local left,closed,nativeShows,skilletShows=nil,0,0,0
function ShowUIPanel(f)
 if f:IsShown() then return end
 local old=left;left=f
 if old and old~=f then old:Hide() end
 f:Show()
end
function HideUIPanel(f) if left==f then left=nil end;f:Hide() end
function CloseTradeSkill()
 closed=closed+1;NATIVE_PROFESSION='UNKNOWN';event('TRADE_SKILL_CLOSE')
end
NATIVE_PROFESSION='UNKNOWN'
INIT();drain();MortoizeLocale_Mortoizes_Auctions=TEST_LANGUAGE or 'huHU';A:InsertOptions()
local function makeHost(name)
 local f=CreateFrame('Frame',name,UIParent);f:Hide()
 f:SetScript('OnHide',function() if NATIVE_PROFESSION~='UNKNOWN' then CloseTradeSkill() end end)
 return f
end
-- UIParent loads the native module before calling its global presenter.
TradeSkillFrame=makeHost('TradeSkillFrame')
TradeSkillFrame_Show=function() nativeShows=nativeShows+1;ShowUIPanel(TradeSkillFrame);return 17 end
event('ADDON_LOADED','Blizzard_TradeSkillUI')
SkilletFrame=makeHost('SkilletFrame')
local initializedSkillet=0
Skillet={
 ShowTradeSkillWindow=function() skilletShows=skilletShows+1;ShowUIPanel(SkilletFrame);return 29 end,
 CreateTradeSkillWindow=function() initializedSkillet=initializedSkillet+1;return SkilletFrame end,
}
event('ADDON_LOADED','Skillet')
local function openOwn()
 NATIVE_LINKED=false;NATIVE_PROFESSION='Cooking'
 TradeSkillFrame_Show();Skillet:ShowTradeSkillWindow()
 event('TRADE_SKILL_SHOW');event('TRADE_SKILL_UPDATE');flush()
end
openOwn()
local f=A.recipePicker
ok(f and f:IsShown() and f:GetParent()==left and left:IsShown(),'workshop occupies real UIPanel slot')
eq(UIPanelWindows[left:GetName()].area,'left','registered as profession panel')
eq(nativeShows,0,'cold native presenter never opens');eq(skilletShows,0,'Skillet presenter never opens')
eq(initializedSkillet,1,'Skillet data widgets created once')
Skillet:ShowTradeSkillWindow();TradeSkillFrame_Show()
eq(closed,0,'no hide-triggered cancellation while crafting')
ok(not TradeSkillFrame:IsShown() and not SkilletFrame:IsShown(),'original windows never became visible')
ok(f.templateStyle=='Default' and f.title.themeFont and f.count.themeFont and f.close.closeSkin,'profile template fonts and close control')
eq(f.back:GetText(),A:L('Back','Vissza'),'readable back caption')
eq(A.workshop.down:GetText(),A:L('Down','Le'),'readable queue caption')
local options=E.Options.args.mortoizesAuctions.args.workshop
eq(options.childGroups,'tab','settings split across tabs')
local opts=0
for _,page in pairs(options.args) do
 for _,opt in pairs(page.args) do
  if opt.type=='toggle' or opt.type=='range' then eq(opt.width,'full','one setting per row');opts=opts+1 end
 end
end
eq(opts,18,'all saved workshop settings available')
options.args.appearance.args.workshopOpacity.set({'workshopOpacity'},60)
eq(f.color[4],.6,'opacity changes only the backdrop');eq(f:GetAlpha(),1,'text stays opaque')
-- Simulate the mouse drag and scale-dependent geometry that FrameXML delegates to the client.
UIParent.GetCenter=function(self) return self:GetWidth()/2,self:GetHeight()/2 end
UIParent.GetEffectiveScale=function() return .8 end
f.GetEffectiveScale=function(self) return UIParent:GetEffectiveScale()*self:GetScale() end
local moving,dropX,dropY
f.StartMoving=function() moving=true end
f.GetCenter=function() if moving then return dropX,dropY end end
f.StopMovingOrSizing=function() moving=false end
f.SetUserPlaced=function(self,value) self.userPlaced=value end
local function dragTo(x,y)
 dropX=(UIParent:GetWidth()/2+x)/f:GetScale()
 dropY=(UIParent:GetHeight()/2+y)/f:GetScale()
 f.scripts.OnDragStart(f);ok(moving,'left drag starts on the visible recipe browser')
end
local function atDrop(x,y)
 local point,relative,anchor,dx,dy=f:GetPoint()
 ok(point=='CENTER' and relative==UIParent and anchor=='CENTER','visible frame anchors to the screen')
 ok(math.abs(dx*f:GetScale()-x)<.00001,'horizontal drop in UI units')
 ok(math.abs(dy*f:GetScale()-y)<.00001,'vertical drop in UI units')
end
local function drop()
 f.scripts.OnDragStop(f)
 ok(not moving and f.userPlaced==false,'drop releases mouse movement and uses addon placement')
end
eq(select(2,f:GetPoint()),left,'first opening uses the profession slot')
ok(f:IsMouseEnabled() and f.movable and f.dragButtons[1]=='LeftButton','browser accepts left-button mouse drags')
options.args.appearance.args.workshopScale.set({'workshopScale'},125)
dragTo(240,-135);drop();atDrop(240,-135)
left:ClearAllPoints();left:SetPoint('TOPLEFT',UIParent,'TOPLEFT',16,-88)
event('TRADE_SKILL_UPDATE');flush();atDrop(240,-135)
ok(f:GetParent()==left and left==A.liveProfessionFrame and closed==0,'drag and panel reposition preserve the live trade')
-- Opening settings must suspend presentation without closing the active spell API.
local config=CreateFrame('Frame',nil,UIParent);config:Hide()
E.Libs={AceConfigDialog={OpenFrames={}}}
function E:ToggleOptionsUI(path)
 eq(path,'mortoizesAuctions,workshop','native configuration path')
 self.GUIFrame=config;self.Libs.AceConfigDialog.OpenFrames.ElvUI={frame=config};config:Show()
end
local selected=f.selectedIndex
f.options.scripts.OnClick()
ok(config:IsShown() and not f:IsShown() and not left,'only settings visible')
eq(closed,0,'opening configuration preserves live trade')
options.args.appearance.args.workshopScale.set({'workshopScale'},75)
config:Hide();ok(f:IsShown() and left==A.liveProfessionFrame,'configuration returns to same workshop')
atDrop(240,-135)
eq(f.selectedIndex,selected,'configuration round trip retains selected recipe')
f.close.scripts.OnClick()
eq(closed,1,'X closes exactly one live trade');ok(not left and not f:IsShown(),'slot released on X')
event('TRADE_SKILL_UPDATE');flush();ok(not f:IsShown(),'late update cannot reopen dismissed workshop')
openOwn();atDrop(240,-135)
dragTo(120,0);HideUIPanel(left);eq(closed,2,'panel-manager close closes native trade once')
ok(not moving,'closing the panel releases an unfinished drag')
f.scripts.OnDragStop(f);eq(closed,2,'late mouse release has no effect')
-- Closing the trade while settings are open must not resurrect the workshop.
openOwn();f.options.scripts.OnClick();CloseTradeSkill();config:Hide()
ok(not f:IsShown() and not left,'external close while configuring does not reopen')
Minimap=CreateFrame('Frame',nil,UIParent);A:InstallProfessionIcons()
A.professionIcons.Launcher.scripts.OnClick();ok(f:GetParent()==UIParent,'minimap opens the independent cached browser')
atDrop(120,0);dragTo(-240,135);drop();atDrop(-240,135)
local before=closed;f.close.scripts.OnClick();eq(closed,before,'cached browser cannot close another trade')
-- Linked and unsupported professions still pass through the original presenter.
NATIVE_PROFESSION='Cooking';NATIVE_LINKED=true
eq(TradeSkillFrame_Show(),17,'linked presenter passes return value')
event('TRADE_SKILL_SHOW');flush();ok(TradeSkillFrame:IsShown() and not f:IsShown(),'external skill has only native window')
NATIVE_PROFESSION='UNKNOWN';HideUIPanel(TradeSkillFrame);event('TRADE_SKILL_CLOSE')
NATIVE_LINKED=false;NATIVE_PROFESSION='Other'
eq(Skillet:ShowTradeSkillWindow(),29,'unknown profession delegates to previous method')
NATIVE_PROFESSION='UNKNOWN';HideUIPanel(SkilletFrame);event('TRADE_SKILL_CLOSE')
-- An addon which bypasses its presenter and reanchors after opening cannot reveal itself.
NATIVE_PROFESSION='Cooking';TradeSkillFrame:EnableMouse(true)
local button=CreateFrame('Button',nil,TradeSkillFrame);button:EnableMouse(true)
ShowUIPanel(TradeSkillFrame);event('TRADE_SKILL_SHOW');flush()
TradeSkillFrame:SetPoint('CENTER',UIParent,'CENTER')
eq(TradeSkillFrame:GetAlpha(),0,'late reanchor remains invisible')
ok(not button:IsMouseEnabled() and f:IsShown(),'invisible native controls cannot intercept the replacement')
NATIVE_PROFESSION='UNKNOWN';HideUIPanel(TradeSkillFrame);event('TRADE_SKILL_CLOSE')
eq(TradeSkillFrame:GetAlpha(),1,'host restored on real close');ok(button:IsMouseEnabled(),'native mouse restored')
-- Model the effective OnHide that the client can deliver during reparenting.
A:ShowRecipePicker()
local reparent=f.SetParent
f.SetParent=function(self,new)
 local parent=self:GetParent();reparent(self,new)
 if new~=parent and self:IsShown() and not new:IsShown() then self.scripts.OnHide(self) end
end
local countBefore=closed
openOwn();eq(closed,countBefore,'attaching a visible cached browser to the native slot keeps the trade open')
ok(f:GetParent()==left,'cached browser promoted to active profession')
atDrop(-240,135)
f.close.scripts.OnClick();eq(closed,countBefore+1,'promoted browser closes once')
-- Trainer presentation is also scoped to supported profession trainers.
ClassTrainerFrame=CreateFrame('Frame','ClassTrainerFrame',UIParent);ClassTrainerFrame:Hide()
local training,trainerShows=false,0
IsTradeskillTrainer=function() return training end
GetNumTrainerServices=function() return 0 end
BuyTrainerService=function() end
ClassTrainerFrame_Show=function() trainerShows=trainerShows+1;return 19 end
event('ADDON_LOADED','Blizzard_TrainerUI')
training=true;ClassTrainerFrame_Show();eq(trainerShows,0,'profession trainer uses Auctions')
training=false;eq(ClassTrainerFrame_Show(),19,'class trainer keeps previous presenter')
-- A denied native slot must not open a floating second window.
local normalShow=ShowUIPanel
ShowUIPanel=function(panel) if panel~=A.liveProfessionFrame then normalShow(panel) end end
local beforeDenied=closed;openOwn()
eq(closed,beforeDenied+1,'denied UIPanel closes the trade once')
ok(not f:IsShown() and not A.liveProfessionFrame:IsShown(),'denied UIPanel has no floating fallback')
return checks
