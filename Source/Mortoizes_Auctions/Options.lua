local A=MortoizesAuctions
local E=ElvUI[1]
function A:InsertOptions()
 if not self.db or not E.Options or not E.Options.args then return end
 local function get(info) return A.db.settings[info[#info]] end
 local function set(info,v) A.db.settings[info[#info]]=v; A:Changed() end
 local function range(order,en,hu,lo,hi) return {type='range',order=order,name=A:L(en,hu),min=lo,max=hi,step=1,get=get,set=set} end
 local args={
  intro={type='description',order=0,name=self:L('The auction window opens automatically when you interact with an auctioneer. The profession guide is also available outside the auction house.','Az aukciós ablak az aukcióvezetővel való interakciókor automatikusan megnyílik. A szakmaútmutató az aukciós házon kívül is elérhető.')},
  language={type='select',order=2,name=self:L('Language (reload required)','Nyelv (újratöltés szükséges)'),values={huHU='Magyar',enUS='English'},get=get,set=function(_,v) A:SetLanguage(v) end},
  professionGuide={type='execute',order=3,name=self:L('Profession guide (outside AH)','Szakmaútmutató (AH-n kívül is)'),func=function() A:OpenProfessionGuideFromOptions() end},
  professionRefreshMinutes=range(3.5,'Profession rescan interval (minutes; 0 = always)','Szakma újraolvasási idő (perc; 0 = mindig)',0,60),
  skilletRecipe={type='execute',order=3.6,name=self:L('Recipe browser','Receptböngésző'),func=function() if E.Config_CloseWindow then E:Config_CloseWindow() elseif E.Libs and E.Libs.AceConfigDialog then E.Libs.AceConfigDialog:Close('ElvUI') end; A:OpenTool('recipes','launcher') end},
  skilletQueue={type='execute',order=3.7,name=self:L('Skillet: import crafting queue','Skillet: gyártási sor importálása'),hidden=function() return not A:HasSkillet() end,func=function() A:ImportSkillet('queue') end},
  tooltip={type='toggle',order=4,name=self:L('Tooltip prices','Tooltip árak'),get=get,set=set},
  market={type='select',order=5,name=self:L('Market separation','Piac elkülönítése'),values={auto='Auto',Alliance='Alliance',Horde='Horde',Neutral='Neutral',Shared='Shared'},get=get,
   disabled=function() return A.ah or A.scan~=nil or A.trade~=nil end,
   set=function(info,v) set(info,v); A.marketKey=nil; A.marketView=nil end},
  scale={type='range',order=6,name=self:L('Auction window scale','Aukciós ablak méretaránya'),min=0.55,max=1.3,step=0.05,get=function() return A.db.settings.scale or 1 end,set=function(_,v) A.db.settings.scale=v; if A.auctionHost then A.auctionHost:SetScale(v) end end},
  bidDiscount={type='range',order=7,width='double',min=0,max=99,step=1,
   name=self:L('Starting bid discount (%)','Kezdőlicit engedménye (%)'),
   desc=self:L('Percentage below the buyout. At 10%, a 100g buyout starts at 90g. The automatic bid respects your minimum price. You can also enter a bid manually.','Ennyi százalékkal lesz a kezdőlicit a kivásárlási ár alatt. 10%-nál 100 aranyhoz 90 arany kezdőlicit tartozik. Az automatikus licit figyelembe veszi a minimumáradat. A licitet kézzel is megadhatod.'),
   get=get,set=function(info,v) set(info,v); A:UpdateStartingBid() end},
  days=range(10,'Price retention (days)','Ármegőrzés (nap)',7,90),staleDays=range(11,'Inactive items (days)','Inaktív tárgy (nap)',30,180),
  ledgerDays=range(12,'Detailed ledger (days)','Részletes napló (nap)',30,180),months=range(13,'Monthly summaries (months)','Havi összesítés (hónap)',1,12),budget=range(14,'Background budget (ms/frame)','Háttérkeret (ms/képkocka)',1,4),
  scanMode={type='select',order=14.5,name=self:L('Full scan method','Teljes scan módja'),desc=self:L('Paged is the default after reported Warmane getAll disconnects. Experimental getAll can still disconnect before addon processing starts.','Alapból lapozott: Warmane-en getAll disconnectet tapasztaltunk. A kísérleti getAll az addon feldolgozása előtt is ledobhat.'),values={pages=self:L('Paged (recommended)','Lapozott (ajánlott)'),getall=self:L('GetAll (experimental)','GetAll (kísérleti)')},get=get,set=set,disabled=function() return A.scan~=nil end},
  clean={type='execute',order=15,name=self:L('Clean expired data','Lejárt adatok takarítása'),func=function() A:Maintain() end},
 }
 args.groups={type='group',order=20,name=self:L('Pricing groups','Árazási csoportok'),args={
  help={type='description',order=0,name=self:L('Create a named group. Members are item IDs or exact variant keys separated by spaces. Copy the selected sell item rule into the group. Larger priority wins; ties use alphabetical group name.','Hozz létre névvel csoportot. Tagok: szóközzel elválasztott tárgy-ID-k vagy változatkulcsok. Az eladásnál kijelölt tárgy szabálya másolható a csoportra. Nagyobb prioritás nyer; egyezésnél névsorrend.')},
  selected={type='select',order=1,name=self:L('Group','Csoport'),values=function() local t={}; for k in pairs(A.db.groups) do t[k]=k end; return t end,get=function() return A.editGroup end,set=function(_,v) A.editGroup=v end},
  create={type='input',order=2,name=self:L('New group name','Új csoport neve'),get=function() return '' end,set=function(_,v) v=v:sub(1,64); if v~='' and A:Count(A.db.groups)<50 then A.db.groups[v]=A.db.groups[v] or {items={},rule={},priority=0}; A.editGroup=v end end},
  members={type='input',order=3,width='full',multiline=4,name=self:L('Members (IDs / keys)','Tagok (ID / kulcs)'),get=function() local g=A.db.groups[A.editGroup]; local t={}; if g then for k in pairs(g.items) do t[#t+1]=k end end; table.sort(t); return table.concat(t,' ') end,
   validate=function(_,v) local n=0; for k in v:gmatch('%S+') do if not k:match('^%d+[%d:%-]*$') or #k>120 then return A:L('Invalid key','Érvénytelen kulcs') end; n=n+1 end; return n<=500 or A:L('Maximum 500 members','Legfeljebb 500 tag') end,
   set=function(_,v) local g=A.db.groups[A.editGroup]; if not g then return end; local t={}; for k in v:gmatch('%S+') do t[k]=true end; g.items=t end},
  priority={type='range',order=4,min=0,max=100,step=1,name=self:L('Priority','Prioritás'),get=function() local g=A.db.groups[A.editGroup]; return g and g.priority or 0 end,set=function(_,v) local g=A.db.groups[A.editGroup]; if g then g.priority=v end end},
  copy={type='execute',order=5,name=self:L('Copy selected item rule','Kijelölt tárgy szabályának másolása'),disabled=function() return not A.sell or not A.db.groups[A.editGroup] end,func=function() local r=A.db.rules[A.sell.key]; if not r then return A:Notify(A:L('Save an item rule on Sell first.','Előbb ments tárgyszabályt az Eladás fülön.')) end; A.db.groups[A.editGroup].rule=A:Copy(r) end},
  clearItem={type='execute',order=6,name=self:L('Use inherited item rule','Örökölt tárgyszabály használata'),disabled=function() return not A.sell end,func=function() A.db.rules[A.sell.key]=nil; A:Notify(A:L('Item override removed.','Tárgyszabály felülírása törölve.')) end},
  delete={type='execute',order=7,name=self:L('Delete group','Csoport törlése'),func=function() if A.editGroup then A.db.groups[A.editGroup]=nil; A.editGroup=nil end end},
 }}
 args.intro.width='full';args.language.width='double'
 args.professionGuide.width='double';args.skilletRecipe.width='double';args.skilletQueue.width='double'
 args.professionRefreshMinutes.width='full'
 local workshop={type='group',order=28,name=self:L('Profession workshop','Szakmaműhely'),childGroups='tab',args={}}
 args.workshop=workshop
 local function page(key,order,en,hu)
  local group={type='group',order=order,name=A:L(en,hu),args={}}
  workshop.args[key]=group
  return group.args
 end
 local recipes=page('recipes',1,'Recipes','Receptek')
 local supplies=page('supplies',2,'Queue and shopping','Sor és beszerzés')
 local tips=page('tips',3,'Tooltips','Buboréksúgók')
 local appearance=page('appearance',4,'Appearance','Megjelenés')
 local function refresh(info,value) set(info,value);A:RenderRecipePicker() end
 local function toggle(group,key,order,en,hu,descEn,descHu)
  group[key]={type='toggle',order=order,width='full',name=A:L(en,hu),get=get,set=refresh,
   desc=descEn and A:L(descEn,descHu)}
 end
 toggle(recipes,'followReagents',1,'Open the recipe for a reagent','Hozzávaló receptjének megnyitása')
 toggle(recipes,'searchRecipeDetails',2,'Search recipe descriptions','Keresés a receptleírásokban')
 toggle(recipes,'showCraftCounts',3,'Show craftable quantities','Gyártható mennyiség mutatása')
 toggle(recipes,'showBankAltCounts',4,'Show quantities with bank and alt stock','Bankkal és más karakterekkel gyártható mennyiség')
 toggle(recipes,'showDifficultyText',5,'Show difficulty as text','Nehézség kiírása szöveggel')
 toggle(recipes,'showRequiredLevel',6,'Show the product’s required level','A késztermék szintkövetelményének mutatása')
 toggle(supplies,'queueComponents',1,'Queue intermediate crafts','Köztes receptek sorba állítása')
 toggle(supplies,'showVendorSupplies',2,'Open shopping at merchants','Beszerzés megnyitása kereskedőnél')
 toggle(supplies,'showBankSupplies',3,'Open shopping at the bank','Beszerzés megnyitása a banknál')
 toggle(supplies,'showAHSupplies',4,'Open shopping at the auction house','Beszerzés megnyitása az aukciós házban')
 toggle(supplies,'vendorAutobuy',5,'Automatically buy missing reagents','Hiányzó anyagok automatikus vásárlása',
  'Buys missing queue reagents sold for gold in unlimited quantities.','A gyártósorhoz hiányzó, aranyért kapható, korlátlan készletű anyagokat vásárolja meg.')
 supplies.open={type='execute',order=6,width='double',name=self:L('Open queue shopping','Gyártósor beszerzésének megnyitása'),func=function()
  if E.Config_CloseWindow then E:Config_CloseWindow() end
  A:ShowQueueSupplies()
 end}
 tips.itemTooltipDetail={type='select',order=0,width='full',name=self:L('Item tooltip detail','Item-tooltip részletessége'),values={compact=self:L('Compact saved summary','Tömör mentett összesítés'),verbose=self:L('Detailed character list','Részletes karakterlista')},get=get,set=function(info,v)if v=='compact'or v=='verbose'then set(info,v)end end}
 toggle(tips,'showRecipeTooltip',1,'Detailed recipe tooltips','Részletes receptbuborékok')
 toggle(tips,'workshopTooltips',2,'Workshop data in item tooltips','Szakmaadatok a tárgyak buboréksúgójában')
 toggle(tips,'showRecipeNotes',3,'Show personal notes','Saját jegyzetek')
 toggle(tips,'showRecipeCrafters',4,'Show known crafters','Ismert készítők')
 toggle(tips,'showRecipeStock',5,'Show character inventories','Karakterenkénti készlet')
 appearance.workshopScale=range(1,'Window scale (%)','Ablakméret (%)',60,140)
 appearance.workshopOpacity=range(2,'Background opacity (%)','Háttér fedettsége (%)',40,100)
 for _,opt in pairs(appearance) do opt.width='full';opt.set=refresh end
 args.help=self:BuildHelpOptions()
 args.disenchant=self:BuildDEOptions()
 args.layout=self:BuildLayoutOptions()
 self:RegisterInputWidgets()
 local function section(key,order,en,hu,keys)
  local values={};for _,id in ipairs(keys)do values[id]=args[id];args[id]=nil end
  args[key]={type='group',order=order,name=self:L(en,hu),args=values}
 end
 section('general',0,'General','Általános',{'intro','language','professionGuide','professionRefreshMinutes','skilletRecipe','skilletQueue'})
 section('marketSettings',1,'Auction settings','Aukciós beállítások',{'market','scale','bidDiscount','scanMode'})
 section('storage',2,'Retained data','Megőrzött adatok',{'days','staleDays','ledgerDays','months','budget','clean'})
 section('tooltipSettings',3,'Tooltips','Tooltip',{'tooltip'})
 E.Options.args.mortoizesAuctions=self:StyleInputOptions({type='group',childGroups='tree',order=97,name=self.title,args=args})
end
local plugin=LibStub and LibStub('LibElvUIPlugin-1.0',true)
if plugin then plugin:RegisterPlugin('Mortoizes_Auctions',function() A:InsertOptions() end) end
local loader=CreateFrame('Frame'); loader:RegisterEvent('ADDON_LOADED')
loader:SetScript('OnEvent',function(_,_,name)
 if name=='ElvUI_Options' then A:InsertOptions()
 elseif name=='Blizzard_AuctionUI' then A:InstallAuctionHost(); if A.ah then A:ShowWindow('Buy') end end
end)
E:RegisterModule('MortoizesAuctions',function() A:Initialize() end)
