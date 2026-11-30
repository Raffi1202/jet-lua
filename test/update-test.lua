-- Jet: Update-Test 0.10.0 -> aktuell. Eine Datendatei, wie 0.10.0 (Commit 5666751) sie schreibt (alle Einstellungen
-- verändert, Zähler, 20 Läufe, offener Lauf), wird mit dem neuen felder.lua gelesen (Läufe in Häppchen) und muss
-- dasselbe ergeben wie das Lesen mit 0.10.0; neue Einstellungen (0.11.0 Kopfleiste) stehen auf Werk. Danach neu
-- schreiben (sicheres Speichern) und wieder lesen: gleich, keine .neu bleibt liegen. Rückweg: 0.10.0 liest die neue
-- Datei ohne Verlust; Widget-Speicher (Quellen) und FORMAT bleiben gleich. Exit-Code 0 = gut, 1 = Fehler.
-- Aufruf aus dem Repo-Ordner: /opt/homebrew/opt/lua@5.4/bin/lua test/update-test.lua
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

local h = assert(io.popen("git show 5666751:src/jet/felder.lua"))
local altText = h:read("a") h:close()
assert(#altText > 1000, "0.10.0 felder.lua nicht lesbar (git show 5666751)")
local ALT = assert(load(altText, "@felder-0.10.0.lua"))()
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

-- 1. Datei wie 0.10.0: jede Einstellung weg vom Werkwert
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
pruefe(ALT.schreibeDatei(w0), "0.10.0 schreibt die Datendatei")

-- 2. Lesen mit 0.10.0 (Vergleich) und mit dem neuen Code (Läufe in Häppchen)
local a, n = { name = "Jet" }, { name = "Jet" }
ALT.lies(a)
while a.listeRoh do ALT.flugHappen(a, 4) end     -- 0.10.0 liest die Läufe auch schon in Häppchen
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
gleich(a, n, "Update 0.10.0")
local nNeu, aufWerk = 0, 0
for k, v in pairs(STD_NEU) do
  if STD_ALT[k] == nil then
    nNeu = nNeu + 1
    if n.cfg[k] == v then aufWerk = aufWerk + 1 end
  end
end
pruefe(nNeu == 6 and aufWerk == nNeu, nNeu .. " neue Einstellungen (Kopfleiste), " .. aufWerk .. " davon auf Werk")
pruefe(n.cfg.kp1 == 1 and n.cfg.kp2 == 4 and n.cfg.kp3 == 0 and n.cfg.kf1 == 1 and n.cfg.kf2 == 6 and n.cfg.kf3 == 5,
  "Werk Kopfleiste: Zustand, Turbinenstatus | VFR, Empfangsbalken, Senderakku")
pruefe(ALT.FORMAT == NEU.FORMAT and #ALT.folge <= #NEU.folge, "FORMAT gleich (" .. NEU.FORMAT .. "), Reihenfolge nur hinten verlängert")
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
gleich(a, r, "Rundlauf")
-- Kopfleiste geändert speichern und wieder lesen
r.akt = w0.akt
r.cfg.kp1, r.cfg.kp2, r.cfg.kp3, r.cfg.kf1, r.cfg.kf2, r.cfg.kf3 = 4, 10, 11, 9, 8, 7
pruefe(NEU.schreibeDatei(r), "neu: Kopfleiste geändert gespeichert")
local rk = { name = "Jet" }
NEU.lies(rk)
while rk.listeRoh do NEU.flugHappen(rk, 4) end
pruefe(rk.cfg.kp1 == 4 and rk.cfg.kp2 == 10 and rk.cfg.kp3 == 11 and rk.cfg.kf1 == 9 and rk.cfg.kf2 == 8 and rk.cfg.kf3 == 7,
  "Kopfleiste nach Speichern und Lesen gleich")
-- Rückweg: 0.10.0 liest die Datei der neuen Fassung, alle alten Einstellungen und Läufe bleiben
local zr = { name = "Jet" }
ALT.lies(zr)
while zr.listeRoh do ALT.flugHappen(zr, 4) end
gleich(a, zr, "Rückweg 0.10.0")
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

os.execute("rm -rf '" .. tmp .. "'")
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)
