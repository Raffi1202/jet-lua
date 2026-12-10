[🇬🇧 English](../en/FAQ.md) · 🇩🇪 Deutsch

# FAQ

**Welche Turbinen?** JetCat (eigener Telemetrieadapter, Turbine 1–4), Xicoy (TeleX), SportECU und der VSpeak-ECU-Converter (Kingtech, Swiwin, PBS, evoJet, Hornet/Behotec, Jakadofsky, JetCat). Siehe [Einrichten](Einrichten.md).

**Ersetzt Jet die GSU?** Nein. Bei den ersten Läufen auf die GSU bzw. die Anzeige der ECU achten; die Alarme von Jet ersetzen sie nicht.

**Warum kommt ein Alarm, obwohl SF auf aus steht?** Ab Werk kommen alle Alarme auch bei Turbine aus. Je Wert änderbar im Menü, Gruppe «Alarm auch bei Turbine aus». Fehlercodes und Abschaltgründe kommen immer. Siehe [Alarme](Alarme.md).

**Die Drehzahl ist 10- oder 100-mal zu klein.** Menü › Hersteller › **Drehzahl mal**.

**Brauche ich Lua-Studio?** Nein. Ohne Studio-Datei zeigt Jet seine eingebaute Anzeige. Siehe [Lua-Studio](Lua-Studio.md).

**Welche Sender?** Alle mit Ethos 26.2 und Farbdisplay. Siehe [Installation](Installation.md).

**Sensoren gelöscht oder neu gesucht (Ethos, «Alle Sensoren löschen»).** Jet erkennt einen gelöschten Telemetriesensor: sein Wert gilt sofort als «kein Wert» (Strich, kein Alarm, keine Ansage), das zugehörige Feld leert Jet nach wenigen Sekunden (Menü «---»); ein Sensor, der nur kein Signal hat, wird nie geleert. Nach dem Neuanlegen im Widget-Menü **Suchen** drücken: die Suche füllt die leeren Felder wieder. Schalter, Geber und Kanäle bleiben unberührt.

**«Zuordnung prüfen» zeigt nach «Suchen» noch «kein Sensor».** Die Suche läuft erst, wenn das Menü geschlossen ist (Ethos ruft das Widget bei offenem Menü nicht auf). Menü schliessen und wieder öffnen, dann steht das Ergebnis da.

**Die automatische Suche.** Jet sucht nach dem ersten Start weiter (alle 10 Sekunden), solange Drehzahl oder EGT leer sind und Telemetrie da ist. Sensoren, die erst später erscheinen, werden also von selbst zugewiesen.

---
[← Start](../Home.md) | [Zurück](Lua-Studio.md) | [Weiter →](Fehlerbehebung.md)
