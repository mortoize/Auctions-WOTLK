local A=MortoizesAuctions
INIT();drain()
local n=0;local function ok(v,m) assert(v,m);n=n+1 end
local function eq(a,b,m) ok(a==b,(m or '')..' expected '..tostring(b)..' got '..tostring(a)) end
ok(not A:HasSkillet(),'Skillet is optional')
ok(not ElvUI[1].Options.args.mortoizesAuctions.args.skilletRecipe.hidden,'recipe browser always available')
A:ShowRecipePicker();ok(A.recipePicker:IsShown(),'standalone browser without Skillet');NATIVE_PROFESSION='Tailoring';A:CaptureKnownRecipes();NATIVE_PROFESSION='UNKNOWN'
local decoded={bolt={name='Bolt of Linen Cloth',link=link(2996),{link=link(999),needed=999}},vest={name='Brown Linen Vest',link=link(2568)}}
Skillet={db={server={queues={Mortoize={Tailoring={{recipe='bolt',numcasts=1},{recipe='vest',numcasts=1}}},AnotherCharacter={Tailoring={{recipe='vest',numcasts=999}}}}}},stitch={DecodeRecipe=function(_,s) return decoded[s] end}}
LOAD_SKILLET_QUEUE_METHODS()
ok(A:HasSkillet())
local entries=A:ReadSkilletMaterials('queue');ok(entries,'native queue read')
local by={};for _,e in ipairs(entries) do by[e.key]=e.quantity end
eq(by['2589'],2,'raw linen comes from our recipe');eq(by['2996'],nil,'queued bolt deducted');eq(by['2320'],1,'thread from own catalog');eq(by['999'],nil,'external reagent data ignored')
A:ImportSkillet('queue');local name=A.lastImportedListName;ok(A.db.lists[name]);ok(not A.window,'outside AH saves only')
A.db.lists[name][1].quantity=0;A:ImportSkillet('queue');eq(A.db.lists[name][1].quantity,0,'repeat import preserves purchases')
local old=decoded.vest;decoded.vest={name='Missing',link=link(999999)};ok(not A:ReadSkilletMaterials('queue'),'unknown queue recipe cannot silently lose materials');decoded.vest=old
Skillet.db.server.queues.Mortoize.Tailoring[1].numcasts=0;ok(not A:ReadSkilletMaterials('queue'),'invalid craft count rejected');Skillet.db.server.queues.Mortoize.Tailoring[1].numcasts=1
eq(Skillet.db.server.queues.AnotherCharacter.Tailoring[1].numcasts,999,'other queues unchanged')
SkilletFrame=CreateFrame('Frame');A:InstallSkilletBridge();ok(A.skilletBar);local bar=A.skilletBar;A:InstallSkilletBridge();eq(A.skilletBar,bar)
-- Optional recipe provider works without reopening a profession, but native data wins.
decoded.food={name='Charred Wolf Meat',difficulty='easy',link=link(2679),nummade=1,{link=link(2672),name='Stringy Wolf Meat',needed=1}}
Skillet.db.server.recipes={Mortoize={Cooking={[2]='food'}},AnotherCharacter={Alchemy={[2]='food'}}}
A.db.nativeRecipes=nil;A:CaptureSkilletRecipes();local own=A:OwnRecipes();local id
for k,row in pairs(own) do id=k;eq(row.source,'Skillet') end
ok(type(id)=='string','optional provider recipe has stable fallback key');eq(#A:RecipeCatalog().Cooking,1,'only own learned profession cache')
eq(own[id].difficulty,'easy','optional snapshot includes its original difficulty')
decoded.food.difficulty='medium';A:CaptureSkilletRecipes();eq(own[id].difficulty,'medium','provider refresh updates its snapshot')
A:ImportRecipe(id,3);local imported=A.lastImportedListName;eq(A.db.lists[imported][1].quantity,3)
A.db.lists[imported][1].quantity=1
NATIVE_PROFESSION='Cooking';A:CaptureKnownRecipes();eq(A:RecipeByID(id),nil,'native recipe replaces provider duplicate');eq(A:RecipeByID(2538).source,nil)
A:ImportRecipe(2538,3);eq(A.lastImportedListName,imported,'source switch keeps import identity');eq(A.db.lists[imported][1].quantity,3,'source switch restores gross recipe requirement')
decoded.food[1].needed=999;A:CaptureSkilletRecipes();eq(A:RecipeByID(2538).difficulty,'optimal','current native difficulty takes precedence');eq(A:RecipeByID(2538)[1].needed,1,'provider never overwrites native recipe')
NATIVE_PROFESSION='UNKNOWN'
Skillet=nil;A:Event('AUCTION_HOUSE_SHOW');drain();A:RenderListAcquisition(A.panels.Lists);eq(A.panels.Lists.skilletRecipe,nil,'no duplicate recipe button on Lists');ok(A.window.skilletButton:IsShown());ok(not A.panels.Lists.skilletQueue:IsShown())
return n
