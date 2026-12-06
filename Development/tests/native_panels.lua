-- Attribute dispatch and geometry are primitive stand-ins, not secure execution.
local m=MOCK_FRAME
function m:GetAttribute(key) return self.attributes and self.attributes[key] end
function m:SetAttribute(key,value)
 self.attributes=self.attributes or {};self.attributes[key]=value
 local script=self:GetScript('OnAttributeChanged');if script then script(self,key,value) end
end
function securecall(fn,...) return (type(fn)=='string' and _G[fn] or fn)(...) end
function UnitIsDead() return false end
function SetUIVisibility() end
MinimapCluster=Minimap;MinimapCluster:SetUserPlaced(true)
UIParent:SetAttribute('TOP_OFFSET',-80);UIParent:SetAttribute('LEFT_OFFSET',16)
UIParent:SetAttribute('CENTER_OFFSET',400);UIParent:SetAttribute('RIGHT_OFFSET',784)
UIParent:SetAttribute('DEFAULT_FRAME_WIDTH',384);UIParent:SetAttribute('RIGHT_OFFSET_BUFFER',20)
min=math.min;max=math.max
