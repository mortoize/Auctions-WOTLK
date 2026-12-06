local A=MortoizesAuctions;local E=ElvUI[1];local gui=LibStub('AceGUI-3.0')
local checks=0;local function check(v,label) assert(v,label);checks=checks+1 end
local function color(frame,r,g,b,a)
 local x,y,z,w=frame:GetBackdropBorderColor();return math.abs(x-r)<.00001 and math.abs(y-g)<.00001 and math.abs(z-b)<.00001 and (not a or math.abs(w-a)<.00001)
end
local function blue(border) return color(border,118/255,184/255,231/255,1) end
local function click(edit)
 check(edit:IsVisible() and edit:IsMouseEnabled() and edit:IsKeyboardEnabled(),'input is visible and receives input')
 local border=edit.backdrop
 if border then check(not border:IsMouseEnabled() and border:GetFrameLevel()<edit:GetFrameLevel(),'native background is below input and does not intercept mouse') end
 local x,y,w,h=A:UIRect(edit)
 check(NativeHit(x+10,UIParent:GetHeight()-y-h/2)==edit,'modeled topmost pointer target is the textbox')
 local fn=edit:GetScript('OnMouseDown');if fn then fn(edit,'LeftButton') end
 check(edit:HasFocus(),'left pointer handler gives native focus')
end
INIT();drain();AuctionFrame:Show();A:Event('AUCTION_HOUSE_SHOW');drain();A:ShowWindow('Buy')
local search=A.panels.Buy.name;local border=search.backdrop
border:SetBackdropBorderColor(.13,.27,.38,.65)
click(search);check(blue(border) and search.blinkSpeed==.5,'runtime search has active border and native blink setting')
check(A.itemEdit==search,'item-link focus callback retained')
border:SetBackdropBorderColor(.23,.17,.31,.4)
check(blue(border),'profile/hover border writes cannot erase active focus')
search:ClearFocus();check(color(border,.23,.17,.31,.4) and not A.itemEdit,'blur restores actual latest resting color and alpha')
click(search);search:GetScript('OnEscapePressed')(search);check(not search:HasFocus() and not blue(border),'Escape preserves native blur')
search:SetText('Ore');check(search:GetText()=='Ore','typing retains edit text')
click(search);search:EnableKeyboard(false);check(not search:HasFocus() and not blue(border),'keyboard-disable clears caret and border')
search:EnableMouse(false);search:EnableMouse(true);search:GetScript('OnMouseDown')(search,'LeftButton')
check(not search:HasFocus(),'mouse re-enable cannot override keyboard lock');search:EnableKeyboard(true)
click(search);A:ShowWindow('Sell');check(not search:HasFocus() and not blue(border),'parent/tab hide restores focus border')
local sell=A.panels.Sell
sell.stack:SetText('20');click(sell.stack);check(blue(sell.stack.backdrop),'sell quantity focused')
sell.stack:EnableMouse(false);check(not blue(sell.stack.backdrop),'readonly single packing input clears border');sell.stack:EnableMouse(true)
A:ShowProfessionGuide();A:ShowRecipePicker();local picker=A.recipePicker
A:ShowWorkshopDetails(picker,A:SelectedRecipe());A:ShowProfessionGoalPicker(picker,A:CurrentProfessionRoute())
local runtimeCount=0
for _,frame in ipairs(FRAMES) do if frame.kind=='EditBox' then
 check(frame.maucInputStyled and frame.blinkSpeed==.5,'every runtime textbox has common focus style')
 check(frame.backdrop and frame.backdrop:GetFrameLevel()<frame:GetFrameLevel() and not frame.backdrop:IsMouseEnabled(),'every runtime textbox has nonblocking background')
 runtimeCount=runtimeCount+1
end end
check(runtimeCount>=35,'audit includes AH, lists, guide, recipe, goal and note editors')
A.goalPicker:Hide();local note=picker.details.note;click(note);check(blue(note.backdrop),'personal recipe note uses common focus feedback');note:ClearFocus()
local host=CreateFrame('Frame',nil,UIParent);host:SetFrameLevel(180);host:SetFrameStrata('FULLSCREEN_DIALOG');host:SetSize(700,500);host:SetPoint('CENTER')
local container={content=host}
local slot=0
local function show(w)
 if not w.testSlot then slot=slot+1;w.testSlot=slot end
 w:SetParent(container);w:SetLabel('Input');w:SetWidth(280);w.frame:SetPoint('TOPLEFT',host,'TOPLEFT',0,-30-(w.testSlot-1)*120);w.frame:Show()
 return w.editbox or w.editBox
end
local single=gui:Create('MortoizesAuctionsInput');local edit=show(single)
local submitted=0;single:SetCallback('OnEnterPressed',function(_,_,value) submitted=submitted+1;check(value=='23','native submit receives typed value') end)
single:SetText('23');click(edit);check(blue(edit.backdrop),'EC single-line native widget focused')
edit:GetScript('OnEnterPressed')(edit);check(submitted==1 and edit:HasFocus() and blue(edit.backdrop),'Enter preserves native submit and focus behavior')
edit.backdrop:SetBackdropBorderColor(.13,.27,.38,.65);click(edit);single:SetDisabled(true)
check(not edit:HasFocus() and color(edit.backdrop,.13,.27,.38,.65),'EC disable restores actual border')
single:SetDisabled(false);click(edit);gui:Release(single)
check(not edit:HasFocus() and color(edit.backdrop,.13,.27,.38,.65),'release clears highlight before pooling')
local reused=gui:Create('MortoizesAuctionsInput');check(reused==single,'own native input pool reuses widget')
show(reused);check(not blue(edit.backdrop) and not edit:HasFocus(),'pooled acquire starts unfocused')
local plain=gui:Create('EditBox');check(not plain.editbox.maucInputStyled,'other addon standard pool has no Auctions focus hooks')
local multi=gui:Create('MortoizesAuctionsMultiInput');local me=show(multi)
multi:SetText('one\ntwo');click(me)
check(me.multiline and me.blinkSpeed==.5 and blue(multi.scrollBG),'multiline highlights viewport, not scroll child')
check(multi.scrollBG:GetFrameLevel()<multi.scrollFrame:GetFrameLevel() and multi.scrollFrame:GetFrameLevel()<me:GetFrameLevel(),'multiline viewport/background/input hierarchy')
local range=gui:Create('MortoizesAuctionsRange');local re=show(range);range:SetSliderValues(0,100,1);range:SetValue(10)
click(re);check(blue(re) and not blue(multi.scrollBG),'EC range numeric textbox receives focus while multiline blurs')
range:SetDisabled(true);check(not re:HasFocus() and not blue(re),'range disabled restores original border')
range:SetDisabled(false);click(re);host:Hide();check(not re:HasFocus() and not blue(re),'hiding EC container clears numeric caret and border')
host:Show();show(reused);click(edit);local frames=#FRAMES
for i=1,20 do edit:ClearFocus();edit:SetFocus() end
check(#FRAMES==frames and blue(edit.backdrop),'focus transitions allocate no overlay or animation frames')
host:SetFrameLevel(260);reused:SetParent(container);A:SyncInputGeometry(edit,true)
check(edit:GetFrameLevel()>host:GetFrameLevel() and edit.backdrop:GetFrameLevel()<edit:GetFrameLevel(),'pooled input rebases above elevated parent')
multi:SetParent(container)
check(multi.scrollFrame:GetFrameLevel()>host:GetFrameLevel() and me:GetFrameLevel()>multi.scrollFrame:GetFrameLevel(),'multiline pool rebases above elevated parent')
host:SetFrameLevel(40);multi:SetParent(container)
check(multi.scrollFrame:GetFrameLevel()<host:GetFrameLevel()+10 and me:GetFrameLevel()<host:GetFrameLevel()+10,'multiline pool drops stale high levels on lower parent reuse')
check(not me:HasFocus() and not blue(multi.scrollBG) and me:GetText()=='one\ntwo','reparenting retains text without stealing focus')
local options=E.Options.args.mortoizesAuctions;local inputs,ranges,multis=0,0,0
local function audit(node)
 if node.type=='input' then
  check(node.dialogControl==(node.multiline and 'MortoizesAuctionsMultiInput' or 'MortoizesAuctionsInput'),'all EC input definitions use scoped native widgets')
  inputs=inputs+1;if node.multiline then multis=multis+1 end
 elseif node.type=='range' then check(node.dialogControl=='MortoizesAuctionsRange','all EC range fields use scoped native numeric widgets');ranges=ranges+1 end
 for _,child in pairs(node.args or {}) do audit(child) end
end
audit(options);check(inputs>=10 and multis>=3 and ranges>=10,'EC audit covers help, groups, DE rules and numeric settings')
gui:Release(reused);gui:Release(plain);gui:Release(multi);gui:Release(range)
return {checks=checks,runtime_editors=runtimeCount,ec_inputs=inputs,ec_multiline=multis,ec_ranges=ranges,native_widget_pool=true,blink_seconds=.5}
