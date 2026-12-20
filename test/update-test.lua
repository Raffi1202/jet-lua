-- Jet: Update-Test 0.11.0 -> aktuell. Eine Datendatei, wie 0.11.0 (Tag v0.11.0, Commit 216aa40) sie schreibt (alle Einstellungen
-- verändert, Zähler, 20 Läufe, offener Lauf), wird mit dem neuen felder.lua gelesen (Läufe in Häppchen) und muss
-- dasselbe ergeben wie das Lesen mit 0.11.0; neue Einstellungen (0.12.0) stehen auf Werk. Danach neu
-- schreiben (sicheres Speichern) und wieder lesen: gleich, keine .neu bleibt liegen. Rückweg: 0.11.0 liest die neue
-- Datei ohne Verlust. Widget-Speicher (Ethos liest nach Reihenfolge): 0.11.0 schreibt FORMAT 2 mit 22 Quellen, der
-- neue Code liest alle 22 und die Studio-Wahl; FORMAT 4 (Stand 82a7065 vor 0.13.0) liest der neue Code mit Merkern.
-- FORMAT 6 (0.13.0, Speicher-Aufbau Linie): im Widget-Speicher nur fmt, 23 Sensoren, ende; Kanäle und Schalter (auch
-- Schalterstellung SF oben = member 15), Studio-Wahl und Merker in der Modelldatei. Update ohne Verlust von
-- <Ausgangsstand>, 82a7065 (= main, FORMAT 4) und 4f8d543 (linie vor FORMAT 6, FORMAT 5): alle Werte und Quellen gleich.
-- Rückweg (Vorversion liest FORMAT 6): kein Fehler, Zahlen bleiben, Quellen leer. Exit-Code 0 = gut, 1 = Fehler.
-- Aufruf aus dem Repo-Ordner: lua test/update-test.lua [Ausgangsstand]
-- Ausgangsstand: v0.12.1 (zuletzt veröffentlicht, FORMAT 3, Standard; braucht einen vollen Git-Clone mit Tags), v0.12.0 oder 216aa40 (0.11.0, FORMAT 2).
-- Der Stand vor FORMAT 6 lässt sich mit der Umgebungsvariable JET_STAND_VOR6 ändern (Standard 4f8d543).
local quelle = arg[0]:gsub("test/update%-test%.lua$", "") .. "src/jet/felder.lua"
local tmp = os.tmpname()
os.remove(tmp)
assert(os.execute("mkdir -p '" .. tmp .. "/daten'"))
local io_open, os_remove, os_rename = io.open, os.remove, os.rename
local function pfad(p) return p:sub(1, 1) == "/" and p or (tmp .. "/" .. p) end
io.open = function(p, m) return io_open(pfad(p), m) end
os.remove = function(p) return os_remove(pfad(p)) end
os.rename = function(a, b) return os_rename(pfad(a), pfad(b)) end
model = { path = function() return "models/update.bin" end, name = function() return "UPDATE" end }
storage = nil

local BASIS = arg[1] or "v0.12.1"
local VON12 = BASIS ~= "216aa40"
local h = assert(io.popen("git show " .. BASIS .. ":src/jet/felder.lua"))
local altText = h:read("a") h:close()
assert(#altText > 1000, "0.11.0 felder.lua nicht lesbar (git show 216aa40)")
local ALT = assert(load(altText, "@felder-0.11.0.lua"))()
local NEU = assert(loadfile(quelle))()

local fehler = 0
local function pruefe(ok, text)
  print((ok and "ok     " or "FEHLER ") .. text)
  if not ok then fehler = fehler + 1 end
end
-- Werte als Text (Läufe ohne gemerkten Text txt)
local function wert(x)
  if type(x) ~= "table" then return tostring(x) end
  local k = {}
  for a in pairs(x) do if a ~= "txt" then k[#k + 1] = a end end
  table.sort(k, function(a, b) return tostring(a) < tostring(b) end)
  local t = {}
  for _, a in ipairs(k) do t[#t + 1] = tostring(a) .. "=" .. wert(x[a]) end
  return "{" .. table.concat(t, ",") .. "}"
end

-- 1. Datei wie 0.11.0: jede Einstellung weg vom Werkwert
local w0 = { name = "Jet", cfg = ALT.standard(), dauer = { laeufe = 57, mnr = 3 }, liste = {} }
for _, g in ipairs(ALT.gruppen) do
  for _, f in ipairs(g[2]) do
    local n, art = f[1], f[2]
    if art == "b" then w0.cfg[n] = not f[4]
    elseif art == "z" then w0.cfg[n] = (f[4] == f[6]) and f[5] or f[6]
    elseif art == "w" then w0.cfg[n] = f[5][#f[5]][2] == f[4] and f[5][1][2] or f[5][#f[5]][2]
    elseif art == "t" then w0.cfg[n] = "Turb " .. #n end
  end
end
for i = 1, ALT.MAX_FLUEGE do
  w0.liste[i] = { 30 + i, 300 + i, 1000 + i, 650 + i, 120000 + i, 10 + i, 100 + i, 200 + i, 7.25 + i / 100, i % 3, -i, 1, 1 + i % 4 }
end
w0.akt = { 51, 77, 500, 700, 121000, 40, 90, 180, 7.5, nil, nil, 1, 2, ml0 = 3000 }
if VON12 then w0.cfg.spritF = 1000 end          -- 0.12.0 mit eingeschalteter Pumpenrechnung (Faktor 100,0)
pruefe(ALT.schreibeDatei(w0), "0.11.0 schreibt die Datendatei")


-- 2. Lesen mit 0.11.0 (Vergleich) und mit dem neuen Code (Läufe in Häppchen)
local a, n = { name = "Jet" }, { name = "Jet" }
ALT.lies(a)
while a.listeRoh do ALT.flugHappen(a, 4) end     -- 0.11.0 liest die Läufe auch schon in Häppchen
NEU.lies(n)
pruefe(#n.liste == 0 and n.listeRoh ~= nil, "neu: read zerlegt keine Läufe, Rohtext gemerkt (" .. #(n.listeRoh or {}) .. ")")
local schritte = 0
while n.listeRoh and schritte < 50 do NEU.flugHappen(n, 4) schritte = schritte + 1 end
pruefe(n.listeRoh == nil, "Häppchen fertig nach " .. schritte .. " Aufrufen")
-- Einstellungen der alten Fassung vergleichen; neue (nur in NEU) müssen auf Werk stehen
local STD_ALT, STD_NEU = ALT.standard(), NEU.standard()
local function alteCfg(c)
  local t = {}
  for k in pairs(STD_ALT) do t[k] = c[k] end
  return t
end
local function gleich(x, y, was)
  pruefe(wert(alteCfg(x.cfg)) == wert(alteCfg(y.cfg)), was .. ": Einstellungen gleich")
  pruefe(wert(x.dauer) == wert(y.dauer), was .. ": Zähler gleich")
  pruefe(#x.liste == #y.liste and wert(x.liste) == wert(y.liste), was .. ": " .. #y.liste .. " Läufe gleich")
  pruefe(wert(x.offen) == wert(y.offen), was .. ": offener Lauf gleich")
end
gleich(a, n, "Update 0.11.0")
local nNeu, aufWerk = 0, 0
for k, v in pairs(STD_NEU) do
  if STD_ALT[k] == nil then
    nNeu = nNeu + 1
    if n.cfg[k] == v then aufWerk = aufWerk + 1 end
  end
end
pruefe(nNeu == (VON12 and 0 or 7) and aufWerk == nNeu, nNeu .. " neue Einstellungen ohne Quellen, " .. aufWerk .. " davon auf Werk")
pruefe(VON12 or n.cfg.spritF == 0 and n.cfg.rx2W == 0 and n.cfg.rx2A == 0 and n.cfg.rssi2W == 45 and n.cfg.rssi2A == 40
  and n.cfg.rx2MA == true and n.cfg.rssi2MA == true, "Werk 0.12.x: Faktor 0 (aus), RX-Akku 2 aus, RSSI 2 45/40, Alarm auch bei aus")
pruefe(NEU.FORMAT == 6 and NEU.FORMAT > ALT.FORMAT and NEU.FORMATE[ALT.FORMAT] == ALT.FORMATE[ALT.FORMAT] and #ALT.folge <= #NEU.folge,
  "FORMAT " .. ALT.FORMAT .. " -> " .. NEU.FORMAT .. ", altes Format lesbar, Reihenfolge nur hinten verlängert")
for i = 1, #ALT.folge do
  if ALT.folge[i] ~= NEU.folge[i] then pruefe(false, "Reihenfolge geändert an Stelle " .. i) break end
end
local verschieden = 0
for k, v in pairs(a.cfg) do if v ~= ALT.standard()[k] then verschieden = verschieden + 1 end end
pruefe(verschieden >= 50, verschieden .. " Einstellungen weg vom Werkwert gelesen")

-- 3. Neu schreiben (Schritte wie im wakeup) und wieder lesen
n.akt = w0.akt
local z = NEU.zeilen(n, 1)
for teil = 2, 4 do NEU.zeilen(n, teil, z) end
pruefe(NEU.schreibeText(table.concat(z, "\n") .. "\n"), "neu: sicher gespeichert")
local neuDa = io.open(NEU.datei() .. ".neu", "r")
if neuDa then neuDa:close() end
pruefe(neuDa == nil, "keine .neu liegt mehr da")
local r = { name = "Jet" }
NEU.lies(r)
while r.listeRoh do NEU.flugHappen(r, 4) end
if BASIS == "v0.12.0" then                      -- 0.12.1 schreibt den Platzhalter spritF immer als 0
  pruefe(a.cfg.spritF == 1000 and r.cfg.spritF == 0, "0.12.0-Datei mit spritF=" .. tostring(a.cfg.spritF)
    .. " nach Lesen und Schreiben: spritF=" .. tostring(r.cfg.spritF))
  a.cfg.spritF = 0
end
gleich(a, r, "Rundlauf")
-- Kopfleiste geändert speichern und wieder lesen
r.akt = w0.akt
r.cfg.spritF, r.cfg.rx2W, r.cfg.rx2A, r.cfg.rssi2W, r.cfg.rssi2A, r.cfg.rx2MA, r.cfg.rssi2MA = 125, 720, 680, 50, 35, false, false
pruefe(NEU.schreibeDatei(r), "neu: Einstellungen 0.12.0 geändert gespeichert")
local rk = { name = "Jet" }
NEU.lies(rk)
while rk.listeRoh do NEU.flugHappen(rk, 4) end
pruefe(rk.cfg.spritF == 0 and rk.cfg.rx2W == 720 and rk.cfg.rx2A == 680 and rk.cfg.rssi2W == 50 and rk.cfg.rssi2A == 35
  and rk.cfg.rx2MA == false and rk.cfg.rssi2MA == false, "Einstellungen 0.12.0 nach Speichern und Lesen gleich (Platzhalter spritF 125 -> 0)")
for _, k in ipairs({ "spritF", "rx2W", "rx2A", "rssi2W", "rssi2A", "rx2MA", "rssi2MA" }) do r.cfg[k] = a.cfg[k] end
if VON12 then pruefe(NEU.schreibeDatei(r), "Werte wieder wie " .. BASIS .. " gespeichert") end
-- Rückweg: 0.11.0 liest die Datei der neuen Fassung, alle alten Einstellungen und Läufe bleiben
local zr = { name = "Jet" }
ALT.lies(zr)
while zr.listeRoh do ALT.flugHappen(zr, 4) end
gleich(a, zr, "Rückweg 0.11.0")
-- Rohtext beim Schreiben: Datei schreiben, solange noch nichts zerlegt ist, verliert nichts
local r2 = { name = "Jet" }
NEU.lies(r2)
r2.akt = w0.akt
NEU.flugHappen(r2, 3)
pruefe(NEU.schreibeDatei(r2), "Schreiben mit halb zerlegter Liste")
local r3 = { name = "Jet" }
NEU.lies(r3)
while r3.listeRoh do NEU.flugHappen(r3, 4) end
gleich(a, r3, "Liste = liste + listeRoh")

-- 4. Widget-Speicher wie Ethos: nach Reihenfolge der Aufrufe, der Schlüssel zählt nicht. Quellen wie Ethos: category,
-- member, options, name; system.getSource findet sie über {category, member, options} oder über den Namen wieder; ein
-- Fehlgriff liefert nie nil, sondern eine Quelle «---» (Sensor, Schalter) oder ohne Namen (Kanal).
local SP, pos = {}, 0
storage = {
  write = function(_, v) SP[#SP + 1] = v end,
  read = function(_) pos = pos + 1 return SP[pos] end,
}
CATEGORY_TELEMETRY_SENSOR = 101
local K_KANAL, K_STELLUNG, K_LOGIK, K_FUNKTION = 102, 103, 104, 105
local REG = {}
local function mk(kat, mem, opt, name, nr)
  local o = { nr = nr, category = function() return kat end, member = function() return mem end,
    options = function() return opt end, name = function() return name end, value = function() return nr end }
  REG[kat .. "," .. mem .. "," .. tostring(opt or 0)] = o
  if REG["n:" .. name] == nil then REG["n:" .. name] = o end
  return o
end
local FEHL_S = { name = function() return "---" end, value = function() return 0 end, category = function() return 101 end }
local FEHL_K = { name = function() return "" end, value = function() return 0 end, category = function() return K_KANAL end }
system = { getSource = function(x)
  if type(x) == "string" then return REG["n:" .. x] or FEHL_S end
  return REG[tostring(x.category) .. "," .. tostring(x.member) .. "," .. tostring(x.options or 0)]
    or (x.category == K_KANAL and FEHL_K or FEHL_S)
end }
-- Kanäle und Schalter: SF oben (member 15), SG unten (20), logischer Schalter, Telemetrie-Sensor (n:), Kanal 3, Funktionsschalter
local SCHALTER = {
  swAus = mk(K_STELLUNG, 15, 0, "SF\u{2191}", 901), swAnsage = mk(K_STELLUNG, 20, 0, "SG\u{2193}", 902),
  sw1 = mk(K_LOGIK, 3, 0, "L4", 903), sw2 = mk(101, 0x5100, 0, "Fahrwerk", 904), gas = mk(K_KANAL, 2, nil, "CH3", 905),
  swTank = mk(K_FUNKTION, 1, 2, "FS2", 906) }
local function quellenSatz(F)
  local c = {}
  for i, k in ipairs(F.quellen()) do c[k] = SCHALTER[k] or mk(101, 0x0100 + i, 0, "S" .. i, i) end
  return c
end
local function vergleicheQuellen(c, soll, F, was)
  local gl, n = 0, 0
  for _, k in ipairs(F.quellen()) do
    n = n + 1
    if c[k] ~= nil and c[k] == soll[k] then gl = gl + 1 end
  end
  pruefe(gl == n, was .. ": " .. gl .. " von " .. n .. " Quellen gleich (Sensoren, Kanal, Schalter, SF oben member 15)")
end

-- 4a. Für jeden Ausgangsstand: altes Widget schreibt Speicher und Datei mit allen Quellen, Studio-Wahl, Merkern (ab FORMAT 4)
-- und veränderten Zahlen; das neue liest, schreibt FORMAT 6 und liest wieder: alles gleich. Dann Rückweg.
-- Stand vor FORMAT 6: Commit 4f8d543 (linie, FORMAT 5); main = 82a7065 (FORMAT 4). Fest auf Commits, damit spätere
-- Commits auf linie oder ein Zusammenführen mit main den Vergleich nicht verschieben.
local VOR6 = os.getenv("JET_STAND_VOR6") or "4f8d543"
local STAENDE = { BASIS, "82a7065", VOR6 }
for _, stand in ipairs(STAENDE) do
  local hs = assert(io.popen("git show " .. stand .. ":src/jet/felder.lua"))
  local st = hs:read("a") hs:close()
  local A = assert(load(st, "@felder-" .. stand .. ".lua"))()
  local was = stand .. " (FORMAT " .. tostring(A.FORMAT) .. ")"
  pruefe(A.FORMAT < 6 and NEU.FORMATE[A.FORMAT] == A.FORMATE[A.FORMAT], was .. ": Format vom neuen Code lesbar")
  local src = quellenSatz(A)
  local wa = { name = "Jet", cfg = A.standard(), dauer = { laeufe = 12 }, liste = {}, studioWahl = "SCRIPTS:/studio/x.jet.lua",
    merk = { rssi = true, rssi2 = true } }
  for k, v in pairs(w0.cfg) do if wa.cfg[k] ~= nil then wa.cfg[k] = v end end
  for k, v in pairs(src) do wa.cfg[k] = v end
  SP, pos = {}, 0
  A.schreibe(wa)
  pruefe(A.schreibeDatei(wa), was .. ": alte Fassung schreibt Speicher (" .. #SP .. " Einträge) und Datei")
  local altSP0 = { table.unpack(SP) }
  pos = 0
  local ra = { name = "Jet" }
  A.lies(ra)
  pos = 0
  local n1 = { name = "Jet" }
  NEU.lies(n1)
  local altSP = { table.unpack(altSP0) }
  pruefe(n1.dateiOffen == true, was .. ": nach dem Lesen des alten Formats ist die Datei zum Schreiben vorgemerkt")
  vergleicheQuellen(n1.cfg, src, A, was .. " gelesen")
  local mOk = A.FORMAT < 4 or (n1.merk.rssi == true and n1.merk.rssi2 == true)
  pruefe(n1.studioWahl == wa.studioWahl and mOk, was .. ": Studio-Wahl und Merker gelesen")
  -- Update-Absicherung (Nachtrag 1 A): speichert Ethos, bevor die Datei im neuen Aufbau steht, bleibt der Widget-Speicher
  -- im alten Format mit allem wie vorher
  SP, pos = {}, 0
  NEU.schreibe(n1)
  pruefe(#SP == #altSP and SP[1] == A.FORMAT and SP[#SP] == A.FORMAT, was .. ": Speichern vor der Datei: altes Format " .. A.FORMAT
    .. " mit " .. #SP .. " Werten (wie vorher " .. #altSP .. ")")
  pos = 0
  local nv = { name = "Jet" }
  NEU.lies(nv)
  vergleicheQuellen(nv.cfg, src, A, was .. " Speichern vor der Datei, wieder gelesen")
  -- erstes Speichern im neuen Format: erst die Datei, dann der Widget-Speicher (wie K.schreibe)
  pruefe(NEU.schreibeDatei(n1) and n1.speicherAlt == nil, was .. ": neu gespeichert, Absicherung aufgehoben")
  SP, pos = {}, 0
  NEU.schreibe(n1)
  pruefe(#SP == 25 and SP[1] == 6 and SP[25] == 6, was .. ": FORMAT 6 im Widget-Speicher: " .. #SP .. " Einträge (fmt, 23 Sensoren, ende)")
  local nurSensoren, nS = true, 0
  for i = 2, #SP - 1 do
    if SP[i] ~= 0 then
      nS = nS + 1
      if type(SP[i]) ~= "table" or SP[i].nr == nil or SP[i].nr > 900 then nurSensoren = false end
    end
  end
  local sollS = 0
  for _, k in ipairs(A.quellen()) do if not NEU.DATEI_Q[k] then sollS = sollS + 1 end end
  pruefe(nurSensoren and nS == sollS, was .. ": im Widget-Speicher nur Sensoren (" .. nS .. " belegt, neue Felder leer)")
  local dt = (io.open(NEU.datei(), "r")):read("a")
  pruefe(dt:find("\nq_swAus=103,15,0\n", 1, true) and dt:find("\nq_swAnsage=103,20,0\n", 1, true)
    and dt:find("\nq_sw2=n:Fahrwerk\n", 1, true) and dt:find("\nq_gas=102,2,0\n", 1, true) and dt:find("\nwahl=SCRIPTS:/studio/x.jet.lua\n", 1, true),
    was .. ": Datei mit q_swAus=103,15,0 (SF oben), q_sw2=n:Fahrwerk, q_gas=102,2,0 (options unlesbar: 0) und wahl=")
  pos = 0
  local n2 = { name = "Jet" }
  NEU.lies(n2)
  while n2.listeRoh do NEU.flugHappen(n2, 4) end
  pruefe(n2.dateiOffen == nil, was .. ": FORMAT 6 gelesen, nichts vorgemerkt")
  vergleicheQuellen(n2.cfg, src, A, was .. " nach dem Update wieder gelesen")
  -- spritF ist seit 0.12.1 ein Platzhalter und wird immer als 0 geschrieben (Abschnitt 3)
  local function ohneP(c) local x = alteCfg(c) x.spritF = nil return x end
  pruefe(wert(ohneP(n2.cfg)) == wert(ohneP(n1.cfg)) and wert(n2.dauer) == wert(ra.dauer), was .. ": Zahlen, Auswahlen, Zähler gleich")
  local zahlenGleich = true
  for k, v in pairs(A.standard()) do if ra.cfg[k] ~= n2.cfg[k] and k ~= "spritF" then zahlenGleich = false end end
  pruefe(zahlenGleich, was .. ": alle Einstellungen gleich wie mit der alten Fassung gelesen")
  pruefe(n2.studioWahl == wa.studioWahl and (A.FORMAT < 4 or (n2.merk.rssi == true and n2.merk.rssi2 == true)),
    was .. ": Studio-Wahl und Merker nach dem Update gleich")
  -- Rückweg: die alte Fassung liest FORMAT 6 und die neue Datei
  local newSP = SP
  pos = 0
  local rk = { name = "Jet" }
  local okR, eR = pcall(A.lies, rk)
  while okR and rk.listeRoh do A.flugHappen(rk, 4) end
  local leer = 0
  for _, k in ipairs(A.quellen()) do if rk.cfg and rk.cfg[k] == nil then leer = leer + 1 end end
  pruefe(okR and leer == #A.quellen() and wert(ohneP(rk.cfg)) == wert(ohneP(ra.cfg)) and wert(rk.dauer) == wert(ra.dauer),
    was .. ": Rückweg ohne Fehler (" .. tostring(eR or "ok") .. "), Zahlen und Zähler gleich, " .. leer .. " Quellen leer (bekannt)")
  pruefe(okR and rk.studioWahl == "", was .. ": Rückweg: Studio-Wahl auf automatisch (bekannt)")
  -- Vorrang: alter Speicher (Vorversion hat zuletzt gespeichert) gilt vor den Zeilen q_ der Datei. SF oben -> SA unten.
  local sa = mk(K_STELLUNG, 2, 0, "SA\u{2193}", 907)
  wa.cfg.swAus = sa
  SP, pos = {}, 0
  A.schreibe(wa)
  pos = 0
  local n3 = { name = "Jet" }
  NEU.lies(n3)
  pruefe(n3.cfg.swAus == sa and n3.cfg.gas == src.gas, was .. ": alter Speicher gilt vor veralteten q_-Zeilen der Datei (SA unten)")
  wa.cfg.swAus = src.swAus
  SP, pos = newSP, 0
end

-- Nachprüfung 11.12.: Update aus dem alten Format ohne Merker: ein RSSI im Feld Empfang bekommt den Merker («Suchen» darf VFR
-- nehmen), ein VFR nicht
if ALT.FORMAT < 4 then
  for _, fall in ipairs({ { 0xF101, true, "RSSI" }, { 0xF010, nil, "VFR" } }) do
    SP, pos = {}, 0
    local wa = { name = "Jet", cfg = quellenSatz(ALT), studioWahl = "" }
    wa.cfg.rssi.appId = function() return fall[1] end
    ALT.schreibe(wa)
    pos = 0
    local wn = { name = "Jet" }
    NEU.lies(wn)
    pruefe(wn.merk.rssi == fall[2], "Update FORMAT " .. ALT.FORMAT .. " mit " .. fall[3] .. " im Feld Empfang: Merker " .. tostring(wn.merk.rssi))
  end
end

-- 4b. FORMAT 6: nicht gesetzt, Fehlgriff und unlesbare Zeilen geben ein leeres Feld, keinen Fehler
do
  local wf = { name = "Jet", cfg = NEU.standard(), dauer = {}, liste = {}, studioWahl = "" }
  for k, v in pairs(quellenSatz(NEU)) do wf.cfg[k] = v end
  wf.cfg.sw1 = nil
  SP, pos = {}, 0
  NEU.schreibe(wf)
  NEU.schreibeDatei(wf)
  local f = io.open(NEU.datei(), "r") local dt = f:read("a") f:close()
  pruefe(dt:find("\nq_sw1=\n", 1, true) ~= nil, "nicht gesetzt: q_sw1= (leer)")
  dt = dt:gsub("q_swAus=[^\n]*", "q_swAus=103,77,0"):gsub("q_gas=[^\n]*", "q_gas=102,40,"):gsub("q_sw2=[^\n]*", "q_sw2=n:Weg")
    :gsub("q_swAnsage=[^\n]*", "q_swAnsage=abc,1"):gsub("q_swTank=[^\n]*", "q_swTank=n:")
  f = io.open(NEU.datei(), "w") f:write(dt .. "q_rpm=101,1,0\nq_unbekannt=103,1,0\n") f:close()
  pos = 0
  local wl = { name = "Jet" }
  local ok = pcall(NEU.lies, wl)
  pruefe(ok and wl.cfg.sw1 == nil and wl.cfg.swAus == nil and wl.cfg.gas == nil and wl.cfg.sw2 == nil and wl.cfg.swAnsage == nil
    and wl.cfg.swTank == nil, "Fehlgriff (Schalter «---», Kanal ohne Namen, Sensor weg) und kaputte Zeilen: Felder leer, kein Fehler")
  pruefe(ok and wl.cfg.rpm ~= nil and wl.cfg.rpm.nr == 1, "q_ für ein Sensorfeld wird ignoriert (Sensor bleibt aus dem Widget-Speicher)")
end
storage = nil
-- 5. Datendatei aus 0.12.0 mit d_spritRest/d_spritUns (Pumpenrechnung, in 0.12.1 entfernt): liest ohne Fehler,
-- alle übrigen Werte bleiben (der Kern verwirft die beiden Werte nach dem Lesen, siehe K.lies)
local wd = { name = "Jet" }
NEU.lies(wd)
local vorher = wert(wd.cfg) .. wert(wd.dauer) .. wert(wd.liste)
wd.dauer.spritRest, wd.dauer.spritUns = 1234.5, 1
pruefe(NEU.schreibeDatei(wd), "Datei mit d_spritRest/d_spritUns geschrieben")
local wd2 = { name = "Jet" }
local ok = pcall(NEU.lies, wd2)
wd2.dauer.spritRest, wd2.dauer.spritUns = nil, nil
pruefe(ok and wert(wd2.cfg) .. wert(wd2.dauer) .. wert(wd2.liste) == vorher, "0.12.0-Datei mit d_spritRest: übrige Werte gleich")

os.execute("rm -rf '" .. tmp .. "'")
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
