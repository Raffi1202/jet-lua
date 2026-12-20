-- Jet: Seite 1 (Hauptseite) im Raster der Linie. Vollbild: oben vier Ringe, unten links das Grossfeld STATUS und die
-- Zählertaste (Läufe), rechts sechs Kacheln. Kompaktfenster: oben vier Ringe, unten acht Felder (STATUS, Feld 1–6,
-- Läufe). Was in welchem Ring und Feld steht, wählt man im Menü (Nummern wie in felder.lua, INHALT).
-- Eine Seite zeichnet nur: Werte kommen aus w.v, Texte aus w.T. Die Inhalte rechnet S.vorbereiten im wakeup.
local S = {}
local floor, max, min = math.floor, math.max, math.min

local ZZ   -- Baukasten (zeichnen.lua), in inhalt gesetzt
local function ganz(x) return x and ZZ.tsd(ZZ.zahl(x)) or nil end   -- ganze Zahl, deutsch ab 10 000 mit Apostroph

-- Bei mehreren Turbinen: «T2» hinter dem kritischsten Wert
local function tn(w, k)
  local n = w.v.krit and w.v.krit[k]
  return n and (" T" .. n) or ""
end

-- Inhalt Nummer n: { titel, wert (ohne Einheit), einheit, anteil, farbe, unten, untenFarbe, st, akzent, wertFarbe }
-- Linie: genau ein Leerzeichen vor der Einheit. Streifen und Balken (akzent) nach Entscheid 2: grün, wenn der Wert
-- überwacht wird (w.st hat einen Eintrag; Warnung und Alarm färben dann orange und rot), sonst in Akzent.
-- feldE: Einheit, die in der Kachel hinter den Wert kommt (nil = einheit; "" = keine, z. B. Drehzahl, Laufzeit).
local function inhalt(w, Z, n, klein, schmal)
  ZZ = Z
  local v, c, T, C, st = w.v, w.cfg, w.T, Z.C, w.st
  local function mx(x, e) return x and (T.hoechst .. " " .. x .. e) or nil end
  local function ak(x) return x ~= nil and C.gruen or C.akzent end
  if n == 1 then
    local maxR = (c.maxRpm or 0) > 0 and c.maxRpm or max(v.sollHoch or 0, v.rpmHoch or 0, 1)
    local unten = v.soll and (T.soll .. " " .. ganz(v.soll)) or mx(ganz(v.rpmHoch), "")
    return { titel = T.t1, wert = ganz(v.rpm), einheit = T.umin, feldE = "", anteil = v.rpm and v.rpm / maxR,
      farbe = C.akzent, unten = unten, akzent = C.akzent }
  elseif n == 2 then
    return { titel = T.t2 .. tn(w, "egt"), wert = ganz(v.egt), einheit = "°C", anteil = v.egt and (v.egt - 350) / 450,
      farbe = Z.stufenFarbe(st.egt, C.gruen), unten = mx(ganz(v.egtHoch), " °C"), st = st.egt, akzent = ak(st.egt) }
  elseif n == 3 then
    local unten, uf = v.mlRest and string.format(T.rest, ganz(v.mlRest)) or nil, nil
    if v.tankFehlt then unten, uf = T.tankEinst, C.sOrange
    elseif v.ml and v.mlRest == nil then unten = ganz(v.ml) .. " ml" end
    return { titel = (klein and T.t3k or T.t3) .. tn(w, "proz"), wert = ganz(v.proz), einheit = "%",
      anteil = v.proz and v.proz / 100, farbe = Z.stufenFarbe(st.kraft, C.gruen), unten = unten, untenFarbe = uf,
      st = st.kraft, akzent = ak(st.kraft) }
  elseif n == 4 then
    local lv = w.ECU_LEER_VOLL[c.ecuArt or 1] or w.ECU_LEER_VOLL[1]
    local z = max(1, c.ecuZellen or 2)
    return { titel = T.t4 .. tn(w, "ecu"), wert = v.ecu and Z.zahl(v.ecu, 1), einheit = "V",
      anteil = v.ecu and (v.ecu / z - lv[1]) / (lv[2] - lv[1]), farbe = Z.stufenFarbe(st.ecu, C.gruen),
      unten = v.ecuTief and (T.tiefst .. " " .. Z.zahl(v.ecuTief, 1) .. " V"), st = st.ecu, akzent = ak(st.ecu) }
  elseif n == 5 then
    local t = w.tb[1]
    local text = t.text or (t.code ~= nil and string.format(T.code, tostring(t.code))) or nil
    local g = t.gruppe or 0
    local st5 = nil
    if w.absch then
      st5 = 2
      if w.absch[2] then text = w.absch[2] elseif w.absch[3] then text = w.T.pAbsch end
      if w.absch[1] > 1 then text = "T" .. w.absch[1] .. " " .. tostring(text) end
    end
    local unten = nil
    if w.akt and g == 3 then unten = string.format(T.seit, Z.zeit(w.akt[2] or 0)) end
    return { titel = T.t5, wert = text, einheit = "", feldE = "", st = st5, unten = unten,
      wertFarbe = C.statusS[g] or C.weiss, status = true, akzent = C.statusF[g] or C.akzent }
  elseif n == 6 then
    local a = w.akt
    return { titel = T.t6, wert = ganz(v.fluss), einheit = "ml/min", anteil = v.fluss and v.fluss / 1000,
      farbe = C.akzent, akzent = C.akzent, unten = a and a[3] and string.format(T.verbr, ganz(a[3])) or nil }
  elseif n == 7 then
    local pw = v.pumpePW
    local wert = v.pumpe and (pw and ganz(v.pumpe * 100) or Z.zahl(v.pumpe, 2))
    local hoch = v.pumpeHoch and (pw and (ganz(v.pumpeHoch * 100) .. " PW") or (Z.zahl(v.pumpeHoch, 2) .. " V"))
    return { titel = T.t7, wert = wert, einheit = pw and "PW" or "V", anteil = v.pumpe and v.pumpe / 3, farbe = C.akzent,
      unten = hoch and (T.hoechst .. " " .. hoch), akzent = C.akzent }
  elseif n == 8 then
    return { titel = T.t8, wert = ganz(v.schub), einheit = "N", anteil = v.schub and v.schub / max(1, v.schubHoch or 1),
      farbe = C.akzent, unten = mx(ganz(v.schubHoch), " N"), akzent = C.akzent }
  elseif n == 9 then
    local e = (w.dz.hoehe or 0) > 0 and 1 or 0
    return { titel = T.t9, wert = v.hoehe and Z.zahl(v.hoehe, e), einheit = "m",
      anteil = v.hoehe and v.hoehe / max(1, (w.g.hoeheA or 150) * 1.2), farbe = Z.stufenFarbe(st.hoehe, C.akzent),
      unten = mx(ganz(v.hoeheHoch), " m"), st = st.hoehe, akzent = ak(st.hoehe) }
  elseif n == 10 then
    return { titel = T.t10, wert = ganz(v.speed), einheit = "km/h",
      anteil = v.speed and v.speed / max(1, w.g.speedA or 400), farbe = Z.stufenFarbe(st.speed, C.akzent),
      unten = mx(ganz(v.speedHoch), " km/h"), st = st.speed, akzent = ak(st.speed) }
  elseif n == 11 then
    -- Linie: Empfang in der Form «Art Wert Einheit». Wert mit Einheit gross, die Art (VFR, RSSI) in der Zusatzzeile,
    -- dahinter der tiefste Wert; die Empfängerspannung (falls da) links unten
    local d0 = v.dbm and 120 or 0
    local eh = v.dbm and "dBm" or (v.rssiProz and "%" or "dB")
    local art = v.rssiVfr and "VFR" or "RSSI"
    local unten = v.rssi and art or nil
    if unten and v.rssiTief and not (klein or schmal) then unten = unten .. "  " .. T.tiefst .. " " .. ganz(v.rssiTief - d0) end
    local stx = st.rssi
    if st.rx and (stx == nil or st.rx > stx) then stx = st.rx end
    return { titel = T.t11, wert = v.rssi and ganz(v.rssi - d0), einheit = eh,
      anteil = v.rssi and v.rssi / 100, farbe = Z.stufenFarbe(stx, C.gruen), unten = unten, st = stx,
      links = v.rx and ("RX " .. Z.zahl(v.rx, 1) .. " V"), akzent = ak(stx) }
  elseif n == 12 then
    return { titel = T.t12, wert = ganz(v.gas), einheit = "%", anteil = v.gas and v.gas / 100,
      farbe = C.akzent, akzent = C.akzent }
  elseif n == 13 then
    return { titel = T.t13, wert = ganz(v.welle), einheit = T.umin, feldE = "",
      anteil = v.welle and v.welle / max(1, v.welleHoch or 1), farbe = C.akzent, unten = mx(ganz(v.welleHoch), ""),
      akzent = C.akzent }
  elseif n == 14 then
    return { titel = T.t14, wert = v.strom and Z.zahl(v.strom, 1), einheit = "A", anteil = v.strom and v.strom / 10,
      farbe = C.akzent, akzent = C.akzent }
  elseif n == 15 then
    local a = w.akt
    return { titel = T.t15, wert = Z.zeit(a and a[2] or 0), einheit = "", anteil = a and a[2] and a[2] / 900,
      farbe = C.akzent, akzent = C.akzent }
  elseif n == 16 then
    return { titel = T.t16, wert = ganz(v.mlRest) or ganz(v.ml), einheit = "ml",
      anteil = v.proz and v.proz / 100, farbe = Z.stufenFarbe(st.kraft, C.gruen), st = st.kraft, akzent = ak(st.kraft) }
  elseif n == 17 then
    return { titel = T.t17, wert = v.rx and Z.zahl(v.rx, 1), einheit = "V", anteil = v.rx and v.rx / 8.4,
      farbe = Z.stufenFarbe(st.rx, C.gruen), unten = v.rxTief and (T.tiefst .. " " .. Z.zahl(v.rxTief, 1) .. " V"),
      st = st.rx, akzent = ak(st.rx) }
  elseif n == 18 then                                  -- 0.12.0 zweiter Empfänger
    local d0 = v.dbm2 and 120 or 0
    local eh = v.dbm2 and "dBm" or (v.rssi2Proz and "%" or "dB")
    return { titel = T.t18, wert = v.rssi2 and ganz(v.rssi2 - d0), einheit = eh,
      anteil = v.rssi2 and v.rssi2 / 100, farbe = Z.stufenFarbe(st.rssi2, C.gruen), st = st.rssi2,
      unten = v.rssi2 and (v.rssi2Vfr and "VFR" or "RSSI"), akzent = ak(st.rssi2) }
  elseif n == 19 then
    return { titel = T.t19, wert = v.rx2 and Z.zahl(v.rx2, 1), einheit = "V", anteil = v.rx2 and v.rx2 / 8.4,
      farbe = Z.stufenFarbe(st.rx2, C.gruen), st = st.rx2, akzent = ak(st.rx2) }
  end
  return nil
end

-- Inhalt der Ringe und Kacheln im wakeup vorbereiten (S.vorbereiten), der paint zeichnet nur (Befehlsgrenze mit
-- Kopfleiste). tachoK / feldK geben die fertige Tabelle für Z.ring / Z.feld zurück, false = leere Kachel.
local function tachoK(w, Z, L, n)
  local k = inhalt(w, Z, n, L.klein or L.kompakt, L.W < 700)   -- schmal: ohne MIN beim Empfang (passt neben RX nicht)
  if k == nil then return false end
  if k.status then k.anteil = nil end                -- Status als Ring: Text in der Mitte, kein Bogen
  return k
end

local function feldK(w, Z, L, n, gross)
  local k = inhalt(w, Z, n, L.klein or L.kompakt, L.W < 700)   -- schmal: ohne MIN beim Empfang (passt neben RX nicht)
  if k == nil then return false end
  local e = k.feldE or k.einheit
  local wert = k.wert
  if wert and e and e ~= "" then wert = wert .. " " .. e end
  local zusatz, links = k.unten, k.links
  -- Kleine Kompaktfenster (630 x 258, 472 x 210): Zusatzzeile kurz (nur die ersten zwei Wörter, z. B. «MAX 0,92»,
  -- «2460 ml») und nur oben rechts neben dem Titel. links = "" hält unten links besetzt, damit Z.feld sie nicht
  -- neben den Wert setzt (dort überdeckt sie ihn); passt sie oben nicht, fällt sie weg. STATUS «seit …» passt.
  if L.kompakt and L.W < 700 and n ~= 5 and zusatz and not links then
    zusatz = zusatz:match("^(%S+ %S+)") or zusatz
    if L.W < 520 then                                  -- 472 x 210: MAX/MIN als Pfeil (sonst passt es nicht)
      local T = w.T
      local a, z = zusatz:match("^(%S+) (%S+)$")
      if a == T.hoechst or a == T.tiefst then        -- Zahl ohne Tausender-Apostroph (wie EN), sonst passt «↑121'000» nicht
        zusatz = (a == T.hoechst and "↑" or "↓") .. z:gsub("'", "")
      end
      if k.titel == T.t9 then k.titel = T.t9k end     -- EN «ALTITUDE» liess bei grosser Höhe keinen Platz
    end
    links = ""
  elseif L.kompakt and L.W < 520 and n == 5 and zusatz then
    zusatz = zusatz:match("(%S+)$") or zusatz          -- 472 x 210: STATUS nur «4:13» (EN «since» überdeckte den Wert)
  end
  return { titel = k.titel, wert = wert, zusatz = zusatz, zusatzFarbe = k.untenFarbe, farbe = k.wertFarbe,
    st = k.st, akzent = k.akzent, links = links, gross = gross, gr = gross and 34 or nil, n = n }
end

-- Aufruf im wakeup (kern.lua, Bild-Takt): alle Plätze der Seite in w.kz (t1 … t4, fG = STATUS, f1 … f6)
function S.vorbereiten(w, Z, L)
  local c = w.cfg
  local kz = w.kz
  if not kz then kz = {} w.kz = kz end
  for i = 1, 4 do kz["t" .. i] = tachoK(w, Z, L, c["t" .. i] or 0) end
  kz.fG = feldK(w, Z, L, 5, not L.kompakt)
  for i = 1, 6 do kz["f" .. i] = feldK(w, Z, L, c["f" .. i] or 0) end
end

local function tacho(w, L, Z, x, y, b, h, platz)
  local k = w.kz and w.kz[platz]
  if not k then                                       -- leer oder noch nicht vorbereitet (erstes Bild)
    Z.kachel(L, x, y, b, h)
    return
  end
  Z.ring(L, x, y, b, h, k)
  if k.status then Z.ziel(w, "status", x, y, b, h) end
end

local function feld(w, L, Z, x, y, b, h, platz)
  local k = w.kz and w.kz[platz]
  if not k then
    Z.kachel(L, x, y, b, h)
    return
  end
  Z.feld(L, x, y, b, h, k)
  if k.n == 5 then Z.ziel(w, "status", x, y, b, h) end   -- STATUS antippen: letzte Statuswechsel
end

-- Zahl der Läufe (antippen öffnet die Seite Läufe): im Vollbild die Zählertaste, im Kompaktfenster das letzte Feld
local function laeufe(w, L, Z, x, y, b, h, alsFeld)
  local C, T = Z.C, w.T
  local n = w.dauer.laeufe or 0
  local t = Z.tsd(string.format("%.0f", n))
  if alsFeld then
    Z.feld(L, x, y, b, h, { titel = T.laufListe, wert = t, akzent = C.akzent })
    Z.ziel(w, "liste_seite", x, y, b, h)
  else
    Z.zaehler(w, L, x, y, b, h, n == 1 and T.lauf1 or string.format(T.laeufe, t), "liste_seite")
  end
end

-- Kompaktfenster 784 × 316: vier Ringe (y 41, 144 hoch), darunter zwei Reihen mit je vier Feldern (58 hoch);
-- das erste Feld ist STATUS, das letzte der Zähler der Läufe
local function kompakt(w, L, Z)
  local H, g = L.H, L.gp
  local y1 = L.y0
  local b1 = L.spB
  for i = 1, 4 do tacho(w, L, Z, Z.spalte(L, i), y1, b1, L.ringH, "t" .. i) end
  local y2 = y1 + L.ringH + g
  local hf = (H - y2 - 2 * g) / 2
  local liste = { "fG", "f1", "f2", "f3", "f4", "f5", "f6" }
  for i = 1, 8 do
    local x, y = Z.spalte(L, (i - 1) % 4 + 1), y2 + ((i - 1) // 4) * (hf + g)
    if i == 8 then laeufe(w, L, Z, x, y, b1, hf, true) else feld(w, L, Z, x, y, b1, hf, liste[i]) end
  end
end

-- Vollbild 800 × 480: Ringreihe (196 hoch) über 4 Spalten; darunter Spalte 1 Grossfeld STATUS und Zählertaste
-- (40 hoch), Spalten 2–4 sechs Kacheln in zwei Reihen
function S.zeichne(w, L, Z)
  if L.kompakt then return kompakt(w, L, Z) end
  local H, g, s = L.H, L.gp, L.s
  local y1 = L.y0
  local b1 = L.spB
  for i = 1, 4 do tacho(w, L, Z, Z.spalte(L, i), y1, b1, L.ringH, "t" .. i) end
  local y2 = y1 + L.ringH + g
  local h2 = H - y2 - g
  local fh = max(floor(40 * s), L.tipp)
  feld(w, L, Z, g, y2, b1, h2 - fh - g, "fG")
  laeufe(w, L, Z, g, H - g - fh, b1, fh, false)
  local hf = (h2 - g) / 2
  for i = 1, 6 do
    local col, row = (i - 1) % 3, (i - 1) // 3
    feld(w, L, Z, Z.spalte(L, col + 2), y2 + row * (hf + g), b1, hf, "f" .. i)
  end
end

return S
