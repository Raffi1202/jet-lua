-- Jet: Seite 2 «Elektrik» nach der Linie (Konzept Abschnitt 4). Oben die Akkus (je Akku eine Spalte: ECU-Akku,
-- Empfängerakku, Empfängerakku 2), mit Zellensensor ein Balken je Zelle, sonst ein waagrechter Balken mit %.
-- Unten der Empfang, je Empfänger eine Spalte (RX1, RX2) mit höchstens drei Zeilen: gesamt (VFR), 2,4 GHz (RSSI),
-- 900 MHz; nur Zeilen mit zugeordnetem Sensor. Vollbild: Akku-Zone y 82 bis 322, Empfang y 328 bis 474.
-- Kompaktfenster: Akku-Zone y 41 bis 191, Empfang y 196 bis 311. Texte und Farben rechnet S.vorbereiten im wakeup.
local S = {}
local floor, max, min = math.floor, math.max, math.min

local function hoechst(a, b)
  if a == nil then return b end
  if b == nil then return a end
  return a > b and a or b
end

local function zellFarbe(Z, u, gw, ga)
  if ga and u < ga then return Z.C.rot end
  if gw and u < gw then return Z.C.orange end
  return Z.C.gruen
end

-- eine Akku-Spalte vorbereiten: { titel, u, zellen = {{text, anteil, farbe, schrift}}, anteil, farbe, proz, links,
-- rechts, st }. zn/nz: Zellen des Zellensensors (nz = 0: keiner), n0: Zellenzahl aus dem Menü (nur für den Titel)
local function akku(Z, titel, u, zn, nz, n0, gw, ga, lv, anteil, st, tief, T)
  local C = Z.C
  local n = nz > 0 and nz or n0
  local k = { titel = titel .. ((n and n > 0) and (" " .. string.format("%.0f", n) .. "S") or ""),
    u = u and (Z.zahl(u, 1) .. " V"), st = st, rechts = tief and (T.tiefst .. " " .. Z.zahl(tief, nz > 0 and 2 or 1) .. " V") }
  if nz > 0 then
    local z, lo, hi = {}, nil, nil
    for i = 1, nz do
      local x = zn[i] or 0
      if lo == nil or x < lo then lo = x end
      if hi == nil or x > hi then hi = x end
      local f = zellFarbe(Z, x, gw, ga)
      z[i] = { Z.zahl(x, 2), max(0, min(1, (x - lv[1]) / (lv[2] - lv[1]))), f,
        f == C.gruen and C.weiss or (f == C.rot and C.sRot or C.sOrange) }
    end
    k.zellen = z
    k.links = "Δ " .. Z.zahl(hi - lo, 2) .. " V"
    k.rechts = T.tiefst .. " " .. Z.zahl(lo, 2) .. " V"   -- mit Zellen: tiefste Zelle (wie Konzept)
  else
    k.anteil = anteil and max(0, min(1, anteil))
    k.proz = anteil and (string.format("%.0f", max(0, min(1, anteil)) * 100) .. " %")
    k.farbe = Z.stufenFarbe(st, C.gruen)
  end
  return k
end

-- Empfangszeile: { name, wert, anteil, farbe, klein (MIN), st }
local function zeile(Z, T, name, x, d0, e, tief, st)
  return { name, x and (string.format("%.0f", x - d0) .. " " .. e), x and max(0, min(1, x / 100)),
    Z.stufenFarbe(st, Z.C.gruen), tief and (T.tiefst .. " " .. string.format("%.0f", tief - d0)), st }
end

-- Zeilen eines Empfängers: gesamt (VFR), sonst die RSSI-Quelle als 2,4 GHz (bzw. «RSSI», wenn kein 900 MHz da
-- ist), dann 900 MHz. Der Balken zeigt den Wert, auf den der Alarm schaut.
local function empfaenger(Z, T, q, x, vfr, prozQ, dbm, tief, st, q9, x9, dbm9, tief9)
  local z = {}
  if q or x then
    if vfr or prozQ then
      z[#z + 1] = zeile(Z, T, vfr and "VFR" or "RSSI", x, 0, "%", tief, st)
    else
      local d0 = dbm and 120 or 0
      z[#z + 1] = zeile(Z, T, (q9 or x9) and T.e24 or "RSSI", x, d0, dbm and "dBm" or "dB", tief, st)
    end
  end
  if q9 or x9 then
    local d0 = dbm9 and 120 or 0
    z[#z + 1] = zeile(Z, T, T.e900, x9, d0, dbm9 and "dBm" or "dB", tief9, nil)
  end
  return z
end

function S.vorbereiten(w, Z, L)
  local v, c, T, g, st = w.v, w.cfg, w.T, w.g, w.st
  local sp = {}
  -- ECU-Akku (bei mehreren Turbinen der tiefste): Zellen des Zellensensors, sonst ein Balken nach Akkuart
  local lv = w.ECU_LEER_VOLL[c.ecuArt or 1] or w.ECU_LEER_VOLL[1]
  local zE = max(1, c.ecuZellen or 2)
  local ew, ea = (c.ecuW or 0) > 0 and c.ecuW / 100 or nil, (c.ecuA or 0) > 0 and c.ecuA / 100 or nil
  sp[1] = akku(Z, T.t4, v.ecu, w.znEcu or {}, v.nzEcu or 0, zE, ew, ea, lv,
    v.ecu and (v.ecu / zE - lv[1]) / (lv[2] - lv[1]), st.ecu, v.ecuTief, T)
  -- Empfängerakku: Zellen des Zellensensors (Grenzen je Zelle = Grenze geteilt durch die Zellenzahl), sonst
  -- ein Balken wie auf Seite 1 (8,4 V = voll)
  local LV_RX = { 3.3, 4.2 }
  if c.rx or v.rx or c.zRx or (v.nzRx or 0) > 0 then
    local n = v.nzRx or 0
    sp[#sp + 1] = akku(Z, T.t17, v.rx, w.znRx or {}, n, nil, g.rxW and n > 0 and g.rxW / n or nil,
      g.rxA and n > 0 and g.rxA / n or nil, LV_RX, v.rx and v.rx / 8.4, st.rx, v.rxTief, T)
  end
  if c.rx2 or v.rx2 then
    sp[#sp + 1] = akku(Z, T.t19, v.rx2, {}, 0, nil, nil, nil, LV_RX, v.rx2 and v.rx2 / 8.4, st.rx2, v.rx2Tief, T)
  end
  -- Empfang je Empfänger
  local rx = {}
  local z1 = empfaenger(Z, T, c.rssi, v.rssi, v.rssiVfr, v.rssiProz, v.dbm, v.rssiTief, st.rssi, c.r900, v.r900,
    v.dbm9, v.r900Tief)
  local z2 = empfaenger(Z, T, c.rssi2, v.rssi2, v.rssi2Vfr, v.rssi2Proz, v.dbm2, v.rssi2Tief, st.rssi2, c.r900b,
    v.r900b, v.dbm9b, v.r900bTief)
  if #z1 > 0 then rx[#rx + 1] = { "RX1", z1 } end
  if #z2 > 0 then rx[#rx + 1] = { "RX2", z2 } end
  if #rx == 1 and #z2 > 0 then rx[1][1] = "RX2" end
  local se = hoechst(st.rssi, st.rssi2)
  w.e2 = { sp = sp, rx = rx, st = se }
end

-- eine Akku-Spalte zeichnen
local function spalte(w, L, Z, x, y, b, h, k)
  local C, s = Z.C, L.s
  local komp = L.kompakt
  Z.kachel(L, x, y, b, h, k.st == 2 and C.rot or nil)
  local ty = y + (komp and 15 or 20) * s
  local ub = Z.wert(L, x + b - 12 * s, ty, k.u, komp and 22 or (L.W < 700 and 28 or 34), Z.stufenSchrift(k.st, C.weiss), RIGHT, b * (L.W < 700 and 0.42 or 0.55), true) or 0   -- schmal: Platz für den Titel
  Z.text(L, x + 12 * s, ty, k.titel, komp and 12 or 14, k.st == 2 and C.titelAlarm or C.titel, LEFT, b - 40 * s - ub)   -- Abstand zum Wert (480 x 320 stiess an)
  local fy = y + h - (komp and 11 or 18) * s
  if k.links then Z.text(L, x + 12 * s, fy, k.links, komp and 10 or 13, C.titel, LEFT, b * 0.48) end
  if k.rechts then Z.text(L, x + b - 12 * s, fy, k.rechts, komp and 10 or 13, C.titel, RIGHT, b * 0.48) end
  local oben = y + (komp and 30 or 44) * s
  local unten = fy - (komp and 10 or 16) * s
  local z = k.zellen
  if z then
    local n = #z
    local reihen = n >= 7 and 2 or 1
    local je = (n + reihen - 1) // reihen
    local fb = (b - 24 * s) / je
    local vg = komp and 12 or 15                           -- Schrift der Zellwerte; schmale Spalten eine Stufe kleiner
    if fb < 40 * s then vg = komp and 10 or 12 end
    local vh = Z.hoehe(L, vg)
    local rh = (unten - oben) / reihen
    local bh = floor(min(rh - vh - 6 * s, ((reihen == 2) and (komp and 30 or 40) or (komp and 70 or 120)) * s))
    local bb = floor(min(44 * s, fb * 0.62))
    -- viele Zellen: einfache Rechtecke und direkte Aufrufe (Befehlsgrenze im paint)
    local l = lcd
    local rect, text = l.drawFilledRectangle, l.drawText
    Z.schrift(L, vg)
    local spur = C.spur
    local x0 = x + 12 * s + fb / 2 - bb / 2
    local dy = (rh - bh - vh - 4 * s) / 2
    local ty2 = floor(bh + 3 * s)
    for i = 1, n do
      local r = (i - 1) // je
      local j = i - 1 - r * je
      local bx = floor(x0 + fb * j)
      local by = floor(oben + r * rh + dy)
      local e = z[i]
      l.color(spur)
      rect(bx, by, bb, bh)
      local fh = floor((bh - 4) * e[2])
      if fh > 0 then
        l.color(e[3])
        rect(bx + 2, by + bh - 2 - fh, bb - 4, fh)
      end
      l.color(e[4])
      text(bx + bb // 2, by + ty2, e[1], CENTERED)
    end
  else
    -- ohne Zellensensor: ein waagrechter Balken für den ganzen Akku (34 hoch) mit % darunter
    local bh = (komp and 22 or 34) * s
    local my = (oben + unten) / 2
    local py = k.proz and (komp and 10 or 14) * s or 0
    Z.balken(L, x + 12 * s, my - bh / 2 - py, b - 24 * s, bh, k.anteil, k.farbe)
    if k.proz then Z.text(L, x + b / 2, my + bh / 2 + 4 * s, k.proz, komp and 14 or 18, C.weiss, CENTERED, b - 24 * s, true) end
  end
end

-- Zeilen eines Empfängers in der Spalte x … x + b zeichnen (Name, Balken, Wert, MIN grau)
local function rxSpalte(L, Z, x, b, r0, rs, z)
  local C, s = Z.C, L.s
  local komp = L.kompakt
  local lg, vg, kg = komp and 10 or 13, komp and 13 or 16, komp and 10 or 12
  local nb, vb, kb2 = 0, 0, 0
  for _, r in ipairs(z) do
    nb = max(nb, Z.breite(L, r[1], lg))
    if r[2] then vb = max(vb, Z.breite(L, r[2], vg) + 4) end
    if r[5] then kb2 = max(kb2, Z.breite(L, r[5], kg)) end
  end
  if vb == 0 then vb = 30 * s end
  local bx = x + nb + 10 * s
  local rechts = x + b
  local wx0 = rechts - kb2 - (kb2 > 0 and 12 or 0) * s     -- rechte Kante des Werts
  local bl = min(190 * s, wx0 - vb - 10 * s - bx)
  local wx = bx + bl + 10 * s + vb
  local bh = max(6, floor((komp and 10 or 14) * s))
  for i, r in ipairs(z) do
    local ym = r0 + (i - 1) * rs
    Z.text(L, x, ym, r[1], lg, C.titel, LEFT, bx - x - 6 * s)
    if bl > 8 then Z.balken(L, bx, ym - bh / 2, bl, bh, r[3], r[4]) end
    Z.wert(L, wx, ym, r[2], vg, Z.stufenSchrift(r[6], C.weiss), RIGHT, vb + 4, true)
    if r[5] then Z.text(L, rechts, ym, r[5], kg, C.titel, RIGHT, rechts - wx - 8 * s) end
  end
end

function S.zeichne(w, L, Z)
  local C, W, H, g, s, T = Z.C, L.W, L.H, L.gp, L.s, w.T
  local komp = L.kompakt
  local e = w.e2
  local y0 = L.y0
  local hA = floor((komp and 150 or 240) * s)
  local yE = y0 + hA + g
  local hE = H - g - yE
  if not e then
    Z.kachel(L, g, y0, W - 2 * g, hA)
    Z.kachel(L, g, yE, W - 2 * g, hE)
    return
  end
  -- Akkus
  local n = #e.sp
  local b = (W - (n + 1) * g) / n
  for i = 1, n do spalte(w, L, Z, g + (i - 1) * (b + g), y0, b, hA, e.sp[i]) end
  -- Empfang: je Empfänger eine Spalte, Name des Empfängers oben (nur bei zwei Empfängern bzw. RX2 allein)
  local bE = W - 2 * g
  Z.kachel(L, g, yE, bE, hE, e.st == 2 and C.rot or nil)
  local tg = komp and 12 or 14
  local ty = yE + (komp and 13 or 17) * s
  local tb = Z.text(L, g + 12 * s, ty, T.t11, tg, e.st == 2 and C.titelAlarm or C.titel, LEFT, bE * 0.5)
  local rx = e.rx
  if #rx == 0 then
    Z.strich(L, g + bE / 2, yE + hE / 2, 22, C.grau, CENTERED)
    return
  end
  local r0 = yE + (komp and 36 or 48) * s
  local nmax = 1
  for _, r in ipairs(rx) do nmax = max(nmax, #r[2]) end
  local rs = min((komp and 26 or 32) * s, (yE + hE - 10 * s - r0) / max(1, nmax - 1))
  local nr = #rx
  local ab = 24 * s
  local bs = (bE - 24 * s - (nr - 1) * ab) / nr
  for i, r in ipairs(rx) do
    local x = g + 12 * s + (i - 1) * (bs + ab)
    if nr > 1 or r[1] == "RX2" then
      local hx = i == 1 and (g + 12 * s + tb + 12 * s) or x
      Z.text(L, hx, ty, r[1], tg, C.weiss, LEFT, bs * 0.4, true)
    end
    rxSpalte(L, Z, x, bs, r0, rs, r[2])
  end
end

return S
