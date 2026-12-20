🇬🇧 English · [🇩🇪 Deutsch](../de/Anzeige.md)

# Display

## 5. The display

![Display](../../docs/bilder-simulator/Jet%20-%20Sim%20800x480%2004%20Normal.png)

The picture shows the German display. The English titles are given in brackets.

| No. | Field (place) | What it shows |
|---|---|---|
| 1 | Pills (status bar left) | State: OK green, WARNING orange, ALARM red (blinking), NO DATA grey. Next to it the turbine pill, like the drive pill of our other Luas: OFF green outline, START orange outline, RUNNING filled in the accent colour, SHUTDOWN red outline. Without telemetry (NO DATA) the turbine pill is grey, its text shows the last state; SHUTDOWN stays red. Then your own switches as a pill, filled in the accent colour when on, grey outline when off (e.g. «STABI», «FAHRWERK»; not on 480 × 320). |
| 2 | Model name, run time (status bar right) | Name of the model in the radio and the duration of the current run in minutes:seconds (it runs while the turbine turns). If space is short, the model name goes first. |
| 3 | Message row (below the status bar) | Appears only when needed: red on an alarm or a shutdown, orange on a warning, each with the reason in plain text (e.g. high EGT, low fuel, or the reason of a shutdown); the affected tile has a red border. Otherwise it shows short hints in the accent colour and hints about the Studio file. |
| 4 | Bars, battery icon, page counter (far right) | Signal strength (VFR or RSSI) in four steps, the radio battery and the page, e.g. «1/3». Tapping the page counter goes to the next page. Page 4 (turbines) exists only with more than one turbine, then it shows «1/4». |
| 5 | DREHZAHL (RPM), gauge 1 | RPM. The arc reaches the highest set or actual RPM in this run (starts again at each start) (or «RPM gauge up to»). Below in grey SET (JetCat only) or MAX. |
| 6 | EGT, gauge 2 | Exhaust gas temperature in °C, arc 350–800 °C. Below MAX = highest value in this run (starts again at each start). |
| 7 | KRAFTSTOFF (FUEL), gauge 3 | Remaining fuel in %, below it remaining ml. The % comes from the ECU; without it Jet calculates from ml and tank size. |
| 8 | ECU-AKKU (ECU BATT), gauge 4 | ECU battery voltage. The arc goes from empty to full for the ECU battery type and cell count. Below MIN. |
| 9 | STATUS (large, left) | State of the ECU as text: green running, white start, grey off/ready/cooling, red fault. Below «since 4:13» while it runs. Unknown code: «Code n». Tap it to see the last status changes (chapter 7). |
| 10 | «6 Läufe» («6 runs», bottom left) | Number of counted runs of this model. Tap it to open the Runs page (page 3). |
| 11 | FLUSS (FLOW) ml/min, field 1 | Fuel flow in ml/min, below it fuel used in this run in ml. |
| 12 | PUMPE (PUMP), field 2 | Pump voltage in V, below MAX. With Kingtech at VSpeak as power «PW». |
| 13 | SCHUB (THRUST), field 3 | Thrust in N (JetCat only), below MAX. |
| 14 | HÖHE (ALTITUDE), field 4 | Altitude in m, below MAX. |
| 15 | SPEED, field 5 | Speed in km/h, below MAX. |
| 16 | EMPFANG (SIGNAL), field 6 | «VFR 97 %», without VFR «RSSI 80 dB», below the receiver battery («RX 7.9 V») and MIN. If your receiver sends RSSI in dBm (negative), it shows «dBm». The same appears in the compact view and on the right of the header bar. |

A short grey dash instead of a number means: this value is not arriving right now or has no sensor. You can change what each gauge and field shows in the menu (chapter 8, group Fields and scales).

The tiles below the gauges sit in the same grid of four columns as the gauges. A stripe at the top of each gauge and a bar on the left of each tile show the state: green while a monitored value is good, orange on a warning, red on an alarm; values without limits have the stripe in the accent colour.

**Fuel:** If the ECU sends only ml, Jet calculates the % from the **Tank size**. Whether the ml are the remaining fuel or the used fuel is set by **Fuel ml is**; default «by manufacturer». If the tank size is 0 and there is no %, the gauge shows «Set tank size» in orange.

**Several turbines:** With 2 to 4 turbines, EGT, FUEL and ECU BATT show the most critical value (highest EGT, least fuel, lowest battery); the title then carries e.g. «T2». Page 4 shows all turbines side by side (chapter 7).

### Compact view

If you choose the layout with top and bottom bars (chapter 3), Jet notices this and shows a compact view: a narrow bar at the top as in Glider: run time on the left, then the pills state and turbine, signal on the right (model name and radio battery are in the Ethos header). Warnings, alarms and hints replace the pills in this bar, below it the four gauges and eight fields: STATUS, field 1 to 6 and RUNS. Tapping RUNS opens the Runs page. Everything else works as in full screen.

![Compact view](../../docs/bilder-simulator/Jet%20-%20Sim%20784x316%2033%20Kompakt%20Normal.png)

Compact view on X20 and X18RS (784 × 316). On X14 and X18 / Twin X Lite it is smaller.

## 7. Operation

### Pages

Jet has the same page order as our other Luas: **1** display, **2** Power, **3** Runs and, only with 2 to 4 turbines, **4** Turbines. You page by swiping left and right, by tapping the page counter at the top right (next page, after the last back to page 1) or with the rotary encoder. Swiping and the rotary encoder also work in the compact view; it has no page counter.

### Detecting runs

A run starts as soon as the turbine turns: the ECU reports a start or running status, or, without a status sensor (or without a known status text), the RPM is above 1000. The run time at the top runs. When the turbine reaches «running» (green; without a status sensor: RPM from «Idle from», default 10000), the radio says «Turbine running». When you switch it off with «Turbine off at», it says «Turbine off» (both only if «Turbine running/off» is on).

When the turbine has stood still for 5 seconds (RPM below 1000, no start or running status), the run ends and goes into the run list without a question. A run counts only from 30 seconds («Run counts from»); shorter runs, e.g. a failed start, are dropped.

![Start](../../docs/bilder-simulator/Jet%20-%20Sim%20800x480%2021%20Start.png)

Start: pill START with orange outline, status white

![Status list](../../docs/bilder-simulator/Jet%20-%20Sim%20800x480%2026%20Statusliste.png)

Tap STATUS: last status changes

### Last status changes

Tap the field STATUS. «LAST STATUS CHANGES» opens with the last 5 changes, each with the run time, newest at the top. **CLOSE** or one turn of the rotary encoder closes the window.

### Power (page 2)

Swipe left once. At the top are the batteries: ECU battery, receiver battery and receiver battery 2, each with voltage and MIN. With a cell sensor assigned (menu › Sensors › «Cells ECU battery» or «Cells receiver battery») Jet shows one bar per cell, the difference Δ on the left and the lowest cell on the right. Without a cell sensor the battery is one bar from empty to full. Below is the signal per receiver (RX1, RX2): VFR in % (without VFR the RSSI), plus 2.4 GHz and, if assigned, 900 MHz, the lowest value in grey. Only what has a sensor is shown.

![Power](../../docs/bilder-simulator/Jet%20-%20Sim%20800x480%2029d%20Englisch%20Elektrik.png)

### Runs (page 3)

Swipe left twice or tap «n runs». The runs are on the right with No, Duration, fuel used (ml) and End, newest at the top, the current one with a border in the accent colour and «running». The column «End» shows «SF off», «Shutdown» (red) or «-». After a run the finished run is selected. Tap a run: on the left you see Duration, Used, Turbines, End (after a shutdown in red with the ECU's text), Max. EGT, Max. RPM, Max. altitude, Max. speed, Min. ECU batt and Fuel at end. Values without a sensor are left out, the others move up. The title is «RUN n», for the current run «RUN n - RUNNING».

![Runs](../../docs/bilder-simulator/Jet%20-%20Sim%20800x480%2025c%20Englisch%20Laeufe.png)

- Delete one run: tap the run, **DELETE RUN n**, then **YES, DELETE**. «Run n deleted» appears in the message row. Later numbers move up.

- Delete all runs: **CLEAR LIST**, then **YES, DELETE**. «Run list cleared» appears in the message row. The counter starts again at 1.

- **CANCEL** leaves everything as it is.

- Back to the display: **< BACK**.

The list keeps the last 20 runs and stays when you switch off. A run that was still open when you switched off goes into the list the next time you switch on.

### Turbines (page 4)

Only with 2 to 4 turbines: swipe left three times. One tile per turbine with RPM, EGT, fuel, ECU battery and status. The bar on the left is green while everything is good, orange on a warning, red on an alarm; values beyond the warning are orange, beyond the alarm red.

![Turbines](../../docs/bilder-simulator/Jet%20-%20Sim%20800x480%2023%20Turbinen%202.png)

### End a run by hand

In the menu at the top, tap **End** next to **End run**. «End run?» appears with «It goes into the run list.». **YES, END** ends it and «Run ended» appears in the message row. A new run starts only after the turbine has stood still once.

### Announcement on a switch

When you switch **SG↓** on («Announce at»), the radio says «Fuel» with %, «Run time» with minutes and, if switched on, «Altitude» with metres. You choose what is announced in the group Announcements.

### Radios without touch (X14, X10, X12)

The rotary encoder pages from the display to the Power page and to the Runs page. On the Runs page it selects runs; turning back before the first run returns to the Power page, turning on after the last run goes to the Turbines page (if there is one). At the top of the menu there are **End run**, **Delete run** (first choose the number at «Run no. to delete») and **Delete whole list**, each with a confirmation.

---
[← Home](../Home.md) | [Previous](Setup.md) | [Next →](Alarms.md)
