[🇬🇧 English](../en/Sensors.md) · 🇩🇪 Deutsch

# Sensoren anzeigen und anlegen (nächste Version, noch unveröffentlicht)

Ethos legt bei **Sensoren suchen** nur Sensoren an, die in FrSkys eigener Liste stehen. Die Kennungen von **Xicoy** (0x4400–0x4406) und **JetCat** (0x5000–0x53FF) gehören nicht dazu. Darum findet die Suche diese Turbinenwerte nicht.

Jet hilft auf zwei Arten:
- **Jet liest die Werte selbst.** Die Anzeige funktioniert auch ohne Ethos-Sensoren. Xicoy-Werte nimmt Jet von jeder ID an (Telemetrieadapter 1B, HubPro direkt 0B).
- **SENSOREN ANLEGEN** legt die fehlenden Sensoren in Ethos an. Danach stehen sie unter Modell › Telemetrie und lassen sich auch für Alarme, Ansagen und andere Widgets verwenden.

Vorher: Empfänger und ECU einschalten. Die Turbine muss nicht laufen.

## 1. Feld STATUS antippen

![Feld STATUS antippen](../../docs/bilder-wiki/Jet%20-%20Anleitung%20DE%201%20Status%20antippen.png)

## 2. Statusfenster

Das Fenster zeigt die letzten Statuswechsel und hat zwei Knöpfe für die Sensoren.

![Statusfenster](../../docs/bilder-wiki/Jet%20-%20Anleitung%20DE%202%20Statusfenster.png)

## 3. Sensoren anzeigen (Telemetrie-Check)

**SENSOREN ANZEIGEN** öffnet den Telemetrie-Check. Oben steht jeder Wert, den Jet zeigt, und woher er kommt. Unten steht jeder Rahmen, der von der ECU ankommt. Mit dem Drehrad rollst du die Liste.

![Telemetrie-Check](../../docs/bilder-wiki/Jet%20-%20Anleitung%20DE%203%20Telemetrie-Check.png)

| Angabe rechts | Bedeutung |
|---|---|
| verwendet | Jet nutzt diesen Wert. |
| andere ID | Der Rahmen kommt an, aber von einer anderen ID als erwartet. Jet nutzt ihn nicht. |
| ungenutzt | Jet kennt diese Kennung nicht. |
| unglaubhaft | Der Wert liegt ausserhalb des möglichen Bereichs. |

## 4. Sensoren anlegen

**SENSOREN ANLEGEN** prüft, welche Rahmen ankommen und welche Sensoren im Modell noch fehlen. Dann fragt Jet nach.

![Rückfrage](../../docs/bilder-wiki/Jet%20-%20Anleitung%20DE%204%20Rueckfrage.png)

## 5. Bestätigung

Nach **ANLEGEN** erscheint die Meldung. Jet weist die neuen Sensoren gleich seinen Feldern zu.

![Sensoren angelegt](../../docs/bilder-wiki/Jet%20-%20Anleitung%20DE%205%20Sensoren%20angelegt.png)

## 6. Kontrolle in Ethos

Modell › Telemetrie › Sensoren: Die neuen Sensoren stehen dort mit ihren Werten.

![Ethos Telemetrie](../../docs/bilder-wiki/Jet%20-%20Anleitung%20DE%206%20Ethos%20Telemetrie.png)

## 7. Nochmals antippen

Ein zweites Antippen legt nichts doppelt an.

![Nochmals antippen](../../docs/bilder-wiki/Jet%20-%20Anleitung%20DE%207%20Nochmals%20antippen.png)

## Was angelegt wird

| Hersteller | Kennung | Name | Einheit |
|---|---|---|---|
| Xicoy | 0x4400 | Xicoy EGT | °C |
| Xicoy | 0x4401 | Xicoy RPM | U/min |
| Xicoy | 0x4402 | Xicoy Gas | % |
| Xicoy | 0x4403 | Xicoy ECU V | V |
| Xicoy | 0x4404 | Xicoy Pumpe | V |
| Xicoy | 0x4405 | Xicoy Tank | % |
| Xicoy | 0x4406 | Xicoy Status | – |
| JetCat | 0x5000–0x5010 | JetCat EGT, RPM, Soll RPM, Pumpe, ECU V, Strom, Status, Tank ml, Fluss, Tank, Schub N, Speed, Welle, Hoehe | je Wert |

- Angelegt wird nur, was gerade ankommt, mit der ID, von der es ankommt. Kommt dieselbe Kennung von zwei IDs, steht die ID im Namen, z. B. «Xicoy EGT 0B».
- Bei JetCat mit mehreren Turbinen heissen die Sensoren der Turbinen 2 bis 4 «JC2 …» bis «JC4 …».
- Jet legt sie als DIY-Sensoren an und schreibt die Werte selbst hinein, solange Jet im Modell auf einem Bildschirm eingerichtet ist. Am Sender bekamen per Lua angelegte Sensoren sonst keine Werte.
- Die Sensoren werden am internen HF-Modul angelegt.
- Kraftstoff in ml (0x0A10) wird noch nicht angelegt.
- Einen Sensor, den du nicht brauchst, löschst du in Ethos unter Modell › Telemetrie.
