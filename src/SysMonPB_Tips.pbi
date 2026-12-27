; Tooltips, deutsch und englisch: für alles im Fenster und für jeden Menüeintrag.
; Die Tooltips von AsmUI reichen nicht: Ein Control hätte nur einen Text, Menüeinträge gar keinen, und die Anzeigen der
; aufwendigen Designs sind für die Maus durchlässig. Deshalb merkt sich PlaceControl(), wo alles liegt, TipAt() sucht den
; Text zur Stelle unter der Maus, und ein einziges Fenster von Windows zeigt ihn.
; Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.

#Timer_Hint = 2                           ; am Hauptfenster, solange ein Menü offen ist
#Timer_Tip = 23123                        ; an der View; eine Nummer, die AsmUI nicht benutzt
; fehlen in PureBasic
#TTF_TRACK = $20
#TTF_ABSOLUTE = $80
#MenuRow = 28                             ; Höhe eines Eintrags in den Menüs von AsmUI
#MenuLine = 9                             ; Höhe eines Trennstrichs
#MenuEdge = 4                             ; Rand darüber und darunter
#HintDelay = 400                          ; so lange muss die Maus auf einem Menüeintrag bleiben, in ms
#TipDelay = 600                           ; auf allem anderen
#TipSlow = 1200                           ; auf Zeilen der Tabelle, dort liegt die Maus oft nur herum
#TipNext = 150                            ; war gerade ein Tooltip zu sehen, kommt der nächste schneller

#Groups = 9                               ; so viele Untermenüs hat das Menü der Designs

Global gHintZoom, gHintFont, gHint, gHintSince.q, gHintShown, gHintText.s, gHintGone.q
Global gTipX = -1, gTipY = -1, gTipAt.q, gTipSlow, gTipOver, gTipParent.s, gOpenMenu, gRootPopup, gMenuTip.s
Global Dim gThemeGroup(#Groups - 1)

Procedure.s Both(english.s, german.s)
  If gGerman : ProcedureReturn german : EndIf
  ProcedureReturn english
EndProcedure

; ---------------------------------------------------------------- das Fenster dazu

Procedure HintTool(*t.TOOLINFO)
  *t\cbSize = SizeOf(TOOLINFO) : *t\uFlags = #TTF_TRACK | #TTF_ABSOLUTE | #TTF_TRANSPARENT
  *t\hwnd = WindowID(#Win) : *t\uId = 1 : *t\lpszText = @gHintText
EndProcedure

Procedure HintHide()
  Protected t.TOOLINFO
  gHintSince = 0
  If gHintShown : HintTool(@t) : SendMessage_(gHint, #TTM_TRACKACTIVATE, #False, @t) : gHintShown = #False : gHintGone = ElapsedMilliseconds() : EndIf
EndProcedure

; ab x, y. Reicht der Platz rechts nicht, endet es bei left; reicht er unten nicht, bei above
Procedure HintShow(text.s, x, y, left, above)
  Protected t.TOOLINFO, m.MONITORINFO, r.RECT, w, h, at.POINT, metrics.NONCLIENTMETRICS, font
  gHintText = ReplaceString(text, "|", #CRLF$)
  HintTool(@t)
  If gHint = 0
    gHint = CreateWindowEx_(#WS_EX_TOPMOST | #WS_EX_TRANSPARENT, "tooltips_class32", 0, #WS_POPUP | #TTS_NOPREFIX | #TTS_ALWAYSTIP, 0, 0, 0, 0, WindowID(#Win), 0, GetModuleHandle_(0), 0)
    If gHint = 0 : ProcedureReturn : EndIf
    SetWindowTheme_(gHint, @"", @"")       ; sonst gelten die eigenen Farben nicht
    SendMessage_(gHint, #TTM_ADDTOOL, 0, @t)
  EndIf
  If gHintZoom <> gZoom                   ; die Schrift geht mit dem Zoom mit
    font = gHintFont : metrics\cbSize = SizeOf(NONCLIENTMETRICS) : SystemParametersInfo_(#SPI_GETNONCLIENTMETRICS, SizeOf(NONCLIENTMETRICS), @metrics, 0)
    metrics\lfStatusFont\lfHeight = metrics\lfStatusFont\lfHeight * gZoom / 100 : gHintFont = CreateFontIndirect_(@metrics\lfStatusFont)
    SendMessage_(gHint, #WM_SETFONT, gHintFont, 0) : gHintZoom = gZoom
    If font : DeleteObject_(font) : EndIf
    SendMessage_(gHint, #TTM_SETMAXTIPWIDTH, 0, 460 * gScale)
    r\left = 6 * gScale : r\top = r\left : r\right = r\left : r\bottom = r\left
    SendMessage_(gHint, #TTM_SETMARGIN, 0, @r)
  EndIf
  SendMessage_(gHint, #TTM_SETTIPBKCOLOR, th\bg2 & $FFFFFF, 0)
  SendMessage_(gHint, #TTM_SETTIPTEXTCOLOR, th\text & $FFFFFF, 0)
  SendMessage_(gHint, #TTM_UPDATETIPTEXT, 0, @t)
  SendMessage_(gHint, #TTM_TRACKPOSITION, 0, (x & $FFFF) | ((y & $FFFF) << 16))
  SendMessage_(gHint, #TTM_TRACKACTIVATE, #True, @t)
  GetWindowRect_(gHint, @r) : w = r\right - r\left : h = r\bottom - r\top      ; steht erst jetzt fest
  m\cbSize = SizeOf(MONITORINFO) : at\x = left : at\y = above
  If GetMonitorInfo_(MonitorFromPoint_(PeekQ(@at), #MONITOR_DEFAULTTONEAREST), @m)
    If x + w > m\rcWork\right : x = left - w : If left >= m\rcWork\right - w : x = m\rcWork\right - w : EndIf : EndIf
    If x < m\rcWork\left : x = m\rcWork\left : EndIf
    If y + h > m\rcWork\bottom : y = above - h : EndIf
    If y < m\rcWork\top : y = m\rcWork\top : EndIf
  EndIf
  SendMessage_(gHint, #TTM_TRACKPOSITION, 0, (x & $FFFF) | ((y & $FFFF) << 16))
  gHintShown = #True
EndProcedure

; ---------------------------------------------------------------- Texte, die an mehreren Stellen gebraucht werden

Procedure.s TipCpu()
  ProcedureReturn Both("CPU load of the whole computer in percent. Yellow from 80 %, red from 92 %.", "CPU-Last des ganzen Rechners in Prozent. Ab 80 % gelb, ab 92 % rot.")
EndProcedure

Procedure.s TipMem()
  ProcedureReturn Both("Physical memory in use, in percent of what is installed. Yellow from 80 %, red from 92 %.", "Belegter Arbeitsspeicher in Prozent des eingebauten. Ab 80 % gelb, ab 92 % rot.")
EndProcedure

Procedure.s TipNet(sent)
  If sent : ProcedureReturn Both("Data sent per second, all network adapters together.", "Gesendete Daten je Sekunde, alle Netzwerkkarten zusammen.") : EndIf
  ProcedureReturn Both("Data received per second, all network adapters together.", "Empfangene Daten je Sekunde, alle Netzwerkkarten zusammen.")
EndProcedure

; die Zeiger und Balken dazu
Procedure.s TipNetDial(sent)
  ProcedureReturn TipNet(sent) + Both("|The display is logarithmic: 1 KB/s is 0, 1 GB/s is full.", "|Die Anzeige ist logarithmisch: 1 KB/s ist 0, 1 GB/s ist voll.")
EndProcedure

; 0 CPU, 1 Speicher, 2 empfangen, 3 gesendet
Procedure.s TipDial(index)
  Select index
    Case 0 : ProcedureReturn TipCpu()
    Case 1 : ProcedureReturn TipMem()
  EndSelect
  ProcedureReturn TipNetDial(index - 2)
EndProcedure

Procedure.s TipProcs()
  ProcedureReturn Both("Number of processes, that is running programs and services.", "Anzahl der Prozesse, also der laufenden Programme und Dienste.")
EndProcedure

Procedure.s TipThreads()
  ProcedureReturn Both("Number of threads of all processes. A process can do several things at once with them.", "Anzahl der Threads aller Prozesse. Damit erledigt ein Prozess mehrere Dinge zugleich.")
EndProcedure

Procedure.s TipHandles()
  ProcedureReturn Both("Number of open handles of all processes: files, registry keys, windows and the like.", "Anzahl der offenen Handles aller Prozesse: Dateien, Registrierungsschlüssel, Fenster und Ähnliches.")
EndProcedure

Procedure.s TipUp()
  Protected text.s = Both("Time since the PC was switched on or restarted. Sleep counts too.", "Zeit, seit der PC eingeschaltet oder neu gestartet wurde. Auch der Energiesparmodus zählt mit.")
  If *gLast
    If *gLast\awake >= 0 And *gLast\uptime - *gLast\awake >= 60 : text + Both("|Awake for ", "|Davon wach: ") + Uptime(*gLast\awake) + "." : EndIf
    If *gLast\uptimeall - *gLast\uptime >= 60
      text + Both("|Task Manager shows " + Uptime(*gLast\uptimeall) + ": Because of Fast Startup, it counts from the last restart.", "|Der Task-Manager zeigt " + Uptime(*gLast\uptimeall) + ": Wegen des Schnellstarts zählt er ab dem letzten Neustart.")
    EndIf
  EndIf
  ProcedureReturn text
EndProcedure

Procedure.s TipCommit()
  ProcedureReturn Both("Memory Windows has promised to all programs, in RAM or in the page file.", "Speicher, den Windows allen Programmen zugesichert hat, im RAM oder in der Auslagerungsdatei.")
EndProcedure

Procedure.s TipGhz()
  ProcedureReturn Both("Current clock of the CPU, average of all logical processors.", "Takt des Prozessors jetzt, Mittel aller logischen Prozessoren.")
EndProcedure

Procedure.s TipClock()
  ProcedureReturn Both("Time of the last reading. There is one every second.", "Uhrzeit der letzten Messung. Gemessen wird jede Sekunde.")
EndProcedure

; ein Laufwerk der letzten Messung, 0 = das erste
Procedure.s TipDrive(index)
  Protected i, name.s
  If *gLast
    ForEach *gLast\drives()
      If *gLast\drives()\total <= 0 : Continue : EndIf
      If i = index : name = Left(*gLast\drives()\name, 2) : Break : EndIf
      i + 1
    Next
  EndIf
  If name = "" : ProcedureReturn "" : EndIf
  ProcedureReturn Both("Drive ", "Laufwerk ") + name + Both(" and how full it is. Yellow from 90 %, red from 98 %.", " und wie voll es ist. Ab 90 % gelb, ab 98 % rot.")
EndProcedure

; die acht Kennzahlen, die mehrere Designs in einer Reihe zeigen
Procedure.s TipFigure(name.s)
  Select name
    Case "cpu" : ProcedureReturn TipCpu()
    Case "mem" : ProcedureReturn TipMem()
    Case "rx" : ProcedureReturn TipNet(0)
    Case "tx" : ProcedureReturn TipNet(1)
    Case "procs" : ProcedureReturn TipProcs()
    Case "threads" : ProcedureReturn TipThreads()
    Case "handles" : ProcedureReturn TipHandles()
    Case "up" : ProcedureReturn TipUp()
    Case "commit" : ProcedureReturn TipCommit()
    Case "ghz" : ProcedureReturn TipGhz()
  EndSelect
  ProcedureReturn ""
EndProcedure

; names = die Felder von links nach rechts
Procedure.s TipRow(names.s, x.f, w.f)
  Protected n = CountString(names, ",") + 1
  If w <= 0 : ProcedureReturn "" : EndIf
  ProcedureReturn TipFigure(StringField(names, Int(x * n / w) + 1, ","))
EndProcedure

; eine der vier Lampen PWR, NAV, COM, LIFE
Procedure.s TipLamp(index)
  Protected text.s
  Select index
    Case 0 : text = Both("PWR: CPU load. Green below 80 %, yellow from 80 %, red from 92 %.", "PWR: CPU-Last. Unter 80 % grün, ab 80 % gelb, ab 92 % rot.")
    Case 1 : text = Both("NAV: the fullest drive. Green below 90 %, yellow from 90 %, red from 98 %.", "NAV: das vollste Laufwerk. Unter 90 % grün, ab 90 % gelb, ab 98 % rot.")
    Case 2 : text = Both("COM: network traffic. Yellow from about 60 MB/s, red from about 320 MB/s.", "COM: Netzwerk. Ab etwa 60 MB/s gelb, ab etwa 320 MB/s rot.")
    Default : text = Both("LIFE: memory in use. Green below 80 %, yellow from 80 %, red from 92 %.", "LIFE: belegter Speicher. Unter 80 % grün, ab 80 % gelb, ab 92 % rot.")
  EndSelect
  ProcedureReturn text
EndProcedure

; ---------------------------------------------------------------- die Anzeigen der Designs

Procedure.s TipHud(arg, x.f, y.f, w.f, h.f)
  Protected ux.f = x / gHx, uy.f = y / gHy, i         ; so rechnet auch HudText()
  Select arg
    Case #Hud_Cpu : ProcedureReturn TipCpu() + Both("|Below it: ", "|Darunter: ") + TipGhz()
    Case #Hud_Mem : ProcedureReturn Both("Memory in use in GB, below it what is still free. The scale ends at the memory installed.", "Belegter Speicher in GB, darunter der freie. Die Skala endet beim eingebauten Speicher.")
    Case #Hud_Strip : ProcedureReturn TipCommit()
    Case #Hud_Vehicle : ProcedureReturn Both("The computer: name, Windows, cores and threads, time since the start, processes and the overall state.|The ship is decoration.", "Der Rechner: Name, Windows, Kerne und Threads, Laufzeit, Prozesse und der Gesamtzustand.|Das Schiff ist Zierde.")
    Case #Hud_Monitor
      i = Int((uy - 34) / 20)
      Select i
        Case 0 : ProcedureReturn TipCpu()
        Case 1 : ProcedureReturn TipMem()
        Case 2 : ProcedureReturn TipCommit() + Both("|In percent of the limit.", "|In Prozent der Obergrenze.")
        Case 3 : ProcedureReturn Both("How full the drive with Windows is. Yellow from 90 %, red from 98 %.", "Wie voll das Laufwerk mit Windows ist. Ab 90 % gelb, ab 98 % rot.")
        Case 4 : ProcedureReturn TipNetDial(0)
        Case 5 : ProcedureReturn TipNetDial(1)
      EndSelect
    Case #Hud_Target : ProcedureReturn Both("The process picked in the list, otherwise the one with the highest CPU load.|The scale below shows its share of the load of the whole computer.", "Der in der Liste gewählte Prozess, sonst der mit der größten CPU-Last.|Die Skala darunter zeigt seinen Anteil an der Last des ganzen Rechners.")
    Case #Hud_Nav
      If ux > 160 : ProcedureReturn Both("Cores and logical processors, the busiest one with its load, and the average clock.", "Kerne und logische Prozessoren, der am stärksten belastete mit seiner Last und der mittlere Takt.") : EndIf
    Case #Hud_Checks
      i = Int((uy - 40) / 30) : If i >= 0 And i < 4 : ProcedureReturn Mid(TipLamp(Val(StringField("0,3,1,2", i + 1, ","))), 6 + Bool(i = 1)) : EndIf
      ProcedureReturn Both("The worst of the four checks above.", "Der schlechteste der vier Werte darüber.")
    Case #Hud_Power
      If uy > 136 : ProcedureReturn Both("All drives together, in percent of their size.", "Alle Laufwerke zusammen, in Prozent ihrer Größe.") : EndIf
      ProcedureReturn TipDrive(Int((ux - 15) / 98))
    Case #Hud_Network
      If ux < 130 : ProcedureReturn Both("The network. The lines light up the more is transferred.", "Das Netzwerk. Die Linien leuchten heller, je mehr übertragen wird.") : EndIf
      If ux < 213 : ProcedureReturn TipNetDial(1) : ElseIf ux < 295 : ProcedureReturn TipNetDial(0) : EndIf
      ProcedureReturn Both("Highest value of the last minute, received or sent.", "Höchster Wert der letzten Minute, empfangen oder gesendet.")
    Case #Hud_Reserve
      i = Int((uy - 38) / 31)
      If i = 0 : ProcedureReturn Both("Memory still free, in percent.", "Noch freier Speicher in Prozent.") : EndIf
      If i = 1 : ProcedureReturn Both("Space still free on the drive with Windows, in percent.", "Noch freier Platz auf dem Laufwerk mit Windows in Prozent.") : EndIf
      If i = 2 : ProcedureReturn Both("CPU power still unused, in percent.", "Noch ungenutzte Rechenleistung in Prozent.") : EndIf
      ProcedureReturn Both("What is still free: memory, the drive with Windows and CPU power.", "Was noch frei ist: Speicher, das Laufwerk mit Windows und Rechenleistung.")
    Case #Hud_Process
      If gHudView = 2 And uy < 160 : ProcedureReturn Both("The seven processes with the highest CPU load, in percent.", "Die sieben Prozesse mit der größten CPU-Last in Prozent.") : EndIf
      ProcedureReturn TipCpu()
  EndSelect
  ProcedureReturn ""
EndProcedure

Procedure.s TipBio(arg, x.f, y.f, w.f, h.f)
  Protected n, i
  Select arg
    Case #Bio_Dish : ProcedureReturn Both("One culture per logical processor. The higher its load, the larger the culture; yellow from 80 %, red from 92 %.", "Eine Kultur je logischem Prozessor. Je höher seine Last, desto größer wächst sie; ab 80 % gelb, ab 92 % rot.")
    Case #Bio_Tank0 To #Bio_Tank3 : ProcedureReturn Both("The level in the glass: ", "Der Füllstand im Glas: ") + TipDial(arg - #Bio_Tank0)
    Case #Bio_Gauge0, #Bio_Gauge1 : ProcedureReturn TipDial(arg - #Bio_Gauge0)
    Case #Bio_Barrels
      If *gLast : ForEach *gLast\drives() : If *gLast\drives()\total > 0 : n + 1 : EndIf : Next : EndIf
      If n > 4 : n = 4 : EndIf
      If n : ProcedureReturn TipDrive(Int(x * n / w)) + Both("|Below the barrel: the free space.", "|Unter dem Fass steht der freie Platz.") : EndIf
    Case #Bio_Alarm : ProcedureReturn Both("Alarm level 0 to 4: one step for every 20 % of CPU load or memory use, whichever is higher.", "Alarmstufe 0 bis 4: eine Stufe je 20 % CPU-Last oder Speicher, der höhere Wert zählt.")
    Case #Bio_Hexes : ProcedureReturn TipRow("cpu,mem,rx,tx,procs,threads,handles,up", x, w)
    Case #Bio_Virus : ProcedureReturn Both("Every spike belongs to a logical processor. Under load it grows and turns red.", "Jeder Stachel gehört zu einem logischen Prozessor. Unter Last wird er länger und rot.")
    Case #Bio_Dna : ProcedureReturn Both("The strand is coloured as far as memory is in use. ", "Der Strang ist so weit gefärbt, wie der Speicher belegt ist. ") + TipMem()
  EndSelect
  ProcedureReturn ""
EndProcedure

Procedure.s TipSub(arg, x.f, y.f, w.f, h.f)
  Select arg
    Case #Sub_Depth : ProcedureReturn Both("Depth gauge: the deeper, the more memory is in use.|", "Tiefenmesser: je tiefer, desto mehr Speicher ist belegt.|") + TipMem()
    Case #Sub_Telegraph : ProcedureReturn Both("Engine telegraph: five orders of 20 % CPU load each, from stop to flank speed.|", "Maschinentelegraf: fünf Fahrstufen zu je 20 % CPU-Last, von Stopp bis AK (äußerste Kraft).|") + TipCpu()
    Case #Sub_Tanks : If gDrvCount : ProcedureReturn TipDrive(Int(x * gDrvCount / w)) + Both("|Below the tank: the free space.", "|Unter dem Tank steht der freie Platz.") : EndIf
    Case #Sub_Periscope : ProcedureReturn Both("View through the periscope: The three ships are the processes with the highest CPU load, the nearest has the highest.|The sea gets rougher with the CPU load.", "Blick durchs Sehrohr: Die drei Schiffe sind die Prozesse mit der größten CPU-Last, das nächste hat die größte.|Der Seegang wächst mit der CPU-Last.")
    Case #Sub_Waterfall : ProcedureReturn Both("One column per logical processor, the newest second at the top, one minute in all.|Blue is quiet, yellow and red mean high load.", "Je logischem Prozessor eine Spalte, oben die neueste Sekunde, insgesamt eine Minute.|Blau ist ruhig, Gelb und Rot bedeuten hohe Last.")
    Case #Sub_Contacts : ProcedureReturn Both("The processes with the highest CPU load. The closer to the boat, the higher the load.|The bearing follows from the process number and means nothing.", "Die Prozesse mit der größten CPU-Last. Je näher am Boot, desto höher die Last.|Die Richtung ergibt sich aus der Prozessnummer und hat keine Bedeutung.")
    Case #Sub_Scene : ProcedureReturn Both("The submarine dives deeper with the CPU load, the scale on the left shows it in percent.|Every fish is a logical processor: the higher its load, the faster and redder it swims.", "Das U-Boot taucht mit der CPU-Last tiefer, die Skala links zeigt sie in Prozent.|Jeder Fisch ist ein logischer Prozessor: Je höher seine Last, desto schneller und röter schwimmt er.")
    Case #Sub_Tiles : ProcedureReturn TipRow("cpu,mem,rx,tx,procs,up", x, w)
  EndSelect
  ProcedureReturn ""
EndProcedure

Procedure.s TipFly(arg, x.f, y.f, w.f, h.f)
  Protected tw.f = w * 0.17, i
  Select arg
    Case #Fly_Pfd
      If y > h * 0.74 + 24
        ProcedureReturn TipNet(Bool(x > w / 2))
      ElseIf x < tw + 4 : ProcedureReturn Both("The tape on the left: ", "Das Band links: ") + TipCpu()
      ElseIf x > w - 22 : ProcedureReturn Both("Up: received, down: sent.", "Nach oben: empfangen, nach unten: gesendet.") + Both("|The display is logarithmic: 1 GB/s is full.", "|Die Anzeige ist logarithmisch: 1 GB/s ist voll.")
      ElseIf x > w - 28 - tw : ProcedureReturn Both("The tape on the right: ", "Das Band rechts: ") + TipMem() : EndIf
      ProcedureReturn Both("The horizon: calm when the CPU has little to do, restless under load.", "Der Horizont: ruhig, wenn der Prozessor wenig zu tun hat, unruhig unter Last.")
    Case #Fly_Nav
      If y < 32
        If x < w * 0.4 : ProcedureReturn TipProcs() + "|" + TipThreads() : ElseIf x > w * 0.6 : ProcedureReturn TipClock() + "|" + TipUp() : EndIf
      EndIf
      ProcedureReturn Both("The route leads past the six processes with the highest CPU load, the highest first.", "Die Route führt über die sechs Prozesse mit der größten CPU-Last, der größte zuerst.")
    Case #Fly_Engine
      If y < h * 0.49 : ProcedureReturn TipDial(Bool(x > w / 2)) : EndIf
      If y < h * 0.79
        i = Int((y - h * 0.49 - 20) / 15) : If i >= 0 And i < gDrvCount : ProcedureReturn Both("Free space on drive ", "Freier Platz auf Laufwerk ") + gDrvName(i) + Both(". Yellow when 90 % are used, red from 98 %.", ". Gelb, wenn 90 % belegt sind, ab 98 % rot.") : EndIf
        ProcedureReturn Both("The drives as fuel tanks: the bar shows the free space.", "Die Laufwerke als Treibstofftanks: Der Balken zeigt den freien Platz.")
      EndIf
      ProcedureReturn Both("Messages: CPU, memory and network from 80 %, drives from 90 %.", "Meldungen: Prozessor, Speicher und Netzwerk ab 80 %, Laufwerke ab 90 %.")
    Case #Fly_Panel : ProcedureReturn TipRow("ghz,threads,handles,commit,up", x, w)
    Case #Fly_Hud
      If y > h * 0.85
        If x < 170 : ProcedureReturn TipNet(0) + "|" + TipNet(1) : ElseIf x > w - 170 : ProcedureReturn TipProcs() + "|" + TipUp() : EndIf
        ProcedureReturn Both("TGT: the process with the highest CPU load.", "TGT: der Prozess mit der größten CPU-Last.")
      EndIf
      If x < 76 : ProcedureReturn TipCpu() : ElseIf x > w - 76 : ProcedureReturn TipMem() : EndIf
      ProcedureReturn Both("Head-up display: The horizon gets restless with the CPU load. The heading at the top is decoration.", "Head-up-Display: Der Horizont wird mit der CPU-Last unruhig. Der Kurs oben ist Zierde.")
    Case #Fly_Standby
      If gDrvCount : i = Int((y - 16) * gDrvCount / (h - 16)) : If (h - 16) / gDrvCount > 30 : i = Int((y - 16) / 30) : EndIf : If y > 16 And i < gDrvCount : ProcedureReturn TipDrive(i) + Both("|On the right: the free space.", "|Rechts steht der freie Platz.") : EndIf : EndIf
    Case #Fly_Gauge0, #Fly_Gauge1 : ProcedureReturn TipDial(arg - #Fly_Gauge0)
    Case #Fly_Warn
      i = Int(y * 3 / h) * 4 + Int(x * 4 / w)
      Select i
        Case 0 : ProcedureReturn Both("Lights up from 80 % CPU load, red from 92 %.", "Leuchtet ab 80 % CPU-Last, ab 92 % rot.")
        Case 1 : ProcedureReturn Both("Lights up when 80 % of the memory are in use, red from 92 %.", "Leuchtet, wenn 80 % des Speichers belegt sind, ab 92 % rot.")
        Case 2 : ProcedureReturn Both("Lights up when at least one logical processor is at 90 % or more.", "Leuchtet, wenn mindestens ein logischer Prozessor bei 90 % oder mehr liegt.")
        Case 3 : ProcedureReturn Both("Lights up from about 60 MB/s received or sent.", "Leuchtet ab etwa 60 MB/s, empfangen oder gesendet.")
        Case 4 To 7 : If i - 4 < gDrvCount : ProcedureReturn Both("Lights up when drive ", "Leuchtet, wenn Laufwerk ") + gDrvName(i - 4) + Both(" is 90 % full, red from 98 %.", " zu 90 % voll ist, ab 98 % rot.") : EndIf
        Case 8 : ProcedureReturn Both("Lights up while data comes in from the network.", "Leuchtet, solange Daten aus dem Netzwerk kommen.")
        Case 9 : ProcedureReturn Both("Lights up while data goes out to the network.", "Leuchtet, solange Daten ins Netzwerk gehen.")
        Case 10 : ProcedureReturn Both("Lights up when SysMonPB runs as administrator.", "Leuchtet, wenn SysMonPB als Administrator läuft.")
        Case 11 : ProcedureReturn Both("Lights up when CPU, memory, network and drives are all in the green.", "Leuchtet, wenn Prozessor, Speicher, Netzwerk und Laufwerke im grünen Bereich sind.")
      EndSelect
    Case #Fly_Fuel : If gDrvCount : ProcedureReturn Both("Fuel gauge: The hand shows the free space, E is empty, F is completely free.|", "Tankanzeige: Der Zeiger zeigt den freien Platz, E heißt nichts mehr frei, F alles frei.|") + TipDrive(Int(x * gDrvCount / w)) : EndIf
    Case #Fly_Counter
      If x > w * 0.75 : ProcedureReturn TipUp() + Both("|Hours, the light digits are minutes.", "|Stunden, die hellen Ziffern sind Minuten.") : EndIf
      ProcedureReturn TipRow("procs,threads,handles", x, w * 0.75)
  EndSelect
  ProcedureReturn ""
EndProcedure

Procedure.s TipAudio(arg, x.f, y.f, w.f, h.f)
  Protected i, n = ArraySize(gCoreAt())
  Select arg
    Case #Aud_Vu0, #Aud_Vu1 : ProcedureReturn TipDial(arg - #Aud_Vu0)
    Case #Aud_Leds : ProcedureReturn TipNetDial(Bool(y > h / 2))
    Case #Aud_Counter : ProcedureReturn TipUp() + Both("|Below it the number of processes and threads.", "|Darunter die Anzahl der Prozesse und Threads.")
    Case #Aud_Scope : ProcedureReturn Both("The wave gets higher and denser with the CPU load, the first four logical processors add the harmonics.|At the top right the current clock.", "Die Welle wird mit der CPU-Last höher und dichter, die ersten vier logischen Prozessoren liefern die Obertöne.|Rechts oben steht der Takt.")
    Case #Aud_Knobs
      i = Int(y * 2 / h) * 4 + Int(x * 4 / w)
      If i < 4 : ProcedureReturn TipDial(i) : ElseIf i - 4 < gDrvCount : ProcedureReturn TipDrive(i - 4) : EndIf
    Case #Aud_Lanes
      If n > 0 : i = Int(y * (n + 1) / h) : EndIf
      If i = 0 : ProcedureReturn Both("The load of all processors in the last minute, the newest value on the right.", "Die Last aller Prozessoren in der letzten Minute, rechts der neueste Wert.") : EndIf
      ProcedureReturn Both("The load of logical processor ", "Die Last des logischen Prozessors ") + Str(i - 1) + Both(" in the last minute, the newest value on the right.|The higher the wave, the higher the load.", " in der letzten Minute, rechts der neueste Wert.|Je höher die Welle, desto höher die Last.")
    Case #Aud_Spectrum : ProcedureReturn Both("One band per logical processor, 0 to 100 %. The white line keeps the peak for a while.", "Ein Band je logischem Prozessor, 0 bis 100 %. Der weiße Strich hält die Spitze kurz fest.")
    Case #Aud_Transport
      If x < 140 : ProcedureReturn Both("These buttons are decoration, the readings never stop.", "Diese Tasten sind Zierde, gemessen wird immer.") : ElseIf x < 306 : ProcedureReturn TipUp() + Both("|Hours, minutes and seconds.", "|Stunden, Minuten und Sekunden.") : EndIf
      ProcedureReturn TipRow("cpu,mem,rx,tx,procs", x - 312, w - 312)
  EndSelect
  ProcedureReturn ""
EndProcedure

; x, y in der Anzeige
; ---------------------------------------------------------------- Blueprint, Notebook und Kids

Procedure.s TipBlue(arg, x.f, y.f, w.f, h.f)
  Select arg
    Case #Blue_Gear : ProcedureReturn TipCpu() + Both("|The marked angle shows the exact value, the wheel turns faster with the load.", "|Der bemaßte Winkel zeigt den genauen Wert, das Rad dreht sich mit der Last schneller.")
    Case #Blue_Cylinder : ProcedureReturn TipDial(1) + Both("|The further the piston has moved out, the more memory is in use.", "|Je weiter der Kolben ausgefahren ist, desto mehr Speicher ist belegt.")
    Case #Blue_Spindles : ProcedureReturn TipNetDial(Bool(y > h / 2))
    Case #Blue_Title
      If y < h / 4 : ProcedureReturn TipClock() : EndIf
      Select Int(y * 4 / h) * 3 + Int(x * 3 / w)
        Case 3 : ProcedureReturn Both("Name of this computer.", "Name dieses Rechners.")
        Case 4 : ProcedureReturn Both("Version of Windows.", "Version von Windows.")
        Case 5 : ProcedureReturn TipGhz()
        Case 6 : ProcedureReturn TipProcs()
        Case 7 : ProcedureReturn TipThreads()
        Case 8 : ProcedureReturn TipHandles()
        Case 9 : ProcedureReturn TipUp()
        Case 10 : ProcedureReturn TipCommit()
      EndSelect
      ProcedureReturn Both("The scale is decoration.", "Der Maßstab ist Zierde.")
    Case #Blue_Lift : ProcedureReturn TipCpu() + Both("|The lift goes up with the load.", "|Der Aufzug fährt mit der Last nach oben.")
    Case #Blue_Tank : ProcedureReturn TipDial(1) + Both("|The water level in the cellar shows the memory in use.", "|Der Wasserstand im Keller zeigt den belegten Speicher.")
    Case #Blue_Pipes : ProcedureReturn TipNetDial(Bool(y > h / 2)) + Both("|The arrows flow faster with more traffic.", "|Die Pfeile fließen bei mehr Verkehr schneller.")
    Case #Blue_Stores : If gDrvCount > 3 : ProcedureReturn TipDrive(Int(y * gDrvCount / h)) : EndIf : ProcedureReturn TipDrive(Int(y * 3 / h))
    Case #Blue_Chip
      If y > h * 0.7 : ProcedureReturn Both("CPU load of the last minute.", "CPU-Last der letzten Minute.") : ElseIf y > h * 0.54 : ProcedureReturn TipGhz() + Both("|Behind it the number of cores (C) and threads (T).", "|Dahinter die Anzahl der Kerne (C) und Threads (T).") : EndIf
      ProcedureReturn TipCpu()
    Case #Blue_Cap : ProcedureReturn TipDial(1) + Both("|The charge of the capacitor is the memory in use.", "|Die Ladung des Kondensators ist der belegte Speicher.")
    Case #Blue_Signals : ProcedureReturn TipNetDial(Bool(y > h / 2)) + Both("|The more traffic, the closer the pulses.", "|Je mehr Verkehr, desto dichter die Impulse.")
    Case #Blue_Caps : ProcedureReturn TipDrive(Int(x * 4 / w))
    Case #Blue_Labels : ProcedureReturn TipFigure(StringField("procs,threads,handles,up", Int(y * 4 / h) + 1, ","))
    Case #Blue_Ring, #Blue_Ring1 : ProcedureReturn TipDial(arg - #Blue_Ring) + Both("|The full circle is 100 %. The line below shows the last minute.", "|Der ganze Kreis ist 100 %. Die Linie darunter zeigt die letzte Minute.")
    Case #Blue_Traffic
      If y > h * 0.52 : ProcedureReturn Both("Network traffic of the last minute: received above the line, sent below it.", "Netzwerkverkehr der letzten Minute: über der Linie empfangen, darunter gesendet.") : EndIf
      ProcedureReturn TipNetDial(Bool(y > h * 0.26))
    Case #Blue_Disks : If gDrvCount > 3 : ProcedureReturn TipDrive(Int(y * gDrvCount / h)) : EndIf : ProcedureReturn TipDrive(Int(y * 3 / h))
    Case #Blue_Time : ProcedureReturn TipClock()
    Case #Blue_North : If y > h - 34 : ProcedureReturn TipUp() : EndIf : ProcedureReturn TipClock() + Both("|The needles of the compass are the hands of a clock.", "|Die Nadeln des Kompasses sind die Zeiger einer Uhr.")
    Case #Blue_Facts
      Select SpecLine(y, h)
        Case 0 To 2 : ProcedureReturn Both("Name of this computer and version of Windows.", "Name dieses Rechners und Version von Windows.")
        Case 3 To 4 : ProcedureReturn Both("Number of cores (C) and threads (T) of the processor.", "Anzahl der Kerne (C) und Threads (T) des Prozessors.")
        Case 5 : ProcedureReturn TipGhz()
        Case 6 To 7 : ProcedureReturn TipProcs()
        Case 8 : ProcedureReturn TipThreads()
        Case 9 : ProcedureReturn TipHandles()
        Case 10 To 11 : ProcedureReturn Both("Memory in use.", "Belegter Speicher.")
        Case 12 : ProcedureReturn Both("Free memory.", "Freier Speicher.")
        Case 13 : ProcedureReturn TipCommit()
      EndSelect
    Case #Blue_Notes
      Select Int((y - 20) * 4 / (h - 20))
        Case 0 : ProcedureReturn Both("CPU load: normal below 80 %, elevated from 80 %, critical from 92 %.", "CPU-Last: unter 80 % normal, ab 80 % erhöht, ab 92 % kritisch.")
        Case 1 : ProcedureReturn Both("Memory in use: normal below 80 %, elevated from 80 %, critical from 92 %.", "Belegter Speicher: unter 80 % normal, ab 80 % erhöht, ab 92 % kritisch.")
        Case 2 : ProcedureReturn Both("The fullest drive: normal below 90 %, elevated from 90 %, critical from 98 %.", "Das vollste Laufwerk: unter 90 % normal, ab 90 % erhöht, ab 98 % kritisch.")
      EndSelect
      ProcedureReturn Both("Network traffic: elevated from about 60 MB/s, critical from about 320 MB/s.", "Netzwerkverkehr: ab etwa 60 MB/s erhöht, ab etwa 320 MB/s kritisch.")
  EndSelect
  ProcedureReturn ""
EndProcedure

Procedure.s TipNote(arg, x.f, y.f, w.f, h.f)
  Select arg
    Case #Note_Speedo : ProcedureReturn TipCpu() + Both("|The dial is hatched up to the current value.", "|Die Skala ist bis zum aktuellen Wert schraffiert.")
    Case #Note_Bucket : ProcedureReturn TipDial(1) + Both("|The bucket is as full as the memory.", "|Der Eimer ist so voll wie der Speicher.")
    Case #Note_Arrows : ProcedureReturn TipNetDial(Bool(x > w / 2)) + Both("|The stronger the hatching, the more traffic.", "|Je kräftiger die Schraffur, desto mehr Verkehr.")
    Case #Note_Sticky, #Note_Sticky1 : ProcedureReturn TipDial(arg - #Note_Sticky)
    Case #Note_Sticky2, #Note_Sticky3 : ProcedureReturn TipNetDial(arg - #Note_Sticky2)
    Case #Note_Planes : ProcedureReturn TipNetDial(Bool(x > w / 2)) + Both("|The paper plane flies faster with more traffic.", "|Der Papierflieger fliegt bei mehr Verkehr schneller.")
    Case #Note_Ring, #Note_Ring1 : ProcedureReturn TipDial(arg - #Note_Ring) + Both("|Ring and bar are hatched up to the current value.", "|Ring und Balken sind bis zum aktuellen Wert schraffiert.")
    Case #Note_Disks : ProcedureReturn TipDrive(Int(x * PageCells() / w))
    Case #Note_Guy : ProcedureReturn Both("What he says depends on the CPU load: relaxed below 80 %, busy from 80 %, in trouble from 92 %.", "Was er sagt, hängt von der CPU-Last ab: unter 80 % entspannt, ab 80 % beschäftigt, ab 92 % in Not.")
    Case #Note_Surfer : ProcedureReturn TipNetDial(Bool(y > h / 2)) + Both("|The more traffic, the more waves above the laptop.", "|Je mehr Verkehr, desto mehr Wellen über dem Laptop.")
    Case #Note_Cloud : ProcedureReturn Both("The process with the highest CPU load at the moment.", "Der Prozess mit der höchsten CPU-Last im Moment.")
    Case #Note_Todo
      If y < 26 Or y > 26 + 4 * PageLine(h) : ProcedureReturn Both("Ticked is what is all right at the moment.", "Abgehakt ist, was gerade in Ordnung ist.") : EndIf
      Select Int((y - 26) / PageLine(h))
        Case 0 : ProcedureReturn Both("Ticked as long as the CPU load is below 80 %.", "Abgehakt, solange die CPU-Last unter 80 % liegt.")
        Case 1 : ProcedureReturn Both("Ticked as long as less than 80 % of the memory is in use.", "Abgehakt, solange weniger als 80 % des Speichers belegt sind.")
        Case 2 : ProcedureReturn Both("Ticked as long as no drive is 90 % full. Otherwise the fullest one is named here.", "Abgehakt, solange kein Laufwerk zu 90 % voll ist. Sonst steht hier das vollste.")
      EndSelect
      ProcedureReturn Both("Ticked as long as network traffic stays below about 60 MB/s.", "Abgehakt, solange der Netzwerkverkehr unter etwa 60 MB/s bleibt.")
    Case #Note_Bubble : If y > h * 0.65 : ProcedureReturn TipGhz() : EndIf : ProcedureReturn TipCpu()
    Case #Note_Bubble + 1 : ProcedureReturn TipDial(1)
    Case #Note_Bubble + 2 : ProcedureReturn TipProcs()
    Case #Note_Bubble + 3 : ProcedureReturn TipUp()
    Case #Note_Bubble + 4, #Note_Bubble + 5 : ProcedureReturn TipNetDial(arg - #Note_Bubble - 4)
    Case #Note_Bubble + 6 : ProcedureReturn Both("The drives and how full they are. Yellow from 90 %, red from 98 %.", "Die Laufwerke und wie voll sie sind. Ab 90 % gelb, ab 98 % rot.")
  EndSelect
  ProcedureReturn ""
EndProcedure

Procedure.s TipKids(arg, x.f, y.f, w.f, h.f)
  Select arg
    Case #Kid_Sun : ProcedureReturn TipCpu() + Both("|The rays grow with the load. From 80 % the sun stops smiling.", "|Die Strahlen wachsen mit der Last. Ab 80 % lacht die Sonne nicht mehr.")
    Case #Kid_Rain : ProcedureReturn TipNetDial(0) + Both("|The more is received, the more it rains.", "|Je mehr empfangen wird, desto stärker regnet es.")
    Case #Kid_Balloons : ProcedureReturn TipNetDial(1) + Both("|The more is sent, the more balloons rise.", "|Je mehr gesendet wird, desto mehr Ballons steigen auf.")
    Case #Kid_Rainbow : ProcedureReturn Both("One stripe of the rainbow per drive, from the outside to the inside.|The strong part is in use, the pale part is free.", "Je Laufwerk ein Streifen des Regenbogens, von außen nach innen.|Der kräftige Teil ist belegt, der blasse ist frei.")
    Case #Kid_Tree : ProcedureReturn TipDial(1) + Both("|Ten apples are the whole memory.", "|Zehn Äpfel sind der ganze Speicher.")
    Case #Kid_House : If y > h * 0.86 : ProcedureReturn TipUp() : ElseIf y > h * 0.44 : If x < w / 2 : ProcedureReturn TipProcs() : EndIf : ProcedureReturn TipThreads() : EndIf : ProcedureReturn Both("The smoke is decoration.", "Der Rauch ist Zierde.")
    Case #Kid_Volcano : ProcedureReturn TipCpu() + Both("|The higher the load, the more lava and rocks.", "|Je höher die Last, desto mehr Lava und Brocken.")
    Case #Kid_Belly : ProcedureReturn TipDial(1) + Both("|The belly of the dinosaur is as full as the memory.", "|Der Bauch des Dinos ist so voll wie der Speicher.")
    Case #Kid_Birds : ProcedureReturn TipNetDial(Bool(y > h / 2)) + Both("|The flying dinosaur flaps faster with more traffic.", "|Der Flugsaurier flattert bei mehr Verkehr schneller.")
    Case #Kid_Eggs : If gDrvCount > 3 : ProcedureReturn TipDrive(Int(x * gDrvCount / w)) : EndIf : ProcedureReturn TipDrive(Int(x * 3 / w))
    Case #Kid_Moon : ProcedureReturn TipDial(1) + Both("|The moon is painted as far as memory is in use.", "|Der Mond ist so weit ausgemalt, wie Speicher belegt ist.")
    Case #Kid_Rocket : ProcedureReturn TipCpu() + Both("|The rocket flies as high as the load.", "|Die Rakete fliegt so hoch wie die Last.")
    Case #Kid_Ufos : ProcedureReturn TipNetDial(Bool(x > w / 2)) + Both("|The dots in the beam run faster with more traffic.", "|Die Punkte im Strahl laufen bei mehr Verkehr schneller.")
  EndSelect
  ProcedureReturn ""
EndProcedure

Procedure.s TipPart(kind, arg, x.f, y.f, w.f, h.f)
  Select kind
    Case #Part_Arc : ProcedureReturn TipDial(arg)
    Case #Part_Memory : ProcedureReturn Both("Memory in use, installed and free.", "Belegter, eingebauter und freier Speicher.")
    Case #Part_Vessel : ProcedureReturn Both("The computer: name, Windows, cores and threads, time since the start and number of processes.", "Der Rechner: Name, Windows, Kerne und Threads, Laufzeit und Anzahl der Prozesse.")
    Case #Part_Model, #Part_Ring : ProcedureReturn Both("The ship turns slowly. It is decoration.", "Das Schiff dreht sich langsam. Es ist Zierde.")
    Case #Part_Tiles : ProcedureReturn TipRow("ghz,threads,handles,commit", x, w)
    Case #Part_Storage : ProcedureReturn Both("How full the drive with Windows is. Yellow from 90 %, red from 98 %.", "Wie voll das Laufwerk mit Windows ist. Ab 90 % gelb, ab 98 % rot.")
    Case #Part_Net : ProcedureReturn TipNet(arg) + Both("|The line shows the last minute.", "|Die Linie zeigt die letzte Minute.")
    Case #Part_Lights : ProcedureReturn TipLamp(Int(x * 4 / w))
    Case #Part_Clock : ProcedureReturn TipClock()
    Case #Part_Block : ProcedureReturn TipFigure(StringField("cpu,mem,rx,tx,procs,threads,up,handles", arg + 1, ","))
    Case #Part_Reactor : ProcedureReturn Both("The reactor: ", "Der Reaktor: ") + TipCpu()
    Case #Part_Radar : ProcedureReturn Both("One dot per logical processor. The closer to the centre, the higher its load.", "Ein Punkt je logischem Prozessor. Je näher an der Mitte, desto höher seine Last.")
    Case #Part_Meter : ProcedureReturn TipDial(Int(y * 4 / h))
    Case #Part_Segment : If arg = 0 : ProcedureReturn TipClock() : ElseIf arg = 1 : ProcedureReturn TipUp() : EndIf : ProcedureReturn TipProcs()
    Case #Part_Hud : ProcedureReturn TipHud(arg, x, y, w, h)
    Case #Part_Bio : ProcedureReturn TipBio(arg, x, y, w, h)
    Case #Part_Sub : ProcedureReturn TipSub(arg, x, y, w, h)
    Case #Part_Fly : ProcedureReturn TipFly(arg, x, y, w, h)
    Case #Part_Audio : ProcedureReturn TipAudio(arg, x, y, w, h)
    Case #Part_Blue : ProcedureReturn TipBlue(arg, x, y, w, h)
    Case #Part_Note : ProcedureReturn TipNote(arg, x, y, w, h)
    Case #Part_Kids : ProcedureReturn TipKids(arg, x, y, w, h)
  EndSelect
  ProcedureReturn ""
EndProcedure

; Prozessorkerne: In jedem Design schaltet ein Klick die Linie im Diagramm
Procedure.s TipCore(x.f, y.f)
  Protected i, r.CORECELL, text.s
  For i = 0 To ArraySize(gCoreAt())
    CoreCell(i, AUI::CustomWidth(gCores), AUI::CustomHeight(gCores), @r)
    If x < r\left Or x >= r\right Or y < r\top Or y >= r\bottom : Continue : EndIf
    If i = 0 : text = Both("All processors together", "Alle Prozessoren zusammen") : Else : text = Both("Logical processor ", "Logischer Prozessor ") + Str(i - 1) : EndIf
    Select th\ship
      Case #Ship_Mixer : text + Both(": Fader and light chain show the load. The key M lights up red when the line is hidden.", ": Regler und Leuchtkette zeigen die Last. Die Taste M leuchtet rot, wenn die Linie ausgeblendet ist.")
      Case #Ship_Modular : text + Both(": The ring fills with the load. The running light is decoration.", ": Der Ring füllt sich mit der Last. Das laufende Licht ist Zierde.")
      Case #Ship_Daw : text + Both(": The bar shows the load. The key M lights up red when the line is hidden.", ": Der Balken zeigt die Last. Die Taste M leuchtet rot, wenn die Linie ausgeblendet ist.")
      Case #Ship_Machine : text + Both(": The piston stands as high as the load.", ": Der Kolben steht so hoch wie die Last.")
      Case #Ship_House : text + Both(": ten windows for 0 to 100 % load, lit from the bottom up.", ": zehn Fenster für 0 bis 100 % Last, das Licht geht von unten nach oben an.")
      Case #Ship_Circuit : text + Both(": The pin of the chip lights up as far as the load.", ": Der Anschluss des Chips leuchtet so weit wie die Last.")
      Case #Ship_Spec : text + Both(": The signal trace lights up as far as the load.", ": Die Signalbahn leuchtet so weit wie die Last.")
      Case #Ship_Pencil : text + Both(": The bar is hatched up to the load.", ": Der Balken ist bis zur Last schraffiert.")
      Case #Ship_Pen : text + Both(": The little man climbs up the ladder with the load.", ": Das Männchen klettert mit der Last die Leiter hoch.")
      Case #Ship_Gel : text + Both(": The bulb gets brighter with the load.", ": Das Lämpchen wird mit der Last heller.")
      Case #Ship_Page : text + Both(": The mug fills with the load and steams from 40 %.", ": Die Tasse füllt sich mit der Last und dampft ab 40 %.")
      Case #Ship_Sunny : text + Both(": The flower grows with the load.", ": Die Blume wächst mit der Last.")
      Case #Ship_Dino : text + Both(": The plate on the back grows with the load.", ": Die Rückenplatte wächst mit der Last.")
      Case #Ship_Rocket : text + Both(": The planet gets bigger with the load.", ": Der Planet wird mit der Last größer.")
      Case #Ship_Engineer : text + Both(": The hand shows the load, 0 to 100 %.", ": Der Zeiger zeigt die Last, 0 bis 100 %.")
      Case #Ship_Freighter, #Ship_Bunker, #Ship_Dive : text + Both(": ten lamps for 0 to 100 % load.", ": zehn Lampen für 0 bis 100 % Last.")
      Default : text + Both(": The bar shows the load.", ": Der Balken zeigt die Last.")
    EndSelect
    If i : ProcedureReturn text + Both("|Click: hide or show its line in the CPU chart.", "|Klick: seine Linie im CPU-Diagramm aus- oder einblenden.") : EndIf
    ProcedureReturn text + Both("|Click: hide or show the lines of all processors in the CPU chart.", "|Klick: die Linien aller Prozessoren im CPU-Diagramm aus- oder einblenden.")
  Next
  ProcedureReturn ""
EndProcedure

; ---------------------------------------------------------------- Diagramme, Tabelle, Reiter

Procedure.s TipChart(*c.CHART, x.f, y.f)
  Protected *d.CHARTDATA = *c\d, i, text.s, menu.s = Both("|Right click: copy, save or print it.", "|Rechtsklick: kopieren, speichern oder drucken.")
  If *c\hot >= 0 : ProcedureReturn "" : EndIf      ; dann zeigt das Diagramm selbst einen Wert
  If ShowsLegend(*c)
    For i = 0 To ArraySize(*d\s())
      If x >= *d\s(i)\x And x <= *d\s(i)\x + *d\s(i)\w And y >= *d\s(i)\y - 2 And y <= *d\s(i)\y + 12 And *d\s(i)\w > 0
        If i = 0 And *c\allToggles And *d\s(0)\color < 0 : ProcedureReturn Both("All processors together.|Click: hide or show the lines of all processors.", "Alle Prozessoren zusammen.|Klick: die Linien aller Prozessoren aus- oder einblenden.") : EndIf
        ProcedureReturn Tr(*d\s(i)\name) + Both("|Click: hide or show it.", "|Klick: aus- oder einblenden.")
      EndIf
    Next
  EndIf
  gTipSlow = 0
  Select *c
    Case @gCpu : text = Both("CPU load of the last minute, one line per logical processor, the thick or white one is all together.", "CPU-Last der letzten Minute, je logischem Prozessor eine Linie, dazu eine für alle zusammen.")
      If gSelPid >= 0 : text = Both("CPU load of the chosen process in the last minute, in percent of the whole computer.", "CPU-Last des gewählten Prozesses in der letzten Minute, in Prozent des ganzen Rechners.") : EndIf
    Case @gMem : text = Both("Memory of the last minute: in use is what sits in RAM, committed is what Windows has promised to all programs.", "Speicher der letzten Minute: Belegt ist, was im RAM liegt, zugesichert, was Windows allen Programmen versprochen hat.")
      If gSelPid >= 0 : text = Both("Memory of the chosen process in the last minute.", "Speicher des gewählten Prozesses in der letzten Minute.") : EndIf
    Case @gNet : text = Both("Network traffic of the last minute, all adapters together.", "Netzwerk der letzten Minute, alle Karten zusammen.")
      If gSelPid >= 0 : text = Both("What the chosen process has read and written in the last minute.", "Was der gewählte Prozess in der letzten Minute gelesen und geschrieben hat.") : EndIf
    Case @gDisk : text = Both("Used and free space of every drive in GB.", "Belegter und freier Platz jedes Laufwerks in GB.")
    Case @gAct : text = Both("How busy every drive was in the last minute: the share of time in which it was reading or writing.", "Wie beschäftigt jedes Laufwerk in der letzten Minute war: Anteil der Zeit, in der es gelesen oder geschrieben hat.")
      If *gLast
        ForEach *gLast\drives()
          If *gLast\drives()\active >= 0 : text + "|" + Left(*gLast\drives()\name, 2) + " " + Num(*gLast\drives()\active, 0) + Both("%", " %") + ", " + Rate(*gLast\drives()\read) + " " + Tr("read") + ", " + Rate(*gLast\drives()\write) + " " + Tr("written") : EndIf
        Next
      EndIf
    Case @gGpu : text = Both("GPU load of the last minute. As in Task Manager it is the busiest unit of the card that counts, 3D or video for example.", "GPU-Last der letzten Minute. Wie im Task-Manager zählt die am stärksten belegte Einheit der Karte, zum Beispiel 3D oder Video.")
    Default : text = Both("Current clock of every logical processor in MHz.", "Takt jedes logischen Prozessors in MHz.")
  EndSelect
  If *d\wide
    text = ReplaceString(ReplaceString(ReplaceString(text, "in der letzten Minute", "in den letzten " + Str(gSpan) + " Minuten"), "last minute", "last " + Str(gSpan) + " minutes"), "letzten Minute", "letzten " + Str(gSpan) + " Minuten")
    text + Both("|Each point is the highest value of ", "|Jeder Punkt ist der höchste Wert aus ") + Str(*d\wide) + Both(" seconds.", " Sekunden.")
  EndIf
  ProcedureReturn text + Both("|Point at a line or bar for its value.", "|Auf eine Linie oder einen Balken zeigen: der Wert dazu.") + menu
EndProcedure

Procedure.s TipColumn(column)
  Protected text.s
  Select column
    Case 0 : text = Both("Name of the program. The first row, System, is the whole computer.", "Name des Programms. Die erste Zeile, System, ist der ganze Rechner.")
    Case 1 : text = Both("Process number. Windows uses it to tell processes apart.", "Prozessnummer. Damit unterscheidet Windows die Prozesse.")
    Case 2 : text = Both("CPU load of the process in percent of the whole computer.", "CPU-Last des Prozesses in Prozent des ganzen Rechners.")
    Case 3
      If gLikeTm : text = Both("Memory only this process uses and that is really in RAM, as in Task Manager.", "Speicher, den nur dieser Prozess benutzt und der wirklich im RAM liegt, wie im Task-Manager.")
      Else : text = Both("Memory the process has committed for itself, paged out or not.", "Speicher, den der Prozess für sich belegt hat, ausgelagert oder nicht.") : EndIf
    Case 4 : text = Both("Working set: what the process currently has in RAM, shared parts included.", "Arbeitssatz: was der Prozess gerade im RAM hat, auch mit anderen geteilte Teile.")
    Case 5 : text = Both("Number of threads of the process.", "Anzahl der Threads des Prozesses.")
    Case 6 : text = Both("Open handles of the process: files, registry keys and the like.", "Offene Handles des Prozesses: Dateien, Registrierungsschlüssel und Ähnliches.")
    Case 7 : text = Both("What the process reads per second, from files, network and devices.", "Was der Prozess je Sekunde liest, aus Dateien, Netzwerk und Geräten.")
    Default : text = Both("What the process writes per second, to files, network and devices.", "Was der Prozess je Sekunde schreibt, in Dateien, Netzwerk und Geräte.")
  EndSelect
  ProcedureReturn ColumnName(column) + "|" + text + Both("|Click or Ctrl+", "|Klick oder Strg+") + Str(column + 1) + Both(": sort by it, once more: reverse the order.", ": danach sortieren, noch einmal: umgekehrt.")
EndProcedure

Procedure.s TipTable(x.f, y.f)
  Protected i, left.f = 1, row, path.s, width.f = AUI::CustomWidth(gTable)
  If gTableScroll\content > gTableScroll\view And x >= width - 1 - #Bar : ProcedureReturn Both("Drag to scroll, the mouse wheel works too.", "Ziehen zum Blättern, das Mausrad geht auch.") : EndIf
  If ColumnEdge(x, y) : ProcedureReturn Both("Drag: change the width of the column.|The menu (right click) resets it.", "Ziehen: Breite der Spalte ändern.|Das Menü (Rechtsklick) setzt sie zurück.") : EndIf
  If y < 1 + #Head
    For i = 0 To #Columns - 1
      If x >= left And x < left + gCol(i) : ProcedureReturn TipColumn(i) : EndIf
      left + gCol(i)
    Next
    ProcedureReturn ""
  EndIf
  row = TableRowAt(x, y, width) : If row < 0 Or row >= gRowCount : ProcedureReturn "" : EndIf
  gTipSlow = 1
  If gRows(row)\pid < 0 : ProcedureReturn Both("The whole computer.|Click: the charts show the whole computer again.", "Der ganze Rechner.|Klick: Die Diagramme zeigen wieder den ganzen Rechner.") : EndIf
  path = Sysmon_Path(gRows(row)\pid, gRows(row)\name) : If path : path = "|" + path : EndIf
  ProcedureReturn gRows(row)\name + ", PID " + Str(gRows(row)\pid) + path + Both("|Click: the charts show only this process.|Right click: open its folder, copy name or PID, end it.", "|Klick: Die Diagramme zeigen nur diesen Prozess.|Rechtsklick: Ordner öffnen, Name oder PID kopieren, beenden.")
EndProcedure

; eine Zeile im Reiter CPU, in der Reihenfolge von ShowCpuTab()
Procedure.s TipInfo(y.f)
  Protected i = -1
  y - 1 + gInfoScroll\pos
  ForEach gInfoRows() : If y >= gInfoRows()\top And y < gInfoRows()\top + gInfoRows()\height : i = ListIndex(gInfoRows()) : Break : EndIf : Next
  Select i
    Case -1 : ProcedureReturn Both("What Windows and the CPU itself say about it. Right click: copy or save as a picture.", "Was Windows und der Prozessor selbst über ihn sagen. Rechtsklick: als Bild kopieren oder speichern.")
    Case 0 : ProcedureReturn Both("Name the CPU gives itself.", "Name, den der Prozessor selbst angibt.")
    Case 1 : ProcedureReturn Both("Manufacturer of the CPU.", "Hersteller des Prozessors.")
    Case 2 : ProcedureReturn Both("Numbers with which the manufacturer identifies the type and revision of the CPU.", "Nummern, mit denen der Hersteller Bauart und Ausgabe des Prozessors kennzeichnet.")
    Case 3 : ProcedureReturn Both("Version of the microcode. BIOS and Windows use it to correct errors of the CPU.", "Version des Microcodes. Damit beheben BIOS und Windows Fehler des Prozessors.")
    Case 4 : ProcedureReturn Both("Number of CPUs, of their real cores and of logical processors.", "Anzahl der Prozessoren, ihrer echten Kerne und der logischen Prozessoren.")
    Case 5 : ProcedureReturn Both("Clock the manufacturer guarantees under continuous load.", "Takt, den der Hersteller bei Dauerlast zusagt.")
    Case 6 : ProcedureReturn TipGhz()
    Case 7 : ProcedureReturn Both("Current clock divided by a bus clock of 100 MHz.", "Takt jetzt, geteilt durch 100 MHz Bustakt.")
    Case 8 : ProcedureReturn Both("Current load, divided into programs and Windows itself.", "Last jetzt, aufgeteilt in Programme und Windows selbst.")
    Case 9 : ProcedureReturn Both("What the firmware reports to Windows. It is not the temperature of the cores.", "Was die Firmware an Windows meldet. Es ist nicht die Temperatur der Kerne.")
    Case 10 : ProcedureReturn Both("Instruction set extensions this CPU knows.", "Befehlssätze, die dieser Prozessor kennt.")
  EndSelect
  ProcedureReturn Both("Cache: fast memory in the CPU. Number, size, associativity and length of a line.", "Cache: schneller Zwischenspeicher im Prozessor. Anzahl, Größe, Wege und Länge einer Zeile.")
EndProcedure

Procedure.s TipTab(index)
  Select index
    Case 0 : ProcedureReturn Both("Used and free space of every drive.", "Belegter und freier Platz jedes Laufwerks.")
    Case 1 : ProcedureReturn Both("All about the CPU: model, cores, clock, load, temperature and caches.", "Alles über den Prozessor: Modell, Kerne, Takt, Last, Temperatur und Caches.")
    Case 3 : ProcedureReturn Both("How busy every drive is, and what it reads and writes.", "Wie beschäftigt jedes Laufwerk ist und was es liest und schreibt.")
    Case 4 : ProcedureReturn Both("Load of every graphics card.", "Last jeder Grafikkarte.")
  EndSelect
  ProcedureReturn Both("Current clock of every logical processor as bars.", "Takt jedes logischen Prozessors als Balken.")
EndProcedure

; die Reihe "Jetzt" und die Instrumente der Steampunk-Designs
Procedure.s TipNow(index)
  Select index
    Case 0 : ProcedureReturn TipCpu()
    Case 1 : ProcedureReturn Both("Physical memory in use, below it the installed and the free one.", "Belegter Arbeitsspeicher, darunter der eingebaute und der freie.")
    Case 2 : ProcedureReturn Both("Network, all adapters together: ↓ received and ↑ sent per second, below it the total since Windows was started.", "Netzwerk, alle Karten zusammen: ↓ empfangen und ↑ gesendet je Sekunde, darunter die Summe seit dem Start von Windows.")
    Case 3 : ProcedureReturn TipProcs() + Both("|Below it all threads and handles.", "|Darunter alle Threads und Handles.")
    Case 5 : ProcedureReturn Both("Load of the graphics card, with more than one that of the busiest.|Its history is in the tab GPU below.", "Last der Grafikkarte, bei mehreren die der am stärksten belegten.|Den Verlauf zeigt unten der Reiter GPU.")
  EndSelect
  ProcedureReturn TipUp()
EndProcedure

; ---------------------------------------------------------------- was liegt unter der Maus

; liegt x, y in diesem Control? Dann steht in gPlace() seine Lage
Procedure TipIn(control, x, y)
  If control = 0 Or FindMapElement(gPlace(), Str(control)) = 0 : ProcedureReturn #False : EndIf
  ProcedureReturn Bool(gPlace()\hidden = 0 And x >= gPlace()\x And y >= gPlace()\y And x < gPlace()\x + gPlace()\w And y < gPlace()\y + gPlace()\h)
EndProcedure

Procedure.s TipAt(x, y)
  Protected i, tx.f, ty.f, text.s
  gTipSlow = 0
  If gDialog
    If TipIn(gYes, x, y) : ProcedureReturn Both("Ends the process and every process it started.|What is not saved in them is lost.", "Beendet den Prozess und alle Prozesse, die er gestartet hat.|Was darin nicht gespeichert ist, geht verloren.") : EndIf
    If TipIn(gNo, x, y) : ProcedureReturn Both("Does nothing. Escape works too.", "Lässt alles, wie es ist. Escape geht auch.") : EndIf
    ProcedureReturn ""
  EndIf
  If TipIn(gFind, x, y) Or TipIn(gFindLabel, x, y) : ProcedureReturn Both("Part of a name or a process number: the table then shows only what matches.|Escape closes the search.", "Teil eines Namens oder eine Prozessnummer: Die Tabelle zeigt dann nur noch, was passt.|Escape schließt die Suche.") : EndIf
  If TipIn(gTheme, x, y) Or TipIn(gThemeLabel, x, y) : ProcedureReturn Both("Choose another look for the window. The left and right arrow keys show the previous and next one.|Simple designs need the least memory and CPU, the elaborate ones have their own instruments and animations.", "Ein anderes Aussehen wählen. Die Pfeiltasten links und rechts zeigen das vorige und das nächste.|Einfache Designs brauchen am wenigsten Speicher und Rechenleistung, die aufwendigen haben eigene Instrumente und Animationen.") : EndIf
  If TipIn(gKill, x, y)
    If AUI::CustomState(gKill) & AUI::#State_Disabled : ProcedureReturn Both("Pick a process in the table first. Windows itself cannot be ended here.", "Zuerst einen Prozess in der Tabelle wählen. Windows selbst lässt sich hier nicht beenden.") : EndIf
    ProcedureReturn Both("Ends the chosen process and every process it started. You are asked first.", "Beendet den gewählten Prozess und alle, die er gestartet hat. Vorher wird gefragt.")
  EndIf
  If TipIn(gHudSwitch, x, y)
    Select Int((x - gPlace()\x) * 3 / gPlace()\w)
      Case 0 : ProcedureReturn Both("Centre of the display: core radar, system checks and the tabs.", "Mitte des Displays: Kernradar, Systemprüfung und die Reiter.")
      Case 1 : ProcedureReturn Both("Centre of the display: the charts for CPU, memory and network.", "Mitte des Displays: die Diagramme für CPU, Speicher und Netzwerk.")
    EndSelect
    ProcedureReturn Both("Centre of the display: the large process table with all columns.", "Mitte des Displays: die große Prozesstabelle mit allen Spalten.")
  EndIf
  If TipIn(gTable, x, y) : ProcedureReturn TipTable(x - gPlace()\x, y - gPlace()\y) : EndIf
  If TipIn(gCores, x, y) And th\ship : text = TipCore(x - gPlace()\x, y - gPlace()\y) : If text : ProcedureReturn text : EndIf : EndIf      ; dazwischen kann ein anderes Teil liegen
  If TipIn(gInfo, x, y) : ProcedureReturn TipInfo(y - gPlace()\y) : EndIf
  If TipIn(gDisk\handle, x, y) : ProcedureReturn TipChart(@gDisk, x - gPlace()\x, y - gPlace()\y) : EndIf
  If TipIn(gAct\handle, x, y) : ProcedureReturn TipChart(@gAct, x - gPlace()\x, y - gPlace()\y) : EndIf
  If TipIn(gGpu\handle, x, y) : ProcedureReturn TipChart(@gGpu, x - gPlace()\x, y - gPlace()\y) : EndIf
  If TipIn(gClocks\handle, x, y) : ProcedureReturn TipChart(@gClocks, x - gPlace()\x, y - gPlace()\y) : EndIf
  If TipIn(gCpu\handle, x, y) : ProcedureReturn TipChart(@gCpu, x - gPlace()\x, y - gPlace()\y) : EndIf
  If TipIn(gMem\handle, x, y) : ProcedureReturn TipChart(@gMem, x - gPlace()\x, y - gPlace()\y) : EndIf
  If TipIn(gNet\handle, x, y) : ProcedureReturn TipChart(@gNet, x - gPlace()\x, y - gPlace()\y) : EndIf
  If TipIn(gPanel, x, y)
    tx = x - gPlace()\x : ty = y - gPlace()\y
    For i = 0 To gTabs - 1 : If ty < th\tab + 2 And tx >= gTabX(i) And tx < gTabX(i + 1) - 2 : ProcedureReturn TipTab(i) : EndIf : Next
    ProcedureReturn ""
  EndIf
  If TipIn(gPick, x, y) : ProcedureReturn Both("What the charts show: the whole computer or the process picked in the table.", "Was die Diagramme zeigen: den ganzen Rechner oder den Prozess, der in der Tabelle gewählt ist.") : EndIf
  If TipIn(gStatus, x, y) : ProcedureReturn Both("What SysMonPB is doing.|Double click on a free spot or F11: full screen. Right click: menu. F5: start the charts again.", "Was SysMonPB gerade macht.|Doppelklick auf eine freie Stelle oder F11: Vollbild. Rechtsklick: Menü. F5: Diagramme neu beginnen.") : EndIf
  If TipIn(gBar, x, y)
    If x > gPlace()\x + gPlace()\w - 150 : ProcedureReturn TipClock() : EndIf
    If gSelPid >= 0 : ProcedureReturn Both("The process the charts show.|The row System in the table brings back the whole computer.", "Der Prozess, den die Diagramme zeigen.|Die Zeile System in der Tabelle holt den ganzen Rechner zurück.") : EndIf
    If th\ship : ProcedureReturn Both("State of the computer, its name, Windows and the number of logical processors.", "Zustand des Rechners, sein Name, Windows und die Anzahl der logischen Prozessoren.") : EndIf
    ProcedureReturn Both("Name of the computer, Windows and the number of logical processors.", "Name des Rechners, Windows und die Anzahl der logischen Prozessoren.")
  EndIf
  If th\steam
    For i = 0 To 2 : If TipIn(gDial(i)\handle, x, y) : If i = 2 : ProcedureReturn TipNow(2) + Both("|Two hands on a logarithmic scale.", "|Zwei Zeiger auf einer logarithmischen Skala.") : EndIf : ProcedureReturn TipNow(i) : EndIf : Next
    For i = 0 To 1 : If TipIn(gNixie(i)\handle, x, y) : ProcedureReturn TipNow(3 + i) + Both("|Shown by nixie tubes.", "|Angezeigt von Nixie-Röhren.") : EndIf : Next
  EndIf
  For i = 0 To 5                          ; Beschriftung, Wert, Balken und Zeile darunter gehören zusammen
    If TipIn(gNow(i)\caption, x, y) Or TipIn(gNow(i)\value, x, y) Or TipIn(gNow(i)\bar, x, y) Or TipIn(gNow(i)\note, x, y) : ProcedureReturn TipNow(i) : EndIf
  Next
  If th\steam
    For i = 0 To #GearMax - 1 : If gGear(i)\used And TipIn(gGear(i)\handle, x, y) : ProcedureReturn Both("The gears turn faster with the CPU load.", "Die Zahnräder drehen sich mit der CPU-Last schneller.") : EndIf : Next
  EndIf
  If th\ship
    For i = gPartCount - 1 To 0 Step -1
      If TipIn(gPart(i)\handle, x, y)
        text = TipPart(gPart(i)\kind, gPart(i)\arg, x - gPlace()\x, y - gPlace()\y, gPlace()\w, gPlace()\h)
        If text : ProcedureReturn text : EndIf
      EndIf
    Next
  EndIf
  ProcedureReturn ""
EndProcedure

; ---------------------------------------------------------------- wann er kommt und geht

; bei Klick, Taste, Mausrad, und wenn die Maus das Fenster verlässt
Procedure TipHide()
  KillTimer_(AUI::ViewWindow(gView), #Timer_Tip)
  If gMenuOpen = 0 : HintHide() : gHintGone = 0 : EndIf
EndProcedure

Procedure TipMove(x, y)
  Protected wait = #TipDelay
  If x = gTipX And y = gTipY : ProcedureReturn : EndIf      ; die Meldung kommt auch, wenn unter der Maus nur ein Fenster auftaucht
  gTipX = x : gTipY = y : gTipAt = ElapsedMilliseconds()
  If gMenuOpen : ProcedureReturn : EndIf
  If gHintShown
    If ReplaceString(TipAt(x / gScale, y / gScale), "|", #CRLF$) = gHintText : ProcedureReturn : EndIf
    HintHide()
  EndIf
  If gHintGone And gTipAt - gHintGone < 500 : wait = #TipNext : EndIf
  SetTimer_(AUI::ViewWindow(gView), #Timer_Tip, wait, 0)
EndProcedure

; Ist der Tooltip da, sieht der Timer nach, ob die Maus noch über dem Fenster steht: Alt+Tab meldet sich nicht
Procedure TipTimer()
  Protected view = AUI::ViewWindow(gView), mouse.POINT, text.s, rest
  KillTimer_(view, #Timer_Tip)
  GetCursorPos_(@mouse)
  If gMenuOpen Or gTipX < 0 : ProcedureReturn : EndIf
  If WindowFromPoint_(PeekQ(@mouse)) <> view Or GetAsyncKeyState_(#VK_LBUTTON) & $8000 Or GetAsyncKeyState_(#VK_RBUTTON) & $8000 : HintHide() : ProcedureReturn : EndIf
  If gHintShown = 0
    text = TipAt(gTipX / gScale, gTipY / gScale) : If text = "" : ProcedureReturn : EndIf
    rest = #TipSlow - (ElapsedMilliseconds() - gTipAt)
    If gTipSlow And rest > 0 : SetTimer_(view, #Timer_Tip, rest, 0) : ProcedureReturn : EndIf
    HintShow(text, mouse\x, mouse\y + 22 * gScale, mouse\x, mouse\y - 6 * gScale)
  EndIf
  SetTimer_(view, #Timer_Tip, 700, 0)
EndProcedure

; ---------------------------------------------------------------- Menüs

; die Einträge von oben nach unten, "-" ist ein Trennstrich, ">" davor öffnet ein Untermenü
Procedure.s MenuCodes(menu)
  Protected i, text.s, common.s = "refresh,print,csv,-,find,reset,-,liketm,>span,>alerts,ontop,tray,>language,>zoom,admin"
  Select menu
    Case gThemeMenu
      For i = 0 To #FirstSteam - 1 : text + "t" + Str(i) + "," : Next : text + "-"
      For i = 0 To #Groups - 1 : text + ",>g" + Str(i) : Next
      ProcedureReturn text
    Case gRowMenu : ProcedureReturn "open,copyname,copypid,-,endtree,-," + common
    Case gPanelMenu : ProcedureReturn "copyimage,saveimage,-," + common
  EndSelect
  ProcedureReturn common
EndProcedure

; das erste Design einer Gruppe
Procedure GroupFirst(group)
  ProcedureReturn Val(StringField("10,13,17,20,23,26,29,33,37,40", group + 1, ","))
EndProcedure

Procedure.s SubCodes(parent.s)
  Protected i, text.s
  If parent = ">language" : ProcedureReturn "english,german" : EndIf
  If parent = ">span" : ProcedureReturn "s1,s5,s15,s60" : EndIf
  If parent = ">alerts" : ProcedureReturn "alertcpu,alertmem,alertdrive" : EndIf
  If parent = ">zoom"
    text = "zoomin,zoomout,-"
    For i = 1 To CountString(#ZoomSteps, ",") + 1 : text + ",z" + StringField(#ZoomSteps, i, ",") : Next
    ProcedureReturn text
  EndIf
  If Left(parent, 2) <> ">g" : ProcedureReturn "" : EndIf
  For i = GroupFirst(Val(Mid(parent, 3))) To GroupFirst(Val(Mid(parent, 3)) + 1) - 1 : text + ",t" + Str(i) : Next
  ProcedureReturn Mid(text, 2)
EndProcedure

Procedure MenuTall(codes.s)
  Protected i, h = 2 * #MenuEdge
  For i = 1 To CountString(codes, ",") + 1 : If StringField(codes, i, ",") = "-" : h + #MenuLine : Else : h + #MenuRow : EndIf : Next
  ProcedureReturn h
EndProcedure

; y = Abstand vom oberen Rand des Menüs
Procedure.s MenuCodeAt(codes.s, y.f)
  Protected i, top.f = #MenuEdge, h, code.s
  For i = 1 To CountString(codes, ",") + 1
    code = StringField(codes, i, ",") : h = #MenuRow : If code = "-" : h = #MenuLine : EndIf
    If y >= top And y < top + h : If code = "-" : code = "" : EndIf : ProcedureReturn code : EndIf
    top + h
  Next
  ProcedureReturn ""
EndProcedure

Procedure.s TipTheme(index)
  Select index
    Case 0 : ProcedureReturn Both("Light or dark, as set in Windows.", "Hell oder dunkel, wie in Windows eingestellt.")
    Case 1 : ProcedureReturn Both("Dark grey with blue. Needs very little memory and CPU.", "Dunkelgrau mit Blau. Braucht sehr wenig Speicher und Rechenleistung.")
    Case 2 : ProcedureReturn Both("White with blue.", "Weiß mit Blau.")
    Case 3 : ProcedureReturn Both("Dark blue with violet.", "Dunkelblau mit Violett.")
    Case 4 : ProcedureReturn Both("Green on black like an old terminal.", "Grün auf Schwarz wie ein altes Terminal.")
    Case 5 : ProcedureReturn Both("Dark sea blue with turquoise.", "Dunkles Meerblau mit Türkis.")
    Case 6 : ProcedureReturn Both("Dark with rose.", "Dunkel mit Rosa.")
    Case 7 : ProcedureReturn Both("Black, white and yellow, easiest to read.", "Schwarz, Weiß und Gelb, am besten lesbar.")
    Case 8 : ProcedureReturn Both("Cream like paper, with brick red.", "Cremefarben wie Papier, mit Ziegelrot.")
    Case 9 : ProcedureReturn Both("Light with forest green.", "Hell mit Waldgrün.")
    Case 10 : ProcedureReturn Both("Brass instruments, nixie tubes and gears in a row above the charts.", "Messinginstrumente, Nixie-Röhren und Zahnräder in einer Reihe über den Diagrammen.")
    Case 11 : ProcedureReturn Both("Pipes, boiler and gears run through the whole window.", "Rohre, Kessel und Zahnräder ziehen sich durch das ganze Fenster.")
    Case 12 : ProcedureReturn Both("One big gauge in the centre, everything else around it.", "Ein großes Hauptinstrument in der Mitte, alles andere darum herum.")
    Case 13 : ProcedureReturn Both("Neon hologram with a slowly turning spaceship. Escape closes the program here.", "Neon-Hologramm mit einem Raumschiff, das sich langsam dreht. Escape beendet hier das Programm.")
    Case 14 : ProcedureReturn Both("Bridge with coloured blocks and a reactor for the CPU.", "Brücke mit Farbblöcken und einem Reaktor für die CPU.")
    Case 15 : ProcedureReturn Both("Worn freighter with radar, lamps and segment displays.", "Abgenutzter Frachter mit Radar, Lampen und Segmentanzeigen.")
    Case 16 : ProcedureReturn Both("Flight display with two round instruments. The centre can be switched.", "Flugdisplay mit zwei Rundinstrumenten. Die Mitte lässt sich umschalten.")
    Case 17 : ProcedureReturn Both("Safety laboratory: petri dish with one culture per core, four glass tanks.", "Sicherheitslabor: Petrischale mit einer Kultur je Kern, dazu vier Glastanks.")
    Case 18 : ProcedureReturn Both("Bunker with alarm level, pressure gauges and a barrel per drive.", "Bunker mit Alarmstufe, Druckmessern und einem Fass je Laufwerk.")
    Case 19 : ProcedureReturn Both("Bright scanner with a turning virus and a DNA strand for memory.", "Heller Scanner mit einem Virus, das sich dreht, und einem DNA-Strang für den Speicher.")
    Case 20 : ProcedureReturn Both("Control room in red light: periscope, depth gauge, engine telegraph and ballast tanks.", "Zentrale im Rotlicht: Sehrohr, Tiefenmesser, Maschinentelegraf und Ballasttanks.")
    Case 21 : ProcedureReturn Both("Sonar room: waterfall of all cores and the busiest processes as contacts.", "Sonarraum: Wasserfall aller Kerne und die größten Verbraucher als Kontakte.")
    Case 22 : ProcedureReturn Both("Deep sea capsule: the submarine dives with the CPU load, every core is a fish.", "Tauchkapsel: Das U-Boot taucht mit der CPU-Last, jeder Kern ist ein Fisch.")
    Case 23 : ProcedureReturn Both("Glass cockpit of an airliner: horizon, route and engine screen.", "Glascockpit eines Verkehrsflugzeugs: Horizont, Route und Triebwerksanzeige.")
    Case 24 : ProcedureReturn Both("Military transport: view over the landscape with a green head-up display.", "Militärtransporter: Blick über die Landschaft mit grünem Head-up-Display.")
    Case 25 : ProcedureReturn Both("Panel of a flight engineer: one round gauge per core, warning lights and counters.", "Pult eines Bordingenieurs: je Kern ein Rundinstrument, dazu Warntafel und Zählwerke.")
    Case 26 : ProcedureReturn Both("Mixing console: a channel with fader and level per core, two VU meters.", "Mischpult: je Kern ein Kanalzug mit Regler und Pegel, dazu zwei VU-Meter.")
    Case 27 : ProcedureReturn Both("Modular synthesizer: oscilloscope, knobs, patch cables and a sequencer made of the cores.", "Modularsynthesizer: Oszilloskop, Drehknöpfe, Kabel und ein Sequenzer aus den Kernen.")
    Case 29 : ProcedureReturn Both("White lines on blue paper: gear wheel, hydraulic cylinder and one piston per core.", "Weiße Linien auf blauem Papier: Zahnrad, Hydraulikzylinder und ein Kolben je Kern.")
    Case 30 : ProcedureReturn Both("Section through a house, next to it the floor plan with the charts as rooms.", "Schnitt durch ein Haus, daneben der Grundriss mit den Diagrammen als Zimmern.")
    Case 31 : ProcedureReturn Both("Circuit board: the pins of a big chip are the cores, traces lead to everything else.", "Platine: Die Anschlüsse eines großen Chips sind die Kerne, Leiterbahnen führen zu allem anderen.")
    Case 32 : ProcedureReturn Both("Technical data sheet: dimensioned dashboard with ring gauges, live notes and one signal trace per core.", "Technisches Datenblatt: bemaßtes Dashboard mit Ringanzeigen, laufenden Anmerkungen und einer Signalbahn je Kern.")
    Case 33 : ProcedureReturn Both("Spiral pad with a speedometer, a bucket and hatched bars in pencil.", "Spiralblock mit Tacho, Eimer und schraffierten Balken in Bleistift.")
    Case 34 : ProcedureReturn Both("Open exercise book: sticky notes, paper planes and one little man on a ladder per core.", "Aufgeschlagenes Heft: Klebezettel, Papierflieger und je Kern ein Männchen auf der Leiter.")
    Case 35 : ProcedureReturn Both("Mind map in neon colours on a black page, with one light bulb per core.", "Mindmap in Neonfarben auf schwarzer Seite, mit einem Lämpchen je Kern.")
    Case 36 : ProcedureReturn Both("Torn page with a sketched window in black pen: hatched rings, a to-do list and one mug of coffee per core.", "Abgerissenes Blatt mit einem Fenster in schwarzem Stift: schraffierte Ringe, eine Merkliste und je Kern eine Tasse Kaffee.")
    Case 37 : ProcedureReturn Both("Sun, rain cloud and rainbow, below them a meadow with one flower per core.", "Sonne, Regenwolke und Regenbogen, darunter eine Wiese mit einer Blume je Kern.")
    Case 38 : ProcedureReturn Both("A dinosaur with one plate on its back per core, a volcano and eggs.", "Ein Dino mit einer Rückenplatte je Kern, dazu ein Vulkan und Eier.")
    Case 39 : ProcedureReturn Both("The rocket climbs with the CPU load, every core is a planet.", "Die Rakete steigt mit der CPU-Last, jeder Kern ist ein Planet.")
    Case 28 : ProcedureReturn Both("Studio software: every core is a track with its wave, plus a spectrum.", "Studio-Software: Jeder Kern ist eine Spur mit seiner Welle, dazu ein Spektrum.")
  EndSelect
  ProcedureReturn ""
EndProcedure

Procedure.s TipMenu(code.s)
  If Left(code, 1) = "t" And Val(Mid(code, 2)) + Bool(Mid(code, 2) = "0") : ProcedureReturn TipTheme(Val(Mid(code, 2))) : EndIf
  If Left(code, 1) = "z" And Val(Mid(code, 2))
    If ZoomFits(Val(Mid(code, 2))) = 0 : ProcedureReturn Both("Too large for this screen: Not everything would fit into the window.", "Zu groß für diesen Bildschirm: Es würde nicht mehr alles ins Fenster passen.") : EndIf
    If Val(Mid(code, 2)) = 100 : ProcedureReturn Both("The normal size, as scaled in Windows. Shortcut: Ctrl+0.", "Die normale Größe, wie in Windows skaliert. Tasten: Strg+0.") : EndIf
    ProcedureReturn Both("Shows everything at ", "Zeigt alles in ") + Mid(code, 2) + Both(" % of the normal size.", " % der normalen Größe.")
  EndIf
  Select code
    Case ">zoom" : ProcedureReturn Both("Makes text, charts and instruments larger or smaller, in addition to the scaling of Windows.|Also with Ctrl and the mouse wheel.", "Macht Schrift, Diagramme und Instrumente größer oder kleiner, zusätzlich zur Skalierung von Windows.|Geht auch mit Strg und dem Mausrad.")
    Case "zoomin" : ProcedureReturn Both("One step larger. Shortcut: Ctrl and plus.", "Eine Stufe größer. Tasten: Strg und Plus.")
    Case "zoomout" : ProcedureReturn Both("One step smaller. Shortcut: Ctrl and minus.", "Eine Stufe kleiner. Tasten: Strg und Minus.")
    Case ">g0" : ProcedureReturn Both("Three designs with brass, nixie tubes and gears.", "Drei Designs mit Messing, Nixie-Röhren und Zahnrädern.")
    Case ">g1" : ProcedureReturn Both("Four designs as the cockpit or bridge of a spaceship.", "Vier Designs als Cockpit oder Brücke eines Raumschiffs.")
    Case ">g2" : ProcedureReturn Both("Three designs around biological and chemical hazards.", "Drei Designs rund um biologische und chemische Gefahren.")
    Case ">g3" : ProcedureReturn Both("Three designs under water: control room, sonar, deep sea.", "Drei Designs unter Wasser: Zentrale, Sonar, Tiefsee.")
    Case ">g4" : ProcedureReturn Both("Three designs after large civil and military aircraft.", "Drei Designs nach großen Zivil- und Militärflugzeugen.")
    Case ">g6" : ProcedureReturn Both("Four technical drawings: machine, house, circuit, data sheet.", "Vier technische Zeichnungen: Maschine, Haus, Schaltung, Datenblatt.")
    Case ">g7" : ProcedureReturn Both("Four designs drawn by hand on a squared notepad.", "Vier Designs, von Hand auf einen karierten Block gezeichnet.")
    Case ">g8" : ProcedureReturn Both("Three designs painted by a child with wax crayons.", "Drei Designs, von einem Kind mit Wachsmalstiften gemalt.")
    Case ">g5" : ProcedureReturn Both("Three designs from sound engineering and music production.", "Drei Designs aus Tontechnik und Musikproduktion.")
    Case "open" : ProcedureReturn Both("Opens the folder of the program in Explorer.", "Öffnet den Ordner des Programms im Explorer.")
    Case "copyname" : ProcedureReturn Both("Copies the name of the process to the clipboard.", "Kopiert den Namen des Prozesses in die Zwischenablage.")
    Case "copypid" : ProcedureReturn Both("Copies the process number to the clipboard.", "Kopiert die Prozessnummer in die Zwischenablage.")
    Case "endtree" : ProcedureReturn Both("Ends the process and every process it started. You are asked first.", "Beendet den Prozess und alle, die er gestartet hat. Vorher wird gefragt.")
    Case "refresh" : ProcedureReturn Both("Clears the charts and takes a new reading at once.", "Leert die Diagramme und misst sofort neu.")
    Case "print" : ProcedureReturn Both("Prints the charts, the CPU data and the process table. You choose the printer first.", "Druckt die Diagramme, die Prozessordaten und die Prozesstabelle. Vorher wählt man den Drucker.")
    Case "csv" : ProcedureReturn Both("Saves the readings of up to the last hour as a table for Excel, one row per second.|If the charts show a process, its values are included.", "Speichert die Messwerte von höchstens der letzten Stunde als Tabelle für Excel, eine Zeile je Sekunde.|Zeigen die Diagramme einen Prozess, sind seine Werte dabei.")
    Case ">span" : ProcedureReturn Both("How far back the charts go. The readings of the last hour are always kept, whatever is chosen here.", "Wie weit die Diagramme zurückreichen. Die Werte der letzten Stunde bleiben immer erhalten, egal was hier gewählt ist.")
    Case "s1" : ProcedureReturn Both("The last 60 readings, one per second.", "Die letzten 60 Messwerte, einer je Sekunde.")
    Case "s5", "s15", "s60" : ProcedureReturn Both("Each point is the highest value of ", "Jeder Punkt ist der höchste Wert aus ") + StringField("2,5,20", 1 + Bool(code = "s15") + 2 * Bool(code = "s60"), ",") + Both(" seconds. Short peaks stay visible that way, pointing at one shows when it was.", " Sekunden. So bleiben kurze Spitzen sichtbar, und zeigt man auf eine, steht dort ihre Uhrzeit.")
    Case ">alerts" : ProcedureReturn Both("When SysMonPB reports something by itself, next to the clock and in the line at the top. While the window is minimized, the icon next to the clock flashes too.|The limits are in SysMonPB.ini.", "Wann sich SysMonPB von selbst meldet, neben der Uhr und in der Zeile oben. Solange das Fenster minimiert ist, blinkt auch das Symbol neben der Uhr.|Die Grenzwerte stehen in SysMonPB.ini.")
    Case "alertcpu" : ProcedureReturn Both("Reports lasting load, not every short peak, and names the process that uses the most.", "Meldet anhaltende Last, nicht jede kurze Spitze, und nennt den Prozess, der am meisten braucht.")
    Case "alertmem" : ProcedureReturn Both("Reports when the physical memory is almost full.", "Meldet, wenn der Arbeitsspeicher fast voll ist.")
    Case "alertdrive" : ProcedureReturn Both("Reports once per drive when there is little space left. Only built-in drives count.", "Meldet sich einmal je Laufwerk, wenn der Platz knapp wird. Es zählen nur eingebaute Laufwerke.")
    Case "find" : ProcedureReturn Both("Opens a field above the table for a name or a process number.", "Öffnet über der Tabelle ein Feld für einen Namen oder eine Prozessnummer.")
    Case "reset" : ProcedureReturn Both("Gives all columns of the table their usual width again.", "Gibt allen Spalten der Tabelle wieder die übliche Breite.")
    Case "liketm" : ProcedureReturn Tr("On: CPU and memory are counted the way Task Manager does it.|CPU: takes the clock speed into account, turbo raises the value.|Memory: private working set, only what really is in RAM.||Off: CPU is the share of time the processor is busy.|Memory is everything a process has committed for itself, paged out or not.||Switching restarts the charts.")
    Case "ontop" : ProcedureReturn Both("Keeps the window in front of all others.", "Hält das Fenster vor allen anderen.")
    Case "tray" : ProcedureReturn Both("Shows the CPU load as a number next to the clock.|Minimized, SysMonPB disappears from the taskbar and keeps running there. A click on the icon brings it back.", "Zeigt die CPU-Last als Zahl neben der Uhr.|Minimiert verschwindet SysMonPB aus der Taskleiste und läuft dort weiter. Ein Klick auf das Symbol holt es zurück.")
    Case ">language" : ProcedureReturn Both("Language of the window: English or German.", "Sprache des Fensters: Englisch oder Deutsch.")
    Case "english" : ProcedureReturn Both("Shows everything in English.", "Zeigt alles auf Englisch.")
    Case "german" : ProcedureReturn Both("Shows everything in German.", "Zeigt alles auf Deutsch.")
    Case "admin"
      If IsUserAnAdmin_() : ProcedureReturn Both("SysMonPB already has administrator rights.", "SysMonPB hat bereits Administratorrechte.") : EndIf
      ProcedureReturn Both("Starts SysMonPB again with administrator rights. It then sees more of the processes of other users and can end them.", "Startet SysMonPB neu mit Administratorrechten. Dann sieht es mehr von den Prozessen anderer Benutzer und kann sie beenden.")
    Case "copyimage" : ProcedureReturn Both("Copies this area to the clipboard as a picture.", "Kopiert diesen Bereich als Bild in die Zwischenablage.")
    Case "saveimage" : ProcedureReturn Both("Saves this area as a PNG picture.", "Speichert diesen Bereich als PNG-Bild.")
  EndSelect
  ProcedureReturn ""
EndProcedure

; Escape schließt die Suche, im Hologramm-Cockpit sonst das Programm. Solange ein Menü offen ist, gehört die Taste dem Menü
Procedure EscapeKey()
  Protected want = Bool(gFinding Or (th\ship = #Ship_Holo And gMenuOpen = 0))
  If want = gEscape : ProcedureReturn : EndIf
  gEscape = want
  If want : AddKeyboardShortcut(#Win, #PB_Shortcut_Escape, #Key_Escape) : Else : RemoveKeyboardShortcut(#Win, #PB_Shortcut_Escape) : EndIf
EndProcedure

; AsmUI meldet nicht, welcher Eintrag unter der Maus liegt. Solange ein Menü offen ist, sieht deshalb alle 100 ms ein Timer nach
Procedure HintCheck()
  Protected popup, open, over, mouse.POINT, r.RECT, root.RECT, code.s, parent.s, codes.s
  GetCursorPos_(@mouse) : over = WindowFromPoint_(PeekQ(@mouse))
  Repeat
    popup = FindWindowEx_(0, popup, "AsmUI_Popup", 0)
    If popup And IsWindowVisible_(popup) And GetWindow_(popup, #GW_OWNER) = WindowID(#Win)
      open = #True : If gRootPopup = 0 : gRootPopup = popup : EndIf      ; zuerst ist nur das Menü selbst da
      If popup = over
        GetWindowRect_(popup, @r) : codes = MenuCodes(gOpenMenu)
        If popup <> gRootPopup            ; ein Untermenü steht neben seinem Eintrag; ist es verschoben, zählt der letzte unter der Maus
          GetWindowRect_(gRootPopup, @root)
          parent = MenuCodeAt(codes, (r\top - root\top) / gScale + #MenuRow / 2)
          If Left(parent, 1) <> ">" Or Abs(MenuTall(SubCodes(parent)) * gScale - r\bottom + r\top) > 6 : parent = gTipParent : EndIf
          codes = SubCodes(parent)
        EndIf
        code = MenuCodeAt(codes, (mouse\y - r\top) / gScale)
        If popup = gRootPopup And Left(code, 1) = ">" : gTipParent = code : EndIf
      EndIf
    EndIf
  Until popup = 0
  If code <> gMenuTip Or code = "" : HintHide() : gMenuTip = code : EndIf
  If code
    If gHintSince = 0 : gHintSince = ElapsedMilliseconds() : EndIf
    If gHintShown = 0 And ElapsedMilliseconds() - gHintSince >= #HintDelay
      If Left(code, 1) = ">" : HintShow(TipMenu(code), root\right + 100000, mouse\y, r\left - 4 * gScale, mouse\y)      ; rechts geht das Untermenü auf
      Else : HintShow(TipMenu(code), r\right + 4 * gScale, mouse\y - 8 * gScale, r\left - 4 * gScale, mouse\y + 8 * gScale) : EndIf
    EndIf
  EndIf
  If open = 0 : RemoveWindowTimer(#Win, #Timer_Hint) : gMenuOpen = 0 : gRootPopup = 0 : gMenuClosed = ElapsedMilliseconds() : EscapeKey() : EndIf
EndProcedure

Procedure OpenMenu(menu, control)
  TipHide() : HintHide() : gMenuTip = "" : ShowZoom()      ; der Bildschirm kann inzwischen ein anderer sein
  If AUI::MenuShow(menu, control) : gMenuOpen = 1 : gOpenMenu = menu : gRootPopup = 0 : gTipParent = "" : EscapeKey() : AddWindowTimer(#Win, #Timer_Hint, 100) : EndIf
EndProcedure
