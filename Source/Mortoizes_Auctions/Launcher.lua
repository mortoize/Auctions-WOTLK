local function __m(value) local L=_G["Mortoizes_Auctions_DocumentationLocale"];return L and L:Source(value)or value end
local A=MortoizesAuctions
local gestures={
 {'LeftButton',nil,'Recipe browser','Receptböngésző','recipes'},
 {'RightButton',nil,'Profession guide','Szakmaútmutató','guide'},
 {'MiddleButton',nil,'Disenchant','Disenchant','disenchant'},
 {'LeftButton','SHIFT','Disenchant','Disenchant','disenchant'},
 {'LeftButton','CTRL','Help','Súgó','help'},
 {'LeftButton','ALT','ElvUI options','ElvUI beállítások','options'},
}
function A:LauncherDocked()
 local button=self.launcher;if not button then return false end
 local dock=MortoizeCarboniteRevisited and MortoizeCarboniteRevisited.MinimapDock
 if dock and dock.enabled and dock.items[button] then return true end
 local parent=button:GetParent()
 return parent and parent~=Minimap and parent~=UIParent or false
end
function A:LauncherClick(button)
 local shift=IsShiftKeyDown and IsShiftKeyDown();local ctrl=IsControlKeyDown and IsControlKeyDown();local alt=IsAltKeyDown and IsAltKeyDown()
 local count=(shift and 1 or 0)+(ctrl and 1 or 0)+(alt and 1 or 0)
 if count>1 then return end
 local modifier=shift and 'SHIFT' or ctrl and 'CTRL' or alt and 'ALT' or nil
 for _,row in ipairs(gestures) do if row[1]==button and row[2]==modifier then
  if row[5]=='help' then return self:OpenHelp() end
  if row[5]=='options' then return self:OpenAuctionsOptions('layout') end
  return self:ToggleTool(row[5],'launcher')
 end end
end
function A:LauncherTooltip(button)
 GameTooltip:SetOwner(button,'ANCHOR_LEFT');GameTooltip:SetText(__m("|cff76b8e7Mortoize's|r |cffd7b56dAuctions|r · v")..(self.version or ''),215/255,181/255,109/255)
 local names={LeftButton=self:L('Left click','Bal kattintás'),RightButton=self:L('Right click','Jobb kattintás'),MiddleButton=self:L('Middle click','Középső kattintás')}
 for _,row in ipairs(gestures) do GameTooltip:AddLine((row[2] and row[2]..' + ' or '')..names[row[1]]..' · '..self:L(row[3],row[4]),.85,.85,.85) end
 GameTooltip:AddLine(self:LauncherDocked() and self:L('The button dock owns its position.','A helyzetét a gombgyűjtő kezeli.') or self:L('Position: ElvUI movers or drag.','Pozíció: ElvUI mozgató vagy húzás.'),118/255,184/255,231/255)
 GameTooltip:Show()
end
function A:SyncLauncherPosition()
 local b=self.launcher;if not b or InCombatLockdown() then return end
 local docked=self:LauncherDocked()
 if self.launcherDockState~=docked then
  self.launcherDockState=docked
  if not docked then self:BindPosition('launcher') end
  self:UpdatePositionEnabled('launcher')
 end
 if self.db.settings.launcherEnabled==false then b:Hide() else b:Show() end
end
function A:InstallProfessionIcons()
 if self.launcher or not Minimap then return end
 -- Keep Recipes' native name to preserve the Carbonite dock ordering key.
 local b=CreateFrame('Button','MortoizesAuctionsMinimapRecipes',Minimap);self.launcher=b
 self.professionIcons={Launcher=b}
 b:SetSize(32,32);b:SetFrameStrata('MEDIUM');b:SetFrameLevel(Minimap:GetFrameLevel()+8);b:EnableMouse(true)
 local angle=math.rad(tonumber(self.db.settings.RecipesIconAngle) or 205)
 b:SetPoint('CENTER',Minimap,'CENTER',math.cos(angle)*Minimap:GetWidth()/2,math.sin(angle)*Minimap:GetHeight()/2)
 local texture='Interface\\AddOns\\Mortoizes_Auctions\\Textures\\launcher.tga'
 local icon=b:CreateTexture(nil,'ARTWORK');icon:SetAllPoints();icon:SetTexture(texture);b.icon=icon
 b:SetHighlightTexture(texture,'ADD')
 b:RegisterForClicks('LeftButtonUp','RightButtonUp','MiddleButtonUp');b:RegisterForDrag('LeftButton')
 b:SetScript('OnClick',function(_,button)
  if b.suppressUntil and GetTime()<b.suppressUntil then return end
  A:LauncherClick(button or 'LeftButton')
 end)
 b:SetScript('OnEnter',function() A:LauncherTooltip(b) end);b:SetScript('OnLeave',function() GameTooltip:Hide() end)
 b:SetScript('OnDragStart',function()
  if A:LauncherDocked() then return end
  if A:BeginPositionDrag('launcher') then b.suppressUntil=math.huge end
 end)
 b:SetScript('OnDragStop',function() A:EndPositionDrag('launcher');b.suppressUntil=GetTime()+.15 end)
 self:EnsurePosition('launcher',b,32*self:UIScale(b),32*self:UIScale(b))
 self:BindPosition('launcher');self:SyncLauncherPosition()
end
