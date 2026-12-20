# Tests von Jet

Alle Aufrufe gelten **aus dem Repo-Ordner** (dem Ordner mit `src/` und `test/`). Lua-Tests laufen mit Lua 5.4 und 5.5 (`lua`),
den Simulator brauchen nur die Abläufe `*.json`. Jeder Lua-Test meldet am Schluss «ERGEBNIS: kein Fehler» und beendet sich mit Exit-Code 0;
bei einem Fehler Exit-Code 1 (bei fehlenden Dateien 2). Es werden keine Dateien im Repo verändert (die Tests arbeiten in temporären Ordnern).

## Lua-Tests (Lua 5.4 oder 5.5, kein Sender, kein Simulator)

| Test | Zweck | Aufruf (Arbeitsordner = Repo) | Braucht |
|---|---|---|---|
| `suche-test.lua` | Sensorzuordnung mit nachgebildeten Ethos-Sensoren (Rangfolge, Physical IDs, Rückfall nach Namen) | `lua test/suche-test.lua src/jet` | nichts weiter |
| `vfr-leiste-test.lua` | VFR-Quelle der Kopfleiste: gefundene Quelle bleibt im Betrieb, ein gelöschter Sensor («---») wird verworfen und neu gesucht | `lua test/vfr-leiste-test.lua` | Lua |
| `empfang-test.lua` | Empfang: VFR vor RX VFR vor RSSI, Merker «die Suche hat RSSI eingetragen», Wechsel auf VFR nur bei «Suchen» (die Hintergrundsuche ersetzt nie eine belegte Quelle), Kopffeld VFR mit aktueller Quelle, automatische Suche bei leeren Pflichtfeldern, gelöschter Telemetriesensor (Quelle meldet «---») leert sein Feld, Telemetrieverlust nie, Schalter und Kanäle nie, Speicherformat 6 (Merker in der Modelldatei) | `lua test/empfang-test.lua` | nichts weiter |
| `geloescht-test.lua` | Echtes Widget mit nachgebildeten Quellen: gelöschter Sensor («---», Wert 0) gilt sofort als kein Wert (kein Alarm, keine Ansage, Höchstwert zurück, keine Falschansage nach Neuanlage), keine Wiederholungs-Ansage im Alarm-Nachlauf, VFR-Sensor ohne Einheit als «%», Werte ausserhalb 0 bis 100 als kein Wert, Kraftstoff-Sprung über eine Stufe sagt den echten Wert (95 → 62 % «62», 74 % bleibt «75»), Turbinen-Pille ohne Telemetrie grau | `lua test/geloescht-test.lua` | nichts weiter |
| `luecken-test.lua` | Kraftstoff von der ECU mit Telemetrie-Lücken (300 s Lauf): Lücken erzeugen keine falschen Werte | `lua test/luecken-test.lua` | nichts weiter |
| `studio-test.lua` | Lua-Studio-Datei laden und prüfen (Angriffs- und Grenzfalldateien aus `test/studio-dateien`, Beispiele in `test/studio`) | `lua test/studio-test.lua` | nichts weiter |
| `titel-test.lua` | Regel «Einheit steht schon im Titel» | `lua test/titel-test.lua` | nichts weiter |
| `format2-test.lua` | Pflichttests Lua-Studio-Format 2 (Tests 1–17) mit dem echten `kern.lua` | `lua test/format2-test.lua` (optional ein Ordner mit Testdateien als Argument oder Umgebungsvariable `JET_FORMAT2_TESTDATEIEN`) | Ordner `test/format2-testdateien` (liegt im Repo, mit `symbole/`) |
| `last-test.lua` | Lasttest: jeder Aufruf des Widgets (paint, wakeup, event, read, write, configure) bleibt unter 10 000 Befehlen, alle Displaygrössen, hell/dunkel, schlimmster Fall. Dauert einige Minuten | `lua test/last-test.lua` (optional Ordner und Studio-Datei als Argumente) | Ordner `test/format2-testdateien` |
| `update-test.lua` | Update von einer früheren Version: Einstellungen, Zähler und Läufe der alten Datei bleiben, Widget-Speicher (Reihenfolge der Quellen) wird gelesen, vor dem Schreiben der Datei im alten Format, danach im Format 6 neu geschrieben (nur Sensoren; Kanäle, Schalter mit Schalterstellung SF oben = member 15, Studio-Wahl und Merker in der Modelldatei) und wieder gelesen; Rückweg (Vorversion liest Format 6: kein Fehler, Zahlen bleiben, Quellen leer); Vorrang des alten Speichers vor veralteten `q_`-Zeilen; Fehlgriffe und kaputte Zeilen geben leere Felder | `lua test/update-test.lua [v0.12.1 \| v0.12.0 \| 216aa40]` (ohne Angabe: `v0.12.1`; prüft zusätzlich `82a7065` (= main, Format 4) und den Stand vor Format 6 (`4f8d543`, Format 5, änderbar mit der Umgebungsvariable `JET_STAND_VOR6`)) | **vollen Git-Clone mit Tags** (der Test liest die alte `felder.lua` mit `git show <Tag>:src/jet/felder.lua`); `git` im Pfad. Ein flacher Clone oder ein ZIP des Repos genügt nicht |
| `speicher-test.lua` | Speicherformat 6 mit dem echten Widget: Update von `82a7065` (= main, Format 4) und vom Stand vor Format 6 (`4f8d543`, Format 5), Ethos speichert sofort nach dem Lesen (create, read, write ohne wakeup): Widget-Speicher 25 Werte, Kanäle, Schalter, Studio-Wahl und Merker stehen in der Modelldatei, nach Neustart alles gleich; Modelldatei nicht schreibbar: Widget-Speicher bleibt im alten Format mit allem (Update-Absicherung); alter Widget-Speicher gilt vor den `q_`-Zeilen der Datei; nach dem ersten Dateischreiben im neuen Aufbau genau einmal `model.dirty` (write- und wakeup-Weg) | `lua test/speicher-test.lua` | Git-Clone (liest die alten `felder.lua` mit `git show`) |

Der Ordner `test/format2-testdateien` enthält die Studio-Dateien `p*.lua` und `symbole/` des Lua-Studio-Formats 2
(Beschreibung dort in `LIESMICH.md`). `test/studio/symbole` enthält Test-Symbole (Lizenz siehe README).

## Simulator-Abläufe (`test/*.json`, `test/hell/*.json`)

Das sind 88 Abläufe für den offiziellen Ethos-Simulator (Bilder für die Anleitung und Prüfungen im Simulator). Jeder Ablauf baut das Widget
`jet` in ein leeres Modell ein (`"widget"`), setzt den Testhaken in `kern.lua` (`"ersetze"`), tippt, wartet und prüft den Zustand
(`"zustand"`) und speichert Bilder (`"bild"`). Dazu braucht der Treiber die Schritte `widget`, `zustand`, `warte`, `schalter`,
`drehe`, `zeige` und `max`. **Der mitgelieferte Treiber `test/simulator/sim.cjs` kennt diese Schritte nicht** (er kann nur
`tipp`, `wisch`, `halte`, `taste`, `makro`, `bild`, `sichern`, `ende`). Diese Abläufe laufen deshalb nur mit dem Treiber des Autors, der nicht im Repo liegt.
Wer sie selbst braucht, baut den Bildschirm mit dem Widget einmal von Hand in ein Modell, sichert den Stand mit `sichern` und startet `sim.cjs`
mit `"abbild": "<gesicherter Ordner>"`. Die Abläufe dienen dabei als Vorlage für `skripte`, `ersetze`, `dateien` und `makro`.

Mit `test/simulator/sim.cjs` gehen die kleinen Abläufe ohne `widget`/`zustand`, z. B. mit einem gesicherten Stand, in dem das Widget schon im Bildschirm steht:

```
node test/simulator/sim.cjs ablauf.json
```

Braucht Node.js 18 oder neuer und den Ethos-Simulator (Einrichtung und Einzelheiten: `test/simulator/LIESMICH.md`). Telemetrie spielt `test/simulator/telemetrie.lua`
ein, immer zusammen mit RSSI-Rahmen (0xF101), sonst meldet Ethos «keine Telemetrie».

Makros für den Simulator (werden als `"makro"` gestartet, nicht von Hand): `rahmen-makro.lua` (JetCat mit Turbine 2),
`rahmen-makro-xicoy.lua`, `rahmen-makro-absch.lua` (Abschaltung), `rahmen-makro-check.lua` (Telemetrie-Check),
`rahmen-makro-widerspruch.lua` (Rahmen gegen Sensor), `fluss-makro.lua` (Fluss aus ml), `geloeschte-sensoren-makro.lua` und
`telemetrieverlust-makro.lua` (gelöschter Sensor leert das Feld, Telemetrieverlust nicht; Vorgehen in `test/simulator/LIESMICH.md`, Abschnitt «Gelöschte Sensoren»).

**Befund aus der Prüfung 10.12.2026 («KEINE DATEN» mit stehendem Bild):** Das ist kein Fehler von Jet. Legt man im Simulator per Lua
(`model.createSensor`) einen Sensor mit der AppID 0xF101 (RSSI) an, meldet Ethos selbst «Telemetrie nicht aktiv»
(`SYSTEM_EVENT_TELEMETRY_ACTIVE` springt von 100 auf −100), auch wenn weiter RSSI-Rahmen kommen. Jet liest nur dieses Ereignis. Im Simulator also
nur die Rahmen einspielen, keinen RSSI-Sensor anlegen; für Jet-Sensoren genügt die Sensorsuche des Luas.

## Weitere Ordner

| Ordner | Inhalt |
|---|---|
| `test/simulator/` | Treiber `sim.cjs`, `telemetrie.lua`, Grundstand einer leeren X18RS (`grundstand-X18RS/`) |
| `test/format2-testdateien/` | Testdateien Lua-Studio-Format 2 für `format2-test.lua` und `last-test.lua` |
| `test/studio/`, `test/studio-dateien/` | Studio-Dateien für `studio-test.lua` und die Abläufe |
| `test/stand-mit-werten/` | Gesicherter Simulator-Stand mit Werten, Grundstand für Abläufe mit `"grundstand"`. **Nicht im Repo** (`.gitignore`, nur lokal beim Autor); ohne ihn den Grundstand `test/simulator/grundstand-X18RS/` nehmen |
| `test/hell/` | Dieselben Abläufe im hellen Design |

## English (short)

All calls run from the repo folder. The Lua tests need only Lua 5.4 or 5.5: `lua test/<name>.lua` (see the table above for the arguments).
`update-test.lua` needs a **full git clone with tags** (it reads the old `felder.lua` with `git show v0.12.1:src/jet/felder.lua`). `speicher-test.lua` (storage format 6 with the real widget) also needs a git clone.
`format2-test.lua` and `last-test.lua` use the test files in `test/format2-testdateien` and need nothing else. The 88 simulator runs
(`test/*.json`, `test/hell/*.json`) use driver steps (`widget`, `zustand`, ...) that the bundled `test/simulator/sim.cjs` does not know;
they run only with the author's driver, which is not in the repo, and serve as templates for `sim.cjs` (needs Node.js 18+ and the Ethos simulator).
