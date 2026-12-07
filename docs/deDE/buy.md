# Kauf- und Einkaufslisten

Wählen Sie ein Angebot und verwenden Sie Buyout oder Bid. Überprüfen Sie die Whole-Stack-Menge und den Gesamtpreis: Der native AH verkauft einen kompletten Auktionsstapel. Jeder Kauf braucht einen echten Klick. Bid-only Intent überprüft das aktuelle Gebot und Mindestgebot; ein Buyout kann nach einer Gebotsänderung gültig bleiben, wenn sein Buyout-Preis, Verkäufer, Artikelvariante und Stapelgröße immer noch übereinstimmen.

Die aktuelle native Seite wird zuerst überprüft. Mehrere geplante Stacks auf dieser Seite können ohne weitere Abfrage vorbereitet werden, nachdem der vorherige Kauf entfernt wurde. Wenn sich ein Angebot bewegt, wird eine kompatible Originalabfrage und -seite vor benachbarten Seiten und vollständigem Fallback versucht. Ein abgelaufenes vorbereitetes Angebot wird erneut überprüft.

AUCTION_ITEM_LIST_UPDATE meldet eine Änderung der aktuellen Seite. Es bestätigt keinen Kauf und aktualisiert nicht den Marktpreis jedes Materials. Die separate Serverbestätigung erweitert die Kaufwarteschlange. Eine identische gekaufte Zeile, die noch in der Liste sichtbar ist, kann bis zum Entfernen oder einer neuen Abfrageantwort nicht wieder gekauft werden.

Wählen oder erstellen Sie in Listen eine Liste, legen Sie Zielmengen und Preisobergrenzen fest und scannen Sie dann die Preise. Wählen Sie das zulässige Kaufbudget, bevor Sie mit der Beschaffung beginnen. Der Planer wählt ganze Stacks innerhalb der Mengen-, Überkauf-, Preis- und Budgetgrenzen. Gekaufte Mengen, die auf Post warten, zählen zu einer ausstehenden Nachfrage. Wenn sich Lager, ein Bastelziel oder das Angebot ändern, kann die Warteschlange einen unnötigen Stapel überspringen oder mit einer Erklärung aufhören.
