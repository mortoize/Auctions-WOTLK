local A=MortoizesAuctions
STRICT_SCROLL=true;INIT();drain()
local n=0;local function ok(v,m) assert(v,m);n=n+1 end
local function eq(a,b,m) ok(a==b,(m or '')..' expected '..tostring(b)..' got '..tostring(a)) end
local catalog=A:RecipeCatalog();eq(A:Count(catalog),2);eq(#catalog.Cooking,0,'learned Cooking visible before initial capture');eq(catalog.Alchemy,nil,'unlearned professions excluded')
ok(not A.recipeData,'no static server recipe database')
NATIVE_LINKED=true;A:CaptureKnownRecipes();eq(A:RecipeByID(2538),nil,'linked profession not captured')
NATIVE_LINKED=false;A:CaptureKnownRecipes()
local recipe=A:RecipeByID(2538);eq(recipe.name,'Charred Wolf Meat');eq(recipe[1].needed,1);eq(recipe[1].link:match('item:(%d+)'),'2672')
local character=A.Character;A.Character=function() return 'Another' end;eq(A:RecipeByID(2538),nil,'recipes character scoped');A.Character=character
local reagentLink=GetTradeSkillReagentItemLink;GetTradeSkillReagentItemLink=function() return nil end
ok(not A:CaptureKnownRecipes(),'incomplete native data requests retry');eq(A:RecipeByID(2538),recipe,'partial capture preserves previous good data');GetTradeSkillReagentItemLink=reagentLink
NATIVE_PROFESSION='UNKNOWN'
A:ShowRecipePicker();local f=A.recipePicker;ok(f:IsShown());f.profession:SetValue('Cooking');A:RenderRecipePicker();eq(#f.filtered,3,'only captured recipes with native group');ok(not f.learned,'no learned/all filter');eq(f.selectedIndex,2538)
f.rows[1].scripts.OnClick();eq(#f.filtered,1,'group collapses');f.rows[1].scripts.OnClick();eq(#f.filtered,3)
f.search:SetText('missing');f.search.scripts.OnTextChanged();eq(#f.filtered,0);ok(f.import.disabled)
f.search:SetText('');f.search.scripts.OnTextChanged();f.count:SetText('5');f.count.scripts.OnTextChanged();f.import.scripts.OnClick()
local name=A.lastImportedListName;eq(name,'Charred Wolf Meat');eq(A.db.lists[name][1].quantity,5);ok(not A.window,'outside AH saves only')
A:Event('AUCTION_HOUSE_SHOW');drain();A:ImportRecipe(2538,5);ok(A.procurement,'AH import starts pricing')
local p=A.panels.Lists;eq(p.name:GetText(),name);LIST={offer(2672,5,500)};TOTAL=1;readyPage();drain();ok(p.quote.complete);eq(p.quote.cost,500)
local money=MONEY;MONEY=499;A:RenderListAcquisition(p);ok(p.buyAll.disabled);local bought=CALLS.buy;p.buyAll.scripts.OnClick();eq(CALLS.buy,bought)
MONEY=money;A:Event('PLAYER_MONEY');A:RenderListAcquisition(p);ok(not p.buyAll.disabled);p.buyAll.scripts.OnClick();readyPage();drain();ok(not A.trade,'quote validation cannot send bids');A:RenderListAcquisition(p);ok(not p.buyAll.disabled,'prepared stack can be bought');p.buyAll.scripts.OnClick();eq(CALLS.buy[3],500)
A:TradingEvent('CHAT_MSG_SYSTEM',ERR_AUCTION_BID_PLACED);drain();eq(A.db.lists[name][1].quantity,5);eq(A:ListIncoming(A.db.lists[name][1].key),5);eq(A:AcquisitionMissing(A.db.lists[name][1]),0)
A:ImportRecipe(2538,5);eq(A.db.lists[name][1].quantity,5,'reimport preserves gross target');eq(A:AcquisitionMissing(A.db.lists[name][1]),0,'pending purchases counted once');drain()
ok(not p.budget and not A.panels.Professions.budget)
local original=A.db.lists[name];local queries=#QUERIES;p.newList.scripts.OnClick();eq(A.db.lists[name],original);eq(#QUERIES,queries);eq(#A.db.lists[p.name:GetText()],0)
NATIVE_LEARNED={'Tailoring'};catalog=A:RecipeCatalog();eq(catalog.Cooking,nil,'forgotten profession hidden')
NATIVE_LEARNED={'Cooking','Tailoring'};NATIVE_PROFESSION='Cooking'
for i=1,20 do NATIVE_RECIPES.Cooking[#NATIVE_RECIPES.Cooking+1]={id=90000+i,name='Test Food '..i,output=2679,min=1,max=2,reagents={{2672,'Stringy Wolf Meat',1}}} end
A:CaptureKnownRecipes();A:ShowRecipePicker();f.profession:SetValue('Cooking');A:RenderRecipePicker();f.scroll:SetValue(5);eq(f.offset,5,'scrollbar works without Skillet')
local r=A:RecipeByID(90001);eq(r.nummade,1);eq(r.maxmade,2,'native yield range preserved')
local entries=A:RecipeMaterials({{id=90001,count=2},{id=2538,count=2}},true);eq(entries[1].quantity,4,'input needs sum per craft')
return n
