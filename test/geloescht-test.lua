-- Jet: Test «gelöschter Sensor, Alarm-Nachlauf, VFR als Prozent» mit dem echten Widget (Korrektur Live-Test 10.12.2026).
--   G1  Eine gelöschte Quelle (name «---», Wert 0) gilt sofort als «kein Wert»: kein Alarm, keine Ansage, Höchstwert zurück,
--       nach dem Neuanlegen des Kraftstoff-Sensors keine Falschansage (erste Werte 0 vor den ersten Rahmen)
--   G2  Nach dem Ende der Ursache keine Wiederholungs-Ansage mehr (Nachlauf AUS_S betrifft nur die Anzeige)
--   G4  Empfangssensor mit AppID 0xF010 ohne Einheit zeigt «%» (Prozent), Werte ausserhalb 0 bis 100 sind «kein Wert»
--   Entscheid 12.12.2026: Kraftstoff-Sprung über eine Stufe sagt den echten Wert; Turbinen-Pille ohne Telemetrie grau
-- Aufruf aus dem Repo-Ordner: lua test/geloescht-test.lua   (Exit 0 = kein Fehler)
-- Jet: Lücken-Test mit Kraftstoff von der ECU (Kingtech, Kraftstoff % von der ECU in ganzen Prozent, Tank 3000 ml).
-- Ein Lauf über 300 s, Kraftstoff von 100 % auf 5 %, mit Telemetrie-Lücken von 0,5 s alle 8 s, einer Lücke von 8 s
-- (60–68 s) und einer von 40 s (100–140 s). Lücken dürfen nichts erzeugen, was es in 0.11.0 nicht gab:
--   - mit Telemetrie zeigt Jet den Wert der ECU (ab 0,3 s nach einer Lücke, höchstens 1 % Versatz durch den Lesetakt), in Lücken ab 0,3 s keinen Wert
--   - jede Kraftstoff-Stufe (75, 50, 30, 10 %) wird genau einmal angesagt, in dieser Reihenfolge, keine andere Zahl
--   - der Reserve-Alarm (unter 20 %) kommt und bleibt über die kurzen Lücken bis zum Schluss
--   - der Fluss aus der ml-Änderung liegt immer nahe am wahren Verbrauch (570 ml/min) oder zeigt einen Strich
-- Aufruf aus dem Repo-Ordner: lua test/luecken-test.lua   (Exit 0 = kein Fehler)
ANSAGEN = {}
local quelle = arg[0]:gsub("test/geloescht%-test%.lua$", "") .. "src/jet"
local tmp = os.tmpname()
os.remove(tmp)
assert(os.execute("mkdir -p '" .. tmp .. "/jet/daten' && cp '" .. quelle .. "'/*.lua '" .. tmp .. "/jet/' && cp -R '" .. quelle .. "/audio' '" .. tmp .. "/jet/'"))

local fehler = 0
local print_ = print
print = function() end
local function pruefe(ok, text)
  print_((ok and "ok      " or "FEHLER  ") .. text)
  if not ok then fehler = fehler + 1 end
end

local function pfad(p)
  if p:sub(1, 1) == "/" then return p end
  return tmp .. "/jet/" .. p:gsub("^SCRIPTS:/", "")
end
local io_open = io.open
io.open = function(p, m) return io_open(pfad(p), m) end
local laden = loadfile
loadfile = function(p, ...)                 -- kern.lua: Testhaken auf die globale Tabelle LTEST umlenken
  if p == "kern.lua" then
    local a = assert(io_open(pfad(p), "rb"))
    local t = a:read("a") a:close()
    local s, e = t:find("local TEST = nil", 1, true)
    assert(s, "Testhaken fehlt in kern.lua")
    t = t:sub(1, s - 1) .. "local TEST = LTEST" .. t:sub(e + 1)
    local s2 = t:find("\nreturn K%s*$")
    assert(s2, "Schluss «return K» fehlt in kern.lua")
    t = t:sub(1, s2) .. "LANSAGEN = ansagen\n" .. t:sub(s2 + 1)    -- Test: Ansage-Schritt direkt aufrufbar
    return load(t, "@" .. pfad(p))
  end
  return laden(pfad(p), ...)
end
local os_rename, os_remove = os.rename, os.remove
os.rename = function(a, b) return os_rename(pfad(a), pfad(b)) end
os.remove = function(p) return os_remove(pfad(p)) end
os.mkdir = function() return true end

-- Ethos-Nachbildung
local T = 0
os.clock = function() return T end
local CF = coroutine.running
local function stumm(t) return setmetatable(t, { __index = function() return CF end }) end
local leer
leer = setmetatable({}, { __index = function() return function() return leer end end, __call = function() return leer end })
local function quelle(name, wert, id, einheit)
  local q = { n = name, w = wert, i = id, e = einheit or 0 }
  return setmetatable(q, { __index = function(t, k)
    local f = { value = function(s) return rawget(s, "w") end, name = function(s) return rawget(s, "n") end,
      appId = function(s) return rawget(s, "i") end, unit = function(s) return rawget(s, "e") end, decimals = function() return 0 end, category = function() return 101 end,
      state = function() return true end }
    return f[k] or CF
  end })
end
local function loesche(q) q.n, q.w, q.i = "---", 0, nil end
local STD = quelle("Sensor", 50, 0x0600, 1)
system = stumm({ getVersion = function() return { simulation = false, board = "X18RS", version = "26.2.0", lcdWidth = 800 } end,
  getSource = function() return STD end, getSources = function() return {} end, getLocale = function() return "de" end,
  getAudioVoice = function() return "de" end, registerWidget = function(t) _G.WIDGET = t end,
  playNumber = function(x) ANSAGEN[#ANSAGEN + 1] = { T, "zahl", x } end,
  playFile = function(f) ANSAGEN[#ANSAGEN + 1] = { T, "datei", f } end,
  playTone = function() ANSAGEN[#ANSAGEN + 1] = { T, "ton" } end })
model = stumm({ name = function() return "TEST" end, path = function() return "models/test.bin" end })
form = setmetatable({}, { __index = function() return function() return leer end end })
local F0 = assert(laden(tmp .. "/jet/felder.lua"))()
storage = { read = function(k)
  if k == "fmt" or k == "ende" then return F0.FORMAT end
  if k == "wahl" then return "" end
  if type(k) == "string" and k:match("^q%d+$") then return STD end
end, write = function() end }
lcd = stumm({ getWindowSize = function() return 800, 480 end, darkMode = function() return true end,
  isVisible = function() return true end, RGB = math.max, getTextSize = function() return 70, 14 end,
  loadMask = function(p) return { p = p } end, loadBitmap = function(p) return { p = p } end })
for i, n in ipairs({ "FONT_XS", "FONT_S", "FONT_STD", "FONT_L", "FONT_XL", "FONT_XXL", "FONT_BOLD", "FONT_STD_BOLD",
  "LEFT", "CENTERED", "RIGHT", "UNIT_PERCENT", "UNIT_VOLT", "UNIT_MILLIAMPERE_HOUR", "UNIT_AMPERE", "UNIT_RPM",
  "UNIT_CELSIUS", "UNIT_METER", "UNIT_METER_PER_SECOND", "UNIT_KPH", "UNIT_DB", "WHITE", "TEXT_LEFT", "TEXT_CENTERED",
  "TEXT_RIGHT" }) do _ENV[n] = i end
CATEGORY_TELEMETRY_SENSOR, CATEGORY_CHANNEL, CATEGORY_NONE = 101, 102, 0
EVT_KEY, EVT_TOUCH = 1, 2

LTEST = { modell = "TEST", erkannt = 4, tele = true, cfg = { egtW = 650, egtA = 700, kraftW = 30, kraftA = 20, kraftStufen = true,
  ansage = true, warnAnsage = true, wdh = 10 } }
local M = assert(loadfile("main.lua"))()
M.init()
local R = assert(_G.WIDGET, "registerWidget nicht aufgerufen")
local w = R.create()
R.read(w)
for k, x in pairs(LTEST.cfg) do w.cfg[k] = x end
local function schritt() T = T + 0.1 R.wakeup(w) end
local function lauf(s) for _ = 1, math.floor(s * 10 + 0.5) do schritt() end end
local function zaehle(datei, ab)
  local n = 0
  for i = ab or 1, #ANSAGEN do
    if ANSAGEN[i][2] == "datei" and ANSAGEN[i][3]:find(datei, 1, true) then n = n + 1 end
  end
  return n
end
local function ohneAlle() w.cfg.rpm, w.cfg.egt, w.cfg.proz, w.cfg.ecu, w.cfg.rssi = nil, nil, nil, nil, nil end

-- G1: Kraftstoff gelöscht
ohneAlle()
local kraft = quelle("Fuel", 85, 0x0600, UNIT_PERCENT)
local egt = quelle("EGT", 400, 0x0400, UNIT_CELSIUS)
w.cfg.proz, w.cfg.egt = kraft, egt
lauf(5)
pruefe(w.v.proz == 85 and w.v.egt == 400, "G1 Ausgangslage: Kraftstoff 85 %, EGT 400")
egt.w = 450 lauf(1) egt.w = 400 lauf(1)
pruefe(w.v.egtHoch == 450, "G1 Höchst-EGT gemerkt (450)")
local a1 = #ANSAGEN + 1
loesche(kraft)
lauf(0.5)
pruefe(w.v.proz == nil, "G1 gelöschter Kraftstoff-Sensor: sofort kein Wert (Quelle noch im Feld)")
lauf(8)
pruefe(zaehle("kraftstoff", a1) == 0 and zaehle("kraftstoff_reserve", a1) == 0, "G1 keine Ansage «Kraftstoff» / «Reserve» nach dem Löschen")
pruefe(not (w.meld.kraftA and (w.meld.kraftA.an or w.meld.kraftA.seit)) and not (w.meld.kraftW and (w.meld.kraftW.an or w.meld.kraftW.seit)),
  "G1 kein Kraftstoff-Alarm und keine Warnung (auch nicht angelaufen)")
lauf(25)
pruefe(w.cfg.proz == nil, "G1 die Löschprüfung leert das Feld später trotzdem")
-- G1: Neuanlage, erste Werte 0 vor den ersten Rahmen
local kraft2 = quelle("Fuel", 0, 0x0600, UNIT_PERCENT)
w.cfg.proz = kraft2
local a2 = #ANSAGEN + 1
lauf(1.5)
kraft2.w = 85
lauf(10)
pruefe(zaehle("kraftstoff.wav", a2) == 0, "G1/Befund 2: nach Neuanlage des Sensors (erst 0, dann 85 %) keine Falschansage «Kraftstoff 5 %»")
kraft2.w = 70 lauf(2) kraft2.w = 28 lauf(2)
pruefe(zaehle("kraftstoff.wav", a2) == 1, "danach sagt Jet die Stufen wieder an (30 %)")

-- G1: EGT gelöscht: Wert nil, Höchstwert zurück
local a3 = #ANSAGEN + 1
loesche(egt)
lauf(0.5)
pruefe(w.v.egt == nil, "G1 gelöschter EGT-Sensor: sofort kein Wert")
lauf(30)
pruefe(w.cfg.egt == nil and w.v.egtHoch == nil, "G1 nach dem Leeren des Feldes ist der Höchst-EGT zurückgesetzt")
pruefe(zaehle("egt_hoch", a3) == 0, "G1 keine EGT-Ansage nach dem Löschen")
-- Wert 0 eines vorhandenen Sensors bleibt ein echter Wert
local egt0 = quelle("EGT", 0, 0x0400, UNIT_CELSIUS)
w.cfg.egt = egt0
lauf(1)
pruefe(w.v.egt == 0, "echter Wert 0 (Sensor da, Name bleibt) gilt weiter")

-- G2: Nachlauf: Alarm 9,4 s, dann weg: keine Wiederholung im Nachlauf
local egt2 = quelle("EGT", 750, 0x0400, UNIT_CELSIUS)
w.cfg.egt = egt2
local a4 = #ANSAGEN + 1
lauf(9.4)
egt2.w = 500
lauf(6)
pruefe(zaehle("egt_hoch", a4) == 1, "G2 EGT-Alarm einmal angesagt, keine Wiederholung im Nachlauf (gezählt: " .. zaehle("egt_hoch", a4) .. ")")
-- Kontrolle: bleibt die Ursache, kommt die Wiederholung
egt2.w = 750
lauf(1)
local a5 = #ANSAGEN + 1
lauf(22)
pruefe(zaehle("egt_hoch", a5) >= 2, "G2 Kontrolle: besteht die Ursache, wird alle 10 s wiederholt")

-- G4: VFR an der AppID, ohne Einheit
w.cfg.egt = nil
local vfr = quelle("VFR", 3, 0xF010, 0)
w.cfg.rssi = vfr
lauf(1)
pruefe(w.v.rssi == 3 and w.v.rssiProz == true and w.v.rssiVfr == true and not w.v.dbm, "G4 VFR-Sensor ohne Einheit: Prozent, nicht dB")
vfr.w = -1 lauf(1)
pruefe(w.v.rssi == nil and not w.v.dbm, "G4 VFR -1: kein Wert (Strich), nicht dBm")
vfr.w = 120 lauf(1)
pruefe(w.v.rssi == nil, "G4 VFR 120: kein Wert")
vfr.w = 100 lauf(1)
pruefe(w.v.rssi == 100, "G4 VFR 100 gilt")
local rssi = quelle("RSSI", -70, 0x7000, UNIT_DB)
w.cfg.rssi = rssi
lauf(1)
pruefe(w.v.rssi == 50 and w.v.dbm == true and not w.v.rssiProz, "G4 echter RSSI in dBm bleibt wie bisher")
-- Kopfleiste VFR
w.qVfr = quelle("VFR", 150, 0xF010, 0)
lauf(1)
pruefe(w.v.vfr == nil, "G4 Kopfleiste VFR 150: kein Wert")
w.qVfr.w = 97 lauf(1)
pruefe(w.v.vfr == 97, "G4 Kopfleiste VFR 97 gilt")

os.execute("rm -rf '" .. tmp .. "'")
-- Nachprüfung: zwei Alarme gleichzeitig; der zweite wartet (Ansage-Abstand). Wird sein Sensor in dieser Zeit
-- gelöscht, darf er nie mehr angesagt werden (Ursache weg).
w.cfg.rssi, w.qVfr = nil, nil
local egt3 = quelle("EGT", 500, 0x0400, UNIT_CELSIUS)
local kraft3 = quelle("Fuel", 85, 0x0600, UNIT_PERCENT)
w.cfg.egt, w.cfg.proz = egt3, kraft3
lauf(12)
local a6 = #ANSAGEN + 1
egt3.w, kraft3.w = 750, 3                          -- beide Alarme zugleich; EGT wird zuerst angesagt
local vorher, egtDa = 0, 0
for _ = 1, 40 do                                   -- bis die erste Ansage (EGT) gekommen ist
  schritt()
  egtDa = zaehle("egt_hoch", a6)
  if egtDa > 0 then break end
end
vorher = zaehle("kraftstoff_reserve", a6)
loesche(kraft3)                                    -- Kraftstoff-Alarm wartet noch auf den Ansage-Abstand
lauf(15)
local danach = zaehle("kraftstoff_reserve", a6)
pruefe(egtDa == 1, "Ausgangslage: EGT-Alarm angesagt, Kraftstoff-Alarm wartet")
pruefe(danach == vorher, "noch nicht angesagter Kraftstoff-Alarm kommt nach dem Löschen nicht mehr (vorher " .. vorher .. ", danach " .. danach .. ")")

-- Nachprüfung 2: Alarme ohne Ansage-Datei (nur Ton). Ein Ton-Alarm, dessen Ursache weg ist (bed == false, z. B.
-- Sensor gelöscht), der aber noch nie getönt hat, darf nicht mehr tönen; einer mit Ursache schon.
do
  local function ton(bed)
    local n0 = #ANSAGEN
    w.folge, w.tTon, w.tAnsage = nil, nil, nil
    w.aktiv, w.nAktiv = { { name = "xA", stufe = 2, bed = bed } }, 1
    LANSAGEN(w, T)
    local n = 0
    for i = n0 + 1, #ANSAGEN do if ANSAGEN[i][2] == "ton" then n = n + 1 end end
    return n
  end
  pruefe(ton(false) == 0, "Ton-Alarm ohne Ursache (Sensor gelöscht) tönt nicht mehr")
  pruefe(ton(true) == 1, "Ton-Alarm mit Ursache tönt (Gegenprobe)")
end
-- Entscheid 12.12.2026 (Prüfbefund B7): Springt der Kraftstoff über eine Stufe hinweg (95 -> 62 %), sagt Jet den echten
-- Wert («Kraftstoff 62 %»), nicht die Stufe («75 %»)
do
  w.cfg.proz = kraft2
  kraft2.w = 95 lauf(3)
  local a = #ANSAGEN + 1
  kraft2.w = 62 lauf(5)
  local zahl
  for i = a, #ANSAGEN do
    if ANSAGEN[i][2] == "datei" and ANSAGEN[i][3]:find("kraftstoff.wav", 1, true) and ANSAGEN[i + 1] and ANSAGEN[i + 1][2] == "zahl" then zahl = ANSAGEN[i + 1][3] end
  end
  pruefe(zahl == 62, "Sprung 95 -> 62 %: Ansage «Kraftstoff 62 %», nicht die Stufe (angesagt: " .. tostring(zahl) .. ")")
  -- Stetiger Verbrauch: knapp unter der Stufe (74 %) bleibt die Ansage «75 %»
  kraft2.w = 95 lauf(3)
  a = #ANSAGEN + 1
  kraft2.w = 74 lauf(5)
  zahl = nil
  for i = a, #ANSAGEN do
    if ANSAGEN[i][2] == "datei" and ANSAGEN[i][3]:find("kraftstoff.wav", 1, true) and ANSAGEN[i + 1] and ANSAGEN[i + 1][2] == "zahl" then zahl = ANSAGEN[i + 1][3] end
  end
  pruefe(zahl == 75, "knapp unter der Stufe (74 %): Ansage bleibt «Kraftstoff 75 %» (angesagt: " .. tostring(zahl) .. ")")
end

-- Entscheid 12.12.2026 (Prüfbefund B6): Statuspille ohne Telemetrie grau, der Text («LÄUFT») bleibt.
-- Linie (Entscheid 9 A, 20.12.2026): LÄUFT gefüllt in Akzent, ohne Telemetrie grauer Rand, ABSCHALTUNG bleibt rot.
do
  local src = (arg[0]:gsub("test/geloescht%-test%.lua$", "")) .. "src/jet/"
  local lf = loadfile
  loadfile = function(p, ...) return laden(src .. p, ...) end   -- zeichnen.lua lädt linie.lua aus demselben Ordner
  local Zm = assert(laden(src .. "zeichnen.lua"))()
  loadfile = lf
  local rgb = lcd.RGB
  lcd.RGB = function(r, g, b) return r * 65536 + g * 256 + b end   -- eindeutige Farbzahlen (grau ≠ grün)
  local C = Zm.design(false)
  lcd.RGB = rgb
  local farbe
  local echtP = Zm.pille
  Zm.pille = function(L, x, y, b, h, t, fb, voll, gr, tf) if t == w.T.pLaeuft or t == w.T.pAbsch then farbe = { fb, voll } end end
  local okL = true
  local function leiste(pille, tele)
    farbe = nil
    w.pille, w.v.tele = pille, tele
    w.stufe, w.grund, w.hinweis, w.sHinweis, w.sDauer = 0, nil, nil, nil, nil   -- keine Meldung: sonst deckt sie die Pillen ab
    local ok1, e1 = pcall(Zm.leiste, w, Zm.layout(800, 480))
    if not ok1 then print_("Fehler in Z.leiste: " .. tostring(e1)) end
    okL = ok1 and okL
    return farbe
  end
  local f1 = leiste(3, true)
  local f0 = leiste(3, false)
  local fa = leiste(4, false)
  Zm.pille = echtP
  pruefe(okL and f1 and f1[1] == C.akzent and f1[2] == true, "Turbinen-Pille LÄUFT mit Telemetrie in Akzent gefüllt")
  pruefe(okL and f0 and f0[1] == C.grau and f0[2] == false, "Turbinen-Pille LÄUFT ohne Telemetrie grauer Rand (Text bleibt)")
  pruefe(okL and fa and fa[1] == C.rot and fa[2] == false, "Turbinen-Pille ABSCHALTUNG bleibt ohne Telemetrie rot (Rand)")
end
print_(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
