-- Jet: zeichnet die Plätze einer Ansicht aus der Studio-Datei (Lua-Studio-Format v1, Abschnitte 6.3 und 7; Format 2:
-- Schmuck (Linien, Rahmen, Texte) über die Referenz studio_symbole.lua in w.sym; Symbole gibt es seit 0.6.0 nicht mehr).
-- Wird nur geladen, wenn zur Fenstergrösse eine Studio-Ansicht passt. Rechnet nichts aus: Werte kommen aus
-- studio.lua (M.wert), Zustände aus den Grenzen (kern.lua bzw. studio.lua), Min/Max/Mittel und Kurven aus M.wecke.
-- Ersetzt nur Seite 1; Seiten 2 (Elektrik), 3 (Läufe) und 4 (Turbinen) bleiben wie ohne Studio-Datei.
-- Linie (0.13.0): Kachel Radius 8 / Rand 1 (Alarm 3), Balken links bzw. Streifen oben nach Entscheid 2, Ring nur in
-- den zwei Grössen der Linie, Zählertaste x 6–198, y 434–474.
local A = {}
local floor, max, min = math.floor, math.max, math.min

-- Farben der Studio-Datei: im wakeup vorgerechnet und fürs geltende Design gesetzt (t.c, studio.lua M.design)
local function rgb(t, sonst)
  if t then return t.c or lcd.RGB(t[1], t[2], t[3]) end
  return sonst
end

-- Entwurfsgrösse für Z.text aus einer gewünschten Pixelhöhe (Z.text rechnet gr × 1,25 × L.s)
local function gr(L, px) return max(6, px / (1.25 * L.s)) end

local function zahlText(Z, x, dez, eh, s)
  if x == nil then return nil end
  if s == "laufzeit" then return Z.zeit(x) end
  local t = Z.zahl(x, dez)
  if eh and eh ~= "" then t = t .. " " .. eh end
  return t
end

-- Farbe des Werts: Alarm/Warnung (Grenze des Werts) vor Farbstufen vor Grundfarbe
local function farbeVon(q, st, x, C)
  if st == 2 then if q.farbeAlarm then local f = rgb(q.farbeAlarm) return f, f end return C.rot, C.sRot end
  if st == 1 then if q.farbeWarn then local f = rgb(q.farbeWarn) return f, f end return C.orange, C.sOrange end
  if q.stufen and x then
    local f = nil
    for _, s in ipairs(q.stufen) do if x >= s.ab then f = s.farbe end end
    if f then f = rgb(f) return f, f end
  end
  if q.farbe then local f = rgb(q.farbe) return f, f end
  return C.hblau, C.weiss                              -- Akzent nur als Fläche, Schrift Haupttext
end

local NUR = false   -- 0.10.0: true = nur vorbereiten (wakeup, A.vorbereiten), nichts zeichnen

-- Kachel: Rand und Innenfläche einmal je Platz vorbereitet (q.KA, 0.10.0), normal und Alarm (dicker Rand)
-- Linie: Radius 8, Rand 1 px, bei Alarm 3 px
local function kachel(Z, L, q, st, C)
  local K = q.KA
  if K == nil then
    local s = L.s
    local r = floor(8 * s)
    local d1, d2 = 1, max(2, floor(3 * s + 0.5))
    K = { Z.rundVor(q.x, q.y, q.b, q.h, r), Z.rundVor(q.x + d1, q.y + d1, q.b - 2 * d1, q.h - 2 * d1, r - d1),
      Z.rundVor(q.x + d2, q.y + d2, q.b - 2 * d2, q.h - 2 * d2, r - d2) }
    q.KA = K
  end
  if NUR then return end
  if st == 2 then
    Z.rundP(K[1], rgb(q.farbeAlarm, C.rot))
    Z.rundP(K[3], rgb(q.hintergrund, C.kachel))
  else
    Z.rundP(K[1], C.rand)
    Z.rundP(K[2], rgb(q.hintergrund, C.kachel))
  end
end

-- Ring nur in den zwei Grössen der Linie (Aussenradius 66 / Strich 12 oder 48 / 9). Rückgabe: Radius, Strich,
-- Raum oben und unten; nil = keine passt (der Platz zeigt den Wert dann als Zahl)
local function ringGroesse(L, b, h)
  local s = L.s
  for _, r in ipairs({ { 66, 12, 32, 28 }, { 48, 9, 24, 22 } }) do
    local ra = r[1] * s
    if h - (r[3] + r[4]) * s >= ra * 1.71 and b >= 2 * ra + 12 * s then return ra, r[2] * s, r[3] * s, r[4] * s end
  end
  return nil
end

local function zusatzText(w, q, Z, dez, eh)
  if q.zusatz == "keine" then return nil end
  local z = w.studio.zx[q.w]
  if z == nil then return nil end
  local x, vor = z[2], "MAX "
  if q.zusatz == "min" then x, vor = z[1], "MIN " elseif q.zusatz == "mittel" then x, vor = (z[4] > 0 and z[3] / z[4] or nil), "Ø " end
  if x == nil then return nil end
  return vor .. zahlText(Z, x, dez, eh, q.s)
end

-- Statustext und Farbe der ECU (Schriftfarbe der Gruppe wie Seite 1); Abschaltung: rot mit Grund
local function statusTF(w, C)
  local tb = w.tb[1]
  local t = tb.text or (tb.code ~= nil and string.format(w.T.code, tostring(tb.code))) or nil
  local f = (C.statusS or {})[tb.gruppe or 0] or C.weiss
  if w.absch then
    f = C.sRot
    if w.absch[2] then t = w.absch[2] elseif w.absch[3] then t = w.T.pAbsch end
    if w.absch[1] > 1 then t = "T" .. w.absch[1] .. " " .. tostring(t) end
  end
  return t, f
end

-- 0.5.4 (gleich wie Electric 0.7.4): steht die Einheit schon im Titel? Nur als eigenes Wort: davor Anfang, Leerzeichen
-- oder Klammer, danach Ende, Leerzeichen, Klammer oder «%» («Kraftstoff %» ja, «Höhe max» bei «m» nein).
local function imTitel(titel, eh)
  if type(titel) ~= "string" or eh == "" then return false end
  local e = eh:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")
  return (" " .. titel .. " "):find("[%s%(%[]" .. e .. "[%s%)%]%%]") ~= nil
end
A.imTitel = imTitel

local function zeichnePlatz(w, L, Z, q, ST, i)
  local C = q.C or Z.C           -- 0.8.0: Tabelle des Platzes (dunkler eigener Hintergrund im hellen Design: dunkle)
  -- 0.5.2: die reservierte Läufe-Taste im Vollbild 800 × 480 überdeckt keinen Platz: Platz kürzen. Linie: Zählertaste
  -- x 6–198, y 434–474 (früher x 8–240, y 432–472).
  -- 0.10.0: einmal je Platz entschieden (q.kurzQ = gekürzte Kopie oder false), nicht in jedem Bild neu geprüft
  local k = q.kurzQ
  if k == nil then
    k = false
    if L.W == 800 and L.H == 480 and q.x < 198 and q.y + q.h > 428 and q.x + q.b > 6 then
      k = {}
      for n, v in pairs(q) do k[n] = v end
      if q.y < 428 - 30 then k.h = 428 - q.y
      elseif q.x + q.b > 240 then k.b, k.x = q.x + q.b - 204, 204 end
      if k.roh then
        local r = {}
        for n, v in pairs(k.roh) do r[n] = v end
        r.x, r.y, r.b, r.h = k.x, k.y, k.b, k.h
        k.roh = r
      end
    end
    q.kurzQ = k
  end
  if k then q = k end
  local x0, y0, b, h = q.x, q.y, q.b, q.h
  if q.art == "leer" then kachel(Z, L, q, nil, C) return end
  local d = q.darst
  -- 0.13.0 (Linie, Befehlsgrenze 10 000): Wert, Stufe, Farben und Texte rechnet A.werte im wakeup (q.V), der paint
  -- zeichnet nur. Fehlen sie noch (erstes Bild), rechnet sie der paint einmal selbst.
  local V = q.V
  if NUR or V == nil then
    V = V or {}
    local x, eh, dez, name = ST.wert(w, q.w, q.art, q.s, w.sp)
    local u = q.art == "lua" and ST.WERTE[q.s].u
    local st = u and w.st[u] or w.studio.st[q.w]
    if q.s == "status" and w.absch then st = 2 end       -- Abschaltung: rot bis die Turbine wieder läuft
    local xa = x                                        -- angezeigte Zahl; Empfang am dBm-Empfänger wie Seite 1
    if x and ((q.s == "empfang" and w.v.dbm) or (q.s == "empfang_2" and w.v.dbm2)) then xa, eh = x - 120, "dBm"
    elseif x and eh == "dB" and ((q.s == "empfang" and w.v.rssiProz) or (q.s == "empfang_2" and w.v.rssi2Proz)) then eh = "%" end
    V.fg, V.ft = farbeVon(q, st, x, C)                  -- Fläche / Schrift
    local titel = q.titel or name
    -- 0.10.0: feste Masse des Platzes einmal rechnen und merken (q.P). Neu nur, wenn sich Titel oder Einheit ändern
    -- (Sprache, dBm-Empfänger). Die Fenstergrösse ist je Ansicht fest.
    local P = q.P
    if P == nil or P.titel ~= titel or P.eh ~= eh then
      P = { titel = titel, eh = eh }
      local th = min(18, max(9, h * 0.2))               -- Titelhöhe in Pixeln
      local pad = max(4, floor(6 * L.s))
      -- Format 2 (studio_symbole.lua): ohne Symbole (0.6.0); Einheit klein am Wert, ausser wenn
      -- die Referenz es so sagt. Bei Laufzeit (Zeit) und Status gibt es keine Einheit.
      local ein, amWert, ehA = 0, true, eh
      local SY = w.sym
      if SY and q.roh then
        local zeitOderStatus = q.s == "laufzeit" or d == "status"
        -- 0.5.2: keine grosse, fette Einheit im Kopf. «fett» gilt wie «Einheit am Wert» (klein);
        -- steht die Einheit schon im Titel (z. B. «Kraftstoff %»), entfällt sie ganz.
        local r = {}
        for k2, v in pairs(q.roh) do r[k2] = v end
        if r.einheitZeigen == "fett" then r.einheitZeigen = true end
        r._einheit = nil
        ein, amWert = SY.platz(r)                        -- 0.6.0: keine Symbole mehr (Entscheid User 22.11.)
        if not amWert or zeitOderStatus or (eh ~= "" and imTitel(titel, eh)) then ehA = "" end
      end
      P.ehA, P.th, P.pad, P.gt = ehA, th, pad, gr(L, th)
      P.tx = max(floor((L.kompakt and 12 or 16) * L.s), ein)   -- Titel links: rechts vom Balken links (Linie)
      P.tb = max(8, b - P.tx - pad)                     -- Titel links: verfügbare Breite (nie negativ)
      P.tcx = x0 + (P.tx + b - pad) / 2                 -- Titel mittig: Mitte der freien Breite
      local lo = q.min or (q.art == "lua" and ST.WERTE[q.s][4]) or 0
      local hi = q.max or (q.art == "lua" and ST.WERTE[q.s][5]) or 100
      if hi <= lo then hi = lo + 1 end
      P.lo, P.hi = lo, hi
      P.gw = gr(L, min(h * 0.42, 52))                   -- Wertschrift «zahl»
      P.vy1 = y0 + pad + th + (h - 2 * pad - th - th) / 2 -- Wertmitte «zahl» mit / ohne Zusatzzeile
      P.vy0 = y0 + pad + th + (h - 2 * pad - th) / 2
      if d == "ring" then P.ra, P.sw, P.rob, P.run = ringGroesse(L, b, h) end
      local s = L.s                                     -- Balken links (Linie), fertig gerundet
      if L.kompakt then P.bl = { floor(x0 + 3 * s), floor(y0 + 8 * s), max(2, floor(3 * s + 0.5)), floor(h - 16 * s + 0.5) }
      else P.bl = { floor(x0 + 4 * s), floor(y0 + 10 * s), max(2, floor(4 * s + 0.5)), floor(h - 20 * s + 0.5) } end
      q.P = P
    end
    local ehA = P.ehA
    V.x, V.dez, V.st = x, dez, st
    V.fehlt = (q.art == "sensor" or q.art == "kanal") and w.studio.quellen[q.w] == false
    V.wert = V.fehlt and "---" or zahlText(Z, xa, dez, ehA, q.s)
    V.zahl = V.fehlt and "---" or (x ~= nil and (q.s == "laufzeit" and Z.zeit(x) or Z.zahl(xa, dez)) or nil)
    V.zt = zusatzText(w, q, Z, dez, ehA)
    V.an = x and max(0, min(1, (x - P.lo) / (P.hi - P.lo))) or nil
    V.bf = st and Z.stufenFarbe(st, C.gruen) or C.akzent   -- Balken links / Streifen oben nach Entscheid 2
    if q.s == "status" then V.sT, V.sF = statusTF(w, C) end
    q.V = V
    if NUR then kachel(Z, L, q, st, C) return end   -- Rand und Innenfläche vorbereiten (q.KA), zeichnet nichts
  end
  local P = q.P
  local x, st, fg, ft, fehlt, wert, zt, anteil = V.x, V.st, V.fg, V.ft, V.fehlt, V.wert, V.zt, V.an
  local titel = P.titel
  kachel(Z, L, q, st, C)
  if d == "ring" and not P.ra then d = "zahl" end       -- Linie: passt keine der zwei Ringgrössen, als Zahl
  if d ~= "ring" and d ~= "balken_s" then
    local bl = P.bl
    lcd.color(V.bf)
    lcd.drawFilledRectangle(bl[1], bl[2], bl[3], bl[4])
  end
  local eh = P.ehA
  local th, pad, tx, tb, tcx, gt, lo, hi = P.th, P.pad, P.tx, P.tb, P.tcx, P.gt, P.lo, P.hi

  if d == "status" then
    Z.text(L, x0 + tx, y0 + pad + th / 2, titel, gt, C.titel, LEFT, tb)
    -- Statustext der ECU in der Farbe seiner Gruppe (aus grau, Start blau, läuft grün, Fehler rot), wie Seite 1
    local t, f = nil, C.grau
    if q.s == "status" then t, f = V.sT, V.sF end
    Z.wert(L, x0 + b / 2, y0 + (h + th) / 2 + pad / 2, t, gr(L, min(h * 0.4, 34)), f, CENTERED, b - 2 * pad, true)

  elseif d == "ring" then
    -- Linie: feste Ringgrösse, Titel mittig oben, Zahl 42/34 (kleiner Ring 24/20), Einheit 9 darunter, Zusatz
    -- mittig unten, Streifen oben nach Entscheid 2
    local s = L.s
    local ra, sw, ob, un = P.ra, P.sw, P.rob, P.run
    local gross = ra > 60 * s
    Z.rechteck(x0 + 10 * s, y0 + 3 * s, b - 20 * s, max(2, floor((gross and 4 or 3) * s + 0.5)), V.bf)
    Z.text(L, x0 + b / 2, y0 + (gross and 19 or 14) * s, titel, gross and 14 or 12, st == 2 and C.titelAlarm or C.titel, CENTERED, b - 16 * s)
    local cx = x0 + b / 2
    local cy = y0 + ob + ra + (h - ob - un - ra * 1.71) / 2
    Z.bogen(cx, cy, ra - sw, ra, 225, 495, C.spur)
    if anteil and anteil > 0 then Z.bogen(cx, cy, ra - sw, ra, 225, 225 + anteil * 270, fg) end
    local zahl = V.zahl
    local lang = zahl and #zahl > 3
    local zg = gross and (lang and 34 or 42) or (lang and 20 or 24)
    local vy = cy - 4 * s
    local _, hw = Z.wert(L, cx, vy, zahl, zg, st and st > 0 and ft or C.weiss, CENTERED, 2 * (ra - sw) - 6 * s, true)
    if eh ~= "" and q.s ~= "laufzeit" then
      Z.text(L, cx, vy + max(hw or 0, 16 * s) / 2 + (gross and 9 or 7) * s, eh, 9, C.titel, CENTERED, 2 * (ra - sw) - 10 * s)
    end
    if zt then Z.text(L, cx, y0 + h - (gross and 16 or 12) * s, zt, gross and 12 or 10, C.titel, CENTERED, b - 16 * s) end

  elseif d == "balken_w" then
    Z.text(L, x0 + tx, y0 + pad + th / 2, titel, gt, C.titel, LEFT, max(8, b * 0.5 - (tx - pad)))
    local bh = max(6, floor(h * 0.22))
    local by = y0 + h - pad - bh - (zt and th or 0)
    local vh = by - (y0 + pad + th) - pad
    Z.wert(L, x0 + b - pad, y0 + pad + th / 2 + max(0, vh - th) / 2, wert, gr(L, max(th, min(vh + th, 44))), ft, RIGHT, b * 0.55, true)
    Z.balken(L, x0 + pad, by, b - 2 * pad, bh, anteil, fg)      -- wie die Preset-Balken: Spur als Rahmen, Füllung 2 px innen
    if zt then Z.text(L, x0 + b - pad, y0 + h - pad - th / 2, zt, gt, C.gelb, RIGHT, b - 2 * pad) end

  elseif d == "balken_s" then
    Z.text(L, tcx, y0 + pad + th / 2, titel, gt, C.titel, CENTERED, tb)
    local vh = min(30, max(12, h * 0.16))
    local zh = zt and th or 0
    local bt = y0 + 2 * pad + th
    local bhoch = y0 + h - pad - vh - zh - pad - bt
    local bb = min(b * 0.4, 40)
    local bx = x0 + (b - bb) / 2
    if bhoch > 4 then
      Z.rund(bx, bt, bb, bhoch, 3, C.spur)                     -- Spur als Rahmen, Füllung 2 px innen
      if anteil and anteil > 0 then local f = max(2, (bhoch - 4) * anteil) Z.rund(bx + 2, bt + bhoch - 2 - f, bb - 4, f, 2, fg) end
    end
    Z.wert(L, x0 + b / 2, y0 + h - pad - zh - vh / 2, wert, gr(L, vh), ft, CENTERED, b - 2 * pad, true)
    if zt then Z.text(L, x0 + b / 2, y0 + h - pad - th / 2, zt, gt, C.gelb, CENTERED, b - 2 * pad) end

  elseif d == "kurve" then
    Z.text(L, x0 + tx, y0 + pad + th / 2, titel, gt, C.titel, LEFT, max(8, b * 0.5 - (tx - pad)))
    Z.wert(L, x0 + b - pad, y0 + pad + th / 2, wert, gr(L, th * 1.3), ft, RIGHT, b * 0.48, true)
    local px, py, pb, ph = x0 + pad, y0 + 2 * pad + th, b - 2 * pad, h - 3 * pad - th - (zt and th or 0)
    if ph > 4 then
      Z.rechteck(px, py + ph, pb, 1, C.linie)
      local K = w.studio.kurven[i]
      if K and K.n > 0 then
        local n = K.voll and 120 or K.n
        -- Befehle in paint: höchstens 60 Linien je Kurve (jeder zweite Punkt, der neueste immer), je Punkt nur
        -- zweimal floor (gemessen: 16 Plätze mit 2 vollen Kurven vorher ~12 500 Befehle für die Kurven)
        local sp = n > 80 and 3 or (n > 40 and 2 or 1)   -- höchstens 40 Linien je Kurve
        local dx, rng, p, basis = pb / 119, hi - lo, K.p, K.voll and K.n or 0
        lcd.color(fg)
        local lx, ly = nil, nil
        for j = (n - 1) % sp + 1, n, sp do
          local v = p[(basis + j - 1) % 120 + 1]                  -- älteste zuerst
          if v then
            local a = (v - lo) / rng
            if a < 0 then a = 0 elseif a > 1 then a = 1 end
            local sx, sy = floor(px + (120 - n + j - 1) * dx), floor(py + ph - a * ph)
            if lx then lcd.drawLine(lx, ly, sx, sy) end
            lx, ly = sx, sy
          else
            lx = nil
          end
        end
      end
    end
    if zt then Z.text(L, x0 + b - pad, y0 + h - pad - th / 2, zt, gt, C.gelb, RIGHT, b - 2 * pad) end

  else                                                   -- "zahl"
    Z.text(L, x0 + tx, y0 + pad + th / 2, titel, gt, C.titel, LEFT, tb)
    Z.wert(L, x0 + b - pad, zt and P.vy1 or P.vy0, wert, P.gw, fg, RIGHT, b - 2 * pad, true)
    if zt then Z.text(L, x0 + b - pad, y0 + h - pad - th / 2, zt, gt, C.gelb, RIGHT, b - 2 * pad) end
  end

  -- antippbar wie im eingebauten Standard
  if q.w == "lua:laeufe" then Z.ziel(w, "liste_seite", x0, y0, b, h)
  elseif q.w == "lua:status" then Z.ziel(w, "status", x0, y0, b, h) end
end

-- 0.10.0 (Befehlsgrenze 10 000, Lehre Electric): feste Masse der Plätze und den umgerechneten Schmuck nicht beim
-- ersten paint rechnen, sondern vorher im wakeup, n Plätze je Aufruf. Gibt true zurück, sobald die Ansicht bereit ist
-- (ans.bereit); bis dahin zeichnet der Kern die Ansicht nicht.
function A.vorbereiten(w, L, Z, ans, ST, n)
  local SY = w.sym
  if SY and ans.roh and SY.vorbereiten and not SY.vorbereiten(ans.roh, ans.sk) then return false end
  local i = ans.vorb or 1
  local bis = i + n - 1
  local pl = ans.plaetze
  NUR = true
  while i <= bis and i <= #pl do
    pcall(zeichnePlatz, w, L, Z, pl[i], ST, i)
    i = i + 1
  end
  NUR = false
  ans.vorb = i
  if i > #pl then ans.bereit = true end
  return ans.bereit
end

-- 0.13.0 (Linie): Werte, Stufen, Farben und Texte der Plätze einer fertigen Ansicht im wakeup rechnen (q.V), der
-- paint zeichnet nur (Befehlsgrenze). Aufruf im Bild-Takt des Kerns (alle 0,2 s), je Aufruf höchstens n Plätze der
-- Reihe nach: bei 16 Plätzen und n = 8 ist jeder Wert spätestens nach 0,4 s neu.
function A.werte(w, L, Z, ans, ST, n)
  local pl = ans.plaetze
  local m = #pl
  if m == 0 then return end
  local i = ans.wi or 0
  NUR = true
  for _ = 1, math.min(n, m) do
    i = i % m + 1
    pcall(zeichnePlatz, w, L, Z, pl[i], ST, i)
  end
  NUR = false
  ans.wi = i
end

function A.zeichne(w, L, Z, ans, ST)
  local SY = w.sym
  if SY then                                             -- Format 2: Schmuck nach dem Hintergrund, vor den Plätzen
    SY.bildAnfang()
    if ans.roh then SY.deko(ans.roh, 0, 0, Z.C.titel, ans.sk) end
  end
  for i, q in ipairs(ans.plaetze) do
    local ok, e = pcall(zeichnePlatz, w, L, Z, q, ST, i)
    if not ok and not w.platzFehler then
      w.platzFehler = true
      print(tostring(w.name) .. ": Fehler beim Zeichnen von " .. tostring(q.w) .. ": " .. tostring(e))
    end
  end
  -- reservierte Fläche im Vollbild 800 × 480: Zahl der Läufe (öffnet die Flugliste), wie im eingebauten Standard
  if L.W == 800 and L.H == 480 then
    local C, T = Z.C, w.T
    local r = 0                                          -- 0.5.2: Streifen unter gekürzten Plätzen frei (kein Schmuck)
    for _, q in ipairs(ans.plaetze) do
      local k = q.kurzQ
      if k and k.h < q.h and k.x + k.b > r then r = k.x + k.b end
    end
    if r > 0 then Z.rechteck(0, 428, r + 2, 52, C.bg) end
    local n = w.dauer.laeufe or 0
    Z.zaehler(w, L, 6, 434, 192, 40, n == 1 and T.lauf1 or string.format(T.laeufe, string.format("%.0f", n)), "liste_seite")
  end
  if SY and SY.nochZuZeichnen() and lcd.invalidate then lcd.invalidate() end   -- Masken/Texte für das nächste Bild
end

return A
