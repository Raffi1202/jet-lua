-- Jet: Prüfmakro (Simulator) für den Telemetrie-Check (0.13.0). Speist Xicoy-TeleX-Rahmen auf Physical ID 0x1B,
-- eine Kennung ohne Feld (0x4407), Rahmen wie ein HubPro auf Physical ID 0x0B (seit 0.13.0 von jeder ID verwendet) und einen
-- SportECU-Wert 0x0A10 auf falscher Physical ID ein.
local function frame(phys, app, v)
  simulator.injectSPortFrame({ module = 0, band = 0, rx = 0, physId = phys, primId = 0x10, appId = app, value = v })
end
for _ = 1, 40 do
  frame(0x1B, 0xF101, 80)
  frame(0x1B, 0x4400, 30)      -- EGT °C (kalt)
  frame(0x1B, 0x4401, 0)       -- Drehzahl
  frame(0x1B, 0x4402, 0)       -- Gas %
  frame(0x1B, 0x4403, 76)      -- ECU-Akku 7,6 V
  frame(0x1B, 0x4404, 0)       -- Pumpe
  frame(0x1B, 0x4405, 100)     -- Kraftstoff %
  frame(0x1B, 0x4406, 1)       -- Status 1 = Trim Low
  frame(0x1B, 0x4407, 22)      -- HUB-Temperatur: kein Feld in Jet
  frame(0x0B, 0x4400, 31)      -- HubPro auf ID 12 (0x0B): zweite Physical ID
  frame(0x0B, 0x440A, 0)       -- HubPro Fluss
  frame(0x06, 0x0A10, 500)     -- fremdes Gerät auf falscher Physical ID
  simulator.sleep(0.1)
end
