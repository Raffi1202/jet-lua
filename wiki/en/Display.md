🇬🇧 English · [🇩🇪 Deutsch](../de/Anzeige.md)

# Display

## 5. The display

![Display](../../docs/bilder-simulator/Jet%20-%20Sim%20800x480%2004%20Normal.png)

The picture shows the German display. The English titles are given in brackets.

| No. | Field (place) | What it shows |
|---|---|---|
| 1 | Pills (status bar left) | State: OK green, WARNING orange, ALARM red (blinking), NO DATA grey. Next to it the turbine pill: OFF grey, START in the accent colour, RUNNING green, SHUTDOWN red. Without telemetry (NO DATA) the turbine pill is grey, its text shows the last state; SHUTDOWN stays red. Then your own switches as a pill, filled in the accent colour when on, grey outline when off (e.g. «STABI», «FAHRWERK»; not on 480 × 320). |
| 2 | Model name, run time (status bar right) | Name of the model in the radio and the duration of the current run in minutes:seconds (it runs while the turbine turns). If space is short, the model name goes first. |
| 3 | Message row (below the status bar) | Appears only when needed: red on an alarm or a shutdown, orange on a warning, each with the reason in plain text (e.g. high EGT, low fuel, or the reason of a shutdown); the affected tile has a red border. Otherwise it shows short hints in the accent colour and hints about the Studio file. |
| 4 | Bars, battery icon, page counter (far right) | Signal strength (VFR or RSSI) in four steps, the radio battery and the page, e.g. «Turbine 1/3». Page 2 (turbines) exists only with more than one turbine. |
| 5 | DREHZAHL (RPM), gauge 1 | RPM. The arc reaches the highest set or actual RPM in this run (starts again at each start) (or «RPM gauge up to»). Below in grey SET (JetCat only) or MAX. |
| 6 | EGT, gauge 2 | Exhaust gas temperature in °C, arc 350–800 °C. Below MAX = highest value in this run (starts again at each start). |
| 7 | KRAFTSTOFF (FUEL), gauge 3 | Remaining fuel in %, below it remaining ml. The % comes from the ECU; without it Jet calculates from ml and tank size. |
| 8 | ECU-AKKU (ECU BATT), gauge 4 | ECU battery voltage. The arc goes from empty to full for the ECU battery type and cell count. Below MIN. |
| 9 | STATUS (large, left) | State of the ECU as text, colour as the pill: green running, accent colour start, grey off/ready/cooling, red fault. Below «since 4:13» while it runs. Unknown code: «Code n». Tap it to see the last status changes (chapter 7). |
| 10 | «6 Läufe» («6 runs», bottom left) | Number of counted runs of this model. Tap it to open the run list. |
| 11 | FLUSS (FLOW) ml/min, field 1 | Fuel flow in ml/min, below it fuel used in this run in ml. |
| 12 | PUMPE (PUMP), field 2 | Pump voltage in V, below MAX. With Kingtech at VSpeak as power «PW». |
| 13 | SCHUB (THRUST), field 3 | Thrust in N (JetCat only), below MAX. |
| 14 | HÖHE (ALTITUDE), field 4 | Altitude in m, below MAX. |
| 15 | SPEED, field 5 | Speed in km/h, below MAX. |
| 16 | EMPFANG (SIGNAL), field 6 | «VFR 97 %», without VFR «RSSI 80 dB», below the receiver battery («RX 7.9 V») and MIN. If your receiver sends RSSI in dBm (negative), it shows «dBm». The same appears in the compact view and on the right of the header bar. |

A short grey dash instead of a number means: this value is not arriving right now or has no sensor. You can change what each gauge and field shows in the menu (chapter 8, group Fields).

**Fuel:** If the ECU sends only ml, Jet calculates the % from the **Tank size**. Whether the ml are the remaining fuel or the used fuel is set by **Fuel ml is**; default «by manufacturer». If the tank size is 0 and there is no %, the gauge shows «Set tank size» in orange.

**Several turbines:** With 2 to 4 turbines, EGT, FUEL and ECU BATT show the most critical value (highest EGT, least fuel, lowest battery); the title then carries e.g. «T2». Page 2 shows all turbines side by side (chapter 7).

### Compact view

If you choose the layout with top and bottom bars (chapter 3), Jet notices this and shows a compact view: a narrow bar at the top as in Glider: run time on the left, then the pills state and turbine, signal on the right (model name and radio battery are in the Ethos header). Warnings, alarms and hints replace the pills in this bar, below it the four gauges and eight fields: STATUS, field 1 to 6 and RUNS. Tapping RUNS opens the run list. Everything else works as in full screen.

![Compact view](../../docs/bilder-simulator/Jet%20-%20Sim%20784x316%2033%20Kompakt%20Normal.png)

Compact view on X20 and X18RS (784 × 316). On X14 and X18 / Twin X Lite it is smaller.

## 7. Operation

### Detecting runs

A run starts as soon as the turbine turns: the ECU reports a start or running status, or, without a status sensor (or without a known status text), the RPM is above 1000. The run time at the top runs. When the turbine reaches «running» (green; without a status sensor: RPM from «Idle from», default 10000), the radio says «Turbine running». When you switch it off with «Turbine off at», it says «Turbine off» (both only if «Turbine running/off» is on).

When the turbine has stood still for 5 seconds (RPM below 1000, no start or running status), the run ends and goes into the run list without a question. A run counts only from 30 seconds («Run counts from»); shorter runs, e.g. a failed start, are dropped.

![Start](../../docs/bilder-simulator/Jet%20-%20Sim%20800x480%2021%20Start.png)

Start: pill START, status in the accent colour

![Status list](../../docs/bilder-simulator/Jet%20-%20Sim%20800x480%2026%20Statusliste.png)

Tap STATUS: last status changes

### Last status changes

Tap the field STATUS. «LAST STATUS CHANGES» opens with the last 5 changes, each with the run time, newest at the top. **CLOSE** or one turn of the rotary encoder closes the window.

### Turbines (page 2)

Only with 2 to 4 turbines: swipe left. One column per turbine with RPM, EGT, fuel, ECU battery and status. Values beyond the warning are orange, beyond the alarm red.

![Turbines](../../docs/bilder-simulator/Jet%20-%20Sim%20800x480%2023%20Turbinen%202.png)

### Run list

Swipe left (twice with several turbines) or tap «n runs». The runs are on the right, newest at the top, the current one in the accent colour with «running». The column «End» shows «SF off», «Shutdown» (red) or «-». Tap a run: on the left you see Run time, Fuel used, EGT Max, RPM Max, Fuel at end, Altitude Max, Speed Max, ECU batt Min, End (after a shutdown with the ECU's text) and Turbines.

![Run list](../../docs/bilder-simulator/Jet%20-%20Sim%20800x480%2025%20Flugliste.png)

- Delete one run: tap the run, **DELETE RUN n**, then **YES, DELETE**. «Run n deleted» appears in the message row. Later numbers move up.

- Delete all runs: **CLEAR LIST**, then **YES, DELETE**. «Run list cleared» appears in the message row. The counter starts again at 1.

- **CANCEL** leaves everything as it is.

- Back to the display: **< BACK** or swipe right.

The list keeps the last 20 runs and stays when you switch off. A run that was still open when you switched off goes into the list the next time you switch on.

### End a run by hand

In the menu at the top, tap **End** next to **End run**. «End run?» appears with «It goes into the run list.». **YES, END** ends it and «Run ended» appears in the message row. A new run starts only after the turbine has stood still once.

### Announcement on a switch

When you switch **SG↓** on («Announce at»), the radio says «Fuel» with %, «Run time» with minutes and, if switched on, «Altitude» with metres. You choose what is announced in the group Announcements.

### Radios without touch (X14, X10, X12)

The rotary encoder pages from the display to the Turbines page and to the run list. On the run list it selects runs; turning back before the first run returns to the display. At the top of the menu there are **End run**, **Delete run** (first choose the number at «Run no. to delete») and **Delete whole list**, each with a confirmation.

---
[← Home](../Home.md) | [Previous](Setup.md) | [Next →](Alarms.md)
