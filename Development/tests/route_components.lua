local A=MortoizesAuctions
local checks=0
local function check(v,msg) assert(v,msg);checks=checks+1 end
local function eq(v,w,msg) check(v==w,msg..' expected '..tostring(w)..', got '..tostring(v)) end
INIT();drain();A:Event('AUCTION_HOUSE_SHOW');drain();A:ShowWindow('Professions')
local p=A.panels.Professions
local char=A.db.characters[A:Character()]
local function inventory(bags,bank,pending)
 char.bags=bags or {};char.bank=bank or {};p.acquired=pending or {};char.professionPending=p.acquired
end
local function amounts(route,skill,mode,choices)
 local rows,used=A:ProfessionShoppingRows(route,skill,mode,true,choices)
 local net={}
 for _,row in ipairs(rows) do
  assert(not net[row.key] and row.quantity>0,'duplicate or nonpositive shopping row')
  net[row.key]=A:ProfessionNeed(row)
 end
 return net,used
end

-- Independent cost reductions on actual recipes from several professions.
local examples={
 {'171',55,'118','2447',5}, {'164',90,'3478','2836',10},
 {'202',50,'4359','2840',5}, {'773',15,'37101','39151',5},
 {'755',170,'20963','3860',10}, {'165',30,'2318','2934',15},
 {'186',70,'2840','2770',5}, {'197',50,'2996','2589',10}
}
for _,e in ipairs(examples) do
 local r=A:ProfessionRoute(e[1])
 for _,mode in ipairs({'expected','stocked'}) do
  inventory();local original=amounts(r,e[2],mode)
  inventory({[e[3]]=2},{[e[3]]=2},{[e[3]]=1})
  local revised=amounts(r,e[2],mode)
  eq((original[e[4]] or 0)-(revised[e[4]] or 0),e[5],r.name..' credits nested stock')
  eq(revised[e[3]] or 0,0,r.name..' never bids for covered intermediate')
 end
end
local enchanting=A:ProfessionRoute('333')
inventory();local none=amounts(enchanting,299,'expected')
inventory(nil,{['22462']=1});local withRod,used=amounts(enchanting,299,'expected')
check((none['22461'] or 0)==0 and (none['16206'] or 0)>0,'empty stock reconstructs lower rod')
eq(withRod['16206'] or 0,0,'banked Runed Adamantite Rod covers the lower upgrade chain')
eq(withRod['22462'] or 0,0,'owned rod available exactly once')
local engineering=A:ProfessionRoute('202')
inventory();local before=amounts(engineering,50,'expected')
inventory({['6219']=1});local withTool=amounts(engineering,50,'expected')
eq(before['2840']-withTool['2840'],6,'Arclight Spanner only needs to be made once')

inventory(nil,{['2840']=4});local smelted=amounts(engineering,50,'expected')
eq(before['2840']-smelted['2840'],4,'bars previously smelted with Mining are credited to Engineering from the bank')

-- Full inventory saturation for every original and substituted route at each of its step boundaries.
-- Filled items are exclusively recipe outputs. No raw materials or recipe books are furnished.
local paths=0
for _,r in ipairs(A.professionData.routes) do
 for i=0,#r.alternativeRecipes do
  local choices=i>0 and {i} or nil
  local steps=A:RouteSteps(r,choices)
  local stock={}
  local function output(spell)
   if spell then for id in pairs(spell.out) do stock[id]=5000 end end
  end
  for _,step in ipairs(steps) do output(step.spell) end
  for _,spell in ipairs(r.components) do output(spell) end
  for _,step in ipairs(r.auxiliary) do output(step.spell) end
  for _,step in ipairs(steps) do
   for _,mode in ipairs({'stocked','expected'}) do
    inventory();local empty=amounts(r,step.start,mode,choices)
    inventory(nil,stock);local full=amounts(r,step.start,mode,choices)
    for key,n in pairs(full) do
     assert(n<=(empty[key] or 0),'stock increased shopping need '..r.id..'/'..key)
     if stock[key] then assert(n==0,'buying owned component '..r.id..'/'..key) end
    end
    checks=checks+1
   end
  end
  local done=amounts(r,450,'expected',choices)
  check(not next(done),'no shopping after completion')
  paths=paths+1
 end
end
eq(paths,77,'15 route profiles plus 62 researched substitutions')

-- Compare the live planner to all imported primary totals. Expand only items that the
-- workbook left as purchases despite a preceding recipe. Supply the rod the workbook assumes.
local expand={
 ['164']={['3478']={'2836',2}}, ['202']={['4359']={'2840',1}},
 ['165']={['2318']={'2934',3}}, ['186']={['2840']={'2770',1},['3576']={'2771',1}}
}
for _,route in ipairs(A.professionData.routes) do
 for skill=1,450 do
  local bank={}
  if route.name=='Enchanting' then
   local previous
   for _,a in ipairs(route.auxiliary) do if a.skill<skill then previous=next(a.spell.out) end end
   if previous then bank[previous]=1 end
  end
  inventory(nil,bank)
  for _,mode in ipairs({'expected','stocked'}) do
   local target={}
   for _,row in ipairs(A:ProfessionMaterials(route.id,skill,mode)) do target[row.key]=row.quantity end
   for part,recipe in pairs(expand[route.id] or {}) do
    if target[part] then
     target[recipe[1]]=(target[recipe[1]] or 0)+target[part]*recipe[2]
     target[part]=nil
    end
   end
   local actual=A:RouteMaterials(route,route.steps,skill,mode,{},true)
   for _,row in ipairs(actual) do
    assert(A:ProfessionNeed(row)==(target[row.key] or 0),route.name..'/'..skill..' '..mode..' '..row.name)
    target[row.key]=nil
   end
   assert(not next(target),'missing primary requirement '..route.id..'/'..skill)
   checks=checks+1
  end
 end
end

-- An output produced later cannot cover an earlier craft. A two-to-three yield only commits two.
local part='2996';local raw='2589'
local make={id=2963,name='Bolt',requires=1,out={[part]={2,3}},reagents={[raw]=2}}
local consume={id=2385,name='Garment',requires=1,out={},reagents={[part]=1}}
local route={name='Fixture',components={},sharedTools={},auxiliary={},steps={
 {start=1,['end']=4,spell=consume},{start=4,['end']=7,spell=make},
 {start=7,['end']=13,spell=consume},{start=13,['end']=19,spell=consume}},
 primaryCounts={},detourCounts={['2385/4']={1,'1:1'},['2963/7']={4,'1:1'},['2385/13']={7,'2:2'},['2385/19']={13,'2:2'}}}
local function fixture()
 local result={}
 for _,row in ipairs(A:RouteMaterials(route,route.steps,1,'expected',{},true)) do result[row.key]=A:ProfessionNeed(row) end
 return result
end
inventory();local empty=fixture()
eq(empty[part],1,'first consumption cannot borrow future output')
eq(empty[raw],4,'one main batch plus one additional batch')
inventory({[part]=2});local partial=fixture()
eq(partial[part],0,'owned units eliminate the early purchase')
eq(partial[raw],4,'a partial batch still needs a full craft')
inventory({[part]=3});local all=fixture()
eq(all[raw],2,'owned stock never skips the actual skill-up craft')

-- Exercise real bag events, quotes and the last check before placing a bid.
inventory();BAGS[0]={};BAGS[-1]={}
p.quote=nil;p.quoteProgress=nil;p.route:SetValue('197');p.mode:SetValue('expected')
p.manualSkill=50;A:RefreshProfessionProgress(true)
for _,row in ipairs(p.materials) do
 if row.key~=raw then table.insert(BAGS[0],{id=row.itemId,count=row.quantity}) end
end
A:Event('BAG_UPDATE');drain()
local quoteEntries=A:ProfessionQuoteEntries(p.materials)
check(#quoteEntries==1 and quoteEntries[1].key==raw,'only Linen Cloth needs pricing')
LIST={offer(2589,44,4400)};TOTAL=1
p.quoteButton.scripts.OnClick();readyPage();drain()
check(p.quote and p.quote.cost==4400,'fixture has executable quote')
p.buyButton.scripts.OnClick();readyPage();drain()
check(A.readyBuy and A.readyBuy.row.key==raw,'cloth stack ready for player click')
table.insert(BAGS[0],{id=2996,count=22});A:Event('BAG_UPDATE')
p.buyButton.scripts.OnClick();drain()
check(not CALLS.buy,'newly received bolts invalidate the armed raw-material purchase')
eq(#A:ProfessionQuoteEntries(p.materials),0,'no raw material or bolt offered for purchase')
p.quoteButton.scripts.OnClick()
check(not A.scan and not A.procurement,'covered material starts no scan')
return checks
