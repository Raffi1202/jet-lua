🇬🇧 English · [🇩🇪 Deutsch](../de/Sensoren.md)

# Show and create sensors (next version, not yet released)

On **Discover new sensors**, Ethos only creates sensors that are in FrSky's own list. The IDs of **Xicoy** (0x4400–0x4406) and **JetCat** (0x5000–0x53FF) are not in it. That is why discovery does not find these turbine values.

Jet helps in two ways:
- **Jet reads the values itself.** The display works without Ethos sensors. Jet accepts Xicoy values from any ID (telemetry adapter 1B, HubPro direct 0B).
- **CREATE SENSORS** creates the missing sensors in Ethos. After that they are listed under Model › Telemetry and can also be used for alarms, announcements and other widgets.

First switch on the receiver and the ECU. The turbine does not need to run.

## 1. Tap the STATUS field

![Tap the STATUS field](../../docs/bilder-wiki/Jet%20-%20Anleitung%20EN%201%20Status%20antippen.png)

## 2. Status window

The window shows the last status changes and has two buttons for the sensors.

![Status window](../../docs/bilder-wiki/Jet%20-%20Anleitung%20EN%202%20Statusfenster.png)

## 3. Show sensors (telemetry check)

**SHOW SENSORS** opens the telemetry check. At the top: every value Jet shows and where it comes from. Below: every frame that arrives from the ECU. Turn the rotary encoder to scroll.

![Telemetry check](../../docs/bilder-wiki/Jet%20-%20Anleitung%20EN%203%20Telemetrie-Check.png)

| Text on the right | Meaning |
|---|---|
| used | Jet uses this value. |
| other ID | The frame arrives, but from another ID than expected. Jet does not use it. |
| unused | Jet does not know this ID. |
| implausible | The value is outside the possible range. |

## 4. Create sensors

**CREATE SENSORS** checks which frames arrive and which sensors are still missing in the model. Then Jet asks.

![Question](../../docs/bilder-wiki/Jet%20-%20Anleitung%20EN%204%20Rueckfrage.png)

## 5. Confirmation

After **CREATE** the message appears. Jet assigns the new sensors to its fields right away.

![Sensors created](../../docs/bilder-wiki/Jet%20-%20Anleitung%20EN%205%20Sensoren%20angelegt.png)

## 6. Check in Ethos

Model › Telemetry › Sensors: the new sensors are listed with their values.

![Ethos telemetry](../../docs/bilder-wiki/Jet%20-%20Anleitung%20EN%206%20Ethos%20Telemetrie.png)

## 7. Tap again

Tapping again creates nothing twice.

![Tap again](../../docs/bilder-wiki/Jet%20-%20Anleitung%20EN%207%20Nochmals%20antippen.png)

## What is created

| Make | ID | Name | Unit |
|---|---|---|---|
| Xicoy | 0x4400 | Xicoy EGT | °C |
| Xicoy | 0x4401 | Xicoy RPM | rpm |
| Xicoy | 0x4402 | Xicoy Throttle | % |
| Xicoy | 0x4403 | Xicoy ECU V | V |
| Xicoy | 0x4404 | Xicoy Pump | V |
| Xicoy | 0x4405 | Xicoy Fuel | % |
| Xicoy | 0x4406 | Xicoy Status | – |
| JetCat | 0x5000–0x5010 | JetCat EGT, RPM, Set RPM, Pump, ECU V, Current, Status, Fuel ml, Flow, Fuel, Thrust N, Speed, Shaft, Alt | per value |

- Only what arrives right now is created, with the ID it comes from. If the same AppID comes from two IDs, the ID is part of the name, e.g. «Xicoy EGT 0B».
- With several JetCat turbines, the sensors of turbines 2 to 4 are named «JC2 …» to «JC4 …».
- Jet creates them as DIY sensors and writes the values into them itself, as long as Jet is set up on a screen of the model. On the radio, sensors created by Lua did not get values otherwise.
- The sensors are created on the internal RF module.
- Fuel in ml (0x0A10) is not created yet.
- To remove a sensor you do not need, delete it in Ethos under Model › Telemetry.
- The screens are shown with the German interface; with English selected, Jet shows SHOW SENSORS, CREATE SENSORS and «… sensors created».
