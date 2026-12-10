-- Jet: Empfangs-Test (Entscheid 10.12.2026): VFR vor RSSI, Merker «die Suche hat RSSI eingetragen» (gespeichert, FORMAT 4),
-- Wechsel auf VFR, Kopffeld VFR mit aktueller Quelle, automatische Suche bei leeren Pflichtfeldern.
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
-- 2. VFR erscheint später: die Suche ersetzt das RSSI, Merker weg
SENS = { rssi, vfr }
suche(w)
pruef(w.cfg.rssi == vfr and w.merk.rssi == nil, "VFR erscheint: Suche ersetzt RSSI durch VFR, Merker gelöscht")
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
-- 5. Wechsel über die VFR-Suche der Kopfleiste (kern.lua): K.vfrWechsel
local K = assert(alt(ordner .. "/kern.lua"))()
w = neuW()
w.cfg.rssi, w.cfg.rssi2, w.merk.rssi, w.merk.rssi2 = rssi, rssi, true, nil   -- Feld 2 von Hand
w.g, w.qVfr = {}, vfr
pcall(K.vfrWechsel, w)
pruef(w.cfg.rssi == vfr and w.merk.rssi == nil, "vfrWechsel: Feld mit Merker wechselt auf VFR")
pruef(w.cfg.rssi2 == rssi, "vfrWechsel: Feld 2 ohne Merker (von Hand) bleibt")
w = neuW()
w.cfg.rssi, w.cfg.rssi2, w.merk.rssi, w.merk.rssi2 = rssi, rssi, true, true
w.g, w.qVfr = {}, vfr
pcall(K.vfrWechsel, w)
pruef(w.cfg.rssi == vfr and w.cfg.rssi2 == vfr and not w.merk.rssi and not w.merk.rssi2, "vfrWechsel: beide Felder je für sich")
-- 6. Kopffeld VFR: nimmt immer die aktuelle Quelle (vfr.lua läuft auch mit Quelle weiter)
local V = assert(loadfile("vfr.lua"))()
local vfr_alt = sensor("VFR", 0xF010, 0, 0x1A, UNIT_PERCENT, 0)
SENS = { vfr_alt }
w = { v = { tele = true } }
local t = 0
local function lauf(jetzt) local n = 0 repeat V(w, jetzt) n = n + 1 until w.vfrJob == false or n > 50 end
lauf(t)
pruef(w.qVfr == vfr_alt, "Kopffeld VFR: Quelle gefunden")
local vfr_neu = sensor("VFR", 0xF010, 0, 0x1A, UNIT_PERCENT, 97)       -- Sensoren gelöscht und neu angelegt
SENS = { vfr_neu }
V(w, t + 5)
pruef(w.qVfr == vfr_alt, "Kopffeld VFR: vor Ablauf von 10 s keine neue Suche")
lauf(t + 11)
pruef(w.qVfr == vfr_neu, "Kopffeld VFR: nach 10 s die aktuelle Quelle (keine veraltete festgehalten)")
SENS = { rxvfr }
lauf(t + 22)
pruef(w.qVfr == rxvfr, "Kopffeld VFR: ohne VFR RX VFR")
SENS = { vfr_neu, rxvfr }
lauf(t + 33)
pruef(w.qVfr == vfr_neu, "Kopffeld VFR: VFR vor RX VFR")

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

-- 8. Speicher FORMAT 4: Merker im Widget-Speicher, nach Reihenfolge der Aufrufe
model = { path = function() return "models/empfangstest.bin" end, name = function() return "EMPFANGSTEST" end }
local F = assert(alt(ordner .. "/felder.lua"))()
local SP, pos = {}, 0
storage = { write = function(_, v) SP[#SP + 1] = v end, read = function(_) pos = pos + 1 return SP[pos] end }
local function qs(i) return { value = function() return i end, nr = i } end
local ws = { name = "Jet", cfg = {}, studioWahl = "", merk = { rssi = true, rssi2 = true } }
for i, k in ipairs(F.quellen()) do ws.cfg[k] = qs(i) end
F.schreibe(ws)
pruef(F.FORMAT == 4 and SP[1] == 4 and #SP == #F.quellen() + 5, "FORMAT 4: Formatnummer, Quellen, Studio-Wahl, 2 Merker, Ende (" .. #SP .. " Einträge)")
pos = 0
local wl = { name = "Jet" }
F.lies(wl)
pruef(wl.merk and wl.merk.rssi == true and wl.merk.rssi2 == true, "FORMAT 4 gelesen: beide Merker gesetzt")
pruef(wl.cfg.rssi and wl.cfg.rssi.nr == 16, "FORMAT 4 gelesen: Quellen an ihrer Stelle")
ws.merk, ws.cfg.rssi2 = { rssi = true, rssi2 = true }, nil            -- Merker ohne belegtes Feld wird nicht gespeichert
SP, pos = {}, 0
F.schreibe(ws)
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
  "Update von FORMAT 3: Quellen und Studio-Wahl gelesen, keine Merker")
storage = nil
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
