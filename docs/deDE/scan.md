# Scannen und Preisfrische

Eine normale Suchseite durch die passenden Auktionen. Vollständige Scan-Daten Marktzusammenfassungen über die AH. Der Standard bleibt Paged Scanning. Pause/resume behält einen Wiederaufnahme-Scan bei, sofern verfügbar; Stop storniert auch seine ausstehende Aggregation und Fortsetzung. Keine der beiden Aktionen löscht die Preishistorie oder eine bereits eingereichte Transaktion.

Die Fortschrittsanzeige trennt Empfangen, Lesen und Speichern. Der Abschluss wird gemeldet, nachdem die Daten festgelegt wurden. Ein Ergebnis kann vollständige aggregierte Summen, aber eine begrenzte sichtbare Angebotsliste haben. Fehlende Links oder Verkäufer können ein begrenztes erneutes Lesen erfordern; Timeout und unvollständige Daten bleiben sichtbare Bedingungen, anstatt Nullpreise zu erfinden.

Marktgeschichte ist eine gespeicherte Beobachtung mit einer Quelle und einem Zeitstempel. Es ist nützlich für den Vergleich und die ungefähre Planung, aber es ist kein Beweis dafür, dass dieselben Auktionen noch existieren. Shopping behält separate Zitate für separate Materialien. Ein Listenereignis für ein Material aktualisiert nicht jeden zwischengespeicherten Preis.

Der experimentelle getAll-Pfad ist eine separate Option und bleibt als Standard-Verknüpfung für nicht verifizierte Realms ungeeignet. Die normale Beschleunigung ergibt sich aus der Wiederverwendung einer gültigen aktuellen Seite, der Wiederherstellung eines kompatiblen Seitenkontexts und der Vermeidung unnötiger Planerrenditen. Native Server Query Throttling gilt weiterhin.
