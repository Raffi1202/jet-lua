-- Jet: Update-Test 0.11.0 -> aktuell. Eine Datendatei, wie 0.11.0 (Tag v0.11.0, Commit 216aa40) sie schreibt (alle Einstellungen
-- verändert, Zähler, 20 Läufe, offener Lauf), wird mit dem neuen felder.lua gelesen (Läufe in Häppchen) und muss
-- dasselbe ergeben wie das Lesen mit 0.11.0; neue Einstellungen (0.12.0) stehen auf Werk. Danach neu
-- schreiben (sicheres Speichern) und wieder lesen: gleich, keine .neu bleibt liegen. Rückweg: 0.11.0 liest die neue
-- Datei ohne Verlust. Widget-Speicher (Ethos liest nach Reihenfolge): 0.11.0 schreibt FORMAT 2 mit 22 Quellen, der
-- neue Code liest alle 22 und die Studio-Wahl; FORMAT 4 (Stand 82a7065 vor 0.13.0) liest der neue Code mit Merkern; FORMAT 5
-- (0.13.0, Linie) schreibt und liest 29 Quellen und zwei Merker (Empfang). Exit-Code 0 = gut, 1 = Fehler.
-- Aufruf aus dem Repo-Ordner: lua test/update-test.lua [Ausgangsstand]
-- Ausgangsstand: v0.12.1 (zuletzt veröffentlicht, FORMAT 3, Standard; braucht einen vollen Git-Clone mit Tags), v0.12.0 oder 216aa40 (0.11.0, FORMAT 2).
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
pruefe(NEU.FORMAT == 5 and NEU.FORMAT > ALT.FORMAT and NEU.FORMATE[ALT.FORMAT] == ALT.FORMATE[ALT.FORMAT] and #ALT.folge <= #NEU.folge,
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

-- 4. Widget-Speicher wie Ethos: nach Reihenfolge der Aufrufe, der Schlüssel zählt nicht
local SP, pos = {}, 0
storage = {
  write = function(_, v) SP[#SP + 1] = v end,
  read = function(_) pos = pos + 1 return SP[pos] end,
}
local function quelle(i) return { value = function() return i end, nr = i } end
local ws = { name = "Jet", cfg = {}, studioWahl = "studio/x.lua" }
for i, k in ipairs(ALT.quellen()) do ws.cfg[k] = quelle(i) end
ALT.schreibe(ws)
local nAlt = #ALT.quellen()
pruefe(#SP == nAlt + 3 and SP[1] == ALT.FORMAT, BASIS .. " schreibt FORMAT " .. ALT.FORMAT .. ": " .. #SP .. " Einträge")
pos = 0
local ns = { name = "Jet" }
NEU.lies(ns)
local gleichQ = 0
for i, k in ipairs(ALT.quellen()) do if ns.cfg[k] and ns.cfg[k].nr == i then gleichQ = gleichQ + 1 end end
pruefe(gleichQ == nAlt and ns.studioWahl == "studio/x.lua", "neu liest FORMAT " .. ALT.FORMAT .. ": " .. gleichQ .. " von " .. nAlt .. " Quellen, Studio-Wahl gleich")
pruefe(VON12 or (ns.cfg.rssi2 == nil and ns.cfg.rx2 == nil and ns.cfg.swTank == nil), "neue Quellen leer")
-- Nachprüfung 11.12.: Update aus dem alten Format: ein RSSI im Feld Empfang bekommt den Merker («Suchen» darf VFR nehmen),
-- ein VFR nicht
for _, fall in ipairs({ { 0xF101, true, "RSSI" }, { 0xF010, nil, "VFR" } }) do
  SP, pos = {}, 0
  local wa = { name = "Jet", cfg = {}, studioWahl = "" }
  for i, k in ipairs(ALT.quellen()) do wa.cfg[k] = quelle(i) end
  wa.cfg.rssi.appId = function() return fall[1] end
  ALT.schreibe(wa)
  pos = 0
  local wn = { name = "Jet" }
  NEU.lies(wn)
  pruefe(wn.merk.rssi == fall[2], "Update FORMAT " .. ALT.FORMAT .. " mit " .. fall[3] .. " im Feld Empfang: Merker " .. tostring(wn.merk.rssi))
end
-- 0.13.0 (Linie): FORMAT 4 (Stand 82a7065 vor der Linie, 25 Quellen, 2 Merker) liest der neue Code ohne Verlust
do
  local hz = assert(io.popen("git show 82a7065:src/jet/felder.lua"))
  local zt = hz:read("a") hz:close()
  local ZW = assert(load(zt, "@felder-82a7065.lua"))()
  pruefe(ZW.FORMAT == 4, "Zwischenstand 82a7065 schreibt FORMAT " .. tostring(ZW.FORMAT))
  SP, pos = {}, 0
  local wz = { name = "Jet", cfg = {}, studioWahl = "studio/x.lua", merk = { rssi = true, rssi2 = true } }
  for i, k in ipairs(ZW.quellen()) do wz.cfg[k] = quelle(i) end
  ZW.schreibe(wz)
  pruefe(#SP == 30 and SP[1] == 4, "82a7065 schreibt FORMAT 4: " .. #SP .. " Einträge")
  pos = 0
  local nz = { name = "Jet" }
  NEU.lies(nz)
  local gz = 0
  for i, k in ipairs(ZW.quellen()) do if nz.cfg[k] and nz.cfg[k].nr == i then gz = gz + 1 end end
  pruefe(gz == 25 and nz.studioWahl == "studio/x.lua" and nz.merk.rssi == true and nz.merk.rssi2 == true,
    "neu liest FORMAT 4: " .. gz .. " von 25 Quellen, Studio-Wahl und beide Merker gleich")
  pruefe(nz.cfg.zEcu == nil and nz.cfg.zRx == nil and nz.cfg.r900 == nil and nz.cfg.r900b == nil, "neue Quellen (Seite 2) leer")
end
SP, pos = {}, 0
ALT.schreibe(ws)
pos = 0
ns = { name = "Jet" }
NEU.lies(ns)
ns.cfg.rssi2, ns.cfg.rx2, ns.cfg.swTank = quelle(23), quelle(24), quelle(25)
ns.cfg.zEcu, ns.cfg.zRx, ns.cfg.r900, ns.cfg.r900b = quelle(26), quelle(27), quelle(28), quelle(29)
SP, pos = {}, 0
NEU.schreibe(ns)
pruefe(#SP == 34 and SP[1] == 5, "neu schreibt FORMAT 5 (29 Quellen, Studio-Wahl, 2 Merker, Ende): " .. #SP .. " Einträge")
local ns2 = { name = "Jet" }
NEU.lies(ns2)
local q3 = 0
for i, k in ipairs(NEU.quellen()) do if ns2.cfg[k] and ns2.cfg[k].nr == i then q3 = q3 + 1 end end
pruefe(q3 == 29 and ns2.studioWahl == "studio/x.lua" and ns2.merk ~= nil and next(ns2.merk) == nil, "FORMAT 5 Rundlauf: " .. q3 .. " von 29 Quellen, keine Merker")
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
