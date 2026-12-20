-- Jet: Empfangs-Test (Entscheid 10.12.2026, Korrektur 3): VFR vor RSSI, Merker «die Suche hat RSSI eingetragen» (gespeichert,
-- ab FORMAT 6 in der Modelldatei), Wechsel auf VFR nur bei «Suchen» (nie durch die Hintergrundsuche), Kopffeld VFR mit aktueller Quelle,
-- automatische Suche bei leeren Pflichtfeldern, gelöschter Telemetriesensor leert das Feld (Telemetrieverlust nie).
-- Aufruf aus dem Repo-Ordner: lua test/empfang-test.lua   (Exit 0 = kein Fehler, 1 = Fehler)
local ordner = "src/jet"
local fehler = 0
local function pruef(bed, text) if not bed then fehler = fehler + 1 print("FEHLER: " .. text) else print("ok      " .. text) end end
CATEGORY_TELEMETRY_SENSOR, UNIT_VOLT, UNIT_AMPERE, UNIT_MILLIAMPERE_HOUR, UNIT_PERCENT = 1, 1, 2, 3, 4
UNIT_RPM, UNIT_CELSIUS, UNIT_METER, UNIT_METER_PER_SECOND, UNIT_KPH, UNIT_DB = 5, 6, 7, 8, 9, 10
local SENS = {}
system = { getSources = function() return SENS end, getSource = function() return nil end }
local function sensor(name, id, teil, phys, einheit, wert)
  return { n = name, i = id, t = teil, p = phys, e = einheit, w = wert,
    name = function(s) return s.n end, appId = function(s) return s.i end, subId = function(s) return s.t end,
    physId = function(s) return s.p end, unit = function(s) return s.e end, value = function(s) return s.w end,
    category = function(s) return CATEGORY_TELEMETRY_SENSOR end }
end
local alt = loadfile
loadfile = function(p) return alt(ordner .. "/" .. p) end
local function suche(w)
  local f = assert(loadfile("suche.lua"))()
  local n, k = nil, 0
  repeat n = f(w) k = k + 1 until n ~= nil or k > 500
  return n
end
local rssi = sensor("RSSI", 0xF101, 0, 0x18, UNIT_DB, 80)
local vfr = sensor("VFR", 0xF010, 0, 0x1A, UNIT_PERCENT, 97)
local rxvfr = sensor("RX VFR", 0xF011, 0, 0x1A, UNIT_PERCENT, 96)
local function neuW() return { cfg = {}, merk = {}, v = { tele = true } } end

-- 1. Suche: nur RSSI -> RSSI, Merker gesetzt
SENS = { rssi }
local w = neuW()
suche(w)
pruef(w.cfg.rssi == rssi and w.merk.rssi == true, "nur RSSI: Feld Empfang = RSSI, Merker gesetzt")
-- 2. VFR erscheint später: die Hintergrundsuche (auto) lässt das RSSI stehen, «Suchen» (menue) ersetzt es durch VFR
SENS = { rssi, vfr }
w.suche = "auto"
suche(w)
pruef(w.cfg.rssi == rssi and w.merk.rssi == true, "Hintergrundsuche: Feld bleibt RSSI, auch mit Merker und neu erscheinendem VFR")
w.suche = "menue"
w.v.rssiTief = 30
suche(w)
pruef(w.cfg.rssi == vfr and w.merk.rssi == nil, "«Suchen»: RSSI wird durch VFR ersetzt, Merker gelöscht")
pruef(w.v.rssiTief == nil, "«Suchen»: alter RSSI-Tiefstwert wird beim Wechsel auf VFR zurückgesetzt")
w.cfg.rssi = rssi
w.suche = "menue"
suche(w)
pruef(w.cfg.rssi == rssi, "«Suchen»: von Hand gewähltes RSSI (kein Merker) bleibt")
w = neuW()
w.suche = "auto"
w.cfg.rssi, w.merk.rssi = rssi, true
w.cfg.egt = nil
suche(w)
pruef(w.cfg.rssi == rssi and w.cfg.egt == nil, "Hintergrundsuche ändert eine belegte Quelle nie (hier ohne Treffer fürs leere Feld)")
-- 3. Von Hand gewähltes RSSI (kein Merker) bleibt
w = neuW()
w.cfg.rssi = rssi
suche(w)
pruef(w.cfg.rssi == rssi and w.merk.rssi == nil, "von Hand gewähltes RSSI bleibt, auch wenn VFR da ist")
-- 4. VFR und RSSI gleichzeitig: VFR, kein Merker; RX VFR nur ohne VFR
SENS = { rssi, rxvfr, vfr }
w = neuW() suche(w)
pruef(w.cfg.rssi == vfr and not w.merk.rssi, "VFR vor RX VFR vor RSSI: VFR, kein Merker")
SENS = { rssi, rxvfr }
w = neuW() suche(w)
pruef(w.cfg.rssi == rxvfr and not w.merk.rssi, "ohne VFR: RX VFR, kein Merker")
-- 5. Die VFR-Suche der Kopfleiste (kern.lua) ändert die Felder nie: K.vfrWechsel gibt es nicht mehr
local K = assert(alt(ordner .. "/kern.lua"))()
pruef(K.vfrWechsel == nil, "kein Wechsel im Betrieb: K.vfrWechsel entfernt")
-- 6. Kopffeld VFR: gefundene Quelle bleibt im Betrieb; nur ein gelöschter Sensor (name «---») wird verworfen
local V = assert(loadfile("vfr.lua"))()
local vfr_alt = sensor("VFR", 0xF010, 0, 0x1A, UNIT_PERCENT, 0)
SENS = { vfr_alt }
w = { v = { tele = true } }
local t = 0
local function lauf(jetzt) local n = 0 repeat V(w, jetzt) n = n + 1 until w.vfrJob == false or n > 50 end
lauf(t)
pruef(w.qVfr == vfr_alt, "Kopffeld VFR: Quelle gefunden")
local vfr_neu = sensor("VFR", 0xF010, 0, 0x1A, UNIT_PERCENT, 97)
SENS = { vfr_neu, rxvfr }
for k = 1, 10 do V(w, t + 11 * k) end
pruef(w.qVfr == vfr_alt, "Kopffeld VFR: im Betrieb kein Wechsel, auch wenn eine andere Quelle erscheint")
vfr_alt.name = function() return "---" end                              -- Sensor in Ethos gelöscht
V(w, t + 200)
pruef(w.qVfr == nil, "Kopffeld VFR: gelöschter Sensor wird verworfen")
lauf(t + 200)
pruef(w.qVfr == vfr_neu, "Kopffeld VFR: danach neu gesucht, VFR vor RX VFR")
SENS = { rxvfr }
w = { v = { tele = true } }
lauf(t + 300)
pruef(w.qVfr == rxvfr, "Kopffeld VFR: ohne VFR RX VFR")

-- 7. Automatische Suche: nach dem ersten Start weiter, solange Pflichtfelder (Drehzahl, EGT) leer sind
local function auto(cfg, tele, suchen, autoOffen, tAuto, jetzt) return K.autoFaellig({ v = { tele = tele }, suche = suchen, cfg = cfg, autoOffen = autoOffen, tAuto = tAuto }, jetzt) end
local q = rssi
pruef(auto({}, true, nil, false, 0, 10) == true, "auto: Drehzahl und EGT leer, Telemetrie da, 10 s her: Suche fällig (auch ohne ersten Start)")
pruef(auto({}, true, nil, false, 0, 9) == false, "auto: gedrosselt, erst nach 10 s")
pruef(auto({ rpm = q }, true, nil, false, 0, 10) == true, "auto: nur EGT leer: weiter suchen")
pruef(auto({ rpm = q, egt = q }, true, nil, false, 0, 100) == false, "auto: Pflichtfelder belegt: Ruhe")
pruef(auto({}, false, nil, false, 0, 100) == false, "auto: ohne Telemetrie keine Suche")
pruef(auto({}, true, "auto", false, 0, 100) == false, "auto: läuft schon eine Suche, keine zweite")
pruef(auto({ rpm = q, egt = q }, true, nil, true, 0, 5) == true, "auto: erster Start (Datei nie gelesen) alle 5 s wie bisher")

-- 7b. Gelöschter Telemetriesensor: Feld wird leer, Merker weg; Telemetrieverlust leert nie
local function lebend(name) return sensor(name, 0x0400, 0, 0x1B, UNIT_CELSIUS, 500) end
local function geloescht(q) q.n, q.i, q.w = "---", nil, 0 end
model = { dirty = function() end }
local function runde(w2, n, t0) local r = false for k = 1, n do r = K.loeschPruefen(w2, t0 + k) or r end return r end
local egt, rpmq = lebend("EGT"), lebend("RPM")
w = neuW()
w.cfg.egt, w.cfg.rpm, w.cfg.rssi, w.merk.rssi = egt, rpmq, rssi, true
w.g, w.stCache = {}, {}
runde(w, 50, 0)
pruef(w.cfg.egt == egt and w.cfg.rpm == rpmq and w.cfg.rssi == rssi, "Sensoren vorhanden: kein Feld wird geleert")
-- Telemetrieverlust: Quelle meldet Wert 0 / nil, Name bleibt
egt.w, rpmq.w, rssi.w = 0, nil, 0
runde(w, 50, 100)
pruef(w.cfg.egt == egt and w.cfg.rpm == rpmq and w.cfg.rssi == rssi and w.merk.rssi == true, "Telemetrieverlust im Flug leert nie ein Feld")
geloescht(egt)
runde(w, 50, 200)
pruef(w.cfg.egt == nil and w.cfg.rpm == rpmq and w.cfg.rssi == rssi, "gelöschter Sensor (name «---», appId nil): nur dieses Feld wird leer")
geloescht(rssi)
runde(w, 50, 300)
pruef(w.cfg.rssi == nil and w.merk.rssi == nil and w.dateiOffen == true, "gelöschter RSSI: Feld leer, Merker gelöscht, gespeichert")
-- Schalter, Geber, Kanäle nicht anfassen
local sw = sensor("---", nil, 0, 0, 0, 0)
w.cfg.swAus, w.cfg.sw1, w.cfg.gas = sw, sw, sw
runde(w, 50, 400)
pruef(w.cfg.swAus == sw and w.cfg.sw1 == sw and w.cfg.gas == sw, "Schalter und Gaskanal werden nicht angefasst")
-- Danach füllt die Suche das leere Feld wieder
SENS = { vfr, lebend("EGT") }
w.suche = "menue"
w.cfg.swAus, w.cfg.sw1, w.cfg.gas = nil, nil, nil
suche(w)
pruef(w.cfg.rssi == vfr and w.cfg.egt ~= nil, "nach dem Löschen füllt die Suche die leeren Felder wieder")
-- gedrosselt: höchstens ein Feld je Aufruf, höchstens alle 1 s
w = neuW() w.g, w.stCache = {}, {}
pruef(K.loeschFaellig({ tLoesch = 10 }, 10.5) == false and K.loeschFaellig({ tLoesch = 10 }, 11) == true, "Prüfung gedrosselt: alle 1 s ein Feld")
model = nil

-- 8. Speicher FORMAT 6 (seit 0.13.0, Speicher-Aufbau Linie): im Widget-Speicher nur die Sensoren (nach Reihenfolge der
-- Aufrufe), die Merker stehen in der Modelldatei (m1=, m2=). Dateien nur im temporären Ordner.
model = { path = function() return "models/empfangstest.bin" end, name = function() return "EMPFANGSTEST" end }
local tmp = os.tmpname()
os.remove(tmp)
assert(os.execute("mkdir -p '" .. tmp .. "/daten'"))
local io_open, os_remove, os_rename = io.open, os.remove, os.rename
local function pfad(p) return p:sub(1, 1) == "/" and p or (tmp .. "/" .. p) end
io.open = function(p, m) return io_open(pfad(p), m) end
os.remove = function(p) return os_remove(pfad(p)) end
os.rename = function(a, b) return os_rename(pfad(a), pfad(b)) end
local F = assert(alt(ordner .. "/felder.lua"))()
local SP, pos = {}, 0
storage = { write = function(_, v) SP[#SP + 1] = v end, read = function(_) pos = pos + 1 return SP[pos] end }
local function qs(i) return { value = function() return i end, nr = i } end
local ws = { name = "Jet", cfg = {}, studioWahl = "", merk = { rssi = true, rssi2 = true } }
for i, k in ipairs(F.quellen()) do ws.cfg[k] = qs(i) end
F.schreibe(ws)
pruef(F.schreibeDatei(ws), "Modelldatei geschrieben")
pruef(F.FORMAT == 6 and SP[1] == 6 and #SP == #F.sensoren() + 2 and #F.sensoren() == 23,
  "FORMAT 6 (23 Sensoren): Formatnummer, Sensoren, Ende (" .. #SP .. " Einträge)")
pos = 0
local wl = { name = "Jet" }
F.lies(wl)
pruef(wl.merk and wl.merk.rssi == true and wl.merk.rssi2 == true, "FORMAT 6 gelesen: beide Merker aus der Datei gesetzt")
pruef(wl.cfg.rssi and wl.cfg.rssi.nr == 16, "FORMAT 6 gelesen: Quellen an ihrer Stelle")
ws.merk, ws.cfg.rssi2 = { rssi = true, rssi2 = true }, nil            -- Merker ohne belegtes Feld wird nicht gespeichert
SP, pos = {}, 0
F.schreibe(ws)
F.schreibeDatei(ws)
pos = 0
wl = { name = "Jet" }
F.lies(wl)
pruef(wl.merk.rssi == true and wl.merk.rssi2 == nil, "Merker nur bei belegtem Feld gespeichert")
-- Update von FORMAT 3 (0.12.1): Speicher ohne Merker wird gelesen, Merker aus
local n3 = F.FORMATE[3]
SP, pos = { 3 }, 0
for i = 1, n3 do SP[#SP + 1] = qs(i) end
SP[#SP + 1] = "studio/x.lua"
SP[#SP + 1] = 3
pos = 0
wl = { name = "Jet" }
F.lies(wl)
pruef(wl.cfg.rssi and wl.cfg.rssi.nr == 16 and wl.studioWahl == "studio/x.lua" and next(wl.merk) == nil,
  "Update von FORMAT 3: Quellen und Studio-Wahl gelesen, keine Merker (die Zeile m1 der Datei gilt bei altem Format nicht)")
storage = nil
io.open, os.remove, os.rename = io_open, os_remove, os_rename
os.execute("rm -rf '" .. tmp .. "'")
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
