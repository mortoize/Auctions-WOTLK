local function __m(value) local L=_G["Mortoizes_Auctions_DocumentationLocale"];return L and L:Source(value)or value end
local A=MortoizesAuctions
local W=A.BrowseWidgets
function A:GuideStep(route,skill)
 local limit=self:ProfessionGoalLimit(route)
 for _,step in ipairs(self:GoalRouteSteps(route,self:RouteChoices(route),limit)) do if step['end']>skill then return step end end
end
function A:GuideMaterials(step,batch)
 local rows={}
 for id,quantity in pairs(step and step.spell and step.spell.reagents or {}) do
  local info=self.professionData.items[tostring(id)]; local have=GetItemCount and GetItemCount(tonumber(id),false) or self:Have(tostring(id),'bags')
  rows[#rows+1]={key=tostring(id),name=info and info.name or tostring(id),quantity=quantity*batch,have=have or 0}
 end
 table.sort(rows,function(a,b) return a.name<b.name end); return rows
end
-- Keep every route recipe visible, including research/drop recipes without a mapped NPC.
function A:GuideRecipes(route,learned)
 local rows={}
 local limit,target,known=self:ProfessionGoalLimit(route,learned)
 for _,field in ipairs({'steps','alternativeRecipes'}) do
  for _,step in ipairs(field=='steps' and self:GoalRouteSteps(route,self:RouteChoices(route),limit) or route[field] or {}) do
   if not step.start or step.start<limit then rows[#rows+1]={recipe=true,known=self:RouteRecipeKnown(step.spell,route,learned),spell=step.spell and step.spell.id,name=step.spell and step.spell.name or step.recipe or '?',start=step.start,finish=step['end'],detail=step.detail,alternative=field=='alternativeRecipes'} end
  end
 end
 if target then rows[#rows+1]={recipe=true,known=known,spell=target.id,name=target.name,start=target.requires>0 and target.requires or '?',finish=target.requires>0 and target.requires or '?',goal=true} end
 return rows
end
function A:GuideFarmMaterials(f,route,skill,learned)
 local choices=self:RouteChoices(route)
 local panel=self.panels and self.panels.Professions
 local mode=panel and panel.mode and panel.mode.value or 'stocked'
 local cache=f.farmCache
 if cache and cache.route==route and cache.skill==skill and cache.mode==mode and cache.choices==choices then return cache.rows end
 local rows={}
 for _,r in ipairs(self:ProfessionShoppingRows(route,skill,mode,learned,choices)) do
  if self:HasFarmSites(r.key) then
   r.have=GetItemCount and GetItemCount(r.itemId,false) or self:Have(r.key,'bags')
   rows[#rows+1]=r
  end
 end
 f.farmCache={route=route,skill=skill,choices=choices,mode=mode,rows=rows}
 return rows
end
function A:GuideRecipeSourceLabel(spell)
 local trainer,vendor=false,false
 local side=UnitFactionGroup('player')
 for _,source in ipairs(self:GoalRecipeSources(spell)) do
  local v=self.vendorData[source.index]
  if v and (v.faction=='Neutral' or v.faction==side) then
   if source.kind=='trainer' then trainer=true else vendor=true end
  end
 end
 if trainer and vendor then return self:L('Trainer / vendor','Trainer / vendor') end
 if trainer then return 'Trainer' end
 if vendor then return 'Vendor' end
 return self:L('See notes','Lásd megjegyzés')
end
function A:GuidePosition()
 if not SetMapToCurrentZone or not GetCurrentMapAreaID then return end
 local old=GetCurrentMapAreaID(); local floor=GetCurrentMapDungeonLevel and GetCurrentMapDungeonLevel() or 0
 SetMapToCurrentZone(); local map=GetCurrentMapAreaID(); local level=GetCurrentMapDungeonLevel and GetCurrentMapDungeonLevel() or 0
 local x,y=GetPlayerMapPosition('player')
 if old and old>0 then SetMapByID(old); if SetDungeonMapLevel then SetDungeonMapLevel(floor) end end
 return map,level,x,y
end
function A:GuideVendors(item,map,floor,x,y,spell)
 local side=UnitFactionGroup('player'); local out={}
 local sources={}
 if spell then for _,r in ipairs(self:GoalRecipeSources(spell)) do sources[r.index]=r end end
 for index,v in ipairs(self.vendorData or {}) do
  if ((spell and sources[index]) or (not spell and v.items[tonumber(item)]~=nil)) and (v.faction=='Neutral' or v.faction==side) then
   local d
   if v.map==map and v.floor==(floor or 0) and x and y and x>0 and y>0 then d=((v.x-x)*v.width)^2+((v.y-y)*v.height)^2 end
   out[#out+1]={vendor=v,distance=d,source=sources[index]}
  end
 end
 table.sort(out,function(a,b)
  if a.distance~=b.distance then return (a.distance or math.huge)<(b.distance or math.huge) end
  if a.vendor.zone~=b.vendor.zone then return a.vendor.zone<b.vendor.zone end
  if a.vendor.name~=b.vendor.name then return a.vendor.name<b.vendor.name end
  return a.vendor.x<b.vendor.x
 end); return out
end
function A:ShowVendorMap(v)
 if not WorldMapFrame or not SetMapByID or not WorldMapDetailFrame then return end
 self.guideMapVendor=v
 if not self.guideMapPin then
  local pin=CreateFrame('Button',nil,WorldMapDetailFrame); pin:SetSize(20,20); pin:SetFrameLevel(WorldMapDetailFrame:GetFrameLevel()+20)
  local t=pin:CreateTexture(nil,'OVERLAY'); t:SetAllPoints(); t:SetTexture('Interface\\Minimap\\Tracking\\Repair'); self.guideMapPin=pin
  pin:SetScript('OnEnter',function(s)
   local v=A.guideMapVendor; GameTooltip:SetOwner(s,'ANCHOR_RIGHT'); GameTooltip:AddLine(v.name)
   GameTooltip:AddLine(A:L('Profession source','Szakmához kapcsolódó beszerzési hely'),1,1,1); GameTooltip:Show()
  end); pin:SetScript('OnLeave',function() GameTooltip:Hide() end)
  pin:RegisterEvent('WORLD_MAP_UPDATE'); pin:SetScript('OnEvent',function() A:UpdateVendorPin() end)
 end
 ShowUIPanel(WorldMapFrame); SetMapByID(v.map); if SetDungeonMapLevel then SetDungeonMapLevel(v.floor) end; self:UpdateVendorPin()
end
function A:UpdateVendorPin()
 local v=self.guideMapVendor; local pin=self.guideMapPin; if not pin or not v then return end
 local floor=GetCurrentMapDungeonLevel and GetCurrentMapDungeonLevel() or 0
 if GetCurrentMapAreaID()~=v.map or floor~=v.floor then pin:Hide(); return end
 pin:ClearAllPoints(); pin:SetPoint('CENTER',WorldMapDetailFrame,'TOPLEFT',v.x*WorldMapDetailFrame:GetWidth(),-v.y*WorldMapDetailFrame:GetHeight()); pin:Show()
end
function A:OpenProfessionGuideFromOptions()
 local E=ElvUI[1]
 if E.Config_CloseWindow then E:Config_CloseWindow()
 elseif E.Libs and E.Libs.AceConfigDialog then E.Libs.AceConfigDialog:Close('ElvUI') end
 self:OpenTool('guide','launcher')
end
function A:ShowProfessionGuideFromAH(routeId,manualSkill,spell)
 self:ShowProfessionGuide()
 local f=self.professionGuide
 f.route:SetValue(routeId)
 f.manual=manualSkill~=nil
 if manualSkill then f.skill:SetText(manualSkill) end
 f.offset=0
 f.selected=nil
 f.selectedSpell=nil
 f.selectedRecipe=nil
 f.vendors={}
 self:RenderGuideVendor()
 if spell then f:SetDetails(true);f.listMode='recipes' end
 self:RenderProfessionGuide()
 if spell then
  f.selectedSpell=spell;f.vendorOffset=0
  self:RefreshGuideVendors()
 end
 if f.Raise then f:Raise() end
end
function A:ShowProfessionGuide()
 if not self.db then return end
 if self.professionGuide then self.professionGuide.farmCache=nil;self.professionGuide:Show(); self:RenderProfessionGuide(); return end
 local f=CreateFrame('Frame','MortoizesAuctionsProfessionGuide',UIParent); self.professionGuide=f; f.choiceHost=true;f.workshopTheme=true
 f:SetSize(780,600); f:SetClampedToScreen(true); f:SetPoint('CENTER'); f:SetFrameStrata('DIALOG'); f:SetTemplate('Default'); f:EnableMouse(true); f:SetMovable(true); f:RegisterForDrag('LeftButton')
 f:SetScript('OnDragStart',function(s) s:StartMoving() end); f:SetScript('OnDragStop',function(s) s:StopMovingOrSizing() end)
 UISpecialFrames=UISpecialFrames or {}; table.insert(UISpecialFrames,'MortoizesAuctionsProfessionGuide')
 W.label(f,self:L('Profession guide','Szakmaútmutató'),16,-10,240)
 W.button(f,'X',738,-8,28,function() f:Hide() end)
 f.route=self:Choice(f,self:L('Profession / route','Szakma / útvonal'),16,-42,310,function() local t={}; for _,r in ipairs(A.professionData.routes) do t[#t+1]={r.id,A:ProfessionRouteName(r)} end; return t end,self:CurrentProfessionRoute().id,function(id) A:RememberProfessionRoute(id);if A.goalPicker and A.goalPicker:IsShown() and A.goalPicker:GetParent()==f then A:ShowProfessionGoalPicker(f,A:ProfessionRoute(f.route.value)) end;f.manual=false;f.offset=0;f.selected=nil;f.selectedSpell=nil;f.selectedRecipe=nil;f.vendors={};A:RenderProfessionGuide();A:RenderGuideVendor() end)
 f.skill=W.edit(f,self:L('Base skill','Alap skill'),338,-42,90,'1'); f.skill:SetNumeric(true)
 f.skill:SetScript('OnEnterPressed',function(s) s:ClearFocus();f.manual=true;f.offset=0;A:RenderProfessionGuide() end)
 f.skill:HookScript('OnEditFocusGained',function() f.editingSkill=true end)
 f.skill:HookScript('OnEditFocusLost',function() f.editingSkill=false; f.manual=true;f.offset=0;A:RenderProfessionGuide() end)
 W.button(f,self:L('Refresh','Frissítés'),438,-62,100,function() f.manual=false;f.farmCache=nil;A:CaptureSkilletRecipes();A:RequestKnownRecipes();A:RenderProfessionGuide() end)
 f.batch=W.edit(f,self:L('Crafts','Craftok'),550,-42,80,'1'); f.batch:SetNumeric(true)
 f.batch:SetScript('OnEnterPressed',function(s) s:ClearFocus();A:RenderProfessionGuide() end)
 f.batch:HookScript('OnEditFocusLost',function() A:RenderProfessionGuide() end)
 W.button(f,self:L('Open skill','Szakma megnyitása'),640,-62,124,function() local r=A:ProfessionRoute(f.route.value); local name=A:ProfessionSpellName(r); if name and CastSpellByName then CastSpellByName(name) end end)
 f.goalButton=W.button(f,self:L('Shopping goal','Bevásárlási cél'),584,-96,180,function() A:ShowProfessionGoalPicker(f,A:ProfessionRoute(f.route.value)) end)
 f.status=W.label(f,'',16,-99,560,24); f.recipe=W.label(f,'',16,-127,560,28); W.button(f,self:L('Recipe location','Recept beszerzése'),584,-127,180,function() f:SetDetails(true);local route=A:ProfessionRoute(f.route.value);local step=A:GuideStep(route,tonumber(f.skill:GetText()) or 1);f.selected=nil;f.selectedRecipe=nil;local _,target,known=A:ProfessionGoalLimit(route);f.selectedSpell=step and step.spell and step.spell.id or (target and not known and target.id);f.vendorOffset=0;A:RefreshGuideVendors() end); f.note=W.label(f,'',16,-159,714,46);local info=W.button(f,'?',738,-163,26,function() end); info:SetScript('OnEnter',function(b) GameTooltip:SetOwner(b,'ANCHOR_RIGHT');GameTooltip:AddLine(A:L('Recipe notes','Recept megjegyzései'));GameTooltip:AddLine(f.note:GetText(),1,1,1,true);GameTooltip:Show() end);info:SetScript('OnLeave',function() GameTooltip:Hide() end)
 local function selectGuideTab(mode)
  f.listMode=mode;f.offset=0;f.selected=nil;f.selectedSpell=nil;f.selectedRecipe=nil
  f.vendors={};f.vendorOffset=0
  A:RenderGuideVendor();A:RenderProfessionGuide()
 end
 local details=CreateFrame('Frame',nil,f);details:SetAllPoints(f)
 f.details=details
 function f:SetDetails(show)
  A.db.settings.compactGuide=not show
  if show then details:Show() else details:Hide() end
  self:SetHeight(show and 600 or 213)
  self.toggleDetails:SetText(show and A:L('Compact','Kis nézet') or A:L('Details / map','Részletek / térkép'))
 end
 f.startCraft=W.button(f,self:L('Craft to goal','Gyártás a célig'),264,-8,152,function()
  local route=A:ProfessionRoute(f.route.value);local state=A:CraftState(route)
  if state and state.mode=='goal' and state.armed then A:PauseCraftQueue() else A:StartCraftQueue(route,'goal') end
  A:RenderProfessionGuide()
 end)
 f.toggleDetails=W.button(f,'',576,-8,125,function() f:SetDetails(not details:IsShown()) end)
 f.craftButton=W.button(f,self:L('Craft queue','Gyártósor'),425,-8,143,function() A:ShowRecipePicker(f.route.value) end)
 f.materialTab=W.button(details,self:L('Current step','Aktuális lépés'),16,-212,144,function() selectGuideTab('materials') end)
 f.recipeTab=W.button(details,self:L('All route recipes','Útvonal összes receptje'),168,-212,176,function() selectGuideTab('recipes') end)
 f.farmTab=W.button(details,self:L('Farmable route materials','Útvonal farmolható anyagai'),352,-212,235,function() selectGuideTab('farm') end)
 f.browseRecipes=W.button(details,self:L('Recipe browser','Receptböngésző'),595,-212,169,function()
  A:ShowRecipePicker(f.route.value)
  if A.recipePicker and A.recipePicker:IsShown() then f:Hide() end
 end)
 f.nameHeader=W.label(details,'',16,-245,410);f.stockHeader=W.label(details,'',436,-245,170);f.missingHeader=W.label(details,'',636,-245,100)
 f.rows={}; for i=1,6 do
  local row=W.button(details,'',16,-270-(i-1)*24,732,function() end); f.rows[i]=row;row.nameText=W.label(row,'',8,0,402,24);row.stockText=W.label(row,'',420,0,170,24);row.missingText=W.label(row,'',620,0,100,24)
  row:SetScript('OnClick',function() if row.data then f.selected=row.data.key;f.selectedSpell=row.data.spell;f.selectedRecipe=row.data.recipe and row.data or nil;f.vendorOffset=0;A:RefreshGuideVendors() end end)
  row:SetScript('OnEnter',function(s) if row.data then GameTooltip:SetOwner(s,'ANCHOR_RIGHT');if row.data.recipe then GameTooltip:AddLine(row.data.name);GameTooltip:AddLine(A:ProfessionText(row.data.detail or ''),1,1,1,true) else GameTooltip:SetHyperlink(A:ProfessionItemLink(row.data));A:AddFarmTooltip(row.data.key) end;GameTooltip:AddLine(A:L('Click to locate sources','Kattints a beszerzési helyekhez'),1,.82,0);GameTooltip:Show() end end)
  row:SetScript('OnLeave',function() GameTooltip:Hide() end)
 end
 -- The template handler assumes a ScrollFrame parent; this is a pooled row list.
 f.scroll=CreateFrame('Slider',nil,details,'UIPanelScrollBarTemplate');f.scroll:SetScript('OnValueChanged',nil);f.scroll:SetPoint('TOPRIGHT',-8,-270);f.scroll:SetSize(12,140);f.scroll:SetValueStep(1);f.scroll:SetMinMaxValues(0,0);f.scroll:SetValue(0)
 f.scroll:SetScript('OnValueChanged',function(_,v) if f.scrollSync or not f.guideReady then return end;f.offset=math.floor(v);A:RenderProfessionGuide() end)
 f:EnableMouseWheel(true);f:SetScript('OnMouseWheel',function(_,d) f.scroll:SetValue(math.max(0,math.min(math.max(0,#(f.listRows or {})-6),(f.offset or 0)-d))) end)
 f.vendorTitle=W.label(details,self:L('Select a material to locate vendors.','Válassz alapanyagot a kereskedők megkereséséhez.'),16,-421,748,24)
 f.vendorText=W.label(details,'',16,-449,550,48)
 W.button(details,'<',576,-451,30,function() f.vendorOffset=math.max(0,(f.vendorOffset or 0)-1);A:RenderGuideVendor() end)
 W.button(details,'>',614,-451,30,function() f.vendorOffset=math.min(math.max(0,#(f.vendors or {})-1),(f.vendorOffset or 0)+1);A:RenderGuideVendor() end)
 f.mapButton=W.button(details,self:L('Map','Térkép'),652,-451,112,function() local row=f.vendors and f.vendors[(f.vendorOffset or 0)+1]; if row then A:ShowVendorMap(row.vendor) end end)
 f.goToButton=W.button(details,self:L('Go To nearest (Carbonite)','Go To legközelebbi (Carbonite)'),16,-494,340,function() A:GoToNearestProfessionSource() end)
 f.farmButton=W.button(details,self:L('Farm site (Carbonite)','Farmhely (Carbonite)'),556,-494,208,function() A:GoToFarm(f.selected) end)
 f.stopGoTo=W.button(details,self:L('Stop Go To','Go To leállítása'),366,-494,180,function() A:StopProfessionNavigation() end)
 f.goToButton:SetScript('OnEnter',function(b) GameTooltip:SetOwner(b,'ANCHOR_RIGHT');GameTooltip:AddLine(A:L('Carbonite Go To','Carbonite Go To'));GameTooltip:AddLine(A:L('With Carbonite 0.3.17 travel routing enabled: lowest estimated travel cost, including other continents. Otherwise: closest source on this continent by map distance. Faction and city floor are checked; reputation, phase, stock and travel access are not confirmed. Existing navigation points are kept. This point stays active until you speak to the specified NPC or stop it.','Carbonite 0.3.17 bekapcsolt útvonaltervezésével: legkisebb becsült utazási költség, más kontinensre is. Egyébként: a kontinens legközelebbi forrása térképi távolság alapján. Frakciót és városi szintet ellenőrzünk; reputáció, fázis, készlet és útvonal elérhetősége nem igazolt. A meglévő navigációs pontok megmaradnak. Ez a pont a megadott NPC megszólításáig vagy kézi leállításig aktív.'),1,1,1,true);GameTooltip:Show() end);f.goToButton:SetScript('OnLeave',function() GameTooltip:Hide() end)
 W.label(details,self:L('AzerothCore WotLK reference. Warmane stock, reputation and phasing may differ.\nCarbonite uses travel cost when routing is enabled or map distance on the same continent.','AzerothCore WotLK referencia. Warmane-en a készlet, reputáció és fázis eltérhet.\nA Carbonite bekapcsolt útvonaltervezéssel az utazási költséget, egyébként a kontinensen belüli távolságot hasonlítja össze.'),16,-532,748,60)
 f:SetDetails(self.db.settings.compactGuide==false)
 f:SetScript('OnHide',function() if A.choiceMenu and A.choiceMenu:GetParent()==f then A.choiceMenu:Hide() end;GameTooltip:Hide() end)
 for _,event in ipairs({'SKILL_LINES_CHANGED','CHAT_MSG_SKILL','BAG_UPDATE','TRADE_SKILL_UPDATE'}) do f:RegisterEvent(event) end
 f:SetScript('OnEvent',function() f.farmCache=nil;f.dirty=true end)
 f:SetScript('OnUpdate',function(_,dt) f.elapsed=(f.elapsed or 0)+dt;if f.elapsed>.3 and f.dirty then f.elapsed=0;f.dirty=false;A:RenderProfessionGuide() end end)
 f.guideReady=true;self:RenderProfessionGuide()
end
function A:RenderProfessionGuide()
 local f=self.professionGuide;if not f then return end
 local route=self:ProfessionRoute(f.route.value);local detected,learned=self:ProfessionSkill(route)
 local skill=f.manual and (self:Integer(f.skill:GetText(),1,450) or detected) or detected
 if not f.editingSkill then f.skill:SetText(skill) end
 local batch=self:Integer(f.batch:GetText(),1,999) or 1;local step=self:GuideStep(route,skill)
 local goalRank=self:GetProfessionGoal(route)
 f.status:SetText(skill..' / '..(goalRank>0 and goalRank or '?')..' • '..(f.manual and self:L('Manual skill','Kézi skill') or learned and self:L('Detected profession','Felismert szakma') or self:L('Not detected — starting at 1','Nem észlelt szakma — kezdés 1-ről')))
 local run=self:CraftState(route)
 f.startCraft:SetText(run and run.mode=='goal' and run.armed and self:L('Pause crafting','Gyártás szüneteltetése') or self:L('Craft to goal','Gyártás a célig'))
 if run then f.status:SetText(f.status:GetText()..' • '..self:CraftStateText(run.status)) end
 f.recipe:SetText(step and (step.start..'–'..step['end']..' • '..self:ProfessionText(step.recipe or (step.spell and step.spell.name) or '')) or self:GoalStatusText(route,skill,learned))
 if f.currentStep~=step then f.currentStep=step;f.selected=nil;f.selectedSpell=nil;f.selectedRecipe=nil;f.vendors={};f.vendorOffset=0;self:RenderGuideVendor() end
 f.materials=self:GuideMaterials(step,batch);local ready=#f.materials>0
 for _,r in ipairs(f.materials) do if r.have<r.quantity then ready=false end end
 local note=step and self:ProfessionText(step.detail or '') or ''
 if step and step.area then note=step.area..' • '..note end
 if step and step.spell then note=(ready and self:L('Materials ready','Anyagok rendelkezésre állnak') or self:L('Materials missing','Hiányzó anyagok'))..' • '..(self:RouteRecipeKnown(step.spell,route,learned) and self:L('Recipe learned','Megtanult recept') or self:L('Recipe knowledge unconfirmed','A recept ismerete nincs igazolva'))..'\n'..note end
 f.note:SetText(note)
 local recipes=f.listMode=='recipes'
 local farm=f.listMode=='farm'
 f.listRows=recipes and self:GuideRecipes(route,learned) or farm and self:GuideFarmMaterials(f,route,skill,learned) or f.materials
 if farm then
  local found=false
  for _,r in ipairs(f.listRows) do if r.key==f.selected then found=true;break end end
  if not found then
   f.selected=f.listRows[1] and f.listRows[1].key
   f.selectedRecipe=nil;f.selectedSpell=nil;f.vendors={};f.vendorOffset=0
   self:RenderGuideVendor()
  end
  if #f.listRows==0 then f.vendorText:SetText(self:L('No mapped farm materials remain on this route.','Az útvonal hátralévő részén nincs ismert farmhellyel rendelkező anyag.')) end
 end
 f.nameHeader:SetText(recipes and self:L('Recipe','Recept') or self:L('Material','Alapanyag'))
 f.stockHeader:SetText(recipes and self:L('Source','Beszerzés') or self:L('In bags / needed','Táskában / kell'))
 f.missingHeader:SetText(recipes and __m('Skill') or self:L('Missing','Hiányzik'))
 f.offset=math.min(f.offset or 0,math.max(0,#f.listRows-6));f.scrollSync=true;f.scroll:SetMinMaxValues(0,math.max(0,#f.listRows-6));f.scroll:SetValue(f.offset);f.scrollSync=false
 for i,row in ipairs(f.rows) do local r=f.listRows[f.offset+i];row.data=r;if r then row:SetText('');row.nameText:SetText(r.name);row.stockText:SetText(r.recipe and (r.known and self:L('Learned','Megtanulva') or (not r.goal and r.finish<=skill and self:L('Step completed','Lépés teljesítve') or self:GuideRecipeSourceLabel(r.spell))) or r.have..' / '..r.quantity);row.missingText:SetText(r.recipe and ((r.start or '?')..'–'..(r.finish or '?')) or math.max(0,r.quantity-r.have));row:Show() else row:Hide() end end
 if f.selected or f.selectedSpell then self:RefreshGuideVendors() end
end
function A:RefreshGuideVendors()
 local f=self.professionGuide;local map,floor,x,y=self:GuidePosition();f.vendors=self:GuideVendors(f.selected,map,floor,x,y,f.selectedSpell);f.vendorOffset=math.min(f.vendorOffset or 0,math.max(0,#f.vendors-1));self:RenderGuideVendor()
end
function A:RenderGuideVendor()
 local f=self.professionGuide;if f.goToButton then if self:CarboniteMap() then f.goToButton:Show();f.stopGoTo:Show();if f.vendors and #f.vendors>0 then f.goToButton:Enable() else f.goToButton:Disable() end else f.goToButton:Hide();f.stopGoTo:Hide() end end;local row=f.vendors and f.vendors[(f.vendorOffset or 0)+1]
 self:UpdateFarmButton(f.farmButton,f.selected)
 local item=self.professionData.items[tostring(f.selected)];f.vendorTitle:SetText((f.selectedRecipe and f.selectedRecipe.name or f.selectedSpell and self:L('Recipe sources','Receptforrások') or item and item.name or self:L('Select a material or recipe','Válassz alapanyagot vagy receptet')))
 if item and self:HasFarmSites(f.selected) and not row then
  local previous=f.farmDestination
  local nav=self:ProfessionNavigation()
  if previous and nav then
   local site=nav:GetActive(self)
   if not site or site.state~='active' or tostring(site.itemID)~=previous.key then previous=nil end
  end
  local hint=self:CarboniteMap() and self:L('Choose Farm site to navigate to a known gathering or mob location.','A Farmhely gomb ismert gyűjtőhelyhez vagy mobhoz vezet.') or self:L('Farm navigation is available with Carbonite Revisited.','A farmhelyhez a Carbonite Revisited ad útvonalat.')
  local location=self:FarmLocationText(f.selected) or self:FarmAreas(f.selected)
  f.vendorText:SetText(previous and previous.key==tostring(f.selected) and previous.text or location or hint)
  f.mapButton:Disable();return
 end
 if not row then f.vendorText:SetText(f.selectedRecipe and self:ProfessionText(f.selectedRecipe.detail or '')~='' and self:ProfessionText(f.selectedRecipe.detail) or self:L('No verified mapped source. Check the route notes for research, drops or other requirements.','Nincs ellenőrzött térképi forrás. A research, drop és egyéb feltételek az útvonal megjegyzéseiben szerepelhetnek.'));f.mapButton:Disable();return end
 local v=row.vendor;f.mapButton:Enable(); if row.source then f.vendorTitle:SetText((f.selectedRecipe and f.selectedRecipe.name or self:L('Recipe sources','Receptforrások'))..' • '..(row.source.kind=='trainer' and (row.source.learnedWithProfession and self:L('Learned with profession','A szakmával együtt tanulható') or self:L('Trainer','Oktató')) or self:L('Recipe vendor','Receptkereskedő'))) end;f.vendorText:SetText(string.format(__m('%s • %s (%.1f, %.1f)\n%d / %d • %s%s'),v.name,v.zone,v.x*100,v.y*100,(f.vendorOffset or 0)+1,#f.vendors,row.distance and self:L('Current zone','Aktuális zóna') or self:L('Other location','Másik helyszín'),((v.items[tonumber(f.selected)] or (row.source and v.items[row.source.item]) or 0)>0) and self:L(' • Limited stock',' • Korlátozott készlet') or '')..(v.exchanges and v.exchanges[tonumber(f.selected) or (row.source and row.source.item)] and self:L(' • Exchange cost',' • Csereanyag / fizetőeszköz szükséges') or ''))
end
