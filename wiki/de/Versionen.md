[🇬🇧 English](../en/Changelog.md) · 🇩🇪 Deutsch

# Versionen

Die ganze Liste steht in [CHANGELOG.md](../../CHANGELOG.md). Releases: [GitHub Releases](https://github.com/Raffi1202/jet-lua/releases).

- **0.13.0**: Einheitliche Linie aller Luas (linie.lua): Kacheln im 4-Spalten-Raster, Ringe in zwei festen Grössen, Streifen/Balken in der Zustandsfarbe; vier Seiten 1 Anzeige, 2 Elektrik (neu, Akkus mit Zellen, Empfang je Empfänger mit 900 MHz), 3 Läufe (Werte nach der Linie, beendeter Lauf gewählt), 4 Turbinen; Seitenzähler antippen; Turbinen-Pille AUS grüner Rand, START oranger Rand, LÄUFT Akzent gefüllt, ABSCHALTUNG roter Rand; neue Sensorzeilen Zellen ECU-Akku, Zellen Empfängerakku, Empfang 900 MHz, Empfang 2 900 MHz; Speicherformat 6: im Widget-Speicher nur noch die Sensoren; Kanäle, Schalter, Studio-Layout-Wahl und Empfangs-Merker stehen in der Modelldatei (Rückkehr auf eine ältere Version leert Sensoren, Kanäle, Schalter und Layout-Wahl). Wird ein Modell in Ethos kopiert, kommen die Sensoren mit, Zahlen, Kanäle und Schalter nicht (die Modelldatei gehört zum Original). Menü mit Gruppe «Warnungen» und «Felder und Skalen». Ausserdem: Kraftstoff-Ansage sagt bei einem Sprung über die Stufe den echten Wert; Turbinen-Pille ohne Telemetrie grau; Telemetrie-Check (STATUS › SENSOREN ANZEIGEN) und SENSOREN ANLEGEN für Xicoy-/JetCat-Sensoren, die Ethos nicht findet, siehe [Sensoren anzeigen und anlegen](Sensoren.md); Xicoy von jeder Physical ID; Strom 0x0200 nur von der Turbinen-ID 0x1B; Empfang überall als «VFR 97 %» bzw. «RSSI 80 dB»; Merker für von der Suche eingetragenes RSSI (Speicherformat 4): beim Einrichten und bei «Suchen» VFR statt RSSI, im Betrieb wechselt die Quelle nie; gelöschter Telemetriesensor leert sein Feld (und gilt sofort als «kein Wert»: kein Alarm, keine Ansage); nach Alarm-Ende keine Wiederholungs-Ansage im Nachlauf; VFR-Sensor (AppID 0xF010/0xF011) immer in %, Werte ausserhalb 0 bis 100 als Strich; Kopffeld VFR hält die gefundene Quelle fest (nur ein gelöschter Sensor wird ersetzt); automatische Suche läuft weiter, solange Drehzahl oder EGT leer sind; Einheiten für Speed und Fluss in der Kompaktansicht; Installation aus dem Quellcode, Empfangsregel und FAQ in der Doku.
- **0.12.1**: Kraftstoff-Schätzung aus der Pumpe wieder entfernt, Kraftstoff nur noch von der ECU wie in 0.11.0 (Einstellungen «Kraftstoff-Faktor Pumpe» und «Tank voll bei» entfallen, alle übrigen bleiben); Fluss aus ml ruhiger bei grober Auflösung, ohne Änderung Strich statt 0; Alarme RSSI 2 und RX-Akku 2 dokumentiert.
- **0.12.0**: Kraftstoff aus der Pumpe für ECUs ohne Kraftstoff-Telemetrie (Pumpe × Faktor, Menü Turbine › Kraftstoff-Faktor Pumpe, Schalter «Tank voll bei», Rest bleibt nach dem Ausschalten); Fluss aus der Änderung der Kraftstoff-ml, wenn die ECU keinen sendet; zweiter Empfänger (RSSI 2, Empfängerakku 2) als Quellen, Felder und Grenzwerte. Einstellungen von 0.11.0 bleiben.
- **0.11.0**: Kopfleiste wählbar (Menü Anzeige › Kopfleiste Pille 1–3, Feld 1–3): Pillen Zustand, Turbinenstatus, Schalter 1/2; Felder VFR, RSSI, LQ, Empfängerakku, Senderakku, Empfangsbalken, Laufzeit, Uhrzeit, Modellname, Laufnummer. Werk: Zustand · Turbinenstatus | VFR · Empfangsbalken · Senderakku. VFR-Sensor findet Jet selbst. Einstellungen und Läufe bleiben.
- **0.10.0**: Kopf wie Glider: Statusleiste mit Pillen (Zustand, Turbine, eigene Schalter), rechts Modell, Laufzeit, Empfang, Senderakku und Seitenzähler; Warnung und Alarm in einer eigenen Meldezeile mit dem Grund. Laden und Speichern in Häppchen, sicheres Speichern (Einstellungen und Läufe bleiben).
- **0.9.0**: einheitliches Aussehen aller Luas mit den Farben von Ethos 26.2, kein Blau mehr (Akzentfarbe), «Max»/«Min» statt «Höchst»/«Tiefst», Wert und Einheit mit Leerzeichen, Grund von Warnung/Alarm in der Kopfzeile, Menü neu geordnet (Einstellungen bleiben).
- **0.8.2**: Sensorsuche findet die Höhe des RB-35S (AppID 0x0F30).
- **0.8.1**: hell: Schrift auf blauer oder roter Pille weiss (z. B. START).
- **0.8.0**: Design hell / dunkel wie die Funke, Einstellung «Design» (Wie Funke / Hell / Dunkel).
- **0.7.1**: Einstellung «Gas umkehren» für Gas Reverse (Vollgas = Knüppel hinten).
- **0.7.0**: ein Layout für alle Modelle (`Standard.jet.lua`).
- **0.6.1**: restlicher Symbol-Code entfernt, einheitliche Referenzdatei.
- **0.6.0**: Symbole ganz entfernt (weniger Speicher und Rechenzeit).
- **0.5.6**: Symbole so hoch wie der Titeltext, Menüzeile «Symbole anzeigen».
- **0.5.5**: gekürzte Plätze über «Läufe» überlappen die Reihe darüber nicht mehr.
- **0.5.4**: gemeinsame Regel «Einheit steht schon im Titel».
- **0.5.3**: Plätze unter die Kopfzeile geschoben, Einheit im Titel nur als eigenes Wort.
- **0.5.2**: Platzkopf ohne grosse fette Einheit, Titel so hoch wie das Symbol, Läufe-Taste überdeckt keinen Platz.
- **0.5.1**: Hinweis «angepasst» ohne bleibendes «!», ZIP zum Teilen heisst `-share`.
- **0.5.0**: Studio-Layout wird immer gefunden: 3 Suchorte, Datei im Menü «Studio-Layout» frei wählbar, Ansicht wird auf jede Fenstergrösse umgerechnet, Hinweiszeile mit Grund.
- **0.4.0**: «Alarm auch bei Turbine aus» je Wert, Warnung bei widersprüchlichen Quellen, Speicher nach dem Modellwechsel frei, ein Studio-Eintrag ohne Stufe gibt die Werkgrenze.
- **0.3.1 / 0.3.0:** Lua-Studio-Format 2 (Symbole, fette Einheiten, Schmuck).
- **0.2.x:** Lua-Studio-Einstellungsdatei je Modell (Format 1).
- **0.1.x:** erste Versionen: Anzeige, Statustexte, Abschaltung mit Grund, Alarme, Ansagen, Flugliste.

---
[← Start](../Home.md) | [Zurück](Fehlerbehebung.md)
