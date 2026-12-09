local A=MortoizesAuctions
INIT(); drain(); AuctionFrame:Show(); A:Event('AUCTION_HOUSE_SHOW'); drain()
local n=0
local function ok(v,msg) assert(v,msg); n=n+1 end
local function eq(a,b,msg) ok(a==b,(msg or '')..' expected '..tostring(b)..' got '..tostring(a)) end
local p=A.panels.Buy
ok(p.stackCount and not p.stackMode and not p.stackMin and not p.stackMax,'single numeric stack field')
p.stackCount:SetText('20'); local form=A:ReadBrowseForm(); eq(form.filter.stackMin,20); eq(form.filter.stackMax,20)
local r={key='1',name='X',count=19,buyout=10,minBid=1,bid=0,owner='Trader',quality=1}
eq(A:MatchesBrowse(r,form.filter,{}),false); r.count=20; eq(A:MatchesBrowse(r,form.filter,{}),true)
p.stackCount:SetText(''); form=A:ReadBrowseForm(); eq(form.filter.stackMin,nil,'blank means any stack')
for _,b in ipairs({p.quality,p.ratioChoice,p.preset}) do
 ok(b.captionText and b.fontString==b.captionText,'explicit independent native font string'); ok(b.captionText:GetText()~='','nonempty selected value')
 b.scripts.OnClick(); local menu=A.choiceMenu
 for i=1,math.min(12,#menu.entries) do local row=menu.rows[i]; eq(row.captionText:GetText(),menu.entries[i][2],'menu caption'); ok(row.captionText~=b.captionText,'menu and selection fonts independent') end
 menu:Hide()
end
p.quality.scripts.OnClick(); A.choiceMenu.rows[6].scripts.OnClick(); eq(p.quality.value,4); ok(p.quality.captionText:GetText():find(A:L('Epic','Epikus'),1,true),'selection updates visible font')
for _,panel in pairs(A.panels) do eq(panel.scale,nil,'no nested panel scaling') end
A:ShowWindow('Sell'); local s=A.panels.Sell
BAGS[0]={{id=200,count=100}}; A:SnapshotBags(false)
LIST={offer(200,1,100),offer(200,9,1800),offer(200,20,6000),offer(200,1,1,UnitName('player')),offer(201,1,1)}; TOTAL=#LIST
A:SelectSellItem({key='200',link=link(200),bag=0,slot=1}); readyPage(); drain(); A:Render()
A:SetSellAll(false)
eq(s.priceSummary.offers,3,'only competing same-item buyouts'); eq(s.priceSummary.quantity,30)
eq(s.priceSummary.minimum,100); eq(s.priceSummary.maximum,300); eq(s.priceSummary.average,7900/30,'quantity-weighted mean')
local stack,_,_,buy=A:SellFormPrices(); eq(buy,math.floor(99*stack/100)*100,'auto min minus undercut on selection')
eq(s.summaryCells.minimum[1]:GetText(),A:Money(100)); eq(s.summaryCells.minimum[2]:GetText(),A:Money(100*stack))
A:AutoPriceSell(true,'average'); local _,_,_,avg=A:SellFormPrices(); eq(avg,math.floor(math.floor(7900/30-1)*stack/100)*100)
A:AutoPriceSell(true,'maximum'); local _,_,_,max=A:SellFormPrices(); eq(max,300*stack)
s.stack:SetText('5'); local _,_,_,five=A:SellFormPrices(); eq(five,1500,'stack change recalculates automatic quote'); A:Render(); eq(s.summaryCells.maximum[2]:GetText(),A:Money(300*5),'comparison follows stack size')
s.buy:SetText('123'); s.buy.scripts.OnTextChanged(s.buy,true); A:AutoPriceSell(false); eq(s.buy:GetText(),'123','explicit manual price retained'); A:AutoPriceSell(true,'minimum'); local _,_,_,auto=A:SellFormPrices(); eq(auto,400,'auto button restores live recommendation')
s.competitionComplete=false; s.buy:SetText('10'); A:AutoPriceSell(true,'maximum'); eq(s.buy:GetText(),'10','partial scan cannot silently reprice')
A.db.rules['200']={minimum=500,normal=600,maximum=1000,below='skip',absent='normal',stack=20,keep=0,duration=2,undercut=1,percent=false}
s.competitionComplete=true; A:AutoPriceSell(true,'average'); eq(s.recommended,nil,'existing minimum guard enforced')
ok(s.reason:find('minimum',1,true),'guard reason not replaced with average claim')
-- Reproduce measured live inversion: popup 173, its visible row 128.
local m=A.choiceMenu; m:SetFrameLevel(173); m.rows[1]:SetFrameLevel(128)
local back=CreateFrame('Frame',nil,m.rows[1]); m.rows[1].backdrop=back; back:SetFrameLevel(190)
A:DrawChoices()
ok(m.rows[1]:GetFrameLevel()>m:GetFrameLevel(),'live popup inversion repaired')
ok(back:GetFrameLevel()<m.rows[1]:GetFrameLevel(),'skin backdrop stays below caption')
local level=m.rows[1]:GetFrameLevel(); A:RepairFrameLevels(A.window)
A:RepairFrameLevels(A.window); eq(m.rows[1]:GetFrameLevel(),level,'repeated repair does not inflate levels')
ok(A.mainTabs.Data,'data has a direct main tab')
A.window:SetFrameLevel(200); p:SetFrameLevel(128); A:AttachAuctionContent()
ok(p:GetFrameLevel()>A.window:GetFrameLevel(),'reattach repairs existing panels')
ok(p.name.texturesStripped,'anonymous input template textures stripped')
local lists=A.panels.Lists
lists.scope.scripts.OnClick(); A.choiceMenu.rows[2].scripts.OnClick(); eq(lists.scope.value,'bank','localized scope retains storage key')
A.db.lists.TestList={}; lists.selector.scripts.OnClick(); A.choiceMenu.rows[2].scripts.OnClick(); eq(lists.name:GetText(),'TestList','saved list selected without typing')
eq(p.saved:Entries()[1][2],A:L('No saved searches','Nincs mentett keresés'),'empty saved search list explained')
A:ShowWindow('Sell'); s.rules:Show(); ok(not s.tradePage:IsShown(),'rule editor replaces selling page'); s.rules:Hide(); ok(s.tradePage:IsShown(),'closing rules restores selling page')
A:ShowWindow('Buy'); A:BrowseTab('planner'); ok(p.planner==nil and p.pages.offers:IsShown(),'removed planner falls back to offers'); A:BrowseTab('offers'); ok(p.planner==nil,'planner remains removed')
s.buy:SetText('12.3456'); eq(s.buy:GetText(),'12.34','typed price limited to two decimals')
eq(A:GoldInput(49999),'4.99','automatic price has two decimals')
local called=false; A:Confirm('Test',function() called=true end); ok(not p:IsShown() and A.confirm:IsShown(),'review replaces active content'); A:ShowWindow('Buy'); ok(not called and not A.confirm.action,'tab navigation cancels pending review')
local hist=A:StatsNew(); local total=0
for i=1,1000 do local price=math.floor(1.08^(i%250)); total=total+price; A:StatsAdd(hist,{buyout=price,count=1}); ok(A:Count(hist.bins)<=32,'histogram stays bounded without stopping scan') end
A:StatsFinish(hist); eq(hist.count,1000); eq(hist.quantity,1000); eq(hist.total,total,'coarsening preserves exact totals'); ok(hist.reference~=nil)
return n
