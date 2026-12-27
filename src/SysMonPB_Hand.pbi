; Zeichnen wie von Hand, für die Notebook- und Kids-Designs: Linien, die zittern, Kreise, die nicht ganz rund sind,
; Flächen, die nur ausgemalt sind. Alles gibt es zweimal: Hand...() zeichnet in einem Control, Sk...() ins Hintergrundbild.
; Der Zufall kommt aus gHandSeed. Wer vor dem Zeichnen denselben Startwert setzt, bekommt dieselbe Linie, nichts flackert.
; gHand (SysMonPB_Look.pbi): 1 = Stift, 2 = Wachsmalstift. Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.

Procedure.f Jit(a.f)
  Protected k
  gHandSeed = (gHandSeed * 1103515245 + 12345) & $7FFFFFFF
  k = (gHandSeed >> 9) % 2001 - 1000
  ProcedureReturn a * k / 1000
EndProcedure

; ---------------------------------------------------------------- in einem Control

; hängt eine zittrige Strecke an den laufenden Pfad
Procedure HandTo(x1.f, y1.f, x2.f, y2.f, j.f)
  Protected i, n = Int(Sqr(Pow(x2 - x1, 2) + Pow(y2 - y1, 2)) / 55) + 1, px.f = x1, py.f = y1, qx.f, qy.f
  For i = 1 To n
    qx = x1 + (x2 - x1) * i / n + Jit(j * 0.7) : qy = y1 + (y2 - y1) * i / n + Jit(j * 0.7)
    AUI::PathCurve(px + (qx - px) * 0.33 + Jit(j), py + (qy - py) * 0.33 + Jit(j), px + (qx - px) * 0.67 + Jit(j), py + (qy - py) * 0.67 + Jit(j), qx, qy)
    px = qx : py = qy
  Next
EndProcedure

; zieht den laufenden Pfad nach; ein Wachsmalstift deckt nicht ganz und ist in der Mitte kräftiger
Procedure HandStroke(color.l, width.f)
  If gHand = 2 And width > 1.8
    AUI::PathStroke(Fade(color, 150), width) : AUI::PathStroke(Fade(color, 150), width * 0.55)
  Else
    AUI::PathStroke(color, width)
  EndIf
EndProcedure

Procedure HandLine(x1.f, y1.f, x2.f, y2.f, color.l, width.f)
  Protected j.f = 0.5 + 0.45 * gHand
  AUI::PathMove(x1 + Jit(j * 0.6), y1 + Jit(j * 0.6)) : HandTo(x1, y1, x2, y2, j) : HandStroke(color, width)
EndProcedure

; vier Striche, die an den Ecken etwas überstehen
Procedure HandBox(x.f, y.f, w.f, h.f, color.l, width.f)
  Protected o.f = 1 + gHand, j.f = 0.4 + 0.4 * gHand
  If o > w * 0.1 : o = w * 0.1 : EndIf
  AUI::PathMove(x - Abs(Jit(o)), y + Jit(j)) : HandTo(x, y, x + w, y, j) : AUI::PathMove(x + w + Jit(j), y - Abs(Jit(o))) : HandTo(x + w, y, x + w, y + h, j)
  AUI::PathMove(x + w + Abs(Jit(o)), y + h + Jit(j)) : HandTo(x + w, y + h, x, y + h, j) : AUI::PathMove(x + Jit(j), y + h + Abs(Jit(o))) : HandTo(x, y + h, x, y, j)
  HandStroke(color, width)
EndProcedure

; Bogen, rx und ry in den Achsen, Winkel in Grad, 0 ist oben; bei 360 Grad überlappen sich Anfang und Ende
Procedure HandArcPath(x.f, y.f, rx.f, ry.f, start.f, sweep.f)
  Protected i, n = Int(Abs(sweep) / 12 * (1 + rx / 50)) + 2, a.f, p.f = Jit(3), q.f = Jit(3), r.f, wave.f = 0.008 + 0.012 * gHand
  For i = 0 To n
    a = Radian(start + sweep * i / n) : r = 1 + wave * Sin(2 * a + p) + wave * 0.7 * Sin(3 * a + q) + wave * i / n
    If i : AUI::PathLine(x + Sin(a) * rx * r, y - Cos(a) * ry * r) : Else : AUI::PathMove(x + Sin(a) * rx * r, y - Cos(a) * ry * r) : EndIf
  Next
EndProcedure

Procedure HandArc(x.f, y.f, r.f, start.f, sweep.f, color.l, width.f)
  HandArcPath(x, y, r, r, start, sweep) : HandStroke(color, width)
EndProcedure

Procedure HandOval(x.f, y.f, rx.f, ry.f, color.l, width.f)
  HandArcPath(x, y, rx, ry, Jit(60), 368) : HandStroke(color, width)
EndProcedure

Procedure HandBlob(x.f, y.f, rx.f, ry.f, color.l)
  HandArcPath(x, y, rx, ry, 0, 360) : AUI::PathClose() : AUI::PathFill(color)
EndProcedure

; malt ein Rechteck mit schrägem Zickzack aus
Procedure HandFill(x.f, y.f, w.f, h.f, color.l, width.f, gap.f)
  Protected i, n, px.f, slant.f = 5
  If w < 3 Or h < 2 : ProcedureReturn : EndIf
  If slant > w * 0.3 : slant = w * 0.3 : EndIf
  n = Int((w - slant) / gap) : If n < 1 : n = 1 : EndIf
  AUI::PathMove(x + 1, y + h)
  For i = 0 To n
    px = x + (w - slant) * i / n
    AUI::PathLine(px + slant + Jit(1), y + 1 + Abs(Jit(1.4))) : If i < n : AUI::PathLine(px + gap + Jit(1), y + h - 1 - Abs(Jit(1.4))) : EndIf
  Next
  AUI::PathStroke(color, width)
EndProcedure

; dasselbe für einen Kreis; level = bis zu dieser Höhe, 0 bis 1
Procedure HandRound(x.f, y.f, rx.f, ry.f, level.f, color.l, width.f, gap.f)
  Protected i, n = Int(2 * ry * level / gap), py.f, half.f
  If n < 1 : ProcedureReturn : EndIf
  For i = 0 To n
    py = ry * 0.96 - i * gap : If Abs(py) >= ry : Continue : EndIf
    half = rx * Sqr(1 - py * py / (ry * ry)) - 1.5 : If half < 1 : half = 1 : EndIf
    If Rest(i, 2) : half = -half : EndIf
    If i : AUI::PathLine(x + half + Jit(1.5), y + py) : Else : AUI::PathMove(x + half, y + py) : EndIf
    AUI::PathLine(x - half + Jit(1.5), y + py - gap * 0.4)
  Next
  HandStroke(color, width)
EndProcedure

; ein Pfeil mit offener Spitze
Procedure HandArrow(x1.f, y1.f, x2.f, y2.f, color.l, width.f, size.f)
  Protected a.f = ATan2(x2 - x1, y2 - y1)
  HandLine(x1, y1, x2, y2, color, width)
  AUI::PathMove(x2 - Cos(a - 0.5) * size, y2 - Sin(a - 0.5) * size) : AUI::PathLine(x2, y2) : AUI::PathLine(x2 - Cos(a + 0.5) * size, y2 - Sin(a + 0.5) * size) : HandStroke(color, width)
EndProcedure

; Gesicht: mood 0 lacht, 1 ist sich nicht sicher, 2 erschrickt
Procedure HandFace(x.f, y.f, r.f, mood, color.l, width.f)
  AUI::PaintCircle(x - r * 0.35, y - r * 0.2, r * 0.1 + 0.6, color, 0) : AUI::PaintCircle(x + r * 0.35, y - r * 0.2, r * 0.1 + 0.6, color, 0)
  Select mood
    Case 0 : AUI::PathMove(x - r * 0.45, y + r * 0.2) : AUI::PathCurve(x - r * 0.25, y + r * 0.62, x + r * 0.25, y + r * 0.62, x + r * 0.45, y + r * 0.2) : AUI::PathStroke(color, width)
    Case 1 : HandLine(x - r * 0.35, y + r * 0.38, x + r * 0.35, y + r * 0.34, color, width)
    Default : HandOval(x, y + r * 0.42, r * 0.17, r * 0.22, color, width)
  EndSelect
EndProcedure

Procedure Mood(v.f)
  ProcedureReturn Bool(v >= 80) + Bool(v >= 92)
EndProcedure

; ---------------------------------------------------------------- im Hintergrundbild

Global Dim gGrain.d(5), gPaper             ; Lücken im Strich eines Wachsmalstifts; Farbe des Papiers

Procedure SkTo(x1.d, y1.d, x2.d, y2.d, j.d)
  Protected i, n = Int(Sqr(Pow(x2 - x1, 2) + Pow(y2 - y1, 2)) / 55) + 1, px.d = x1, py.d = y1, qx.d, qy.d
  For i = 1 To n
    qx = x1 + (x2 - x1) * i / n + Jit(j * 0.7) : qy = y1 + (y2 - y1) * i / n + Jit(j * 0.7)
    AddPathCurve(px + (qx - px) * 0.33 + Jit(j), py + (qy - py) * 0.33 + Jit(j), px + (qx - px) * 0.67 + Jit(j), py + (qy - py) * 0.67 + Jit(j), qx, qy)
    px = qx : py = qy
  Next
EndProcedure

; Der Wachsmalstift lässt das Papier durchscheinen: Über den Strich laufen feine, unregelmäßige Lücken
Procedure SkStroke(color, width.d)
  VectorSourceColor(color)
  If gHand < 2 Or width < 1.8 : StrokePath(width, #PB_Path_RoundEnd | #PB_Path_RoundCorner) : ProcedureReturn : EndIf
  StrokePath(width, #PB_Path_RoundEnd | #PB_Path_RoundCorner | #PB_Path_Preserve)
  gGrain(0) = 2.1 : gGrain(1) = 3.7 : gGrain(2) = 1.1 : gGrain(3) = 5.3 : gGrain(4) = 3.1 : gGrain(5) = 2.9
  VectorSourceColor(gPaper) : CustomDashPath(width * 0.42, gGrain(), #PB_Path_RoundEnd)
EndProcedure

Procedure SkLine(x1.d, y1.d, x2.d, y2.d, color, width.d)
  Protected j.d = 0.5 + 0.55 * gHand
  MovePathCursor(x1 + Jit(j * 0.6), y1 + Jit(j * 0.6)) : SkTo(x1, y1, x2, y2, j) : SkStroke(color, width)
EndProcedure

; over = so weit stehen die Striche an den Ecken über
Procedure SkBox(x.d, y.d, w.d, h.d, color, width.d, over.d = 3)
  Protected j.d = 0.5 + 0.5 * gHand
  MovePathCursor(x - Abs(Jit(over)), y + Jit(j)) : SkTo(x, y, x + w, y, j) : MovePathCursor(x + w + Jit(j), y - Abs(Jit(over))) : SkTo(x + w, y, x + w, y + h, j)
  MovePathCursor(x + w + Abs(Jit(over)), y + h + Jit(j)) : SkTo(x + w, y + h, x, y + h, j) : MovePathCursor(x + Jit(j), y + h + Abs(Jit(over))) : SkTo(x, y + h, x, y, j)
  SkStroke(color, width)
EndProcedure

Procedure SkArcPath(x.d, y.d, rx.d, ry.d, start.d, sweep.d)
  Protected i, n = Int(Abs(sweep) / 6) + 2, a.d, p.d = Jit(3), q.d = Jit(3), r.d, wave.d = 0.008 + 0.012 * gHand
  For i = 0 To n
    a = Radian(start + sweep * i / n) : r = 1 + wave * Sin(2 * a + p) + wave * 0.7 * Sin(3 * a + q) + wave * i / n
    If i : AddPathLine(x + Sin(a) * rx * r, y - Cos(a) * ry * r) : Else : MovePathCursor(x + Sin(a) * rx * r, y - Cos(a) * ry * r) : EndIf
  Next
EndProcedure

Procedure SkArc(x.d, y.d, r.d, start.d, sweep.d, color, width.d)
  SkArcPath(x, y, r, r, start, sweep) : SkStroke(color, width)
EndProcedure

Procedure SkOval(x.d, y.d, rx.d, ry.d, color, width.d)
  SkArcPath(x, y, rx, ry, Jit(60), 368) : SkStroke(color, width)
EndProcedure

; Zickzack von rechts oben nach links unten über das ganze Rechteck
Procedure SkFill(x.d, y.d, w.d, h.d, color, width.d, gap.d)
  Protected i, n = Int((w + h * 0.7) / gap), px.d
  MovePathCursor(x, y)
  For i = 1 To n : px = x + i * gap : AddPathLine(px - h * 0.7 + Jit(gap * 0.4), y + h + Jit(3)) : AddPathLine(px + gap * 0.5 + Jit(gap * 0.4), y + Jit(3)) : Next
  If w * h < 160000 : SkStroke(color, width) : ProcedureReturn : EndIf
  VectorSourceColor(color) : StrokePath(width, #PB_Path_RoundEnd)      ; auf großen Flächen ohne die Lücken, das dauerte zu lange
EndProcedure

; malt den laufenden Pfad so aus. Der Pfad ist danach weg, den Umriss zeichnet man anschließend
Procedure SkInside(x.d, y.d, w.d, h.d, color, width.d, gap.d)
  SaveVectorState() : ClipPath() : SkFill(x, y, w, h, color, width, gap) : RestoreVectorState()
EndProcedure

Procedure SkBall(x.d, y.d, rx.d, ry.d, fill, line, width.d, gap.d)
  Protected seed = gHandSeed
  SkArcPath(x, y, rx, ry, 0, 360) : ClosePath() : SkInside(x - rx - 4, y - ry - 4, 2 * rx + 8, 2 * ry + 8, fill, width, gap)
  gHandSeed = seed : SkArcPath(x, y, rx, ry, 0, 366) : SkStroke(line, width * 0.7)
EndProcedure

Procedure SkArrow(x1.d, y1.d, x2.d, y2.d, color, width.d, size.d)
  Protected a.d = ATan2(x2 - x1, y2 - y1)
  SkLine(x1, y1, x2, y2, color, width)
  MovePathCursor(x2 - Cos(a - 0.5) * size, y2 - Sin(a - 0.5) * size) : AddPathLine(x2, y2) : AddPathLine(x2 - Cos(a + 0.5) * size, y2 - Sin(a + 0.5) * size) : SkStroke(color, width)
EndProcedure

; das karierte Papier
Procedure SkSquares(x.d, y.d, w.d, h.d, gap.d, color)
  Protected i
  For i = 1 To Int(w / gap) : ShipFill(Snap(x + i * gap), y, Hair(), h, color) : Next
  For i = 1 To Int(h / gap) : ShipFill(x, Snap(y + i * gap), w, Hair(), color) : Next
EndProcedure
