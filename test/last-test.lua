-- Jet: Lasttest (Muster Glider test/last-test.lua): schlimmster Fall, gemessen nur über die Einstiegspunkte des Widgets
-- (main.lua: create, read, wakeup, paint, event, configure, write), keine Funktionen der Seiten direkt.
-- Schlimmster Fall: volle Lua-Studio-Datei (Format 2, Standard p12_voll), 4 Turbinen (JetCat), volle Laufliste
-- (20 Läufe + laufender Lauf), alle Einstellungen belegt, Alarm aktiv, alle Displaygrössen (800x480, 640x360,
-- 480x320, 480x272) und Kompakt (784x316, 630x258, 472x210), hell und dunkel, jede Seite.
-- Gezählt werden nur Befehle aus den Lua-Dateien des Widgets (debug.sethook, Quelle im Ordner jet/).
-- Exit-Code 1, wenn ein Aufruf sein Ziel erreicht: einheitlich 10'000 Befehle für paint, wakeup, event, read, write,
-- configure (Entscheid des Users 30.11.2026); Exit-Code 2 bei fehlendem Ordner.
-- Aufruf aus dem Repo-Ordner:
--   lua test/last-test.lua [Ordner Testdateien, Standard test/format2-testdateien] [Studio-Datei]
-- Zustände setzt der Test über den Testhaken in kern.lua («local TEST = nil», nur in der temporären Kopie ersetzt).
local quelle = arg[0]:gsub("test/last%-test%.lua$", "") .. "src/jet"
local testOrdner = arg[1] or os.getenv("JET_FORMAT2_TESTDATEIEN") or (arg[0]:gsub("test/last%-test%.lua$", "") .. "test/format2-testdateien")
local STUDIODATEI = arg[2] or "p12_voll.lua"
if not testOrdner or testOrdner == "" or not io.open(testOrdner .. "/symbole/akku_24.png", "r") then
  print("Testdateien fehlen: Ordner test/format2-testdateien (mit symbole/) oder lua test/last-test.lua <Ordner>")
  os.exit(2)
end
local tmp = os.tmpname()
os.remove(tmp)
assert(os.execute("mkdir -p '" .. tmp .. "/jet/daten' '" .. tmp .. "/SCRIPTS/studio' && cp '" .. quelle .. "'/*.lua '" .. tmp .. "/jet/'"))
assert(os.execute("cp -R '" .. testOrdner .. "/symbole' '" .. tmp .. "/SCRIPTS/studio/symbole'"))

local GRENZE = { wakeup = 10000, event = 10000, read = 10000, write = 10000, paint = 10000, configure = 10000 }
local fehler = 0
local print_ = print
local meldungen = {}
print = function(...)                       -- Meldungen des Widgets sammeln (main.lua meldet Fehler per print)
  local t = {}
  for i = 1, select("#", ...) do t[#t + 1] = tostring((select(i, ...))) end
  meldungen[#meldungen + 1] = table.concat(t, " ")
end

-- Pfade wie am Sender: SCRIPTS:/ -> tmp/SCRIPTS/, relative -> Skriptordner
local function pfad(p)
  if p:sub(1, 9) == "SCRIPTS:/" then return tmp .. "/SCRIPTS/" .. p:sub(10) end
  if p:sub(1, 1) == "/" then return p end
  return tmp .. "/jet/" .. p
end
local io_open = io.open
io.open = function(p, m) return io_open(pfad(p), m) end
local laden = loadfile
local TESTZEILE = "local TEST = nil"
local hakenDa = false
loadfile = function(p, ...)                 -- kern.lua: Testhaken auf die globale Tabelle LASTTEST umlenken
  if p == "kern.lua" then
    local a = io_open(pfad(p), "rb")
    if not a then return nil, "kern.lua fehlt" end
    local t = a:read("a") a:close()
    local s, e = t:find(TESTZEILE, 1, true)
    hakenDa = s ~= nil
    if s then t = t:sub(1, s - 1) .. "local TEST = LASTTEST" .. t:sub(e + 1) end
    return load(t, "@" .. pfad(p))
  end
  return laden(pfad(p), ...)
end
local os_rename, os_remove = os.rename, os.remove
os.rename = function(a, b)
  local f = io_open(pfad(b), "r")
  if f then f:close() return nil, "exists" end
  return os_rename(pfad(a), pfad(b))
end
os.remove = function(p) return os_remove(pfad(p)) end
os.mkdir = function() return true end

-- Ethos-Nachbildung: lcd.* und system.* als C-Funktionen (zählen in Lua nicht)
local T = 0
os.clock = function() return T end
local W, H, DUNKEL = 800, 480, true
local CF = coroutine.running
local function stumm(t) return setmetatable(t, { __index = function() return CF end }) end
local leer                                  -- Objekt, das alles annimmt (form-Zeilen, Felder)
leer = setmetatable({}, { __index = function() return function() return leer end end, __call = function() return leer end })
local QUELLE = setmetatable({ value = function() return 50 end, category = function() return 101 end,
  name = function() return "Sensor" end, unit = function() return 1 end, decimals = function() return 0 end,
  state = function() return true end },
  { __index = function() return CF end })
system = stumm({ getVersion = function() return { simulation = false, board = "X18RS", version = "26.2.0", lcdWidth = 800 } end,
  getSource = function() return QUELLE end, getSources = function() return SENSOREN or {} end, getLocale = function() return "de" end,
  getAudioVoice = function() return "de" end, registerWidget = function(t) _G.WIDGET = t end })
model = stumm({ name = function() return MODELLNAME or "TEST" end, path = function() return "models/test.bin" end,
  createSensor = function() return leer end })
-- 0.13.0 Fall «an» (Sensoren anlegen): 100 vorhandene Sensoren (Ethos-Höchstzahl), keiner davon passt
SENSOREN = nil
local function hundertSensoren()
  local l = {}
  for i = 1, 100 do
    l[i] = setmetatable({ appId = function() return 0x0100 + i end, physId = function() return i % 28 end },
      { __index = QUELLE })
  end
  return l
end
form = setmetatable({}, { __index = function() return function() return leer end end })
local F0                                    -- felder.lua (nur für das Format der Ausgangsdatei)
storage = {
  read = function(k)
    if k == "fmt" or k == "ende" then return F0.FORMAT end
    if k == "wahl" then return "" end
    if type(k) == "string" and k:match("^q%d+$") then return QUELLE end
    return nil
  end,
  write = function() end,
}
lcd = stumm({ getWindowSize = function() return W, H end, darkMode = function() return DUNKEL end, isVisible = function() return true end,
  RGB = math.max, getTextSize = function() return 70, 14 end, loadMask = function(p) return { p = p } end,
  loadBitmap = function(p) return { p = p } end })
for i, n in ipairs({ "FONT_XS", "FONT_S", "FONT_STD", "FONT_L", "FONT_XL", "FONT_XXL", "FONT_BOLD", "FONT_STD_BOLD",
  "LEFT", "CENTERED", "RIGHT", "UNIT_PERCENT", "UNIT_VOLT", "UNIT_MILLIAMPERE_HOUR", "UNIT_AMPERE", "UNIT_RPM",
  "UNIT_CELSIUS", "UNIT_METER", "UNIT_METER_PER_SECOND", "UNIT_KPH", "UNIT_DB", "WHITE", "TEXT_LEFT", "TEXT_CENTERED", "TEXT_RIGHT" }) do _ENV[n] = i end
CATEGORY_TELEMETRY_SENSOR, CATEGORY_CHANNEL, CATEGORY_NONE = 101, 102, 0
EVT_KEY, EVT_TOUCH = 1, 2
KEY_ROTARY_RIGHT, KEY_ROTARY_LEFT, KEY_ENTER_BREAK, KEY_EXIT_BREAK, KEY_PAGE_UP, KEY_PAGE_DOWN = 11, 12, 13, 14, 15, 16
TOUCH_START, TOUCH_MOVE, TOUCH_END = 21, 22, 23

-- Studio-Datei: Elektro-Werte der Testdateien -> Jet-Werte (wie format2-test.lua)
local function esc(t) return '"' .. t:gsub(".", function(c) return "\\" .. c:byte() end) .. '"' end
local ERSATZ = { { "lua:akku_proz", "lua:kraftstoff_proz" }, { "lua:spannung", "lua:ecu_akku" }, { "lua:flugzeit", "lua:laufzeit" } }
do
  local a = assert(io_open(STUDIODATEI:find("/", 1, true) and STUDIODATEI or (testOrdner .. "/" .. STUDIODATEI), "rb"))
  local t = a:read("a") a:close()
  for _, e in ipairs(ERSATZ) do
    local von, nach = esc(e[1]), esc(e[2])
    local i = 1
    while true do
      local s, x = t:find(von, i, true)
      if not s then break end
      t = t:sub(1, s - 1) .. nach .. t:sub(x + 1)
      i = s + #nach
    end
  end
  local b = assert(io_open(tmp .. "/SCRIPTS/studio/TEST.jet.lua", "wb")) b:write(t) b:close()
end

-- Ausgangsdatei daten/models_test.txt: alle Einstellungen belegt, Zähler, volle Laufliste, offener Lauf
F0 = assert(loadfile("felder.lua"))()
local DATEI = pfad(F0.datei())             -- daten/<Modellpfad>.txt, wie das Widget sie sucht
-- Kopfleiste (0.11.0): Werk und die teuersten Einstellungen (alle Textfelder, Uhrzeit, drei Pillen); kompakt ohne Kopfleiste
local KOPF_FAELLE = {
  { "Werk", { 1, 4, 0 }, { 1, 6, 5 } },
  { "Zustand Turbine Schalter1 | RSSI LQ VFR", { 1, 4, 10 }, { 2, 3, 1 } },
  { "Turbine Zustand Schalter2 | Modell Uhrzeit Laufzeit", { 4, 1, 11 }, { 9, 8, 7 } },
  { "Werk | RX-Akku Uhrzeit Laufnummer", { 1, 4, 0 }, { 4, 8, 10 } },
}
local KOPF = KOPF_FAELLE[1]
local function ausgangsdatei()             -- vor jedem Fall neu: jeder Fall startet mit derselben vollen Datei
  local z = { "# TEST: Lasttest", "dver=" .. F0.DVER }
  for i = 1, 3 do z[#z + 1] = "kp" .. i .. "=" .. KOPF[2][i] z[#z + 1] = "kf" .. i .. "=" .. KOPF[3][i] end
  for _, g in ipairs(F0.gruppen) do
    for _, f in ipairs(g[2]) do
      local n, typ, std, mn, mx = f[1], f[2], f[4], f[5], f[6]
      if n == "design" or n == "sprache" then
        -- Design folgt der Funke (hell/dunkel per lcd.darkMode), Sprache ab Werk
      elseif typ == "b" then z[#z + 1] = n .. "=1"
      elseif typ == "t" then z[#z + 1] = n .. "=Turbine Last"
      elseif typ == "z" and type(mn) == "number" and type(mx) == "number" then
        local x = (type(std) == "number" and std ~= 0) and std or math.floor((mn + mx) / 2)
        z[#z + 1] = n .. "=" .. string.format("%d", x)
      end   -- Auswahlfelder («w»: Hersteller, Tachos, Felder) bleiben ab Werk: dort sind alle Plätze schon belegt
    end
  end
  -- FORMAT 6: Kanäle und Schalter, Studio-Wahl und Merker stehen in der Datei (alle belegt: schlimmster Fall beim Lesen)
  for n in pairs(F0.DATEI_Q or {}) do z[#z + 1] = "q_" .. n .. "=103,15,0" end
  z[#z + 1] = "wahl="
  z[#z + 1] = "m1=1"
  z[#z + 1] = "m2=1"
  z[#z + 1] = "d_laeufe=" .. (F0.MAX_FLUEGE + 100)
  for i = 1, F0.MAX_FLUEGE do
    z[#z + 1] = string.format("f=%d,%d,%d,%d,%d,%d,%d,%d,%.2f,%d,%d,%d,%d", 100 + i, 400 + i, 2400 + i, 700, 121000, 17, 142, 285, 7.6, 1 + i % 3, -1 - i, 1, 1)
  end
  z[#z + 1] = "a=121,252,1080,655,121000,64,131,268,7.80,1,-1,1,1"
  local b = assert(io_open(DATEI, "wb")) b:write(table.concat(z, "\n") .. "\n") b:close()
end

-- Zustand: 4 Turbinen JetCat, Alarm (EGT hoch, Kraftstoff tief), laufender Lauf
-- 0.12.1: fester Zusatzfall (nur 800x480 dunkel): «ml» = ml ohne Fluss (Fluss aus der ml-Änderung), mit zweitem
-- Empfänger im Alarm (RSSI 2 = 30, RX-Akku 2 = 4,1 V).
local function zustand(seite, art)
  local z = { modell = "TEST", erkannt = 1, seite = seite, lief = true,
    v = { rpm = 98400, soll = 98500, egt = 768, ecu = 6.1, pumpe = 0.92, status = 13, ml = 240, proz = 8, fluss = 290,
      schub = 118, hoehe = 84, speed = 212, rssi = 30, rx = 4.1, aus = false, vfr = 97, sw1 = true, sw2 = false },
    akt = { 121, 252, 1080, 655, 121000, 64, 131, 268, 7.8, ml0 = 3000 },
    turb = { { 97900, 728, 61, 7.8, 13, 900 }, { 98100, 605, 63, 8.0, 13, 950 }, { 98600, 618, 62, 7.9, 13, 980 } } }
  if art == "tc" then                       -- 0.13.0: Fenster Telemetrie-Check offen, Rahmenliste voll (fall)
    z.dialog = "telemetrie"
  elseif art == "an" then                   -- 0.13.0: Sensoren anlegen (Prüfen, Rückfrage, Anlegen)
    z.dialog = "status"
  elseif art == "std" then                  -- 0.13.0 (Linie): eingebaute Seite 1 ohne Studio-Datei (anderer Modellname)
  elseif art then
    z.erkannt, z.turb = 4, nil
    z.v.rssi2, z.v.rx2, z.v.fluss, z.v.status = 30, 4.1, nil, 20
    z.cfg = {}
    z.cfg.tank, z.cfg.rx2W, z.cfg.rx2A = 3000, 700, 650   -- die Studio-Datei stellt RX-Akku 2 sonst auf Werk (aus)
  end
  return z
end

-- Messen: nur Befehle aus Dateien im Ordner jet/
local function messe(f, ...)
  local n = 0
  debug.sethook(function()
    local i = debug.getinfo(2, "S")
    if i and i.source and i.source:find("/jet/", 1, true) then n = n + 1 end
  end, "", 1)
  local r = table.pack(pcall(f, ...))
  debug.sethook()
  if not r[1] then print_("FEHLER  Absturz: " .. tostring(r[2])) fehler = fehler + 1 end
  return n, table.unpack(r, 2, r.n)
end
local function zeile(name, n, grenze)
  local ok = grenze == nil or n < grenze
  if not ok then fehler = fehler + 1 end
  print_(string.format("%-7s %-52s %6d Befehle (%s)", ok and "ok" or "FEHLER", name, n,
    grenze and ("Ziel < " .. grenze) or "nur Messung"))
end
local function widgetFehler(name, w)
  for _, m in ipairs(meldungen) do
    if m:find("Fehler", 1, true) then print_("FEHLER  " .. name .. ": " .. m) fehler = fehler + 1 end
  end
  meldungen = {}
  if type(w) == "table" and w.fehler then w.fehler = nil end
end

local GROESSEN = { { 800, 480 }, { 640, 360 }, { 480, 320 }, { 480, 272 }, { 784, 316, "kompakt" }, { 630, 258, "kompakt" }, { 472, 210, "kompakt" } }
local SEITEN = {}
for s = 1, 9 do
  local a = io_open(tmp .. "/jet/seite" .. s .. ".lua", "r")
  if a then a:close() SEITEN[#SEITEN + 1] = s end
end
local EREIGNISSE = { { EVT_KEY, KEY_ROTARY_RIGHT }, { EVT_KEY, KEY_ROTARY_LEFT }, { EVT_TOUCH, TOUCH_START, 100, 100 },
  { EVT_TOUCH, TOUCH_MOVE, 100, 60 }, { EVT_TOUCH, TOUCH_END, 100, 60 }, { EVT_TOUCH, TOUCH_START, 300, 150 },
  { EVT_TOUCH, TOUCH_END, 300, 150 } }

-- Knopf mit der Ziel-ID antippen (aus den Zielen des letzten paint), wie ein Finger: TOUCH_START + TOUCH_END
function aktionTipp(R, w, id)
  for _, z in ipairs(w.ziele or {}) do
    if z.id == id then
      local x, y = z.x + z.b / 2, z.y + z.h / 2
      R.event(w, EVT_TOUCH, TOUCH_START, x, y)
      R.event(w, EVT_TOUCH, TOUCH_END, x, y)
      return true
    end
  end
  print_("FEHLER  Knopf " .. id .. " nicht gefunden") fehler = fehler + 1
end

local maxRead, maxWrite, maxConf, maxWake, maxPaint, maxEvt = 0, 0, 0, 0, 0, 0
local studioGeladen = false
local function fall(g, dunkel, seite, art)
  W, H, DUNKEL = g[1], g[2], dunkel
  ausgangsdatei()
  _G.LASTTEST = zustand(seite, art)
  MODELLNAME = art == "std" and "OHNE" or nil     -- ohne passende Studio-Datei: eingebaute Seite 1
  _G.WIDGET = nil
  local M = assert(loadfile("main.lua"))()
  M.init()
  local R = assert(_G.WIDGET, "registerWidget nicht aufgerufen")
  local name = string.format("%dx%d%s %s Seite %d", g[1], g[2], g[3] and " kompakt" or "", dunkel and "dunkel" or "hell", seite)
    .. (g[3] and "" or (" Kopf " .. KOPF[1])) .. (art and (" Fall " .. art) or "")
  local w = R.create()
  if art == "tc" and type(w) == "table" then   -- schlimmster Fall: 24 AppIDs, alle Gründe, mit Feld und Teiler
    local felder = { "egt", "rpm", "ecu", "pumpe", "proz", "status", "ml", "fluss" }
    w.nDiag = 0
    for i = 1, 24 do
      local ph = i % 2 == 0 and 0x1B or 0x0B
      w.diag[(0x4400 + i) * 64 + ph] = { ph, 1000 + i, T, felder[i % 9] or false, i % 4, (i % 3 == 0) and 10 or 1, i % 4 + 1, 0x4400 + i }
      w.nDiag = w.nDiag + 1
    end
  end
  if art == "an" and type(w) == "table" then   -- schlimmster Fall: 24 bekannte AppIDs, alle fehlen im Modell
    -- 0.13.0: 24 Kennungen einer Marke (JetCat Turbine 1 und 2), weil nur eine Marke angelegt wird
    local ids = { 0x5000, 0x5001, 0x5002, 0x5004, 0x5005, 0x5006, 0x5007, 0x5008, 0x5009, 0x500A, 0x500C, 0x500D,
      0x500E, 0x500F, 0x5010, 0x5100, 0x5101, 0x5102, 0x5104, 0x5105, 0x5106, 0x5107, 0x5108, 0x5109 }
    w.nDiag = 0
    for i, a in ipairs(ids) do
      local ph = i % 2 == 0 and 0x1B or 0x0B
      w.diag[a * 64 + ph] = { ph, 1000 + i, T, false, 0, 1, 1, a, 10, T }   -- 10 glaubhafte Rahmen, zuletzt T (ab 0.13.0 nötig)
      w.nDiag = w.nDiag + 1
    end
    SENSOREN = hundertSensoren()
  else
    SENSOREN = nil
  end
  assert(hakenDa, "Testhaken «" .. TESTZEILE .. "» fehlt in kern.lua")
  local nR = messe(R.read, w)
  if nR > maxRead then maxRead = nR end
  if art and art ~= "std" then w.cfg.ml, w.cfg.proz, w.cfg.fluss = nil, nil, nil end   -- Zusatzfälle: ohne Kraftstoff-/Flussquelle
  -- Schalter-Pillen der Kopfleiste brauchen eine Quelle (die Datei kennt keine): Ersatzquelle mit Wert
  local sq = { value = function() return 1024 end }
  w.cfg.sw1, w.cfg.sw2 = w.cfg.sw1 or sq, w.cfg.sw2 or sq
  local mW, mP, mE, iW = 0, 0, 0, 0
  for i = 1, 150 do
    T = T + 0.2
    if i == 120 then w.dateiOffen, w.dateiJetzt = true, true end   -- ein wakeup schreibt die Datei
    if art == "an" and i == 20 then aktionTipp(R, w, "anlegen") end
    if art == "an" and w.dialog == "anlegen" and not w.lastJa then   -- Rückfrage offen: ANLEGEN antippen
      w.lastJa = i
      aktionTipp(R, w, "ja_anlegen")
    end
    if art == "an" and i == 100 and not w.lastJa then
      print_("FEHLER  Fall an: keine Rückfrage bis wakeup 100 (" .. tostring(w.dialog) .. ")") fehler = fehler + 1
    end
    local nw = messe(R.wakeup, w)
    local np = messe(R.paint, w)
    if nw > mW then mW, iW = nw, i end
    if np > mP then mP = np end
  end
  if type(w) == "table" and w.studio then studioGeladen = true end
  -- Häppchen-Lesen fertig und vollständig (Liste = liste + listeRoh, offener Lauf vorne gekürzt)
  if type(w) == "table" and (w.listeRoh or #w.liste ~= F0.MAX_FLUEGE) then
    print_("FEHLER  Laufliste nach 150 wakeups: " .. #w.liste .. " Läufe, Rohtext " .. tostring(w.listeRoh and #w.listeRoh))
    fehler = fehler + 1
  end
  for _, e in ipairs(EREIGNISSE) do
    local ne = messe(R.event, w, e[1], e[2], e[3] or 0, e[4] or 0)
    if ne > mE then mE = ne end
    T = T + 0.05
    local np = messe(R.paint, w)
    if np > mP then mP = np end
  end
  zeile("wakeup " .. name .. " (Nr. " .. iW .. ")", mW, GRENZE.wakeup)
  zeile("paint  " .. name, mP, GRENZE.paint)
  zeile("event  " .. name, mE, GRENZE.event)
  if mW > maxWake then maxWake = mW end
  if mP > maxPaint then maxPaint = mP end
  if mE > maxEvt then maxEvt = mE end
  if g[1] == 800 and dunkel and seite == SEITEN[1] then
    local nC = messe(R.configure, w)
    if nC > maxConf then maxConf = nC end
    local nS = messe(R.write, w)
    if nS > maxWrite then maxWrite = nS end
  end
  if art == "an" and (w.anlegen or w.anlegenListe or not (w.hinweis or w.suche == nil)) then
    print_("FEHLER  Fall an: Anlegen nicht fertig") fehler = fehler + 1
  end
  if art == "ml" and not (w.v.proz and w.st.rssi2 == 2 and w.st.rx2 == 2) then
    print_("FEHLER  Fall ml: Kraftstoff oder Alarme RSSI 2/RX-Akku 2 laufen nicht") fehler = fehler + 1
  end
  widgetFehler(name, w)
  return w
end

for kf, kopf in ipairs(KOPF_FAELLE) do
  KOPF = kopf
  for _, g in ipairs(GROESSEN) do
    if kf == 1 or not g[3] then              -- Kompaktansicht hat keine Kopfleiste: nur einmal
      for _, dunkel in ipairs({ true, false }) do
        for _, s in ipairs(SEITEN) do fall(g, dunkel, s) end
      end
    end
  end
end

KOPF = KOPF_FAELLE[1]
for _, art in ipairs({ "ml" }) do
  for _, s in ipairs(SEITEN) do fall(GROESSEN[1], true, s, art) end
end
fall(GROESSEN[1], true, 1, "an")              -- 0.13.0: Sensoren anlegen
for kf, kopf in ipairs(KOPF_FAELLE) do        -- 0.13.0 (Linie): eingebaute Seite 1 ohne Studio-Datei, alle Grössen
  KOPF = kopf
  for _, g in ipairs(GROESSEN) do
    if kf == 1 or not g[3] then
      for _, dunkel in ipairs({ true, false }) do fall(g, dunkel, 1, "std") end
    end
  end
end
KOPF = KOPF_FAELLE[1]
for _, g in ipairs(GROESSEN) do               -- 0.13.0: Telemetrie-Check in allen Grössen, hell und dunkel
  for _, dunkel in ipairs({ true, false }) do fall(g, dunkel, 1, "tc") end
end

-- Rundlauf: Datei nach dem Speichern noch vollständig?
local a = io_open(DATEI, "r")
local t = a and a:read("a") or ""
if a then a:close() end
local nF = select(2, t:gsub("\nf=", ""))
if nF < F0.MAX_FLUEGE then print_("FEHLER  Datei nach dem Speichern: nur " .. nF .. " Läufe") fehler = fehler + 1 end
local neuDa = io_open(DATEI .. ".neu", "r")
if neuDa then neuDa:close() print_("FEHLER  " .. DATEI .. ".neu liegt nach dem Speichern noch da") fehler = fehler + 1 end
if not studioGeladen then print_("FEHLER  Studio-Datei " .. STUDIODATEI .. " wurde nicht geladen") fehler = fehler + 1 end

print_("--- Höchstwerte über alle Fälle (" .. #GROESSEN .. " Grössen × hell/dunkel × Seiten " .. table.concat(SEITEN, ",")
  .. " × " .. #KOPF_FAELLE .. " Kopfleisten)")
zeile("read (Einstellungen + Läufe aus der Datei)", maxRead, GRENZE.read)
zeile("write (Modell speichern)", maxWrite, GRENZE.write)
zeile("wakeup (inkl. Datei schreiben, Studio laden)", maxWake, GRENZE.wakeup)
zeile("paint", maxPaint, GRENZE.paint)
zeile("event (Drehgeber, Touch)", maxEvt, GRENZE.event)
zeile("configure (Menü)", maxConf, GRENZE.configure)

os.execute("rm -rf '" .. tmp .. "'")
print_(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
