; Die vier Notebook-Designs, alle wie von Hand auf einen karierten Block gezeichnet:
;   Bleistiftskizze     Spiralblock: Tacho, Eimer und schraffierte Balken in Bleistift, etwas Buntstift, ein Kaffeefleck
;   Kugelschreiber      aufgeschlagenes Heft mit Rand: Klebezettel, je Kern ein Männchen auf der Leiter, Papierflieger
;   Gelstifte           schwarze Seite: eine Mindmap in Neonfarben, je Kern ein Lämpchen an der Lichterkette
;   Abgerissenes Blatt  schwarzer Stift: ein gezeichnetes Fenster mit schraffierten Ringen, je Kern eine Tasse Kaffee, Merkliste
; Zitternde Linien kommen aus SysMonPB_Hand.pbi, der Rest aus SysMonPB_Ship.pbi. Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.

Enumeration
  #Note_Speedo
  #Note_Bucket
  #Note_Arrows
  #Note_Sticky                            ; vier hintereinander: CPU, Speicher, empfangen, gesendet
  #Note_Sticky1
  #Note_Sticky2
  #Note_Sticky3
  #Note_Planes
  #Note_Ring                              ; zwei hintereinander: CPU, Speicher
  #Note_Ring1
  #Note_Disks
  #Note_Guy
  #Note_Surfer
  #Note_Cloud
  #Note_Todo
  #Note_Bubble                            ; sieben: CPU, Speicher, Prozesse, Laufzeit, empfangen, gesendet, Laufwerke
EndEnumeration

; ---------------------------------------------------------------- Bleistift

Procedure NoteSpeedo(w.f, h.f)
  Protected i, cx.f = w / 2, cy.f = h * 0.6, r.f = h * 0.44, a.f, v.f = gDialAt(0), ink.l = th\text, red.l = th\red
  If r > w * 0.36 : r = w * 0.36 : EndIf
  HandArc(cx, cy, r, -122, 244, ink, 2.2) : HandArc(cx, cy, r * 1.02, -120, 238, Fade(ink, 110), 1) : HandArc(cx, cy, r * 0.76, -118, 236, Fade(ink, 150), 1)
  For i = 0 To Int(v * 0.6)               ; schraffiert bis zum Wert
    a = Radian(i * 4 - 120) : AUI::PathMove(cx + Sin(a) * r * 0.79 + Jit(1), cy - Cos(a) * r * 0.79 + Jit(1)) : AUI::PathLine(cx + Sin(a + 0.06) * r * 0.96 + Jit(1), cy - Cos(a + 0.06) * r * 0.96 + Jit(1))
  Next
  AUI::PathStroke(LoadColor(v, th\series[2]), 1.8)
  For i = 0 To 10
    a = Radian(i * 24 - 120) : HandLine(cx + Sin(a) * r * 0.98, cy - Cos(a) * r * 0.98, cx + Sin(a) * r * (1.05 + 0.05 * Every(i, 5)), cy - Cos(a) * r * (1.05 + 0.05 * Every(i, 5)), ink, 1.4)
    If Rest(i, 2) = 0 : Put(cx + Sin(a) * r * 1.24 - 16, cy - Cos(a) * r * 1.24 - 8, 32, 16, Str(i * 10), ink, AUI::#Text_Center, 10.5, gFontUi) : EndIf
  Next
  HandArc(cx, cy, r * 1.0, 72, 48, red, 2.4)
  a = Radian(v * 2.4 - 120) : HandLine(cx - Sin(a) * r * 0.12, cy + Cos(a) * r * 0.12, cx + Sin(a) * r * 0.86, cy - Cos(a) * r * 0.86, red, 2.4)
  HandOval(cx, cy, r * 0.07, r * 0.07, ink, 2) : HandBlob(cx, cy, r * 0.05, r * 0.05, ink)
  Put(cx - 60, cy + r * 0.16, 120, r * 0.36, DialText(0), LoadColor(v, ink), AUI::#Text_Center, r * 0.27, gFontSemi)
EndProcedure

; ein Eimer, so voll wie der Speicher
Procedure NoteBucket(w.f, h.f)
  Protected i, n, v.f = gDialAt(1), ink.l = th\text, x.f = w * 0.06, bw.f = w * 0.42, top.f = h * 0.24, tall.f = h * 0.66, in.f = bw * 0.13, y.f, s.f, color.l = LoadColor(v, th\series[2]), full.f = tall * v / 100
  HandArcPath(x + bw / 2, top, bw * 0.46, h * 0.2, -88, 176) : AUI::PathStroke(ink, 1.4)
  AUI::PathMove(x, top) : HandTo(x, top, x + in, top + tall, 1) : HandTo(x + in, top + tall, x + bw - in, top + tall, 1) : HandTo(x + bw - in, top + tall, x + bw, top, 1) : AUI::PathStroke(ink, 2.2)
  HandOval(x + bw / 2, top, bw / 2, h * 0.045, ink, 1.6)
  n = Int(full / 5)
  If n > 0
    For i = 0 To n
      y = top + tall - 3 - (full - 4) * i / n : s = in * (1 - (top + tall - y) / tall) + 3 : If i : AUI::PathLine(x + s + Jit(1), y) : Else : AUI::PathMove(x + s, y) : EndIf
      AUI::PathLine(x + bw - s + Jit(1), y - 2)
    Next
    AUI::PathStroke(Fade(color, 190), 1.7)
  EndIf
  y = top + tall - full : HandArrow(x + bw * 1.36, y, x + bw * 1.06, y, th\red, 1.6, 7)
  Put(x + bw * 1.42, y - 17 + 12 * Bool(v > 90), w - x - bw * 1.42, 24, DialText(1), color, 0, 18, gFontSemi) : PutFit(x + bw * 1.15, h * 0.88 - 8, w - x - bw * 1.15, 16, MemoryText(), ink, 0, 11, gFontUi)
EndProcedure

; zwei dicke Pfeile, ausgemalt bis zum Wert
Procedure NoteArrows(w.f, h.f)
  Protected i, x.f, y.f, aw.f, cell.f = w / 2, v.f, color.l, tall.f = h - 10, sx.f, k
  aw = cell * 0.3 : If aw > tall * 0.8 : aw = tall * 0.8 : EndIf
  For i = 0 To 1
    x = i * cell + 6 : v = gDialAt(2 + i) : color = th\series[1] : If i = 0 : color = th\series[3] : EndIf
    y = 5 + tall : k = 1 : If i = 0 : y = 5 : k = -1 : EndIf      ; empfangen zeigt nach unten, gesendet nach oben
    sx = aw * 0.26 : HandFill(x + sx + 2, 5 + tall * (0.45 * Bool(i) + (1 - Bool(i)) * 0.02) + 2, aw - 2 * sx - 4, tall * 0.5, Fade(color, 40 + v * 2), 2, 5)
    AUI::PathMove(x + sx, y) : HandTo(x + sx, y, x + aw - sx, y, 0.8) : HandTo(x + aw - sx, y, x + aw - sx, y - k * tall * 0.52, 0.8) : HandTo(x + aw - sx, y - k * tall * 0.52, x + aw, y - k * tall * 0.52, 0.8)
    HandTo(x + aw, y - k * tall * 0.52, x + aw / 2, y - k * tall, 0.8) : HandTo(x + aw / 2, y - k * tall, x, y - k * tall * 0.52, 0.8) : HandTo(x, y - k * tall * 0.52, x + sx, y - k * tall * 0.52, 0.8) : HandTo(x + sx, y - k * tall * 0.52, x + sx, y, 0.8)
    AUI::PathStroke(th\text, 1.8)
    Put(x + aw + 10, h / 2 - 20, cell - aw - 12, 16, StringField(Tr("Received") + "," + Tr("Sent"), i + 1, ","), th\dim, 0, 11, gFontUi) : PutFit(x + aw + 10, h / 2 - 5, cell - aw - 14, 22, DialText(2 + i), th\text, 0, 16, gFontSemi)
  Next
EndProcedure

; ein schraffierter Balken
Procedure NoteBar(x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
  Protected top.f = y + 4, tall.f = h - 24, bw.f = w * 0.66, bx.f = x + w * 0.17, ink.l = th\text
  If hidden : ink = Fade(ink, 80) : EndIf
  HandBox(bx, top, bw, tall, ink, 1.3)
  If hidden = 0 And v > 1 : HandFill(bx + 1, top + tall * (1 - v / 100), bw - 2, tall * v / 100, color, 1.8, 3.6) : EndIf
  Put(x - 4, y + h - 17, w + 8, 16, name, ink, AUI::#Text_Center, 9.5, gFontUi)
EndProcedure

; ---------------------------------------------------------------- Kugelschreiber

; Text auf einem Klebezettel, darunter mit dem Marker angestrichen
Procedure NoteSticky(arg, w.f, h.f)
  Protected v.f = gDialAt(arg), ink.l = RGB(28, 44, 110), color.l = LoadColor(v, RGB(60, 90, 210)), y.f = h * 0.72
  Put(0, 2, w, h * 0.2, StringField("CPU," + Tr("Memory") + "," + Tr("Received") + "," + Tr("Sent"), arg + 1, ","), ink, AUI::#Text_Center, h * 0.14, gFontSemi)
  PutFit(4, h * 0.24, w - 8, h * 0.42, DialText(arg), ink, AUI::#Text_Center, h * 0.3, gFontSemi)
  HandBox(w * 0.1, y, w * 0.8, h * 0.14, ink, 1.4) : If v > 1 : HandFill(w * 0.1 + 1, y + 1, w * 0.8 * v / 100, h * 0.14 - 2, color, 2.2, 3.4) : EndIf
EndProcedure

; ein Männchen, das mit der Last die Leiter hochklettert
Procedure NoteClimber(i, x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
  Protected k, cx.f = x + w / 2, lw.f = w * 0.2, base.f = y + h - 20, top.f = y + 6, u.f = w * 0.2, py.f, ink.l = th\text, step_.f
  If u > 9 : u = 9 : EndIf : If lw > 9 : lw = 9 : EndIf
  If hidden : ink = Fade(ink, 70) : color = ink : EndIf
  AUI::PathMove(cx - lw + Jit(0.8), base) : HandTo(cx - lw, base, cx - lw, top, 0.7) : AUI::PathMove(cx + lw + Jit(0.8), base) : HandTo(cx + lw, base, cx + lw, top, 0.7)
  For k = 1 To 9 : AUI::PathMove(cx - lw - 1, base - (base - top) * k / 10 + Jit(1)) : AUI::PathLine(cx + lw + 1, base - (base - top) * k / 10 + Jit(1)) : Next : AUI::PathStroke(Fade(ink, 150), 1.1)
  py = base - (base - top - u * 5) * v / 100 : step_ = u * 0.5 * (1 - 2 * Rest(Int(v / 5), 2))
  If hidden : py = base : EndIf
  AUI::PathMove(cx, py - u * 3.3) : AUI::PathLine(cx, py - u * 1.5) : AUI::PathMove(cx - u, py - step_ * 0.8) : AUI::PathLine(cx, py - u * 1.5) : AUI::PathLine(cx + u, py + step_ * 0.8 - u * 0.4)
  AUI::PathMove(cx - u * 1.1, py - u * 3.4 + step_) : AUI::PathLine(cx, py - u * 2.9) : AUI::PathLine(cx + u * 1.1, py - u * 3.4 - step_) : AUI::PathStroke(color, 2)
  HandBlob(cx, py - u * 4.2, u * 0.85, u * 0.85, th\bg) : HandOval(cx, py - u * 4.2, u * 0.85, u * 0.85, color, 1.8)
  Put(x - 4, y + h - 17, w + 8, 16, name, ink, AUI::#Text_Center, 10, gFontUi)
EndProcedure

; Papierflieger: links kommt an, was empfangen wird, rechts fliegt weg, was gesendet wird. Mehr Verkehr, schneller
Global gPlaneAt.f, Dim gPlane.f(1)

Procedure NotePlanes(w.f, h.f)
  Protected i, k, p.f, x.f, y.f, a.f, s.f = h * 0.2, half.f = w / 2, color.l, delta.f = gAnim - gPlaneAt
  If delta < 0 Or delta > 0.5 : delta = 0 : EndIf : gPlaneAt = gAnim
  For i = 0 To 1
    gPlane(i) + delta * (0.05 + gDialAt(2 + i) * 0.006) : If gPlane(i) > 1 : gPlane(i) - 1 : EndIf
    color = th\series[1 + i] : p = gPlane(i)
    For k = 0 To 26                       ; die gestrichelte Bahn dahinter
      a = p - k * 0.014 : If a < 0 Or Rest(k, 2) : Continue : EndIf
      AUI::PathMove(i * half + 10 + (half - 40) * a, h * 0.55 - Sin(a * 7) * h * 0.2) : AUI::PathLine(i * half + 10 + (half - 40) * (a + 0.009), h * 0.55 - Sin((a + 0.009) * 7) * h * 0.2)
    Next
    AUI::PathStroke(Fade(color, 170), 1.4)
    x = i * half + 10 + (half - 40) * p + 6 : y = h * 0.55 - Sin(p * 7) * h * 0.2 : a = -Cos(p * 7) * 0.5
    AUI::PathMove(x + Cos(a) * s, y + Sin(a) * s) : AUI::PathLine(x - Cos(a + 0.55) * s, y - Sin(a + 0.55) * s) : AUI::PathLine(x - Cos(a) * s * 0.5, y - Sin(a) * s * 0.5) : AUI::PathLine(x - Cos(a - 0.45) * s * 0.9, y - Sin(a - 0.45) * s * 0.9) : AUI::PathClose() : AUI::PathFill(th\bg) : AUI::PathStroke(th\text, 1.6)
    AUI::PathMove(x + Cos(a) * s, y + Sin(a) * s) : AUI::PathLine(x - Cos(a) * s * 0.5, y - Sin(a) * s * 0.5) : AUI::PathStroke(th\text, 1.2)
    Put(i * half + 6, 0, half - 12, 16, StringField(Tr("Received") + "," + Tr("Sent"), i + 1, ",") + ": " + DialText(2 + i), color, 0, 12, gFontSemi)
  Next
EndProcedure

; ---------------------------------------------------------------- Gelstifte

; der Inhalt einer Blase der Mindmap; ihr Umriss steht im Hintergrundbild
Procedure NoteBubble(arg, w.f, h.f)
  Protected i, v.f, name.s, value.s, color.l = th\series[arg], line.f
  If *gLast = 0 : ProcedureReturn : EndIf
  If arg = 0                              ; in der Mitte: ein Ring, so weit wie die Last
    v = gDialAt(0) : color = LoadColor(v, color)
    HandArcPath(w / 2, h / 2, w * 0.45, h * 0.42, 0, 3.6 * v + 1) : AUI::PathStroke(Fade(color, 60), 11) : AUI::PathStroke(color, 5)
    Put(0, h * 0.2, w, h * 0.17, "CPU", th\text, AUI::#Text_Center, h * 0.12, gFontUi) : Put(0, h * 0.34, w, h * 0.32, DialText(0), color, AUI::#Text_Center, h * 0.25, gFontSemi)
    Put(0, h * 0.65, w, h * 0.14, Num(*gLast\cpumhz / 1000, 2) + " GHz", th\dim, AUI::#Text_Center, h * 0.09, gFontUi) : ProcedureReturn
  EndIf
  If arg = 6                              ; Laufwerke untereinander
    line = h * 0.72 / gDrvCount : If line > 18 : line = 18 : EndIf
    For i = 0 To gDrvCount - 1
      value = Str(Round(gDrvUsed(i), #PB_Round_Nearest)) + " %" : Put(w * 0.16, h / 2 + (i - gDrvCount / 2.0) * line, w * 0.7, line, gDrvName(i) + "  " + value, DriveColor(gDrvUsed(i), color), AUI::#Text_Center, line * 0.72, gFontSemi)
    Next
    ProcedureReturn
  EndIf
  Select arg
    Case 1 : name = Tr("Memory") : value = DialText(1) : v = gDialAt(1) : color = LoadColor(v, color)
    Case 2 : name = Tr("Processes") : value = Str(*gLast\processes)
    Case 3 : name = Tr("Up for") : value = Uptime(*gLast\uptime)
    Case 4 : name = Tr("Received") : value = DialText(2) : v = gDialAt(2)
    Default : name = Tr("Sent") : value = DialText(3) : v = gDialAt(3)
  EndSelect
  PutFit(w * 0.12, h * 0.17, w * 0.76, h * 0.24, name, th\text, AUI::#Text_Center, h * 0.17, gFontUi) : PutFit(w * 0.1, h * 0.38, w * 0.8, h * 0.34, value, color, AUI::#Text_Center, h * 0.26, gFontSemi)
  If v > 0.5 : HandLine(w * 0.25, h * 0.78, w * 0.25 + w * 0.5 * v / 100, h * 0.78, color, 3) : EndIf
EndProcedure

; so tief hängt die Lichterkette an der Stelle t, 0 bis 1
Procedure.f NoteSag(t.f, h.f)
  Protected p.f = Fraction(t * 3) * 2 - 1
  ProcedureReturn 8 + (1 - p * p) * h * 0.22
EndProcedure

; ein Lämpchen: Je mehr der Kern arbeitet, desto heller
Procedure NoteBulb(x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s, t.f)
  Protected cx.f = x + w / 2, top.f = y + NoteSag(t, h), r.f = w * 0.26, light = 40 + v * 2.1
  If r > h * 0.17 : r = h * 0.17 : EndIf
  If hidden : light = 0 : color = RGB(110, 110, 116) : EndIf
  AUI::PaintBox(cx - r * 0.35, top, r * 0.7, r * 0.7, RGB(150, 150, 158), 1.5, 0)
  If light : HandBlob(cx, top + r * 1.8, r * (1.3 + v * 0.008), r * (1.5 + v * 0.008), Fade(color, light / 5)) : HandBlob(cx, top + r * 1.8, r, r * 1.3, Fade(color, light)) : EndIf
  HandOval(cx, top + r * 1.8, r, r * 1.3, color, 1.6)
  Put(x - 5, top + r * 3.2, w + 10, 14, name, th\text, AUI::#Text_Center, 10, gFontUi)
EndProcedure

; ---------------------------------------------------------------- Abgerissenes Blatt

; ein Ring, bis zum Wert dicht schraffiert
Procedure PageDonut(x.f, y.f, rx.f, ry.f, v.f, color.l)
  Protected i, n = Int(v * 0.8), a.f, k.f
  If n > 0
    For i = 0 To n
      a = Radian(3.6 * v * i / n) : k = 0.8 + Jit(0.02)
      AUI::PathMove(x + Sin(a - 0.05) * rx * k, y - Cos(a - 0.05) * ry * k) : AUI::PathLine(x + Sin(a + 0.09) * rx * 0.98, y - Cos(a + 0.09) * ry * 0.98)
    Next
    AUI::PathStroke(color, 1 + rx * 0.02)
  EndIf
  HandOval(x, y, rx, ry, th\text, 1.7) : HandOval(x, y, rx * 0.78, ry * 0.78, th\text, 1.4)
EndProcedure

Procedure PageRing(arg, w.f, h.f)
  Protected v.f = gDialAt(arg), ry.f = h * 0.3, rx.f = h * 0.34, cx.f = w / 2, cy.f = h * 0.45, color.l = LoadColor(v, RGB(52, 52, 58)), text.s, bw.f = w * 0.68
  If *gLast = 0 : ProcedureReturn : EndIf
  If rx > w * 0.4 : ry = ry * w * 0.4 / rx : rx = w * 0.4 : EndIf
  PageDonut(cx, cy, rx, ry, v, color)
  If arg
    text = Both("in use: ", "belegt: ") + DialText(1) : Put(0, 0, w, h * 0.13, Tr("Memory"), th\text, AUI::#Text_Center, h * 0.075, gFontUi)
    PutFit(cx - rx * 0.7, cy - ry * 0.52, rx * 1.4, ry * 0.6, Num((*gLast\memtotal - *gLast\memavail) / #GB, 1) + " /", th\text, AUI::#Text_Center, ry * 0.32, gFontUi) : PutFit(cx - rx * 0.68, cy + ry * 0.04, rx * 1.36, ry * 0.42, Num(*gLast\memtotal / #GB, 1) + " GB", th\text, AUI::#Text_Center, ry * 0.23, gFontUi)
  Else
    text = "~ " + Str(*gLast\cores) + " Threads, " + Num(*gLast\cpumhz / 1000, 2) + " GHz" : Put(0, 0, w, h * 0.13, Both("CPU load", "CPU-Last"), th\text, AUI::#Text_Center, h * 0.075, gFontUi)
    PutFit(cx - rx * 0.7, cy - ry * 0.5, rx * 1.4, ry, DialText(0), th\text, AUI::#Text_Center, ry * 0.42, gFontUi)
  EndIf
  HandBox(cx - bw / 2, h * 0.79, bw, h * 0.075, th\text, 1.5) : If v > 0.8 : HandFill(cx - bw / 2 + 1, h * 0.79 + 1, bw * v / 100, h * 0.075 - 2, color, 2, 3) : EndIf
  PutFit(0, h * 0.885, w, h * 0.1, text, th\text, AUI::#Text_Center, h * 0.055, gFontUi)
EndProcedure

Procedure PageCells()
  If gDrvCount < 2 : ProcedureReturn 2 : EndIf
  ProcedureReturn gDrvCount
EndProcedure

Procedure PageDisks(w.f, h.f)
  Protected i, cell.f = w / PageCells(), rx.f = cell * 0.38, ry.f, cx.f, cy.f = h * 0.45, color.l
  If rx > h * 0.29 : rx = h * 0.29 : EndIf : ry = rx * 0.9
  Put(0, 0, w, h * 0.13, Both("Disk space", "Speicherplatz"), th\text, AUI::#Text_Center, h * 0.075, gFontUi)
  For i = 0 To gDrvCount - 1
    cx = (i + 0.5) * cell : color = DriveColor(gDrvUsed(i), RGB(52, 52, 58)) : PageDonut(cx, cy, rx, ry, gDrvUsed(i), color)
    PutFit(cx - rx * 0.66, cy - ry * 0.55, rx * 1.32, ry * 0.5, gDrvName(i), th\text, AUI::#Text_Center, ry * 0.26, gFontUi) : PutFit(cx - rx * 0.7, cy - ry * 0.08, rx * 1.4, ry * 0.55, Str(Round(gDrvUsed(i), #PB_Round_Nearest)) + " %", th\text, AUI::#Text_Center, ry * 0.32, gFontUi)
    HandBox(cx - rx, h * 0.79, 2 * rx, h * 0.075, th\text, 1.4) : HandFill(cx - rx + 1, h * 0.79 + 1, 2 * rx * gDrvUsed(i) / 100 - 2, h * 0.075 - 2, color, 1.8, 3)
    PutFit(cx - cell / 2 + 4, h * 0.885, cell - 8, h * 0.1, gDrvFree(i) + Tr(" free"), th\text, AUI::#Text_Center, h * 0.055, gFontUi)
  Next
EndProcedure

; das Männchen und was es zur Last sagt
Procedure PageGuy(w.f, h.f)
  Protected i, state = ShipState(0), ink.l = th\text, r.f = h * 0.15, cx.f, cy.f = h * 0.3, text.s, row.f = h * 0.2
  If r > w * 0.11 : r = w * 0.11 : EndIf : cx = r * 1.9
  AUI::PathMove(cx - r * 1.1, h * 0.96) : AUI::PathCurve(cx - r * 1.3, cy + r * 2, cx - r * 0.7, cy + r * 1.3, cx, cy + r * 1.25) : AUI::PathCurve(cx + r * 0.7, cy + r * 1.3, cx + r * 1.2, cy + r * 1.1, cx + r * 2.1, cy - r * 0.5)
  AUI::PathMove(cx + r * 2.5, cy - r * 0.2) : AUI::PathCurve(cx + r * 1.8, cy + r * 1.2, cx + r * 1.2, cy + r * 1.9, cx + r * 0.9, cy + r * 2.2) : AUI::PathLine(cx + r * 0.95, h * 0.96)
  AUI::PathMove(cx + r * 2.1, cy - r * 0.5) : AUI::PathLine(cx + r * 2.6, cy - r * 1.4) : AUI::PathLine(cx + r * 2.75, cy - r * 1.3) : AUI::PathLine(cx + r * 2.45, cy - r * 0.5) : AUI::PathLine(cx + r * 2.5, cy - r * 0.2) : AUI::PathStroke(ink, 2)
  HandBlob(cx, cy, r, r, th\bg) : HandOval(cx, cy, r, r, ink, 2) : HandFace(cx, cy, r, state, ink, 1.6)
  text = StringField(Both("running,smooth …,mostly.", "läuft,rund …,meistens.") + "|" + Both("quite,busy,today!", "ganz schön,was los,heute!") + "|" + Both("help,,too much!", "Hilfe,,zu viel!"), state + 1, "|")
  For i = 0 To 2 : PutFit(cx + r * 2.9, h * 0.25 + i * row, w - cx - r * 2.9, row, StringField(text, i + 1, ","), ink, 0, h * 0.115, gFontUi) : Next
EndProcedure

; einer am Laptop: Je mehr Verkehr, desto mehr Wellen
Procedure PageSurfer(w.f, h.f)
  Protected i, v.f = gDialAt(2), ink.l = th\text, r.f = h * 0.15, cx.f = h * 0.72, cy.f = h * 0.48, x.f = h * 1.18
  If gDialAt(3) > v : v = gDialAt(3) : EndIf
  For i = 1 To 3 : HandArc(cx, h * 0.29, h * 0.085 * i, -48, 96, Fade(ink, 60 + 195 * Bool(v > i * 22 - 12)), 2.2) : Next : HandBlob(cx, h * 0.28, 2, 2, ink)
  AUI::PathMove(cx - r * 0.7, h * 0.93) : AUI::PathCurve(cx - r * 0.8, cy + r * 1.6, cx, cy + r * 0.8, cx + r * 0.8, cy + r * 1.1) : AUI::PathCurve(cx + r * 1.7, cy + r * 1.5, cx + r * 1.8, cy + r * 2, cx + r * 1.8, h * 0.93) : AUI::PathStroke(ink, 1.8)
  HandBlob(cx, cy, r, r, th\bg) : HandOval(cx, cy, r, r, ink, 1.8) : AUI::PaintCircle(cx - r * 0.45, cy + r * 0.05, 1.5, ink, 0)
  AUI::PathMove(h * 0.12, h * 0.6) : AUI::PathLine(h * 0.45, h * 0.62) : AUI::PathLine(h * 0.52, h * 0.92) : AUI::PathLine(h * 0.2, h * 0.92) : AUI::PathClose() : AUI::PathFill(th\bg3) : AUI::PathStroke(ink, 1.8) : HandBlob(h * 0.33, h * 0.77, 3, 3, ink)
  HandLine(h * 0.05, h * 0.94, x - 4, h * 0.94, ink, 1.8)
  For i = 0 To 1
    PutFit(x, h * (0.06 + 0.46 * i), w - x, h * 0.18, StringField(Both("Down:,Up:", "Rein:,Raus:"), i + 1, ","), th\dim, 0, h * 0.12, gFontUi) : PutFit(x, h * (0.22 + 0.46 * i), w - x, h * 0.24, DialText(2 + i), LoadColor(gDialAt(2 + i), ink), 0, h * 0.155, gFontUi)
  Next
EndProcedure

; in der Gedankenwolke: der Prozess mit der größten Last. Die Wolke steht im Hintergrundbild
Procedure PageCloud(w.f, h.f)
  If gTopCount = 0 : ProcedureReturn : EndIf
  PutFit(0, h * 0.1, w, h * 0.24, Both("busiest is", "am fleißigsten"), th\dim, AUI::#Text_Center, h * 0.13, gFontUi)
  PutFit(0, h * 0.34, w, h * 0.3, ShortName(gTopName(0), 16), th\text, AUI::#Text_Center, h * 0.18, gFontSemi) : PutFit(0, h * 0.64, w, h * 0.24, Num(gTopLoad(0), 1) + " % CPU", th\text, AUI::#Text_Center, h * 0.13, gFontUi)
EndProcedure

Procedure.f PageLine(h.f)                 ; Höhe einer Zeile der Merkliste
  If h > 218 : ProcedureReturn 48 : EndIf
  ProcedureReturn (h - 26) / 4
EndProcedure

; Merkliste: abgehakt ist, was in Ordnung ist
Procedure PageTodo(w.f, h.f)
  Protected i, k, state, row.f = PageLine(h), y.f, s.f, text.s, size.f = 11.5 + 2.5 * Bool(w > 220)
  For i = 1 To gDrvCount - 1 : If gDrvUsed(i) > gDrvUsed(k) : k = i : EndIf : Next
  PutFit(0, 0, w, 24, Both("Notes / TODO:", "Notizen / TODO:"), th\text, 0, size + 1.5, gFontUi) : s = row * 0.42 : If s > 16 : s = 16 : EndIf
  For i = 0 To 3
    y = 26 + (i + 0.5) * row
    Select i
      Case 0 : state = ShipState(0) : text = Both("CPU relaxed,calm down CPU!", "CPU entspannt,CPU bremsen!")
      Case 1 : state = ShipState(3) : text = Both("enough RAM,more RAM?", "genug RAM,mehr RAM?")
      Case 2 : state = ShipState(1) : text = Both("enough disk space,clean up ", "genug Platz,aufräumen: ") + gDrvName(k) + "??"
      Default : state = ShipState(2) : text = Both("network is calm,network busy!", "Netz ist ruhig,Netz voll!")
    EndSelect
    HandBox(3, y - s / 2, s, s, th\text, 1.6)
    If state = 0 : AUI::PathMove(5, y - 1) : AUI::PathLine(3 + s * 0.42, y + s * 0.3) : AUI::PathLine(5 + s * 1.05, y - s * 0.75) : AUI::PathStroke(th\text, 2.2) : EndIf
    text = StringField(text, 1 + Bool(state), ",") : PutFit(12 + s, y - row / 2, w - 14 - s, row, text, th\text, 0, size, gFontUi)
    If state : HandLine(12 + s, y + row * 0.32, 12 + s + (w - 14 - s) * 0.7, y + row * 0.3, th\red, 1.6) : EndIf
  Next
EndProcedure

; eine Tasse Kaffee je Kern
Procedure PageMug(x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
  Protected i, bh.f = h * 0.5, bw.f, bx.f, by.f, ink.l = th\text, in.f
  If bh > w * 0.5 : bh = w * 0.5 : EndIf
  bw = bh * 1.05 : bx = x + w / 2 - bw * 0.6 : by = y + h - 15 - bh : in = bw * 0.1
  If hidden : ink = Fade(ink, 70) : EndIf
  If hidden = 0 And v > 2 : HandFill(bx + in * 0.8, by + bh * (1 - v / 100) + 1, bw - in * 1.6, bh * v / 100 - 2, color, 2, 3) : EndIf
  AUI::PathMove(bx, by) : AUI::PathLine(bx + in + Jit(0.6), by + bh) : AUI::PathLine(bx + bw - in + Jit(0.6), by + bh + Jit(0.6)) : AUI::PathLine(bx + bw, by)
  AUI::PathMove(bx + bw - in * 0.3, by + bh * 0.2) : AUI::PathCurve(bx + bw * 1.42, by + bh * 0.1, bx + bw * 1.36, by + bh * 0.78, bx + bw - in * 0.8, by + bh * 0.72) : AUI::PathStroke(ink, 1.5) : HandOval(bx + bw / 2, by, bw / 2, bh * 0.1, ink, 1.3)
  If hidden = 0 And v >= 40
    For i = 0 To 1 : AUI::PathMove(bx + bw * (0.34 + 0.3 * i), by - 4) : AUI::PathCurve(bx + bw * (0.2 + 0.3 * i), by - h * 0.09, bx + bw * (0.5 + 0.3 * i), by - h * 0.12, bx + bw * (0.34 + 0.3 * i), by - h * 0.2) : Next : AUI::PathStroke(Fade(ink, 170), 1.3)
  EndIf
  Put(x - 4, y + h - 15, w + 8, 15, name, ink, AUI::#Text_Center, 9, gFontUi)
EndProcedure

Procedure NotePart(arg, w.f, h.f)
  gHandSeed = 71 + arg * 13
  Select arg
    Case #Note_Speedo : NoteSpeedo(w, h)
    Case #Note_Bucket : NoteBucket(w, h)
    Case #Note_Arrows : NoteArrows(w, h)
    Case #Note_Sticky To #Note_Sticky3 : NoteSticky(arg - #Note_Sticky, w, h)
    Case #Note_Planes : NotePlanes(w, h)
    Case #Note_Ring, #Note_Ring1 : PageRing(arg - #Note_Ring, w, h)
    Case #Note_Disks : PageDisks(w, h)
    Case #Note_Guy : PageGuy(w, h)
    Case #Note_Surfer : PageSurfer(w, h)
    Case #Note_Cloud : PageCloud(w, h)
    Case #Note_Todo : PageTodo(w, h)
    Default : NoteBubble(arg - #Note_Bubble, w, h)
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Hintergrund

; Überschrift, zweimal unterstrichen
Procedure SkTitle(x.d, y.d, text.s, size.d, color, line)
  Protected w.d
  ShipText(x, y, 600, text, size, 1, color, 0) : FaceFont(gShipFaceBold, size) : w = FaceWidth(text)
  SkLine(x - 4, y + size * 1.55, x + w + 6, y + size * 1.5, line, 2) : SkLine(x + 6, y + size * 1.7, x + w - 10, y + size * 1.68, line, 1.4)
EndProcedure

Procedure PencilBack(w.d, h.d)
  Protected i, x.d, y.d, lead = RGBA(58, 58, 64, 235), n
  ShipFill(0, 0, w, h, RGBA(252, 251, 245, 255)) : SkSquares(0, 0, w, h, 17, RGBA(110, 160, 205, 62))
  ShipFill(0, 0, w, 16, RGBA(70, 66, 60, 255)) : n = Int(w / 34)      ; die Spirale oben
  For i = 0 To n
    x = (w - n * 34) / 2 + i * 34 : AddPathEllipse(x, 26, 5.5, 5.5) : VectorSourceColor(RGBA(84, 78, 70, 255)) : FillPath()
    MovePathCursor(x + 1, 27) : AddPathCurve(x - 10, 24, x - 9, 2, x + 1, 1) : VectorSourceColor(RGBA(60, 62, 66, 255)) : StrokePath(4, #PB_Path_RoundEnd | #PB_Path_Preserve) : VectorSourceColor(RGBA(205, 208, 212, 255)) : StrokePath(1.8, #PB_Path_RoundEnd)
  Next
  For i = 0 To 5 : AddPathCircle(w * 0.62, h * 0.9, h * 0.1 + i * 0.9, 20 + i * 11, 330 + i * 4) : VectorSourceColor(RGBA(140, 90, 40, 30)) : StrokePath(3.4 - i * 0.4) : Next      ; der Kaffeefleck
  SkTitle(28, 38, Both("Computer, sketch no. 7", "Computer, Skizze Nr. 7"), 21, lead, lead)
  ForEach gShipBox()
    With gShipBox()
      Select Left(\title, 1)
        Case "T"                          ; nur eine Überschrift
          ShipText(\x, \y, \w, Mid(\title, 2), 14, 1, lead, 0) : SkLine(\x, \y + 23, \x + \w * 0.5, \y + 22, lead, 1.3)
        Case "N"                          ; Notiz in Rot mit Pfeil
          ShipText(\x, \y, \w, Mid(\title, 2), 12, 0, RGBA(192, 57, 43, 255), 0) : SkArrow(\x + \w * 0.42, \y + 20, \x + \w * 0.24, \y + \h, RGBA(192, 57, 43, 255), 1.5, 8)
        Default : SkBox(\x, \y, \w, \h, lead, 1.7, 5) : SkLine(\x + 1.5, \y + \h + 2, \x + \w + 2, \y + \h + 2.5, RGBA(58, 58, 64, 90), 1.6)
      EndSelect
    EndWith
  Next
  ; ein Bleistift liegt am unteren Rand
  SaveVectorState() : RotateCoordinates(w * 0.86, h - 12, -3) : x = w * 0.80 : y = h - 22
  ShipFill(x, y, 150, 4, RGBA(250, 206, 70, 255)) : ShipFill(x, y + 4, 150, 4, RGBA(236, 180, 40, 255)) : ShipFill(x, y + 8, 150, 4, RGBA(206, 146, 24, 255)) : ShipFill(x + 150, y, 9, 12, RGBA(176, 180, 186, 255)) : ShipFill(x + 159, y, 13, 12, RGBA(232, 128, 128, 255))
  MovePathCursor(x, y) : AddPathLine(x - 24, y + 6) : AddPathLine(x, y + 12) : ClosePath() : VectorSourceColor(RGBA(238, 208, 160, 255)) : FillPath() : MovePathCursor(x - 15, y + 3.8) : AddPathLine(x - 24, y + 6) : AddPathLine(x - 15, y + 8.2) : ClosePath() : VectorSourceColor(RGBA(50, 50, 54, 255)) : FillPath()
  RestoreVectorState()
EndProcedure

Procedure PenBack(w.d, h.d)
  Protected i, x.d, y.d, ink = RGBA(31, 63, 160, 245), m.d = w / 2, color
  ShipFill(0, 0, w, h, RGBA(255, 254, 249, 255)) : SkSquares(0, 0, w, h, 18, RGBA(90, 140, 220, 58))
  AddPathBox(m - 46, 0, 92, h) : VectorSourceLinearGradient(m - 46, 0, m + 46, 0) : VectorSourceGradientColor(RGBA(90, 90, 110, 0), 0) : VectorSourceGradientColor(RGBA(70, 70, 90, 105), 0.5) : VectorSourceGradientColor(RGBA(90, 90, 110, 0), 1) : FillPath() : ShipFill(m - 0.7, 0, 1.4, h, RGBA(80, 80, 96, 170))
  ShipFill(52, 0, 1.5, h, RGBA(226, 70, 80, 170))      ; der Rand
  For i = 0 To 3 : y = h * (0.14 + i * 0.24) : AddPathCircle(24, y, 8.5) : VectorSourceColor(RGBA(120, 118, 112, 255)) : FillPath(#PB_Path_Preserve) : VectorSourceColor(RGBA(70, 70, 70, 120)) : StrokePath(1) : Next
  SkTitle(68, 10, Both("My computer", "Mein Computer"), 24, ink, RGBA(212, 42, 58, 235)) : i = 0
  ForEach gShipBox()
    With gShipBox()
      Select Left(\title, 1)
        Case "S"                          ; Klebezettel, etwas schief, mit Klebestreifen
          color = Val(Mid(\title, 2))
          SaveVectorState() : RotateCoordinates(\x + \w / 2, \y + \h / 2, (Rest(color, 2) * 2 - 1) * (1.2 + color * 0.3))
          ShipFill(\x + 3, \y + 4, \w, \h, RGBA(0, 0, 0, 46))
          Select color : Case 0 : color = RGBA(255, 238, 120, 255) : Case 1 : color = RGBA(255, 190, 210, 255) : Case 2 : color = RGBA(188, 238, 170, 255) : Default : color = RGBA(172, 220, 255, 255) : EndSelect
          ShipFill(\x, \y, \w, \h, color) : ShipFill(\x + \w * 0.36, \y - 7, \w * 0.28, 15, RGBA(240, 236, 210, 190)) : RestoreVectorState()
        Case "M"                          ; Überschrift, mit dem Textmarker angestrichen
          FaceFont(gShipFaceBold, 16) : x = FaceWidth(Mid(\title, 3)) : color = RGBA(255, 236, 60, 170) : If Mid(\title, 2, 1) = "1" : color = RGBA(255, 150, 200, 150) : ElseIf Mid(\title, 2, 1) = "2" : color = RGBA(150, 240, 150, 170) : EndIf
          MovePathCursor(\x - 3, \y + 13) : SkTo(\x - 3, \y + 13, \x + x + 8, \y + 11, 0.8) : VectorSourceColor(color) : StrokePath(13) : ShipText(\x, \y, \w, Mid(\title, 3), 16, 1, ink, 0)
        Default : SkBox(\x, \y, \w, \h, ink, 1.6, 4)
      EndSelect
    EndWith
  Next
EndProcedure

Procedure GelBack(w.d, h.d)
  Protected i, k, x.d, y.d, cx.d, cy.d, color, white = RGBA(242, 240, 234, 255), n, px.d, py.d, c.CORECELL
  ShipFill(0, 0, w, h, RGBA(23, 24, 28, 255)) : SkSquares(0, 0, w, h, 17, RGBA(255, 255, 255, 19))
  For i = 0 To Int(h / 26) : AddPathCircle(13, 14 + i * 26, 4.6) : VectorSourceColor(RGBA(4, 4, 6, 255)) : FillPath() : AddPathCircle(6, 14 + i * 26, 7, 200, 40) : VectorSourceColor(RGBA(190, 194, 200, 255)) : StrokePath(2) : Next
  ShipText(36, 11, 500, Both("What is going on in there?", "Was ist da drin los?"), 21, 1, RGBA(255, 106, 176, 255), 0) : SkLine(34, 44, 330, 41, RGBA(90, 224, 255, 255), 2)
  RandomSeed(12) : For i = 1 To 26 : x = 380 + Random(Int(w - 400)) : y = 8 + Random(40) : ShipFill(x - 2.5, y, 5, 0.8, RGBA(255, 228, 90, 150)) : ShipFill(x, y - 2.5, 0.8, 5, RGBA(255, 228, 90, 150)) : Next      ; Sternchen
  If FindMapElement(gPlace(), Str(gCores))      ; das Kabel der Lichterkette, siehe NoteBulb()
    n = Int(gPlace()\w / 6)
    For i = 0 To n : x = gPlace()\x + gPlace()\w * i / n : y = gPlace()\y + NoteSag(i / n, gPlace()\h) : If i : AddPathLine(x, y) : Else : MovePathCursor(x, y) : EndIf : Next : VectorSourceColor(RGBA(120, 200, 130, 255)) : StrokePath(2.2, #PB_Path_RoundCorner)
  EndIf
  ForEach gShipBox() : If gShipBox()\title = "B0" : cx = gShipBox()\x + gShipBox()\w / 2 : cy = gShipBox()\y + gShipBox()\h / 2 : EndIf : Next
  For k = 0 To 1                          ; erst die Äste, dann die Blasen darüber
    ForEach gShipBox()
      With gShipBox()
        If Left(\title, 1) <> "B" : Continue : EndIf
        i = Val(Mid(\title, 2)) : color = RGBA(Red(th\series[i]), Green(th\series[i]), Blue(th\series[i]), 255) : x = \x + \w / 2 : y = \y + \h / 2
        If k = 0
          If i = 0 : Continue : EndIf
          For n = 0 To 2 : MovePathCursor(cx, cy + n - 1) : AddPathCurve((cx + x) / 2, cy + Jit(3), (cx + x) / 2, y + Jit(3), x, y) : VectorSourceColor(RGBA(Red(color), Green(color), Blue(color), 50 + 100 * Bool(n = 1))) : StrokePath(9 - n * 3) : Next
        Else
          SkArcPath(x, y, \w / 2, \h / 2, 0, 360) : ClosePath() : VectorSourceColor(RGBA(26, 27, 32, 255)) : FillPath() : SkArcPath(x, y, \w / 2 - 1, \h / 2 - 1, 10, 372) : VectorSourceColor(RGBA(Red(color), Green(color), Blue(color), 60)) : StrokePath(6, #PB_Path_Preserve) : VectorSourceColor(color) : StrokePath(2)
        EndIf
      EndWith
    Next
  Next
  i = 0
  ForEach gShipBox()                      ; Rahmen in wechselnden Farben
    With gShipBox()
      If Left(\title, 1) = "B" : Continue : EndIf
      color = RGBA(Red(th\series[i]), Green(th\series[i]), Blue(th\series[i]), 235) : i = Rest(i + 1, 6)
      SkBox(\x, \y, \w, \h, RGBA(Red(color), Green(color), Blue(color), 46), 6, 0) : SkBox(\x, \y, \w, \h, color, 1.8, 4)
    EndWith
  Next
EndProcedure

; Gedankenwolke in einem Rechteck, mit zwei Blasen nach links unten
Procedure PageThought(x.d, y.d, w.d, h.d, color)
  Protected i, a.d, b.d, n = 11, cx.d = x + w / 2, cy.d = y + h / 2, rx.d = w * 0.44, ry.d = h * 0.4, k.d
  For i = 0 To n - 1
    a = 2 * #PI * i / n : b = 2 * #PI * (i + 1) / n : k = 1.26 + Jit(0.05)
    If i = 0 : MovePathCursor(cx + Cos(a) * rx, cy + Sin(a) * ry) : EndIf
    AddPathCurve(cx + Cos(a + 0.05) * rx * k, cy + Sin(a + 0.05) * ry * k, cx + Cos(b - 0.05) * rx * k, cy + Sin(b - 0.05) * ry * k, cx + Cos(b) * rx, cy + Sin(b) * ry)
  Next
  ClosePath() : VectorSourceColor(RGBA(250, 249, 245, 255)) : FillPath(#PB_Path_Preserve) : VectorSourceColor(color) : StrokePath(1.8, #PB_Path_RoundCorner)
  SkOval(x - 2, y + h * 0.86, 6, 5, color, 1.5) : SkOval(x - 16, y + h * 0.98, 3.6, 3, color, 1.4)
EndProcedure

Procedure PageBack(w.d, h.d)
  Protected i, k, n, x.d, y.d, r.d, a.d, ink = RGBA(27, 27, 31, 240), m.d = 10
  VGrad(0, 0, w, h, RGBA(92, 88, 82, 255), RGBA(70, 66, 61, 255))
  For k = 0 To 1                          ; das Blatt: erst der Schatten, dann das Papier, ringsum ausgefranst
    SaveVectorState() : TranslateCoordinates(4 * (1 - k), 5 * (1 - k)) : RandomSeed(7)
    MovePathCursor(m, m)
    n = Int(w / 8) : For i = 1 To n - 1 : AddPathLine(m + (w - 2 * m) * i / n, m - 3 + Random(6)) : Next
    n = Int(h / 8) : For i = 0 To n : AddPathLine(w - m - 3 + Random(6), m + (h - 2 * m) * i / n) : Next
    n = Int(w / 8) : For i = 1 To n - 5 : AddPathLine(w - m - (w - 2 * m) * i / n, h - m - 3 + Random(6)) : Next
    AddPathLine(m, h - m - 34)            ; die umgeknickte Ecke
    n = Int(h / 8) : For i = 6 To n - 1 : AddPathLine(m - 3 + Random(6), h - m - (h - 2 * m) * i / n) : Next
    ClosePath()
    If k = 0 : VectorSourceColor(RGBA(0, 0, 0, 110)) : FillPath() : RestoreVectorState() : Continue : EndIf
    VectorSourceColor(RGBA(245, 244, 239, 255)) : FillPath(#PB_Path_Preserve) : ClipPath(#PB_Path_Preserve) : VectorSourceColor(RGBA(150, 144, 130, 120)) : StrokePath(5)
    SkSquares(0, 0, w, h, 19, RGBA(110, 150, 200, 62))
    ; der Kaffeefleck in der Ecke rechts oben
    x = w - 46 : y = 34
    For i = 0 To 5 : r = 118 - i * 5 : SkArcPath(x, y, r, r * 0.92, i * 31, 360) : VectorSourceColor(RGBA(150, 104, 52, 15)) : FillPath() : Next
    SkArcPath(x, y, 117, 107, 20, 366) : VectorSourceColor(RGBA(140, 92, 40, 90)) : StrokePath(2.6)
    For i = 0 To 11 : a = Radian(150 + i * 13) : r = 124 + Random(26) : AddPathCircle(x + Sin(a) * r, y - Cos(a) * r * 0.92, 1 + Random(3)) : VectorSourceColor(RGBA(140, 92, 40, 70)) : FillPath() : Next
    RestoreVectorState()
  Next
  MovePathCursor(m, h - m - 34) : AddPathLine(m + 36, h - m - 1) : AddPathLine(m + 32, h - m - 36) : ClosePath() : VectorSourceColor(RGBA(222, 219, 208, 255)) : FillPath(#PB_Path_Preserve) : VectorSourceColor(RGBA(150, 146, 134, 255)) : StrokePath(1)
  ForEach gShipBox()
    With gShipBox()
      Select Left(\title, 1)
        Case "W"                          ; das gezeichnete Fenster, die Knöpfe darin sind Zierde
          SkBox(\x, \y, \w, \h, ink, 2, 6) : SkBox(\x + 2, \y + 2, \w - 3, \h - 3, RGBA(27, 27, 31, 130), 1.2, 4) : SkLine(\x, \y + 34, \x + \w, \y + 34, ink, 1.8) : SkLine(\x, \y + 37, \x + \w, \y + 36, RGBA(27, 27, 31, 120), 1.1)
          For i = 0 To 2 : SkOval(\x + 24 + i * 30, \y + 18, 9.5, 9.5, ink, 1.6) : Next : SkLine(\x + 19, \y + 18, \x + 29, \y + 18, ink, 1.6) : SkLine(\x + 50, \y + 14, \x + 58, \y + 22, ink, 1.5) : SkLine(\x + 58, \y + 14, \x + 50, \y + 22, ink, 1.5)
          SkBox(\x + \w - 62, \y + 10, 16, 15, ink, 1.6, 2) : SkLine(\x + \w - 30, \y + 10, \x + \w - 15, \y + 26, ink, 1.8) : SkLine(\x + \w - 15, \y + 10, \x + \w - 30, \y + 26, ink, 1.8)
          ShipText(\x + 120, \y + 2, \w - 240, "System Monitor", 19, 0, ink, 1)
        Case "H" : SkLine(\x, \y, \x + \w, \y, ink, 1.8) : SkLine(\x + 3, \y + 3, \x + \w - 2, \y + 2, RGBA(27, 27, 31, 110), 1)
        Case "V" : SkLine(\x, \y, \x, \y + \h, ink, 1.5)
        Case "C" : PageThought(\x, \y, \w, \h, ink)
        Case "T" : ShipText(\x, \y, \w, Mid(\title, 2), 13, 0, ink, 0)
        Case "N"                          ; die Merkliste mit Stern
          SkBox(\x, \y, \w, \h, ink, 1.8, 6) : SkBox(\x + 2, \y + 2, \w - 4, \h - 4, RGBA(27, 27, 31, 110), 1.1, 3) : x = \x + \w - 20 : y = \y + \h - 18
          For i = 0 To 5 : a = Radian(i * 144) : If i : AddPathLine(x + Sin(a) * 10, y - Cos(a) * 10) : Else : MovePathCursor(x, y - 10) : EndIf : Next : VectorSourceColor(ink) : StrokePath(1.4)
        Default : SkBox(\x, \y, \w, \h, ink, 1.7, 5)
      EndSelect
    EndWith
  Next
EndProcedure

Procedure NoteBack(w.d, h.d)
  gHandSeed = 5
  Select th\ship
    Case #Ship_Pencil : PencilBack(w, h)
    Case #Ship_Pen : PenBack(w, h)
    Case #Ship_Page : PageBack(w, h)
    Default : GelBack(w, h)
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Anordnung

Procedure PencilLayout(w, h)
  Protected top = 86, low = h - 34, all = low - top, lw = w * 0.27, mw = w * 0.4, rw, x, y, u, i, s
  BioHead(w, 380) : PlaceControl(gTheme, w - 380, 44, 250, 26) : PlaceControl(gPart(0)\handle, w - 122, 41, 102, 32) : PlaceControl(gStatus, 370, 50, w - 770, 17)
  u = all * 0.36 : ShipBoxAdd(22, top, 160, 0, "T" + Both("CPU load", "CPU-Last")) : ShipPart(#Part_Note, #Note_Speedo, #Live_Dial, 16, top + 14, lw - 10, u - 14)
  y = top + u + 4 : s = all * 0.24 : ShipBoxAdd(22, y, 160, 0, "T" + Tr("Memory")) : ShipPart(#Part_Note, #Note_Bucket, #Live_Dial, 26, y + 18, lw - 24, s - 20)
  y + s + 4 : ShipBoxAdd(18, y, lw - 10, low - y, "") : ShipTabs(24, y + 6, lw - 22, low - y - 12)
  x = 18 + lw + 6 : u = all * 0.68 : ShipBoxAdd(x, top, mw - 8, u, "") : ShipTable(x + 8, top + 8, mw - 24, u - 16)
  y = top + u + 12 : ShipBoxAdd(x + 2, y, 200, 0, "T" + Both("Cores", "Kerne")) : ShipBoxAdd(x + mw * 0.5, y - 3, 200, 30, "N" + Both("click to hide!", "Klick blendet aus!")) : PlaceControl(gCores, x, y + 26, mw - 8, low - y - 26)
  x + mw + 6 : rw = w - 18 - x : s = all * 0.16 : ShipPart(#Part_Note, #Note_Arrows, #Live_Dial, x + 4, top, rw - 8, s)
  y = top + s + 8 : u = (low - y - 16) / 3
  For i = 0 To 2 : ShipBoxAdd(x, y + i * (u + 8), rw, u, "") : ShipChart(i, KitChart(i), x, y + i * (u + 8), rw, u, 3) : Next
  PlaceControl(gBar, 0, h - 25, w * 0.78, 22)
EndProcedure

Procedure PenLayout(w, h)
  Protected top = 58, low = h - 32, all = low - top, m = w / 2, x = 66, lw = m - 30 - x, rx = m + 26, rw = w - 16 - rx, y, u, i, cell
  BioHead(w, 0) : PlaceControl(gTheme, w - 366, 10, 250, 26) : PlaceControl(gPart(0)\handle, w - 110, 7, 96, 32) : PlaceControl(gStatus, rx, 16, w - 380 - rx, 17)
  u = all * 0.18 : cell = lw / 4
  For i = 0 To 3 : ShipBoxAdd(x + i * cell + 8, top + 8, cell - 18, u - 10, "S" + Str(i)) : ShipPart(#Part_Note, #Note_Sticky + i, #Live_Dial, x + i * cell + 12, top + 16, cell - 26, u - 24) : Next
  y = top + u + 8 : u = all * 0.27 : ShipBoxAdd(x, y, lw, 0, "M0" + Both("Who is working hardest?", "Wer arbeitet am meisten?")) : PlaceControl(gCores, x, y + 24, lw, u - 24)
  y + u + 6 : u = (low - y - 10) / 2 : ShipBoxAdd(x, y, lw, u, "") : ShipChart(0, @gCpu, x, y, lw, u, 3)
  y + u + 10 : cell = (lw - 10) / 2 : ShipBoxAdd(x, y, cell, u, "") : ShipChart(1, @gMem, x, y, cell, u, 3) : ShipBoxAdd(x + cell + 10, y, cell, u, "") : ShipChart(2, @gNet, x + cell + 10, y, cell, u, 3)
  u = all * 0.13 : ShipPart(#Part_Note, #Note_Planes, #Live_Move, rx, top - 4, rw, u)
  y = top + u : ShipBoxAdd(rx, y, rw, 0, "M1" + Both("All the programs", "Alle Programme")) : y + 26 : u = all * 0.5 : ShipTable(rx, y, rw, u)
  y + u + 8 : ShipBoxAdd(rx, y, rw, low - y, "") : ShipTabs(rx + 6, y + 6, rw - 12, low - y - 12)
  PlaceControl(gBar, 50, h - 25, w - 60, 22)
EndProcedure

Procedure GelLayout(w, h)
  Protected top = 54, low = h - 32, x0 = 30, aw = w - 44, lw = aw * 0.24, mw = aw * 0.35, rw, x, y, u, all, i, bw, bh, mh, cx
  BioHead(w, 0) : PlaceControl(gStatus, w - 780, 20, 390, 17)
  u = (low - top) * 0.15 : PlaceControl(gCores, x0, top, aw, u) : top + u + 8 : all = low - top
  u = (all - 10) / 2 : ShipBoxAdd(x0, top, lw, u, "") : ShipChart(0, @gCpu, x0, top, lw, u, 3) : ShipBoxAdd(x0, top + u + 10, lw, u, "") : ShipChart(1, @gMem, x0, top + u + 10, lw, u, 3)
  x = x0 + lw + 10 : mh = all * 0.56 : bw = mw * 0.27 : bh = mh * 0.27 : cx = x + mw / 2
  ShipBoxAdd(cx - mw * 0.18, top + mh * 0.2, mw * 0.36, mh * 0.6, "B0") : ShipPart(#Part_Note, #Note_Bubble, #Live_Dial, cx - mw * 0.18, top + mh * 0.2, mw * 0.36, mh * 0.6)
  For i = 1 To 6
    y = top + 2 + Rest(i - 1, 3) * (mh - bh - 6) / 2 : u = x + 2 : If i > 3 : u = x + mw - bw - 2 : EndIf
    ShipBoxAdd(u, y, bw, bh, "B" + Str(i)) : ShipPart(#Part_Note, #Note_Bubble + i, #Live_Dial, u, y, bw, bh)
  Next
  y = top + mh + 6 : ShipBoxAdd(x, y, mw, low - y, "") : ShipTabs(x + 6, y + 6, mw - 12, low - y - 12)
  x + mw + 10 : rw = x0 + aw - x : u = all * 0.66 : ShipBoxAdd(x, top, rw, u, "") : ShipTable(x + 7, top + 8, rw - 14, u - 15)
  y = top + u + 10 : ShipBoxAdd(x, y, rw, low - y, "") : ShipChart(2, @gNet, x, y, rw, low - y, 3)
  PlaceControl(gBar, 16, h - 25, w - 16, 22)
EndProcedure

Procedure PageLayout(w, h)
  Protected top = 22, low = h - 44, all = low - top, x0 = 34, ww = w * 0.58 - x0, x, y, u, i, m, rx, rw, s
  ShipBoxAdd(x0, top, ww, all, "W")
  y = top + 42 : u = (all - 42) * 0.34 : m = ww * 0.25
  For i = 0 To 1 : ShipPart(#Part_Note, #Note_Ring + i, #Live_Dial, x0 + 6 + i * m, y, m - 10, u - 4) : ShipBoxAdd(x0 + (i + 1) * m, y + 6, 0, u - 16, "V") : Next
  ShipPart(#Part_Note, #Note_Disks, #Live_Data, x0 + 2 * m + 8, y, ww - 2 * m - 16, u - 4)
  y + u : ShipBoxAdd(x0, y, ww, 0, "H") : u = (all - 42) * 0.27 : m = ww * 0.68
  ShipBoxAdd(x0 + 14, y + 5, m - 30, 0, "T" + Both("Cores: one coffee each", "Kerne: für jeden einen Kaffee")) : PlaceControl(gCores, x0 + 8, y + 26, m - 18, u - 30)
  ShipBoxAdd(x0 + m, y + 4, 0, u - 8, "V") : ShipPart(#Part_Note, #Note_Guy, #Live_Data, x0 + m + 10, y + 8, ww - m - 18, u - 14)
  y + u : ShipBoxAdd(x0, y, ww, 0, "H") : u = low - y : m = ww * 0.42 : i = (ww - m) / 2
  ShipChart(0, @gCpu, x0, y, m, u, 7) : ShipBoxAdd(x0 + m, y, 0, u, "V") : ShipChart(1, @gMem, x0 + m, y, i, u, 7) : ShipBoxAdd(x0 + m + i, y, 0, u, "V") : ShipChart(2, @gNet, x0 + m + i, y, i, u, 7)
  rx = x0 + ww + 18 : rw = w - 32 - rx
  PlaceControl(gTheme, rx, top, 250, 26) : ShipPart(#Part_Clock, 0, #Live_Data, w - 136, top - 3, 104, 32) : PlaceControl(gStatus, rx + 2, top + 32, rw - 8, 17)
  y = top + 54 : u = all * 0.13 : m = rw * 0.52 : ShipPart(#Part_Note, #Note_Surfer, #Live_Dial, rx, y, m, u)
  ShipBoxAdd(rx + m + 22, y, rw - m - 26, u - 4, "C") : ShipPart(#Part_Note, #Note_Cloud, #Live_Data, rx + m + 38, y + 6, rw - m - 58, u - 16)
  y + u + 8 : u = (low - y) * 0.58 : ShipBoxAdd(rx, y, rw, u, "") : ShipTable(rx + 7, y + 7, rw - 14, u - 14)
  y + u + 10 : u = low - y : s = rw * 0.37 : ShipBoxAdd(rx, y, rw - s - 10, u, "") : ShipTabs(rx + 6, y + 6, rw - s - 22, u - 12)
  ShipBoxAdd(w - 32 - s, y, s, u, "N") : ShipPart(#Part_Note, #Note_Todo, #Live_Data, w - 32 - s + 10, y + 8, s - 18, u - 30)
  PlaceControl(gBar, 30, h - 38, w - 50, 22)
EndProcedure

Procedure NoteLayout(w, h)
  Select th\ship
    Case #Ship_Pencil : PencilLayout(w, h)
    Case #Ship_Pen : PenLayout(w, h)
    Case #Ship_Page : PageLayout(w, h)
    Default : GelLayout(w, h)
  EndSelect
EndProcedure
