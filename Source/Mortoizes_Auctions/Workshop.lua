local function __m(value) local L=_G["Mortoizes_Auctions_DocumentationLocale"];return L and L:Source(value)or value end
local A=MortoizesAuctions
local W=A.BrowseWidgets
function A:WorkshopRoute(name,id)
 local requested=id and self:ProfessionRoute(id)
 if requested and (requested.baseProfession or requested.name)==name then return requested end
 for _,route in ipairs(self.professionData.routes) do if route.name==name then return route end end
end
local function routeOf(f) return A:WorkshopRoute(f.profession.value,f.routeId) end
function A:BuildWorkshop(f)
 local panel=W.box(f,399,-38,306,584)
 self.workshop=panel
 local function button(text,x,y,width,action) return W.button(panel,text,x,y,width,action) end
 panel.title=W.label(panel,'',10,-9,146);self:UIFont(panel.title,13,'gold')
 panel.switch=button('',158,-5,138,function() panel.goalView=not panel.goalView;panel.offset=0;A:RenderWorkshop(f) end)
 panel.summary=W.label(panel,'',10,-38,285,24)
 panel.empty=W.label(panel,self:L('Select a recipe and add it to the queue.','Válassz receptet, majd kattints a Sorba tesz gombra.'),20,-106,266,50)
 panel.empty:SetJustifyH('CENTER');panel.empty:SetTextColor(.68,.68,.68)
 panel.rows={}
 for i=1,6 do
  local b=button('',10,-82-(i-1)*25,286,function(b) if b.index then panel.selected=b.index;A:RenderWorkshop(f) end end)
  panel.rows[i]=b
 end
 panel:EnableMouseWheel(true)
 panel:SetScript('OnMouseWheel',function(_,d) panel.offset=math.max(0,(panel.offset or 0)-d);A:RenderWorkshop(f) end)
 local function edit(action)
  if A:EditCraftQueue(routeOf(f),panel.selected,action) then
   panel.selected=math.max(1,panel.selected+(action=='up' and -1 or action=='down' and 1 or 0));A:RenderWorkshop(f)
  end
 end
 panel.up=button(self:L('Up','Fel'),10,-236,38,function() edit('up') end)
 panel.down=button(self:L('Down','Le'),54,-236,38,function() edit('down') end)
 panel.remove=button(self:L('Remove','Törlés'),99,-236,78,function() edit('remove') end)
 panel.add=button(self:L('Add to queue','Sorba tesz'),184,-236,112,function()
  if A:QueueWorkshopRecipe(routeOf(f),f.selectedIndex,f.count:GetText()) then panel.goalView=false;A:RenderWorkshop(f) end
 end)
 panel.run=button(self:L('Start / resume','Indítás / folytatás'),10,-269,173,function() panel.goalView=false;A:StartCraftQueue(routeOf(f),'manual');A:RenderWorkshop(f) end)
 panel.pause=button(self:L('Pause','Szünet'),190,-269,106,function() A:PauseCraftQueue();A:RenderWorkshop(f) end)
 panel.export=button(self:L('Queue materials to shopping list','Sor anyagai a bevásárlólistára'),10,-301,286,function() A:ExportCraftQueue(routeOf(f)) end)
 local function create(all)
  local route=routeOf(f)
  local count=all and A:QueueMaximum(route,f.selectedIndex) or f.count:GetText()
  if A:QueueWorkshopRecipe(route,f.selectedIndex,count,all) then panel.goalView=false;A:StartCraftQueue(route,'manual');A:RenderWorkshop(f) end
 end
 panel.create=button(self:L('Create','Elkészítés'),10,-329,138,function() create(false) end)
 panel.createAll=button(self:L('Create all','Összes készítése'),155,-329,141,function() create(true) end)
 local goalTitle=W.label(panel,self:L('Level profession to goal','Szakmahúzás a célig'),10,-359,280);self:UIFont(goalTitle,nil,'gold')
 panel.goal=W.label(panel,'',10,-379,286,46)
 panel.nextCraft=W.label(panel,'',10,-428,286,50)
 panel.choose=button(self:L('Change goal','Cél módosítása'),10,-486,130,function() A:ShowProfessionGoalPicker(f,routeOf(f)) end)
 panel.auto=button(self:L('Craft to goal','Gyártás a célig'),146,-486,150,function()
  panel.goalView=true;A:StartCraftQueue(routeOf(f),'goal');A:RenderWorkshop(f)
 end)
 panel.guide=button(self:L('Profession guide','Szakmaútmutató'),10,-526,140,function() A:ShowProfessionGuideFromAH(routeOf(f).id) end)
 panel.open=button(self:L('Open profession','Szakma megnyitása'),156,-526,140,function()
  local r=routeOf(f)
  if r and CastSpellByName and not (InCombatLockdown and InCombatLockdown()) then
   local name=A:ProfessionSpellName(r);if name then CastSpellByName(name) end
  end
 end)
 panel.addAll=button(self:L('Queue all','Mind sorba'),10,-555,95,function()
  local route=routeOf(f)
  if A:QueueWorkshopRecipe(route,f.selectedIndex,A:QueueMaximum(route,f.selectedIndex),true) then panel.goalView=false;A:RenderWorkshop(f) end
 end)
 panel.clear=button(self:L('Clear queue','Sor ürítése'),110,-555,87,function()
  if A:EditCraftQueue(routeOf(f),nil,'clear') then panel.selected=1;panel.offset=0;A:RenderWorkshop(f) end
 end)
 panel.supplies=button(self:L('Supplies','Beszerzés'),202,-555,94,function() A:ShowQueueSupplies() end)
 panel:SetScript('OnUpdate',function()
  if panel.dirty and f:IsShown() then panel.dirty=nil;A:RenderWorkshop(f) end
 end)
end
local function enable(b,yes) if yes then b:Enable() else b:Disable() end end
function A:RenderWorkshop(f)
 local p=self.workshop
 if not p or not f.ready then return end
 local route=routeOf(f)
 if not route then p:Hide();return end
 p:Show()
 if p.route~=route then
  p.route=route;p.selected=1;p.offset=0;self:RememberProfessionRoute(route.id)
  if self.goalPicker and self.goalPicker:IsShown() and self.goalPicker:GetParent()==f then self:ShowProfessionGoalPicker(f,route) end
 end
 local q=self:CraftQueue(route)
 p.offset=math.min(p.offset,math.max(0,#q-6))
 p.selected=math.max(1,math.min(p.selected,#q))
 local s=self:CraftState(route)
 local busy=s and (s.armed or s.cast)
 local row,state,requested=self:NextCraft(route,'goal')
 local preview=p.goalView and self:CraftPreview(route,row,state,requested)
 p.title:SetText(p.goalView and self:L('Leveling queue','Szakmahúzó sor') or self:L('Craft queue','Gyártósor'))
 p.switch:SetText(p.goalView and self:L('Manual queue','Kézi gyártósor') or self:L('Leveling queue','Szakmahúzó sor'))
 if not p.goalView and #q==0 then p.empty:Show() else p.empty:Hide() end
 local editable=not p.goalView and not (s and s.mode=='manual' and busy)
 local active=self:ActiveCraftQueue()
 for i,b in ipairs(p.rows) do
  local index=p.offset+i;local entry=q[index]
  if preview then
   local r=preview[i];b.index=nil
   if r then b:SetText(r.hint..'  •  '..r.name);b:Show() else b:Hide() end
  elseif entry then
   local recipe=self:RecipeByID(entry.id)
   b.index=index;b:SetText((p.selected==index and '> ' or '')..entry.count..__m(' × ')..(recipe and recipe.name or '#'..entry.id));b:Show()
  else b:Hide() end
 end
 p.summary:SetText(s and ((s.mode=='goal' and self:L('Skill goal','Skillcél') or self:L('Queue','Gyártósor'))..' • '..self:CraftStateText(s.status)) or self:L('Queued recipes','Sorba tett receptek')..' • '..#q)
 local rank,learned=self:ProfessionSkill(route)
 p.goal:SetText(self:GoalStatusText(route,rank,learned))
 local name=row and row.name or requested and requested.name
 p.nextCraft:SetText(self:CraftStateText(state)..(name and ' • '..name or ''))
 enable(p.clear,editable and #q>0);enable(p.addAll,type(f.selectedIndex)=='number' and self:QueueMaximum(route,f.selectedIndex)>0)
 enable(p.up,editable and p.selected>1);enable(p.down,editable and p.selected<#q);enable(p.remove,editable and #q>0)
 enable(p.run,#q>0 and not (active and active.cast) and not (s and s.mode=='manual' and s.armed))
 enable(p.auto,learned and state~='done' and state~='rankUnknown' and state~='gather' and not (active and active.cast) and not (s and s.mode=='goal' and s.armed))
 enable(p.pause,busy);enable(p.export,#q>0)
 enable(p.create,not busy and type(f.selectedIndex)=='number' and self:Integer(f.count:GetText(),1,2000))
 enable(p.createAll,not busy and type(f.selectedIndex)=='number' and self:QueueMaximum(route,f.selectedIndex)>0)
 enable(p.add,type(f.selectedIndex)=='number' and self:Integer(f.count:GetText(),1,2000))
end
