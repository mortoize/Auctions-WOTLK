local A=MortoizesAuctions;local E=ElvUI[1];INIT();drain()
local checks=0;local function check(v,label) assert(v,label);checks=checks+1 end
local bags={Layout=function() end};local old=E.GetModule
E.GetModule=function(self,name,...) if name=='Bags' then return bags end;return old(self,name,...) end
Minimap=CreateFrame('Frame',nil,UIParent);Minimap:SetSize(140,140)
A:InstallProfessionIcons();A:UpdateDELaunchers();local icons=A.professionIcons
check(icons.Launcher and not icons.Recipes and not icons.Guide and not icons.Disenchant,'one minimap launcher')
icons.Launcher.scripts.OnClick(nil,'MiddleButton');check(A.disenchantWindow:IsShown(),'minimap opens disenchant')
icons.Launcher.scripts.OnClick(nil,'MiddleButton');check(not A.disenchantWindow:IsShown(),'minimap toggles closed')
COMBAT=true;icons.Launcher.scripts.OnClick(nil,'MiddleButton');check(A.pendingWorkspace and not A.disenchantWindow:IsShown(),'combat opening deferred');COMBAT=false
A:WorkspaceTick();check(A.disenchantWindow:IsShown() and not A.pendingWorkspace,'deferred opening resumes')
local bag=CreateFrame('Frame');bags.BagFrame=bag
bag.vendorGraysButton=CreateFrame('Button',nil,bag);bag.vendorGraysButton:SetSize(18,18)
bag.editBox=CreateFrame('EditBox',nil,bag)
bag.editBox:SetPoint('BOTTOMLEFT',bag,'TOPLEFT',20,5);bag.editBox:SetPoint('RIGHT',bag.vendorGraysButton,'LEFT',-5,0)
local cfg=A:DEConfig();cfg.showBagLauncher=true;bags:Layout()
local button=A.deBagButton
check(button and button:IsShown() and icons.Launcher:IsShown(),'bag option preserves shared launcher')
check(button:GetParent()==bag and button:GetWidth()==18 and button.point[2]==bag.vendorGraysButton,'matches native header button size and anchor')
check(bag.editBox.point[2]==button and bag.editBox.points[1][1]=='BOTTOMLEFT','search right edge shares space and its left anchor is preserved')
button.scripts.OnClick();check(not A.disenchantWindow:IsShown(),'bag button opens the same toggle path')
local count=#FRAMES;cfg.showBagLauncher=true;A:UpdateDELaunchers()
check(button:IsShown() and icons.Launcher:IsShown(),'both launchers available')
cfg.showBagLauncher=false;A:UpdateDELaunchers()
check(not button:IsShown() and icons.Launcher:IsShown(),'bag toggle leaves shared launcher visible')
check(bag.editBox.point[2]==bag.vendorGraysButton,'original search right anchor restored')
cfg.showBagLauncher=true;A:UpdateDELaunchers();check(#FRAMES==count,'placement changes reuse widgets')
cfg.showBagLauncher=false;COMBAT=true;A:UpdateDELaunchers()
check(A.pendingDELaunchers and button:IsShown(),'bag geometry update deferred during combat')
COMBAT=false;A:Event('PLAYER_REGEN_ENABLED');check(not button:IsShown() and icons.Launcher:IsShown(),'deferred placement applied after combat')
bags.BagFrame=nil;cfg.showBagLauncher=true;A:UpdateDELaunchers()
check(A.deBagLauncherUnavailable and icons.Launcher:IsShown(),'missing native bags retain fallback access')
bags.BagFrame=bag;E.private={bags={enable=false}};A:UpdateDELaunchers()
check(not button:IsShown() and icons.Launcher:IsShown(),'disabled ElvUI bag module uses minimap fallback');E.private=nil
local options=A:BuildDEOptions()
check(options.args.launcher.type=='toggle','bag option exposed in EC')
for _,mode in ipairs({'minimap','bags','both','hidden'}) do
 cfg.launcher=mode;cfg.showBagLauncher=nil
 check(A:BagLauncherEnabled()==(mode=='bags' or mode=='both') and cfg.launcher==mode,'legacy bag preference migrated without changing old field: '..mode)
 check(icons.Launcher:IsShown(),'old DE-only visibility cannot hide the whole addon')
end
return {checks=checks,bag_button=true,minimap_fallback=true}
