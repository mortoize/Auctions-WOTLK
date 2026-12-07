local A=MortoizesAuctions
INIT();drain();MortoizeLocale_Mortoizes_Auctions='enUS'
local checks=0
local function check(v,label) assert(v,label);checks=checks+1 end
local proto=getmetatable(UIParent).__index
-- Fixture represents the secure template contract; it cannot prove native taint behavior.
local sample=CreateFrame('Button');local methods={RegisterForClicks=function(s,...) s.clicks={...} end}
local oldCreate=CreateFrame
CreateFrame=function(...)
 local f=oldCreate(...);f.RegisterForClicks=methods.RegisterForClicks;return f
end
RegisterStateDriver=function(f,state,value) f.secureVisibility=value end
GetNumSkillLines=function() return 1 end
local rank=450;local known=true
GetSkillLineInfo=function() return 'Enchanting',false,nil,rank end
GetSpellInfo=function(id) if id==13262 then return 'Disenchant' end end
IsSpellKnown=function(id) return known and id==13262 end
ITEMINFO={[100]={quality=2,itemLevel=40,slot='INVTYPE_CHEST',maxStack=1},[101]={quality=3,itemLevel=50,slot='INVTYPE_WEAPON',maxStack=1},[102]={quality=4,itemLevel=200,slot='INVTYPE_CHEST',maxStack=1}}
local group={25,1,'100-102'}
A.deIndex={[100]=group,[101]=group,[102]=group}
local data=A.disenchantData;A.disenchantData={loot={[1]={{10940,100,0,1,2}}}}
BAGS={[0]={{id=100,count=1},{id=100,count=1},{id=101,count=1},{id=102,count=1}},[-1]={{id=100,count=1}}}
GetContainerNumSlots=function(b) return b==0 and 4 or b==-1 and 1 or 0 end
A:SnapshotBags(false);A:SnapshotBags(true)
local cfg=A:DEConfig();check(not cfg.enabled,'new helper is opt-in')
check(#A:DEEvaluate().candidates==0,'disabled helper cannot prepare items')
cfg.enabled=true;local rule=cfg.rules[1]
check(#A:DEEvaluate().candidates==2 and #A:DEEvaluate().bank==0,'default greens and bags only')
rule.qualities[3]=true;rule.kind='weapon'
check(#A:DEEvaluate().candidates==1 and A:DEEvaluate().candidates[1].id==101,'quality and equipment type rule')
rule.kind='any';rule.maxLevel=45
check(#A:DEEvaluate().candidates==2,'item-level range')
rule.always['101']=true
check(#A:DEEvaluate().candidates==3,'explicit list bypasses quality and item-level gate')
cfg.never['101']=true
check(#A:DEEvaluate().candidates==2,'never list takes precedence')
cfg.never={};rule.always={};rule.qualities[3]=nil;rule.maxLevel=200
rule.keep=1;check(#A:DEEvaluate().candidates==1,'keep quantity protected')
rule.keep=0;rank=1;check(#A:DEEvaluate().candidates==0,'required enchanting rank protected');rank=450
known=false;check(#A:DEEvaluate().candidates==0,'unlearned spell protected');known=true
GetNumEquipmentSets=function() return 1 end
GetEquipmentSetInfo=function() return 'Healing' end
GetEquipmentSetItemIDs=function() return {[1]=100} end
check(#A:DEEvaluate().candidates==0,'all copies of equipment-set ID protected')
GetNumEquipmentSets=function() return 0 end
BAGS[0][1].locked=true;check(#A:DEEvaluate().candidates==1,'locked item protected');BAGS[0][1].locked=false
ITEMINFO[100]=false;check(#A:DEEvaluate().candidates==0,'uncached item not assumed eligible')
ITEMINFO[100]={quality=2,itemLevel=40,slot='INVTYPE_CHEST',maxStack=1}
rule.binding='bound';BAGS[0][1].bound=true
check(#A:DEEvaluate().candidates==1 and A:DEEvaluate().candidates[1].slot==1,'binding uses live tooltip')
rule.binding='unbound';check(#A:DEEvaluate().candidates==1 and A:DEEvaluate().candidates[1].slot==2,'tradeable rule')
rule.binding='any'
local own=A.db.characters[A:Character()]
own.craftQueues={[197]={{id=777,count=1}}};A.db.nativeRecipes=A.db.nativeRecipes or {}
A.db.nativeRecipes[A:Character()]={recipes={[777]={id=777,profession='Tailoring',reagents={{100,2,'Armor'}},outputs={{999,1}}}}}
check(#A:DEEvaluate().candidates==0,'real queue planner reserves disenchantable reagents')
own.craftQueues[197][1].id=999999
check(#A:DEEvaluate().candidates==0,'unknown queue cannot release reservations')
own.craftQueues={}
-- Secure UI must keep template OnClick and recheck the displayed native slot per click.
A:ShowDisenchant();local f=A.disenchantWindow;local cast=f.cast
check(cast.template=='SecureActionButtonTemplate' and not cast.scripts.OnClick,'secure template click is not replaced')
check(cast.secureVisibility=='[combat] hide; show','native combat visibility configured')
check(f.templateStyle=='Default' and cast.fontString.themeFont,'native ElvUI frame and profile font')
check(cast.clicks[1]=='LeftButtonUp','one release click per item')
cast.scripts.PreClick(cast)
check(A.dePending and cast.attributes.type=='spell' and cast.attributes['target-bag']==0 and cast.attributes['target-slot']==1,'secure exact-slot attributes prepared')
local pending=A.dePending;cast.scripts.PreClick(cast)
check(A.dePending==pending and cast.attributes.type==nil,'second click cannot repeat in-flight cast')
A:StartCraftQueue({skillLineId=333},'manual');check(not A:ActiveCraftQueue(),'disenchant transaction excludes starting a craft session')
A:DEEvent('UNIT_SPELLCAST_START','player','Disenchant',nil,12,13262)
A:DEEvent('UNIT_SPELLCAST_FAILED','player','Disenchant',nil,11,13262)
check(A.dePending==pending,'late receipt from another native cast is ignored')
A:DEEvent('UNIT_SPELLCAST_INTERRUPTED','player','Disenchant',nil,12,13262)
check(not A.dePending and cast.attributes.type==nil,'interruption clears action without retry')
BAGS[0][1]={id=101,count=1};cast.scripts.PreClick(cast)
check(not A.dePending,'changed selected slot cannot cast');BAGS[0][1]={id=100,count=1}
A:RenderDisenchant();COMBAT=true;cast.scripts.PreClick(cast)
check(not A.dePending,'no action mutation or cast in combat');COMBAT=false
A.trade={};cast.scripts.PreClick(cast);check(not A.dePending,'AH operation excludes disenchant');A.trade=nil
local oldActive=A.ActiveCraftQueue;A.ActiveCraftQueue=function() return {cast={}} end
cast.scripts.PreClick(cast);check(not A.dePending,'native craft session excludes disenchant');A.ActiveCraftQueue=oldActive
-- Loot may open before the success event; unrelated or unknown loot is not collected.
local loot={{id=10940,count=2}};local collected=0
GetNumLootItems=function() return #loot end
GetLootSlotLink=function(i) return link(loot[i].id) end
GetLootSlotInfo=function(i) return 1,'Dust',loot[i].count end
LootSlot=function() collected=collected+1 end
A:RenderDisenchant();cast.scripts.PreClick(cast);A:DEEvent('LOOT_OPENED')
check(collected==0,'early loot not collected before cast acknowledgment')
BAGS[0][1]=nil;A:DEEvent('UNIT_SPELLCAST_SUCCEEDED','player','Disenchant')
check(collected==1 and A.dePending,'own confirmed material loot collected without recasting')
A:DEEvent('LOOT_CLOSED');check(not A.dePending and #cfg.log==1,'finished loot logs one source item')
A:RenderDisenchant();check(A.deSelected and A.deSelected.slot==2 and A.dePrepared,'next source is automatically selected and prepared')
cast.scripts.PreClick(cast)
BAGS[0][2]=nil;loot={{id=999,count=1}}
A:DEEvent('UNIT_SPELLCAST_SUCCEEDED','player','Disenchant');A:DEEvent('LOOT_OPENED')
check(collected==1,'unexpected loot remains for manual collection')
A:DEEvent('LOOT_CLOSED');check(not A.dePending and #cfg.log==2,'manual collection still completes transaction')
-- Open-bank candidates use the shared confirmed transfer controller, never a bank spell target.
BAGS={[0]={},[-1]={{id=100,count=1}}};A.bankOpen=true;rule.bank=true;A:SnapshotBags(false);A:SnapshotBags(true)
local sizes={[0]=4,[-1]=1};GetContainerNumSlots=function(b) return sizes[b] or 0 end
GetContainerNumFreeSlots=function() return 4,0 end
local cursor,moves
GetCursorInfo=function() return cursor and 'item' end
PickupContainerItem=function(b,s)
 if cursor then BAGS[b]=BAGS[b] or {};BAGS[b][s]=cursor;cursor=nil;moves=(moves or 0)+1
 else cursor=BAGS[b][s];BAGS[b][s]=nil end
end
ClearCursor=function() cursor=nil end
A:RenderDisenchant();check(#A.deState.bank==1 and cast.disabled,'bank item requires preparation first')
A:DEBankWithdraw();check(moves==1 and A:QueueSupplyBusy(),'single bank transfer starts shared transaction')
A:DEBankWithdraw();check(moves==1,'pending transfer cannot duplicate')
for _,driver in ipairs(FRAMES) do if driver.registered and driver.registered.BAG_UPDATE and driver.scripts.OnEvent then driver.scripts.OnEvent(driver,'BAG_UPDATE',0) end end
for _,driver in ipairs(FRAMES) do if driver.scripts.OnUpdate then driver.scripts.OnUpdate(driver,.4) end end
check(not A:QueueSupplyBusy() and #A:DEEvaluate().candidates==1,'native bag receipt completes shared transfer')
A.bankOpen=false;check(#A:DEEvaluate().bank==0,'closed bank cannot be scanned or cast')
local options=A:BuildDEOptions();check(options.args.rule.args.quality2 and options.args.never,'rule editor contains quality and exclusions')
options.args.rule.args.minLevel.set(nil,100);options.args.rule.args.maxLevel.set(nil,20)
check(#A:DEEvaluate().candidates==0,'inverted level interval selects nothing')
options.args.rule.args.minLevel.set(nil,1);options.args.rule.args.maxLevel.set(nil,200)
options.args.create.set(nil,'Blue armor');check(#cfg.rules==2 and not cfg.rules[2].enabled,'new rule starts disabled')
check(not options.args.delete.disabled(),'selected rule has an available delete control')
options.args.delete.func();check(#cfg.rules==1,'selected rule deleted')
options.args.delete.func();check(#cfg.rules==0 and #A:DEEvaluate().rows==0,'last rule can be deleted and selects nothing')
check(options.args.rule.hidden() and options.args.delete.disabled(),'empty editor is safe')
options.args.create.set(nil,'Fresh rule');check(#cfg.rules==1 and not cfg.rules[1].enabled,'new rule works after deleting every rule')
check(options.args.never.validate(nil,'100 101')==true and options.args.never.validate(nil,'bad-id')~=true,'ID list validation')
-- Full generated reference is built cooperatively and has the imported number of IDs.
A.disenchantData=data;A.deIndex=nil;A:BuildDEIndex();local slices=drain();local ids=0
for id in pairs(A.deIndex) do ids=ids+1 end
check(ids==18524 and slices<100,'compressed reference expands within scheduler slices')
return {checks=checks,reference_items=ids,index_resumes=slices,secure_client_tested=false}
