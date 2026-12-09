local A=MortoizesAuctions
INIT(); drain(); AuctionFrame:Show(); A:Event('AUCTION_HOUSE_SHOW'); drain()
local n=0
local function ok(v,msg) assert(v,msg); n=n+1 end
local function eq(a,b,msg) ok(a==b,(msg or '')..' expected '..tostring(b)..' got '..tostring(a)) end
eq(#A.professionData.routes,15)
for _,r in ipairs(A.professionData.routes) do eq(#A:ProfessionMaterials(r.id,450,'stocked'),0,'450 has no remaining purchases') end
for _,source in ipairs({'ah_farm','ah_craft','ah_disenchant','ah_milling','ah_prospecting','ah_daily_vendor_exchange'}) do ok(A:IsAuctionMaterial({source=source}),'all AH source variants supported') end
ok(not A:IsAuctionMaterial({source='vendor'}),'vendor excluded')
GetSpellInfo=function() return 'Cooking' end
GetNumSkillLines=function() return 2 end
GetSkillLineInfo=function(i) if i==1 then return 'Secondary',true else return 'Cooking',false,false,225 end end
eq(A:ProfessionSkill(A:ProfessionRoute('185')),225,'base skill detected')
local p=A.panels.Buy
p.serverMin:SetText('70'); p.serverMax:SetText('80')
local form=A:ReadBrowseForm(); eq(form.query.minLevel,70); eq(form.filter.reqMin,70)
p.applied={name='previous',quality=4,reqMin=70}; p.name:SetText('unsent'); A:ApplyLocalFilters(); eq(p.applied.name,'previous'); eq(p.applied.reqMin,70)
A:ResetServerSearch(); eq(p.serverMin:GetText(),''); eq(p.min:GetText(),'','character level is a server input')
local f={stats={{stat='ITEM_MOD_DEFENSE_SKILL_RATING_SHORT',min=10},{stat='ITEM_MOD_STAMINA_SHORT',min=20}}}
local row={key='1',name='Item1',count=1,buyout=100,owner='Trader',quality=4}
eq(A:MatchesBrowse(row,f,{stats={ITEM_MOD_DEFENSE_SKILL_RATING_SHORT=12,ITEM_MOD_STAMINA_SHORT=20}}),true)
eq(A:MatchesBrowse(row,f,{stats={ITEM_MOD_DEFENSE_SKILL_RATING_SHORT=12}}),false)
eq(A:MatchesBrowse(row,f,{}),nil,'missing stats remain unknown')
BAGS[0]={{id=1,count=1,bound=true},{id=1,count=1}}
eq(A:CanAuctionBagItem(0,1),false,'bound instance excluded'); eq(A:CanAuctionBagItem(0,2),true,'unbound same ID retained')
BAGS={}; A:SnapshotBags(false)
LIST={offer(200,2,200),offer(200,1,150)}; TOTAL=2
local quote,why
ok(A:QuoteMaterials({{key='200',quantity=2,scope='bags',cap=0}},0,function(q,e) quote=q; why=e end))
eq(A:StartScan({name='manual'}),nil,'unrelated queries cannot interrupt acquisition')
readyPage(); drain(); ok(quote and not why,'complete quote produced'); eq(quote.cost,200,'cheapest stack'); eq(quote.plans[1].need,2)
eq(A:BuyMaterialQuote(quote,199),nil,'budget enforced')
BAGS[0]={{id=200,count=1}}; A:SnapshotBags(false)
local _,err=A:BuyMaterialQuote(quote,1000); eq(err,'stock-changed','new bag items invalidate quote')
BAGS={}; A:SnapshotBags(false)
ok(A:BuyMaterialQuote(quote,1000)); ok(A.readyBuy and not A.scan,'current page revalidated without another query')
A:StopProcurement('cancelled'); drain(); eq(A.scan,nil); eq(CALLS.buy,nil,'stop before validation cannot purchase')
local purchased=0
ok(A:BuyMaterialQuote(quote,1000,function(e) purchased=purchased+e.count end)); readyPage(); drain()
ok(A.readyBuy and not A.trade,'background scan only prepares; no purchase sent');A:BuyClick(A.readyBuy.row,false,A.procurement);ok(A.trade,'click sends purchase without a dialog'); eq(CALLS.buy[3],200)
A:StopProcurement('cancelled'); A:TradingEvent('CHAT_MSG_SYSTEM',ERR_AUCTION_BID_PLACED); drain()
eq(purchased,2,'confirmed in-flight purchase counted even after stop'); eq(A.procurement,nil)
CALLS.buy=nil; LIST={}; TOTAL=0
ok(A:BuyMaterialQuote(quote,1000)); readyPage(); drain(); eq(A.procurement,nil,'missing offer stops queue'); eq(CALLS.buy,nil)
NOW=NOW+121; local _,expired=A:BuyMaterialQuote(quote,1000); eq(expired,'quote-expired')
-- Actual 3.3.5 EditBoxes do not inherit Button enable/disable methods.
local prof=A.panels.Professions
ok(prof.start.Enable==nil and prof.start.Disable==nil,'strict EditBox fixture')
A:ShowWindow('Professions'); A:Render()
eq(prof.start.mouseEnabled,true); eq(prof.start.keyboardEnabled,true)
A.procurement={entries={},index=0}; A:Render()
eq(prof.start.mouseEnabled,false); eq(prof.start.keyboardEnabled,false)
eq(prof.route.disabled,true)
A.window.stopButton.scripts.OnClick(); A:Render()
eq(prof.start.mouseEnabled,true); eq(prof.start.keyboardEnabled,true); eq(prof.route.disabled,false)
prof.route:SetValue('171'); A:LoadProfessionSelection(); A:Render(); ok(#prof.materials>0,'route loads after stop')
-- Stopping the network stage releases the slot immediately, without a commit drain.
LIST={offer(201,1,300)}; TOTAL=100
ok(A:StartScan({name='Item201'})); readyPage(); ok(A.scan,'multi-page query active')
A.window.stopButton.scripts.OnClick()
eq(A.scan,nil); eq(A.jobs.commit,nil); eq(A.paused,nil)
ok(A:StartScan({name='replacement'}),'new search starts immediately'); A:StopSearch()
-- Stop after the last network page but BEFORE the summary coroutine/callback.
local continued=false; TOTAL=1
ok(A:StartScan({name='Item201'},function() continued=true end)); readyPage()
ok(A.jobs.commit,'summary pending after final page')
A.window.stopButton.scripts.OnClick(); drain()
eq(continued,false,'cancelled callback cannot restart a queue'); eq(A.jobs.commit,nil)
ok(A:StartScan({name='after-summary-stop'})); A:StopSearch()
-- Pause/resume uses the same cancellation boundary and can resume immediately.
ok(A:StartScan({name='paused-query'})); A.window.pauseButton.scripts.OnClick()
eq(A.paused.name,'paused-query'); eq(A.jobs.commit,nil)
A.window.pauseButton.scripts.OnClick(); eq(A.scan.query.name,'paused-query'); A:StopSearch()
-- Queued material search is stopped through the real header button.
local cancelled
ok(A:QuoteMaterials({{key='200',quantity=2,scope='bags'}},0,function(q,e) cancelled=e end))
A.window.stopButton.scripts.OnClick(); drain()
eq(cancelled,'cancelled'); eq(A.procurement,nil); eq(A.scan,nil); eq(A.jobs.commit,nil)
A:ShowWindow('Buy'); A:Render(); A:ShowWindow('Professions'); A:Render()
-- Preset selection must show the actual stat list, without converting OR to AND.
p=A.panels.Buy; p.statRows[1].stat:SetValue('ITEM_MOD_STAMINA_SHORT'); p.statRows[1].amount:SetText('20')
p.preset.scripts.OnClick(); A.choiceMenu.rows[4].scripts.OnClick()
eq(p.preset.value,'PROTWAR'); eq(p.statSection,'preset'); ok(p.presetStatsPage:IsShown()); ok(not p.customStatsPage:IsShown())
eq(p.statRows[1].stat.value,'ITEM_MOD_STAMINA_SHORT','custom stat preserved'); eq(p.statRows[1].amount:GetText(),'20')
for _,language in ipairs({'huHU','enUS'}) do
 MortoizeLocale_Mortoizes_Auctions=language
 for _,profile in ipairs(A.filterPresets) do
  ok(#profile.stats<=#p.presetStatLabels,'entire preset fits visible cells')
  p.preset:SetValue(profile.id); A:ShowStatSection('preset')
  for i,stat in ipairs(profile.stats) do
   local name; for _,choice in ipairs(A.statChoices) do if choice[1]==stat then name=choice[2] end end
   ok(name and p.presetStatLabels[i]:GetText()==name..' > 0','every preset stat remains English')
  end
  for i=#profile.stats+1,#p.presetStatLabels do eq(p.presetStatLabels[i]:GetText(),'','no stale stat from previous preset') end
 end
end
A:LoadBrowseForm({filter={preset='PROTWAR',stats={{stat='ITEM_MOD_STAMINA_SHORT',min=20}}}})
eq(p.statSection,'preset'); eq(p.statRows[1].amount:GetText(),'20'); ok(p.customStatsTab:GetText():find('(1)',1,true))
p.customStatsTab.scripts.OnClick(); ok(p.customStatsPage:IsShown()); ok(not p.presetStatsPage:IsShown())
local onlyDefense={slot='INVTYPE_HEAD',subclass='Plate',stats={ITEM_MOD_DEFENSE_SKILL_RATING_SHORT=1}}
eq(A:MatchesBrowse(row,{preset='PROTWAR'},onlyDefense),true,'one template stat is enough')
eq(A:MatchesBrowse(row,{preset='PROTWAR',stats={{stat='ITEM_MOD_STAMINA_SHORT',min=20}}},onlyDefense),false,'custom minimum still required')
A:LoadBrowseForm({}); eq(p.statSection,'custom'); eq(p.presetStatLabels[1]:GetText(),'','reset removes preset content')
-- Screenshot regression: Rowan's Rifle has tank stats, but DK cannot equip guns.
local gun={key='50444',name="Rowan's Rifle of Silver Bullets",count=1,buyout=100,owner='Trader',quality=4,usable=true}
local gunInfo={slot='INVTYPE_RANGEDRIGHT',subclass='Guns',requiredLevel=80,stats={ITEM_MOD_STRENGTH_SHORT=39,ITEM_MOD_STAMINA_SHORT=77,ITEM_MOD_HIT_RATING_SHORT=26,ITEM_MOD_DODGE_RATING_SHORT=34,ITEM_MOD_PARRY_RATING_SHORT=34}}
eq(A:MatchesBrowse(gun,{preset='BTANK'},gunInfo),false,'BDK excludes gun despite several matching stats')
eq(A:MatchesBrowse(gun,{usable=true},gunInfo),false,'own usable filter distrusts server gun result')
eq(A:MatchesBrowse(gun,{},gunInfo),true,'unfiltered auction browser still permits guns')
eq(A:MatchesBrowse(gun,{preset='PROTWAR'},gunInfo),true,'warrior can equip gun with matching stats')
local sword=A:Copy(gunInfo); sword.slot='INVTYPE_2HWEAPON'; sword.subclass='Two-Handed Swords'
eq(A:MatchesBrowse(gun,{preset='BTANK',usable=true},sword),true,'DK two-handed sword retained')
local dagger=A:Copy(sword); dagger.slot='INVTYPE_WEAPON'; dagger.subclass='Daggers'
eq(A:MatchesBrowse(gun,{preset='BTANK'},dagger),false,'DK dagger rejected')
local shield=A:Copy(sword); shield.slot='INVTYPE_SHIELD'; shield.subclass='Shields'
eq(A:MatchesBrowse(gun,{preset='BTANK'},shield),false,'DK shield rejected')
local plate=A:Copy(sword); plate.slot='INVTYPE_HEAD'; plate.subclass='Plate'
eq(A:MatchesBrowse(gun,{preset='FIRE'},plate),false,'mage plate rejected')
local noStats=A:Copy(sword); noStats.stats={ITEM_MOD_INTELLECT_SHORT=99}
eq(A:MatchesBrowse(gun,{preset='BTANK'},noStats),false,'no BDK stats rejected')
local missing=A:Copy(sword); missing.stats=nil
eq(A:MatchesBrowse(gun,{preset='BTANK'},missing),nil,'uncached stats remain unknown')
missing=A:Copy(sword); missing.subclass='Not cached'
eq(A:MatchesBrowse(gun,{preset='BTANK'},missing),nil,'unknown equipment category is not accepted')
gun.usable=false; eq(A:MatchesBrowse(gun,{usable=true},sword),false,'native unusable flag respected')
gun.usable=true; sword.requiredLevel=81; eq(A:MatchesBrowse(gun,{usable=true},sword),false,'current player level enforced')
p.usable:SetChecked(true); p.serverMin:SetText('80')
local search=A:ReadBrowseForm(); eq(search.query.usable,true); eq(search.filter.usable,true); eq(search.filter.reqMin,80)
eq(p.min,p.serverMin,'only one min character-level control'); eq(p.max,p.serverMax,'only one max character-level control')
MortoizeLocale_Mortoizes_Auctions='huHU'
for _,entry in ipairs(p.statRows[1].stat:Entries()) do
 for _,stat in ipairs(A.statChoices) do if entry[1]==stat[1] then eq(entry[2],stat[2],'stat dropdown stays English') end end
end
return n
