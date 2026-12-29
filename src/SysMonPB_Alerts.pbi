; Warnungen: anhaltend hohe CPU-Last, voller Speicher, volles Laufwerk. Jede kommt einmal und erst wieder, wenn es dazwischen
; besser war. Die Grenzwerte stehen in SysMonPB.ini, siehe SysMonPB_Settings.pbi. Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.

#AlertMemFor = 10                         ; Sekunden, der Speicher schwankt wenig

Global gAlertedCpu, gAlertedMem, NewMap gAlertedDrive(), NewList gAlertSaid.s()      ; gemeldet, je Eintrag englischer Text, %1, %2 und %3

; Mittel der letzten Sekunden, -1 = dafür gibt es noch zu wenige Messwerte
Procedure.d AverageOf(*d.CHARTDATA, series, seconds)
  Protected t.q, sum.d, n, v.f
  If *d\last = 0 Or ArraySize(*d\s(series)\long()) < #Long - 1 : ProcedureReturn -1 : EndIf
  For t = *d\last - seconds + 1 To *d\last
    If t > 0 : v = *d\s(series)\long(t % #Long) : If IsNaN(v) = 0 : sum + v : n + 1 : EndIf : EndIf
  Next
  If n < seconds * 0.8 : ProcedureReturn -1 : EndIf
  ProcedureReturn sum / n
EndProcedure

; eine Zahl, deren Komma erst AlertLine() einsetzt: Die Sprache kann danach noch wechseln
Procedure.s AlertNum(v.d)
  ProcedureReturn ReplaceString(StrD(v, 1), ".", Chr(1))
EndProcedure

; der größte Verbraucher, zum Beispiel "firefox.exe (12,5 %)"
Procedure.s AlertProcess(*s.sysmon_stats, memory)
  Protected *p.sysmon_proc
  ForEach *s\procs()
    If *p = 0 Or (memory And *s\procs()\ws > *p\ws) Or (memory = 0 And *s\procs()\cpu > *p\cpu) : *p = @*s\procs() : EndIf
  Next
  If *p = 0 : ProcedureReturn "?" : EndIf
  If memory : ProcedureReturn *p\name + " (" + AlertNum(*p\ws / #GB) + " GB)" : EndIf
  ProcedureReturn *p\name + " (" + AlertNum(*p\cpu) + " %)"
EndProcedure

Procedure AlertSay(text.s, one.s, two.s, three.s)
  AddElement(gAlertSaid()) : gAlertSaid() = text + #TAB$ + one + #TAB$ + two + #TAB$ + three
EndProcedure

; die letzte Warnung in der gewählten Sprache
Procedure.s AlertLine(separator.s)
  Protected i, text.s, all.s
  ForEach gAlertSaid()
    text = Tr(StringField(gAlertSaid(), 1, #TAB$))
    For i = 1 To 3 : text = ReplaceString(text, "%" + Str(i), StringField(gAlertSaid(), i + 1, #TAB$)) : Next
    If all : all + separator : EndIf : all + text
  Next
  ProcedureReturn ReplaceString(all, Chr(1), StringField(".|,", gGerman + 1, "|"))
EndProcedure

; ein Schalter im Menü: Danach zählt alles neu
Procedure AlertReset()
  gAlertedCpu = 0 : gAlertedMem = 0 : ClearMap(gAlertedDrive())
  ShowSwitches()
EndProcedure

; nach jeder Messung, auch minimiert
Procedure AlertCheck(*s.sysmon_stats)
  Protected v.d, name.s, waiting, said = ListSize(gAlertSaid()), gone, shown, NewMap here(), flash.FLASHWINFO
  If gAlertCpu
    v = AverageOf(@mCpu, 0, gAlertCpuFor)
    If gAlertedCpu = 0 And v >= gAlertCpuAt
      gAlertedCpu = 1 : AlertSay("CPU above %1 % for %2 seconds. Uses the most: %3.", Str(gAlertCpuAt), Str(gAlertCpuFor), AlertProcess(*s, 0))
    ElseIf v >= 0 And v < gAlertCpuAt - 10
      gAlertedCpu = 0
    EndIf
  EndIf
  If gAlertMem And *s\memtotal > 0
    v = AverageOf(@mMem, 0, #AlertMemFor) : If v >= 0 : v = v * #GB * 100 / *s\memtotal : EndIf
    If gAlertedMem = 0 And v >= gAlertMemAt
      gAlertedMem = 1 : AlertSay("Memory almost full: %1 % in use. Uses the most: %3.", StrD(v, 0), "", AlertProcess(*s, 1))
    ElseIf v >= 0 And v < gAlertMemAt - 5
      gAlertedMem = 0
    EndIf
  EndIf
  If gAlertDrive
    ForEach *s\drives() : here(Left(*s\drives()\name, 2)) = 1 : Next
    ForEach gAlertedDrive()               ; abgezogen: Die Warnung ist erledigt, und wieder angesteckt gibt es eine neue
      name = MapKey(gAlertedDrive()) : If here(name) : Continue : EndIf
      ForEach gAlertSaid()
        If Left(gAlertSaid(), 6) = "Drive " And StringField(gAlertSaid(), 2, #TAB$) = name : DeleteElement(gAlertSaid()) : said - 1 : gone = 1 : EndIf
      Next
      DeleteMapElement(gAlertedDrive())
    Next
    If gone
      shown = Bool(gStatusText = gAlertText) : gAlertText = AlertLine("  ")
      If shown : If gAlertText : ShowStatus(gAlertText) : Else : ShowStatus("Live figures, once a second.") : EndIf : EndIf
    EndIf
    ForEach *s\drives()
      If *s\drives()\kind <> "fixed" Or *s\drives()\total <= 0 : Continue : EndIf
      name = Left(*s\drives()\name, 2) : v = *s\drives()\free * 100.0 / *s\drives()\total
      If gAlertedDrive(name) = 0 And v < gAlertFree
        gAlertedDrive(name) = 1 : AlertSay("Drive %1 is almost full: %2 free.", name, AlertNum(*s\drives()\free / #GB) + " GB", "")
      ElseIf v > gAlertFree + 1
        gAlertedDrive(name) = 0
      EndIf
    Next
  EndIf
  If ListSize(gAlertSaid()) > said
    While said > 0 : FirstElement(gAlertSaid()) : DeleteElement(gAlertSaid()) : said - 1 : Wend      ; die von früher
    gAlertText = AlertLine("  ") : ShowStatus(gAlertText)
    TrayNote(AlertLine(#LF$))              ; Windows zeigt sie nicht, wenn Benachrichtigungen abgeschaltet sind, und sagt es nicht
    If gTrayShown And IsIconic_(WindowID(#Win))
      gAlertBlink = 1
    ElseIf GetForegroundWindow_() <> WindowID(#Win)      ; der Eintrag in der Taskleiste blinkt
      flash\cbSize = SizeOf(FLASHWINFO) : flash\hwnd = WindowID(#Win) : flash\dwFlags = 3 | 12 : flash\uCount = 5      ; FLASHW_ALL | FLASHW_TIMERNOFG
      FlashWindowEx_(@flash)
    EndIf
  ElseIf gAlertText
    waiting = gAlertedCpu | gAlertedMem : ForEach gAlertedDrive() : waiting | gAlertedDrive() : Next
    If waiting = 0 : If gStatusText = gAlertText : ShowStatus("Live figures, once a second.") : EndIf : gAlertText = "" : ClearList(gAlertSaid()) : EndIf
  EndIf
EndProcedure
