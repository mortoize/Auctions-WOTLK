-- Primitive WoW widgets only; installed ElvUI Movers.lua / Config.lua run intact.
local m=MOCK_FRAME
local rawCreate=CreateFrame
function CreateFrame(kind,name,parent,template)
 local f=rawCreate(kind,name,parent,template)
 if template=='OptionsCheckButtonTemplate' or template=='OptionsButtonTemplate' then _G[name..'Text']=f:CreateFontString() end
 if name=='ElvUIMoverPopupWindow' then PopupCreates=(PopupCreates or 0)+1 end
 return f
end
UIParent.name='UIParent';_G.UIParent=UIParent
Minimap=CreateFrame('Frame','Minimap',UIParent);Minimap:SetSize(140,140);Minimap:SetPoint('TOPRIGHT',UIParent,'TOPRIGHT',-12,-12)
function m:Size(w,h) self:SetSize(w,h or w) end
function m:Point(point,anchor,relative,x,y)
 if type(anchor)=='number' then y=relative;x=anchor;anchor=self.parent or UIParent;relative=point
 elseif type(relative)=='number' then y=x;x=relative;relative=point end
 if type(anchor)=='string' then anchor=_G[anchor] end
 self:SetPoint(point,anchor or self.parent or UIParent,relative or point,tonumber(x) or 0,tonumber(y) or 0)
end
function m:GetSize() return self:GetWidth(),self:GetHeight() end
function m:GetFrameStrata() return self.strata or (self.parent and self.parent:GetFrameStrata()) or 'MEDIUM' end
function m:GetEffectiveScale() return self:GetScale()*(self.parent and self.parent:GetEffectiveScale() or 1) end
-- Native regions have no implicit CENTER point before their first SetPoint.
function m:GetPoint(i)
 local p=self.points and self.points[i or 1]
 if not p then return end
 local point,relative,anchor,x,y=unpack(p)
 if type(relative)=='number' then x,y=relative,anchor;relative=self.parent;anchor=point
 elseif type(anchor)=='number' then x,y=anchor,x;anchor=point end
 if type(relative)=='string' then relative=_G[relative] end
 return point,relative or self.parent or UIParent,anchor or point,x or 0,y or 0
end
local function factor(p)
 return p:find('LEFT',1,true) and 0 or p:find('RIGHT',1,true) and 1 or .5,p:find('BOTTOM',1,true) and 0 or p:find('TOP',1,true) and 1 or .5
end
local function rect(f,depth)
 if f==UIParent then return 0,0,f:GetWidth(),f:GetHeight() end
 assert((depth or 0)<20,'cyclic anchors')
 local s=f:GetEffectiveScale()/UIParent:GetEffectiveScale();local w,h=f:GetWidth()*s,f:GetHeight()*s
 local p,r,a,x,y=f:GetPoint(1)
 if not p then return end
 if type(r)=='number' then x,y=r,a;r=f.parent;a=p end
 if type(r)=='string' then r=_G[r] end
 local rx,ry,rw,rh=rect(r or UIParent,(depth or 0)+1)
 if not rx then return end
 local ax,ay=factor(a or p);local fx,fy=factor(p)
 return rx+rw*ax+(x or 0)*s-w*fx,ry+rh*ay+(y or 0)*s-h*fy,w,h
end
function m:GetCenter() local x,y,w,h=rect(self);if not x then return end;local s=self:GetEffectiveScale()/UIParent:GetEffectiveScale();return (x+w/2)/s,(y+h/2)/s end
function m:GetLeft() local x=rect(self);if x then return x/(self:GetEffectiveScale()/UIParent:GetEffectiveScale()) end end
function m:GetBottom() local _,y=rect(self);if y then return y/(self:GetEffectiveScale()/UIParent:GetEffectiveScale()) end end
function m:GetRight() local x=self:GetLeft();if x then return x+self:GetWidth() end end
function m:GetTop() local y=self:GetBottom();if y then return y+self:GetHeight() end end
function m:StartMoving() self.moving=true end
function m:StopMovingOrSizing() self.moving=false end
function m:SetUserPlaced(v) self.userPlaced=v end
function m:IsUserPlaced() return self.userPlaced end
function m:Raise() self.raised=true end
function m:CreateShadow() self.shadow=rawCreate('Frame',nil,self) end
function m:SetBlendMode() end
function m:SetDrawLayer() end
function m:SetToplevel() end
function UIDropDownMenu_Initialize() end
function UIDropDownMenu_SetSelectedValue() end
function EditBox_ClearFocus(f) f:ClearFocus() end
strupper=string.upper;strfind=string.find;format=string.format
function strsplit(delimiter,text)
 local out,start={},1
 while true do local p=text:find(delimiter,start,true);if not p then out[#out+1]=text:sub(start);break end;out[#out+1]=text:sub(start,p-1);start=p+#delimiter end
 return unpack(out)
end
RESET='Reset';ALL='All';GENERAL='General'
local E=ElvUI[1]
E.UIParent=UIParent;E.db={movers={},general={stickyFrames=false},gridSize=32,layoutSetting='ALL'}
E.snapBars={};E.LayoutMoverPositions={ALL={}}
E.Libs={SimpleSticky={StartMoving=function(_,f) StickyStarts=(StickyStarts or 0)+1;f:StartMoving() end,StopMoving=function(_,f) StickyStops=(StickyStops or 0)+1;f:StopMovingOrSizing() end}}
local skins=E:GetModule('Skins')
for _,name in ipairs({'HandleNextPrevButton','HandleScrollBar','HandleDropDownBox'}) do skins[name]=function(_,f) f.backdrop=rawCreate('Frame',nil,f) end end
function E:Round(n) return math.floor(n+.5) end
function E:GetXYOffset() return 4,4 end
function E:GetScreenQuadrant(f) local x,y=f:GetCenter();return (y>UIParent:GetHeight()/2 and 'TOP' or 'BOTTOM')..(x>UIParent:GetWidth()/2 and 'RIGHT' or 'LEFT') end
function E:UIFrameFadeIn() end
function E:UIFrameFadeOut() end
NativeLocale=setmetatable({},{__index=function(_,k) return k end})
function NativeHit(x,y)
 local ranks={BACKGROUND=1,LOW=2,MEDIUM=3,HIGH=4,DIALOG=5,FULLSCREEN=6,FULLSCREEN_DIALOG=7,TOOLTIP=8}
 local top,rank,level
 for _,f in ipairs(FRAMES) do
  local shown=f:IsShown();local parent=f:GetParent()
  while shown and parent do shown=parent:IsShown();parent=parent:GetParent() end
  if shown and (f:IsMouseEnabled() or f.kind=='Button') then
   local fx,fy,w,h=rect(f)
   if fx and x>=fx and x<=fx+w and y>=fy and y<=fy+h then
    local r,l=ranks[f:GetFrameStrata()] or 3,f:GetFrameLevel()
    if not top or r>rank or (r==rank and l>=level) then top,rank,level=f,r,l end
   end
  end
 end
 return top
end
