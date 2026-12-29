; Systemmonitor mit AsmUI, Aussehen wie die alte PBScript_Sysmon.exe
;
;   Übersetzen mit build.ps1 im Hauptordner oder hier in der IDE, das Programm landet im Ordner dist
;
; Gemessen wird in einem Arbeits-Thread, jede Messung kommt mit PostEvent() in die Hauptschleife.
; AsmUI wird nur von dort aus aufgerufen. Fast alle Controls sind selbst gezeichnet, siehe SysMonPB_Look.pbi.

EnableExplicit

CompilerIf #PB_Compiler_Thread = 0
  CompilerError "Bitte mit /THREAD übersetzen (Compiler-Optionen: Threadsicheres Executable)."
CompilerEndIf

XIncludeFile "..\lib\AsmUI\AsmUI_Svg.pbi"
XIncludeFile "SysMonPB_Data.pbi"
XIncludeFile "SysMonPB_Font.pbi"
XIncludeFile "SysMonPB_Look.pbi"

#Win = 0
#Title$ = "SysMonPB"
#GB = 1073741824.0
#MB = 1048576.0
#MinWidth = 1100                          ; schmaler bliebe von der Spalte "Process" nichts übrig
#MinHeight = 600
#ZoomSteps = "75,90,100,110,125,150,175,200,250,300"      ; Prozent
#Zooms = 10
#ThemeRepeat = 400                        ; ms je Design, wenn die Pfeiltaste festgehalten wird
#Spans = "1,5,15,60"                      ; Minuten, so weit reichen die Diagramme zurück
#Columns = 9
#Head = 28                                ; Höhe der Kopfzeile und der Zeilen in der Prozesstabelle
#Row = 19

Enumeration #PB_Event_FirstCustomValue
  #Event_Stats                            ; EventData() = *sysmon_stats, gibt die Hauptschleife frei
  #Event_Killed                           ; EventData() = *KILLJOB, ebenso
  #Event_Fullscreen                       ; Doppelklick
  #Event_Zoom                             ; Strg und Mausrad
  #Event_NextTheme                        ; Pfeil nach links oder rechts, EventData() = -1 oder 1
  #Event_Taskbar                          ; der Explorer ist neu gestartet
  #Event_Balloon                          ; Klick auf eine Warnung neben der Uhr
  #Event_Menu                             ; Rechtsklick neben der Tabelle, EventData() = 1 mit der Tastatur
EndEnumeration

Enumeration 1
  #Key_Find                               ; Strg+F
  #Key_Refresh                            ; F5
  #Key_Escape                             ; siehe EscapeKey()
  #Key_Fullscreen                         ; F11
  #Key_ZoomIn                             ; Strg+Plus
  #Key_ZoomOut                            ; Strg+Minus
  #Key_ZoomReset                          ; Strg+0
  #Key_Sort                               ; Strg+1 bis Strg+9 sortieren die Tabelle, muss zuletzt stehen
EndEnumeration

; Texte: Größe mal 100, dazu diese Flags
#Text_Dim = $10000
#Text_Semi = $20000
#Text_AtRight = $40000

Structure NOWCOL
  caption.i
  value.i
  bar.i
  note.i
EndStructure

Structure PROCROW
  pid.i
  name.s
  cpu.d : priv.d : ws.d : threads.d : handles.d : rd.d : wr.d
  key.d                                   ; danach wird sortiert
  text.s
EndStructure

Structure INFOROW
  name.s
  value.s
  top.f : height.f                        ; zuletzt gezeichnet
EndStructure

Structure KILLJOB
  in.sysmon_kill
  out.sysmon_killed
  ok.i
EndStructure

; dieselben Einträge stehen im Menü der Tabelle, der Diagramme und in dem für den Rest des Fensters
Structure COMMONMENU
  refresh.i
  print.i
  find.i
  reset.i
  csv.i
  likeTm.i
  span.i
  spanStep.i[4]
  alerts.i
  alertCpu.i
  alertMem.i
  alertDrive.i
  language.i
  zoom.i
  zoomIn.i
  zoomOut.i
  zoomStep.i[#Zooms]
  english.i
  german.i
  onTop.i
  tray.i
  admin.i
EndStructure

Global gView, gStatus, gThemeLabel, gTheme, gThemeMenu, gFrame, gPanel, gInfo, gPick, gKill, gTable, gBar
Global gShade, gYes, gNo, gDialog, gDialogText.s, gDialogPid, gDialogName.s
Global Dim gThemeItem(#ThemeCount - 1), gThemeIndex
Global Dim gNow.NOWCOL(5)                 ; 5 = GPU, nur in den einfachen Designs

Global gCpu.CHART, gMem.CHART, gNet.CHART, gDisk.CHART, gClocks.CHART, gAct.CHART, gGpu.CHART
Global mCpu.CHARTDATA, mMem.CHARTDATA, mNet.CHARTDATA     ; ganzer Rechner, läuft immer mit
Global pCpu.CHARTDATA, pMem.CHARTDATA, pNet.CHARTDATA     ; gewählter Prozess
Global dDisk.CHARTDATA, dClocks.CHARTDATA, mAct.CHARTDATA, mGpu.CHARTDATA, mTraffic.CHARTDATA      ; mTraffic steht nur in der CSV-Datei

Global gKeyFocus                          ; 1 = zuletzt ging es mit der Tabulatortaste weiter, 0 = mit der Maus
Global gTab, gTabFocus, Dim gTabX.f(5), gTabs = 4      ; Reiter 5 gibt es nur mit einer GPU, deren Last Windows zählt
Global Dim gRows.PROCROW(0), gRowCount, gSortBy = 2, gSortDown = 1, gHotRow = -1, gTableScroll.SCROLL
Global gMark = -2                         ; PID der markierten Zeile, -2 = keine
Global Dim gWidth(#Columns - 1)           ; vom Benutzer gezogene Breite, 0 = die übliche
Global Dim gCol.f(#Columns - 1)           ; so breit sind die Spalten gerade
Global Dim gHead.f(#Columns - 1), gArrow.f, gCellSize.f = 11      ; so breit müssen sie für Überschrift und Pfeil sein; Breite des Pfeils
Global gDrag, gDragX.f, gDragLeft.f, gDragRight.f     ; gezogen wird am linken Rand dieser Spalte, 0 = nichts
Global gTabsHidden, gOldView, gTableNarrow, gFullscreen, gBefore.WINDOWPLACEMENT, gBeforeStyle, gEscape, gMenuOpen, gMenuClosed.q
Global gFind, gFindLabel, gFinding, gFilter.s
Global gRowMenu, gMainMenu, gOpen, gCopyName, gCopyPid, gEndTree, Dim gCommon.COMMONMENU(2)
Global gPanelMenu, gCopyImage, gSaveImage, gMenuPanel, Dim gArea.RECT(3)      ; die vier Bereiche mit Diagrammen, 3 = unten links
Global gAsked.q                           ; wann zuletzt gemessen wurde
Global *gLast.sysmon_stats, gLeave
Global gOnTop, gTrayWanted = 1            ; immer im Vordergrund; Symbol neben der Uhr, siehe SysMonPB_Tray.pbi
Global gTaskbarCreated                    ; so meldet sich ein neu gestarteter Explorer
Global gAlertCpu = 1, gAlertMem = 1, gAlertDrive = 1, gAlertCpuAt = 90, gAlertCpuFor = 60, gAlertMemAt = 95, gAlertFree = 5      ; siehe SysMonPB_Alerts.pbi
Global gAlertBlink                        ; eine Warnung kam, während das Fenster minimiert war: Das Symbol neben der Uhr blinkt, bis es wieder offen ist
Global gAlertText.s                       ; so steht die Warnung in der Zeile oben
Global gLikeTm                            ; CPU und Speicher so zählen wie der Task-Manager
Global gStatusText.s = "Asking Windows for the figures..."        ; englisch oder schon übersetzt, siehe ShowStatus()
Global NewList gInfoRows.INFOROW(), gInfoScroll.SCROLL, gInfoHot = -1

Global gSelPid = -1, gSelName.s           ; was die Diagramme zeigen, -1 = der ganze Rechner
Global gFootLeft.s, gFootRight.s
Global gReadings, gTick = CreateSemaphore(), gBusy, gQuit, gWorker, gKillThread

; ---------------------------------------------------------------- Formatierung

Procedure.s GB(v.q)
  ProcedureReturn Num(v / #GB, 1) + " GB"
EndProcedure

Procedure.s Rate(v.d)
  If v >= #MB : ProcedureReturn Num(v / #MB, 1) + " MB/s" : EndIf
  ProcedureReturn Num(v / 1024.0, 1) + " KB/s"
EndProcedure

Procedure.s Uptime(s.q)
  Protected d = s / 86400, h = (s % 86400) / 3600, m = (s % 3600) / 60
  If d > 0 : ProcedureReturn Str(d) + "d " + Str(h) + "h " + Str(m) + "m" : EndIf
  ProcedureReturn Str(h) + "h " + Str(m) + "m"
EndProcedure

Procedure SetText(control, text.s)
  If AUI::ControlGetText(control) <> text : AUI::ControlSetText(control, text) : EndIf
EndProcedure

Procedure ShowStatus(text.s)
  gStatusText = text
  SetText(gStatus, Tr(text))
EndProcedure


; Breite und Höhe des Fensters in den Einheiten des Programms: Je größer der Zoom, desto weniger passen hinein
Procedure WinW()
  ProcedureReturn WindowWidth(#Win) * 100 / gZoom
EndProcedure

Procedure WinH()
  ProcedureReturn WindowHeight(#Win) * 100 / gZoom
EndProcedure

Declare ZoomFits(percent)
Declare ShowZoom()

; der Bereich unten links: Speicherplatz, CPU, Takt, Laufwerke, GPU. In allen Designs liegen sie übereinander
Procedure PlaceTabs(x, y, w, h)
  PlaceControl(gDisk\handle, x, y, w, h) : PlaceControl(gInfo, x, y, w, h) : PlaceControl(gClocks\handle, x, y, w, h)
  PlaceControl(gAct\handle, x, y, w, h) : PlaceControl(gGpu\handle, x, y, w, h)
EndProcedure

Procedure ShowTabs()
  ShowControl(gDisk\handle, Bool(gTab = 0 And gTabsHidden = 0)) : ShowControl(gInfo, Bool(gTab = 1 And gTabsHidden = 0))
  ShowControl(gClocks\handle, Bool(gTab = 2 And gTabsHidden = 0)) : ShowControl(gAct\handle, Bool(gTab = 3 And gTabsHidden = 0))
  ShowControl(gGpu\handle, Bool(gTab = 4 And gTabsHidden = 0))
EndProcedure

; die Spalte GPU in der Reihe "Jetzt"
Procedure ShowGpuNow(on)
  on = Bool(on And gTabs > 4 And th\steam = 0 And th\ship = 0)
  ShowControl(gNow(5)\caption, on) : ShowControl(gNow(5)\value, on) : ShowControl(gNow(5)\bar, on) : ShowControl(gNow(5)\note, on)
EndProcedure

XIncludeFile "SysMonPB_Steam.pbi"
XIncludeFile "SysMonPB_Ship.pbi"
XIncludeFile "SysMonPB_Hud.pbi"
XIncludeFile "SysMonPB_Bio.pbi"
XIncludeFile "SysMonPB_Kit.pbi"
XIncludeFile "SysMonPB_Sub.pbi"
XIncludeFile "SysMonPB_Fly.pbi"
XIncludeFile "SysMonPB_Audio.pbi"
XIncludeFile "SysMonPB_Hand.pbi"
XIncludeFile "SysMonPB_Blue.pbi"
XIncludeFile "SysMonPB_Note.pbi"
XIncludeFile "SysMonPB_Kids.pbi"

; ---------------------------------------------------------------- kleine Controls

Procedure.l TextProc(control.i, info.i, event.l, value.l, x.f, y.f)
  Protected color.l = th\text, font = gFontUi, flags = AUI::#Text_Top, hundredths = info & $FFFF, size.f = hundredths / 100.0
  If event = AUI::#Custom_Paint
    If info & #Text_Dim : color = th\dim : EndIf
    If info & #Text_Semi : font = gFontSemi : EndIf
    If info & #Text_AtRight : flags | AUI::#Text_Right : EndIf
    Select SteamTextKind(control)
      Case 1 : flags | AUI::#Text_Center : color = RGB(58, 35, 22) : font = gFontSemi : size = x * 0.145 : If size > 26 : size = 26 : EndIf
      Case 2 : flags | AUI::#Text_Center : If info & #Text_Semi = 0 : size = 10 : EndIf
    EndSelect
    Put(0, 0, x, y + 4, AUI::ControlGetText(control), color, flags, size, font)
  EndIf
EndProcedure

Procedure TextCreate(text.s, style)
  ProcedureReturn AUI::CustomCreate(gView, 0, 0, 0, 0, text, AUI::#Role_Text, @TextProc(), style)
EndProcedure

Procedure.l ProgressProc(control.i, info.i, event.l, value.l, x.f, y.f)
  Protected round.f = 2.5, inner.f = 1.5
  If th\radius = 0 : round = 0 : inner = 0 : EndIf
  If event = AUI::#Custom_Paint
    AUI::PaintBox(0, 0, x, y, th\bg3, round, 0)
    AUI::PaintBox(1, 1, (x - 2) * AUI::ControlGetValue(control) / 100, y - 2, th\accent, inner, 0)
    AUI::PaintBox(0, 0, x, y, th\border, round, Hair())
  EndIf
EndProcedure

Procedure.l FrameProc(control.i, info.i, event.l, value.l, x.f, y.f)
  Protected width.f
  If event = AUI::#Custom_Paint
    width = Wide(Tr("Now"), 0, 11, gFontUi)
    AUI::PaintBox(0, 7 - th\lift, x, y - 7 + th\lift, th\border, th\radius, Hair())
    AUI::PaintBox(7, 6 - th\lift, width + 8 - th\lift, 3, th\bg2, 0, 0)
    Put(11, 0, width + 8, 19, Tr("Now"), th\dim, AUI::#Text_Top, 11, gFontUi)
  EndIf
EndProcedure

; die Auswahl des Designs
Procedure.l ThemeProc(control.i, info.i, event.l, value.l, x.f, y.f)
  Protected line.l = th\border, ink.l
  Select event
    Case AUI::#Custom_Paint
      If AUI::CustomState(control) & AUI::#State_Focused : line = th\focus : EndIf
      AUI::PaintBox(0, 0, x, y, th\bg, th\radius, 0)
      AUI::PaintBox(0, 0, x, y, line, th\radius, Hair())
      ink = th\text
      If th\steam : Brass(0, 0, x, y, Bool(AUI::CustomState(control) & AUI::#State_Hover)) : ink = #BrassInk : AUI::PaintFocus() : EndIf
      If th\ship
        line = th\accent : If th\ship = #Ship_Freighter : line = RGB(196, 188, 168) : ink = RGB(30, 26, 20) : ElseIf ShipHollow() = 0 : ink = th\onaccent : EndIf
        ShipButton(x, y, line, Bool(AUI::CustomState(control) & AUI::#State_Hover)) : AUI::PaintFocus()
      EndIf
      Put(13, 0, x - 34, y - 1, Tr(gThemes(gThemeIndex)\name), ink, 0, 11, gFontUi)
      AUI::PathMove(x - 16, 10.5) : AUI::PathLine(x - 12.5, 14) : AUI::PathLine(x - 9, 10.5) : AUI::PathStroke(ink, 1.8)
    Case AUI::#Custom_MouseMove : AUI::CustomSetCursor(control, AUI::#Cursor_Hand)
    Case AUI::#Custom_MouseDown : gClickUsed = 1
  EndSelect
EndProcedure

; rot, 9,35 groß; Ja und Nein im Dialog zeichnet ButtonProc
Procedure.l KillProc(control.i, info.i, event.l, value.l, x.f, y.f)
  Protected back.l = th\red, front.l = th\onred
  Select event
    Case AUI::#Custom_Paint
      If AUI::CustomState(control) & AUI::#State_Disabled
        back = Half(back, th\bg2) : front = Half(front, th\bg2)      ; der ganze Knopf ist halb durchsichtig
      ElseIf AUI::CustomState(control) & AUI::#State_Hover
        back = RGB(255, Green(back) * 1.12, Blue(back) * 1.12)
      EndIf
      If th\ship
        ShipButton(x, y, back, 0) : If ShipHollow() : front = th\text : EndIf
      Else
        AUI::PaintBox(0, 0, x, y, back, th\radius, 0)
      EndIf
      If th\steam : AUI::PaintBox(0, 0, x, y, th\accent, th\radius, 1.5) : EndIf
      Put(0, 0, x, y, AUI::ControlGetText(control), front, AUI::#Text_Center, 9.35, gFontUi)
      AUI::PaintFocus()
    Case AUI::#Custom_MouseMove : AUI::CustomSetCursor(control, AUI::#Cursor_Hand)
    Case AUI::#Custom_MouseDown : gClickUsed = 1
  EndSelect
EndProcedure

Procedure.l StatusBarProc(control.i, info.i, event.l, value.l, x.f, y.f)
  Protected radius.f = th\radius - 1
  If radius < 0 : radius = 0 : EndIf
  If event = AUI::#Custom_Paint And th\ship
    ShipFooter(x, y)
  ElseIf event = AUI::#Custom_Paint
    AUI::PaintBox(0, Snap(0), x, Hair(), th\border, 0, 0)
    AUI::PaintBox(2, 3, x - 146, 17, th\border, radius, Hair())
    AUI::PaintBox(x - 142, 3, 140, 17, th\border, radius, Hair())
    Put(11, 3, x - 164, 17, gFootLeft, th\dim, 0, 9.9, gFontUi)
    Put(x - 142, 3, 131.7, 17, gFootRight, th\dim, AUI::#Text_Right, 9.9, gFontUi)
  EndIf
EndProcedure

Procedure ShowFoot(left.s, right.s)
  gFootLeft = left : gFootRight = right
  SetText(gBar, left + ", " + right)
EndProcedure

; ---------------------------------------------------------------- Reiter

Declare ShowPanel()
#TabNames = "Disk space,CPU,Clocks,Drives,GPU"

Procedure ShowTab(index)
  gTab = index
  ShowTabs()
  AUI::ControlSetText(gPanel, Tr(StringField(#TabNames, index + 1, ",")) + Tr(", tab ") + Str(index + 1) + Tr(" of ") + Str(gTabs))
  AUI::CustomRedraw(gPanel)
  ShowPanel()
EndProcedure

Procedure.l PanelProc(control.i, info.i, event.l, value.l, x.f, y.f)
  Protected i, left.f = 1, width.f, color.l, text.s, pad.f = 26, all.f, size.f = 11
  Select event
    Case AUI::#Custom_Paint
      For i = 1 To gTabs : all + Wide(Tr(StringField(#TabNames, i, ",")), 0, 11, gFontUi) + 2 : Next
      If all + gTabs * pad > x - 2 : pad = (x - 2 - all) / gTabs : EndIf      ; schmal: Die Reiter rücken zusammen
      If pad < 7 : size = 11 * (x - 2 - gTabs * 9) / (all - gTabs * 2) : pad = 7 : EndIf      ; reicht das nicht, wird die Schrift kleiner
      If th\steam : AUI::PaintBox(0, 0, x, y, th\bg, 0, 0) : EndIf
      If gHand = 0 : AUI::PaintBox(0, 0, x, y, th\border, th\radius, Hair()) : EndIf
      AUI::PaintBox(1, Snap(1 + th\tab), x - 2, Hair(), th\border, 0, 0)
      For i = 0 To gTabs - 1
        text = Tr(StringField(#TabNames, i + 1, ","))
        width = Wide(text, 0, size, gFontUi) + pad : gTabX(i) = left : color = th\dim
        If i = gTab
          color = th\text
          AUI::PaintClip(left, 1, width, th\tab)
          AUI::PaintBox(left, 1, width, 32, th\bg3, th\radius, 0)
          AUI::PaintBox(left, 1, width, 32, th\border, th\radius, Hair())
          If th\steam : Brass(left, 1, width, th\tab, 0) : color = #BrassInk : EndIf
          If th\ship > 1 And th\ship <> #Ship_Hud : color = ShipHead(left, 1, width, th\tab) : EndIf
          AUI::PaintClip(0, 0, x, y)
        EndIf
        Put(left + pad / 2, 1 - th\lift, width - pad / 2 + 4, 24, text, color, 0, size, gFontUi)
        If i = gTab And AUI::CustomState(control) & AUI::#State_Focused And gTabFocus : AUI::PaintBox(left + 3, 4, width - 6, th\tab - 5, th\focus, 3, Hair()) : EndIf
        left + width + 2
      Next
      gTabX(gTabs) = left
    Case AUI::#Custom_MouseMove
      If y < th\tab + 2 And x < gTabX(gTabs) : AUI::CustomSetCursor(control, AUI::#Cursor_Hand) : Else : AUI::CustomSetCursor(control, AUI::#Cursor_Arrow) : EndIf
    Case AUI::#Custom_MouseDown
      gTabFocus = 0
      For i = 0 To gTabs - 1
        If y < th\tab + 2 And x >= gTabX(i) And x < gTabX(i + 1) - 2 : gClickUsed = 1 : ShowTab(i) : EndIf
      Next
      ProcedureReturn 1
    Case AUI::#Custom_KeyDown
      gTabFocus = 1
      Select value
        Case #VK_LEFT : ShowTab((gTab + gTabs - 1) % gTabs) : ProcedureReturn 1
        Case #VK_RIGHT : ShowTab((gTab + 1) % gTabs) : ProcedureReturn 1
      EndSelect
    Case AUI::#Custom_Menu : ShowPanelMenu(control, value) : ProcedureReturn 1
    Case AUI::#Custom_KeyUp
      If gTabFocus = 0 And value = #VK_TAB : gTabFocus = 1 : AUI::CustomRedraw(control) : EndIf
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Reiter CPU: Eigenschaft und Wert

; bricht einen Text wie der Browser an Leerzeichen um. Ausgabe: Zahl der Zeilen
Procedure WrapLines(text.s, width.f)
  Protected i, n = CountString(text, " ") + 1, lines = 1, line.s, word.s
  For i = 1 To n
    word = StringField(text, i, " ")
    If line <> "" And Wide(line + " " + word, 0, 11, gFontUi) > width : lines + 1 : line = word : Else : line = LTrim(line + " " + word) : EndIf
  Next
  ProcedureReturn lines
EndProcedure

Procedure.l InfoProc(control.i, info.i, event.l, value.l, x.f, y.f)
  Protected w.f, first.f, top.f, lines, n, row, color.l, i, pass, sel, height.f = AUI::CustomHeight(control), width.f = AUI::CustomWidth(control)
  Protected bar = Bool(gInfoScroll\content > gInfoScroll\view And gInfoScroll\view > 0)
  Select event
    Case AUI::#Custom_Paint
      If AUI::CustomState(control) & AUI::#State_Hover = 0 : gInfoHot = -1 : EndIf
      sel = AUI::ControlGetValue(control)
      If th\steam : AUI::PaintBox(0, 0, x, y, th\bg, 0, 0) : EndIf
      For pass = 1 To 2                    ; braucht es eine Leiste, wird es schmaler und bricht anders um
        w = x - 2 : If pass = 2 : w - #Bar : EndIf
        first = Round((w - 1) * 0.2875, #PB_Round_Nearest) : If first < 114 : first = 114 : EndIf
        top = 28
        ForEach gInfoRows()
          lines = WrapLines(gInfoRows()\name, first - 21) : n = WrapLines(gInfoRows()\value, w - first - 21) : If n > lines : lines = n : EndIf
          gInfoRows()\top = top : gInfoRows()\height = 13 + 15 * lines : top + gInfoRows()\height
        Next
        gInfoScroll\content = top + 1 : gInfoScroll\view = y - 2
        If gInfoScroll\content <= gInfoScroll\view : Break : EndIf
      Next
      ScrollTo(@gInfoScroll, gInfoScroll\pos)
      AUI::PaintClip(1, 1, w, y - 2)
      top = 1 - gInfoScroll\pos
      Put(11.7, top, first - 15, 28, Tr("Property"), th\dim, 0, 11, gFontSemi)
      Put(first + 11.7, top, w - first - 15, 28, Tr("Value"), th\dim, 0, 11, gFontSemi)
      GridH(1, 1 + w, top + 0.5, th\border)
      ForEach gInfoRows()
        row = ListIndex(gInfoRows()) : top = 1 - gInfoScroll\pos + gInfoRows()\top : color = th\text
        If row = sel
          AUI::PaintBox(1, top, w, gInfoRows()\height, th\accent, 0, 0) : color = th\onaccent
        ElseIf row = gInfoHot
          AUI::PaintBox(1, top, w, gInfoRows()\height, th\bg3, 0, 0)
        EndIf
        GridH(1, 1 + w, top + 0.5, th\border)
        Put(11.7, top, first - 17, gInfoRows()\height, gInfoRows()\name, color, AUI::#Text_Wrap, 11, gFontUi)
        Put(first + 11.7, top, w - first - 17, gInfoRows()\height, gInfoRows()\value, color, AUI::#Text_Wrap, 11, gFontUi)
        i = top + gInfoRows()\height
      Next
      GridH(1, 1 + w, i + 0.5, th\border)
      top = 1 - gInfoScroll\pos : If i > y : i = y : EndIf
      AUI::PaintBox(1, top, Hair(), i - top, th\border, 0, 0)
      AUI::PaintBox(Snap(first + 1), top, Hair(), i - top, th\border, 0, 0)
      AUI::PaintBox(Snap(w), top, Hair(), i - top, th\border, 0, 0)
      AUI::PaintClip(0, 0, x, y)
      If gInfoScroll\content > gInfoScroll\view : ScrollPaint(@gInfoScroll, x - 1 - #Bar, 1, y - 2) : EndIf
      AUI::PaintBox(0, 0, x, y, th\border, th\radius, Hair())
      AUI::PaintFocus()
    Case AUI::#Custom_MouseDown
      gClickUsed = 1
      If bar And x >= width - 1 - #Bar
        ScrollPress(@gInfoScroll, y - 1, height - 2)
      Else
        ForEach gInfoRows()
          top = 1 - gInfoScroll\pos + gInfoRows()\top
          If y >= top And y < top + gInfoRows()\height : AUI::CustomChange(control, ListIndex(gInfoRows())) : Break : EndIf
        Next
      EndIf
      AUI::CustomRedraw(control)
      ProcedureReturn 1
    Case AUI::#Custom_MouseMove
      If value And gInfoScroll\grab >= 0
        ScrollDrag(@gInfoScroll, y - 1, height - 2) : AUI::CustomRedraw(control)
      Else
        row = -1
        If bar = 0 Or x < width - 1 - #Bar
          ForEach gInfoRows()
            top = 1 - gInfoScroll\pos + gInfoRows()\top
            If y >= top And y < top + gInfoRows()\height : row = ListIndex(gInfoRows()) : Break : EndIf
          Next
        EndIf
        If row <> gInfoHot : gInfoHot = row : AUI::CustomRedraw(control) : EndIf
      EndIf
    Case AUI::#Custom_MouseUp, AUI::#Custom_MouseCancel : gInfoScroll\grab = -1
    Case AUI::#Custom_Menu : ShowPanelMenu(control, value) : ProcedureReturn 1
    Case AUI::#Custom_MouseWheel
      ScrollTo(@gInfoScroll, gInfoScroll\pos - value / 1.2) : AUI::CustomRedraw(control)
      ProcedureReturn 1
    Case AUI::#Custom_Row
      If SelectElement(gInfoRows(), value)
        AUI::CustomRow(gInfoRows()\name + ": " + gInfoRows()\value, 1, 1 - gInfoScroll\pos + gInfoRows()\top, width - 2, gInfoRows()\height)
      EndIf
    Case AUI::#Custom_RowShow
      If SelectElement(gInfoRows(), value)
        If gInfoRows()\top < gInfoScroll\pos : ScrollTo(@gInfoScroll, gInfoRows()\top) : EndIf
        If gInfoRows()\top + gInfoRows()\height > gInfoScroll\pos + gInfoScroll\view : ScrollTo(@gInfoScroll, gInfoRows()\top + gInfoRows()\height + 1 - gInfoScroll\view) : EndIf
        AUI::CustomRedraw(control)
      EndIf
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Prozesstabelle

Procedure.s ColumnName(column)
  If column = 3 And gLikeTm : ProcedureReturn Tr("Memory MB") : EndIf
  ProcedureReturn Tr(StringField("Process,PID,CPU %,Private MB,Working set MB,Threads,Handles,Read KB/s,Write KB/s", column + 1, ","))
EndProcedure

; Überschrift im Fenster: Die Spaceship-Designs haben breitere Schriften, eine schmale Tabelle zeigt dort Kurzformen
Procedure.s HeadName(column)
  If th\ship And gTableNarrow
    If gGerman : ProcedureReturn StringField("Prozess,PID,CPU %,Priv. MB,Arb. MB,Thr.,Hnd.,Les. KB/s,Schr. KB/s", column + 1, ",") : EndIf
    ProcedureReturn StringField("Process,PID,CPU %,Priv. MB,WS MB,Thr.,Hnd.,R KB/s,W KB/s", column + 1, ",")
  EndIf
  ProcedureReturn ColumnName(column)
EndProcedure

; die üblichen Breiten, die erste Spalte bekommt den Rest
Procedure DefaultWidth(column)
  If gGerman : ProcedureReturn Val(StringField("0,60,66,80,100,64,64,84,98", column + 1, ",")) : EndIf
  ProcedureReturn Val(StringField("0,60,66,80,100,64,64,76,76", column + 1, ","))
EndProcedure

#Narrow = 30                              ; schmaler lässt sich keine Spalte ziehen
#First = 60

; Platz für jede Überschrift samt Pfeil, je nach Schrift und Sprache. Geht nur beim Zeichnen
Procedure MeasureHead()
  Protected i, least.f
  gArrow = Round(Wide(" ▼", 0, gCellSize, gFontSemi), #PB_Round_Up)
  For i = 0 To #Columns - 1 : gHead(i) = Round(Wide(HeadName(i), 0, gCellSize, gFontSemi) + 0.5, #PB_Round_Up) + gArrow + 16 : Next
  If th\ship                              ; kurze Überschriften: Dort bestimmen die Zahlen den Platz
    least = Round(Wide("000000", 0, gCellSize, gFontNum), #PB_Round_Up) + gArrow + 12
    If gHead(1) < least : gHead(1) = least : EndIf
    If gHead(6) < least : gHead(6) = least : EndIf
  EndIf
EndProcedure

; Verteilt die Breite auf die Spalten, das Ergebnis steht in gCol(). Wird es eng, geben sie zuerst den Platz ab,
; den ihre Überschrift nicht braucht. Der Pfeil bleibt in jedem Fall zu sehen
; Im Flugdisplay ist die Liste so klein, dass nur die ersten vier hineinpassen
Procedure Columns(width.f)
  Protected i, sum.f, least.f, part.f, first.f = #First, Dim need.f(#Columns - 1), last = #Columns - 1
  If th\ship = #Ship_Hud And width < 430 : last = 3 : For i = 4 To #Columns - 1 : gCol(i) = 0 : Next : EndIf
  width - 2 : If gTableScroll\content > gTableScroll\view : width - #Bar : EndIf
  If gSortBy = 0 And gHead(0) > first : first = gHead(0) : EndIf
  For i = 1 To last
    gCol(i) = gWidth(i) : If gWidth(i) = 0 : gCol(i) = DefaultWidth(i) : EndIf
    If gCol(i) < gHead(i) : gCol(i) = gHead(i) : EndIf
    need(i) = gHead(i) : If i <> gSortBy : need(i) - gArrow : EndIf
    sum + gCol(i) : least + need(i)
  Next
  If width - sum < first
    If least <= width - first
      If sum > least : part = (width - first - least) / (sum - least) : EndIf
      sum = 0
      For i = 1 To last : gCol(i) = Int(need(i) + (gCol(i) - need(i)) * part) : sum + gCol(i) : Next
    Else
      part = (width - first) / least : sum = 0
      For i = 1 To last : gCol(i) = Int(need(i) * part) : sum + gCol(i) : Next
    EndIf
  EndIf
  gCol(0) = width - sum
EndProcedure

; Spalte, deren linker Rand unter der Maus liegt, 0 = keine
Procedure ColumnEdge(x.f, y.f)
  Protected i, left.f = 1
  If y >= 1 + #Head : ProcedureReturn 0 : EndIf
  For i = 1 To #Columns - 1
    left + gCol(i - 1)
    If gCol(i) > 0 And Abs(x - left) <= 4 : ProcedureReturn i : EndIf
  Next
  ProcedureReturn 0
EndProcedure

; der Rand folgt der Maus: Was links dazukommt, fehlt rechts
Procedure DragColumn(x.f)
  Protected move.f = x - gDragX, i, least.f = gHead(gDrag - 1)
  If gDragLeft + move < least : move = least - gDragLeft : EndIf
  If gDragRight - move < gHead(gDrag) : move = gDragRight - gHead(gDrag) : EndIf
  For i = 1 To #Columns - 1 : gWidth(i) = gCol(i) : Next
  If gDrag > 1 : gWidth(gDrag - 1) = gDragLeft + move : EndIf
  gWidth(gDrag) = gDragRight - move
EndProcedure

Procedure.s CellText(*r.PROCROW, column)
  Select column
    Case 0 : ProcedureReturn *r\name
    Case 1 : If *r\pid < 0 : ProcedureReturn "" : EndIf : ProcedureReturn Str(*r\pid)
    Case 2 : ProcedureReturn Num(*r\cpu, 1)
    Case 3 : ProcedureReturn Num(*r\priv, 1)
    Case 4 : ProcedureReturn Num(*r\ws, 1)
    Case 5 : ProcedureReturn Num(*r\threads, 0)
    Case 6 : ProcedureReturn Num(*r\handles, 0)
    Case 7 : ProcedureReturn Num(*r\rd, 1)
  EndSelect
  ProcedureReturn Num(*r\wr, 1)
EndProcedure

; Zeile 0 ist der ganze Rechner und bleibt oben. Bei gleichem Wert entscheidet die PID, sonst sprängen die Zeilen
Procedure SortRows()
  Protected i, v.d, order = #PB_Sort_Ascending
  If gRowCount < 3 : ProcedureReturn : EndIf
  If gSortDown : order = #PB_Sort_Descending : EndIf
  For i = 1 To gRowCount - 1
    With gRows(i)
      Select gSortBy
        Case 0 : \text = LCase(\name) + Chr(1) + RSet(Str(\pid), 10, "0")
        Case 1 : v = 0
        Case 2 : v = \cpu
        Case 3 : v = \priv
        Case 4 : v = \ws
        Case 5 : v = \threads
        Case 6 : v = \handles
        Case 7 : v = \rd
        Case 8 : v = \wr
      EndSelect
      \key = Round(v * 10, #PB_Round_Nearest) * 1000000 + \pid
    EndWith
  Next
  If gSortBy = 0
    SortStructuredArray(gRows(), order, OffsetOf(PROCROW\text), #PB_String, 1, gRowCount - 1)
  Else
    SortStructuredArray(gRows(), order, OffsetOf(PROCROW\key), #PB_Double, 1, gRowCount - 1)
  EndIf
EndProcedure

; merkt sich, welcher Prozess markiert ist, bevor die Zeilen sich verschieben
Procedure KeepMark()
  Protected row = AUI::ControlGetValue(gTable)
  If row >= 0 And row < gRowCount : gMark = gRows(row)\pid : EndIf
EndProcedure

; und markiert ihn wieder. Blendet die Suche ihn aus, bleibt er gemerkt
Procedure MarkRow()
  Protected i, row = -1
  For i = 0 To gRowCount - 1
    If gRows(i)\pid = gMark : row = i : Break : EndIf
  Next
  If AUI::ControlGetValue(gTable) <> row : AUI::ControlSetValue(gTable, row) : EndIf
EndProcedure

Procedure SortBy(column)
  KeepMark()
  If gSortBy = column : gSortDown = 1 - gSortDown : Else : gSortBy = column : gSortDown = 0 : EndIf
  SortRows()
  MarkRow()
  AUI::CustomSetRowCount(gTable, gRowCount)
  AUI::CustomRedraw(gTable)
EndProcedure

Procedure TableRowAt(x.f, y.f, width.f)
  Protected row
  If y < 1 + #Head Or x < 1 Or (gTableScroll\content > gTableScroll\view And x >= width - 1 - #Bar) : ProcedureReturn -1 : EndIf
  row = Int((y - 1 - #Head + gTableScroll\pos) / #Row)
  If row >= gRowCount : row = -1 : EndIf
  ProcedureReturn row
EndProcedure

Declare PrepareRowMenu()

XIncludeFile "SysMonPB_Tips.pbi"

Procedure.l TableProc(control.i, info.i, event.l, value.l, x.f, y.f)
  Protected head.l, most.d                 ; Schrift der Kopfzeile; größte CPU-Last eines Prozesses
  Protected i, row, left.f, cw.f, top.f, sel, front.l, text.s, border.l, inner.f, part.f
  Protected width.f = AUI::CustomWidth(control), height.f = AUI::CustomHeight(control)
  gTableScroll\view = height - 2 : gTableScroll\content = #Head + gRowCount * #Row
  Columns(width)
  Select event
    Case AUI::#Custom_Paint
      If AUI::CustomState(control) & AUI::#State_Hover = 0 : gHotRow = -1 : EndIf
      ScrollTo(@gTableScroll, gTableScroll\pos)
      gTableNarrow = Bool(x < 900) : gCellSize = 11 : If th\ship And x < 700 : gCellSize = 9.5 : If th\font = "Segoe Print" Or th\font = "Ink Free" Or (th\font = "Consolas" And x < 500) : gCellSize = 8.8 : EndIf : EndIf
      MeasureHead() : Columns(width)
      inner = x - 2 : If gTableScroll\content > gTableScroll\view : inner - #Bar : EndIf
      sel = AUI::ControlGetValue(control)
      If th\ship = 0 : AUI::PaintBox(0, 0, x, y, th\bg, th\radius, 0) : EndIf
      If th\ship : For row = 1 To gRowCount - 1 : If gRows(row)\cpu > most : most = gRows(row)\cpu : EndIf : Next : EndIf
      AUI::PaintClip(1, 1 + #Head, inner, y - 2 - #Head)
      For row = Int(gTableScroll\pos / #Row) To gRowCount - 1
        top = 1 + #Head + row * #Row - gTableScroll\pos
        If top >= y : Break : EndIf
        front = th\text
        If row = sel
          AUI::PaintBox(1, top, inner, #Row, th\accent, 0, 0) : front = th\onaccent
        ElseIf row = gHotRow
          AUI::PaintBox(1, top, inner, #Row, th\bg2, 0, 0)
        EndIf
        AUI::PaintBox(1, Snap(top + #Row - 1), inner, Hair(), th\border, 0, 0)
        If (th\ship = #Ship_Holo Or th\ship = #Ship_Lab) And row > 0 And most > 0 And gRows(row)\cpu >= 0.05      ; im Verhältnis zum Prozess mit der größten Last
          AUI::PaintBox(1, Snap(top + #Row - 2), inner * gRows(row)\cpu / most, 2, LoadColor(gRows(row)\cpu, th\series[1]), 0, 0)
        EndIf
        Put(9, top + th\drop, gCol(0) - 16, #Row, gRows(row)\name, front, 0, gCellSize, gFontUi)
        left = 1 + gCol(0)
        For i = 1 To #Columns - 1
          cw = gCol(i) : If cw = 0 : Break : EndIf
          Put(left + 2, top + th\drop, cw - 10, #Row, CellText(gRows(row), i), front, AUI::#Text_Right, gCellSize, gFontNum)
          left + cw
        Next
      Next
      AUI::PaintClip(1, 1, inner, #Head)
      head = th\dim
      If th\steam : Brass(1, 1, inner, #Head, 0) : head = #BrassInk : ElseIf th\ship > 1 And th\ship <> #Ship_Hud : head = ShipHead(1, 1, inner, #Head) : Else : AUI::PaintBox(1, 1, inner, #Head, th\bg3, 0, 0) : EndIf
      AUI::PaintBox(1, Snap(#Head), inner, Hair(), th\border, 0, 0)
      left = 1
      For i = 0 To #Columns - 1
        cw = gCol(i) : If cw = 0 : Break : EndIf
        If i = gSortBy                     ; der Pfeil bleibt stehen, auch wenn die Überschrift gekürzt wird
          text = " ▲" : If gSortDown : text = " ▼" : EndIf
          part = gHead(i) - 16 - gArrow : If part > cw - 16 - gArrow : part = cw - 16 - gArrow : EndIf
          Put(left + 8 + part, 2, gArrow + 4, #Head - 1, text, head, 0, gCellSize, gFontSemi)
        Else
          part = cw - 16
        EndIf
        Put(left + 8, 2, part, #Head - 1, HeadName(i), head, 0, gCellSize, gFontSemi)
        left + cw
      Next
      AUI::PaintClip(0, 0, x, y)
      If gTableScroll\content > gTableScroll\view : ScrollPaint(@gTableScroll, x - 1 - #Bar, 1, y - 2) : EndIf
      border = th\border : If AUI::CustomState(control) & AUI::#State_Focused : border = th\focus : EndIf
      If gHand : gHandSeed = 13 : HandBox(1.5, 1.5, x - 3, y - 3, border, 1.2) : Else : AUI::PaintBox(0, 0, x, y, border, th\radius, Hair()) : EndIf
    Case AUI::#Custom_MouseDown
      gClickUsed = 1
      If gTableScroll\content > gTableScroll\view And x >= width - 1 - #Bar
        ScrollPress(@gTableScroll, y - 1, height - 2)
      ElseIf ColumnEdge(x, y)
        gDrag = ColumnEdge(x, y) : gDragX = x : gDragLeft = gCol(gDrag - 1) : gDragRight = gCol(gDrag)
      ElseIf y < 1 + #Head
        left = 1
        For i = 0 To #Columns - 1
          cw = gCol(i)
          If x >= left And x < left + cw : SortBy(i) : Break : EndIf
          left + cw
        Next
      Else
        row = TableRowAt(x, y, width)
        If row >= 0 : AUI::CustomChange(control, row) : EndIf
      EndIf
      AUI::CustomRedraw(control)
      ProcedureReturn 1
    Case AUI::#Custom_MouseMove
      If value And gTableScroll\grab >= 0
        ScrollDrag(@gTableScroll, y - 1, height - 2) : AUI::CustomRedraw(control)
      ElseIf value And gDrag
        DragColumn(x) : AUI::CustomRedraw(control)
      Else
        If ColumnEdge(x, y) : AUI::CustomSetCursor(control, AUI::#Cursor_SizeX) : Else : AUI::CustomSetCursor(control, AUI::#Cursor_Arrow) : EndIf
        row = TableRowAt(x, y, width)
        If row <> gHotRow : gHotRow = row : AUI::CustomRedraw(control) : EndIf
      EndIf
    Case AUI::#Custom_MouseUp, AUI::#Custom_MouseCancel : gTableScroll\grab = -1 : gDrag = 0
    Case AUI::#Custom_RightDown            ; wählt die Zeile, danach kommt #Custom_Menu
      row = TableRowAt(x, y, width)
      If row >= 0 : AUI::CustomChange(control, row) : AUI::CustomRedraw(control) : EndIf
    Case AUI::#Custom_Menu
      PrepareRowMenu()
      If value : OpenMenu(gRowMenu, control) : Else : OpenMenu(gRowMenu, 0) : EndIf
      ProcedureReturn 1
    Case AUI::#Custom_MouseWheel
      ScrollTo(@gTableScroll, gTableScroll\pos - value / 1.2)      ; 100 Pixel je Raste
      gHotRow = -1 : AUI::CustomRedraw(control)
      ProcedureReturn 1
    Case AUI::#Custom_KeyDown
      If value = #VK_NEXT Or value = #VK_PRIOR
        row = AUI::ControlGetValue(control) : i = Int((height - 2 - #Head) / #Row) - 1
        If value = #VK_PRIOR : i = -i : EndIf
        row + i : If row < 0 : row = 0 : EndIf : If row >= gRowCount : row = gRowCount - 1 : EndIf
        AUI::CustomChange(control, row)
        top = row * #Row
        If top < gTableScroll\pos : ScrollTo(@gTableScroll, top) : EndIf
        If top + #Row > gTableScroll\pos + height - 2 - #Head : ScrollTo(@gTableScroll, top + #Row - height + 2 + #Head) : EndIf
        AUI::CustomRedraw(control)
        ProcedureReturn 1
      EndIf
    Case AUI::#Custom_Row
      If value < gRowCount
        For i = 0 To #Columns - 1
          If i : text + "; " + ColumnName(i) + ": " : EndIf
          text + CellText(gRows(value), i)
        Next
        AUI::CustomRow(text, 1, 1 + #Head + value * #Row - gTableScroll\pos, width - 2, #Row)
      EndIf
    Case AUI::#Custom_RowShow
      top = value * #Row
      If top < gTableScroll\pos : ScrollTo(@gTableScroll, top) : EndIf
      If top + #Row > gTableScroll\pos + height - 2 - #Head : ScrollTo(@gTableScroll, top + #Row - height + 2 + #Head) : EndIf
      AUI::CustomRedraw(control)
  EndSelect
EndProcedure

; ---------------------------------------------------------------- was gewählt ist

Procedure ShowPick()
  Protected who.s = gSelName + " (" + Str(gSelPid) + ")"
  If gSelPid < 0
    SetText(gPick, Tr("System: the whole machine. Pick a process to chart it or end it."))
    ChartFrom(@gCpu, @mCpu) : ChartFrom(@gMem, @mMem) : ChartFrom(@gNet, @mNet)
  Else
    SetText(gPick, who)
    ChartFrom(@gCpu, @pCpu) : ChartFrom(@gMem, @pMem) : ChartFrom(@gNet, @pNet)
  EndIf
  AUI::ControlEnable(gKill, Bool(gDialog = 0 And gKillThread = 0 And gSelPid >= 0 And Sysmon_Critical(gSelPid, gSelName) = 0))
  AUI::CustomRedraw(gKill)
EndProcedure

; so heißt der Speicher, der dem Prozess allein gehört, in der gewählten Zählweise
Procedure.s OwnMemory()
  If gLikeTm : ProcedureReturn "Private working set" : EndIf
  ProcedureReturn "Private"
EndProcedure

Procedure Pick(pid, name.s)
  Protected who.s = name + " (" + Str(pid) + ")"
  If pid = gSelPid : ProcedureReturn : EndIf
  gSelPid = pid : gSelName = name
  gCpu\hot = -1 : gMem\hot = -1 : gNet\hot = -1 : gCpu\key = -1 : gMem\key = -1 : gNet\key = -1
  If pid >= 0
    DataInit(@pCpu, "CPU %, ", name, #Last + 1, 0) : pCpu\suffix = who
    DataInit(@pMem, "Memory, MB, ", OwnMemory() + #LF$ + "Working set", #Last + 1, 0) : pMem\suffix = who
    DataInit(@pNet, "I/O, KB/s, ", "Read" + #LF$ + "Write", #Last + 1, 0) : pNet\suffix = who
    ShowFoot(Tr("Charts: ") + who, gFootRight)
  Else
    ShowFoot(Tr("Charts: ") + Tr("the whole machine"), gFootRight)
  EndIf
  ShowPick()
  ChartUpdate(@gCpu) : ChartUpdate(@gMem) : ChartUpdate(@gNet)
EndProcedure

Procedure OnPick()
  Protected row = AUI::ControlGetValue(gTable)
  If row >= 0 And row < gRowCount : gMark = gRows(row)\pid : Pick(gRows(row)\pid, gRows(row)\name) : EndIf
EndProcedure

; ---------------------------------------------------------------- eine Messung ins Fenster

Procedure ShowDrives(*s.sysmon_stats)
  Protected n = ListSize(*s\drives()), i, used.d, free.d, changed
  If n = 0 : dDisk\count = 0 : ProcedureReturn : EndIf
  If dDisk\count <> n : DataInit(@dDisk, "Disk space, GB", "Used" + #LF$ + "Free", n, 0) : dDisk\count = n : changed = 1 : EndIf
  ForEach *s\drives()
    i = ListIndex(*s\drives())
    used = ValD(StrD((*s\drives()\total - *s\drives()\free) / #GB, 1)) : free = ValD(StrD(*s\drives()\free / #GB, 1))
    If changed = 0 And dDisk\label(i) = *s\drives()\name And dDisk\s(0)\v(i) = used And dDisk\s(1)\v(i) = free : Continue : EndIf
    dDisk\label(i) = *s\drives()\name : dDisk\s(0)\v(i) = used : dDisk\s(1)\v(i) = free : changed = 1
  Next
  If changed : ChartUpdate(@gDisk) : EndIf
EndProcedure

Procedure.s Percent()
  If gGerman : ProcedureReturn " %" : EndIf
  ProcedureReturn "%"
EndProcedure

Procedure CpuRow(name.s, value.s)
  AddElement(gInfoRows())
  gInfoRows()\name = Tr(name) : gInfoRows()\value = ReplaceString(ReplaceString(value, "   ", " "), "  ", " ")
EndProcedure

Procedure ShowCpuTab(*s.sysmon_stats)
  Protected t.s, before = ListSize(gInfoRows()), all.s
  Static shown.s
  ClearList(gInfoRows())
  CpuRow("Name", *s\cpuname)
  CpuRow("Vendor", *s\cpuvendor)
  CpuRow("Family / model / stepping", Hex(*s\cpufamily) + " / " + Hex(*s\cpumodel) + " / " + Str(*s\cpustepping) + " (" + *s\cpuident + ")")
  CpuRow("Microcode", *s\microcode)
  CpuRow("Sockets / cores / threads", Str(*s\sockets) + " / " + Str(*s\physcores) + " / " + Str(*s\cores))
  CpuRow("Base speed", Str(*s\basemhz) + " MHz")
  t = Tr("not available")
  If *s\cpumhz > 0 : t = StrD(*s\cpumhz, 0) + Tr(" MHz, all logical processors on average") : EndIf
  CpuRow("Core speed (live)", t)
  t = ""
  If *s\cpumhz > 0 : t = "x " + Num(*s\cpumhz / 100.0, 1) + Tr(" (if the bus runs at 100 MHz)") : EndIf
  CpuRow("Multiplier", t)
  CpuRow("Load", StrD(*s\cpu, 0) + Tr("%: programs ") + StrD(*s\cpuuser, 0) + Tr("%, Windows ") + StrD(*s\cpukernel, 0) + Percent())
  t = ""
  ForEach *s\temps()
    If t <> "" : t + ", " : EndIf
    t + Num(*s\temps()\celsius, 1) + " °C (" + *s\temps()\zone + ")"
  Next
  If t = "" : t = Tr("none reported") : Else : t + Tr(" -- the firmware's ACPI thermal zone, not the cores") : EndIf
  CpuRow("Temperature", t)
  CpuRow("Instructions", *s\instructions)
  ForEach *s\caches()
    t = Str(*s\caches()\kb) + " KB"
    If *s\caches()\kb >= 1024 And *s\caches()\kb % 1024 = 0 : t = Str(*s\caches()\kb / 1024) + " MB" : EndIf
    t = Str(*s\caches()\count) + " x " + t + ", " + Str(*s\caches()\ways) + Tr("-way, ") + Str(*s\caches()\line) + Tr("-byte lines")
    If *s\caches()\kind = "Unified"
      CpuRow("L" + Str(*s\caches()\level), t)
    Else
      CpuRow("L" + Str(*s\caches()\level) + Tr(" " + LCase(*s\caches()\kind)), t)
    EndIf
  Next
  If before <> ListSize(gInfoRows()) : AUI::CustomSetRowCount(gInfo, ListSize(gInfoRows())) : EndIf
  ForEach gInfoRows() : all + gInfoRows()\name + gInfoRows()\value : Next
  If all <> shown : shown = all : AUI::CustomRedraw(gInfo) : EndIf
EndProcedure

Procedure ShowClocks(*s.sysmon_stats)
  Protected i, n = ListSize(*s\cpus())
  If n = 0 : ProcedureReturn : EndIf
  If dClocks\count <> n
    DataInit(@dClocks, "Clock now, MHz per logical processor", "MHz", n, 0) : dClocks\count = n
    For i = 0 To n - 1 : dClocks\label(i) = "CPU " + Str(i) : Next
  EndIf
  ForEach *s\cpus() : dClocks\s(0)\v(ListIndex(*s\cpus())) = Round(*s\cpus()\mhz, #PB_Round_Nearest) : Next
  ChartUpdate(@gClocks)
EndProcedure

; nur der Reiter, der zu sehen ist
Procedure ShowPanel()
  If *gLast = 0 : ProcedureReturn : EndIf
  Select gTab
    Case 0 : ShowDrives(*gLast)
    Case 1 : ShowCpuTab(*gLast)
    Case 2 : ShowClocks(*gLast)
    Case 3 : ChartUpdate(@gAct)
    Case 4 : ChartUpdate(@gGpu)
  EndSelect
EndProcedure

; die Zeilen der Tabelle, mit offener Suche nur die passenden
Procedure ShowProcs(*s.sysmon_stats)
  Protected n = 1
  KeepMark()                              ; die markierte Zeile bleibt es auch nach dem Sortieren
  If ArraySize(gRows()) < ListSize(*s\procs()) + 1 : ReDim gRows(ListSize(*s\procs()) + 64) : EndIf
  With gRows(0)
    \pid = -1 : \name = "System" : \cpu = *s\cpu : \threads = *s\threads : \handles = *s\handles
    \priv = 0 : \ws = 0 : \rd = 0 : \wr = 0
  EndWith
  ForEach *s\procs()
    With *s\procs()
      gRows(0)\priv + \priv / #MB : gRows(0)\ws + \ws / #MB : gRows(0)\rd + \ioread / 1024.0 : gRows(0)\wr + \iowrite / 1024.0
      If gFilter And FindString(\name, gFilter, 1, #PB_String_NoCase) = 0 And FindString(Str(\pid), gFilter) <> 1 : Continue : EndIf
      gRows(n)\pid = \pid : gRows(n)\name = \name : gRows(n)\cpu = \cpu
      gRows(n)\priv = \priv / #MB : gRows(n)\ws = \ws / #MB
      gRows(n)\threads = \threads : gRows(n)\handles = \handles
      gRows(n)\rd = \ioread / 1024.0 : gRows(n)\wr = \iowrite / 1024.0
      n + 1
    EndWith
  Next
  gRowCount = n
  SortRows()
  AUI::CustomSetRowCount(gTable, n)
  MarkRow()
  AUI::CustomRedraw(gTable)
EndProcedure

Declare Layout()

; die erste Messung: jetzt ist die Zahl der Prozessoren bekannt
Procedure FirstReading(*s.sysmon_stats)
  Protected names.s = "All", i
  For i = 0 To ListSize(*s\cpus()) - 1 : names + #LF$ + "CPU " + Str(i) : Next
  DataInit(@mCpu, "CPU load, %", names, #Last + 1, 100)
  mCpu\s(0)\color = -1                    ; "All" in der Schriftfarbe
  If ListSize(*s\gpus()) : gTabs = 5 : ShowTab(gTab) : ShowGpuNow(#True) : Layout() : EndIf
  ; mehr als Speicher und Auslagerungsdatei zusammen lässt sich nicht zusichern
  mMem\maximum = Int(*s\memtotal / 1073741824) + 1
  If *s\commitlimit > *s\memtotal : mMem\maximum = Int(*s\commitlimit / 1073741824) + 1 : EndIf
  ShowStatus("Live figures, once a second.")
EndProcedure

; schreibt die Verläufe fort. Das geschieht auch, solange das Fenster minimiert ist
Procedure Collect(*s.sysmon_stats)
  Protected *p.sysmon_proc, label.s = *s\clock, at.q = ParseDate("%hh:%ii:%ss", *s\clock), names.s, both.s, i
  If gReadings = 0 : FirstReading(*s) : EndIf
  gReadings + 1
  If Right(label, 1) <> "0" : label = "" : EndIf      ; nur alle zehn Sekunden eine Zeit an der Achse
  ForEach *s\gpus() : If names : names + #LF$ : EndIf : names + *s\gpus()\name : If ListIndex(*s\gpus()) : names + Space(ListIndex(*s\gpus())) : EndIf : Next      ; zwei gleiche Karten unterscheiden sich in den Leerzeichen
  If names And DataNames(@mGpu, names) : gGpu\hot = -1 : gGpu\hotSeries = 0 : EndIf      ; die Reihe unter der Maus kann weg sein
  names = "" : ForEach *s\drives() : If *s\drives()\kind <> "network" : names + #LF$ + Left(*s\drives()\name, 2) : both + #LF$ + Left(*s\drives()\name, 2) + "|read" + #LF$ + Left(*s\drives()\name, 2) + "|written" : EndIf : Next
  If names
    If DataNames(@mAct, Mid(names, 2)) : gAct\hot = -1 : gAct\hotSeries = 0 : EndIf
    DataNames(@mTraffic, Mid(both, 2))
  EndIf
  DataStep(@mCpu, label, at) : DataStep(@mMem, label, at) : DataStep(@mNet, label, at)
  DataStep(@mGpu, label, at) : DataStep(@mAct, label, at) : DataStep(@mTraffic, label, at)
  ForEach *s\gpus() : DataPut(@mGpu, ListIndex(*s\gpus()), *s\gpus()\load) : Next
  ForEach *s\drives()
    If *s\drives()\kind = "network" : Continue : EndIf
    If *s\drives()\active >= 0 : DataPut(@mAct, i, *s\drives()\active) : DataPut(@mTraffic, 2 * i, *s\drives()\read / 1024.0) : DataPut(@mTraffic, 2 * i + 1, *s\drives()\write / 1024.0) : EndIf
    i + 1
  Next
  DataPut(@mCpu, 0, *s\cpu)
  ForEach *s\cpus() : DataPut(@mCpu, ListIndex(*s\cpus()) + 1, *s\cpus()\load) : Next
  DataPut(@mMem, 0, (*s\memtotal - *s\memavail) / #GB, 2) : DataPut(@mMem, 1, *s\commit / #GB, 2)
  DataPut(@mNet, 0, *s\netin / 1024.0) : DataPut(@mNet, 1, *s\netout / 1024.0)
  If gSelPid >= 0
    DataStep(@pCpu, label, at) : DataStep(@pMem, label, at) : DataStep(@pNet, label, at)      ; ohne Wert bleibt eine Lücke
    ForEach *s\procs()                    ; mit Namen: eine wiederverwendete PID ist ein anderer Prozess
      If *s\procs()\pid = gSelPid And *s\procs()\name = gSelName : *p = @*s\procs() : Break : EndIf
    Next
    If *p
      DataPut(@pCpu, 0, *p\cpu, 2)
      DataPut(@pMem, 0, *p\priv / #MB) : DataPut(@pMem, 1, *p\ws / #MB)
      DataPut(@pNet, 0, *p\ioread / 1024.0) : DataPut(@pNet, 1, *p\iowrite / 1024.0)
    EndIf
  EndIf
EndProcedure

; Jede Messung enthält beide Zählweisen. Hier tauschen sie die Plätze, alles Weitere (Tabelle, Diagramme,
; Reiter, Druck) nimmt danach die gewählte, ohne davon zu wissen. Ein zweiter Aufruf tauscht zurück
Procedure SwapCount(*s.sysmon_stats)
  If *s\cpu > 0                            ; die Anteile von Programmen und Windows im selben Verhältnis
    *s\cpuuser * *s\util / *s\cpu : *s\cpukernel * *s\util / *s\cpu
  EndIf
  Swap *s\cpu, *s\util
  ForEach *s\cpus() : Swap *s\cpus()\load, *s\cpus()\util : Next
  ForEach *s\procs()
    Swap *s\procs()\cpu, *s\procs()\util : Swap *s\procs()\priv, *s\procs()\wspriv
  Next
EndProcedure

; bringt die letzte Messung ins Fenster. Was sich nicht geändert hat, wird nicht neu gezeichnet
Procedure ShowStats(*s.sysmon_stats)
  Protected used.q = *s\memtotal - *s\memavail, gpu.d, name.s, foot.s, who.s = gSelName + " (" + Str(gSelPid) + ")", alive
  SetText(gNow(0)\value, StrD(*s\cpu, 0) + Percent())
  AUI::ControlSetValue(gNow(0)\bar, *s\cpu)
  SetText(gNow(0)\note, Str(*s\cores) + Tr(" logical processors"))
  SetText(gNow(1)\value, GB(used) + Tr(" in use"))
  If *s\memtotal > 0 : AUI::ControlSetValue(gNow(1)\bar, used * 100 / *s\memtotal) : EndIf
  SetText(gNow(1)\note, Tr("of ") + GB(*s\memtotal) + ", " + GB(*s\memavail) + Tr(" free"))
  SetText(gNow(2)\value, "↓ " + Rate(*s\netin) + "  ↑ " + Rate(*s\netout))
  SetText(gNow(2)\note, GB(*s\netintotal) + Tr(" in, ") + GB(*s\netouttotal) + Tr(" out"))
  SetText(gNow(3)\value, Str(*s\processes) + Tr(" processes"))
  SetText(gNow(3)\note, Str(*s\threads) + Tr(" threads, ") + Str(*s\handles) + Tr(" handles"))
  SetText(gNow(4)\value, Uptime(*s\uptime))
  SetText(gNow(4)\note, *s\os)
  ForEach *s\gpus() : If *s\gpus()\load > gpu : gpu = *s\gpus()\load : name = *s\gpus()\name : EndIf : Next
  If ListSize(*s\gpus())
    SetText(gNow(5)\value, StrD(gpu, 0) + Percent()) : AUI::ControlSetValue(gNow(5)\bar, gpu)
    If name = "" And AUI::ControlGetText(gNow(5)\note) = "" : FirstElement(*s\gpus()) : name = *s\gpus()\name : EndIf
    If name : SetText(gNow(5)\note, name) : EndIf
  EndIf

  foot = *s\computer + ", " + *s\os + ", " + Str(*s\cores) + Tr(" logical processors")
  If gSelPid >= 0
    ForEach *s\procs()
      If *s\procs()\pid = gSelPid And *s\procs()\name = gSelName : alive = 1 : Break : EndIf
    Next
    If alive : foot = Tr("Charts: ") + who + Tr(" -- pick System for the whole machine") : Else : foot = who + Tr(" has ended") : EndIf
  EndIf
  SteamStats(*s) : ShipStats(*s)
  ShowFoot(foot, Tr("Updated ") + *s\clock)
  ChartUpdate(@gCpu) : ChartUpdate(@gMem) : ChartUpdate(@gNet)
  ShowPanel()
  ShowProcs(*s)
EndProcedure

; ---------------------------------------------------------------- Arbeits-Threads (rufen AsmUI nie auf)

Procedure Worker(*unused)
  Protected *s.sysmon_stats = AllocateStructure(sysmon_stats)
  If *s                                   ; Auslastung ist eine Differenz: Die erste Lesung liefert nur den Anfang
    Sysmon_Read(*s) : FreeStructure(*s) : Delay(250)
  EndIf
  Repeat
    WaitSemaphore(gTick)
    If gQuit : Break : EndIf
    *s = AllocateStructure(sysmon_stats)
    If *s : Sysmon_Read(*s) : EndIf
    PostEvent(#Event_Stats, #Win, 0, 0, *s)
  ForEver
EndProcedure

Procedure KillWorker(*job.KILLJOB)
  *job\ok = Sysmon_Kill(@*job\in, @*job\out)
  PostEvent(#Event_Killed, #Win, 0, 0, *job)
EndProcedure

; ---------------------------------------------------------------- einen Prozessbaum beenden

#Box = 156                                ; Höhe des Dialogs

Procedure DialogWidth()                   ; mindestens 300, sonst so breit wie der Text
  Protected size.f = Wide(StringField(gDialogText, 1, #LF$), 0, 11, gFontUi) + 31
  If size < 300 : size = 300 : EndIf
  If size > 520 : size = 520 : EndIf
  ProcedureReturn Round(size, #PB_Round_Up)
EndProcedure

Procedure.l ShadeProc(control.i, info.i, event.l, value.l, x.f, y.f)
  Protected w, left.f, top.f, radius.f = th\radius * 2, i, want.d, done.d, part.d
  If event = AUI::#Custom_Paint
    w = DialogWidth() : left = Int((x - w) / 2) : top = Int((y - #Box) / 2)
    AUI::PaintBox(0, 0, x, y, RGBA(0, 0, 0, 115), 0, 0)
    If th\shadowBlur                       ; nach außen abnehmend, aus vielen dünnen Lagen
      For i = 40 To -8 Step -4
        want = th\shadowPart / (1 + Exp(3.4 * i / th\shadowBlur)) : part = (want - done) / (1 - done)
        If Int(part * 255) > 0             ; Deckkraft 0 hieße für PaintBox deckend
          done = want
          AUI::PaintBox(left - i, top + th\shadowY - i, w + 2 * i, #Box + 2 * i, Fade(th\shadowColor, Int(part * 255)), radius + i + 8, 0)
        EndIf
      Next
    Else
      AUI::PaintBox(left - 2, top - 2, w + 4, #Box + 4, th\shadowColor, radius + 2, 0)
    EndIf
    AUI::PaintBox(left, top, w, #Box, th\bg2, radius, 0)
    AUI::PaintClip(left, top, w, 37)
    AUI::PaintBox(left, top, w, 60, th\bg3, radius, 0)
    AUI::PaintClip(0, 0, x, y)
    AUI::PaintBox(left, Snap(top + 36), w, Hair(), th\border, 0, 0)
    AUI::PaintBox(left, top, w, #Box, th\border, radius, Hair())
    Put(left + 15, top + 1, w - 30, 35, Tr("End process tree"), th\text, 0, 11, gFontSemi)
    Put(left + 15, top + 53, w - 28, 16, StringField(gDialogText, 1, #LF$), th\text, AUI::#Text_Top, 11, gFontUi)
    Put(left + 15, top + 83, w - 28, 16, StringField(gDialogText, 3, #LF$), th\text, AUI::#Text_Top, 11, gFontUi)
  EndIf
EndProcedure

Procedure.l ButtonProc(control.i, info.i, event.l, value.l, x.f, y.f)
  Select event
    Case AUI::#Custom_Paint
      If info
        If th\ship = 0 : AUI::PaintBox(0, 0, x, y, th\accent, th\radius, 0) : Else : AUI::PaintBox(0, 0, x, y, th\accent, th\radius + 5 * Bool(th\ship = #Ship_Bridge), 0) : EndIf
        If th\steam : Brass(0, 0, x, y, Bool(AUI::CustomState(control) & AUI::#State_Hover)) : EndIf
        Put(0, 0, x, y, AUI::ControlGetText(control), th\onaccent, AUI::#Text_Center, 11, gFontUi)
      Else
        AUI::PaintBox(0, 0, x, y, th\bg3, th\radius, 0) : AUI::PaintBox(0, 0, x, y, th\border, th\radius, Hair())
        Put(0, 0, x, y, AUI::ControlGetText(control), th\text, AUI::#Text_Center, 11, gFontUi)
      EndIf
      AUI::PaintFocus()
    Case AUI::#Custom_MouseMove : AUI::CustomSetCursor(control, AUI::#Cursor_Hand)
    Case AUI::#Custom_MouseDown : gClickUsed = 1
    Case AUI::#Custom_KeyDown
      Select value
        Case #VK_ESCAPE : AUI::CustomClick(gNo) : ProcedureReturn 1
        Case #VK_LEFT, #VK_RIGHT
          If control = gYes : AUI::ControlFocus(gNo) : Else : AUI::ControlFocus(gYes) : EndIf
          ProcedureReturn 1
      EndSelect
  EndSelect
EndProcedure

Procedure PlaceDialog()
  Protected w = WinW(), h = WinH(), box = DialogWidth(), left, top
  left = (w - box) / 2 : top = (h - #Box) / 2
  PlaceControl(gShade, 0, 0, w, h)
  PlaceControl(gNo, left + box - 95, top + 114, 80, 27)
  PlaceControl(gYes, left + box - 183, top + 114, 80, 27)
EndProcedure

; Der Dialog liegt in der View über allem, solange ist der Rest gesperrt
Procedure ShowDialog(on)
  gDialog = on
  If on : PlaceDialog() : EndIf
  ShowControl(gShade, on) : ShowControl(gYes, on) : ShowControl(gNo, on)
  AUI::ControlEnable(gFind, 1 - on)
  AUI::ControlEnable(gTable, 1 - on) : AUI::ControlEnable(gTheme, 1 - on) : AUI::ControlEnable(gPanel, 1 - on) : AUI::ControlEnable(gInfo, 1 - on)
  AUI::ControlEnable(gCpu\handle, 1 - on) : AUI::ControlEnable(gMem\handle, 1 - on) : AUI::ControlEnable(gNet\handle, 1 - on) : AUI::ControlEnable(gCores, 1 - on)
  AUI::ControlEnable(gDisk\handle, 1 - on) : AUI::ControlEnable(gClocks\handle, 1 - on)
  AUI::ControlEnable(gAct\handle, 1 - on) : AUI::ControlEnable(gGpu\handle, 1 - on) : AUI::ControlEnable(gHudSwitch, 1 - on)
  ShowPick()
  If on : AUI::ControlFocus(gYes) : Else : AUI::ControlFocus(gTable) : EndIf
EndProcedure

Procedure OnKill()
  If gSelPid < 0 Or gKillThread Or Sysmon_Critical(gSelPid, gSelName) : ProcedureReturn : EndIf
  gDialogPid = gSelPid : gDialogName = gSelName
  gDialogText = Tr("End ") + gSelName + " (" + Str(gSelPid) + ")" + Tr(" and every process it started?") + #LF$ + #LF$ + Tr("Anything unsaved in them is lost.")
  AUI::ControlSetText(gShade, ReplaceString(gDialogText, #LF$, " "))
  ShowDialog(#True)
EndProcedure

Procedure OnAnswer(yes)
  Protected *job.KILLJOB
  If gDialog = 0 : ProcedureReturn : EndIf
  If yes
    *job = AllocateStructure(KILLJOB)
    If *job
      *job\in\pid = gDialogPid : *job\in\name = gDialogName   ; Sysmon_Kill lehnt ab, wenn die PID inzwischen einem anderen Programm gehört
      ShowStatus(Tr("Ending ") + gDialogName + " (" + Str(gDialogPid) + ")" + Tr(" and the processes it started..."))
      gKillThread = CreateThread(@KillWorker(), *job)
      If gKillThread = 0
        FreeStructure(*job)
        ShowStatus(Tr("Not ended: ") + Tr("no thread could be started"))
      EndIf
    EndIf
  EndIf
  ShowDialog(#False)
EndProcedure

Procedure OnKilled(*job.KILLJOB)
  gKillThread = 0
  If *job\ok : ShowStatus(*job\out\message) : Else : ShowStatus(Tr("Not ended: ") + *job\out\message) : EndIf
  FreeStructure(*job)
  ShowPick()
EndProcedure

; ---------------------------------------------------------------- Design

; alles, was selbst gezeichnet ist, in den neuen Farben
Procedure RedrawAll()
  Protected i
  SetWindowColor(#Win, th\bg2)
  AUI::CustomRedraw(gStatus) : AUI::CustomRedraw(gThemeLabel) : AUI::CustomRedraw(gTheme) : AUI::CustomRedraw(gFrame) : AUI::CustomRedraw(gPanel)
  For i = 0 To 5
    AUI::CustomRedraw(gNow(i)\caption) : AUI::CustomRedraw(gNow(i)\value) : AUI::CustomRedraw(gNow(i)\note)
    If gNow(i)\bar : AUI::CustomRedraw(gNow(i)\bar) : EndIf
  Next
  AUI::CustomRedraw(gCpu\handle) : AUI::CustomRedraw(gMem\handle) : AUI::CustomRedraw(gNet\handle)
  AUI::CustomRedraw(gDisk\handle) : AUI::CustomRedraw(gClocks\handle) : AUI::CustomRedraw(gInfo) : AUI::CustomRedraw(gAct\handle) : AUI::CustomRedraw(gGpu\handle)
  AUI::CustomRedraw(gPick) : AUI::CustomRedraw(gKill) : AUI::CustomRedraw(gTable) : AUI::CustomRedraw(gBar)
  AUI::CustomRedraw(gFindLabel) : AUI::ControlSetFont(gFind, gFontUi, 11 * gGrow)
  AUI::CustomRedraw(gShade) : AUI::CustomRedraw(gYes) : AUI::CustomRedraw(gNo)
EndProcedure

Declare Layout()

; der Bildschirm, auf dem das Fenster liegt, ohne die Taskleiste
Procedure WorkArea(*area.RECT)
  Protected m.MONITORINFO
  m\cbSize = SizeOf(MONITORINFO)
  If GetMonitorInfo_(MonitorFromWindow_(WindowID(#Win), #MONITOR_DEFAULTTONEAREST), @m) : CopyStructure(@m\rcWork, *area, RECT) : Else : SystemParametersInfo_(#SPI_GETWORKAREA, 0, *area, 0) : EndIf
EndProcedure

; Hat das Fenster bei diesem Zoom noch Platz auf dem Bildschirm? 32 Pixel ist etwa die Titelzeile
Procedure ZoomFits(percent)
  Protected area.RECT, scale.f = DesktopResolutionX() * percent / 100
  If percent <= 100 : ProcedureReturn 1 : EndIf
  WorkArea(@area)
  ProcedureReturn Bool((area\right - area\left) / scale >= #MinWidth And (area\bottom - area\top) / scale - 32 / (percent / 100.0) >= #MinHeight)
EndProcedure

; die Steampunk-Designs brauchen mehr Platz, soweit der Bildschirm ihn hat
Global gBackW, gBackH, gGrownW, gGrownH   ; Größe, bevor das Fenster für den Zoom wachsen musste, und danach

Procedure SizeForTheme()
  Protected w = #MinWidth, h = #MinHeight, area.RECT, r.RECT, x, y, wide = WindowWidth(#Win), tall = WindowHeight(#Win)
  WorkArea(@area)
  If th\steam Or th\ship
    w = #SteamWidth : h = #SteamHeight
    If w > (area\right - area\left) / gScale - 16 : w = (area\right - area\left) / gScale - 16 : EndIf
    If h > (area\bottom - area\top) / gScale - 40 : h = (area\bottom - area\top) / gScale - 40 : EndIf
    If w < #MinWidth : w = #MinWidth : EndIf : If h < #MinHeight : h = #MinHeight : EndIf
  EndIf
  w = w * gZoom / 100 : h = h * gZoom / 100      ; das Fenster selbst rechnet ohne den Zoom
  WindowBounds(#Win, w, h, #PB_Ignore, #PB_Ignore)
  If gFullscreen Or GetWindowState(#Win) <> #PB_Window_Normal : ProcedureReturn : EndIf
  If gBackW = 0 Or wide <> gGrownW Or tall <> gGrownH : gBackW = wide : gBackH = tall : EndIf      ; von Hand geändert: das gilt ab jetzt
  If w < gBackW : w = gBackW : EndIf : If h < gBackH : h = gBackH : EndIf
  If w <> wide Or h <> tall
    ResizeWindow(#Win, #PB_Ignore, #PB_Ignore, w, h)
    GetWindowRect_(WindowID(#Win), @r) : x = r\left : y = r\top      ; es darf dabei nicht über den Rand wachsen
    If x + r\right - r\left > area\right : x = area\right - r\right + r\left : EndIf : If x < area\left : x = area\left : EndIf
    If y + r\bottom - r\top > area\bottom : y = area\bottom - r\bottom + r\top : EndIf : If y < area\top : y = area\top : EndIf
    If x <> r\left Or y <> r\top : SetWindowPos_(WindowID(#Win), 0, x, y, 0, 0, #SWP_NOZORDER | #SWP_NOSIZE | #SWP_NOACTIVATE) : EndIf
  EndIf
  gGrownW = WindowWidth(#Win) : gGrownH = WindowHeight(#Win)
EndProcedure

Global gTidy = 4                          ; nach so vielen Messungen wird aufgeräumt

; Räumt nach dem Start und nach einem Wechsel des Designs auf, damit die einfachen Designs wenig brauchen.
; Die Hintergründe halten ihr Bild fest, bis sie ohne es gezeichnet sind: Bis hierher waren sie deshalb noch
; da, ein Pixel groß. Danach gibt Windows den Speicher zurück, der nur zum Aufbauen nötig war
Procedure Tidy()
  If gShipShown = 0
    ShowControl(gShipBack, #False)
    If gShipFace : FaceFree(gShipFace) : FaceFree(gShipFaceBold) : gShipFace = 0 : gShipFaceBold = 0 : gShipFaceName = "" : EndIf
  EndIf
  If gSteamShown = 0
    ShowControl(gSteamBack, #False)
    If gFontFace : FaceFree(gFontFace) : FaceFree(gFontFaceBold) : gFontFace = 0 : gFontFaceBold = 0 : EndIf
  EndIf
  If th\steam = 0 And th\ship = 0 : SetProcessWorkingSetSize_(GetCurrentProcess_(), -1, -1) : EndIf
EndProcedure

Procedure SelectTheme(index)
  Protected i
  HintHide() : gThemeIndex = index : gTidy = 2
  UseTheme(index)
  For i = 0 To #ThemeCount - 1 : AUI::ControlSetValue(gThemeItem(i), Bool(i = index)) : Next
  AUI::ControlSetText(gTheme, Tr("Theme:") + " " + Tr(gThemes(index)\name))
  SizeForTheme() : EscapeKey()
  Layout()                                ; die Reiter sind je nach Schrift verschieden hoch
  RedrawAll()
EndProcedure

Procedure SetZoom(percent)
  If percent = gZoom Or ZoomFits(percent) = 0 : ProcedureReturn : EndIf
  TipHide() : HintHide()
  gZoom = percent : gScale = DesktopResolutionX() * percent / 100 : gTidy = 2
  AUI::ViewSetZoom(gView, percent)
  gScanY = 0                              ; die Lichtpunkte im Hologramm verteilen sich neu
  ShowZoom() : SizeForTheme() : Layout() : RedrawAll()
EndProcedure

; eine Stufe weiter, step = 1 oder -1
Procedure ZoomStep(step_)
  Protected i, percent = gZoom
  For i = 1 To #Zooms
    If Val(StringField(#ZoomSteps, i, ",")) = gZoom : percent = Val(StringField(#ZoomSteps, i + step_, ",")) : Break : EndIf
  Next
  If percent : SetZoom(percent) : EndIf
EndProcedure

; ---------------------------------------------------------------- das Fenster

; die Formeln der alten Oberfläche
Procedure Layout()
  Protected w = WinW(), h = WinH() - 22, gap = 7, i, n, x, cw, chartW, topH, y2, right
  If GetWindowState(#Win) = #PB_Window_Minimize : ProcedureReturn : EndIf
  AUI::ViewResize(gView, 0, 0, WindowWidth(#Win), WindowHeight(#Win))
  If th\steam Or th\ship                 ; was die anderen zeigen, muss zuerst verschwinden
    If th\steam : ShipShow(#False) : SteamLayout(w, h) : Else : SteamShow(#False) : ShipLayout(w, h + 22) : EndIf
    If gDialog : PlaceDialog() : EndIf
    ProcedureReturn
  EndIf
  SteamShow(#False) : ShipShow(#False)
  PlaceControl(gStatus, 8, 8, w - 16 - 210, 16)
  PlaceControl(gThemeLabel, w - 210, 8, 56, 16)
  PlaceControl(gTheme, w - 148, 3, 140, 24)
  PlaceControl(gFrame, 8, 28, w - 16, 80)
  x = 18
  For i = 0 To 4 + Bool(gTabs > 4)        ; mit GPU sind es sechs Spalten, jede so breit, wie sie es braucht. Die GPU steht hinter dem Speicher
    n = i : cw = (w - 36) / 5
    If gTabs > 4 : n = Val(StringField("0,1,5,2,3,4", i + 1, ",")) : cw = (w - 36) * Val(StringField("100,96,84,112,106,72", i + 1, ",")) / 570 : EndIf
    PlaceControl(gNow(n)\caption, x, 44, cw - 10, 15)
    PlaceControl(gNow(n)\value, x, 59, cw - 10, 18)
    If gNow(n)\bar : PlaceControl(gNow(n)\bar, x, 79, cw - 26, 5) : EndIf
    PlaceControl(gNow(n)\note, x, 87, cw - 10, 15)
    x + cw
  Next
  chartW = (w - 16 - 2 * gap) / 3
  topH = (h - 116 - 8) * 45 / 100
  y2 = 116 + topH + gap
  right = 8 + chartW + gap
  PlaceControl(gCpu\handle, 8, 116, chartW, topH)
  PlaceControl(gMem\handle, right, 116, chartW, topH)
  PlaceControl(gNet\handle, 8 + 2 * (chartW + gap), 116, w - 16 - 2 * (chartW + gap), topH)
  PlaceControl(gPanel, 8, y2, chartW, h - 8 - y2)
  SetRect_(@gArea(0), 8, 116, 8 + chartW, 116 + topH)
  SetRect_(@gArea(1), right, 116, right + chartW, 116 + topH)
  SetRect_(@gArea(2), 8 + 2 * (chartW + gap), 116, w - 8, 116 + topH)
  SetRect_(@gArea(3), 8, y2, 8 + chartW, h - 8)
  PlaceTabs(9, y2 + 2 + th\tab, chartW - 2, h - 8 - y2 - 3 - th\tab)
  PlaceControl(gPick, right, y2 + 4, w - 16 - chartW - gap - 130 - gFinding * 250, 16)
  PlaceControl(gFindLabel, w - 8 - 124 - 254, y2 + 4, 44, 16)
  PlaceControl(gFind, w - 8 - 124 - 8 - 196, y2, 196, 22)
  PlaceControl(gKill, w - 8 - 124, y2, 124, 22)
  PlaceControl(gTable, right, y2 + 28, w - 16 - chartW - gap, h - 8 - y2 - 28)
  PlaceControl(gBar, 0, h, w, 22)
  If gDialog : PlaceDialog() : EndIf
EndProcedure

; ---------------------------------------------------------------- Suche, Menüs und Sprache

Procedure ShowFind(on)
  If gDialog : ProcedureReturn : EndIf
  If on And gFinding : AUI::ControlFocus(gFind) : AUI::TextFieldSelect(gFind, 0, -1) : ProcedureReturn : EndIf
  If on = gFinding : ProcedureReturn : EndIf
  gFinding = on
  ShowControl(gFind, on) : ShowControl(gFindLabel, on)
  Layout()
  If on
    EscapeKey()
    AUI::ControlFocus(gFind)
  Else
    EscapeKey()
    AUI::ControlSetText(gFind, "") : gFilter = ""
    If *gLast : ShowProcs(*gLast) : EndIf
    AUI::ControlFocus(gTable)
  EndIf
EndProcedure

Procedure OnFind()
  gFilter = Trim(AUI::ControlGetText(gFind))
  ScrollTo(@gTableScroll, 0)
  If *gLast : ShowProcs(*gLast) : EndIf
EndProcedure

; welcher Eintrag wo steht, weiß auch MenuCodes() in SysMonPB_Tips.pbi
Procedure AddCommon(menu, *m.COMMONMENU)
  Protected i
  *m\refresh = AUI::MenuAdd(menu, "-")
  *m\print = AUI::MenuAdd(menu, "-")
  *m\csv = AUI::MenuAdd(menu, "-")
  AUI::MenuAdd(menu, "")
  *m\find = AUI::MenuAdd(menu, "-")
  *m\reset = AUI::MenuAdd(menu, "-")
  AUI::MenuAdd(menu, "")
  *m\likeTm = AUI::MenuAdd(menu, "-")
  *m\span = AUI::MenuAddSub(menu, "-")
  For i = 0 To 3 : *m\spanStep[i] = AUI::MenuAdd(*m\span, "-") : Next
  *m\alerts = AUI::MenuAddSub(menu, "-")
  *m\alertCpu = AUI::MenuAdd(*m\alerts, "-") : *m\alertMem = AUI::MenuAdd(*m\alerts, "-") : *m\alertDrive = AUI::MenuAdd(*m\alerts, "-")
  *m\onTop = AUI::MenuAdd(menu, "-")
  *m\tray = AUI::MenuAdd(menu, "-")
  *m\language = AUI::MenuAddSub(menu, "-")
  *m\english = AUI::MenuAdd(*m\language, "English")
  *m\german = AUI::MenuAdd(*m\language, "Deutsch")
  *m\zoom = AUI::MenuAddSub(menu, "-")
  *m\zoomIn = AUI::MenuAdd(*m\zoom, "-") : *m\zoomOut = AUI::MenuAdd(*m\zoom, "-")
  AUI::MenuAdd(*m\zoom, "")
  For i = 0 To #Zooms - 1 : *m\zoomStep[i] = AUI::MenuAdd(*m\zoom, StringField(#ZoomSteps, i + 1, ",") + " %") : Next
  *m\admin = AUI::MenuAdd(menu, "-")
EndProcedure

; ein Prozess ist gemeint, wenn seine Zeile markiert ist
Procedure PrepareRowMenu()
  Protected row = AUI::ControlGetValue(gTable), pid = -1, name.s
  If row > 0 And row < gRowCount : pid = gRows(row)\pid : name = gRows(row)\name : EndIf
  AUI::ControlEnable(gOpen, Bool(pid >= 0 And Sysmon_Path(pid, name) <> ""))
  AUI::ControlEnable(gCopyName, Bool(pid >= 0)) : AUI::ControlEnable(gCopyPid, Bool(pid >= 0))
  AUI::ControlEnable(gEndTree, Bool(pid >= 0 And gKillThread = 0 And Sysmon_Critical(pid, name) = 0))
EndProcedure

; Rechtsklick auf ein Diagramm oder den Bereich unten links
Procedure ShowPanelMenu(control, keyboard)
  gMenuPanel = 3
  If control = gCpu\handle : gMenuPanel = 0 : ElseIf control = gMem\handle : gMenuPanel = 1 : ElseIf control = gNet\handle : gMenuPanel = 2 : EndIf
  If keyboard = 0 : control = 0 : EndIf
  OpenMenu(gPanelMenu, control)
EndProcedure

; Leert die Verläufe und misst sofort neu, die nächste Messung kommt eine Sekunde danach. Auslastung ist
; eine Differenz, über weniger als eine Viertelsekunde wäre sie Zufall
Procedure Refresh()
  If gReadings = 0 : ProcedureReturn : EndIf
  DataClear(@mCpu) : DataClear(@mMem) : DataClear(@mNet) : DataClear(@mGpu) : DataClear(@mAct) : DataClear(@mTraffic)
  If gSelPid >= 0 : DataClear(@pCpu) : DataClear(@pMem) : DataClear(@pNet) : EndIf
  gCpu\hot = -1 : gMem\hot = -1 : gNet\hot = -1 : gAct\hot = -1 : gGpu\hot = -1
  ChartUpdate(@gCpu) : ChartUpdate(@gMem) : ChartUpdate(@gNet) : ChartUpdate(@gAct) : ChartUpdate(@gGpu)
  ShowStatus("Live figures, once a second.")
  If gBusy = 0 And ElapsedMilliseconds() - gAsked >= 250
    gBusy = #True : gAsked = ElapsedMilliseconds() : SignalSemaphore(gTick)
    AddWindowTimer(#Win, 1, 1000)
  EndIf
EndProcedure

XIncludeFile "SysMonPB_Print.pbi"
XIncludeFile "SysMonPB_Csv.pbi"

; alle festen Texte, danach die letzte Messung
; Haken an der Stufe, die gilt; grau ist, was nicht auf den Bildschirm passt
Procedure ShowZoom()
  Protected i, k
  For i = 0 To 2
    With gCommon(i)
      AUI::ControlSetText(\zoom, Tr("Zoom") + " (" + Str(gZoom) + " %)")
      For k = 0 To #Zooms - 1
        AUI::ControlSetValue(\zoomStep[k], Bool(Val(StringField(#ZoomSteps, k + 1, ",")) = gZoom))
        AUI::ControlEnable(\zoomStep[k], ZoomFits(Val(StringField(#ZoomSteps, k + 1, ","))))
      Next
    EndWith
  Next
EndProcedure

; Haken und Texte der Untermenüs Zeitraum und Warnungen
Procedure ShowSwitches()
  Protected i, k
  For i = 0 To 2
    With gCommon(i)
      For k = 0 To 3 : AUI::ControlSetValue(\spanStep[k], Bool(Val(StringField(#Spans, k + 1, ",")) = gSpan)) : Next
      AUI::ControlSetValue(\alertCpu, gAlertCpu) : AUI::ControlSetValue(\alertMem, gAlertMem) : AUI::ControlSetValue(\alertDrive, gAlertDrive)
    EndWith
  Next
EndProcedure

Procedure SetSpan(minutes)
  gSpan = minutes
  gCpu\hot = -1 : gMem\hot = -1 : gNet\hot = -1 : gAct\hot = -1 : gGpu\hot = -1
  ShowSwitches() : ChartUpdate(@gCpu) : ChartUpdate(@gMem) : ChartUpdate(@gNet) : ChartUpdate(@gAct) : ChartUpdate(@gGpu)
EndProcedure

Declare.s AlertLine(separator.s)

Procedure ShowLanguage()
  Protected i, k
  Sysmon_German = gGerman
  If gAlertText And gStatusText = gAlertText : gAlertText = AlertLine("  ") : gStatusText = gAlertText : EndIf
  SetText(gStatus, Tr(gStatusText)) : SetText(gThemeLabel, Tr("Theme:"))
  For i = 0 To 5
    SetText(gNow(i)\caption, Tr(StringField("CPU,Memory,Network,Processes,Up for,GPU", i + 1, ",")))
    If gNow(i)\bar : SetText(gNow(i)\bar, AUI::ControlGetText(gNow(i)\caption)) : EndIf
  Next
  For i = 0 To #ThemeCount - 1            ; in den Untermenüs ohne den Namen der Gruppe
    If i < #FirstSteam : AUI::ControlSetText(gThemeItem(i), Tr(gThemes(i)\name)) : Else : AUI::ControlSetText(gThemeItem(i), Trim(StringField(Tr(gThemes(i)\name), 2, ":"))) : EndIf
  Next
  For i = 0 To #Groups - 1 : AUI::ControlSetText(gThemeGroup(i), StringField(Tr(gThemes(GroupFirst(i))\name), 1, ":")) : Next
  AUI::ControlSetText(gInfo, Tr("Processor")) : AUI::ControlSetText(gKill, Tr("End process tree"))
  AUI::ControlSetText(gTable, Tr("Processes, Ctrl+1 to Ctrl+9 sort by column"))
  AUI::ControlSetText(gYes, Tr("Yes")) : AUI::ControlSetText(gNo, Tr("No"))
  AUI::ControlSetText(gFindLabel, Tr("Find:")) : AUI::ControlSetAccessibleName(gFind, Tr("Find a process by name or PID"))
  AUI::ControlSetText(gOpen, Tr("Open file location"))
  AUI::ControlSetText(gCopyName, Tr("Copy name")) : AUI::ControlSetText(gCopyPid, Tr("Copy PID")) : AUI::ControlSetText(gEndTree, Tr("End process tree"))
  AUI::ControlSetText(gCopyImage, Tr("Copy picture")) : AUI::ControlSetText(gSaveImage, Tr("Save picture as..."))
  For i = 0 To 2
    With gCommon(i)
      AUI::ControlSetText(\refresh, Tr("Refresh") + Chr(9) + "F5") : AUI::ControlSetText(\print, Tr("Print..."))
      AUI::ControlSetText(\find, Tr("Find a process") + Chr(9) + Tr("Ctrl+F")) : AUI::ControlSetText(\reset, Tr("Reset column widths"))
      AUI::ControlSetText(\csv, Tr("Save readings as CSV...")) : AUI::ControlSetText(\span, Tr("Span")) : AUI::ControlSetText(\alerts, Tr("Alerts"))
      For k = 0 To 3 : If k : AUI::ControlSetText(\spanStep[k], StringField(#Spans, k + 1, ",") + Tr(" minutes")) : Else : AUI::ControlSetText(\spanStep[k], Tr("1 minute")) : EndIf : Next
      AUI::ControlSetText(\alertCpu, ReplaceString(ReplaceString(Tr("CPU above %1 % for %2 seconds"), "%1", Str(gAlertCpuAt)), "%2", Str(gAlertCpuFor)))
      AUI::ControlSetText(\alertMem, ReplaceString(Tr("Memory above %1 %"), "%1", Str(gAlertMemAt)))
      AUI::ControlSetText(\alertDrive, ReplaceString(Tr("Drive with less than %1 % free"), "%1", Str(gAlertFree)))
      AUI::ControlSetText(\likeTm, Tr("Count like Task Manager")) : AUI::ControlSetValue(\likeTm, gLikeTm)
      AUI::ControlSetText(\onTop, Tr("Always on top")) : AUI::ControlSetValue(\onTop, gOnTop)
      AUI::ControlSetText(\tray, Tr("Icon next to the clock")) : AUI::ControlSetValue(\tray, gTrayWanted)
      AUI::ControlSetText(\language, Tr("Language"))
      AUI::ControlSetText(\zoomIn, Tr("Larger") + Chr(9) + Tr("Ctrl") + " +") : AUI::ControlSetText(\zoomOut, Tr("Smaller") + Chr(9) + Tr("Ctrl") + " -")
      AUI::ControlSetValue(\english, 1 - gGerman) : AUI::ControlSetValue(\german, gGerman)
      If IsUserAnAdmin_() : AUI::ControlSetText(\admin, Tr("Running as administrator")) : Else : AUI::ControlSetText(\admin, Tr("Restart as administrator")) : EndIf
      AUI::ControlEnable(\admin, 1 - IsUserAnAdmin_())
    EndWith
  Next
  ShowZoom() : ShowSwitches()
  ShowTab(gTab)
  ShowPick()
  SelectTheme(gThemeIndex)
  If *gLast
    ShowStats(*gLast)
    ChartUpdate(@gDisk) : ChartUpdate(@gClocks) : ChartUpdate(@gAct) : ChartUpdate(@gGpu)
  EndIf
EndProcedure

XIncludeFile "SysMonPB_Settings.pbi"

; Windows fragt dabei nach. Lehnt der Benutzer ab, läuft alles weiter
Procedure RestartAsAdmin()
  SettingsSave()                          ; das neue Programm liest sie, bevor dieses hier zu Ende ist
  If ShellExecute_(WindowID(#Win), "runas", ProgramFilename(), "", GetPathPart(ProgramFilename()), #SW_SHOWNORMAL) > 32 : gLeave = #True : EndIf
EndProcedure

; Pfeil nach links oder rechts: das vorige oder nächste Design. Ausgabe: 1 = erledigt. Dem Suchfeld, einem offenen Menü und dem
; Dialog bleiben die Tasten, ebenso den Reitern, wenn man mit der Tabulatortaste bei ihnen ist
Procedure ThemeKey(key, flags)
  Static last.q
  Protected focus = AUI::ViewGetFocus(gView)
  If key <> #VK_LEFT And key <> #VK_RIGHT : ProcedureReturn 0 : EndIf
  If gDialog Or gMenuOpen Or (gFinding And focus = gFind) Or (gKeyFocus And focus And (focus = gPanel Or focus = gHudSwitch)) : ProcedureReturn 0 : EndIf
  If (GetKeyState_(#VK_CONTROL) | GetKeyState_(#VK_SHIFT) | GetKeyState_(#VK_MENU)) & $8000 : ProcedureReturn 0 : EndIf
  If flags & $40000000 And ElapsedMilliseconds() - last < #ThemeRepeat : ProcedureReturn 1 : EndIf      ; festgehalten: nicht schneller, als man schauen kann
  last = ElapsedMilliseconds()
  PostEvent(#Event_NextTheme, #Win, 0, 0, 1 - 2 * Bool(key = #VK_LEFT))
  ProcedureReturn 1
EndProcedure

Procedure WindowProc(window, message, wParam, lParam)
  If message = #WM_KEYDOWN And ThemeKey(wParam, lParam) : ProcedureReturn 0 : EndIf      ; solange noch nichts im Fenster die Tastatur hat
  If lParam = $405 And message >= #WM_USER And message < $C000 : PostEvent(#Event_Balloon, #Win, 0) : EndIf      ; NIN_BALLOONUSERCLICK: Klick auf eine Warnung
  If message = #WM_ENDSESSION And wParam : SettingsSave() : EndIf
  If gTaskbarCreated And message = gTaskbarCreated : PostEvent(#Event_Taskbar, #Win, 0) : EndIf
  If message = #WM_CONTEXTMENU And wParam <> window     ; nicht auf Titelleiste und Rahmen
    PostEvent(#Event_Menu, #Win, 0, 0, Bool(lParam = -1))
    ProcedureReturn 0
  EndIf
  ProcedureReturn #PB_ProcessPureBasicEvents
EndProcedure

; Doppelklick ins Fenster: Vollbild und zurück. Nicht auf allem, was selbst auf Klicks reagiert, das meldet sich mit gClickUsed.
; Beide Klicks müssen frei sein
Procedure.i ViewProc(window, message, wParam, lParam)
  Static at.q, x, y, free
  Protected result, twice, px, py, now.q
  If message = #WM_MOUSEWHEEL And wParam & #MK_CONTROL      ; Strg und Mausrad
    PostEvent(#Event_Zoom, #Win, 0, 0, 1 - 2 * ((wParam >> 31) & 1))
    ProcedureReturn 0
  EndIf
  If message = #WM_KEYDOWN
    If wParam = #VK_TAB : gKeyFocus = 1 : EndIf
    If ThemeKey(wParam, lParam) : TipHide() : ProcedureReturn 0 : EndIf
  ElseIf message = #WM_LBUTTONDOWN
    gKeyFocus = 0
  EndIf
  Select message                          ; die Tooltips, siehe SysMonPB_Tips.pbi
    Case #WM_MOUSEMOVE : TipMove(lParam & $FFFF, (lParam >> 16) & $FFFF)
    Case #WM_TIMER : If wParam = #Timer_Tip : TipTimer() : ProcedureReturn 0 : EndIf
    Case #WM_LBUTTONDOWN, #WM_LBUTTONDBLCLK, #WM_RBUTTONDOWN, #WM_MOUSEWHEEL, #WM_KEYDOWN, #WM_KILLFOCUS : TipHide()
    Case #WM_MOUSELEAVE : TipHide() : gTipX = -1 : gTipY = -1
  EndSelect
  If message <> #WM_LBUTTONDOWN And message <> #WM_LBUTTONDBLCLK : ProcedureReturn CallWindowProc_(gOldView, window, message, wParam, lParam) : EndIf
  px = lParam & $FFFF : py = (lParam >> 16) & $FFFF : now = ElapsedMilliseconds()
  twice = Bool(free And now - at <= GetDoubleClickTime_() And Abs(px - x) <= GetSystemMetrics_(#SM_CXDOUBLECLK) And Abs(py - y) <= GetSystemMetrics_(#SM_CYDOUBLECLK))
  gClickUsed = 0
  result = CallWindowProc_(gOldView, window, message, wParam, lParam)
  If gFinding And GetCursor_() = LoadCursor_(0, #IDC_IBEAM) : gClickUsed = 1 : EndIf      ; das Suchfeld
  free = Bool(gClickUsed = 0 And gDialog = 0) : at = now : x = px : y = py
  If twice And free : free = 0 : PostEvent(#Event_Fullscreen, #Win, 0, 0, 0) : EndIf
  ProcedureReturn result
EndProcedure

Procedure BuildWindow()
  Protected i, k, caption.s
  DataInit(@mCpu, "CPU load, %", "All", #Last + 1, 100) : mCpu\s(0)\color = -1
  DataInit(@mMem, "Memory, GB", "In use" + #LF$ + "Committed", #Last + 1, 0)
  DataInit(@mNet, "Network, KB/s", "Received" + #LF$ + "Sent", #Last + 1, 0)
  DataInit(@mGpu, "GPU load, %", "GPU", #Last + 1, 100) : DataInit(@mAct, "Drive activity, %", "C:", #Last + 1, 100) : DataInit(@mTraffic, "Drive traffic, KB/s", "C:|read" + #LF$ + "C:|written", #Last + 1, 0)
  DataInit(@dDisk, "Disk space, GB", "Used" + #LF$ + "Free", 1, 0)
  DataInit(@dClocks, "Clock now, MHz per logical processor", "MHz", 1, 0)

  SteamCreate() : ShipCreate()            ; liegt unter allem anderen
  gStatus = TextCreate(Tr(gStatusText), 1100)
  AUI::ControlSetAccessibleLive(gStatus, AUI::#Live_Polite)
  gThemeLabel = TextCreate("Theme:", 1100 | #Text_AtRight)
  gTheme = AUI::CustomCreate(gView, 0, 0, 0, 0, "Theme", AUI::#Role_Button, @ThemeProc(), 0)
  gThemeMenu = AUI::MenuCreate(gView)
  For i = 0 To #FirstSteam - 1 : gThemeItem(i) = AUI::MenuAdd(gThemeMenu, gThemes(i)\name) : Next
  AUI::MenuAdd(gThemeMenu, "")
  For i = 0 To #Groups - 1                ; die aufwendigen Designs, je Gruppe ein Untermenü
    gThemeGroup(i) = AUI::MenuAddSub(gThemeMenu, "-")
    For k = GroupFirst(i) To GroupFirst(i + 1) - 1 : gThemeItem(k) = AUI::MenuAdd(gThemeGroup(i), "-") : Next
  Next

  gFrame = AUI::CustomCreate(gView, 0, 0, 0, 0, "", AUI::#Role_Image, @FrameProc(), 0)
  For i = 0 To 5
    caption = StringField("CPU,Memory,Network,Processes,Up for,GPU", i + 1, ",")
    gNow(i)\caption = TextCreate(caption, 935 | #Text_Dim)
    gNow(i)\value = TextCreate("--", 1265 | #Text_Semi)
    If i < 2 Or i = 5 : gNow(i)\bar = AUI::CustomCreate(gView, 0, 0, 0, 0, caption, AUI::#Role_Progress, @ProgressProc(), 0) : EndIf
    gNow(i)\note = TextCreate("", 935 | #Text_Dim)
  Next

  gCpu\allToggles = #True
  ChartCreate(gView, @gCpu, #Chart_Line, @mCpu, #True)
  ChartCreate(gView, @gMem, #Chart_Line, @mMem, #True)
  ChartCreate(gView, @gNet, #Chart_Line, @mNet, #True)

  gPanel = AUI::CustomCreate(gView, 0, 0, 0, 0, "", AUI::#Role_General, @PanelProc(), 0)
  ChartCreate(gView, @gDisk, #Chart_Disk, @dDisk, #True)
  gInfoScroll\grab = -1
  gInfo = AUI::CustomCreate(gView, 0, 0, 0, 0, "Processor", AUI::#Role_List, @InfoProc(), 0)
  ChartCreate(gView, @gClocks, #Chart_Bars, @dClocks, #False)
  ChartCreate(gView, @gAct, #Chart_Line, @mAct, #True) : ChartCreate(gView, @gGpu, #Chart_Line, @mGpu, #True)
  ChartFrom(@gAct, @mAct) : ChartFrom(@gGpu, @mGpu)

  gPick = TextCreate("", 1100)
  gKill = AUI::CustomCreate(gView, 0, 0, 0, 0, "End process tree", AUI::#Role_Button, @KillProc(), 0)
  gTableScroll\grab = -1
  gTable = AUI::CustomCreate(gView, 0, 0, 0, 0, "Processes, Ctrl+1 to Ctrl+9 sort by column", AUI::#Role_List, @TableProc(), 0)
  gFindLabel = TextCreate("Find:", 1100 | #Text_AtRight)
  gFind = AUI::TextFieldCreate(gView, 0, 0, 0, 0, "")
  ShowControl(gFindLabel, #False) : ShowControl(gFind, #False)
  gBar = AUI::CustomCreate(gView, 0, 0, 0, 0, "", AUI::#Role_Text, @StatusBarProc(), 0)

  ShipCreateTop()
  gShade = AUI::CustomCreate(gView, 0, 0, 0, 0, "", AUI::#Role_Text, @ShadeProc(), 0)      ; zuletzt angelegt, liegt also oben
  gYes = AUI::CustomCreate(gView, 0, 0, 0, 0, "Yes", AUI::#Role_Button, @ButtonProc(), 1)
  gNo = AUI::CustomCreate(gView, 0, 0, 0, 0, "No", AUI::#Role_Button, @ButtonProc(), 0)
  ShowControl(gShade, #False) : ShowControl(gYes, #False) : ShowControl(gNo, #False)
  gRowMenu = AUI::MenuCreate(gView)
  gOpen = AUI::MenuAdd(gRowMenu, "-") : gCopyName = AUI::MenuAdd(gRowMenu, "-") : gCopyPid = AUI::MenuAdd(gRowMenu, "-")
  AUI::MenuAdd(gRowMenu, "")
  gEndTree = AUI::MenuAdd(gRowMenu, "-")
  AUI::MenuAdd(gRowMenu, "")
  AddCommon(gRowMenu, @gCommon(0))
  gMainMenu = AUI::MenuCreate(gView)
  AddCommon(gMainMenu, @gCommon(1))
  gPanelMenu = AUI::MenuCreate(gView)
  gCopyImage = AUI::MenuAdd(gPanelMenu, "-") : gSaveImage = AUI::MenuAdd(gPanelMenu, "-")
  AUI::MenuAdd(gPanelMenu, "")
  AddCommon(gPanelMenu, @gCommon(2))
  AddKeyboardShortcut(#Win, #PB_Shortcut_F5, #Key_Refresh) : AddKeyboardShortcut(#Win, #PB_Shortcut_F11, #Key_Fullscreen)
  AddKeyboardShortcut(#Win, #PB_Shortcut_Control | #PB_Shortcut_F, #Key_Find)
  AddKeyboardShortcut(#Win, #PB_Shortcut_Control | #PB_Shortcut_Add, #Key_ZoomIn) : AddKeyboardShortcut(#Win, #PB_Shortcut_Control | #VK_OEM_PLUS, #Key_ZoomIn)
  AddKeyboardShortcut(#Win, #PB_Shortcut_Control | #PB_Shortcut_Subtract, #Key_ZoomOut) : AddKeyboardShortcut(#Win, #PB_Shortcut_Control | #VK_OEM_MINUS, #Key_ZoomOut)
  AddKeyboardShortcut(#Win, #PB_Shortcut_Control | #PB_Shortcut_0, #Key_ZoomReset) : AddKeyboardShortcut(#Win, #PB_Shortcut_Control | #PB_Shortcut_Pad0, #Key_ZoomReset)
  For i = 0 To #Columns - 1
    AddKeyboardShortcut(#Win, #PB_Shortcut_Control | (#PB_Shortcut_1 + i), #Key_Sort + i)
  Next
EndProcedure

; ohne Rahmen über den ganzen Bildschirm, auf dem das Fenster liegt, und wieder zurück
Procedure Fullscreen(on)
  Protected window = WindowID(#Win), m.MONITORINFO
  If on = gFullscreen : ProcedureReturn : EndIf
  If on
    m\cbSize = SizeOf(MONITORINFO) : gBefore\length = SizeOf(WINDOWPLACEMENT)
    If GetWindowPlacement_(window, @gBefore) = 0 Or GetMonitorInfo_(MonitorFromWindow_(window, #MONITOR_DEFAULTTONEAREST), @m) = 0 : ProcedureReturn : EndIf
    gBeforeStyle = GetWindowLongPtr_(window, #GWL_STYLE) : gFullscreen = 1
    SetWindowLongPtr_(window, #GWL_STYLE, gBeforeStyle & ~(#WS_CAPTION | #WS_THICKFRAME | #WS_MAXIMIZE))
    SetWindowPos_(window, 0, m\rcMonitor\left, m\rcMonitor\top, m\rcMonitor\right - m\rcMonitor\left, m\rcMonitor\bottom - m\rcMonitor\top, #SWP_NOZORDER | #SWP_FRAMECHANGED)
  Else
    gFullscreen = 0
    SetWindowLongPtr_(window, #GWL_STYLE, gBeforeStyle)
    SetWindowPlacement_(window, @gBefore)
    SetWindowPos_(window, 0, 0, 0, 0, 0, #SWP_NOZORDER | #SWP_NOMOVE | #SWP_NOSIZE | #SWP_FRAMECHANGED)
  EndIf
  Layout()
EndProcedure

; schaltet die Zählweise um. Der Verlauf beginnt neu, sonst stünden zwei Zählweisen in einer Linie
Procedure LikeTaskManager(on)
  Protected i
  gLikeTm = on
  For i = 0 To 2 : AUI::ControlSetValue(gCommon(i)\likeTm, on) : Next
  If gSelPid >= 0 : pMem\s(0)\name = OwnMemory() : EndIf
  If *gLast : SwapCount(*gLast) : ShowStats(*gLast) : EndIf
  Refresh()
EndProcedure

; zurück aus der Taskleiste: Was inzwischen gemessen wurde, kommt jetzt ins Fenster
Procedure OnRestore()
  Layout()
  If *gLast And IsIconic_(WindowID(#Win)) = 0 : ShowStats(*gLast) : EndIf
EndProcedure

XIncludeFile "SysMonPB_Tray.pbi"
XIncludeFile "SysMonPB_Alerts.pbi"

Procedure OnClick(control)
  Protected i, row = AUI::ControlGetValue(gTable), name.s
  Select control
    Case gTheme : OpenMenu(gThemeMenu, gTheme)
    Case gKill, gEndTree : OnPick() : OnKill()
    Case gYes : OnAnswer(#True)
    Case gNo : OnAnswer(#False)
    Case gCopyName : If row > 0 And row < gRowCount : SetClipboardText(gRows(row)\name) : EndIf
    Case gCopyPid : If row > 0 And row < gRowCount : SetClipboardText(Str(gRows(row)\pid)) : EndIf
    Case gOpen
      If row > 0 And row < gRowCount : name = Sysmon_Path(gRows(row)\pid, gRows(row)\name) : EndIf
      If name : RunProgram("explorer.exe", "/select," + Chr(34) + name + Chr(34), "") : EndIf
    Case gCopyImage : CopyPanel(gMenuPanel)
    Case gSaveImage : SavePanel(gMenuPanel)
    Case gCommon(0)\refresh, gCommon(1)\refresh, gCommon(2)\refresh : Refresh()
    Case gCommon(0)\print, gCommon(1)\print, gCommon(2)\print : PrintOut()
    Case gCommon(0)\csv, gCommon(1)\csv, gCommon(2)\csv : SaveCsv()
    Case gCommon(0)\alertCpu, gCommon(1)\alertCpu, gCommon(2)\alertCpu : gAlertCpu = 1 - gAlertCpu : AlertReset()
    Case gCommon(0)\alertMem, gCommon(1)\alertMem, gCommon(2)\alertMem : gAlertMem = 1 - gAlertMem : AlertReset()
    Case gCommon(0)\alertDrive, gCommon(1)\alertDrive, gCommon(2)\alertDrive : gAlertDrive = 1 - gAlertDrive : AlertReset()
    Case gCommon(0)\find, gCommon(1)\find, gCommon(2)\find : ShowFind(#True)
    Case gCommon(0)\reset, gCommon(1)\reset, gCommon(2)\reset : FillMemory(@gWidth(), #Columns * SizeOf(Integer), 0) : AUI::CustomRedraw(gTable)
    Case gCommon(0)\likeTm, gCommon(1)\likeTm, gCommon(2)\likeTm : LikeTaskManager(1 - gLikeTm)
    Case gCommon(0)\onTop, gCommon(1)\onTop, gCommon(2)\onTop : AlwaysOnTop(1 - gOnTop)
    Case gCommon(0)\tray, gCommon(1)\tray, gCommon(2)\tray : TrayWant(1 - gTrayWanted)
    Case gCommon(0)\english, gCommon(1)\english, gCommon(2)\english : gGerman = 0 : ShowLanguage()
    Case gCommon(0)\german, gCommon(1)\german, gCommon(2)\german : gGerman = 1 : ShowLanguage()
    Case gCommon(0)\zoomIn, gCommon(1)\zoomIn, gCommon(2)\zoomIn : ZoomStep(1)
    Case gCommon(0)\zoomOut, gCommon(1)\zoomOut, gCommon(2)\zoomOut : ZoomStep(-1)
    Case gCommon(0)\admin, gCommon(1)\admin, gCommon(2)\admin : RestartAsAdmin()
    Default
      For i = 0 To #ThemeCount - 1
        If control = gThemeItem(i) : SelectTheme(i) : ProcedureReturn : EndIf
      Next
      For i = 0 To 11
        If control = gCommon(i / 4)\spanStep[i % 4] : SetSpan(Val(StringField(#Spans, i % 4 + 1, ","))) : ProcedureReturn : EndIf
      Next
      For i = 0 To 3 * #Zooms - 1
        If control = gCommon(i / #Zooms)\zoomStep[i % #Zooms] : SetZoom(Val(StringField(#ZoomSteps, i % #Zooms + 1, ","))) : ProcedureReturn : EndIf
      Next
  EndSelect
EndProcedure

Procedure Main()
  Protected *s.sysmon_stats, w = 1920, h = 1080, big
  FontStart()
  If AUI::Init() = 0
    MessageRequester(#Title$, "AsmUI does not start, error " + Str(AUI::LastError()), #PB_MessageRequester_Error)
    End 1
  EndIf
  gScale = DesktopResolutionX()
  LoadThemes() : LoadWords() : SettingsLoad()
  ; 1920 x 1080 wie das Original; ist der Bildschirm dafür zu klein, füllt das Fenster ihn aus
  ExamineDesktops()
  If DesktopUnscaledX(DesktopWidth(0)) < w + 16 Or DesktopUnscaledY(DesktopHeight(0)) < h + 80 : big = 1 : w = #MinWidth : h = #MinHeight : EndIf
  OpenWindow(#Win, 0, 0, w, h, #Title$, #PB_Window_SystemMenu | #PB_Window_MinimizeGadget | #PB_Window_MaximizeGadget |
                                        #PB_Window_SizeGadget | #PB_Window_ScreenCentered | #PB_Window_Invisible)
  WindowBounds(#Win, #MinWidth, #MinHeight, #PB_Ignore, #PB_Ignore)
  gView = AUI::ViewCreate(WindowID(#Win), 0, 0, w, h)
  If gView = 0
    MessageRequester(#Title$, "The view could not be created, error " + Str(AUI::LastError()), #PB_MessageRequester_Error)
    End 1
  EndIf
  UseTheme(gThemeIndex)
  BuildWindow()
  ShowLanguage()
  gTaskbarCreated = RegisterWindowMessage_("TaskbarCreated")
  SetWindowCallback(@WindowProc(), #Win)
  gOldView = SetWindowLongPtr_(AUI::ViewWindow(gView), #GWLP_WNDPROC, @ViewProc())
  BindEvent(#PB_Event_SizeWindow, @Layout(), #Win)
  BindEvent(#PB_Event_MaximizeWindow, @OnRestore(), #Win)
  BindEvent(#PB_Event_RestoreWindow, @OnRestore(), #Win)
  If gPlaceKnown : big = SettingsWindow() : Else : SettingsWindow() : EndIf
  If big : SetWindowState(#Win, #PB_Window_Maximize) : EndIf
  HideWindow(#Win, #False)
  Layout()
  If gOnTop : AlwaysOnTop(#True) : EndIf
  TrayShow()

  gWorker = CreateThread(@Worker(), 0)
  If gWorker = 0 : ShowStatus("No figures: the reading thread could not be started") : EndIf
  gBusy = #True : SignalSemaphore(gTick)
  AddWindowTimer(#Win, 1, 1000)

  Repeat
    Select WaitWindowEvent()
      Case #PB_Event_Timer                ; nie zwei Messungen zugleich, auch wenn eine länger dauert
        If EventTimer() = #Timer_Hint
          HintCheck()
        ElseIf EventTimer() = #Timer_Steam
          SteamTick()
        ElseIf EventTimer() = #Timer_Ship
          ShipTick()
        ElseIf gBusy = 0
          gBusy = #True : gAsked = ElapsedMilliseconds() : SignalSemaphore(gTick)
        EndIf
      Case #Event_Stats
        gBusy = #False
        *s = EventData()
        If *s
          If *gLast : FreeStructure(*gLast) : EndIf
          *gLast = *s
          If gLikeTm : SwapCount(*s) : EndIf
          Collect(*s) : TrayUpdate(*s) : AlertCheck(*s) : SettingsTick()
          If IsIconic_(WindowID(#Win)) = 0
            ShowStats(*s)
            If gTidy : gTidy - 1 : If gTidy = 0 : Tidy() : EndIf : EndIf
          EndIf
        EndIf
      Case #Event_Killed : OnKilled(EventData())
      Case #PB_Event_Menu
        Select EventMenu()
          Case #Key_Find : ShowFind(#True)
          Case #Key_Refresh : Refresh()
          Case #Key_Escape : 
            If gDialog
              OnAnswer(#False)
            ElseIf gFinding
              ShowFind(#False)
            ElseIf ElapsedMilliseconds() - gMenuClosed > 700      ; nicht mit demselben Tastendruck, der ein Menü schloss
              gLeave = #True
            EndIf
          Case #Key_Fullscreen : Fullscreen(1 - gFullscreen)
          Case #Key_ZoomIn : ZoomStep(1)
          Case #Key_ZoomOut : ZoomStep(-1)
          Case #Key_ZoomReset : SetZoom(100)
          Case #Tray_Open : TrayOpen()
          Case #Tray_OnTop : AlwaysOnTop(1 - gOnTop)
          Case #Tray_Quit : gLeave = #True
          Default : If gDialog = 0 And EventMenu() >= #Key_Sort And EventMenu() < #Key_Sort + #Columns : SortBy(EventMenu() - #Key_Sort) : EndIf
        EndSelect
      Case #PB_Event_SysTray
        If EventType() = #PB_EventType_RightClick : TrayPopup() : ElseIf EventType() = #PB_EventType_LeftClick : TrayOpen() : EndIf
      Case #PB_Event_MinimizeWindow : TrayMinimize()
      Case #Event_Taskbar : TrayAgain()
      Case #Event_Balloon : TrayOpen()
      Case #Event_Fullscreen : Fullscreen(1 - gFullscreen)
      Case #Event_Zoom : ZoomStep(EventData())
      Case #Event_NextTheme : If gDialog = 0 : SelectTheme((gThemeIndex + #ThemeCount + EventData()) % #ThemeCount) : EndIf
      Case #Event_Menu
        If gDialog = 0
          If EventData() : OpenMenu(gMainMenu, gTheme) : Else : OpenMenu(gMainMenu, 0) : EndIf
        EndIf
      Case AUI::#Event
        Select EventType()
          Case AUI::#Event_Theme : UseTheme(gThemeIndex) : gTidy = 2 : Layout() : RedrawAll()
          Case AUI::#Event_Click : OnClick(EventData())
          Case AUI::#Event_Change
            If EventData() = gTable : OnPick() : ElseIf EventData() = gFind : OnFind() : EndIf
        EndSelect
      Case #PB_Event_CloseWindow
        Break
    EndSelect
  Until gLeave
  SettingsSave() : TrayHide()

  gQuit = #True
  SignalSemaphore(gTick)
  If gWorker : WaitThread(gWorker, 3000) : EndIf
  If gKillThread : WaitThread(gKillThread, 3000) : EndIf
  ProcedureReturn AUI::Shutdown()
EndProcedure

End Bool(Main() <> 0)

; IDE Options = PureBasic 6.50 (Windows - x64)
; EnableThread
; DPIAware
; UseIcon = ..\assets\SysMonPB.ico
; Executable = ..\dist\SysMonPB.exe
; AddResource = ..\assets\SysMonPB.rc
; Compiler = PureBasic 6.50 (Windows - x64)
