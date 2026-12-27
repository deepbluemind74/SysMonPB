; Werkzeuge, die sich die Submarine-, Cockpit- und Audio-Designs teilen: die größten Verbraucher, die Laufwerke,
; Rundinstrumente und Verläufe für den Hintergrund. Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.

#Tops = 8

Global Dim gTopName.s(#Tops - 1), Dim gTopLoad.f(#Tops - 1), Dim gTopPid(#Tops - 1), gTopCount
Global Dim gDrvName.s(3), Dim gDrvUsed.f(3), Dim gDrvFree.s(3), gDrvCount

; die acht Prozesse mit der größten CPU-Last und die ersten vier Laufwerke der letzten Messung
Procedure KitStats(*s.sysmon_stats)
  Protected i
  gTopCount = 0 : gDrvCount = 0
  If *s = 0 : ProcedureReturn : EndIf
  ForEach *s\procs()
    If *s\procs()\pid <= 4 : Continue : EndIf
    If gTopCount = #Tops And *s\procs()\cpu <= gTopLoad(#Tops - 1) : Continue : EndIf
    i = gTopCount : If i = #Tops : i = #Tops - 1 : Else : gTopCount + 1 : EndIf
    While i > 0 And *s\procs()\cpu > gTopLoad(i - 1) : gTopLoad(i) = gTopLoad(i - 1) : gTopName(i) = gTopName(i - 1) : gTopPid(i) = gTopPid(i - 1) : i - 1 : Wend
    gTopLoad(i) = *s\procs()\cpu : gTopName(i) = *s\procs()\name : gTopPid(i) = *s\procs()\pid
  Next
  ForEach *s\drives()
    If *s\drives()\total <= 0 : Continue : EndIf
    gDrvName(gDrvCount) = Left(*s\drives()\name, 2) : gDrvFree(gDrvCount) = GB(*s\drives()\free)
    gDrvUsed(gDrvCount) = (*s\drives()\total - *s\drives()\free) * 100.0 / *s\drives()\total
    gDrvCount + 1 : If gDrvCount > 3 : Break : EndIf
  Next
EndProcedure

; ein Laufwerk darf voller sein als Prozessor oder Speicher
Procedure.l DriveColor(used.f, normal.l)
  If used >= 98 : ProcedureReturn th\red : EndIf
  If used >= 90 : ProcedureReturn RGB(255, 184, 40) : EndIf
  ProcedureReturn normal
EndProcedure

; Name ohne ".exe", höchstens n Zeichen
Procedure.s ShortName(name.s, n)
  If LCase(Right(name, 4)) = ".exe" : name = Left(name, Len(name) - 4) : EndIf
  If Len(name) > n : name = Left(name, n - 1) + "…" : EndIf
  ProcedureReturn name
EndProcedure

; Wert einer der vier großen Anzeigen: 0 CPU, 1 Speicher, 2 empfangen, 3 gesendet
Procedure.s DialText(arg)
  If arg < 2 : ProcedureReturn Str(Round(gDialWant(arg), #PB_Round_Nearest)) + " %" : EndIf
  If *gLast = 0 : ProcedureReturn "" : EndIf
  If arg = 2 : ProcedureReturn Rate(*gLast\netin) : EndIf
  ProcedureReturn Rate(*gLast\netout)
EndProcedure

; ---------------------------------------------------------------- in einem Control

; Schrift, die in die Breite passt
Procedure PutFit(x.f, y.f, w.f, h.f, text.s, color.l, flags, size.f, font)
  Protected wide.f = Wide(text, 0, size, font)
  If gGrow > 1 : wide * 1.2 : EndIf       ; diese Schriften laufen kleiner nicht im selben Maß schmaler
  If wide > w - 2 And wide > 0 : size * (w - 2) / wide : EndIf
  Put(x, y, w, h, text, color, flags, size, font)
EndProcedure

Procedure KitOval(x.f, y.f, rx.f, ry.f)
  Protected a.f = rx * 0.5523, b.f = ry * 0.5523
  AUI::PathMove(x - rx, y) : AUI::PathCurve(x - rx, y - b, x - a, y - ry, x, y - ry) : AUI::PathCurve(x + a, y - ry, x + rx, y - b, x + rx, y)
  AUI::PathCurve(x + rx, y + b, x + a, y + ry, x, y + ry) : AUI::PathCurve(x - a, y + ry, x - rx, y + b, x - rx, y) : AUI::PathClose()
EndProcedure

; Skala eines Rundinstruments von 0 bis 100 über 270 Grad; numbers = 0 ohne Zahlen
Procedure KitScale(x.f, y.f, r.f, ink.l, numbers, size.f)
  Protected i, a.f, l.f
  AUI::PathArc(x, y, r * 0.86, 81, 54) : AUI::PathStroke(RGB(206, 44, 34), r * 0.07)
  For i = 0 To 20
    a = Radian(i * 13.5 - 135) : l = 0.82 - 0.09 * Every(i, 4)
    AUI::PaintLine(x + Sin(a) * r * l, y - Cos(a) * r * l, x + Sin(a) * r * 0.9, y - Cos(a) * r * 0.9, ink, 0.9 + 0.8 * Every(i, 4))
    If numbers And Rest(i, 4) = 0 : Put(x + Sin(a) * r * 0.58 - 16, y - Cos(a) * r * 0.58 - 8, 32, 16, Str(i * 5), ink, AUI::#Text_Center, size, gFontUi) : EndIf
  Next
EndProcedure

Procedure KitHand(x.f, y.f, r.f, v.f, color.l, width.f)
  Protected a.f = Radian(v * 2.7 - 135)
  AUI::PaintLine(x - Sin(a) * r * 0.2 + 1, y + Cos(a) * r * 0.2 + 2, x + Sin(a) * r * 0.8 + 1, y - Cos(a) * r * 0.8 + 2, RGBA(0, 0, 0, 90), width)
  AUI::PaintLine(x - Sin(a) * r * 0.2, y + Cos(a) * r * 0.2, x + Sin(a) * r * 0.8, y - Cos(a) * r * 0.8, color, width)
EndProcedure

; ---------------------------------------------------------------- im Hintergrundbild

Procedure VGrad(x.d, y.d, w.d, h.d, a, b)
  AddPathBox(x, y, w, h) : VectorSourceLinearGradient(0, y - 1, 0, y + h + 1) : VectorSourceGradientColor(a, 0) : VectorSourceGradientColor(b, 1) : FillPath()
EndProcedure

Procedure RoundGrad(x.d, y.d, w.d, h.d, r.d, a, b)
  SteamRound(x, y, w, h, r) : VectorSourceLinearGradient(0, y - 1, 0, y + h + 1) : VectorSourceGradientColor(a, 0) : VectorSourceGradientColor(b, 1) : FillPath()
EndProcedure

Procedure RoundLine(x.d, y.d, w.d, h.d, r.d, color, width.d)
  SteamRound(x, y, w, h, r) : VectorSourceColor(color) : StrokePath(width)
EndProcedure

Procedure Ball(x.d, y.d, r.d, a, b, shift.d = 0)
  AddPathCircle(x, y, r) : VectorSourceCircularGradient(x, y, r * 1.02, -r * shift, -r * shift) : VectorSourceGradientColor(a, 0) : VectorSourceGradientColor(b, 1) : FillPath()
EndProcedure

Procedure Disc(x.d, y.d, r.d, color)
  AddPathCircle(x, y, r) : VectorSourceColor(color) : FillPath()
EndProcedure

; Schraube mit Schlitz
Procedure Slot(x.d, y.d, r.d, angle.d)
  Disc(x + 0.7, y + 1, r + 0.6, RGBA(0, 0, 0, 110)) : Ball(x, y, r, RGBA(226, 228, 226, 255), RGBA(96, 98, 98, 255), 0.35)
  MovePathCursor(x - Cos(Radian(angle)) * r * 0.75, y - Sin(Radian(angle)) * r * 0.75) : AddPathLine(x + Cos(Radian(angle)) * r * 0.75, y + Sin(Radian(angle)) * r * 0.75)
  VectorSourceColor(RGBA(30, 32, 32, 230)) : StrokePath(r * 0.3)
EndProcedure

Procedure.i KitChart(i)
  If i = 0 : ProcedureReturn @gCpu : ElseIf i = 1 : ProcedureReturn @gMem : EndIf
  ProcedureReturn @gNet
EndProcedure
