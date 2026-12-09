local A=MortoizesAuctions
local checks=0
local function check(value,message)
 assert(value,message)
 checks=checks+1
end
local profession,skill='Cooking',175
function GetNumSkillLines() return 1 end
function GetSkillLineInfo() return profession,false,false,skill end
local known={}
function IsSpellKnown(id) return known[id]==true end
INIT();drain();A:Event('AUCTION_HOUSE_SHOW');drain();A:ShowWindow('Professions')
local p=A.panels.Professions
local function open(id,name,rank)
 p.quote=nil;p.quoteProgress=nil;A.professionScanCache={}
 profession,skill=name,rank
 p.mode:SetValue('expected')
 p.route:SetValue(id)
 A:SaveRouteChoices(A:ProfessionRoute(id),nil)
 A:LoadProfessionSelection()
 return A:ProfessionRoute(id)
end
local function stock(route,skip)
 BAGS[0]={}
 for _,row in ipairs(p.materials) do
  if row.key~=skip then BAGS[0][#BAGS[0]+1]={id=row.itemId,count=row.quantity+200} end
 end
 A:SnapshotBags(false);A:RefreshProfessionProgress()
end
local function respond(key,count)
 check(A.scan and A.scan.query.key==key,'expected a scan for '..key..', got '..tostring(A.scan and A.scan.query.key))
 LIST=count and {offer(tonumber(key),count,100)} or {};TOTAL=#LIST
 readyPage();drain()
end
local cooking=open('cooking_fish','Cooking',175)
stock(cooking,'17062')
p.quoteButton.scripts.OnClick()
respond('17062',nil)
check(not A:RouteChoices(cooking) and not p.quote,'a possible alternate is not applied while being priced')
respond('12228',1)
respond('12184',18)
check(p.quote and p.quote.complete and p.quote.cost==200,'alternate receives its own two stack quotes')
check(A:GuideStep(cooking,175).spell.name=='Roast Raptor','guide shows substitute')
check(p.byKey['12184'].quantity==18 and p.byKey['12228'].quantity==1 and not p.byKey['17062'],'reagents and book replace prior requirements')
check(CALLS.buy==nil,'checking and choosing recipes never sends a bid')
A:LoadProfessionSelection()
check(A:GuideStep(cooking,175).spell.name=='Roast Raptor','profession selection preserves the character route')
if A.procurement then A:StopSearch();drain() end
p.resetRoute.scripts.OnClick()
check(not A:RouteChoices(cooking) and p.byKey['17062'] and not A.scan,'reset restores primary without launching another detour')
A.professionScanCache={}
p.quoteButton.scripts.OnClick()
respond('17062',nil);respond('12228',nil);respond('12184',18)
check(not A:RouteChoices(cooking) and p.quote and p.quote.unavailable['17062'],'unavailable substitute book retains original shortage')
p.quote=nil;A.professionScanCache={}
p.quoteButton.scripts.OnClick();respond('17062',nil)
A:StopSearch();drain()
check(not A:RouteChoices(cooking) and not p.quote and not A.scan and not A.procurement,'stopped probe cannot commit or enable purchases')
A.professionScanCache={}
BAGS[0][#BAGS[0]+1]={id=12184,count=18}
A:SnapshotBags(false)
p.quoteButton.scripts.OnClick();respond('17062',nil)
check(A.scan and A.scan.query.key=='12228','owned alternate material skips the first query')
table.remove(BAGS[0]);A:SnapshotBags(false);A:RefreshProfessionProgress()
respond('12228',1)
check(not A:RouteChoices(cooking) and A.scan and A.scan.query.key=='12184','inventory change reprices substitute stock before committing')
respond('12184',18)
check(p.quote and p.quote.cost==200 and A:RouteChoices(cooking),'refreshed alternate includes newly missing stock')
local alchemy=open('171','Alchemy',435)
stock(alchemy,'36901')
p.quoteButton.scripts.OnClick();respond('36901',nil)
respond('37704',nil);respond('36906',25)
check(A:GuideStep(alchemy,435).spell.name=='Flask of the Frost Wyrm','second alternate succeeds after first alternate is unavailable')
check(p.byKey['36906'].quantity==25 and not p.byKey['36901'] and p.quote.complete,'material shortage replaces full pricing plan')
check(not CALLS.buy,'no purchase starts from a recipe change')
p.resetRoute.scripts.OnClick();A.professionScanCache={}
A.db.settings.professionFarm=false
A.selectedView='Professions';A.selected=p.byKey['36901'];p.modeName='materials';p.replanButton.scripts.OnClick()
check(not A.scan and not A:RouteChoices(alchemy),'manual search respects farm exclusions')
BAGS[0][#BAGS[0]+1]={id=37704,count=15}
A:SnapshotBags(false);A:RefreshProfessionProgress()
p.replanButton.scripts.OnClick()
check(A:GuideStep(alchemy,435).spell.name=='Flask of Stoneblood' and p.quote and p.quote.cost==0,'manual replacement can use only owned reagents even with farm purchases off')
local saved=A:RouteChoices(alchemy);local char=A:Character()
check(A.db.characters[char].routeChoices['171'][1]=='53902/435/450' and saved[1]==1,'selection is stored for this character and profile')
check(#A:ProfessionShoppingRows(alchemy,450,'expected',true,saved)==0,'finished alternative adds no purchases')
p.resetRoute.scripts.OnClick()
A:Render()
p.modeName='alternatives';A:Render()
A.selectedView='Professions';A.selected=p.table.rows[2].data
p.replanButton.scripts.OnClick()
check(not A:RouteChoices(alchemy),'manually choosing a specific unavailable alternative cannot silently pick another')
BAGS[0][#BAGS[0]+1]={id=36906,count=25};A:SnapshotBags(false);A:RefreshProfessionProgress()
p.replanButton.scripts.OnClick()
check(A:GuideStep(alchemy,435).spell.name=='Flask of the Frost Wyrm','selected alternative is used when its needs are covered')
p.modeName='materials'
local inscription=open('773','Inscription',385)
A.db.settings.professionFarm=true
BAGS[0]={}
for key in pairs(A.professionData.items) do BAGS[0][#BAGS[0]+1]={id=tonumber(key),count=2000} end
for _,row in ipairs(p.materials) do if row.bookSpell then BAGS[0][#BAGS[0]+1]={id=row.itemId,count=1} end end
A:SnapshotBags(false);A:RefreshProfessionProgress()
check(not A:AlternativeSource(A:GuideStep(inscription,385).spell,inscription,true),'discovery has no confirmed source')
p.quoteButton.scripts.OnClick()
check(not A.scan and A:GuideStep(inscription,385).spell.name=='Twilight Tome','blocked discovery switches using stock even when nothing needs AH pricing')
check(not p.usedSpells[61177],'substituting the discovery removes its one-time research')
-- All researched intervals must splice without gaps and decode at their boundaries in either mode.
for _,route in ipairs(A.professionData.routes) do
 for i,alt in ipairs(route.alternativeRecipes) do
  local steps=A:RouteSteps(route,{i})
  local cursor=steps[1].start
  for _,step in ipairs(steps) do assert(step.start==cursor and step['end']>cursor,'gap or overlap: '..route.id);cursor=step['end'] end
  check(cursor==450,'every detour reaches the goal')
  for _,level in ipairs({1,alt.start,alt['end']-1,alt['end']}) do
   for _,mode in ipairs({'expected','stocked'}) do
    local seen={}
    for _,row in ipairs(A:ProfessionShoppingRows(route,level,mode,true,{i})) do
     assert(row.quantity>0 and not seen[row.key],route.id..' duplicated or nonpositive need '..row.key);seen[row.key]=true
    end
    check(true,'detour material list decoded')
   end
  end
 end
end
return checks
