-- Jet: Liste aller Einstellungen (für Menü, Werkwerte und Speicher). Wird nur bei Bedarf geladen und wieder
-- freigegeben. Eine Einstellung steht nur hier: Menü, Prüfung und Speichern richten sich nach dieser Liste.
-- Art: q = Quelle (Sensor, Kanal, Schalter), z = Zahl, b = Ja/Nein, w = Auswahl, t = eigener Text.
-- Jeder Text steht in zwei Sprachen: { "deutsch", "english" }. Ein einfacher Text gilt für beide.
-- q: { name, "q", Text }
-- z: { name, "z", Text, Werkwert, min, max, Kommastellen, Einheit, Schritt }. Zahlen mit Kommastellen sind als ganze
--    Zahl gespeichert (Kommastellen 2: 740 bedeutet 7,40).
-- b: { name, "b", Text, Werkwert }
-- w: { name, "w", Text, Werkwert, { { "Text", 1 }, { "Text", 2 } } }
-- t: { name, "t", Text, Werkwert }  (höchstens 12 Zeichen)
-- Grenzwerte: 0 = aus. Werkwerte nach dem freigegebenen Konzept Fassung 2 (20.11.2026).
local M = {}

-- Inhalte der Tachos und Felder (Nummern bleiben für immer gleich, sie stehen in der Datei)
local INHALT = {
  { { "leer", "empty" }, 0 }, { { "Drehzahl", "RPM" }, 1 }, { "EGT", 2 }, { { "Kraftstoff %", "Fuel %" }, 3 },
  { { "ECU-Akku", "ECU battery" }, 4 }, { "Status", 5 }, { { "Kraftstofffluss", "Fuel flow" }, 6 },
  { { "Pumpe", "Pump" }, 7 }, { { "Schub", "Thrust" }, 8 }, { { "Höhe", "Altitude" }, 9 }, { "Speed", 10 },
  { { "Empfang", "Signal" }, 11 }, { { "Gas %", "Throttle %" }, 12 }, { { "Welle", "Shaft RPM" }, 13 },
  { { "ECU-Strom", "ECU current" }, 14 }, { { "Laufzeit", "Run time" }, 15 }, { { "Kraftstoff ml", "Fuel ml" }, 16 },
  { { "Empfängerakku", "Receiver battery" }, 17 }, { { "Empfang 2", "Signal 2" }, 18 },
  { { "Empfängerakku 2", "Receiver battery 2" }, 19 },
}
M.INHALT = INHALT
-- Kopfleiste (0.11.0): Codes wie in kopf.lua, in allen Luas gleich und nie umnummeriert. Jet hat keine Flugphase und
-- keine Motor-Pille (Codes 2, 3); Code 4 = Turbinenstatus, eigene Pillen 10/11 = Schalter 1/2 der Statusleiste.
-- Feld 7 ist bei Jet die Laufzeit des aktuellen Laufs, Feld 10 die Laufnummer.
local KOPF_P = { { { "aus", "off" }, 0 }, { { "Zustand", "State" }, 1 }, { { "Turbinenstatus", "Turbine status" }, 4 },
  { { "Schalter 1", "Switch 1" }, 10 }, { { "Schalter 2", "Switch 2" }, 11 } }
local KOPF_F = { { { "aus", "off" }, 0 }, { "VFR", 1 }, { "RSSI", 2 }, { "LQ", 3 },
  { { "Empfängerakku", "Receiver battery" }, 4 }, { { "Senderakku", "Radio battery" }, 5 },
  { { "Empfangsbalken", "Signal bars" }, 6 }, { { "Laufzeit", "Run time" }, 7 }, { { "Uhrzeit", "Clock" }, 8 },
  { { "Modellname", "Model name" }, 9 }, { { "Laufnummer", "Run number" }, 10 } }

M.gruppen = {
  { { "Sensoren", "Sensors" }, {
    { "rpm", "q", { "Drehzahl", "RPM" } },
    { "soll", "q", { "Soll-Drehzahl", "Set RPM" } },
    { "egt", "q", "EGT" },
    { "ecu", "q", { "ECU-Akku", "ECU battery" } },
    { "zEcu", "q", { "Zellen ECU-Akku", "Cells ECU battery" } },                   -- Linie: Seite 2 (wahlweise)
    { "pumpe", "q", { "Pumpe", "Pump" } },
    { "status", "q", "Status" },
    { "ml", "q", { "Kraftstoff ml", "Fuel ml" } },
    { "proz", "q", { "Kraftstoff %", "Fuel %" } },
    { "fluss", "q", { "Kraftstofffluss", "Fuel flow" } },
    { "schub", "q", { "Schub", "Thrust" } },
    { "hoehe", "q", { "Höhe", "Altitude" } },
    { "speed", "q", { "Geschwindigkeit", "Speed" } },
    { "welle", "q", { "Wellen-Drehzahl", "Shaft RPM" } },
    { "strom", "q", { "ECU-Strom", "ECU current" } },
    { "gasQ", "q", { "Gas % (Sensor)", "Throttle % (sensor)" } },
    { "rssi", "q", { "Empfang (VFR)", "Signal (VFR)" } },        -- 0.13.3: Suche nimmt VFR, sonst RSSI
    { "r900", "q", { "Empfang 900 MHz", "Signal 900 MHz" } },                       -- Linie: Seite 2 (wahlweise)
    { "rx", "q", { "Empfängerakku", "Receiver battery" } },
    { "zRx", "q", { "Zellen Empfängerakku", "Cells receiver battery" } },           -- Linie: Seite 2 (wahlweise)
    { "rssi2", "q", { "Empfang 2 (VFR)", "Signal 2 (VFR)" } },                                                     -- 0.12.0 zweiter Empfänger
    { "r900b", "q", { "Empfang 2 900 MHz", "Signal 2 900 MHz" } },                  -- Linie: Seite 2 (wahlweise)
    { "rx2", "q", { "Empfängerakku 2", "Receiver battery 2" } },
  } },
  { { "Hersteller", "Manufacturer" }, {
    { "hersteller", "w", { "Hersteller", "Manufacturer" }, 0,
      { { { "automatisch", "automatic" }, 0 }, { "JetCat", 1 }, { "Xicoy", 2 }, { "SportECU", 3 },
        { { "VSpeak-Converter", "VSpeak converter" }, 4 }, { { "von Hand", "manual" }, 5 } } },
    { "vsEcu", "w", { "ECU am VSpeak", "ECU at VSpeak" }, 0,
      { { { "nicht gewählt", "not selected" }, 0 }, { "Kingtech", 1 }, { "Swiwin", 2 }, { "PBS", 3 }, { "evoJet", 4 },
        { { "Hornet/Behotec", "Hornet/Behotec" }, 5 }, { "Jakadofsky", 6 }, { "JetCat", 7 } } },
    { "kraftArt", "w", { "Kraftstoff ml ist", "Fuel ml is" }, 0,
      { { { "nach Hersteller", "by manufacturer" }, 0 }, { { "Rest im Tank", "remaining" }, 1 }, { { "verbraucht", "used" }, 2 } } },
    { "rpmFaktor", "w", { "Drehzahl mal", "RPM times" }, 1, { { "1", 1 }, { "10", 10 }, { "100", 100 } } },
    { "sportHornet", "b", { "SportECU: Hornet-Texte", "SportECU: Hornet texts" }, false },
  } },
  { { "Turbine", "Turbine" }, {
    { "tank", "z", { "Tankgrösse", "Tank size" }, 0, 0, 50000, 0, " ml", 50 },
    { "ecuArt", "w", { "ECU-Akkuart", "ECU battery type" }, 1,
      { { "LiPo", 1 }, { "LiFe", 2 }, { "Li-Ion", 3 }, { "NiMH", 4 } } },
    { "ecuZellen", "z", { "ECU-Akku Zellen", "ECU battery cells" }, 2, 1, 6, 0, " S" },
    { "leerlauf", "z", { "Leerlauf ab", "Idle from" }, 10000, 500, 200000, 0, " U/min", 500 },
    { "flugMin", "z", { "Lauf zählt ab", "Run counts from" }, 30, 0, 600, 0, " s", 5 },
  } },
  { { "Grenzwerte (0 = aus)", "Limits (0 = off)" }, {
    { "egtW", "z", { "EGT Warnung über", "EGT warn above" }, 720, 0, 1200, 0, " °C", 5 },
    { "egtA", "z", { "EGT Alarm über", "EGT alarm above" }, 750, 0, 1200, 0, " °C", 5 },
    { "kraftW", "z", { "Kraftstoff Warnung unter", "Fuel warn below" }, 30, 0, 100, 0, " %" },
    { "kraftA", "z", { "Kraftstoff Alarm unter", "Fuel alarm below" }, 20, 0, 100, 0, " %" },
    { "ecuW", "z", { "ECU-Zelle Warnung unter", "ECU cell warn below" }, 370, 0, 450, 2, " V", 5 },
    { "ecuA", "z", { "ECU-Zelle Alarm unter", "ECU cell alarm below" }, 350, 0, 450, 2, " V", 5 },
    { "rxW", "z", { "RX-Akku Warnung unter", "RX batt warn below" }, 0, 0, 2000, 2, " V", 10 },
    { "rxA", "z", { "RX-Akku Alarm unter", "RX batt alarm below" }, 0, 0, 2000, 2, " V", 10 },
    { "rssiW", "z", { "Empfang Warnung unter", "Signal warning below" }, 45, 0, 120, 0, " % / dB" },
    { "rssiA", "z", { "Empfang Alarm unter", "Signal alarm below" }, 40, 0, 120, 0, " % / dB" },
    { "rx2W", "z", { "RX-Akku 2 Warnung unter", "RX batt 2 warn below" }, 0, 0, 2000, 2, " V", 10 },
    { "rx2A", "z", { "RX-Akku 2 Alarm unter", "RX batt 2 alarm below" }, 0, 0, 2000, 2, " V", 10 },
    { "rssi2W", "z", { "Empfang 2 Warnung unter", "Signal 2 warning below" }, 45, 0, 120, 0, " % / dB" },
    { "rssi2A", "z", { "Empfang 2 Alarm unter", "Signal 2 alarm below" }, 40, 0, 120, 0, " % / dB" },
    { "hoeheW", "z", { "Höhe Warnung über", "Altitude warn above" }, 110, 0, 5000, 0, " m" },
    { "hoeheA", "z", { "Höhe Alarm über", "Altitude alarm above" }, 120, 0, 5000, 0, " m" },
    { "speedW", "z", { "Speed Warnung über", "Speed warn above" }, 0, 0, 1500, 0, " km/h", 10 },
    { "speedA", "z", { "Speed Alarm über", "Speed alarm above" }, 0, 0, 1500, 0, " km/h", 10 },
  } },
  -- Linie (Konzept Abschnitt 6): Ansage, Wiederholung, Ton und Vibration der Alarme als eigene Gruppe nach den
  -- Grenzwerten (vorher in «Ansagen»; Namen und Speicherplätze unverändert)
  { { "Warnungen", "Warnings" }, {
    { "ansage", "b", { "Alarme ansagen", "Announce alarms" }, true },
    { "warnAnsage", "b", { "Warnung auch ansagen", "Announce warnings too" }, false },
    { "wdh", "z", { "Alarm wiederholen alle", "Repeat alarm every" }, 10, 3, 300, 0, " s" },
    { "ton", "b", { "Ton bei Alarm", "Tone on alarm" }, true },
    { "vibration", "b", { "Vibration bei Alarm", "Vibration on alarm" }, false },
  } },
  -- «Alarm auch bei Turbine aus» je überwachtem Wert (Lua-Studio-Format 2 §3.5, Schlüssel beiMotorAus): ohne Haken
  -- schweigt dieser Grenzwert-Alarm, solange der Schalter «Turbine aus» auf aus steht. Fehlercodes und
  -- Abschaltgründe kommen immer. Das Menü setzt oben einen Schalter «alle» davor.
  { { "Alarm auch bei Turbine aus", "Alarm also with turbine off" }, {
    { "egtMA", "b", "EGT", true },
    { "kraftMA", "b", { "Kraftstoff", "Fuel" }, true },
    { "ecuMA", "b", { "ECU-Akku", "ECU battery" }, true },
    { "rxMA", "b", { "Empfängerakku", "Receiver battery" }, true },
    { "rssiMA", "b", { "Empfang", "Signal" }, true },
    { "rx2MA", "b", { "Empfängerakku 2", "Receiver battery 2" }, true },
    { "rssi2MA", "b", { "Empfang 2", "Signal 2" }, true },
    { "hoeheMA", "b", { "Höhe", "Altitude" }, true },
    { "speedMA", "b", "Speed", true },
  } },
  { { "Schalter", "Switches" }, {
    { "swAus", "q", { "Turbine aus bei", "Turbine off at" } },
    { "swAnsage", "q", { "Ansage bei", "Announce at" } },
    { "sw1", "q", { "Schalter 1", "Switch 1" } },
    { "sw1Name", "t", { "Schalter 1 Name", "Switch 1 name" }, "STABI" },
    { "sw2", "q", { "Schalter 2", "Switch 2" } },
    { "sw2Name", "t", { "Schalter 2 Name", "Switch 2 name" }, "FAHRWERK" },
    { "gas", "q", { "Gaskanal", "Throttle channel" } },
    -- 0.7.1: Gas Reverse (Vollgas = Knüppel hinten): Gas % = 100 − Gas % des Kanals (Werk aus)
    { "gasInv", "b", { "Gas umkehren", "Reverse throttle" }, false },
  } },
  { { "Ansagen", "Announcements" }, {
    { "kraftStufen", "b", { "Kraftstoff in Stufen", "Fuel in steps" }, true },
    { "laufAns", "b", { "«Turbine läuft/aus»", "«Turbine running/off»" }, true },
    { "sgKraft", "b", { "Ansage: Kraftstoff", "Announce: fuel" }, true },
    { "sgZeit", "b", { "Ansage: Laufzeit", "Announce: run time" }, true },
    { "sgHoehe", "b", { "Ansage: Höhe", "Announce: altitude" }, false },
  } },
  { { "Felder und Skalen", "Fields and scales" }, {
    { "t1", "w", { "Tacho 1", "Gauge 1" }, 1, INHALT },
    { "t2", "w", { "Tacho 2", "Gauge 2" }, 2, INHALT },
    { "t3", "w", { "Tacho 3", "Gauge 3" }, 3, INHALT },
    { "t4", "w", { "Tacho 4", "Gauge 4" }, 4, INHALT },
    { "f1", "w", { "Feld 1", "Field 1" }, 6, INHALT },
    { "f2", "w", { "Feld 2", "Field 2" }, 7, INHALT },
    { "f3", "w", { "Feld 3", "Field 3" }, 8, INHALT },
    { "f4", "w", { "Feld 4", "Field 4" }, 9, INHALT },
    { "f5", "w", { "Feld 5", "Field 5" }, 10, INHALT },
    { "f6", "w", { "Feld 6", "Field 6" }, 11, INHALT },
    { "maxRpm", "z", { "Tacho Drehzahl bis (0 = auto)", "RPM gauge up to (0 = auto)" }, 0, 0, 300000, 0, "", 1000 },
  } },
  { { "Anzeige", "Display" }, {
    { "sprache", "w", "Sprache / Language", 0,
      { { { "wie der Sender", "as the radio" }, 0 }, { "Deutsch", 1 }, { "English", 2 } } },
    -- 0.8.0: Design wie die Funke (System › Allgemein › Design) oder fest hell / dunkel (Werk: wie Funke)
    { "design", "w", { "Design", "Theme" }, 0,
      { { { "Wie Funke", "Like radio" }, 0 }, { { "Hell", "Light" }, 1 }, { { "Dunkel", "Dark" }, 2 } } },
    -- 0.11.0 Kopfleiste (kopf.lua, Vorlage Glider): links bis 3 Pillen, rechts bis 3 Felder, Seitenzähler immer
    { "kp1", "w", { "Kopfleiste Pille 1", "Header pill 1" }, 1, KOPF_P },
    { "kp2", "w", { "Kopfleiste Pille 2", "Header pill 2" }, 4, KOPF_P },
    { "kp3", "w", { "Kopfleiste Pille 3", "Header pill 3" }, 0, KOPF_P },
    { "kf1", "w", { "Kopfleiste Feld 1", "Header field 1" }, 1, KOPF_F },
    { "kf2", "w", { "Kopfleiste Feld 2", "Header field 2" }, 6, KOPF_F },
    { "kf3", "w", { "Kopfleiste Feld 3", "Header field 3" }, 5, KOPF_F },
  } },
}

-- Werkwerte der ECU-Zellen-Schwellen je Akkuart (Warnung, Alarm in 1/100 V je Zelle) und Bogen leer/voll je Zelle
M.ECU_WERK = { { 370, 350 }, { 310, 300 }, { 340, 320 }, { 115, 110 } }
M.ECU_LEER_VOLL = { { 3.3, 4.2 }, { 2.8, 3.6 }, { 2.8, 4.2 }, { 1.0, 1.4 } }

-- Text in der Sprache sp (1 = Deutsch, 2 = English).
function M.text(t, sp)
  if type(t) == "table" then return t[sp] or t[1] end
  return t
end

-- Eigener Text (Schalternamen): nur Buchstaben, Ziffern, Leerzeichen, Punkt, Bindestrich, Umlaute; höchstens
-- 12 Zeichen. Sonst nil.
function M.eigen(v)
  if type(v) ~= "string" then return nil end
  v = v:gsub("[^%w %.%-\195\164\195\182\195\188\195\132\195\150\195\156]", ""):gsub("^%s+", ""):gsub("%s+$", "")
  if #v > 24 then v = v:sub(1, 24) end
  while #v > 0 and #v > 12 do
    v = v:sub(1, #v - 1)
    while #v > 0 and v:byte(#v) >= 128 and v:byte(#v) < 192 do v = v:sub(1, #v - 1) end   -- kein halbes Zeichen
    if #v > 0 and v:byte(#v) >= 192 then v = v:sub(1, #v - 1) end
  end
  if v == "" then return nil end
  return v
end

-- Platzhalter (0.12.1): Plätze aus 0.12.0, die nicht mehr im Menü stehen. Sie bleiben in M.folge und im Speicher
-- (Quelle Nr. 25 «swTank», Datei-Zeile «spritF»), werden gelesen und geschrieben, aber nirgends benutzt. spritF wird
-- immer als 0 geschrieben: so bleibt die Pumpenrechnung auch nach einer Rückkehr auf 0.12.0 aus.
-- So verschiebt sich beim Update von 0.11.0/0.12.0 nichts, und FORMAT 3 bleibt gültig.
M.platz = {
  { "swTank", "q", { "", "" } },
  { "spritF", "z", { "", "" }, 0, 0, 10000, 1, "", 5 },
}

-- Reihenfolge im Speicher. Ethos speichert Quellen nach Reihenfolge, nicht nach Namen:
-- neue Einstellungen kommen immer ANS ENDE dieser Liste, nie dazwischen. Jede Einstellung aus M.gruppen steht hier.
M.folge = {
  "rpm", "soll", "egt", "ecu", "pumpe", "status", "ml", "proz", "fluss", "schub", "hoehe", "speed", "welle", "strom",
  "gasQ", "rssi", "rx", "swAus", "swAnsage", "sw1", "sw2", "gas",
  "hersteller", "vsEcu", "kraftArt", "rpmFaktor", "sportHornet",
  "tank", "ecuArt", "ecuZellen", "leerlauf", "flugMin",
  "egtW", "egtA", "kraftW", "kraftA", "ecuW", "ecuA", "rxW", "rxA", "rssiW", "rssiA", "hoeheW", "hoeheA", "speedW", "speedA",
  "sw1Name", "sw2Name",
  "ansage", "warnAnsage", "wdh", "kraftStufen", "laufAns", "sgKraft", "sgZeit", "sgHoehe", "ton", "vibration",
  "t1", "t2", "t3", "t4", "f1", "f2", "f3", "f4", "f5", "f6", "maxRpm",
  "sprache",
  "egtMA", "kraftMA", "ecuMA", "rxMA", "rssiMA", "hoeheMA", "speedMA", "gasInv", "design",
  "kp1", "kp2", "kp3", "kf1", "kf2", "kf3",                                         -- 0.11.0 Kopfleiste (nur Datei)
  "rssi2", "rx2", "swTank", "spritF", "rx2W", "rx2A", "rssi2W", "rssi2A", "rx2MA", "rssi2MA",   -- 0.12.0
  "zEcu", "zRx", "r900", "r900b",                                                   -- 0.13.0 Linie (Seite 2)
}

-- Speicherformat der Quellen im Widget-Speicher: Nummer -> Zahl der Quellen in diesem Format.
-- Kommt eine Quelle dazu: ans Ende von M.folge, FORMAT um eins erhöhen und hier eine Zeile anfügen. Alte Formate
-- bleiben stehen, damit ein Update die Zuweisungen behält (Lehre Motoren ECU 1.2.0, 19.11.2026).
-- FORMAT 2 (0.5.0): nach den Quellen folgt die im Menü gewählte Studio-Datei (Pfad, "" = automatisch).
-- FORMAT 3 (0.12.0): drei Quellen mehr (RSSI 2, Empfängerakku 2, Tank voll; Tank voll ab 0.12.1 nur Platzhalter).
-- FORMAT 4 (Unveröffentlicht): nach der Studio-Wahl zwei Merker (Empfang und Empfang 2: 1 = die Suche hat RSSI eingetragen,
-- das Lua wechselt selbst auf VFR, sobald es einen gibt; 0 = nicht). Die Quellen bleiben 25.
-- FORMAT 5 (0.13.0, Linie): vier Quellen mehr für Seite 2 Elektrik (Zellen ECU-Akku, Zellen Empfängerakku,
-- Empfang 900 MHz, Empfang 2 900 MHz). Sonst wie Format 4.
-- FORMAT 6 (0.13.0, Speicher-Aufbau Linie 20.12.2026): im Widget-Speicher nur noch fmt, die 23 Sensorfelder (Reihenfolge
-- wie bisher ohne die Felder in M.DATEI_Q) und ende. Kanäle und Schalter, Studio-Wahl und Merker stehen in der
-- Modelldatei (q_<feld>=<category>,<member>,<options>, Telemetrie-Sensor q_<feld>=n:<Name>; wahl=; m1=, m2=).
-- FORMATE nennt für 1–5 die Zahl aller Quellen (alte Reihenfolge, M.quellen), für 6 die Zahl der Sensoren (M.sensoren).
M.FORMAT = 6
M.FORMATE = { [1] = 22, [2] = 22, [3] = 25, [4] = 25, [5] = 29, [6] = 23 }
-- Kanal- und Schalterfelder: ab FORMAT 6 in der Modelldatei statt im Widget-Speicher
M.DATEI_Q = { swAus = true, swAnsage = true, sw1 = true, sw2 = true, gas = true, swTank = true }
-- Format der Datei daten/<Modell>.txt: 2 ab 0.1.1 (0.1.0 schrieb keine Nummer)
M.DVER = 2

-- Feld zu einem Namen (Verzeichnis einmal aufbauen: Ethos begrenzt die Befehle je Aufruf).
local INDEX = nil
local function index()
  if INDEX == nil then
    INDEX = {}
    for _, g in ipairs(M.gruppen) do
      for _, f in ipairs(g[2]) do INDEX[f[1]] = f end
    end
    for _, f in ipairs(M.platz) do INDEX[f[1]] = f end
  end
  return INDEX
end
function M.feld(name)
  return (INDEX or index())[name]
end

-- Erlaubte Werte einer Auswahl als Menge (einmal je Auswahlliste; Tachos und Felder teilen sich INHALT)
local ERLAUBT = {}
local function erlaubt(liste)
  local e = ERLAUBT[liste]
  if e == nil then
    e = {}
    for _, a in ipairs(liste) do e[a[2]] = true end
    ERLAUBT[liste] = e
  end
  return e
end

-- Darf das Studio diese Einstellung setzen? (Lua-Studio-Format v1, studio/beschreibung.json): keine Quellen, keine
-- Grenzwerte und kein «auch bei Turbine aus» (die kommen über «grenzen»), keine Belegung der Tachos und Felder (die kommt über «ansichten»).
local STUDIO_GRUPPE = nil
function M.studioEinstellung(name)
  if STUDIO_GRUPPE == nil then
    STUDIO_GRUPPE = {}
    for gi, g in ipairs(M.gruppen) do
      local gname = type(g[1]) == "table" and g[1][1] or g[1]
      if gname ~= "Sensoren" and gname:sub(1, 6) ~= "Felder" and gname:sub(1, 10) ~= "Grenzwerte" and gname:sub(1, 5) ~= "Alarm" then
        for _, f in ipairs(g[2]) do
          if f[2] ~= "q" then STUDIO_GRUPPE[f[1]] = true end
        end
      end
    end
  end
  return STUDIO_GRUPPE[name] == true
end

function M.standard()
  local c = {}
  for _, g in ipairs(M.gruppen) do
    for _, f in ipairs(g[2]) do
      if f[2] ~= "q" then c[f[1]] = f[4] end
    end
  end
  for _, f in ipairs(M.platz) do
    if f[2] ~= "q" then c[f[1]] = f[4] end
  end
  return c
end

local function istQuelle(v)
  local t = type(v)
  if not (t == "userdata" or (t == "table" and type(v.value) == "function")) then return false end
  if CATEGORY_NONE then
    local ok, k = pcall(v.category, v)
    if ok and k == CATEGORY_NONE then return false end
  end
  return true
end
M.istQuelle = istQuelle

-- Gespeicherten Wert prüfen; passt er nicht, gilt der Wert ab Werk.
local function pruefe(f, v)
  local art = f[2]
  if art == "q" then
    if istQuelle(v) then return v end
    return nil
  elseif art == "b" then
    if type(v) == "boolean" then return v end
  elseif art == "z" then
    if type(v) == "number" and v == v and v >= f[5] and v <= f[6] then return math.floor(v) end
  elseif art == "t" then
    return M.eigen(v) or f[4]
  elseif art == "w" then
    if type(v) == "number" and erlaubt(f[5])[v] then return v end
  end
  return f[4]
end
M.pruefe = pruefe

local QUELLEN = nil          -- Namen aller Quellen in Speicher-Reihenfolge bis FORMAT 5 (einmal je Laden von felder.lua)
local function quellen()
  if QUELLEN == nil then
    local ix, r, n = INDEX or index(), {}, 0
    for _, name in ipairs(M.folge) do
      local f = ix[name]
      if f and f[2] == "q" then n = n + 1 r[n] = name end
    end
    QUELLEN = r
  end
  return QUELLEN
end
M.quellen = quellen
-- Namen der Sensorfelder im Widget-Speicher ab FORMAT 6 (alle Quellen ohne Kanäle und Schalter, Reihenfolge gleich)
local function sensoren()
  local r, n = {}, 0
  for _, name in ipairs(quellen()) do
    if not M.DATEI_Q[name] then n = n + 1 r[n] = name end
  end
  return r
end
M.sensoren = sensoren

-- Kanal oder Schalter als Text für die Modelldatei: «category,member,options», ein Telemetrie-Sensor als «n:<Name>»;
-- nicht gewählt oder nicht lesbar: "".
local function ganz(x)
  return type(x) == "number" and x == math.floor(x) and x > -1e9 and x < 1e9
end
function M.quelleText(v)
  if not istQuelle(v) then return "" end
  local okK, k = pcall(v.category, v)
  if not okK then return "" end
  if CATEGORY_TELEMETRY_SENSOR and k == CATEGORY_TELEMETRY_SENSOR then
    local okN, n = pcall(v.name, v)
    if okN and type(n) == "string" and n ~= "" and n ~= "---" and not n:find("[\r\n]") then return "n:" .. n end
    return ""
  end
  local okM, m = pcall(v.member, v)
  if not (ganz(k) and okM and ganz(m)) then return "" end
  local okO, o = pcall(v.options, v)
  if not (okO and ganz(o)) then o = 0 end          -- options unlesbar: 0 (wie bei Kanälen und Schaltern üblich)
  return string.format("%d,%d,%d", k, m, o)
end
-- Text aus der Modelldatei zurück in eine Quelle: nur übernehmen, wenn Ethos eine Quelle mit Namen liefert (ein
-- Fehlgriff liefert «---» oder einen leeren Namen); sonst nil (Feld leer wie «nicht gewählt»).
local function quelleAus(v)
  if type(v) ~= "string" or v == "" or not (system and system.getSource) then return nil end
  local ok, q
  local n = v:match("^n:(.+)$")
  if n then
    ok, q = pcall(system.getSource, n)
  else
    local k, m, o = v:match("^(%-?%d+),(%-?%d+),(%-?%d*)$")
    k, m, o = tonumber(k), tonumber(m), tonumber(o) or 0
    if not (k and m) then return nil end
    ok, q = pcall(system.getSource, { category = k, member = m, options = o })
  end
  if not ok or not istQuelle(q) then return nil end
  local okN, name = pcall(q.name, q)
  if not okN or type(name) ~= "string" or name == "" or name == "---" then return nil end
  return q
end
M.quelleAus = quelleAus

-- Dateiname zum aktuellen Modell (Ordner und Name, nur Buchstaben, Ziffern, _ und -).
function M.datei()
  local ok, p = pcall(model.path)
  if not ok or type(p) ~= "string" or p == "" then
    local ok2, n = pcall(model.name)
    p = (ok2 and type(n) == "string" and n ~= "") and n or "modell"
  end
  p = p:gsub("%.bin$", ""):gsub("[^%w%-]", "_")
  return "daten/" .. p .. ".txt"
end

-- Datei ganz lesen (Ethos liest nur in Stücken), höchstens 12 KB.
local function liesDatei(pfad)
  local ok, f = pcall(io.open, pfad, "r")
  if not ok or not f then return nil end
  local teile, n = {}, 0
  while n < 12288 do
    local ok2, s = pcall(f.read, f, 512)
    if not ok2 or type(s) ~= "string" or s == "" then break end
    teile[#teile + 1] = s
    n = n + #s
  end
  pcall(f.close, f)
  return table.concat(teile)
end

-- Lauf als Zeile: 1 Nr, 2 Dauer s, 3 verbraucht ml, 4 Höchst-EGT, 5 Höchst-Drehzahl, 6 Kraftstoff % am Ende,
-- 7 höchste Höhe, 8 Höchst-Speed, 9 tiefster ECU-Akku, 10 Ende (0 normal, 1 SF aus, 2 Abschaltung),
-- 11 Statuscode beim Ende, 12 Statustabelle, 13 Zahl der Turbinen. Fehlende Werte bleiben leer.
M.FLUG_N = 13
local FORM = { "%.0f", "%.0f", "%.0f", "%.0f", "%.0f", "%.0f", "%.0f", "%.0f", "%.2f", "%.0f", "%.0f", "%.0f", "%.0f" }
local MAX_FLUEGE = 20
M.MAX_FLUEGE = MAX_FLUEGE

local function zeile(r)
  local e = {}
  for i = 1, M.FLUG_N do
    local x = r[i]
    e[i] = (type(x) == "number" and x == x and x > -1e7 and x < 1e7) and string.format(FORM[i], x) or ""
  end
  return table.concat(e, ",")
end

local function flug(d)
  local r, i = {}, 0
  local n = M.FLUG_N
  for teil in (d .. ","):gmatch("([^,]*),") do
    i = i + 1
    if i > n then break end
    local x = tonumber(teil)
    if x and x > -1e7 and x < 1e7 then r[i] = x end   -- NaN fällt bei den Vergleichen durch
  end
  if r[1] and r[1] >= 1 then
    r[1] = math.floor(r[1])
    return r
  end
  return nil
end

-- Einstellungen lesen. Gibt true zurück, wenn schon etwas gespeichert war (sonst läuft die automatische Suche).
function M.lies(w)
  -- Werkwerte und Verzeichnis in einem Durchgang (Befehlsgrenze: read kann gleich nach create kommen)
  local c, ix = {}, INDEX
  if ix == nil then
    ix = {}
    for _, g in ipairs(M.gruppen) do
      for _, f in ipairs(g[2]) do
        ix[f[1]] = f
        if f[2] ~= "q" then c[f[1]] = f[4] end
      end
    end
    for _, f in ipairs(M.platz) do
      ix[f[1]] = f
      if f[2] ~= "q" then c[f[1]] = f[4] end
    end
    INDEX = ix
  else
    c = M.standard()
  end
  w.cfg = c
  w.studioWahl = ""
  w.merk = {}                                   -- Empfang: Suche hat RSSI eingetragen (FORMAT 4)
  w.speicherAlt = nil                           -- Update-Absicherung: gelesenes altes Format (siehe M.schreibe)
  local gefunden, altFmt = false, false
  -- Quellen aus dem Widget-Speicher, in jedem bekannten Format
  if storage and storage.read then
    local function hol(name)
      local ok, v = pcall(storage.read, name)
      if ok then return v end
      return nil
    end
    local fmt = hol("fmt")
    local anz = type(fmt) == "number" and M.FORMATE[fmt] or nil
    if anz then
      local neu = fmt >= 6                     -- FORMAT 6: nur Sensoren; Kanäle, Schalter, Wahl, Merker in der Datei
      local q = neu and sensoren() or quellen()
      local werte = {}
      for i = 1, anz do werte[i] = hol("q" .. i) end
      local wahl = (fmt >= 2 and not neu) and hol("wahl") or ""
      local m1, m2 = nil, nil
      if fmt >= 4 and not neu then m1, m2 = hol("m1"), hol("m2") end
      if hol("ende") == fmt then
        w.merk = { rssi = (m1 == 1) or nil, rssi2 = (m2 == 1) or nil }
        w.studioWahl = (type(wahl) == "string" and #wahl <= 120) and wahl or ""
        gefunden = true
        for i, name in ipairs(q) do
          if i <= anz then c[name] = istQuelle(werte[i]) and werte[i] or nil end
        end
        -- Update aus FORMAT 1–5: Kanäle, Schalter, Wahl und Merker gelten aus dem Widget-Speicher (die Zeilen q_, wahl,
        -- m1, m2 der Datei können von einer späteren Fassung stammen und veraltet sein). Die Datei sofort neu schreiben,
        -- damit sie beim nächsten Speichern des Modells (nur noch Sensoren im Widget-Speicher) nicht verloren gehen.
        if not neu then
          altFmt = true
          w.dateiOffen = true
          w.speicherAlt = fmt
        end
        -- Update aus Format 1–3 (bis 0.12.1, Nachprüfung 11.12.): dort gab es den Merker nicht. Ein RSSI im Feld Empfang
        -- (kein VFR) gilt als von der Suche eingetragen, damit «Suchen» VFR nehmen darf. Empfang 2 füllt die Suche nie.
        if fmt < 4 and c.rssi ~= nil and type(c.rssi.appId) == "function" then
          local okA, id = pcall(c.rssi.appId, c.rssi)
          id = okA and type(id) == "number" and math.floor(id) or nil
          if id ~= 0xF010 and id ~= 0xF011 then w.merk.rssi = true end
        end
      else
        print(tostring(w.name) .. ": gespeicherte Sensoren unlesbar, bitte neu zuweisen")
      end
    end
  end
  -- Zahlen, dauerhafte Werte und Läufe aus der Datei
  -- Sicheres Speichern: fehlt die Datei (Strom weg zwischen Löschen und Umbenennen), gilt die .neu
  local ziel = M.datei()
  local text = liesDatei(ziel) or liesDatei(ziel .. ".neu")
  -- Läufe nur als Rohtext merken; zerlegt werden sie in Häppchen im wakeup (M.flugHappen)
  local roh, nRoh = {}, 0
  w.dauer, w.liste, w.offen, w.listeRoh = {}, {}, nil, nil
  if text then
    gefunden = true
    local dver = tonumber(text:match("dver%s*=%s*(%d+)") or "")
    if dver == nil and text:match("[%w_]+%s*=") then   -- Datei von 0.1.0 (eine leere Datei zählt nicht)
      w.update010 = true
      if text:match("rxW%s*=%s*740") and text:match("rxA%s*=%s*700") then
        text = text:gsub("rxW%s*=%s*740", "rxW=0"):gsub("rxA%s*=%s*700", "rxA=0")   -- alte Werkgrenzen RX-Akku: jetzt aus
      end
    end
    local dauer = w.dauer
    for z in text:gmatch("[^\r\n]+") do
      local k, v = z:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
      local f = k and ix[k]
      if f then                                    -- Prüfung wie pruefe(), hier eingebettet (Befehlsgrenze)
        local art = f[2]
        if art == "b" then
          c[k] = v == "1"
        elseif art == "z" then
          local x = tonumber(v)
          if x and x == x and x >= f[5] and x <= f[6] then c[k] = math.floor(x) else c[k] = f[4] end
        elseif art == "w" then
          local x = tonumber(v)
          if x and erlaubt(f[5])[x] then c[k] = x else c[k] = f[4] end
        elseif art == "t" then
          c[k] = M.eigen(v) or f[4]
        end
      elseif k == "f" then
        -- gültige Laufnummer (>= 1) schon hier, damit die Zahl der Läufe stimmt; der Rest wird später geprüft
        if nRoh < MAX_FLUEGE and v:find("^%+?0*[1-9]") then nRoh = nRoh + 1 roh[nRoh] = v end
      elseif k == "a" then
        w.offen = flug(v)
        if w.offen then w.offen.txt = v end
      elseif k and k:sub(1, 2) == "q_" then          -- FORMAT 6: Kanal oder Schalter
        local n = k:sub(3)
        if M.DATEI_Q[n] and not altFmt then c[n] = quelleAus(v) end
      elseif k == "wahl" then
        if not altFmt and #v <= 120 then w.studioWahl = v end
      elseif k == "m1" or k == "m2" then
        if not altFmt then w.merk[k == "m1" and "rssi" or "rssi2"] = (v == "1") or nil end
      elseif k and k:sub(1, 2) == "d_" then
        local x = tonumber(v)
        if x and x == x and x > -1e7 and x < 1e7 then dauer[k:sub(3)] = x end
      end
    end
  end
  if nRoh > 0 then w.listeRoh = roh end
  return gefunden
end

-- Quellen in den Widget-Speicher (Ethos ruft das beim Speichern des Modells auf).
function M.schreibe(w)
  if not (storage and storage.write) then return end
  local c = w.cfg
  -- Update-Absicherung (Nachtrag 1 A): Wurde ein älteres Format gelesen, bleibt der Widget-Speicher in diesem Format mit
  -- allem wie vorher (alle Quellen samt Kanälen und Schaltern, Studio-Wahl, Merker), bis die Modelldatei im neuen
  -- Aufbau erfolgreich geschrieben ist (dann setzt das Schreiben der Datei w.speicherAlt zurück).
  local alt = w.speicherAlt
  if alt and M.FORMATE[alt] and alt < 6 then
    pcall(storage.write, "fmt", alt)
    local anz = M.FORMATE[alt]
    for i, name in ipairs(quellen()) do
      if i > anz then break end
      local v = c[name]
      pcall(storage.write, "q" .. i, istQuelle(v) and v or 0)
    end
    if alt >= 2 then pcall(storage.write, "wahl", type(w.studioWahl) == "string" and w.studioWahl or "") end
    if alt >= 4 then
      local mk = w.merk or {}
      pcall(storage.write, "m1", (mk.rssi and c.rssi ~= nil) and 1 or 0)
      pcall(storage.write, "m2", (mk.rssi2 and c.rssi2 ~= nil) and 1 or 0)
    end
    pcall(storage.write, "ende", alt)
    return
  end
  pcall(storage.write, "fmt", M.FORMAT)
  for i, name in ipairs(sensoren()) do          -- FORMAT 6: nur Sensoren (Kanäle, Schalter, Wahl, Merker: Datei)
    local v = c[name]
    pcall(storage.write, "q" .. i, istQuelle(v) and v or 0)
  end
  pcall(storage.write, "ende", M.FORMAT)
end

-- Läufe aus dem Rohtext (M.lies) in Häppchen zerlegen: n Läufe je Aufruf, angehängt an w.liste. Solange w.listeRoh
-- da ist, gilt überall «Laufliste = w.liste + w.listeRoh». Ist alles zerlegt, wird w.listeRoh nil.
function M.flugHappen(w, n)
  local roh, l = w.listeRoh, w.liste
  if not roh then return end
  local nl = #l
  for _ = 1, n do
    local v = table.remove(roh, 1)
    if v == nil then break end
    local r = flug(v)
    if r and nl < MAX_FLUEGE then
      r.txt = v                                    -- fertiger Lauf: Text fürs Schreiben gleich behalten
      nl = nl + 1
      l[nl] = r
    end
  end
  if #roh == 0 then w.listeRoh = nil end
end

-- Zeilen der Datei in Schritten (Befehlsgrenze je Aufruf): teil 1–3 je ein Drittel der Einstellungen (in M.folge),
-- teil 4 Zähler, Läufe (w.liste, dann der noch nicht zerlegte Rohtext) und offener Lauf. Gibt die Zeilen zurück.
local DRITTEL = math.ceil(#M.folge / 3)
function M.zeilen(w, teil, z)
  if z == nil then
    z = { "# " .. tostring(w.name) .. ": Einstellungen, Zähler und Läufe dieses Modells", "dver=" .. M.DVER }
  end
  local n = #z
  if teil <= 3 then
    local c, ix, folge = w.cfg, INDEX or index(), M.folge
    for i = (teil - 1) * DRITTEL + 1, math.min(teil * DRITTEL, #folge) do
      local name = folge[i]
      local f, v = ix[name], c[name]
      local art = f and f[2]
      if art == "b" then
        n = n + 1
        z[n] = name .. (v and "=1" or "=0")
      elseif art == "q" then
        if M.DATEI_Q[name] then n = n + 1 z[n] = "q_" .. name .. "=" .. M.quelleText(v) end   -- FORMAT 6
      elseif art == "t" then
        local e = M.eigen(v)
        if e then n = n + 1 z[n] = name .. "=" .. e end
      elseif art and art ~= "q" and type(v) == "number" then
        if name == "spritF" then v = 0 end        -- Platzhalter: immer 0, damit 0.12.0 nach einer Rückkehr nicht rechnet
        n = n + 1
        z[n] = name .. "=" .. string.format("%d", math.floor(v))
      end
    end
    return z
  end
  -- FORMAT 6: Studio-Wahl und Merker (Merker nur, solange das Feld belegt ist)
  local wahl = w.studioWahl
  n = n + 1
  z[n] = "wahl=" .. ((type(wahl) == "string" and #wahl <= 120 and not wahl:find("[\r\n]")) and wahl or "")
  local mk, c = w.merk or {}, w.cfg or {}
  if mk.rssi and c.rssi ~= nil then n = n + 1 z[n] = "m1=1" end
  if mk.rssi2 and c.rssi2 ~= nil then n = n + 1 z[n] = "m2=1" end
  local namen = {}
  for k, x in pairs(w.dauer or {}) do
    if type(k) == "string" and type(x) == "number" and x == x then namen[#namen + 1] = k end
  end
  table.sort(namen)
  for _, k in ipairs(namen) do n = n + 1 z[n] = "d_" .. k .. "=" .. string.format("%.2f", w.dauer[k]) end
  for _, r in ipairs(w.liste or {}) do
    local t = r.txt
    if t == nil then t = zeile(r) r.txt = t end    -- fertige Läufe ändern sich nicht mehr (Löschen setzt txt zurück)
    n = n + 1
    z[n] = "f=" .. t
  end
  for _, t in ipairs(w.listeRoh or {}) do n = n + 1 z[n] = "f=" .. t end
  if w.akt and w.akt[1] then n = n + 1 z[n] = "a=" .. zeile(w.akt) end   -- offener Lauf geht beim Ausschalten nicht verloren
  return z
end

-- Sicher speichern: erst <datei>.neu, dann die alte Datei löschen und umbenennen. Erfolg, wenn sich das Ziel öffnen
-- lässt (der Rückgabewert von os.rename ist am Sender unsicher). Beim Lesen gilt die .neu, wenn das Ziel fehlt.
function M.schreibeText(text)
  if os and os.mkdir then pcall(os.mkdir, "daten") end
  local ziel = M.datei()
  local neu = ziel .. ".neu"
  local ok, f = pcall(io.open, neu, "w")
  if not ok or not f then return false end
  local okw = pcall(f.write, f, text)
  pcall(f.close, f)
  if not okw then
    pcall(os.remove, neu)
    return false
  end
  local okz, g0 = pcall(io.open, ziel, "r")        -- nur entfernen, was da ist (sonst f_unlink-Meldung im Protokoll)
  if okz and g0 then pcall(g0.close, g0); pcall(os.remove, ziel) end
  pcall(os.rename, neu, ziel)
  local okO, g = pcall(io.open, ziel, "r")
  if okO and g then
    pcall(g.close, g)
    return true
  end
  return false
end

-- Zahlen, dauerhafte Werte und Läufe in die Datei, alles in einem Aufruf (Tests). Gibt true zurück, wenn geschrieben.
function M.schreibeDatei(w)
  local z = M.zeilen(w, 1)
  M.zeilen(w, 2, z)
  M.zeilen(w, 3, z)
  M.zeilen(w, 4, z)
  local ok = M.schreibeText(table.concat(z, "\n") .. "\n")
  if ok and w.speicherAlt then                  -- Datei im neuen Aufbau steht: ab jetzt FORMAT 6 im Widget-Speicher
    w.speicherAlt = nil
    if model and model.dirty then pcall(model.dirty) end   -- Ethos soll den Widget-Speicher im neuen Format sichern
  end
  return ok
end

return M
