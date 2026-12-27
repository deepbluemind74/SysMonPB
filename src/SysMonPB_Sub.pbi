; Die drei Submarine-Designs, jedes mit eigener Anordnung und eigenem Aussehen:
;   Zentrale        genieteter Stahl im roten Gefechtslicht: Sehrohr, Tiefenmesser, Maschinentelegraf, Ballasttanks
;   Sonarraum       dunkelblaue Konsole: Wasserfall mit einer Spalte je Kern, Rundsicht mit den Prozessen als Kontakten
;   Tauchkapsel     mitten im Meer: durch das Panzerglas ist ein gelbes U-Boot zu sehen, je Kern schwimmt ein Fisch
; Teile, Hintergrundbild und Animation kommen aus SysMonPB_Ship.pbi. Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.

Enumeration
  #Sub_Depth
  #Sub_Telegraph
  #Sub_Tanks
  #Sub_Periscope
  #Sub_Waterfall
  #Sub_Contacts
  #Sub_Scene
  #Sub_Tiles
EndEnumeration

Global Dim gFishX.f(0), gFishAt.f

; ---------------------------------------------------------------- Zentrale

; Tiefenmesser = Speicher: je voller, desto tiefer
Procedure SubDepth(w.f, h.f)
  Protected x.f = w / 2, y.f = h / 2, r.f = h / 2 - 2, ink.l = RGB(246, 236, 214)
  If w < h : r = w / 2 - 2 : EndIf
  AUI::PaintCircle(x, y, r * 0.94, RGB(16, 14, 13), 0) : AUI::PaintCircle(x, y - r * 0.2, r * 0.7, RGBA(255, 90, 60, 14), 0)
  KitScale(x, y, r * 0.96, ink, 1, r * 0.13)
  Put(x - r, y - r * 0.36, 2 * r, r * 0.16, Tr("DEPTH"), Fade(ink, 170), AUI::#Text_Center, r * 0.1, gFontUi)
  Put(x - r, y + r * 0.22, 2 * r, r * 0.18, Tr("MEMORY"), ink, AUI::#Text_Center, r * 0.115, gFontUi)
  Put(x - r, y + r * 0.42, 2 * r, r * 0.3, DialText(1), LoadColor(gDialWant(1), RGB(255, 176, 96)), AUI::#Text_Center, r * 0.22, gFontSemi)
  KitHand(x, y, r, gDialAt(1), RGB(250, 246, 236), r * 0.035)
  AUI::PaintCircle(x, y, r * 0.09, RGB(150, 124, 70), 0) : AUI::PaintCircle(x, y, r * 0.045, RGB(60, 48, 26), 0)
EndProcedure

; Maschinentelegraf = CPU: fünf Fahrstufen zu je 20 %
Procedure SubTelegraph(w.f, h.f)
  Protected x.f = w / 2, y.f = h / 2, r.f = h / 2 - 2, i, a.f, stage = Int(gDialWant(0) / 20), ink.l = RGB(40, 24, 14), text.s
  If w < h : r = w / 2 - 2 : EndIf
  If stage > 4 : stage = 4 : EndIf
  AUI::PaintCircle(x, y, r * 0.94, RGB(236, 224, 196), 0)
  For i = 0 To 4
    a = i * 54 - 135
    AUI::PathMove(x, y) : AUI::PathArc(x, y, r * 0.92, a, 54) : AUI::PathClose()
    If i = stage : AUI::PathFill(RGB(214, 60, 38)) : ElseIf Rest(i, 2) : AUI::PathFill(RGB(222, 206, 172)) : Else : AUI::PathFill(RGB(238, 226, 198)) : EndIf
  Next
  For i = 0 To 5 : a = Radian(i * 54 - 135) : AUI::PaintLine(x, y, x + Sin(a) * r * 0.92, y - Cos(a) * r * 0.92, ink, 1.2) : Next
  For i = 0 To 4
    a = Radian(i * 54 - 108) : text = Tr(StringField("STOP,SLOW,HALF,FULL,FLANK", i + 1, ","))
    PutFit(x + Sin(a) * r * 0.66 - r * 0.24, y - Cos(a) * r * 0.66 - r * 0.1, r * 0.48, r * 0.2, text, Mix(ink, RGB(255, 246, 230), Bool(i = stage)), AUI::#Text_Center, r * 0.13, gFontSemi)
  Next
  AUI::PaintCircle(x, y, r * 0.38, RGB(150, 120, 62), 0) : AUI::PaintCircle(x, y, r * 0.34, RGB(28, 22, 18), 0)
  a = Radian(gDialAt(0) * 2.7 - 135)      ; der Hebel
  AUI::PaintLine(x + Sin(a) * r * 0.3, y - Cos(a) * r * 0.3, x + Sin(a) * r * 0.48, y - Cos(a) * r * 0.48, RGB(196, 160, 84), r * 0.07) : AUI::PaintLine(x + Sin(a) * r * 0.82, y - Cos(a) * r * 0.82, x + Sin(a) * r * 0.9, y - Cos(a) * r * 0.9, RGB(196, 160, 84), r * 0.07)
  AUI::PaintCircle(x + Sin(a) * r * 0.86, y - Cos(a) * r * 0.86, r * 0.075, RGB(120, 24, 16), 0)
  Put(x - r * 0.4, y - r * 0.2, r * 0.8, r * 0.26, DialText(0), RGB(255, 220, 170), AUI::#Text_Center, r * 0.2, gFontSemi)
  Put(x - r * 0.4, y + r * 0.06, r * 0.8, r * 0.16, "CPU", RGB(196, 160, 110), AUI::#Text_Center, r * 0.11, gFontUi)
EndProcedure

; ein Ballasttank je Laufwerk
Procedure SubTanks(w.f, h.f)
  Protected i, k, x.f, tw.f, th2.f = h - 38, y.f, color.l, cell.f
  If gDrvCount = 0 : ProcedureReturn : EndIf
  cell = w / gDrvCount : tw = cell * 0.52 : If tw > 46 : tw = 46 : EndIf
  For i = 0 To gDrvCount - 1
    x = (i + 0.5) * cell - tw / 2 : color = DriveColor(gDrvUsed(i), RGB(96, 170, 190)) : y = 2 + (th2 - 4) * (1 - gDrvUsed(i) / 100)
    AUI::PaintBox(x - 5, 0, tw + 10, th2 + 2, RGB(120, 100, 60), 6, 0) : AUI::PaintBox(x, 2, tw, th2 - 2, RGB(16, 16, 16), 3, 0)
    AUI::PaintBox(x, y, tw, th2 - y, Fade(color, 200), 2, 0) : AUI::PaintBox(x, y, tw, 2, Mix(color, RGB(255, 255, 255), 0.6), 0, 0)
    For k = 1 To 9 : AUI::PaintLine(x + tw - 4 - 5 * Bool(k = 5), 2 + th2 * k / 10, x + tw, 2 + th2 * k / 10, RGBA(255, 240, 220, 170), 1) : Next
    AUI::PaintBox(x + tw * 0.16, 6, tw * 0.12, th2 - 12, RGBA(255, 255, 255, 40), 2, 0)
    Put(x - 10, th2 * 0.42, tw + 20, 18, Str(Round(gDrvUsed(i), #PB_Round_Nearest)) + " %", RGB(255, 255, 255), AUI::#Text_Center, 11, gFontSemi)
    Put(x - 20, th2 + 4, tw + 40, 16, gDrvName(i), th\text, AUI::#Text_Center, 11.5, gFontSemi)
    PutFit(i * cell + 2, th2 + 19, cell - 4, 15, gDrvFree(i) + Tr(" free"), th\dim, AUI::#Text_Center, 9.5, gFontUi)
  Next
EndProcedure

; Blick durchs Sehrohr. Die Schiffe sind die größten Verbraucher, der Seegang folgt der CPU-Last
Procedure SubPeriscope(w.f, h.f)
  Protected r.f = h / 2 - 1, cx.f = w / 2, cy.f = h / 2, y.f, half.f, i, k, x.f, s.f, hor.f, part.f, a.f, swell.f = 1.5 + gDialAt(0) * 0.07, n = gTopCount
  If w < h : r = w / 2 - 1 : EndIf
  hor = cy + r * 0.08 + Sin(gAnim * 0.9) * swell * 0.6
  y = -r + 1
  While y < r                             ; einen runden Ausschnitt gibt es nicht, also waagerechte Streifen
    half = Sqr(r * r - y * y)
    If cy + y < hor : part = (y + r) / (hor - cy + r) : AUI::PaintBox(cx - half, cy + y, half * 2, 3, Mix(RGB(54, 78, 92), RGB(214, 190, 150), part), 0, 0)
    Else : part = (cy + y - hor) / (cy + r - hor) : AUI::PaintBox(cx - half, cy + y, half * 2, 3, Mix(RGB(70, 104, 104), RGB(10, 28, 34), part), 0, 0) : EndIf
    y + 2.5
  Wend
  If n > 3 : n = 3 : EndIf
  For i = n - 1 To 0 Step -1              ; drei Schiffe, das nächste hat die größte Last
    s = r * (0.2 - i * 0.045) : x = cx + r * 0.04 : If i = 1 : x - r * 0.48 : ElseIf i = 2 : x + r * 0.46 : EndIf : x + Sin(gAnim * 0.05 + i * 2) * r * 0.08
    y = hor + 1 + Sin(gAnim * 1.1 + i) * swell * 0.4
    AUI::PathMove(x - s, y - s * 0.24) : AUI::PathLine(x + s, y - s * 0.3) : AUI::PathLine(x + s * 0.82, y + s * 0.04) : AUI::PathLine(x - s * 0.86, y + s * 0.04) : AUI::PathClose() : AUI::PathFill(RGB(26, 34, 38))
    AUI::PaintBox(x - s * 0.36, y - s * 0.52, s * 0.5, s * 0.3, RGB(32, 40, 44), 0, 0) : AUI::PaintBox(x - s * 0.18, y - s * 0.8, s * 0.13, s * 0.32, RGB(26, 34, 38), 0, 0) : AUI::PaintBox(x + s * 0.02, y - s * 0.76, s * 0.12, s * 0.28, RGB(26, 34, 38), 0, 0)
    AUI::PaintLine(x + s * 0.4, y - s * 0.25, x + s * 0.4, y - s * 0.95, RGB(26, 34, 38), 1.2)
    Put(x - 60, y - s * 0.98 - 25, 120, 13, ShortName(gTopName(i), 12), RGB(30, 22, 16), AUI::#Text_Center, 9.5, gFontSemi)
    Put(x - 60, y - s * 0.98 - 13, 120, 12, Num(gTopLoad(i), 1) + " %", RGB(130, 26, 14), AUI::#Text_Center, 9, gFontUi)
  Next
  For i = 0 To 6                          ; Wellen
    y = hor + r * (0.05 + 0.13 * i) : If y > cy + r * 0.94 : Break : EndIf
    half = Sqr(r * r - (y - cy) * (y - cy)) * 0.97
    For k = 0 To 26
      x = cx - half + half * k / 13 : a = Sin(k * (1.5 - i * 0.13) + gAnim * (1.4 + i * 0.2) + i * 1.7) * swell * (0.35 + i * 0.16)
      If k : AUI::PathLine(x, y + a) : Else : AUI::PathMove(x, y + a) : EndIf
    Next
    AUI::PathStroke(RGBA(190, 220, 214, 110 - i * 11), 1 + i * 0.25)
  Next
  AUI::PaintLine(cx - r, cy, cx + r, cy, RGBA(10, 10, 10, 190), 1) : AUI::PaintLine(cx, cy - r, cx, cy + r, RGBA(10, 10, 10, 190), 1)
  For i = -8 To 8 : AUI::PaintLine(cx + i * r / 9, cy - 3 - 3 * Every(i + 8, 4), cx + i * r / 9, cy + 3 + 3 * Every(i + 8, 4), RGBA(10, 10, 10, 190), 1) : AUI::PaintLine(cx - 3, cy + i * r / 9, cx + 3, cy + i * r / 9, RGBA(10, 10, 10, 190), 1) : Next
  AUI::PaintCircle(cx, cy, r + 1, RGB(12, 10, 10), r * 0.05)
  If *gLast : Put(cx - 50, cy + r * 0.72, 100, 16, *gLast\clock, RGB(240, 236, 214), AUI::#Text_Center, 11, gFontSemi) : EndIf
EndProcedure

; ---------------------------------------------------------------- Sonarraum

; Farbe eines Pegels: blau, türkis, gelb, rot
Procedure.l SonarColor(v.f)
  If v < 12 : ProcedureReturn Mix(RGB(4, 12, 36), RGB(12, 56, 128), v / 12) : EndIf
  If v < 40 : ProcedureReturn Mix(RGB(12, 56, 128), RGB(30, 200, 200), (v - 12) / 28) : EndIf
  If v < 75 : ProcedureReturn Mix(RGB(30, 200, 200), RGB(250, 226, 70), (v - 40) / 35) : EndIf
  ProcedureReturn Mix(RGB(250, 226, 70), RGB(255, 60, 40), (v - 75) / 25)
EndProcedure

; Wasserfall: je Kern eine Spalte, oben steht die neueste Sekunde
Procedure SubWaterfall(w.f, h.f)
  Protected i, k, n = ArraySize(mCpu\s()), count = mCpu\count, cw.f, ch.f, v.f, v2.f, y.f, x.f, last
  If n < 1 Or count < 2 : ProcedureReturn : EndIf
  cw = (w - 34) / n : ch = h / count : last = count - 1
  AUI::PaintBox(34, 0, w - 34, h, SonarColor(0), 0, 0)
  For i = 1 To n
    x = 34 + (i - 1) * cw
    For k = 0 To last
      If IsNaN(mCpu\s(i)\v(last - k)) : Continue : EndIf
      v = mCpu\s(i)\v(last - k) : y = k * ch
      If v < 1 : Continue : EndIf
      AUI::PaintBox(x, y, cw - 0.6, ch + 0.4, SonarColor(v * 0.45), 0, 0) : v2 = 0.2 + v * 0.006 : AUI::PaintBox(x + cw * (0.5 - v2 / 2), y, cw * v2, ch + 0.4, SonarColor(v), 0, 0)
    Next
  Next
  For k = 0 To 5 : Put(0, h * k / 6 - 1, 29, 13, "-" + Str(k * 10) + "s", th\dim, AUI::#Text_Right, 9, gFontUi) : AUI::PaintBox(34, Snap(h * k / 6), w - 34, Hair(), RGBA(140, 180, 255, 40), 0, 0) : Next
EndProcedure

; Rundsicht: jeder Kontakt ein Prozess, die Richtung kommt aus der PID, nah an der Mitte heißt viel Last
Procedure SubContacts(w.f, h.f)
  Protected r.f = h / 2 - 16, x.f = w / 2, y.f = h / 2, i, k, n, hit, a.f, d.f, px.f, py.f, color.l, t.f, side, Dim bear.f(#Tops)
  If w < h : r = w / 2 - 16 : EndIf
  AUI::PaintCircle(x, y, r, RGB(5, 16, 44), 0)
  For i = 1 To 4 : AUI::PaintCircle(x, y, r * i / 4, Fade(th\accent, 70), Hair()) : Next
  For i = 0 To 35 : a = Radian(i * 10) : d = 0.96 - 0.05 * Every(i, 3) : AUI::PaintLine(x + Sin(a) * r * d, y - Cos(a) * r * d, x + Sin(a) * r, y - Cos(a) * r, Fade(th\accent, 170), 1) : Next
  For i = 0 To 7 : a = Radian(i * 45) : Put(x + Sin(a) * (r + 9) - 14, y - Cos(a) * (r + 9) - 6, 28, 12, RSet(Str(i * 45), 3, "0"), th\dim, AUI::#Text_Center, 8.5, gFontUi) : Next
  For i = 0 To gTopCount - 1              ; liegt dort schon einer, rückt der nächste weiter
    bear(i) = Rest(gTopPid(i) * 37, 360)
    For k = 1 To 60
      hit = 0 : For n = 0 To i - 1 : d = Abs(bear(i) - bear(n)) : If d > 180 : d = 360 - d : EndIf : If d < 28 : hit = 1 : EndIf : Next
      If hit = 0 : Break : EndIf
      bear(i) + 7 : If bear(i) >= 360 : bear(i) - 360 : EndIf
    Next
  Next
  t = Fraction(gAnim / 4)                 ; alle vier Sekunden ein Ping
  AUI::PaintCircle(x, y, r * t + 0.5, Fade(th\accent, Int(190 * (1 - t)) + 1), 2.2) : If t > 0.08 : AUI::PaintCircle(x, y, r * (t - 0.07), Fade(th\accent, Int(70 * (1 - t)) + 1), 3) : EndIf
  For i = gTopCount - 1 To 0 Step -1
    a = Radian(bear(i)) : d = r * (0.86 - 0.08 * Sqr(gTopLoad(i)) * 1.0) : If d < r * 0.16 : d = r * 0.16 : EndIf
    px = x + Sin(a) * d : py = y - Cos(a) * d : color = SonarColor(48 + gTopLoad(i) * 4)
    If gTopLoad(i) * 4 > 52 : color = SonarColor(100) : EndIf
    t = Fraction(gAnim / 4 - d / r + 1) : AUI::PaintCircle(px, py, 5 + 9 * t, Fade(color, Int(120 * (1 - t)) + 1), 1.4)
    AUI::PathMove(px, py - 5) : AUI::PathLine(px + 5, py) : AUI::PathLine(px, py + 5) : AUI::PathLine(px - 5, py) : AUI::PathClose() : AUI::PathFill(color)
    side = Bool(px > x) : If Abs(Sin(a)) < 0.7 : side = 1 - side : EndIf      ; oben und unten nach außen beschriftet, an den Seiten nach innen
    Put(px + 9 - side * 118, py - 11, 100, 12, ShortName(gTopName(i), 14), th\text, AUI::#Text_Right * side, 9, gFontSemi)
    Put(px + 9 - side * 118, py, 100, 11, Num(gTopLoad(i), 1) + " %", color, AUI::#Text_Right * side, 8.5, gFontUi)
  Next
  AUI::PathMove(x, y - 9) : AUI::PathCurve(x + 5, y - 4, x + 4, y + 6, x, y + 9) : AUI::PathCurve(x - 4, y + 6, x - 5, y - 4, x, y - 9) : AUI::PathFill(RGB(255, 255, 255))      ; das eigene Boot
EndProcedure

; sechs Kennzahlen in einer Zeile
Procedure SubTiles(w.f, h.f)
  Protected i, n = 6, cell.f = w / n, name.s, value.s, color.l
  If *gLast = 0 : ProcedureReturn : EndIf
  For i = 0 To n - 1
    color = th\text
    Select i
      Case 0 : name = "CPU" : value = Num(gDialWant(0), 1) + " %" : color = LoadColor(gDialWant(0), th\text)
      Case 1 : name = Tr("MEMORY") : value = Num(gDialWant(1), 0) + " %" : color = LoadColor(gDialWant(1), th\text)
      Case 2 : name = Tr("RECEIVED") : value = Rate(*gLast\netin)
      Case 3 : name = Tr("SENT") : value = Rate(*gLast\netout)
      Case 4 : name = Tr("PROCESSES") : value = Str(*gLast\processes)
      Default : name = Tr("UPTIME") : value = Uptime(*gLast\uptime)
    EndSelect
    Put(i * cell, 1, cell - 6, 13, name, th\dim, AUI::#Text_Center, 9, gFontUi) : PutFit(i * cell, 13, cell - 6, h - 14, value, color, AUI::#Text_Center, 15, gFontSemi)
    If i : AUI::PaintBox(Snap(i * cell - 3), 4, Hair(), h - 8, Fade(th\accent, 90), 0, 0) : EndIf
  Next
EndProcedure

; ---------------------------------------------------------------- Tauchkapsel

Procedure SubBoat(x.f, y.f, s.f)
  Protected i, a.f, yellow.l = RGB(250, 200, 36), dark.l = RGB(196, 132, 16)
  AUI::PathMove(x + s * 0.92, y + s * 0.02) : AUI::PathLine(x + s * 2.7, y - s * 0.42) : AUI::PathLine(x + s * 2.7, y + s * 0.85) : AUI::PathClose() : AUI::PathFill(RGBA(255, 250, 200, 34))      ; Scheinwerfer
  AUI::PathMove(x + s * 0.92, y + s * 0.02) : AUI::PathLine(x + s * 2.0, y - s * 0.16) : AUI::PathLine(x + s * 2.0, y + s * 0.44) : AUI::PathClose() : AUI::PathFill(RGBA(255, 250, 200, 40))
  For i = 0 To 2                          ; Schraube
    a = Sin(gAnim * 9 + i * 2.1) * s * 0.26 : AUI::PathMove(x - s * 1.06, y) : AUI::PathLine(x - s * 1.12, y + a) : AUI::PathLine(x - s * 1.0, y + a) : AUI::PathClose() : AUI::PathFill(RGB(150, 110, 40))
  Next
  AUI::PathMove(x - s * 0.72, y - s * 0.05) : AUI::PathLine(x - s * 1.0, y - s * 0.36) : AUI::PathLine(x - s * 0.84, y - s * 0.36) : AUI::PathLine(x - s * 0.4, y - s * 0.12) : AUI::PathClose() : AUI::PathFill(dark)
  AUI::PathMove(x - s * 0.72, y + s * 0.05) : AUI::PathLine(x - s * 1.0, y + s * 0.36) : AUI::PathLine(x - s * 0.84, y + s * 0.36) : AUI::PathLine(x - s * 0.4, y + s * 0.12) : AUI::PathClose() : AUI::PathFill(dark)
  AUI::PathMove(x - s * 0.2, y - s * 0.26) : AUI::PathLine(x - s * 0.12, y - s * 0.62) : AUI::PathLine(x + s * 0.24, y - s * 0.62) : AUI::PathLine(x + s * 0.32, y - s * 0.26) : AUI::PathClose() : AUI::PathFill(Mix(yellow, dark, 0.35))
  AUI::PaintLine(x + s * 0.1, y - s * 0.62, x + s * 0.1, y - s * 0.9, dark, s * 0.05) : AUI::PaintLine(x + s * 0.1, y - s * 0.9, x + s * 0.2, y - s * 0.9, dark, s * 0.05)
  AUI::PathMove(x - s * 1.05, y) : AUI::PathCurve(x - s * 0.8, y - s * 0.36, x + s * 0.6, y - s * 0.42, x + s * 0.94, y - s * 0.1) : AUI::PathCurve(x + s * 1.04, y, x + s * 1.02, y + s * 0.14, x + s * 0.9, y + s * 0.2)
  AUI::PathCurve(x + s * 0.5, y + s * 0.4, x - s * 0.8, y + s * 0.36, x - s * 1.05, y) : AUI::PathFill(yellow)
  AUI::PathMove(x - s * 0.98, y + s * 0.07) : AUI::PathCurve(x - s * 0.5, y + s * 0.2, x + s * 0.5, y + s * 0.2, x + s * 0.98, y + s * 0.09) : AUI::PathCurve(x + s * 0.5, y + s * 0.42, x - s * 0.7, y + s * 0.36, x - s * 0.98, y + s * 0.07) : AUI::PathFill(Fade(dark, 190))
  AUI::PathMove(x - s * 0.7, y - s * 0.19) : AUI::PathCurve(x - s * 0.3, y - s * 0.3, x + s * 0.4, y - s * 0.32, x + s * 0.7, y - s * 0.2) : AUI::PathStroke(RGBA(255, 255, 220, 150), s * 0.035)
  For i = 0 To 3 : AUI::PaintCircle(x - s * 0.5 + i * s * 0.32, y - s * 0.02, s * 0.105, RGB(120, 80, 14), 0) : AUI::PaintCircle(x - s * 0.5 + i * s * 0.32, y - s * 0.02, s * 0.075, RGB(196, 240, 255), 0) : Next
EndProcedure

; Fische = Kerne: Last macht sie schneller und röter. Das Boot sinkt mit der CPU-Last
Procedure SubScene(w.f, h.f)
  Protected i, n = ArraySize(gCoreAt()), x.f, y.f, s.f, color.l, d.f, v.f, tail.f, dir, p.f, r.f, sea.f = h * 0.86, delta.f
  If ArraySize(gFishX()) <> n : ReDim gFishX(n) : For i = 0 To n : gFishX(i) = Fraction(i * 0.618) : Next : EndIf
  delta = gAnim - gFishAt : If delta < 0 Or delta > 0.5 : delta = 0 : EndIf : gFishAt = gAnim
  AUI::PaintClip(0, 0, w, h)
  For i = 1 To 14                         ; Wasserpflanzen wiegen sich
    x = w * Fraction(i * 0.371) : s = 18 + Rest(i * 7, 26)
    AUI::PathMove(x, sea + 10 + Rest(i, 4) * 5) : AUI::PathCurve(x - 6, sea - s * 0.3, x + 8 + Sin(gAnim + i) * 5, sea - s * 0.6, x + Sin(gAnim * 0.8 + i) * 9, sea - s) : AUI::PathStroke(RGBA(20, 120 + Rest(i, 3) * 20, 90, 190), 3)
  Next
  For i = 1 To n
    v = gCoreAt(i) : gFishX(i) + delta * (0.012 + v * 0.0022) : If gFishX(i) > 1.1 : gFishX(i) = -0.1 : EndIf
    dir = 1 - 2 * Rest(i, 2) : x = gFishX(i) * w : If dir < 0 : x = w - x : EndIf
    y = h * (0.08 + 0.7 * Fraction(i * 0.277 + 0.1)) + Sin(gAnim * 1.3 + i) * 5 : s = 9 + v * 0.07 + Rest(i, 3) * 1.5
    color = Mix(th\series[Rest(i - 1, 5)], RGB(255, 74, 50), v / 100) : tail = Sin(gAnim * (5 + v * 0.08) + i) * s * 0.35
    AUI::PathMove(x + dir * s, y) : AUI::PathCurve(x + dir * s * 0.4, y - s * 0.62, x - dir * s * 0.5, y - s * 0.5, x - dir * s, y) : AUI::PathCurve(x - dir * s * 0.5, y + s * 0.5, x + dir * s * 0.4, y + s * 0.62, x + dir * s, y) : AUI::PathFill(color)
    AUI::PathMove(x - dir * s * 0.8, y) : AUI::PathLine(x - dir * s * 1.55, y - s * 0.5 + tail) : AUI::PathLine(x - dir * s * 1.55, y + s * 0.5 + tail) : AUI::PathClose() : AUI::PathFill(Mix(color, RGB(0, 30, 60), 0.25))
    AUI::PaintCircle(x + dir * s * 0.55, y - s * 0.12, s * 0.15, RGB(255, 255, 255), 0) : AUI::PaintCircle(x + dir * s * 0.59, y - s * 0.12, s * 0.08, RGB(0, 0, 0), 0)
    Put(x - 12, y + s * 0.45, 24, 11, Str(i - 1), RGBA(255, 255, 255, 190), AUI::#Text_Center, 8, gFontUi)
  Next
  s = h * 0.17 : If s > w * 0.12 : s = w * 0.12 : EndIf
  y = h * 0.2 + (sea - h * 0.3) * gDialAt(0) / 100 + Sin(gAnim * 0.8) * 4 : x = w * 0.42 + Sin(gAnim * 0.13) * w * 0.1
  For i = 0 To 9                          ; Blasen steigen auf
    p = Fraction(gAnim * 0.22 + i * 0.1) : r = 1.5 + Rest(i, 4) * 1.1 : AUI::PaintCircle(x - s * 1.15 - i * 3 + Sin(gAnim * 3 + i) * 4, y - p * (y + 4), r, RGBA(220, 245, 255, 150), 1)
  Next
  SubBoat(x, y, s)
  AUI::PaintLine(26, h * 0.2, 26, sea - h * 0.1, RGBA(255, 255, 255, 160), 1.2)      ; Tiefe = CPU
  For i = 0 To 10 : d = h * 0.2 + (sea - h * 0.3) * i / 10 : AUI::PaintLine(26, d, 32 + 5 * Every(i, 5), d, RGBA(255, 255, 255, 160), 1.2) : If Rest(i, 5) = 0 : Put(40, d - 7, 40, 14, Str(i * 10) + " %", RGBA(255, 255, 255, 210), 0, 9.5, gFontUi) : EndIf : Next
  AUI::PathMove(25, y) : AUI::PathLine(14, y - 6) : AUI::PathLine(14, y + 6) : AUI::PathClose() : AUI::PathFill(RGB(255, 212, 60))
  Put(38, h * 0.2 - 28, 160, 16, "CPU " + Num(gDialWant(0), 1) + " %", RGB(255, 255, 255), 0, 13, gFontSemi)
EndProcedure

Procedure SubPart(arg, w.f, h.f)
  Select arg
    Case #Sub_Depth : SubDepth(w, h)
    Case #Sub_Telegraph : SubTelegraph(w, h)
    Case #Sub_Tanks : SubTanks(w, h)
    Case #Sub_Periscope : SubPeriscope(w, h)
    Case #Sub_Waterfall : SubWaterfall(w, h)
    Case #Sub_Contacts : SubContacts(w, h)
    Case #Sub_Scene : SubScene(w, h)
    Case #Sub_Tiles : SubTiles(w, h)
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Hintergrund

; Handrad eines Ventils
Procedure SubValve(x.d, y.d, r.d, color)
  Protected i, a.d
  Disc(x + 2, y + 4, r, RGBA(0, 0, 0, 90))
  AddPathCircle(x, y, r * 0.86) : VectorSourceColor(color) : StrokePath(r * 0.24) : AddPathCircle(x, y, r * 0.92) : VectorSourceColor(RGBA(255, 220, 200, 70)) : StrokePath(r * 0.05)
  For i = 0 To 4 : a = Radian(i * 72 + 12) : MovePathCursor(x, y) : AddPathLine(x + Cos(a) * r * 0.8, y + Sin(a) * r * 0.8) : Next : VectorSourceColor(color) : StrokePath(r * 0.15)
  Ball(x, y, r * 0.24, RGBA(210, 190, 150, 255), RGBA(70, 54, 36, 255), 0.3)
EndProcedure

Procedure DiveBack(w.d, h.d)
  Protected i, k, x.d, y.d, r.d, n
  RandomSeed(51)
  VGrad(0, 0, w, h, RGBA(62, 64, 60, 255), RGBA(34, 35, 34, 255))
  For i = 1 To 340 : x = Random(w) : y = Random(h) : MovePathCursor(x, y) : AddPathLine(x + Random(24) - 12, y + Random(8) - 4) : VectorSourceColor(RGBA(255 * Rest(i, 2), 255 * Rest(i, 2), 240 * Rest(i, 2), 18)) : StrokePath(0.6 + Random(9) / 10) : Next
  x = 0 : While x < w + 200               ; Spanten mit Nieten
    ShipFill(x, 0, 2, h, RGBA(0, 0, 0, 110)) : ShipFill(x + 2, 0, 1, h, RGBA(255, 255, 255, 24))
    y = 20 : While y < h : Ball(x - 9, y, 2.8, RGBA(130, 130, 122, 255), RGBA(30, 30, 28, 255), 0.35) : Ball(x + 12, y, 2.8, RGBA(130, 130, 122, 255), RGBA(30, 30, 28, 255), 0.35) : y + 46 : Wend
    x + w / 6
  Wend
  For i = 0 To 2                          ; das rote Licht
    x = w * (0.16 + i * 0.34)
    AddPathBox(0, 0, w, h) : VectorSourceCircularGradient(x, 30, h * 0.8) : VectorSourceGradientColor(RGBA(255, 36, 14, 120), 0) : VectorSourceGradientColor(RGBA(210, 20, 10, 46), 0.45) : VectorSourceGradientColor(RGBA(140, 10, 6, 0), 1) : FillPath()
  Next
  For i = 0 To 2 : y = 5 + i * 8 : AddPathBox(0, y, w, 6) : VectorSourceLinearGradient(0, y, 0, y + 6) : VectorSourceGradientColor(RGBA(150, 120, 96, 255), 0) : VectorSourceGradientColor(RGBA(52, 36, 30, 255), 1) : FillPath() : Next      ; Rohre
  VGrad(0, 24, w, 32, RGBA(44, 26, 22, 255), RGBA(24, 15, 13, 255)) : ShipFill(0, 56, w, 2, RGBA(0, 0, 0, 160))
  ShipText(20, 29, 380, Tr("CONTROL ROOM  U-79"), 19, 1, RGBA(255, 196, 150, 255), 0)
  ForEach gShipBox()
    With gShipBox()
      ShipFill(\x + 3, \y + 5, \w, \h, RGBA(0, 0, 0, 100)) : RoundGrad(\x, \y, \w, \h, 7, RGBA(104, 100, 92, 255), RGBA(62, 58, 54, 255)) : RoundLine(\x + 0.5, \y + 0.5, \w - 1, \h - 1, 7, RGBA(20, 14, 12, 255), 1)
      RoundGrad(\x + 9, \y + 9, \w - 18, \h - 18, 4, RGBA(30, 18, 16, 255), RGBA(20, 13, 12, 255)) : RoundLine(\x + 9, \y + 9, \w - 18, \h - 18, 4, RGBA(0, 0, 0, 200), 1.2)
      For i = 0 To 1 : For k = 0 To 1 : Slot(\x + 5 + i * (\w - 10), \y + 5 + k * (\h - 10), 2.6, 30 + i * 50 + k * 70) : Next : Next
      If \title = "P" Or \title = "G"      ; der Flansch hinter einem runden Glas
        r = \h / 2 - 16 : If \w < \h : r = \w / 2 - 16 : EndIf : x = \x + \w / 2 : y = \y + \h / 2
        Disc(x + 2, y + 4, r + 3, RGBA(0, 0, 0, 130)) : Ball(x, y, r + 1, RGBA(190, 160, 96, 255), RGBA(82, 60, 28, 255), 0.4) : n = 12
        For i = 0 To n - 1 : Slot(x + Sin(Radian(i * 360 / n)) * (r - 4), y - Cos(Radian(i * 360 / n)) * (r - 4), 2.4, i * 47) : Next
      ElseIf \title
        ShipText(\x + 18, \y + 13, \w - 36, \title, 12.5, 1, RGBA(255, 180, 130, 255), 0) : ShipFill(\x + 18, \y + 30, \w - 36, 1, RGBA(255, 120, 80, 70))
      EndIf
    EndWith
  Next
  SubValve(w - 408, 40, 13, RGBA(170, 40, 26, 255)) : SubValve(w - 440, 40, 13, RGBA(60, 90, 110, 255))
  VGrad(0, h - 27, w, 27, RGBA(40, 24, 20, 255), RGBA(20, 12, 10, 255)) : ShipFill(0, h - 28, w, 1, RGBA(255, 120, 80, 90))
EndProcedure

Procedure SonarBack(w.d, h.d)
  Protected i, x.d, y.d, a.d
  VGrad(0, 0, w, h, RGBA(26, 32, 46, 255), RGBA(16, 20, 32, 255))
  y = 0 : While y < h : ShipFill(0, y, w, 1, RGBA(255, 255, 255, 5)) : y + 4 : Wend
  VGrad(0, 0, w, 48, RGBA(38, 48, 70, 255), RGBA(24, 31, 48, 255)) : ShipFill(0, 48, w, 2, RGBA(74, 160, 255, 200))
  For i = 0 To 3 : AddPathCircle(30, 25, 4 + i * 5, 300, 60) : VectorSourceColor(RGBA(250, 226, 70, 255 - i * 45)) : StrokePath(2) : Next
  ShipText(58, 12, 330, Tr("SONAR  /  PASSIVE ARRAY"), 19, 1, RGBA(224, 234, 255, 255), 0)
  ForEach gShipBox()
    With gShipBox()
      RoundGrad(\x, \y, \w, \h, 3, RGBA(9, 15, 34, 255), RGBA(6, 10, 25, 255)) : RoundLine(\x + 0.5, \y + 0.5, \w - 1, \h - 1, 3, RGBA(58, 82, 130, 255), 1)
      ShipFill(\x, \y, 3, 22, RGBA(74, 160, 255, 255))
      If \title : ShipText(\x + 12, \y + 5, \w - 24, \title, 11.5, 1, RGBA(166, 192, 240, 255), 0) : ShipFill(\x + 1, \y + 23, \w - 2, 1, RGBA(58, 82, 130, 160)) : EndIf
    EndWith
  Next
  ShipFill(0, h - 25, w, 25, RGBA(18, 24, 40, 255)) : ShipFill(0, h - 26, w, 1, RGBA(58, 82, 130, 255))
EndProcedure

Procedure DeepBack(w.d, h.d)
  Protected i, k, x.d, y.d, a.d, r.d, cx.d, cy.d
  RandomSeed(77)
  AddPathBox(0, 0, w, h) : VectorSourceLinearGradient(0, -1, 0, h + 1)
  VectorSourceGradientColor(RGBA(70, 196, 214, 255), 0) : VectorSourceGradientColor(RGBA(22, 122, 170, 255), 0.3) : VectorSourceGradientColor(RGBA(8, 62, 112, 255), 0.65) : VectorSourceGradientColor(RGBA(3, 24, 54, 255), 1) : FillPath()
  For i = 0 To 13                         ; Lichtstrahlen von oben
    x = w * i / 12 - 60 + Random(80) : a = 30 + Random(70) : MovePathCursor(x, 0) : AddPathLine(x + a, 0) : AddPathLine(x + a * 2.2 - 160, h * 0.8) : AddPathLine(x - 230, h * 0.8) : ClosePath()
    VectorSourceLinearGradient(0, 0, 0, h * 0.8) : VectorSourceGradientColor(RGBA(255, 255, 230, 40), 0) : VectorSourceGradientColor(RGBA(255, 255, 230, 0), 1) : FillPath()
  Next
  For i = 1 To 90 : r = 1 + Random(50) / 10 : x = Random(w) : y = Random(h) : AddPathCircle(x, y, r) : VectorSourceColor(RGBA(230, 250, 255, 44)) : StrokePath(1) : Next
  ForEach gShipBox()
    With gShipBox()
      If \title = "V"                     ; das große Fenster: gelber Rahmen mit Bolzen
        RoundGrad(\x + 4, \y + 7, \w, \h, 46, RGBA(0, 20, 40, 120), RGBA(0, 20, 40, 120)) : RoundGrad(\x, \y, \w, \h, 46, RGBA(255, 220, 80, 255), RGBA(214, 142, 16, 255)) : RoundLine(\x + 2, \y + 2, \w - 4, \h - 4, 44, RGBA(255, 250, 200, 150), 2)
        For i = 0 To 13 : x = \x + 46 + (\w - 92) * i / 13 : Slot(x, \y + 9, 3.6, i * 33) : Slot(x, \y + \h - 9, 3.6, i * 51) : Next
        For i = 0 To 5 : y = \y + 46 + (\h - 92) * i / 5 : Slot(\x + 9, y, 3.6, i * 33) : Slot(\x + \w - 9, y, 3.6, i * 51) : Next
        SaveVectorState() : SteamRound(\x + 18, \y + 18, \w - 36, \h - 36, 32) : ClipPath()
        AddPathBox(\x, \y, \w, \h) : VectorSourceLinearGradient(0, \y, 0, \y + \h) : VectorSourceGradientColor(RGBA(120, 226, 232, 255), 0) : VectorSourceGradientColor(RGBA(34, 146, 192, 255), 0.35) : VectorSourceGradientColor(RGBA(8, 64, 118, 255), 0.8) : VectorSourceGradientColor(RGBA(6, 44, 86, 255), 1) : FillPath()
        For k = 0 To 2                    ; Felsen und Sand
          MovePathCursor(\x, \y + \h) : x = 0
          While x <= \w + 20 : AddPathLine(\x + x, \y + \h * (0.74 + k * 0.07) + Sin(x / (60 - k * 9) + k * 2) * 12 + Sin(x / 23 + k) * 5) : x + 9 : Wend
          AddPathLine(\x + \w + 20, \y + \h) : ClosePath()
          If k = 0 : VectorSourceColor(RGBA(10, 70, 110, 255)) : ElseIf k = 1 : VectorSourceColor(RGBA(24, 88, 110, 255)) : Else : VectorSourceColor(RGBA(196, 178, 128, 255)) : EndIf : FillPath()
        Next
        For i = 0 To 5 : x = \x + \w * i / 5 - 40 : MovePathCursor(x, \y) : AddPathLine(x + 60, \y) : AddPathLine(x + 20, \y + \h * 0.7) : AddPathLine(x - 110, \y + \h * 0.7) : ClosePath() : VectorSourceLinearGradient(0, \y, 0, \y + \h * 0.7) : VectorSourceGradientColor(RGBA(255, 255, 240, 60), 0) : VectorSourceGradientColor(RGBA(255, 255, 240, 0), 1) : FillPath() : Next
        RestoreVectorState()
        RoundLine(\x + 18, \y + 18, \w - 36, \h - 36, 32, RGBA(90, 54, 0, 200), 3)
      Else
        RoundGrad(\x, \y, \w, \h, 16, RGBA(6, 44, 84, 178), RGBA(3, 26, 58, 206)) : RoundLine(\x + 0.5, \y + 0.5, \w - 1, \h - 1, 16, RGBA(190, 240, 255, 110), 1.2)
        If \title : ShipText(\x + 16, \y + 8, \w - 32, \title, 13, 1, RGBA(255, 220, 90, 255), 0) : EndIf
      EndIf
    EndWith
  Next
  ShipText(20, 13, 380, Tr("BATHYSCAPHE  NAUTILA"), 22, 1, RGBA(255, 255, 255, 255), 0)
  ShipFill(0, h - 26, w, 26, RGBA(2, 18, 42, 200))
EndProcedure

Procedure SubBack(w.d, h.d)
  Select th\ship
    Case #Ship_Dive : DiveBack(w, h)
    Case #Ship_Sonar : SonarBack(w, h)
    Default : DeepBack(w, h)
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Anordnung

Procedure DiveLayout(w, h)
  Protected top = 66, low = h - 36, all = low - top, rw = w * 0.25, lw = w - 28 - 12 - rw, u = all * 0.45, x, y, cw, i, high, g
  BioHead(w, 420) : PlaceControl(gStatus, 420, 33, w - 420 - 470, 17) : PlaceControl(gTheme, w - 372, 27, 250, 26)
  PlaceControl(gPart(0)\handle, w - 116, 25, 102, 30)
  cw = (lw - 36) / 4 : x = 14 : g = 14
  ShipBoxAdd(x, top, cw, u, "G") : ShipPart(#Part_Sub, #Sub_Depth, #Live_Dial, x + g + 9, top + g + 9, cw - 2 * g - 18, u - 2 * g - 18)
  x + cw + 12 : high = cw * 1.24
  ShipBoxAdd(x, top, high, u, "P") : ShipPart(#Part_Sub, #Sub_Periscope, #Live_Move, x + g + 9, top + g + 9, high - 2 * g - 18, u - 2 * g - 18)
  x + high + 12
  ShipBoxAdd(x, top, cw, u, "G") : ShipPart(#Part_Sub, #Sub_Telegraph, #Live_Dial, x + g + 9, top + g + 9, cw - 2 * g - 18, u - 2 * g - 18)
  x + cw + 12 : cw = 14 + lw - x
  ShipBoxAdd(x, top, cw, u, Tr("BALLAST TANKS")) : ShipPart(#Part_Sub, #Sub_Tanks, #Live_Data, x + 14, top + 40, cw - 28, u - 56)
  y = top + u + 10 : ShipBoxAdd(14, y, lw, 78, "") : PlaceControl(gCores, 28, y + 12, lw - 28, 56)
  y + 88 : cw = lw * 0.36
  ShipBoxAdd(14, y, cw, low - y, "") : ShipTabs(25, y + 11, cw - 22, low - y - 22)
  x = 14 + cw + 12 : ShipBoxAdd(x, y, lw - cw - 12, low - y, "") : ShipTable(x + 14, y + 14, lw - cw - 40, low - y - 27)
  x = w - 14 - rw : high = (all - 20) / 3
  For i = 0 To 2 : y = top + i * (high + 10) : ShipBoxAdd(x, y, rw, high, "") : ShipChart(i, KitChart(i), x, y, rw, high, 11) : Next
  PlaceControl(gBar, 0, h - 25, w, 22)
EndProcedure

Procedure SonarLayout(w, h)
  Protected top = 58, low = h - 34, all = low - top, u = all * 0.56, lw = w * 0.4, cw = w * 0.29, rw, x, y, i, high
  BioHead(w, 400) : PlaceControl(gTheme, w - 372, 11, 250, 26) : PlaceControl(gPart(0)\handle, w - 116, 8, 102, 32) : PlaceControl(gStatus, 400, 17, w - 400 - 390, 17)
  ShipBoxAdd(14, top, lw, u, Tr("BROADBAND WATERFALL  /  CORES"))
  ShipPart(#Part_Sub, #Sub_Waterfall, #Live_Data, 22, top + 30, lw - 20, u - 30 - 62)
  PlaceControl(gCores, 22, top + u - 58, lw - 16, 52)
  x = 14 + lw + 8 : ShipBoxAdd(x, top, cw, u, Tr("CONTACTS")) : ShipPart(#Part_Sub, #Sub_Contacts, #Live_Move, x + 6, top + 27, cw - 12, u - 32)
  x + cw + 8 : rw = w - 14 - x : high = (u - 16) / 3
  For i = 0 To 2 : y = top + i * (high + 8) : ShipBoxAdd(x, y, rw, high, "") : ShipChart(i, KitChart(i), x, y, rw, high, 2) : Next
  y = top + u + 8 : ShipBoxAdd(14, y, w * 0.32, low - y, "") : ShipTabs(20, y + 6, w * 0.32 - 12, low - y - 12)
  x = 14 + w * 0.32 + 8 : ShipBoxAdd(x, y, w - 14 - x, low - y, "")
  ShipPart(#Part_Sub, #Sub_Tiles, #Live_Data, x + 8, y + 6, w - 30 - x, 38) : ShipTable(x + 8, y + 50, w - 30 - x, low - y - 57)
  PlaceControl(gBar, 0, h - 24, w, 22)
EndProcedure

Procedure DeepLayout(w, h)
  Protected top = 58, low = h - 38, all = low - top, lw = w * 0.25, cw = w * 0.5 - 52, rw, x, y, u = all * 0.55, high
  BioHead(w, 400) : PlaceControl(gTheme, w - 372, 15, 250, 26)
  high = all * 0.36
  ShipBoxAdd(14, top, lw, high, "") : ShipChart(0, @gCpu, 14, top, lw, high, 8)
  y = top + high + 10 : ShipBoxAdd(14, y, lw, 74, "") : PlaceControl(gCores, 26, y + 8, lw - 24, 60)
  y + 84 : ShipBoxAdd(14, y, lw, low - y, "") : ShipTabs(24, y + 10, lw - 20, low - y - 20)
  x = 14 + lw + 12 : ShipBoxAdd(x, top, cw, u, "V") : ShipPart(#Part_Sub, #Sub_Scene, #Live_Move, x + 24, top + 24, cw - 48, u - 48)
  y = top + u + 10 : ShipBoxAdd(x, y, cw, low - y, "") : ShipTable(x + 14, y + 12, cw - 28, low - y - 24)
  x + cw + 12 : rw = w - 14 - x : high = all * 0.3
  ShipBoxAdd(x, top, rw, high, "") : ShipChart(1, @gMem, x, top, rw, high, 8)
  y = top + high + 10 : ShipBoxAdd(x, y, rw, high, "") : ShipChart(2, @gNet, x, y, rw, high, 8)
  y + high + 10 : ShipBoxAdd(x, y, rw, low - y, Tr("AIR TANKS")) : ShipPart(#Part_Sub, #Sub_Tanks, #Live_Data, x + 14, y + 34, rw - 28, low - y - 42)
  PlaceControl(gBar, 0, h - 25, w, 22)
EndProcedure

Procedure SubLayout(w, h)
  Select th\ship
    Case #Ship_Dive : DiveLayout(w, h)
    Case #Ship_Sonar : SonarLayout(w, h)
    Default : DeepLayout(w, h)
  EndSelect
EndProcedure
