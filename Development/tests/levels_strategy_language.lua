local A=MortoizesAuctions
INIT(); drain(); MortoizeLocale_Mortoizes_Auctions=LANGUAGE; AuctionFrame:Show(); A:Event('AUCTION_HOUSE_SHOW'); drain()
local n=0
local function eq(a,b,m) assert(a==b,(m or '')..' expected '..tostring(b)..' got '..tostring(a)); n=n+1 end
local p=A.panels.Buy
p.min:SetText('80'); p.max:SetText('80'); p.itemMin:SetText('200'); p.itemMax:SetText('300')
local form=A:ReadBrowseForm(); eq(form.query.minLevel,80); eq(form.filter.reqMin,80); eq(form.filter.itemMin,200)
ITEMINFO={}; ITEMSTATS={}
ITEMINFO[900]={quality=4,itemLevel=245,requiredLevel=80,class='Armor',subclass='Plate',maxStack=1}
ITEMINFO[901]={quality=4,itemLevel=245,requiredLevel=70,class='Armor',subclass='Plate',maxStack=1}
ITEMINFO[902]={quality=4,itemLevel=80,requiredLevel=80,class='Armor',subclass='Plate',maxStack=1}
for id,want in pairs({[900]=true,[901]=false,[902]=false}) do local row=offer(id,1,100); row.key=tostring(id); eq(A:MatchesBrowse(row,form.filter,A:BrowserMetadata(row,{})),want,'required level and ilvl are independent') end
local sell=A.panels.Sell; A.sell={key='200'}; sell.stack:SetText('1'); sell.priceMode:SetValue('unit'); A.db.settings.undercut=100
sell.competition={{key='200',count=1,buyout=100000,owner='Other'},{key='200',count=1,buyout=200000,owner='Other'}}
sell.priceSummary=A:CompetitorSummary('200',sell.competition); sell.competitionComplete=true
for strategy,expected in pairs({minimum=99900,match=100000,average=150000,maximum=200000}) do A:AutoPriceSell(true,strategy); local _,_,_,price=A:SellFormPrices(); eq(price,expected,strategy); eq(sell.strategy.value,strategy); eq(A.db.settings.sellStrategy,strategy) end
A:AutoPriceSell(true,'manual'); sell.buy:SetText('12.34'); A:AutoPriceSell(false); eq(sell.buy:GetText(),'12.34','manual strategy preserved')
eq(A.mainTabs.Buy.caption,LANGUAGE=='huHU' and 'Vásárlás' or 'Buy'); eq(A.languageChoice,nil,'language remains in ElvUI settings')
eq(sell.strategy:Entries()[3][2],LANGUAGE=='huHU' and 'Súlyozott átlag' or 'Weighted average')
A:InsertOptions()
eq(ElvUI[1].Options.args.mortoizesAuctions.args.bidDiscount.name,A:L('Starting bid discount (%)','Kezdőlicit engedménye (%)'))
local owned=A.panels.Owned.table;A:ShowWindow('Owned');A:Render()
eq(owned.headerCells[3]:GetText(),A:L('Starting bid','Kezdőlicit'))
eq(owned.headerCells[4]:GetText(),A:L('Current bid','Aktuális licit'))
eq(owned.headerCells[5]:GetText(),A:L('Buyout price','Kivásárlási ár'))
eq(sell.packing:Entries()[2][2],A:L('Singles','Darabonként'))
local reloads=0; ReloadUI=function() reloads=reloads+1 end
A.scan={}; A:SetLanguage(LANGUAGE=='huHU' and 'enUS' or 'huHU'); eq(reloads,0,'no reload during scan'); eq(A.DocumentationLocale:Selection(),LANGUAGE)
A.scan=nil; A:SetLanguage(LANGUAGE=='huHU' and 'enUS' or 'huHU'); eq(reloads,1); eq(A.DocumentationLocale:Selection(),LANGUAGE=='huHU' and 'enUS' or 'huHU')
return n
