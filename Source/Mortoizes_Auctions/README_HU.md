Mortoizes_Auctions 0.2.2-RC2 — 2026-12-03

RC2 release coordination; runtime behavior remains the validated predecessor behavior.
RC2 package; native client verification is separate. Previous dated notes follow.

# Auctions 0.2.0-beta59

Javítva az AH Receptek gombjára történő első megnyitás `UIMovers.lua:29` hibája. A még pozíció nélküli ablak méret- és skálatudatos középső kezdőpozíciót kap, mielőtt a mentett ElvUI-pozíció vagy az AH melletti csatolás elhelyezi. A saját mozgató, leválasztás, szakmaablak-kezelés, kijelölés és gyártósor megmarad.

A beta58 változatlan ZIP-jéből a teljes jelzett hívássor reprodukálva. A közös natív ablakteszt 96 új elsőmegnyitási és geometriai ellenőrzést tartalmaz. Élő klienspróba külön szükséges; telepítés nem történt.

## Auctions 0.2.0-beta54

A Bontás ablakban csak technikailag bontható, a karakter skilljének, szabályainak és védelmeinek megfelelő tárgyak jelennek meg. A varázslat és pontos táskahely már a kattintás előtt előkészül; akadály vagy el nem indult cast esetén látható indoklás jelenik meg. Sikeres bontás és lootátvétel után a következő megfelelő tárgy automatikusan kijelölődik és szükség esetén a látható sorok közé gördül. Új bontáshoz új kattintás kell.

Gyors elérés: **ElvUI -> Mortoize's Auctions -> Bontás -> Bontás gyorsgomb**. Választható **Minimapikon**, **ElvUI táskagomb**, **Mindkettő** vagy **Rejtett**. A kis táskagomb a natív ElvUI fejlécében nyitja ugyanazt az ablakot; nem bont közvetlenül. Kikapcsolt vagy hiányzó ElvUI-táskamodulnál minimapikon marad. A segéd az ablakban is engedélyezhető.

A szabályválasztó melletti **Szabály törlése** az utolsó szabályt is törölheti. Üres szabálylista mellett nincs bontási jelölt; új szabály újra létrehozható. A Soha lista külön megmarad.

A súgó tíz rendezett magyar/angol fejezetben újraírva. Az EC **Súgó** szülőpontja önmagában is teljes kezdőoldalt mutat, nem üres nézetet. A fejezetfa, nyelvváltó és kereső az olvasóban marad. Megnyitás: `/mauc help` vagy a Bontás ablak Súgó gombja.

Offline natív dispatcher- és EC-megjelenítő tesztek sikeresek. Élő kliensben a secure/taint működés és a táskagomb elrendezése még ellenőrizendő; telepítés nem történt.

## Auctions 0.2.0-beta53

A vásárlás először az aktuális AH-oldal ajánlatát ellenőrzi. Azonos oldalon több stackhez nem indít külön keresést, ha a szerver már eltávolította a megvett példányt. Újrakeresésnél csak az eredeti szűréshez és rendezéshez tartozó oldalszám használható gyorsításra; a teljes keresési tartalékút megmarad. A listafrissülés önmagában nem igazolja a vásárlást. A nagy ajánlathalmazú stacktervezés korlátos munkaszeletekben fut, a biztosan szükségtelen drágább példányokat előzetesen kiszűri.

**Bontás:** az Enchanting műhely alsó eszközsorában (bővítmények mellett a Műveletek menüben), illetve `/mauc disenchant`. Engedélyezés és szabályok: **ElvUI -> Mortoize's Auctions -> Bontás**. Zöld/kék/lila minőség, itemlevel, fegyver/páncél, kötés, táska/bank, megtartandó darabszám, engedély- és soha lista állítható. A felszerelésszettek és a gyártósor foglalásai védettek. Az előnézet automatikus, minden bontás külön secure kattintás. Bankból előbb táskába kell készíteni a tárgyat. A feltüntetett hozam referenciaadat, nem igazolt Warmane-esély.

A **Súgó** az ElvUI konfiguráció része: fejezetfa, kereső és újratöltés nélkül váltható magyar/angol olvasónyelv. A saját vezérlők a natív ElvUI skineket és profilfontokat, a címek az egységes arany/kék szerepeket használják.

Offline regresszió ellenőrizve; élő klienspróba és telepítés nem történt.

## Auctions 0.2.0-beta52

A **Receptböngésző** feliratot bal egérgombbal húzhatod. A szakmából és a minimap könyvikonjáról megnyitott böngésző ugyanazt az ablakhelyzetet jegyzi meg. Első megnyitáskor a szakmaablak a megszokott bal oldali helyén jelenik meg.

## Auctions 0.2.0-beta51

Saját szakma megnyitásakor az Auctions műhelye a kliens szakmaablakának helyén jelenik meg. Az X és az Escape bezárja az aktív szakmát. A könyv minimapikonról a mentett katalógus külön is böngészhető. Más játékos szakmalinkjét a kliens eredeti nézete nyitja meg.

Az ElvUI **Szakmaműhely** oldalán a **Receptek**, a **Sor és beszerzés**, a **Buboréksúgók** és a **Megjelenés** füleken érhetők el a beállítások. A háttér fedettségét a Megjelenés alatt állíthatod. A beállítások bezárásakor az előző kijelöléshez térsz vissza, ha a szakma még nyitva van.

## Auctions 0.2.0-beta50

A szakmapanelen a **Mind sorba** a még sorba állítható mennyiséget adja hozzá. A **Gyártás a célig** a szakmaszint vagy a kiválasztott recept alapján dolgozik. A hozzávaló nevére kattintva megnyitható a megtanult receptje, a visszanyíl visszahozza az eredeti keresést. Jobb kattintás a Carbonite farmhelyhez, Ctrl-kattintás az anyag készletéhez és jegyzetéhez vezet.

A **Beszerzés** gomb és a `/mauc shopping` megmutatja, melyik karakter sorából milyen anyag hiányzik. A banknál kivehető a szükséges mennyiség. Kereskedőnél megvehetők az aranyért kínált anyagok. A **Beállítások → Szakmaműhely** alatt kapcsolható be a korlátlan készletű anyagok automatikus vásárlása, a banki vagy aukciós megnyitás és a készletszámok megjelenítése. A **Sor anyagai a bevásárlólistára** a meglévő aukciós beszerzést használja.

## Auctions 0.2.0-beta49 – Gyártósor a szakmapanelen

A saját szakma megnyitásakor megjelenik az Auctions receptböngészője a gyártósorral. Ugyanez az ablak a szakmás AH-panel **Gyártósor** gombjával és a könyvet ábrázoló minimapikonnal is megnyitható. A térképet ábrázoló második minimapikon a kompakt szakmaútmutatót nyitja. A két ikont külön-külön lehet elhúzni.

**Szakmahúzás.** Válaszd ki a szakmát, majd a **Cél módosítása** alatt a kívánt alapskillt vagy megtanulandó receptet. A **Gyártás a célig** elindítja a folyamatot. A panelen látható az aktuális recept és a következő útvonalszakaszok. Az útvonal receptje elsőbbséget kap. Ha hiányzik, a sor a saját megnyitott szakmában keres anyaggal rendelkező, skillt adó helyettesítőt. Az ismert köztes komponenseket a késztermék előtt gyártja le. Új recept, anyag vagy skill esetén újraválasztja a következő műveletet. Az útmutatóban ugyanerről a gombról lehet indítani és szüneteltetni.

A numerikus cél az elért alapskillnél áll meg. Receptcélnál a tanulási határ után az oktatás vagy a könyv következik. A recept megtanulása lezárja a célkövetést. Megszakításkor és bizonytalan kliensválasznál a panel jelzi a folytatást. Enchantnál a játékos választja ki a céltárgyat. A halászathoz, nyúzáshoz és növénygyűjtéshez skillcélt lehet választani.

**Kézi gyártósor.** Válassz receptet és darabszámot. A **Sorba tesz**, **Elkészítés**, **Összes készítése**, valamint a sorrend és törlés gombjai a karakter saját szakmás sorát kezelik. A sor anyagai átadhatók a bevásárlólistának. A böngészőben receptre vagy reagensre lehet keresni, továbbá az éppen gyártható vagy skillt adó receptekre lehet szűrni.

**Receptcélok.** Az Arcane Dust 28021-es belső spelljét a beta48 gyártási hatása alapján tanulható Enchanting-receptnek minősítette. A beta49 a szakmánként igazolt játékosrecepteket használja. A célválasztó a szakmaváltással azonnal frissül. Inscription alatt az Arcane Dust névre és ID-ra is nulla találatot ad, az Ivory Ink elérhető. A megszűnt célokat használó korábbi mentés új választásig felfüggeszti a célhoz tartozó beszerzést. A referencia a kohászattal együtt 11 szakma 3 507 receptbejegyzését fedi le. A saját kliensben ténylegesen beolvasott további receptek is választhatók.

**Oktató.** A szakmaoktatónál az egyedi tanulás, a kijelzett tételekre vonatkozó **Mind megtanulása**, valamint az **A célhoz** művelet érhető el. A tömeges tanulás előtt a darabszám és a teljes díj látszik. A sor egyesével tanul, minden frissítés után újraazonosítja a szolgáltatást. Új elsődleges szakmához a kliens saját megerősítése tartozik.

A tesztek a csomag valódi Lua-fájljait futtatják 3.3.5a API-szimulációval. Az eredeti kliensben és Warmane-en még ellenőrizni kell a tényleges skill-up, cast és trainer eseménysorrendet, valamint azt, hogy a kliens mikor kér új gombnyomást.


# Auctions 0.2.0-beta48 – Szakmás bevásárlási cél

A **Listák → Szakmás bevásárlási cél** gomb megnyitja a szakmás bevásárlólistát és a választót. A választó a **Szakmák** fülön és az önálló **Szakmaútmutatóban** is elérhető. Az első beállítás előtt a célszint 450. A mentett cél karakterenként és szakmánként érvényes, a két Cooking-útvonal ugyanazt használja.

- **Alap-skill cél.** Adj meg egy egész számot 1 és 450 között. A tervező a megadott határig számolja a várható vagy tartalékos gyártásokat, a felhasznált komponenseket, az eszközöket és a receptkönyveket.
- **Recept megtanulása.** Keress név vagy spell ID alapján, majd kattints a receptre. A találatoknál a skill és a spell ID is látható. A 14 támogatott szakma katalógusa 3 646 bejegyzést tartalmaz. A célhoz szükséges igazolt, kereskedhető receptkönyvet az árkeresés is kezeli.
- Ha a tanulási skill ismeretlen, a recept kiválasztása után megadhatod az értéket. Üresen hagyva a lista a recept megtanulását követi, és csak az ismert beszerzési igényt mutatja.
- Például 400-ról 405-ös Engineering célig, üres komponenskészlettel, a modell 36 Cobalt Bart és 3 Crystallized Watert számol. Tartalékkal ez 60 és 5. A szükséges szerszám külön sor. Nitro Boosts cél esetén a következő lépés a tanulás, a referencia-oktatási alapdíj 12 arany 50 ezüst. A húzáshoz szükséges anyaglista a skillhatárnál kiürül. A receptcél az aktuális receptismeret igazolásakor teljesül.
- Célváltáskor a korábbi ajánlat érvényét veszti. A szervernek már elküldött vételt az eredeti visszaigazolás könyveli.
- A Carbonite Revisited 0.3.20-beta3 a farmhelyet és a legközelebbi térképezett oktatót vagy árust az Auctions saját célpontjaként kezeli. Horgászatkor a Carbonite választott profilja érvényes. Binkie Brightgear és Bethany Aldire Argent Tournament-helyszíne az Icecrown térképre kerül.

Az offline ellenőrzés a tényleges Lua 5.1 addonfájlokat és a testvérprojekt Carbonite-kódját futtatja. A telepített AckisRecipeList 3 507 receptazonosítóját külön összevetettük a megfelelő szakmával. Az élő Warmane oktatói díja, kínálata és navigációja játékbeli ellenőrzést igényel.


# Auctions 0.2.0-beta47 – A kezdőlicit engedménye

Az Eladás fül a végleges kivásárlási árból számítja ki a kezdőlicitet. Az alapértelmezett engedmény 10%. Ha a kivásárlási ár 100 arany, a kezdőlicit 90 arany. Az ElvUI → Mortoize’s Auctions → Kezdőlicit engedménye (%) csúszkán 0–99% választható. A 0% azonos kezdőlicitet és kivásárlási árat ad.

A számítás a keresésből javasolt és a kézzel beírt kivásárlási árat is követi, darabár és aukciónkénti ár esetén is. A javasolt licit egész ezüstre kerekül lefelé, legalább egy ezüstig. A tárgyra érvényes minimumár a kivásárlási ár erejéig korlátozza az engedményt.

A kezdőlicitet egy feladáshoz kézzel is megadhatod. Ha újra az engedményt szeretnéd használni, ürítsd ki a kezdőlicitet, majd írd át a kivásárlási árat. Csak licites aukcióhoz adj meg kezdőlicitet és írj 0-t a kivásárlási árhoz.

# Auctions 0.2.0-beta46 – Darabonkénti feladás, kezdőlicit és kivásárlási ár

Az Eladás fülön a Feladás módja mezőben választható a Darabonként vagy a Stackenként. Ha egy 20-as stacket darabonkéntire váltasz, 20 egydarabos aukciót kapsz. Az Aukciók száma mezőben ezt átírhatod. A Feladás gombon az aukciók száma × az aukciónkénti darabszám látszik.

A keretezett árazási sorban külön állítható a kezdőlicit és a kivásárlási ár. Az Ár alapja mindkét összegre vonatkozik. Nulla kivásárlási árral csak licitet fogadsz el. Az előnézet megmutatja egy aukció árait és a teljes sorozat letétjét. Az Aukcióim fülön külön oszlopban látható a kezdőlicit, a beérkezett licit és a kivásárlási ár.

Sikeres vagy részleges feladás után a kijelölés törlődik. A táskalistában az aktuális készlet látszik, az elfogyott tárgy eltűnik.

# Auctions 0.2.0-beta45 – Vendorreceptek a szakmabevásárlásban

A Szakmák fülön az Árak keresése a kiválasztott útvonal még szükséges, kereskedhető receptkönyveivel kezd. Egy receptből egy példányt keres a legolcsóbb elérhető kivásárlási áron. A megtanult receptek, a saját készletben lévő könyvek és az igazolt, kézbesítésre váró vételek fedezik az igényt.

A Receptárak keresése gombbal külön is beárazhatod a könyveket. A Receptek megvétele az ellenőrzött könyvekre mutatja a fizetendő összeget. A normál árkeresés során egy hiányosan beolvasott hozzávaló mellett is megvehetők a sikeresen beárazott receptek. Az ellenőrizetlen tétel újrakereshető.

A Vendoranyagok az AH-ból kapcsoló az alapanyagokat szabályozza. A Csak vendor (BoP) sor kijelölése után a Szakmaútmutató megmutatja a könyvet árusító NPC-t. A traineres receptekhez személyesen kell elmenni.

# Auctions 0.2.0-beta44 – Receptböngésző és Carbonite-navigáció

A megtanult recepteket a receptet tanító tárgy ilvl-je szerint rendezi a böngésző. A Csoportosítás kapcsolóval egyetlen csökkenő listát is kérhetsz. A Fish Feast receptjének ilvl-je 75. A csak trainernél tanulható receptek az ismert ilvl-ek után jelennek meg, gondolatjellel. A narancs, sárga, zöld és szürke szín mutatja a kliens szerinti skillup-esélyt. Régi pillanatkép esetén a szakmaablak megnyitása frissíti az esélyt.

A receptböngésző alapanyagán vagy a Listák és a Szakmák Farmhely gombján keresztül az Auctions elküldi a tárgyazonosítót a Carbonite Revisitednak. A farmadatokat és az útvonalat a Carbonite 0.3.19-beta1 szolgáltatja. A Carbonite nélküli kliensen a receptek és a bevásárlólista önállóan használhatók.

# Auctions 0.2.0-beta43 – Listaárak, kivásárlás és receptalapanyagok farmolása

A **Listák → Listaárak frissítése** minden sorhoz lekéri az aktuális ajánlatot. Az árazás az éppen beolvasott soronként jelenik meg. A vásárlás csak a hiányzó mennyiséget tervezi be. A receptlistán a táskában lévő, az úton lévő és a postaládában látott mennyiség külön állapotot kap. A régi, igazolatlan postaszámlálót az addon elengedi. A postaláda megnyitásakor a teljesen betöltött mellékletekkel egyeztet. A friss vásárlás a kézbesítés ellenőrzéséig legfeljebb egy órán át számít úton lévőnek.

A **Vásárlás** fülön a sor kijelölése megkeresi az ajánlatot a szerverlistában. A **Megveszem** gomb kattintáskor ellenőrzi a tárgyváltozatot, az eladót, a darabszámot és az árat. A Legolcsóbb / tárgy nézetből is közvetlenül a kijelölt stacket vásárolja meg.

Az útmutató **Útvonal farmolható anyagai** füle az aktuális skilltől 450-ig hátralévő útvonal térképezett alapanyagait mutatja. A **Receptböngésző** AH-n kívül is megnyitható az útmutatóból vagy az ElvUI beállításaiból. Aktív Carbonite mellett bármely megtanult recept zölddel jelölt alapanyagára kattintva indul a navigáció. A **Listák** fülön a kijelölt anyaghoz a **Farmhely (Carbonite)** gomb tartozik.

A farmhelyek keresése a 3.3.5a kliens szakmareceptjeinek alapanyagaira is kiterjed. A csomagban 297 anyaghoz van ellenőrzött hely. Közülük 191 a szintezési útmutató tárgykatalógusán kívül esik. A navigáció a forráshoz tartozó AzerothCore-zsákmányt és a terepadattal egyeztetett koordinátát használja.

# Auctions 0.2.0-beta42 – Halrajok, nyúzható lények és gyűjtőhelyek

Bőrhöz és irhához a lény nyúzásból kapható zsákmánya számít. Az ércekhez és herbákhoz az adott anyagot adó érctelepek és növények lehetséges előfordulási pontjai közül választ az addon. A megjelölt állat mozoghat, a raj vagy a gyűjtőpont időközben eltűnhet.

A célkoordináták az AzerothCore adatbázisából származnak. A zónát a 3.3.5a kliens terepcellája és alterületének fölérendelt zónája azonosítja. A Carbonite saját megfigyelése az adott realm megfelelő térképén, azonos forrástípusnál, a szerveres gyűjtőpont nyolc yardos körzetében megerősítésként jelenhet meg. A navigáció a szerverforrás koordinátájára mutat. A helyadatok a csomaghoz tartoznak, és csak a kijelölt anyag pontjait olvassa be a keresés.

# Auctions 0.2.0-beta41 – Találati lista

A Vásárlás fül rendezése megőrzi az aktuális oldalt és a kijelölt aukciót. A korábban kiszűrt sorokat használja fel, az alsó sáv jelzi a munkát, és a kész sorrend egyetlen frissítéssel kerül a képernyőre. Újabb oszlopkattintáskor az utoljára kért sorrend érvényesül.

Az **Átlag %** a kivásárlási darabárat az adott piac korábbi kínálati átlagához méri. Minden megfigyelt nap azonos súlyt kap. Egy napon belül a legutóbbi teljes megfigyelés darabszámmal súlyozott átlaga számít. A **Részletes szűrők** alatt az aktuális minimum vagy a történeti medián is választható. A kiválasztott alap érvényes a százalékos szűrőre is. Hiányzó előzménynél gondolatjel látszik. A kiválasztott ajánlat alatt a referenciaár és a megfigyelt napok száma olvasható.

A **Legolcsóbb / tárgy** kapcsoló a többi szűrés után tárgyváltozatonként egy aukciót hagy meg. A legalacsonyabb kivásárlási darabár dönt. Holtversenynél a kisebb végösszegű stack kerül előre. Ha kizárólag licitálni lehet, a következő licit darabára dönt. A **Használható** keresés kiszűri a karakter által már megtanult recepteket.

A szakma bevásárlólistáján és az önálló útmutatóban a **Farmhely (Carbonite)** a kijelölt alapanyaghoz keres célpontot. Az atlasz 104 alapanyaghoz 2 260 szabadtéri farmhelyet tartalmaz az AzerothCore adatbázisából. A jelölés a gyűjtőpont, halraj vagy mob egyik tényleges előfordulási helyére mutat. A Carbonite ugyanazon a realmen rögzített saját gyűjtései is lehetnek célpontok. Bekapcsolt Carbonite útvonaltervezéssel a becsült utazási költség, egyébként kontinensen belül a térképi távolság dönt. A térképi pont a lelőhelyet mutatja. Az aktuális spawn és a zsákmány a szervertől függ.

# Auctions 0.2.0-beta40 – Korábban elkészített alapanyagok

A Szakmák bevásárlólistája minden útvonalon a gyártás sorrendjében számol. A későbbi receptek felhasználják a korábbi lépések biztos hozamát. A már elkészített tekercsek, tinták, foglalatok, csavarok és más köztes tárgyak a karakter táskájából, saját bankjának legutóbbi készletéből vagy a már megvett, postán várt mennyiségből fedezhetik a hiányt. A megmaradó igényhez az útvonalon korábban szereplő recepttel vagy a hozzá tartozó alkatrészrecepttel számol az addon. Egy darab egyszer használható fel. A skillt adó lépések alapanyagigénye megmarad.

A két Cooking-profilt is tartalmazó 15 alapútvonal és 62 receptcsere ellenőrzése kiterjed a részleges készletre, az újrakezdésre és a már beárazott alapanyagok vásárlására. A főútvonalak mennyiségeit mind a 450 kezdő skillnél, mindkét becslési módban összevetettük az eredeti kutatással. Például 50-es Tailoring skillnél öt meglévő Bolt of Linen Cloth tízzel csökkenti a szükséges Linen Cloth mennyiségét. Az Enchanting az ismert készletben lévő magasabb runed rodot is figyelembe veszi a fejlesztési láncban.

# Auctions 0.2.0-beta39 – Helyettesítő receptek a szakmahúzáshoz

A Szakmák fül árkeresése a készlet és a megvásárolható stackek alapján helyettesítést keres a hiányzó anyaghoz vagy receptkönyvhöz. Az aktuális, még ismeretlen recepthez is keres másik utat, ha nincs hozzá igazolt könyv vagy megfelelő trainer. Váltáskor az addon újraszámolja a hátralévő craftokat és a köztes anyagokat. Az új útvonal a karakterhez és a szakmaprofilhoz tartozik. A Szakmaútmutató az AH-n kívül is ezt követi.

Az eredeti kutatás 40 alternatív bejegyzése mellett a két Cooking profil 22 lépése használható a másik profilban is. Például 175-ös Cooking skillnél a Mithril Head Trout helyett ellenőrizhető a Roast Raptor. A bevásárlásba ilyenkor a Raptor Flesh és a még hiányzó kereskedhető receptkönyv kerül.

A **Másik recept keresése** gomb a kijelölt alapanyaghoz vagy lépéshez keres helyettesítést. Az **Alternatív receptek** nézetben egy konkrét jelölt is ellenőrizhető. Az **Eredeti útvonal** gombbal visszaállítható az alapútvonal. A beszerzés külön gombbal indítható. Ha egy helyettesítő beszerzése is elakad, a keresés folytatódik a következő jelölttel. A lefedettség skilltartományonként eltér.

# Auctions 0.2.0-beta38 – kontinensek közötti receptbeszerzés

A Szakmaútmutató Go To legközelebbi gombja Carbonite 0.3.17 bekapcsolt útvonaltervezésével az ismert utazási költség alapján választ, másik kontinens kereskedőit és trainereit is figyelembe véve. A portál/hajó/taxi útvonalat a Carbonite mutatja. Elérhetetlen cél nem kap nulla költséget és nem lesz automatikus választás. Frakció-, városiszint- és frisspozíció-ellenőrzés megmarad. Régebbi Carbonite vagy kikapcsolt útvonaltervezés esetén a korábbi, kontinensen belüli távolságválasztás működik.

Más navigációs pontok megmaradnak; saját cél továbbra is a megfelelő NPC megszólításáig vagy kézi leállításig aktív. A forráskoordináták és a receptadatbázis nem változtak. HU/EN súgó és tooltip frissítve. Teljes Auctions regresszió és valódi Carbonite gráffal végzett adapterpróba: PASS. Élő klienspróba és telepítés nem történt.

# 0.2.0-beta37 — Receptbeszerzés és szakmahaladás

A Szakmák fül bevásárlólistája az aktív útvonal hátralévő lépéseihez egy-egy kereskedhető receptkönyvet is beáraz. A kötést, a tanított spellt és a trainer útján tanulható recepteket a már rögzített AzerothCore-adatforrásból ellenőrzi az importáló. A 15 útvonalhoz 25 különböző megfelelő könyv tartozik. A recept külön tételként látszik az összköltségben, a farm- és vendoranyagok kapcsolóitól függetlenül. A csak alternatívaként megadott receptek kihagyhatók az útvonal teljesítéséhez.

A Szakmaútmutató gomb az aktuális útvonalat és skillt nyitja meg. A szakmapanel újraszámolja a hátralévő igényt skill-, recept- és készletváltozáskor. A Frissítés gomb visszatér a felismert skillhez. A megtanult receptet a kliens vagy az adott karakter szakmájáról beolvasott receptadat igazolja. A saját bank legutóbbi készlete és a postán várt beszerzés is fedezheti a receptet. Kézi telepítésre csomagolva, offline tesztelve.

# 0.2.0-beta36 — Tooltip árcache

- Diagnózis: a felhasználó SavedVariables állományában a tooltip engedélyezett, automatikus piacválasztás mellett 243 árrekord kizárólag Icecrown/Neutral alatt volt. AH megnyitása előtt a választott piac eltérhet, így Reference nem talált adatot. A mentést csak olvastuk.
- Új, kizárólag megjelenítési TooltipReference: elsőként aktuális piac; AH-n kívül, auto módban, ha ott nincs ár, ugyanazon realm legutóbbi másik piaci áradata. Tooltipen kiírja az árcache piacát. Explicit piacbeállítás és aktív AH mellett nincs fallback; vásárlási Reference változatlan.
- A GameTooltip mellett az ItemRefTooltip (kattintott tárgylink) is megkapja az árakat, ismételt eseménynél duplikálás nélkül.
- A craftköltség megjelenítése is használhatja ezt a cache-t, saját lejárati/hiányzóár-ellenőrzéseivel. A craft tooltip felsorolja az árforrás piacait; a becslés nem vásárlási terv.
- Lua 5.1 regresszió: másik cache ugyanazon realmen; tiltás AH-ban, explicit piaccal és más realmen; ItemRefTooltip árak/forrás/duplikálás/újranyitás; craft árforrás.
- Csak csomag, telepítés és élő klienspróba nélkül. A korábbi ACP-javítást is tartalmazza.

# 0.2.0-beta35 — ACP ElvUI csoport

- Az előző Title-módosítás nem javította az ACP Group By Name csoportosítását: az a könyvtárnévből képződik, nem a cím alapján.
- TOC: `X-Part-Of: ElvUI`. A telepített ACP 3.3.4 SpecialCaseName függvénye ezt elsőként kezeli, eredménye `ElvUI_Mortoizes_Auctions`, így a csoport `ElvUI`.
- A tényleges telepített ACP névnormalizáló függvényét Lua 5.1-ben lefuttatva ellenőrizve. Az ACP fájljai változatlanok, nem kerül bele saját patch. Más addonhoz nem nyúltunk.
- A színezett cím, addonkönyvtár, pluginregisztráció és SavedVariables változatlan. A beta34 kiadási leírás címrendezésre vonatkozó állítása nem alkalmazható az ACP Group By Name módjára; ez a kiadás korrigálja.
- Csak verziózott ZIP; telepítés és élő klienspróba nélkül.

# 0.2.0-beta34 — ElvUI addonlistás megjelenés

- A TOC Title a GearLens mintáját követi: `|cff1784d1ElvUI|r Mortoize's |cffd7b56dAuctions|r`. Így a cím szerint rendező addonkezelők az ElvUI kiegészítői között mutatják.
- Az ElvUI pluginregisztráció már létezett: LibElvUIPlugin-1.0, Mortoizes_Auctions azonosító. Az EC közvetlen gyökérpanelje a GearLens 96-os sorrendje után 97-es, közös Mortoize-csoport nélkül. A GearLens mintájára az EC belső neve nem ismétli az ElvUI előtagot.
- Könyvtárnév, modulkulcs és MortoizesAuctionsDB változatlan; nincs új példány vagy adatköltöztetés.
- A beta33 craftköltség-összehasonlítása és a beta32 piacjavítása benne van. Csak csomag, automatikus telepítés nélkül.

# 0.2.0-beta33 — Craft vagy késztermék vásárlása

- A karakter ismert, tárgyat előállító receptjeinek tooltipjében: teljes alapanyagérték / késztermék-darab, késztermék megfigyelt darabára és becsült megtakarítás. A receptböngészőben külön összegzés is látszik.
- Azonos termék több ismert receptjénél a teljesen árazott, legkisebb konzervatív darabköltségű receptet mutatja a tooltip. A receptböngésző mindig a kiválasztott recept költségét mutatja.
- A táskakészlet nem csökkenti az alapanyagok értékét. Változó kihozatal költségtartományt ad; előnyt csak az egész tartományon egyértelmű esetben ír. Hiányzó, lejárt vagy nem elérhetőként jelölt ajánlat ára nem nulla: részösszeg és hiányzó árak száma jelenik meg.
- A becslés az aktuális frakció/realm tárolt AH-minimumait használja, nem indít külön scant. A tooltip feltünteti a legrégebbi felhasznált ár korát és a részleges mintát. Nem garantált vásárlási ár; nem kalkulál proccal, cooldownnal, vendorárakkal vagy alkomponensek rekurzív craftolásával. A beszerzési árak összehasonlítása nem eladási profitígéret.
- Ismeretlen recepthez, tárgy nélküli enchant eredményhez és többféle melléktermék költségelosztásához nincs kitalált költség. Saját megtanult receptkészlet, opcionális Skillet-mentés használható.
- HU/EN megjelenítés, változatlan tárgy-/szakmanevek. Tartalmazza a beta32 legfeljebb 100 ajánlatos piacfrissítését és tárgynévjavítását.
- Csak csomag készül; a felhasználó telepít. Élő kliensben nem tesztelt.

# 0.2.0-beta32 — Piacfrissítés

- Az automatikus piacfigyelés egy oldalszám-lekérést követően közvetlenül az utolsó két rendezetlen oldalra ugrik. Legfeljebb 100 ajánlatot dolgoz fel; a számláló lekérés nem kerül az árösszesítésbe, kivéve ha már a kétoldalas tartomány része.
- A tartomány a frissítés kezdetén rögzül: növekvő aukciószám esetén sem folytatja a teljes piac beolvasását. 60 másodperc múlva új mintát kér.
- A folyamatjelző a mintát számolja, nem a teljes aukciós házat. A tárolt adatok részleges lefedettségűek, nem írják felül a teljes megfigyelés referenciaértékeit teljes piacként.
- Tárgyazonosító helyett cache-név vagy mentett link neve; amíg egyik sincs, HU/EN betöltési felirat. A név rövid időn belül újra feloldódik.
- Az utolsó oldalas megoldást a telepített eredeti Auctioneer SearchRealTime.lua SortAuctionClearSort + végoldalas lekérdezése támasztja alá. Pontos feladási idő nincs az addon válaszadataiban; Warmane időrendi viselkedése élőben ellenőrizendő. A piac táblázata továbbra is tárolt árösszesítéseket mutat, nem kizárólag a most mintázott aukciókat.
- Offline tesztek: nagy, növekvő, kicsi és üres AH; lapkorlát; részleges lefedettség; folyamatjelző; hiányzó és később betöltődő tárgynév. Élő kliensben nem tesztelt.

# Mortoize’s Auctions 0.2.0-beta31

WotLK 3.3.5a / build12340 / Interface30300, helyi ElvUI6.09 fork.
Ez az új UI és szakmabeszerzés első offline ellenőrzött bétája, nem az előző RC átnevezése.
Az RC1 ZIP és a meglévő SavedVariables séma1 megmarad.

## Beta31: piaci szűrőtörlés és listák automatikus árazása

A piaci névszűrő mellett X törlőgomb. Törlés/szerkesztés visszaállítja a lapozást, kilép a napi történetből, érvényteleníti a régi szűrő nézetét és készülő rendezését. Automatikus figyelés esetén a korábbi szövegre futó saját lekérdezés leáll, az új szöveg egy másodperc után használható a következő keresésben. Az árszűrő szándékosan külön marad; a név törlése nem állítja át a százalékos feltételt.

A Listák megnyitása/visszatérés, listaváltás, kézi tételmentés, többlet módosítása és üresjárati készletváltozás automatikus árazást ütemez. 350 ms összevonás, aktív művelet mellett várakozás; listaváltás csak a saját előző árazási sort szakítja meg, vásárlást nem. A callbackek az aktuális listához tartozó quote-ot töltik; a sorok folyamatos frissítése és a kész quote utáni vételengedélyezés megmarad. A Leállítás a még el sem indult automatikus árazást is törli. Változatlan craftszám mellett az Anyagok frissítése hiányzó quote-nál elindítja az árazást.

11140 Lua 5.1 offline ellenőrzés sikeres, 13500 anyaglista- és 1015 NPC-ellenőrzéssel. Új regresszió: piaci X, régi nézetfeladatok törlése, lista megnyitása és visszatérés automatikus árazása, árazás közbeni listaváltás, új quote és engedélyezett vásárlógomb, Stop visszavonás. HU/EN offline layout; az új változat élő vásárlási próbája még hátravan.

## Beta30: beszerzés lezárása, eladási tárgyváltás, piacfigyelés

Élő beta29 naplóban: utolsó Nettlefish (41813 ×1, queue=4) vételre The item was not found, majd purchase-skip. A háttérsor lezárult, de a régi found keresési állapot Hiányos /71 részleges eredményként jelent meg, az elfogyott quote helyett nem készült új. Most külön műveletvégeredmény jelenik meg. Kihagyott ajánlatok után egyszer automatikusan újraárazzuk a megmaradt hiányt Listák/Szakmák alatt, szakmánál a korábbi ajánlatcache újrahasználata nélkül. Ez árkeresés, nem automatikus vétel. Ha nincs ajánlat, érthető végállapot és használható árfrissítés marad; nincs végtelen újrapróbálkozás.

Eladás: tárgyváltás megszakítja a saját korábbi árkeresést és új keresést indít. Keresésazonosító védi a callbacket és a rendezést; késői eredmény nem írhatja át az új tárgyat. Futó pénzműveletet/beszerzést nem szakít meg a tárgyváltás.

Piac: Shift+kattintás a névszűrőbe ír, bezárja a napi történeti nézetet. Auto frissítés (60s) kapcsoló lapozott keresést indít a látható Piac fülön nyitott AH mellett, a névszűrővel. Befejezés után 60 másodpercet vár; meglévő művelettel nem fut párhuzamosan. Stop és fülváltás megszakítja az automatikus figyelést. Nem szerveres push vagy azonnali újaukció-feed; a befejezett keresés mentése frissíti a piaci táblát.

Árarány-szűrő: Nincs árszűrés / Előző minimum / Előző súlyozott átlag, százalékhatár (például 90). Aktuális minimum / előző teljes megfigyelés referenciája ×100, szigorú < feltétel. Az átlag darabszámmal súlyozott kínálati ár, nem a régi közelítő medián átnevezése. Az új scan előtti referencia tárolódik; hiányzó, lejárt vagy nem elérhető tétel nem pozitív találat. Régi mentésben átlag nem volt: ehhez két teljes új megfigyelés szükséges. Plusz adatok itemenként állandó méretűek, meglévő lejárattal.

11132 Lua 5.1 offline ellenőrzés, 13500 anyaglista- és 1015 NPC-ellenőrzés. Új regressziók: utolsó ajánlat elvesztése és újraárazás, elfogyott kínálat végállapota, 71 soros found állapot, eladási tárgyváltás/késői callback, piaci Shift-link, szigorú 90% és súlyozott ár, figyelés fülváltáskor leáll. HU/EN layout és csomagellenőrzés. Az új kiadás élő tesztje még hátravan.

## Beta29: teljes receptigény és külön beszerzési hiány

A receptimport már eddig is a teljes nyers receptmennyiséget számolta, de a későbbi import/átméretezés a recipeCredit értéket a tárolt célból levonta. Ezután a készletet is levontuk: egy craft teljes igénye nullára eshetett. A receptlisták quantity mezője most mindig reagents × craft count. Import, újraimport, mennyiségváltás és megjelenítés ezt őrzi; a régi csökkentett célok helyreállnak a receptpillanatképből.

A receptlistákon a vétel nem módosítja a teljes célmennyiséget. A visszaigazolt, még postán lévő mennyiség külön pendingBuy/pendingStock adat; a megfigyelt készletnövekedés ezt fogyasztja, így a készletbe érkezett vásárlás nem számít kétszer. A hiány és az ártervezés közös számítást használ. A régi recipeCredit nem tekinthető még postán lévő állománynak, ezért nem migráljuk bizonyítatlan postai készletté. Régi listák következő árazásakor a helyreállított igény és a jelenleg megfigyelt készlet számít; a korábbi postát ellenőrizni kell.

Minden közös gombnatív Enable/Disable állapot szürke felirattal és 40%-os alphával jár tiltáskor, visszaengedve teljes szín/alpha. A postán lévő mennyiség a lista állapotoszlopában látszik. Kézi lista/Skillet gyártási sor külön működése megmarad.

11111 Lua 5.1 offline ellenőrzés, köztük egy craft 2/1 alapanyagigény, egy meglévő Salmon mellett pontosan egy hiány, régi nullázott lista helyreállítása, külön postai állomány és készletbe érkezése, elfogyasztott készlet újraigénye, letiltott gomb kinézete. 13500 anyaglista- és 1015 NPC-ellenőrzés. Magyar/angol offline layout és csomagellenőrzés; új kód élő vásárlási tesztje még nem történt meg.

## Beta28: beszerzési kattintási versenyhelyzet és mennyiségvédelem

Visszaigazolás után, a következő scan ütemezett indulása előtt a callback az előző sorra is engedett új kattintást. Beszerzésben most kizárólag az aktuális sor előkészített ajánlata vehető, várakozó továbblépés mellett nem. Az új teszt változatlan natív sor mellett is kizárja az ismételt vételt.

Anyagonként rögzített szükséglet, induló készlet, igazoltan megvett mennyiség és tervmennyiség korlátozza a következő vásárlást. Készletnövekedés és postán lévő igazolt vásárlás is számít. Ellenőrzés a következő keresés és a tényleges vétel előtt is; a megengedett többlet az explicit mezőből származik. Hibás/túl nagy terv elutasítva.

Részben árazott lista elérhető tervei megvehetők; mindkét panelen külön Elérhető tételek előkészítése felirat. A vétel elküldése előtti hiányos/lejárt ellenőrzés ajánlatát átugorjuk, mivel pénzművelet még nem történt. Elküldött, bizonytalan visszaigazolásnál nincs vak továbblépés/ismétlés. Diagnosztikába kerül a vétel tárgykulcsa, darabszáma, natív és sorindexe.

11101 Lua 5.1 offline ellenőrzés sikeres, 13500 anyaglista- és 1015 NPC-ellenőrzéssel. Regresszió: visszaigazolás utáni gyors ismételt kattintás, 20 cél/12 készlet/8 hiány, készletnövekedés a végső kattintás előtt, igazolt in-mail mennyiség, részleges listák. A futó beta27 felületét és korábbi lemeznaplót megnéztük; az új kód élő vásárlási próbája még hátravan. A felhasználó konkrét legutóbbi elakadásának oka nem bizonyított kizárólagos gyökérok.

## Beta27: stabil receptlistanév, külön craftszám

A lista neve Fish Feast, nem Fish Feast ×N. A craftszám a lista saját beállítása: módosítása az anyagmennyiségeket és árazást frissíti, nem hoz létre másik listát és nem nevezi át. A receptpanel importáláskor adja át a mennyiséget; ugyanazon saját recept újraimportálása a meglévő listát frissíti. Nincs folyamatos visszaírás a receptpanel mennyiségébe. Egyedi listanév megmarad.

Régi automatikus Recept ×N név szabad célnevnél normalizálódik. Ütköző vagy eltérő korábbi listát nem törlünk/egyesítünk; másik karakter listáját nem írjuk felül. Meglévő vásárlási jóváírás és alapanyag árplafon/készlethatókör megmarad az új mennyiség importjánál is.

11092 Lua 5.1 offline ellenőrzés sikeres; külön regresszió a többszöri import, változó craftszám, régi név migrációja és egyedi név megőrzése. 13500 anyaglista- és 1015 NPC-ellenőrzés. Élő kliensbeli próba hátravan.

## Beta26: receptalapú bevásárlólista-fejléc

Receptimportnál az első alapanyag szerkesztője helyett a recept neve, craftszáma és elkészülő mennyisége jelenik meg. Fish Feast ×10 esetén például 20 Glacial Salmon kell, a meglévő táskakészlet a hiányból vonódik le. Craftok változtatása Enterre, fókuszelhagyásra vagy az Anyagok frissítése gombra újraszámolja a teljes listát és elindítja az árazást. A listanév is követi a receptet/craftszámot; nem készül külön lista minden módosításnál. Névütközésnél más lista nem írható felül.

Anyagkijelölés nem cseréli le a fejlécet. A receptanyagok egyenkénti törlése/szerkesztése ezen a listatípuson tiltott; kézi és Skillet-sor listák hagyományos tételszerkesztője megmarad. Régi saját receptimport az eltárolt receptazonosság és saját ismert receptek alapján felismerhető, nincs adattörlés. Importkor minimális receptpillanatkép kerül a listához. Korábban igazolt vásárlással csökkentett célmennyiségeket a craftszám le/fel módosítása megőrzi. Futó beszerzés alatt nem módosítható a terv.

11086 Lua 5.1 offline ellenőrzés, köztük Fish Feast-szerű 2:1 anyagarány, készletlevonás, régi import felismerése, mennyiségváltás, vásárlási jóváírás és kézi listák. 13500 anyaglista- és 1015 NPC-ellenőrzés. Magyar/angol offline layout; játékbeli ellenőrzés még szükséges.

## Beta25: eltűnt ajánlatok átugrása

A Listák és Szakmák beszerzése teljes, hiánytalan újraellenőrző keresésben eltűnt ajánlat után automatikusan a következő ajánlatra lép. Ugyanez történik a natív item-not-found / magasabb licit / megváltozott minimumlicit elutasításnál. Nem küldjük újra a sikertelen ajánlatot, nem keresünk automatikusan drágább helyettesítőt.

Csak igazolt vásárlás csökkenti a hiányzó mennyiséget és növeli az elköltött összeget. A végén látszik a kihagyott ajánlatok száma. Hiányos keresés, időtúllépés, pénzhiány és bizonytalan vételi visszaigazolás továbbra is megállítja a sort. A Leállítás a várakozó továbblépést is törli.

A vétel továbbra is valódi kattintást igényel; teljesen automatikus háttérvásárlást ez a kiadás nem valósít meg. A 3.3.5 Aux elsődleges fejlesztői dokumentációja is kattintásból végrehajtott PlaceAuctionBid-et ír elő: https://github.com/Defcons/epoch-addons/blob/master/Aux-addon/README.md

11074 Lua 5.1 offline ellenőrzés sikeres, 13500 anyaglista- és 1015 NPC-ellenőrzéssel. Új regresszió: eltűnt első ajánlat, vételkori elutasítás, következő ajánlat sikeres vásárlása, kihagyott tételek elszámolása, timeout és leállítás. Játékbeli vásárlási próba még szükséges.

## Beta24: kattintásból végrehajtott vásárlás

A keresési callback most csak előkészíti az ajánlatot. A PlaceAuctionBid kizárólag a vásárlógomb kattintásából fut, natív sor- és árellenőrzéssel. Listák és Szakmák: Vásárlás előkészítése, majd Stack megvétele ugyanazon a gombon, sorszámmal és árral. Minden stackhez valódi kattintás szükséges, külön megerősítő popup nincs. Visszaigazolás után automatikusan előkészül a következő ajánlat.

A Vásárlás fül aktuális natív ajánlata azonnal vehető. Elavult találatnál újrakeresés után új kattintást kér. Natív elutasításnál megőrizzük a konkrét hibát. Bizonytalan vételt nem küldünk újra; leállítás törli az előkészített ajánlatot.

11063 Lua 5.1 offline ellenőrzés, köztük többstackes kattintási kontextus és a Listák/Szakmák gombjai. 13500 anyaglista- és 1015 NPC-ellenőrzés. Offline layout ellenőrizve; az új kód élő telepítése és játékbeli vásárlási próbája még hátravan.

## Beta23: duplikált vezérlők és gombállapotok

A Receptek gomb csak a fejlécben marad az AH felületen, ismételt kattintásra bezárja a böngészőt. Az EC és a parancs továbbra is önálló belépési pont. A Listák alján Kijelölt keresése, Kijelölt törlése és opcionális Skillet-sor importálása található.

A Piac fül külön teljes scan/szünet/folytatás vezérlői megszűntek: a fejléc közös gombjai érvényesek. Az eladás külön Stop posting gombja helyett a fejléc Leállítás gombja CancelSell-t hív aktív feladáskor. A már elküldött vétel visszaigazolását továbbra is megvárjuk.

Szünet csak valóban folytatható keresésre aktív, anyagkeresést nem állít le hamis folytatási ígérettel. Felirat Szünet vagy Folytatás az állapot szerint. Üresjáratban szünet/stop tiltott; futó művelet közben új teljes scan tiltott.

Listakeresés/törlés csak az aktuális listából kijelölt sorral aktív. Másik listára váltva a régi kijelölés nem használható. Futó művelet mellett az új lista, mentés, törlés és import tiltott, callback-szinten is védett. Tételmentés/törlés érvényteleníti a régi árajánlatot. Üres listára nem indítható árazás. A kijelölt keresés cache-hiánynál a mentett tárgynevet is használhatja.

A beta22 tárgynévjavítása benne van. Offline gombcallback-regresszió, HU/EN layout; élő telepítés és játékbeli teszt nem történt.

## Beta22: olvasható tárgynevek a bevásárlólistán

A natív receptimport nyers item-payloadot és külön tárgynevet mentett; a Listák renderer tévesen a nyers payloadot írta ki. A táblázat, sorkijelölés és import utáni felső tárgymező most teljes megjelenítési linket használ. Üres klienscache esetén a mentett receptanyag neve olvasható, változatlan itemazonossággal. Amint elérhető a kliens teljes színezett linkje, a táblázat azt jeleníti meg. Meglévő listákra is érvényes, újraimport vagy adattörlés nem szükséges.

Offline regresszió: Fish Feast ×60 / Glacial Salmon nyers payload, üres itemcache, sor és szerkesztő egyezése, itemkulcs megőrzése és cache betöltése utáni színezett link. Élő telepítés és játékbeli próba nem történt.

## Beta21: önálló, megtanult recepteket mutató böngésző

Felhasználói döntés: kizárólag a karakter megtanult receptjei látszanak; nincs összes/megtanult kapcsoló és nincs teljes AzerothCore-receptkatalógus. Az AH-fejléc, Listák, EC és /mauc recipes Skillet nélkül is megnyitja a saját böngészőt. A /mauc skillet recipe régi parancs alias marad.

Elsődleges forrás a WotLK kliens GetTradeSkill* adata: receptazonosító, natív csoport, alapanyag, craftonkénti igény, eredmény és minimum/maximum hozam. Egyszeri szakmanyitás szükséges; a rejtett/összecsukott sorok későbbi beolvasáskor egészítik ki a mentést. Nem módosítjuk másik addon szűrőit, linkelt szakmát nem mentünk. A karakter által már nem birtokolt szakma nem jelenik meg. Hiányos itemadat nem írja felül a jó snapshotot; legfeljebb négy késleltetett újrapróba.

Skillet opcionális: a saját karakter mentett receptjeivel is feltöltheti a hiányokat, és a gyártási sor importját is biztosítja. Natív adatot nem ír felül. A Stitch mentés multi-output esetén csak maximumot tárol: Legfeljebb kijelzés, sorlevonásnál óvatosan minimum egy darab/craft, amíg a kliens pontos tartományt ad. Natív receptre váltáskor az import azonossága és a már megvett mennyiségek megmaradnak.

Saját receptcache maximum 3000 recept/karakter, 8 karakter és 12000 recept összesen; korlátnál a legrégebbi másik karakter pillanatképe ürül, a listák és a Skillet adatai megmaradnak. A recipe cache nem aukciós history: egy recepthez egy aktuális rekord tartozik.

Változatlan: AH-ban import utáni automatikus árazás, folyamatos sorárak, külön vásárlási művelet, aktuális aranyfedezet és szerveres visszaigazolások. A vendor/trainer útvonaladatok AzerothCore-alapja megmarad, ez a változtatás a receptböngésző forrásáról szól.

Offline Lua 5.1 regresszió és HU/EN layoutmodell; élő telepítés és játékbeli próba nem történt. Az új Lua-fájlok miatt telepítés után teljes WoW-újraindítás szükséges.

## Beta20: listaimport, árazás és Cooking

Az AH-ban végzett Skillet-anyagimport automatikusan elindítja a hiányzó tételek árazását, soronkénti frissüléssel. Az Új lista külön üres listát hoz létre; a Tétel mentése a megadott anyagot menti; az árfrissítés külön, egyértelmű gomb. AH-n kívül importálva a lista mentésre kerül, árazását az AH-ban lehet indítani.

A szakma- és bevásárlópanelen nincs aranykeret-mező: a karakter aktuális pénze szab határt. A teljes árajánlathoz szükséges fedezetet induláskor, az egyes vásárlásokat ismételten ellenőrizzük.

A Skillet-böngésző a megtanult Cooking és First Aid szakmát üres receptcache mellett is felkínálja. Ilyenkor a felület egyszeri Skillet-megnyitást kér a valóban ismert receptek beolvasásához. A vizsgált lemezes karaktercache csak Engineering és Blacksmithing recepteket tartalmazott. A szakmaútvonalak között a Cooking már szerepelt és továbbra is elérhető.

Offline Lua 5.1 regresszió és layoutmodell ellenőrizve; élő telepítés és játékbeli próba nem történt.

## Beta19: összecsukható receptcsoportok és beszédes listanevek

A Skillet receptböngésző csoportfejléceket és darabszámokat mutat, kattintásra összecsukhatóan. A fix panel és scrollbar nem növekszik. A keresés recept- és csoportnévre működik, a találatok csoportjait kinyitja; a keresés törlése visszaállítja a normál összecsukási állapotot. A fejléc nem jelöl ki receptet. A kategóriák eredeti nevét nem fordítjuk.

A telepített Skillet Stitch cache-e eldobja a natív header sorokat. Ezek nevét/sorrendjét a saját szakma megnyitásakor és frissítésekor a kliens GetTradeSkillInfo adataiból olvassuk, a Skillet receptazonosságát is ellenőrizve. Saját karakter/profession hatókör, maximum 4096 recept-csoport kötés és 32 bejegyzés összesen, legrégebbi bejegyzés ürítésével. Más játékos linkelt szakmáját nem mentjük. Amíg nincs natív csoportadat, a tárgy típusa/altípusa/felszerelési helye adja az átmeneti csoportot. A Skillet saját adatát nem módosítjuk.

Importált listanév például Skillet: Minor Healing Potion ×5; gyártási sornál a sor és receptszám szerepel. A listaválasztó, névmező és első alapanyag szerkesztője az importhoz igazodik. A korábbi generikus név azonos importnál átnevezhető az elvégzett beszerzési mennyiségek megőrzésével. Más felhasználói lista névütközéskor nem íródik felül; egyértelműsített nevet kapunk.

Offline regresszió: natív csoportfelvétel és sorrend, bezárt szakmánál megőrzés, összecsukás/kinyitás, keresés és visszaállítás, fejléc nem recept, importált név/darabszám/első tétel, névütközés és korábbi mennyiségek megőrzése. Magyar/angol elrendezés renderelve. Élő teszt és automatikus telepítés nem történt.

## Beta18: folyamatos listaárazás és látható sorárak

A Listák táblázatának oszlopai: tárgy, kért mennyiség, készlet, darabár, hiány ára, darabárplafon, állapot. A Hiányzók árazása minden elkészült tételnél azonnal közzéteszi a kivásárlási terv árát; a Lista árainak frissítése minden befejezett tárgyscannél eltárolja és megjeleníti a legalacsonyabb darabárat. A scan végén az árak megmaradnak, a nyers ajánlatlista elengedése nem törli a kiszámolt darabárat. A minárból és cache-ből számolt hiányköltség ~ jelölésű becslés; a tényleges terv költsége a megveendő teljes stackek összege. Keresés / Árazva / Beolvasva / Nem elérhető / Cache-becslés állapotok. Üres friss eredményt régi cache nem ír felül. Hiányzó ajánlat esetén a további listatételek árazása folytatódik, hiányos terv nem vásárolható meg teljes listaként. Lista- és piacazonosítás megakadályozza az eredmények összekeverését. A teljes összeg a nem látható oldalak sorait is tartalmazza.

Offline regresszió: mindkét árfrissítési út, az első ár megjelenése a második scan közben, scan végi megtartás, üres piac, folytatás, nyers sorok elengedése, listaváltás, piacváltás és teljes listaösszeg. A meglévő teljes Skillet-import/vásárlási és szakmás regressziók is lefutottak. Élő játékban nem tesztelt; nincs automatikus telepítés.

## Beta17: az aukciós ablak mellé nyíló receptböngésző

A felhasználó által elfogadott oldalpaneles irány váltja a beta16 egyszerű felugró választóját. A fejléc új Receptek gombja, a Listák Skillet: recept gombja, EC és /mauc skillet recipe nyitja. AH-ban az aukciós főablak jobb oldalához kapcsolódik, AH-n kívül önállóan használható. Fix 400×640 keret; szakmaválasztás, azonnali névkeresés, nyolcsoros görgethető receptlista, recept/item tooltip, kijelölés, craft darabszám, termelt mennyiség, legfeljebb nyolc alapanyag élő táska/szükséges számlálóval és tooltippel. A részletes aukciós szűrőpanel és a receptpanel kölcsönösen bezárja egymást, nem fedik egymást. Importálás után a panel nyitva marad. BAG_UPDATE frissítések 150ms-os összevonással. A Skillet opcionális, a saját fájljai változatlanok. A natív Skillet és az AH párhuzamos aktív szakmaablak-kezelését nem módosítottuk; a felhasználó későbbi oldalpaneles alternatíváját valósítottuk meg.

Offline: zárt Skillet melletti import és teljes lista-vásárlási regresszió; valós slider-visszahívásos görgetés, azonnali keresés, kiválasztás, üres találat, saját karakter, AH-hoz kapcsolás. Magyar és angol panelrender a teljes aukciós felület mellett, elrendezés vizuálisan ellenőrizve. Élő WoW teszt nem történt; nincs automatikus telepítés.

## Beta16: Skillet receptválasztó zárt szakmaablaknál

Az AH a szakmaablakot bezárja, ezért a Listák Skillet: recept gombja, az EC és a /mauc skillet recipe önálló választót nyit. A saját karakter Skillet.db.server.recipes adataiból szakma, receptnév-szűrő, recept és craft darabszám választható. Nem szükséges currentTrade, selectedSkill vagy az aktív Stitch adathalmaz. Importkor a mentett receptet újra ellenőrizzük; eltűnt recept és hibás darabszám nem írja felül a listát. Más karakter receptjeit nem keverjük hozzá. Ha még nincs beolvasott recept, az útmutatás a szakma egyszeri Skillet-megnyitását kéri. A Skillet ablak saját gyorsimportja és a gyártási sor importja megmarad. Nincs új kötelező függőség vagy Skillet-forrásmódosítás.

Offline regresszió: AH mellett bezárt Skillet, nil aktuális szakma/kijelölés/Stitch-data, mentett receptimport 5 crafttal, keresés, ablak-újrafelhasználás, más karakter kizárása, törölt recept és hibás mennyiség. HU/EN választó elrendezés renderelve. Élő kliensben még nem tesztelt; nincs automatikus telepítés.

## Beta15: trainer-adatkapcsolat javítása és opcionális Skillet bridge

A trainer-import már a creature_default_trainer → trainer_spell kapcsolatot is feloldja; a régi npc_trainer csak fallback. A Spell.dbc / AzerothCore spell_dbc learn-spell láncából és a SkillLineAbility szakmatanulási jutalmaiból a kezdőreceptek is trainerhez kapcsolódnak. Példák: Minor Healing Potion, Rough Sharpening Stone, Linen Bandage. Mindkét frakcióhoz ellenőrzött forráslista, eredeti AC spawn GUID/map/XYZ. 1015 térképi helyszín, 355/358 recept vendor/trainer forrással. A fennmaradó három: The Aquamarine Ward (world drop), Heavy Frostweave Bandage (manual drop), Discovered Northrend glyph (research); ezekhez nincs kitalált trainer. A korábbi 341-es lefedettség nem jelentett teljes trainer-lefedettséget.

Skillet opcionális, csak OptionalDeps: nélküle az Auctions működik, a bridge gombjai rejtettek. Támogatott a helyileg telepített Skillet 1.13/r167 Stitch API. A Skillet ablak alatti Auctions: recept / Auctions: gyártási sor gomb, az EC megfelelő gombjai és a Listák importgombjai használhatók. Parancsok: /mauc skillet recipe és /mauc skillet queue. A recept import a kijelölt craft darabszámot olvassa; a sor import csak a saját karaktert és minden szakmáját. A köztes gyártási eredmény levonódik, a táskakészlet egyszer, árazáskor számít. Az AH-n kívüli import csak ment; AH-ban a Listák fül nyílik. Ott szerkeszthető a cél, darabárplafon, készlethatókör, keret és megengedett többlet; Hiányzók árazása → Árazott lista megvétele. Az import nem vásárlási indítás. Változatlan forrás ismételt importja nem állítja vissza a már megvásárolt mennyiségeket. Módosított recept/sor új explicit listapillanatképet ad. A Skillet queue és saját fájljai nem változnak.

Offline ellenőrzés: kezdőreceptek trainer-lokációi Alliance/Horde; AzerothCore spawn-visszaellenőrzés; Skillet hiányzik/jelen van; valós telepített GetAllQueues/GetQueues/GetPlayerQueues metódusok; saját karakter, craftmennyiség, köztes anyag, hibás import, újraimport; két alapanyag teljes árazása és visszaigazolt kivásárlása API-mockban. HU/EN guide és Lists elrendezés renderelve. Élő WoW teszt nem történt, a csomag nem lett automatikusan telepítve. Carbonite és Skillet saját kiadása nem változott.

## Beta14: EC megnyitógomb eltávolítása

Az EC konfiguráció felesleges aukciós Ablak megnyitása gombja eltávolítva. A HU/EN bevezető az AH-interakcióhoz kötött automatikus megnyitást ismerteti. A külön szakmaútmutató gombja megmarad.

## Beta13: teljes útvonal-receptlista

A külön szakmaútmutatóban Alapanyagok / Útvonal összes receptje nézet választható. A görgethető receptlista a teljes útvonalat és alternatíváit tartalmazza, beszerzési móddal és skill tartománnyal. Receptsorra kattintva a saját frakcióhoz elérhető AzerothCore vendor/trainer spawnok jelennek meg; Térkép és opcionális Carbonite Go To használható. A 358 azonosított receptből 341-hez van térképezett vendor/trainer forrás. A többi recept is látható, az útvonal megjegyzésével; drop/research forráshoz nem találunk ki NPC-pozíciót. Az NPC-katalógus forrása változatlanul a rögzített AzerothCore SQL. Receptneveket nem fordítunk.

Offline Lua 5.1 regresszió, listaváltás/görgetés/trainer-kiválasztás és HU/EN elrendezés ellenőrizve; élő kliensben még nem tesztelt. Carbonite saját forrása nem változott.

## Beta12: NPC-cél megtartása és koordinátaaudit

Kizárólag AzerothCore NPC-spawnokból dolgozunk. Mind az 1014 pont visszaellenőrizve az eredeti creature.sql GUID/id/map/X/Y/Z adatával; a DBC-térképi oda-vissza konverzió legnagyobb hibája 0,034 yard. Keldric Boucher: NPC1257, spawn79682, map0, (-8865.02, 631.844, 96.1728), Stormwind 62.796/75.038. A valódi helyi Carbonite GWP/GZP/STXY/SeT3 metódusok ugyanoda teszik vissza. A koordinátákat nem írtuk át más NPC-adatforrásból vagy találomra. Ez konverziós ellenőrzés, nem élő Warmane spawnigazolás.

Talált navigációs kockázat: Carbonite alapból 7 yardon belül elértnek tekinti a pontot, majd továbbléphet egy régebbi célra. Szakmás vendor/trainer Go To esetén nincs távolságalapú automatikus törlés; csak a megadott NPC GUID-jával egyező merchant/trainer/gossip megnyitás vagy a Go To leállítása gomb/parancs fejezi be. Más célokat megtart, ismételt kattintás nem duplikál. A postaládás jelentés gyökérokát ez még nem bizonyítja: futó WoW nem volt elérhető az ellenőrzéshez.

`/mauc vendorcheck`: az utolsó szakmás NPC neve/ID/spawn, nyers AzerothCore pozíció, térképi százalék, Carbonite célazonosító és visszaszámolt pozíció, aktív cél/radius; a játékos aktuális térképi helye és kijelölt NPC GUID-ja is kiíródik helyi chatbe. Nem küld hálózati üzenetet. Az NPC megszólítása után is megőrzi az utolsó cél diagnosztikai adatait a munkamenetben. `/mauc vendorstop`: csak a saját szakmás pontot távolítja el.

Offline regresszió és koordinátaaudit sikeres; élő térképi/NPC-validáció továbbra is szükséges. Részletek: Development/VENDOR_COORDINATE_AUDIT.json.

## Beta11: közvetlen műveletek, EC-megnyitás és tooltip

Feladás, licit, kivásárlás és aukció-visszavonás a gomb kattintásából indul; a mentett keresés/lista/árazási csoport és a külön adatürítő gombok sem kérnek második megerősítést. A friss ajánlat-, készlet-, keret-, letét- és tranzakcióellenőrzések, valamint a szerver nyugtája megmaradnak. Az ExecutePost közvetlenül a PreparePost ellenőrzése után fut. A régi belső review UI kompatibilitási segédként megmarad, de nincs hozzá felhasználói műveleti hívó.

Az EC szakmaútmutató-gombja az ElvUI saját Config_CloseWindow metódusával (AceConfigDialog fallback) bezárja a beállítóablakot, majd megnyitja/előhozza a külön guide-ot. Így a magasabb rétegű ElvUI ablak nem takarja el. AH-n kívüli első megnyitás és újbóli megnyitás tesztelt.

A táblázatok tooltipje nem ad át üres, tetszőleges vagy más típusú linket itemként. Ellenőrzött item payloadot használ, hiányzó linknél az érvényes tárgykulcsból épít item hivatkozást; kliensoldali elutasítás esetén a tooltip csendben elrejtőzik. Egyéni stat/név megjelenítés változatlan. Üres, hibás, teljes item-, nyers item- és nem item-link regresszió.

Offline Lua 5.1 tesztek sikeresek; élő kliensben a javítás nincs ellenőrizve vagy telepítve.

## Beta10: eladható mennyiség és letét

Tárgyválasztáskor a stackméret a szabály, a maximális stackméret és a valóban eladható készlet minimuma. Egy Ametrine esetén 1 darab kerül a mezőbe, nem az alapértelmezett 20. Mennyiségmező elhagyásakor és Feladás előtt a méret/darabszám friss készlethez igazodik: 7 rendelkezésre álló tárgy mellett 20-as kérésből 7, 20 tárgynál 5-ös stackből legfeljebb 4 aukció. A megtartandó készlet továbbra is védett; kisebb érvényes kézi mennyiség megmarad. Ez nem automatikus maradék-stack sorozat.

A táskakészletet frissen olvassuk a mennyiségi előellenőrzésnél, nem korábbi cache alapján utasítunk el. Kiválasztáskor régi tárgy ajánlott ára nem számolja át az új mennyiséget. Egységáras bevitel a tényleges stackmérettel szorzódik; kézi stackár a stack ára marad. A feladás megerősítése a végleges mennyiséget és árat mutatja; az ezután változó készletet továbbra is újraellenőrizzük.

Több aukció letétje aukciónként számolódik, majd szorzódik a stackek számával; az aukciónkénti minimumletét nem veszhet el egyetlen összmennyiséges API-hívásban. Ametrine 1/7/20-as mennyiség, friss készlet, reserve, egységár/stackár és nemlineáris letét tesztelve Lua 5.1 alatt. Élő kliensben nem telepített és nem tesztelt javítás.

## Beta9: szakmaútmutató görgetősáv-javítás és eredeti szakmanevek

A szakmanevek mindkét nyelven angolok maradnak (Alchemy, Cooking, Blacksmithing stb.), a kategória/stat/tárgy/recept/NPC/helynevekhez hasonlóan. Csak a saját kezelők és magyarázatok lokalizáltak.

A UIPanelScrollBarTemplate örökölt OnValueChanged kezelője ScrollFrame szülőt feltételez. A szakmaútmutató sima Frame, saját sorlistával. Az első SetValue korábban a natív kezelőt indította, így SetVerticalScroll nil hibával megszakadt az ablak felépítése. Most az örökölt kezelőt minden értékbeállítás előtt leválasztjuk; a saját callback csak a kész felületen fut. Render közben a görgetési tartomány és a csúszka szinkronizálása védett a visszahívástól.

A szigorított Lua 5.1 fixture a beta8 ZIP-ből visszatöltött forrással reprodukálta a beküldött SetVerticalScroll nil hibát. A javított forrással a teljes regresszió sikeres; kilencsoros lista görgetése, egérgörgő és kétsorosra rövidülő lista thumb/offset visszaállítása is ellenőrzött. A hiba ismert élő kliensből; a javítás még csak offline tesztelt. SavedVariables-változás nincs.

## Beta8: opcionális Carbonite Go To

A saját ElvUI_CarboniteRevisited opcionális függőség. Kész Carbonite esetén az AH-n kívüli szakmaútmutatón megjelenik a Go To legközelebbi (Carbonite) gomb; anyag- és receptforrásokra egyaránt működik. A kattintás az aktuális kontinens, frakció és megfelelő városi szint ismert, kalibrált forrásai közül választ térképi távolsággal. Reputáció, fázis, készlet, kapuk és utazási útvonal nem igazolt; nem állítunk garantált elérhetőséget vagy legrövidebb utazási időt. Ismeretlen/régi játékospozíciónál, nem kalibrált térképnél vagy más kontinens kizárólagos találatánál nincs találgatott célpont.

Carbonite natív STXY + CTO navigáció; Dalaran felszín/Underbelly külön azonosító. Csak a saját korábbi szakmás pont cserélődik, más felhasználói célok megmaradnak. Ismételt kattintás nem szaporítja a pontokat. A Go To kézi kattintás, nem automatikus mozgás. Carbonite hiányában a gomb rejtett; a Térkép gomb változatlanul használható. HU/EN felirat és magyarázó tooltip.

Teszt: valódi helyi Carbonite GWP/STXY/CTO metódusok a Lua 5.1 adaptertesztben; hiányzó/tiltott provider, pozíciófrissesség, frakció/kontinens/szint, koordinátaarány, célpontmegőrzés és deduplikálás. Addon regresszió és közös ökoszisztéma-audit sikeres; élő kliensben nincs ellenőrizve vagy telepítve. Carbonite forrását és verzióját nem módosítja.

## Beta7: külön szakmaútmutató, helyszínek, friss árak

- EC → Mortoize’s Auctions → Szakmaútmutató; parancs: `/mauc professions`. AH-n kívül is működik. Aktuális alap skill, következő recept/gyűjtési lépés, craftmennyiség és táskakészlet. A tanult receptet, szerszámot, CD-t a játék szakmaablakában kell ellenőrizni.
- Anyag és recept beszerzési helye: 1014 rögzített vendor/trainer helyszín, 33/33 vendoranyag és 341/358 recept ellenőrzött helyszínnel. Frakciószűrés, azonos térképen/szinten légvonalbeli sorrend, natív térképjelölő. A csereköltséges receptek is szerepelnek, külön jelzéssel. Nem teljes útvonaltervező; stock/reputáció/fázis Warmane-en eltérhet. Forrás és hash: VENDOR_SOURCES.json.
- EC: szakma újraolvasási idő 0–60 perc, alapérték 10. Azonos piac/mennyiség/árkorlát/többlet/készletkör esetén a friss tényleges keresési eredmény (az ajánlat nélküli is) újrahasználható. Munkamenet-cache: 128 rekord / 2000 ajánlatsor; reload után új keresés szükséges. A korábbi ártörténet továbbra is csak kijelölt becslés. Vásárlás minden ajánlatot frissen ellenőriz.
- Farm/vendor checkbox árazás közben módosítható, új kereséssel; vásárlás alatt zárolt.
- EC nyelvválasztó: magyar / English; nyelvváltás ReloadUI-val. Saját kezelők, útmutató, megjegyzések, tooltip-kiegészítések és állapotok lokalizáltak. Kategória/stat változatlan; játékbeli tárgy-, recept-, NPC- és helynevek eredeti nevek. A natív tárgytooltip a WoW-kliens nyelvét követi.
- Offline Lua 5.1 tesztek és HU/EN elrendezésellenőrzés. Élő kliensben nincs telepítve vagy tesztelve.

## Beta6: hiányzó ajánlatok és cache-becslés

A szakmás árkeresés nem áll meg az ajánlat nélküli vagy mennyiségi/árfeltételek mellett nem fedezhető anyagnál. Nem elérhető jelöléssel továbblép; a további árak folyamatosan megjelennek. A végső összeg hiányos marad, és a teljes lista vásárlása nem engedélyezett. Tényleges lekérdezési/adathiány- vagy számítási hiba és felhasználói leállítás továbbra is megszakítja a munkát. A szokásos bevásárlólisták korábbi megállási viselkedése nem változott.

Keresés előtt az aktuális piac még érvényes cache-minimumából, ennek hiányában történeti referenciából látszik becslés: darabár × hiányzó mennyiség, ~ jelöléssel. Tooltipben a megfigyelés ideje és darabára. A friss stackárajánlat felülírja a becslést; a friss sikertelen keresést nem takarja el régi cache. Az összköltség megjelöli a becsült tételeket. Lejárt és más piacról származó adat kimarad. A cache-becslés nem bizonyít rendelkezésre álló stacket vagy végrehajtható vételi tervet.

## Beta5: szakmafelület és felhasználói útmutató

Felül egyértelmű Árak keresése gomb indítja a szakmaanyagok scannelését. Farm/vendor AH-beszerzés külön mentett checkboxokkal választható (igen/nem alapérték). Minden elkészült tétel ára azonnal megjelenik; a részösszeg is folyamatosan frissül. A táblázat alatt csak az Összköltség összesítése marad, az árazatlan és külön beszerzendő tételek jelölésével. Az összeg hiányzó anyagokra és megvásárolandó egész stackekre vonatkozik; képzés/recept/utazás díját nem tartalmazza. Hiányos árajánlattal vásárlás nem indul.

A tárgysorok valódi linket hordoznak, natív tooltip és Shift-kattintás működik; a recept részletei tooltipbe kerültek. Az ElvUI súgó nyolc témára bontott HU/EN útmutató, konkrét lépésekkel, ár- és készletértelmezéssel, karbantartással és hibakereséssel. A külön súgóablak teljes szövege görgethető. Kategórianevek mindig a kliens eredeti nevei, nincs HU-fordítás; a statnevek továbbra is angolok.

## Beta4: használhatóság és statnevek

Minden statnév angol a magyar felületen is. A Használható szerverkérés mellett a visszakapott sor natív usable jelzőjét, a karakter szintjét és kasztjának fegyver/páncél/pajzs/reliktípus-korlátait helyben is ellenőrizzük. A GearLens sablon ugyanígy szűr a kiválasztott profil kasztjára és a támogatott fegyvertípus-szabályra, mielőtt statot vizsgál. Ismeretlen típus/stat nem lesz pozitív találat. A GearLens statikus szabályai a generátorral importáltak, nincs új pontszám-API vagy inspectfüggőség.

A Rowan’s Rifle tankstatok ellenére kiesik BDK-nál. A sablon továbbra is legalább EGY hasznos statot kér, nem követeli meg az összeset, és nem garantál BiS/optimális felszerelést. A karakter egyedi tanult képesség-/recept-/reputációfeltételeire továbbra is a natív használhatósági jelző szolgál; a statikus korlátellenőrzés nem teljes tooltipkövetelmény-értelmező.

Karakter min/max csak a felső keresősorban van: szervernek elküldve és a visszakapott tárgy requiredLevel értékén helyben is ellenőrizve. Az ilvl külön helyi szűrő marad. Régi mentett keresés reqMin/reqMax értéke a felső mezőkbe töltődik. Helyi szűrők törlése nem törli a felső szintfeltételt.

## Beta3: látható GearLens statok

Sablonválasztáskor a Sablon statjai nézet automatikusan megjeleníti a sablon összes statját, HU/EN névvel és >0 feltétellel. Legalább egynek jelen kell lennie. A Kötelező (N) nézet külön mutatja a négy egyedi ÉS feltételt; sablonváltáskor ezek megmaradnak. A mentett keresés betöltése és a szűrőtörlés a statkijelzést is frissíti. A jobb oldali panel mérete változatlan.

## Beta2 hibajavítás

A szakma kezdőszintmezője a WotLK EditBox egér/billentyűzet engedélyezését használja; nem hív gombhoz tartozó Enable/Disable metódust. A mock most ezt a különbséget kikényszeríti.
A Leállítás megszakítja a keresést, a beszerzési/listás folytatást és a még futó árösszesítést is. A már elmentett tárgyösszesítések megmaradnak, a még el nem mentettek kimaradnak; a meglevő adatbázist nem törli. Az új keresés azonnal indítható. A már elküldött vételt nem vonja vissza.
Szüneteltetés után az ellenőrzés az első oldaltól indul újra. A szakma vezérlői a művelet befejezése/leállítása után ismét használhatók.

## Felület

- Vásárlás, Eladás, Aukcióim, Piac, Listák, Szakmák, Napló, Adatok: külön fülek.
- Bal oldalt fix magasságú, összecsukható és görgethető kategóriafa.
- Felül név, minőség, használhatóság és natív API szinttartomány; Keresés / Alaphelyzet / Részletes szűrők.
- Az API szintmezők pontosan a QueryAuctionItems min/max argumentumai. A visszakapott listában ugyanazt a tartományt a GetItemInfo használati szintjén is ellenőrizzük; az ilvl külön helyi feltétel.
- A részletes helyi szűrők a teljes ablak mellé jobbra nyílnak. Négy ÉS statfeltétel, 33 GearLensből származtatott statsablon, árszűrők és eladó. A sablon bármely pozitív prioritású támogatott statot elfogad: nem felszerelésrangsor, capszámítás vagy alkalmassági garancia.
- Stack darabszám a Db oszlop alatt. Üres = bármely, 20 = pontosan20. A szűrés nem indít szerverkérést.
- Egy Megveszem gomb alul. Friss ajánlatellenőrzés, külön megerősítő oldal nélkül. Csak az igazoltan megvett sor egy példánya tűnik el; a lista és rendezés megmarad.
- A progress bar minden fül alatt közös. A régi Eszközök és Stacktervező UI megszűnt.
- Az eladási táskalista görgethető; a kötött/BoP példányokat kihagyja. Az öt árazási stratégia és a szabálykorlátok megmaradnak.
- Beállítások és nyelv kizárólag ElvUI-ban: /mauc config. HU/EN felület; forrásadatok nevei/jegyzetei eredeti nyelven.

## A mellékelt szakmakutatás

Forrás: Warmane_Icecrown_Profession_Materials.json, schemaVersion1/dataRevision2, és a hozzá tartozó XLSX.
A másolatok és a forrásellenőrzőösszegek a Development/ProfessionImport könyvtárban vannak; a felhasználói fájlokat nem módosítottuk.
14 szakma + cooking_fish útvonal, 568 anyag, 40 alternatív recept. A korábbi chat44-es összesítése helyett a mellékelt fájl tényleges tartalma irányadó.
450 kezdőszint minden útvonalhoz, expected/stocked mennyiség. Összesen13500 tényleges Lua-lista összehasonlítva az eredeti JSON-nal.

A kliensben csak a kiválasztott lista bontódik ki. Az előre számolt sorok deduplikált szövegek; nem több százezer Lua-részobjektum a login során. A statikus adat nem kerül SavedVariables-be.
A cél mindig450; a detektált alap skill vagy kézzel megadott kezdés használható. Összecsukott vagy nem felismerhető szakmasornál kézi kezdés szükséges lehet.
A sárga/zöld craft és tartalék modell becslés. A receptútvonal és az alternatív receptek megtekinthetők; alternatív recept kiválasztása nem számolja át a teljes anyagútvonalat ebben a bétában.

## Beszerzés

Szakmák: felül Árak keresése → teljes aranykeret → Hiányzó anyagok megvétele.
Listák: Hiányzók árazása → keret → Árazott lista megvétele.
A felhasználó által indított sorozat a teljesen beolvasott kínálat egész stackes, minimumköltségű kombinációját keresi a megengedett többlettel. Target max2000 és extra max200/tárgy; számítási korlát esetén megáll, nem állít hamis optimumot.
Minden egyes stack frissen újraellenőrzött. Ár/ajánlatváltozás, hiányos lekérdezés, költségkeret vagy bizonytalan visszaigazolás esetén leáll. Más kézi keresés/kereskedés nem szakíthatja félbe észrevétlenül.
A Leállítás a következő műveleteket tiltja; egy már elküldött vétel még teljesülhet, annak igazolt mennyiségét elszámolja.
Farmanyagok az AH-ból alapból engedélyezett; Vendoranyagok az AH-ból alapból tiltott, külön checkboxszal engedélyezhető. A kapcsolók mentődnek, váltásuk érvényteleníti a korábbi árajánlatot. A vendor kizárólag vendorhoz sorolt anyagokat jelent; tokenes/csereanyagok AH-besorolása megmarad.

**Béta korlát:** a szakma Megvéve számláló munkameneten belüli. Útvonal/kezdésváltás vagy reload előtt át kell venni a postát; nincs automatikus levélbegyűjtés és nincs tartós függő anyagfoglalás. A mentett bevásárlólista célmennyiségét az igazolt vásárlás csökkenti, a megfigyelt készlet alá nem megy. A bank/alt készlet pillanatkép.

## Adatok és scan

Megmarad az automatikus lejárat, kézi karbantartás és az Adatok fül külön megerősített ürítései.
Alap TTL: ár30nap, inaktív tárgy/napló90nap, havi összesítők12hó. 12000tárgy/120000árpont/10000naplósor; a nyers keresési buffer5000sor. Teljes scan nem archivál nyers ajánlatlistát.
A scan lapozott alapmódja megmarad. A kísérleti getAll továbbra is okozhat Warmane disconnectet; ez a kiadás nem állít új élő javítást ezen a szerveroldali bulk válaszon.
A Piac meglevő kereshető történeti nézete megmarad; külön célár-riasztásos figyelőlista még nincs ebben a bétában.

## Telepítés és ellenőrzés

Kilépett játék mellett a ZIP Mortoizes_Auctions mappája az Interface/AddOns alá kerül. ElvUI szükséges. Nyitás az AH-nál vagy /mauc.
A build nem telepít a futó kliensbe és nem ír WTF-adatot.
2423 Lua5.1 regressziós ellenőrzés, további13500 adatparitás-ellenőrzés és offline widgetgeometria PASS.
Az offline modellben az addon induló Lua-állománya kb3.4MiB. Ez nem kliensmérés; a stresszteszt mesterségesen feltöltött története kb35.6MiB, lejárat után kb5MiB.
Élő próba szükséges: ElvUI inputfókusz/scrollbar és szövegek, külső szűrőpanel képernyőszélen, skilldetektálás, bound tooltip, szakmaárkeresés, több vétel visszaigazolása, Warmane lapozás. Az automatikus vásárlás offline mocktesztje nem bizonyítja a szerver korlátozásainak megfelelést.
