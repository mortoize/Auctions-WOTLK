local A=MortoizesAuctions
-- Reader content is kept in complete HU/EN chapters, independent of UI language.
local pages={
 {id='start',enTitle='Getting started',huTitle='Kezdés és gyors elérés',
 en=[=[Open an auctioneer to use the auction window. The Buy, Sell, My auctions, Market, Lists, Professions, Ledger and Data tabs share the same saved settings and price history. The addon targets original WotLK 3.3.5a and requires ElvUI.

The single gold-and-blue hammer on the minimap opens recipes with Left click, the profession guide with Right click, and Disenchant with Middle click or Shift+Left. Ctrl+Left opens Help; Alt+Left opens Launcher and windows in EC. Multiple modifiers do nothing. Click the same tool again to close it. Dragging moves the button through ElvUI without opening a tool. Carbonite owns its position while collected in the launcher tray.

ElvUI -> Mortoize's Auctions -> Launcher and windows controls shared-button visibility, companion attachment, movement, centering and position reset. ElvUI profiles store window positions. The auction header's move symbol opens its native mover; with AH closed, EC shows an inert position preview. The chain symbol attaches or detaches a tool; Right click detaches and opens its own mover. Attached recipes, guide and Disenchant replace each other without closing a profession or clearing its queue. Placement prefers right, then left; a narrow screen uses a foreground window without shrinking text. AH-opened companions close with the AH; launcher-opened or detached tools remain independent. Opening and geometry changes defer in combat.

The optional ElvUI bag-header Disenchant button has a separate toggle under Disenchant. It opens the same helper, never casts directly, and does not hide the shared launcher. Missing ElvUI bags leave the shared launcher available unless you explicitly hide it.

An editable field with focus has a blue border and the native blinking text cursor. This includes searches, prices, quantities, recipe notes and the single-line, multiline and numeric editors in EC. The resting border returns when focus moves, a field is locked or its panel closes. Automatic/read-only quantities cannot take editing focus. Enter and Escape retain each field's normal action.

Commands: /mauc opens the auction controls when the AH is open; /mauc recipes opens cached recipes; /mauc professions opens the guide; /mauc shopping opens queue supplies; /mauc disenchant or /mauc de opens the disenchant panel. /mauc help selects this reader and /mauc config opens ElvUI configuration.

Choose a chapter in the EC tree. Language and Search help remain on the reading page. Changing the help language does not reload the UI or change an active auction operation. The Help parent itself also displays these starting instructions.]=],
 hu=[=[Az aukcióvezetőnél nyílik az aukciós ablak. A Vásárlás, Eladás, Aukcióim, Piac, Listák, Szakmák, Napló és Adatok fülek ugyanazokat a mentett beállításokat és ártörténetet használják. Az addon az eredeti WotLK 3.3.5a klienshez készült, ElvUI szükséges hozzá.

A minimapon egy arany-kék kalapács van: bal kattintásra receptek, jobbra szakmaútmutató, középsőre vagy Shift+balra Disenchant nyílik. Ctrl+bal: Súgó; Alt+bal: Gyorsgomb és ablakok az EC-ben. Több módosítóbillentyű együtt nem indít műveletet. Ugyanarra az eszközre újra kattintva bezárul. Húzáskor a gomb az ElvUI mozgatójával helyezhető át, eszköz nem nyílik. Begyűjtött gombnál a Carbonite gombgyűjtője kezeli a helyzetet.

ElvUI -> Mortoize's Auctions -> Gyorsgomb és ablakok: közös gomb láthatósága, kísérők csatolása, mozgatás, középre helyezés és pozíció-visszaállítás. Az ablakpozíciók az ElvUI profiljához tartoznak. Az AH fejlécének mozgatásjele a natív mozgatót nyitja; zárt AH mellett az EC-ben ártalmatlan elhelyezési előnézet látható. A láncgomb csatol vagy leválaszt; jobb kattintására saját mozgató nyílik. A csatolt receptböngésző, útmutató és Disenchant egymást váltja, szakmazárás és sortörlés nélkül. Elsőként jobbra, majd balra kerülnek; keskeny képernyőn előtérben lebegő ablak jelenik meg, betűkicsinyítés nélkül. Az AH-ból nyitott kísérő az AH-val bezárul; a gyorsgombból nyitott vagy leválasztott eszköz önálló marad. Harcban a megnyitás és a geometria módosítása halasztódik.

Az opcionális ElvUI táskafejléc Disenchant gombja külön kapcsolható a Bontás alatt. Ugyanezt a segédet nyitja, közvetlenül nem bont, és nem rejti el a közös gyorsgombot. Hiányzó táskamodulnál a közös gomb elérhető marad, ha azt külön nem rejtetted el.

A fókuszban lévő szerkeszthető mezőt kék keret és natív villogó szövegkurzor jelzi. Ez a keresésre, árakra, darabszámokra, receptjegyzetre és az EC egysoros, többsoros, illetve számos mezőire is érvényes. Másik mezőre lépéskor, tiltáskor és panelzáráskor az eredeti keret visszaáll. Az automatikus/csak olvasható mennyiségek nem kaphatnak szerkesztési fókuszt. Az Enter és Escape megtartja az adott mező megszokott műveletét.

Parancsok: /mauc az AH kezelőfelületéhez, ha az AH nyitva van; /mauc recipes a mentett receptekhez; /mauc professions az útmutatóhoz; /mauc shopping a gyártósor beszerzéséhez; /mauc disenchant vagy /mauc de a bontáshoz. A /mauc help ezt az olvasót választja ki, a /mauc config az ElvUI konfigurációját nyitja.

A fejezeteket az EC fájában válaszd ki. A Nyelv és a Keresés a súgóban ugyanazon az olvasóoldalon marad. A súgó nyelvváltása nem tölt újra felületet és nem szakít meg aukciós műveletet. A Súgó szülőpontra kattintva is olvasható ez a kezdőoldal.]=]},
 {id='search',enTitle='Search and offer list',huTitle='Keresés és ajánlatlista',
 en=[=[On Buy, enter an item name or insert an item link. Use the category, quality, usable, required-level, item-level, stack-size and price filters to narrow the result. An empty stack filter accepts any stack size. Search starts a paged AH query; the server decides when another query may be sent.

Local filters can inspect details not supplied by the native server search. An item with missing client data is not proof of a matching result. Open the relevant profession to refresh known recipes when using recipe or profession filters. Saved searches and GearLens presets reuse the existing filter controls.

Click a result to select it. Column headers change the local ordering. Display price basis changes the displayed comparison, not the selected native auction's actual total. A large search can retain only the first 5000 offer rows while continuing to aggregate all pages. A bounded or incomplete result must not be treated as an exact complete market optimum.

A page update can move native row indices. Selection and the final buy click therefore recheck the offer. Another addon's search or a different native sort invalidates the prepared page; the addon can locate the offer again.]=],
 hu=[=[A Vásárlás oldalon adj meg tárgynevet, vagy illessz be tárgylinket. A kategória, minőség, használhatóság, szükséges szint, itemlevel, stackméret és ár szűrőivel szűkíthetsz. Üres stackmezőnél bármely stackméret megfelel. A Keresés lapozott AH-lekérést indít; a következő kérés engedélyezését a szerver szabályozza.

A helyi szűrők a natív szerverkeresésből hiányzó részleteket is ellenőrizhetnek. A hiányzó kliensadat nem jelent biztos találatot. A már ismert receptek szűréséhez nyisd meg a megfelelő szakmát, ha a mentés nem friss. A mentett keresések és a GearLens-sablonok ugyanazokat a meglévő szűrőket használják.

A sorra kattintva jelölsz ki ajánlatot. Az oszlopfejlécek a helyi rendezést váltják. A megjelenített áralap csak az összehasonlítást módosítja, a konkrét aukció fizetendő összegét nem. Nagy keresésnél legfeljebb 5000 ajánlatsor marad a listában, miközben az összes oldal összesítése folytatódik. Korlátos vagy hiányos listából nem állítható biztos teljes piaci optimum.

Listafrissüléskor eltolódhatnak a natív sorindexek. Ezért a kijelölés és a végső vásárlási kattintás is visszaellenőrzi az ajánlatot. Más addon keresése vagy új natív rendezés érvényteleníti az előkészített oldalt; az ajánlat ezután újrakereshető.]=]},
 {id='buy',enTitle='Buying and shopping lists',huTitle='Vásárlás és bevásárlólisták',
 en=[=[Select an offer and use Buyout or Bid. Review the whole-stack quantity and total price: the native AH sells a complete auction stack. Every purchase needs a real click. Bid-only intent checks the current bid and minimum bid; a buyout can remain valid after a bid changes if its buyout price, seller, item variant and stack size still match.

The current native page is checked first. Several planned stacks on that page can be prepared without another query after the previous purchase is removed. If an offer moved, a compatible original query and page are tried before neighboring pages and complete fallback. An expired prepared offer is checked again.

AUCTION_ITEM_LIST_UPDATE reports a change to the current page. It does not confirm a purchase and does not update every material's market price. The separate server acknowledgment advances the purchase queue. An identical purchased row still visible in the list cannot be bought again until removal or a fresh query response.

On Lists, choose or create a list, set target quantities and price caps, then scan prices. Choose the allowed purchase budget before starting procurement. The planner chooses whole stacks within quantity, overbuy, price and budget limits. Purchased quantities awaiting mail count toward outstanding demand. If stock, a craft target or the offer changes, the queue can skip an unnecessary stack or stop with an explanation.]=],
 hu=[=[Jelölj ki ajánlatot, majd használd a Kivásárlás vagy Licit műveletet. A teljes stack mennyiségét és összegét ellenőrizd: a natív AH egész aukciós stacket ad el. Minden vásárláshoz valódi kattintás kell. Licitáláskor az aktuális és minimumlicitnek is egyeznie kell. Kivásárlásnál a megváltozott licit megengedett, ha a buyout, az eladó, a tárgyváltozat és a stackméret változatlan.

Először az aktuális natív oldalt ellenőrizzük. Ugyanazon oldal több tervezett stackje külön query nélkül előkészíthető, ha az előző vételt a lista már eltávolította. Elmozdult ajánlatnál az összeillő eredeti keresés és oldalszám, a szomszédok, majd a teljes tartalékkeresés következik. Lejárt előkészítésnél új ellenőrzés kell.

Az AUCTION_ITEM_LIST_UPDATE csak az aktuális lista változását jelzi. Nem igazol vásárlást, és más anyagok árát nem frissíti. A beszerzési sor a külön szerveres visszaigazolás után lép tovább. A már megvett, még látható azonos sor eltávolításig vagy friss query-válaszig nem használható újra.

A Listák oldalon válassz vagy hozz létre listát, állítsd a célmennyiségeket és árplafonokat, majd keress árakat. Beszerzés előtt add meg az engedett teljes keretet. A tervező egész stackekkel, a mennyiségi, túlvételi, ár- és keretkorlátokon belül dolgozik. A postán várt igazolt vétel is csökkenti a hiányt. Készlet-, szakmacél- vagy ajánlatváltozásnál a felesleges stack kihagyható, illetve a sor indoklással megállhat.]=]},
 {id='professions',enTitle='Professions, crafting and supplies',huTitle='Szakmapanel, gyártás és beszerzés',
 en=[=[Open your own profession to populate the Auctions workshop. It preserves the native profession-panel lifecycle and uses an ElvUI profile mover for its position. Left click the shared hammer to open the cached catalog with the profession closed. The chain button attaches or detaches the browser beside an open AH. Linked professions remain native read-only views. Search, grouping, sorting, notes and product/reagent details use the captured learned recipes.

Choose a recipe and craft count, then add it to the manual queue. Create and Create all use the available craftable amount; Queue all reserves stock once. Click a craftable reagent to follow its recipe and use Back to restore the prior selection and search. Right-click a reagent for Carbonite farm navigation; Ctrl-click opens its note and stock details.

Craft to goal follows the character-local skill or recipe-learning target. The queue resolves live native recipe indices, uses eligible learned alternatives and handles intermediate components. A native cast, interruption or recipe/skill change determines continuation. An enchant that needs a target still requires your target choice. Pause stops further queue work.

Queue materials to shopping list connects the craft demand to AH procurement. Supplies or /mauc shopping shows shortages; Get from bank and Buy from merchant fill the current character's bags with confirmed inventory changes. Automatic merchant buying is optional and restricted to unlimited gold-only stock. The guide locates trainers, vendors and farming through Carbonite. Learn trainer recipes at the trainer; tradeable recipe books and BoP vendor guidance are handled separately.]=],
 hu=[=[Nyisd meg a saját szakmádat az Auctions műhely feltöltéséhez. A natív szakmapanel-életciklus megmarad, helyzetét az ElvUI profilmozgatója kezeli. A közös kalapács bal kattintása a mentett katalógust zárt szakma mellett is megnyitja. A láncgombbal a nyitott AH mellé csatolható vagy leválasztható. Más játékos szakmalinkje a natív, csak olvasható nézetben marad. A keresés, csoportosítás, rendezés, jegyzet és tárgyrészletek a beolvasott megtanult receptekkel dolgoznak.

Válassz receptet és craftmennyiséget, majd tedd a kézi sorba. Az Elkészítés és Összes készítése a gyártható mennyiséggel dolgozik; a Mind sorba egyszer foglalja le a készletet. A gyártható hozzávalóra kattintva annak receptje nyílik, a Vissza az előző kijelölést és keresést is visszaadja. Jobb kattintás a Carbonite farmnavigációhoz, Ctrl-kattintás a jegyzethez és készlethez vezet.

A Gyártás a célig a karakter skill- vagy recepttanulási célját követi. A sor friss natív receptindexeket old fel, alkalmas megtanult helyettesítőt és köztes komponenst is használhat. A folytatást a cast, a megszakítás és a recept-/skillváltozás határozza meg. Céltárgyas enchantnál továbbra is te választod ki a célt. A Szünet a további gyártást állítja le.

A Sor anyagai a bevásárlólistára a gyártási igényt az AH-beszerzéshez köti. A Beszerzés vagy /mauc shopping megmutatja a hiányokat. A Kivétel a bankból és Vásárlás a kereskedőtől az aktív karakter táskáját tölti, visszaigazolt készletváltozással. Az opcionális automatikus kereskedői vétel csak korlátlan, aranyas készletet használ. Az útmutató Carbonite-tal vezet trainerhez, vendorhoz és farmhoz. A trainerreceptet a trainernél tanuld; a kereskedhető könyv és a BoP vendor külön útvonal.]=]},
 {id='sell',enTitle='Posting and pricing rules',huTitle='Eladás és árszabályok',
 en=[=[Select a bag item on Sell. Post all is enabled for each new selection: stack size and auction count follow all available stock of the exact selected variant, after Keep in bags. Stacks starts at the item's maximum stack size, limited by available stock after your reserve. For a 1000-item cap, 3456 items means 3 x 1000 + 1 x 456. Choose Stacks or Singles, duration and price. The automatic auction count is read-only; uncheck Post all to enter a custom auction count. In stack mode, you may still choose a preferred stack size.

Post all includes the remainder: 47 available items with a stack size of 20 means 2 x 20 and 1 x 7. Bid and buyout for the remainder are proportional to its size, rounded to copper; bid-only listings keep zero buyout. The receipt shows the split, remainder prices and full deposit before posting. The action covers the quantity available when clicked and does not expand to newly acquired items.

One click starts the selected product's posting sequence. Every native call uses uniform stacks, with at most 1000 auctions per batch. The next batch waits for both native acknowledgment and matching bag consumption, then reloads only the same item variant and rechecks reserve, stock, deposit and cursor. The full stacks and remainder have separate ledger entries so invoice quantities stay correct. Stop cancels continuation; AH closure, combat, foreign actions, errors or an unconfirmed timeout stop the sequence without retrying a sent batch. Temporary item locks can delay continuation. The item must be auctionable and present in your bags. After a successful full or partial post, the selection is reconciled against live inventory.

Search the competing offers before using automatic pricing. Choose the intended comparison basis: undercut, follow the minimum, weighted average, maximum or manual price. Your saved minimum, normal and maximum rules decide what happens below the floor or without a usable comparison. A partial or bounded competition result must not silently become a complete-market price.

The starting-bid discount is a percentage below buyout. A 10% discount on a 100g buyout suggests a 90g starting bid, subject to the rule floor. Bid and buyout totals can also be entered separately. Check the displayed amount and duration before posting; gold fields use at most two decimals.

My auctions shows the character's native auctions and price columns. Cancellation needs the selected auction to still be cancellable. Posting and cancellation wait for native acknowledgment; an unconfirmed transaction is not automatically resent.]=],
 hu=[=[Az Eladás oldalon válassz táskában lévő tárgyat. Az Összes eladása minden új kijelölésnél bekapcsolt: a darabszám és az aukciószám a kiválasztott pontos tárgyváltozat teljes elérhető mennyiségéhez igazodik, a Táskában megtartandó levonásával. Stackenkénti módban a tárgy maximális stackméretéből indulunk, a megtartás után elérhető készlettel korlátozva. 1000-es stackhatárnál 3456 darab: 3 x 1000 + 1 x 456. Választhatsz Stackenként vagy Darabonként módot, időtartamot és árat. Az automatikus aukciószám nem szerkeszthető; egyedi aukciószámhoz kapcsold ki az Összes eladása kapcsolót. Stackenkénti módban az előnyben részesített stackméret továbbra is állítható.

Az Összes a maradékot is feladja: 47 elérhető darab és 20-as stackméret esetén 2 x 20 és 1 x 7 készül. A maradék licitje és kivásárlása méretarányos, copperre kerekítve; csak licites feladásnál a buyout nulla marad. Az összesítő a bontást, a maradék árait és a teljes letétet feladás előtt mutatja. A művelet a kattintáskor elérhető mennyiséget célozza, az újonnan szerzett tárgyakkal nem bővül.

Egy kattintás a kiválasztott termék feladássorát indítja. Egy natív hívásban azonos méretű stackek szerepelnek, legfeljebb 1000 aukcióval. A következő részlet a natív visszaigazolásra és az egyező táskafogyásra is vár, majd csak ugyanazt a tárgyváltozatot tölti vissza, ismét ellenőrizve a megtartást, készletet, letétet és kurzort. A teljes stackek és a maradék külön naplóbejegyzést kap, ezért a postai egyeztetés darabszáma helyes marad. A Leállítás megszakítja a folytatást; AH-zárás, harc, idegen művelet, hiba vagy bizonytalan timeout után nincs elküldött részlet újrapróbálása. Átmeneti tárgyzárolás késleltetheti a folytatást. A tárgynak kereskedhetőnek és a táskában elérhetőnek kell lennie. Teljes vagy részleges feladás után a kijelölés a friss táskakészlethez igazodik.

Automatikus árazás előtt kérd le a versenytársakat. Válaszd a kívánt összehasonlítási alapot: alávágás, minimum követése, súlyozott átlag, maximum vagy kézi ár. A mentett minimum-, normál- és maximumszabály dönti el, mi történjen a padló alatt vagy használható összehasonlítás nélkül. Részleges vagy korlátos eredményből nem lesz észrevétlenül teljes piaci ár.

A kezdőlicit engedménye a buyout alatti százalék. Tíz százalékos engedménynél 100 arany buyouthoz 90 arany indulólicit javasolt, az árszabály minimumát figyelembe véve. A licit és kivásárlás külön is megadható. Feladás előtt ellenőrizd a látható összeget és időtartamot; az aranymezők legfeljebb két tizedest használnak.

Az Aukcióim oldalon a karakter natív aukciói és árai látszanak. Visszavonáskor a kijelölt aukciónak még visszavonhatónak kell lennie. A feladás és visszavonás natív visszaigazolásra vár; bizonytalan tranzakciót nem küld újra automatikusan az addon.]=]},
 {id='scan',enTitle='Scanning and price freshness',huTitle='Árkeresés, teljes scan és frissesség',
 en=[=[A normal search pages through the matching auctions. Full scan records market summaries across the AH. The default remains paged scanning. Pause/resume preserves a resumable scan where available; Stop also cancels its pending aggregation and continuation. Neither action erases price history or an already submitted transaction.

The progress display separates receiving, reading and saving. Completion is reported after the data has been committed. A result can have complete aggregated totals but a bounded visible offer list. Missing links or sellers can require bounded rereading; timeout and incomplete data remain visible conditions rather than invented zero prices.

Market history is a saved observation with a source and timestamp. It is useful for comparison and approximate planning, but is not proof that the same auctions still exist. Shopping retains separate quotes for separate materials. A list event for one material does not refresh every cached price.

The experimental getAll path is a separate option and remains unsuitable as a default shortcut on unverified realms. The normal acceleration comes from reusing a valid current page, restoring compatible page context and avoiding unnecessary planner yields. Native server query throttling still applies.]=],
 hu=[=[A normál keresés végiglapozza az egyező aukciókat. A Teljes scan az AH piacáról tárgyösszesítéseket ment. Alapértelmezésben mindkettő lapozott. A Szünet / folytatás a folytatható scant őrzi meg; a Leállítás a függő összesítést és folytatást is megszakítja. Egyik sem törli az ártörténetet vagy a már elküldött tranzakciót.

A folyamatjelző külön kezeli a fogadást, beolvasást és mentést. Befejezett állapot csak az adatok véglegesítése után jelenik meg. A teljes összesítés mellett is lehet korlátos a látható ajánlatlista. Hiányzó link vagy eladónév esetén korlátos újraolvasás történhet; a timeout és a hiányos adat nem változik kitalált nulla árrá.

A piaci előzmény mentett megfigyelés, forrással és időponttal. Összehasonlításra és előzetes tervezésre használható, de nem bizonyítja, hogy ugyanazok az aukciók még léteznek. A beszerzés anyagonként külön árajánlatot őriz. Egy anyag listaeseménye a többi mentett árát nem frissíti.

A kísérleti getAll külön opció, nem alapértelmezett rövidítés egy nem ellenőrzött realmen. A normál gyorsítás az aktuális érvényes oldal használatából, az összeillő oldalkontextusból és a felesleges tervezővárakozások elhagyásából jön. A natív szerveres query-korlát továbbra is érvényes.]=]},
 {id='data',enTitle='History, inventory and saved data',huTitle='Ártörténet, készlet és mentett adatok',
 en=[=[Market shows stored item summaries and their age. Ledger records confirmed and uncertain trading observations. The mailbox reconciles purchases and deliveries; mail not yet received can still count as confirmed incoming demand. Historical totals and currently executable native rows serve different purposes.

Bag stock is observed from your character. Personal-bank stock is refreshed when your bank is open; other characters' stock and optional Bagnon Forever data are snapshots for planning and display. They cannot authorize a native purchase, bank transfer or disenchant on another character.

Data and ElvUI settings contain retention, storage and background-work limits. Cleanup follows those limits. Before deliberately deleting a cache or history, check which data the selected operation affects. Existing shopping lists, character targets and recipe notes are separate saved features.

Disenchant rules are character-local. An empty rule list is a valid saved state and does not recreate a deleted default rule. Shared auction configuration and existing saved-variable names remain compatible. UI appearance follows the ElvUI profile; changing the help-reader language is independent of the addon's reload-based interface language setting.]=],
 hu=[=[A Piac mentett tárgyösszesítéseket és azok korát mutatja. A Napló az igazolt és bizonytalan kereskedelmi megfigyeléseket őrzi. A postaláda egyezteti a vételt és kézbesítést; a még át nem vett, igazolt vásárlás is számíthat úton lévő mennyiségnek. A történeti összesítés és a most végrehajtható natív ajánlatsor eltérő célra szolgál.

A táskakészlet a saját karakteredből származik. A saját bank készlete nyitott banknál frissül. Más karakterek készlete és az opcionális Bagnon Forever adata tervezési vagy megjelenítési pillanatkép. Ezek nem engedélyeznek más karakteren végrehajtható vásárlást, bankmozgatást vagy bontást.

Az Adatok és az ElvUI beállításai tartalmazzák a megőrzési, tárolási és háttérmunka-korlátokat. A takarítás ezeket követi. Cache vagy előzmény szándékos törlése előtt ellenőrizd, mely adatot érinti a választott művelet. A bevásárlólisták, karaktercélok és receptjegyzetek külön mentett funkciók.

A bontási szabályok karakterhelyiek. Az üres szabálylista érvényes mentés, a törölt alapszabály nem jön létre újra magától. A közös aukciós beállítások és meglévő SavedVariables-nevek kompatibilisek maradnak. A megjelenést az ElvUI profilja adja; a súgó olvasónyelve független a teljes addonfelület újratöltést kérő nyelvbeállításától.]=]},
 {id='trouble',enTitle='Troubleshooting',huTitle='Hibakeresés és állapotjelzések',
 en=[=[If an auction search waits, check whether the AH is still open and whether another search or transaction is active. The server may throttle the next page. Stop an unwanted search before starting another one. An unavailable offer or unconfirmed purchase must not be treated as a successful free purchase.

If recipes or skill-up information are missing, open your own profession once and clear native recipe filters. The cached browser does not replace a live recipe index needed to cast. A recipe goal, missing component or trainer/book requirement can stop a leveling queue for a valid reason. Read its next-craft status before restarting.

Disenchant only lists items that meet technical eligibility, the character's skill, rules and protections. Enable the helper and at least one rule. Check allowed quality, item-level range, binding, source, keep quantity, equipment sets, the never list and craft-queue reservations. A bank item needs preparation into bags. Pause crafting and clear your cursor before using the cast button.

The disenchant status displays the blocking condition or native game error. If the spell did not start, no automatic cast is sent. After a successful cast, collect or close its loot; the next eligible item is selected automatically. A new click starts it. This help page is readable directly from the EC Help parent; use Search help to filter chapters and clear it to restore the whole tree.]=],
 hu=[=[Ha az aukciós keresés várakozik, ellenőrizd, nyitva van-e az AH, és fut-e más keresés vagy tranzakció. A szerver korlátozhatja a következő oldalt. A nem kívánt keresést állítsd le új keresés előtt. Az eltűnt ajánlat vagy bizonytalan vétel nem számít sikeres, ingyenes vásárlásnak.

Hiányzó recept vagy skillup-adat esetén nyisd meg egyszer a saját szakmádat, és töröld a natív receptszűrőket. A mentett böngésző nem helyettesíti a cast indításához szükséges friss receptindexet. Receptcél, hiányzó komponens vagy trainer-/könyvkövetelmény indokoltan megállíthatja a szakmahúzó sort. Újraindítás előtt olvasd el a következő craft állapotát.

A Bontás csak a technikai jogosultságnak, a karakter skilljének, a szabályoknak és védelmeknek megfelelő tárgyakat listázza. Engedélyezd a segédet és legalább egy szabályt. Ellenőrizd a minőséget, itemlevel-tartományt, kötést, forrást, megtartást, szettvédelmet, soha listát és gyártási foglalást. A banki tárgyat előbb táskába kell készíteni. Bontás előtt szüneteltesd a gyártást és tedd le a kurzortárgyat.

A bontás állapotsora kiírja az akadályt vagy a natív játékhibát. El nem indult varázslatot nem küld újra automatikusan. Sikeres cast után vedd át vagy zárd be a lootot; a következő megfelelő tárgy kijelölése automatikus, indítása új kattintás. A Súgó az EC szülőpontján is olvasható. A kereső a fejezeteket szűri, törlésével a teljes fa visszatér.]=]},
 {id='skillet',enTitle='Optional integrations',huTitle='Skillet és egyéb együttműködések',
 en=[=[The Auctions workshop works without Skillet. Its learned recipe catalog, manual and goal queues, shopping lists, bank/merchant supplies, notes and recipe navigation belong to Auctions. Your native profession remains the authoritative source for currently executable recipes and indices.

With compatible Skillet installed, Auctions can read the current character's saved learned recipes and explicitly import a crafting queue. Use the Skillet import entry or /mauc skillet queue. A successful import must resolve every recipe; an ambiguous or missing entry stops the import with an explanation. Importing does not rewrite Skillet's queue.

For a Skillet recipe with only a saved maximum yield, Auctions cannot promise the exact output. Open the profession for the native output range. Queue reservation counts guaranteed intermediate yield and shared stock once rather than duplicating it across recipes.

Carbonite Revisited supplies navigation to vendors, trainers and farming sites. Its destination checks and missing-site explanations remain visible. Optional Bagnon Forever stock is additional inventory display data, not permission to act on a closed bank or another character. Rendering and sorting extensions keep their existing actions; in Enchanting, Disenchant moves into Actions when extension actions share the lower toolbar.]=],
 hu=[=[Az Auctions műhely Skillet nélkül is működik. A megtanult receptkatalógus, kézi és célkövető sor, bevásárlólista, banki/kereskedői beszerzés, jegyzet és receptnavigáció saját Auctions-funkció. A ténylegesen végrehajtható receptek és indexek elsődleges forrása a frissen megnyitott natív szakma.

Kompatibilis Skillet mellett az Auctions olvashatja a saját karakter mentett megtanult receptjeit, és külön művelettel importálhatja a gyártósort. Használd a Skillet-importot vagy /mauc skillet queue parancsot. Minden receptet egyértelműen fel kell oldani; hiányzó vagy bizonytalan bejegyzésnél az import indoklással megáll. Az import nem írja át a Skillet sorát.

Ha a Skillet-mentésből csak a legnagyobb elkészülő mennyiség ismert, az Auctions nem ígér pontos hozamot. A natív tartományhoz nyisd meg a szakmát. A foglalás a biztos köztes hozamot és a közös készletet egyszer számolja be, nem duplázza meg receptek között.

A Carbonite Revisited a vendor-, trainer- és farmnavigációt szolgáltatja. A célpontellenőrzés és a hiányzó hely indoklása megmarad. Az opcionális Bagnon Forever készlet kiegészítő kijelzés, nem végrehajtási jogosultság zárt bankhoz vagy más karakterhez. A megjelenítési/rendezési bővítmények műveletei megmaradnak; Enchantingnál a Bontás a Műveletek menübe kerül, ha bővítmények is használják az alsó eszközsort.]=]},
 {id='disenchant',enTitle='Disenchant and rule editor',huTitle='Bontás és szabályszerkesztő',
 en=[=[Open Disenchant with Middle click or Shift+Left on the shared minimap hammer, the optional ElvUI bag-header button, /mauc disenchant, or the Enchanting workshop's Disenchant button. With extension actions, use Actions -> Disenchant. Toggle the optional bag button under Disenchant in EC. Shared minimap visibility is independent under Launcher and windows. Enable helper can be changed directly in the window. The list only contains technically disenchantable items that currently meet your rules and protections; materials, gems, unknown eligibility and insufficient-skill items do not fill the list.

Rules opens ElvUI -> Mortoize's Auctions -> Disenchant. Select a rule to edit its name, enabled state, priority, green/blue/purple qualities, item-level range, weapon/armor type, binding, bag/bank source and keep quantity. Higher priority wins. Explicit allow entries do not override technical eligibility, the never list, equipment-set protection or crafting reservations.

Delete rule is beside the rule selector. Confirm to delete the selected rule, including the last one. With no rules, nothing is selected for destruction. Enter a New rule name to start another disabled rule and configure it before enabling it. The never list is separate and survives rule deletion. Rules belong to the current character.

Select a bag item and click Disenchant selected item. The secure action is prepared before the click and the exact native slot is checked again immediately. One click starts one item. After successful cast and loot completion, the next eligible bag item is selected and prepared automatically; it is not cast until your next click. Changing stock, rules, cursor, combat or active crafting can block the action with a visible status.

Prepare from bank moves one verified candidate from your open personal bank into bags through the same confirmed transfer controller used by crafting supplies. It never targets a spell directly at bank stock. Expected materials and value use pinned reference loot data and cached material prices: they are estimates, not guaranteed realm loot. Automatic loot only collects the helper's observed, confirmed material results.]=],
 hu=[=[A bontást a közös minimapkalapács középső vagy Shift+bal kattintásával, az opcionális ElvUI táskafejlécgombbal, /mauc disenchant paranccsal vagy az Enchanting műhely Bontás gombjával nyithatod. Bővítményműveletek mellett: Műveletek -> Bontás. A külön táskagomb az EC Bontás oldalán kapcsolható. A közös minimapgyorsgomb láthatósága a Gyorsgomb és ablakok alatt független beállítás. A Segéd engedélyezése közvetlenül az ablakban is kapcsolható. A listában csak technikailag bontható, a szabályoknak és védelmeknek most megfelelő tárgyak vannak. Alapanyag, gem, ismeretlen jogosultság és kevés skill miatt nem bontható tárgy nem tölti fel a listát.

A Szabályok az ElvUI -> Mortoize's Auctions -> Bontás oldalra vezet. Válassz szabályt, majd állítsd a nevet, aktivitást, prioritást, zöld/kék/lila minőséget, itemlevel-tartományt, fegyver/páncél típust, kötést, táska/bank forrást és megtartandó darabszámot. A nagyobb prioritás előrébb kerül. Az explicit engedélylista sem írja felül a technikai jogosultságot, soha listát, szettvédelmet vagy gyártási foglalást.

A Szabály törlése a szabályválasztó mellett található. Megerősítéssel a kijelölt szabály, az utolsó is törölhető. Szabály nélkül semmi nincs bontásra kijelölve. Az Új szabály neve mezővel új, kikapcsolt szabály készül; előbb állítsd be, utána engedélyezd. A Soha lista külön adat, szabálytörléskor megmarad. A szabályok az aktuális karakterhez tartoznak.

Válassz táskás tárgyat, majd kattints a Kijelölt tárgy bontása gombra. A secure művelet már kattintás előtt előkészül, a pontos natív helyet indítás előtt ismét ellenőrizzük. Egy kattintás egy tárgyat indít. Sikeres cast és loot után automatikus a következő megfelelő táskás tárgy kijelölése és előkészítése; bontásához új kattintás kell. Készlet-, szabály-, kurzor-, harci vagy gyártási akadálynál látható állapotjelzés jelenik meg.

Az Előkészítés a bankból egy ellenőrzött jelöltet mozgat a saját nyitott bankból táskába, a gyártási beszerzéssel közös, visszaigazolt készletmozgatón keresztül. A spell soha nem céloz közvetlenül bankkészletre. A várható anyag és érték rögzített referencia-lootból és mentett anyagárakból becsült adat, nem garantált realmhozam. Az automatikus loot csak a segéd saját, megfigyelt és igazolt anyageredményét gyűjti.]=]},
}
function A:HelpSections(language)
 local lang=language or self.db and self.db.settings.language or 'enUS'
 local out={}
 for _,page in ipairs(pages) do
  out[#out+1]={id=page.id,title=lang=='huHU' and page.huTitle or page.enTitle,body=lang=='huHU' and page.hu or page.en}
 end
 return out
end
function A:HelpText()
 local out={"MORTOIZE'S AUCTIONS - "..self.version..self:L(' USER GUIDE',' FELHASZNÁLÓI ÚTMUTATÓ')}
 for _,page in ipairs(self:HelpSections()) do out[#out+1]=self:ColorText('gold',page.title)..'\n'..page.body end
 return table.concat(out,'\n\n')
end
