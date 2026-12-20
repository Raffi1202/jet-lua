-- Jet: Speicher-Test FORMAT 6 mit dem echten Widget (main.lua): Update von einem älteren Stand, bei dem Ethos nach dem Lesen
-- sofort das Modell speichert (create, read, write, ohne einen einzigen wakeup). Danach müssen Kanäle und Schalter (auch die
-- Schalterstellung SF oben = member 15), Studio-Wahl und Merker in der Modelldatei stehen und im Widget-Speicher nur noch
-- fmt, 23 Sensoren und ende (25 Werte). Ein neuer Start (create, read) liest alle Quellen und Zahlen gleich zurück.
-- Update-Absicherung (Nachtrag 1 A): ist die Datei nicht schreibbar, bleibt der Widget-Speicher im alten Format mit allem.
-- Vorrang (Nachtrag 1 B): alter Widget-Speicher gilt vor den q_-Zeilen der Datei.
-- Nachtrag 2: nach dem ersten erfolgreichen Dateischreiben im neuen Aufbau genau einmal model.dirty (write- und wakeup-Weg).
-- Ausgangsstände: 82a7065 (= main, FORMAT 4) und 4f8d543 (linie vor FORMAT 6, FORMAT 5; änderbar wie in update-test.lua
-- über JET_STAND_VOR6). Braucht einen Git-Clone.
-- Aufruf aus dem Repo-Ordner: lua test/speicher-test.lua   (Exit 0 = kein Fehler, 1 = Fehler)
local quelle = arg[1] or (arg[0]:gsub("test/speicher%-test%.lua$", "") .. "src/jet")   -- Argument: nur für die Gegenprobe

-- Eingebaute Gegenprobe: dieselben Fälle mit absichtlich entfernter Absicherung (Text in einer Kopie ersetzt) müssen
-- fehlschlagen, sonst prüft der Test nichts. Läuft nur im äusseren Aufruf (GEGENPROBE nicht gesetzt).
local function gegenprobe(quellordner, faelle, melde, oeffne)
  local lua = arg[-1] or "lua"
  for _, g in ipairs(faelle) do
    local d = os.tmpname()
    os.remove(d)
    os.execute("mkdir -p '" .. d .. "' && cp '" .. quellordner .. "'/*.lua '" .. d .. "/'")
    local f = oeffne(d .. "/" .. g[1], "r")
    local t = f and f:read("a") or ""
    if f then f:close() end
    local a, e = t:find(g[2], 1, true)
    local ok = false
    if a then
      f = oeffne(d .. "/" .. g[1], "w")
      f:write(t:sub(1, a - 1) .. g[3] .. t:sub(e + 1))
      f:close()
      local r1, _, code = os.execute("GEGENPROBE=1 '" .. lua .. "' '" .. arg[0] .. "' '" .. d .. "' >/dev/null 2>&1")
      ok = not (r1 == true or r1 == 0) and code ~= 0
    end
    os.execute("rm -rf '" .. d .. "'")
    melde(ok, "Gegenprobe " .. g[4] .. (a and " schlägt an" or ": Textstelle nicht gefunden"))
  end
end
local fehler = 0
local print_ = print
print = function() end
local function pruefe(ok, text)
  print_((ok and "ok      " or "FEHLER  ") .. text)
  if not ok then fehler = fehler + 1 end
end

local tmp = os.tmpname()
os.remove(tmp)
assert(os.execute("mkdir -p '" .. tmp .. "/jet/daten' && cp '" .. quelle .. "'/*.lua '" .. tmp .. "/jet/'"))
local function pfad(p)
  if p:sub(1, 1) == "/" then return p end
  return tmp .. "/jet/" .. p:gsub("^SCRIPTS:/", "")
end
local io_open, laden, os_rename, os_remove = io.open, loadfile, os.rename, os.remove
local SPERRE = false                        -- true: Modelldatei nicht schreibbar (SD voll, Schreibfehler)
io.open = function(p, m)
  if SPERRE and m and m:find("w", 1, true) and p:find("daten/", 1, true) then return nil, "gesperrt" end
  return io_open(pfad(p), m)
end
loadfile = function(p, ...) return laden(pfad(p), ...) end
os.rename = function(a, b) return os_rename(pfad(a), pfad(b)) end
os.remove = function(p) return os_remove(pfad(p)) end
os.mkdir = function() return true end
local T = 0
os.clock = function() return T end

-- Ethos-Nachbildung
local CF = coroutine.running
local function stumm(t) return setmetatable(t, { __index = function() return CF end }) end
local leer
leer = setmetatable({}, { __index = function() return function() return leer end end, __call = function() return leer end })
CATEGORY_TELEMETRY_SENSOR, CATEGORY_CHANNEL, CATEGORY_NONE = 101, 102, 0
local K_STELLUNG, K_LOGIK, K_FUNKTION = 103, 104, 105
local REG = {}
local function mk(kat, mem, opt, name, nr)
  local o = setmetatable({ nr = nr, category = function() return kat end, member = function() return mem end,
    options = function() return opt end, name = function() return name end, value = function() return nil end,
    unit = function() return 0 end, decimals = function() return 0 end, state = function() return true end,
    appId = function() return 0x0100 + nr end, physId = function() return 0 end }, { __index = function() return CF end })
  REG[kat .. "," .. mem .. "," .. tostring(opt or 0)] = o
  if REG["n:" .. name] == nil then REG["n:" .. name] = o end
  return o
end
local FEHL = mk(101, 9999, 0, "---", 999)
system = stumm({ getVersion = function() return { simulation = false, board = "X18RS", version = "26.2.0", lcdWidth = 800 } end,
  getSource = function(x)
    if type(x) == "string" then return REG["n:" .. x] or FEHL end
    if type(x) ~= "table" then return FEHL end
    return REG[tostring(x.category) .. "," .. tostring(x.member) .. "," .. tostring(x.options or 0)] or FEHL
  end,
  getSources = function() return {} end, getLocale = function() return "de" end,
  getAudioVoice = function() return "de" end, registerWidget = function(t) _G.WIDGET = t end })
local DIRTY = 0                             -- Aufrufe von model.dirty (Ethos soll das Modell speichern)
model = stumm({ name = function() return "SPEICHER" end, path = function() return "models/speicher.bin" end,
  dirty = function() DIRTY = DIRTY + 1 end })
form = setmetatable({}, { __index = function() return function() return leer end end })
lcd = stumm({ getWindowSize = function() return 800, 480 end, darkMode = function() return true end,
  isVisible = function() return true end, RGB = math.max, getTextSize = function() return 70, 14 end,
  loadMask = function(p) return { p = p } end, loadBitmap = function(p) return { p = p } end })
for i, n in ipairs({ "FONT_XS", "FONT_S", "FONT_STD", "FONT_L", "FONT_XL", "FONT_XXL", "FONT_BOLD", "FONT_STD_BOLD",
  "LEFT", "CENTERED", "RIGHT", "UNIT_PERCENT", "UNIT_VOLT", "UNIT_MILLIAMPERE_HOUR", "UNIT_AMPERE", "UNIT_RPM",
  "UNIT_CELSIUS", "UNIT_METER", "UNIT_METER_PER_SECOND", "UNIT_KPH", "UNIT_DB", "WHITE", "TEXT_LEFT", "TEXT_CENTERED",
  "TEXT_RIGHT" }) do _ENV[n] = i end
EVT_KEY, EVT_TOUCH = 1, 2
-- Widget-Speicher wie Ethos: nach Reihenfolge der Aufrufe
local SP, pos = {}, 0
storage = { write = function(_, v) SP[#SP + 1] = v end, read = function(_) pos = pos + 1 return SP[pos] end }

local NEU = assert(laden(tmp .. "/jet/felder.lua"))()
local M = assert(loadfile("main.lua"))()
M.init()
local R = assert(_G.WIDGET, "registerWidget nicht aufgerufen")

local SCHALTER = {
  swAus = mk(K_STELLUNG, 15, 0, "SF\u{2191}", 901), swAnsage = mk(K_STELLUNG, 20, 0, "SG\u{2193}", 902),
  sw1 = mk(K_LOGIK, 3, 0, "L4", 903), sw2 = mk(101, 0x5100, 0, "Fahrwerk", 904), gas = mk(CATEGORY_CHANNEL, 2, nil, "CH3", 905),
  swTank = mk(K_FUNKTION, 1, 2, "FS2", 906) }

-- Stand vor FORMAT 6: Commit 4f8d543 (linie, FORMAT 5); main = 82a7065 (FORMAT 4). Fest auf Commits, damit spätere
-- Commits auf linie oder ein Zusammenführen mit main den Vergleich nicht verschieben.
local VOR6 = os.getenv("JET_STAND_VOR6") or "4f8d543"
for _, stand in ipairs({ "82a7065", VOR6 }) do
  local hs = assert(io.popen("git show " .. stand .. ":src/jet/felder.lua"))
  local st = hs:read("a") hs:close()
  local A = assert(load(st, "@felder-" .. stand .. ".lua"))()
  local was = stand .. " (FORMAT " .. tostring(A.FORMAT) .. ")"
  os_remove(tmp .. "/jet/" .. NEU.datei())
  -- alter Stand: alle Quellen, Studio-Wahl, Merker, ein paar Zahlen
  local src, wa = {}, { name = "Jet", cfg = A.standard(), dauer = { laeufe = 7 }, liste = {}, studioWahl = "SCRIPTS:/studio/x.jet.lua",
    merk = { rssi = true, rssi2 = true } }
  for i, k in ipairs(A.quellen()) do src[k] = SCHALTER[k] or mk(101, 0x0100 + i, 0, "S" .. i, i) wa.cfg[k] = src[k] end
  wa.cfg.tank, wa.cfg.egtA, wa.cfg.sw1Name = 4200, 790, "STABI X"
  SP, pos = {}, 0
  A.schreibe(wa)
  assert(A.schreibeDatei(wa))
  local nAlt = #SP
  local function gleicheQuellen(wx)
    local g, n = 0, 0
    for _, k in ipairs(A.quellen()) do
      n = n + 1
      if wx.cfg[k] ~= nil and wx.cfg[k] == src[k] then g = g + 1 end
    end
    return g, n
  end
  -- Fall 1 (Nachtrag 1 A): Datei nicht schreibbar, Ethos speichert: der Widget-Speicher bleibt im alten Format mit allem
  pos = 0
  local wg = R.create()
  R.read(wg)
  SPERRE = true
  SP = {}
  DIRTY = 0
  R.write(wg)
  SPERRE = false
  pruefe(DIRTY == 0, was .. ": Datei nicht schreibbar: kein model.dirty (" .. DIRTY .. ")")
  pruefe(#SP == nAlt and SP[1] == A.FORMAT and SP[#SP] == A.FORMAT, was .. ": Datei nicht schreibbar: Widget-Speicher bleibt Format "
    .. A.FORMAT .. " mit " .. #SP .. " Werten (vorher " .. nAlt .. ")")
  pos = 0
  local wg2 = R.create()
  R.read(wg2)
  local g1, n1 = gleicheQuellen(wg2)
  pruefe(g1 == n1 and wg2.studioWahl == wa.studioWahl and wg2.merk.rssi == true and wg2.merk.rssi2 == true,
    was .. ": nach dem Fehlschlag und Neustart " .. g1 .. " von " .. n1 .. " Quellen, Studio-Wahl und Merker gleich")
  -- Fall 2: neues Widget: create, read, sofort write (Ethos speichert das Modell), kein wakeup
  pos = 0
  local w = R.create()
  R.read(w)
  SP = {}
  DIRTY = 0
  R.write(w)
  local d1 = DIRTY
  R.write(w)
  pruefe(d1 == 1 and DIRTY == 1, was .. ": write: nach dem ersten Dateischreiben im neuen Aufbau genau einmal model.dirty ("
    .. d1 .. ", nach zweitem write " .. DIRTY .. ")")
  SP = {}
  R.write(w)
  pruefe(#SP == 25 and SP[1] == 6 and SP[25] == 6, was .. ": Widget-Speicher " .. nAlt .. " -> " .. #SP .. " Werte (FORMAT 6)")
  local f = io_open(tmp .. "/jet/" .. NEU.datei(), "r")
  local dt = f and f:read("a") or ""
  if f then f:close() end
  pruefe(dt:find("\nq_swAus=103,15,0\n", 1, true) and dt:find("\nq_swAnsage=103,20,0\n", 1, true) and dt:find("\nq_sw1=104,3,0\n", 1, true)
    and dt:find("\nq_sw2=n:Fahrwerk\n", 1, true) and dt:find("\nq_gas=102,2,0\n", 1, true) and dt:find("\nq_swTank=105,1,2\n", 1, true)
    and dt:find("\nwahl=SCRIPTS:/studio/x.jet.lua\n", 1, true) and dt:find("\nm1=1\n", 1, true) and dt:find("\nm2=1\n", 1, true),
    was .. ": nach write allein stehen Kanäle, Schalter (SF oben 103,15,0), Studio-Wahl und Merker in der Datei")
  -- Neustart: create, read
  pos = 0
  local w2 = R.create()
  R.read(w2)
  local gl, n = 0, 0
  for _, k in ipairs(A.quellen()) do
    n = n + 1
    if w2.cfg[k] ~= nil and w2.cfg[k] == src[k] then gl = gl + 1 end
  end
  pruefe(gl == n, was .. ": nach Neustart " .. gl .. " von " .. n .. " Quellen gleich")
  pruefe(w2.cfg.tank == 4200 and w2.cfg.egtA == 790 and w2.cfg.sw1Name == "STABI X" and w2.studioWahl == wa.studioWahl
    and w2.merk.rssi == true and w2.merk.rssi2 == true, was .. ": Zahlen, Text, Studio-Wahl und Merker gleich")
  pruefe(not w2.fehler and not w.fehler, was .. ": kein Fehler im Widget (" .. tostring(w.fehler or w2.fehler) .. ")")
  -- Vorrang (Nachtrag 1 B): Datei mit Schalter SF oben (q_swAus), alter Widget-Speicher mit SA unten: SA unten gilt
  local sa = mk(K_STELLUNG, 2, 0, "SA\u{2193}", 907)
  wa.cfg.swAus = sa
  SP = {}
  A.schreibe(wa)
  wa.cfg.swAus = src.swAus
  pos = 0
  local wb = R.create()
  R.read(wb)
  pruefe(dt:find("\nq_swAus=103,15,0\n", 1, true) and wb.cfg.swAus == sa and wb.cfg.gas == src.gas,
    was .. ": Datei SF oben, alter Speicher SA unten: es gilt SA unten (alter Speicher vor q_-Zeilen)")
  -- wakeup-Weg (Nachtrag 2): altes Format gelesen, die Datei schreibt der wakeup; danach genau einmal model.dirty
  SP = {}
  A.schreibe(wa)
  os_remove(tmp .. "/jet/" .. NEU.datei())
  assert(A.schreibeDatei(wa))
  pos = 0
  local wk = R.create()
  R.read(wk)
  DIRTY = 0
  local schritte = 0
  while wk.speicherAlt and schritte < 200 do T = T + 0.3 R.wakeup(wk) schritte = schritte + 1 end
  local dk = DIRTY
  for _ = 1, 50 do T = T + 0.3 R.wakeup(wk) end
  f = io_open(tmp .. "/jet/" .. NEU.datei(), "r")
  local dk2 = f and f:read("a") or ""
  if f then f:close() end
  pruefe(wk.speicherAlt == nil and dk == 1 and DIRTY == 1 and dk2:find("\nq_swAus=103,15,0\n", 1, true) ~= nil,
    was .. ": wakeup schreibt die Datei (" .. schritte .. " Aufrufe), genau einmal model.dirty (" .. dk .. ", danach " .. DIRTY .. ")")
  SP = {}
  R.write(wk)
  pruefe(#SP == 25 and SP[1] == 6, was .. ": danach write im FORMAT 6 (" .. #SP .. " Werte)")
end

if not os.getenv("GEGENPROBE") then
  gegenprobe(quelle, {
    { "felder.lua", "    if model and model.dirty then pcall(model.dirty) end", "", "ohne model.dirty" },
    { "felder.lua", "  local alt = w.speicherAlt\n", "  local alt = nil\n", "ohne Update-Absicherung" },
    { "kern.lua", "  if w.dateiOffen or w.schreibS then", "  if false then", "ohne Datei in K.schreibe" },
  }, pruefe, io_open)
end
os.execute("rm -rf '" .. tmp .. "'")
print_(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
