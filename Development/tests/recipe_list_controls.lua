local A=MortoizesAuctions
INIT();drain();A:CaptureKnownRecipes();A:Event('AUCTION_HOUSE_SHOW');drain()
local n=0;local function ok(v,m) assert(v,m);n=n+1 end
-- Fish Feast-style fixture, known natively; two salmon per craft.
local r={id=57423,name='Fish Feast',profession='Cooking',link='item:43015',nummade=1,maxmade=1,reagents={{41809,2,'Glacial Salmon'},{43007,1,'Northern Spices'}}}
A:OwnRecipes()[57423]=r
BAGS[0]={{id=41809,count=40},{id=43007,count=20}};A:SnapshotBags(false)
A:ImportRecipe(57423,1)
while A.scan do LIST={};TOTAL=0;readyPage();drain() end
drain()
local p=A.panels.Lists;A:RenderShoppingList(p)
ok(p.recipeName:GetText()=='Fish Feast','header shows recipe')
ok(p.recipeEditor:IsShown() and not p.itemEditor:IsShown(),'recipe replaces item editor')
ok(p.crafts:GetText()=='1','header quantity is crafts')
local list=A.db.lists[p.name:GetText()];local oldName=p.name:GetText()
-- Legacy imports get the same controls without reimport or clearing purchases.
list.importSignature='recipe:'..A:RecipeIdentity(r)..':1';list.recipe=nil;ok(A:ListRecipe(list).name=='Fish Feast','legacy identity recovered')
p.crafts:SetText('10');p.crafts.scripts.OnEnterPressed(p.crafts);drain();A:RenderShoppingList(p)
ok(p.name:GetText()=='Fish Feast' and p.name:GetText()==oldName,'craft count preserves list name')
list=A.db.lists[p.name:GetText()];local by={};for _,row in ipairs(list) do by[row.key]=row end
ok(by['41809'].quantity==20 and by['43007'].quantity==10,'all reagents multiplied')
ok(A:AcquisitionMissing(by['41809'])==0,'bags reduce missing instead of craft count')
ok(p.recipeYield:GetText():find('10',1,true),'result quantity shown')
-- Existing targets reduced by confirmed purchases survive scaling down/up.
by['41809'].quantity=15;by['41809'].recipeCredit=5;A:RecordListPurchase('41809',5);A:ListRecipe(list)
p.crafts:SetText('1');p.crafts.scripts.OnEnterPressed(p.crafts);drain();A:RenderShoppingList(p)
p.crafts:SetText('10');p.crafts.scripts.OnEnterPressed(p.crafts);drain();A:RenderShoppingList(p)
list=A.db.lists[p.name:GetText()];for _,row in ipairs(list) do if row.key=='41809' then ok(row.quantity==20 and A:ListIncoming(row.key)==5 and row.recipeCredit==nil,'gross requirement and pending purchase stay separate') end end
-- Invalid/excessive input does not rewrite list or launch a scan.
p.crafts:SetText('2000');p.updateRecipe.scripts.OnClick();ok(A.db.lists[p.name:GetText()]==list and not A.scan,'material limit atomic')
p.crafts:SetText('');p.updateRecipe.scripts.OnClick();ok(p.crafts:GetText()=='10','invalid input restored')
local listCount=A:Count(A.db.lists)
A:ImportRecipe(57423,6);drain();A:RenderShoppingList(p)
ok(p.name:GetText()=='Fish Feast' and A:Count(A.db.lists)==listCount,'reimport updates existing recipe list')
list=A.db.lists['Fish Feast'];ok(list.recipe.count==6 and p.crafts:GetText()=='6','recipe panel quantity transferred on import')
for _,row in ipairs(list) do if row.key=='41809' then ok(row.quantity==12 and A:ListIncoming(row.key)==5,'reimport transfers full requirement and separate pending purchase') end end
-- Existing generated names migrate when safe; unrelated names are preserved.
A.db.lists['Fish Feast ×6']=list;A.db.lists['Fish Feast']=nil;p.name:SetText('Fish Feast ×6');A:RenderShoppingList(p)
ok(p.name:GetText()=='Fish Feast' and A.db.lists['Fish Feast']==list and not A.db.lists['Fish Feast ×6'],'legacy generated name migrated')
A.db.lists['Raid food']=list;A.db.lists['Fish Feast']=nil;p.name:SetText('Raid food');A:RenderShoppingList(p)
p.crafts:SetText('8');p.updateRecipe.scripts.OnClick();drain();A:RenderShoppingList(p)
ok(p.name:GetText()=='Raid food','custom name preserved on resize')
A:ImportRecipe(57423,4);drain();A:RenderShoppingList(p)
ok(p.name:GetText()=='Raid food' and A:Count(A.db.lists)==listCount,'reimport preserves custom name without duplicate')
-- A manual list keeps the normal reagent editor.
p.newList.scripts.OnClick();A:RenderShoppingList(p)
ok(p.itemEditor:IsShown() and not p.recipeEditor:IsShown(),'manual list unchanged')
-- One craft always imports the full 2/1 recipe, regardless of bag contents.
BAGS[0]={{id=41809,count=1}};A:SnapshotBags(false)
A.db.characters[A:Character()].listIncoming=nil
local prior=A.db.lists['Raid food'];for _,row in ipairs(prior) do row.pendingBuy=nil;row.pendingStock=nil;row.recipeCredit=100;row.quantity=0 end
A:ImportRecipe(57423,1);A:StopSearch();drain();A:RenderShoppingList(p)
list=A.db.lists[p.name:GetText()];local salmon,spices
for _,row in ipairs(list) do if row.key=='41809' then salmon=row else spices=row end end
ok(salmon.quantity==2 and spices.quantity==1,'one craft keeps gross ingredient quantities')
ok(A:AcquisitionMissing(salmon)==1 and A:AcquisitionMissing(spices)==1,'bag stock subtracted exactly once')
A:RecordListPurchase(salmon.key,1)
ok(A:AcquisitionMissing(salmon)==0 and salmon.quantity==2,'pending purchase does not mutate recipe')
BAGS[0]={{id=41809,count=2}};A:SnapshotBags(false)
ok(A:AcquisitionMissing(salmon)==0 and A:ListIncoming(salmon.key)==0,'mail arrival consumes pending credit')
BAGS[0]={};A:SnapshotBags(false)
ok(A:AcquisitionMissing(salmon)==2,'consumed stock is needed again')
p.buyAll:Disable();ok(p.buyAll.disabled and p.buyAll.alpha==.4,'disabled action visibly dimmed')
p.buyAll:Enable();ok(not p.buyAll.disabled and p.buyAll.alpha==1,'enabled action fully visible')
return n
