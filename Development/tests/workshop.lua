local A=MortoizesAuctions
local n=0
local function ok(v,msg) assert(v,msg);n=n+1 end
local function eq(v,w,msg) ok(v==w,msg..' expected '..tostring(w)..' got '..tostring(v)) end
local function event(name,...)
 local count=#FRAMES
 for i=1,count do local f=FRAMES[i]
  if f.registered and f.registered[name] and f.scripts.OnEvent then f.scripts.OnEvent(f,name,...) end
 end
end
local function tick(dt)
 advance(dt)
 for _,f in ipairs(FRAMES) do
  if f:IsShown() and f.scripts.OnUpdate and f.registered and (f.registered.TRADE_SKILL_SHOW or f.registered.TRAINER_UPDATE) then f.scripts.OnUpdate(f,dt) end
 end
end
Minimap=CreateFrame('Frame',nil,UIParent);Minimap:SetSize(140,140)
NATIVE_PROFESSION='Inscription';NATIVE_LEARNED={'Inscription','Enchanting','Tailoring'}
local rank,maximum=10,450
GetSkillLineInfo=function(i) return NATIVE_LEARNED[i],false,false,rank,0,0,maximum end
local stock={[48114]=10,[52738]=12,[45382]=9}
local fallback={id=48114,name='Scroll of Intellect',output=955,min=1,max=1,reagents={{37101,'Ivory Ink',1}}}
local ink={id=52738,name='Ivory Ink',output=37101,min=1,max=1,reagents={{39151,'Alabaster Pigment',1}}}
local stamina={id=45382,name='Scroll of Stamina',output=1180,min=1,max=1,reagents={{37101,'Ivory Ink',1}}}
NATIVE_RECIPES.Inscription={fallback};NATIVE_RECIPES.Enchanting={}
local info=GetTradeSkillInfo
GetTradeSkillInfo=function(i) local name,kind,_,expand=info(i);return name,kind,stock[NATIVE_RECIPES[NATIVE_PROFESSION][i].id] or 0,expand end
local calls={}
DoTradeSkill=function(i,count) calls[#calls+1]={NATIVE_RECIPES[NATIVE_PROFESSION][i].id,count} end
local stops=0;StopTradeSkillRepeat=function() stops=stops+1 end
local known={};IsSpellKnown=function(id) return known[id] end
local reopened=0;CastSpellByName=function() reopened=reopened+1 end
INIT();drain()
local ins=A:ProfessionRoute('773');local ench=A:ProfessionRoute('333')
local icons=A.professionIcons
ok(icons.Launcher:IsShown() and not icons.Recipes and not icons.Guide,'single shared minimap launcher')
icons.Launcher.scripts.OnClick(nil,'LeftButton');ok(A.recipePicker:IsShown(),'browser from minimap')
icons.Launcher.scripts.OnClick(nil,'LeftButton');ok(not A.recipePicker:IsShown(),'close browser from icon')
icons.Launcher.scripts.OnClick(nil,'RightButton');local guide=A.professionGuide
eq(guide:GetHeight(),213,'compact guide');guide.toggleDetails.scripts.OnClick();eq(guide:GetHeight(),600,'expanded guide')
guide:Hide()
event('TRADE_SKILL_SHOW');tick(.4)
local f=A.recipePicker;local panel=A.workshop
ok(f:IsShown() and panel:IsShown(),'opening profession opens executable workshop')
Minimap.GetCenter=function() return 70,70 end;Minimap.GetEffectiveScale=function() return 1 end
GetCursorPosition=function() return 70,140 end
icons.Launcher.scripts.OnDragStart();icons.Launcher.scripts.OnDragStop()
eq(A.db.settings.RecipesIconAngle,nil,'native mover no longer overwrites legacy angle')
eq(A.db.settings.GuideIconAngle,nil,'guide minimap position did not move')
eq(f.profession.value,'Inscription','uses open skill line')
panel.choose.scripts.OnClick();local picker=A.goalPicker
picker.search:SetText('Arcane Dust');eq(#picker.matches,0,'Arcane Dust absent in Inscription')
picker.search:SetText('28021');eq(#picker.matches,0,'technical spell ID absent')
picker.search:SetText('52738');eq(#picker.matches,1,'actual ink recipe present')
ok(not A:GoalRecipes(ench)[28021] and not A:GoalRecipes(ins)[45359],'no prototype or profession ranks')
local observed=A:OwnRecipes()
observed[28021]={id=28021,name='Arcane Dust',profession='Inscription',nativeProfession=773}
observed[27960]={id=27960,name='Enchant Chest - Exceptional Stats',profession='Inscription',nativeProfession=773}
ok(not A:CharacterGoalRecipe(ins,28021),'bad cached native record cannot restore prototype')
ok(not A:CharacterGoalRecipe(ins,27960),'another profession in stale cache is rejected')
observed[28021]=nil;observed[27960]=nil
local owner=A.db.characters[A:Character()]
owner.professionGoals={[773]={spell=28021}}
eq(A:GetProfessionGoal(ins),0,'invalid old goal does not silently level to 450')
eq(#A:ProfessionShoppingRows(ins,10,'stocked',true),0,'no material purchase for obsolete goal')
picker.skill:SetText('18');picker.apply.scripts.OnClick()
panel.auto.scripts.OnClick()
eq(calls[1][1],48114,'known craft substitutes for unlearned route recipe')
eq(calls[1][2],1,'one fallback craft at a time')
A:RenderWorkshop(f);ok(panel.goalView and panel.rows[1]:GetText():find(fallback.name,1,true),'auto queue shows actual fallback on the profession panel')
event('UNIT_SPELLCAST_SUCCEEDED','party1',fallback.name,'',9,fallback.id)
ok(A:CraftState(ins).cast,'ignore other unit')
rank=13
event('UNIT_SPELLCAST_SUCCEEDED','player',fallback.name,'',10,fallback.id)
event('UNIT_SPELLCAST_SUCCEEDED','player',fallback.name,'',10,fallback.id)
event('TRADE_SKILL_CLOSE');tick(.5);eq(#calls,1,'no cast while visiting trainer')
NATIVE_RECIPES.Inscription={ink,stamina,fallback};event('SPELLS_CHANGED');event('TRAINER_CLOSED');tick(.5)
event('TRADE_SKILL_SHOW');tick(.5)
eq(calls[2][1],52738,'newly learned preferred ink selected by live index');eq(calls[2][2],1,'ends before next route step')
rank=16;event('UNIT_SPELLCAST_SUCCEEDED','player',ink.name,'',11,ink.id);event('SKILL_LINES_CHANGED');tick(.4)
eq(calls[3][1],45382,'automatically moves to next step')
rank=19;event('UNIT_SPELLCAST_SUCCEEDED','player',stamina.name,'',12,stamina.id);event('SKILL_LINES_CHANGED');tick(.5)
eq(#calls,3,'numeric goal stops subsequent crafts');eq(A:CraftState(ins).status,'done','numeric goal completed')
-- Recipe goal can become known before its reference threshold.
A:SaveProfessionGoal(ins,'recipe',56968)
A:StartCraftQueue(ins,'goal')
ok(#calls==4,'recipe goal started');known[56968]=true
event('SPELLS_CHANGED');event('UNIT_SPELLCAST_SUCCEEDED','player',stamina.name,'',13,stamina.id);tick(.6)
eq(#calls,4,'learning target prevents more casts');eq(A:CraftState(ins).status,'done','recipe completion')
known[56968]=nil
-- Prepared but missing, paused, interrupted, unconfirmed, and linked professions.
A:SaveProfessionGoal(ins,'skill',25)
stock={};event('BAG_UPDATE');A:StartCraftQueue(ins,'goal')
eq(A:CraftState(ins).status,'materials','blocked for materials')
stock[45382]=12;event('BAG_UPDATE');tick(.5)
eq(#calls,5,'bag event resumes blocked plan');eq(calls[5][2],2,'native batch bounded to target')
event('UNIT_SPELLCAST_INTERRUPTED','player',stamina.name,'',20,stamina.id);tick(.5)
eq(#calls,5,'interruption does not resend')
NATIVE_LINKED=true;A:StartCraftQueue(ins,'goal');eq(#calls,5,'no craft from linked skill');NATIVE_LINKED=false
A:PauseCraftQueue();event('TRADE_SKILL_SHOW');tick(.5);eq(#calls,5,'explicit pause survives learned recipe update')
f.recipeFilter:SetValue('ready');A:RenderRecipePicker()
for _,r in ipairs(f.filtered) do if not r.header then eq(r.index,45382,'craftability filter uses current bags') end end
f.recipeFilter:SetValue('all')
A:StartCraftQueue(ins,'goal');tick(6.1)
eq(A:CraftState(ins).status,'confirm','unacknowledged start requests a click');tick(10);eq(#calls,6,'no timer retry')
-- Native manual queue with reorder, component crafting, and purchase export.
NATIVE_PROFESSION='Tailoring';rank=10;event('TRADE_SKILL_SHOW');tick(.5)
local tail=A:ProfessionRoute('197');local q=A:CraftQueue(tail)
local captured=A:CaptureKnownRecipes()
ok(captured,'own Tailoring captured')
stock[2963]=5;stock[2385]=0
ok(A:QueueCraft(tail,2385,2),'add vest');ok(A:QueueCraft(tail,2963,1),'add linen bolt')
ok(A:EditCraftQueue(tail,2,'up'),'move up');eq(q[1].id,2963,'reordered')
ok(A:EditCraftQueue(tail,1,'down'),'move down');ok(A:EditCraftQueue(tail,2,'remove'),'remove')
A:StartCraftQueue(tail,'manual')
eq(calls[#calls][1],2963,'produce a missing intermediate')
event('UNIT_SPELLCAST_SUCCEEDED','player','Bolt of Linen Cloth','',31,2963)
eq(q[1].count,2,'component does not count as finished vest')
stock[2385]=2;event('BAG_UPDATE');tick(.6)
eq(calls[#calls][1],2385,'resolved live index after component');eq(calls[#calls][2],2,'manual native batch')
event('UNIT_SPELLCAST_SUCCEEDED','player','Brown Linen Vest','',32,2385)
event('UNIT_SPELLCAST_SUCCEEDED','player','Brown Linen Vest','',32,2385)
eq(q[1].count,1,'duplicate completion ignored')
event('UNIT_SPELLCAST_SUCCEEDED','player','Brown Linen Vest','',33,2385);tick(.5)
eq(#q,0,'manual queue complete')
A:QueueCraft(tail,2963,2);A:QueueCraft(tail,2385,2)
A:ExportCraftQueue(tail)
local list=A.db.lists['Gyártósor - Tailoring'] or A.db.lists['Craft queue - Tailoring']
local amounts={};for _,r in ipairs(list or {}) do amounts[r.key]=r.quantity end
eq(amounts['2589'],4,'queue shopping includes external linen');eq(amounts['2996'],nil,'earlier planned bolts cover vests')
-- Same open dialog follows native UI route selection even when previously showing another profession.
A:ShowProfessionGuideFromAH(ench.id);guide.goalButton.scripts.OnClick()
guide.route.scripts.OnClick()
for i,b in ipairs(A.choiceMenu.rows) do if A.choiceMenu.entries[i] and A.choiceMenu.entries[i][1]=='773' then b.scripts.OnClick();break end end
eq(picker.route,ins,'open goal picker follows guide selection');picker.search:SetText('Arcane Dust');eq(#picker.matches,0,'no stale enchanting result')
-- All training purchases are by current index after the server reply, within displayed prices.
local offers={{id=1,name='Rank A',cost=10},{id=2,name='Rank B',cost=20},{id=3,name='Primary',cost=2,cp=1}}
local training={}
IsTradeskillTrainer=function() return true end
GetNumTrainerServices=function() return #offers end
GetTrainerServiceInfo=function(i) local r=offers[i];return r.name,'',r.state or 'available' end
GetTrainerServiceItemLink=function(i) return 'spell:'..offers[i].id end
GetTrainerServiceCost=function(i) return offers[i].cost,offers[i].cp or 0,0 end
BuyTrainerService=function(i) training[#training+1]=offers[i].id end
event('TRAINER_SHOW');ok(A.trainerPanel:IsShown(),'own profession trainer opens')
A.trainerPanel.all.scripts.OnClick();eq(training[1],1,'learn all starts first')
event('TRAINER_UPDATE');eq(#training,1,'repeated update waits for acknowledgment')
offers[1].state='used';offers[1],offers[2]=offers[2],offers[1]
event('TRAINER_UPDATE');eq(training[2],2,'reordered trainer index resolved again')
offers[1].state='used';event('TRAINER_UPDATE');eq(#training,2,'primary confirmation excluded from bulk purchase')
event('TRAINER_CLOSED');ok(not A.trainerPanel:IsShown(),'trainer closes')
IsTradeskillTrainer=function() return false end;event('TRAINER_SHOW')
ok(not A.trainerPanel:IsShown(),'class trainer retains its own interface')
-- No repeated request when a native trainer response is ambiguous or the second price rises.
IsTradeskillTrainer=function() return true end
offers={{id=4,name='New recipe',cost=10},{id=5,name='Other recipe',cost=20}}
event('TRAINER_SHOW');A.trainerPanel.all.scripts.OnClick();eq(training[#training],4,'another valid Learn All')
offers[1].state='used';offers[2].cost=21;event('TRAINER_UPDATE')
eq(#training,3,'price increase stops the batch before the next purchase')
event('TRAINER_CLOSED')
-- If materials arrive after an explicit pause, queue edits and the pause both survive.
event('TRADE_SKILL_SHOW');tick(.5)
stock[2963]=0;event('BAG_UPDATE');A:StartCraftQueue(tail,'manual');A:PauseCraftQueue()
ok(A:EditCraftQueue(tail,1,'remove'),'paused queue is editable')
local paid=#calls;stock[2963]=5;event('BAG_UPDATE');tick(.6);eq(#calls,paid,'bag update does not resume a manual pause')
stock[2385]=4;event('BAG_UPDATE');A:StartCraftQueue(tail,'manual')
local beforeStops=stops
event('UNIT_SPELLCAST_SUCCEEDED','player','Brown Linen Vest','')
event('UNIT_SPELLCAST_SUCCEEDED','player','Brown Linen Vest','')
eq(q[1].count,1,'duplicate anonymous legacy receipt counted once');eq(stops,beforeStops+1,'anonymous receipt ends the native repeat')
A:PauseCraftQueue()
-- An unknown route recipe can be replaced by a known skill-up whose own
-- component is craftable even when that component is already gray.
A:PauseCraftQueue();NATIVE_PROFESSION='Inscription';rank=10
local component={id=990001,name='Test intermediate',difficulty='trivial',output=37101,min=1,max=1,reagents={{39151,'Pigment',1}}}
NATIVE_RECIPES.Inscription={component,fallback};stock[component.id]=2;stock[fallback.id]=0
A:SaveProfessionGoal(ins,'skill',18);event('TRADE_SKILL_SHOW');event('BAG_UPDATE')
local nextRow,why,parent=A:NextCraft(ins,'goal')
eq(why,'ready','alternative skill-up reachable through a component')
eq(nextRow.id,component.id,'craft gray component for alternate skill-up')
eq(parent.id,fallback.id,'alternative final recipe remains identified')
return n
