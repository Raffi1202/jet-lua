🇬🇧 English · [🇩🇪 Deutsch](../de/FAQ.md)

# FAQ

**Which turbines?** JetCat (own telemetry adapter, turbines 1–4), Xicoy (TeleX), SportECU and the VSpeak ECU converter (Kingtech, Swiwin, PBS, evoJet, Hornet/Behotec, Jakadofsky, JetCat). See [Setup](Setup.md).

**Does Jet replace the GSU?** No. During the first runs, watch the GSU or the ECU display; Jet's alarms do not replace them.

**Why does an alarm come although SF is off?** By default all alarms also come with the turbine switch off. You can change it per value in the menu group «Alarm also with turbine off». Error codes and shutdown reasons always come. See [Alarms](Alarms.md).

**The RPM is 10 or 100 times too small.** Menu › Manufacturer › **RPM times**.

**Do I need Lua-Studio?** No. Without a Studio file Jet shows its built-in display. See [Lua-Studio](Lua-Studio.md).

**Which radios?** All Ethos 26.2 radios with colour display. See [Installation](Installation.md).

**After «Delete all sensors» (Ethos) Jet shows zeros or false alarms.** Jet holds on to the old, now dead sources. After creating the sensors again, tap **Reassign** next to **Reassign turbine values** at the top of the widget menu and choose **YES, REASSIGN**: Jet then takes the new sensors. This is intended and necessary because Jet cannot tell a deleted source from a quiet one.

**«Check assignment» still shows «no sensor» after «Search».** The search only runs once the menu is closed (Ethos does not call the widget while its menu is open). Close and reopen the menu and the result is there.

**The automatic search.** After the first start Jet keeps searching (every 10 seconds) while RPM or EGT are empty and telemetry is present. Sensors that appear later are assigned by themselves.

---
[← Home](../Home.md) | [Previous](Lua-Studio.md) | [Next →](Troubleshooting.md)
