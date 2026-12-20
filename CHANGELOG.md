# Jet changelog

The version number is in `src/jet/main.lua` (`local VERSION`). It is the same in the manual, in the Suite package and
here. The top section appears as release note in the FrSky Suite. From 0.4.0 on the changelog is in English;
**older entries in German**.

## 0.13.0 (2026-12-20)

- One line for all Lua scripts (new shared drawing module `linie.lua`): same grid, tiles, gauges, bars, buttons and
  colours in full screen and compact view. The tiles below the gauges sit in the same 4-column grid as the gauges
  (STATUS 192 px wide instead of 232), gauges have two fixed ring sizes, tiles have a bar on the left (state colour
  for monitored values, otherwise accent), one space before units.
- Four pages: 1 main display, 2 «Power» (new), 3 «Runs» (was page 3, or 2 with one turbine), 4 «Turbines» (was page 2,
  only with 2–4 turbines). Page 2 shows ECU battery, receiver battery and receiver battery 2 (one bar per cell with a
  cell sensor, otherwise the battery as a bar; Δ and MIN) and the signal per receiver (VFR or RSSI, 2.4 GHz and
  900 MHz); only what has a sensor. Also in the compact view.
- Runs page: values of the selected run on the left (Duration, Used, Turbines, End, Max. EGT, Max. RPM, Max.
  altitude, Max. speed, Min. ECU batt, Fuel at end; values without a sensor are left out), list on the right with
  the current run in an accent border; title «RUN n - RUNNING» while it runs. After a run the finished run is selected.
- Page counter «1/4» can be tapped (next page). Rotary encoder: 1 → 2 → 3, on page 3 it selects the run (before the
  first run back to page 2, after the last to page 4 if there is one).
- Turbine pill like the drive pill of the other Luas: OFF green outline, START orange outline, RUNNING filled in the
  accent colour, SHUTDOWN red outline. Without telemetry the text stays and the pill turns grey; SHUTDOWN stays red.
- New optional sensor lines for page 2: «Cells ECU battery», «Cells receiver battery», «Signal 900 MHz», «Signal 2
  900 MHz» (chosen by hand).
- **Storage (same layout in all Luas):** the widget storage of Ethos holds only the format number, the telemetry sensors
  and an end mark (storage format 6, 25 values instead of 30 in the last published version, limit about 51). Channels and switches (Turbine off at,
  Announce at, Switch 1, Switch 2, Throttle channel), the «Studio layout» choice and the signal markers moved to the
  model file `daten/<model>.txt` (`q_<field>=<category>,<member>,<options>`; a telemetry sensor chosen there by name).
  Update from 0.12.1 and from the earlier 0.13.0 state keeps all settings, sensors, channels, switches, counters and
  runs. The widget storage keeps the old format with everything until the model file has been written successfully in
  the new layout; only then does it switch to format 6 and asks Ethos once to save the model.
- **Going back to an older version:** it does not know storage format 6. Nothing crashes, numbers, runs and counters
  stay, but all sensors, channels, switches and the Studio layout choice are empty: search the sensors again and choose
  channels, switches and the layout again.
- **Known drawback:** If a model is copied in Ethos, the sensors come along, numbers, channels and switches do not (the model file belongs to the original).
- Menu: new group «Warnings» (announce alarms, announce warnings too, repeat alarm, tone, vibration; before in
  «Announcements»), «Fields» is now «Fields and scales», line «Find sensors automatically» with the button «Search
  (empty only)». No setting was removed; Lua-Studio may set the same settings as before.
- Studio view: values of the Studio places are calculated in the wakeup (8 places per call), paint only draws.
- Small windows: in the compact view below 700 px the MAX line of the small tiles is left out, on page 2 the battery
  value is smaller next to the title, on the Runs page short labels at 480 px width («Abschalt.» / short shutdown
  reason, «6 run»), short buttons in the status window. Title of the current run «LAUF n - LÄUFT» (the radio font has
  no middle dot).
- **Fuel steps:** if the fuel value jumps past a step (more than 5 % below it, e.g. 85 → 62 %), Jet says the real value («Fuel 62 %») instead of the step («75 %»); with steady consumption it still says the step.
- **Turbine pill without telemetry:** while «NO DATA» is shown, the turbine pill (status bar and header bar) is grey; its text keeps the last state (was e.g. «RUNNING» in green); «SHUTDOWN» stays red.
- Telemetry check: tap the STATUS field › **SHOW SENSORS**. The window lists every value Jet shows with its source and every frame that arrives from the ECU (used, other ID, unused, implausible). See wiki «Show and create sensors».
- **CREATE SENSORS** (status window): creates the Xicoy (0x4400–0x4406) and JetCat (0x5000–0x5010) sensors that Ethos discovery does not find, as DIY sensors on the internal RF module, only for values that arrive repeatedly with plausible values and for one turbine make; Jet writes the values into them itself and assigns them to its fields at once. Tapping again creates nothing twice. (This replaces the «Create sensors» removed in 0.1.2, whose sensors stayed empty on the radio.)
- Xicoy values are accepted from any Physical ID (telemetry adapter 0x1B, HubPro direct 0x0B).
- Search: current 0x0200 is only taken from the turbine ID 0x1B (an electric motor's ESC current was taken as ECU current).
- Signal (reception): VFR is shown as «VFR 97 %» (tile, compact view, header bar, announcements in %); without VFR the RSSI as «RSSI 80 dB» (also in the header bar). The tile title stays «Signal»/«Link». Alarms and limits apply to the shown value (% with VFR).
- If the search entered RSSI (no VFR sensor yet) Jet remembers that (stored; new flag per signal field, storage format 4). After updating from 0.12.1 or older, an RSSI in the field Signal counts as entered by the search, so «Search» takes VFR once a VFR sensor exists. At first setup and at «Search» Jet takes VFR instead of such an RSSI; in operation the source never changes: the background search (also the periodic one) only fills empty fields and never replaces an assigned source. A source chosen by hand in the menu is never replaced.
- Deleted telemetry sensor: Jet checks one telemetry field per second; if its source reports name «---» and no AppID (sensor deleted in Ethos), the field is emptied and saved (display a dash, menu «---»), the flag is cleared and the search may fill it again. Switches, sticks and channels are never touched; losing telemetry in flight never empties a field (the name stays).
- Deleted telemetry sensor, immediately: a source that reports name «---» with value 0 now counts as «no value» at once (like a missing sensor): no alarm, no announcement, no «Turbine off» until the throttled check has emptied the field. Emptying a field also resets its maximum/minimum, and a new fuel sensor adopts its fuel steps silently (no false «Fuel 5 %» after re-creating the sensor).
- Alarm run-on: after the cause is gone, the display holds the message for 3 s, but no repeat announcement, tone or haptic comes any more in that time.
- An alarm that is still waiting for its first announcement (another announcement was just playing) is no longer announced, and a tone-only alarm (no announcement file) no longer beeps or vibrates, if its cause has gone in the meantime (e.g. sensor deleted).
- When «Search» replaces an RSSI set by Jet with VFR, the old RSSI minimum (dB) is cleared, so the tile does not show «VFR 97 %» with «MIN 80».
- Signal: a receiver sensor with AppID 0xF010/0xF011 is shown as «VFR … %» even if the sensor has no unit %; values outside 0–100 % are a dash in the header bar and in the field (never «-1 %» or dBm).
- Header field VFR: once found, the VFR source stays (it never switches during operation). Only if the sensor is deleted in Ethos (name «---») is the field cleared and the search started again.
- Automatic search: after the first start it keeps searching (every 10 s) while RPM or EGT are empty and telemetry is present; before it ran only once.
- Compact view: Speed and Fuel flow show their units (km/h, ml/min).
- Menu «Check assignment»: note that the result of «Search» appears after the menu is closed.
- Tests: simulator kit in `test/simulator/`, Lua-Studio test files in `test/format2-testdateien/`, `test/LIESMICH.md` describes every test; new `test/empfang-test.lua`; update test runs from v0.12.1.
- Docs: installation from the source code, reception rule, current menu names («Signal (VFR)»), FAQ for dead sources after «Delete all sensors».
- Widget menu «Studio layout»: the first entry is now just «automatic» (or «automatic (default)» when `Standard.<lua>.lua` applies), without «(model name)». In Lua-Studio a layout gets any name and is chosen here once per model.
- Free Studio places with a bar view (bar wide / bar small) now have the frame like the preset bars: the grey track is the frame, the fill sits 2 px inside (before, the fill was as big as the track, so there was no frame).
- Deutsch: Frei gesetzte Studio-Felder mit Balken (Balken breit / klein) haben jetzt den Rahmen wie die Preset-Balken: die graue Spur ist der Rahmen, die Füllung sitzt 2 px innen (vorher war die Füllung so gross wie die Spur, also ohne Rahmen).
- Saving: if writing the model file fails when Ethos saves, the Lua tries again in wakeup (like DLG).
- Deutsch: Speichern: schlägt das Schreiben der Modelldatei beim Speichern durch Ethos fehl, versucht das Lua es im wakeup nochmals (wie DLG).

## 0.12.1 (2026-12-05)

- Fuel estimate from pump removed again; fuel now only from the ECU as in 0.11.0. The settings «Fuel factor pump» and «Tank full at» are gone; other settings are kept on update.
- Fuel flow from fuel ml: calculated from the time between two changes of the value (at least 2 s apart, implausible jumps ignored), so it stays steady when the ECU sends fuel in coarse steps (e.g. whole %). If the value does not change for a while, the field shows a dash instead of 0.
- Second receiver (RSSI 2, receiver battery 2): alarms documented in the manual and wiki.

## 0.12.0 (2026-12-05)

- Fuel from the pump for ECUs without fuel telemetry (e.g. Kingtech without fuel sensor, Swiwin, SportECU without fuel value, manual): fuel used = pump value × factor. New setting Turbine › «Fuel factor pump» (ml/min per pump unit, default 100.0, 0 = off) to calibrate. Active only when no fuel ml or fuel % source is assigned and the ECU sends no fuel value; as soon as the ECU delivers fuel, its value applies.
- New switch Switches › «Tank full at»: sets the calculated fuel back to the tank size. The remaining fuel is kept in the model's data file, so it survives switching off and changing the model. Fuel %, display, fuel announcements and alarms work as before.
- Fuel flow ml/min is calculated from the change of fuel ml when the ECU sends no flow (smoothed, only while the turbine runs). With fuel from the pump the flow is pump value × factor.
- Second receiver: new sources RSSI 2 and receiver battery 2, new fields «Signal 2» and «Receiver battery 2», limits and «Alarm also with turbine off» as for the first receiver (default RSSI 2 warning 45 / alarm 40 dB, receiver battery 2 off).
- Lua-Studio: new values «empfang_2» and «rx_akku_2», new setting «sprit_f».
- Storage format 3 (three new sources). Settings, sensor assignments, counters and runs from 0.11.0 are kept; the new settings start with the default.

## 0.11.0 (2026-11-30)

- Selectable header bar (same in all our Luas, kopf.lua from Glider): up to 3 pills on the left, up to 3 fields on the right, page counter always on the far right. Menu: Display › Header pill 1–3 and Header field 1–3.
- Pills: off, state, turbine status, switch 1, switch 2. Fields: off, VFR, RSSI, LQ, receiver battery, radio battery (symbol), signal bars (symbol), run time, clock, model name, run number.
- Default: state · turbine status | VFR · signal bars · radio battery. Run time and model name are now selectable fields.
- VFR: Jet finds the VFR sensor itself (VFR 0xF010, otherwise RX VFR 0xF011), in steps of 10 sensors (vfr.lua). It is not stored, so the storage format stays unchanged; until the sensor is found, the field shows a dash.
- Storage unchanged: settings, counters and runs from 0.10.0 are kept; the new header settings start with the default.

## 0.10.0 (2026-11-30)

- Header as in Glider (same in all our Luas): status bar with pills on the left (state OK / WARNING / ALARM / NO DATA, turbine OFF / START / RUNNING / SHUTDOWN, own switches: filled when on, grey outline when off), on the right model name, run time, signal bars, radio battery and the page counter with the page name («Turbine 1/3»; page 2 only with more than one turbine).
- Warning and alarm in their own message row below the status bar (orange or red, reason in plain text, e.g. «EGT HOCH») instead of a coloured header. Short hints and Studio file hints appear in the same row instead of at the bottom.
- Compact view: narrow bar as in Glider (run time, pills, signal); warning, alarm and hints replace the pills.
- Loading and saving in small steps (as Glider 0.9.2): runs are read as text and split over the next wakeups, the file is written in steps and saved safely (written as «.neu» first, then renamed). Right after loading, the run list shows «Loading runs …» for about a second.
- The Studio view is prepared in the wakeup before it is first drawn.
- Storage unchanged: settings, counters and runs from 0.9.0 are kept.

## 0.9.0 (2026-11-30)

- Uniform look of all our Luas: colours as in Ethos 26.2 (dark: page 16,16,16, tiles 24,32,41; light: page 238,238,246, tiles 213,214,213).
- No info blue any more: bars, borders, the START pill and the hint band use the accent colour (dark amber, light orange).
- Light theme: green, orange and red text darker for readability. Text on filled areas black (on red in the light theme white).
- Headings such as «Turbine 1», «Lauf 3» and the Max/Min lines in the secondary text colour (grey) instead of yellow.
- «Höchst»/«Tiefst» renamed to «Max»/«Min» everywhere (tiles «MAX 712 °C», «MIN 7,4 V»; run details «EGT Max», «Drehzahl Max», «Höhe Max», «Speed Max», «ECU-Akku Min»; English «EGT Max», «RPM Max», «Altitude Max», «Speed Max», «ECU batt Min»).
- Value and unit always with a space («712 °C», «7,4 V», «84 m»); RPM as «U/min» (English «rpm»), German from 10 000 with an apostrophe as thousands separator («98'400 U/min»), English without.
- Warning or alarm: the reason in plain text in the orange or red header instead of the model name (e.g. «EGT HOCH», «KRAFTSTOFF TIEF», at a shutdown its reason); the affected tile has a red border.
- Widget menu reordered: Sensors › Manufacturer › Turbine › Limits › Alarm also with turbine off › Switches › Announcements › Fields › Display (language first, then theme). Storage unchanged, no setting is lost.

## 0.8.2 (2026-11-29)

- Sensor search: the altitude of the FrSky RB-35S (AppID 0x0F30, first value) is now found and assigned to «Altitude» (order: JetCat, vario, RB-35S, GPS, D-series). A sensor assigned by hand stays.

## 0.8.1 (2026-11-29)

- Light theme: text on a filled blue or red pill or button is white (e.g. the blue START pill), on green, orange and yellow it stays dark. Dark theme unchanged.

## 0.8.0 (2026-11-29)

- Light and dark theme: Jet follows the radio theme (System › General › Theme: Light / Dark) and switches within about one second. New setting «Theme» (group Display, below «Sprache / Language»): «Like radio» (default), «Light», «Dark». The dark look stays exactly as before.
- Colours by role: main text and markers turn dark on light, text on coloured areas (header at warning/alarm, blue hint) stays white. Light colour table shared by all our Luas.
- Light theme: light colours from a Studio file (e.g. white) are darkened once when the file loads, so they stay readable on white (shared rule of all Luas). A slot with its own background colour keeps its text colours; on a dark own background its title and side text use the dark colours. Dark theme unchanged.
- Stored in the model data file (key `design`, Studio `design`), no change to the widget storage; updating from 0.7.1 keeps all settings, «Theme» is «Like radio».

## 0.7.1 (2026-11-24)

- New setting «Reverse throttle» (group Switches, directly below «Throttle channel», off by default) for pilots who fly throttle reverse (full throttle = stick back). Jet then uses 100 % − channel for «Throttle %» everywhere (display, Studio value `gas_proz`). «Throttle %» from the ECU telemetry stays as the ECU reports it. Jet has no flight detection by throttle (run time follows RPM and status).
- Stored in the model data file (key `gasInv`, Studio `gas_inv`), no change to the widget storage; updating from 0.7.0 keeps all settings, the new setting is off.

## 0.7.0 (2026-11-22)

One layout for all models:
- New file `Standard.jet.lua`, searched in the same three places. Order: choice in the menu «Studio layout», then the file of the model (`<ModelName>.jet.lua`), then `Standard.jet.lua`, otherwise the built-in display.
- Menu «Studio layout»: entry «Default (all models)»; «automatic» shows in brackets what applies (model name or Default).
- Changes on the radio stay per model (`<ModelName>.jet.funke.lua`), also with the default layout.
- Info file: `studioWahl` can be `"standard"`.
- A model named «Standard» uses `Standard.jet.lua` as its own model file.
- No new storage format, update without loss.

## 0.6.1 (2026-11-22)

- Leftover symbol code removed (hint «symbols missing», which could no longer appear).
- Reference `studio_symbole.lua` from Electric 0.8.1 (83f4c74), the same for all widgets; Jet only adds the scaling of decorations for other window sizes.
- README: Lua-Studio line without symbols.

## 0.6.0 (2026-11-22)

Symbols removed completely (decision 2026-11-22: less memory and processing time):
- No symbols in the slot header and no symbol decorations; the menu line «Show symbols» is gone.
- Older Studio files with `symbole`, `symbol`, `symbolPx` or decorations of type «symbol» are read without errors (silently ignored); an old `symbole=` entry in the data file is ignored.
- Reference `studio_symbole.lua` from Electric 0.8.0 (5f53379): only decorations (lines, frames, texts) remain.
- Titles normal size, unit small at the value, «unit in the title» rule unchanged.

## 0.5.6 (2026-11-22)

Symbols as high as the text:
- Titles have the normal title size again, with or without a symbol.
- The slot header takes the largest symbol size up to the title height (12, 16 or 24 px; Lua-Studio 0.10.6 adds 12/16 px files), centred on the title line; without 12/16 px files it stays at 24 px.
- New menu line «Show symbols» (on by default, stored in the model data file, not settable by Studio files).
- Reference `studio_symbole.lua` from Electric 0.7.6 (f755472), including the fix for symbols that disappeared when a 12/16 px file was missing.
- Unit rule and shortening at the RUNS button unchanged.

## 0.5.5 (2026-11-22)

- Slots shortened above the RUNS button no longer overlap the row above after the view was moved below the header (the drawing cache of the old position was copied along).

## 0.5.4 (2026-11-22)

- «Unit already in the title» uses the common rule of all widgets (like Electric 0.7.4): before the unit start, space or bracket, after it end, space, bracket or «%». «Speed km/h» now matches, «Altitude max» does not match «m».

## 0.5.3 (2026-11-22)

- Slots of a matching view that reach into Jet's own header are moved below it once when loading (like Heli).
- «Unit already in the title» only counts as a whole word (no longer as part of another word).

## 0.5.2 (2026-11-22)

Slot header like Electric 0.7.3:
- No large bold unit next to the symbol: «einheitZeigen = fett» is shown like «unit at the value» (small).
- If the title already contains the unit (e.g. «Fuel %»), the unit is left out.
- With a symbol the title is as high as the symbol (at most a third of the slot height).
- The reserved RUNS button in full screen 800×480 never covers a slot: overlapping slots are shortened.

## 0.5.1 (2026-11-22)

- After the 5 s hint «Studio: view … adapted» no orange «!» stays in the header (the hint is one-off).
- The ZIP for sharing is now called `Jet-0.5.1-share.zip`.
- Studio hints («Studio: …») are shown in Jet's own header (instead of the model name; compact: instead of the flight time) and never cover values. The bottom band is gone.
- Curves draw at most 40 lines per paint.
- Test mode only: the info file leaves out the model path.

## 0.5.0 (2026-11-22)

Studio layout is always found (Lua-Studio issue #1):
- **Search places:** the Studio file is searched in `SCRIPTS:/studio/`, `SD:/scripts/studio/` and `RADIO:/scripts/studio/` (in this order, the same place only once). Changes on the radio (`.funke.lua`) and the info file stay in `SCRIPTS:/studio/`.
- **Any file name:** new menu line **«Studio layout»**: «automatic (model name)» or any `*.jet.lua` of the three places. A choice in the menu wins over the model name. Stored at the end of the widget storage (storage FORMAT 2); an update from 0.4.0 keeps all sensors, the choice is «automatic».
- **Any window size:** without an exact view, Jet takes the view with the most similar aspect ratio (tie: larger area) and scales all slots and decoration to the free area below its own header, once when loading. Slots that get too small are shown as a number, or left out and counted. Hint for 5 s: «Studio: view 800x480 adapted».
- **Feedback:** if the default display is shown although a file was found or chosen, a line at the bottom tells why («Studio: file faulty (…)», «Studio: no matching view», «Studio: chosen file missing (…)»).
- **Info file:** new fields at the end: `studioQuelle`, `studioWahl` (`auto`/`menue`), `ansichtGenutzt`, `angepasst`, `hinweis`.
- Unchanged: Studio format 1/2, «no shutdown without aus», `beiMotorAus`, memory release, alarms and announcements.

## 0.4.0 (2026-11-21)

- **«Alarm also with turbine off»** per value (EGT, fuel, ECU battery, receiver battery, RSSI, altitude, speed): new menu group with an «all» switch, on by default. Without the tick, warning and alarm of this value stay silent while «Turbine off at» is off (no tone, no announcement, no vibration, calm top bar; the value itself keeps its colour). When the switch goes back on, a silenced alarm comes at once. ECU error codes and shutdown reasons (e.g. «Flameout») always come. Lua-Studio key `beiMotorAus` per limit (format 2 §3.5, also in format 1, format number unchanged), also for extra limits, never for the status (`immerAlarm`); changes on the radio go into `.funke.lua`. `beschreibung.json` and the info file report `"beiMotorAus": true`.
- **Contradicting sources:** if the assigned sensor clearly differs from the ECU telemetry Jet reads itself (EGT, RPM, ECU battery, fuel), a warning comes after 3 s (orange top bar, hint at the bottom, no tone).
- **Memory freed after a model change:** main.lua holds the core only weakly. In the simulator about 5 KB stay after switching to a model without Jet instead of 145 KB, also with a Studio file and symbols (378 KB while open).
- **Fixed (alarm safety, format v1 §6.5):** a limit entry in a Studio file without an active stage (e.g. only `beiMotorAus = false`, only `ansage = false`, or `warnung = false` and `alarm = false`) switched the monitored alarm off. Now the factory limit applies; completely silent only with `aus = true`.

## 0.3.1 (21.11.2026)

Nur Doku, der Code ist gleich wie 0.3.0 (ausser der Versionsnummer).


## 0.3.0 (21.11.2026)

**Lua-Studio-Format 2** (nach Elektro 0.4.0):

- **Symbole** (z. B. Turbine, Impeller, Tank, Pumpe, Temperatur, Akku, Höhe, Speed, Empfang) als Bildmasken aus
  `scripts/studio/symbole/`, **fette Einheit** und **Schmuck** (Linien, Rahmen); Referenz `studio_symbole.lua`
  wörtlich. Fehlen Symbole, zeigt Jet die Plätze ohne sie und meldet «Studio: n Symbole fehlen».
- Studio-Dateien im Format 1 laden weiter. `studio/beschreibung.json`: Formate [1, 2], Vorlagen «standard» und
  «mit_symbolen» (Vorschlag aus Lua-Studio, mit dem Studio-Code geprüft).
- Listen in der Studio-Datei (Werte, Grenzen, Einstellungen) höchstens 48 Einträge, Prüfung in Stücken zu 8; Kanäle
  werden zusätzlich auf einen gültigen Wert geprüft.
- Unverändert: Abschaltung mit Grund auch bei SF «aus», Alarm ohne Ansage gibt immer einen Ton, höchstens 6 weitere
  Grenzen, Studio-Schritt und Lesen nie im selben Aufruf.

## 0.2.2 (21.11.2026)

Nur Doku, der Code ist gleich wie 0.2.1 (ausser der Versionsnummer).

- Bekannt: Plätze in den reservierten Flächen (Kopfleiste, Knopf LÄUFE unten links) überdeckt Jet; die Testdatei
  `voll.jet.lua` nutzt sie (ihr roter Kopf kommt von einer absichtlich überschrittenen Grenze).
  Lua-Studio sperrt diese Flächen.

## 0.2.1 (20.11.2026)

Korrekturen zur Sensorliste und nach einem Fund des Zufallstests:

- **Sensorliste:** `system.getSources` mit einer Tabelle `{ category = … }` liefert am Sender eine leere Liste. Jet
  holt die Liste jetzt mit der Kategorie als Zahl (Info-Datei, Sensoren der Studio-Datei).
- **Sensoren der Studio-Datei** werden immer in der Sensorliste gesucht (AppID, Teilwert, Physical ID falls angegeben),
  nicht mehr über `getSource` mit AppID (lieferte am Sender ein Objekt ohne Wert).
- **«Turbinenwerte neu zuordnen»** leert keine Felder, wenn die Sensorliste leer ist (wie Elektro 0.3.2).
- **Einstellungen gingen verloren:** Der Zufallstest fand, dass bei seltenen wakeup-Aufrufen Einstellungen nicht
  gespeichert wurden (Studio-Schritt und Lesen im selben bzw. in jedem Aufruf). Studio-Schritt und Lesen laufen
  nie im selben Aufruf; bei seltenen Aufrufen wechseln sie sich ab (gelesen wird dann jeden zweiten Aufruf).

## 0.2.0 (20.11.2026)

- **Kein stummer Alarm (Entscheid User):** Ist die Ansage eines Alarms aus (Menü, Studio-Grenze `ansage = false`) oder
  fehlt seine Sprachdatei, kommt trotzdem immer ein Ton, auch bei «Ton bei Alarm» aus. Still nur mit `aus = true`.
- Alarme ohne Sprachdatei (Studio-Grenzen auf Sensoren und Kanäle) geben Ton und Vibration und halten «Turbine aus»
  mit Grund nicht mehr auf.
- Studio-Datei in kleinen Schritten geladen und angewendet; fehlende Sensoren (Kategorie «keine») gelten als nicht gefunden.
- Höchstens 6 weitere Grenzen (auf Sensoren, Kanäle oder nicht überwachte Werte) je Modell; behalten werden die mit
  den alphabetisch kleinsten Schlüsseln, weitere verwirft Jet mit Hinweis.
- **Einstellungsdatei aus Lua-Studio** (Lua-Studio-Format v1): Jet liest beim Laden des Modells
  `scripts/studio/<Kennung>.jet.lua` (Kennung = Modellname, nur A–Z und Ziffern, Rest `_`), prüft jede Angabe und
  zeigt bei Problemen einen Hinweis (nie ein Absturz). Frei belegbare Plätze mit Darstellungsart (Zahl, Ring, Balken
  waagrecht/senkrecht, Verlauf, Status), eigene Farben, Zusatzzeile MIN/MAX/Ø je Lauf. Standard wie bisher: 4 Tachos
  + Status + 6 Felder im Vollbild (LÄUFE fest unten links), 4 Tachos + Status + 7 Felder inkl. LÄUFE kompakt.
- Einstellungen und Grenzwerte je Modell, Grenzen auch für Sensoren und Kanäle. Fehlt eine Grenze in der Datei, gilt
  die Werkgrenze; nur `aus = true` schaltet sie ab. Passt die Richtung nicht zum Wert, gilt die Werkgrenze mit Hinweis.
- **Sicherheitslogik unverändert:** Abschaltung mit Grund auch bei SF «aus», Kopf rot bis die Turbine wieder läuft,
  Grenzwert-Alarme unabhängig von SF. Die Studio-Datei setzt nur Einstellungen und Grenzen.
- Änderungen im Funken-Menü gehen bei vorhandener Studio-Datei in `…jet.funke.lua`; die Datei von Lua-Studio bleibt
  unverändert. Neue Menüzeile «Studio-Datei: keine / geladen / kaputt / zu neu» mit «Zurück» (Studio-Stand bzw.
  Standard, mit Rückfrage). Info-Datei `…jet.info.json` für Lua-Studio (Modellname, Sender, Fenster, Sensorliste).
- Ohne Studio-Datei bleiben Anzeige, Einstellungen und Alarme wie in 0.1.6.

## 0.1.6 (20.11.2026)

Nur Doku, der Code ist gleich wie 0.1.5 (ausser der Versionsnummer).

- README und Anleitung auf diesen Stand gebracht; Hinweis, dass Ethos nach «Alle Sensoren löschen»
  lange selbst ansagt.

## 0.1.5 (20.11.2026)

Nach Entscheid des Users:

- **Fehlercode auch bei SF «aus»:** Meldet die ECU beim Ausgehen einen Fehlercode (Gruppe rot, z. B. JetCat −10),
  gilt das immer als Abschaltung: «Turbine aus» + Grund, Kopf rot, Pille ABSCHALTUNG, Flugliste «Abschaltung».
  Vorher galt jedes Ausgehen bei SF «aus» als gewollt, ohne Grund und ohne Alarm.
- **Rot bis zum Neustart:** Der rote Kopf bleibt, bis die Turbine wieder startet; SF löscht ihn nicht mehr.
- **Ohne Statussensor:** Für einen Flammabriss über den Drehzahlabfall zählt die SF-Stellung beim Beginn des Abfalls.
  Legt der Pilot SF erst danach um, bleibt es eine Abschaltung mit Alarm.
- Grenzwert-Alarme (EGT, Kraftstoff, Akkus, Empfang) waren und sind unabhängig von SF.
- **Richtigstellung zu 0.1.3/0.1.4:** Der fehlende «Flammabriss» war kein Audio-Problem. SF stand auf «aus»;
  Jet wertete die Abschaltung darum als gewollt. Mit SF «ein» kommen «Turbine aus» und «Flammabriss». Die Warteschlange für mehrteilige Ansagen aus 0.1.4 bleibt.
- Diagnose-Ausgaben im Code (`local DIAG = false`, ab Werk aus).

## 0.1.4 (20.11.2026)

- **Abschaltgrund als eigene Ansage:** Zwei Sprachdateien direkt nacheinander spielen am Sender nur die erste;
  «Flammabriss» fehlte darum auch ohne Ton. Der Grund kommt jetzt als eigene Ansage 1,6 s nach «Turbine aus».
  Fehlt die Grund-Datei, kommt ein Ton (Einstellung «Ton bei Alarm»).
- **Ansageschalter Teil für Teil:** Kraftstoff, Laufzeit und Höhe kommen nacheinander mit 2,8 s Abstand statt in
  einem Aufruf.
- **Mehrere Turbinen:** Gehen mehrere Turbinen kurz nacheinander aus, wird jede angesagt (Abschaltungen mit Grund
  zuerst); vorher überschrieb die letzte die anderen.

## 0.1.3 (20.11.2026)

- **Abschaltgrund wird wieder angesagt:** Nach «Turbine aus» fehlte der Grund (z. B. «Flammabriss»). Der Ton direkt
  nach den Ansagen brach am Sender die zweite, noch wartende Sprachdatei ab. Der Ton kommt jetzt nur noch, wenn keine
  Sprachdatei da ist; die Vibration bleibt.
- **«Turbinenwerte neu zuordnen» nach gelöschten Sensoren:** Nach «Alle Sensoren löschen» und neuer Suche zeigte Jet
  Empfang «0 dB», RX 0,0 V und Alarm (alte Verweise liefern 0). Neu zuordnen bindet jetzt jedes Feld an den Sensor der
  aktuellen Liste (gleiche AppID, Teilwert, Physical ID und Name) und weist Felder ohne Gegenstück neu zu. Quellen
  ausserhalb der Telemetrie bleiben.

## 0.1.2 (20.11.2026)

- **Telemetrie direkt gelesen:** Per Lua angelegte Sensoren bekommen am Sender keine Werte. Jet liest darum die Werte, für die Ethos keine Sensoren anlegt, selbst aus der Telemetrie: JetCat
  0x5000–0x53FF (Status, Soll-Drehzahl, Pumpe, Rest ml, Fluss, Schub, Höhe, Speed, Welle, Strom, Turbine 2–4),
  Xicoy 0x4400–0x4406, SportECU 0x0A10. Ein solcher Wert gilt 5 s, danach wieder der Sensor aus dem Menü.
- Nur Rahmen von der Physical ID des Herstellers (JetCat 0x1B/0x0D/0x14/0x07, Xicoy und SportECU 0x1B) und mit
  glaubhaftem Wert zählen; höchstens 16 Rahmen je Weckruf.
- Negative Statuscodes (32 Bit) werden richtig gelesen.
- Der Hersteller wird auch an der empfangenen Telemetrie erkannt.
- **«Sensoren anlegen» und «Turbinen anlegen bis» entfernt** (die angelegten Sensoren blieben am Sender leer; neu als Knopf CREATE SENSORS im Statusfenster, siehe Unreleased).
- «Turbine läuft» kommt bei mehreren Turbinen nur einmal.

## 0.1.1 (20.11.2026)

- **Sensorsuche:** Bei gleicher AppID auf mehreren Physical IDs gewinnt für Turbinenwerte die Turbinen-ID 0x1B.
  Vorher wurden Drehzahl, EGT, ECU-Akku und Kraftstoff eines anderen Geräts gewählt.
- **Status über 0x0410 (Temp2)** nur noch von 0x1B; bei anderen Geräten ist Temp2 eine Temperatur («Code 35»).
- Bei Turbinenwerten zählt 0x1B vor der Rangfolge: ein Xicoy-Akku 0x4403 auf 0x1B gewinnt gegen eine fremde VFAS,
  der JetCat-Strom 0x5002 gegen einen fremden FAS-Strom.
- **Neuer Menüknopf «Turbinenwerte neu zuordnen»** (mit Rückfrage): ersetzt alle Turbinenwerte, deren Sensor nicht
  auf 0x1B liegt. Dasselbe geschieht nach «Sensoren anlegen».
- **Update von 0.1.0:** Jet ordnet die Turbinenwerte einmal neu zu, und die alten RX-Grenzen 7,4 / 7,0 V werden aus.
- **RX-Akku-Grenzen ab Werk aus** (vorher 7,4 / 7,0 V; Empfänger mit 5 V BEC waren dauernd im Alarm).
- Sensorsuche: Kennung in mehreren Schritten geladen.

## 0.1.0 (20.11.2026)

Erste Version.

- **Hersteller:** JetCat mit eigenem Telemetrieadapter (Slave 1–4), Xicoy mit TeleX, SportECU (Hornet III u. a.),
  VSpeak-Converter für Kingtech, Swiwin, PBS, evoJet, Hornet/Behotec, Jakadofsky und JetCat; übrige «von Hand».
  Der Hersteller wird an den Sensoren erkannt oder im Menü gewählt.
- **Sensoren anlegen:** fehlende JetCat-, Xicoy- und SportECU-Sensoren per Menüknopf mit Rückfrage.
- **Anzeige:** vier Tachos (Drehzahl, EGT, Kraftstoff, ECU-Akku), grosses Feld STATUS, sechs frei belegbare Felder,
  Zahl der Läufe. Kompaktansicht im Ethos-Layout mit Kopf- und Fussleiste (784 × 316, 630 × 258, 472 × 210).
- **Statustexte** der ECU je Hersteller, deutsch und englisch, mit Farbe (läuft, Start, aus, Fehler); Liste der
  letzten 5 Statuswechsel.
- **Warnungen und Alarme:** zwei Schwellen je Wert; Kraftstoff-Ansagen bei 75/50/30/10/5 %, «Kraftstoff Reserve»
  unter 20 %; Abschaltung ohne SF↑ mit Grund («Flammabriss», «Kraftstoff leer» …).
- **Läufe:** Laufzeit statt Flugzeit, Läufe unter 30 s zählen nicht, Flugliste mit einzeln löschbaren Läufen.
- **Mehrere Turbinen** (JetCat Slave 2–4): Seite «Turbinen», Seite 1 zeigt den kritischsten Wert.
