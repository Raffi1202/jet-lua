# Jet – Anzeige für Turbinen (FrSky Ethos)

[English](README.md) · **Deutsch** · Dokumentation: [Wiki (Deutsch)](wiki/de/Installation.md) · [Wiki (English)](wiki/en/Installation.md)

Dieses Projekt ist Open Source und kostenlos. Wenn es dir gefällt, kannst du es mit einer Spende unterstützen:

<a href="https://paypal.me/RaphaelHunziker"><img src=".github/paypal-spenden.png" alt="Spenden mit PayPal" width="200"></a>

> **Am PC einrichten mit [Lua-Studio](https://github.com/Raffi1202/lua-studio)**: Bildschirm einteilen, Werte und Alarme wählen, auf die Funke übertragen.

Ethos-Widget für Jets mit Turbine auf FrSky-Sendern mit Farbdisplay. Es zeigt auf einem Bildschirm Drehzahl,
Abgastemperatur (EGT), Kraftstoff, ECU-Akku und den Zustand der Turbinensteuerung (ECU) als Text. Dazu kommen
Warnungen und Alarme mit Sprachansagen sowie eine Liste der Turbinenläufe. Anzeige, Menü und Ansagen gibt es auf
Deutsch und Englisch.

![Jet auf 800 × 480, dunkles Design (Ethos-Simulator)](docs/bilder-simulator/Jet%20-%20Sim%20800x480%2004%20Normal.png)

![Jet auf 800 × 480, helles Design (Ethos-Simulator)](docs/bilder-simulator/Jet%20-%20Sim%20hell%20800x480%2004%20Normal.png)

![Jet mit Alarm bei EGT und Kraftstoff (Ethos-Simulator)](docs/bilder-simulator/Jet%20-%20Sim%20800x480%2006%20Alarm.png)

- **Mehrere Hersteller:** JetCat mit eigenem Telemetrieadapter (auch 2–4 Turbinen), Xicoy mit TeleX, SportECU
  (ProJET Hornet III u. a.) und der VSpeak-Converter für Kingtech, Swiwin, PBS, evoJet, Hornet/Behotec, Jakadofsky
  und JetCat. Der Hersteller wird an den Sensoren erkannt oder im Menü gewählt. Alle anderen: Sensoren von Hand.
- **Vier Tachos:** Drehzahl, EGT, Kraftstoff % und ECU-Akku. **STATUS** als Text in der Farbe des Zustands
  (läuft grün, Start weiss, aus grau, Fehler rot). Turbinen-Pille: AUS grüner Rand, START oranger Rand,
  LÄUFT gefüllt in der Akzentfarbe, ABSCHALTUNG roter Rand. **Sechs Felder** frei belegbar (Fluss, Pumpe, Schub, Höhe, Speed,
  Empfang, Gas % …).
- **Vier Seiten (neu in 0.13.0):** 1 Anzeige, 2 Elektrik (ECU-Akku, Empfängerakkus mit Zellen, Empfang je Empfänger
  mit 2,4 GHz und 900 MHz), 3 Läufe, 4 Turbinen (nur bei 2–4 Turbinen). Blättern per Wischen, Seitenzähler antippen
  oder Drehrad. Gleiche Linie wie alle unsere Luas (Raster, Kacheln, Ringe, Farben).
- **Vollbild oder kompakt:** Im Layout mit Ethos-Kopf- und Fussleiste zeigt Jet von selbst eine Kompaktansicht mit
  vier Tachos und acht Feldern.
- **Kraftstoff:** % von der ECU oder aus ml und Tankgrösse (Rest oder verbraucht). Ansagen bei 75, 50, 30, 10 und 5 %,
  «Kraftstoff Reserve» unter 20 %.
- **Fluss (neu in 0.12.0):** Sendet die ECU keinen Fluss, rechnet Jet die ml/min aus der Änderung der Kraftstoff-ml.
- **Zweiter Empfänger (neu in 0.12.0):** RSSI 2 und Empfängerakku 2 als Quellen und Felder, mit Grenzwerten.
- **Abschaltung ohne SF↑ oder mit Fehlercode der ECU:** «Turbine aus» mit Grund («Flammabriss», «Kraftstoff leer», «Akku tief» …).
- **Läufe:** Laufzeit statt Flugzeit, Läufe unter 30 s (Fehlstart) zählen nicht. Die letzten 20 Läufe, einzeln löschbar.
- **Sensoren** werden beim ersten Start automatisch zugewiesen. Die Werte von JetCat (0x5000–0x53FF), Xicoy und
  SportECU, für die Ethos keine Sensoren anlegt, liest Jet selbst aus der Telemetrie.
- **Lua-Studio (neu in 0.2.0):** Eine Einstellungsdatei je Modell aus dem PC-Programm Lua-Studio belegt die Plätze
  frei (Zahl, Ring, Balken, Verlauf oder Status, eigene Farben; ab 0.3.0 Format 2, Symbole ab 0.6.0 entfernt; früher Symbole wie Turbine,
  Tank, Pumpe, fetter Einheit und Schmuck) und setzt Einstellungen und Grenzwerte. Die
  Sicherheitslogik bleibt fest: Abschaltung mit Grund auch bei SF «aus», Grenzwert-Alarme auch bei SF «aus» (ab 0.4.0
  je Wert abwählbar: «Alarm auch bei Turbine aus»). Ohne
  diese Datei läuft alles wie bisher.

> Der Verlauf der Versionen steht im Wiki unter «Versionen».

Stabile Version. Lizenz: GPL-3.0, siehe unten.

## Schnellstart in 5 Schritten

1. `Jet-0.13.0.zip` aus dem neusten **Release** herunterladen (rechts auf der Repo-Seite unter «Releases»).
2. Sender per USB anschliessen, am Sender **Ethos Suite** wählen, am Computer die **FrSky Suite** öffnen.
3. Suite › **Lua-Bibliothek** › **Von lokaler ZIP installieren** › die ZIP wählen. Danach den Sender neu starten.
4. Modell › Bildschirme › **+** › Layout **Vollbild** (oder mit Leisten) › ins Feld tippen › Widget **Jet**.
5. Modell und Turbine einschalten: Jet sucht die Sensoren selbst. Danach im Widget-Menü unter **Turbine** die
   **Tankgrösse** und den **ECU-Akku** einstellen. Die Werte von JetCat, Xicoy und SportECU, für die Ethos keine
   Sensoren anlegt, liest Jet selbst aus der Telemetrie.

Ohne Suite geht es auch per USB-Speicher bzw. SD-Karte (Anleitung Kapitel 2).

**Installation aus dem Quellcode** (statt der ZIP): Den Ordner `src/jet` auf die SD-Karte nach `scripts/jet` kopieren, den Sender neu starten
und das Widget **Jet** wählen (Modell › Bildschirme › **+** › Layout › ins Feld tippen › Widget **Jet**).

**Empfang.** Die Suche nimmt zuerst VFR (0xF010), dann RX VFR (0xF011), sonst RSSI. Die Anzeige ist VFR in %, ohne VFR der RSSI in dB
(z. B. «VFR 97 %», «RSSI 80 dB»). Beim Einrichten und bei «Suchen» nimmt Jet VFR statt eines von der Suche gesetzten RSSI; im Betrieb wechselt die Quelle nie
(die Hintergrundsuche füllt nur leere Felder). Eine im Menü von Hand gewählte Quelle bleibt. Löschst du einen Telemetriesensor im Modell, leert Jet
dieses Feld (Strich); «Suchen» drücken, dann füllt die Suche es wieder. Ein Telemetrieverlust im Flug leert nie ein Feld.

## Anleitung

| Was | Datei |
|---|---|
| Anleitung zum Ausdrucken | [`docs/Jet - Anleitung.pdf`](docs/Jet%20-%20Anleitung.pdf) (HTML-Fassung in `docs/anleitung/`) |
| Manual (English) | [`docs/Jet - Manual.pdf`](docs/Jet%20-%20Manual.pdf) |
| Fehler melden, Wünsche | GitHub › Issues › New issue (Vorlagen «Fehler / Bug» und «Wunsch / Idee») |
| Versionen | [`CHANGELOG.md`](CHANGELOG.md) |
| Texte der Sprachansagen | [`docs/Sprachansagen.md`](docs/Sprachansagen.md) |

## Sender

| Display | Sender |
|---|---|
| 800 × 480, Berührung | X20, X20S, X20HD, X20 Pro, X20R, X20RS, X18R, X18RS |
| 640 × 360, ohne Berührung | Twin X14, X14S |
| 480 × 320, Berührung | X18, X18S, X18SE, Twin X Lite, Twin X Lite S |
| 480 × 272, ohne Berührung | X10, X10S, X10 Express, X12S (mit Ethos) |

**Bekannte Grenzen:**
- Wie Ethos die Drehzahl 0x0500 anzeigt (JetCat sendet «× 100», SportECU «× 10»). Stimmt die Zahl nicht, im Menü
  **Hersteller › Drehzahl mal** anpassen.
- Die deutschen Statustexte sind eigene Übersetzungen der Hersteller-Kürzel.
- Wird ein Modell in Ethos kopiert, kommen die Sensoren mit, Zahlen, Kanäle und Schalter nicht (die Modelldatei gehört zum Original).
- Lua-Speicher rund 170 KB, mit Studio-Datei rund 100–115 KB mehr. Nach dem Wechsel auf ein Modell ohne Jet bleiben
  rund 5 KB (auch mit Studio-Datei und Symbolen). Mit vielen anderen
  Lua-Widgets auf dem Sender kann er knapp werden.

**Hinweis:** Bei den ersten Läufen auf die GSU bzw. die Anzeige der ECU achten; die Alarme von Jet ersetzen sie nicht.

## Wo liegt was

| Inhalt | Ort |
|---|---|
| Skript, 1:1 so wie es auf den Sender kommt | `src/jet/` |
| Anleitung (PDF, Quelle als HTML) | `docs/`, `docs/anleitung/` |
| Bilder aus dem Ethos-Simulator | `docs/bilder-simulator/` |
| Tests und Abläufe für den Simulator (Beschreibung: `test/LIESMICH.md`) | `test/` |
| Beschreibung für das Lua-Studio (Werte, Darstellungen, Einstellungen, Standardansicht, Vorlagen; Formate 1 und 2) | `studio/beschreibung.json` |
| Release-ZIP (nicht im Repo, als Download im GitHub-Release) | `dist/` |

## Tests

Lua-Tests und Simulator-Abläufe: Was jeder Test macht, wie man ihn aufruft und was er braucht, steht in [`test/LIESMICH.md`](test/LIESMICH.md) (Deutsch, am Ende ein kurzer englischer Absatz).

## Weitere Projekte

| Projekt | Wozu |
|---|---|
| [Electric](https://github.com/Raffi1202/electric-lua) | Ethos-Widget für Elektromodelle |
| [Heli](https://github.com/Raffi1202/heli-lua) | Ethos-Widget für Helis mit Telemetrie (jedes Flybarless-System) |
| [Glider](https://github.com/Raffi1202/glider-lua) | Ethos-Widget für Segler (Vario, Thermik) |
| [Gas Engine ECU / Carb](https://github.com/Raffi1202/gas-engine-lua) | Ethos-Widgets für Verbrennungsmotoren |
| [Lua-Studio](https://github.com/Raffi1202/lua-studio) | PC-Programm zum Einrichten der Widgets (Mac/Windows) |

## Lizenz

GPL-3.0, siehe [LICENSE](LICENSE). Das Modul `src/jet/studio_symbole.lua` stammt aus Lua-Studio (gleicher Autor, gleiche
Lizenz; seit 0.6.0 zeichnet es nur noch Schmuck, keine Symbole). Die Test-Symbole in `test/studio/symbole/` (nur noch zur Prüfung, dass ältere Dateien laden) beruhen teils auf Tabler Icons (MIT, © Paweł Kuna), Lizenztext dort.
