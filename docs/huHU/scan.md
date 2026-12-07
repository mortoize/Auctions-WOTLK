# Árkeresés, teljes scan és frissesség

A normál keresés végiglapozza az egyező aukciókat. A Teljes scan az AH piacáról tárgyösszesítéseket ment. Alapértelmezésben mindkettő lapozott. A Szünet / folytatás a folytatható scant őrzi meg; a Leállítás a függő összesítést és folytatást is megszakítja. Egyik sem törli az ártörténetet vagy a már elküldött tranzakciót.

A folyamatjelző külön kezeli a fogadást, beolvasást és mentést. Befejezett állapot csak az adatok véglegesítése után jelenik meg. A teljes összesítés mellett is lehet korlátos a látható ajánlatlista. Hiányzó link vagy eladónév esetén korlátos újraolvasás történhet; a timeout és a hiányos adat nem változik kitalált nulla árrá.

A piaci előzmény mentett megfigyelés, forrással és időponttal. Összehasonlításra és előzetes tervezésre használható, de nem bizonyítja, hogy ugyanazok az aukciók még léteznek. A beszerzés anyagonként külön árajánlatot őriz. Egy anyag listaeseménye a többi mentett árát nem frissíti.

A kísérleti getAll külön opció, nem alapértelmezett rövidítés egy nem ellenőrzött realmen. A normál gyorsítás az aktuális érvényes oldal használatából, az összeillő oldalkontextusból és a felesleges tervezővárakozások elhagyásából jön. A natív szerveres query-korlát továbbra is érvényes.
