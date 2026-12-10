-- Prüfmakro Gelöschte Sensoren (Jet Korrektur 3)
local function f(a, v)
  simulator.injectSPortFrame({ module = 0, band = 0, rx = 0, physId = 0x1B, primId = 0x10, appId = a, value = math.floor(v + 0.5) })
end
local function neu(name, id)
  local x = model.createSensor()
  x:name(name) x:appId(id) x:physId(0x1B)
  return x
end
local rpm, egt = neu("RPM", 0x0500), neu("Tmp1", 0x0400)
local function rahmen(r, e)
  f(0xF101, 80) f(0x0500, r) f(0x0400, e)
  simulator.sleep(0.1)
end
for _ = 1, 150 do rahmen(0, 20) end          -- 15 s: Jet sucht und weist zu
print("MAKRO egt vorher: " .. tostring(egt:name()))
egt:drop()
print("MAKRO egt gelöscht")
for _ = 1, 300 do rahmen(0, 20) end          -- 30 s weiter senden, Jet prüft reihum
print("MAKRO fertig")
