local A=MortoizesAuctions
INIT();drain();A.db.settings.itemTooltipDetail='verbose';A:Event('AUCTION_HOUSE_SHOW');drain()
local n=0;local function ok(v,m) assert(v,m);n=n+1 end
local recipe={id=1,name='Fish Feast',profession='Cooking',reagents={{200,2},{201,1}},outputs={{300,1,1}},nummade=1,maxmade=1}
A.db.nativeRecipes={[A:Character()]={recipes={[1]=recipe},at=A:Now()}}
A.LearnedRecipeProfessions=function() return {Cooking=true} end
local function price(id,unit)
 A:RecordSnapshot(tostring(id),link(id),{count=1,quantity=1,total=unit,minimum=unit,reference=unit},'complete')
end
price(200,100);price(201,50);price(300,400)
local c=A:CraftCostForItem('300')
ok(c.total==250 and c.unitHigh==250 and c.buy==400,'gross reagent cost and finished unit price')
BAGS[0]={{id=200,count=100},{id=201,count=100}};A:SnapshotBags(false)
ok(A:RecipeCost(recipe).total==250,'owned materials never treated as free')
recipe.outputs[1]={300,2,4};c=A:RecipeCost(recipe)
ok(c.unitLow==62.5 and c.unitHigh==125,'variable output range divided per finished item')
local first,second=A:CraftCostText(c);ok(second:find('275',1,true) or second:find(A:Money(275),1,true),'conservative saving uses minimum yield')
local market=A:Market(false);market.items['201'].available=false;c=A:RecipeCost(recipe)
ok(c.missing==1 and not c.unitHigh and c.total==200,'unavailable price yields subtotal only')
first,second=A:CraftCostText(c);ok(not second:find('előnye',1,true),'unknown materials never yield savings recommendation')
price(201,50);market.items['200'].lastSeen=A:Now()-A.db.settings.days*86400-1
ok(A:RecipeCost(recipe).missing==1,'expired material excluded')
price(200,100);recipe.outputs[1]={300,1,1}
local alternate=A:Copy(recipe);alternate.id=2;alternate.reagents={{201,1}};A:OwnRecipes()[2]=alternate
ok(A:CraftCostForItem('300').recipe.id==2,'lowest fully priced learned recipe selected')
ok(not A:CraftCostForItem('999') and not A:CraftCostForItem('300:variant'),'unknown recipe and variants not fabricated')
local lines={};local tip={AddLine=function(_,text) lines[#lines+1]=text end}
A:AddCraftCostTooltip(tip,'300');ok(#lines==6 and lines[2]:find('Alapanyag',1,true),'Hungarian tooltip contains cost and caveats')
MortoizeLocale_Mortoizes_Auctions='enUS';lines={};A:AddCraftCostTooltip(tip,'300');ok(lines[2]:find('Materials',1,true),'English cost tooltip')
recipe.outputs={};ok(not A:RecipeCost(recipe),'enchant without item output excluded')
return n
