local A=MortoizesAuctions
INIT();drain();A:ShowProfessionGuide();local f=A.professionGuide
local n=0
local function ok(v,m) assert(v,m);n=n+1 end
local function eq(a,b,m) ok(a==b,(m or '')..' expected '..tostring(b)..' got '..tostring(a)) end
ok(not A:CarboniteMap());A:RenderGuideVendor();ok(not f.goToButton:IsShown(),'no Carbonite, no navigation button')
MortoizeCarboniteRevisited={ready=true}
Nx={Map={},Que={Wat={CAT=function() end}}};local map=Nx.Map
map.GeM=function() return map end
map.MWI={
 [1]={1,0,0,10,20,Ove1='test',Con=1},
 [2]={1,0,0,200,20,Ove1='far',Con=1},
 [3]={1,0,0,10,20,Ove1='othercontinent',Con=2},
 [4003]={1,0,0,10,20,Ove1='dalaran',Con=4,MaL1=1},
 [4012]={1,0,0,10,20,Ove1='dalaran',Con=4,MaL1=2},
}
map.RMI=1;map.MCRPositionReady=true;map.MCRMapSampleAt=GetTime();map.PlX=10;map.PlY=20;map.Tar={}
map.SeT3=function(self,kind,x,y,x2,y2,texture,id,label,keep,mid)
 ok(keep,'existing points retained');local target={MaI=mid,TaN1=label,TX1=x,TY1=y};self.Tar[#self.Tar+1]=target;return target
end
LOAD_CARBONITE_METHODS()
ok(A:CarboniteMap()==map)
local function vendor(id,zone,x,side,floor) return {id=id,zone=zone,x=x,y=.1,faction=side or 'Horde',floor=floor or 0,name='NPC'..id,items={}} end
local near={vendor=vendor(1,'test',.1)};local far={vendor=vendor(2,'far',.01)};local enemy={vendor=vendor(3,'test',0,'Alliance')};local other={vendor=vendor(4,'othercontinent',0)}
local rows={far,enemy,other,near}
eq(A:NearestCarboniteVendor(rows),near,'closest valid same-continent source')
map.MCRMapSampleAt=GetTime()-4;ok(not A:NearestCarboniteVendor(rows),'stale position rejected');map.MCRMapSampleAt=GetTime()
map.MCRPositionReady=false;ok(not A:NearestCarboniteVendor(rows));map.MCRPositionReady=true
MortoizeCarboniteRevisited.blocked=true;ok(not A:CarboniteMap());MortoizeCarboniteRevisited.blocked=nil
map.RMI=4003
local upper={vendor=vendor(5,'Dalaran',.9,'Horde',1)};local lower={vendor=vendor(6,'Dalaran',0,'Horde',2)}
eq(A:NearestCarboniteVendor({lower,upper}),upper,'Dalaran floor identity preserved')
eq(A:CarboniteVendorMap(map,lower.vendor),4012)
map.RMI=1
local previous={user=true};map.Tar={previous};f.vendors=rows
local refresh=A.RefreshGuideVendors;A.RefreshGuideVendors=function() f.vendors=rows end
A:GoToNearestProfessionSource();eq(#map.Tar,2);eq(map.Tar[2],previous);eq(map.Tar[1].MaI,1);eq(map.Tar[1].TX1,20,'normalized coordinate converted to percent');eq(map.Tar[1].TY1,20+10/1.5)
A:GoToNearestProfessionSource();eq(#map.Tar,2,'repeated click reuses target');eq(map.Tar[1].Rad,-1,'NPC point cannot auto-complete at seven yards');ok(not (0<(map.Tar[1].Rad or 7)),'even exact coordinates retain point until interaction')
rows={far};A:GoToNearestProfessionSource();eq(#map.Tar,2,'replaces only own point');eq(map.Tar[2],previous);eq(map.Tar[1].MaI,2)
A:RenderGuideVendor();ok(f.goToButton:IsShown())
map.MWI[9]=map.MWI[2];ok(not A:CarboniteVendorMap(map,far.vendor),'ambiguous calibration rejected');map.MWI[9]=nil
ok(not A:CarboniteVendorMap(map,vendor(10,'test',2)),'invalid coordinate rejected')
UnitGUID=function() return '0xF130000003000001' end;A:ProfessionNPCInteraction();eq(#map.Tar,2,'wrong NPC cannot complete destination')
 UnitGUID=function() return '0xF130000002000001' end;A:ProfessionNPCInteraction();eq(#map.Tar,1,'matching vendor interaction clears own point');eq(map.Tar[1],previous,'other target survives arrival')
 A:GoToNearestProfessionSource();eq(#map.Tar,2);A:StopProfessionNavigation();eq(#map.Tar,1,'manual stop only removes owned point');A:GoToNearestProfessionSource()
 MortoizeCarboniteRevisited=nil;A:GoToNearestProfessionSource();eq(#map.Tar,2,'unavailable provider leaves all targets intact')
A.RefreshGuideVendors=refresh
-- Use actual packaged fish, herb and ore records and the real Carbonite waypoint methods.
MortoizeCarboniteRevisited={ready=true};LOAD_FARM_ATLAS();local atlas=MortoizeCarboniteRevisited.FarmAtlas;A:StopProfessionNavigation()
local mapId,kind,object,name=string.match(atlas.farmSites[41809],'(%d+),(%d+),(%d+),(%d+)')
local fishZone=atlas.farmZones[tonumber(mapId)]; local school=atlas.farmSources[tonumber(name)]
eq(school,'Glacial Salmon School');eq(kind,'3')
map.MWI[1].Ove1=fishZone;map.MCRMapSampleAt=GetTime()
-- This fixture compares verified school spawns. beta3 also supports nearer shores.
local fishingMode='nearest'
MortoizeCarboniteRevisited.GatherSettings=function() return {fishingMode=fishingMode} end
local personal=map.Tar[1];MortoizeCarboniteRevisited.Gathering={Lookup=function(_,k,name)
 if k=='F' and name==school then return {id=130} end end}
local extra=atlas.farmNodePoints[tonumber(mapId)][tonumber(object)]
local sx,sy=tonumber(extra:sub(1,4),16)/100,tonumber(extra:sub(5,8),16)/100
MCRGatherDB={realms={[GetRealmName()]={observed={F={
 [1]={[130]={{x=1,y=2}}},[4012]={[130]={{x=1,y=2}}}}}}}}
map.MWI[4012].Con=1
map.RMI=4012;map.PlX,map.PlY=map:GWP(4012,1,2)
A:Event('AUCTION_HOUSE_SHOW');A:ShowWindow('Professions');drain()
local p=A.panels.Professions;A.selectedView='Professions';A.selected={key='41809'}
A:RenderProfessions();ok(p.farmButton:IsShown() and not p.farmButton.disabled,'farm action on shopping list')
map.MCRMapSampleAt=GetTime();p.farmButton.scripts.OnClick();drain()
local nav=MortoizeCarboniteRevisited.Navigation
eq(nav:GetActive(A).targetType,'shore','nearest profile can choose a closer shore')
fishingMode='schools';map.MCRMapSampleAt=GetTime();p.farmButton.scripts.OnClick();drain()
eq(nav:GetActive(A).targetType,'school','school profile uses real beta3 API')
local farm=map.Tar[1];eq(#map.Tar,2);eq(map.Tar[2],personal);eq(farm.MaI,1,'no salmon waypoint in Dalaran sewer even when the cache puts the school at the player')
ok(farm.TX1~=11,'same-zone false water coordinate rejected')
ok(farm.TaN1:find('Glacial Salmon School',1,true));ok(farm.Rad~=-1,'farm arrival handled by Carbonite')
A:ProfessionNPCInteraction();eq(map.Tar[1],farm,'unrelated interaction does not clear farm point')
A:ShowProfessionGuide();f.selected='41809';f.selectedSpell=nil;A:RefreshGuideVendors()
ok(f.farmButton:IsShown() and not f.farmButton.disabled,'farm action outside auction house')
map.MCRMapSampleAt=GetTime();f.farmButton.scripts.OnClick();drain();eq(map.Tar[1],farm,'same site reuses point')
ok(not f.farmDestination.text:find('AzerothCore + Carbonite',1,true),'unverified observations never corroborate a site')
map.RMI=1;map.PlX,map.PlY=map:GWP(1,sx,sy)
MCRGatherDB.realms[GetRealmName()].observed.F[1][130]={{x=sx,y=sy}}
map.MCRMapSampleAt=GetTime();f.farmButton.scripts.OnClick();drain()
farm=map.Tar[1];eq(farm.TX1,map.PlX,'nearest exact school includes the packed spawn list')
eq(farm.TY1,map.PlY,'school Y coordinate')
ok(f.farmDestination.text:find('AzerothCore + Carbonite',1,true),'same-realm observation at the verified school')
ok(f.farmDestination and f.farmDestination.text:find(school,1,true),'destination in guide')
map.MCRMapSampleAt=GetTime()
A:GoToFarm('41809','Second material');drain()
ok(map.Tar[1].TaN1:find('Second material',1,true),'shared source updates the material name')
eq(#map.Tar,2,'updating the material label preserves user targets')
MCRGatherDB.realms[GetRealmName()]=nil;map.MCRMapSampleAt=GetTime()
f.farmButton.scripts.OnClick();drain();ok(map.Tar[1]~=farm,'AzerothCore fish school used without local observations')
eq(#map.Tar,2);eq(map.Tar[2],personal,'other destinations survive')
-- Use the distributed trainer catalog, calibrated zone and real provider owner state.
map.MWI[1].Ove1='IcecrownGlacier';map.RMI=1;map.MCRMapSampleAt=GetTime()
f.selected=nil;f.selectedSpell=55016
A:GoToNearestProfessionSource()
local npc=nav:GetActive(A)
eq(npc.targetType,'npc','farm target replaced by trainer');eq(npc.id,33586,'Argent Tournament trainer')
eq(map.Tar[2],personal,'NPC navigation preserves user target')
f.selectedSpell=999999;A:GoToNearestProfessionSource();eq(nav:GetActive(A).id,npc.id,'failed lookup preserves active target')
UnitGUID=function() return '0xF130008332000001' end
A:ProfessionNPCInteraction()
eq(nav:GetActive(A),nil,'talking to trainer clears owner target')
map.MWI[1].Ove1=fishZone
A:StopProfessionNavigation();eq(#map.Tar,1)
f.selected='999999';A:RefreshGuideVendors();ok(f.farmButton.disabled,'unmapped item cannot create target')
f.selected='2770';A:GoToFarm(f.selected);A:StopProfessionNavigation();drain();eq(#map.Tar,1,'cancel during search')
MortoizeCarboniteRevisited=nil;A:RenderGuideVendor();ok(not f.farmButton:IsShown(),'optional provider')
-- Earthroot has verified spawns but is outside the leveling guide's item table.
MortoizeCarboniteRevisited={ready=true,FarmAtlas=atlas}
assert(not A.professionData.items['2449'] and A:HasFarmSites(2449))
local zone=atlas.farmSites[2449]:match('^(%d+)')
map.MWI[1].Ove1=atlas.farmZones[tonumber(zone)];map.RMI=1;map.MCRMapSampleAt=GetTime()
A:GoToFarm('2449','Earthroot');drain()
ok(map.Tar[1].TaN1:find('Earthroot',1,true),'recipe-only material navigates through native Carbonite')
local kinds={};local sites=0;local items=0
for key,packed in pairs(atlas.farmSites) do
 items=items+1;ok(type(key)=='number' and A:HasFarmSites(key),'farmable recipe ingredient')
 for zone,kind,id,label,x,y in packed:gmatch('(%d+),(%d+),(%d+),(%d+),(%d+),(%d+)') do
  assert(atlas.farmZones[tonumber(zone)] and atlas.farmSources[tonumber(label)] and tonumber(id)>0)
  assert(tonumber(x)>0 and tonumber(x)<10000 and tonumber(y)>0 and tonumber(y)<10000)
  sites=sites+1;kinds[kind]=true
 end
end
local exact=0
for z,bySource in pairs(atlas.farmNodePoints) do
 assert(atlas.farmZones[z])
 for _,packed in pairs(bySource) do
  assert(#packed%8==0)
  for i=1,#packed,8 do
   local x,y=tonumber(packed:sub(i,i+3),16),tonumber(packed:sub(i+4,i+7),16)
   assert(x>0 and x<10000 and y>0 and y<10000)
   exact=exact+1
  end
 end
end
ok(items>=100 and sites>1000 and exact>10000,'bounded farm atlas with shared exact positions loaded')
local function verifyMaterial(item,method,exactZone,sourceName,expected)
 local count=0
 A:Job('verifySources',function() atlas:VisitSites(item,function(v)
  assert(v.kind==method,'incorrect collection method for '..item)
  if exactZone then assert(v.zone==exactZone and v.name==sourceName,'incorrect water or source for '..item) end
  count=count+1
 end) end);drain()
 ok(count>0 and (not expected or count==expected),'verified source count for '..item)
end
verifyMaterial(41809,'Fishing','GrizzlyHills','Glacial Salmon School',71)
verifyMaterial(41806,'Fishing','BoreanTundra','Musselback Sculpin School',25)
verifyMaterial(41813,'Fishing','SholazarBasin','Nettlefish School',48)
verifyMaterial(2770,'Mining');verifyMaterial(2447,'Herbalism')
verifyMaterial(2318,'Skinning');verifyMaterial(33568,'Skinning')
verifyMaterial(43012,'Drop')
for k=1,5 do ok(kinds[tostring(k)],'mapped collection method '..k) end
-- The same provider must also work for ordinary open-water catches without a school.
local commonFish=6291
local coast
atlas:VisitWaterSites(commonFish,function(site)
 if site.zone=='Elwynn' then coast=coast or site end
end)
ok(coast and coast.x>0 and coast.x<1 and coast.y>0 and coast.y<1,'actual shoreline cell in Elwynn')
map.MWI[1].Ove1=coast.zone;map.PlX,map.PlY=map:GWP(1,coast.x*100,coast.y*100)
map.MCRMapSampleAt=GetTime()
A:GoToFarm(commonFish,'Raw Brilliant Smallfish');drain()
local water=map.Tar[1]
ok(water.TaN1:find('Raw Brilliant Smallfish',1,true),'an ordinary fish creates a waypoint')
eq(water.TX1,map.PlX,'closest shore x');eq(water.TY1,map.PlY,'closest shore y')
eq(map.Tar[2],personal,'open-water navigation preserves personal target')
eq(A:FarmAreas(43571),'The Underbelly','Sewer Carp has its indoor catch area')
ok(not A:FarmAreas(41809):find('The Underbelly',1,true),'the sewer is not a salmon source')
A:GoToFarm(43571,'Sewer Carp');drain()
eq(map.Tar[1],water,'area-only lookup does not replace active waypoint')
ok(A.status:find('The Underbelly',1,true),'area-only lookup shows the user the name')
ok(A:FarmAreas(commonFish,3):find('(+',1,true),'long location lists have a compact tooltip')
A:StopProfessionNavigation();eq(#map.Tar,1,'cancel open-water navigation')
MortoizeCarboniteRevisited=nil
ok(not A:HasFarmSites(41809),'Auctions has no private fallback farm database')
return n
