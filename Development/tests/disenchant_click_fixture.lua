INIT();drain();local A=MortoizesAuctions;MortoizeLocale_Mortoizes_Auctions='enUS'
MOCK_FRAME.RegisterForClicks=function() end
function MOCK_FRAME:GetAttribute(prefix,name,suffix)
 return self.attributes and self.attributes[name or prefix]
end
RegisterStateDriver=function() end
IsControlKeyDown=function() return false end;IsAltKeyDown=IsControlKeyDown
UnitHasVehicleUI=function() return false end;UnitCanAttack=UnitHasVehicleUI;UnitCanAssist=UnitHasVehicleUI
gsub=string.gsub;strmatch=string.match
GetNumSkillLines=function() return 1 end
GetSkillLineInfo=function() return 'Enchanting',false,nil,450 end
GetSpellInfo=function(id) if id==13262 then return 'Disenchant' end end
IsSpellKnown=function(id) return id==13262 end
ITEMINFO={[100]={quality=2,itemLevel=40,slot='INVTYPE_CHEST'},[200]={quality=3,itemLevel=40,class='Trade Goods'},[300]={quality=3,itemLevel=40,class='Gem'},[101]={quality=2,itemLevel=500,slot='INVTYPE_CHEST'}}
local group={25,1,'100'};A.deIndex={[100]=group,[101]={500,1,'101'}}
A.disenchantData={loot={[1]={{10940,100,0,1,1}}}}
BAGS={[0]={{id=100,count=1},{id=200,count=1},{id=300,count=1},{id=101,count=1},{id=100,count=1}}}
local nativeLink=GetContainerItemLink
GetContainerNumSlots=function(b) return b==0 and 6 or 0 end
GetContainerItemLink=function(b,s) if s==6 then return 'item:999999' end;return nativeLink(b,s) end
local cfg=A:DEConfig();cfg.enabled=true
DISPATCH_CASTS=0;DISPATCH_TARGETS={};DISPATCH_HARDWARE=false;DISPATCH_TARGETING=false;DISPATCH_RECEIPT=true
CastSpellByName=function(spell,unit)
 assert(DISPATCH_HARDWARE,'cast outside hardware callback')
 assert(spell=='Disenchant' and unit=='none','wrong native spell or unit')
 DISPATCH_CASTS=DISPATCH_CASTS+1;DISPATCH_TARGETING=true
 if DISPATCH_RECEIPT then A:DEEvent('UNIT_SPELLCAST_SENT','player',spell) end
end
SpellCanTargetItem=function() return DISPATCH_TARGETING end
UseContainerItem=function(bag,slot)
 assert(DISPATCH_HARDWARE,'item target outside hardware callback')
 DISPATCH_TARGETS[#DISPATCH_TARGETS+1]={bag,slot};DISPATCH_TARGETING=false
end
