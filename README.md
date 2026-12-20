# Jet – display for turbines (FrSky Ethos)

**English** · [Deutsch](README.de.md) · Documentation: [Wiki (English)](wiki/en/Installation.md) · [Wiki (Deutsch)](wiki/de/Installation.md)

This project is open source and free. If you like it, you can support it with a donation:

<a href="https://paypal.me/RaphaelHunziker"><img src=".github/paypal-donate.png" alt="Donate with PayPal" width="200"></a>

> **Configure on your PC with [Lua-Studio](https://github.com/Raffi1202/lua-studio)** – arrange the screen, choose values and alarms, then transfer to the radio. Download: [latest release](https://github.com/Raffi1202/lua-studio/releases/latest) · [Wiki](https://github.com/Raffi1202/lua-studio/tree/main/wiki)

**Jet** is an Ethos widget (full screen or compact view with the Ethos bars) for turbine jets on FrSky radios with a
colour display. It shows RPM, EGT, fuel, ECU battery and the ECU status as text, with two limits per value (warning
and alarm), voice announcements, fuel announcements in steps, shutdown detection with the reason, and a list of turbine
runs. Display, menu and voice are in German and English.

![Jet on 800 × 480, dark theme (Ethos simulator)](docs/bilder-simulator/Jet%20-%20Sim%20800x480%2012b%20Englisch%20Normal.png)

![Jet on 800 × 480, light theme (Ethos simulator)](docs/bilder-simulator/Jet%20-%20Sim%20hell%20800x480%2012b%20Englisch%20Normal.png)

![Jet with an EGT and fuel alarm (Ethos simulator)](docs/bilder-simulator/Jet%20-%20Sim%20800x480%2012%20Englisch.png)

- **Several brands:** JetCat with its own telemetry adapter (up to 4 engines), Xicoy TeleX, SportECU, and the VSpeak ECU
  converter for Kingtech, Swiwin, PBS, evoJet, Hornet/Behotec, Jakadofsky and JetCat. Jet detects the brand from the
  sensors, or you choose it in the menu. Jet reads the JetCat, Xicoy and SportECU values for which Ethos creates no
  sensors directly from the telemetry.
- **Four pages** (new in 0.13.0): 1 display, 2 Power (ECU battery, receiver batteries with cells, signal per receiver
  with 2.4 GHz and 900 MHz), 3 Runs, 4 Turbines (only with 2–4 turbines). Page by swiping, tapping the page counter or
  with the rotary encoder. Same line as all our Luas (grid, tiles, rings, colours). Turbine pill: OFF green outline,
  START orange outline, RUNNING filled in the accent colour, SHUTDOWN red outline.
- **Shutdown with reason:** «Turbine off» and the reason («Flameout», «Out of fuel», «Battery low» …) when the turbine
  stops without the turbine-off switch or with an ECU error code.
- **Alarm also with turbine off** (new in 0.4.0): per value, on by default. ECU error codes and shutdown reasons always come.
- **Fuel flow** (new in 0.12.0): if the ECU sends no flow, Jet calculates ml/min from the change of fuel ml.
- **Second receiver** (new in 0.12.0): RSSI 2 and receiver battery 2 as sources and fields, with limits.
- **Contradicting sources** (new in 0.4.0): a warning if the assigned sensor clearly differs from the ECU telemetry.
- **Lua-Studio:** a settings file per model (`scripts/studio/<id>.jet.lua`) places values freely (number, ring, bar,
  trend or status, own colours; symbols were removed in 0.6.0) and sets settings and limits. Without it Jet shows its built-in display.

**Status:** stable release.

## Quick start

1. Download `Jet-0.13.0.zip` from the latest [release](https://github.com/Raffi1202/jet-lua/releases).
2. Connect the radio via USB, choose **Ethos Suite** on the radio and open the **FrSky Suite** on the computer.
3. Suite › **Lua library** › **Install from local ZIP** › choose the ZIP. Restart the radio.
4. Model › Screens › **+** › layout **Full screen** (or with bars) › tap the box › widget **Jet**.
5. Switch on model and turbine: Jet assigns the sensors itself. Then set **tank size** and **ECU battery** in the
   widget menu under **Turbine**.

**Install from the source code** (instead of the ZIP): copy the folder `src/jet` to the SD card as `scripts/jet`, restart the radio, then
choose the widget **Jet** (Model › Screens › **+** › layout › tap the box › widget **Jet**).

**Signal (reception).** The search takes VFR first (0xF010), then RX VFR (0xF011), otherwise RSSI. The display shows VFR in %,
without VFR the RSSI in dB (e.g. «VFR 97 %», «RSSI 80 dB»). When setting up and at «Search» Jet takes VFR instead of an RSSI set by the search; in operation the source never changes
(the background search only fills empty fields). A source you choose by hand in the menu stays. If you delete a telemetry sensor in the model, Jet empties
that field (a dash); press «Search» and the search fills it again. Losing telemetry in flight never empties a field.

Full instructions: [`docs/Jet - Manual.pdf`](docs/Jet%20-%20Manual.pdf) (German: [`docs/Jet - Anleitung.pdf`](docs/Jet%20-%20Anleitung.pdf))
and the [wiki](wiki/Home.md). Please report problems via *Issues*.

## Tests

Lua tests and simulator runs: what each test does, how to call it and what it needs is in [`test/LIESMICH.md`](test/LIESMICH.md) (German, short English paragraph at the end).

## Radios

All FrSky radios with Ethos 26.2 or newer and a colour display:

| Display | Radios |
|---|---|
| 800 × 480, touch | X20, X20S, X20HD, X20 Pro, X20R, X20RS, X18R, X18RS |
| 640 × 360, no touch | Twin X14, X14S |
| 480 × 320, touch | X18, X18S, X18SE, Twin X Lite, Twin X Lite S |
| 480 × 272, no touch | X10, X10S, X10 Express, X12S (with Ethos) |

Jet needs about 170 KB of Lua memory, with a Studio file about 100–115 KB more; after switching to a model without
Jet about 5 KB stay.

Saved settings: If a model is copied in Ethos, the sensors come along, numbers, channels and switches do not (the model file belongs to the original).

**Note:** During the first runs, watch the GSU or the ECU display; Jet's alarms do not replace them.

## Related projects

| Project | What it does |
|---|---|
| [Electric](https://github.com/Raffi1202/electric-lua) | Ethos widget for electric models |
| [Heli](https://github.com/Raffi1202/heli-lua) | Ethos widget for helicopters with telemetry (any flybarless system) |
| [Glider](https://github.com/Raffi1202/glider-lua) | Ethos widget for gliders (vario, thermals) |
| [Gas Engine ECU / Carb](https://github.com/Raffi1202/gas-engine-lua) | Ethos widgets for gas engines |
| [Lua-Studio](https://github.com/Raffi1202/lua-studio) | PC app to set up the widgets (Mac/Windows) |

## License

GPL-3.0, see [LICENSE](LICENSE). The module `src/jet/studio_symbole.lua` comes from Lua-Studio (same author, same
license; since 0.6.0 it only draws decorations, no symbols). The test symbols in `test/studio/symbole/` (only used to check that older files still load) are partly based on Tabler Icons (MIT, © Paweł Kuna), license text there.
