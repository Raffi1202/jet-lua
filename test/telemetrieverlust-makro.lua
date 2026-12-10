local function f(a, v)
  simulator.injectSPortFrame({ module = 0, band = 0, rx = 0, physId = 0x1B, primId = 0x10, appId = a, value = math.floor(v + 0.5) })
end
local function neu(name, id)
  local x = model.createSensor()
  x:name(name) x:appId(id) x:physId(0x1B)
  return x
end
local rpm, egt = neu("RPM2", 0x0510), neu("Tmp9", 0x0420)
for _ = 1, 150 do f(0xF101, 80) f(0x0510, 0) f(0x0420, 20) simulator.sleep(0.1) end
print("MAKRO2 egt: " .. tostring(egt:name()))
for _ = 1, 300 do simulator.sleep(0.1) end      -- keine Rahmen mehr: Telemetrieverlust
print("MAKRO2 name nach Verlust: " .. tostring(egt:name()))
print("MAKRO2 fertig")
