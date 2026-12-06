local A=MortoizesAuctions
local W=A.BrowseWidgets

function A:GoalStatusText(route,skill,learned)
 local limit,goal,known=self:ProfessionGoalLimit(route,learned)
 if not goal then
  return (skill>=limit and self:L('Target skill reached','A célszint elérve') or self:L('Target skill','Célszint'))..' • '..limit
 end
 if goal.invalid then return self:L('Previous target is not a learnable recipe. Choose a new goal.','A régi cél nem tanulható recept. Válassz új célt.') end
 local name=(GetSpellInfo and GetSpellInfo(goal.id)) or goal.name
 if known then return self:L('Learned','Megtanulva')..' • '..name end
 local rank=self:GetProfessionGoal(route)
 local action=rank==0 and self:L('Learning rank unknown','Ismeretlen tanulási skill') or skill>=limit and self:L('Learn recipe','Recept megtanulása') or self:L('Recipe goal','Receptcél')
 local methods={quest=self:L('Quest','Küldetés'),discovery=self:L('Discovery','Felfedezés'),book=self:L('Teaching item','Receptkönyv'),trainer=self:L('Trainer','Oktató')}
 return action..' • '..name..(rank>0 and ' ('..rank..')' or '')..(methods[goal.source] and ' • '..methods[goal.source] or '')..(goal.fee and ' • '..self:L('Base training fee','Oktatási alapdíj')..' '..self:Money(goal.fee) or '')
end

function A:ShowProfessionGoalPicker(parent,route)
 local f=self.goalPicker
 if not f then
  f=CreateFrame('Frame',nil,parent);f.workshopTheme=true
  self.goalPicker=f
  f:SetSize(452,368);f:SetTemplate('Default');f:SetFrameStrata('DIALOG');f:EnableMouse(true)
  f.title=W.label(f,'',14,-10,390,22)
  W.button(f,'X',410,-9,28,function() f:Hide() end)
  f.status=W.label(f,'',14,-38,424,30)
  f.skill=W.edit(f,self:L('Base skill goal (1–450)','Alap-skill cél (1–450)'),14,-71,172,'450')
  f.skill:SetNumeric(true);f.skill:SetMaxLetters(3)
  local function save(kind,value,rank)
   local host=f:GetParent()
   local current=host.route and A:ProfessionRoute(host.route.value) or host==A.recipePicker and A:WorkshopRoute(host.profession.value,host.routeId)
   if current and current~=f.route then
    return A:ShowProfessionGoalPicker(host,current)
   end
   if A:SaveProfessionGoal(f.route,kind,value,rank) then f:Hide()
   else f.status:SetText(A:L('Enter a whole skill level from 1 to 450.','Adj meg egy egész skillértéket 1 és 450 között.')) end
  end
  local function apply()
   local value=f.skill:GetText()
   if f.pendingRecipe then save('recipe',f.pendingRecipe.id,value~='' and value or nil)
   else save('skill',value) end
  end
  f.apply=W.button(f,self:L('Set skill goal','Skillcél mentése'),200,-91,238,apply)
  f.skill:SetScript('OnEnterPressed',apply)
  f.search=W.edit(f,self:L('Learn a recipe — search by name or spell ID','Recept megtanulása — név vagy spell ID'),14,-127,424,'')
  f.rows={}
  local function display()
   local total=#f.matches
   local pages=math.max(1,math.ceil(total/5))
   f.page=math.max(1,math.min(f.page,pages))
   for i,b in ipairs(f.rows) do
    b.recipe=f.matches[(f.page-1)*5+i]
    if b.recipe then b:SetText(b.recipe.name..'  •  '..(b.recipe.requires>0 and b.recipe.requires or '?')..'  •  #'..b.recipe.id);b:Show() else b:Hide() end
   end
   f.pageText:SetText(total==0 and A:L('No matching recipe','Nincs találat') or f.page..' / '..pages)
   if f.page==1 then f.prev:Disable() else f.prev:Enable() end
   if f.page==pages then f.next:Disable() else f.next:Enable() end
  end
  for i=1,5 do
   local b=W.button(f,'',14,-181-(i-1)*29,424,function(button)
    if not button.recipe then return end
    if button.recipe.requires==0 then
     f.pendingRecipe=button.recipe;f.skill:SetText('');f.search:ClearFocus()
     f.title:SetText(button.recipe.name)
     f.status:SetText(A:L('Unknown learning rank. Enter it, or leave blank to track learning.','Ismeretlen tanulási skill. Megadhatod, vagy üresen hagyhatod.'))
     f.apply:SetText(A:L('Save recipe goal','Receptcél mentése'))
    else save('recipe',button.recipe.id) end
   end)
   f.rows[i]=b
  end
  f.prev=W.button(f,'<',14,-334,38,function() f.page=f.page-1;display() end)
  f.next=W.button(f,'>',400,-334,38,function() f.page=f.page+1;display() end)
  f.pageText=W.label(f,'',64,-336,320,22)
  function f:Filter()
   local query=self.search:GetText():lower()
   self.matches={};self.page=1
   for _,entry in ipairs(self.recipes) do
    if query=='' or entry.search:find(query,1,true) or tostring(entry.id)==query then self.matches[#self.matches+1]=entry end
   end
   display()
  end
  f.search:SetScript('OnTextChanged',function() if f.recipes then f:Filter() end end)
  f:SetScript('OnHide',function() f.skill:ClearFocus();f.search:ClearFocus() end)
 end
 f:SetParent(parent);f:ClearAllPoints();f:SetPoint('CENTER',parent,'CENTER')
 self:RememberProfessionRoute(route.id)
 f.route=route;f.pendingRecipe=nil;f.apply:SetText(self:L('Set skill goal','Skillcél mentése'))
 local skill,learned=self:ProfessionSkill(route)
 f.title:SetText(self:L('Shopping goal','Bevásárlási cél')..' • '..self:ProfessionRouteName(route))
 f.status:SetText(self:GoalStatusText(route,skill,learned))
 local savedRank=self:GetProfessionGoal(route)
 f.skill:SetText(savedRank>0 and tostring(savedRank) or '')
 f.recipes={}
 local recipes=self:GoalRecipes(route)
 local function add(id,recipe)
  local name=(GetSpellInfo and GetSpellInfo(id)) or recipe.name
  f.recipes[#f.recipes+1]={id=id,name=name,requires=recipe.requires,search=(name..' '..recipe.name):lower()}
 end
 for id,recipe in pairs(recipes) do add(id,recipe) end
 for id in pairs(self:OwnRecipes()) do
  if type(id)=='number' and not recipes[id] then
   local recipe=self:CharacterGoalRecipe(route,id)
   if recipe then add(id,recipe) end
  end
 end
 table.sort(f.recipes,function(a,b) if a.requires~=b.requires then return (a.requires==0 and 999 or a.requires)<(b.requires==0 and 999 or b.requires) end;if a.name~=b.name then return a.name<b.name end;return a.id<b.id end)
 f.search:SetText('');f:Filter();f:Show()
 if f.Raise then f:Raise() end
end
