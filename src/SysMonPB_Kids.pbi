; Die drei Kids-Designs, alle wie von einem Kind mit Wachsmalstiften gemalt:
;   Sonnentag        weißes Papier: Sonne mit Gesicht, Regenwolke, Regenbogen, je Kern eine Blume, Apfelbaum und Haus
;   Dinosaurier      ein grüner Dino, dessen Rückenplatten die Kerne sind, ein Vulkan und Eier als Laufwerke
;   Rakete zum Mond  dunkelblaues Tonpapier: Die Rakete steigt mit der CPU-Last, je Kern ein Planet, der Mond ist der Speicher
; Zitternde Linien kommen aus SysMonPB_Hand.pbi, der Rest aus SysMonPB_Ship.pbi. Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.

Enumeration
  #Kid_Sun
  #Kid_Rain
  #Kid_Balloons
  #Kid_Rainbow
  #Kid_Tree
  #Kid_House
  #Kid_Volcano
  #Kid_Belly
  #Kid_Birds
  #Kid_Eggs
  #Kid_Moon
  #Kid_Rocket
  #Kid_Ufos
EndEnumeration

; Farbe Nummer i aus dem Malkasten
Procedure.l Wax(i)
  Select Rest(i, 8)
    Case 0 : ProcedureReturn RGB(232, 56, 40)
    Case 1 : ProcedureReturn RGB(250, 146, 24)
    Case 2 : ProcedureReturn RGB(250, 208, 30)
    Case 3 : ProcedureReturn RGB(70, 176, 60)
    Case 4 : ProcedureReturn RGB(44, 130, 226)
    Case 5 : ProcedureReturn RGB(136, 72, 196)
    Case 6 : ProcedureReturn RGB(238, 96, 168)
  EndSelect
  ProcedureReturn RGB(136, 86, 44)
EndProcedure

Procedure WaxA(i, a)
  Protected color.l = Wax(i)
  ProcedureReturn RGBA(Red(color), Green(color), Blue(color), a)
EndProcedure

; ---------------------------------------------------------------- Sonnentag

; die Strahlen werden mit der Last länger; ab 80 % vergeht der Sonne das Lachen
Procedure KidsSun(w.f, h.f)
  Protected i, n = 16, cx.f = w * 0.4, cy.f = h * 0.46, r.f = h * 0.24, a.f, v.f = gDialAt(0), long.f, ink.l = RGB(150, 70, 10)
  If r > w * 0.24 : r = w * 0.24 : EndIf
  For i = 0 To n - 1
    a = Radian(i * 360 / n) : long = r * (1.24 + v * 0.007 + 0.09 * Rest(i, 2))
    HandLine(cx + Sin(a) * r * 1.12, cy - Cos(a) * r * 1.12, cx + Sin(a) * long, cy - Cos(a) * long, LoadColor(v, RGB(250, 170, 20)), 3.6)
  Next
  HandFace(cx, cy, r * 0.8, Mood(v), ink, 2.6) : HandBlob(cx - r * 0.55, cy + r * 0.25, r * 0.13, r * 0.1, RGBA(240, 90, 60, 130)) : HandBlob(cx + r * 0.55, cy + r * 0.25, r * 0.13, r * 0.1, RGBA(240, 90, 60, 130))
  Put(w * 0.7, h * 0.66, w * 0.3, h * 0.12, "CPU", th\text, AUI::#Text_Center, 13, gFontSemi) : PutFit(w * 0.68, h * 0.76, w * 0.32, h * 0.2, DialText(0), LoadColor(v, th\accent), AUI::#Text_Center, 22, gFontSemi)
EndProcedure

; Regen: Je mehr empfangen wird, desto mehr Tropfen fallen
Procedure KidsRain(w.f, h.f)
  Protected i, n = 3 + gDialAt(2) * 0.16, x.f, y.f, top.f = h * 0.44, p.f
  For i = 0 To n - 1
    p = Fraction(gAnim * 0.5 + i * i * 0.217) : x = w * 0.14 + w * 0.7 * Fraction(i * 0.618) : y = top + p * (h - top - 28)
    AUI::PathMove(x, y) : AUI::PathLine(x - 3, y + 11) : AUI::PathStroke(Fade(Wax(4), 230), 3.4)
  Next
  Put(0, h * 0.2, w, 18, Tr("Received"), th\text, AUI::#Text_Center, 12.5, gFontUi) : PutFit(0, h - 22, w, 21, DialText(2), Wax(4), AUI::#Text_Center, 16, gFontSemi)
EndProcedure

; Luftballons: Was gesendet wird, steigt auf
Procedure KidsBalloons(w.f, h.f)
  Protected i, x.f, y.f, r.f = w * 0.095, p.f, n = 3 + gDialAt(3) * 0.03
  If r > 17 : r = 17 : EndIf
  For i = 0 To n - 1
    p = Fraction(gAnim * (0.06 + gDialAt(3) * 0.002) + i * 0.29) : x = w * 0.16 + w * 0.68 * Fraction(i * 0.618 + 0.1) + Sin(gAnim * 1.4 + i * 2) * 5 : y = (h - 26) * (1 - p) - r * 0.2
    AUI::PathMove(x, y + r * 1.2) : AUI::PathCurve(x + 5, y + r * 1.8, x - 5, y + r * 2.2, x, y + r * 2.8) : AUI::PathStroke(Fade(th\text, 150), 1.2)
    gHandSeed = 40 + i : HandBlob(x, y, r, r * 1.2, Fade(Wax(i * 3), 220)) : HandOval(x, y, r, r * 1.2, Wax(i * 3), 2.4) : AUI::PaintCircle(x - r * 0.35, y - r * 0.4, r * 0.2, RGBA(255, 255, 255, 170), 0)
  Next
  PutFit(0, h - 22, w, 21, Tr("Sent") + ": " + DialText(3), Wax(0), AUI::#Text_Center, 14, gFontSemi)
EndProcedure

; Regenbogen: je Laufwerk ein Streifen, kräftig bis zum belegten Teil
Procedure KidsRainbow(w.f, h.f)
  Protected i, cx.f = w * 0.5, cy.f = h - 6, r.f = h * 0.92, band.f, x.f
  If r > w * 0.48 : r = w * 0.48 : EndIf
  band = r * 0.56 / 4
  For i = 0 To gDrvCount - 1
    gHandSeed = 25 + i : HandArcPath(cx, cy, r - (i + 0.5) * band, r - (i + 0.5) * band, -90, 180) : AUI::PathStroke(Fade(Wax(i * 1 + Bool(i > 1)), 60), band * 0.84)
    gHandSeed = 25 + i : HandArcPath(cx, cy, r - (i + 0.5) * band, r - (i + 0.5) * band, -90, 1.8 * gDrvUsed(i)) : AUI::PathStroke(Fade(Wax(i + Bool(i > 1)), 235), band * 0.8)
  Next
  For i = 0 To gDrvCount - 1 : Put(cx - r * 0.42, cy - r * 0.36 + (i - (gDrvCount - 1) * 0.62) * 15, r * 0.84, 15, gDrvName(i) + " " + Str(Round(gDrvUsed(i), #PB_Round_Nearest)) + " %", Mix(Wax(i + Bool(i > 1)), RGB(30, 30, 80), 0.35), AUI::#Text_Center, 12, gFontSemi) : Next
EndProcedure

; Apfelbaum: zehn Äpfel sind der ganze Speicher
Procedure KidsTree(w.f, h.f)
  Protected i, n = Round(gDialAt(1) / 10, #PB_Round_Nearest), x.f, y.f, r.f = h * 0.055, a.f
  For i = 0 To 9
    a = i * 2.4 : x = w * 0.5 + Cos(a) * w * 0.32 * Sqr((i + 0.6) / 10) : y = h * 0.33 + Sin(a) * h * 0.22 * Sqr((i + 0.6) / 10)
    If i < n : gHandSeed = 60 + i : HandBlob(x, y, r, r, LoadColor(gDialAt(1), RGB(232, 50, 36))) : AUI::PaintLine(x, y - r, x + 2, y - r - 4, RGB(100, 60, 20), 1.8) : AUI::PaintCircle(x - r * 0.3, y - r * 0.3, r * 0.24, RGBA(255, 255, 255, 180), 0)
    Else : AUI::PaintCircle(x, y, r * 0.8, RGBA(20, 90, 20, 90), 1.4) : EndIf
  Next
  PutFit(0, h - 40, w, 20, Tr("Memory") + " " + DialText(1), th\text, AUI::#Text_Center, 14, gFontSemi) : PutFit(0, h - 21, w, 16, MemoryText(), th\text, AUI::#Text_Center, 11.5, gFontUi)
EndProcedure

; in den Fenstern des Hauses: Prozesse, Threads und Laufzeit
Procedure KidsHouse(w.f, h.f)
  Protected i, p.f, ink.l = RGB(70, 40, 20)
  If *gLast = 0 : ProcedureReturn : EndIf
  For i = 0 To 2                          ; Rauch aus dem Schornstein
    p = Fraction(gAnim * 0.12 + i / 3.0) : gHandSeed = 80 + i : HandOval(w * 0.745 + p * w * 0.14, h * 0.15 - p * h * 0.12, 3 + p * 9, 3 + p * 7, RGBA(110, 110, 124, 220 - p * 190), 2)
  Next
  PutFit(w * 0.16, h * 0.52, w * 0.28, h * 0.12, Str(*gLast\processes), ink, AUI::#Text_Center, 15, gFontSemi) : PutFit(w * 0.16, h * 0.62, w * 0.28, h * 0.09, Tr("Processes"), ink, AUI::#Text_Center, 10, gFontUi)
  PutFit(w * 0.56, h * 0.52, w * 0.28, h * 0.12, Str(*gLast\threads), ink, AUI::#Text_Center, 15, gFontSemi) : PutFit(w * 0.56, h * 0.62, w * 0.28, h * 0.09, "Threads", ink, AUI::#Text_Center, 10, gFontUi)
  PutFit(0, h - 19, w, 17, Tr("Up for") + " " + Uptime(*gLast\uptime), th\text, AUI::#Text_Center, 12, gFontUi)
EndProcedure

; eine Blume, die mit der Last wächst
Procedure KidsFlower(i, x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
  Protected k, cx.f = x + w / 2, base.f = y + h - 20, r.f = w * 0.17, top.f, a.f
  If r > 10 : r = 10 : EndIf
  If r > h * 0.09 : r = h * 0.09 : EndIf
  top = base - (base - y - r * 5) * v / 100 - r * 2.6
  If hidden : color = RGB(160, 160, 160) : top = base - r * 2.6 : EndIf
  HandLine(cx, base, cx + Jit(2), top, RGB(44, 140, 40), 3)
  AUI::PathMove(cx, base - 5) : AUI::PathCurve(cx + r * 1.2, base - r * 1.6, cx + r * 1.8, base - r * 1.4, cx + r * 1.9, base - r * 2.2) : AUI::PathCurve(cx + r, base - r * 2.2, cx + r * 0.4, base - r * 1.2, cx, base - 5) : AUI::PathFill(RGB(70, 176, 60))
  For k = 0 To 5 : a = k * 1.047 : AUI::PaintCircle(cx + Sin(a) * r * 1.2, top - Cos(a) * r * 1.2, r * 0.82, Fade(color, 225), 0) : Next
  AUI::PaintCircle(cx, top, r * 0.8, RGB(255, 214, 40), 0) : If r > 5 : HandFace(cx, top, r * 0.8, 0, RGB(110, 60, 10), 1.1) : EndIf
  Put(x - 4, y + h - 18, w + 8, 17, name, RGB(24, 66, 20), AUI::#Text_Center, 11, gFontSemi)
EndProcedure

; ---------------------------------------------------------------- Dinosaurier

; Vulkan: Die Lava steigt mit der Last, ab 40 % spuckt er
Procedure KidsVolcano(w.f, h.f)
  Protected i, v.f = gDialAt(0), p.f, x.f, y.f, top.f = h * 0.34, n, color.l = LoadColor(v, RGB(250, 110, 20)), half.f
  half = w * 0.05 + w * 0.0026 * v        ; Lava läuft in drei Zungen herunter, umso weiter, je höher die Last
  For i = -1 To 1
    x = w * 0.5 + i * w * 0.075 : y = top + (h * 0.56) * (0.1 + 0.88 * v / 100) * (1 - 0.2 * Abs(i))
    AUI::PathMove(x, top + 2) : HandTo(x, top + 2, x + i * w * 0.1 * v / 100 + Jit(4), y, 3) : AUI::PathStroke(Fade(color, 240), w * 0.06) : AUI::PathMove(x, top + 4) : AUI::PathLine(x + i * w * 0.09 * v / 100, y - 3) : AUI::PathStroke(RGBA(255, 220, 60, 200), w * 0.018)
  Next
  n = v / 7
  For i = 0 To n                          ; Brocken fliegen im Bogen
    p = Fraction(gAnim * 0.55 + i * 0.381) : x = w * 0.5 + (Fraction(i * 0.618) - 0.5) * w * 0.8 * p : y = top - 4 * p * (1 - p) * top * (0.35 + v * 0.006) : AUI::PaintCircle(x, y, 2.5 + 2.5 * (1 - p), Fade(Wax(Rest(i, 3)), 235), 0)
  Next
  Put(0, h * 0.72, w, h * 0.12, DialText(0), RGB(255, 255, 255), AUI::#Text_Center, h * 0.11, gFontSemi) : Put(0, h * 0.83, w, 18, "CPU", RGB(255, 255, 255), AUI::#Text_Center, 13, gFontSemi)
EndProcedure

; der Bauch des Dinos: Was er gefressen hat, ist der belegte Speicher
Procedure KidsBelly(w.f, h.f)
  Protected v.f = gDialAt(1)
  HandBlob(w / 2, h / 2, w * 0.48, h * 0.47, RGB(250, 246, 200)) : gHandSeed = 21 : HandRound(w / 2, h / 2, w * 0.48, h * 0.47, v / 100, LoadColor(v, RGB(150, 200, 60)), 4, 5.5) : gHandSeed = 21 : HandOval(w / 2, h / 2, w * 0.48, h * 0.47, RGB(40, 110, 40), 3)
  Put(0, h * 0.2, w, h * 0.34, DialText(1), RGB(30, 70, 20), AUI::#Text_Center, h * 0.28, gFontSemi) : PutFit(w * 0.1, h * 0.52, w * 0.8, h * 0.2, Tr("Memory"), RGB(30, 70, 20), AUI::#Text_Center, h * 0.16, gFontUi)
EndProcedure

; zwei Flugsaurier mit Briefen: einer bringt, einer holt
Procedure KidsBirds(w.f, h.f)
  Protected i, row.f = h / 2, x.f, y.f, f.f, s.f = h * 0.12, dir.f, color.l
  If s > w * 0.2 : s = w * 0.2 : EndIf
  For i = 0 To 1
    dir = 1 - 2 * i : f = Sin(gAnim * (3 + gDialAt(2 + i) * 0.08) + i) : x = w * 0.5 : y = i * row + row * 0.36 + f * 3 : color = Wax(4 + i * 2)
    AUI::PathMove(x - dir * s * 0.2, y) : AUI::PathLine(x - dir * s * 1.5, y - s * 0.8 * f - s * 0.2) : AUI::PathLine(x + dir * s * 0.1, y + s * 0.3) : AUI::PathLine(x + dir * s * 1.0, y - s * 0.7 * f - s * 0.3) : AUI::PathLine(x + dir * s * 0.5, y) : AUI::PathClose() : AUI::PathFill(Fade(color, 190)) : AUI::PathStroke(color, 2.6)
    AUI::PathMove(x + dir * s * 0.3, y - s * 0.2) : AUI::PathLine(x + dir * s * 1.5, y + s * 0.1) : AUI::PathLine(x + dir * s * 0.3, y + s * 0.3) : AUI::PathClose() : AUI::PathFill(color) : AUI::PaintCircle(x + dir * s * 0.55, y, 2, RGB(255, 255, 255), 0)
    AUI::PaintLine(x, y + s * 0.3, x, y + s * 0.7, th\text, 1.4) : AUI::PaintBox(x - s * 0.4, y + s * 0.7, s * 0.8, s * 0.5, RGB(255, 255, 255), 0, 0) : AUI::PaintBox(x - s * 0.4, y + s * 0.7, s * 0.8, s * 0.5, th\text, 0, 1.4)
    AUI::PathMove(x - s * 0.4, y + s * 0.7) : AUI::PathLine(x, y + s * 0.98) : AUI::PathLine(x + s * 0.4, y + s * 0.7) : AUI::PathStroke(th\text, 1.2)
    PutFit(0, (i + 1) * row - 34, w, 16, StringField(Tr("Received") + "," + Tr("Sent"), i + 1, ","), th\text, AUI::#Text_Center, 11.5, gFontUi) : PutFit(0, (i + 1) * row - 20, w, 18, DialText(2 + i), color, AUI::#Text_Center, 14, gFontSemi)
  Next
EndProcedure

; je Laufwerk ein Ei, ausgemalt bis zum belegten Teil
Procedure KidsEggs(w.f, h.f)
  Protected i, n = gDrvCount, cell.f, cx.f, cy.f, rx.f, ry.f, color.l
  If n < 3 : n = 3 : EndIf
  cell = w / n : ry = h * 0.36 : rx = cell * 0.38 : If rx > ry * 0.78 : rx = ry * 0.78 : EndIf
  For i = 0 To gDrvCount - 1
    cx = (i + 0.5) * cell : cy = ry + 6 : color = DriveColor(gDrvUsed(i), Wax(4 + i))
    gHandSeed = 90 + i : HandBlob(cx, cy, rx, ry, RGB(255, 252, 236)) : gHandSeed = 90 + i : HandRound(cx, cy, rx, ry, gDrvUsed(i) / 100, color, 4, 6) : gHandSeed = 90 + i : HandOval(cx, cy, rx, ry, Mix(color, RGB(40, 40, 40), 0.4), 3)
    AUI::PaintBox(cx - rx * 0.62, cy - 12, rx * 1.24, 24, RGBA(255, 255, 255, 190), 8, 0) : PutFit(cx - rx * 0.6, cy - 12, rx * 1.2, 24, Str(Round(gDrvUsed(i), #PB_Round_Nearest)) + " %", th\text, AUI::#Text_Center, 15, gFontSemi)
    PutFit((i * cell), h - 20, cell, 19, gDrvName(i) + "  " + gDrvFree(i) + Tr(" free"), th\text, AUI::#Text_Center, 12, gFontUi)
  Next
EndProcedure

; Höhe des Rückens über der Mitte des Dinos an der Stelle t; h = Höhe der Kernanzeige
Procedure.f DinoBack(t.f, h.f)
  Protected p.f = (t * 2 - 1) * 0.94
  ProcedureReturn h / 2.3 * Sqr(1 - p * p)
EndProcedure

; eine Rückenplatte, die mit der Last wächst
Procedure KidsPlate(x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s, t.f)
  Protected cx.f = x + w / 2, base.f = y + h - DinoBack(t, h), tall.f = 8 + (base - y - 12) * v / 100, half.f = w * 0.52
  If hidden : color = RGB(168, 172, 160) : tall = 8 : EndIf
  AUI::PathMove(cx - half, base + 3) : HandTo(cx - half, base + 3, cx + Jit(1), base - tall, 1) : HandTo(cx, base - tall, cx + half, base + 3, 1) : AUI::PathClose() : AUI::PathFill(Fade(color, 215)) : AUI::PathStroke(Mix(color, RGB(40, 40, 40), 0.35), 2.2)
  Put(x - 5, base + 4, w + 10, 14, name, RGB(20, 60, 20), AUI::#Text_Center, 10, gFontSemi)
EndProcedure

; ---------------------------------------------------------------- Rakete zum Mond

; der Mond füllt sich mit dem belegten Speicher
Procedure KidsMoon(w.f, h.f)
  Protected v.f = gDialAt(1), r.f = h * 0.4, cx.f = w / 2, cy.f = h * 0.43
  If r > w * 0.42 : r = w * 0.42 : EndIf
  HandRound(cx, cy, r, r, v / 100, LoadColor(v, RGB(255, 226, 110)), 5, 6) : gHandSeed = 31 : HandOval(cx, cy, r, r, RGB(255, 240, 180), 3.4)
  HandFace(cx, cy - r * 0.32, r * 0.5, Mood(v), RGB(255, 255, 255), 2.6)
  AUI::PaintBox(cx - r * 0.66, cy + r * 0.06, r * 1.32, r * 0.46, RGBA(29, 35, 80, 210), 8, 0) : PutFit(cx - r * 0.64, cy + r * 0.06, r * 1.28, r * 0.46, DialText(1), RGB(255, 246, 200), AUI::#Text_Center, r * 0.32, gFontSemi)
  PutFit(0, h - 19, w, 18, MemoryText(), th\text, AUI::#Text_Center, 12, gFontUi)
EndProcedure

; die Rakete: Höhe = CPU-Last
Procedure KidsRocket(w.f, h.f)
  Protected i, v.f = gDialAt(0), s.f = w * 0.15, cx.f = w * 0.56, y.f, tall.f = s * 2.8, base.f, flame.f, a.f
  If s > h * 0.075 : s = h * 0.075 : tall = s * 2.8 : EndIf
  For i = 0 To 10                         ; die Skala daneben
    y = h - 20 - (h - 40) * i / 10 : HandLine(w * 0.16, y, w * (0.22 + 0.04 * Every(i, 5)), y, th\text, 1.7) : If Rest(i, 2) = 0 : Put(0, y - 9, w * 0.14, 18, Str(i * 10), th\text, AUI::#Text_Right, 11, gFontUi) : EndIf
  Next
  HandLine(w * 0.16, h - 20, w * 0.16, 20, th\text, 1.8)
  base = h - 20 - (h - 40 - tall) * v / 100 : flame = s * (0.9 + v * 0.016) + Sin(gAnim * 21) * 4
  For i = 0 To 2                          ; Flamme in drei Farben
    a = s * (0.62 - i * 0.17) : AUI::PathMove(cx - a, base) : AUI::PathCurve(cx - a, base + flame * 0.6, cx, base + flame * (1 - i * 0.22), cx, base + flame * (1.05 - i * 0.24)) : AUI::PathCurve(cx, base + flame * (1 - i * 0.22), cx + a, base + flame * 0.6, cx + a, base) : AUI::PathClose() : AUI::PathFill(Fade(Wax(i), 235))
  Next
  gHandSeed = 33 : AUI::PathMove(cx - s * 0.7, base - s * 0.9) : AUI::PathLine(cx - s * 1.35, base + s * 0.25) : AUI::PathLine(cx - s * 0.6, base - s * 0.05) : AUI::PathMove(cx + s * 0.7, base - s * 0.9) : AUI::PathLine(cx + s * 1.35, base + s * 0.25) : AUI::PathLine(cx + s * 0.6, base - s * 0.05) : AUI::PathFill(Wax(4)) : AUI::PathStroke(RGB(255, 255, 255), 2.4)
  AUI::PathMove(cx - s * 0.62, base) : AUI::PathCurve(cx - s, base - tall * 0.5, cx - s * 0.6, base - tall * 0.8, cx, base - tall) : AUI::PathCurve(cx + s * 0.6, base - tall * 0.8, cx + s, base - tall * 0.5, cx + s * 0.62, base) : AUI::PathClose() : AUI::PathFill(RGB(240, 240, 246)) : AUI::PathStroke(RGB(150, 156, 190), 2.4)
  AUI::PathMove(cx - s * 0.62, base - tall * 0.72) : AUI::PathCurve(cx - s * 0.3, base - tall * 0.9, cx, base - tall, cx, base - tall) : AUI::PathCurve(cx, base - tall, cx + s * 0.3, base - tall * 0.9, cx + s * 0.62, base - tall * 0.72) : AUI::PathClose() : AUI::PathFill(LoadColor(v, Wax(0)))
  AUI::PaintCircle(cx, base - tall * 0.48, s * 0.42, RGB(130, 210, 255), 0) : HandFace(cx, base - tall * 0.48, s * 0.4, Mood(v), RGB(20, 30, 80), 1.6) : HandOval(cx, base - tall * 0.48, s * 0.44, s * 0.44, Wax(4), 2.6)
  PutFit(cx + s * 1.3, base - tall * 0.62, w - cx - s * 1.3, 26, DialText(0), LoadColor(v, RGB(255, 226, 90)), 0, 17, gFontSemi) : Put(cx + s * 1.3, base - tall * 0.62 - 16, w - cx - s * 1.3, 16, "CPU", th\text, 0, 12, gFontUi)
EndProcedure

; zwei Ufos: eines holt mit seinem Strahl herunter, eines schickt hinauf
Procedure KidsUfos(w.f, h.f)
  Protected i, k, cell.f = w / 2, cx.f, cy.f, s.f = w * 0.15, p.f, color.l, tall.f = h - 44, v.f
  If s > h * 0.2 : s = h * 0.2 : EndIf
  For i = 0 To 1
    cx = (i + 0.5) * cell : cy = s * 1.1 + Sin(gAnim * 1.6 + i * 2) * 3 : color = Wax(3 + i * 3) : v = gDialAt(2 + i)
    AUI::PathMove(cx - s * 0.5, cy + s * 0.3) : AUI::PathLine(cx - s * 1.2, tall) : AUI::PathLine(cx + s * 1.2, tall) : AUI::PathLine(cx + s * 0.5, cy + s * 0.3) : AUI::PathClose() : AUI::PathFill(Fade(RGB(255, 240, 120), 40 + v * 0.8))
    For k = 0 To 2 + v * 0.04 : p = Fraction(gAnim * (0.3 + v * 0.008) + k * 0.37) : If i : p = 1 - p : EndIf : AUI::PaintCircle(cx + Sin(k * 2.2) * s * 0.4, cy + s * 0.5 + p * (tall - cy - s * 0.6), 3, Fade(color, 230), 0) : Next
    gHandSeed = 50 + i : HandBlob(cx, cy - s * 0.2, s * 0.5, s * 0.5, RGBA(150, 220, 255, 210)) : HandFace(cx, cy - s * 0.35, s * 0.36, 0, RGB(20, 40, 80), 1.4) : HandBlob(cx, cy + s * 0.12, s, s * 0.3, color) : gHandSeed = 50 + i : HandOval(cx, cy + s * 0.12, s, s * 0.3, RGB(255, 255, 255), 2)
    For k = -1 To 1 : AUI::PaintCircle(cx + k * s * 0.55, cy + s * 0.14, 2.6, RGB(255, 226, 90), 0) : Next
    PutFit(i * cell, h - 40, cell, 17, StringField(Tr("Received") + "," + Tr("Sent"), i + 1, ","), th\text, AUI::#Text_Center, 12, gFontUi) : PutFit(i * cell, h - 24, cell, 21, DialText(2 + i), RGB(255, 250, 210), AUI::#Text_Center, 15, gFontSemi)
  Next
EndProcedure

; ein Planet, der mit der Last größer wird; manche haben einen Ring
Procedure KidsPlanet(i, x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
  Protected cx.f = x + w / 2, cy.f = y + (h - 15) / 2, r.f = (h - 17) / 2
  If r > w * 0.4 : r = w * 0.4 : EndIf
  r * (0.42 + 0.0056 * v) : If hidden : color = RGB(120, 124, 150) : r = 6 : EndIf
  HandBlob(cx, cy, r, r, Fade(color, 215)) : gHandSeed = 100 + i : HandOval(cx, cy, r, r, Mix(color, RGB(255, 255, 255), 0.45), 2)
  If Rest(i, 3) = 1 And hidden = 0 : HandArcPath(cx, cy, r * 1.5, r * 0.36, 100, 160) : AUI::PathStroke(Fade(RGB(255, 255, 255), 210), 2) : EndIf
  If r > 7 And hidden = 0 : HandFace(cx, cy, r * 0.8, Mood(v), RGB(30, 30, 70), 1.4) : EndIf
  Put(x - 4, y + h - 16, w + 8, 16, name, th\text, AUI::#Text_Center, 10.5, gFontUi)
EndProcedure

Procedure KidsPart(arg, w.f, h.f)
  gHandSeed = 17 + arg * 11
  Select arg
    Case #Kid_Sun : KidsSun(w, h)
    Case #Kid_Rain : KidsRain(w, h)
    Case #Kid_Balloons : KidsBalloons(w, h)
    Case #Kid_Rainbow : KidsRainbow(w, h)
    Case #Kid_Tree : KidsTree(w, h)
    Case #Kid_House : KidsHouse(w, h)
    Case #Kid_Volcano : KidsVolcano(w, h)
    Case #Kid_Belly : KidsBelly(w, h)
    Case #Kid_Birds : KidsBirds(w, h)
    Case #Kid_Eggs : KidsEggs(w, h)
    Case #Kid_Moon : KidsMoon(w, h)
    Case #Kid_Rocket : KidsRocket(w, h)
    Case #Kid_Ufos : KidsUfos(w, h)
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Hintergrund

; jeder Buchstabe in einer anderen Farbe und etwas verrutscht
Procedure KidsTitle(x.d, y.d, text.s, size.d)
  Protected i, c.s, k
  FaceFont(gShipFaceBold, size)
  For i = 1 To Len(text)
    c = Mid(text, i, 1) : VectorSourceColor(WaxA(k, 255)) : MovePathCursor(x, y + Jit(3)) : FaceText(c) : x + FaceWidth(c) + 1 : If c <> " " : k + 1 : If Rest(k, 8) = 2 : k + 1 : EndIf : EndIf
  Next
EndProcedure

; Umriss einer Wolke
Procedure KidsCloudPath(x.d, y.d, w.d, h.d)
  MovePathCursor(x + w * 0.16, y + h * 0.9)
  AddPathCurve(x - w * 0.06, y + h * 0.9, x - w * 0.04, y + h * 0.42, x + w * 0.16, y + h * 0.46) : AddPathCurve(x + w * 0.14, y + h * 0.08, x + w * 0.42, y + Jit(3), x + w * 0.46, y + h * 0.24)
  AddPathCurve(x + w * 0.58, y - h * 0.06, x + w * 0.86, y + h * 0.1, x + w * 0.82, y + h * 0.44) : AddPathCurve(x + w * 1.04, y + h * 0.42, x + w * 1.05, y + h * 0.9, x + w * 0.84, y + h * 0.9) : ClosePath()
EndProcedure

; ein Blatt Papier mit buntem Rand, auf dem ein Bereich steht
Procedure KidsSheet(x.d, y.d, w.d, h.d, i, paper)
  ShipFill(x + 2, y + 3, w, h, RGBA(0, 0, 0, 34)) : ShipFill(x, y, w, h, paper) : SkBox(x + 2, y + 2, w - 4, h - 4, WaxA(i, 235), 4, 3)
EndProcedure

Procedure SunnyBack(w.d, h.d)
  Protected i, x.d, y.d, grass.d = h * 0.86, sheet
  gPaper = RGBA(255, 255, 255, 150) : ShipFill(0, 0, w, h, RGBA(255, 255, 255, 255))
  ForEach gShipBox() : If gShipBox()\title = "GRASS" : grass = gShipBox()\y : EndIf : Next
  AddPathBox(0, 0, w, grass - 6) : SkInside(0, 0, w, grass - 6, RGBA(90, 180, 250, 110), 6, 11)      ; der Himmel
  AddPathBox(0, grass, w, h - grass) : SkInside(0, grass, w, h - grass, RGBA(96, 196, 70, 220), 7, 7)
  For i = 0 To Int(w / 9) : x = i * 9 + Jit(3) : SkLine(x, grass + 4, x + Jit(4), grass - 7 + Jit(5), RGBA(60, 160, 50, 230), 2.4) : Next
  ShipFill(0, h - 27, w, 27, RGBA(132, 84, 46, 255))
  ForEach gShipBox()
    With gShipBox()
      Select \title
        Case "SUN" : x = \h * 0.24 : If x > \w * 0.24 : x = \w * 0.24 : EndIf : SkBall(\x + \w * 0.4, \y + \h * 0.46, x, x, RGBA(255, 214, 30, 255), RGBA(250, 160, 20, 255), 5, 5)
        Case "CLOUD"
          gHandSeed = 8 : KidsCloudPath(\x + 6, \y, \w - 12, \h * 0.48) : VectorSourceColor(RGBA(246, 249, 255, 255)) : FillPath() : gHandSeed = 8 : KidsCloudPath(\x + 6, \y, \w - 12, \h * 0.48) : SkInside(\x, \y, \w, \h * 0.5, RGBA(170, 190, 220, 120), 4, 10)
          gHandSeed = 8 : KidsCloudPath(\x + 6, \y, \w - 12, \h * 0.48) : SkStroke(RGBA(80, 120, 190, 255), 4)
        Case "TREE"
          MovePathCursor(\x + \w * 0.42, \y + \h * 0.6) : AddPathLine(\x + \w * 0.38, \y + \h * 0.77) : AddPathLine(\x + \w * 0.62, \y + \h * 0.77) : AddPathLine(\x + \w * 0.58, \y + \h * 0.6) : ClosePath() : VectorSourceColor(RGBA(150, 96, 50, 255)) : FillPath(#PB_Path_Preserve) : SkStroke(RGBA(100, 60, 26, 255), 3)
          SkBall(\x + \w * 0.5, \y + \h * 0.33, \w * 0.42, \h * 0.31, RGBA(76, 180, 60, 255), RGBA(36, 120, 36, 255), 6, 6)
        Case "HOUSE"
          ShipFill(\x + \w * 0.7, \y + \h * 0.17, \w * 0.09, \h * 0.2, RGBA(200, 80, 60, 255)) : SkBox(\x + \w * 0.7, \y + \h * 0.17, \w * 0.09, \h * 0.2, RGBA(130, 40, 30, 255), 2.4)
          ShipFill(\x + \w * 0.1, \y + \h * 0.44, \w * 0.8, \h * 0.42, RGBA(255, 226, 150, 255)) : SkBox(\x + \w * 0.1, \y + \h * 0.44, \w * 0.8, \h * 0.42, RGBA(180, 100, 40, 255), 3.4)
          MovePathCursor(\x + \w * 0.02, \y + \h * 0.45) : AddPathLine(\x + \w * 0.5, \y + \h * 0.08) : AddPathLine(\x + \w * 0.98, \y + \h * 0.45) : ClosePath() : VectorSourceColor(RGBA(244, 130, 110, 255)) : FillPath(#PB_Path_Preserve) : SkInside(\x, \y, \w, \h * 0.46, RGBA(222, 50, 36, 255), 5, 7)
          SkLine(\x + \w * 0.02, \y + \h * 0.45, \x + \w * 0.5, \y + \h * 0.08, RGBA(150, 30, 24, 255), 3.4) : SkLine(\x + \w * 0.5, \y + \h * 0.08, \x + \w * 0.98, \y + \h * 0.45, RGBA(150, 30, 24, 255), 3.4)
          For i = 0 To 1 : ShipFill(\x + \w * (0.15 + i * 0.4), \y + \h * 0.5, \w * 0.3, \h * 0.24, RGBA(255, 255, 255, 255)) : SkBox(\x + \w * (0.15 + i * 0.4), \y + \h * 0.5, \w * 0.3, \h * 0.24, WaxA(4, 255), 2.6) : Next
        Case "GRASS", "SKY"
        Default : KidsSheet(\x, \y, \w, \h, sheet * 2 + 3 * Bool(sheet > 3), RGBA(255, 255, 252, 255)) : sheet + 1
      EndSelect
    EndWith
  Next
  KidsTitle(22, 6, Both("MY COMPUTER", "MEIN COMPUTER"), 27)
EndProcedure

Procedure DinoBack2(x.d, y.d, w.d, h.d)
  Protected i, a.d, cx.d, cy.d, rx.d, ry.d, green = RGBA(122, 202, 92, 255), dark = RGBA(40, 116, 44, 255), pass
  SaveVectorState() : AddPathBox(x, y, w, h) : ClipPath() : ShipFill(x, y, w, h, RGBA(250, 252, 240, 255))
  AddPathBox(x, y, w, h * 0.86) : SkInside(x, y, w, h * 0.86, RGBA(130, 206, 240, 110), 6, 12) : ShipFill(x, y + h * 0.84, w, h * 0.2, RGBA(236, 206, 130, 255)) : AddPathBox(x, y + h * 0.84, w, h * 0.2) : SkInside(x, y + h * 0.84, w, h * 0.2, RGBA(206, 160, 80, 150), 5, 9)
  MovePathCursor(x + w * 0.755, y + h * 0.86) : AddPathLine(x + w * 0.85, y + h * 0.31) : AddPathLine(x + w * 0.91, y + h * 0.31) : AddPathLine(x + w * 1.0, y + h * 0.86) : ClosePath() : VectorSourceColor(RGBA(150, 100, 66, 255)) : FillPath(#PB_Path_Preserve) : SkInside(x + w * 0.74, y + h * 0.3, w * 0.28, h * 0.56, RGBA(110, 68, 42, 255), 5, 8)
  SkLine(x + w * 0.755, y + h * 0.86, x + w * 0.85, y + h * 0.31, RGBA(70, 40, 24, 255), 3.4) : SkLine(x + w * 0.91, y + h * 0.31, x + w * 1.0, y + h * 0.86, RGBA(70, 40, 24, 255), 3.4)
  cx = x + w * 0.4 : cy = y + h * 0.62 : rx = w * 0.225 : ry = h * 0.2
  For i = 0 To 3                          ; Beine
    a = cx + (i - 1.5) * rx * 0.5 : ShipFill(a - rx * 0.1, cy + ry * 0.6, rx * 0.2, ry * 0.86, green) : SkBox(a - rx * 0.1, cy + ry * 0.6, rx * 0.2, ry * 0.86, dark, 3, 1)
  Next
  For pass = 0 To 1                       ; Schwanz, Hals und Kopf erst als Umriss, dann ausgemalt
    MovePathCursor(cx - rx * 0.7, cy - ry * 0.4) : AddPathCurve(cx - rx * 1.2, cy + ry * 0.1, cx - rx * 1.4, cy + ry * 0.8, cx - rx * 1.72, cy + ry * 0.5) : AddPathCurve(cx - rx * 1.5, cy + ry * 1.4, cx - rx * 0.9, cy + ry * 0.9, cx - rx * 0.6, cy + ry * 0.6) : ClosePath()
    MovePathCursor(cx + rx * 0.7, cy - ry * 0.5) : AddPathCurve(cx + rx * 1.05, cy - ry * 0.9, cx + rx * 1.0, cy - ry * 1.6, cx + rx * 1.12, cy - ry * 2.2) : AddPathCurve(cx + rx * 1.2, cy - ry * 2.7, cx + rx * 1.6, cy - ry * 2.5, cx + rx * 1.62, cy - ry * 2.1) : AddPathCurve(cx + rx * 1.6, cy - ry * 1.8, cx + rx * 1.4, cy - ry * 1.8, cx + rx * 1.3, cy - ry * 1.8) : AddPathCurve(cx + rx * 1.26, cy - ry * 0.8, cx + rx * 1.2, cy + ry * 0.1, cx + rx * 0.7, cy + ry * 0.6) : ClosePath()
    If pass : VectorSourceColor(green) : FillPath() : Else : SkStroke(dark, 7) : EndIf
  Next
  gHandSeed = 55 : SkArcPath(cx, cy, rx, ry, 0, 360) : ClosePath() : VectorSourceColor(green) : FillPath() : gHandSeed = 55 : SkArcPath(cx, cy, rx, ry, 0, 366) : SkStroke(dark, 3.4)
  AddPathEllipse(cx + rx * 0.86, cy - ry * 0.2, rx * 0.16, ry * 0.5) : AddPathEllipse(cx - rx * 0.86, cy + ry * 0.1, rx * 0.16, ry * 0.45) : VectorSourceColor(green) : FillPath()
  Disc(cx + rx * 1.36, cy - ry * 2.25, 6.5, RGBA(255, 255, 255, 255)) : Disc(cx + rx * 1.375, cy - ry * 2.24, 3.2, RGBA(20, 30, 20, 255)) : MovePathCursor(cx + rx * 1.38, cy - ry * 1.96) : AddPathCurve(cx + rx * 1.46, cy - ry * 1.88, cx + rx * 1.54, cy - ry * 1.92, cx + rx * 1.57, cy - ry * 2.04) : SkStroke(dark, 2.4)
  For i = 0 To 6 : a = i * 1.7 : SkOval(x + w * (0.05 + 0.13 * i), y + h * 0.94 + Sin(a) * 4, 7, 3.4, RGBA(150, 110, 50, 220), 2) : Next
  RestoreVectorState()
EndProcedure

Procedure DinoPage(w.d, h.d)
  Protected i, sheet = 1, x.d, y.d
  gPaper = RGBA(248, 250, 226, 130) : ShipFill(0, 0, w, h, RGBA(244, 248, 220, 255))
  RandomSeed(31)
  For i = 1 To 42                         ; Fußspuren und Blätter
    x = Random(Int(w)) : y = 40 + Random(Int(h - 40)) : AddPathEllipse(x, y, 6, 8) : AddPathEllipse(x - 7, y - 10, 2.6, 5, 0, 360, -20) : AddPathEllipse(x, y - 13, 2.6, 5) : AddPathEllipse(x + 7, y - 10, 2.6, 5, 0, 360) : VectorSourceColor(RGBA(140, 190, 90, 70)) : FillPath()
  Next
  ForEach gShipBox()
    With gShipBox()
      If \title = "SCENE" : DinoBack2(\x + 3, \y + 3, \w - 6, \h - 6) : SkBox(\x + 2, \y + 2, \w - 4, \h - 4, WaxA(3, 240), 5, 3) : Continue : EndIf
      KidsSheet(\x, \y, \w, \h, sheet, RGBA(255, 255, 246, 255)) : sheet + 1 : If Rest(sheet, 8) = 2 Or Rest(sheet, 8) = 3 : sheet + 1 : EndIf
      If \title : ShipText(\x + 14, \y + 7, \w - 28, \title, 16, 1, RGBA(46, 100, 30, 255), 0) : EndIf
    EndWith
  Next
  KidsTitle(20, 7, Both("RRROAR! MY DINO", "RRROAR! MEIN DINO"), 27)
EndProcedure

Procedure RocketBack(w.d, h.d)
  Protected i, k, x.d, y.d, r.d, sheet, a.d
  gPaper = RGBA(29, 35, 80, 150) : ShipFill(0, 0, w, h, RGBA(29, 35, 80, 255))
  RandomSeed(77) : For k = 0 To 20 : For i = 1 To 40 : AddPathBox(Random(Int(w)), Random(Int(h)), 1.2, 1.2) : Next : VectorSourceColor(RGBA(255, 255, 255, 16)) : FillPath() : Next      ; Fasern im Tonpapier
  For i = 0 To 60                         ; Sterne, mit einem Zug gemalt
    x = Random(Int(w)) : y = Random(Int(h)) : r = 3 + Random(6)
    If y < h * 0.4 And x > w * 0.58 Or y < 50 : Continue : EndIf      ; dort stehen die Planeten
    For k = 0 To 5 : a = k * 2.513 : If k : AddPathLine(x + Sin(a) * r, y - Cos(a) * r) : Else : MovePathCursor(x + Sin(a) * r, y - Cos(a) * r) : EndIf : Next : SkStroke(RGBA(255, 232, 120, 90 + Random(120)), 1.6)
  Next
  ForEach gShipBox()                      ; zuerst die Erde, sie liegt hinter den Blättern
    With gShipBox()
      If \title = "TRACK" : SkBall(\x + \w * 0.56, \y + \h + \w * 0.5, \w * 0.66, \w * 0.62, RGBA(60, 170, 90, 255), RGBA(120, 220, 140, 255), 6, 7) : EndIf
    EndWith
  Next
  ForEach gShipBox()
    With gShipBox()
      Select \title
        Case "TRACK" : For i = 0 To 16 : SkLine(\x + \w * 0.56, \y + \h * 0.96 - i * \h * 0.055, \x + \w * 0.56, \y + \h * 0.935 - i * \h * 0.055, RGBA(255, 255, 255, 90), 2) : Next
        Case "PLANETS" : ShipText(\x + 4, \y, \w, Both("Planets = cores", "Planeten = Kerne"), 15, 1, RGBA(255, 226, 90, 255), 0) : SkLine(\x + 2, \y + 23, \x + 170, \y + 22, WaxA(6, 255), 3)
        Default : ShipFill(\x, \y, \w, \h, RGBA(22, 27, 64, 250)) : SkBox(\x + 2, \y + 2, \w - 4, \h - 4, WaxA(sheet, 245), 4, 4) : sheet + 1 : If Rest(sheet, 8) = 5 : sheet + 1 : EndIf
      EndSelect
    EndWith
  Next
  KidsTitle(20, 4, Both("TO THE MOON!", "AUF ZUM MOND!"), 24)
EndProcedure

Procedure KidsBack(w.d, h.d)
  gHandSeed = 9
  Select th\ship
    Case #Ship_Sunny : SunnyBack(w, h)
    Case #Ship_Dino : DinoPage(w, h)
    Default : RocketBack(w, h)
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Anordnung

Procedure SunnyLayout(w, h)
  Protected top = 44, low = h - 28, all = low - top, u = all * 0.25, g = all * 0.26, x, y, m, cw, tw, i
  BioHead(w, 330) : PlaceControl(gStatus, 340, 18, w - 740, 17)
  ShipBoxAdd(8, top, w * 0.2, u, "SUN") : ShipPart(#Part_Kids, #Kid_Sun, #Live_Dial, 8, top, w * 0.2, u)
  x = w * 0.22 : cw = w * 0.17 : ShipBoxAdd(x, top + 6, cw, u - 8, "CLOUD") : ShipPart(#Part_Kids, #Kid_Rain, #Live_Move, x, top + 6, cw, u - 8)
  ShipPart(#Part_Kids, #Kid_Rainbow, #Live_Data, w * 0.41, top + 4, w * 0.35, u - 2) : ShipPart(#Part_Kids, #Kid_Balloons, #Live_Move, w * 0.78, top + 4, w * 0.2, u - 4)
  y = top + u + 6 : m = low - g - y - 6 : tw = w * 0.4
  ShipBoxAdd(10, y, tw, m, "A") : ShipTable(20, y + 10, tw - 20, m - 20)
  x = 10 + tw + 8 : cw = w * 0.2 : ShipBoxAdd(x, y, cw, m, "B") : ShipTabs(x + 8, y + 8, cw - 16, m - 16)
  x + cw + 8 : cw = w - 10 - x : i = (m - 8) / 2 : ShipBoxAdd(x, y, cw, i, "C") : ShipChart(0, @gCpu, x, y, cw, i, 5)
  tw = (cw - 8) / 2 : ShipBoxAdd(x, y + i + 8, tw, i, "D") : ShipChart(1, @gMem, x, y + i + 8, tw, i, 5) : ShipBoxAdd(x + tw + 8, y + i + 8, tw, i, "E") : ShipChart(2, @gNet, x + tw + 8, y + i + 8, tw, i, 5)
  y = low - g : ShipBoxAdd(0, y + g * 0.6, w, 0, "GRASS") : PlaceControl(gCores, 12, y, w * 0.62, g)
  x = w * 0.64 : cw = w * 0.16 : ShipBoxAdd(x, y, cw, g, "TREE") : ShipPart(#Part_Kids, #Kid_Tree, #Live_Dial, x, y, cw, g)
  x + cw + 6 : cw = w - 10 - x : ShipBoxAdd(x, y, cw, g, "HOUSE") : ShipPart(#Part_Kids, #Kid_House, #Live_Move, x, y, cw, g)
  PlaceControl(gBar, 0, h - 25, w, 22)
EndProcedure

Procedure DinoLayout(w, h)
  Protected top = 54, low = h - 30, all = low - top, lw = w * 0.57, x, y, u, i, cw, rx, ry, sh, sw
  BioHead(w, 380)
  u = all * 0.27 : cw = (lw - 16) / 3
  For i = 0 To 2 : ShipBoxAdd(12 + i * (cw + 8), top, cw, u, "") : ShipChart(i, KitChart(i), 12 + i * (cw + 8), top, cw, u, 5) : Next
  y = top + u + 8 : sh = all * 0.44 : ShipBoxAdd(12, y, lw, sh, "SCENE") : sw = lw - 6 : sh - 6 : rx = sw * 0.225 : ry = sh * 0.2      ; siehe DinoBack2()
  PlaceControl(gCores, 15 + sw * 0.4 - rx * 0.94, y + 3 + sh * 0.62 - ry * 2.3, rx * 1.88, ry * 2.3)
  ShipPart(#Part_Kids, #Kid_Belly, #Live_Dial, 15 + sw * 0.4 - rx * 0.55, y + 3 + sh * 0.62 - ry * 0.46, rx * 1.1, ry * 1.32) : ShipPart(#Part_Kids, #Kid_Volcano, #Live_Move, 15 + sw * 0.75, y + 3, sw * 0.25, sh * 0.86)
  ShipPart(#Part_Kids, #Kid_Birds, #Live_Move, 19, y + 6, sw * 0.15, sh * 0.6)
  y + sh + 14 : cw = lw * 0.52 : ShipBoxAdd(12, y, cw, low - y, "") : ShipTabs(20, y + 8, cw - 16, low - y - 16)
  x = 12 + cw + 8 : cw = 12 + lw - x : ShipBoxAdd(x, y, cw, low - y, Both("Eggs = drives", "Eier = Laufwerke")) : ShipPart(#Part_Kids, #Kid_Eggs, #Live_Data, x + 12, y + 30, cw - 24, low - y - 38)
  x = 12 + lw + 8 : ShipBoxAdd(x, top, w - 12 - x, all, "") : ShipTable(x + 10, top + 10, w - 32 - x, all - 20)
  PlaceControl(gBar, 0, h - 26, w, 22)
EndProcedure

Procedure RocketLayout(w, h)
  Protected top = 52, low = h - 30, all = low - top, lw = w * 0.39, mw = w * 0.19, rw, x, y, u, cw
  BioHead(w, 340)
  u = all * 0.62 : ShipBoxAdd(12, top, lw, u, "") : ShipTable(22, top + 10, lw - 20, u - 20) : y = top + u + 8 : ShipBoxAdd(12, y, lw, low - y, "") : ShipTabs(20, y + 8, lw - 16, low - y - 16)
  x = 12 + lw + 8 : u = all * 0.23 : ShipPart(#Part_Kids, #Kid_Moon, #Live_Dial, x, top, mw, u)
  y = top + u + 4 : u = all * 0.52 : ShipBoxAdd(x, y, mw, u, "TRACK") : ShipPart(#Part_Kids, #Kid_Rocket, #Live_Move, x, y, mw, u) : y + u + 26 : ShipPart(#Part_Kids, #Kid_Ufos, #Live_Move, x, y, mw, low - y)
  x + mw + 8 : rw = w - 12 - x : u = all * 0.36 : ShipBoxAdd(x, top, rw, 0, "PLANETS") : PlaceControl(gCores, x, top + 28, rw, u - 28)
  y = top + u + 6 : u = (low - y - 8) / 2 : ShipBoxAdd(x, y, rw, u, "") : ShipChart(0, @gCpu, x, y, rw, u, 5)
  y + u + 8 : cw = (rw - 8) / 2 : ShipBoxAdd(x, y, cw, u, "") : ShipChart(1, @gMem, x, y, cw, u, 5) : ShipBoxAdd(x + cw + 8, y, cw, u, "") : ShipChart(2, @gNet, x + cw + 8, y, cw, u, 5)
  PlaceControl(gBar, 0, h - 26, w, 22)
EndProcedure

Procedure KidsLayout(w, h)
  Select th\ship
    Case #Ship_Sunny : SunnyLayout(w, h)
    Case #Ship_Dino : DinoLayout(w, h)
    Default : RocketLayout(w, h)
  EndSelect
EndProcedure
