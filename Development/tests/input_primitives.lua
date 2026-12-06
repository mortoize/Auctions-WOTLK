-- Native C focus/caret, inherited visibility and pointer selection are models.
local m=MOCK_FRAME
local rawCreate=CreateFrame
function CreateFrame(kind,name,parent,template)
 local f=rawCreate(kind,name,parent,template)
 if kind=='EditBox' then f.mouseEnabled=true;f.keyboardEnabled=true end
 if template=='UIPanelScrollFrameTemplate' then
  local bar=rawCreate('Slider',name..'ScrollBar',f);bar:SetPoint('TOPRIGHT',f,'TOPRIGHT');bar:SetSize(16,80)
 elseif template=='OptionsSliderTemplate' then
  for _,suffix in ipairs({'Low','High','Text'}) do _G[name..suffix]=f:CreateFontString() end
 end
 if kind=='Button' then f.fontString=f:CreateFontString() end
 return f
end
function m:GetObjectType() return self.kind end
function m:GetFrameLevel() return self.explicitLevel or (self.parent and self.parent:GetFrameLevel()+1) or 1 end
function m:SetFrameLevel(value) self.level=value;self.explicitLevel=value end
function m:SetPoint(point,relative,anchor,x,y)
 if type(relative)=='number' then x,y=relative,anchor;relative=self.parent;anchor=point
 elseif type(anchor)=='number' then y=x;x=anchor;anchor=point end
 if type(relative)=='string' then relative=_G[relative] end
 local value={point,relative or self.parent or UIParent,anchor or point,x or 0,y or 0}
 self.points=self.points or {}
 for i,old in ipairs(self.points) do if old[1]==point then self.points[i]=value;self.point=value;return end end
 self.points[#self.points+1]=value;self.point=value
end
function m:Height(v) self:SetHeight(v) end
function m:Width(v) self:SetWidth(v) end
function m:IsObjectType(kind) return self.kind==kind end
function m:GetFontString() return self.fontString end
function m:SetFont(path,size,flags) self.nativeFont={path,size,flags};return true end
function m:GetFont() return unpack(self.nativeFont or {'Fonts/FRIZQT__.TTF',11,''}) end
function m:SetShadowOffset() end
function m:SetShadowColor() end
function m:GetStringWidth() return #self:GetText()*6 end
function m:GetStringHeight() return 12 end
function m:SetBackdrop(v) self.nativeBackdrop=v end
function m:GetBackdrop() return self.nativeBackdrop end
function m:GetBackdropBorderColor() return unpack(self.borderColor or {.15,.16,.17,1}) end
function m:SetOutside() end
function m:SetInside() end
function m:SetBlinkSpeed(v) self.blinkSpeed=v end
function m:SetTextInsets(...) self.insets={...} end
function m:IsKeyboardEnabled() return self.keyboardEnabled~=false end
function m:SetMultiLine(v) self.multiline=v end
function m:SetCountInvisibleLetters() end
function m:GetNumLetters() return #self:GetText() end
function m:GetNumLines() return 1 end
function m:SetCursorPosition(v) self.cursor=v end
function m:GetCursorPosition() return self.cursor or 0 end
function m:HighlightText(a,b) self.highlight={a,b} end
function m:IsVisible()
 local frame=self
 while frame do if not frame:IsShown() then return false end;frame=frame:GetParent() end
 return true
end
function m:HasFocus() return self.focus==true end
function m:ClearFocus()
 if not self.focus then return end;self.focus=false
 local fn=self:GetScript('OnEditFocusLost');if fn then fn(self) end
end
function m:SetFocus()
 if self.focus or not self:IsVisible() or self.mouseEnabled==false or self.keyboardEnabled==false then return end
 for _,frame in ipairs(FRAMES) do if frame~=self and frame.kind=='EditBox' and frame.focus then frame:ClearFocus() end end
 self.focus=true
 local fn=self:GetScript('OnEditFocusGained');if fn then fn(self) end
end
function m:Insert(s) self:SetText(self:GetText()..s) end
function m:SetHitRectInsets() end
function m:SetValueStep() end
function m:GetMinMaxValues() return self.sliderMin or 0,self.sliderMax or 100 end
function m:SetObeyStepOnDrag() end
function m:SetThumbTexture() end
function m:GetThumbTexture() self.thumbTexture=self.thumbTexture or self:CreateTexture();return self.thumbTexture end
function m:SetNormalFontObject() end
function m:SetDisabledFontObject() end
local hide=m.Hide
function m:Hide()
 local affected={}
 for _,frame in ipairs(FRAMES) do
  local p=frame:GetParent()
  while p do if p==self then affected[#affected+1]=frame;break end;p=p:GetParent() end
 end
 hide(self)
 for _,frame in ipairs(affected) do if frame:IsShown() and frame:GetScript('OnHide') then frame:GetScript('OnHide')(frame) end end
end
function PlaySound() end
function GetSpellInfo() end
function GetScreenWidth() return 1920 end
function GetScreenHeight() return 1080 end
function GetCVar() return '1' end
function GetCVarBool() return false end
function geterrorhandler() return function(err) error(err) end end
function table.wipe(t) for key in pairs(t) do t[key]=nil end end
wipe=table.wipe
ChatFontNormal='ChatFontNormal';GameFontHighlightSmall='GameFontHighlightSmall';OKAY='OK';ACCEPT='Accept'
local libraries,versions={},{}
local old=LibStub
LibStub=setmetatable({NewLibrary=function(_,name,version)
 if versions[name] and versions[name]>=version then return end
 local previous=versions[name];versions[name]=version;libraries[name]=libraries[name] or {};return libraries[name],previous
end,GetLibrary=function(_,name) return libraries[name],versions[name] end},{__call=function(_,name,...)
 if libraries[name] then return libraries[name],versions[name] end
 return old(name,...)
end})
