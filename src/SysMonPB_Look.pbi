; Aussehen des Systemmonitors: Designs, Schriften, Bildlaufleiste und Diagramme.
; Maße, Farben und Rechenregeln stammen aus der alten Web-Oberfläche (CSS und Chart.js 4.5.1).
; Alles hier läuft im Hauptthread, gezeichnet wird nur aus den Prozeduren eigener Controls heraus.

; ---------------------------------------------------------------- wo alles liegt

; AsmUI verrät nicht, wo ein Control liegt und ob es zu sehen ist. Die Tooltips brauchen es, siehe SysMonPB_Tips.pbi
Structure PLACE
  x.l : y.l : w.l : h.l : hidden.l
EndStructure

Global NewMap gPlace.PLACE()

Procedure PlaceControl(control, x, y, w, h)
  If FindMapElement(gPlace(), Str(control)) = 0 : AddMapElement(gPlace(), Str(control)) : EndIf
  gPlace()\x = x : gPlace()\y = y : gPlace()\w = w : gPlace()\h = h
  AUI::ControlResize(control, x, y, w, h)
EndProcedure

Procedure ShowControl(control, on)
  If FindMapElement(gPlace(), Str(control)) = 0 : AddMapElement(gPlace(), Str(control)) : EndIf
  gPlace()\hidden = 1 - Bool(on)
  AUI::ControlShow(control, on)
EndProcedure

Global NewMap gWords.s(), gGerman

; ---------------------------------------------------------------- Sprache
; Im Programm stehen die englischen Texte, Tr() übersetzt sie beim Anzeigen. Was nicht in der Liste steht, bleibt.

Procedure LoadWords()
  Protected english.s, german.s
  Restore Words
  Repeat
    Read.s english
    If english = "" : Break : EndIf
    Read.s german
    gWords(english) = german
  ForEver
EndProcedure

Procedure.s Tr(text.s)
  If gGerman And FindMapElement(gWords(), text) : ProcedureReturn gWords() : EndIf
  ProcedureReturn text
EndProcedure

; Zahl außerhalb der Diagramme: Punkt auf Englisch, Komma auf Deutsch
Procedure.s Num(v.d, decimals)
  If gGerman : ProcedureReturn ReplaceString(StrD(v, decimals), ".", ",") : EndIf
  ProcedureReturn StrD(v, decimals)
EndProcedure

DataSection
  Words:
  Data.s "Live figures, once a second.", "Aktuelle Werte, einmal je Sekunde.", "Asking Windows for the figures...", "Windows wird nach den Werten gefragt ..."
  Data.s "Theme:", "Design:", "Now", "Jetzt", "Memory", "Speicher", "Network", "Netzwerk", "Processes", "Prozesse", "Up for", "Läuft seit"
  Data.s " logical processors", " logische Prozessoren", " in use", " belegt", "of ", "von ", " free", " frei", " in, ", " empfangen, ", " out", " gesendet"
  Data.s " processes", " Prozesse", " threads, ", " Threads, ", " handles", " Handles", "Updated ", "Stand "
  Data.s "Dark", "Dunkel", "Light", "Hell", "Midnight", "Mitternacht", "Ocean", "Ozean", "High contrast", "Hoher Kontrast", "Paper", "Papier", "Forest", "Wald"
  Data.s "CPU load, %", "CPU-Last, %", "Memory, GB", "Speicher, GB", "Network, KB/s", "Netzwerk, KB/s", "Disk space, GB", "Speicherplatz, GB"
  Data.s "Clock now, MHz per logical processor", "Takt jetzt, MHz je logischem Prozessor", "Memory, MB, ", "Speicher, MB, ", "I/O, KB/s, ", "Lesen und Schreiben, KB/s, "
  Data.s "All", "Alle", "In use", "Belegt", "Committed", "Zugesichert", "Received", "Empfangen", "Sent", "Gesendet", "Used", "Belegt", "Free", "Frei"
  Data.s "Private", "Privat", "Private working set", "Privater Arbeitssatz", "Working set", "Arbeitssatz", "Read", "Gelesen", "Write", "Geschrieben"
  Data.s "Disk space", "Speicherplatz", "Clocks", "Takt", ", tab ", ", Reiter ", " of 3", " von 3", "Property", "Eigenschaft", "Value", "Wert"
  Data.s "Name", "Name", "Vendor", "Hersteller", "Family / model / stepping", "Familie / Modell / Stepping", "Microcode", "Microcode"
  Data.s "Sockets / cores / threads", "Sockel / Kerne / Threads", "Base speed", "Grundtakt", "Core speed (live)", "Kerntakt (jetzt)"
  Data.s "Multiplier", "Multiplikator", "Load", "Last", "Temperature", "Temperatur", "Instructions", "Befehlssätze", "not available", "nicht verfügbar"
  Data.s " MHz, all logical processors on average", " MHz, Mittel aller logischen Prozessoren", " (if the bus runs at 100 MHz)", " (bei 100 MHz Bustakt)"
  Data.s "%: programs ", " %: Programme ", "%, Windows ", " %, Windows ", "none reported", "keine gemeldet"
  Data.s " -- the firmware's ACPI thermal zone, not the cores", " -- ACPI-Zone der Firmware, nicht die Kerne", "-byte lines", " Byte je Zeile", "-way, ", "-fach, "
  Data.s " data", " Daten", " instruction", " Befehle"
  Data.s "Process", "Prozess", "Private MB", "Privat MB", "Memory MB", "Speicher MB", "Working set MB", "Arbeitssatz MB", "Read KB/s", "Lesen KB/s", "Write KB/s", "Schreiben KB/s"
  Data.s "System: the whole machine. Pick a process to chart it or end it.", "System: der ganze Rechner. Einen Prozess wählen, um ihn zu zeigen oder zu beenden."
  Data.s "Charts: ", "Diagramme: ", "the whole machine", "der ganze Rechner", " -- pick System for the whole machine", " -- System wählen für den ganzen Rechner", " has ended", " ist beendet"
  Data.s "End process tree", "Prozessbaum beenden", "End ", "", " and every process it started?", " und alle davon gestarteten Prozesse beenden?"
  Data.s "Anything unsaved in them is lost.", "Nicht Gespeichertes darin geht verloren.", "Yes", "Ja", "No", "Nein"
  Data.s "Ending ", "Beende ", " and the processes it started...", " und die davon gestarteten Prozesse ...", "Not ended: ", "Nicht beendet: ", "no thread could be started", "kein Thread ließ sich starten"
  Data.s "Processes, Ctrl+1 to Ctrl+9 sort by column", "Prozesse, Strg+1 bis Strg+9 sortieren nach Spalte", "Processor", "Prozessor"
  Data.s "Find:", "Suche:", "Find a process by name or PID", "Prozess suchen nach Name oder PID", "Find a process", "Prozess suchen", "Ctrl+F", "Strg+F", "Esc", "Esc"
  Data.s "Open file location", "Dateipfad öffnen", "Copy name", "Name kopieren", "Copy PID", "PID kopieren", "Reset column widths", "Spaltenbreiten zurücksetzen"
  Data.s "Refresh", "Aktualisieren", "Print...", "Drucken ...", "Copy picture", "Bild kopieren", "Save picture as...", "Bild speichern unter ..."
  Data.s "Picture copied.", "Bild kopiert.", "Picture saved: ", "Bild gespeichert: ", "Could not be saved: ", "Ließ sich nicht speichern: ", "The picture could not be made.", "Das Bild ließ sich nicht erzeugen."
  Data.s "Sent to the printer.", "An den Drucker geschickt.", "Could not be printed.", "Ließ sich nicht drucken.", "System monitor", "Systemmonitor"
  Data.s "Count like Task Manager", "Wie Task-Manager zählen", "Language", "Sprache", "Restart as administrator", "Als Administrator neu starten", "Running as administrator", "Läuft als Administrator"
  Data.s "Steampunk: Instrument panel", "Steampunk: Instrumententafel", "Steampunk: Engine room", "Steampunk: Maschinenraum", "Steampunk: Main gauge", "Steampunk: Hauptinstrument"
  Data.s "Spaceship: Hologram cockpit", "Spaceship: Hologramm-Cockpit", "Spaceship: Command bridge", "Spaceship: Kommandobrücke", "Spaceship: Freighter", "Spaceship: Frachter"
  Data.s "Spaceship: Flight display", "Spaceship: Flugdisplay", "Biohazard: Containment lab", "Biohazard: Hochsicherheitslabor", "Biohazard: Chemical bunker", "Biohazard: Chemiebunker", "Biohazard: Pathogen scanner", "Biohazard: Erreger-Scanner"
  Data.s "SYSTEM STATUS", "SYSTEMSTATUS", "SYSTEMS MONITOR", "SYSTEMMONITOR", "SYSTEM CHECKS", "SYSTEMPRÜFUNG", "TELEMETRY STREAM", "TELEMETRIE", "STORAGE DISTRIBUTION", "SPEICHERPLATZ-VERTEILUNG", "NETWORK STATUS", "NETZWERKSTATUS"
  Data.s "RESOURCE RESERVES", "FREIE RESERVEN", "PROCESS LIST", "PROZESSLISTE", "TARGET PROCESS", "ZIELPROZESS", "TOP PROCESSES", "GRÖSSTE VERBRAUCHER", "COMPUTER", "RECHNER", "SYSTEM", "SYSTEM", "CORES", "KERNE", "CHECK", "PRÜFUNG"
  Data.s "PROCESSOR", "PROZESSOR", "MEMORY", "SPEICHER", "DRIVES", "LAUFWERKE", "NETWORK", "NETZWERK", "RECEIVE", "EMPFANG", "SEND", "SENDEN", "UPDATED ", "STAND ", "HOTTEST", "HÖCHSTER", "LOAD", "LAST", "NOMINAL", "NORMAL", "ELEVATED", "ERHÖHT", "CRITICAL", "KRITISCH"
  Data.s "TARGET", "ZIEL", "LOAD SHARE", "LASTANTEIL", "LOW", "GERING", "HIGH", "HOCH", "FREE ", "FREI ", "TOTAL USED", "GESAMT BELEGT", "PEAK", "SPITZE", "MAX. LAST MINUTE ", "HÖCHSTWERT LETZTE MINUTE ", "TOTAL CPU ", "CPU GESAMT "
  Data.s "INSTRUMENTS", "INSTRUMENTE", "HISTORY", "VERLÄUFE", "PROCESS TABLE", "PROZESSTABELLE", "Centre of the display: ", "Mitte des Displays: "
  Data.s "CONTAINMENT LAB  /  LEVEL 4", "HOCHSICHERHEITSLABOR  /  STUFE 4", "CORE CULTURES", "KERNKULTUREN", "REACTION TANKS", "REAKTIONSTANKS", "CHEMICAL DEPOT  C-7", "CHEMIEBUNKER  C-7", "PRESSURE", "DRUCK", "STORED AGENTS", "LAGERBESTAND", "FILTER BANK", "FILTERBANK", "GAS LEVELS", "GASPEGEL"
  Data.s "ALARM LEVEL", "ALARMSTUFE", "PATHOGEN SCANNER", "ERREGER-SCANNER", "SPECIMEN: CPU", "PROBE: CPU", "RECEIVED", "EMPFANGEN", "SENT", "GESENDET", "full", "voll"
  Data.s "◈  COCKPIT SYSTEMS  //  TELEMETRY", "◈  COCKPIT-SYSTEME  //  TELEMETRIE", "CPU CORE MATRIX", "CPU-KERNMATRIX", "MEMORY BANKS", "SPEICHERBÄNKE", "VESSEL STATUS", "SCHIFFSSTATUS"
  Data.s "STORAGE BAYS", "LADERÄUME", "COMMS / NETWORK", "FUNK / NETZWERK", "ACTIVE PROCESSES", "AKTIVE PROZESSE", "BRIDGE CONTROL", "KOMMANDOBRÜCKE", "FREIGHTER K-79", "FRACHTER K-79"
  Data.s "DISK ALMOST FULL", "LAUFWERK FAST VOLL", "CPU LOAD", "CPU-LAST", "RAM LOAD", "RAM-LAST", "CLOCK", "TAKT", "COMMITTED", "ZUGESICHERT", "CORE RADAR", "KERNRADAR", "CORE LOAD", "KERNLAST", "LEVELS", "PEGEL"
  Data.s "SYSTEMS NOMINAL", "SYSTEME NORMAL", "LOAD ELEVATED", "ERHÖHTE LAST", "CRITICAL LOAD", "KRITISCHE LAST", "HULL ID", "RUMPF-ID", "OS CORE", "OS-KERN", "UPTIME", "LAUFZEIT", "PROCESSES", "PROZESSE"
  Data.s "PRESS [ESC] TO EXIT  •  [F11] FULLSCREEN", "[ESC] BEENDEN  •  [F11] VOLLBILD"
  Data.s "Submarine: Control room", "Submarine: Zentrale", "Submarine: Sonar station", "Submarine: Sonarraum", "Submarine: Deep sea capsule", "Submarine: Tauchkapsel"
  Data.s "Cockpit: Airliner", "Cockpit: Verkehrsflugzeug", "Cockpit: Military transport", "Cockpit: Militärtransporter", "Cockpit: Flight engineer", "Cockpit: Bordingenieur"
  Data.s "Audio: Mixing console", "Audio: Mischpult", "Audio: Modular synthesizer", "Audio: Modularsynthesizer", "Audio: Studio software", "Audio: Studio-Software"
  Data.s "CONTROL ROOM  U-79", "ZENTRALE  U-79", "DEPTH", "TIEFE", "STOP", "STOPP", "SLOW", "KLEINE", "HALF", "HALBE", "FULL", "VOLL", "FLANK", "AK", "BALLAST TANKS", "BALLASTTANKS", "AIR TANKS", "LUFTTANKS"
  Data.s "SONAR  /  PASSIVE ARRAY", "SONAR  /  PASSIVANLAGE", "BROADBAND WATERFALL  /  CORES", "BREITBAND-WASSERFALL  /  KERNE", "CONTACTS", "KONTAKTE", "BATHYSCAPHE  NAUTILA", "TAUCHKAPSEL  NAUTILA"
  Data.s "LONG-HAUL FLIGHT 470", "LANGSTRECKE  FLUG 470", "AIRLIFT  /  HEAVY 17", "LUFTTRANSPORT  /  HEAVY 17", "FLIGHT ENGINEER  747", "BORDINGENIEUR  747", "FUEL  /  FREE SPACE", "TREIBSTOFF  /  FREIER PLATZ"
  Data.s "CPU LOAD HIGH", "CPU-LAST HOCH", "NETWORK BUSY", "NETZWERK VOLL", "MEMORY LOW", "SPEICHER KNAPP", "ALL SYSTEMS NORMAL", "ALLE SYSTEME NORMAL", "CARGO  /  DRIVES", "FRACHTRAUM  /  LAUFWERKE"
  Data.s "OFF", "AUS", "CPU HIGH", "CPU HOCH", "CORE AT LIMIT", "KERN AM LIMIT", "NORMAL", "NORMAL", "HOURS", "STUNDEN", "ENGINES 1-20  /  CORES", "TRIEBWERKE 1-20  /  KERNE", "MAIN GAUGES", "HAUPTINSTRUMENTE", "FUEL TANKS  /  DRIVES", "TREIBSTOFFTANKS  /  LAUFWERKE"
  Data.s "MIXING CONSOLE  SM-24", "MISCHPULT  SM-24", "MODULAR SYSTEM  PB-3", "MODULARSYSTEM  PB-3", "OSCILLOSCOPE", "OSZILLOSKOP", "VOICE CONTROL", "KLANGREGLER", "STEP SEQUENCER  /  CORES", "STUFENSEQUENZER  /  KERNE", "TRACKS", "SPUREN", "SPECTRUM  /  CORES", "SPEKTRUM  /  KERNE"
  Data.s "Blueprint: Machine drawing", "Blueprint: Maschinenzeichnung", "Blueprint: House plan", "Blueprint: Bauplan", "Blueprint: Circuit diagram", "Blueprint: Schaltplan", "Blueprint: Specification", "Blueprint: Datenblatt"
  Data.s "Notebook: Pencil sketch", "Notebook: Bleistiftskizze", "Notebook: Ballpoint pen", "Notebook: Kugelschreiber", "Notebook: Gel pens on black", "Notebook: Gelstifte auf Schwarz", "Notebook: Torn-off page", "Notebook: Abgerissenes Blatt"
  Data.s "Kids: Sunny day", "Kids: Sonnentag", "Kids: Dinosaur", "Kids: Dinosaurier", "Kids: Rocket to the moon", "Kids: Rakete zum Mond"
  Data.s "Zoom", "Zoom"
  Data.s "Always on top", "Immer im Vordergrund", "Icon next to the clock", "Symbol neben der Uhr", "Open SysMonPB", "SysMonPB öffnen", "Quit", "Beenden"
  Data.s "Settings cannot be saved: the program folder is write-protected.", "Einstellungen lassen sich nicht speichern: Der Programmordner ist schreibgeschützt."
  Data.s "Windows did not accept the icon.", "Windows hat das Symbol nicht angenommen."
  Data.s "Span", "Zeitraum", "1 minute", "1 Minute", " minutes", " Minuten", "Alerts", "Warnungen", " of ", " von ", "Drives", "Laufwerke"
  Data.s "GPU load, %", "GPU-Last, %", "Drive activity, %", "Aktivität der Laufwerke, %", "Drive traffic, KB/s", "Laufwerke, KB/s", "read", "gelesen", "written", "geschrieben", "Time", "Zeit"
  Data.s "Save readings as CSV...", "Messwerte als CSV speichern ...", "SysMonPB readings", "SysMonPB Messwerte", "Readings saved: ", "Messwerte gespeichert: ", "There are no readings yet.", "Es gibt noch keine Messwerte."
  Data.s "CPU above %1 % for %2 seconds", "CPU %2 Sekunden lang über %1 %", "Memory above %1 %", "Speicher über %1 %", "Drive with less than %1 % free", "Laufwerk mit weniger als %1 % frei"
  Data.s "CPU above %1 % for %2 seconds. Uses the most: %3.", "CPU seit %2 Sekunden über %1 %. Am meisten braucht %3."
  Data.s "Memory almost full: %1 % in use. Uses the most: %3.", "Speicher fast voll: %1 % belegt. Am meisten braucht %3."
  Data.s "Drive %1 is almost full: %2 free.", "Laufwerk %1 ist fast voll: noch %2 frei."
  Data.s "Larger", "Größer"
  Data.s "Smaller", "Kleiner"
  Data.s "Ctrl", "Strg"
  Data.s "On: CPU and memory are counted the way Task Manager does it.|CPU: takes the clock speed into account, turbo raises the value.|Memory: private working set, only what really is in RAM.||Off: CPU is the share of time the processor is busy.|Memory is everything a process has committed for itself, paged out or not.||Switching restarts the charts."
  Data.s "Ein: CPU und Speicher werden so gezählt wie im Task-Manager.|CPU: berücksichtigt den Takt, Turbo erhöht den Wert.|Speicher: privater Arbeitssatz, also nur, was wirklich im RAM liegt.||Aus: CPU ist der Anteil der Zeit, in der der Prozessor beschäftigt ist.|Speicher ist alles, was ein Prozess für sich belegt hat, auch Ausgelagertes.||Beim Umschalten beginnen die Diagramme neu."
  Data.s ""
EndDataSection

; ---------------------------------------------------------------- Designs

Structure THEME
  name.s
  light.i
  bg.l : text.l : accent.l : border.l : dim.l : onaccent.l : bg3.l : bg2.l : red.l : onred.l : focus.l
  radius.f
  font.s
  series.l[10]
  ; andere Schriften sind verschieden hoch, danach richtete sich der Browser:
  drop.i                                  ; um so viel sitzt die Schrift in den Zeilen der Tabelle tiefer
  tab.i                                   ; Höhe der Reiter
  lift.i                                  ; um so viel liegt der Rahmen "Now" höher
  shadowY.i : shadowBlur.i : shadowColor.l : shadowPart.d
  ship.i                                  ; ebenso #Ship_..., siehe SysMonPB_Ship.pbi
  steam.i                                 ; eigene Anordnung des Fensters: #Steam_..., siehe SysMonPB_Steam.pbi, 0 = die übliche
EndStructure

#ThemeCount = 40
#FirstShip = 13
#FirstSteam = 10                          ; ab hier haben die Designs ihre eigene Anordnung
Global Dim gThemes.THEME(#ThemeCount - 1), th.THEME
#FlyCyan = $FFE040                       ; die Bildschirme im Verkehrsflugzeug, siehe SysMonPB_Fly.pbi
Global gClickUsed                         ; 1 = der letzte Mausklick hat etwas ausgelöst, siehe ViewProc()
Global gFontUi, gFontSemi, gFontNum, gFontChart, gFontArial      ; gFontChart: Arial oder die Schrift des Designs
Global gFontBold, gFontArialBold         ; nur zum Messen, gezeichnet wird fett mit #Text_Bold
Global gHand, gHandSeed, gGrow.f = 1      ; 1 = mit dem Stift gezeichnet, 2 = mit Wachsmalstift, siehe SysMonPB_Hand.pbi; so viel größer, weil die Schrift klein ausfällt

Declare HandLine(x1.f, y1.f, x2.f, y2.f, color.l, width.f)
Declare HandBox(x.f, y.f, w.f, h.f, color.l, width.f)
Declare HandFill(x.f, y.f, w.f, h.f, color.l, width.f, gap.f)
Declare.f Jit(a.f)
Global gDecimal.s = ".", gGroup.s = ","

Procedure.l Hex6(text.s)
  Protected v = Val("$" + text)
  ProcedureReturn RGB((v >> 16) & 255, (v >> 8) & 255, v & 255)
EndProcedure

Procedure.l Fade(color.l, a)
  ProcedureReturn RGBA(Red(color), Green(color), Blue(color), a)
EndProcedure

Procedure LoadThemes()
  Protected i, k, line.s, list.s, buf.s = Space(16)
  Restore Themes
  For i = 0 To #ThemeCount - 1
    Read.s line
    With gThemes(i)
      \name = StringField(line, 1, "|") : \light = Val(StringField(line, 2, "|"))
      \bg = Hex6(StringField(line, 3, "|")) : \text = Hex6(StringField(line, 4, "|"))
      \accent = Hex6(StringField(line, 5, "|")) : \border = Hex6(StringField(line, 6, "|"))
      \dim = Hex6(StringField(line, 7, "|")) : \onaccent = Hex6(StringField(line, 8, "|"))
      \bg3 = Hex6(StringField(line, 9, "|")) : \bg2 = Hex6(StringField(line, 10, "|"))
      \red = Hex6(StringField(line, 11, "|")) : \onred = Hex6(StringField(line, 12, "|"))
      \radius = ValF(StringField(line, 13, "|")) : \font = StringField(line, 14, "|")
      \focus = \accent : \tab = 24
      If i >= #FirstShip : \ship = i - #FirstShip + 1 : \focus = \text : ElseIf i >= #FirstSteam : \steam = i - #FirstSteam + 1 : \focus = \text : EndIf
      If \font = "JetBrains Mono" : \drop = 1 : \tab = 23 : ElseIf \font = "Georgia" : \drop = 1 : \tab = 21 : \lift = 1 : EndIf
      list = StringField(line, 16, "|")
      \shadowY = Val(StringField(list, 1, " ")) : \shadowBlur = Val(StringField(list, 2, " "))
      \shadowColor = Hex6(StringField(list, 3, " ")) : \shadowPart = Val(StringField(list, 4, " ")) / 100.0
      list = StringField(line, 15, "|")
      For k = 0 To 9 : \series[k] = Hex6(StringField(list, k + 1, " ")) : Next
    EndWith
  Next
  gThemes(7)\focus = $FFE500              ; High contrast: #00e5ff
  ; Trennzeichen, wie sie in Windows eingestellt sind
  If GetLocaleInfo_(#LOCALE_USER_DEFAULT, #LOCALE_SDECIMAL, @buf, 16) : gDecimal = PeekS(@buf) : EndIf
  If GetLocaleInfo_(#LOCALE_USER_DEFAULT, #LOCALE_STHOUSAND, @buf, 16) : gGroup = PeekS(@buf) : EndIf
EndProcedure

; Index 0 = wie Windows. Menüs zeichnet AsmUI, sie bekommen ihre Farben über die Palette
Procedure UseTheme(index)
  Protected i, t, kind
  If index = 0
    AUI::ThemeSet(AUI::#Theme_System)
    For i = 1 To 2
      kind = AUI::#Theme_Dark : If i = 2 : kind = AUI::#Theme_Light : EndIf
      AUI::ThemeSetColor(kind, AUI::#Palette_Background, gThemes(i)\bg2)
      AUI::ThemeSetColor(kind, AUI::#Palette_Surface, gThemes(i)\bg3)
      AUI::ThemeSetColor(kind, AUI::#Palette_Field, gThemes(i)\bg)
      AUI::ThemeSetColor(kind, AUI::#Palette_Text, gThemes(i)\text)
      AUI::ThemeSetColor(kind, AUI::#Palette_Border, gThemes(i)\border)
      AUI::ThemeSetColor(kind, AUI::#Palette_Accent, gThemes(i)\accent)
    Next
    t = 2 : If AUI::ThemeIsDark() : t = 1 : EndIf
  Else
    t = index
    kind = AUI::#Theme_Dark : If gThemes(t)\light : kind = AUI::#Theme_Light : EndIf
    AUI::ThemeSet(kind)
    AUI::ThemeSetColor(kind, AUI::#Palette_Background, gThemes(t)\bg2)
    AUI::ThemeSetColor(kind, AUI::#Palette_Surface, gThemes(t)\bg3)
    AUI::ThemeSetColor(kind, AUI::#Palette_Field, gThemes(t)\bg)
    AUI::ThemeSetColor(kind, AUI::#Palette_Text, gThemes(t)\text)
    AUI::ThemeSetColor(kind, AUI::#Palette_Border, gThemes(t)\border)
    AUI::ThemeSetColor(kind, AUI::#Palette_Accent, gThemes(t)\accent)
  EndIf
  CopyStructure(@gThemes(t), @th, THEME)
  If AUI::ThemeHighContrast()             ; dann gelten nur die Farben von Windows
    th\bg = AUI::ThemeGetColor(AUI::#Palette_Field) : th\bg2 = AUI::ThemeBackground() : th\bg3 = AUI::ThemeGetColor(AUI::#Palette_Surface)
    th\text = AUI::ThemeGetColor(AUI::#Palette_Text) : th\dim = th\text : th\border = AUI::ThemeGetColor(AUI::#Palette_Border)
    th\accent = AUI::ThemeGetColor(AUI::#Palette_Accent) : th\onaccent = AUI::ThemeGetColor(AUI::#Palette_AccentText)
    th\red = th\accent : th\onred = th\onaccent : th\focus = th\accent : th\steam = 0 : th\ship = 0
  EndIf
  If gFontUi : AUI::ObjectFree(gFontUi) : AUI::ObjectFree(gFontSemi) : AUI::ObjectFree(gFontNum) : AUI::ObjectFree(gFontBold) : EndIf
  gFontUi = AUI::FontCreate(FontName(th\font), 400, 0, 0)
  gFontSemi = AUI::FontCreate(FontName(th\font), 600, 0, 0)
  gFontBold = AUI::FontCreate(FontName(th\font), 700, 0, 0)
  gFontNum = AUI::FontCreate(FontName(th\font), 400, 0, AUI::#Font_Tabular)
  If gFontArial = 0 : gFontArial = AUI::FontCreate(FontName("Arial"), 400, 0, 0) : gFontArialBold = AUI::FontCreate(FontName("Arial"), 700, 0, 0) : EndIf
  gFontChart = gFontArial : gHand = 0 : gGrow = 1
  If th\ship >= 17 : gFontChart = gFontUi : EndIf      ; in den gezeichneten Designs ist auch das Diagramm beschriftet wie der Rest
  If th\ship >= 21 : gHand = 1 + Bool(th\ship >= 25) : EndIf
  If th\font = "ISOCPEUR" : gGrow = 1.14 : ElseIf th\font = "Ink Free" : gGrow = 1.16 : EndIf
EndProcedure

DataSection
  ; Name|hell|bg|text|accent|border|text-dim|on-accent|bg3|bg2|red|on-red|radius|Schrift|Reihen|Schatten: nach unten, weich, Farbe, Deckung in %
  Themes:
  Data.s "System|0|0d1117|e6edf3|1f6feb|30363d|8b949e|ffffff|21262d|161b22|f85149|0d1117|4|Segoe UI|58a6ff 3fb950 f0883e d2a8ff ff7b72 e3b341 56d4dd f778ba a5d6ff 7ee787|8 32 000000 60"
  Data.s "Dark|0|0d1117|e6edf3|1f6feb|30363d|8b949e|ffffff|21262d|161b22|f85149|0d1117|4|Segoe UI|58a6ff 3fb950 f0883e d2a8ff ff7b72 e3b341 56d4dd f778ba a5d6ff 7ee787|8 32 000000 60"
  Data.s "Light|1|ffffff|1f2328|0969da|d0d7de|636c76|ffffff|eaeef2|f6f8fa|cf222e|ffffff|4|Segoe UI|0969da 1a7f37 bc4c00 8250df cf222e 9a6700 1b7c83 bf3989 218bff 2da44e|8 32 000000 20"
  Data.s "Midnight|0|0b0e1a|dfe3f5|7050f0|2a3052|8a91b4|ffffff|1b2038|121628|f85149|0b0e1a|6|Segoe UI|7c5cff 3ec7ff ff6ec7 ffd166 06d6a0 ff8c42 a0aaff 5ee1ff ff9ed8 9bf0c8|8 32 000000 60"
  Data.s "Terminal|0|050805|b8f5b8|33ff66|235223|6aa86a|031203|112211|0a120a|ff5555|050805|0|JetBrains Mono|33ff66 e6e64d 00cc99 ffb000 7dff9e ff5555 66ffee c8ff33 a8a8a8 ff9d5c|0 24 33ff66 15"
  Data.s "Ocean|0|07141c|d9eef5|14b8a6|1e4253|86aebd|032521|13303f|0c1f2a|f85149|07141c|4|Segoe UI|14b8a6 38bdf8 f59e0b a78bfa fb7185 4ade80 e879f9 fbbf24 67e8f9 94a3b8|8 32 000000 60"
  Data.s "Rose|0|1a1214|f3e4e7|e05a7a|4a343a|b8a0a6|2a0d15|312327|241a1d|f85149|1a1214|6|Segoe UI|e05a7a f2a65a 7cc6a4 b48ead f6d36b 6fb3d9 ff9eb5 c9a27e 9ad0c2 e3b7d2|8 32 000000 60"
  Data.s "High contrast|0|000000|ffffff|ffd400|ffffff|d6d6d6|000000|1a1a1a|000000|ff6b6b|000000|2|Segoe UI|ffd400 00e5ff ff6bff 5cff5c ff6b6b ffffff ff9f1a 8fa8ff b3ff1a ff8fc7|0 0 ffffff 100"
  Data.s "Paper|1|fbf8f1|2b2621|b0502a|d6ccb8|6b6257|ffffff|e8e1d0|f3eee2|cf222e|ffffff|3|Georgia|b0502a 3d6b8c 6b8c3d 8c3d6b c08a1e 3d8c7d 6b4fa0 a0624f 4f7ba0 7d7d3d|8 28 3c280a 20"
  Data.s "Forest|1|f6faf5|1d2b1c|2f7d32|c4d6bf|56694f|ffffff|dde9da|ecf4ea|cf222e|ffffff|6|Segoe UI|2f7d32 8a6d1f 1f6f8a 8a1f4f 5a8a1f c0582a 4f3d8a 1f8a6d a08a3d 6d6d6d|8 32 000000 20"
  Data.s "Steampunk: Instrument panel|0|1e130c|f2e3c0|b8863b|6b4a26|cbb084|1c120b|4a3018|2a1a10|a8321e|fbe9c8|3|Palatino Linotype|8c2f1b 1f5a70 4f6b2a 7a4a8c b0681c 2f6b57 9c3d5c 5a5a2a 3c4f8a 7d4b2a|8 32 000000 60"
  Data.s "Steampunk: Engine room|0|1e130c|f2e3c0|b8863b|6b4a26|cbb084|1c120b|4a3018|2a1a10|a8321e|fbe9c8|3|Palatino Linotype|8c2f1b 1f5a70 4f6b2a 7a4a8c b0681c 2f6b57 9c3d5c 5a5a2a 3c4f8a 7d4b2a|8 32 000000 60"
  Data.s "Steampunk: Main gauge|0|1e130c|f2e3c0|b8863b|6b4a26|cbb084|1c120b|4a3018|2a1a10|a8321e|fbe9c8|3|Palatino Linotype|8c2f1b 1f5a70 4f6b2a 7a4a8c b0681c 2f6b57 9c3d5c 5a5a2a 3c4f8a 7d4b2a|8 32 000000 60"
  Data.s "Spaceship: Hologram cockpit|0|0a1220|b4dcff|00bce0|1d4a66|6a93bd|03101a|0f2c40|08111d|ff3250|ffffff|0|Consolas|00dcff 00ffb4 ffb400 ff5a78 b48cff 7ddc5a 5a9cff ff8c46 e6e66e ff7de0|0 40 00dcff 40"
  Data.s "Spaceship: Command bridge|0|000000|ffd9b0|ff9966|51457a|cc99cc|000000|2a2140|08060e|dd5544|000000|8|Bahnschrift|ff9966 9999ff ffcc66 cc99cc 77bbdd dd6655 99cc99 ffcc99 bb77aa 6688dd|0 30 ff9966 40"
  Data.s "Spaceship: Freighter|0|120a02|ffb84d|ff9d1c|5a3a10|cf9242|1a0e02|3a2408|1c1105|d23a1e|fff1dc|2|Lucida Console|ffb84d 7be07b ff7a3c ffe08a c8a0ff 6fd0c8 ff9d9d d0e060 e0b0d8 b8b8b8|8 32 000000 60"
  Data.s "Spaceship: Flight display|0|041016|c8f4f6|3fe0e8|17555c|7fb6bb|021014|0b2c32|06181c|ff5a5a|ffffff|0|Bahnschrift|3fe0e8 7dffb0 ffd166 ff8a8a a8b8ff 5ab4ff e8f27a ffa95a d7a0ff 9ad9d0|0 36 3fe0e8 30"
  Data.s "Biohazard: Containment lab|0|07120a|d4f7c5|9be33a|2c5a2c|8dbb85|0a1404|14301a|0b1d10|e5432d|ffffff|6|Trebuchet MS|9be33a ffd23a 43d9c0 ff7a5c c58aff 5ab0ff e8f27a ff9ad0 b0c4a0 6fe08a|0 30 9be33a 30"
  Data.s "Biohazard: Chemical bunker|0|14170e|e6e2c4|f2c21a|5a5f3c|b4b08c|14130a|32371f|1d2113|c8321e|ffffff|2|Consolas|f2c21a 9fc46a e87a3a 7fb8c0 d8d2a8 c86a5a b8a0d0 e8e070 70b090 c0a070|8 28 000000 60"
  Data.s "Biohazard: Pathogen scanner|1|ffffff|1d3238|d9481c|c3d3d3|56707a|ffffff|e3ecec|f2f7f6|c8231e|ffffff|5|Segoe UI|d9481c 0e8c8c 7a5cc0 b98a08 2f78c4 b0307a 5a8a1f 8a5a3a 4a6470 e08a5a|6 26 28444c 26"
  Data.s "Submarine: Control room|0|1a0f0d|f4e4d0|c8402a|6a4038|c09a88|fff2e4|3a221e|261613|e0402a|ffffff|3|Franklin Gothic Medium|ffb060 7fc8b8 f0e6c8 d86a50 9ab870 e0d060 88a8d0 ff8a6a c8a0c0 b8b0a0|8 30 000000 60"
  Data.s "Submarine: Sonar station|0|060a19|d8e4ff|4aa0ff|3a5282|8fa6d4|04101f|14203e|0c142c|ff4a3c|ffffff|3|Bahnschrift|4aa0ff fae246 1ec8c8 ff7a50 b08cff 6fe08a ff9ad0 a8c0e8 ffb84a 5ad0ff|0 34 4aa0ff 30"
  Data.s "Submarine: Deep sea capsule|0|062c54|f2fbff|ffc928|3f7fa6|a6d0e4|1c2a3c|0f4a78|0a3866|ff5a3c|ffffff|10|Trebuchet MS|ffd84a 7df0e0 ff9a6a b8e86a ff9ad0 9ac8ff ffb84a c8b0ff 6ae0a8 e8e0c0|6 34 001830 60"
  Data.s "Cockpit: Airliner|0|06080b|f0f4f8|3f8fdc|4a545e|a8b4c0|ffffff|232a32|141a20|ff4a3c|ffffff|3|Tahoma|ffffff 50ff50 40e0ff ffb428 f050ff ffe040 80b4ff ff8a6a a0e8c0 c8c8c8|8 30 000000 60"
  Data.s "Cockpit: Military transport|0|040f08|c4f5c4|6fd86a|2f5a38|7fb486|041006|143020|0a1c10|f0503c|ffffff|2|Consolas|7dff7d f0e060 60d8d8 ff9a5a c8ff9a b0c8a0 e0a0c8 9ad0ff ffd08a 70b890|8 28 000000 60"
  Data.s "Cockpit: Flight engineer|1|faf9f0|24281f|3a5a46|b4b8a2|5c6252|ffffff|dcdfcc|ecedde|b8321e|ffffff|2|Franklin Gothic Medium|1f5a8c c0461c 3a7a3a 8a3a7a a07810 2f7a78 6a4aa0 7a5a3a 4a5a6a c0708a|6 26 28281c 30"
  Data.s "Audio: Mixing console|0|141517|f0f0f2|f2b632|4a4d54|a4a8b0|1c1608|2e3036|1f2023|e8432e|ffffff|4|Tahoma|f2b632 58b4f0 6fdc7c ff7a5a c48cff 4ad8c8 ff9ac0 d8d860 8aa0ff c0a888|8 30 000000 60"
  Data.s "Audio: Modular synthesizer|1|f4f3ee|1e1f22|26272a|bcbbb4|5e5f60|ffffff|dedcd4|eae8e1|d23a22|ffffff|2|Verdana|de541e 1f78b8 2f9a5a c08a10 8a4ab0 1a8a8a c03a6a 5a6a2a 6a5a4a 3a5ac0|6 26 202020 30"
  Data.s "Audio: Studio software|0|26282d|eceef4|8a6cff|4a4d56|9da2b0|ffffff|383b43|2e3036|ff5a5a|ffffff|5|Segoe UI|8a6cff 3ed0c0 ff8a5a ffc94a 5ab0ff ff70a8 8ee060 c890ff 50d890 ff9a9a|8 30 000000 60"
  Data.s "Blueprint: Machine drawing|0|0f4c9c|ffffff|f2f8ff|6f9fdc|b6d2f5|0f3f86|1a5ab0|0c4288|ff9a8a|3a0a06|0|ISOCPEUR|9edcff ffe08a a8f0b8 ffb0a0 d8c0ff 80f0f0 ffc8e8 e0e8a0 c0d0ff ffd0a0|6 30 001a44 50"
  Data.s "Blueprint: House plan|1|fafcff|1c2f7a|2b46a8|9fb0dc|5c6ea8|ffffff|e4ebf8|eef3fb|c8321e|ffffff|0|Bahnschrift|2b46a8 c8501e 1a8a6a 8a3ab0 b08a10 1e88c8 c03070 5a6a2a 6a5ac0 7a4a2a|6 24 1c2f7a 30"
  Data.s "Blueprint: Circuit diagram|0|071a24|d6f4ee|2fd0b0|28646c|7fb0b0|04211c|0d2c38|0a222d|ff5a46|ffffff|3|Consolas|2fd0b0 5ab4ff 7dffb0 ff8a6a ffc454 c89cff ffe45a ff8ac8 9ad0e0 a0e060|0 32 2fd0b0 30"
  Data.s "Blueprint: Specification|0|07397c|ffffff|dcebff|6d98d0|a9c8ee|07397c|124a94|0a3f86|ff9a8a|3a0a06|0|Bahnschrift|dcebff ffd98a 9ef0c0 ffae9c d2bcff 86ecf4 ffc2e4 dce69c b4c8ff ffcc9c|6 30 001434 50"
  Data.s "Notebook: Pencil sketch|1|fbfaf4|3a3a3e|4a4a50|b4b6ba|6c6c72|ffffff|ecebe2|f4f3ea|c0392b|ffffff|2|Segoe Print|44464c c0392b 2a6fb0 3f8f4a d08a1e 7a4a9a 2a9a9a b0567a 7a6a3a 5a78a0|6 24 3a3a3e 26"
  Data.s "Notebook: Ballpoint pen|1|fffdf6|1f3fa0|1f3fa0|a6b6e0|5068b0|ffffff|e6ecf9|f3f5fa|d42a3a|ffffff|2|Ink Free|1f3fa0 d42a3a 1a8a4a 303038 e08000 8a2ab0 0a90b0 c02a80 6a7a10 7a4a20|6 24 1f3fa0 26"
  Data.s "Notebook: Gel pens on black|0|17181c|f2f0ea|ff6ab0|4a4c55|aeaeb6|1a0a12|26282f|1d1e23|ff5040|ffffff|4|Segoe Print|ff6ab0 5ae0ff ffe45a 8aff7a ffa04a c48cff ff7a6a 6affd0 b0c8ff ffc0e0|0 34 ff6ab0 26"
  Data.s "Notebook: Torn-off page|1|f5f4ef|1b1b1f|2a2a30|a8aab0|55555c|ffffff|e4e3dc|eeede6|c0392b|ffffff|2|Segoe Print|1b1b1f c0392b 2a5fa8 3a8046 b87a1a 744a9a 2a8f90 a84a72 74683a 5a78a0|6 24 1b1b1f 30"
  Data.s "Kids: Sunny day|1|ffffff|2a2a6a|e8402a|c6cae0|5c5c8c|ffffff|ffe9a8|fff6da|e0301e|ffffff|8|Comic Sans MS|e8402a 2a7ae0 2fa84a f09000 a040c0 e85aa0 20a8b0 8a5a2a c0a000 5a5ad0|6 24 2a2a6a 26"
  Data.s "Kids: Dinosaur|1|fffff6|2a4a1a|3f9a3a|c2d2a4|5c7a48|ffffff|dcecb4|eef4d2|d83a20|ffffff|8|Ink Free|e8502a 2a80d0 3f9a3a e0a010 9048b8 e060a0 209a90 8a5a30 b8a800 5060c8|6 24 2a4a1a 26"
  Data.s "Kids: Rocket to the moon|0|161b40|fff4d8|ffd23a|4a5290|bcc0e4|2a2050|2c3468|1f2656|ff5a46|ffffff|8|Comic Sans MS|ffd23a 6ac8ff ff7a9a 8ae66a ffa04a c89cff ff6a4a 6ae8d0 f0f0a0 a0b4ff|0 34 ffd23a 26"
EndDataSection

; ---------------------------------------------------------------- Zeichenhilfen

Global gScale.f = 1                       ; Bildschirmpixel je Einheit, bei 150 % Skalierung 1,5; der Zoom des Programms steckt mit drin
Global gZoom = 100                        ; Zoom des Programms in Prozent, kommt zur Skalierung von Windows dazu

; auf ganze Bildschirmpixel, sonst wären gleiche Linien verschieden dick. Das Fünftel hält sie von der
; Rundungsgrenze weg, wenn das Control selbst auf einem halben Pixel liegt.
Procedure.f Snap(v.f)
  ProcedureReturn (Round(v * gScale, #PB_Round_Nearest) + 0.2) / gScale
EndProcedure

; Dicke einer feinen Linie
Procedure.f Hair()
  If gScale < 1 : ProcedureReturn 1 : EndIf
  ProcedureReturn Int(gScale) / gScale
EndProcedure

Procedure Put(x.f, y.f, w.f, h.f, text.s, color.l, flags, size.f, font)
  AUI::PaintSetFont(font)
  AUI::PaintText(x, y, w, h, text, color, flags, size * gGrow)
EndProcedure

; Breite eines Texts, wie Put() ihn zeichnet, nicht gerundet
Procedure.f Wide(text.s, flags, size.f, font)
  If flags & AUI::#Text_Bold : If font = gFontArial : font = gFontArialBold : Else : font = gFontBold : EndIf : EndIf
  ProcedureReturn AUI::FontTextWidth(font, size * gGrow, text)
EndProcedure

; color deckt zur Hälfte, darunter liegt back
Procedure.l Half(color.l, back.l)
  ProcedureReturn RGB((Red(color) + Red(back)) / 2, (Green(color) + Green(back)) / 2, (Blue(color) + Blue(back)) / 2)
EndProcedure

; Zahl wie im Browser: Tausender gegliedert, Trennzeichen von Windows
Procedure.s Number(v.d, decimals)
  Protected s.s = StrD(Abs(v), decimals), whole.s = StringField(s, 1, "."), out.s
  While Len(whole) > 3 : out = gGroup + Right(whole, 3) + out : whole = Left(whole, Len(whole) - 3) : Wend
  out = whole + out
  If decimals > 0 : out + gDecimal + StringField(s, 2, ".") : EndIf
  If v < 0 And Val(ReplaceString(s, ".", "")) : out = "-" + out : EndIf
  ProcedureReturn out
EndProcedure

; eine Leiste aus Messing für die Steampunk-Designs, von oben nach unten dunkler. bright = etwas heller
Procedure Brass(x.f, y.f, w.f, h.f, bright)
  Protected i, n = 8, p.f, v.f, add = bright * 18
  For i = 0 To n - 1
    p = i / (n - 1) : v = 1 - p * 0.45 : If i = 0 : v = 1.18 : EndIf
    AUI::PaintBox(x, Snap(y + h * i / n), w, Snap(y + h * (i + 1) / n) - Snap(y + h * i / n), RGB(200 * v + add, 154 * v + add, 78 * v + add), 0, 0)
  Next
  AUI::PaintBox(x, y, w, h, RGB(66, 38, 12), 2, Hair())
EndProcedure

; Schrift auf Messing
#BrassInk = $0A1A30

; ---------------------------------------------------------------- Bildlaufleiste (15 breit, wie im Browser)

#Bar = 15
#BarEnd = 18

Structure SCROLL
  pos.f
  content.f
  view.f
  grab.f                                  ; Abstand Maus - Griff beim Ziehen, -1 = es zieht niemand
EndStructure

Procedure ScrollTo(*s.SCROLL, pos.f)
  If pos > *s\content - *s\view : pos = *s\content - *s\view : EndIf
  If pos < 0 : pos = 0 : EndIf
  *s\pos = pos
EndProcedure

Procedure.f ScrollThumb(*s.SCROLL, height.f)
  Protected size.f = (height - 2 * #BarEnd) * *s\view / *s\content
  If size < 17 : size = 17 : EndIf
  ProcedureReturn size
EndProcedure

Procedure.f ScrollTop(*s.SCROLL, height.f)
  ProcedureReturn #BarEnd + (height - 2 * #BarEnd - ScrollThumb(*s, height)) * *s\pos / (*s\content - *s\view)
EndProcedure

Procedure ScrollPaint(*s.SCROLL, x.f, y.f, height.f)
  Protected track.l = RGB($2C, $2C, $2C), thumb.l = RGB($9F, $9F, $9F)
  If th\light : track = RGB($FC, $FC, $FC) : thumb = RGB($8B, $8B, $8B) : EndIf
  If th\steam Or th\ship : track = th\bg2 : thumb = th\accent : EndIf
  If AUI::ThemeHighContrast() : track = th\bg : thumb = th\text : EndIf
  AUI::PaintBox(x, y, #Bar, height, track, 0, 0)
  AUI::PathMove(x + 7.5, y + 6) : AUI::PathLine(x + 12, y + 11) : AUI::PathLine(x + 3, y + 11) : AUI::PathClose() : AUI::PathFill(thumb)
  AUI::PathMove(x + 7.5, y + height - 6) : AUI::PathLine(x + 12, y + height - 11) : AUI::PathLine(x + 3, y + height - 11) : AUI::PathClose() : AUI::PathFill(thumb)
  AUI::PaintBox(x + 3, y + Round(ScrollTop(*s, height), #PB_Round_Nearest), 9, Round(ScrollThumb(*s, height), #PB_Round_Nearest), thumb, 4.5, 0)
EndProcedure

; Maus gedrückt in der Leiste, y ab ihrem oberen Ende
Procedure ScrollPress(*s.SCROLL, y.f, height.f)
  Protected top.f = ScrollTop(*s, height), size.f = ScrollThumb(*s, height)
  If y < #BarEnd
    ScrollTo(*s, *s\pos - 40)
  ElseIf y >= height - #BarEnd
    ScrollTo(*s, *s\pos + 40)
  ElseIf y < top
    ScrollTo(*s, *s\pos - *s\view * 0.875)
  ElseIf y >= top + size
    ScrollTo(*s, *s\pos + *s\view * 0.875)
  Else
    *s\grab = y - top
  EndIf
EndProcedure

Procedure ScrollDrag(*s.SCROLL, y.f, height.f)
  Protected room.f = height - 2 * #BarEnd - ScrollThumb(*s, height)
  If room > 0 : ScrollTo(*s, (y - *s\grab - #BarEnd) / room * (*s\content - *s\view)) : EndIf
EndProcedure

; ---------------------------------------------------------------- Diagramme (Regeln von Chart.js)

#Last = 59                                ; Index des neuesten Messwerts, eine Linie zeigt also 60
#Long = 3600                              ; so viele Sekunden werden außerdem behalten, für den langen Verlauf und die CSV-Datei

Enumeration
  #Chart_Line
  #Chart_Disk                             ; waagerechte Balken, gestapelt
  #Chart_Bars                             ; senkrechte Balken
EndEnumeration

Structure SERIES
  name.s
  color.i                                 ; Nummer in der Palette, -1 = Schriftfarbe
  hidden.i
  Array v.d(0)
  Array long.f(0)                         ; ein Wert je Sekunde, Platz = Sekunde % #Long
  x.f : y.f : w.f                         ; Eintrag in der Legende, zuletzt gezeichnet
EndStructure

Structure CHARTDATA
  title.s                                 ; englisch, Tr() übersetzt ihn
  suffix.s                                ; was dahinter kommt, zum Beispiel der Prozess
  maximum.d                               ; Ende der Werteachse, 0 = nach den Werten
  count.i                                 ; Stellen, 0 = noch nichts gemessen
  Array label.s(0)
  Array at.q(0)                           ; Uhrzeit dazu, 0 = unbekannt
  last.q                                  ; Sekunde des neuesten Werts in long(), siehe HistoryNow()
  wide.i                                  ; Sekunden je Stelle und je Beschriftung, 0 = die übliche Minute
  marks.i
  Array s.SERIES(0)
EndStructure

Structure CHART
  handle.i
  kind.i
  legend.i
  allToggles.i                            ; der erste Eintrag der Legende schaltet alle anderen
  *d.CHARTDATA                            ; was zu sehen ist: *from oder bei längerem Verlauf view
  *from.CHARTDATA                         ; hierher kommen die Werte einer Linie
  view.CHARTDATA
  left.f : top.f : right.f : bottom.f     ; Fläche, zuletzt gezeichnet
  most.d                                  ; Ende der Achse dazu
  hot.i                                   ; Stelle unter der Maus, -1 = keine
  hotSeries.i
  key.i                                   ; Eintrag der Legende, auf dem die Tastatur steht
  angle.f                                 ; für diese Schräge sind die Bilder gemacht
  Array tilted.i(0)                       ; schräge Beschriftungen als SVG
  Array tiltedText.s(0)
EndStructure

Procedure DataInit(*d.CHARTDATA, title.s, names.s, count, maximum.d, firstColor = 0)
  Protected i, k, n = CountString(names, #LF$)
  *d\title = title : *d\suffix = "" : *d\maximum = maximum : *d\count = 0 : *d\last = 0
  ReDim *d\label(count - 1) : ReDim *d\at(count - 1) : ReDim *d\s(n)
  For i = 0 To n
    *d\s(i)\name = StringField(names, i + 1, #LF$)
    *d\s(i)\color = i + firstColor : *d\s(i)\hidden = 0
    ReDim *d\s(i)\v(count - 1)
    For k = 0 To count - 1 : *d\s(i)\v(k) = NaN() : Next
    For k = 0 To ArraySize(*d\s(i)\long()) : *d\s(i)\long(k) = NaN() : Next
  Next
  For k = 0 To count - 1 : *d\label(k) = "" : *d\at(k) = 0 : Next
EndProcedure

; leert den Verlauf. Was in der Legende ausgeblendet ist, bleibt es
Procedure DataClear(*d.CHARTDATA)
  Protected i, k
  *d\last = 0
  For k = 0 To ArraySize(*d\label()) : *d\label(k) = "" : *d\at(k) = 0 : Next
  For i = 0 To ArraySize(*d\s())
    For k = 0 To ArraySize(*d\s(i)\v()) : *d\s(i)\v(k) = NaN() : Next
    For k = 0 To ArraySize(*d\s(i)\long()) : *d\s(i)\long(k) = NaN() : Next
  Next
EndProcedure

Global gSpan = 1                          ; so viele Minuten zeigen die Diagramme
Global gWall.q                            ; Uhrzeit minus HistoryNow()

Import "kernel32.lib"
  GetTickCount64.q()
EndImport

; Sekunden seit dem Start von Windows, auch im Ruhezustand. Die Uhr kann jemand verstellen, das hier nicht
Procedure.q HistoryNow()
  Protected now.q = GetTickCount64() / 1000
  If Abs(Date() - now - gWall) > 2 : gWall = Date() - now : EndIf
  ProcedureReturn now
EndProcedure

; ändert die Reihen, ein Laufwerk zum Beispiel ist dazugekommen. Was es schon gab, behält seinen Verlauf
Procedure DataNames(*d.CHARTDATA, names.s)
  Protected i, k, n = ArraySize(*d\s()), last.q = *d\last, now.s, Dim old.SERIES(n)
  For i = 0 To n : If i : now + #LF$ : EndIf : now + *d\s(i)\name : Next
  If now = names : ProcedureReturn #False : EndIf
  For i = 0 To n : CopyStructure(@*d\s(i), @old(i), SERIES) : Next
  *d\last = 0
  ReDim *d\s(CountString(names, #LF$))
  For i = 0 To ArraySize(*d\s())
    ClearStructure(@*d\s(i), SERIES) : InitializeStructure(@*d\s(i), SERIES)
    *d\s(i)\name = StringField(names, i + 1, #LF$) : ReDim *d\s(i)\v(#Last)
    For k = 0 To #Last : *d\s(i)\v(k) = NaN() : Next
    For k = 0 To n : If old(k)\name = *d\s(i)\name : CopyStructure(@old(k), @*d\s(i), SERIES) : Break : EndIf : Next
    *d\s(i)\color = i
  Next
  *d\last = last
  ProcedureReturn #True
EndProcedure

; Platz für den nächsten Messwert einer Linie: der älteste fällt links heraus. at = Uhrzeit
Procedure DataStep(*d.CHARTDATA, label.s, at.q)
  Protected i, k, now.q = HistoryNow(), first.q = *d\last + 1
  If *d\last = 0 Or now - *d\last >= #Long : first = now - #Long + 1 : If first < 1 : first = 1 : EndIf : EndIf
  For i = 0 To ArraySize(*d\s())
    If ArraySize(*d\s(i)\long()) < #Long - 1
      ReDim *d\s(i)\long(#Long - 1) : For k = 0 To #Long - 1 : *d\s(i)\long(k) = NaN() : Next
    EndIf
    For k = first To now : *d\s(i)\long(k % #Long) = NaN() : Next      ; ausgefallene Sekunden bleiben leer
  Next
  *d\last = now
  For k = 1 To #Last : *d\at(k - 1) = *d\at(k) : Next : *d\at(#Last) = at
  *d\count = #Last + 1
  For k = 1 To #Last : *d\label(k - 1) = *d\label(k) : Next
  *d\label(#Last) = label
  For i = 0 To ArraySize(*d\s())
    For k = 1 To #Last : *d\s(i)\v(k - 1) = *d\s(i)\v(k) : Next
    *d\s(i)\v(#Last) = NaN()
  Next
EndProcedure

; gerundet wie in der alten Fassung, das ist im Kasten unter der Maus zu sehen
Procedure DataPut(*d.CHARTDATA, series, value.d, decimals = 1)
  Protected k = *d\last % #Long
  If series > ArraySize(*d\s()) : ProcedureReturn : EndIf
  value = ValD(StrD(value, decimals)) : *d\s(series)\v(#Last) = value
  If IsNaN(*d\s(series)\long(k)) Or value > *d\s(series)\long(k) : *d\s(series)\long(k) = value : EndIf      ; zwei Messungen in einer Sekunde: die höhere
EndProcedure

; der lange Verlauf für ein Diagramm. Jede Stelle steht für mehrere Sekunden und zeigt deren höchsten Wert, so geht keine kurze Spitze verloren
Procedure SpanBuild(*from.CHARTDATA, *to.CHARTDATA, minutes)
  Protected wide = 2, marks = 60, n, i, k, t.q, a.q, b.q, first.q, v.f, best.f, now.q = HistoryNow()
  If minutes >= 60 : wide = 20 : marks = 600 : ElseIf minutes >= 15 : wide = 5 : marks = 180 : EndIf
  n = minutes * 60 / wide
  *to\title = *from\title : *to\suffix = *from\suffix + "  ·  " + Str(minutes) + " min" : *to\maximum = *from\maximum
  *to\count = n * Bool(*from\count > 0) : *to\wide = wide : *to\marks = marks : *to\last = *from\last
  If ArraySize(*to\label()) <> n - 1 : ReDim *to\label(n - 1) : ReDim *to\at(n - 1) : EndIf
  If ArraySize(*to\s()) <> ArraySize(*from\s()) : ReDim *to\s(ArraySize(*from\s())) : EndIf
  For i = 0 To ArraySize(*from\s())
    *to\s(i)\name = *from\s(i)\name : *to\s(i)\color = *from\s(i)\color : *to\s(i)\hidden = *from\s(i)\hidden
    If ArraySize(*to\s(i)\v()) <> n - 1 : ReDim *to\s(i)\v(n - 1) : EndIf
  Next
  first = ((now + gWall) / wide - n + 1) * wide      ; Uhrzeit der ersten Stelle, auf runden Sekunden
  For k = 0 To n - 1
    *to\at(k) = first + k * wide : *to\label(k) = ""
    If *to\at(k) % marks = 0 : *to\label(k) = FormatDate("%hh:%ii", *to\at(k)) : EndIf
    a = *to\at(k) - gWall : b = a + wide - 1
    If b > *from\last : b = *from\last : EndIf : If a <= *from\last - #Long : a = *from\last - #Long + 1 : EndIf : If a < 1 : a = 1 : EndIf
    For i = 0 To ArraySize(*from\s())
      best = NaN()
      If ArraySize(*from\s(i)\long()) = #Long - 1
        For t = a To b
          v = *from\s(i)\long(t % #Long) : If IsNaN(v) = 0 : If IsNaN(best) Or v > best : best = v : EndIf : EndIf
        Next
      EndIf
      *to\s(i)\v(k) = best
    Next
  Next
EndProcedure

; die Uhrzeit eines Werts. Im langen Verlauf ist es die Sekunde, in der er am höchsten war
Procedure.q PointTime(*c.CHART, series, k)
  Protected t.q, best.q, *f.CHARTDATA = *c\from, v.f, most.f = -1
  best = *c\d\at(k)
  If *c\d\wide = 0 Or *f = 0 : ProcedureReturn best : EndIf
  If series > ArraySize(*f\s()) Or ArraySize(*f\s(series)\long()) < #Long - 1 : ProcedureReturn best : EndIf
  For t = *c\d\at(k) - gWall To *c\d\at(k) - gWall + *c\d\wide - 1
    If t > 0 And t <= *f\last And t > *f\last - #Long
      v = *f\s(series)\long(t % #Long) : If IsNaN(v) = 0 And v > most : most = v : best = t + gWall : EndIf
    EndIf
  Next
  ProcedureReturn best
EndProcedure

; was das Diagramm zeigt: die letzte Minute, wie sie ist, oder einen längeren Verlauf
Procedure ChartData(*c.CHART)
  If *c\from = 0 : ProcedureReturn : EndIf
  If gSpan > 1 : SpanBuild(*c\from, *c\view, gSpan) : *c\d = *c\view : Else : *c\d = *c\from : EndIf
EndProcedure

Procedure ChartFrom(*c.CHART, *d.CHARTDATA)
  *c\from = *d : ChartData(*c)
EndProcedure

Procedure.l SeriesColor(*s.SERIES)
  If *s\color < 0 : ProcedureReturn th\text : EndIf
  ProcedureReturn th\series[*s\color % 10]
EndProcedure

; Farbe eines Balkens unter der Maus: kräftiger und dunkler (HSL, Sättigung x 1,5, Helligkeit x 0,9)
Procedure.l HoverColor(color.l)
  Protected r.d = Red(color) / 255, g.d = Green(color) / 255, b.d = Blue(color) / 255, hi.d = r, lo.d = r, h.d, s.d, l.d, c.d, x.d, m.d, sector
  If g > hi : hi = g : EndIf : If b > hi : hi = b : EndIf
  If g < lo : lo = g : EndIf : If b < lo : lo = b : EndIf
  l = (hi + lo) / 2 : c = hi - lo
  If c > 0
    s = c / (1 - Abs(2 * l - 1))
    If hi = r : h = (g - b) / c : If h < 0 : h + 6 : EndIf : ElseIf hi = g : h = (b - r) / c + 2 : Else : h = (r - g) / c + 4 : EndIf
  EndIf
  s * 1.5 : If s > 1 : s = 1 : EndIf
  l * 0.9 : c = (1 - Abs(2 * l - 1)) * s : m = l - c / 2
  sector = Int(h) % 6 : x = h - Int(h / 2) * 2 : x = c * (1 - Abs(x - 1))
  Select sector
    Case 0 : r = c : g = x : b = 0
    Case 1 : r = x : g = c : b = 0
    Case 2 : r = 0 : g = c : b = x
    Case 3 : r = 0 : g = x : b = c
    Case 4 : r = x : g = 0 : b = c
    Default : r = c : g = 0 : b = x
  EndSelect
  ProcedureReturn RGB((r + m) * 255, (g + m) * 255, (b + m) * 255)
EndProcedure

Procedure.d NiceNum(range.d)
  Protected whole.d = Round(range, #PB_Round_Nearest), unit.d, part.d
  If Abs(range - whole) < range / 1000 : range = whole : EndIf
  unit = Pow(10, Round(Log10(range) + 1e-12, #PB_Round_Down)) : part = range / unit
  If part <= 1.000000001 : ProcedureReturn unit : EndIf
  If part <= 2 : ProcedureReturn 2 * unit : EndIf
  If part <= 5 : ProcedureReturn 5 * unit : EndIf
  ProcedureReturn 10 * unit
EndProcedure

; Striche einer Achse ab 0. fixed: Bei top ist Schluss, sonst bei der nächsten runden Zahl.
; span = Länge der Achse, unit = so viel Platz braucht ein Strich. Ausgabe: Zahl der Striche
Procedure MakeTicks(Array t.d(1), top.d, fixed, span.f, unit.f)
  Protected most = Round(span / unit, #PB_Round_Up), spacing.d, steps, i, n
  If most > 11 : most = 11 : EndIf
  If most < 2 : most = 2 : EndIf
  If top <= 0 : top = 1 : EndIf
  spacing = NiceNum(top / (most - 1))
  steps = Round(top / spacing - 1e-9, #PB_Round_Up)
  If steps > most - 1 : spacing = NiceNum(steps * spacing / (most - 1)) : steps = Round(top / spacing - 1e-9, #PB_Round_Up) : EndIf
  ReDim t(steps + 1)
  For i = 0 To steps
    If fixed And i * spacing > top * 1.0000001 : Break : EndIf
    t(n) = i * spacing : n + 1
  Next
  If fixed And top - t(n - 1) > top * 1e-9
    If n > 1 And top - t(n - 1) < top / (span / 12 + 1) : t(n - 1) = top : Else : t(n) = top : n + 1 : EndIf
  EndIf
  ProcedureReturn n
EndProcedure

; so viele Nachkommastellen bekommen die Zahlen an der Achse
Procedure TickDecimals(Array t.d(1), count)
  Protected delta.d, n
  If count > 3 : delta = t(2) - t(1) : ElseIf count > 1 : delta = t(1) - t(0) : EndIf
  If delta <= 0 : ProcedureReturn 0 : EndIf
  n = -Round(Log10(delta) + 1e-9, #PB_Round_Down)
  If n < 0 : n = 0 : EndIf
  ProcedureReturn n
EndProcedure

Procedure.s TickText(v.d, decimals)
  If v = 0 : ProcedureReturn "0" : EndIf
  ProcedureReturn Number(v, decimals)
EndProcedure

; eine Linie des Gitters liegt auf ganzen Pixeln
Procedure GridH(x1.f, x2.f, y.f, color.l)
  If gHand : HandLine(x1, y, x2, y, color, 1) : ProcedureReturn : EndIf
  AUI::PaintBox(x1, Snap(y - Hair() / 2), x2 - x1, Hair(), color, 0, 0)
EndProcedure

Procedure GridV(x.f, y1.f, y2.f, color.l)
  If gHand : HandLine(x, y1, x, y2, color, 1) : ProcedureReturn : EndIf
  AUI::PaintBox(Snap(x - Hair() / 2), y1, Hair(), y2 - y1, color, 0, 0)
EndProcedure

; Farbfeld der Legende: Wie auf einer Leinwand liegt der Rand je zur Hälfte innen und außen
Procedure Swatch(x.f, y.f, fill.l, color.l, w.f = 25)
  AUI::PathMove(x, y) : AUI::PathLine(x + w, y) : AUI::PathLine(x + w, y + 10) : AUI::PathLine(x, y + 10) : AUI::PathClose() : AUI::PathFill(fill)
  AUI::PathMove(x, y) : AUI::PathLine(x + w, y) : AUI::PathLine(x + w, y + 10) : AUI::PathLine(x, y + 10) : AUI::PathClose() : AUI::PathStroke(color, 1)
EndProcedure

; wo die Werteachse kreuzt, setzt eine Gitterlinie einen Pixel aus
Procedure GridCut(x.f, y.f)
  If gHand = 0 : AUI::PaintBox(Snap(x - Hair() / 2), Snap(y - Hair() / 2), Hair(), Hair(), th\bg, 0, 0) : EndIf
EndProcedure

; Legende mittig in Zeilen. Ausgabe: ihre Höhe. Gemerkt wird, wo jeder Eintrag liegt
Procedure.f PaintLegend(*c.CHART, ox.f, oy.f, w.f, top.f)
  Protected *d.CHARTDATA = *c\d, i, n = ArraySize(*d\s()), row, x.f, width.f, Dim rowOf(n), Dim rowWidth.f(n + 1), y.f, color.l, bx.f, high.f = 20, box.f = 25
  If th\steam Or th\ship                 ; dort sind die Diagramme niedriger
    high = 15 : If n > 8 : box = 12 : EndIf
  EndIf
  For i = 0 To n
    *d\s(i)\w = box + 5 + Wide(Tr(*d\s(i)\name), 0, 10, gFontChart)
    If i And rowWidth(row) + *d\s(i)\w + 20 > w : row + 1 : EndIf
    rowOf(i) = row : rowWidth(row) + *d\s(i)\w + 10
  Next
  row = -1
  For i = 0 To n
    If rowOf(i) <> row : row = rowOf(i) : x = (10 + w - rowWidth(row)) / 2 : EndIf
    y = top + 10 + row * high
    *d\s(i)\x = ox + x : *d\s(i)\y = oy + y
    color = SeriesColor(*d\s(i)) : bx = ox + x
    If *c\kind = #Chart_Line
      Swatch(bx, oy + y, color, color, box)
    Else
      Swatch(bx, oy + y, Fade(color, 191), color, box)
    EndIf
    width = *d\s(i)\w - box - 5
    Put(bx + box + 5, oy + y - 3, width + 6, 14, Tr(*d\s(i)\name), th\text, 0, 10, gFontChart)
    If *d\s(i)\hidden : AUI::PathMove(bx + box + 5, oy + y + 4.3) : AUI::PathLine(bx + box + 5 + width, oy + y + 4.3) : AUI::PathStroke(th\text, 2) : EndIf
    If i = *c\key And AUI::CustomState(*c\handle) & AUI::#State_Focused And *c\key >= 0
      AUI::PaintBox(bx - 4, oy + y - 4, *d\s(i)\w + 8, 18, th\focus, 3, Hair())
    EndIf
    x + *d\s(i)\w + 10
  Next
  ProcedureReturn (row + 1) * high + 10
EndProcedure

; ein Zug der Linie: Bézierkurven mit Spannung 0,25, die Kontrollpunkte bleiben in der Fläche
Procedure PaintCurve(*c.CHART, *s.SERIES, count, glow = 0)
  Protected i, Dim x.f(count), Dim y.f(count), Dim ok(count), a, b, d1.f, d2.f, f1.f, f2.f, cx.f, cy.f, nx.f, ny.f, run
  For i = 0 To count - 1
    If IsNaN(*s\v(i)) = 0
      ok(i) = 1
      x(i) = *c\left + (*c\right - *c\left) * i / (count - 1)
      y(i) = *c\bottom - (*c\bottom - *c\top) * *s\v(i) / *c\most
      If gHand : y(i) + Jit(0.5 + 0.3 * gHand) : EndIf      ; mit der Hand gezogen
    EndIf
  Next
  If count > #Last + 1                    ; so dicht liegen die Stellen, dass es keine Bögen braucht
    For i = 0 To count - 1
      If ok(i) = 0 : run = 0 : ElseIf run : AUI::PathLine(x(i), y(i)) : Else : AUI::PathMove(x(i), y(i)) : run = 1 : EndIf
    Next
    count = 0
  EndIf
  For i = 0 To count - 1
    If ok(i) = 0 : run = 0 : Continue : EndIf
    a = i : If i And ok(i - 1) : a = i - 1 : EndIf
    b = i : If i < count - 1 And ok(i + 1) : b = i + 1 : EndIf
    d1 = Sqr(Pow(x(i) - x(a), 2) + Pow(y(i) - y(a), 2)) : d2 = Sqr(Pow(x(b) - x(i), 2) + Pow(y(b) - y(i), 2))
    f1 = 0 : f2 = 0
    If d1 + d2 > 0 : f1 = 0.25 * d1 / (d1 + d2) : f2 = 0.25 * d2 / (d1 + d2) : EndIf
    cx = x(i) - f1 * (x(b) - x(a)) : cy = y(i) - f1 * (y(b) - y(a))
    If cy < *c\top : cy = *c\top : ElseIf cy > *c\bottom : cy = *c\bottom : EndIf
    If run : AUI::PathCurve(nx, ny, cx, cy, x(i), y(i)) : Else : AUI::PathMove(x(i), y(i)) : EndIf
    nx = x(i) + f2 * (x(b) - x(a)) : ny = y(i) + f2 * (y(b) - y(a))
    If ny < *c\top : ny = *c\top : ElseIf ny > *c\bottom : ny = *c\bottom : EndIf
    run = 1
  Next
  If glow : AUI::PathStroke(Fade(SeriesColor(*s), 46), 5) : ElseIf gHand = 2 : AUI::PathStroke(Fade(SeriesColor(*s), 120), 2.8) : AUI::PathStroke(Fade(SeriesColor(*s), 180), 1.6) : Else : AUI::PathStroke(SeriesColor(*s), 1 + 0.3 * Bool(th\steam Or th\ship)) : EndIf
EndProcedure

; Schräge Beschriftung: PaintText dreht nicht, ein SVG schon
Procedure TiltedLabel(*c.CHART, index, text.s, angle.f)
  Protected i, svg.s
  If ArraySize(*c\tilted()) < index : ReDim *c\tilted(index) : ReDim *c\tiltedText(index) : EndIf
  If Abs(*c\angle - angle) > 0.05
    For i = 0 To ArraySize(*c\tilted())
      If *c\tilted(i) : AUI::ObjectFree(*c\tilted(i)) : *c\tilted(i) = 0 : EndIf
    Next
    *c\angle = angle
  EndIf
  If *c\tilted(index) And *c\tiltedText(index) <> text : AUI::ObjectFree(*c\tilted(index)) : *c\tilted(index) = 0 : EndIf
  If *c\tilted(index) = 0
    svg = "<svg xmlns='http://www.w3.org/2000/svg' width='88' height='88' viewBox='0 0 88 88'><text transform='translate(68 16) rotate(-" + StrF(angle, 3) +
          ")' x='0' y='9.5' text-anchor='end' font-family='" + FontName("Arial") + "' font-size='10' fill='currentColor'>" + text + "</text></svg>"
    *c\tilted(index) = AUISvg::Parse(svg) : *c\tiltedText(index) = text
  EndIf
  ProcedureReturn *c\tilted(index)
EndProcedure

; der schwarze Kasten mit den Werten unter der Maus; x, y = Stelle, auf die er zeigt
Procedure PaintTip(*c.CHART, x.f, y.f, ox.f, oy.f, w.f, h.f)
  Protected *d.CHARTDATA = *c\d, i, n, title.s = *d\label(*c\hot), tw.f, high.f, bx.f, by.f, size.f, ax, ay, white.l = RGB(255, 255, 255), back.l = RGBA(0, 0, 0, 204)
  Protected Dim item.s(ArraySize(*d\s())), Dim tint.l(ArraySize(*d\s())), v.d = *d\s(*c\hotSeries)\v(*c\hot)
  If *c\kind = #Chart_Line And title = "" Or *d\wide : If *d\at(*c\hot) : title = FormatDate("%hh:%ii:%ss", PointTime(*c, *c\hotSeries, *c\hot)) : EndIf : EndIf
  For i = 0 To ArraySize(*d\s())
    If i = *c\hotSeries Or (*c\kind = #Chart_Line And *d\s(i)\hidden = 0 And *d\s(i)\v(*c\hot) = v)
      item(n) = Tr(*d\s(i)\name) + ": " + Number(*d\s(i)\v(*c\hot), 3)
      While Right(item(n), 1) = "0" : item(n) = Left(item(n), Len(item(n)) - 1) : Wend
      If Right(item(n), 1) = gDecimal : item(n) = Left(item(n), Len(item(n)) - 1) : EndIf
      If *d\s(i)\v(*c\hot) = 0 : item(n) = Tr(*d\s(i)\name) + ": 0" : EndIf
      tint(n) = SeriesColor(*d\s(i))
      size = Wide(item(n), 0, 12, gFontChart) + 14 : If size > tw : tw = size : EndIf
      n + 1
    EndIf
  Next
  high = 12 + n * 14.4 + (n - 1) * 2
  If title : size = Wide(title, AUI::#Text_Bold, 12, gFontChart) : If size > tw : tw = size : EndIf : high + 20.4 : EndIf
  tw + 12
  ay = 0 : If y - oy < high / 2 : ay = -1 : ElseIf y - oy > h - high / 2 : ay = 1 : EndIf
  If ay = 0
    ax = 1 : If x <= (*c\left + *c\right) / 2 : ax = -1 : EndIf
    by = y - high / 2 : If ax < 0 : bx = x + 7 : Else : bx = x - tw - 7 : EndIf
  Else
    If x - ox <= tw / 2 : ax = -1 : bx = x - 8 : ElseIf x - ox >= w - tw / 2 : ax = 1 : bx = x - tw + 8 : Else : bx = x - tw / 2 : EndIf
    If ay < 0 : by = y + 7 : Else : by = y - high - 7 : EndIf
  EndIf
  If bx + tw > ox + w : bx = ox + w - tw : EndIf : If bx < ox : bx = ox : EndIf
  If by + high > oy + h : by = oy + h - high : EndIf : If by < oy : by = oy : EndIf
  AUI::PaintBox(bx, by, tw, high, back, 6, 0)
  If ay = 0
    If ax < 0
      AUI::PathMove(bx, y - 5) : AUI::PathLine(bx - 5, y) : AUI::PathLine(bx, y + 5)
    Else
      AUI::PathMove(bx + tw, y - 5) : AUI::PathLine(bx + tw + 5, y) : AUI::PathLine(bx + tw, y + 5)
    EndIf
    AUI::PathClose() : AUI::PathFill(back)
  EndIf
  by + 6
  If title : Put(bx + 6, by, tw, 14.4, title, white, AUI::#Text_Bold, 12, gFontChart) : by + 20.4 : EndIf
  For i = 0 To n - 1
    AUI::PaintBox(bx + 6, by + 1, 12, 12, white, 0, 0)
    AUI::PaintBox(bx + 7, by + 2, 10, 10, Fade(tint(i), 191), 0, 0)
    AUI::PaintBox(bx + 6, by + 1, 12, 12, tint(i), 0, Hair())
    Put(bx + 20, by, tw, 14.4, item(i), white, 0, 12, gFontChart)
    by + 16.4
  Next
EndProcedure

; ein Balken: Fläche zu drei Vierteln deckend, Rand an drei Seiten (nicht an der Nulllinie)
Procedure PaintBar(x.f, y.f, w.f, h.f, color.l, hot, across)
  Protected fill.l = color
  If hot : fill = HoverColor(color) : EndIf
  If w <= 0 Or h <= 0 : ProcedureReturn : EndIf
  If gHand                                ; Umriss mit der Hand, innen schraffiert
    HandFill(x + 1, y + 1, w - 2, h - 2, Fade(fill, 200), 1.4 + 0.8 * gHand, 2.6 + 1.2 * gHand)
    If w > 2 And h > 2 : HandBox(x, y, w, h, fill, 1 + 0.6 * Bool(gHand = 2)) : EndIf
    ProcedureReturn
  EndIf
  AUI::PathMove(x, y) : AUI::PathLine(x + w, y) : AUI::PathLine(x + w, y + h) : AUI::PathLine(x, y + h) : AUI::PathClose()
  AUI::PathFill(Fade(fill, 191))
  If hot : color = fill : EndIf
  If across
    AUI::PathMove(x, y + 0.5) : AUI::PathLine(x + w - 0.5, y + 0.5) : AUI::PathLine(x + w - 0.5, y + h - 0.5) : AUI::PathLine(x, y + h - 0.5)
  Else
    AUI::PathMove(x + 0.5, y + h) : AUI::PathLine(x + 0.5, y + 0.5) : AUI::PathLine(x + w - 0.5, y + 0.5) : AUI::PathLine(x + w - 0.5, y + h)
  EndIf
  AUI::PathStroke(color, 1)
EndProcedure

; Auf der Kernanzeige der Spaceship-Designs schalten die Kerne selbst, dort braucht das CPU-Diagramm keine Legende
Procedure ShowsLegend(*c.CHART)
  If th\ship And *c\allToggles And *c\d\s(0)\color < 0 : ProcedureReturn 0 : EndIf
  ProcedureReturn *c\legend
EndProcedure

; Titel eines Diagramms in den Spaceship-Designs
Procedure ShipTitle(x.f, y.f, w.f, text.s)
  Protected wide.f
  Select th\ship
    Case 4 : Put(x + 2, y, w, 16, UCase(text), th\text, AUI::#Text_Bold, 11, gFontUi)
    Case 5                                ; ein Tropfen davor
      AUI::PaintCircle(x + 7, y + 7, 4, th\accent, 0) : AUI::PaintCircle(x + 5.8, y + 5.8, 1.2, RGBA(255, 255, 255, 190), 0)
      Put(x + 17, y - 1, w - 17, 16, text, th\text, AUI::#Text_Bold, 10.5, gFontUi)
    Case 7
      Put(x, y - 2, w, 16, text, th\text, AUI::#Text_Bold, 11, gFontUi) : AUI::PaintBox(x, y + 14, 34, 2, th\accent, 0, 0)
    Case 8 : Put(x + 3, y, w, 16, UCase(text), RGB(255, 180, 130), 0, 11, gFontSemi) : AUI::PaintBox(x + 3, y + 15, w - 6, Hair(), RGBA(255, 120, 80, 90), 0, 0)
    Case 9 : AUI::PaintBox(x, y, 3, 13, th\accent, 0, 0) : Put(x + 9, y - 1, w - 9, 16, UCase(text), th\text, 0, 10.5, gFontSemi)
    Case 10 : Put(x + 4, y - 1, w, 17, text, RGB(255, 220, 90), 0, 12, gFontSemi)
    Case 11 : Put(x, y - 1, w, 16, UCase(text), #FlyCyan, AUI::#Text_Center, 10.5, gFontSemi)
    Case 12 : Put(x, y - 1, w, 16, "[" + UCase(text) + "]", th\text, AUI::#Text_Center, 10.5, gFontUi)
    Case 13 : Put(x, y - 1, w, 16, UCase(text), th\text, AUI::#Text_Center, 11, gFontSemi)
    Case 14 : AUI::PaintBox(x, y - 1, w, 16, RGB(236, 228, 200), 2, 0) : Put(x + 8, y - 1, w - 12, 15, text, RGB(30, 28, 24), 0, 10.5, gFontSemi)      ; Beschriftungsstreifen
    Case 15 : Put(x, y - 1, w, 16, UCase(text), th\text, AUI::#Text_Center | AUI::#Text_Bold, 9.5, gFontUi) : AUI::PaintBox(x + w * 0.3, y + 15, w * 0.4, 1.5, th\series[0], 0, 0)
    Case 16 : AUI::PaintBox(x, y + 2, 8, 8, th\series[0], 2, 0) : Put(x + 14, y - 2, w - 14, 16, text, th\text, 0, 11, gFontSemi)
    Case 17 : Put(x + 2, y, w, 16, text, th\text, 0, 11.5, gFontSemi)
    Case 18 : Put(x + 4, y + 1, w, 16, UCase(text), th\accent, 0, 10, gFontSemi)      ; ein Zimmer im Grundriss
    Case 19                               ; Messpunkt 1 bis 4
      Select StringField(text, 1, ",") : Case "CPU load", "CPU-Last" : wide = 1 : Case "Memory", "Speicher" : wide = 2 : Case "Network", "Netzwerk" : wide = 3 : Default : wide = 4 : EndSelect
      Put(x + 3, y - 2, w, 16, "TP" + Str(wide) + "  " + text, RGB(255, 196, 84), 0, 10.5, gFontUi)
    Case 20 : Put(x + 2, y - 1, w, 16, UCase(text), th\text, 0, 11.5, gFontSemi)
    Case 21 : Put(x + 3, y - 2, w, 18, text, th\text, 0, 11, gFontSemi) : HandLine(x + 3, y + 16, x + 3 + Wide(text, 0, 11, gFontSemi), y + 15.4, th\text, 1.3)
    Case 22 : wide = Wide(text, 0, 11.5, gFontSemi) : AUI::PathMove(x + 2, y + 9) : AUI::PathLine(x + wide + 6, y + 8) : AUI::PathStroke(RGBA(255, 236, 60, 150), 13) : Put(x + 3, y - 1, w, 18, text, th\text, 0, 11.5, gFontSemi)
    Case 24 : Put(x + 3, y - 3, w, 18, text, th\text, 0, 11.5, gFontUi)
    Case 23 : Put(x, y - 2, w, 18, text, th\series[2], AUI::#Text_Center, 11, gFontSemi)
    Case 25, 27 : Put(x, y - 2, w, 18, text, th\series[1], AUI::#Text_Center, 12, gFontSemi)
    Case 26 : Put(x + 3, y - 2, w, 18, text, th\series[0], 0, 12, gFontSemi) : HandLine(x + 3, y + 16, x + 3 + Wide(text, 0, 12, gFontSemi), y + 16, th\series[3], 2.4)
    Case 1 : Put(x + 2, y, w, 16, "▸ " + text, th\series[0], AUI::#Text_Bold, 10.5, gFontUi)
    Case 2                                ; ein Farbblock, der Rest der Zeile als Balken
      wide = Wide(text, AUI::#Text_Bold, 11.5, gFontUi) + 22 : If wide > w : wide = w : EndIf
      AUI::PaintBox(x - 6, y - 5, wide, 18, th\accent, 9, 0) : Put(x + 4, y - 5, wide - 14, 18, text, th\onaccent, AUI::#Text_Bold, 11.5, gFontUi)
      If w - wide > 20 : AUI::PaintBox(x + wide, y - 5, w - wide + 6, 18, th\series[3], 9, 0) : EndIf
    Default                               ; umgekehrte Schrift wie auf einem alten Terminal
      wide = Wide(text, 0, 9.5, gFontUi) + 12 : If wide > w : wide = w : EndIf
      AUI::PaintBox(x, y - 1, wide, 15, th\accent, 0, 0) : Put(x + 6, y - 1, wide - 10, 15, text, th\onaccent, 0, 9.5, gFontUi)
  EndSelect
EndProcedure

; Beschriftung einer Säule. In den Spaceship-Designs reicht die Nummer: "CPU 7" müsste dort schräg stehen und nähme den Säulen die Höhe
Procedure.s BarLabel(text.s)
  If th\ship And Left(text, 4) = "CPU " : ProcedureReturn Mid(text, 5) : EndIf
  ProcedureReturn text
EndProcedure

Procedure PaintChart(*c.CHART, w.f, h.f)
  Protected *d.CHARTDATA = *c\d, ox.f = 7, oy.f = 7, cw.f = w - 14, ch.f = h - 14, i, k, n, count = *d\count, top.d, fixed, decimals, wide.f, side.f, x.f, y.f
  Protected Dim t.d(12), blank, stride, angle.f, cell.f, p.f, sum.d, size.f, most, tall.f, unitw.f, lastLabel.s, axis.l = RGBA(0, 0, 0, 26), hx.f, hy.f
  If AUI::CustomState(*c\handle) & AUI::#State_Hover = 0 : *c\hot = -1 : EndIf     ; die Maus ist weg
  If th\ship = 0                          ; dort scheint der Hintergrund durch
    AUI::PaintBox(0, 0, w, h, th\bg, th\radius, 0)
    AUI::PaintBox(0, 0, w, h, th\border, th\radius, Hair())
  EndIf
  AUI::PaintClip(1, 1, w - 2, h - 2) : gHandSeed = 7 + *c\kind      ; jedes Mal dieselben Linien
  If th\steam                             ; der Titel steht auf einem Schild
    size = Wide(Tr(*d\title) + *d\suffix, AUI::#Text_Bold, 10, gFontChart) + 26 : If size > cw : size = cw : EndIf
    Brass(ox + (cw - size) / 2, oy, size, 18, 0)
    AUI::PaintCircle(ox + (cw - size) / 2 + 6, oy + 9, 1.6, #BrassInk, 0) : AUI::PaintCircle(ox + (cw + size) / 2 - 6, oy + 9, 1.6, #BrassInk, 0)
    Put(ox + (cw - size) / 2 + 10, oy + 1, size - 20, 16, Tr(*d\title) + *d\suffix, #BrassInk, AUI::#Text_Center | AUI::#Text_Bold, 10, gFontChart)
  ElseIf th\ship
    ShipTitle(ox, oy, cw, Tr(*d\title) + *d\suffix)
  Else
    Put(ox, oy + 3, cw, 14, Tr(*d\title) + *d\suffix, th\text, AUI::#Text_Center | AUI::#Text_Bold, 10, gFontChart)
  EndIf
  *c\top = 22 : If ShowsLegend(*c) : *c\top + PaintLegend(*c, ox, oy, cw, 22) : ElseIf *c\legend : *c\top + 6 : EndIf
  *c\bottom = ch - 26
  If *c\bottom - *c\top < 12 : *c\right = 0 : *c\left = 0 : AUI::PaintClip(0, 0, w, h) : AUI::PaintFocus() : ProcedureReturn : EndIf

  ; größter Wert, beim Stapel die größte Summe
  For k = 0 To count - 1
    sum = 0
    For i = 0 To ArraySize(*d\s())
      If *d\s(i)\hidden = 0 And IsNaN(*d\s(i)\v(k)) = 0
        If *c\kind = #Chart_Disk : sum + *d\s(i)\v(k) : Else : sum = *d\s(i)\v(k) : EndIf
        If sum > top : top = sum : EndIf
      EndIf
    Next
  Next
  If *d\maximum > 0 : top = *d\maximum : fixed = 1 : EndIf

  If *c\kind = #Chart_Disk
    For k = 0 To count - 1
      size = Wide(*d\label(k), 0, 10, gFontChart) : If size > wide : wide = size : EndIf
    Next
    *c\left = wide + 14
    n = MakeTicks(t(), top, fixed, cw - *c\left, 40) : *c\most = t(n - 1) : decimals = TickDecimals(t(), n)
    *c\right = cw - Wide(TickText(t(n - 1), decimals), 0, 10, gFontChart) / 2 - 3
    size = Wide(TickText(t(n - 1), decimals), 0, 10, gFontChart) + 3
    stride = Round(n / (Int((*c\right - *c\left) / size) + 1), #PB_Round_Up)
  Else
    n = MakeTicks(t(), top, fixed, *c\bottom - *c\top, 12) : *c\most = t(n - 1) : decimals = TickDecimals(t(), n)
    For i = 0 To n - 1
      size = Wide(TickText(t(i), decimals), 0, 10, gFontChart) : If size > wide : wide = size : EndIf
    Next
    *c\left = wide + 14 : *c\right = cw - 3
    If *c\kind = #Chart_Line
      If count
        lastLabel = *d\label(count - 1)
        If lastLabel : *c\right = cw - Wide(lastLabel, 0, 10, gFontChart) / 2 - 3 : EndIf
        size = 0 : If *d\label(0) : size = Wide(*d\label(0), 0, 10, gFontChart) / 2 + 3 : EndIf
        If size > *c\left : *c\left = size : EndIf
      EndIf
    Else
      *c\right = cw
      For k = 0 To count - 1
        size = Wide(BarLabel(*d\label(k)), 0, 10, gFontChart) : If size > side : side = size : EndIf
      Next
      If count > 1 And side + 6 - 4 * Bool(th\ship) > (cw - *c\left) / count And th\ship      ; dort bleibt sie waagerecht, nur jede zweite, dritte ... steht da
        most = Round((side + 5) * count / (cw - *c\left), #PB_Round_Up)
      ElseIf th\ship = 0 And count > 1 And side + 6 > (cw - *c\left) / count      ; zu eng: schräg stellen, höchstens 50 Grad
        size = 18 / ((cw - *c\left) / (count - 0.5)) : If size > 1 : size = 1 : EndIf
        angle = Degree(ASin(size)) : If angle > 50 : angle = 50 : EndIf
        *c\bottom = ch - 14 - Sin(Radian(angle)) * side - Cos(Radian(angle)) * 12
        n = MakeTicks(t(), top, fixed, *c\bottom - *c\top, 12) : *c\most = t(n - 1) : decimals = TickDecimals(t(), n)
        If 15 * Cos(Radian(angle)) > (side + 3) * Sin(Radian(angle)) : unitw = (side + 3) / Cos(Radian(angle)) : Else : unitw = 15 / Sin(Radian(angle)) : EndIf
        cell = Int((cw - *c\left) / unitw) : If cell < 1 : cell = 1 : EndIf
        most = Round(count / cell, #PB_Round_Up)
      EndIf
    EndIf
    stride = Round(n / (Int((*c\bottom - *c\top) / 15) + 1), #PB_Round_Up)
  EndIf
  If most < 1 : most = 1 : EndIf
  If stride < 1 : stride = 1 : EndIf
  *c\left + ox : *c\right + ox : *c\top + oy : *c\bottom + oy

  If th\steam                             ; Millimeterpapier
    x = *c\left : While x < *c\right : GridV(x, *c\top, *c\bottom, RGBA(176, 110, 60, 38)) : x + 6 : Wend
    y = *c\bottom : While y > *c\top : GridH(*c\left, *c\right, y, RGBA(176, 110, 60, 38)) : y - 6 : Wend
  EndIf

  ; Gitter und Beschriftung
  If *c\kind = #Chart_Disk
    If count
      cell = (*c\bottom - *c\top) / count
      For k = 0 To count
        y = *c\top + k * cell : If k = 0 : y - 0.01 : EndIf          ; die oberste rundet der Browser ab
        GridH(*c\left - 8, *c\right, y, th\border) : GridCut(*c\left, y)
        If k < count : Put(ox - 4, *c\top + (k + 0.5) * cell - 8, *c\left - ox - 7, 14, *d\label(k), th\text, AUI::#Text_Right, 10, gFontChart) : EndIf
      Next
    EndIf
    For i = 0 To n - 1
      If i % stride : Continue : EndIf
      x = *c\left + (*c\right - *c\left) * t(i) / *c\most
      GridV(x, *c\top + 1, *c\bottom, th\border) : GridV(x, *c\bottom + 1, *c\bottom + 8, th\border)
      Put(x - 40, *c\bottom + 9, 80, 14, TickText(t(i), decimals), th\text, AUI::#Text_Center, 10, gFontChart)
    Next
  Else
    For i = 0 To n - 1
      If i % stride : Continue : EndIf
      y = *c\bottom - (*c\bottom - *c\top) * t(i) / *c\most
      GridH(*c\left - 8, *c\right, y, th\border) : GridCut(*c\left, y)
      Put(ox - 4, y - 8, *c\left - ox - 7, 14, TickText(t(i), decimals), th\text, AUI::#Text_Right, 10, gFontChart)
    Next
    If *c\kind = #Chart_Line
      blank = 1                                    ; ohne eine einzige Beschriftung hat jede Stelle ihre Linie
      For k = 0 To count - 1 : If *d\label(k) : blank = 0 : Break : EndIf : Next
      If th\ship And blank = 0             ; schmales Diagramm: nur jede zweite, dritte ... Zeitangabe. Nach der Uhrzeit, damit sie beim Wandern bleiben
        most = Round((Wide("00:00:00", 0, 10, gFontChart) + 6 + 16 * Bool(th\ship >= 17)) * (count - 1) / (10 * (*c\right - *c\left)), #PB_Round_Up)
      EndIf
      If th\ship And *d\wide : most = Round((Wide("00:00", 0, 10, gFontChart) + 6 + 16 * Bool(th\ship >= 17)) * (count - 1) / (*d\marks / *d\wide * (*c\right - *c\left)), #PB_Round_Up) : EndIf
      For k = 0 To count - 1
        If *d\wide
          If most > 1 And *d\at(k) / *d\marks % most : Continue : EndIf
        ElseIf most > 1 And (Val(StringField(*d\label(k), 2, ":")) * 6 + Val(StringField(*d\label(k), 3, ":")) / 10) % most : Continue : EndIf
        If blank And th\ship >= 17 And k % 10 : Continue : EndIf      ; dort nur wenige Linien, solange die Zeiten fehlen
        If blank Or *d\label(k)
          x = *c\left + (*c\right - *c\left) * k / (count - 1)
          GridV(x, *c\top, *c\bottom + 8, th\border)
          If th\ship And x > w - 26 : x = w - 26 : EndIf      ; ganz rechts nicht abschneiden
          If *d\label(k) : Put(x - 40, *c\bottom + 9, 80, 14, *d\label(k), th\text, AUI::#Text_Center, 10, gFontChart) : EndIf
        EndIf
      Next
    ElseIf count
      cell = (*c\right - *c\left) / count
      For k = 0 To count - 1
        If k % most : Continue : EndIf
        GridV(*c\left + k * cell, *c\top, *c\bottom + 8, th\border)
        If k < count
          x = *c\left + (k + 0.5) * cell
          If angle
            AUI::PaintPicture(x - 6 * Sin(Radian(angle)) - 68.6, *c\bottom + 11 - 16, 88, 88, TiltedLabel(*c, k, *d\label(k), angle), th\text, 255)
          Else
            Put(x - 40, *c\bottom + 9, 80, 14, BarLabel(*d\label(k)), th\text, AUI::#Text_Center, 10, gFontChart)
          EndIf
        EndIf
      Next
    EndIf
  EndIf
  GridH(*c\left, *c\right, *c\bottom, axis) : GridV(*c\left, *c\top + 1, *c\bottom + 1, axis)

  ; die Werte
  hx = -1
  If *c\kind = #Chart_Line
    AUI::PaintClip(*c\left - 0.5, *c\top - 0.5, *c\right - *c\left + 1, *c\bottom - *c\top + 1)
    If count
      For i = ArraySize(*d\s()) To 0 Step -1       ; die erste Reihe liegt oben
        If *d\s(i)\hidden = 0
          If (th\ship = 1 Or th\ship = 3 Or th\ship = 4 Or th\ship = 5 Or th\ship = 9 Or th\ship = 12 Or th\ship = 16 Or th\ship = 19 Or th\ship = 23) And ArraySize(*d\s()) < 4 : PaintCurve(*c, *d\s(i), count, 1) : EndIf      ; der Schein darunter
          PaintCurve(*c, *d\s(i), count)
        EndIf
      Next
    EndIf
    AUI::PaintClip(1, 1, w - 2, h - 2)
    If *c\hot >= 0 And *c\hot < count
      hx = *c\left + (*c\right - *c\left) * *c\hot / (count - 1)
      hy = *c\bottom - (*c\bottom - *c\top) * *d\s(*c\hotSeries)\v(*c\hot) / *c\most
      AUI::PaintCircle(hx, hy, 4, SeriesColor(*d\s(*c\hotSeries)), 0)
    EndIf
  Else
    For k = 0 To count - 1
      p = 0
      For i = 0 To ArraySize(*d\s())
        If *d\s(i)\hidden Or IsNaN(*d\s(i)\v(k)) : Continue : EndIf
        If *c\kind = #Chart_Disk
          tall = 0.72 * (*c\bottom - *c\top) / count : size = (*c\right - *c\left) * *d\s(i)\v(k) / *c\most
          y = *c\top + (k + 0.5) * (*c\bottom - *c\top) / count
          PaintBar(*c\left + 0.5 + p, y - tall / 2, size, tall, SeriesColor(*d\s(i)), Bool(*c\hot = k And *c\hotSeries = i), 1)
          p + size
          If *c\hot = k And *c\hotSeries = i : hx = *c\left + p : hy = y : EndIf
        Else
          tall = 0.72 * (*c\right - *c\left) / count : size = (*c\bottom - *c\top) * *d\s(i)\v(k) / *c\most
          x = *c\left + (k + 0.5) * (*c\right - *c\left) / count
          PaintBar(x - tall / 2, *c\bottom - size, tall, size - 0.5, SeriesColor(*d\s(i)), Bool(*c\hot = k), 0)
          If *c\hot = k : hx = x : hy = *c\bottom - size : EndIf
        EndIf
      Next
    Next
  EndIf
  If hx >= 0 : PaintTip(*c, hx, hy, ox, oy, cw, ch) : EndIf
  AUI::PaintClip(0, 0, w, h)
  AUI::PaintFocus()
EndProcedure

; welcher Balken oder Punkt liegt unter der Maus?
Procedure ChartHover(*c.CHART, x.f, y.f)
  Protected *d.CHARTDATA = *c\d, i, k, hot = -1, series, p.f, size.f, best.f = 17 + 60 * Bool(*c\d\wide), dist.f, px.f, py.f, cell.f
  If *d\count And *c\right > *c\left And x >= *c\left - 4 And x <= *c\right + 4 And y >= *c\top - 4 And y <= *c\bottom + 4
    Select *c\kind
      Case #Chart_Line
        k = Round((x - *c\left) / (*c\right - *c\left) * (*d\count - 1), #PB_Round_Nearest)
        If k >= 0 And k < *d\count
          px = *c\left + (*c\right - *c\left) * k / (*d\count - 1)
          For i = 0 To ArraySize(*d\s())
            If *d\s(i)\hidden Or IsNaN(*d\s(i)\v(k)) : Continue : EndIf
            py = *c\bottom - (*c\bottom - *c\top) * *d\s(i)\v(k) / *c\most
            dist = (px - x) * (px - x) + (py - y) * (py - y)
            If dist < best : best = dist : hot = k : series = i : EndIf
          Next
        EndIf
      Case #Chart_Disk
        cell = (*c\bottom - *c\top) / *d\count : k = Int((y - *c\top) / cell)
        If k >= 0 And k < *d\count And Abs(y - *c\top - (k + 0.5) * cell) <= 0.36 * cell
          p = *c\left
          For i = 0 To ArraySize(*d\s())
            If *d\s(i)\hidden : Continue : EndIf
            size = (*c\right - *c\left) * *d\s(i)\v(k) / *c\most
            If x >= p And x < p + size : hot = k : series = i : EndIf
            p + size
          Next
        EndIf
      Case #Chart_Bars
        cell = (*c\right - *c\left) / *d\count : k = Int((x - *c\left) / cell)
        If k >= 0 And k < *d\count And Abs(x - *c\left - (k + 0.5) * cell) <= 0.36 * cell
          If y >= *c\bottom - (*c\bottom - *c\top) * *d\s(0)\v(k) / *c\most And y <= *c\bottom : hot = k : EndIf
        EndIf
    EndSelect
  EndIf
  If hot <> *c\hot Or series <> *c\hotSeries : *c\hot = hot : *c\hotSeries = series : AUI::CustomRedraw(*c\handle) : EndIf
EndProcedure

; Klick auf die Legende. Der erste Eintrag des CPU-Diagramms bleibt und schaltet alle anderen:
; aus, wenn noch einer zu sehen ist, sonst an
Procedure ChartToggle(*c.CHART, item)
  Protected *d.CHARTDATA = *c\d, i, shown
  If item = 0 And *c\allToggles And ArraySize(*d\s()) > 0 And *d\s(0)\color < 0
    For i = 1 To ArraySize(*d\s()) : If *d\s(i)\hidden = 0 : shown = 1 : EndIf : Next
    For i = 1 To ArraySize(*d\s()) : *d\s(i)\hidden = shown : Next
  Else
    *d\s(item)\hidden = 1 - *d\s(item)\hidden
  EndIf
  If *c\from And *c\from <> *d : For i = 0 To ArraySize(*d\s()) : *c\from\s(i)\hidden = *d\s(i)\hidden : Next : EndIf
  *c\hot = -1
  AUI::CustomRedraw(*c\handle)
EndProcedure

; in den Steampunk-Designs schreibt eine Feder auf Papier: Tinte statt heller Schrift, sonst zeichnet PaintChart wie immer
Procedure PaintPaper(*c.CHART, w.f, h.f)
  Protected look.THEME, font = gFontChart
  CopyStructure(@th, @look, THEME)
  th\bg = RGB(243, 229, 197) : th\text = RGB(46, 30, 18) : th\border = RGB(203, 178, 134) : th\focus = RGB(140, 47, 27) : th\radius = 0
  gFontChart = gFontUi
  PaintChart(*c, w, h)
  gFontChart = font
  CopyStructure(@look, @th, THEME)
EndProcedure

Declare ShowPanelMenu(control, keyboard)   ; steht in SysMonPB.pb

Procedure.l ChartProc(control.i, *c.CHART, event.l, value.l, x.f, y.f)
  Protected *d.CHARTDATA = *c\d, i
  Select event
    Case AUI::#Custom_Paint : If th\steam : PaintPaper(*c, x, y) : Else : PaintChart(*c, x, y) : EndIf
    Case AUI::#Custom_MouseMove
      ChartHover(*c, x, y)
    Case AUI::#Custom_MouseDown
      *c\key = -1
      If ShowsLegend(*c)
        For i = 0 To ArraySize(*d\s())
          If x >= *d\s(i)\x And x <= *d\s(i)\x + *d\s(i)\w And y >= *d\s(i)\y And y <= *d\s(i)\y + 10 : gClickUsed = 1 : ChartToggle(*c, i) : Break : EndIf
        Next
      EndIf
      ProcedureReturn 1
    Case AUI::#Custom_KeyDown               ; Pfeile auf und ab gehen durch die Legende, die Leertaste schaltet
      If ShowsLegend(*c) = 0 : ProcedureReturn 0 : EndIf
      Select value
        Case #VK_UP : *c\key - 1 : If *c\key < 0 : *c\key = ArraySize(*d\s()) : EndIf
        Case #VK_DOWN : *c\key + 1 : If *c\key > ArraySize(*d\s()) : *c\key = 0 : EndIf
        Case #VK_SPACE : If *c\key >= 0 And *c\key <= ArraySize(*d\s()) : ChartToggle(*c, *c\key) : EndIf
        Default : ProcedureReturn 0
      EndSelect
      AUI::CustomRedraw(control)
      ProcedureReturn 1
    Case AUI::#Custom_Menu : ShowPanelMenu(control, value) : ProcedureReturn 1
  EndSelect
EndProcedure

Procedure ChartCreate(view, *c.CHART, kind, *d.CHARTDATA, legend)
  *c\kind = kind : *c\d = *d : *c\legend = legend : *c\hot = -1 : *c\key = -1
  *c\handle = AUI::CustomCreate(view, 0, 0, 0, 0, *d\title, AUI::#Role_General, @ChartProc(), *c)
  ProcedureReturn *c\handle
EndProcedure

; neue Werte: neu zeichnen, und ein Screenreader erfährt den letzten Stand
Procedure ChartUpdate(*c.CHART)
  Protected *d.CHARTDATA, i, k, text.s, count
  ChartData(*c) : *d = *c\d : text = Tr(*d\title) + *d\suffix : count = *d\count
  If *c\hot >= count : *c\hot = -1 : EndIf
  If *c\kind = #Chart_Line
    If *c\hotSeries > ArraySize(*d\s()) : *c\hot = -1 : *c\hotSeries = 0 : EndIf      ; die Reihe gibt es nicht mehr
    If *c\hot >= 0 And IsNaN(*d\s(*c\hotSeries)\v(*c\hot)) : *c\hot = -1 : EndIf
    For i = 0 To ArraySize(*d\s())
      If count And IsNaN(*d\s(i)\v(count - 1)) = 0 : text + ", " + Tr(*d\s(i)\name) + " " + Number(*d\s(i)\v(count - 1), 1) : EndIf
    Next
  Else
    For k = 0 To count - 1
      text + ", " + *d\label(k)
      For i = 0 To ArraySize(*d\s()) : text + " " + Tr(*d\s(i)\name) + " " + Number(*d\s(i)\v(k), 0) : Next
    Next
  EndIf
  If AUI::ControlGetText(*c\handle) <> text : AUI::ControlSetText(*c\handle, text) : EndIf
  AUI::CustomRedraw(*c\handle)
EndProcedure
