-- Jet: Zeichen-Baukasten im Aussehen von Heli RF und Elektro (Farben, Tachos, Kacheln, Kopfzeile, Rückfrage).
-- Zeichnet nur, rechnet nichts aus. Alle Masse gehen vom Entwurf 800 x 480 aus und werden mit L.s verkleinert.
local Z = {}
local floor, max, min = math.floor, math.max, math.min

Z.C = nil       -- Farben
local SCHRIFT   -- vorhandene Schriften mit gemessener Höhe, klein nach gross
local SFO, SHO = {}, {}   -- dieselben Schriften und Höhen als einfache Listen (paint: weniger Befehle, 0.10.0)
-- 0.10.0 (Befehlsgrenze 10 000): Zeichenbefehle einmal als lokale Werte holen statt bei jedem Aufruf über lcd.
local tostring = tostring
local FONT, TSIZE, COLOR = lcd.font, lcd.getTextSize, lcd.color   -- drawText bleibt lcd.drawText (Test fängt Texte ab)
local FRECT, FKREIS = lcd.drawFilledRectangle, lcd.drawFilledCircle

-- Farben wie Ethos 26.2 (0.9.0, Auftrag «Einheitliches Erscheinungsbild»), eine Tabelle je Design, gleiche Schlüssel.
-- Rollen: bg = Seite, kachel = Kachel, spur/wahl = Fläche, leerer Balken, Auswahl, rand/linie = Rand,
-- weiss = Haupttext, titel/neben/gelb = Nebentext (Beschriftung, Max/Min, Überschriften), grau = kein Wert,
-- blau/hblau/akzent = Akzent (nur Fläche, Rand, Balken; als Schrift nie), gruen/orange/rot = Flächen.
-- Farbige SCHRIFT getrennt: sGruen/sOrange/sRot (hell dunkler, dunkel = Fläche; Rot dunkel nur gross),
-- die Aufrufer übergeben sie direkt (kein Nachschlagen im paint, Befehlsgrenze).
-- Schrift auf Flächen: dunkel = schwarz (auf Grün, Orange, Akzent, Grau), aufRot = auf Rot (dunkel schwarz, hell weiss),
-- auf = auf farbigem Kopf (Orange schwarz, Rot wie aufRot), abdunkeln = hinter Rückfragen.
local function farben(hell)
  local R = lcd.RGB
  local gruen, orange, rot = R(139, 194, 24), R(238, 93, 0), R(230, 32, 24)
  if hell then
    local akzent, neben = R(238, 93, 0), R(115, 117, 115)
    return {
      bg = R(238, 238, 246), kachel = R(213, 214, 213), rand = R(164, 161, 164), linie = R(164, 161, 164),
      weiss = R(90, 85, 90), titel = neben, grau = R(148, 145, 148), neben = neben, gelb = neben,
      spur = R(205, 202, 205), wahl = R(205, 202, 205), hblau = akzent, blau = akzent, akzent = akzent,
      orange = orange, rot = rot, gruen = gruen, sGruen = R(22, 101, 52), sOrange = R(154, 52, 18), sRot = R(153, 27, 27),
      dunkel = R(0, 0, 0), auf = R(255, 255, 255), aufRot = R(255, 255, 255), abdunkeln = R(90, 85, 90, 0.35),
    }
  end
  local akzent, neben = R(255, 178, 57), R(180, 178, 180)
  return {
    bg = R(16, 16, 16), kachel = R(24, 32, 41), rand = R(65, 76, 82), linie = R(65, 76, 82),
    weiss = R(255, 255, 255), titel = neben, grau = R(148, 145, 148), neben = neben, gelb = neben,
    spur = R(41, 48, 57), wahl = R(41, 48, 57), hblau = akzent, blau = akzent, akzent = akzent,
    orange = orange, rot = rot, gruen = gruen, sGruen = gruen, sOrange = orange, sRot = rot,
    dunkel = R(0, 0, 0), auf = R(0, 0, 0), aufRot = R(0, 0, 0), abdunkeln = R(0, 0, 0, 0.6),
  }
end
local DUNKEL, HELL

-- Farbtabelle wählen; der Kern merkt sie je Widget (w.C) und setzt sie im paint nur noch ein
function Z.design(hell)
  if not DUNKEL then DUNKEL = farben(false) DUNKEL.statusF = { DUNKEL.grau, DUNKEL.akzent, DUNKEL.gruen, DUNKEL.rot }
    DUNKEL.statusS = { DUNKEL.grau, DUNKEL.weiss, DUNKEL.sGruen, DUNKEL.sRot } end   -- Status: Fläche / Schrift
  Z.CD = DUNKEL                  -- dunkle Tabelle auch im hellen Design (Studio-Plätze mit dunklem eigenem Hintergrund)
  if hell then
    if not HELL then HELL = farben(true) HELL.statusF = { HELL.grau, HELL.akzent, HELL.gruen, HELL.rot }
      HELL.statusS = { HELL.grau, HELL.weiss, HELL.sGruen, HELL.sRot } end
    Z.C = HELL
  else
    if not DUNKEL then DUNKEL = farben(false) end
    Z.C = DUNKEL
  end
  return Z.C
end

local function schriften()
  SCHRIFT = {}
  local kand = { FONT_XXS, FONT_XS, FONT_S, FONT_STD, FONT_L, FONT_XL, FONT_XXL }
  for i = 1, 7 do
    local f = kand[i]
    if f ~= nil then
      lcd.font(f)
      local _, h = lcd.getTextSize("0")
      local n = #SCHRIFT
      if n == 0 or h > SCHRIFT[n][2] then SCHRIFT[n + 1] = { f, h } SFO[n + 1], SHO[n + 1] = f, h end
    end
  end
end

-- Aufteilung für eine Fenstergrösse (wird im Kern je Grösse einmal gerechnet und gemerkt).
function Z.layout(W, H)
  if not Z.C then Z.design(false) end
  if not SCHRIFT then schriften() end
  -- Kompaktansicht: flaches Fenster (Ethos-Layout mit Kopf- und Fussleiste, X18RS 784 × 316 gemessen 20.11.2026)
  -- oder ein Fenster unter 400 × 250. Alles wird dann mit 0,72 der Fenstergrösse gezeichnet (wie im Konzept).
  local kompakt = H < W * 0.5 or W < 400 or H < 250
  local s = kompakt and min(W / 784, H / 316) * 0.72 or min(W / 800, H / 480)
  local klasse = W >= 700 and "L" or (W >= 560 and "M" or "S")
  local L = { W = W, H = H, s = s, klasse = klasse, klein = klasse == "S", kompakt = kompakt }
  L.tipp = 32                      -- Pixel: antippbare Flächen sind nie niedriger
  L.kh = floor((kompakt and 36 or 44) * s)   -- 0.10.0: Statusleiste 44, Kompakt-Leiste 36 wie Glider
  L.gp = max(3, floor(8 * s))      -- Abstand zwischen Kacheln
  L.y0 = L.kh + L.gp
  if not kompakt then              -- 0.10.0 (Bauart 1): Meldezeile unter dem Kopf wie Glider
    L.top = L.kh + floor(6 * s)
    L.mh = floor(26 * s)
    L.y0 = L.top + L.mh + L.gp
  end
  L.kr, L.kd1, L.kd2 = floor(6 * s), max(1, floor(1.5 * s)), max(2, floor(3 * s))   -- Kachel: Ecke, Rand, Alarmrand
  L.fi = {}
  return L
end

local function stufe(L, gr)
  local i = L.fi[gr]
  if i then return i end
  local ziel = gr * 1.25 * L.s + 0.5
  i = 1
  for k = 2, #SCHRIFT do
    if SCHRIFT[k][2] <= ziel then i = k end
  end
  L.fi[gr] = i
  return i
end

-- Text mit senkrechter Mitte ym. ausr: LEFT / RIGHT / CENTERED. maxB: passt der Text nicht, wird die Schrift
-- kleiner. fett: zweimal mit 1 Pixel Versatz. Rückgabe: Breite, Höhe.
function Z.text(L, x, ym, t, gr, farbe, ausr, maxB, fett)
  if t == nil then return 0, 0 end
  t = tostring(t)
  local i = L.fi[gr] or stufe(L, gr)
  FONT(SFO[i])
  local b = TSIZE(t)
  if maxB and b > maxB then
    while b > maxB and i > 1 do
      i = i - 1
      FONT(SFO[i])
      b = TSIZE(t)
    end
  end
  COLOR(farbe)
  local hh = SHO[i]
  x = floor(x)
  local y = floor(ym - hh / 2)
  ausr = ausr or LEFT
  lcd.drawText(x, y, t, ausr)
  if fett then lcd.drawText(x + 1, y, t, ausr) end
  return b, hh
end

function Z.breite(L, t, gr)
  FONT(SFO[L.fi[gr] or stufe(L, gr)])
  return (TSIZE(t))
end

function Z.rechteck(x, y, b, h, farbe)
  if b < 1 or h < 1 then return end
  COLOR(farbe)
  FRECT(floor(x), floor(y), floor(b + 0.5), floor(h + 0.5))
end

-- Rechteck mit runden Ecken (Ethos kennt keines: zwei Rechtecke und vier Kreise).
local rundG          -- dasselbe für schon ganzzahlige Masse (Z.kachel)
function Z.rund(x, y, b, h, r, farbe)
  return rundG(floor(x), floor(y), floor(b), floor(h), floor(r), farbe)
end
function rundG(x, y, b, h, r, farbe)
  if b < 1 or h < 1 then return end
  COLOR(farbe)
  local m = h < b and h or b
  if r * 2 + 1 > m then r = floor((m - 1) / 2) end
  if r < 2 then
    FRECT(x, y, b, h)
    return
  end
  FRECT(x + r, y, b - 2 * r, h)
  FRECT(x, y + r, b, h - 2 * r)
  local x2, y2 = x + b - r - 1, y + h - r - 1
  x, y = x + r, y + r
  FKREIS(x, y, r)
  FKREIS(x2, y, r)
  FKREIS(x, y2, r)
  FKREIS(x2, y2, r)
end

-- 0.10.0: dasselbe runde Rechteck vorbereitet (Z.rundVor einmal, Z.rundP in jedem Bild): spart Rundung und Prüfung.
function Z.rundVor(x, y, b, h, r)
  x, y, b, h, r = floor(x), floor(y), floor(b), floor(h), floor(r)
  if b < 1 or h < 1 then return { 0 } end
  local m = h < b and h or b
  if r * 2 + 1 > m then r = floor((m - 1) / 2) end
  if r < 2 then return { 1, x, y, b, h } end
  return { 2, x + r, y, b - 2 * r, h, x, y + r, b, h - 2 * r, x + r, y + r, x + b - r - 1, y + h - r - 1, r }
end
function Z.rundP(p, farbe)
  local a = p[1]
  if a == 0 then return end
  COLOR(farbe)
  FRECT(p[2], p[3], p[4], p[5])
  if a == 1 then return end
  FRECT(p[6], p[7], p[8], p[9])
  local x, y, x2, y2, r = p[10], p[11], p[12], p[13], p[14]
  FKREIS(x, y, r)
  FKREIS(x2, y, r)
  FKREIS(x, y2, r)
  FKREIS(x2, y2, r)
end

-- Kachel wie Heli RF; randFarbe gesetzt = dicker Rahmen (Alarm)
function Z.kachel(L, x, y, b, h, randFarbe)
  local r, d = L.kr, randFarbe and L.kd2 or L.kd1       -- Ecke und Randstärke (Z.layout, 0.10.0)
  x, y, b, h = floor(x), floor(y), floor(b), floor(h)
  rundG(x, y, b, h, r, randFarbe or Z.C.rand)
  rundG(x + d, y + d, b - 2 * d, h - 2 * d, r - d, Z.C.kachel)
end

-- Kreisbogen; Winkel in Grad, 0 = oben, im Uhrzeigersinn. Geht auch über 360 hinaus.
function Z.bogen(cx, cy, r1, r2, a0, a1, farbe)
  if a1 <= a0 then return end
  lcd.color(farbe)
  cx, cy, r1, r2 = floor(cx), floor(cy), floor(r1), floor(r2)
  if a0 >= 360 then a0, a1 = a0 - 360, a1 - 360 end
  if a1 > 360 then
    lcd.drawAnnulusSector(cx, cy, r1, r2, a0, 360)
    lcd.drawAnnulusSector(cx, cy, r1, r2, 0, a1 - 360)
  else
    lcd.drawAnnulusSector(cx, cy, r1, r2, a0, a1)
  end
end

-- Zahl mit dez Stellen: deutsch mit Komma, englisch mit Punkt. nil bleibt nil.
function Z.zahl(x, dez)
  if x == nil then return nil end
  local t = string.format("%." .. (dez or 0) .. "f", x)
  if t == "-0" then t = "0" end
  if dez and dez > 0 then
    local a, b = t:match("^(-?%d+)%.(%d+)$")
    if a and not Z.punkt then t = a .. "," .. b end
  end
  if (x >= 10000 or x <= -10000) and not Z.punkt then     -- deutsch ab 10 000: 98'400 (englisch ohne)
    local v, a, r = t:match("^(-?)(%d+)(.*)$")
    a = a:reverse():gsub("(%d%d%d)", "%1'"):reverse()
    if a:sub(1, 1) == "'" then a = a:sub(2) end
    t = v .. a .. r
  end
  return t
end

-- Sekunden als m:ss oder h:mm:ss.
function Z.zeit(sek)
  if sek == nil then return nil end
  local n = floor(sek)
  if n < 0 then n = 0 end
  if n >= 3600 then return string.format("%.0f:%02.0f:%02.0f", n // 3600, (n % 3600) // 60, n % 60) end
  return string.format("%.0f:%02.0f", n // 60, n % 60)
end

function Z.grund(L)
  lcd.color(Z.C.bg)
  lcd.drawFilledRectangle(0, 0, L.W, L.H)
end

-- Kurzer waagrechter Strich für «kein Wert». gr = Entwurfsgrösse.
function Z.strich(L, x, ym, gr, farbe, ausr)
  local b = floor(gr * 0.7 * L.s + 0.5)
  local d = max(2, floor(gr * 0.09 * L.s + 0.5))
  if ausr == CENTERED then x = x - b / 2 elseif ausr == RIGHT then x = x - b end
  Z.rechteck(x, ym - d / 2, b, d, farbe or Z.C.grau)
  return b
end

-- Text oder, wenn t nil ist, ein Strich. Jeder Messwert wird mit Z.wert gezeichnet.
function Z.wert(L, x, ym, t, gr, farbe, ausr, maxB, fett)
  if t == nil then return Z.strich(L, x, ym, gr, Z.C.grau, ausr) end
  return Z.text(L, x, ym, t, gr, farbe, ausr, maxB, fett)
end

local function stufenFarbe(st, sonst)
  if st == 2 then return Z.C.rot end
  if st == 1 then return Z.C.orange end
  return sonst
end
Z.stufenFarbe = stufenFarbe
local function stufenSchrift(st, sonst)          -- dieselbe Stufe als Schriftfarbe
  if st == 2 then return Z.C.sRot end
  if st == 1 then return Z.C.sOrange end
  return sonst
end
Z.stufenSchrift = stufenSchrift

-- Tacho-Kachel wie Heli RF: Bogen über 270°, unten 90° offen.
-- k = { titel, wert, einheit, anteil, farbe, unten, untenFarbe, st, akzent }
function Z.ring(L, x, y, b, h, k)
  local C, s = Z.C, L.s
  local alarm = k.st == 2
  Z.kachel(L, x, y, b, h, alarm and C.rot or nil)
  Z.rechteck(x + 8 * s, y, b - 16 * s, max(2, floor(2 * s)), alarm and C.rot or (k.akzent or C.akzent))
  Z.text(L, x + b / 2, y + 17 * s, k.titel, 14, C.titel, CENTERED, b - 12 * s)
  local r = min(b * 0.42, h * 0.33)
  local cx, cy, ra, ri = x + b / 2, y + 17 * s + 14 * s + r + 4 * s, r, r - 12 * s
  Z.bogen(cx, cy, ri, ra, 225, 495, C.spur)
  if k.anteil and k.anteil > 0 then Z.bogen(cx, cy, ri, ra, 225, 225 + min(1, k.anteil) * 270, k.farbe or C.gruen) end
  local gr = (k.wert and #k.wert > 3) and 34 or 42
  local _, hw = Z.wert(L, cx, cy - 6 * s, k.wert, gr, stufenSchrift(k.st, C.weiss), CENTERED, 2 * ri - 10 * s, true)
  Z.text(L, cx, cy - 6 * s + max(hw or 0, 20 * s) / 2 + 8 * s, k.einheit, 9, C.titel, CENTERED, 2 * ri - 10 * s, true)
  if k.unten then
    Z.text(L, x + b / 2, y + h - 17 * s, k.unten, 14, k.untenFarbe or C.weiss, CENTERED, b - 12 * s, true)
  else
    Z.strich(L, x + b / 2, y + h - 17 * s, 14, C.grau, CENTERED)
  end
end

-- Kleine Kachel wie Heli RF: Titel oben links, Wert gross rechts, Zusatz klein rechts unten.
-- k = { titel, wert, zusatz, farbe, st, links (kleiner Text unten links), linksFarbe, gr (Schrift des Werts),
--       balken (Anteil 0 … 1: Balken unten), balkenFarbe }
function Z.feld(L, x, y, b, h, k)
  local C, s = Z.C, L.s
  local alarm = k.st == 2
  Z.kachel(L, x, y, b, h, alarm and C.rot or nil)
  Z.rechteck(x, y + 6 * s, max(2, floor(4 * s)), h - 12 * s, stufenFarbe(k.st, C.akzent))
  Z.text(L, x + 14 * s, y + 16 * s, k.titel, 14, C.titel, LEFT, b - 22 * s)
  Z.wert(L, x + b - 10 * s, y + h * (k.balken and 0.42 or 0.50), k.wert, k.gr or 34, stufenSchrift(k.st, k.farbe or C.weiss), RIGHT, b - 24 * s, true)
  if k.balken then                                       -- grosses Feld: Balken über dem Zusatz
    local bh = max(6, floor(12 * s))
    local by = y + h - 34 * s - bh
    Z.rund(x + 14 * s, by, b - 28 * s, bh, 3 * s, C.spur)
    local f = max(0, min(1, k.balken))
    if f > 0 then Z.rund(x + 14 * s, by, max(2, (b - 28 * s) * f), bh, 3 * s, stufenFarbe(k.st, k.balkenFarbe or C.hblau)) end
  end
  if k.zusatz then Z.text(L, x + b - 10 * s, y + h - 15 * s, k.zusatz, 12, k.zusatzFarbe or C.titel, RIGHT, k.links and b * 0.5 or b - 24 * s) end
  if k.links then Z.text(L, x + 14 * s, y + h - 15 * s, k.links, 12, k.linksFarbe or C.gelb, LEFT, b * 0.45, true) end
end

-- Antippbare Fläche merken (beim Zeichnen); der Kern prüft damit die Berührungen.
function Z.ziel(w, id, x, y, b, h, arg)
  local n = (w.nZiele or 0) + 1
  w.nZiele = n
  local z = w.ziele[n] or {}
  z.id, z.x, z.y, z.b, z.h, z.arg = id, x, y, b, h, arg
  w.ziele[n] = z
end

-- Knopf mit Rand oder gefüllt; meldet seine Fläche als Ziel.
function Z.knopf(w, L, id, x, y, b, h, t, farbe, voll, gr, textFarbe, arg)
  local C, s = Z.C, L.s
  if voll then
    Z.rund(x, y, b, h, 6 * s, farbe)
  else
    Z.rund(x, y, b, h, 6 * s, farbe)
    local d = max(1, floor(1.5 * s))
    Z.rund(x + d, y + d, b - 2 * d, h - 2 * d, 6 * s - d, C.kachel)
  end
  local vf = farbe == C.rot and C.aufRot or C.dunkel
  Z.text(L, x + b / 2, y + h / 2, t, gr or 15, voll and vf or (textFarbe or farbe), CENTERED, b - 10 * s, true)
  if id then Z.ziel(w, id, x, y, b, h, arg) end
end

-- Pille wie Glider (Z.pille): gefüllt (Schrift schwarz, auf Rot aufRot) oder nur Rand (Schrift tf, sonst farbe)
function Z.pille(L, x, y, b, h, t, farbe, voll, gr, tf)
  local C = Z.C
  Z.rund(x, y, b, h, h / 2, farbe)
  if not voll then
    local d = max(1, floor(2 * L.s))
    Z.rund(x + d, y + d, b - 2 * d, h - 2 * d, h / 2 - d, C.kachel)
  end
  Z.text(L, x + b / 2, y + h / 2, t, gr, voll and (farbe == C.rot and C.aufRot or C.dunkel) or tf or farbe, CENTERED, b - h * 0.3)
end

local ZUSTAND_FARBE = { ok = "gruen", warnung = "orange", alarm = "rot" }
local ZUSTAND_SCHRIFT = { ok = "sGruen", warnung = "sOrange", alarm = "sRot" }

-- Seitenzähler: Seite 2 (Turbinen) gibt es nur bei mehr als einer Turbine, dann zählt die Flugliste als 2/2
local function zaehler(w)
  local zwei = (w.nTurb or 1) > 1
  local nr = (w.seite == 3 and not zwei) and 2 or w.seite
  return nr, zwei and 3 or 2
end

-- Meldezeile (Vorlage Glider): Alarm rot, Warnung orange (Grund im Klartext), sonst Hinweis bzw. Studio-Hinweis
local function meldung(w)
  local C = Z.C
  if w.stufe > 0 and w.grund then return w.grund, w.stufe == 2 and C.rot or C.orange, w.stufe == 2 and C.aufRot or C.dunkel end
  if w.hinweis then return w.hinweis, C.akzent, C.dunkel end
  local hw = w.sHinweis or w.sDauer
  if hw then return hw, C.spur, C.sOrange end
end

-- Senderakku als Zeichen (Vorlage Glider kopf.lua): Rahmen, Kappe, Füllung nach Spannung; gibt die linke Kante zurück
local function senderakku(L, v, x, mitte)
  local C, s = Z.C, L.s
  local bb, bh = 16 * s, 26 * s
  local lo, hi = 6.4, 8.4
  if system and system.voltageRange then
    local okr, l, h = pcall(system.voltageRange)
    if okr and type(l) == "number" and type(h) == "number" and h > l then lo, hi = l, h end
  end
  local voll = v.sender and max(0, min(1, (v.sender - lo) / (hi - lo))) or 0
  local fa = v.sender == nil and C.grau or (voll > 0.25 and C.gruen or C.rot)
  local y = mitte - bh / 2 + 3 * s
  Z.rund(x - bb, y, bb, bh - 3 * s, 3 * s, fa)
  Z.rund(x - bb + 2 * s, y + 2 * s, bb - 4 * s, bh - 7 * s, 2 * s, C.kachel)
  Z.rechteck(x - bb / 2 - 4 * s, y - 3 * s, 8 * s, 3 * s, fa)
  local fh = (bh - 11 * s) * voll
  if fh >= 1 then Z.rechteck(x - bb + 4 * s, y + bh - 7 * s - fh, bb - 8 * s, fh, fa) end
  return x - bb
end

-- Empfangsbalken aus RSSI (0 … 100), 4 Stufen (Vorlage Glider kopf.lua); gibt die linke Kante zurück
local function balken(L, v, x, mitte)
  local C, s = Z.C, L.s
  local r, st = v.rssi, 0
  if r then st = (r >= 75 and 4) or (r >= 55 and 3) or (r >= 40 and 2) or (r > 0 and 1) or 0 end
  for i = 4, 1, -1 do
    local h = (5 + 4 * i) * s
    Z.rechteck(x - 6 * s, mitte + 11 * s - h, 5 * s, h, i <= st and C.gruen or C.rand)
    x = x - 8 * s
  end
  return x + 2 * s
end

-- «!» der Studio-Datei, rechte Kante x, Mitte ym
local function ausruf(L, x, ym)
  local C, r = Z.C, 9
  lcd.color(C.orange)
  lcd.drawFilledCircle(floor(x - r), floor(ym), r)
  Z.text(L, x - r, ym, "!", 14, C.dunkel, CENTERED, nil, true)
end

-- Statusleiste und Meldezeile (0.10.0, Bauart 1, Code nach Glider Z.kopf): links Zustand, Turbine und bis zu zwei
-- eigene Schalter als Pillen, rechts Modellname, Empfang und Seite, darunter Alarm, Warnung oder Hinweis.
-- Kompaktansicht: schmale Leiste wie Glider (Laufzeit, Pillen, Empfang; Meldung ersetzt die Pillen).
function Z.kopf(w, L)
  if L.kompakt then return Z.leiste(w, L) end
  local C, s, W, T, v = Z.C, L.s, L.W, w.T, w.v
  local sb = L.kh
  Z.rechteck(0, 0, W, sb, C.kachel)
  local ph = max(22, floor(28 * s))
  local py = floor((sb - ph) / 2)
  local gr = ph * 0.92 / (1.25 * s)
  local ab = max(4, floor(6 * s))
  local x = 8 * s
  local function pille(t, farbe, voll, mind, tf)
    local b = max(mind or 0, Z.breite(L, t, gr) + ph * 0.8)
    Z.pille(L, x, py, b, ph, t, farbe, voll, gr, tf)
    x = x + b + ab
  end
  local zf = C[ZUSTAND_FARBE[w.zustand] or "grau"]
  local voll = not (w.stufe == 2 and w.blink)        -- Alarm blinkt: gefüllt / nur Rand
  pille(T[w.zustand] or "", zf, voll, 112 * s, C[ZUSTAND_SCHRIFT[w.zustand] or "grau"])
  local p = w.pille or 1                             -- Turbine: AUS grau, START Akzent, LÄUFT grün, ABSCHALTUNG rot
  pille(({ T.pAus, T.pStart, T.pLaeuft, T.pAbsch })[p], C.statusF[p], p == 2 or p == 3, nil, C.statusS[p])
  local c = w.cfg
  if not L.klein then
    for i = 1, 2 do
      local n = c["sw" .. i .. "Name"]
      local a = v["sw" .. i]
      if c["sw" .. i] and type(n) == "string" and n ~= "" and a ~= nil then pille(n, a and C.akzent or C.grau, a, nil, C.weiss) end
    end
  end

  -- rechts (Aufbau wie Glider kopf.lua): ganz rechts der Seitenzähler, davor Senderakku und Empfangsbalken als Zeichen
  -- (bleiben wie bis 0.9.0), dann Laufzeit und Modellname als Text; zu eng: zuerst der Modellname weg
  local nr, n = zaehler(w)
  local mitte = sb / 2
  local xr = W - 10 * s
  xr = xr - Z.text(L, xr, mitte, (L.klein and "" or (T["seite" .. w.seite] .. " ")) .. nr .. "/" .. n, 16, C.neben, RIGHT) - 14 * s
  xr = senderakku(L, v, xr, mitte) - 14 * s
  xr = balken(L, v, xr, mitte) - 14 * s
  local a = w.akt
  local zt = Z.zeit(a and a[2] or 0)
  local rest = xr - x - 8 * s                       -- Platz rechts neben den Pillen
  local zb = Z.text(L, xr, mitte, zt, 16, C.weiss, RIGHT, max(40, rest))
  rest = rest - zb - 16 * s
  if not L.klein and rest > 40 then Z.text(L, xr - zb - 16 * s, mitte, tostring(w.modell or w.name), 16, C.weiss, RIGHT, rest) end

  local mt, mf, tf = meldung(w)
  if mt then
    Z.rund(L.gp, L.top, W - 2 * L.gp, L.mh, 8 * s, mf)
    Z.text(L, W / 2, L.top + L.mh / 2, mt, 16, tf, CENTERED, W - 2 * L.gp - 16 * s)
  end
end

-- Schmale Leiste der Kompaktansicht (Vorlage Glider kompakt.lua, leiste): links Laufzeit, rechts Empfang, dazwischen
-- Zustand und Turbine als Pillen; Alarm, Warnung oder Hinweis ersetzen die Pillen. Modell und Senderakku zeigt Ethos.
function Z.leiste(w, L)
  local C, s, W, T, v = Z.C, L.s, L.W, w.T, w.v
  local sb = L.kh
  Z.rechteck(0, 0, W, sb, C.kachel)
  local x = 8 * s
  local a = w.akt
  local zt = Z.zeit(a and a[2] or 0)
  Z.text(L, x, sb / 2, zt, 22, C.weiss, LEFT)
  x = x + Z.breite(L, zt, 22) + 12 * s
  local rt = v.rssi and ((L.klein and "" or (T.empfang .. " ")) .. string.format("%.0f %s", v.dbm and v.rssi - 120 or v.rssi, v.dbm and "dBm" or "dB")) or nil
  local rb = 0
  if rt then
    rb = Z.breite(L, rt, 16)
    Z.text(L, W - 8 * s, sb / 2, rt, 16, C.weiss, RIGHT)
  end
  local rest = W - 8 * s - rb - 12 * s                  -- rechte Kante für Pillen und Meldung
  if w.sAusruf and not (w.sHinweis or w.sDauer) then           -- «!» der Studio-Datei links vom Empfang
    ausruf(L, rest, sb / 2)
    rest = rest - 24
  end
  local ph = max(18, floor(sb - 10 * s))
  local py = floor((sb - ph) / 2)
  local gr = ph * 0.92 / (1.25 * s)
  local mt, mf, tf = meldung(w)
  if mt and rest - x > 40 then
    Z.rund(x, py, rest - x, ph, ph / 2, mf)
    Z.text(L, x + (rest - x) / 2, sb / 2, mt, 16, tf, CENTERED, rest - x - 12 * s)
    return
  end
  local ab = max(4, floor(6 * s))
  local function pille(t, fb, voll, mind, tf2)
    local b = max(mind or 0, Z.breite(L, t, gr) + ph * 0.8)
    if x + b > rest then b = rest - x end
    if b < ph * 1.5 then return end
    Z.pille(L, x, py, b, ph, t, fb, voll, gr, tf2)
    x = x + b + ab
  end
  local zf = C[ZUSTAND_FARBE[w.zustand] or "grau"]
  pille(T[w.zustand] or "", zf, not (w.stufe == 2 and w.blink), 90 * s, C[ZUSTAND_SCHRIFT[w.zustand] or "grau"])
  local p = w.pille or 1
  pille(({ T.pAus, T.pStart, T.pLaeuft, T.pAbsch })[p], C.statusF[p], p == 2 or p == 3, nil, C.statusS[p])
end

-- «!» der Studio-Datei (bis zum nächsten Modellwechsel), sobald kein Studio-Hinweis mehr steht. Wie Glider:
-- Vollbild rechts in der Meldezeile (nur wenn sie leer ist), kompakt in der Leiste links vom Empfang (Z.leiste).
function Z.studioHinweis(w, L)
  if L.kompakt or not w.sAusruf or w.sHinweis or w.sDauer or meldung(w) then return end
  ausruf(L, L.W - L.gp - 4, L.top + L.mh / 2)
end

-- Rückfragen: Titel, Zeile, Text Ja, Ziel Ja, Text Nein, Ziel Nein (Namen aus texte.lua)
local DIALOG = {
  loeschen = { "qLoeschen", "qLoeschenZ", "jaLoeschen", "ja_loeschen", "abbrechen", "abbrechen" },
  liste = { "qListe", "qListeZ", "jaLoeschen", "ja_liste", "abbrechen", "abbrechen" },
}

function Z.dialog(w, L)
  local d = DIALOG[w.dialog]
  if d == nil then
    w.dialog = nil
    return
  end
  local C, s, W, H, T = Z.C, L.s, L.W, L.H, w.T
  lcd.color(C.abdunkeln)
  lcd.drawFilledRectangle(0, 0, W, H)
  local b, h = min(W - 16, max(470 * s, 400)), min(H - 8, max(200 * s, 140))
  local x, y = (W - b) / 2, (H - h) / 2
  Z.rund(x, y, b, h, 12 * s, C.hblau)
  Z.rund(x + 2, y + 2, b - 4, h - 4, 11 * s, C.bg)
  local titel = T[d[1]]
  if w.dialog == "loeschen" then titel = string.format(titel, tostring(w.wahl or "")) end
  local kb, kh = (b - 66 * s) / 2, max(46 * s, L.tipp)
  local ky = y + h - kh - max(20 * s, 8)
  local yt = y + max(44 * s, 22)
  Z.text(L, W / 2, yt, titel, 26, C.weiss, CENTERED, b - 30 * s, true)
  Z.text(L, W / 2, (yt + ky) / 2 + 4 * s, T[d[2]], 15, C.titel, CENTERED, b - 30 * s)
  Z.ziel(w, "aussen", 0, 0, W, H)                 -- solange die Frage offen ist, wirkt sonst nichts
  Z.knopf(w, L, d[6], x + 22 * s, ky, kb, kh, T[d[5]], C.akzent, false, 15, C.weiss)
  Z.knopf(w, L, d[4], x + 44 * s + kb, ky, kb, kh, T[d[3]], C.gruen, true, 15, nil, w.dialog == "loeschen" and w.wahl or nil)
end

-- Fenster «Letzte Statuswechsel» (Feld STATUS antippen): Laufzeit und Text, neueste oben, Knopf SCHLIESSEN
function Z.statusListe(w, L)
  local C, s, W, H, T = Z.C, L.s, L.W, L.H, w.T
  local GF = C.statusS
  lcd.color(C.abdunkeln)
  lcd.drawFilledRectangle(0, 0, W, H)
  local b, h = min(W - 16, max(520 * s, 400)), min(H - 8, max(330 * s, 200))
  local x, y = (W - b) / 2, (H - h) / 2
  Z.rund(x, y, b, h, 12 * s, C.hblau)
  Z.rund(x + 2, y + 2, b - 4, h - 4, 11 * s, C.bg)
  Z.text(L, x + 20 * s, y + max(26 * s, 16), T.statusListe, 18, C.gelb, LEFT, b - 40 * s, true)
  local kh = max(40 * s, L.tipp)
  local ky = y + h - kh - max(12 * s, 6)
  local y0 = y + max(50 * s, 30)
  local l = w.wechsel or {}
  local zh = (ky - y0 - 4 * s) / 5
  if #l == 0 then Z.text(L, W / 2, (y0 + ky) / 2, T.keineWechsel, 16, C.neben, CENTERED, b - 40 * s) end
  for i = #l, 1, -1 do
    local e = l[i]
    local yy = y0 + (#l - i) * zh + zh / 2
    Z.text(L, x + 20 * s, yy, Z.zeit(e[1]), 16, C.titel, LEFT, b * 0.2)
    Z.text(L, x + b * 0.26, yy, e[2], 18, GF[e[3]] or C.weiss, LEFT, b * 0.7, true)
  end
  Z.ziel(w, "aussen", 0, 0, W, H)
  local kb = min(b - 40 * s, max(220 * s, 140))
  Z.knopf(w, L, "abbrechen", (W - kb) / 2, ky, kb, kh, T.schliessen, C.akzent, false, 15, C.weiss)
end

return Z
