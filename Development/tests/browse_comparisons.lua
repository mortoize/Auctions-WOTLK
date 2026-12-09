local A=MortoizesAuctions
local n=0
local function check(value,msg) assert(value,msg);n=n+1 end
local function eq(value,want,msg) check(value==want,msg..' expected '..tostring(want)..', got '..tostring(value)) end
INIT();drain();A:Event('AUCTION_HOUSE_SHOW');drain();A:ShowWindow('Buy')
local p=A.panels.Buy
local function settle() A:RenderBuy();drain();A:RenderBuy();drain();A:RenderBuy();return A:GetBrowserView() end
local function scan(query,offers)
 LIST=offers;TOTAL=#offers;check(A:StartScan(query),'start price observation');readyPage();drain();return settle()
end
local function choose(basis)
 p.ratioChoice.scripts.OnClick();local m=A.choiceMenu
 for i,e in ipairs(m.entries) do if e[1]==basis then m.rows[i].scripts.OnClick();return end end
 error('missing basis')
end
local v=scan({name='Item201'},{offer(201,1,40),offer(201,3,360)})
eq(v.rows[1].ratio,nil,'initial search never compares against itself')
eq(A:BrowseHistory('201').average,100,'completed exact-name scan uses quantity-weighted unit price')
NOW=NOW+86400
A:RecordSnapshot('201',link(201),{count=1,quantity=2,total=400,reference=199,minimum=200},'complete')
v=scan({name='Item201'},{offer(201,2,120),offer(201,1,180)})
eq(v.rows[1].reference,150,'two equally weighted historical days')
eq(v.rows[1].ratio,40,'cheap offer is forty percent of prior average')
eq(v.rows[1].referenceDays,2,'sample size displayed')
eq(v.rows[2].ratio,120,'overpriced offer')
p.referenceMax:SetText('90');A:ApplyLocalFilters();eq(#settle().rows,1,'maximum applies to displayed average')
choose('current');eq(#settle().rows,0,'same cap applied to current minimum')
p.referenceMax:SetText('');A:ApplyLocalFilters();v=settle();eq(v.rows[1].ratio,100,'current cheapest')
choose('history');v=settle();check(v.rows[1].reference~=150,'historical median independent of mean')
local saved=A:ReadBrowseForm();choose('average');A:LoadBrowseForm(saved);eq(p.ratioMode,'history','saved basis restored')
A:LoadBrowseForm({filter={referenceMax=90}});eq(p.ratioMode,'history','old saved cap retains old median semantics')
p.referenceMax:SetText('');A:ApplyLocalFilters();choose('average')
local day=math.floor(NOW/86400)
local legacy={days={{day-3,10,10,1,1,1},{day-2,20,20,1,1,1},{day-1,30,30,1,1,1}},
 completeAt=(day-1)*86400,average=50,previousAt=(day-2)*86400,previousAverage=40}
A:Market(true).items['202']=legacy;A:InitStorage()
local h=A:BrowseHistory('202');eq(h.average,45,'restores exact legacy means');eq(h.averageDays,2,'median-only day never invented as average')
eq(A:BrowseHistory('202','Other/Neutral').average,nil,'market isolation')
A:RecordSnapshot('202',link(202),{count=1,quantity=1,total=1,reference=1,minimum=1},'partial')
eq(A:BrowseHistory('202').average,45,'partial readings cannot change average')
NOW=NOW+91*86400;eq(A:BrowseHistory('202').average,nil,'expired history unavailable')
-- General recipe detection works without any optional addons and without a route-book mapping.
local known={[16072]=true}
local reads={}
ITEM_SPELL_KNOWN='Bereits erlernt'
ITEMINFO={[16072]={class='Recipe',name='Expert Cookbook'},[16073]={class='Recipe',name='Other recipe'}}
A.recipeKnownTip={
 SetOwner=function() end,ClearLines=function() end,Hide=function() end,
 SetHyperlink=function(self,payload) self.id=tonumber(payload:match('item:(%d+)'));reads[self.id]=(reads[self.id] or 0)+1 end,
 NumLines=function() return 2 end}
_G.MortoizesAuctionsRecipeKnownTipTextLeft2={GetText=function() return known[A.recipeKnownTip.id] and '|cffff0000'..ITEM_SPELL_KNOWN..'|r' or 'Use: Teaches you a recipe.' end}
local function cookbook(id,count,price,owner)
 local o=offer(id,count,price,owner);o.name=id==16072 and 'Expert Cookbook' or 'Other recipe';return o
end
v=scan({name=''}, {cookbook(16072,4,400,'A'),cookbook(16072,1,100,'B'),cookbook(16072,1,140,'C'),cookbook(16073,1,250,'D'),cookbook(16073,1,0,'E')})
eq(#v.rows,5,'unfiltered offers all visible')
p.cheapestOnly:SetChecked(true);p.cheapestOnly.scripts.OnClick();v=settle()
eq(#v.rows,2,'one real offer per item');eq(v.rows[1].owner,'B','equal unit price prefers cheaper stack')
eq(v.rows[2].owner,'D','buyout preferred to bid-only')
p.stackCount:SetText('4');A:ApplyLocalFilters();v=settle();eq(#v.rows,1,'group after stack filter');eq(v.rows[1].owner,'A','next matching representative')
p.stackCount:SetText('');A:ApplyLocalFilters()
p.usable:SetChecked(true);A:ApplyBrowse(false);v=settle()
eq(#v.rows,1,'Already Known excluded even when server says usable')
eq(v.rows[1].owner,'D','unknown recipe still visible');eq(reads[16072],1,'one tooltip read per item in a rebuild')
known[16073]=true;A:Event('SPELLS_CHANGED');eq(#settle().rows,0,'learning updates results without another AH search')
p.usable:SetChecked(false);A:ApplyBrowse(false);eq(#settle().rows,2,'known recipes return with usable off')
local bought=A:GetBrowserView().rows[1]
A.trade={kind='buy',row=bought,entry={kind='buy',price=bought.buyout}}
A:FinishTrade('confirmed');v=settle()
eq(#v.rows,2,'group remains after a purchase')
eq(v.rows[1].owner,'A','next cheapest real auction replaces purchased listing')
p.usable:SetChecked(true);A.recipeKnownTip.NumLines=function() return 0 end
A:ApplyBrowse(false);v=settle();eq(#v.rows,0,'cold tooltip never accepts unverified recipe');check(v.unknown>0,'pending tooltip tracked')
A.recipeKnownTip.NumLines=function() return 2 end;known[16073]=false;advance(2);A:Tick(.01);v=settle()
eq(#v.rows,1,'cold tooltip recovers after retry')
local form=A:ReadBrowseForm();p.cheapestOnly:SetChecked(false);A:LoadBrowseForm(form);eq(p.cheapestOnly:GetChecked(),true,'saved grouping restored')
return n
