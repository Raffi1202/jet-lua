-- Jet: Fenster «Telemetrie-Check» (0.13.0). Öffnen: Feld STATUS antippen, dann SENSOREN ANZEIGEN.
-- Oben die Werte, die Jet gerade zeigt, mit ihrer Herkunft (ECU-Rahmen oder zugewiesener Ethos-Sensor). Darunter
-- jeder S.Port-Rahmen, den Jet selbst liest (JetCat, Xicoy, SportECU), mit AppID, Physical ID, Rohwert, Umrechnung
-- und Grund, auch wenn Jet ihn verworfen hat (z. B. andere Physical ID). Drehrad rollt die Liste.
-- Wird nur geladen, solange das Fenster offen ist.
local D = {}
local floor, max, min = math.floor, math.max, math.min

-- Felder in der Reihenfolge der Anzeige: { Schlüssel, Titeltext, Einstellung (Quelle), Format }
local FELDER = {
  { "rpm", "t1", "rpm", "%.0f" }, { "egt", "t2", "egt", "%.0f °C" }, { "ecu", "t4", "ecu", "%.1f V" },
  { "pumpe", "t7", "pumpe", "%.2f" }, { "proz", "t3", "proz", "%.0f %%" }, { "ml", "t16", "ml", "%.0f ml" },
  { "fluss", "t6", "fluss", "%.0f ml/min" }, { "gasS", "t12", "gasQ", "%.0f %%" }, { "status", "t5", "status", "%.0f" },
}
-- Feldnamen der Rahmen (kern.lua RAHMEN_FELDER) auf Titeltexte
local TITEL = { rpm = "t1", egt = "t2", ecu = "t4", pumpe = "t7", proz = "t3", ml = "t16", fluss = "t6", gasS = "t12",
  status = "t5", schub = "t8", hoehe = "t9", speed = "t10", welle = "t13", strom = "t14", soll = "soll" }

local function name(q)
  if q == nil or type(q.name) ~= "function" then return nil end
  local ok, n = pcall(q.name, q)
  if ok and type(n) == "string" and n ~= "" then return n end
  return nil
end

local NAMEN = { titel = "titel", gruen = "gruen", weiss = "weiss", neben = "neben", orange = "orange" }
local KOMMA = true                -- deutsch: Dezimalkomma (D.zeichne setzt es je Sprache)
local function fmt(f, x)
  if type(x) ~= "number" then return "-" end
  local t = string.format(f, x)
  if KOMMA then t = t:gsub("%.", ",", 1) end
  return t
end

-- Zeilen aufbauen: { Text links, Text Mitte, Text rechts, Farbe rechts } oder { Überschrift }
local function zeilen(w, K, T, C, now)
  local z = {}
  local h, c = K.hersteller(w), w.cfg
  local ht = h and T.hersteller[h] or nil
  local art = (c.hersteller and c.hersteller >= 1 and c.hersteller <= 5) and T.tcGewaehlt or T.tcErkannt
  z[#z + 1] = { string.format(T.tcHerst, ht and (ht .. " (" .. art .. ")") or T.tcOffen), nil, nil, C.titel, true }
  z[#z + 1] = { T.tcWerte }
  local R, v = w.rahmen[1], w.v
  for _, f in ipairs(FELDER) do
    local k = f[1]
    local wert = fmt(f[4], v[k])
    if k == "status" and v.status ~= nil and w.tb[1].text then wert = wert .. " " .. w.tb[1].text end
    local herk, farbe
    local tt = R[k .. "_t"]
    if tt and now - tt <= K.GILT_S then
      herk, farbe = T.tcVonRahmen, C.gruen
    else
      local n = name(c[f[3]])
      if n then herk, farbe = string.format(T.tcVonSensor, n), C.weiss
      else herk, farbe = T.tcOhne, C.neben end
    end
    z[#z + 1] = { T[f[2]], wert, herk, farbe }
  end
  z[#z + 1] = { T.tcRahmen }
  local ids = {}
  for a in pairs(w.diag) do ids[#ids + 1] = a end
  table.sort(ids)
  if #ids == 0 then z[#z + 1] = { T.tcKeine, nil, nil, C.neben } end
  for _, a in ipairs(ids) do
    local e = w.diag[a]
    local links = string.format("%04X", e[8] or a // 64) .. (e[1] and string.format("  ID %02X", e[1]) or "")
    local mitte = string.format("%.0f", e[2])
    if e[4] then
      local t = T[TITEL[e[4]] or ""] or e[4]
      if (e[7] or 1) > 1 then t = "T" .. e[7] .. " " .. t end
      mitte = mitte .. "  → " .. t .. " " .. fmt(((e[6] or 1) == 1 and "%.0f") or ((e[6] or 1) == 10 and "%.1f") or "%.2f", e[2] / (e[6] or 1))
    end
    local g = e[5] or 1
    local farbe = (g == 0 and C.gruen) or (g == 1 and C.neben) or C.orange
    local alter = string.format(T.tcAlter, fmt("%.1f", max(0, now - e[3])))
    z[#z + 1] = { links, mitte, T["tcG" .. g] .. "  " .. alter, farbe }
  end
  return z
end

-- im wakeup: Zeilen bauen (Farben als Namen, paint setzt die Farbe des Designs ein)
function D.vorbereiten(w, K, now)
  KOMMA = w.sp ~= 2
  w.diagZ = zeilen(w, K, w.T, NAMEN, now)
end

function D.zeichne(w, L, Z)
  local C, s, W, H, T = Z.C, L.s, L.W, L.H, w.T
  lcd.color(C.abdunkeln)
  lcd.drawFilledRectangle(0, 0, W, H)
  local b, h = W - 16, H - 8
  local x, y = 8, 4
  Z.rund(x, y, b, h, 14 * s, C.akzent)            -- Linie: Fenster wie die Rückfrage (Radius 14, Rand 2 in Akzent)
  Z.rund(x + 2, y + 2, b - 4, h - 4, 14 * s - 2, C.bg)
  Z.text(L, x + 16 * s, y + max(22 * s, 14), T.tcTitel, 18, C.weiss, LEFT, b * 0.6, true)
  local kh = max(36 * s, L.tipp)
  local ky = y + h - kh - max(8 * s, 4)
  local y0 = y + max(42 * s, 26)
  local zh = max(22 * s, 16)
  local n = max(1, floor((ky - y0 - 4) / zh))
  local z = w.diagZ or {}
  w.diagMax = max(0, #z - n)
  local oben = min(w.diagOben or 0, w.diagMax)
  local x1, x2, x3 = x + 16 * s, x + b * 0.30, x + b - 16 * s
  for i = 1, n do
    local r = z[oben + i]
    if r == nil then break end
    local ym = y0 + (i - 1) * zh + zh / 2
    if r[2] == nil and r[3] == nil and not r[5] and r[4] == nil then         -- Überschrift
      Z.text(L, x1, ym, r[1], 13, C.akzent, LEFT, b - 32 * s, true)
    elseif r[5] or r[2] == nil then                                         -- ganze Zeile
      Z.text(L, x1, ym, r[1], 14, C[r[4] or "titel"], LEFT, b - 32 * s)
    else
      Z.text(L, x1, ym, r[1], 14, C.titel, LEFT, b * 0.27)
      Z.text(L, x2, ym, r[2], 14, C.weiss, LEFT, b * 0.42)
      Z.text(L, x3, ym, r[3], 13, C[r[4] or "neben"], RIGHT, b * 0.24)
    end
  end
  if w.diagMax > 0 then                                                     -- Lage in der Liste
    Z.text(L, x + b - 16 * s, y + max(22 * s, 14), string.format("%d/%d", oben + 1, w.diagMax + 1), 13, C.neben, RIGHT, b * 0.3)
  end
  Z.ziel(w, "aussen", 0, 0, W, H)
  local kb = min((b - 60 * s) / 2, max(220 * s, 140))
  Z.knopf(w, L, "anlegen", W / 2 - kb - 10 * s, ky, kb, kh, T.anlegen, C.titel, false, 15, C.weiss)   -- Nebenknöpfe
  Z.knopf(w, L, "abbrechen", W / 2 + 10 * s, ky, kb, kh, T.schliessen, C.titel, false, 15, C.weiss)
end

return D
