-- Jet: Zeichen-Baukasten. Die gemeinsamen Bausteine der Linie (Raster, Farben, Ring, Kachel, Grossfeld, Balken,
-- Pille, Knopf, Zählertaste, Rückfrage …) kommen aus linie.lua (wörtliche Kopie, nie ändern); hier steht nur, was Jet
-- allein braucht: Farben des ECU-Status, Turbinen-Pille (Entscheid 9 A), Kompaktleiste, Meldezeile mit Studio-Hinweis,
-- Rückfragen, Statusliste und vorbereitete runde Rechtecke für die Studio-Plätze. Zeichnet nur, rechnet nichts aus.
local f, e = loadfile("linie.lua")
if not f then error(e, 0) end
local Z = f()
local floor, max, min = math.floor, math.max, math.min
local FRECT, FKREIS, COLOR = lcd.drawFilledRectangle, lcd.drawFilledCircle, lcd.color

-- Farben des ECU-Status je Gruppe (1 aus, 2 Start, 3 läuft, 4 Fehler): statusF = Fläche (Balken links im Feld
-- STATUS), statusS = Schrift (Statustext, Statusliste, Seite Turbinen). linie.lua kopiert die Farben bei jedem
-- Designwechsel in dieselbe Tabelle Z.C; die zwei Listen werden darum hier nach jedem Wechsel neu gebaut.
local function statusFarben(C)
  if not C then return end
  C.statusF = { C.grau, C.akzent, C.gruen, C.rot }
  C.statusS = { C.grau, C.weiss, C.sGruen, C.sRot }
end
local designL = Z.design
-- Design setzen (true = hell). Gibt wie früher die Farbtabelle zurück (kern.lua merkt sie je Widget als w.C).
function Z.design(hell)
  designL(hell)
  statusFarben(Z.C)
  statusFarben(Z.CD)
  return Z.C
end
local layoutL = Z.layout
function Z.layout(W, H)
  if not (Z.C and Z.C.statusF) then Z.design(Z.hell) end
  return layoutL(W, H)
end

-- Turbinen-Pille nach Entscheid 9 A (wie die Antriebspille der anderen Luas): AUS grüner Rand, START oranger Rand,
-- LÄUFT gefüllt in Akzent, ABSCHALTUNG roter Rand. Ohne Telemetrie bleibt der Text, die Pille wird grau;
-- ABSCHALTUNG bleibt rot. Schrift auf dem Rand in der Schriftfarbe (hell dunkler, dunkel wie der Rand).
-- Rückgabe wie kopf.lua M.status: Text, Farbe, gefüllt, Schriftfarbe. Gilt für Kopfleiste und Kompaktleiste.
function Z.turbine(w, T, C)
  local p = w.pille or 1
  local t = (p == 2 and T.pStart) or (p == 3 and T.pLaeuft) or (p == 4 and T.pAbsch) or T.pAus
  if p ~= 4 and not (w.v and w.v.tele) then return t, C.grau, false, C.grau end
  if p == 3 then return t, C.akzent, true, nil end
  if p == 2 then return t, C.orange, false, C.sOrange end
  if p == 4 then return t, C.rot, false, C.sRot end
  return t, C.gruen, false, C.sGruen
end

-- Rundes Rechteck vorbereitet (Z.rundVor einmal, Z.rundP in jedem Bild): spart Rundung und Prüfung im paint
-- (Studio-Plätze, ansicht.lua; Befehlsgrenze 10 000).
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

local ZUSTAND_FARBE = { ok = "gruen", warnung = "orange", alarm = "rot" }

-- Meldezeile: Alarm rot, Warnung orange (Grund im Klartext), sonst Hinweis bzw. Studio-Hinweis
local function meldung(w)
  local C = Z.C
  if w.stufe > 0 and w.grund then return w.grund, w.stufe == 2 and C.rot or C.orange, w.stufe == 2 and C.aufRot or C.dunkel end
  if w.hinweis then return w.hinweis, C.akzent, C.dunkel end
  local hw = w.sHinweis or w.sDauer
  if hw then return hw, C.grundHinweis, C.hinweisSchrift end
end

-- «!» der Studio-Datei, rechte Kante x, Mitte ym
local function ausruf(L, x, ym)
  local C, r = Z.C, 9
  lcd.color(C.orange)
  lcd.drawFilledCircle(floor(x - r), floor(ym), r)
  Z.text(L, x - r, ym, "!", 14, C.dunkel, CENTERED, nil, true)
end

-- Kopfleiste und Meldezeile im Vollbild: kopf.lua (gemeinsam für alle Luas). Hier bleibt nur, was Jet zusätzlich
-- zeigt: Abschaltung ohne aktiven Grenzwert (rot) und Hinweise der Studio-Datei, wenn kopf.lua (KOPF.meldung) in der
-- Meldezeile nichts zeigt.
function Z.meldungRest(w, L)
  if (w.nAktiv or 0) > 0 or w.hinweis then return end
  local mt, mf, tf = meldung(w)
  if mt then
    local s, W = L.s, L.W
    Z.rund(L.gp, L.top, W - 2 * L.gp, L.mh, 8 * s, mf)
    Z.text(L, W / 2, L.top + L.mh / 2, mt, 16, tf, CENTERED, W - 2 * L.gp - 16 * s)
  end
end

-- Kompaktleiste nach der Linie (784 × 316): y 0–36, links die Laufzeit, dann die Pillen (26 hoch, Zustand mindestens
-- 90 breit, blinkt bei Alarm wie im Vollbild; Turbinen-Pille nach Entscheid 9 A), rechts der Empfang. Eine Warnung,
-- ein Alarm oder ein Hinweis ersetzt die Pillen durch eine breite Pille mit dem Grund. Kein Seitenzähler (blättern mit
-- Wischen und Drehrad). Modell und Senderakku zeigt Ethos.
function Z.leiste(w, L)
  local C, s, W, T, v = Z.C, L.s, L.W, w.T, w.v
  local sb = L.kh
  Z.rechteck(0, 0, W, sb, C.kachel)
  local x = 8 * s
  local a = w.akt
  local zt = Z.zeit(a and a[2] or 0)
  Z.text(L, x, sb / 2, zt, 18, C.weiss, LEFT, nil, true)
  x = x + Z.breite(L, zt, 18) + 12 * s
  local rt = v.rssi and ((v.rssiVfr and "VFR " or "RSSI ") .. string.format("%.0f %s", v.dbm and v.rssi - 120 or v.rssi, v.dbm and "dBm" or (v.rssiProz and "%" or "dB"))) or nil
  local rb = 0
  if rt then
    rb = Z.breite(L, rt, 15)
    Z.text(L, W - 8 * s, sb / 2, rt, 15, C.weiss, RIGHT)
  end
  local rest = W - 8 * s - rb - 12 * s                  -- rechte Kante für Pillen und Meldung
  if w.sAusruf and not (w.sHinweis or w.sDauer) then    -- «!» der Studio-Datei links vom Empfang
    ausruf(L, rest, sb / 2)
    rest = rest - 24
  end
  local ph = max(18, floor(26 * s))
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
  pille(T[w.zustand] or "", C[ZUSTAND_FARBE[w.zustand] or "grau"], not (w.stufe == 2 and w.blink), 90 * s)
  local t, fb, voll, tf2 = Z.turbine(w, T, C)
  pille(t, fb, voll, nil, tf2)
end

-- «!» der Studio-Datei (bis zum nächsten Modellwechsel), sobald kein Studio-Hinweis mehr steht: im Vollbild rechts
-- in der Meldezeile (nur wenn sie leer ist), kompakt in der Leiste links vom Empfang (Z.leiste).
function Z.studioHinweis(w, L)
  if L.kompakt or not w.sAusruf or w.sHinweis or w.sDauer or meldung(w) then return end
  ausruf(L, L.W - L.gp - 4, L.top + L.mh / 2)
end

-- Rückfragen: Titel, Zeile, Text Ja, Ziel Ja, Text Nein, Ziel Nein (Namen aus texte.lua)
local DIALOG = {
  loeschen = { "qLoeschen", "qLoeschenZ", "jaLoeschen", "ja_loeschen", "abbrechen", "abbrechen" },
  liste = { "qListe", "qListeZ", "jaLoeschen", "ja_liste", "abbrechen", "abbrechen" },
  anlegen = { "qAnlegen", nil, "jaAnlegen", "ja_anlegen", "abbrechen", "abbrechen" },
}

-- Rückfrage nach der Linie (Z.rueckfrage): links Abbrechen, rechts Ja
function Z.dialog(w, L)
  local d = DIALOG[w.dialog]
  if d == nil then
    w.dialog = nil
    return
  end
  local T, s = w.T, L.s
  local titel = T[d[1]]
  if w.dialog == "loeschen" then titel = string.format(titel, tostring(w.wahl or "")) end
  local zeile = d[2] and T[d[2]] or ""
  if w.dialog == "anlegen" then                    -- Namen, so viele ins Fenster passen, Rest als «+n»
    titel = string.format(titel, tostring(#(w.anlegenListe or {})))
    local l = w.anlegenText or {}
    local mb = min(L.W - 16, max(460 * s, 400)) - 30 * s
    zeile = ""
    for k = #l, 1, -1 do
      zeile = table.concat(l, ", ", 1, k) .. (k < #l and ("  +" .. (#l - k)) or "")
      if Z.breite(L, zeile, 15) <= mb then break end
    end
  end
  Z.rueckfrage(w, L, titel, zeile, T[d[5]], d[6], T[d[3]], d[4], w.dialog == "loeschen" and w.wahl or nil)
end

-- Fenster wie die Rückfrage (Linie): abgedunkelter Hintergrund, Radius 14, Rand 2 in Akzent. Rückgabe x, y, b, h.
function Z.fenster(L, bMin, hMin, b0, h0)
  local C, s, W, H = Z.C, L.s, L.W, L.H
  lcd.color(C.abdunkeln)
  lcd.drawFilledRectangle(0, 0, W, H)
  local b, h = min(W - 16, max(b0 * s, bMin)), min(H - 8, max(h0 * s, hMin))
  local x, y = (W - b) / 2, (H - h) / 2
  Z.rund(x, y, b, h, 14 * s, C.akzent)
  Z.rund(x + 2, y + 2, b - 4, h - 4, 14 * s - 2, C.bg)
  return x, y, b, h
end

-- Fenster «Letzte Statuswechsel» (Feld STATUS antippen): Laufzeit und Text, neueste oben. Knöpfe SENSOREN ANZEIGEN
-- (Telemetrie-Check, diagnose.lua), SENSOREN ANLEGEN (anlegen.lua, mit Rückfrage) und SCHLIESSEN als Nebenknöpfe.
function Z.statusListe(w, L)
  local C, s, W, T = Z.C, L.s, L.W, w.T
  local GF = C.statusS
  local x, y, b, h = Z.fenster(L, 400, 200, 520, 330)
  Z.text(L, x + 20 * s, y + max(26 * s, 16), T.statusListe, 18, C.weiss, LEFT, b - 40 * s, true)
  local kh = max(40 * s, L.tipp)
  local ky = y + h - kh - max(14 * s, 6)
  local y0 = y + max(50 * s, 30)
  local l = w.wechsel or {}
  local zh = (ky - y0 - 4 * s) / 5
  if #l == 0 then Z.text(L, W / 2, (y0 + ky) / 2, T.keineWechsel, 16, C.titel, CENTERED, b - 40 * s) end
  for i = #l, 1, -1 do
    local e = l[i]
    local yy = y0 + (#l - i) * zh + zh / 2
    Z.text(L, x + 20 * s, yy, Z.zeit(e[1]), 16, C.titel, LEFT, b * 0.2)
    Z.text(L, x + b * 0.26, yy, e[2], 18, GF[e[3]] or C.weiss, LEFT, b * 0.7, true)
  end
  Z.ziel(w, "aussen", 0, 0, W, L.H)
  local g = 10 * s
  local kb = (b - 40 * s - 2 * g) / 3
  local kx = x + 20 * s
  local kurz = W < 700                             -- unter 700 breit: lange Texte passen nicht in ein Drittel
  Z.knopf(w, L, "telemetrie", kx, ky, kb, kh, kurz and T.telemetrieK or T.telemetrie, C.titel, false, 15, C.weiss)
  Z.knopf(w, L, "anlegen", kx + kb + g, ky, kb, kh, kurz and T.anlegenK or T.anlegen, C.titel, false, 15, C.weiss)
  Z.knopf(w, L, "abbrechen", kx + 2 * (kb + g), ky, kb, kh, T.schliessen, C.titel, false, 15, C.weiss)
end

return Z
