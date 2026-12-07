# Vásárlás és bevásárlólisták

Jelölj ki ajánlatot, majd használd a Kivásárlás vagy Licit műveletet. A teljes stack mennyiségét és összegét ellenőrizd: a natív AH egész aukciós stacket ad el. Minden vásárláshoz valódi kattintás kell. Licitáláskor az aktuális és minimumlicitnek is egyeznie kell. Kivásárlásnál a megváltozott licit megengedett, ha a buyout, az eladó, a tárgyváltozat és a stackméret változatlan.

Először az aktuális natív oldalt ellenőrizzük. Ugyanazon oldal több tervezett stackje külön query nélkül előkészíthető, ha az előző vételt a lista már eltávolította. Elmozdult ajánlatnál az összeillő eredeti keresés és oldalszám, a szomszédok, majd a teljes tartalékkeresés következik. Lejárt előkészítésnél új ellenőrzés kell.

Az AUCTION_ITEM_LIST_UPDATE csak az aktuális lista változását jelzi. Nem igazol vásárlást, és más anyagok árát nem frissíti. A beszerzési sor a külön szerveres visszaigazolás után lép tovább. A már megvett, még látható azonos sor eltávolításig vagy friss query-válaszig nem használható újra.

A Listák oldalon válassz vagy hozz létre listát, állítsd a célmennyiségeket és árplafonokat, majd keress árakat. Beszerzés előtt add meg az engedett teljes keretet. A tervező egész stackekkel, a mennyiségi, túlvételi, ár- és keretkorlátokon belül dolgozik. A postán várt igazolt vétel is csökkenti a hiányt. Készlet-, szakmacél- vagy ajánlatváltozásnál a felesleges stack kihagyható, illetve a sor indoklással megállhat.
