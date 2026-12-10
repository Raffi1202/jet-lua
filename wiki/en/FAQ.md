🇬🇧 English · [🇩🇪 Deutsch](../de/FAQ.md)

# FAQ

**Which turbines?** JetCat (own telemetry adapter, turbines 1–4), Xicoy (TeleX), SportECU and the VSpeak ECU converter (Kingtech, Swiwin, PBS, evoJet, Hornet/Behotec, Jakadofsky, JetCat). See [Setup](Setup.md).

**Does Jet replace the GSU?** No. During the first runs, watch the GSU or the ECU display; Jet's alarms do not replace them.

**Why does an alarm come although SF is off?** By default all alarms also come with the turbine switch off. You can change it per value in the menu group «Alarm also with turbine off». Error codes and shutdown reasons always come. See [Alarms](Alarms.md).

**The RPM is 10 or 100 times too small.** Menu › Manufacturer › **RPM times**.

**Do I need Lua-Studio?** No. Without a Studio file Jet shows its built-in display. See [Lua-Studio](Lua-Studio.md).

**Which radios?** All Ethos 26.2 radios with colour display. See [Installation](Installation.md).

**Sensors deleted or searched again (Ethos, «Delete all sensors»).** Jet notices a deleted telemetry sensor: its value counts as «no value» at once (dash, no alarm, no announcement) and Jet empties the matching field after a few seconds (menu «---»); a sensor that merely has no signal is never emptied. After creating the sensors again press **Search** in the widget menu: the search fills the empty fields again. Switches, sticks and channels are left alone.

**«Check assignment» still shows «no sensor» after «Search».** The search only runs once the menu is closed (Ethos does not call the widget while its menu is open). Close and reopen the menu and the result is there.

**The automatic search.** After the first start Jet keeps searching (every 10 seconds) while RPM or EGT are empty and telemetry is present. Sensors that appear later are assigned by themselves.

---
[← Home](../Home.md) | [Previous](Lua-Studio.md) | [Next →](Troubleshooting.md)
