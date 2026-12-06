local A=MortoizesAuctions
local function provider()
 local mcr=MortoizeCarboniteRevisited
 local atlas=mcr and not mcr.blocked and mcr.FarmAtlas
 if atlas and type(atlas.Navigate)=='function' then return atlas end
end
function A:HasFarmSites(key)
 local atlas=provider()
 return atlas and atlas:HasLocations(key) or false
end
function A:FarmAreas(key,limit)
 local atlas=provider()
 if not atlas then return end
 local areas,seen={},{}
 atlas:VisitFishingAreas(key,function(_,name)
  if not seen[name] then areas[#areas+1]=name;seen[name]=true end
 end)
 if limit and #areas>limit then return table.concat(areas,', ',1,limit)..' (+'..(#areas-limit)..')' end
 if #areas>0 then return table.concat(areas,', ') end
end

function A:FarmLocationText(key)
 local atlas=provider()
 if not atlas or not atlas:HasLocations(key) then return end
 local name,zone,x,y=atlas:Sample(key)
 if name then return string.format('%s • %s • %s (%.1f, %.1f)',self:L('Example site','Példahely'),name,zone,x,y) end
end
function A:AddFarmTooltip(key)
 if not self:HasFarmSites(key) then return end
 local sample=self:FarmLocationText(key)
 if sample then GameTooltip:AddLine(sample,.75,1,.75,true) end
 local areas=self:FarmAreas(key,6)
 if areas then GameTooltip:AddLine(self:L('Fishing areas','Horgászterületek')..' • '..areas,.8,.9,1,true) end
end

local errors={
 unmapped={'No verified farm site for this material.','Ehhez az anyaghoz nincs ellenőrzött farmhely.'},
 unavailable={'Carbonite Revisited is not ready.','A Carbonite Revisited nem áll készen.'},
 position={'Current position unavailable. Try again in a moment.','Az aktuális helyzet még nem ismert. Próbáld újra egy pillanat múlva.'},
 unreachable={'No known route to these sources from here.','Innen nincs ismert útvonal ezekhez a forrásokhoz.'},
 waypoint={'Carbonite could not create the point.','A Carbonite nem tudta létrehozni a pontot.'},
}
function A:NavigationIssue(result)
 local reason=result.reason or result.routeIssue
 local extra={
  floor={'Check the map floor.','Ellenőrizd a térképszintet.'},
  routing_disabled={'Enable Carbonite travel routing for this destination.','Ehhez a célhoz kapcsold be a Carbonite útvonaltervezését.'},
  no_school={'No verified fishing school.','Nincs igazolt halraj.'},
  area={'Only the fishing area is known.','Csak a horgászterület ismert.'},
 }
 local msg=errors[reason] or extra[reason]
 return msg and self:L(unpack(msg)) or result.message or reason or self:L(unpack(errors.unavailable))
end
function A:StopFarmRoute()
 self.jobs.farmRoute=nil
 local nav=self:ProfessionNavigation()
 if nav then nav:Stop(self);return end
 local atlas=provider()
 if atlas then atlas:StopNavigation(self) end
end

function A:GoToFarm(key,name)
 local atlas=provider()
 if not atlas then return self:Notify(self:L(unpack(errors.unavailable))) end
 local item=self.professionData.items[tostring(key)]
 self.status=self:L('Looking for a farm site…','Farmhely keresése…');self:Dirty()
 self:Job('farmRoute',function()
  local options={owner=A,name=name or (item and item.name),
   waterLabel=A:L('Open water near shore','Partközeli nyílt víz'),dropLabel=A:L('Mob drop','Zsákmány'),
   schoolLabel=A:L('Fishing school','Halraj'),checkpoint=function() A:Yield() end}
  local v,reason,result
  local nav=A:ProfessionNavigation()
  if nav then
   result=nav:Farm(tonumber(key),options)
   if result.state=='active' then v=result else reason=result.reason end
  else v,reason=atlas:Navigate(key,options) end
  if not v then
   local areas=A:FarmAreas(key)
   local message=result and A:NavigationIssue(result) or (errors[reason] and A:L(unpack(errors[reason])))
   if areas then
    local label=A:L('Fishing areas','Horgászterületek')..' • '..areas
    message=message and (message..' • '..label) or label
   end
   return A:Notify(message or A:L(unpack(errors.unmapped)))
  end
  A:ClearProfessionVendorTarget();A.lastProfessionVendor=nil
  local origin=v.observed and 'AzerothCore + Carbonite' or 'AzerothCore'
  local message=string.format('%s • %s %.1f, %.1f • %s',v.label,v.zone,v.x*100,v.y*100,origin)
  local guide=A.professionGuide
  if guide and tostring(guide.selected)==tostring(key) then
   guide.farmDestination={key=tostring(key),text=message};A:RenderGuideVendor()
  end
  A:Notify(message)
 end)
end

function A:UpdateFarmButton(button,key)
 if not provider() or not self:CarboniteMap() then button:Hide();return end
 button:Show()
 if self:HasFarmSites(key) then button:Enable() else button:Disable() end
end
