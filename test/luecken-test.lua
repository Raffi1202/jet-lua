-- Jet: Lücken-Test für den Kraftstoff aus der Pumpe (ECU ohne Kraftstoffwert, Faktor gesetzt, «Tank voll» zugewiesen).
-- Ein Lauf über 300 s mit Telemetrie-Lücken von 0,5 s alle 8 s und einer Lücke von 40 s (100–140 s), in der die
-- Turbine weiterläuft. Pumpe 3,0 V, Faktor 200 ml/min je V = 600 ml/min, Tank 3000 ml, Rest am Anfang 3000 ml.
-- Erwartet:
--   - Kraftstoff nach den ersten 10 s immer sichtbar (auch in den Lücken), Rest in allen Lücken nie über der Wahrheit
--   - nach der Lücke über 30 s gilt der Rest als unsicher («?»), der Fluss zeigt einen Strich
--   - steht die Turbine in einer Lücke wirklich, zeigt Jet weniger Rest als wahr (sichere Richtung)
--   - der Reserve-Alarm (unter 20 %) kommt und bleibt bis zum Schluss
--   - «Tank voll» bei laufender Turbine ändert nichts, bei stehender Turbine setzt es auf 3000 ml und nimmt das «?» weg
--   - ohne gesicherten Rest: kein Wert, Hinweis «Tank voll schalten»
-- Aufruf aus dem Repo-Ordner: /opt/homebrew/opt/lua@5.4/bin/lua test/luecken-test.lua   (Exit 0 = kein Fehler)
local quelle = arg[0]:gsub("test/luecken%-test%.lua$", "") .. "src/jet"
local tmp = os.tmpname()
os.remove(tmp)
assert(os.execute("mkdir -p '" .. tmp .. "/jet/daten' && cp '" .. quelle .. "'/*.lua '" .. tmp .. "/jet/'"))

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
    return load(t:sub(1, s - 1) .. "local TEST = LTEST" .. t:sub(e + 1), "@" .. pfad(p))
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
local QUELLE = setmetatable({ value = function() return 50 end, category = function() return 101 end,
  name = function() return "Sensor" end, unit = function() return 1 end, decimals = function() return 0 end,
  state = function() return true end }, { __index = function() return CF end })
system = stumm({ getVersion = function() return { simulation = false, board = "X18RS", version = "26.2.0", lcdWidth = 800 } end,
  getSource = function() return QUELLE end, getSources = function() return {} end, getLocale = function() return "de" end,
  getAudioVoice = function() return "de" end, registerWidget = function(t) _G.WIDGET = t end })
model = stumm({ name = function() return "TEST" end, path = function() return "models/luecke.bin" end })
form = setmetatable({}, { __index = function() return function() return leer end end })
local F0 = assert(laden(tmp .. "/jet/felder.lua"))()
storage = { read = function(k)
  if k == "fmt" or k == "ende" then return F0.FORMAT end
  if k == "wahl" then return "" end
  if type(k) == "string" and k:match("^q%d+$") then return QUELLE end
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

local TANK, PUMPE, FAKTOR = 3000, 3.0, 2000         -- Faktor in Zehnteln: 200,0 ml/min je V
local VERBRAUCH = PUMPE * FAKTOR / 10               -- 600 ml/min
local SCHALTER = 0
local swTank = { value = function() return SCHALTER end }
local LAUF = { rpm = 100000, egt = 650, ecu = 7.9, pumpe = PUMPE, status = 20 }
local STEHT = { rpm = 0, egt = 80, ecu = 7.9, pumpe = 0, status = 1 }
LTEST = { modell = "LUECKE", erkannt = 4, v = LAUF, tele = true,
  cfg = { tank = TANK, spritF = FAKTOR, swTank = swTank, kraftW = 30, kraftA = 20 } }

local M = assert(loadfile("main.lua"))()
M.init()
local R = assert(_G.WIDGET, "registerWidget nicht aufgerufen")
local w = R.create()
R.read(w)
w.cfg.ml, w.cfg.proz, w.cfg.fluss = nil, nil, nil
for k, x in pairs(LTEST.cfg) do w.cfg[k] = x end
local function schritt() T = T + 0.1 R.wakeup(w) end
local function tankVoll()                   -- Schalter 1 s ein, dann aus (wakeup liest nicht in jedem Schritt)
  SCHALTER = 1024 for _ = 1, 10 do schritt() end
  SCHALTER = 0 for _ = 1, 10 do schritt() end
end

-- 1) ohne gesicherten Rest: kein Wert, Hinweis «Tank voll schalten»
LTEST.v = STEHT
for _ = 1, 120 do schritt() end
pruefe(w.v.proz == nil and w.v.tankVoll == true, "ohne gesicherten Rest: kein Wert, Hinweis «Tank voll schalten»")
tankVoll()
pruefe(w.v.mlRest == TANK and not w.v.spritUns and w.hinweis == w.T.tankVoll, "«Tank voll» bei stehender Turbine: 3000 ml, Meldung «Tank voll»")

-- 2) Lauf 300 s mit Lücken
local t0, wahr = T, TANK
local flussLang
local n, sichtbar, ueber, maxUeber, alarmAb, alarmWeg, unsicherAb = 0, 0, 0, 0, nil, false, nil
LTEST.v = LAUF
while T - t0 < 300 - 1e-9 do
  local t = T - t0
  local lang = t >= 100 and t < 140
  local kurz = (t % 8) >= 7.5
  LTEST.tele = not (lang or kurz)
  schritt()
  wahr = wahr - VERBRAUCH * 0.1 / 60
  n = n + 1
  local v = w.v
  if v.proz then
    sichtbar = sichtbar + 1
    local d = v.mlRest - wahr
    if d > 0.01 then ueber = ueber + 1 end
    if d > maxUeber then maxUeber = d end
  end
  if v.spritUns and not unsicherAb then unsicherAb = t end
  if t >= 131 and t < 140 and v.fluss ~= nil then flussLang = (flussLang or 0) + 1 end
  local m = w.meld.kraftA
  if m and m.an then alarmAb = alarmAb or t elseif alarmAb then alarmWeg = true end
end
print_(string.format("        Lauf 300 s: Kraftstoff sichtbar %d von %d Schritten (%.1f %%), Rest Jet %.0f ml, Wahrheit %.0f ml",
  sichtbar, n, sichtbar / n * 100, w.v.mlRest or -1, wahr))
print_(string.format("        Reserve-Alarm ab %.1f s, unsicher ab %.1f s, Rest höchstens %.1f ml über der Wahrheit",
  alarmAb or -1, unsicherAb or -1, maxUeber))
pruefe(sichtbar / n >= 0.96, "Kraftstoff fast immer sichtbar (nur die ersten 10 s nicht)")
pruefe(ueber == 0, "alle Lücken: Rest nie über der Wahrheit")
pruefe(unsicherAb and unsicherAb >= 130 and unsicherAb < 141, "Lücke über 30 s: Rest als unsicher markiert")
pruefe(flussLang == nil, "lange Lücke ab 30 s: Fluss Strich")
pruefe(alarmAb ~= nil and not alarmWeg, "Reserve-Alarm kommt und bleibt")

-- 3) «Tank voll» bei laufender Turbine: nichts
local vor = w.v.mlRest
tankVoll()
pruefe(w.v.mlRest <= vor and w.v.spritUns, "«Tank voll» bei laufender Turbine ändert nichts")
-- 4) Turbine steht, «Tank voll»: 3000 ml, «?» weg, gesichert
LTEST.v = STEHT
for _ = 1, 20 do schritt() end
tankVoll()
for _ = 1, 110 do schritt() end
pruefe(w.v.mlRest == TANK and not w.v.spritUns and w.dauer.spritRest == TANK and w.dauer.spritUns == nil,
  "«Tank voll» bei stehender Turbine: 3000 ml, nicht mehr unsicher")

-- 5) Turbine steht in der Lücke wirklich: 60 s Lauf, dann 60 s Lücke (wahr: Turbine aus), dann Telemetrie, Turbine steht
LTEST.v, LTEST.tele = LAUF, true
local t1, wahr2 = T, TANK
while T - t1 < 60 - 1e-9 do schritt() wahr2 = wahr2 - VERBRAUCH * 0.1 / 60 end
LTEST.tele = false
for _ = 1, 600 do schritt() end
LTEST.v, LTEST.tele = STEHT, true
for _ = 1, 30 do schritt() end
print_(string.format("        Turbine in der Lücke aus: Rest Jet %.0f ml, Wahrheit %.0f ml", w.v.mlRest or -1, wahr2))
pruefe(w.v.mlRest and w.v.mlRest <= wahr2 and w.v.spritUns, "Turbine in der Lücke aus: Rest unter der Wahrheit, unsicher")

os.execute("rm -rf '" .. tmp .. "'")
print_(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
