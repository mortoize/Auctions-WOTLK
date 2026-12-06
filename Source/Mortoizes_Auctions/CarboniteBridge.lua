-- Optional adapter for Mortoize's Carbonite Revisited native Go To, with optional 0.3.17 travel costs.
-- Reads its map calibration; never copies profiles or changes gather/quest data.
local A=MortoizesAuctions
local function finite(v) return type(v)=='number' and v==v and v~=math.huge and v~=-math.huge end
function A:ProfessionNavigation()
 local m=MortoizeCarboniteRevisited
 local nav=m and not m.blocked and m.Navigation
 if nav and nav.Farm and nav.NPC and nav.GetActive and nav.Stop then return nav end
end
function A:CarboniteMap()
 local mcr=MortoizeCarboniteRevisited
 if not mcr or mcr.blocked or not mcr.ready or not Nx or not Nx.Map or type(Nx.Map.GeM)~='function' then return end
 local map=Nx.Map:GeM(1)
 if map and type(map.GWP)=='function' and type(map.STXY)=='function' and type(map.CTO)=='function' and type(map.MWI)=='table' and type(map.Tar)=='table' then return map end
end
function A:CarboniteVendorMap(map,v)
 if not v or not finite(v.x) or not finite(v.y) or v.x<0 or v.x>1 or v.y<0 or v.y>1 or type(v.zone)~='string' then return end
 local file=v.zone:lower();local found
 for id,entry in pairs(map.MWI) do
  if type(entry)=='table' and type(entry.Ove1)=='string' and entry.Ove1:lower()==file and (entry.MaL1 or 0)==(v.floor or 0) then
   if found then return end -- ambiguous calibration is not a valid target
   if finite(entry[1]) and entry[1]>0 and finite(entry[4]) and finite(entry[5]) then found=id end
  end
 end
 return found
end
function A:NearestCarboniteVendor(rows,visit)
 local map=self:CarboniteMap();if not map then return nil,self:L('Carbonite Revisited is not ready.','A Carbonite Revisited nem áll készen.') end
 local current=map.MWI[map.RMI]
 if map.MCRPositionReady~=true or not finite(map.PlX) or not finite(map.PlY) or not finite(map.MCRMapSampleAt) or GetTime()-map.MCRMapSampleAt>3 or GetTime()<map.MCRMapSampleAt or not current or not current.Con then
  return nil,self:L('Current position unavailable. Close the world map and try again.','Az aktuális helyzet nem ismert. Csukd be a világtérképet, és próbáld újra.')
 end
 local travel=MortoizeCarboniteRevisited.Travel
 local routing=travel and type(travel.Estimate)=='function' and Nx.Tra and Nx.Tra.GOp and Nx.Tra.GOp.MapRouteUse
 local best,bestDistance,bestMap,bestX,bestY
 local playerMap,playerX,playerY=map.RMI,map.PlX,map.PlY
 local side=UnitFactionGroup('player')
 local zones={}
 local source,sourceMap
 local function consider(row,spotX,spotY)
  local v=row.vendor
  if source~=v then
   source=v
   local key=v.zone..':'..(v.floor or 0)
   local id=zones[key]
   if id==nil then id=self:CarboniteVendorMap(map,v) or false;zones[key]=id end
   local entry=id and map.MWI[id]
   sourceMap=id
   if not entry or not entry.Con or (not routing and entry.Con~=current.Con)
    or (v.faction~='Neutral' and v.faction~=side)
    or (entry.Ove1==current.Ove1 and (entry.MaL1 or 0)~=(current.MaL1 or 0)) then sourceMap=nil end
  end
  if not sourceMap then return false end
  local vx,vy=spotX or v.x,spotY or v.y
  if finite(vx) and finite(vy) and vx>=0 and vx<=1 and vy>=0 and vy<=1 then
   local x,y=map:GWP(sourceMap,vx*100,vy*100)
   if finite(x) and finite(y) then
    local distance
    if routing then distance=travel:Estimate(playerMap,playerX,playerY,sourceMap,x,y)
    else distance=(x-playerX)^2+(y-playerY)^2 end
    if finite(distance) and (not bestDistance or distance<bestDistance) then
     best,bestDistance,bestMap,bestX,bestY=row,distance,sourceMap,spotX,spotY
    end
   end
  end
  return true
 end
 if visit then visit(consider,map) else for _,row in ipairs(rows or {}) do consider(row) end end
 if map.RMI~=playerMap then return nil,self:L('Your zone changed. Select the destination again.','Zónát váltottál. Válaszd ki újra a célt.') end
 if not best and routing then return nil,self:L('No known travel route to the mapped sources.','Nincs ismert útvonal a térképezett forrásokhoz.') end
 if not best then return nil,self:L('No mapped source on this continent and compatible floor.','Ezen a kontinensen és megfelelő szinten nincs térképezett forrás.') end
 if bestX then
  best={vendor=self:Copy(best.vendor)};best.vendor.x=bestX;best.vendor.y=bestY
 end
 return best,nil,map,bestMap
end
function A:SetProfessionWaypoint(map,id,v,label)
 -- Repeated clicks reuse our existing point. Other Carbonite targets survive.
 local existing
 for i,target in ipairs(map.Tar) do if target==self.carboniteProfessionTarget then existing=i;break end end
 local key=table.concat({v.kind or 'vendor',v.id,id,v.x,v.y,label},':')
 if existing and self.carboniteProfessionKey==key then map:CTO(existing,1)
 else
  local target=map:STXY(id,v.x*100,v.y*100,label,true)
  if not target then self:Notify(self:L('Carbonite could not create the point.','A Carbonite nem tudta létrehozni a pontot.'));return end
  if existing then table.remove(map.Tar,existing) end
  if not v.kind then target.Rad=-1 end
  self.carboniteProfessionTarget=target;self.carboniteProfessionKey=key;map:CTO(-1,1)
 end
 return true
end
function A:GoToNearestProfessionSource()
 self.jobs.farmRoute=nil
 local f=self.professionGuide;if not f then return end
 self:RefreshGuideVendors()
 local nav=self:ProfessionNavigation()
 if nav then
  local candidates={}
  for i,row in ipairs(f.vendors) do candidates[i]=row.vendor end
  local destination=nav:NPC(candidates,{owner=self})
  if destination.state~='active' then return self:Notify(self:NavigationIssue(destination)) end
  local v=candidates[destination.candidateIndex]
  self:ClearProfessionVendorTarget()
  self.carboniteProfessionVendor=v;self.lastProfessionVendor=v
  f.farmDestination=nil;f.vendorOffset=destination.candidateIndex-1
  self:RenderGuideVendor()
  return self:Notify(v.name..' • '..v.zone..string.format(' %.1f, %.1f',destination.x*100,destination.y*100))
 end
 local row,why,map,id=self:NearestCarboniteVendor(f.vendors)
 if not row then return self:Notify(why) end
 local v=row.vendor
 if not self:SetProfessionWaypoint(map,id,v,self:L('Profession: ','Szakma: ')..v.name) then return end
 self:StopFarmRoute()
 self.carboniteProfessionVendor=v;self.lastProfessionVendor=v
 for i,r in ipairs(f.vendors) do if r==row then f.vendorOffset=i-1;break end end
 self:RenderGuideVendor()
 self:Notify(self:L('Carbonite Go To: ','Carbonite Go To: ')..v.name..' • '..v.zone..string.format(' %.2f, %.2f [NPC %d]',v.x*100,v.y*100,v.id))
end

-- A vendor is reached by talking to that NPC, not by passing a nearby mailbox.
function A:StopProfessionNavigation()
 self:StopFarmRoute()
 self:ClearProfessionVendorTarget()
 if self.professionGuide then self.professionGuide.farmDestination=nil;self:RenderGuideVendor() end
end
function A:ClearProfessionVendorTarget()
 local map=self:CarboniteMap();local target=self.carboniteProfessionTarget
 if map and target then
  for i,t in ipairs(map.Tar) do if t==target then table.remove(map.Tar,i);map.Tra1={};map.UTD1=0;break end end
 end
 self.carboniteProfessionTarget=nil;self.carboniteProfessionKey=nil;self.carboniteProfessionVendor=nil
end
function A:ProfessionNPCInteraction()
 local v=self.carboniteProfessionVendor;if not v or not UnitGUID then return end
 local nav=self:ProfessionNavigation()
 if nav then
  local active=nav:GetActive(self)
  if not active or active.state~='active' or active.targetType~='npc' or active.id~=v.id then return end
 end
 local guid=UnitGUID('npc');local hex=type(guid)=='string' and guid:match('^0[xX][fF]13[05](%x%x%x%x%x%x)')
 if hex and tonumber(hex,16)==v.id then self:StopProfessionNavigation() end
end
function A:VendorNavigationInfo()
 local nav=self:ProfessionNavigation()
 if nav then
  local site=nav:GetActive(self)
  if site then
   local status=site.state=='last-known' and self:L('Last known','Utolsó ismert') or site.current and self:L('Active','Aktív') or self:L('Queued','Sorban áll')
   return self:Notify(string.format('%s • %s • %s %.2f, %.2f%s',status,site.label,site.zone,site.x*100,site.y*100,site.routeIssue and ' • '..self:NavigationIssue({reason=site.routeIssue}) or ''))
  end
  return self:Notify(self:L('No active profession navigation point.','Nincs aktív szakmás navigációs pont.'))
 end
 local v=self.carboniteProfessionVendor or self.lastProfessionVendor
 if not v then return self:Notify(self:L('No active profession navigation point.','Nincs aktív szakmás navigációs pont.')) end
 local map=self:CarboniteMap();local target=self.carboniteProfessionTarget
 local active=target~=nil and map~=nil and map.Tar[1]==target
 local x,y
 if map and target and map.GZP then x,y=map:GZP(target.MaI,target.TMX or target.TX1,target.TMY or target.TY1) end
 self:Notify(string.format('%s | NPC %d / spawn %s | %s floor %d: %.3f, %.3f | AC map %s: %s, %s, %s | Carbonite %s: %s, %s | active=%s | radius=%s',v.name,v.id,tostring(v.spawn),v.zone,v.floor,v.x*100,v.y*100,tostring(v.world),tostring(v.worldX),tostring(v.worldY),tostring(v.worldZ),tostring(target and target.MaI),tostring(x),tostring(y),tostring(active),tostring(target and target.Rad)))
 local area,floor,px,py=self:GuidePosition()
 self:Notify(string.format('Player map %s / floor %s: %s, %s | target NPC: %s | GUID: %s',tostring(area),tostring(floor),px and string.format('%.3f',px*100) or '?',py and string.format('%.3f',py*100) or '?',tostring(UnitName and UnitName('target')),tostring(UnitGUID and UnitGUID('target'))))
end
