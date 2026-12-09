local A=MortoizesAuctions
local n=0
local function check(value,msg) assert(value,msg);n=n+1 end
local function eq(value,want,msg) check(value==want,msg..' ('..tostring(value)..' / '..tostring(want)..')') end
local rank=400
local known={}
GetNumSkillLines=function() return 1 end
GetSkillLineInfo=function() return 'Engineering',false,false,rank end
IsSpellKnown=function(id) return known[id]==true end
INIT();drain();A:Event('AUCTION_HOUSE_SHOW');drain();A:ShowWindow('Professions')
local p=A.panels.Professions
p.route:SetValue('202');A:LoadProfessionSelection()
local route=A:ProfessionRoute('202')
local character=A.db.characters[A:Character()]
local function rows(at,mode)
 local by={}
 for _,r in ipairs(A:ProfessionShoppingRows(route,at,mode,true)) do
  check(not by[r.key],'one row per required item');by[r.key]=r
 end
 return by
end
eq(A:GetProfessionGoal(route),450,'default goal for legacy character')
p.goalButton.scripts.OnClick()
local picker=A.goalPicker
picker.skill:SetText('405');picker.apply.scripts.OnClick()
eq(A:GetProfessionGoal(route),405,'numeric goal saved through picker')
local expected=rows(400,'expected')
eq(expected['36916'].quantity,36,'expected Cobalt Bars')
eq(expected['37705'].quantity,3,'expected Crystallized Water')
local stocked=rows(400,'stocked')
eq(stocked['36916'].quantity,60,'stocked Cobalt Bars')
eq(stocked['37705'].quantity,5,'stocked Crystallized Water')
character.bank={['39683']=1,['39681']=2}
local withBank=rows(400,'expected')
eq(withBank['36916'].quantity,24,'owned intermediate components')
eq(withBank['37705'].quantity,2,'owned tube reduces water demand')
character.bank={}
check(not next(rows(405,'stocked')),'no tool, reagent or book beyond numeric cap')
check(not A:SaveProfessionGoal(route,'skill','451'),'invalid cap rejected')
eq(A:GetProfessionGoal(route),405,'invalid input does not mutate goal')
p.goalButton.scripts.OnClick();picker.search:SetText('nitro')
eq(#picker.matches,1,'case-insensitive recipe search')
picker.rows[1].scripts.OnClick(picker.rows[1])
eq(select(2,A:GetProfessionGoal(route)).id,55016,'chosen spell survives picker close')
eq(select(2,A:GetProfessionGoal(route)).fee,125000,'trainer fee in copper')
local teachers=A:GoalRecipeSources(55016)
eq(#teachers,5,'verified stationary Nitro trainers')
for _,r in ipairs(teachers) do
 local v=A.vendorData[r.index]
 if v.id==33586 then eq(v.zone,'IcecrownGlacier','Argent Tournament mapping') end
 check(v.id~=25277,'moving trainer excluded from waypoints')
end
local learn=rows(405,'stocked')
check(not next(learn),'learning a trainer recipe does not craft it')
local _,goal,complete=A:ProfessionGoalLimit(route,true)
check(goal and not complete,'rank threshold alone cannot complete recipe')
known[55016]=true
check(not next(rows(200,'expected')),'known target immediately stops purchases')
check(select(3,A:ProfessionGoalLimit(route,true)),'live knowledge completes goal')
known[55016]=nil;known[20593]=true
eq(A:ProfessionGoalLimit(route,true),390,'permanent Engineering bonus for trainer')
A:SaveProfessionGoal(route,'skill',405)
eq(A:ProfessionGoalLimit(route,true),405,'numeric goal ignores racial bonus')
known[20593]=nil
A:SaveProfessionGoal(route,'recipe',55016)
GetNumTrainerServices=function() return 1 end
GetTrainerServiceItemLink=function() return '|Hspell:55016|h[Nitro Boosts]|h' end
GetTrainerServiceInfo=function() return 'Nitro Boosts','', 'available' end
A:Event('TRAINER_SHOW')
check(not next(rows(390,'stocked')),'current trainer availability supersedes modeled rank')
check(not select(3,A:ProfessionGoalLimit(route,true)),'available is not learned')
A:Event('TRAINER_CLOSED')
eq(A:ProfessionGoalLimit(route,true),405,'closing trainer removes temporary availability evidence')

-- A second, off-route goal requires its teaching item even at the learning threshold.
p.goalButton.scripts.OnClick();picker.search:SetText('23080')
eq(#picker.matches,1,'spell ID selects a different recipe')
picker.rows[1].scripts.OnClick(picker.rows[1])
local book=rows(275,'stocked')['18656']
check(book and book.quantity==1 and book.source=='ah_recipe','target teaching item enters procurement')
eq(#A:ProfessionQuoteEntries({book},true),1,'off-route book enters recipe-only quote')
check(#A:GoalRecipeSources(23080)>0,'source lookup for off-route vendor schematic')
character.bank={['18656']=1}
eq(A:ProfessionNeed(book),0,'book already in bank')
character.bank={}
-- A quest/world recipe has a verified learning threshold in the Wrath player-recipe reference.
p.goalButton.scripts.OnClick();picker.search:SetText('22704');picker.rows[1].scripts.OnClick(picker.rows[1])
eq(select(2,A:GetProfessionGoal(route)).id,22704,'world recipe stays selectable')
eq(A:GetProfessionGoal(route),300,'world recipe learning threshold')
local jewels=A:ProfessionRoute('755')
A:SaveProfessionGoal(jewels,'recipe',39737)
character.bank={['35270']=1}
local jrows=A:ProfessionShoppingRows(jewels,450,'expected',true)
eq(#jrows,1,'equivalent teaching books produce just one requirement')
eq(jrows[1].itemId,35270,'use owned equivalent')
eq(A:ProfessionNeed(jrows[1]),0,'no buyout with an equivalent in the bank')
character.bank={}
local other=A:ProfessionRoute('171')
check(A:GoalRecipes(other)[28583].source=='discovery','discovery recipe catalog')
eq(A:GetProfessionGoal(other),450,'separate character profession setting')
local cooking=A:ProfessionRoute('185')
A:SaveProfessionGoal(cooking,'skill',300)
eq(A:GetProfessionGoal(A:ProfessionRoute('cooking_fish')),300,'profiles share profession goal')
local oldCharacter=A.Character
A.Character=function() return 'Other/Character' end
eq(A:GetProfessionGoal(route),450,'other character keeps its goal')
A.Character=oldCharacter

-- Real bid path. Keep one outstanding receipt across a goal change, discard all subsequent stacks.
rank=400;A:SaveProfessionGoal(route,'skill',405);p.mode:SetValue('expected');A:RefreshProfessionProgress()
LIST={offer(36916,18,900),offer(36916,18,910)};TOTAL=2
local quote
A:QuoteMaterials({{key='36916',quantity=36,scope='bags'}},0,function(q) quote=q end)
advance(2);readyPage();drain()
check(quote and #quote.plans==1,'profession material offer')
quote.professionPlan=true;quote.goalRevision=p.goalRevision
local sent,received=0,0
PlaceAuctionBid=function() sent=sent+1 end
check(A:BuyMaterialQuote(quote,2000,function(e) received=received+e.count end),'prepare selected target')
advance(2);readyPage();drain()
A:BuyClick(A.readyBuy.row,false,A.procurement)
eq(sent,1,'first stack submitted')
A:SaveProfessionGoal(route,'skill',400)
check(A.trade,'unacknowledged bid retained')
A:TradingEvent('CHAT_MSG_SYSTEM',ERR_AUCTION_BID_PLACED)
drain();eq(received,18,'receipt accounted for once')
eq(sent,1,'no stale followup bid');check(not A.procurement,'obsolete queue completed')
check(not A:BuyMaterialQuote(quote,2000),'old quote cannot prepare another purchase')

-- An unrelated linked profession window cannot prove the character knows the selected recipe.
A:SaveProfessionGoal(route,'recipe',55016)
GetNumTradeSkills=function() return 1 end
GetTradeSkillRecipeLink=function() return '|Henchant:55016|h[Nitro Boosts]|h' end
IsTradeSkillLinked=function() return true end
check(not select(3,A:ProfessionGoalLimit(route,true)),'linked recipe ignored')
IsTradeSkillLinked=function() return false end
check(select(3,A:ProfessionGoalLimit(route,true)),'own live recipe confirms completion')
return n
