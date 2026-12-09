local A=MortoizesAuctions
INIT(); drain(); AuctionFrame:Show(); A:Event('AUCTION_HOUSE_SHOW'); drain()
local n=0
local function ok(v,msg) assert(v,msg); n=n+1 end
local function eq(a,b,msg) ok(a==b,(msg or '')..' expected '..tostring(b)..' got '..tostring(a)) end
A:ShowWindow('Professions'); local p=A.panels.Professions
eq(p.farm:GetChecked(),true); eq(p.vendor:GetChecked(),false)
ok(A:ProfessionAuctionMaterial({source='farm'})); ok(A:ProfessionAuctionMaterial({source='ah_farm'}))
ok(not A:ProfessionAuctionMaterial({source='vendor'}))
p.vendor:SetChecked(true); p.vendor.scripts.OnClick(); ok(A:ProfessionAuctionMaterial({source='vendor'})); eq(A.db.settings.professionVendor,true)
p.farm:SetChecked(false); p.farm.scripts.OnClick(); eq(A:ProfessionAuctionMaterial({source='ah_farm'}),false)
ok(A:ProfessionAuctionMaterial({source='ah_disenchant'}),'other AH sources unaffected')
p.vendor:SetChecked(false); p.vendor.scripts.OnClick(); p.farm:SetChecked(true); p.farm.scripts.OnClick()
p.materials={{key='200',name='First',quantity=1,scope='bags',source='ah_farm'}, {key='201',name='Second',quantity=1,scope='bags',source='farm'}, {key='202',name='Vendor',quantity=1,scope='bags',source='vendor'}}
p.baseHave={}; p.acquired={}; p.quote=nil; p.quoteProgress=nil
LIST={offer(200,1,100)}; TOTAL=1
p.quoteButton.scripts.OnClick(); ok(A.scan,'top scan button starts query'); eq(#A.procurement.entries,2,'vendor excluded from quote')
readyPage(); drain(); ok(A.procurement and A.scan,'second material still being queried')
eq(p.quote,nil,'cannot purchase incomplete quote'); eq(p.quoteProgress.cost,100,'first material published immediately')
A:Render(); eq(p.table.rows[1].cells[7]:GetText(),A:Money(100)); ok(p.detail:GetText():find(A:Money(100),1,true),'partial total includes first completed price')
ok(p.detail:GetText():find('hiányos',1,true),'partial total marked'); ok(p.detail:GetText():find('külön beszerzendő',1,true),'excluded cost not presented as zero')
ok(p.table.rows[1].data.link,'row contains actual hyperlink'); p.table.rows[1].scripts.OnEnter(); eq(GameTooltip.hyperlink,p.table.rows[1].data.link:match('|H([^|]+)|h'),'native tooltip receives item payload')
LIST={offer(201,1,250)}; readyPage(); drain(); A:Render()
ok(p.quote,'complete quote available'); eq(p.quote.cost,350); eq(p.table.rows[2].cells[7]:GetText(),A:Money(250))
ok(not p.detail:GetText():find('hiányos',1,true)); ok(p.detail:GetText():find('külön beszerzendő',1,true))
p.acquired['200']=1; p.vendor:SetChecked(true); p.vendor.scripts.OnClick(); eq(p.quote,nil,'source change invalidates quote'); eq(p.quoteProgress,nil); eq(p.acquired['200'],1,'source change retains purchases')
LIST={offer(202,1,90)}; TOTAL=1
local quoted
ok(A:QuoteMaterials({{key='202',quantity=1,source='vendor',auctionAllowed=true}},0,function(q) quoted=q end))
readyPage(); drain(); ok(quoted and quoted.cost==90,'explicit vendor opt-in reaches planner')
eq(A:CategoryLabel('Weapon'),'Weapon'); eq(A:CategoryLabel('Plate'),'Plate')
for _,language in ipairs({'huHU','enUS'}) do
 MortoizeLocale_Mortoizes_Auctions=language; A:InsertOptions()
 local guide=ElvUI[1].Options.args.mortoizesAuctions.args.help
 eq(guide.childGroups,'tree');eq(#A.DocumentationLocale:Pages(),12,'full guide includes installation and language chapters')
 for _,id in ipairs(A.DocumentationLocale.guide.order) do
  local content=guide.args[id].args.guide.args.content.name()
  eq(content,A.DocumentationLocale:HelpText(id),'each EC leaf retains the full manual')
  ok(#content>500,'guide topics contain usable instructions')
 end
end
MortoizeLocale_Mortoizes_Auctions='huHU'; A.db.settings.professionFarm=true
p.materials={}; for id=301,303 do p.materials[#p.materials+1]={key=tostring(id),name='Material'..id,quantity=2,source='ah_farm',scope='bags'} end
p.acquired={}; p.baseHave={}; p.quote=nil; p.quoteProgress=nil
LIST={}; TOTAL=0; p.quoteButton.scripts.OnClick(); readyPage(); drain()
ok(A.scan and A.procurement,'empty first material does not stop profession scan')
ok(p.quoteProgress.unavailable['301'],'missing price recorded immediately')
LIST={offer(302,1,100)}; TOTAL=1; readyPage(); drain()
ok(A.scan and A.procurement,'insufficient quantity also continues'); ok(p.quoteProgress.unavailable['302'])
LIST={offer(303,2,250)}; TOTAL=1; readyPage(); drain(); A:Render()
eq(A.procurement,nil,'queue finishes normally after last material'); ok(p.quote); eq(p.quote.complete,false)
eq(p.quote.cost,250,'available later material included'); eq(#p.quote.plans,1)
eq(p.table.rows[1].cells[7]:GetText(),'Nem elérhető'); eq(p.table.rows[3].cells[7]:GetText(),A:Money(250))
ok(p.detail:GetText():find('hiányos',1,true)); eq(p.buyButton.disabled,false,'available portion remains buyable')
local bought=A:BuyMaterialQuote(p.quote,1000); eq(bought,true,'backend accepts available portion'); A:StopProcurement('cancelled');drain()
local empty
LIST={}; TOTAL=0
ok(A:QuoteMaterials({{key='304',quantity=1,source='ah_farm'}},0,function(q) empty=q end,nil,true))
readyPage(); drain(); ok(empty and empty.complete==false); eq(#empty.plans,0); eq(empty.cost,0,'all missing still terminates')
local stopped
ok(A:QuoteMaterials({{key='305',quantity=1},{key='306',quantity=1}},0,function(q,e) stopped=e end,nil,true))
readyPage(); drain(); ok(A.scan,'next query started after unavailable item')
A.window.stopButton.scripts.OnClick(); drain(); eq(stopped,'cancelled'); eq(A.procurement,nil); eq(A.scan,nil)
-- Cache is display-only, market-scoped, expires and yields to current observations.
p.materials={{key='401',name='Cached first',quantity=3,scope='bags',source='ah_farm'},{key='402',name='Cached second',quantity=2,scope='bags',source='ah_farm'}}
BAGS[0]={{id=401,count=1}}; A:SnapshotBags(false); p.baseHave={['401']=1}; p.acquired={}; p.quote=nil; p.quoteProgress=nil
for _,fixture in ipairs({{'401',100,'partial'},{'402',50,'complete'}}) do
 local stats=A:StatsNew(); A:StatsAdd(stats,{buyout=fixture[2],count=1}); A:StatsFinish(stats)
 ok(A:RecordSnapshot(fixture[1],link(tonumber(fixture[1])),stats,fixture[3]))
end
local requests=#QUERIES; local beforeBuy=CALLS.buy
A:Render(); local cached=A:ProfessionDisplayPrices()
eq(cached.total,300,'cached unit price multiplied by missing quantity'); eq(cached.cached,2); eq(cached.unpriced,0)
ok(p.table.rows[1].cells[7]:GetText():find('~',1,true),'row estimate explicitly marked'); ok(p.detail:GetText():find('cache-becslés',1,true))
eq(p.quote,nil); eq(p.buyButton.disabled,true); eq(#QUERIES,requests,'cache display starts no scan'); eq(CALLS.buy,beforeBuy,'cache display never purchases')
p.quoteProgress={plans={{entry={key='401'},cost=250}}}
cached=A:ProfessionDisplayPrices(); eq(cached.rows['401'].kind,'live'); eq(cached.total,350); eq(cached.cached,1,'live stack quote supersedes unit estimate')
p.quoteProgress.unavailable={['402']='no current offers'}
cached=A:ProfessionDisplayPrices(); eq(cached.rows['402'].kind,'unavailable'); eq(cached.unpriced,1); eq(cached.total,250,'historical offer does not override current absence')
p.quoteProgress=nil
local market=A.marketKey; A.marketKey='AnotherRealm/Alliance'; cached=A:ProfessionDisplayPrices(); eq(cached.unpriced,2,'cache isolated by market'); A.marketKey=market
NOW=NOW+(A.db.settings.days+1)*86400
cached=A:ProfessionDisplayPrices(); eq(cached.cached,0); eq(cached.unpriced,2,'expired observations are not estimates')
return n
