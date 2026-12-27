; Messwerte als CSV-Datei, eine Zeile je Sekunde, höchstens die letzte Stunde. Trennzeichen und Komma sind die von Windows,
; damit Excel die Datei mit einem Doppelklick richtig öffnet. Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.

Procedure.s LocaleText(type)
  Protected text.s = Space(16)
  If GetLocaleInfo_($400, type, @text, 15) = 0 : ProcedureReturn "" : EndIf      ; LOCALE_USER_DEFAULT
  ProcedureReturn PeekS(@text)
EndProcedure

Procedure.s CsvQuote(text.s)
  ProcedureReturn Chr(34) + ReplaceString(text, Chr(34), Chr(34) + Chr(34)) + Chr(34)
EndProcedure

; die Überschriften einer Gruppe von Reihen, zum Beispiel "CPU-Last, %: CPU 0"
Procedure.s CsvHead(*d.CHARTDATA, separator.s)
  Protected i, text.s, name.s
  For i = 0 To ArraySize(*d\s())
    name = Trim(*d\s(i)\name) : If FindString(name, "|") : name = StringField(name, 1, "|") + " " + Tr(StringField(name, 2, "|")) : Else : name = Tr(name) : EndIf
    text + separator + CsvQuote(Tr(*d\title) + *d\suffix + ": " + name)
  Next
  ProcedureReturn text
EndProcedure

; ihre Werte in einer Sekunde, leer, wo es keinen gibt
Procedure.s CsvCells(*d.CHARTDATA, t.q, separator.s, comma.s, decimals)
  Protected i, text.s, v.f, known = Bool(t > 0 And t <= *d\last And t > *d\last - #Long)
  For i = 0 To ArraySize(*d\s())
    text + separator
    If known And ArraySize(*d\s(i)\long()) = #Long - 1 : v = *d\s(i)\long(t % #Long) : If IsNaN(v) = 0 : text + ReplaceString(StrF(v, decimals), ".", comma) : EndIf : EndIf
  Next
  ProcedureReturn text
EndProcedure

; Ausgabe: Zahl der Zeilen, -1 = ließ sich nicht schreiben
Procedure WriteCsv(name.s)
  Protected file, i, rows, t.q, text.s, separator.s = LocaleText($C), comma.s = LocaleText($E), Dim *d.CHARTDATA(8), n = 4 + Bool(gTabs > 4), ok
  If comma = "" : comma = "." : EndIf : If separator = "" Or separator = comma : separator = ";" : EndIf
  *d(0) = @mCpu : *d(1) = @mMem : *d(2) = @mNet : *d(3) = @mAct : *d(4) = @mTraffic : *d(5) = @mGpu
  If gSelPid >= 0 : *d(n + 1) = @pCpu : *d(n + 2) = @pMem : *d(n + 3) = @pNet : n + 3 : EndIf
  file = CreateFile(#PB_Any, name) : If file = 0 : ProcedureReturn -1 : EndIf
  WriteStringFormat(file, #PB_UTF8)
  text = CsvQuote(Tr("Time")) : For i = 0 To n : text + CsvHead(*d(i), separator) : Next
  ok = WriteStringN(file, text, #PB_UTF8)
  For t = mCpu\last - #Long + 1 To mCpu\last
    If t < 1 : Continue : EndIf
    If IsNaN(mCpu\s(0)\long(t % #Long)) : Continue : EndIf
    text = FormatDate("%yyyy-%mm-%dd %hh:%ii:%ss", t + gWall)
    For i = 0 To n : text + CsvCells(*d(i), t, separator, comma, 1 + Bool(*d(i) = @mMem Or *d(i) = @pCpu)) : Next
    ok = Bool(ok And WriteStringN(file, text, #PB_UTF8)) : rows + 1
  Next
  CloseFile(file)
  If ok = 0 : ProcedureReturn -1 : EndIf
  ProcedureReturn rows
EndProcedure

Procedure SaveCsv()
  Protected name.s, index.i
  If mCpu\last = 0 : ShowStatus("There are no readings yet.") : ProcedureReturn : EndIf
  name = AskFile(Tr("SysMonPB readings"), "CSV (*.csv)|*.csv|", "csv", @index) : If name = "" : ProcedureReturn : EndIf
  If WriteCsv(name) >= 0 : ShowStatus(Tr("Readings saved: ") + name) : Else : ShowStatus(Tr("Could not be saved: ") + name) : EndIf
EndProcedure
