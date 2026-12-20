-- Jet: Seite 3 «Läufe» nach der Linie (Flüge-Seite). Links die Werte des gewählten Laufs (2 Spalten, 5 Zeilen), rechts
-- die Liste (neueste oben, der laufende Lauf zuerst, mit Akzentrand), unten die Knopfreihe ZURÜCK, LAUF n LÖSCHEN
-- und LISTE LÖSCHEN (mit Rückfrage). Nach dem Lauf ist der beendete Lauf gewählt (Entscheid 7 A, kern.lua laufEnde).
-- Vollbild: zwei Felder 391 breit, y 82 bis 428, Knopfreihe 40 hoch. Kompaktfenster: zwei Felder 384 und 385 breit,
-- y 41 bis 274, Knopfreihe 32 hoch.
local S = {}
local floor, max, min = math.floor, math.max, math.min

-- Text zum Ende eines Laufs (Spalte 10: 1 SF aus, 2 Abschaltung; Grund aus Code 11 und Tabelle 12)
local function endeText(w, r, kurz)
  local T = w.T
  if r[10] == 1 then return T.eSf end
  if r[10] == 2 then
    if kurz then return T.eAbsch end                -- in der Liste kurz, der Grund steht in den Details
    local K = w.kern
    local t = K and K.statusText and K.statusText(w, r[12], r[11]) or nil
    if t then return t end
    return T.eAbsch
  end
  return kurz and "-" or T.eNormal
end

-- Beschriftung so weit kürzen (mit Punkt), bis sie in die Breite m passt (nur kleine Fenster, einzeilige Werte)
local function kuerzen(Z, L, t, gr, m)
  while #t > 4 and Z.breite(L, t, gr) > m do t = Z.kurz((t:gsub("%.$", "")), #t - 2) end
  return t
end

-- Aufruf im wakeup (kern.lua, Bild-Takt): Reihenfolge der Läufe, gewählter Lauf, Werte links und Texte der sichtbaren
-- Listenzeilen vorbereiten; der paint zeichnet nur (Befehlsgrenze paint, 480 x 320 lag bei 9978).
function S.vorbereiten(w, Z, L)
  local T, W = w.T, L.W
  local e = w.e3 or {}
  for i = #e, 1, -1 do e[i] = nil end
  if w.akt and w.akt[1] then e[1] = w.akt end
  -- kurz nach dem Lesen (rund 1 s) werden die Läufe noch in Häppchen zerlegt: dann noch keine Liste zeigen
  if not w.listeRoh then for i = #w.liste, 1, -1 do e[#e + 1] = w.liste[i] end end
  w.e3 = e
  local sel = nil
  for _, r in ipairs(e) do if r[1] == w.wahl then sel = r end end
  if sel == nil then w.wahl = nil end
  w.sel3 = sel
  if sel then
    local ft = sel == w.akt and T.laufLaeuft or T.lauf
    local function f(x, dez, e2) return x and (Z.zahl(x, dez) .. e2) or nil end
    -- Reihenfolge der Linie: Dauer, Verbrauch, eigene Werte, Höchstwerte, Tiefstwerte, Werte am Ende
    local D = {
      { T.dLaufzeit, Z.zeit(sel[2]) }, { T.dVerbraucht, sel[3] and Z.tsd(f(sel[3], 0, " ml")) },
      { T.dTurbinen, f(sel[13], 0, "") }, { T.dEnde, sel == w.akt and T.laeuft or endeText(w, sel) },
      { T.dEgt, f(sel[4], 0, " °C") }, { T.dRpm, sel[5] and Z.tsd(f(sel[5], 0, "")) },
      { T.dHoehe, f(sel[7], 0, " m") }, { T.dSpeed, f(sel[8], 0, " km/h") }, { T.dEcu, f(sel[9], 1, " V") },
      { T.dKraftstoff, f(sel[6], 0, " %") },
    }
    for i = 1, #D do D[i][3] = i end                  -- Nummer für Kurztext und Farbe
    for i = #D, 2, -1 do if D[i][2] == nil then table.remove(D, i) end end   -- ohne Sensor: Wert entfällt, Rest rückt nach
    w.d3 = { sel = sel, titel = string.format(ft, string.format("%.0f", sel[1])), D = D,
      loeschen = string.format(T.laufLoeschen, string.format("%.0f", sel[1])) }
  else
    w.d3 = nil
  end
  -- Texte der sichtbaren Listenzeilen (w.sicht und w.oben aus dem letzten paint)
  local sicht = w.sicht or 6
  w.oben = max(0, min(w.oben or 0, max(0, #e - sicht)))
  local z = w.z3 or {}
  for k = 1, 6 do
    local r = e[k + w.oben]
    if r == nil or k > sicht then z[k] = nil
    else
      local laeuft = r == w.akt
      local nr = string.format("%.0f", r[1])
      if laeuft then nr = nr .. " " .. (W < 600 and T.laeuftK or T.laeuft) end   -- 480 breit: «running» zu lang
      local en = laeuft and "-" or endeText(w, r, true)
      if W < 700 and en == T.eAbsch then en = T.eAbschK end   -- «Abschaltung» passt in kleinen Fenstern nicht
      z[k] = { r, nr, Z.zeit(r[2]), r[3] and Z.tsd(string.format("%.0f", r[3])), en, not laeuft and r[10] == 2 }
    end
  end
  w.z3 = z
end

function S.zeichne(w, L, Z)
  local C, W, H, g, s, T = Z.C, L.W, L.H, L.gp, L.s, w.T
  local komp = L.kompakt
  local y0 = L.y0
  local kh = max(floor((komp and 32 or 40) * s), L.tipp)
  local h = H - y0 - kh - 2 * g
  local bl = (W - 3 * g) / 2
  local xl = 2 * g + bl
  local br = W - g - xl
  Z.kachel(L, g, y0, bl, h)
  Z.kachel(L, xl, y0, br, h)

  local e = w.e3 or {}                                 -- vorbereitet im wakeup (S.vorbereiten)
  local d3 = w.d3
  local sel = d3 and d3.sel
  if sel and sel[1] ~= w.wahl then sel, d3 = nil, nil end   -- Wahl seit dem letzten wakeup geändert: ein Bild ohne

  local tg = komp and 14 or 17                         -- Feldtitel
  local ty = y0 + (komp and 17 or 18) * s
  -- links: Werte des gewählten Laufs (Beschriftung 12 grau, Wert 22; Kompakt 10 und 17)
  if sel then
    Z.text(L, g + 12 * s, ty, d3.titel, tg, C.weiss, LEFT, bl - 24 * s, true)
    local D = d3.D
    local oben = (komp and 32 or 36) * s
    local zh = (h - oben - 6 * s) / 5
    local bg, wg = komp and 10 or 12, komp and 17 or 22
    local hb, hw = Z.hoehe(L, bg), Z.hoehe(L, wg)
    local eine = zh < hb + hw + 2                      -- kleine Fenster: Beschriftung und Wert auf einer Zeile
    local sb = bl / 2 - 18 * s
    local kurz = nil
    if eine then kurz = {} for t in (T.dKurz or ""):gmatch("[^|]+") do kurz[#kurz + 1] = t end end
    local klein = W < 600 and not eine                 -- 480 breit, zweizeilig: Kurztexte, langes Ende gekürzt
    if klein then kurz = T.dKurzL end                  -- Kurztexte als fertige Liste (texte.lua)
    local pad = max(0, (zh - hb - hw - 2) / 2)
    for i, d in ipairs(D) do
      local cx = g + 12 * s + ((i - 1) % 2) * (bl / 2)
      local cy = y0 + oben + ((i - 1) // 2) * zh
      local farbe = (d[3] == 4 and sel[10] == 2 and sel ~= w.akt) and C.sRot or C.weiss   -- Abschaltung rot
      if eine then
        local vb = Z.wert(L, cx + sb, cy + zh / 2, d[2], bg, farbe, RIGHT, sb * 0.6, true) or 0
        local m = sb - vb - 6 * s
        local t = d[1]                                  -- passt die volle Beschriftung nicht: Kurztext, sonst kürzen
        if Z.breite(L, t, bg) > m then t = kuerzen(Z, L, kurz[d[3]] or t, bg, m) end
        Z.text(L, cx, cy + zh / 2, t, bg, C.titel, LEFT, m)
      else                                              -- Beschriftung und Wert als Paar in der Zeile, 2 px Abstand
        local wert = d[2]
        if klein and d[3] == 4 and wert then           -- Grund der Abschaltung: einmal je Text gekürzt
          local c = w.endeK
          if not c or c[1] ~= wert then c = { wert, Z.kurz(wert, 13) } w.endeK = c end   -- ohne Messen (paint)
          wert = c[2]
        end
        Z.text(L, cx, cy + pad + hb / 2, klein and kurz[d[3]] or d[1], bg, C.titel, LEFT, sb)
        Z.wert(L, cx, cy + pad + hb + 2 + hw / 2, wert, wg, farbe, LEFT, sb, true)
      end
    end
  else
    Z.text(L, g + bl / 2, y0 + h / 2, #e > 0 and T.antippen or (w.listeRoh and T.laedt or T.keineLaeufe), 16, C.titel,
      CENTERED, bl - 20 * s)
  end

  -- rechts: Liste
  Z.text(L, xl + 12 * s, ty, T.laufListe, tg, C.weiss, LEFT, br * 0.5, true)
  Z.text(L, xl + br - 12 * s, ty, string.format(T.fertig, tostring(#w.liste + (w.listeRoh and #w.listeRoh or 0))),
    komp and 11 or 13, C.titel, RIGHT, br * 0.4)
  local sp = { xl + 14 * s, xl + br * 0.40, xl + br * 0.66, xl + br - 14 * s }
  local yk = y0 + (komp and 40 or 42) * s
  local hg = komp and 10 or 12
  local kopf = { T.nr, T.dauer, T.dVerbraucht, T.ende }
  -- passt der lange Spaltenname nicht (kleine Fenster): kurz «ml»
  if Z.breite(L, kopf[3], hg) > sp[3] - sp[2] - 6 * s then kopf[3] = T.kVerbrauch end
  for i = 1, 4 do Z.text(L, sp[i], yk, kopf[i], hg, C.titel, i == 1 and LEFT or RIGHT) end
  local yl = y0 + (komp and 49 or 51) * s
  Z.rechteck(xl + 10 * s, yl, br - 20 * s, 1, C.linie)
  local ys = yl + 4 * s
  local platz = y0 + h - 4 * s - ys
  local sicht = max(1, min(6, floor(platz / L.tipp)))   -- Zeilen sind antippbar: nie niedriger als L.tipp
  local rh = platz / sicht
  w.sicht = sicht
  if #e == 0 then
    Z.text(L, xl + br / 2, y0 + h / 2, w.listeRoh and T.laedt or T.keineLaeufe, 16, C.titel, CENTERED, br - 20 * s)
  end
  w.oben = max(0, min(w.oben or 0, max(0, #e - sicht)))
  local zg = komp and 14 or 17
  local z3 = w.z3 or {}
  for k = 1, sicht do
    local r = e[k + w.oben]
    if r == nil then break end
    local yy = ys + (k - 1) * rh
    local gewaehlt = r[1] == w.wahl
    local laeuft = r == w.akt
    local rx, rb = xl + 6 * s, br - 12 * s
    if laeuft then                                     -- laufender Lauf: Akzentrand 2 px
      Z.rund(rx, yy + 1, rb, rh - 2, 6 * s, C.akzent)
      Z.rund(rx + 2, yy + 3, rb - 4, rh - 6, 6 * s - 2, gewaehlt and C.wahl or C.kachel)
    elseif gewaehlt then
      Z.rund(rx, yy + 1, rb, rh - 2, 6 * s, C.wahl)
    end
    local t = z3[k]                                    -- Texte aus dem wakeup (S.vorbereiten)
    if t and t[1] == r then
      local fe = t[6] and C.sRot or C.weiss            -- Abschaltung in der Spalte Ende rot
      for i = 1, 4 do
        Z.wert(L, sp[i], yy + rh / 2, t[i + 1], i == 4 and (komp and 12 or 14) or zg, i == 4 and fe or C.weiss,
          i == 1 and LEFT or RIGHT, (i == 1 and br * 0.3) or (i == 4 and (sp[4] - sp[3] - 4 * s)) or nil, gewaehlt)
      end
    end
    Z.ziel(w, "wahl", xl, yy, br, rh, r[1])
  end

  -- Knopfreihe: Nebenknopf ZURÜCK, Löschen mit orangem Rand (ohne Ziel grau)
  local kb, ky = (W - 4 * g) / 3, H - g - kh
  local kg = komp and 14 or 15
  Z.knopf(w, L, "seite1", g, ky, kb, kh, T.zurueck, C.titel, false, kg, C.weiss)
  local da = sel ~= nil
  Z.knopf(w, L, da and "loeschen" or nil, 2 * g + kb, ky, kb, kh,
    da and d3.loeschen or T.laufLoeschen0,
    da and C.orange or C.rand, false, kg, da and C.weiss or C.grau)
  local liste = #e > 0
  Z.knopf(w, L, liste and "liste" or nil, 3 * g + 2 * kb, ky, kb, kh, T.listeLoeschen,
    liste and C.orange or C.rand, false, kg, liste and C.weiss or C.grau)
end

return S
