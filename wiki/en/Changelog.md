🇬🇧 English · [🇩🇪 Deutsch](../de/Versionen.md)

# Changelog

The full list is in [CHANGELOG.md](../../CHANGELOG.md) (English from 0.4.0, older entries German). Releases: [GitHub Releases](https://github.com/Raffi1202/jet-lua/releases).

- **0.13.0**: one line for all Luas (linie.lua): tiles in the 4-column grid, rings in two fixed sizes, stripes/bars in the state colour; four pages 1 display, 2 Power (new, batteries with cells, signal per receiver with 900 MHz), 3 Runs (values after the line, finished run selected), 4 Turbines; tap the page counter; turbine pill OFF green outline, START orange outline, RUNNING accent filled, SHUTDOWN red outline; new sensor lines cells ECU battery, cells receiver battery, signal 900 MHz, signal 2 900 MHz; storage format 6: the widget storage holds only the sensors; channels, switches, Studio layout choice and signal flags are in the model file (going back to an older version empties sensors, channels, switches and the layout choice). If a model is copied in Ethos, the sensors come along, numbers, channels and switches do not (the model file belongs to the original). Menu with group «Warnings» and «Fields and scales». Also: fuel announcement says the real value when the value jumps past a step; turbine pill grey without telemetry; telemetry check (STATUS › SHOW SENSORS) and CREATE SENSORS for Xicoy/JetCat sensors that Ethos does not discover, see [Show and create sensors](Sensors.md); Xicoy from any Physical ID; current 0x0200 only from the turbine ID 0x1B; signal shown as «VFR 97 %» or «RSSI 80 dB» everywhere; flag for RSSI entered by the search (storage format 4): at setup and at «Search» VFR instead of RSSI, in operation the source never changes; a deleted telemetry sensor empties its field (and counts as «no value» at once: no alarm, no announcement); no repeat announcement during the 3 s run-on after an alarm ends; a VFR sensor (AppID 0xF010/0xF011) is always shown in %, values outside 0 to 100 as a dash; header field VFR keeps the source it found (only a deleted sensor is replaced); automatic search repeats while RPM or EGT are empty; units for Speed and Fuel flow in the compact view; installation from source, reception rule and FAQ in the docs.
- **0.12.1**: fuel estimate from pump removed again, fuel only from the ECU as in 0.11.0 (settings «Fuel factor pump» and «Tank full at» removed, all others kept); fuel flow from ml steadier with coarse steps, a dash instead of 0 without change; alarms for RSSI 2 and receiver battery 2 documented.
- **0.12.0**: fuel from the pump for ECUs without fuel telemetry (pump × factor, menu Turbine › Fuel factor pump, switch «Tank full at», remaining fuel kept after switching off); fuel flow from the change of fuel ml when the ECU sends none; second receiver (RSSI 2, receiver battery 2) as sources, fields and limits. Settings from 0.11.0 are kept.
- **0.11.0**: selectable header bar (menu Display › Header pill 1–3, field 1–3): pills state, turbine status, switch 1/2; fields VFR, RSSI, LQ, receiver battery, radio battery, signal bars, run time, clock, model name, run number. Default: state · turbine status | VFR · signal bars · radio battery. Jet finds the VFR sensor itself. Settings and runs are kept.
- **0.10.0**: header as in Glider: status bar with pills (state, turbine, own switches), on the right model, run time, signal, radio battery and page counter; warning and alarm in their own message row with the reason. Loading and saving in small steps, safe saving (settings and runs are kept).
- **0.9.0**: uniform look of all Luas with the Ethos 26.2 colours, no blue any more (accent colour), «Max»/«Min» labels, space between value and unit, reason of warning/alarm in the header, menu reordered (settings stay).
- **0.8.2**: sensor search finds the altitude of the RB-35S (AppID 0x0F30).
- **0.8.1**: light theme: text on a blue or red pill is white (e.g. START).
- **0.8.0**: light / dark theme like the radio, setting «Theme» (Like radio / Light / Dark).
- **0.7.1**: setting «Reverse throttle» for throttle reverse (full throttle = stick back).
- **0.7.0**: one layout for all models (`Standard.jet.lua`).
- **0.6.1**: leftover symbol code removed, common reference file.
- **0.6.0**: symbols removed completely (less memory and processing time).
- **0.5.6**: symbols as high as the title text, menu line «Show symbols».
- **0.5.5**: shortened slots above RUNS no longer overlap the row above.
- **0.5.4**: common rule for «unit already in the title».
- **0.5.3**: slots moved below the header, unit in the title only as a whole word.
- **0.5.2**: slot header without large bold unit, title as high as the symbol, RUNS button covers no slot.
- **0.5.1**: one-off adapt hint without «!», ZIP for sharing named `-share`.
- **0.5.0**: Studio layout always found: 3 search places, choose any file in the menu «Studio layout», views scaled to any window size, hint line with the reason.
- **0.4.0**: «Alarm also with turbine off» per value, warning for contradicting sources, memory freed after a model change, a Studio entry without a limit stage gives the factory limit.
- **0.3.1 / 0.3.0:** Lua-Studio format 2 (symbols, bold units, decorations).
- **0.2.x:** Lua-Studio settings file per model (format 1).
- **0.1.x:** first versions: display, status texts, shutdown with reason, alarms, announcements, flight list.

---
[← Home](../Home.md) | [Previous](Troubleshooting.md)
