-- Jet: Knopf «SENSOREN ANLEGEN» (0.13.0). Ethos legt die Turbinen-AppIDs von Xicoy (0x4400–0x4406) und JetCat
-- (0x5000–0x53FF) bei «Sensoren suchen» nicht an, weil sie nicht in FrSkys S.Port-Liste stehen (Issue #5708,
-- «not planned»). Jet legt sie hier selbst an (model.createSensor), mit Name, Einheit, Kommastellen und Maximum.
-- Jet schreibt die Werte danach selbst in diese Sensoren (kern.lua, rahmenLesen), weil per Lua angelegte Sensoren
-- am echten Sender keine Funkwerte bekamen (Sendertest 20.11.2026); «scan» sucht dafür einmal je Modell die
-- vorhandenen Turbinen-Sensoren. Angelegt wird nur, was gerade wirklich ankommt (Rahmen aus w.diag, also mit der echten Physical ID, z. B. 0x1B
-- beim TeleX-Adapter oder 0x0B beim HubPro direkt) und was es im Modell noch nicht gibt (AppID + Physical ID).
-- 0x0A10 fehlt mit Absicht: ob der Wert % oder ml ist, klärt erst die Messung am HubPro.
-- Läuft in Schritten über mehrere wakeup-Aufrufe (Befehlsgrenze): «plan» liest die vorhandenen Sensoren
-- (JE_LESEN je Aufruf), prüft und öffnet die Rückfrage,
-- «los» legt je Aufruf JE_AUFRUF Sensoren an. Rückgabe: nil = läuft noch, sonst der Hinweistext.
local JE_AUFRUF = 3
local MIN_RAHMEN = 5      -- so viele glaubhafte Rahmen braucht eine Kennung, bevor Jet einen Sensor anlegt
local FRISCH_S = 10      -- und der letzte darf höchstens so viele Sekunden älter sein als der neueste
local ANTEIL = 0.25      -- zweite Physical ID derselben AppID: mindestens dieser Anteil der Rahmen der stärksten
local floor = math.floor

local function u(n) return _G[n] end   -- Einheit nur setzen, wenn Ethos sie kennt

-- { Name deutsch, Name englisch, Einheit, Kommastellen, Maximum (nil = Ethos-Vorgabe) }
-- Xicoy: Xicoy-Modelldatei FRSKY_Xicoy.zip und TeleX-Handbuch; ECU und Pumpe in Zehntel-Volt wie Jet (kern.lua XC)
local XICOY = {
  [0x4400] = { "EGT", "EGT", "UNIT_CELSIUS", 0 }, [0x4401] = { "RPM", "RPM", "UNIT_RPM", 0, 250000 },
  [0x4402] = { "Gas", "Throttle", "UNIT_PERCENT", 0 }, [0x4403] = { "ECU V", "ECU V", "UNIT_VOLT", 1 },
  [0x4404] = { "Pumpe", "Pump", "UNIT_VOLT", 1 }, [0x4405] = { "Tank", "Fuel", "UNIT_PERCENT", 0 },
  [0x4406] = { "Status", "Status", nil, 0 },
}
-- JetCat: Parameter = AppID mod 0x100 (JetCat-PDF, wie kern.lua JC)
local JETCAT = {
  [0x00] = { "Hoehe", "Alt", "UNIT_METER", 0 }, [0x01] = { "Pumpe", "Pump", "UNIT_VOLT", 2 },
  [0x02] = { "Strom", "Current", "UNIT_AMPERE", 2 }, [0x04] = { "Status", "Status", nil, 0 },
  [0x05] = { "Tank ml", "Fuel ml", "UNIT_MILLILITER", 0, 100000 },
  [0x06] = { "Fluss", "Flow", "UNIT_MILLILITER_PER_MINUTE", 0 }, [0x07] = { "Schub N", "Thrust N", nil, 1 },
  [0x08] = { "Soll RPM", "Set RPM", "UNIT_RPM", 0, 250000 }, [0x09] = { "Speed", "Speed", "UNIT_KILOMETER_PER_HOUR", 0 },
  [0x0A] = { "Welle", "Shaft", "UNIT_RPM", 0, 250000 }, [0x0C] = { "EGT", "EGT", "UNIT_CELSIUS", 0 },
  [0x0D] = { "RPM", "RPM", "UNIT_RPM", 0, 250000 }, [0x0E] = { "ECU V", "ECU V", "UNIT_VOLT", 2 },
  [0x0F] = { "Strom 2", "Current 2", "UNIT_AMPERE", 1 }, [0x10] = { "Tank", "Fuel", "UNIT_PERCENT", 0 },
}

-- 0.13.2: Jet-Feld (Schlüssel in w.cfg) je Kennung, damit Jet die angelegten Sensoren gleich selbst zuordnet.
-- Die Sensorliste von Ethos (getSources) zeigt neue Sensoren am Sender erst nach dem Neuladen des Modells
-- (Sendertest 10.12.2026: die Suche danach fand sie nicht, alle Felder blieben leer). JetCat nur Turbine 1.
local FELD_XC = { [0x4400] = "egt", [0x4401] = "rpm", [0x4402] = "gasQ", [0x4403] = "ecu", [0x4404] = "pumpe",
  [0x4405] = "proz", [0x4406] = "status" }
local FELD_JC = { [0x00] = "hoehe", [0x01] = "pumpe", [0x02] = "strom", [0x04] = "status", [0x05] = "ml",
  [0x06] = "fluss", [0x07] = "schub", [0x08] = "soll", [0x09] = "speed", [0x0A] = "welle", [0x0C] = "egt",
  [0x0D] = "rpm", [0x0E] = "ecu", [0x10] = "proz" }
local function feldVon(a)
  if FELD_XC[a] then return FELD_XC[a] end
  if a >= 0x5000 and a <= 0x50FF then return FELD_JC[a % 0x100] end
  return nil
end

-- 1 = Xicoy, 2 = JetCat, nil = keine Kennung zum Anlegen (z. B. 0x0A10)
local function marke(a)
  if XICOY[a] then return 1 end
  if a >= 0x5000 and a <= 0x53FF and JETCAT[a % 0x100] then return 2 end
  return nil
end

-- Definition zur AppID: { Name, Einheit, Kommastellen, Maximum } oder nil
local function def(a, sp)
  local d, vor
  if XICOY[a] then
    d, vor = XICOY[a], "Xicoy "
  elseif a >= 0x5000 and a <= 0x53FF and JETCAT[a % 0x100] then
    local t = (a - 0x5000) // 0x100 + 1
    d, vor = JETCAT[a % 0x100], t == 1 and "JetCat " or ("JC" .. t .. " ")
  end
  if d == nil then return nil end
  return { (vor .. d[sp == 2 and 2 or 1]):sub(1, 15), d[3] and u(d[3]) or nil, d[4], d[5] }
end

local function rufe(q, f)
  if q == nil or type(q[f]) ~= "function" then return nil end
  local ok, v = pcall(q[f], q)
  if ok then return v end
  return nil
end

-- Schritt 1a: vorhandene Sensoren lesen, JE_LESEN je Aufruf (bis 100 Sensoren, Befehlsgrenze). true = fertig.
local JE_LESEN = 20
local function lesen(w)
  if w.anQ == nil then
    w.anQ, w.anI, w.anDa, w.anF = {}, 0, {}, {}
    w.anIds, w.anZahl = nil, nil               -- Auswahl eines abgebrochenen Laufs verwerfen
    if system.getSources and CATEGORY_TELEMETRY_SENSOR then
      local ok, l = pcall(system.getSources, CATEGORY_TELEMETRY_SENSOR)
      if ok and type(l) == "table" then w.anQ = l end
    end
    return false
  end
  local l, da = w.anQ, w.anDa
  if w.anI >= #l then return true end        -- fertig erst im nächsten Aufruf: die Schritte danach brauchen einen eigenen
  local bis = math.min(#l, w.anI + JE_LESEN)
  for i = w.anI + 1, bis do
    local a, p = rufe(l[i], "appId"), rufe(l[i], "physId")
    if type(a) == "number" then
      local k = floor(a) * 64 + (type(p) == "number" and floor(p) % 32 or 63)
      da[k] = true
      a = floor(a)
      if XICOY[a] or (a >= 0x5000 and a <= 0x53FF and JETCAT[a % 0x100]) then w.anF[k] = l[i] end   -- Jet füttert ihn
    end
  end
  w.anI = bis
  return false
end

-- Schritt 1a2 (eigener Aufruf, Befehlsgrenze): welche Kennungen angelegt werden dürfen -> w.anIds, w.anZahl
local function auswahl(w)
  -- Nur Kennungen, die wiederholt mit glaubhaftem Wert von der richtigen Physical ID kommen (mindestens MIN_RAHMEN,
  -- der letzte glaubhafte höchstens FRISCH_S vor dem neuesten). Sendertest 10.12.2026: Rahmen unter einer zweiten
  -- ID (0x13) und eine JetCat-Kennung bei einer Xicoy ergaben Sensoren ohne Werte und «Sensorkonflikt».
  -- Dazu: nur die Marke mit den meisten Kennungen (ein Modell hat eine Turbinenmarke), und je AppID eine weitere
  -- Physical ID nur, wenn sie mindestens ANTEIL der Rahmen der stärksten ID dieser AppID schickt.
  local D = w.diag or {}
  local neu, stark = 0, {}
  for k, e in pairs(D) do
    if (e[10] or 0) > neu then neu = e[10] end
    local a = e[8] or k // 64
    if marke(a) and (e[9] or 0) > (stark[a] or 0) then stark[a] = e[9] end
  end
  local q, qh, anz, menge = {}, {}, { 0, 0 }, { 0, 0 }
  for k, e in pairs(D) do
    local a = e[8] or k // 64
    local h, z = marke(a), e[9] or 0
    if h and e[1] and z >= MIN_RAHMEN and z >= ANTEIL * stark[a] and neu - (e[10] or 0) <= FRISCH_S then
      q[#q + 1], qh[#q + 1] = k, h
      anz[h], menge[h] = anz[h] + 1, menge[h] + z
    end
  end
  local herst = (anz[1] > anz[2] or (anz[1] == anz[2] and menge[1] >= menge[2])) and 1 or 2
  local ids, zahl = {}, {}
  for i, k in ipairs(q) do
    if qh[i] == herst then
      local a = D[k][8] or k // 64
      ids[#ids + 1] = k
      zahl[a] = (zahl[a] or 0) + 1                -- gleiche AppID von mehreren Physical IDs: ID an den Namen
    end
  end
  w.anIds, w.anZahl = ids, zahl
end

-- Schritt 1b: was ankommt und fehlt. Setzt w.anlegenListe und öffnet die Rückfrage, oder gibt einen Hinweis zurück.
local function plan(w)
  local T = w.T
  local da = w.anDa or {}
  w.anQ, w.anI, w.anDa = nil, nil, nil
  local liste, namen, gesehen = {}, {}, 0
  w.anlegenHer = nil
  local D = w.diag or {}
  local ids, zahl = w.anIds or {}, w.anZahl or {}
  w.anIds, w.anZahl = nil, nil
  table.sort(ids)
  for _, k in ipairs(ids) do
    local e = D[k]
    local a, p = e[8] or k // 64, e[1]
    gesehen = gesehen + 1
    if not da[a * 64 + p] then
      local d = def(a, w.sp)
      if zahl[a] > 1 then d[1] = (d[1]:sub(1, 12) .. string.format(" %02X", p)) end
      liste[#liste + 1] = { a, p, d[1], d[2], d[3], d[4] }
      local her, rest = d[1]:match("^(%S+) (.*)$")      -- Hersteller nur einmal: «Xicoy: EGT, RPM, …»
      if her ~= w.anlegenHer then namen[#namen + 1] = her .. ": " .. rest else namen[#namen + 1] = rest end
      w.anlegenHer = her
    end
  end
  if gesehen == 0 then return T.anKeine end
  if #liste == 0 then return T.anAlle end
  w.anlegenListe, w.anlegenNr = liste, 0
  w.anlegenText, w.anlegenHer = namen, nil  -- Liste; Z.dialog nimmt so viele, wie ins Fenster passen
  w.dialog = "anlegen"
  return false                              -- Rückfrage offen, nichts zu melden
end

-- Schritt 3 (0.13.2): die angelegten Sensoren den Jet-Feldern zuordnen. Ein Feld wird gesetzt, wenn es leer ist,
-- wenn sein Sensor nicht mehr antwortet (gelöscht) oder wenn er dieselbe Kennung hat (alter Sensor derselben Art,
-- z. B. «Xicoy EGT 1B» vor dem Löschen). Was von Hand auf einen anderen Sensor gesetzt ist, bleibt.
local function zuordnen(w)
  local c, n = w.cfg, 0
  for f, e in pairs(w.anNeuF or {}) do
    local q = c and c[f]
    local setzen = q == nil
    if not setzen then
      local ok, a = pcall(function() return q:appId() end)
      setzen = not ok or a == nil or a == e[3]
    end
    if setzen and c then c[f] = e[1] n = n + 1 end
  end
  w.anNeuF = nil
  w.anZugeordnet = n
end

-- Schritt 2: anlegen, JE_AUFRUF Sensoren je Aufruf
local function los(w)
  local l = w.anlegenListe or {}
  if model == nil or model.createSensor == nil then
    w.anlegenListe = nil
    return w.T.anFehler
  end
  local n = 0
  while n < JE_AUFRUF and (w.anlegenNr or 0) < #l do
    w.anlegenNr = (w.anlegenNr or 0) + 1
    local s = l[w.anlegenNr]
    -- als DIY-Sensor am Modul 0 wie Rotorflight (lib/diy_sensor.lua); Jet schreibt die Werte selbst hinein (kern.lua)
    local ok, x = pcall(function()
      local x = SENSOR_TYPE_DIY and model.createSensor({ type = SENSOR_TYPE_DIY }) or model.createSensor()
      x:name(s[3])
      x:appId(s[1])
      x:physId(s[2])
      return x
    end)
    if ok and x then
      pcall(x.module, x, 0)
      if s[4] then pcall(x.unit, x, s[4]) pcall(x.protocolUnit, x, s[4]) end
      if s[5] and s[5] > 0 then pcall(x.protocolDecimals, x, s[5]) pcall(x.decimals, x, s[5]) end
      pcall(x.minimum, x, -1000000000)              -- Grenzen weit wie Rotorflight, RPM-Vorgabe 10'000 schnitt ab
      pcall(x.maximum, x, 1000000000)
      w.fSensoren = w.fSensoren or {}
      w.fZeit = w.fZeit or {}
      w.fSensoren[s[1] * 64 + s[2]] = x
      w.anlegenOk = (w.anlegenOk or 0) + 1
      local f = feldVon(s[1])
      if f then                                     -- je Feld einer; bei zwei Physical IDs gewinnt 0x1B
        w.anNeuF = w.anNeuF or {}
        local alt = w.anNeuF[f]
        if alt == nil or (s[2] == 0x1B and alt[2] ~= 0x1B) then w.anNeuF[f] = { x, s[2], s[1] } end
      end
    end
    n = n + 1
  end
  if w.anlegenNr < #l then return nil end
  local k = w.anlegenOk or 0
  w.anlegenListe, w.anlegenNr, w.anlegenOk, w.anlegenText = nil, nil, nil, nil
  if k == 0 then w.anNeuF = nil return w.T.anFehler end
  zuordnen(w)
  if model.dirty then pcall(model.dirty) end
  w.anlegenNeu = true
  return string.format(w.T.anFertig, tostring(k))
end

return function(w)
  if w.anlegen == "plan" or w.anlegen == "scan" then
    if not lesen(w) then return nil end
    if w.anlegen == "plan" and w.anIds == nil then auswahl(w) return nil end   -- eigener Aufruf
    local modus = w.anlegen
    w.anlegen = nil
    w.fSensoren, w.fZeit, w.anF = w.anF, w.fZeit or {}, nil   -- vorhandene Turbinen-Sensoren, die Jet füttert
    if modus == "scan" then
      w.anQ, w.anI, w.anDa = nil, nil, nil
      return false
    end
    return plan(w)
  elseif w.anlegen == "los" then
    local r = los(w)
    if r ~= nil then w.anlegen = nil end
    return r
  end
  w.anlegen = nil
  return false
end
