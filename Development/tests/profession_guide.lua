local A=MortoizesAuctions
STRICT_SCROLL=true
INIT(); drain()
local n=0
local function ok(v,m) assert(v,m);n=n+1 end
local function eq(a,b,m) ok(a==b,(m or '')..' expected '..tostring(b)..' got '..tostring(a)) end
A:ShowProfessionGuide();local f=A.professionGuide
ok(not A.ah,'guide works outside AH');ok(not A.window,'guide does not create AH');ok(f:IsShown());ok(f.choiceHost)
f.route.scripts.OnClick();eq(A.choiceMenu:GetParent(),f);A.choiceMenu:Hide()
f.route:SetValue('171');f.manual=true;f.skill:SetText('1');A:RenderProfessionGuide();eq(#f.materials,3);ok(f.recipe:GetText():find('Minor Healing Potion',1,true))
GetItemCount=function(id) return 999 end
A:RenderProfessionGuide();ok(f.note:GetText():find('rendelkezésre',1,true))
f.batch:SetText('2');A:RenderProfessionGuide();eq(f.materials[1].quantity,2)
f.skill:SetText('450');A:RenderProfessionGuide();eq(#f.materials,0);ok(f.recipe:GetText():find('célszint',1,true))
f.skill:SetText('55');A:RenderProfessionGuide();ok(not f.recipe:GetText():find('Minor Healing Potion',1,true))
local map,level=321,0
GetCurrentMapAreaID=function() return map end;GetCurrentMapDungeonLevel=function() return level end
SetMapByID=function(id) map=id end;SetDungeonMapLevel=function(id) level=id end
SetMapToCurrentZone=function() map=504;level=1 end;GetPlayerMapPosition=function() return .5,.5 end
local m,l,x,y=A:GuidePosition();eq(m,504);eq(l,1);eq(map,321);eq(level,0)
local originalMaterials=A.GuideMaterials
local synthetic={};for i=1,9 do synthetic[i]={key=tostring(i),name='Row '..i,quantity=1,have=0} end
A.GuideMaterials=function() return synthetic end
A:RenderProfessionGuide();eq(f.scroll.sliderMax,3)
f.scroll:SetValue(2);eq(f.offset,2);eq(f.rows[1].data.name,'Row 3','slider moves actual rows')
f.scripts.OnMouseWheel(f,-1);eq(f.offset,3);eq(f.scroll.value,3,'wheel and thumb agree')
synthetic={synthetic[1],synthetic[2]};A:RenderProfessionGuide();eq(f.offset,0);eq(f.scroll.value,0,'shorter list resets thumb without recursive rendering');eq(f.scroll.sliderMax,0)
A.GuideMaterials=originalMaterials;A:RenderProfessionGuide()
local covered={};local dal=0
for _,v in ipairs(A.vendorData) do
 ok(v.x>=0 and v.x<=1 and v.y>=0 and v.y<=1,'bounded coordinate')
 ok(v.width>0 and v.height>0,'map dimensions')
 for item in pairs(v.items) do covered[tostring(item)]=true end
 if v.map==504 then dal=dal+1;ok(v.floor==1 or v.floor==2) end
end
ok(dal>0,'Dalaran mapped')
for id,item in pairs(A.professionData.items) do if item.source=='vendor' then ok(covered[id],'vendor coverage '..id) end end
local vendors=A:GuideVendors('3371',504,1,.5,.5);ok(#vendors>0);ok(vendors[1].distance,'current map ranked first')
for _,row in ipairs(vendors) do ok(row.vendor.faction~='Alliance','opposing faction excluded') end
for spell,sources in pairs(A.recipeSources) do for _,s in ipairs(sources) do ok(A.vendorData[s.index],'recipe index valid');if s.kind=='vendor' then ok(A.vendorData[s.index].items[s.item]~=nil,'vendor sells recipe item') end end end
ok(#A:GuideVendors(nil,504,1,.5,.5,25621)>0,'trainer recipe locations')
f.selectedSpell=25621;f.selected=nil;A:RefreshGuideVendors();ok(not f.mapButton.disabled,'recipe map available')
WorldMapFrame=CreateFrame('Frame');WorldMapDetailFrame=CreateFrame('Frame',nil,WorldMapFrame);WorldMapDetailFrame:SetSize(1000,600)
ShowUIPanel=function(frame) frame:Show() end
A:ShowVendorMap(vendors[1].vendor);eq(map,vendors[1].vendor.map);ok(A.guideMapPin:IsShown());map=30;A:UpdateVendorPin();ok(not A.guideMapPin:IsShown(),'pin hidden on unrelated map')
for _,language in ipairs({'huHU','enUS'}) do
 MortoizeLocale_Mortoizes_Auctions=language
 eq(A:TextToken('partial'),language=='huHU' and 'Részleges' or 'Partial')
 eq(A:ProfessionText('Cooking halas'),language=='huHU' and 'Cooking halas' or 'Cooking — fishing route')
 eq(A:CategoryLabel('Weapon'),'Weapon')
 for _,route in ipairs(A.professionData.routes) do eq(A:ProfessionRouteName(route),route.id=='cooking_fish' and 'Cooking — fishing route' or route.name,'profession names unchanged in '..language) end
 A:RenderProfessionGuide();ok(f.note:GetText()~='')
end
local e={key='200',scope='bags',quantity=1,cap=0};local plan={rows={{key='200'}},cost=100,need=1}
A.db.settings.professionRefreshMinutes=10;A:PutProfessionScanCache(e,1,0,plan)
ok(A:GetProfessionScanCache(e,1,0));ok(not A:GetProfessionScanCache(e,2,0));ok(not A:GetProfessionScanCache(e,1,1))
NOW=NOW+599;ok(A:GetProfessionScanCache(e,1,0));NOW=NOW+1;ok(not A:GetProfessionScanCache(e,1,0),'expires at ten minutes')
A:PutProfessionScanCache(e,1,0,nil,'none');ok(A:GetProfessionScanCache(e,1,0).reason=='none','negative result reusable')
A.db.settings.professionRefreshMinutes=0;ok(not A:GetProfessionScanCache(e,1,0));A.db.settings.professionRefreshMinutes=10
for i=1,200 do e.key=tostring(i);NOW=NOW+1;A:PutProfessionScanCache(e,1,0,plan) end
eq(A:Count(A.professionScanCache),128,'bounded transient cache')
local total=0;for _,r in pairs(A.professionScanCache) do total=total+(r.plan and #r.plan.rows or 0) end;ok(total<=2000)
A.professionScanCache={};e.key='200';A:PutProfessionScanCache(e,1,0,plan)
local queries=#QUERIES;local result;A:QuoteMaterials({e},0,function(q) result=q end,nil,true,true)
ok(result and result.complete);eq(result.cost,100);eq(#QUERIES,queries,'fresh result skips server query');ok(not CALLS.buy,'no auto purchase')
A:ShowWindow('Professions'); -- AH closed: guide remains independent.
ok(f:IsShown())
A.professionScanCache={};A:Event('AUCTION_HOUSE_SHOW');drain();A:ShowWindow('Professions')
local panel=A.panels.Professions
panel.materials={{key='200',quantity=1,name='First',scope='bags',source='farm'},{key='201',quantity=1,name='Second',scope='bags',source='farm'}}
panel.baseHave={};panel.acquired={}
LIST={offer(200,1,100)};TOTAL=1
panel.quoteButton.scripts.OnClick();ok(A.procurement and A.procurement.professionScan)
A:RenderProfessions();ok(not panel.farm.disabled and not panel.vendor.disabled,'policy controls enabled while quoting')
readyPage();drain();ok(A.scan,'second query running')
panel.farm:SetChecked(false);panel.farm.scripts.OnClick();ok(not A.scan and not A.procurement,'policy change stops obsolete query')
panel.farm:SetChecked(true);panel.farm.scripts.OnClick()
local before=#QUERIES;panel.quoteButton.scripts.OnClick();drain();advance(2);A:ScanTick();eq(#QUERIES,before+1,'first fresh item reused, only second queried')
A:StopSearch()
-- Actual list buttons, scrolling and source selection outside the auction house.
f.route:SetValue('171');f.manual=true;f.skill:SetText('1');A:RenderProfessionGuide()
f.recipeTab.scripts.OnClick()
local route=A:ProfessionRoute('171')
eq(#f.listRows,#route.steps+#(route.alternativeRecipes or {}),'all recipes, not only vendor recipes')
ok(#f.listRows>6,'recipe list scrolls')
ok(f.rows[1].data.recipe,'recipe row')
f.rows[1].scripts.OnClick()
eq(f.selectedSpell,f.rows[1].data.spell,'row selects recipe sources')
ok(#f.vendors>0,'trainer sources visible from recipe row')
ok(not f.mapButton.disabled,'trainer map enabled')
f.scroll:SetValue(2);eq(f.rows[1].data.spell,f.listRows[3].spell,'recipe scrollbar')
local unknown=A:GuideRecipes({steps={{recipe='Research recipe',detail='Research required'}},alternativeRecipes={}})
eq(#unknown,1,'unmapped recipe is not dropped')
eq(unknown[1].name,'Research recipe');eq(A:GuideRecipeSourceLabel(nil),A:L('See notes','Lásd megjegyzés'))
f.materialTab.scripts.OnClick();eq(f.listRows,f.materials,'materials tab restored');eq(f.offset,0)
local originalFaction=UnitFactionGroup
for _,side in ipairs({'Alliance','Horde'}) do
 UnitFactionGroup=function() return side end
 for _,spell in ipairs({2330,2660,3275}) do
  local sources=A:GuideVendors(nil,0,0,0,0,spell)
  ok(#sources>0,'starting recipe trainer locations '..spell..' '..side)
  for _,source in ipairs(sources) do
   eq(source.source.kind,'trainer','starting recipe uses trainer')
   ok(source.source.learnedWithProfession,'skill-learn relationship preserved')
   ok(source.vendor.spawn and source.vendor.worldX,'actual AC spawn provenance')
  end
 end
end
UnitFactionGroup=originalFaction
return n
