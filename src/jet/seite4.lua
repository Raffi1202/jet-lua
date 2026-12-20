-- Jet: Seite 4 «Turbinen», nur bei 2–4 Turbinen (JetCat-Slaves). Je Turbine eine Kachel der Linie mit Drehzahl, EGT,
-- Kraftstoff, ECU-Akku und Status. Werte über der Warnschwelle orange, über der Alarmschwelle rot (Kachel mit rotem
-- Rand). Vollbild ab y 82, Kompaktfenster ab y 41 (Kompakt-Raster für Listen).
local S = {}
local floor, max = math.floor, math.max

function S.zeichne(w, L, Z)
  local C, W, H, g, s, T, gr = Z.C, L.W, L.H, L.gp, L.s, w.T, w.g
  local komp = L.kompakt
  local n = math.min(4, max(2, w.nTurb or 2))
  local y0 = L.y0
  local b = (W - (n + 1) * g) / n
  local h = H - y0 - g
  local GF = C.statusS
  -- Stufe 0/1/2 eines Werts gegen Warn- und Alarmgrenze
  local function stufe(x, wn, al, unter)
    if x == nil then return 0 end
    if al and ((unter and x < al) or ((not unter) and x > al)) then return 2 end
    if wn and ((unter and x < wn) or ((not unter) and x > wn)) then return 1 end
    return 0
  end
  for i = 1, n do
    local t = w.tb[i]
    local x = g + (i - 1) * (b + g)
    local ecuS = stufe(t.ecu, gr.ecuW, gr.ecuA, true)
    local egtS = stufe(t.egt, gr.egtW, gr.egtA, false)
    local krS = stufe(t.proz, gr.kraftW, gr.kraftA, true)
    local schlimm = egtS == 2 or krS == 2 or ecuS == 2 or t.gruppe == 4
    local st = max(egtS, krS, ecuS)
    Z.kachel(L, x, y0, b, h, schlimm and C.rot or nil)
    Z.rechteck(x + 4 * s, y0 + 10 * s, max(2, floor(4 * s + 0.5)), h - 20 * s, Z.stufenFarbe(st > 0 and st or nil,
      (t.egt or t.proz or t.ecu) and C.gruen or C.akzent))   -- Entscheid 2: überwachte Werte in der Zustandsfarbe
    Z.text(L, x + 16 * s, y0 + (komp and 15 or 19) * s, string.format(T.turbine, tostring(i)), komp and 12 or 14,
      schlimm and C.titelAlarm or C.titel, LEFT, b - 28 * s, true)
    local status = t.text or (t.code ~= nil and string.format(T.code, tostring(t.code))) or nil
    local function farbe(k) return Z.stufenSchrift(k > 0 and k or nil, C.weiss) end
    local zeilen = {
      { T.t1, t.rpm and Z.tsd(string.format("%.0f", t.rpm)), C.weiss },
      { T.t2, t.egt and (string.format("%.0f", t.egt) .. " °C"), farbe(egtS) },
      { T.t3, t.proz and (string.format("%.0f", t.proz) .. " %"), farbe(krS) },
      { T.t4, t.ecu and (Z.zahl(t.ecu, 1) .. " V"), farbe(ecuS) },
      { T.t5, status, GF[t.gruppe or 0] or C.weiss },
    }
    local oben = (komp and 28 or 40) * s
    local zh = (h - oben - 4 * s) / 5
    local wg = komp and (n > 2 and 14 or 17) or (n > 2 and 22 or 28)
    for j, r in ipairs(zeilen) do
      local yy = y0 + oben + (j - 1) * zh
      if komp then                                      -- Kompaktfenster: Beschriftung und Wert auf einer Zeile
        local vb = Z.wert(L, x + b - 10 * s, yy + zh / 2, r[2], wg, r[3], RIGHT, b * 0.6, true) or 0
        Z.text(L, x + 16 * s, yy + zh / 2, r[1], 10, C.titel, LEFT, b - 30 * s - vb)
      else
        Z.text(L, x + 16 * s, yy + zh * 0.25, r[1], 12, C.titel, LEFT, b - 28 * s)
        Z.wert(L, x + b - 12 * s, yy + zh * 0.62, r[2], wg, r[3], RIGHT, b - 28 * s, true)
      end
    end
  end
end

return S
