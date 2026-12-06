local A=MortoizesAuctions;local checks=0
local function check(v,label) assert(v,label);checks=checks+1 end
A:ShowDisenchant();local f=A.disenchantWindow;local cast=f.cast
check(#A.deState.rows==2 and A.deState.rows[1].id==100 and A.deState.rows[2].id==100,'materials, gems, unknown and insufficient-skill items excluded')
check(cast.attributes.type=='spell' and cast.attributes['target-slot']==1,'action exists before mouse event')
local function click()
 DISPATCH_HARDWARE=true
 cast.scripts.PreClick(cast,'LeftButton',false)
 SecureActionButton_OnClick(cast,'LeftButton',false)
 cast.scripts.PostClick(cast,'LeftButton',false)
 DISPATCH_HARDWARE=false
end
click()
check(DISPATCH_CASTS==1 and #DISPATCH_TARGETS==1 and DISPATCH_TARGETS[1][1]==0 and DISPATCH_TARGETS[1][2]==1,'original secure dispatcher casts and targets the selected bag slot')
check(A.dePending and A.dePending.sent and cast.attributes.type==nil,'post-click clears action after dispatch')
click();check(DISPATCH_CASTS==1,'second click cannot resend a pending disenchant')
A:DEEvent('UNIT_SPELLCAST_SUCCEEDED','player','Disenchant')
BAGS[0][1]=nil;GetNumLootItems=function() return 0 end
A:DEEvent('LOOT_OPENED');A:DEEvent('LOOT_CLOSED')
advance(.2);f=A.disenchantWindow;A:RenderDisenchant()
check(not A.dePending and A.deSelected.slot==5 and cast.attributes['target-slot']==5,'completion automatically selects and prepares next eligible item')
check(DISPATCH_CASTS==1,'automatic selection never automatically casts')
BAGS[0][5]={id=300,count=1};click()
check(DISPATCH_CASTS==1 and not A.dePending,'changed bag slot cancels inherited secure dispatch')
BAGS[0][5]={id=100,count=1};A:RenderDisenchant()
local saved=A.ActiveCraftQueue;A.ActiveCraftQueue=function() return {armed=true} end
A:RenderDisenchant();check(cast.disabled and f.status:GetText():find('Pause the craft queue',1,true),'busy craft queue visibly disables the cast')
A.ActiveCraftQueue=saved;A:RenderDisenchant();DISPATCH_RECEIPT=false;click()
check(DISPATCH_CASTS==2 and A.dePending,'missing native receipt tracked separately')
advance(2);A:DEPendingTick();A:RenderDisenchant()
check(not A.dePending and f.status:GetText():find('did not start',1,true),'missing spell start produces a visible retry state')
check(DISPATCH_CASTS==2,'missing receipt never retries automatically')
BAGS={[0]={}};for i=1,13 do BAGS[0][i]={id=100,count=1} end
GetContainerNumSlots=function(b) return b==0 and 13 or 0 end
A.deSelected=A:DERow(0,1);f.offset=4;A:RenderDisenchant()
check(f.offset==4,'manual scrolling does not snap back to the old selection')
A.deAdvanceAfter={bag=0,slot=9};A.deSelected=nil;f.offset=0;A:RenderDisenchant()
check(A.deSelected.slot==10 and f.offset>0,'automatic next selection scrolls into view')
check(DISPATCH_CASTS==2,'scrolling and next-item preparation never cast')
return {checks=checks,native_dispatch_casts=DISPATCH_CASTS,next_selection_automatic=true,native_taint_tested=false}
