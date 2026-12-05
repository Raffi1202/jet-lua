-- Kingtech am VSpeak-Converter (Physical ID 0x1B) ohne Flusssensor: legt die Sensoren an (Namen und AppIDs wie der
-- Converter), sendet 6 s «aus» (Jet weist die Sensoren zu), dann 12 s «läuft» mit steigendem Verbrauch (0x0600 =
-- verbrauchte ml). Jet rechnet den Fluss aus der Änderung der ml. Am Ende Hintergrundbeleuchtung an (für das Bild).
local L = { { "RPM", 0x0500, 0, 250000 }, { "Tmp1", 0x0400, 0 }, { "Tmp2", 0x0410, 0 }, { "A3", 0x0900, 2 },
  { "A4", 0x0910, 2 }, { "Fuel", 0x0600, 0 } }
for _, s in ipairs(L) do
  pcall(function()
    local x = model.createSensor()
    x:name(s[1]) x:appId(s[2]) x:physId(0x1B)
    if s[3] > 0 then x:protocolDecimals(s[3]) x:decimals(s[3]) end
    if s[4] then x:maximum(s[4]) end
  end)
end
local function f(a, v)
  simulator.injectSPortFrame({ module = 0, band = 0, rx = 0, physId = 0x1B, primId = 0x10, appId = a, value = math.floor(v + 0.5) })
end
local function rahmen(rpm, egt, status, ecu, pumpe, ml)
  f(0xF101, 80) f(0x0500, rpm) f(0x0400, egt) f(0x0410, status) f(0x0900, ecu) f(0x0910, pumpe) f(0x0600, ml)
  simulator.sleep(0.1)
end
for _ = 1, 60 do rahmen(0, 20, 1, 820, 0, 0) end
for i = 1, 120 do rahmen(98000, 640, 20, 790, 180, 120 + i * 0.1 * 380 / 60) end   -- 380 ml/min
pcall(system.resetBacklightTimeout)
