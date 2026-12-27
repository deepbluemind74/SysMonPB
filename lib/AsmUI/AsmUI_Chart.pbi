; AsmUI_Chart - Diagramme für AsmUI: Linien, Balken und Kreise aus Zahlenreihen, mit Zeitachse und Zoom
;
; Vorlage wie AsmUI.pbi, sie bindet AsmUI.pbi mit ein:
;
;   XIncludeFile "AsmUI\AsmUI_Chart.pbi"
;
; Eigene Datei, weil PureBasic auch unbenutzte Prozeduren samt ihrer Bibliotheken in das Programm packt.
;
; Ein Diagramm ist ein eigenes Control (src\widget\custom.inc) mit #Role_Slider. Sein Wert ist die Stelle, auf der der
; Benutzer steht: 0 = erster Wert. Fokus, #Event_Change und die Bedienung durch Screenreader kommen damit
; von der Rolle. Was an der Stelle steht, erfährt ein Screenreader als Namen des Controls.

XIncludeFile "AsmUI.pbi"

DeclareModule AUIChart
  ; Arten für Create()
  #Type_Line = 0 ; Linien
  #Type_Bar = 1  ; senkrechte Balken, mehrere Reihen nebeneinander
  #Type_Pie = 2  ; Kreis aus einer Reihe
  #Type_BarStacked = 3 ; senkrechte Balken, die Reihen übereinander
  #Type_BarHorizontal = 4 ; waagerechte Balken, die erste Stelle oben
  #Type_BarHorizontalStacked = 5 ; waagerechte Balken, die Reihen hintereinander

  #Color_Auto = -1 ; Farbe von AsmUI, passend zum Design

  Declare.i Create(parent, x.l, y.l, width.l, height.l, title$, type.l)
  Declare.l SeriesAdd(chart, name$, color.l = #Color_Auto)
  Declare.l SeriesSetValues(chart, series.l, Array values.d(1))
  Declare.l SeriesSetColor(chart, series.l, color.l)
  Declare.l ValueAdd(chart, series.l, value.d)
  Declare.l ValueSet(chart, series.l, index.l, value.d)
  Declare.d ValueGet(chart, series.l, index.l)
  Declare.l ValueCount(chart)
  Declare.s ValueText(chart, index.l)
  Declare.l LabelSet(chart, index.l, text$)
  Declare.l RangeSet(chart, minimum.d, maximum.d)
  Declare.l FormatSet(chart, decimals.l, unit$)
  Declare.l Clear(chart)
  Declare.l TimeSet(chart, index.l, time.d)
  Declare.l TimeSetValues(chart, Array times.d(1))
  Declare.d TimeGet(chart, index.l)
  Declare.l ZoomEnable(chart, on.l)
  Declare.l ZoomSet(chart, from.d, till.d)
  Declare.d ZoomFrom(chart)
  Declare.d ZoomTill(chart)
EndDeclareModule

Module AUIChart
  EnableExplicit

  Import #PB_Compiler_FilePath + "asmui.obj"
    ErrorSet.l(code.l) As "AUI_ErrorSet"
    CustomKeep.l(control.i, on.l) As "AUI_CustomKeep"
    CustomPost.l(control.i, type.l) As "AUI_CustomPost"
  EndImport
  Import "kernel32.lib" ; fehlt unter den API-Funktionen von PureBasic
    GetThreadUILanguage.l()
  EndImport

  #ValuesMax = 1 << 22  ; je Reihe, so viele Einträge hat auch eine Liste höchstens
  #Biggest = 1e300      ; was größer ist, zählt als leer, sonst liefe die Rechnung über
  #Colors = 8
  #Row = 18             ; Höhe einer Textzeile
  #Small = 11           ; Schriftgröße an den Achsen und in der Legende
  #Pad = 8              ; Rand innen
  #Legend = 170         ; breitester Eintrag der Legende
  #TimeMin = -11644473600 ; Jahr 1601 bis 9999, wie bei Date()
  #TimeMax = 253402300800
  #Day = 86400
  #Deepest = 50         ; so stark lässt sich ein Kreis vergrößern
  #ZoomTime = 0.01      ; kleinster Ausschnitt einer Zeitachse in Sekunden, sonst ist es eine Stelle

  Structure SERIES
    name$
    color.l        ; #Color_Auto oder RGB()
    count.l
    Array value.d(0) ; leer = NaN
  EndStructure

  Structure CHART
    type.l
    count.l        ; Stellen: die längste Reihe
    labels.l       ; benutzte Einträge in label$()
    hover.l        ; Stelle unter der Maus oder -1
    dirty.l        ; low und high stimmen nicht mehr
    fixed.l        ; RangeSet gilt
    decimals.l     ; -1 = von selbst
    unit$
    name$          ; zuletzt für Screenreader gesetzt
    low.d          ; kleinster und größter Wert, low > high = keiner
    high.d
    from.d         ; von RangeSet
    till.d
    peak.d         ; Kreis: größter Wert und Summe der Anteile daran
    total.d
    ; Lage der Fläche beim letzten Zeichnen, für die Maus
    left.d
    top.d
    width.d
    height.d
    List series.SERIES()
    Array label$(0)
    Array slice.l(0) ; Kreis: eigene Farbe je Stelle + 1, 0 = keine
    bars.l         ; Balken irgendeiner Art
    across.l       ; waagerecht: Die Stellen laufen von oben nach unten
    stacked.l
    Array up.d(0)  ; gestapelt: Summe der positiven und der negativen Werte je Stelle
    Array down.d(0)
    ; Zeitachse
    times.l        ; benutzte Einträge in time()
    Array time.d(0) ; Sekunden wie von Date(), NaN = keine
    timed.l        ; mindestens eine Stelle hat eine Zeit
    grain.l        ; so genau sind die Zeiten: #Day, 60, 1 oder 0 Sekunden
    gap.d          ; kleinster Abstand zweier Zeiten
    ; Was zu sehen ist. Ohne Zeitachse belegt Stelle i den Platz von i bis i + 1, sonst sind es Sekunden
    first.d        ; alles
    last.d
    start.d        ; der Ausschnitt
    stop.d
    zoomed.l       ; er ist kleiner als alles
    zoomable.l     ; der Benutzer darf ihn ändern
    seen.l         ; Stelle des Benutzers, für die der Ausschnitt schon passt
    grabbed.l      ; die Maus zieht den Ausschnitt
    grab.d         ; wo sie ihn angefasst hat
    grabstart.d    ; start zu diesem Zeitpunkt
    ; Vergrößerter Kreis: left, top und width gelten für ihn, so wie er gezeichnet ist
    scale.d        ; 1 = er passt ganz hinein
    movex.d        ; so weit ist seine Mitte verschoben, gemessen in Radien des ganzen Kreises
    movey.d
    radius.d       ; dieser Radius und die Mitte des ganzen Kreises beim letzten Zeichnen
    homex.d
    homey.d
    edge.d         ; rechter und oberer Rand seines Felds, height ist der untere
    brim.d
    graby.d        ; wie grab und grabstart
    grabdown.d
  EndStructure

  ; Was der Benutzer vor einer Eingabe sah
  Structure GLANCE
    start.d
    stop.d
    scale.d
    movex.d
    movey.d
  EndStructure

  Structure AXIS
    from.d
    till.d
    step.d
    first.d        ; Nummer des ersten Strichs, sein Wert ist first * step
    ticks.l
    decimals.l
  EndStructure

  ; Eine Linie, während sie entsteht. Was auf dieselbe Einheit fällt, ist eine Gruppe
  Structure PEN
    color.l
    thick.l
    dots.l
    run.l          ; Punkte seit der letzten Lücke
    x.d            ; der letzte davon
    y.d
    low.l          ; Gruppe: erste, kleinste, größte und letzte Stelle, first = -1: nur leere
    high.l
    first.l
    last.l
    lead.l         ; Gruppe beginnt oder endet mit einem leeren Wert, die vorige endete damit
    trail.l
    torn.l
  EndStructure

  Global NewMap Known.i()  ; Handle -> CHART, sonst wäre das Info eines fremden Controls ein falscher Zeiger
  Global Dim Light.l(#Colors - 1), Dim Dark.l(#Colors - 1), Load
  ; Nur während des Zeichnens gültig
  Global Ink.l, Faint.l, Ground.l, Accent.l, Contrast, IsDark, Fade.l

  ; Abstände der Striche auf einer Zeitachse: Sekunden, negativ = Monate
  Global Dim Pace.d(41)
  For Load = 0 To 41
    Pace(Load) = ValD(StringField("0.001,0.002,0.005,0.01,0.02,0.05,0.1,0.2,0.5,1,2,5,10,15,30,60,120,300,600,900,1800,3600,7200,10800,21600,43200," +
                                  "86400,172800,604800,1209600,-1,-3,-6,-12,-24,-60,-120,-240,-600,-1200,-2400,-6000", Load + 1, ","))
  Next

  ; Farben, auch bei Farbfehlsichtigkeit unterscheidbar, solange ihre Reihenfolge bleibt; $BBGGRR
  DataSection
    Colors:
    Data.l $E07D25, $3072F4, $94B800, $00A6F2, $AC7FEE, $178A00, $E24C6A, $4746EC
    Data.l $ED8C33, $2466E7, $88A800, $058ED2, $8B4DE2, $23AC0A, $EF8798, $6362EB
  EndDataSection
  For Load = 0 To #Colors - 1 ; nicht mit Read, das verstellte die Stelle des Programms in seinen eigenen Daten
    Light(Load) = PeekL(?Colors + Load * 4) : Dark(Load) = PeekL(?Colors + (Load + #Colors) * 4)
  Next

  ; --- Text ---

  Procedure.s Word(german$, english$)
    If GetThreadUILanguage() & $3FF = #LANG_GERMAN : ProcedureReturn german$ : EndIf
    ProcedureReturn english$
  EndProcedure

  Procedure.s Separator(type, fallback$)
    Protected text$ = Space(80)
    If GetLocaleInfo_(#LOCALE_USER_DEFAULT, type, @text$, 80) = 0 : ProcedureReturn fallback$ : EndIf
    ProcedureReturn PeekS(@text$) ; sonst zählt PureBasic die Leerzeichen dahinter mit
  EndProcedure

  Procedure.d Floor(value.d)
    ProcedureReturn Round(value, #PB_Round_Down)
  EndProcedure

  ; Größenordnung: 0 für 1 bis 9,99, -1 für 0,1 bis 0,99
  Procedure Exponent(value.d)
    ProcedureReturn Floor(Log10(Abs(value)) + 1e-12)
  EndProcedure

  ; Zahl, wie sie in Windows eingestellt ist. decimals = -1: so viele Stellen, dass sechs Ziffern stimmen, ohne Nullen
  ; am Ende
  Procedure.s Number(value.d, decimals)
    Protected text$, whole$, part$, sign$, power, auto = Bool(decimals < 0), i
    If value = 0 : value = 0 : EndIf ; ohne Vorzeichen
    If value <> 0 And (Abs(value) >= 1e15 Or (auto And Abs(value) < 1e-6))
      power = Exponent(value)
      ; In zwei Schritten, Pow(10, -310) gibt es nicht
      value = value / Pow(10, power / 2) / Pow(10, power - power / 2)
      ProcedureReturn Number(value, -1) + "E" + Str(power)
    EndIf
    If auto
      decimals = 5 : If value <> 0 : decimals = 5 - Exponent(value) : EndIf
      If decimals < 0 : decimals = 0 : EndIf
    EndIf
    text$ = StrD(Abs(value), decimals)
    whole$ = StringField(text$, 1, ".") : part$ = StringField(text$, 2, ".")
    If auto : part$ = RTrim(part$, "0") : EndIf
    If value < 0 And Trim(Trim(whole$ + part$, "0")) <> "" : sign$ = "-" : EndIf
    If Len(whole$) > 4
      For i = Len(whole$) - 3 To 1 Step -3 : whole$ = InsertString(whole$, Separator(#LOCALE_STHOUSAND, "."), i + 1) : Next
    EndIf
    If part$ : part$ = Separator(#LOCALE_SDECIMAL, ",") + part$ : EndIf
    ProcedureReturn sign$ + whole$ + part$
  EndProcedure

  Procedure.s ValueString(*c.CHART, value.d)
    If IsNAN(value) : ProcedureReturn Word("leer", "empty") : EndIf
    If *c\unit$ : ProcedureReturn Number(value, *c\decimals) + Chr(160) + *c\unit$ : EndIf
    ProcedureReturn Number(value, *c\decimals)
  EndProcedure

  ; --- Zeit ---

  ; Tausendstelsekunden seit 1970: Ganze Zahlen lassen sich ohne Rundungsfehler zerlegen
  Procedure.q Ticks(time.d)
    ProcedureReturn Round(time * 1000, #PB_Round_Nearest)
  EndProcedure

  Procedure SystemTime(ticks.q, *system.SYSTEMTIME)
    Protected file.q = (ticks + 11644473600000) * 10000
    If file < 0 : file = 0 : EndIf
    FileTimeToSystemTime_(@file, *system)
  EndProcedure

  ; Datum nach einem Muster von Windows, ohne Muster das kurze
  Procedure.s DateString(ticks.q, pattern$)
    Protected system.SYSTEMTIME, text$ = Space(80), *pattern
    If pattern$ : *pattern = @pattern$ : EndIf
    SystemTime(ticks, @system)
    If GetDateFormat_(#LOCALE_USER_DEFAULT, 0, @system, *pattern, @text$, 80) = 0 : ProcedureReturn "" : EndIf
    ProcedureReturn PeekS(@text$)
  EndProcedure

  ; Uhrzeit. digits = Stellen der Sekunden nach dem Komma, -1 = ohne Sekunden
  Procedure.s ClockString(ticks.q, digits)
    Protected system.SYSTEMTIME, text$ = Space(80), pattern$, *pattern, flags
    SystemTime(ticks, @system)
    If digits < 0
      flags = #TIME_NOSECONDS
    ElseIf digits > 0
      pattern$ = Separator(#LOCALE_STIMEFORMAT, "HH:mm:ss")
      pattern$ = ReplaceString(pattern$, "ss", "ss'" + Separator(#LOCALE_SDECIMAL, ",") + Left(RSet(Str(system\wMilliseconds), 3, "0"), digits) + "'")
      *pattern = @pattern$
    EndIf
    If GetTimeFormat_(#LOCALE_USER_DEFAULT, flags, @system, *pattern, @text$, 80) = 0 : ProcedureReturn "" : EndIf
    ProcedureReturn PeekS(@text$)
  EndProcedure

  ; Kurzes Datum ohne Jahr: "25.12." oder "12/25"
  Procedure.s DayPattern()
    Protected pattern$ = Separator(#LOCALE_SSHORTDATE, "dd.MM.yyyy"), i
    i = FindString(pattern$, "y")
    If i = 0 : ProcedureReturn pattern$ : EndIf
    pattern$ = RemoveString(pattern$, "y")
    If i = 1
      While pattern$ And FindString("dM", Left(pattern$, 1)) = 0 : pattern$ = Mid(pattern$, 2) : Wend
    Else
      While pattern$ And FindString("dM.", Right(pattern$, 1)) = 0 : pattern$ = Left(pattern$, Len(pattern$) - 1) : Wend
    EndIf
    ProcedureReturn pattern$
  EndProcedure

  ; Beginn eines Monats, gezählt ab dem Jahr 0
  Procedure.d MonthStart(number)
    Protected system.SYSTEMTIME, file.q
    system\wYear = number / 12 : system\wMonth = number % 12 + 1 : system\wDay = 1
    If SystemTimeToFileTime_(@system, @file) = 0 : ProcedureReturn NaN() : EndIf
    ProcedureReturn file / 10000000 - 11644473600
  EndProcedure

  ; Zeit einer Stelle, NaN = keine
  Procedure.d TimeAt(*c.CHART, index)
    If index < 0 Or index >= *c\times : ProcedureReturn NaN() : EndIf
    ProcedureReturn *c\time(index)
  EndProcedure

  Procedure.d UsableTime(time.d)
    If IsNAN(time) Or IsInfinity(time) : ProcedureReturn NaN() : EndIf
    If time < #TimeMin Or time >= #TimeMax : ProcedureReturn NaN() : EndIf
    ProcedureReturn time
  EndProcedure

  ; Liegt die Stelle auf der Zeitachse im Ausschnitt? NaN eigens prüfen, Vergleiche damit sind je Backend verschieden
  Procedure Visible(*c.CHART, index)
    Protected time.d = TimeAt(*c, index)
    If IsNAN(time) : ProcedureReturn #False : EndIf
    ProcedureReturn Bool(time >= *c\start And time <= *c\stop)
  EndProcedure

  Declare Survey(*c.CHART)

  Procedure.s LabelString(*c.CHART, index)
    Protected time.d, text$
    If index >= 0 And index < *c\labels And *c\label$(index) : ProcedureReturn *c\label$(index) : EndIf
    If *c\times
      time = TimeAt(*c, index)
      If IsNAN(time) = 0
        Survey(*c) : text$ = DateString(Ticks(time), "")
        Select *c\grain
          Case #Day
          Case 60 : text$ + " " + ClockString(Ticks(time), -1)
          Case 1 : text$ + " " + ClockString(Ticks(time), 0)
          Default : text$ + " " + ClockString(Ticks(time), 3)
        EndSelect
        ProcedureReturn text$
      EndIf
    EndIf
    ProcedureReturn Str(index + 1)
  EndProcedure

  ; Name der aktuellen Reihe
  Procedure.s SeriesString(*c.CHART)
    If *c\series()\name$ : ProcedureReturn *c\series()\name$ : EndIf
    ProcedureReturn Word("Reihe ", "Series ") + Str(ListIndex(*c\series()) + 1)
  EndProcedure

  ; --- Werte ---

  ; Wert der aktuellen Reihe
  Procedure.d ValueAt(*c.CHART, index)
    If index < 0 Or index >= *c\series()\count : ProcedureReturn NaN() : EndIf
    ProcedureReturn *c\series()\value(index)
  EndProcedure

  Procedure.d Usable(value.d)
    If IsNAN(value) Or IsInfinity(value) : ProcedureReturn NaN() : EndIf
    If Abs(value) > #Biggest : ProcedureReturn NaN() : EndIf
    ProcedureReturn value
  EndProcedure

  ; Setzt den Ausschnitt. Er bleibt innerhalb von allem und wird nicht beliebig klein
  Procedure Section(*c.CHART, start.d, stop.d)
    Protected full.d = *c\last - *c\first, span.d = stop - start, least.d = 1
    If *c\timed : least = #ZoomTime : EndIf
    If span < least : start - (least - span) / 2 : span = least : EndIf
    If span >= full * (1 - 1e-9)
      *c\zoomed = 0 : *c\start = *c\first : *c\stop = *c\last : ProcedureReturn
    EndIf
    If start + span > *c\last : start = *c\last - span : EndIf
    If start < *c\first : start = *c\first : EndIf
    *c\zoomed = 1 : *c\start = start : *c\stop = start + span
  EndProcedure

  ; Dasselbe beim Kreis. Mindestens das Feld, in das er ganz passt, bleibt bedeckt
  Procedure Turn(*c.CHART, scale.d, movex.d, movey.d)
    Protected most.d
    If scale > #Deepest : scale = #Deepest : ElseIf scale < 1 + 1e-9 : scale = 1 : EndIf
    most = scale - 1
    If movex > most : movex = most : ElseIf movex < -most : movex = -most : EndIf
    If movey > most : movey = most : ElseIf movey < -most : movey = -most : EndIf
    *c\scale = scale : *c\movex = movex : *c\movey = movey
    If *c\width > 0
      *c\left = *c\homex + movex * *c\radius : *c\top = *c\homey + movey * *c\radius : *c\width = *c\radius * scale
    EndIf
  EndProcedure

  ; Wie weit die Achse reicht, und was davon zu sehen ist
  Procedure Extent(*c.CHART)
    Protected i, time.d, before.d, apart.d, timed = *c\timed, last.d = *c\last, count = *c\times
    If count > *c\count : count = *c\count : EndIf
    *c\timed = 0 : *c\first = 0 : *c\last = *c\count : *c\grain = #Day : *c\gap = 0 : before = NaN()
    For i = 0 To count - 1
      time = *c\time(i)
      If IsNAN(time) : Continue : EndIf
      If *c\timed = 0
        *c\timed = 1 : *c\first = time : *c\last = time
      Else
        If time < *c\first : *c\first = time : EndIf
        If time > *c\last : *c\last = time : EndIf
        apart = Abs(time - before)
        If apart > 0 And (apart < *c\gap Or *c\gap = 0) : *c\gap = apart : EndIf
      EndIf
      before = time
      While *c\grain And Floor(time / *c\grain) * *c\grain <> time
        If *c\grain = #Day : *c\grain = 60 : ElseIf *c\grain = 60 : *c\grain = 1 : Else : *c\grain = 0 : EndIf
      Wend
    Next
    If *c\timed
      If *c\gap = 0 : *c\gap = *c\grain : If *c\gap = 0 : *c\gap = 1 : EndIf : EndIf ; nur eine Zeit
      If *c\bars Or *c\first = *c\last ; Balken stehen auf ihrer Zeit, der halbe ragt darüber hinaus
        *c\first - *c\gap / 2 : *c\last + *c\gap / 2
      EndIf
    EndIf
    If *c\zoomed And timed = *c\timed And *c\count
      If *c\stop >= last - (*c\stop - *c\start) * 1e-9 ; am Ende: Neue Werte bleiben im Blick
        *c\start + *c\last - *c\stop : *c\stop = *c\last
      EndIf
      Section(*c, *c\start, *c\stop)
    Else
      *c\zoomed = 0 : *c\start = *c\first : *c\stop = *c\last
    EndIf
  EndProcedure

  Procedure Survey(*c.CHART)
    Protected i, value.d
    If *c\dirty = 0 : ProcedureReturn : EndIf
    *c\dirty = 0 : *c\low = 1 : *c\high = 0 : *c\peak = 0 : *c\total = 0
    ForEach *c\series()
      For i = 0 To *c\series()\count - 1
        value = *c\series()\value(i)
        If IsNAN(value) : Continue : EndIf
        If *c\low > *c\high
          *c\low = value : *c\high = value
        ElseIf value < *c\low
          *c\low = value
        ElseIf value > *c\high
          *c\high = value
        EndIf
      Next
    Next
    If *c\stacked
      If *c\count > ArraySize(*c\up()) : ReDim *c\up(*c\count * 2) : ReDim *c\down(*c\count * 2) : EndIf
      For i = 0 To *c\count - 1 : *c\up(i) = 0 : *c\down(i) = 0 : Next
      ForEach *c\series()
        For i = 0 To *c\series()\count - 1
          value = *c\series()\value(i)
          If IsNAN(value) : Continue : EndIf
          If value > 0 : *c\up(i) + value : Else : *c\down(i) + value : EndIf
        Next
      Next
      If *c\low <= *c\high
        *c\low = 0 : *c\high = 0
        For i = 0 To *c\count - 1
          If *c\up(i) > *c\high : *c\high = *c\up(i) : EndIf
          If *c\down(i) < *c\low : *c\low = *c\down(i) : EndIf
        Next
      EndIf
    EndIf
    Extent(*c)
    If *c\type = #Type_Pie And *c\high > 0 And *c\low <= *c\high And FirstElement(*c\series())
      *c\peak = *c\high
      For i = 0 To *c\series()\count - 1
        value = *c\series()\value(i)
        If IsNAN(value) = 0 And value > 0 : *c\total + value / *c\peak : EndIf
      Next
    EndIf
  EndProcedure

  ; Kreis: Anteil von 0 bis 1. Leere und negative Werte haben keinen
  Procedure.d Share(*c.CHART, index)
    Protected value.d = ValueAt(*c, index)
    If *c\total <= 0 Or IsNAN(value) : ProcedureReturn 0 : EndIf
    If value <= 0 : ProcedureReturn 0 : EndIf
    ProcedureReturn value / *c\peak / *c\total
  EndProcedure

  Procedure.s Percent(share.d)
    share * 100
    If share > 0 And share < 0.1 : ProcedureReturn "< " + Number(0.1, 1) + Chr(160) + "%" : EndIf
    ProcedureReturn Number(Round(share * 10, #PB_Round_Nearest) / 10, -1) + Chr(160) + "%"
  EndProcedure

  Procedure.s Describe(*c.CHART, index)
    Protected text$ = LabelString(*c, index) + ": ", several = Bool(ListSize(*c\series()) > 1)
    ForEach *c\series()
      If ListIndex(*c\series()) : text$ + "; " : EndIf
      If several : text$ + SeriesString(*c) + " " : EndIf
      text$ + ValueString(*c, ValueAt(*c, index))
      If *c\type = #Type_Pie
        Survey(*c) : FirstElement(*c\series())
        If Share(*c, index) > 0 : text$ + " (" + Percent(Share(*c, index)) + ")" : EndIf
        Break
      EndIf
    Next
    ProcedureReturn text$
  EndProcedure

  ; Sagt Screenreadern, was an der Stelle steht, auf der der Benutzer ist
  Procedure Announce(chart, *c.CHART)
    Protected name$ = AUI::ControlGetText(chart), index = AUI::ControlGetValue(chart), text$
    If index < *c\count : text$ = Describe(*c, index) : Else : text$ = Word("Keine Daten", "No data") : EndIf
    If name$ : name$ + ", " + text$ : Else : name$ = text$ : EndIf
    If name$ = *c\name$ : ProcedureReturn : EndIf
    CustomKeep(chart, #False)
    If AUI::ControlSetAccessibleName(chart, name$) : *c\name$ = name$ : EndIf
    CustomKeep(chart, #True)
  EndProcedure

  ; Werte haben sich geändert. index = welche Stelle, -1 = vielleicht alle
  Procedure Changed(chart, *c.CHART, index)
    Protected count
    *c\dirty = 1
    PushListPosition(*c\series())
    ForEach *c\series()
      If *c\series()\count > count : count = *c\series()\count : EndIf
    Next
    PopListPosition(*c\series())
    If count <> *c\count
      If *c\count = 0 : index = -1 : EndIf
      *c\count = count
      If count = 0 : count = 1 : EndIf
      CustomKeep(chart, #False) : AUI::ControlSetRange(chart, 0, count - 1) : CustomKeep(chart, #True)
    EndIf
    AUI::CustomRedraw(chart)
    If index < 0 Or (*c\type = #Type_Pie And *c\count < 1000) Or index = AUI::ControlGetValue(chart) : Announce(chart, *c) : EndIf
  EndProcedure

  ; --- Achse ---

  ; Runde Striche. room = Höhe der Fläche, je 40 passt einer
  Procedure Scale(*c.CHART, room.d, *axis.AXIS)
    Protected from.d = *c\low, till.d = *c\high, raw.d, power.d, most.d, last.d
    If *c\fixed
      from = *c\from : till = *c\till
    ElseIf from > till
      from = 0 : till = 1
    Else
      ; Balken beginnen immer bei 0, Linien dann, wenn dadurch nicht der meiste Platz leer bleibt
      If from > 0 And (*c\bars Or from <= till / 2 Or from = till) : from = 0 : EndIf
      If till < 0 And (*c\bars Or till >= from / 2 Or from = till) : till = 0 : EndIf
    EndIf
    most = Abs(from) : If Abs(till) > most : most = Abs(till) : EndIf
    If till - from < 1e-290 : till = from + 1 : EndIf
    If till - from < most * 1e-10 : from - most * 1e-10 : till + most * 1e-10 : EndIf ; feiner rechnet es nicht genau
    raw = Round(room / 40, #PB_Round_Down) : If raw < 2 : raw = 2 : EndIf
    raw = (till - from) / raw
    power = Pow(10, Floor(Log10(raw)))
    If raw <= power * 1.0000001
      *axis\step = power
    ElseIf raw <= power * 2.0000001
      *axis\step = power * 2
    ElseIf raw <= power * 5.0000001
      *axis\step = power * 5
    Else
      *axis\step = power * 10
    EndIf
    If *c\fixed
      *axis\first = Round(from / *axis\step - 1e-6, #PB_Round_Up) : last = Floor(till / *axis\step + 1e-6)
    Else
      *axis\first = Floor(from / *axis\step + 1e-6) : last = Round(till / *axis\step - 1e-6, #PB_Round_Up)
      from = *axis\first * *axis\step : till = last * *axis\step
    EndIf
    *axis\from = from : *axis\till = till : *axis\ticks = last - *axis\first + 1
    *axis\decimals = -Exponent(*axis\step) : If *axis\decimals < 0 : *axis\decimals = 0 : EndIf
    If *axis\decimals > 12 : *axis\decimals = -1 : EndIf
  EndProcedure

  Procedure.s TickString(*c.CHART, *axis.AXIS, number)
    Protected text$ = Number((*axis\first + number) * *axis\step, *axis\decimals)
    If *c\unit$ : text$ + Chr(160) + *c\unit$ : EndIf
    ProcedureReturn text$
  EndProcedure

  ; --- Zeichnen ---

  Procedure.l Blend(color.l, alpha)
    If Contrast : ProcedureReturn color : EndIf ; dort nur die Farben von Windows
    ProcedureReturn RGBA(Red(color), Green(color), Blue(color), alpha * Fade / 255)
  EndProcedure

  ; Farbe Nummer index. Bei hohem Kontrast wechseln zwei Farben, dazu kommen Rahmen und Dicke
  Procedure.l Tint(index, own.l)
    If Contrast
      If index & 1 Or Fade < 255 : ProcedureReturn Ink : EndIf
      ProcedureReturn Accent
    EndIf
    If own <> #Color_Auto : ProcedureReturn Blend(own, 255) : EndIf
    If IsDark : ProcedureReturn Blend(Dark(index % #Colors), 255) : EndIf
    ProcedureReturn Blend(Light(index % #Colors), 255)
  EndProcedure

  Procedure.l SliceTint(*c.CHART, index)
    Protected own.l = #Color_Auto, tint = index
    If index <= ArraySize(*c\slice()) And *c\slice(index) : own = *c\slice(index) - 1 : EndIf
    If index > 0 And index = *c\count - 1 And index % #Colors = 0 : tint = 3 : EndIf ; er liegt neben dem ersten
    ProcedureReturn Tint(tint, own)
  EndProcedure

  Procedure Hollow(index)
    ProcedureReturn Bool(Contrast And index & 2)
  EndProcedure

  ; Balken von base bis zum Wert y, am Ende mit dem Wert gerundet. x = sein Rand entlang der Achse der Stellen
  Procedure Bar(x.d, y.d, base.d, width.d, index, color.l, round = #True)
    Protected top.d = y, height.d = base - y, half.d
    If height < 0 : top = base : height = -height : EndIf
    If height < 1 : height = 1 : If y > base : top = base : Else : top = base - 1 : EndIf : EndIf
    If Hollow(index)
      AUI::PaintBox(x, top, width, height, color, 0, 2)
    ElseIf round = #False Or height < 8 Or width < 6 Or Fade < 255
      AUI::PaintBox(x, top, width, height, color, 0, 0)
    Else
      half = height / 2
      AUI::PaintBox(x, top, width, height, color, 3, 0)
      If y <= base : top + half : EndIf
      AUI::PaintBox(x, top, width, half, color, 0, 0)
    EndIf
  EndProcedure

  ; Dasselbe waagerecht: x = Wert, y = Rand entlang der Stellen
  Procedure BarAcross(x.d, y.d, base.d, width.d, index, color.l, round = #True)
    Protected left.d = base, length.d = x - base, half.d
    If length < 0 : left = x : length = -length : EndIf
    If length < 1 : length = 1 : If x < base : left = base - 1 : Else : left = base : EndIf : EndIf
    If Hollow(index)
      AUI::PaintBox(left, y, length, width, color, 0, 2)
    ElseIf round = #False Or length < 8 Or width < 6 Or Fade < 255
      AUI::PaintBox(left, y, length, width, color, 0, 0)
    Else
      half = length / 2
      AUI::PaintBox(left, y, length, width, color, 3, 0)
      If x < base : left + half : EndIf
      AUI::PaintBox(left, y, half, width, color, 0, 0)
    EndIf
  EndProcedure

  Procedure Swatch(x.d, y.d, index, color.l, line)
    If line
      AUI::PaintLine(x, y + #Row / 2, x + 12, y + #Row / 2, color, 2 + Hollow(index) * 2)
    Else
      AUI::PaintBox(x, y + 4, 10, 10, color, 2, Hollow(index) * 2)
    EndIf
  EndProcedure

  ; Legende in höchstens zwei Zeilen. Ausgabe: ihre Höhe
  Procedure.d PaintLegend(*c.CHART, top.d, w.d)
    Protected x.d = #Pad, y.d = top, width.d, text$, index
    ForEach *c\series()
      index = ListIndex(*c\series()) : text$ = SeriesString(*c)
      width = AUI::PaintTextWidth(text$, 0, #Small) : If width > #Legend : width = #Legend : EndIf
      If x + width + 18 > w - #Pad And x > #Pad
        If y > top : AUI::PaintText(x, y, 40, #Row, "+" + Str(ListSize(*c\series()) - index), Ink, 0, #Small) : Break : EndIf
        x = #Pad : y + #Row
      EndIf
      If width > w - x - 18 - #Pad : width = w - x - 18 - #Pad : EndIf
      Swatch(x, y, index, Tint(index, *c\series()\color), Bool(*c\type = #Type_Line))
      AUI::PaintText(x + 16, y, width, #Row, text$, Ink, 0, #Small)
      x + width + 32
    Next
    ProcedureReturn y - top + #Row + 4
  EndProcedure

  ; Kasten mit den Werten einer Stelle. x = Mitte der Stelle, right = so weit rechts davon beginnt er
  ; above > 0: Passt er unter y nicht hin, endet er dort
  Procedure PaintReadout(*c.CHART, index, x.d, y.d, right.d, w.d, h.d, above.d = 0)
    Protected names.d, values.d, width.d, height.d, one.d, left.d, rows, most, extra$, swatch
    Protected title$ = LabelString(*c, index), Dim name$(8), Dim value$(8), Dim color.l(8), i
    most = Floor((h - 12) / #Row) - 1 : If most > 8 : most = 8 : EndIf
    If most < 1 : ProcedureReturn : EndIf
    swatch = 16
    If *c\type = #Type_Pie
      FirstElement(*c\series()) : rows = 1 : swatch = 0
      value$(0) = ValueString(*c, ValueAt(*c, index))
      If Share(*c, index) > 0 : name$(0) = Percent(Share(*c, index)) : EndIf
    Else
      ForEach *c\series()
        If rows = most : extra$ = " (+" + Str(ListSize(*c\series()) - most) + ")" : Break : EndIf
        name$(rows) = SeriesString(*c) : value$(rows) = ValueString(*c, ValueAt(*c, index))
        color(rows) = Tint(rows, *c\series()\color) : rows + 1
      Next
      If ListSize(*c\series()) = 1 : name$(0) = "" : swatch = 0 : EndIf
    EndIf
    title$ + extra$
    For i = 0 To rows - 1
      one = AUI::PaintTextWidth(name$(i), 0, #Small) : If one > names : names = one : EndIf
      one = AUI::PaintTextWidth(value$(i), AUI::#Text_Bold, #Small) : If one > values : values = one : EndIf
    Next
    If names > #Legend : names = #Legend : EndIf
    width = swatch + names + values : If names : width + 12 : EndIf
    one = AUI::PaintTextWidth(title$, 0, #Small) : If one > 2 * #Legend : one = 2 * #Legend : EndIf
    If one > width : width = one : EndIf
    width + 16 : If width > w - 4 : width = w - 4 : EndIf
    height = (rows + 1) * #Row + 8
    left = x + right : If left + width > w - 2 : left = x - right - width : EndIf
    If left < 2 : left = 2 : EndIf
    If left + width > w - 2 : left = w - 2 - width : EndIf
    If above > 0 And y + height > h - 2 : y = above - height : EndIf
    If y + height > h - 2 : y = h - 2 - height : EndIf
    If y < 2 : y = 2 : EndIf
    AUI::PaintBox(left, y, width, height, AUI::ThemeGetColor(AUI::#Palette_Field), 4, 0)
    AUI::PaintBox(left, y, width, height, AUI::ThemeGetColor(AUI::#Palette_Border), 4, 1)
    left + 8 : width - 16 : y + 4
    AUI::PaintText(left, y, width, #Row, title$, Ink, 0, #Small)
    For i = 0 To rows - 1
      y + #Row
      If swatch : Swatch(left, y, i, color(i), Bool(*c\type = #Type_Line)) : EndIf
      If name$(i)
        AUI::PaintText(left + swatch, y, width - swatch - values - 6, #Row, name$(i), Ink, 0, #Small)
        AUI::PaintText(left, y, width, #Row, value$(i), Ink, AUI::#Text_Right | AUI::#Text_Bold, #Small)
      Else
        AUI::PaintText(left, y, width, #Row, value$(i), Ink, AUI::#Text_Bold, #Small)
      EndIf
    Next
  EndProcedure

  Procedure.d Bounded(place.d)
    If place < -1e6 : ProcedureReturn -1e6 : ElseIf place > 1e6 : ProcedureReturn 1e6 : EndIf
    ProcedureReturn place
  EndProcedure

  ; Stelle eines Werts in der Fläche. Weit außerhalb genügt "sehr weit"
  Procedure.d Height(*c.CHART, *axis.AXIS, value.d)
    If *c\across : ProcedureReturn Bounded(*c\left + *c\width * ((value - *axis\from) / (*axis\till - *axis\from))) : EndIf
    ProcedureReturn Bounded(*c\top + *c\height * ((*axis\till - value) / (*axis\till - *axis\from)))
  EndProcedure

  ; Die Achse der Stellen: Anfang und Länge im Bild
  Procedure.d Origin(*c.CHART)
    If *c\across : ProcedureReturn *c\top : EndIf
    ProcedureReturn *c\left
  EndProcedure

  Procedure.d Length(*c.CHART)
    If *c\across : ProcedureReturn *c\height : EndIf
    ProcedureReturn *c\width
  EndProcedure

  ; Mitte einer Stelle auf der Achse, wie start und stop gezählt. NaN = sie hat keine Zeit
  Procedure.d Place(*c.CHART, index)
    If *c\timed : ProcedureReturn TimeAt(*c, index) : EndIf
    ProcedureReturn index + 0.5
  EndProcedure

  ; Dasselbe im Bild
  Procedure.d Center(*c.CHART, index)
    Protected place.d = Place(*c, index)
    If IsNAN(place) : ProcedureReturn place : EndIf
    ProcedureReturn Bounded(Origin(*c) + (place - *c\start) * Length(*c) / (*c\stop - *c\start))
  EndProcedure

  ; Platz je Stelle im Bild
  Procedure.d Slot(*c.CHART)
    If *c\timed : ProcedureReturn *c\gap * Length(*c) / (*c\stop - *c\start) : EndIf
    ProcedureReturn Length(*c) / (*c\stop - *c\start)
  EndProcedure

  ; Zahl der sichtbaren Stellen
  Procedure.d Crowd(*c.CHART)
    Protected i, count
    If *c\timed = 0 : ProcedureReturn *c\stop - *c\start : EndIf
    For i = 0 To *c\count - 1 : count + Visible(*c, i) : Next
    ProcedureReturn count
  EndProcedure

  ; Ein einzelner Wert zwischen zwei Lücken wird ein Punkt
  Procedure PenLift(*p.PEN)
    If *p\run = 1 And *p\dots = 0 : AUI::PaintCircle(*p\x, *p\y, 2.5, *p\color, 0) : EndIf
    *p\run = 0
  EndProcedure

  ; Zeichnet die Gruppe und beginnt eine neue. Es bleiben der erste, kleinste, größte und letzte Wert: Das sieht genauso
  ; aus, und keine Spitze geht verloren
  Procedure PenGroup(*c.CHART, *axis.AXIS, *p.PEN)
    Protected k, x.d, y.d, Dim pick(3)
    If *p\first < 0
      PenLift(*p) ; Lücke
    Else
      If *p\low > *p\high : Swap *p\low, *p\high : EndIf
      pick(0) = *p\first : pick(1) = *p\low : pick(2) = *p\high : pick(3) = *p\last
      For k = 0 To 3
        If k And pick(k) = pick(k - 1) : Continue : EndIf
        x = Center(*c, pick(k)) : y = Height(*c, *axis, *c\series()\value(pick(k)))
        ; Zeitachse: Der leere Wert liegt mit einem anderen auf einer Einheit, die Lücke danach ist trotzdem breit
        If k = 0 And *p\run And (*p\lead Or *p\torn) And Abs(x - *p\x) > 1.5 : PenLift(*p) : EndIf
        If *p\run : AUI::PathLine(x, y) : Else : AUI::PathMove(x, y) : EndIf
        *p\run + 1 : *p\x = x : *p\y = y
        If *p\dots : AUI::PaintCircle(x, y, 3.5, *p\color, 0) : EndIf
      Next
      *p\torn = *p\trail
    EndIf
    *p\first = -1 : *p\lead = 0 : *p\trail = 0
  EndProcedure

  ; Die aktuelle Reihe als Linie
  Procedure PaintLines(*c.CHART, *axis.AXIS, index, crowd.d)
    Protected p.PEN, parts = *c\width, i, k, part = -2, from, till, count, edge, value.d, time.d, scale.d
    p\color = Tint(index, *c\series()\color) : p\thick = 2 + Hollow(index) * 2
    p\dots = Bool(crowd * 12 <= *c\width) : p\first = -1
    If *c\timed
      from = 0 : till = *c\times - 1 : scale = parts / (*c\stop - *c\start)
    Else ; auch die Nachbarn links und rechts des Ausschnitts: Zu ihnen führt die Linie hinaus
      from = Floor(*c\start) - 1 : If from < 0 : from = 0 : EndIf
      till = Round(*c\stop, #PB_Round_Up) : If till > *c\count - 1 : till = *c\count - 1 : EndIf
      count = till - from + 1 : part = -1 : edge = from - 1
      If count <= parts * 2 : parts = count : EndIf
    EndIf
    If till > *c\series()\count - 1 : till = *c\series()\count - 1 : EndIf
    For i = from To till
      If *c\timed
        time = *c\time(i)
        If IsNAN(time) : Continue : EndIf
        If time < *c\start : k = -1 : ElseIf time > *c\stop : k = parts + 1 : Else : k = (time - *c\start) * scale : EndIf
        If k <> part
          If part > -2 : PenGroup(*c, *axis, @p) : EndIf
          part = k
        EndIf
      ElseIf i > edge
        If part >= 0 : PenGroup(*c, *axis, @p) : EndIf
        part + 1 : edge = from + (part + 1) * count / parts - 1
      EndIf
      value = *c\series()\value(i)
      If IsNAN(value)
        If *c\timed : p\trail = 1 : If p\first < 0 : p\lead = 1 : EndIf : EndIf
        Continue
      EndIf
      If p\first < 0 : p\first = i : p\low = i : p\high = i : EndIf
      If value < *c\series()\value(p\low) : p\low = i : EndIf
      If value > *c\series()\value(p\high) : p\high = i : EndIf
      p\last = i : p\trail = 0
    Next
    If part >= 0 Or *c\timed : PenGroup(*c, *axis, @p) : EndIf
    PenLift(@p)
    AUI::PathStroke(p\color, p\thick)
  EndProcedure

  ; Ein Stück eines Stapels, vom Wert low bis high
  Procedure Segment(*c.CHART, *axis.AXIS, at.d, low.d, high.d, width.d, index, color.l, outer)
    Protected y.d = Height(*c, *axis, high), base.d = Height(*c, *axis, low), seam.d
    If *c\across : BarAcross(y, at, base, width, index, color, outer) : Else : Bar(at, y, base, width, index, color, outer) : EndIf
    If low = 0 Or Abs(y - base) < 4 Or width < 3 : ProcedureReturn : EndIf
    ; Fuge zum Stück davor, sie gehört zu diesem hier
    If *c\across
      seam = base : If y < base : seam - 1 : EndIf
      AUI::PaintBox(seam, at, 1, width, Ground, 0, 0)
    Else
      seam = base : If y < base : seam - 1 : EndIf
      AUI::PaintBox(at, seam, width, 1, Ground, 0, 0)
    EndIf
  EndProcedure

  ; Gestapelte Balken. pick() = welche Stellen, ihre positiven Werte stehen ab edge(), die negativen ebenso. Zwei
  ; Felder, denn wo mehrere Stellen auf eine Einheit fallen, stammen der höchste und der tiefste Stapel von
  ; verschiedenen
  Procedure PaintStacks(*c.CHART, *axis.AXIS, count, Array up(1), Array down(1), Array edge.d(1), width.d)
    Protected k, i, index, value.d, color.l, side, Dim above.d(count), Dim below.d(count)
    ForEach *c\series()
      k = ListIndex(*c\series()) : color = Tint(k, *c\series()\color)
      For i = 0 To count - 1
        For side = 0 To 1
          If side : index = down(i) : Else : index = up(i) : EndIf
          If index < 0 Or index >= *c\series()\count : Continue : EndIf
          value = *c\series()\value(index)
          If IsNAN(value) : Continue : EndIf
          If side = 0 And value > 0
            Segment(*c, *axis, edge(i), above(i), above(i) + value, width, k, color, Bool(above(i) + value = *c\up(index)))
            above(i) + value
          ElseIf side And value < 0
            Segment(*c, *axis, edge(i), below(i), below(i) + value, width, k, color, Bool(below(i) + value = *c\down(index)))
            below(i) + value
          ElseIf side = 0 And *c\up(index) = 0 And *c\down(index) = 0 ; lauter Nullen sind nicht dasselbe wie leer
            Segment(*c, *axis, edge(i), 0, 0, width, k, color, #False)
          EndIf
        Next
      Next
    Next
  EndProcedure

  ; Zu schmal für einzelne Balken: je Einheit der Umriss von allen darin, die größte Reihe hinten
  Procedure PaintDense(*c.CHART, *axis.AXIS, from, till, zero.d)
    Protected rows = ListSize(*c\series()), parts = Length(*c), count = till - from + 1, part, i, k, start, stop, slot, best, order
    Protected value.d, size.d, bar.d, begin.d = Origin(*c), scale.d
    If *c\timed
      bar = Length(*c) / parts : scale = parts / (*c\stop - *c\start)
    Else
      If parts > count : parts = count : EndIf
      bar = Length(*c) * (count / (*c\stop - *c\start)) / parts : begin + (from - *c\start) * Length(*c) / (*c\stop - *c\start)
    EndIf
    If *c\stacked
      Protected Dim up(parts), Dim down(parts), Dim edge.d(parts)
      For part = 0 To parts : up(part) = -1 : down(part) = -1 : edge(part) = begin + part * bar : Next
      part = 0 : stop = from + count / parts - 1
      For i = from To till
        If *c\timed
          If Visible(*c, i) : part = (*c\time(i) - *c\start) * scale : Else : Continue : EndIf
          If part > parts - 1 : part = parts - 1 : EndIf
        Else
          While i > stop : part + 1 : stop = from + (part + 1) * count / parts - 1 : Wend
        EndIf
        If up(part) < 0 : up(part) = i : down(part) = i : EndIf
        If *c\up(i) > *c\up(up(part)) : up(part) = i : EndIf
        If *c\down(i) < *c\down(down(part)) : down(part) = i : EndIf
      Next
      PaintStacks(*c, *axis, parts, up(), down(), edge(), bar)
      ProcedureReturn
    EndIf
    Protected Dim low.d(rows * parts), Dim high.d(rows * parts), Dim used(rows * parts), Dim shade.l(rows)
    For i = 0 To rows * parts - 1 : low(i) = zero : high(i) = zero : Next
    ForEach *c\series()
      k = ListIndex(*c\series()) : shade(k) = Tint(k, *c\series()\color) : part = 0 : stop = from + count / parts - 1
      For i = from To till
        If i >= *c\series()\count : Break : EndIf
        If *c\timed
          If Visible(*c, i) : part = (*c\time(i) - *c\start) * scale : Else : Continue : EndIf
          If part > parts - 1 : part = parts - 1 : EndIf
        Else
          While i > stop : part + 1 : stop = from + (part + 1) * count / parts - 1 : Wend
        EndIf
        value = *c\series()\value(i)
        If IsNAN(value) : Continue : EndIf
        slot = part * rows + k : used(slot) = 1
        If value < low(slot) : low(slot) = value : EndIf
        If value > high(slot) : high(slot) = value : EndIf
      Next
    Next
    For part = 0 To parts - 1
      start = part * rows
      For order = 1 To rows
        best = -1 : size = -1
        For k = start To start + rows - 1
          If used(k) And high(k) - low(k) > size : best = k : size = high(k) - low(k) : EndIf
        Next
        If best < 0 : Break : EndIf
        used(best) = 0
        If *c\across
          value = Height(*c, *axis, low(best)) : size = Height(*c, *axis, high(best)) - value
          If size < 1 : size = 1 : EndIf
          AUI::PaintBox(value, begin + part * bar, size, bar, shade(best - start), 0, 0)
        Else
          value = Height(*c, *axis, high(best)) : size = Height(*c, *axis, low(best)) - value
          If size < 1 : size = 1 : EndIf
          AUI::PaintBox(begin + part * bar, value, bar, size, shade(best - start), 0, 0)
        EndIf
      Next
    Next
  EndProcedure

  Procedure PaintBars(*c.CHART, *axis.AXIS, crowd.d)
    Protected rows = ListSize(*c\series()), slot.d = Slot(*c), gap.d = 2, bar.d, group.d, base.d, zero.d
    Protected i, k, from, till, last, value.d, color.l, at.d, low.d = Origin(*c), high.d = low + Length(*c)
    zero = 0 : If zero < *axis\from : zero = *axis\from : ElseIf zero > *axis\till : zero = *axis\till : EndIf
    base = Height(*c, *axis, zero)
    If *c\stacked : rows = 1 : EndIf
    bar = (slot * 0.8 - gap * (rows - 1)) / rows
    If bar < 4 : gap = 0 : bar = slot * 0.8 / rows : EndIf
    If bar > 24 : bar = 24 : EndIf
    If *c\timed
      till = *c\times - 1 : If till > *c\count - 1 : till = *c\count - 1 : EndIf
      If bar < 2 And crowd * rows * 3 <= Length(*c) : gap = 0 : bar = 2 : EndIf ; wenige, aber zwei davon dicht beieinander
    Else
      from = Floor(*c\start) : till = Round(*c\stop, #PB_Round_Up) - 1 : If till > *c\count - 1 : till = *c\count - 1 : EndIf
    EndIf
    If bar < 1.5 : PaintDense(*c, *axis, from, till, zero) : ProcedureReturn : EndIf
    group = bar * rows + gap * (rows - 1)
    If *c\stacked
      Protected Dim pick(till - from + 1), Dim edge.d(till - from + 1)
      For i = from To till
        at = Center(*c, i)
        If IsNAN(at) : Continue : EndIf
        If at + group / 2 < low Or at - group / 2 > high : Continue : EndIf
        pick(k) = i : edge(k) = at - group / 2 : k + 1
      Next
      PaintStacks(*c, *axis, k, pick(), pick(), edge(), bar)
      ProcedureReturn
    EndIf
    ForEach *c\series()
      k = ListIndex(*c\series()) : color = Tint(k, *c\series()\color)
      last = till : If last > *c\series()\count - 1 : last = *c\series()\count - 1 : EndIf
      For i = from To last
        value = *c\series()\value(i)
        If IsNAN(value) : Continue : EndIf
        at = Center(*c, i)
        If IsNAN(at) : Continue : EndIf
        If at + group / 2 < low Or at - group / 2 > high : Continue : EndIf
        at - group / 2 + k * (bar + gap)
        If *c\across
          BarAcross(Height(*c, *axis, value), at, base, bar, k, color)
        Else
          Bar(at, Height(*c, *axis, value), base, bar, k, color)
        EndIf
      Next
    Next
  EndProcedure

  Procedure PaintEmpty(*c.CHART)
    Protected width.d = AUI::PaintTextWidth(Word("Keine Daten", "No data"), 0, 0) + 12
    AUI::PaintBox(*c\left + (*c\width - width) / 2, *c\top + *c\height / 2 - 10, width, 20, Ground, 0, 0) ; kein Strich durch die Schrift
    AUI::PaintText(*c\left, *c\top, *c\width, *c\height, Word("Keine Daten", "No data"), Ink, AUI::#Text_Center, 0)
  EndProcedure

  ; Jede wievielte Stelle eine Nummer bekommt: 5, 10, 15 und so weiter
  Procedure NumberEvery(slot.d, room.d)
    Protected power = 1
    While power * slot < room
      If power * 2 * slot >= room : power * 2 : ElseIf power * 5 * slot >= room : power * 5 : Else : power * 10 : EndIf
    Wend
    ProcedureReturn power
  EndProcedure

  ; Beschriftung unter der Fläche: so viele, wie nebeneinander passen
  Procedure PaintLabels(*c.CHART, w.d)
    Protected slot.d = Slot(*c), every, widest.d, width.d, i, x.d, first, from = Floor(*c\start), till = Round(*c\stop, #PB_Round_Up)
    If till > *c\count : till = *c\count : EndIf
    every = Round(24 / slot, #PB_Round_Up) : If every < 1 : every = 1 : EndIf
    If *c\labels
      i = (from + every - 1) / every * every
      While i < till
        width = AUI::PaintTextWidth(LabelString(*c, i), 0, #Small) : If width > widest : widest = width : EndIf
        i + every
      Wend
      If widest > 140 : widest = 140 : EndIf
      If widest + 8 > every * slot : every = Round((widest + 8) / slot, #PB_Round_Up) : EndIf
    Else
      every = NumberEvery(slot, AUI::PaintTextWidth(Str(*c\count), 0, #Small) + 12) : first = every - 1
    EndIf
    i = first
    If from > first : i + (from - first + every - 1) / every * every : EndIf
    While i < till
      x = Center(*c, i)
      If x >= *c\left And x <= *c\left + *c\width
        width = AUI::PaintTextWidth(LabelString(*c, i), 0, #Small)
        If width > every * slot - 4 : width = every * slot - 4 : EndIf
        x - width / 2
        If x + width > w : x = w - width : EndIf
        If x < 0 : x = 0 : EndIf
        AUI::PaintText(x, *c\top + *c\height + 4, width, #Row, LabelString(*c, i), Ink, 0, #Small)
      EndIf
      i + every
    Wend
  EndProcedure

  ; Beschriftung links von waagerechten Balken. measure: nur ermitteln, wie breit sie wird
  Procedure.d PaintRows(*c.CHART, width.d, measure)
    Protected slot.d = Slot(*c), every, i, first, from = Floor(*c\start), till = Round(*c\stop, #PB_Round_Up), y.d, one.d, widest.d
    If till > *c\count : till = *c\count : EndIf
    If *c\labels
      every = Round((#Row - 2) / slot, #PB_Round_Up) : If every < 1 : every = 1 : EndIf
    Else
      every = NumberEvery(slot, #Row - 2) : first = every - 1
    EndIf
    If measure And *c\labels = 0 ; die breiteste, sonst spränge die Fläche beim Verschieben
      ProcedureReturn AUI::PaintTextWidth(Str(*c\count), 0, #Small)
    EndIf
    i = first
    If from > first : i + (from - first + every - 1) / every * every : EndIf
    While i < till
      If measure
        one = AUI::PaintTextWidth(LabelString(*c, i), 0, #Small) : If one > widest : widest = one : EndIf
      Else
        y = Center(*c, i)
        If y >= *c\top And y <= *c\top + *c\height
          AUI::PaintText(#Pad, y - #Row / 2, width, #Row, LabelString(*c, i), Ink, AUI::#Text_Right, #Small)
        EndIf
      EndIf
      i + every
    Wend
    ProcedureReturn widest
  EndProcedure

  ; Text an einem Strich der Zeitachse
  Procedure.s PaceString(time.d, unit.d, day$)
    Protected ticks.q = Ticks(time)
    If unit <= -12 : ProcedureReturn DateString(ticks, "yyyy") : EndIf
    If unit < 0 : ProcedureReturn DateString(ticks, "MMM yyyy") : EndIf
    If unit >= #Day Or ticks % (#Day * 1000) = 0 : ProcedureReturn DateString(ticks, day$) : EndIf
    If unit >= 60 : ProcedureReturn ClockString(ticks, -1) : EndIf
    If unit >= 1 : ProcedureReturn ClockString(ticks, 0) : EndIf
    If unit >= 0.1 : ProcedureReturn ClockString(ticks, 1) : EndIf
    If unit >= 0.01 : ProcedureReturn ClockString(ticks, 2) : EndIf
    ProcedureReturn ClockString(ticks, 3)
  EndProcedure

  ; Abstand der Striche auf der Zeitachse: so dicht, wie die Schrift es zulässt
  Procedure.d TimeUnit(*c.CHART, day$)
    Protected scale.d = Length(*c) / (*c\stop - *c\start), i, unit.d, size.d
    For i = 0 To ArraySize(Pace())
      unit = Pace(i) : size = unit * scale : If unit < 0 : size = -unit * 28 * #Day * scale : EndIf
      If *c\across
        If size >= #Row + 6 : Break : EndIf
        Continue
      EndIf
      If size < 30 : Continue : EndIf
      If size >= AUI::PaintTextWidth(PaceString(*c\start, unit, day$), 0, #Small) + 16 : Break : EndIf
    Next
    ProcedureReturn unit
  EndProcedure

  ; Platz für die Zeiten links von waagerechten Balken. Er hängt nicht davon ab, welche gerade zu sehen sind, sonst
  ; spränge die Fläche beim Verschieben: 24 lange Angaben aus einem Jahr
  Procedure.d TimeRoom(*c.CHART)
    Protected day$ = DayPattern(), unit.d = TimeUnit(*c, day$), i, month, late, time.d, one.d, widest.d, text$
    For i = 0 To 23
      month = 24000 + i / 2 : late = i % 2 * 43200
      time = MonthStart(month) + 27 * #Day + 36000 + late ; der 28., 10 und 22 Uhr
      text$ = PaceString(time, unit, day$) : one = AUI::PaintTextWidth(text$, 0, #Small) : If one > widest : widest = one : EndIf
      If unit > 0 And unit < #Day ; um Mitternacht steht dort der Tag
        one = AUI::PaintTextWidth(DateString(Ticks(time), day$), 0, #Small) : If one > widest : widest = one : EndIf
      EndIf
    Next
    ProcedureReturn widest
  EndProcedure

  ; Zeitachse unter der Fläche, bei waagerechten Balken links davon: Striche bei runden Zeiten. room = Platz links
  Procedure PaintTimes(*c.CHART, w.d, h.d, room.d)
    Protected scale.d = Length(*c) / (*c\stop - *c\start), day$ = DayPattern(), unit.d = TimeUnit(*c, day$), number, shift
    Protected time.d, x.d, y.d, left.d, width.d, free.d = -1e6, skipped, system.SYSTEMTIME, text$
    If unit < 0
      SystemTime(Ticks(*c\start), @system)
      number = (system\wYear * 12 + system\wMonth - 1) / -unit
    Else
      If unit >= 7 * #Day : shift = 4 * #Day : EndIf ; Wochen beginnen am Montag
      number = Round((*c\start - shift) / unit - 1e-6, #PB_Round_Up)
    EndIf
    Repeat
      If unit < 0 : time = MonthStart(number * -unit) : Else : time = number * unit + shift : EndIf
      number + 1
      If IsNAN(time) ; vor 1601 kennt Windows keine Zeit, das trifft nur den ersten
        If skipped : Break : EndIf
        skipped = 1 : Continue
      EndIf
      If time > *c\stop + (*c\stop - *c\start) * 1e-9 : Break : EndIf
      If *c\across
        y = *c\top + (time - *c\start) * scale
        If y < *c\top - 0.5 : Continue : EndIf
        AUI::PaintLine(*c\left - 4, y, *c\left, y, Ink, 1)
        y - #Row / 2 : If y + #Row > h : y = h - #Row : EndIf
        If y < free : Continue : EndIf
        AUI::PaintText(#Pad, y, room, #Row, PaceString(time, unit, day$), Ink, AUI::#Text_Right, #Small)
        free = y + #Row - 2
        Continue
      EndIf
      x = *c\left + (time - *c\start) * scale
      If x < *c\left - 0.5 : Continue : EndIf
      AUI::PaintLine(x, *c\top + *c\height, x, *c\top + *c\height + 4, Ink, 1)
      text$ = PaceString(time, unit, day$) : width = AUI::PaintTextWidth(text$, 0, #Small)
      left = x - width / 2
      If left + width > w : left = w - width : EndIf
      If left < 0 : left = 0 : EndIf
      If left < free : Continue : EndIf
      AUI::PaintText(left, *c\top + *c\height + 4, width, #Row, text$, Ink, 0, #Small)
      free = left + width + 6
    ForEver
  EndProcedure

  ; Balken am Rand: welcher Teil von allem zu sehen ist
  Procedure PaintPortion(*c.CHART, w.d, h.d)
    Protected length.d = Length(*c), full.d = *c\last - *c\first, size.d, at.d, x.d, y.d
    size = (*c\stop - *c\start) / full * length : If size < 12 : size = 12 : EndIf
    at = (*c\start - *c\first) / (full - *c\stop + *c\start) * (length - size)
    If *c\across
      x = w - 5
      If Contrast = 0 : AUI::PaintBox(x, *c\top, 3, length, Blend(Faint, 130), 1.5, 0) : EndIf
      AUI::PaintBox(x, *c\top + at, 3, size, Ink, 1.5, 0)
    Else
      y = h - 5
      If Contrast = 0 : AUI::PaintBox(*c\left, y, length, 3, Blend(Faint, 130), 1.5, 0) : EndIf
      AUI::PaintBox(*c\left + at, y, size, 3, Ink, 1.5, 0)
    EndIf
  EndProcedure

  ; Fläche mit waagerechten Balken: Werte nach rechts, Stellen nach unten
  Procedure PaintAcross(*c.CHART, shown, top.d, w.d, h.d)
    Protected axis.AXIS, i, x.d, y.d, width.d, widest.d, rows.d, labels = Bool(h >= 90), color.l, slot.d, lost
    *c\top = top + 2 : *c\height = h - *c\top - #Pad
    If labels : *c\height - #Row : EndIf
    *c\width = 0
    If *c\height < 10 : ProcedureReturn : EndIf
    If *c\timed : rows = TimeRoom(*c) : ElseIf *c\count : rows = PaintRows(*c, 0, #True) : EndIf
    If rows > w / 3 : rows = w / 3 : EndIf
    If w < 120 : rows = 0 : EndIf
    *c\left = #Pad + rows : If rows : *c\left + 6 : EndIf
    *c\width = w - #Pad - *c\left
    If *c\width < 10 : *c\width = 0 : ProcedureReturn : EndIf
    ; So viele Striche, wie Zahlen nebeneinander passen
    Scale(*c, *c\width / 2, @axis)
    Repeat
      widest = 0
      For i = 0 To axis\ticks - 1
        width = AUI::PaintTextWidth(TickString(*c, @axis, i), 0, #Small) : If width > widest : widest = width : EndIf
      Next
      If color Or axis\ticks < 3 Or widest + 10 <= *c\width * (axis\step / (axis\till - axis\from)) : Break : EndIf
      Scale(*c, *c\width * 40 / (widest * 1.3 + 10), @axis) : color = 1
    ForEver

    For i = 0 To axis\ticks - 1
      x = Height(*c, @axis, (axis\first + i) * axis\step)
      color = Blend(Faint, 130) : If axis\first + i = 0 : color = Ink : EndIf
      AUI::PaintLine(x, *c\top, x, *c\top + *c\height, color, 1)
      If labels
        width = AUI::PaintTextWidth(TickString(*c, @axis, i), 0, #Small) : x - width / 2
        If x + width > w : x = w - width : EndIf
        If x < 0 : x = 0 : EndIf
        If i = 0 Or x >= y : AUI::PaintText(x, *c\top + *c\height + 4, width, #Row, TickString(*c, @axis, i), Ink, 0, #Small) : y = x + width + 4 : EndIf
      EndIf
    Next
    If *c\count = 0 : PaintEmpty(*c) : ProcedureReturn : EndIf
    If rows
      If *c\timed : PaintTimes(*c, w, h, rows) : Else : PaintRows(*c, rows, #False) : EndIf
    EndIf

    y = Center(*c, shown) : slot = Slot(*c) : lost = IsNAN(y) ; ohne Zeit hat die Stelle keinen Platz
    If shown >= 0 And lost = 0
      If y < *c\top Or y > *c\top + *c\height : shown = -1 : EndIf ; aus dem Blick geschoben
    EndIf
    AUI::PaintClip(*c\left, *c\top, *c\width + 1, *c\height)
    If shown >= 0 And lost = 0
      If Contrast = 0 And slot >= 6
        AUI::PaintBox(*c\left, y - slot / 2, *c\width, slot, Blend(Faint, 90), 0, 0)
      Else
        AUI::PaintLine(*c\left, y, *c\left + *c\width, y, Ink, 1)
      EndIf
    EndIf
    PaintBars(*c, @axis, Crowd(*c))
    AUI::PaintClip(0, 0, w, h)
    If *c\zoomed : PaintPortion(*c, w, h) : EndIf
    If shown >= 0
      If lost : y = *c\top : slot = 0 : ElseIf slot < 16 : slot = 16 : EndIf
      PaintReadout(*c, shown, *c\left + *c\width / 3, y + slot / 2 + 2, 0, w, h, y - slot / 2 - 2)
    EndIf
  EndProcedure

  Procedure PaintPlot(*c.CHART, shown, top.d, w.d, h.d)
    Protected axis.AXIS, i, y.d, width.d, widest.d, labels = Bool(h >= 90), color.l, value.d, x.d, crowd.d, before.d, behind.d
    *c\top = top + #Row / 2 : *c\height = h - *c\top - #Pad
    If labels : *c\height - #Row : EndIf
    *c\width = 0
    If *c\height < 10 : ProcedureReturn : EndIf
    Scale(*c, *c\height, @axis)
    For i = 0 To axis\ticks - 1
      width = AUI::PaintTextWidth(TickString(*c, @axis, i), 0, #Small) : If width > widest : widest = width : EndIf
    Next
    If widest > w / 3 : widest = 0 : EndIf ; dann lieber keine
    *c\left = #Pad + widest : If widest : *c\left + 6 : EndIf
    *c\width = w - #Pad - *c\left
    If *c\width < 10 : *c\width = 0 : ProcedureReturn : EndIf

    For i = 0 To axis\ticks - 1
      y = Height(*c, @axis, (axis\first + i) * axis\step)
      color = Blend(Faint, 130) : If axis\first + i = 0 : color = Ink : EndIf ; die Nulllinie
      AUI::PaintLine(*c\left, y, *c\left + *c\width, y, color, 1)
      If widest : AUI::PaintText(#Pad, y - #Row / 2, widest, #Row, TickString(*c, @axis, i), Ink, AUI::#Text_Right, #Small) : EndIf
    Next
    If *c\count = 0 : PaintEmpty(*c) : ProcedureReturn : EndIf
    If labels
      If *c\timed : PaintTimes(*c, w, h, 0) : Else : PaintLabels(*c, w) : EndIf
    EndIf

    If shown >= 0
      x = Center(*c, shown)
      If IsNAN(x) ; keine Zeit, kein Platz
      ElseIf x < *c\left - 0.5 Or x > *c\left + *c\width + 0.5
        shown = -1 ; aus dem Blick geschoben
      ElseIf *c\bars And Contrast = 0 And Slot(*c) >= 6
        width = Slot(*c) : AUI::PaintClip(*c\left, *c\top, *c\width, *c\height)
        AUI::PaintBox(x - width / 2, *c\top, width, *c\height, Blend(Faint, 90), 0, 0)
      Else
        AUI::PaintLine(x, *c\top, x, *c\top + *c\height, Ink, 1)
      EndIf
    EndIf
    crowd = Crowd(*c)
    If *c\bars
      AUI::PaintClip(*c\left, *c\top, *c\width, *c\height + 1)
      PaintBars(*c, @axis, crowd)
    Else
      If *c\timed ; hier liegen der erste und der letzte Punkt genau auf dem Rand
        before = 5 * Bool(*c\start <= *c\first) : behind = 5 * Bool(*c\stop >= *c\last)
      EndIf
      AUI::PaintClip(*c\left - before, *c\top - 3, *c\width + before + behind, *c\height + 6) ; eine Linie am Rand bleibt ganz
      ForEach *c\series() : PaintLines(*c, @axis, ListIndex(*c\series()), crowd) : Next
      If shown >= 0 And IsNAN(x) = 0
        ForEach *c\series()
          value = ValueAt(*c, shown)
          If IsNAN(value) = 0
            y = Height(*c, @axis, value)
            AUI::PaintCircle(x, y, 6, Ground, 0) : AUI::PaintCircle(x, y, 4, Tint(ListIndex(*c\series()), *c\series()\color), 0)
          EndIf
        Next
      EndIf
    EndIf
    AUI::PaintClip(0, 0, w, h)
    If *c\zoomed : PaintPortion(*c, w, h) : EndIf
    If shown >= 0
      If IsNAN(x) : x = *c\left : EndIf ; ohne Zeit hat die Stelle keinen Platz, ihre Werte gibt es trotzdem
      PaintReadout(*c, shown, x, *c\top + 2, 14, w, h)
    EndIf
  EndProcedure

  ; Kreis: Lage eines Punkts in einem Stück, along = 0 bis 1 entlang seines Bogens, out = 0 Mitte bis 1 Rand.
  ; Ausgabe: in *at, gemessen in Radien des Kreises ab seiner Mitte
  Procedure Within(*c.CHART, index, along.d, out.d, *at.GLANCE)
    Protected i, sum.d
    For i = 0 To index - 1 : sum + Share(*c, i) : Next
    sum = Radian((sum + Share(*c, index) * along) * 360)
    *at\movex = Sin(sum) * out : *at\movey = -Cos(sum) * out
  EndProcedure

  ; Sucht im vergrößerten Kreis einen sichtbaren Punkt eines Stücks, möglichst mitten darin.
  ; Ausgabe: 1 und *at in Einheiten des Controls, 0 = nichts davon ist zu sehen
  Procedure Spot(*c.CHART, index, *at.GLANCE)
    Protected i, k, x.d, y.d, base.d, share.d = Share(*c, index), middle.d, out.d, angle.d, away.d, best.d = -1
    Protected goalx.d, goaly.d, across.d = *c\edge - 8, down.d = *c\height - *c\brim - 8
    For i = 0 To index - 1 : base + Share(*c, i) : Next
    middle = Radian((base + share / 2) * 360)
    For i = 0 To 98 ; auf seiner Mittellinie, das genügt für jedes schmale Stück
      k = (i + 1) / 2 : out = 0.7 + 0.006 * k : If i & 1 : out = 0.7 - 0.014 * k : EndIf
      x = *c\left + Sin(middle) * *c\width * out : y = *c\top - Cos(middle) * *c\width * out
      If x >= 4 And x <= *c\edge - 4 And y >= *c\brim + 4 And y <= *c\height - 4
        *at\movex = x : *at\movey = y : ProcedureReturn 1
      EndIf
    Next
    goalx = *c\left + Sin(middle) * *c\width * 0.7 : goaly = *c\top - Cos(middle) * *c\width * 0.7
    For i = 0 To 16 : For k = 0 To 16
      x = 4 + across * i / 16 : y = *c\brim + 4 + down * k / 16
      If Pow(x - *c\left, 2) + Pow(y - *c\top, 2) > *c\width * *c\width : Continue : EndIf
      angle = Degree(ATan2(*c\top - y, x - *c\left)) / 360 : If angle < 0 : angle + 1 : EndIf
      If angle < base Or angle >= base + share : Continue : EndIf
      away = Pow(x - goalx, 2) + Pow(y - goaly, 2)
      If best < 0 Or away < best : best = away : *at\movex = x : *at\movey = y : EndIf
    Next : Next
    ProcedureReturn Bool(best >= 0)
  EndProcedure

  ; Kleiner Kreis in der Ecke: welcher Teil des großen zu sehen ist
  Procedure PaintMap(*c.CHART)
    Protected x.d = #Pad + 14, y.d = *c\height - #Pad - 14, left.d, top.d, right.d, bottom.d
    If *c\height - *c\brim < 90 Or *c\edge < 90 : ProcedureReturn : EndIf
    left = -*c\left / *c\width : right = (*c\edge - *c\left) / *c\width
    top = (*c\brim - *c\top) / *c\width : bottom = (*c\height - *c\top) / *c\width
    If left < -1 : left = -1 : EndIf : If top < -1 : top = -1 : EndIf
    If right > 1 : right = 1 : EndIf : If bottom > 1 : bottom = 1 : EndIf
    AUI::PaintCircle(x, y, 17, Ground, 0)
    If Contrast : AUI::PaintCircle(x, y, 14, Ink, 1) : Else : AUI::PaintCircle(x, y, 14, Faint, 0) : EndIf
    right = (right - left) * 14 : bottom = (bottom - top) * 14 : left = x + left * 14 : top = y + top * 14
    If right < 3 : left - (3 - right) / 2 : right = 3 : EndIf
    If bottom < 3 : top - (3 - bottom) / 2 : bottom = 3 : EndIf
    AUI::PaintBox(left, top, right, bottom, Ink, 0, 1)
  EndProcedure

  Procedure PaintPie(*c.CHART, shown, top.d, w.d, h.d)
    Protected at.GLANCE, i, start.d, stop.d, sum.d, radius.d, x.d, y.d, rows, room.d, legend.d, sx.d, sy.d, angle.d, first, whole
    Survey(*c)
    *c\width = 0
    If *c\total <= 0
      AUI::PaintText(0, top, w, h - top, Word("Keine Daten", "No data"), Ink, AUI::#Text_Center, 0) : ProcedureReturn
    EndIf
    room = h - top - #Pad * 2
    If w >= 280 ; daneben die Legende, sie nimmt höchstens die Hälfte
      legend = w - room - #Pad * 4 : If legend < w * 0.45 : legend = w * 0.45 : EndIf
      If legend > 220 : legend = 220 : EndIf
    EndIf
    radius = (w - legend - #Pad * 2) / 2 : If radius > room / 2 : radius = room / 2 : EndIf
    radius - 4 ; Platz für den Ring um das gewählte Stück
    If radius < 5 : ProcedureReturn : EndIf
    x = (w - legend) / 2 : y = top + #Pad + room / 2
    *c\homex = x : *c\homey = y : *c\radius = radius : *c\width = radius
    *c\edge = w : If legend : *c\edge - legend - 12 : EndIf
    *c\brim = top : If top = #Pad : *c\brim = 0 : EndIf ; ohne Titel bis zum Rand
    *c\height = h
    Turn(*c, *c\scale, *c\movex, *c\movey)
    x = *c\left : y = *c\top : radius = *c\width
    If *c\scale > 1 : AUI::PaintClip(0, *c\brim, *c\edge, h - *c\brim) : EndIf
    FirstElement(*c\series())
    first = -1
    For i = 0 To *c\series()\count - 1
      sum + Share(*c, i)
      If Share(*c, i) = 0 And i < *c\series()\count - 1 : Continue : EndIf
      If first < 0 : first = i : EndIf
      stop = sum * 360
      ; Winzige Stücke sind einzeln nicht zu sehen und werden zusammen gezeichnet
      If stop - start < 0.3 / *c\scale And i < *c\series()\count - 1 : Continue : EndIf
      If stop > start
        whole = Bool(stop - start > 359.99)
        If whole : AUI::PathArc(x, y, radius, 0, 360) : Else : AUI::PathMove(x, y) : AUI::PathArc(x, y, radius, start, stop - start) : EndIf
        AUI::PathClose()
        If Contrast
          If first % 3 = 1 : AUI::PathFill(Ground) : Else : AUI::PathFill(Tint(first % 3 / 2, #Color_Auto)) : EndIf
          AUI::PathStroke(Ink, 2)
        Else
          AUI::PathFill(SliceTint(*c, first))
          If whole = 0 And stop - start > 2 / *c\scale : AUI::PathStroke(Ground, 2) : EndIf ; Fuge
        EndIf
      EndIf
      start = stop : first = -1
    Next
    If *c\scale > 1
      If shown >= 0 And Share(*c, shown) > 0 ; der Rand ist vielleicht nicht zu sehen, deshalb der ganze Umriss
        sum = 0 : For i = 0 To shown - 1 : sum + Share(*c, i) : Next
        angle = Share(*c, shown) * 360 : If angle < 359.99 : AUI::PathMove(x, y) : EndIf
        AUI::PathArc(x, y, radius, sum * 360, angle) : AUI::PathClose() : AUI::PathStroke(Ink, 2)
      EndIf
      PaintMap(*c) : AUI::PaintClip(0, 0, w, h)
    EndIf
    If legend
      rows = Floor(room / #Row) : sx = w - legend - #Pad : sy = *c\homey - #Row * rows / 2
      If rows > *c\count : sy = *c\homey - #Row * *c\count / 2 : rows = *c\count : EndIf
      For i = 0 To rows - 1
        If i = rows - 1 And rows < *c\count
          AUI::PaintText(sx + 16, sy, legend - 16, #Row, "+" + Str(*c\count - i), Ink, 0, #Small) : Break
        EndIf
        If Contrast = 0 ; dort sind es zu wenig Farben, die Stelle nennt der Kasten
          AUI::PaintBox(sx, sy + 4, 10, 10, SliceTint(*c, i), 2, 0)
        EndIf
        AUI::PaintText(sx + 16, sy, legend - 70, #Row, LabelString(*c, i), Ink, 0, #Small)
        AUI::PaintText(sx + legend - 54, sy, 54, #Row, Percent(Share(*c, i)), Ink, AUI::#Text_Right, #Small)
        sy + #Row
      Next
    EndIf
    If shown >= 0 And *c\scale > 1
      If Spot(*c, shown, @at) : PaintReadout(*c, shown, at\movex, at\movey, 10, w, h) : EndIf
    ElseIf shown >= 0
      sum = 0 : For i = 0 To shown - 1 : sum + Share(*c, i) : Next
      angle = Share(*c, shown) * 360
      If angle > 0
        AUI::PathArc(x, y, radius + 2.5, sum * 360, angle) : AUI::PathStroke(Ink, 2)
      EndIf
      angle = Radian(sum * 360 + angle / 2)
      PaintReadout(*c, shown, x + Sin(angle) * radius * 0.7, y - Cos(angle) * radius * 0.7, 10, w, h)
    EndIf
  EndProcedure

  ; Schiebt den Ausschnitt oder den Kreis nur so weit, dass die Stelle des Benutzers zu sehen ist
  Procedure Follow(chart, *c.CHART)
    Protected index = AUI::ControlGetValue(chart), low.d, high.d, span.d, at.GLANCE
    If index = *c\seen : ProcedureReturn : EndIf
    *c\seen = index : Survey(*c)
    If *c\type = #Type_Pie
      If *c\scale > 1 And FirstElement(*c\series()) And Share(*c, index) > 0
        Within(*c, index, 0.5, 0.85, @at)
        low = at\movex * *c\scale + *c\movex : high = at\movey * *c\scale + *c\movey
        at\movex = *c\movex : at\movey = *c\movey
        If low > 0.8 : at\movex + 0.8 - low : ElseIf low < -0.8 : at\movex - 0.8 - low : EndIf
        If high > 0.8 : at\movey + 0.8 - high : ElseIf high < -0.8 : at\movey - 0.8 - high : EndIf
        Turn(*c, *c\scale, at\movex, at\movey)
      EndIf
      ProcedureReturn
    EndIf
    If *c\zoomed = 0 : ProcedureReturn : EndIf
    span = *c\stop - *c\start
    If *c\timed
      low = TimeAt(*c, index)
      If IsNAN(low) : ProcedureReturn : EndIf
      high = low + span * 0.05 : low - span * 0.05
    Else
      low = index : high = index + 1
    EndIf
    If low < *c\start
      Section(*c, low, low + span)
    ElseIf high > *c\stop
      Section(*c, high - span, high)
    EndIf
  EndProcedure

  Procedure Paint(chart, *c.CHART, w.d, h.d)
    Protected top.d = #Pad, title$ = AUI::ControlGetText(chart), shown = -1, state = AUI::CustomState(chart)
    Announce(chart, *c) ; der Wert oder der Titel kann sich von außen geändert haben
    Follow(chart, *c)
    Contrast = AUI::ThemeHighContrast() : IsDark = AUI::ThemeIsDark() : Fade = 255
    Ground = AUI::ThemeBackground() : Faint = AUI::ThemeGetColor(AUI::#Palette_Border)
    Accent = AUI::ThemeGetColor(AUI::#Palette_Accent) : Ink = AUI::ThemeGetColor(AUI::#Palette_Text)
    If state & AUI::#State_Disabled : Ink = AUI::ThemeGetColor(AUI::#Palette_DisabledText) : Fade = 100 : EndIf
    If state & AUI::#State_Hover And *c\hover >= 0
      shown = *c\hover
    ElseIf state & AUI::#State_Focused
      shown = AUI::ControlGetValue(chart)
    EndIf
    If shown >= *c\count Or state & AUI::#State_Disabled : shown = -1 : EndIf
    If title$ And h >= 60
      AUI::PaintText(#Pad, top, w - #Pad * 2, 20, title$, Ink, AUI::#Text_Bold, 14) : top + 26
    EndIf
    If *c\type = #Type_Pie
      PaintPie(*c, shown, top, w, h)
    Else
      If ListSize(*c\series()) > 1 And h >= 140 : top + PaintLegend(*c, top, w) : EndIf
      Survey(*c)
      If *c\across : PaintAcross(*c, shown, top, w, h) : Else : PaintPlot(*c, shown, top, w, h) : EndIf
    EndIf
    AUI::PaintFocus()
  EndProcedure

  ; --- Eingaben ---

  ; Stelle unter der Maus oder -1
  Procedure Hit(*c.CHART, x.d, y.d)
    Protected index, angle.d, sum.d, share.d, i, place.d, away.d
    If *c\width <= 0 Or *c\count = 0 : ProcedureReturn -1 : EndIf
    If *c\type <> #Type_Pie
      Survey(*c)
      If *c\across
        If x < 0 Or x > *c\left + *c\width Or y < *c\top Or y >= *c\top + *c\height : ProcedureReturn -1 : EndIf
        x = y
      ElseIf x < *c\left Or x >= *c\left + *c\width Or y < *c\top - 4 Or y > *c\top + *c\height + #Row
        ProcedureReturn -1
      EndIf
      If *c\timed ; die nächste sichtbare
        index = -1 : place = *c\start + (x - Origin(*c)) * (*c\stop - *c\start) / Length(*c)
        For i = 0 To *c\count - 1
          If Visible(*c, i) = 0 : Continue : EndIf
          If index < 0 Or Abs(*c\time(i) - place) < away : index = i : away = Abs(*c\time(i) - place) : EndIf
        Next
        ProcedureReturn index
      EndIf
      index = Floor((x - Origin(*c)) * (*c\stop - *c\start) / Length(*c) + *c\start)
      If index >= *c\count : index = *c\count - 1 : EndIf
      ProcedureReturn index
    EndIf
    If *c\scale > 1 And (x < 0 Or x >= *c\edge Or y < *c\brim Or y >= *c\height) : ProcedureReturn -1 : EndIf
    x - *c\left : y - *c\top
    If x * x + y * y > *c\width * *c\width : ProcedureReturn -1 : EndIf
    angle = Degree(ATan2(-y, x)) / 360 : If angle < 0 : angle + 1 : EndIf ; 0 ist oben, im Uhrzeigersinn
    Survey(*c) : FirstElement(*c\series())
    For index = 0 To *c\series()\count - 1
      share = Share(*c, index) : sum + share
      If share > 0 And angle < sum : ProcedureReturn index : EndIf
    Next
    ProcedureReturn -1
  EndProcedure

  ; Der Benutzer geht an eine Stelle. Der Name ändert sich sofort mit: Käme er erst beim Zeichnen, läse ein Screenreader
  ; zur Meldung des neuen Werts noch den alten vor
  Procedure Go(chart, *c.CHART, index)
    If index >= *c\count : index = *c\count - 1 : EndIf
    If index < 0 : index = 0 : EndIf
    AUI::CustomChange(chart, index)
    Announce(chart, *c)
  EndProcedure

  ; Zeigt factor-mal so viel wie jetzt. anchor bleibt, wo es im Bild ist. Ausgabe: 1, wenn sich etwas geändert hat
  Procedure Zoom(chart, *c.CHART, factor.d, anchor.d)
    Protected start.d, stop.d, least.d = 1
    Survey(*c) : start = *c\start : stop = *c\stop
    If *c\count = 0 : ProcedureReturn 0 : EndIf
    If *c\timed : least = #ZoomTime : EndIf
    If factor * (stop - start) < least : factor = least / (stop - start) : EndIf
    Section(*c, anchor - (anchor - start) * factor, anchor + (stop - anchor) * factor)
    If *c\start = start And *c\stop = stop : ProcedureReturn 0 : EndIf
    AUI::CustomRedraw(chart)
    ProcedureReturn 1
  EndProcedure

  ; Verschiebt den Ausschnitt, sein Anfang ist danach start
  Procedure Pan(chart, *c.CHART, start.d)
    Protected before.d = *c\start
    Section(*c, start, start + *c\stop - *c\start)
    If *c\start <> before : AUI::CustomRedraw(chart) : EndIf
  EndProcedure

  ; Stelle der Maus auf der Achse, wie start und stop gezählt
  Procedure.d Under(*c.CHART, x.d, y.d)
    If *c\across : x = y : EndIf
    x = (x - Origin(*c)) / Length(*c) : If x < 0 : x = 0 : ElseIf x > 1 : x = 1 : EndIf
    ProcedureReturn *c\start + x * (*c\stop - *c\start)
  EndProcedure

  ; Vergrößert den Kreis um einen Faktor. x und y bleiben, wo sie sind: Abstand von der Mitte des Felds in Radien
  Procedure Magnify(chart, *c.CHART, factor.d, x.d, y.d)
    Protected before.d = *c\scale
    If before * factor > #Deepest : factor = #Deepest / before : ElseIf before * factor < 1 : factor = 1 / before : EndIf
    Turn(*c, before * factor, x - (x - *c\movex) * factor, y - (y - *c\movey) * factor)
    AUI::CustomRedraw(chart)
  EndProcedure

  ; Mausrad im Kreis, mit Umschalt verschiebt es zur Seite
  Procedure WheelPie(chart, *c.CHART, notches.d, x.d, y.d)
    Protected aside = Bool(GetKeyState_(#VK_SHIFT) & $8000)
    If *c\scale = 1 And (notches < 0 Or aside) : ProcedureReturn 0 : EndIf
    If *c\grabbed : ProcedureReturn 1 : EndIf
    If aside
      Turn(*c, *c\scale, *c\movex + notches * 0.2, *c\movey) : AUI::CustomRedraw(chart)
    Else
      Magnify(chart, *c, Pow(1.25, notches), (x - *c\homex) / *c\radius, (y - *c\homey) / *c\radius)
    EndIf
    *c\hover = Hit(*c, x, y)
    ProcedureReturn 1
  EndProcedure

  ; Mausrad: vergrößert an der Maus, mit Umschalt verschiebt es. Ist alles zu sehen, scrollt es rückwärts wie bisher den
  ; Bereich, in dem das Diagramm liegt
  Procedure Wheel(chart, *c.CHART, delta, x.d, y.d)
    Protected notches.d = delta / 120.0
    If *c\zoomable = 0 Or *c\width <= 0 Or *c\count = 0 : ProcedureReturn 0 : EndIf
    Survey(*c)
    If *c\type = #Type_Pie : ProcedureReturn WheelPie(chart, *c, notches, x, y) : EndIf
    If *c\zoomed = 0 And (delta < 0 Or GetKeyState_(#VK_SHIFT) & $8000) : ProcedureReturn 0 : EndIf
    If *c\grabbed : ProcedureReturn 1 : EndIf
    If GetKeyState_(#VK_SHIFT) & $8000
      Pan(chart, *c, *c\start - (*c\stop - *c\start) * 0.1 * notches)
    Else
      Zoom(chart, *c, Pow(0.8, notches), Under(*c, x, y))
    EndIf
    *c\hover = Hit(*c, x, y)
    ProcedureReturn 1
  EndProcedure

  ; Tasten + - 0
  Procedure Typed(chart, *c.CHART, char)
    Protected anchor.d, factor.d, at.GLANCE
    If *c\zoomable = 0 Or *c\count = 0 : ProcedureReturn 0 : EndIf
    Survey(*c)
    If *c\type = #Type_Pie
      Select char
        Case '+', '=' : factor = 1.5
        Case '-' : factor = 1 / 1.5
        Case '0' : factor = 1.0 / #Deepest
        Default : ProcedureReturn 0
      EndSelect
      If *c\total > 0 And FirstElement(*c\series())
        Within(*c, AUI::ControlGetValue(chart), 0.5, 0.85, @at)
        Magnify(chart, *c, factor, at\movex * *c\scale + *c\movex, at\movey * *c\scale + *c\movey)
      EndIf
      *c\hover = -1 : *c\seen = -1 : Follow(chart, *c)
      ProcedureReturn 1
    EndIf
    anchor = Place(*c, AUI::ControlGetValue(chart))
    If IsNAN(anchor) : anchor = *c\start - 1 : EndIf
    If anchor < *c\start Or anchor > *c\stop : anchor = (*c\start + *c\stop) / 2 : EndIf
    Select char
      Case '+', '=' : Zoom(chart, *c, 1 / 1.5, anchor) ; = liegt auf amerikanischen Tastaturen auf derselben Taste
      Case '-' : Zoom(chart, *c, 1.5, anchor)
      Case '0' : If *c\zoomed : Section(*c, *c\first, *c\last) : AUI::CustomRedraw(chart) : EndIf
      Default : ProcedureReturn 0
    EndSelect
    *c\hover = -1 : *c\seen = -1 : Follow(chart, *c) ; die Stelle bleibt ganz im Bild
    ProcedureReturn 1
  EndProcedure

  Procedure Remember(*c.CHART, *before.GLANCE)
    *before\start = *c\start : *before\stop = *c\stop
    *before\scale = *c\scale : *before\movex = *c\movex : *before\movey = *c\movey
  EndProcedure

  Procedure Act(chart, *c.CHART, event, value, x.d, y.d)
    Protected index, jump
    Select event
      Case AUI::#Custom_MouseMove, AUI::#Custom_MouseDown
        If value And *c\grabbed And event = AUI::#Custom_MouseMove
          If *c\type = #Type_Pie
            Turn(*c, *c\scale, *c\grabstart + (x - *c\grab) / *c\radius, *c\grabdown + (y - *c\graby) / *c\radius)
            AUI::CustomRedraw(chart) : ProcedureReturn 1
          EndIf
          If *c\across : x = y : EndIf
          Pan(chart, *c, *c\grabstart - (x - *c\grab) * (*c\stop - *c\start) / Length(*c))
          ProcedureReturn 1
        EndIf
        *c\grabbed = 0
        index = Hit(*c, x, y)
        If index <> *c\hover : *c\hover = index : AUI::CustomRedraw(chart) : EndIf
        If value And index >= 0
          Go(chart, *c, index) : *c\seen = AUI::ControlGetValue(chart) ; sie ist zu sehen, da bewegt sich nichts
          If event = AUI::#Custom_MouseDown And *c\zoomed And *c\zoomable ; ab jetzt zieht die Maus den Ausschnitt
            *c\grabbed = 1 : *c\grab = x : *c\grabstart = *c\start : If *c\across : *c\grab = y : EndIf
          ElseIf event = AUI::#Custom_MouseDown And *c\scale > 1 And *c\zoomable
            *c\grabbed = 1 : *c\grab = x : *c\graby = y : *c\grabstart = *c\movex : *c\grabdown = *c\movey
          EndIf
        EndIf
        ProcedureReturn 1

      Case AUI::#Custom_MouseUp, AUI::#Custom_MouseCancel
        *c\grabbed = 0

      Case AUI::#Custom_MouseWheel
        ProcedureReturn Wheel(chart, *c, value, x, y)

      Case AUI::#Custom_Char
        ProcedureReturn Typed(chart, *c, value)

      Case AUI::#Custom_KeyDown ; dieselben Tasten wie beim Slider
        index = AUI::ControlGetValue(chart) : jump = (*c\count - 1) / 10 : If jump < 1 : jump = 1 : EndIf
        If *c\across ; dort liegt die erste Stelle oben
          Select value
            Case #VK_UP : value = #VK_LEFT : Case #VK_DOWN : value = #VK_RIGHT
            Case #VK_PRIOR : value = #VK_NEXT : Case #VK_NEXT : value = #VK_PRIOR
          EndSelect
        EndIf
        Select value
          Case #VK_LEFT, #VK_DOWN : index - 1
          Case #VK_RIGHT, #VK_UP : index + 1
          Case #VK_PRIOR : index + jump
          Case #VK_NEXT : index - jump
          Case #VK_HOME : index = 0
          Case #VK_END : index = *c\count - 1
          Default : ProcedureReturn 0
        EndSelect
        If *c\hover >= 0 : *c\hover = -1 : AUI::CustomRedraw(chart) : EndIf ; ab jetzt gilt die Stelle der Tastatur
        Go(chart, *c, index) : Follow(chart, *c)
        ProcedureReturn 1
    EndSelect
    ProcedureReturn 0
  EndProcedure

  Procedure.l Events(chart.i, *c.CHART, event.l, value.l, x.f, y.f)
    Protected before.GLANCE, after.GLANCE, result
    Select event
      Case AUI::#Custom_Paint
        Paint(chart, *c, x, y)

      Case AUI::#Custom_Free
        DeleteMapElement(Known(), Str(chart))
        FreeStructure(*c)

      Default
        Survey(*c) ; was sich durch neue Werte verschiebt, war nicht der Benutzer
        Remember(*c, @before) : result = Act(chart, *c, event, value, x, y) : Remember(*c, @after)
        If before\start <> after\start Or before\stop <> after\stop Or before\scale <> after\scale Or before\movex <> after\movex Or before\movey <> after\movey
          CustomPost(chart, AUI::#Event_Zoom - #PB_EventType_FirstCustomValue)
        EndIf
    EndSelect
    ProcedureReturn result
  EndProcedure

  ; --- Öffentlich ---

  Procedure Fail(code)
    ErrorSet(code)
    ProcedureReturn 0
  EndProcedure

  ; Ausgabe: CHART, bei Fehler 0 mit Fehlercode
  Procedure Get(chart)
    Protected *c = AUI::CustomInfo(chart)
    If *c = 0 And AUI::LastError() <> AUI::#ErrorCode_None : ProcedureReturn 0 : EndIf
    If FindMapElement(Known(), Str(chart)) = 0 : ProcedureReturn Fail(AUI::#ErrorCode_WrongType) : EndIf
    ProcedureReturn *c
  EndProcedure

  ; Ebenso, dazu wird die Reihe die aktuelle
  Procedure GetSeries(chart, series)
    Protected *c.CHART = Get(chart)
    If *c = 0 : ProcedureReturn 0 : EndIf
    If series < 0 Or series >= ListSize(*c\series()) : ProcedureReturn Fail(AUI::#ErrorCode_InvalidIndex) : EndIf
    SelectElement(*c\series(), series)
    ProcedureReturn *c
  EndProcedure

  Procedure.i Create(parent, x.l, y.l, width.l, height.l, title$, type.l)
    Protected *c.CHART = AllocateStructure(CHART), chart
    If *c = 0 : ProcedureReturn Fail(AUI::#ErrorCode_OutOfMemory) : EndIf
    If type < #Type_Line Or type > #Type_BarHorizontalStacked : type = #Type_Line : EndIf
    *c\bars = Bool(type <> #Type_Line And type <> #Type_Pie)
    *c\across = Bool(type = #Type_BarHorizontal Or type = #Type_BarHorizontalStacked)
    *c\stacked = Bool(type = #Type_BarStacked Or type = #Type_BarHorizontalStacked)
    *c\type = type : *c\hover = -1 : *c\decimals = -1 : *c\dirty = 1 : *c\scale = 1
    chart = AUI::CustomCreate(parent, x, y, width, height, title$, AUI::#Role_Slider, @Events(), *c)
    If chart = 0 : FreeStructure(*c) : ProcedureReturn 0 : EndIf ; der Fehlercode bleibt
    Known(Str(chart)) = *c
    AUI::ControlSetRange(chart, 0, 0)
    Announce(chart, *c)
    ProcedureReturn chart
  EndProcedure

  Procedure.l SeriesAdd(chart, name$, color.l = #Color_Auto)
    Protected *c.CHART = Get(chart)
    If *c = 0 : ProcedureReturn 0 : EndIf
    If *c\type = #Type_Pie And ListSize(*c\series()) : ProcedureReturn Fail(AUI::#ErrorCode_WrongType) : EndIf
    LastElement(*c\series())
    If AddElement(*c\series()) = 0 : ProcedureReturn Fail(AUI::#ErrorCode_OutOfMemory) : EndIf
    *c\series()\name$ = name$ : *c\series()\color = color
    Changed(chart, *c, -1)
    ProcedureReturn ListSize(*c\series())
  EndProcedure

  Procedure.l SeriesSetColor(chart, series.l, color.l)
    Protected *c.CHART = Get(chart)
    If *c = 0 : ProcedureReturn 0 : EndIf
    If color <> #Color_Auto : color & $FFFFFF : EndIf
    If *c\type = #Type_Pie
      If series < 0 Or series >= #ValuesMax : ProcedureReturn Fail(AUI::#ErrorCode_InvalidIndex) : EndIf
      If series > ArraySize(*c\slice()) : ReDim *c\slice(series * 2) : EndIf
      *c\slice(series) = color + 1
    Else
      If GetSeries(chart, series) = 0 : ProcedureReturn 0 : EndIf
      *c\series()\color = color
    EndIf
    AUI::CustomRedraw(chart)
    ProcedureReturn 1
  EndProcedure

  Procedure.l SeriesSetValues(chart, series.l, Array values.d(1))
    Protected *c.CHART = GetSeries(chart, series), count = ArraySize(values()) + 1, i
    If *c = 0 : ProcedureReturn 0 : EndIf
    If count > #ValuesMax : ProcedureReturn Fail(AUI::#ErrorCode_InvalidIndex) : EndIf
    If count < 0 : count = 0 : EndIf
    If count > ArraySize(*c\series()\value()) + 1 : ReDim *c\series()\value(count - 1) : EndIf
    For i = 0 To count - 1 : *c\series()\value(i) = Usable(values(i)) : Next
    *c\series()\count = count
    Changed(chart, *c, -1)
    ProcedureReturn 1
  EndProcedure

  ; Setzt einen Wert der aktuellen Reihe, die dafür bei Bedarf länger wird
  Procedure Store(chart, *c.CHART, index, value.d)
    Protected i
    If index < 0 Or index >= #ValuesMax : ProcedureReturn Fail(AUI::#ErrorCode_InvalidIndex) : EndIf
    If index > ArraySize(*c\series()\value()) : ReDim *c\series()\value(index * 2 + 16) : EndIf
    For i = *c\series()\count To index - 1 : *c\series()\value(i) = NaN() : Next
    *c\series()\value(index) = Usable(value)
    If index >= *c\series()\count : *c\series()\count = index + 1 : EndIf
    Changed(chart, *c, index)
    ProcedureReturn 1
  EndProcedure

  Procedure.l ValueAdd(chart, series.l, value.d)
    Protected *c.CHART = GetSeries(chart, series)
    If *c = 0 : ProcedureReturn 0 : EndIf
    If Store(chart, *c, *c\series()\count, value) = 0 : ProcedureReturn 0 : EndIf
    SelectElement(*c\series(), series)
    ProcedureReturn *c\series()\count
  EndProcedure

  Procedure.l ValueSet(chart, series.l, index.l, value.d)
    Protected *c.CHART = GetSeries(chart, series)
    If *c = 0 : ProcedureReturn 0 : EndIf
    ProcedureReturn Store(chart, *c, index, value)
  EndProcedure

  Procedure.d ValueGet(chart, series.l, index.l)
    Protected *c.CHART = GetSeries(chart, series)
    If *c = 0 : ProcedureReturn NaN() : EndIf
    If index < 0 Or index >= *c\count : Fail(AUI::#ErrorCode_InvalidIndex) : ProcedureReturn NaN() : EndIf
    ProcedureReturn ValueAt(*c, index)
  EndProcedure

  Procedure.l ValueCount(chart)
    Protected *c.CHART = Get(chart)
    If *c = 0 : ProcedureReturn 0 : EndIf
    ProcedureReturn *c\count
  EndProcedure

  Procedure.s ValueText(chart, index.l)
    Protected *c.CHART = Get(chart)
    If *c = 0 : ProcedureReturn "" : EndIf
    If index < 0 Or index >= *c\count : Fail(AUI::#ErrorCode_InvalidIndex) : ProcedureReturn "" : EndIf
    ProcedureReturn Describe(*c, index)
  EndProcedure

  Procedure.l LabelSet(chart, index.l, text$)
    Protected *c.CHART = Get(chart)
    If *c = 0 : ProcedureReturn 0 : EndIf
    If index < 0 Or index >= #ValuesMax : ProcedureReturn Fail(AUI::#ErrorCode_InvalidIndex) : EndIf
    If index > ArraySize(*c\label$()) : ReDim *c\label$(index * 2 + 16) : EndIf
    *c\label$(index) = text$
    If index >= *c\labels : *c\labels = index + 1 : EndIf
    AUI::CustomRedraw(chart)
    If index = AUI::ControlGetValue(chart) : Announce(chart, *c) : EndIf
    ProcedureReturn 1
  EndProcedure

  Procedure.l RangeSet(chart, minimum.d, maximum.d)
    Protected *c.CHART = Get(chart)
    If *c = 0 : ProcedureReturn 0 : EndIf
    *c\fixed = 0
    If IsNAN(Usable(minimum)) = 0 And IsNAN(Usable(maximum)) = 0
      If minimum < maximum : *c\from = minimum : *c\till = maximum : *c\fixed = 1 : EndIf
    EndIf
    AUI::CustomRedraw(chart)
    ProcedureReturn 1
  EndProcedure

  Procedure.l FormatSet(chart, decimals.l, unit$)
    Protected *c.CHART = Get(chart)
    If *c = 0 : ProcedureReturn 0 : EndIf
    If decimals < 0 : decimals = -1 : ElseIf decimals > 12 : decimals = 12 : EndIf
    *c\decimals = decimals : *c\unit$ = unit$
    AUI::CustomRedraw(chart) : Announce(chart, *c)
    ProcedureReturn 1
  EndProcedure

  Procedure.l Clear(chart)
    Protected *c.CHART = Get(chart), i
    If *c = 0 : ProcedureReturn 0 : EndIf
    ClearList(*c\series())
    For i = 0 To ArraySize(*c\label$()) : *c\label$(i) = "" : Next
    For i = 0 To ArraySize(*c\slice()) : *c\slice(i) = 0 : Next
    *c\labels = 0 : *c\hover = -1 : *c\times = 0 : *c\zoomed = 0 : Turn(*c, 1, 0, 0)
    Changed(chart, *c, -1)
    ProcedureReturn 1
  EndProcedure

  ; Ausgabe: CHART, wenn es eine Zeitachse haben kann
  Procedure GetTimed(chart)
    Protected *c.CHART = Get(chart)
    If *c = 0 : ProcedureReturn 0 : EndIf
    If *c\type = #Type_Pie : ProcedureReturn Fail(AUI::#ErrorCode_WrongType) : EndIf
    ProcedureReturn *c
  EndProcedure

  Procedure.l TimeSet(chart, index.l, time.d)
    Protected *c.CHART = GetTimed(chart), i
    If *c = 0 : ProcedureReturn 0 : EndIf
    If index < 0 Or index >= #ValuesMax : ProcedureReturn Fail(AUI::#ErrorCode_InvalidIndex) : EndIf
    If index > ArraySize(*c\time()) : ReDim *c\time(index * 2 + 16) : EndIf
    For i = *c\times To index - 1 : *c\time(i) = NaN() : Next
    *c\time(index) = UsableTime(time)
    If index >= *c\times : *c\times = index + 1 : EndIf
    *c\dirty = 1 : AUI::CustomRedraw(chart)
    If index = AUI::ControlGetValue(chart) : Announce(chart, *c) : EndIf
    ProcedureReturn 1
  EndProcedure

  Procedure.l TimeSetValues(chart, Array times.d(1))
    Protected *c.CHART = GetTimed(chart), count = ArraySize(times()) + 1, i
    If *c = 0 : ProcedureReturn 0 : EndIf
    If count > #ValuesMax : ProcedureReturn Fail(AUI::#ErrorCode_InvalidIndex) : EndIf
    If count < 0 : count = 0 : EndIf
    If count > ArraySize(*c\time()) + 1 : ReDim *c\time(count - 1) : EndIf
    For i = 0 To count - 1 : *c\time(i) = UsableTime(times(i)) : Next
    *c\times = count
    *c\dirty = 1 : AUI::CustomRedraw(chart) : Announce(chart, *c)
    ProcedureReturn 1
  EndProcedure

  Procedure.d TimeGet(chart, index.l)
    Protected *c.CHART = GetTimed(chart)
    If *c = 0 : ProcedureReturn NaN() : EndIf
    If index < 0 Or index >= *c\count : Fail(AUI::#ErrorCode_InvalidIndex) : ProcedureReturn NaN() : EndIf
    ProcedureReturn TimeAt(*c, index)
  EndProcedure

  ; Ausgabe: CHART, wenn es einen Ausschnitt haben kann
  Procedure GetZoom(chart)
    Protected *c.CHART = Get(chart)
    If *c = 0 : ProcedureReturn 0 : EndIf
    If *c\type = #Type_Pie : ProcedureReturn Fail(AUI::#ErrorCode_WrongType) : EndIf
    Survey(*c) : Follow(chart, *c)
    ProcedureReturn *c
  EndProcedure

  Procedure.l ZoomEnable(chart, on.l)
    Protected *c.CHART = Get(chart)
    If *c = 0 : ProcedureReturn 0 : EndIf
    *c\zoomable = Bool(on) : *c\grabbed = 0
    If on = 0 And *c\scale > 1 : Turn(*c, 1, 0, 0) : AUI::CustomRedraw(chart) : EndIf ; der Kreis kommt sonst nicht zurück
    ProcedureReturn 1
  EndProcedure

  Procedure.l ZoomSet(chart, from.d, till.d)
    Protected *c.CHART = GetZoom(chart)
    If *c = 0 : ProcedureReturn 0 : EndIf
    If *c\count = 0 : ProcedureReturn Fail(AUI::#ErrorCode_InvalidIndex) : EndIf
    from = Usable(from) : till = Usable(till) : *c\grabbed = 0
    If IsNAN(from) Or IsNAN(till) : from = 1 : till = 0 : EndIf
    If from > till
      Section(*c, *c\first, *c\last)
    Else
      If *c\timed = 0 : till + 1 : EndIf ; die letzte Stelle gehört dazu
      Section(*c, from, till)
    EndIf
    *c\seen = AUI::ControlGetValue(chart) ; der Wunsch des Programms geht vor
    AUI::CustomRedraw(chart)
    ProcedureReturn 1
  EndProcedure

  Procedure.d ZoomFrom(chart)
    Protected *c.CHART = GetZoom(chart)
    If *c = 0 : ProcedureReturn 0 : EndIf
    ProcedureReturn *c\start
  EndProcedure

  Procedure.d ZoomTill(chart)
    Protected *c.CHART = GetZoom(chart)
    If *c = 0 : ProcedureReturn 0 : EndIf
    If *c\timed Or *c\count = 0 : ProcedureReturn *c\stop : EndIf
    ProcedureReturn *c\stop - 1
  EndProcedure
EndModule
