local A=MortoizesAuctions
ItemRefTooltip=CreateFrame('GameTooltip','ItemRefTooltip',UIParent)
INIT();drain()
local n=0;local function ok(v,m) assert(v,m);n=n+1 end
A.marketKey=nil;A.MarketKey=function() return GetRealmName()..'/Alliance' end
local neutral=GetRealmName()..'/Neutral'
A:RecordSnapshot('200',link(200),{count=1,quantity=1,total=125,minimum=125,reference=125},'complete',neutral)
local value,it,_,market=A:TooltipReference('200')
ok(value and it.minimum==125 and market==neutral,'outside AH finds same-realm neutral cache')
local _,ordinary=A:Reference('200');ok(not ordinary,'trading Reference remains isolated')
A.ah=true;local _,blocked=A:TooltipReference('200');ok(not blocked,'no cross-market fallback inside AH');A.ah=false
A.db.settings.market='Alliance';_,blocked=A:TooltipReference('200');ok(not blocked,'explicit market preference respected');A.db.settings.market='auto'
A:RecordSnapshot('201',link(201),{count=1,quantity=1,total=200,minimum=200,reference=200},'complete','OtherRealm/Neutral')
_,blocked=A:TooltipReference('201');ok(not blocked,'other realm never used')
local lines={};ItemRefTooltip.GetItem=function() return 'Item200',link(200) end
ItemRefTooltip.AddLine=function(_,v) lines[#lines+1]=v end
ItemRefTooltip.AddDoubleLine=function(_,a,b) lines[#lines+1]=a..b end
ItemRefTooltip.scripts.OnTooltipSetItem(ItemRefTooltip)
ok(#lines>=4,'clicked-link tooltip receives cached prices')
local joined=table.concat(lines,' ');ok(joined:find(neutral,1,true),'source market disclosed')
local old=#lines;ItemRefTooltip.scripts.OnTooltipSetItem(ItemRefTooltip);ok(#lines==old,'same tooltip does not duplicate prices')
ItemRefTooltip.scripts.OnTooltipCleared(ItemRefTooltip);ItemRefTooltip.scripts.OnTooltipSetItem(ItemRefTooltip);ok(#lines>old,'reopened tooltip repopulates')
local unit,_,_,source=A:CraftPrice('200');ok(unit==125 and source==neutral,'craft estimate can use disclosed display cache')
return n
