-- Jet: Lücken-Test mit Kraftstoff von der ECU (Kingtech, Kraftstoff % von der ECU in ganzen Prozent, Tank 3000 ml).
-- Ein Lauf über 300 s, Kraftstoff von 100 % auf 5 %, mit Telemetrie-Lücken von 0,5 s alle 8 s, einer Lücke von 8 s
-- (60–68 s) und einer von 40 s (100–140 s). Lücken dürfen nichts erzeugen, was es in 0.11.0 nicht gab:
--   - mit Telemetrie zeigt Jet den Wert der ECU (ab 0,3 s nach einer Lücke, höchstens 1 % Versatz durch den Lesetakt), in Lücken ab 0,3 s keinen Wert
--   - jede Kraftstoff-Stufe (75, 50, 30, 10 %) wird genau einmal angesagt, in dieser Reihenfolge, keine andere Zahl
--   - der Reserve-Alarm (unter 20 %) kommt und bleibt über die kurzen Lücken bis zum Schluss
--   - der Fluss aus der ml-Änderung liegt immer nahe am wahren Verbrauch (570 ml/min) oder zeigt einen Strich
-- Aufruf aus dem Repo-Ordner: /opt/homebrew/opt/lua@5.4/bin/lua test/luecken-test.lua   (Exit 0 = kein Fehler)
ANSAGEN = {}
local quelle = arg[0]:gsub("test/luecken%-test%.lua$", "") .. "src/jet"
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
  getAudioVoice = function() return "de" end, registerWidget = function(t) _G.WIDGET = t end,
  playNumber = function(x) ANSAGEN[#ANSAGEN + 1] = { T, "zahl", x } end,
  playFile = function(f) ANSAGEN[#ANSAGEN + 1] = { T, "datei", f } end })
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

local TANK = 3000
local LAUF = { rpm = 100000, egt = 650, ecu = 7.9, pumpe = 1.5, status = 20 }
LTEST = { modell = "LUECKE", erkannt = 4, v = LAUF, tele = true, cfg = { tank = TANK, kraftW = 30, kraftA = 20 } }

local M = assert(loadfile("main.lua"))()
M.init()
local R = assert(_G.WIDGET, "registerWidget nicht aufgerufen")
local w = R.create()
R.read(w)
w.cfg.ml, w.cfg.fluss = nil, nil
for k, x in pairs(LTEST.cfg) do w.cfg[k] = x end
local function schritt() T = T + 0.1 R.wakeup(w) end
for _ = 1, 50 do schritt() end                     -- Studio-Suche und Start ohne Lauf

local t0 = T
local n, falsch, erfunden, alarmAb, alarmWeg, flussN, flussFalsch, flussMin, flussMax = 0, 0, 0, nil, false, 0, 0, 1e9, 0
local a0, lStart, lEnde = #ANSAGEN + 1, 0, -1
while T - t0 < 300 - 1e-9 do
  local t = T - t0
  local luecke = (t >= 60 and t < 68) or (t >= 100 and t < 140) or (t % 8) >= 7.5
  local p = math.floor(100 - 95 * t / 300)          -- ECU sendet ganze Prozent
  LAUF.proz = p
  if luecke and LTEST.tele then lStart = t end
  if not luecke and not LTEST.tele then lEnde = t end
  LTEST.tele = not luecke
  schritt()
  n = n + 1
  local v = w.v
  if not w.gelesenZuletzt then                       -- dieser wakeup las nicht (Studio-Schritt): Werte vom letzten
  elseif luecke then
    if v.proz ~= nil and t - lStart >= 0.3 then erfunden = erfunden + 1 end
  elseif t - lEnde >= 0.3 and (v.proz == nil or math.abs(v.proz - p) > 1) then falsch = falsch + 1 end
  local m = w.meld.kraftA
  if m and m.an then alarmAb = alarmAb or t elseif alarmAb then alarmWeg = true end
  if v.fluss then
    flussN = flussN + 1
    if v.fluss < flussMin then flussMin = v.fluss end
    if v.fluss > flussMax then flussMax = v.fluss end
    if v.fluss < 570 * 0.8 or v.fluss > 570 * 1.2 then flussFalsch = flussFalsch + 1 end
  end
end
local stufen = {}
for i = a0, #ANSAGEN do
  local a = ANSAGEN[i]
  if a[2] == "zahl" and i > 1 and ANSAGEN[i - 1][2] == "datei" and ANSAGEN[i - 1][3]:find("kraftstoff%.wav") then
    stufen[#stufen + 1] = a[3]
  end
end
print_(string.format("        Lauf 300 s: %d Schritte, falscher Wert %d, erfundener Wert in Lücken %d", n, falsch, erfunden))
print_(string.format("        Ansagen Kraftstoff: %s; Reserve-Alarm ab %.1f s", table.concat(stufen, ", "), alarmAb or -1))
print_(string.format("        Fluss: %d Schritte mit Wert, %.0f bis %.0f ml/min (wahr 570)", flussN, flussMin, flussMax))
pruefe(falsch == 0, "mit Telemetrie der Wert der ECU")
pruefe(erfunden == 0, "in Lücken (ab 0,3 s) kein Wert")
pruefe(table.concat(stufen, ",") == "75,50,30,10", "Stufen 75, 50, 30, 10 je genau einmal, in Reihenfolge")
pruefe(alarmAb ~= nil and not alarmWeg, "Reserve-Alarm kommt und bleibt über die kurzen Lücken")
pruefe(flussN > 0 and flussFalsch == 0, "Fluss nahe am wahren Verbrauch oder Strich")

os.execute("rm -rf '" .. tmp .. "'")
print_(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
