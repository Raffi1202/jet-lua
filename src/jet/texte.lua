-- Jet: alle Texte der Anzeige in zwei Sprachen. Jeder Text steht genau einmal hier: { deutsch, englisch }.
-- Der Kern holt sich nur die Texte der gewählten Sprache (1 = Deutsch, 2 = English) und gibt den Rest wieder frei.
-- Texte des Menüs stehen bei den Einstellungen in felder.lua, Statustexte der ECUs in status.lua.
-- Meldungen im Protokoll (print) bleiben deutsch.
local TEXT = {
  -- Turbinen-Pille
  -- Kopfzeile (0.10.0, wie Glider): Zustand, Empfang, Seitennamen vor dem Seitenzähler
  ok = { "OK", "OK" }, warnung = { "WARNUNG", "WARNING" }, alarm = { "ALARM", "ALARM" }, keine = { "KEINE DATEN", "NO DATA" },
  empfang = { "Empfang", "Link" }, seite1 = { "Turbine", "Turbine" }, seite2 = { "Turbinen", "Turbines" }, seite3 = { "Läufe", "Runs" },
  pAus = { "AUS", "OFF" }, pStart = { "START", "START" }, pLaeuft = { "LÄUFT", "RUNNING" }, pAbsch = { "ABSCHALTUNG", "SHUTDOWN" },
  -- Titel der Tachos und Felder (lang, kurz für 480 x 320 und kompakt)
  t1 = { "DREHZAHL", "RPM" }, t2 = { "EGT", "EGT" }, t3 = { "KRAFTSTOFF", "FUEL" }, t3k = { "KRAFTST.", "FUEL" },
  t4 = { "ECU-AKKU", "ECU BATT" }, t5 = { "STATUS", "STATUS" }, t6 = { "FLUSS", "FLOW" }, t7 = { "PUMPE", "PUMP" },
  t8 = { "SCHUB", "THRUST" }, t9 = { "HÖHE", "ALTITUDE" }, t9k = { "HÖHE", "ALT." }, t10 = { "SPEED", "SPEED" }, t11 = { "EMPFANG", "SIGNAL" },
  t12 = { "GAS", "THROTTLE" }, t13 = { "WELLE", "SHAFT" }, t14 = { "ECU-STROM", "ECU CURR." }, t15 = { "LAUFZEIT", "RUN TIME" },
  t16 = { "KRAFTSTOFF ML", "FUEL ML" }, t17 = { "RX-AKKU", "RX BATT" }, t18 = { "EMPFANG 2", "SIGNAL 2" }, t19 = { "RX-AKKU 2", "RX BATT 2" },
  umin = { "U/min", "rpm" }, volt = { "VOLT", "VOLT" },
  soll = { "SOLL", "SET" }, hoechst = { "MAX", "MAX" }, tiefst = { "MIN", "MIN" },
  verbr = { "%s ml verbr.", "%s ml used" }, rest = { "Rest %s ml", "Left %s ml" }, seit = { "seit %s", "since %s" }, code = { "Code %s", "Code %s" },
  turbineAus = { "Turbine aus %s", "Turbine off %s" }, absch = { "Abschaltung %s", "Shutdown %s" },
  laeufe = { "%s Läufe", "%s runs" }, lauf1 = { "1 Lauf", "1 run" },
  tankEinst = { "Tankgrösse einstellen", "Set tank size" },
  ausMl = { "aus ml", "from ml" },
  hersteller = { "JetCat", "Xicoy", "SportECU", "VSpeak", "von Hand" },
  herstellerEn = { "JetCat", "Xicoy", "SportECU", "VSpeak", "manual" },
  -- Seite 2 Elektrik (Linie)
  e24 = { "2,4 GHz", "2.4 GHz" }, e900 = { "900 MHz", "900 MHz" },
  -- Seite 4 (Turbinen)
  turbine = { "TURBINE %s", "TURBINE %s" },
  -- Statusliste (Feld STATUS antippen)
  statusListe = { "LETZTE STATUSWECHSEL", "LAST STATUS CHANGES" }, keineWechsel = { "Noch keine Wechsel", "No changes yet" },
  schliessen = { "SCHLIESSEN", "CLOSE" },
  -- Telemetrie-Check (0.13.0, aus der Statusliste): was Jet empfängt und woher jeder Wert kommt
  telemetrie = { "SENSOREN ANZEIGEN", "SHOW SENSORS" }, tcTitel = { "TELEMETRIE-CHECK", "TELEMETRY CHECK" },
  -- Sensoren anlegen (0.13.0): Turbinen-AppIDs, die Ethos bei der Suche nicht anlegt
  anlegen = { "SENSOREN ANLEGEN", "CREATE SENSORS" }, anlegenK = { "SENS. ANLEGEN", "CREATE SENS." },
  telemetrieK = { "SENS. ZEIGEN", "SHOW SENS." }, qAnlegen = { "%s Sensoren anlegen?", "Create %s sensors?" },
  jaAnlegen = { "ANLEGEN", "CREATE" }, anFertig = { "%s Sensoren angelegt", "%s sensors created" },
  anKeine = { "Keine ECU-Rahmen: ECU einschalten", "No ECU frames: switch the ECU on" },
  anAlle = { "Alle Sensoren sind schon angelegt", "All sensors already exist" },
  anFehler = { "Sensoren anlegen nicht möglich", "Cannot create sensors" },
  tcWerte = { "WERTE IN JET", "VALUES IN JET" }, tcRahmen = { "RAHMEN VON DER ECU", "FRAMES FROM THE ECU" },
  tcKeine = { "Keine ECU-Rahmen empfangen", "No ECU frames received" },
  tcHerst = { "Hersteller: %s", "Manufacturer: %s" }, tcGewaehlt = { "gewählt", "selected" }, tcErkannt = { "erkannt", "detected" },
  tcOffen = { "nicht erkannt", "not detected" },
  tcVonRahmen = { "ECU-Rahmen", "ECU frame" }, tcVonSensor = { "Sensor %s", "Sensor %s" }, tcOhne = { "keine Quelle", "no source" },
  tcG0 = { "verwendet", "used" }, tcG1 = { "ungenutzt", "unused" }, tcG2 = { "unglaubhaft", "implausible" },
  tcG3 = { "andere ID", "other ID" }, tcAlter = { "%s s", "%s s" },
  -- Seite 3 (Läufe)
  lauf = { "LAUF %s", "RUN %s" }, laufLaeuft = { "LAUF %s - LÄUFT", "RUN %s - RUNNING" }, laufListe = { "LÄUFE", "RUNS" }, fertig = { "%s fertig", "%s done" },
  laeuft = { "läuft", "running" }, laeuftK = { "läuft", "run" },
  nr = { "Nr", "No" }, dauer = { "Dauer", "Duration" }, ende = { "Ende", "End" }, kVerbrauch = { "ml", "ml" },
  -- Werte des Laufs (Linie: «Dauer», «Verbrauch», «Max. …», «Min. …», «… am Ende»)
  dLaufzeit = { "Dauer", "Duration" }, dVerbraucht = { "Verbrauch", "Used" }, dEgt = { "Max. EGT", "Max. EGT" },
  dRpm = { "Max. Drehzahl", "Max. RPM" }, dKraftstoff = { "Kraftstoff am Ende", "Fuel at end" }, dHoehe = { "Max. Höhe", "Max. altitude" },
  dSpeed = { "Max. Speed", "Max. speed" }, dEcu = { "Min. ECU-Akku", "Min. ECU batt" }, dEnde = { "Ende", "End" },
  dTurbinen = { "Turbinen", "Turbines" },
  -- Kurztexte derselben 10 Werte für sehr kleine Fenster (Seite 3, einzeilig), Reihenfolge wie dort
  dKurz = { "Dauer|Verbr.|Turb.|Ende|EGT|Drehz.|Höhe|Speed|ECU|Kraftst.", "Time|Used|Turb.|End|EGT|RPM|Alt|Speed|ECU|Fuel" },
  -- dieselben Kurztexte schon als Liste (Seite 3, 480 breit: kein Zerlegen im paint, Befehlsgrenze)
  dKurzL = { { "Dauer", "Verbr.", "Turb.", "Ende", "EGT", "Drehz.", "Höhe", "Speed", "ECU", "Kraftst." },
    { "Time", "Used", "Turb.", "End", "EGT", "RPM", "Alt", "Speed", "ECU", "Fuel" } },
  eSf = { "SF aus", "SF off" }, eNormal = { "normal", "normal" }, eAbsch = { "Abschaltung", "Shutdown" }, eAbschK = { "Abschalt.", "Shutdown" },
  keineLaeufe = { "Noch keine Läufe", "No runs yet" }, laedt = { "Läufe werden geladen …", "Loading runs …" }, antippen = { "Lauf in der Liste antippen", "Tap a run in the list" },
  zurueck = { "< ZURÜCK", "< BACK" }, laufLoeschen = { "LAUF %s LÖSCHEN", "DELETE RUN %s" },
  laufLoeschen0 = { "LAUF LÖSCHEN", "DELETE RUN" }, listeLoeschen = { "LISTE LÖSCHEN", "CLEAR LIST" },
  -- Hinweise (%s = Anzahl)
  autoSuche = { "%s Sensoren automatisch zugewiesen", "%s sensors assigned automatically" },
  neuSuche = { "%s Sensoren neu zugewiesen", "%s sensors newly assigned" },
  geloescht = { "Lauf %s gelöscht", "Run %s deleted" }, listeWeg = { "Flugliste gelöscht", "Run list cleared" },
  laufBeendet = { "Lauf beendet", "Run ended" },
  -- Rückfragen
  qLoeschen = { "Lauf %s löschen?", "Delete run %s?" }, qLoeschenZ = { "Die Nummern danach rücken nach.", "The following numbers move up." },
  qListe = { "Alle Läufe löschen?", "Delete all runs?" }, qListeZ = { "Der Zähler beginnt wieder bei 1.", "The counter starts again at 1." },
  jaLoeschen = { "JA, LÖSCHEN", "YES, DELETE" },
  qEnde = { "Lauf beenden?", "End run?" }, qEndeZ = { "Er kommt in die Flugliste.", "It goes into the run list." },
  jaEnde = { "JA, BEENDEN", "YES, END" },
  abbrechen = { "ABBRECHEN", "CANCEL" },
  herstellerWaehlen = { "Hersteller wählen", "Select manufacturer" },
  -- Menü (Kopf)
  mSuchen = { "Sensoren automatisch suchen", "Find sensors automatically" },
  mKnopf = { "Suchen (nur leere)", "Search (empty only)" },
  mErkannt = { "Erkannt", "Detected" }, mNichts = { "noch nichts", "nothing yet" },
  mNeu = { "Turbinenwerte neu zuordnen", "Reassign turbine values" }, mNeuK = { "Neu", "Reassign" },
  qNeu = { "Turbinenwerte neu zuordnen?", "Reassign turbine values?" },
  qNeuZ = { "Sensoren nicht auf ID 0x1B werden ersetzt.", "Sensors not on ID 0x1B are replaced." },
  jaNeu = { "JA, NEU", "YES, REASSIGN" },
  mEnde = { "Lauf beenden", "End run" }, mEndeK = { "Beenden", "End" },
  mNr = { "Lauf Nr. zum Löschen", "Run no. to delete" }, mLoeschen = { "Lauf löschen", "Delete run" },
  mLoeschenK = { "Löschen", "Delete" }, mListe = { "Ganze Liste löschen", "Delete whole list" },
  mZuordnung = { "Zuordnung prüfen", "Check assignment" },
  mSucheHinweis = { "Nach «Suchen»: Menü schliessen, dann ist die Suche fertig", "After «Search»: close the menu, then the search is done" },
  mPasst = { "%s Sensoren passen, gewählt: %s - bitte prüfen", "%s sensors match, chosen: %s - please check" },
  mKeiner = { "kein Sensor", "no sensor" },
  -- Studio-Datei (Lua-Studio-Format v1)
  studioKaputt = { "Studio-Datei kaputt - Standard", "Studio file broken - default" },
  studioZuNeu = { "Studio-Datei zu neu - Lua aktualisieren", "Studio file too new - update the Lua" },
  studioFehler = { "Studio-Datei: %s Fehler", "Studio file: %s errors" },
  studioDateiFehler = { "Studio: Datei fehlerhaft (%s)", "Studio: file faulty (%s)" },
  studioDateiFehlt = { "Studio: gewählte Datei fehlt (%s)", "Studio: chosen file missing (%s)" },
  studioKeineAnsicht = { "Studio: keine passende Ansicht", "Studio: no matching view" },
  studioAngepasst = { "Studio: Ansicht %s angepasst", "Studio: view %s adapted" },
  studioWeg = { "%s Plätze zu klein", "%s slots too small" },
  mLayout = { "Studio-Layout", "Studio layout" },
  mLayoutAutoStd = { "automatisch (Standard)", "automatic (default)" },
  mLayoutAutoKurz = { "automatisch", "automatic" },
  mLayoutStd = { "Standard (alle Modelle)", "Default (all models)" },
  funkeVerworfen = { "Änderungen an der Funke verworfen", "Changes on the radio discarded" },
  funkeNicht = { "Änderung nicht gespeichert", "Change not saved" },
  studioZurueck = { "Zurück auf Studio-Stand", "Back to Studio settings" },
  standardZurueck = { "Zurück auf Standard", "Back to defaults" },
  mStudio = { "Studio-Datei", "Studio file" },
  sFehlt = { "keine", "none" }, sGeladen = { "geladen", "loaded" }, sKaputt = { "kaputt", "broken" },
  sZuNeu = { "zu neu", "too new" },
  mStudioK = { "Zurück", "Reset" },
  qStudio = { "Zurück auf Studio-Stand?", "Back to Studio settings?" },
  qStudioZ = { "Deine Änderungen an der Funke werden gelöscht.", "Your changes on the radio are deleted." },
  qStandard = { "Zurück auf Standard?", "Back to defaults?" },
  qStandardZ = { "Einstellungen und Grenzwerte ab Werk; Sensoren und Läufe bleiben.", "Factory settings and limits; sensors and runs stay." },
  jaZurueck = { "JA, ZURÜCK", "YES, RESET" },
  -- «Alarm auch bei Turbine aus» (Lua-Studio-Format 2 §3.5)
  mMaHinweis = { "Ohne Haken: still, solange Turbine aus", "Unticked: silent while turbine off" },
  mMaAlle = { "alle", "all" },
  -- Rahmen der ECU und zugewiesener Sensor zeigen verschiedene Werte (Entscheid des Users 21.11.2026)
  widerspruch = { "%s: ECU-Daten und Sensor weichen ab", "%s: ECU data and sensor disagree" },
  -- 0.9.0: Grund im farbigen Kopf bei Warnung/Alarm (Schlüssel g_ + Name des Grenzwerts)
  g_egt = { "EGT HOCH", "EGT HIGH" }, g_kraft = { "KRAFTSTOFF TIEF", "FUEL LOW" }, g_ecu = { "ECU-AKKU TIEF", "ECU BATT LOW" },
  g_rx = { "EMPFÄNGERAKKU TIEF", "RX BATT LOW" }, g_rssi = { "EMPFANG SCHWACH", "WEAK SIGNAL" },
  g_rx2 = { "EMPFÄNGERAKKU 2 TIEF", "RX BATT 2 LOW" }, g_rssi2 = { "EMPFANG 2 SCHWACH", "WEAK SIGNAL 2" },
  g_hoehe = { "HÖHE ÜBER GRENZE", "ALTITUDE ABOVE LIMIT" }, g_speed = { "SPEED ÜBER GRENZE", "SPEED ABOVE LIMIT" },
  g_quelle = { "ECU UND SENSOR WEICHEN AB", "ECU AND SENSOR DISAGREE" },
  wName = { egt = "EGT", rpm = "Drehzahl", ecu = "ECU-Akku", proz = "Kraftstoff" },
  wNameEn = { egt = "EGT", rpm = "RPM", ecu = "ECU battery", proz = "Fuel" },
}

return function(sp)
  local t = {}
  for k, p in pairs(TEXT) do
    if k == "hersteller" or k == "wName" then
      t[k] = sp == 2 and TEXT[k .. "En"] or p
    elseif k ~= "herstellerEn" and k ~= "wNameEn" then
      t[k] = p[sp] or p[1]
    end
  end
  return t
end
