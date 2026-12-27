; Die vier Blueprint-Designs, jedes mit eigener Anordnung und eigenem Aussehen:
;   Maschinenzeichnung  weiße Linien auf blauem Papier: Zahnrad, Hydraulikzylinder, je Kern ein Kolben, Schriftfeld unten rechts
;   Bauplan             blaue Tinte auf weißem Papier: Schnitt durch ein Haus, daneben der Grundriss, dessen Zimmer die Bereiche sind
;   Schaltplan          dunkle Platine: ein großer Chip, dessen Anschlüsse die Kerne sind, Leiterbahnen zu allen Bauteilen
;   Datenblatt          weiße Linien auf Dunkelblau: ein bemaßtes Dashboard, links Angaben zum Rechner, rechts Anmerkungen und Signalbahnen
; Teile, Hintergrundbild und Animation kommen aus SysMonPB_Ship.pbi. Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.

Enumeration
  #Blue_Gear
  #Blue_Cylinder
  #Blue_Spindles
  #Blue_Title
  #Blue_Lift
  #Blue_Tank
  #Blue_Pipes
  #Blue_Stores
  #Blue_Chip
  #Blue_Cap
  #Blue_Signals
  #Blue_Caps
  #Blue_Labels
  #Blue_Ring                              ; zwei hintereinander: CPU, Speicher
  #Blue_Ring1
  #Blue_Traffic
  #Blue_Disks
  #Blue_Time
  #Blue_North
  #Blue_Facts
  #Blue_Notes
EndEnumeration

#BlueIce = $FFDC9E                         ; helles Blau auf der Maschinenzeichnung
#BlueInk = $7A2F1C                         ; Tinte im Bauplan

Global gBlueTurn.f, gBlueAt.f

; Spitze einer Maßlinie in Richtung dx, dy
Procedure BlueTip(x.f, y.f, dx.f, dy.f, color.l)
  AUI::PathMove(x, y) : AUI::PathLine(x - dx * 9 - dy * 2.6, y - dy * 9 - dx * 2.6) : AUI::PathLine(x - dx * 9 + dy * 2.6, y - dy * 9 + dx * 2.6) : AUI::PathClose() : AUI::PathFill(color)
EndProcedure

; Strichpunktlinie für eine Achse
Procedure BlueAxis(x1.f, y1.f, x2.f, y2.f, color.l)
  Protected i, n = Int((Abs(x2 - x1) + Abs(y2 - y1)) / 22) + 1, dx.f = (x2 - x1) / n, dy.f = (y2 - y1) / n
  For i = 0 To n - 1
    AUI::PaintLine(x1 + i * dx, y1 + i * dy, x1 + (i + 0.62) * dx, y1 + (i + 0.62) * dy, color, 1) : AUI::PaintLine(x1 + (i + 0.77) * dx, y1 + (i + 0.77) * dy, x1 + (i + 0.85) * dx, y1 + (i + 0.85) * dy, color, 1)
  Next
EndProcedure

Procedure.s MemoryText()
  If *gLast = 0 : ProcedureReturn "" : EndIf
  ProcedureReturn Num((*gLast\memtotal - *gLast\memavail) / #GB, 1) + " / " + Num(*gLast\memtotal / #GB, 1) + " GB"
EndProcedure

; ---------------------------------------------------------------- Maschinenzeichnung

; Zahnrad: Es dreht sich umso schneller, je höher die Last; der bemaßte Winkel zeigt sie genau
Procedure BlueGear(w.f, h.f)
  Protected i, k, n = 16, cx.f = w / 2, cy.f = h / 2, r.f = h * 0.31, a.f, delta.f, v.f = gDialAt(0), ink.l = RGB(255, 255, 255), color.l = LoadColor(gDialAt(0), #BlueIce)
  If r > w * 0.31 : r = w * 0.31 : EndIf
  delta = gAnim - gBlueAt : If delta < 0 Or delta > 0.5 : delta = 0 : EndIf : gBlueAt = gAnim : gBlueTurn + delta * (6 + v * 1.4) : If gBlueTurn > 360 : gBlueTurn - 360 : EndIf
  BlueAxis(cx - r * 1.55, cy, cx + r * 1.55, cy, Fade(ink, 120)) : BlueAxis(cx, cy - r * 1.5, cx, cy + r * 1.5, Fade(ink, 120))
  For i = 0 To n - 1
    For k = 0 To 3
      a = Radian(gBlueTurn + (i + ValF(StringField("0,0.14,0.36,0.5", k + 1, ","))) * 360 / n) : delta = r * 0.86 : If k = 1 Or k = 2 : delta = r : EndIf
      If i + k : AUI::PathLine(cx + Sin(a) * delta, cy - Cos(a) * delta) : Else : AUI::PathMove(cx + Sin(a) * delta, cy - Cos(a) * delta) : EndIf
    Next
  Next
  AUI::PathClose() : AUI::PathFill(Fade(#BlueIce, 40)) : AUI::PathStroke(ink, 1.6)
  AUI::PaintCircle(cx, cy, r * 0.7, Fade(ink, 150), 1) : AUI::PaintCircle(cx, cy, r * 0.26, ink, 1.6) : AUI::PaintCircle(cx, cy, r * 0.17, ink, 1)
  For i = 0 To 4 : a = Radian(gBlueTurn + i * 72) : AUI::PaintCircle(cx + Sin(a) * r * 0.48, cy - Cos(a) * r * 0.48, r * 0.12, ink, 1.2) : Next
  For i = 0 To 10                         ; der Winkelmesser
    a = Radian(i * 27 - 135) : AUI::PaintLine(cx + Sin(a) * r * 1.14, cy - Cos(a) * r * 1.14, cx + Sin(a) * r * (1.2 + 0.04 * Every(i, 5)), cy - Cos(a) * r * (1.2 + 0.04 * Every(i, 5)), Fade(ink, 190), 1)
    If Rest(i, 2) = 0 : Put(cx + Sin(a) * r * 1.4 - 15, cy - Cos(a) * r * 1.4 - 7, 30, 14, Str(i * 10), th\dim, AUI::#Text_Center, 9.5, gFontUi) : EndIf
  Next
  AUI::PathArc(cx, cy, r * 1.17, -135, 270) : AUI::PathStroke(Fade(ink, 110), 1)
  If v > 0.5 : AUI::PathArc(cx, cy, r * 1.17, -135, 2.7 * v) : AUI::PathStroke(color, 4) : EndIf
  a = Radian(2.7 * v - 135) : AUI::PaintLine(cx + Sin(a) * r * 0.3, cy - Cos(a) * r * 0.3, cx + Sin(a) * r * 1.28, cy - Cos(a) * r * 1.28, color, 1.6)
  Put(cx - 60, cy + r * 1.06, 120, r * 0.36, DialText(0), color, AUI::#Text_Center, r * 0.27, gFontSemi)
EndProcedure

; Hydraulikzylinder: So weit der Kolben ausfährt, so viel Speicher ist belegt
Procedure BlueCylinder(w.f, h.f)
  Protected i, v.f = gDialAt(1), bx.f = 6, bw.f = w - 76, by.f = h * 0.46, bh.f = h * 0.34, px.f = bx + 9 + (bw - 34) * v / 100, ink.l = RGB(255, 255, 255), color.l = LoadColor(v, #BlueIce), wall.f = bh * 0.17
  For i = 0 To Int(bw / 9) - 1            ; geschnittene Wände sind schraffiert
    AUI::PathMove(bx + i * 9, by + wall) : AUI::PathLine(bx + i * 9 + wall, by) : AUI::PathMove(bx + i * 9, by + bh) : AUI::PathLine(bx + i * 9 + wall, by + bh - wall)
  Next
  AUI::PathStroke(Fade(ink, 130), 1)
  AUI::PaintBox(bx, by, bw, bh, ink, 0, 1.6) : AUI::PaintBox(bx + 8, by + wall, bw - 16, bh - 2 * wall, Fade(color, 34), 0, 0) : AUI::PaintBox(bx + 8, by + wall, bw - 16, bh - 2 * wall, ink, 0, 1.2)
  AUI::PaintBox(bx + 9, by + wall + 1, px - bx - 9, bh - 2 * wall - 2, Fade(color, 110), 0, 0)
  AUI::PaintBox(px, by + wall + 1, 14, bh - 2 * wall - 2, th\bg, 0, 0) : AUI::PaintBox(px, by + wall, 14, bh - 2 * wall, ink, 0, 1.6) : AUI::PaintLine(px + 5, by + wall, px + 5, by + bh - wall, ink, 1) : AUI::PaintLine(px + 9, by + wall, px + 9, by + bh - wall, ink, 1)
  AUI::PaintBox(px + 14, by + bh * 0.42, w - px - 34, bh * 0.16, th\bg, 0, 0) : AUI::PaintBox(px + 14, by + bh * 0.42, w - px - 34, bh * 0.16, ink, 0, 1.2) : AUI::PaintCircle(w - 13, by + bh / 2, 10, ink, 1.6) : AUI::PaintCircle(w - 13, by + bh / 2, 4, ink, 1)
  BlueAxis(0, by + bh / 2, w, by + bh / 2, Fade(ink, 90))
  AUI::PaintLine(bx + 9, by - 4, bx + 9, h * 0.2, Fade(ink, 150), 1) : AUI::PaintLine(px, by - 4, px, h * 0.2, Fade(ink, 150), 1) : AUI::PaintLine(bx + 9, h * 0.3, px, h * 0.3, color, 1)
  BlueTip(bx + 9, h * 0.3, -1, 0, color) : BlueTip(px, h * 0.3, 1, 0, color)
  Put(bx + 12, h * 0.3 - 20, px - bx - 8 + 60 * Bool(v < 25), 18, DialText(1), color, AUI::#Text_Center * Bool(v >= 25), 15, gFontSemi)
  Put(0, h - 16, w, 15, MemoryText(), th\text, AUI::#Text_Center, 11, gFontUi)
EndProcedure

; zwei Gewindespindeln: empfangen und gesendet
Procedure BlueSpindles(w.f, h.f)
  Protected i, k, row.f = h / 2, n, v.f, y.f, bw.f = w - 26 - 92, ink.l = RGB(255, 255, 255), color.l
  For i = 0 To 1
    y = i * row + row / 2 : v = gDialAt(2 + i) : color = LoadColor(v, #BlueIce)
    Put(0, y - 9, 24, 18, StringField("RX,TX", i + 1, ","), th\text, 0, 11.5, gFontSemi)
    AUI::PaintBox(26, y - row * 0.13, bw, row * 0.26, Fade(ink, 150), 0, 1) : n = Int(bw * v / 100 / 6)
    If n > 0 : For k = 0 To n - 1 : AUI::PathMove(28 + k * 6, y + row * 0.2) : AUI::PathLine(33 + k * 6, y - row * 0.2) : Next : AUI::PathStroke(color, 1.6) : EndIf
    AUI::PaintBox(26 + bw * v / 100 - 1, y - row * 0.3, 9, row * 0.6, th\bg, 0, 0) : AUI::PaintBox(26 + bw * v / 100 - 1, y - row * 0.3, 9, row * 0.6, ink, 0, 1.4)
    PutFit(w - 80, y - 9, 80, 18, DialText(2 + i), th\text, AUI::#Text_Right, 12.5, gFontSemi)
  Next
EndProcedure

; das Schriftfeld: Name und Wert je Feld
Procedure BlueTitle(w.f, h.f)
  Protected i, row.f = h / 4, cell.f = w / 3, name.s, value.s, ink.l = RGB(255, 255, 255)
  If *gLast = 0 : ProcedureReturn : EndIf
  AUI::PaintBox(0, 0, w, h, ink, 0, 1.6)
  For i = 1 To 3 : AUI::PaintLine(0, i * row, w, i * row, ink, 1) : Next : For i = 1 To 2 : AUI::PaintLine(i * cell, row, i * cell, h, ink, 1) : Next
  PutFit(8, 0, w * 0.58, row, Both("SYSTEM MONITOR", "SYSTEMMONITOR"), ink, 0, row * 0.5, gFontSemi) : Put(w * 0.6, 0, w * 0.4 - 8, row, *gLast\clock, #BlueIce, AUI::#Text_Right, row * 0.42, gFontSemi)
  For i = 0 To 8
    Select i
      Case 0 : name = Both("DRAWN BY", "GEZEICHNET") : value = *gLast\computer
      Case 1 : name = Both("MATERIAL", "WERKSTOFF") : value = *gLast\os
      Case 2 : name = Both("CLOCK", "TAKT") : value = Num(*gLast\cpumhz / 1000, 2) + " GHz"
      Case 3 : name = Tr("PROCESSES") : value = Str(*gLast\processes)
      Case 4 : name = "THREADS" : value = Str(*gLast\threads)
      Case 5 : name = "HANDLES" : value = Str(*gLast\handles)
      Case 6 : name = Tr("UPTIME") : value = Uptime(*gLast\uptime)
      Case 7 : name = Tr("COMMITTED") : value = GB(*gLast\commit)
      Default : name = Both("SCALE", "MASSSTAB") : value = "1 : 1"
    EndSelect
    Put(Rest(i, 3) * cell + 6, (Int(i / 3) + 1) * row + 1, cell - 10, 11, name, th\dim, 0, 8.5, gFontUi) : PutFit(Rest(i, 3) * cell + 6, (Int(i / 3) + 1) * row + 11, cell - 10, row - 13, value, ink, 0, 12.5, gFontSemi)
  Next
EndProcedure

; ein Zylinder des Reihenmotors: Der Kolben steht umso höher, je mehr der Kern arbeitet
Procedure BluePiston(x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
  Protected cx.f = x + w / 2, bw.f = w * 0.66, bx.f = x + w * 0.17, top.f = y + 5, base.f = y + h - 26, travel.f = (base - top) * 0.52, ph.f = (base - top) * 0.2, py.f, ink.l = RGB(255, 255, 255)
  If hidden : ink = Fade(ink, 90) : color = ink : EndIf
  py = top + 3 + travel * (1 - v / 100)
  AUI::PaintBox(bx, top, bw, py - top, Fade(color, 60 + v * 1.2), 0, 0)
  AUI::PathMove(bx, base - ph) : AUI::PathLine(bx, top) : AUI::PathLine(bx + bw, top) : AUI::PathLine(bx + bw, base - ph) : AUI::PathStroke(ink, 1.4)
  AUI::PaintLine(cx, py + ph * 0.6, cx, base, ink, 2) : AUI::PaintBox(bx + 1.5, py, bw - 3, ph, th\bg, 0, 0) : AUI::PaintBox(bx + 1.5, py, bw - 3, ph, color, 0, 1.6)
  AUI::PaintLine(bx + 2, py + 4, bx + bw - 2, py + 4, color, 1) : AUI::PaintCircle(cx, py + ph * 0.62, 2, color, 0)
  AUI::PaintCircle(cx, base, bw * 0.24, th\bg, 0) : AUI::PaintCircle(cx, base, bw * 0.24, ink, 1.4) : AUI::PaintCircle(cx, base, 1.6, ink, 0)
  Put(x - 4, y + h - 15, w + 8, 14, name, ink, AUI::#Text_Center, 9.5, gFontUi)
EndProcedure

; ---------------------------------------------------------------- Bauplan

; der Aufzug: Je höher die CPU-Last, desto höher fährt er
Procedure BlueLift(w.f, h.f)
  Protected i, ch.f = h * 0.16, y.f = (h - ch - 2) * (1 - gDialAt(0) / 100) + 1, color.l = LoadColor(gDialAt(0), th\accent), cw.f = w - 34
  AUI::PaintBox(0, 0, cw, h, Fade(th\accent, 16), 0, 0) : AUI::PaintBox(0, 0, cw, h, th\text, 0, 2)
  For i = 0 To 10 : AUI::PaintLine(cw, 1 + (h - 2) * i / 10, cw + 5 + 4 * Every(i, 5), 1 + (h - 2) * i / 10, th\dim, 1) : If Rest(i, 5) = 0 : Put(cw + 10, (h - 14) * i / 10, 26, 14, Str(100 - i * 10), th\dim, 0, 9.5, gFontUi) : EndIf : Next
  AUI::PaintLine(cw * 0.36, 2, cw * 0.36, y, th\text, 1) : AUI::PaintLine(cw * 0.64, 2, cw * 0.64, y, th\text, 1)
  AUI::PaintBox(3, y, cw - 6, ch, RGB(255, 255, 255), 0, 0) : AUI::PaintBox(3, y, cw - 6, ch, Fade(color, 70), 0, 0) : AUI::PaintBox(3, y, cw - 6, ch, color, 0, 2)
  PutFit(3, y, cw - 6, ch, DialText(0), th\text, AUI::#Text_Center, 15, gFontSemi)
EndProcedure

; die Zisterne im Keller: belegter Speicher
Procedure BlueTank(w.f, h.f)
  Protected i, v.f = gDialAt(1), y.f = h - 3 - (h - 6) * v / 100, color.l = LoadColor(v, RGB(60, 120, 220))
  AUI::PaintBox(3, y, w - 6, h - 3 - y, Fade(color, 70), 0, 0)
  For i = 0 To Int((h - 5 - y) / 7) : AUI::PaintLine(6 + Rest(i, 3) * 9, y + 4 + i * 7, w - 8 - Rest(i, 4) * 8, y + 4 + i * 7, Fade(color, 130), 1) : Next
  AUI::PaintLine(3, y, w - 3, y, color, 2) : AUI::PathMove(w * 0.1, y - 2) : AUI::PathLine(w * 0.1 + 10, y - 2) : AUI::PathLine(w * 0.1 + 5, y - 9) : AUI::PathClose()
  AUI::PathMove(w * 0.1, y - 10) : AUI::PathLine(w * 0.1 + 10, y - 10) : AUI::PathLine(w * 0.1 + 5, y - 3) : AUI::PathClose() : AUI::PathFill(color)
  AUI::PaintBox(0, 0, w, h, th\text, 0, 2.5)
  Put(0, h * 0.5 - 17, w, 20, Tr("Memory") + " " + DialText(1), th\text, AUI::#Text_Center, 14, gFontSemi) : Put(0, h * 0.5 + 3, w, 14, MemoryText(), th\text, AUI::#Text_Center, 10.5, gFontUi)
EndProcedure

; zwei Leitungen im Boden, in denen es bei Verkehr strömt
Procedure BluePipes(w.f, h.f)
  Protected i, k, y.f, v.f, x.f, gap.f = 22, tall.f = h * 0.17, color.l
  For i = 0 To 1
    y = h * (0.3 + 0.48 * i) : v = gDialAt(2 + i) : color = RGB(30, 120, 200) : If i : color = RGB(200, 90, 30) : EndIf
    Put(0, y - tall - 15, w, 15, StringField(Tr("Received") + "," + Tr("Sent"), i + 1, ",") + ": " + DialText(2 + i), th\text, 0, 11, gFontSemi)
    AUI::PaintBox(0, y - tall / 2, w * v / 100, tall, Fade(color, 80), 0, 0)
    AUI::PaintLine(0, y - tall / 2, w, y - tall / 2, th\text, 1.6) : AUI::PaintLine(0, y + tall / 2, w, y + tall / 2, th\text, 1.6)
    x = Fraction(gAnim * (0.3 + v / 60)) * gap : If i = 0 : x = gap - x : EndIf
    For k = 0 To Int(w / gap) - 1
      If i : AUI::PathMove(x + k * gap, y - 3.5) : AUI::PathLine(x + k * gap + 5, y) : AUI::PathLine(x + k * gap, y + 3.5) : Else : AUI::PathMove(x + k * gap + 5, y - 3.5) : AUI::PathLine(x + k * gap, y) : AUI::PathLine(x + k * gap + 5, y + 3.5) : EndIf
    Next
    AUI::PathStroke(color, 1.6)
  Next
EndProcedure

; je Laufwerk ein Lagerraum, so voll wie das Laufwerk
Procedure BlueStores(w.f, h.f)
  Protected i, k, n = gDrvCount, row.f, color.l, bw.f = w - 12, bh.f
  If n < 3 : n = 3 : EndIf
  row = h / n
  For i = 0 To gDrvCount - 1
    color = DriveColor(gDrvUsed(i), th\accent) : bh = row * 0.34
    Put(6, i * row + row * 0.12, w - 8, row * 0.3, Both("STORE ", "LAGER ") + gDrvName(i), th\text, 0, 10.5, gFontSemi) : Put(6, i * row + row * 0.12, w - 12, row * 0.3, Str(Round(gDrvUsed(i), #PB_Round_Nearest)) + " %", th\text, AUI::#Text_Right, 10.5, gFontUi)
    AUI::PaintBox(6, i * row + row * 0.52, bw * gDrvUsed(i) / 100, bh, Fade(color, 60), 0, 0)
    For k = 0 To Int(bw * gDrvUsed(i) / 700) : AUI::PathMove(6 + k * 7, i * row + row * 0.52 + bh) : AUI::PathLine(6 + k * 7 + 5, i * row + row * 0.52) : Next : AUI::PathStroke(Fade(color, 170), 1)
    AUI::PaintBox(6, i * row + row * 0.52, bw, bh, th\text, 0, 1.4)
  Next
EndProcedure

; eine Fensterachse der Fassade: Von unten nach oben gehen die Lichter an
Procedure BlueWindows(x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
  Protected k, n = 10, ch.f = (h - 20) / n, lit
  For k = 0 To n - 1
    lit = Bool(hidden = 0 And v >= k * 10 + 3)
    If lit : AUI::PaintBox(x + w * 0.2, y + h - 18 - (k + 1) * ch + 1, w * 0.6, ch - 3, Fade(color, 190), 0, 0) : EndIf
    AUI::PaintBox(x + w * 0.2, y + h - 18 - (k + 1) * ch + 1, w * 0.6, ch - 3, Fade(th\text, 130 + 60 * lit), 0, 1)
  Next
  Put(x - 4, y + h - 15, w + 8, 14, name, th\text, AUI::#Text_Center, 9.5, gFontUi)
EndProcedure

; ---------------------------------------------------------------- Schaltplan

; Aufdruck des Prozessors: Last, Takt und die letzte Minute
Procedure BlueChip(w.f, h.f)
  Protected color.l = LoadColor(gDialAt(0), th\accent)
  If *gLast = 0 : ProcedureReturn : EndIf
  Put(0, 0, w, h * 0.2, "U1  CPU", th\dim, AUI::#Text_Center, h * 0.11, gFontUi) : Put(0, h * 0.17, w, h * 0.38, DialText(0), color, AUI::#Text_Center, h * 0.32, gFontSemi)
  Put(0, h * 0.54, w, h * 0.16, Num(*gLast\cpumhz / 1000, 2) + " GHz   " + Str(*gLast\physcores) + "C / " + Str(*gLast\cores) + "T", th\text, AUI::#Text_Center, h * 0.1, gFontUi)
  Sparkline(@mCpu, 0, w * 0.16, h * 0.74, w * 0.68, h * 0.2, color)
EndProcedure

; ein Anschluss des Chips: Die Bahn leuchtet so weit, wie der Kern arbeitet
Procedure BluePin(i, x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
  Protected up = Bool(y < 1), cx.f = x + w / 2, long.f = h - 34, y1.f, y2.f, lw.f = 7
  If up : y1 = y + h - 2 : y2 = y1 - long : Else : y1 = y + 2 : y2 = y1 + long : EndIf
  If lw > w * 0.4 : lw = w * 0.4 : EndIf
  AUI::PaintLine(cx, y1, cx, y2, Fade(color, 60 - 30 * hidden), lw) : If hidden = 0 And v > 0.5 : AUI::PaintLine(cx, y1, cx, y1 + (y2 - y1) * v / 100, Fade(color, 90), lw + 4) : AUI::PaintLine(cx, y1, cx, y1 + (y2 - y1) * v / 100, color, lw) : EndIf
  AUI::PaintCircle(cx, y2, lw * 0.9, RGB(206, 158, 66), 0) : AUI::PaintCircle(cx, y2, lw * 0.4, th\bg, 0)
  If up : y1 = y2 - 23 : y2 = y : Else : y1 = y2 + 8 : EndIf
  Put(x - 6, y1, w + 12, 14, name, th\text, AUI::#Text_Center, 9.5, gFontUi)
EndProcedure

; ein Kondensator, dessen Ladung der belegte Speicher ist
Procedure BlueCap(w.f, h.f)
  Protected i, v.f = gDialAt(1), color.l = LoadColor(v, th\series[1]), cx.f = w * 0.3, bw.f = w * 0.4, top.f = h * 0.2, tall.f = h * 0.52
  AUI::PaintLine(cx, 0, cx, top, th\text, 1.6) : AUI::PaintLine(cx, top + tall, cx, h, th\text, 1.6) : AUI::PaintLine(cx - 10, h - 1, cx + 10, h - 1, th\text, 2)
  AUI::PaintBox(cx - bw / 2, top, bw, tall, Fade(color, 28), 0, 0) : AUI::PaintBox(cx - bw / 2, top + tall * (1 - v / 100), bw, tall * v / 100, Fade(color, 130), 0, 0)
  AUI::PaintBox(cx - bw / 2 - 5, top - 3, bw + 10, 4, th\text, 0, 0) : AUI::PaintBox(cx - bw / 2 - 5, top + tall, bw + 10, 4, th\text, 0, 0)
  For i = 1 To 9 : AUI::PaintLine(cx - bw / 2 - 5 + 0, top + tall * i / 10, cx - bw / 2 + 4 + 5 * Every(i, 5), top + tall * i / 10, th\dim, 1) : Next
  Put(cx + bw / 2 + 12, top - 4, w * 0.5, 15, "C1  " + Tr("Memory"), th\dim, 0, 10.5, gFontUi) : Put(cx + bw / 2 + 12, top + 12, w * 0.5, 28, DialText(1), color, 0, 22, gFontSemi) : PutFit(cx + bw / 2 + 12, top + 42, w * 0.7 - bw / 2 - 12, 14, MemoryText(), th\text, 0, 10, gFontUi)
EndProcedure

; Rechtecksignal: Je mehr Verkehr, desto dichter die Impulse
Procedure BlueSignals(w.f, h.f)
  Protected i, k, row.f = h / 2, x.f, y.f, v.f, color.l, period.f, high.f, low.f, tw.f = w * 0.3, n
  For i = 0 To 1
    v = gDialAt(2 + i) : color = th\series[2 + i] : Put(0, i * row, tw, row * 0.45, StringField("RX,TX", i + 1, ","), th\dim, 0, 11, gFontSemi) : PutFit(0, i * row + row * 0.42, tw - 6, row * 0.5, DialText(2 + i), color, 0, 13, gFontSemi)
    high = i * row + row * 0.22 : low = i * row + row * 0.78 : period = 46 - v * 0.36 : x = tw - Fraction(gAnim * 0.6) * period : n = Int((w - tw) / period) + 1
    AUI::PaintClip(tw, i * row, w - tw, row) : AUI::PathMove(x, low)
    For k = 0 To n : AUI::PathLine(x + k * period, low) : AUI::PathLine(x + k * period, high) : AUI::PathLine(x + (k + 0.3 + v * 0.002) * period, high) : AUI::PathLine(x + (k + 0.3 + v * 0.002) * period, low) : Next
    AUI::PathStroke(Fade(color, 50), 5) : AUI::PathStroke(color, 1.6) : AUI::PaintClip(0, 0, w, h)
  Next
EndProcedure

; Laufwerke als Elkos nebeneinander
Procedure BlueCaps(w.f, h.f)
  Protected i, cell.f = w / 4, bw.f, x.f, color.l, tall.f = h - 34
  For i = 0 To gDrvCount - 1
    bw = cell * 0.5 : x = i * cell + cell * 0.25 : color = DriveColor(gDrvUsed(i), th\series[4])
    AUI::PaintLine(x + bw * 0.3, tall, x + bw * 0.3, tall + 8, th\text, 1.4) : AUI::PaintLine(x + bw * 0.7, tall, x + bw * 0.7, tall + 8, th\text, 1.4)
    AUI::PaintBox(x, 0, bw, tall, Fade(color, 30), 4, 0) : AUI::PaintBox(x + 2, 2 + (tall - 4) * (1 - gDrvUsed(i) / 100), bw - 4, (tall - 4) * gDrvUsed(i) / 100, Fade(color, 150), 2, 0) : AUI::PaintBox(x, 0, bw, tall, th\text, 4, 1.4)
    Put(i * cell, tall + 8, cell, 13, gDrvName(i), th\text, AUI::#Text_Center, 10.5, gFontSemi) : Put(i * cell, tall + 20, cell, 13, Str(Round(gDrvUsed(i), #PB_Round_Nearest)) + " %", color, AUI::#Text_Center, 10, gFontUi)
  Next
EndProcedure

; vier Widerstände mit Beschriftung: Prozesse, Threads, Handles, Laufzeit
Procedure BlueLabels(w.f, h.f)
  Protected i, k, row.f = h / 4, y.f, name.s, value.s, rx.f = w * 0.3
  If *gLast = 0 : ProcedureReturn : EndIf
  For i = 0 To 3
    y = (i + 0.5) * row : name = Tr(StringField("PROCESSES,THREADS,HANDLES,UPTIME", i + 1, ",")) : value = StringField(Str(*gLast\processes) + "," + Str(*gLast\threads) + "," + Str(*gLast\handles) + "," + Uptime(*gLast\uptime), i + 1, ",")
    AUI::PathMove(0, y) : AUI::PathLine(rx * 0.18, y) : For k = 0 To 5 : AUI::PathLine(rx * (0.24 + k * 0.1), y - 5 + 10 * Rest(k, 2)) : Next : AUI::PathLine(rx * 0.82, y) : AUI::PathLine(rx, y) : AUI::PathStroke(th\accent, 1.4)
    PutFit(rx + 8, y - 13, w - rx - 8, 12, "R" + Str(i + 1) + "  " + name, th\dim, 0, 9, gFontUi) : PutFit(rx + 8, y - 1, w - rx - 8, 15, value, th\text, 0, 12, gFontSemi)
  Next
EndProcedure

; ---------------------------------------------------------------- Datenblatt

Procedure.s StateText(state)
  ProcedureReturn StringField(Both("NORMAL,ELEVATED,CRITICAL", "NORMAL,ERHÖHT,KRITISCH"), state + 1, ",")
EndProcedure

; Ringanzeige für CPU oder Speicher; Kreise und Teilung stehen im Hintergrundbild
Procedure SpecRing(arg, w.f, h.f)
  Protected cx.f = w / 2, cy.f = h / 2, r.f = h / 2 - 3, v.f = gDialAt(arg), color.l = LoadColor(v, RGB(188, 212, 244)), *d.CHARTDATA = @mCpu
  If *gLast = 0 : ProcedureReturn : EndIf
  If r > w / 2 - 3 : r = w / 2 - 3 : EndIf
  If v > 0.3 : AUI::PathArc(cx, cy, r * 0.885, 0, 3.6 * v) : AUI::PathStroke(color, r * 0.13) : EndIf
  If arg
    *d = @mMem : PutFit(cx - r * 0.62, cy - r * 0.46, r * 1.24, r * 0.42, Num((*gLast\memtotal - *gLast\memavail) / #GB, 1) + " GB", th\text, AUI::#Text_Center, r * 0.32, gFontSemi)
    Put(cx - r * 0.6, cy - r * 0.08, r * 1.2, r * 0.24, "/ " + Num(*gLast\memtotal / #GB, 1) + " GB", th\text, AUI::#Text_Center, r * 0.17, gFontUi)
  Else : PutFit(cx - r * 0.62, cy - r * 0.42, r * 1.24, r * 0.5, DialText(0), LoadColor(v, th\text), AUI::#Text_Center, r * 0.42, gFontSemi) : EndIf
  Put(cx - r * 0.6, cy + r * 0.14, r * 1.2, r * 0.22, Both("USAGE", "AUSLASTUNG"), th\dim, AUI::#Text_Center, r * 0.13, gFontUi)
  Sparkline(*d, 0, cx - r * 0.4, cy + r * 0.4, r * 0.8, r * 0.17, th\text)
EndProcedure

; oben zwei Balken, unten die letzte Minute: empfangen nach oben, gesendet nach unten
Procedure SpecTraffic(w.f, h.f)
  Protected i, k, n = Int(w / 3), y.f, row.f = h * 0.26, v.d, top.d, mid.f = h * 0.8, tall.f = h * 0.15, bh.f = row - 24
  If bh > 24 : bh = 24 : EndIf
  For i = 0 To 1
    y = i * row : Put(0, y, w, 14, StringField(Both("DOWNLOAD,UPLOAD", "EMPFANGEN,GESENDET"), i + 1, ","), th\text, 0, 10.5, gFontUi)
    AUI::PaintBox(0, y + 17, w - 82, bh, Fade(RGB(188, 212, 244), 235), 0, 1) : If gDialAt(2 + i) > 0.5 : AUI::PaintBox(2, y + 19, (w - 86) * gDialAt(2 + i) / 100, bh - 4, LoadColor(gDialAt(2 + i), RGB(188, 212, 244)), 0, 0) : EndIf
    PutFit(w - 78, y + 17, 78, bh, DialText(2 + i), th\text, AUI::#Text_Right, 13, gFontSemi)
    For k = 0 To mNet\count - 1 : v = mNet\s(i)\v(k) : If IsNaN(v) = 0 And v > top : top = v : EndIf : Next
  Next
  AUI::PaintLine(0, h * 0.54, w, h * 0.54, Fade(th\text, 90), 1)
  Put(0, h * 0.55, w * 0.5, 14, Both("TRAFFIC", "VERKEHR"), th\text, 0, 10, gFontUi) : Put(w * 0.4, h * 0.55, w * 0.6, 14, Both("LAST MINUTE", "LETZTE MINUTE"), th\dim, AUI::#Text_Right, 10, gFontUi)
  AUI::PaintLine(0, mid, w, mid, Fade(th\text, 150), 1)
  If top <= 0 Or mNet\count < 2 : ProcedureReturn : EndIf
  For i = 0 To n
    k = Int(i * (mNet\count - 1) / n)
    v = mNet\s(0)\v(k) : If IsNaN(v) = 0 : AUI::PathMove(i * 3 + 0.5, mid) : AUI::PathLine(i * 3 + 0.5, mid - tall * v / top - 0.6) : EndIf
    v = mNet\s(1)\v(k) : If IsNaN(v) = 0 : AUI::PathMove(i * 3 + 0.5, mid) : AUI::PathLine(i * 3 + 0.5, mid + tall * v / top + 0.6) : EndIf
  Next
  AUI::PathStroke(th\text, 1.4)
EndProcedure

Procedure SpecDisks(w.f, h.f)
  Protected i, n = gDrvCount, row.f, y.f, bh.f, color.l
  If n < 3 : n = 3 : EndIf
  row = h / n : bh = row * 0.36 : If bh > 22 : bh = 22 : EndIf
  For i = 0 To gDrvCount - 1
    y = i * row + (row - bh - 17) / 2 : color = DriveColor(gDrvUsed(i), RGB(188, 212, 244))
    PutFit(0, y, w, 14, gDrvName(i) + "\  " + gDrvFree(i) + UCase(Tr(" free")), th\text, 0, 10.5, gFontUi)
    AUI::PaintBox(0, y + 17, w - 48, bh, th\text, 0, 1) : AUI::PaintBox(2, y + 19, (w - 52) * gDrvUsed(i) / 100, bh - 4, color, 0, 0)
    Put(w - 46, y + 17, 46, bh, Str(Round(gDrvUsed(i), #PB_Round_Nearest)) + " %", th\text, AUI::#Text_Right, 12.5, gFontSemi)
  Next
EndProcedure

; Zeiger einer Uhr, minutes seit Mitternacht
Procedure SpecHands(x.f, y.f, r.f, color.l, width.f)
  Protected minutes = Hour(Date()) * 60 + Minute(Date()), a.f = Radian(minutes * 0.5), b.f = Radian(Rest(minutes, 60) * 6)
  AUI::PathMove(x + Sin(a) * r * 0.55, y - Cos(a) * r * 0.55) : AUI::PathLine(x, y) : AUI::PathLine(x + Sin(b) * r * 0.85, y - Cos(b) * r * 0.85) : AUI::PathStroke(color, width)
EndProcedure

Procedure SpecTime(w.f, h.f)
  If *gLast = 0 : ProcedureReturn : EndIf
  AUI::PaintCircle(h * 0.5, h * 0.5, h * 0.38, th\text, 1.6) : SpecHands(h * 0.5, h * 0.5, h * 0.36, th\text, 1.6)
  Put(h + 4, 0, w - h - 4, h * 0.5, *gLast\clock, th\text, 0, h * 0.37, gFontSemi) : Put(h + 4, h * 0.48, w - h - 4, h * 0.48, FormatDate("%yyyy-%mm-%dd", Date()), th\text, 0, h * 0.32, gFontUi)
EndProcedure

; Kompass und Fadenkreuz, zugleich eine Uhr
Procedure SpecNorth(w.f, h.f)
  Protected r.f = (h - 58) / 2, cx.f = w / 2, cy.f, a.f = Radian(Second(Date()) * 6), ink.l = th\text
  If *gLast = 0 : ProcedureReturn : EndIf
  cy = 20 + r : Put(cx - 20, 0, 40, 15, "N", ink, AUI::#Text_Center, 12, gFontSemi)
  AUI::PaintCircle(cx, cy, r, ink, 1.4) : AUI::PaintCircle(cx, cy, r * 0.8, Fade(ink, 150), 1)
  AUI::PaintLine(cx - r * 1.25, cy, cx + r * 1.25, cy, Fade(ink, 170), 1) : AUI::PaintLine(cx, cy - r - 4, cx, cy + r * 1.1, Fade(ink, 170), 1)
  SpecHands(cx, cy, r * 0.9, ink, 2.6) : AUI::PaintLine(cx, cy, cx + Sin(a) * r * 0.95, cy - Cos(a) * r * 0.95, th\series[1], 1.2) : AUI::PaintCircle(cx, cy, 2.6, ink, 0)
  Put(0, h - 31, w, 15, Tr("UPTIME"), th\dim, AUI::#Text_Center, 10, gFontUi) : Put(0, h - 18, w, 18, Uptime(*gLast\uptime), ink, AUI::#Text_Center, 13, gFontSemi)
EndProcedure

; Die Spalte links: vier Kästchen, Zeile 0 bis 13, Zeile 0, 3, 6 und 10 sind Überschriften. Ausgabe: oberer Rand einer Zeile
#SpecRows = 18.6
Procedure.f SpecTop(line, h.f)
  ProcedureReturn (line + 0.4 + 1.2 * (Bool(line >= 3) + Bool(line >= 6) + Bool(line >= 10))) * h / #SpecRows
EndProcedure

Procedure SpecLine(y.f, h.f)
  Protected i
  For i = 0 To 13 : If y >= SpecTop(i, h) And y < SpecTop(i, h) + h / #SpecRows : ProcedureReturn i : EndIf : Next
  ProcedureReturn -1
EndProcedure

Procedure SpecFacts(w.f, h.f)
  Protected i, text.s, size.f = h / #SpecRows * 0.62
  If *gLast = 0 : ProcedureReturn : EndIf
  If size > 14.5 : size = 14.5 : EndIf
  For i = 0 To 13
    Select i
      Case 0 : text = "COMPUTER"
      Case 1 : text = *gLast\computer
      Case 2 : text = *gLast\os
      Case 3 : text = Both("PROCESSOR", "PROZESSOR")
      Case 4 : text = Str(*gLast\physcores) + "C / " + Str(*gLast\cores) + "T"
      Case 5 : text = Num(*gLast\cpumhz / 1000, 2) + " GHz"
      Case 6 : text = Tr("PROCESSES")
      Case 7 : text = Str(*gLast\processes)
      Case 8 : text = Str(*gLast\threads) + " THREADS"
      Case 9 : text = Str(*gLast\handles) + " HANDLES"
      Case 10 : text = UCase(Tr("Memory"))
      Case 11 : text = GB(*gLast\memtotal - *gLast\memavail) + Both(" USED", " BELEGT")
      Case 12 : text = GB(*gLast\memavail) + UCase(Tr(" free"))
      Default : text = GB(*gLast\commit) + Both(" COMMITTED", " ZUGESICHERT")
    EndSelect
    If i = 0 Or i = 3 Or i = 6 Or i = 10 : PutFit(8, SpecTop(i, h), w - 12, h / #SpecRows, text, th\text, 0, size, gFontSemi) : Else : PutFit(8, SpecTop(i, h), w - 12, h / #SpecRows, text, RGB(206, 224, 248), 0, size, gFontUi) : EndIf
  Next
EndProcedure

; Anmerkungen: der Zustand von Prozessor, Speicher, Laufwerken und Netzwerk
Procedure SpecNotes(w.f, h.f)
  Protected i, state, row.f = (h - 20) / 4, color.l
  Put(0, 0, w, 16, Both("NOTES:", "ANMERKUNGEN:"), th\text, 0, 11.5, gFontSemi)
  For i = 0 To 3
    state = ShipState(Val(StringField("0,3,1,2", i + 1, ","))) : color = th\text : If state = 1 : color = RGB(255, 204, 60) : ElseIf state = 2 : color = th\red : EndIf
    PutFit(0, 20 + i * row, w, row, Str(i + 1) + ". " + StringField(Both("CPU,MEMORY,DRIVES,NETWORK", "CPU,SPEICHER,LAUFWERKE,NETZWERK"), i + 1, ",") + ": " + StateText(state), color, 0, 10.5, gFontUi)
  Next
EndProcedure

; eine Signalbahn mit Knick und zwei Lötaugen; sie leuchtet so weit, wie der Kern arbeitet
Procedure SpecTrace(i, x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
  Protected pass, x1.f = x + 34, x2.f = x + w - 8, cy.f = y + h / 2, d.f = h * 0.22, knee.f = x1 + (x2 - x1) * (0.25 + 0.12 * Rest(i, 4)), pale.l = th\text, size.f = h * 0.7
  If d > 5 : d = 5 : EndIf : If Rest(i, 2) : d = -d : EndIf : If size > 10.5 : size = 10.5 : EndIf
  If hidden : pale = Fade(pale, 80) : EndIf
  Put(x, y, 28, h, name, pale, AUI::#Text_Right, size, gFontUi)
  For pass = 0 To 1
    If pass : If hidden Or v < 0.5 : Break : EndIf : AUI::PaintClip(x1, y, (x2 - x1) * v / 100, h) : EndIf
    AUI::PathMove(x1, cy - d) : AUI::PathLine(knee, cy - d) : AUI::PathLine(knee + 2 * Abs(d), cy + d) : AUI::PathLine(x2, cy + d)
    If pass : AUI::PathStroke(color, 3.4) : AUI::PaintClip(0, 0, AUI::CustomWidth(gCores), AUI::CustomHeight(gCores)) : Else : AUI::PathStroke(Fade(th\text, 90 - 50 * hidden), 1.3) : EndIf
  Next
  AUI::PaintCircle(x1, cy - d, 2.6, pale, 1.2) : AUI::PaintCircle(x2, cy + d, 2.6, pale, 1.2)
EndProcedure

Procedure BluePart(arg, w.f, h.f)
  Select arg
    Case #Blue_Gear : BlueGear(w, h)
    Case #Blue_Cylinder : BlueCylinder(w, h)
    Case #Blue_Spindles : BlueSpindles(w, h)
    Case #Blue_Title : BlueTitle(w, h)
    Case #Blue_Lift : BlueLift(w, h)
    Case #Blue_Tank : BlueTank(w, h)
    Case #Blue_Pipes : BluePipes(w, h)
    Case #Blue_Stores : BlueStores(w, h)
    Case #Blue_Chip : BlueChip(w, h)
    Case #Blue_Cap : BlueCap(w, h)
    Case #Blue_Signals : BlueSignals(w, h)
    Case #Blue_Caps : BlueCaps(w, h)
    Case #Blue_Labels : BlueLabels(w, h)
    Case #Blue_Ring, #Blue_Ring1 : SpecRing(arg - #Blue_Ring, w, h)
    Case #Blue_Traffic : SpecTraffic(w, h)
    Case #Blue_Disks : SpecDisks(w, h)
    Case #Blue_Time : SpecTime(w, h)
    Case #Blue_North : SpecNorth(w, h)
    Case #Blue_Facts : SpecFacts(w, h)
    Case #Blue_Notes : SpecNotes(w, h)
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Hintergrund

Procedure BlueLine(x1.d, y1.d, x2.d, y2.d, color, width.d)
  MovePathCursor(x1, y1) : AddPathLine(x2, y2) : VectorSourceColor(color) : StrokePath(width)
EndProcedure

Procedure BlueRect(x.d, y.d, w.d, h.d, color, width.d)
  AddPathBox(x, y, w, h) : VectorSourceColor(color) : StrokePath(width)
EndProcedure

Procedure MachineBack(w.d, h.d)
  Protected i, x.d, y.d, ink = RGBA(255, 255, 255, 255)
  VGrad(0, 0, w, h, RGBA(20, 84, 168, 255), RGBA(12, 64, 138, 255))
  SkSquares(0, 0, w, h, 12, RGBA(255, 255, 255, 14)) : SkSquares(0, 0, w, h, 60, RGBA(255, 255, 255, 34))
  BlueRect(7, 7, w - 14, h - 14, RGBA(255, 255, 255, 160), 1) : BlueRect(27, 27, w - 54, h - 54, ink, 2)
  For i = 0 To 7                          ; die Felder am Rand: Ziffern oben, Buchstaben an den Seiten
    x = 27 + (w - 54) * i / 8 : If i : BlueLine(x, 7, x, 27, RGBA(255, 255, 255, 160), 1) : EndIf : ShipText(x, 10, (w - 54) / 8, Str(i + 1), 12, 0, ink, 1)
    If i > 5 : Continue : EndIf
    y = 27 + (h - 54) * i / 6 : If i : BlueLine(7, y, 27, y, RGBA(255, 255, 255, 160), 1) : BlueLine(w - 27, y, w - 7, y, RGBA(255, 255, 255, 160), 1) : EndIf
    ShipText(7, y + (h - 54) / 12 - 7, 20, Chr('A' + i), 12, 0, ink, 1) : ShipText(w - 27, y + (h - 54) / 12 - 7, 20, Chr('A' + i), 12, 0, ink, 1)
  Next
  ForEach gShipBox()
    With gShipBox()
      BlueRect(\x, \y, \w, \h, RGBA(255, 255, 255, 120), 1)
      If \title
        i = 0 : If Mid(\title, 2, 1) = "|" : i = 1 : AddPathCircle(\x + 15, \y + 14, 9.5) : VectorSourceColor(ink) : StrokePath(1.2) : ShipText(\x + 5, \y + 7, 20, Left(\title, 1), 12, 1, ink, 1) : EndIf
        ShipText(\x + 8 + i * 23, \y + 6, \w - 40, Mid(\title, 1 + 2 * i), 13, 1, ink, 0)
      EndIf
    EndWith
  Next
EndProcedure

; Tür in einer Mauer: Öffnung und Türbogen; side = 1, wenn die Mauer senkrecht steht
Procedure BlueDoor(x.d, y.d, side, size.d)
  If side
    ShipFill(x - 5, y, 10, size, RGBA(250, 252, 255, 255)) : BlueLine(x, y, x + size, y, RGBA(28, 47, 122, 200), 1.4) : AddPathCircle(x, y, size, 0, 90) : VectorSourceColor(RGBA(28, 47, 122, 110)) : StrokePath(1)
  Else
    ShipFill(x, y - 5, size, 10, RGBA(250, 252, 255, 255)) : BlueLine(x, y, x, y - size, RGBA(28, 47, 122, 200), 1.4) : AddPathCircle(x, y, size, 270, 360) : VectorSourceColor(RGBA(28, 47, 122, 110)) : StrokePath(1)
  EndIf
EndProcedure

Procedure BlueTree(x.d, y.d, r.d)
  Protected i, a.d
  BlueLine(x, y, x, y - r * 1.6, RGBA(28, 47, 122, 255), 2)
  For i = 0 To 30 : a = i * 2.4 : AddPathCircle(x + Cos(a) * r * 0.62 * Sqr(i / 30.0), y - r * 2.1 + Sin(a) * r * 0.62 * Sqr(i / 30.0), r * 0.4, i * 40, i * 40 + 150) : VectorSourceColor(RGBA(28, 47, 122, 140)) : StrokePath(1) : Next
EndProcedure

; Schnitt durch das Haus. Aufzug, Zisterne, Leitungen und Lager sind Controls darüber, siehe HouseLayout()
Procedure BlueHouse(x.d, y.d, w.d, h.d)
  Protected i, ink = RGBA(28, 47, 122, 255), light = RGBA(28, 47, 122, 120), l.d = x + w * 0.08, r.d = x + w * 0.76, eaves.d = y + h * 0.24, ground.d = y + h * 0.72, bottom.d = y + h * 0.97, fy.d, f.d = h * 0.16
  For i = 0 To Int(w / 9) : BlueLine(x + i * 9, ground + 9, x + i * 9 + 9, ground, light, 1) : Next : BlueLine(x, ground, x + w, ground, ink, 2.5)
  MovePathCursor(l - w * 0.05, eaves) : AddPathLine((l + r) / 2, y + h * 0.05) : AddPathLine(r + w * 0.05, eaves) : ClosePath() : VectorSourceColor(RGBA(43, 70, 168, 26)) : FillPath(#PB_Path_Preserve) : VectorSourceColor(ink) : StrokePath(2.5)
  For i = 1 To 9 : f = (r - l) * i / 10 : BlueLine(l + f, eaves, l + f, eaves - h * 0.17 * (1 - Abs(i - 5) / 5.4), light, 1) : Next : f = h * 0.16
  ShipFill(r - w * 0.14, y + h * 0.03, w * 0.05, h * 0.12, RGBA(250, 252, 255, 255)) : BlueRect(r - w * 0.14, y + h * 0.03, w * 0.05, h * 0.12, ink, 2)
  BlueRect(l, eaves, r - l, ground - eaves, ink, 4) : BlueRect(l, ground, r - l, bottom - ground, ink, 4)
  For i = 1 To 2 : ShipFill(l, eaves + i * f - 3, r - l, 6, RGBA(200, 210, 240, 255)) : BlueLine(l, eaves + i * f - 3, r, eaves + i * f - 3, ink, 1.4) : BlueLine(l, eaves + i * f + 3, r, eaves + i * f + 3, ink, 1.4) : Next
  BlueLine(x + w * 0.42, eaves, x + w * 0.42, ground, ink, 3)
  For i = 0 To 2                          ; rechts vom Aufzug: Fenster, unten die Haustür
    fy = eaves + i * f : If i < 2 : BlueRect(r - w * 0.055, fy + f * 0.24, w * 0.035, f * 0.42, light, 1.2) : Else : BlueRect(r - w * 0.058, fy + f * 0.3, w * 0.042, f * 0.7, ink, 1.6) : AddPathCircle(r - w * 0.05, fy + f * 0.66, 1.6) : VectorSourceColor(ink) : FillPath() : EndIf
  Next
  BlueTree(x + w * 0.89, ground, w * 0.055)
  AddPathCircle(x + w * 0.83, ground - h * 0.052, h * 0.008) : VectorSourceColor(ink) : FillPath() : BlueLine(x + w * 0.83, ground - h * 0.044, x + w * 0.83, ground - h * 0.02, ink, 2) : BlueLine(x + w * 0.83, ground - h * 0.02, x + w * 0.82, ground, ink, 1.6) : BlueLine(x + w * 0.83, ground - h * 0.02, x + w * 0.84, ground, ink, 1.6)
  BlueLine(x + w * 0.02, eaves, x + w * 0.02, ground, ink, 1) : For i = 0 To 3 : BlueLine(x + w * 0.02 - 5, eaves + i * f + 5, x + w * 0.02 + 5, eaves + i * f - 5, ink, 1.6) : Next      ; die Maßkette
EndProcedure

Procedure HouseBack(w.d, h.d)
  Protected ink = RGBA(28, 47, 122, 255), i, x.d
  ShipFill(0, 0, w, h, RGBA(250, 252, 255, 255)) : SkSquares(0, 0, w, h, 16, RGBA(43, 70, 168, 16))
  BlueLine(16, 48, w - 16, 48, ink, 2) : ShipText(18, 13, 460, Both("PROJECT: SYSTEM MONITOR", "BAUVORHABEN: SYSTEMMONITOR"), 21, 1, ink, 0)
  ForEach gShipBox()
    With gShipBox()
      Select Left(\title, 1)
        Case "H" : BlueHouse(\x, \y, \w, \h)
        Case "F"                          ; die Fassade
          BlueRect(\x + 4, \y + 2, \w - 8, \h - 22, ink, 2.5) : BlueLine(\x - 4, \y + \h - 19, \x + \w + 4, \y + \h - 19, ink, 2.5) : ShipFill(\x, \y - 4, \w, 6, ink)
        Case "R"                          ; ein Zimmer: dicke Mauern, dazu der Name
          AddPathBox(\x, \y, \w, \h) : VectorSourceColor(ink) : StrokePath(7) : AddPathBox(\x, \y, \w, \h) : VectorSourceColor(RGBA(170, 186, 230, 255)) : StrokePath(4) : ShipText(\x + 12, \y + 8, \w - 60, Mid(\title, 2), 11, 1, RGBA(43, 70, 168, 255), 0)
        Case "V" : BlueDoor(\x, \y, 1, \w)
        Case "D" : BlueDoor(\x, \y, 0, \w)
        Default : ShipText(\x, \y, \w, Mid(\title, 2), 12, 1, ink, 0) : BlueLine(\x, \y + 17, \x + \w, \y + 17, RGBA(28, 47, 122, 120), 1)
      EndSelect
    EndWith
  Next
  x = w * 0.62                            ; Maßstabsleiste und Nordpfeil
  For i = 0 To 4 : AddPathBox(x + i * 14, 28, 14, 5) : VectorSourceColor(ink) : If Rest(i, 2) : FillPath() : Else : StrokePath(1) : EndIf : Next
  ShipText(x - 2, 14, 90, "0     5 m", 10, 0, ink, 0) : AddPathCircle(x + 94, 24, 14) : VectorSourceColor(ink) : StrokePath(1.2) : MovePathCursor(x + 94, 8) : AddPathLine(x + 99, 30) : AddPathLine(x + 94, 26) : AddPathLine(x + 89, 30) : ClosePath() : VectorSourceColor(ink) : FillPath()
EndProcedure

; Leiterbahn mit Ecken unter 45 Grad und Lötaugen an den Enden
Procedure BlueTrace(x1.d, y1.d, x2.d, y2.d, color)
  Protected d.d = Abs(y2 - y1) / 2, s.d = Sign(x2 - x1)
  If d > Abs(x2 - x1) / 2 : d = Abs(x2 - x1) / 2 : EndIf
  MovePathCursor(x1, y1) : AddPathLine((x1 + x2) / 2 - s * d / 2, y1) : AddPathLine((x1 + x2) / 2 + s * d / 2, y1 + Sign(y2 - y1) * d) : AddPathLine((x1 + x2) / 2 + s * d / 2, y2) : AddPathLine(x2, y2)
  VectorSourceColor(color) : StrokePath(2.2, #PB_Path_RoundCorner)
  Disc(x1, y1, 4.6, RGBA(206, 158, 66, 255)) : Disc(x1, y1, 1.9, RGBA(7, 26, 36, 255)) : Disc(x2, y2, 4.6, RGBA(206, 158, 66, 255)) : Disc(x2, y2, 1.9, RGBA(7, 26, 36, 255))
EndProcedure

Procedure CircuitBack(w.d, h.d)
  Protected i, k, y.d, copper = RGBA(38, 120, 116, 255)
  VGrad(0, 0, w, h, RGBA(8, 32, 43, 255), RGBA(5, 22, 32, 255))
  For i = 0 To Int(h / 20) : For k = 0 To Int(w / 20) : AddPathBox(k * 20 + 9.5, i * 20 + 9.5, 1, 1) : Next : VectorSourceColor(RGBA(120, 220, 210, 46)) : FillPath() : Next
  ForEach gShipBox()                      ; zuerst die Bahnen, sie laufen unter den Bauteilen durch
    With gShipBox()
      If Left(\title, 1) = "U" : Continue : EndIf
      For i = 0 To 3
        y = \y + 40 + i * 13
        If \x < w * 0.1 : BlueTrace(\x + \w, y, \x + \w + 25, y + 46, copper) : ElseIf \x + \w > w * 0.9 : BlueTrace(\x, y, \x - 25, y + 46, copper) : EndIf
      Next
    EndWith
  Next
  ForEach gShipBox()
    With gShipBox()
      If Left(\title, 1) = "U"            ; das Gehäuse des Chips mit Kerbe und Punkt
        RoundGrad(\x, \y, \w, \h, 5, RGBA(28, 34, 40, 255), RGBA(16, 20, 25, 255)) : RoundLine(\x, \y, \w, \h, 5, RGBA(214, 244, 238, 255), 1.8)
        AddPathCircle(\x, \y + \h / 2, 9, -90, 90) : VectorSourceColor(RGBA(6, 24, 34, 255)) : FillPath(#PB_Path_Preserve) : VectorSourceColor(RGBA(214, 244, 238, 255)) : StrokePath(1.6) : Disc(\x + 15, \y + \h - 14, 4, RGBA(214, 244, 238, 200))
        Continue
      EndIf
      RoundGrad(\x, \y, \w, \h, 4, RGBA(9, 34, 45, 246), RGBA(7, 28, 38, 246)) : RoundLine(\x + 0.5, \y + 0.5, \w - 1, \h - 1, 4, RGBA(60, 160, 154, 255), 1.2)
      If \title : ShipText(\x + 10, \y + 5, \w - 20, \title, 11.5, 1, RGBA(255, 196, 84, 255), 0) : EndIf
    EndWith
  Next
  ShipFill(0, 0, w, 50, RGBA(5, 20, 29, 255)) : ShipFill(0, 50, w, 1.6, RGBA(47, 208, 176, 255)) : ShipText(18, 14, 420, Both("SCHEMATIC  SM-1  REV B", "SCHALTPLAN  SM-1  REV B"), 21, 1, RGBA(47, 208, 176, 255), 0)
  ShipFill(0, h - 26, w, 26, RGBA(5, 20, 29, 255))
EndProcedure

; ein Fadenkreuz
Procedure SpecCross(x.d, y.d, r.d)
  Protected ink = RGBA(255, 255, 255, 220)
  AddPathCircle(x, y, r * 0.6) : VectorSourceColor(ink) : StrokePath(1.3) : BlueLine(x - r, y, x + r, y, ink, 1.2) : BlueLine(x, y - r, x, y + r, ink, 1.2)
EndProcedure

; Maßlinie mit Pfeilen und der Zahl in der Mitte, side = 1 senkrecht
Procedure SpecDim(x.d, y.d, long.d, side, text.s)
  Protected ink = RGBA(255, 255, 255, 235), i, e.d, s.d
  SaveVectorState() : TranslateCoordinates(x, y) : If side : RotateCoordinates(0, 0, 90) : EndIf
  BlueLine(0, -7, 0, 9, ink, 1) : BlueLine(long, -7, long, 9, ink, 1) : BlueLine(0, 0, long / 2 - 26, 0, ink, 1.2) : BlueLine(long / 2 + 26, 0, long, 0, ink, 1.2)
  For i = 0 To 1 : e = i * long : s = 1 - 2 * i : MovePathCursor(e, 0) : AddPathLine(e + s * 11, -3.4) : AddPathLine(e + s * 11, 3.4) : ClosePath() : VectorSourceColor(ink) : FillPath() : Next
  If side : RotateCoordinates(long / 2, 0, 180) : EndIf
  ShipText(long / 2 - 26, -9, 52, text, 15, 0, ink, 1) : RestoreVectorState()
EndProcedure

; Sinnbild: 0 Prozessor, 1 Speicher, 2 Netzwerk, 3 Laufwerk; x, y = Mitte
Procedure SpecIcon(kind, x.d, y.d, s.d)
  Protected i, ink = RGBA(255, 255, 255, 255)
  Select kind
    Case 0
      BlueRect(x - s * 0.62, y - s * 0.62, s * 1.24, s * 1.24, ink, 1.5) : BlueRect(x - s * 0.32, y - s * 0.32, s * 0.64, s * 0.64, ink, 1.3)
      For i = -2 To 2 : BlueLine(x + i * s * 0.24, y - s, x + i * s * 0.24, y - s * 0.62, ink, 1.2) : BlueLine(x + i * s * 0.24, y + s * 0.62, x + i * s * 0.24, y + s, ink, 1.2) : BlueLine(x - s, y + i * s * 0.24, x - s * 0.62, y + i * s * 0.24, ink, 1.2) : BlueLine(x + s * 0.62, y + i * s * 0.24, x + s, y + i * s * 0.24, ink, 1.2) : Next
    Case 1
      BlueRect(x - s * 1.4, y - s * 0.6, s * 2.8, s * 1.1, ink, 1.4) : For i = 0 To 3 : BlueRect(x - s * 1.2 + i * s * 0.64, y - s * 0.36, s * 0.46, s * 0.56, ink, 1.1) : Next : For i = 0 To 9 : BlueLine(x - s * 1.2 + i * s * 0.266, y + s * 0.5, x - s * 1.2 + i * s * 0.266, y + s * 0.8, ink, 1) : Next
    Case 2
      BlueLine(x, y - s * 0.5, x, y + s * 0.1, ink, 1.4) : BlueLine(x, y + s * 0.1, x - s * 0.7, y + s * 0.6, ink, 1.4) : BlueLine(x, y + s * 0.1, x + s * 0.7, y + s * 0.6, ink, 1.4)
      AddPathCircle(x, y - s * 0.72, s * 0.26) : AddPathCircle(x - s * 0.84, y + s * 0.72, s * 0.26) : AddPathCircle(x + s * 0.84, y + s * 0.72, s * 0.26) : VectorSourceColor(ink) : StrokePath(1.4) : Disc(x, y + s * 0.1, s * 0.16, ink)
    Default
      MovePathCursor(x - s, y + s * 0.2) : AddPathLine(x - s * 0.7, y - s * 0.8) : AddPathLine(x + s * 0.7, y - s * 0.8) : AddPathLine(x + s, y + s * 0.2) : AddPathLine(x + s, y + s * 0.8) : AddPathLine(x - s, y + s * 0.8) : ClosePath() : VectorSourceColor(ink) : StrokePath(1.4)
      BlueLine(x - s, y + s * 0.2, x + s, y + s * 0.2, ink, 1.2) : Disc(x + s * 0.6, y + s * 0.5, s * 0.12, ink) : Disc(x + s * 0.25, y + s * 0.5, s * 0.12, ink)
  EndSelect
EndProcedure

Procedure SpecBack(w.d, h.d)
  Protected i, a.d, r.d, x.d, y.d, u.d, ink = RGBA(255, 255, 255, 240), soft = RGBA(255, 255, 255, 120)
  VGrad(0, 0, w, h, RGBA(9, 62, 132, 255), RGBA(5, 48, 106, 255))
  SkSquares(0, 0, w, h, 10, RGBA(255, 255, 255, 11)) : SkSquares(0, 0, w, h, 50, RGBA(255, 255, 255, 24))
  BlueRect(5, 5, w - 10, h - 10, RGBA(255, 255, 255, 190), 1.4)
  SpecCross(24, 24, 13) : SpecCross(w - 24, 24, 13) : SpecCross(24, h - 22, 11) : SpecCross(w - 24, h - 22, 11)
  ShipText(48, 12, 260, Both("UNITS: %, GB, KB/s", "EINHEITEN: %, GB, KB/s"), 12, 0, ink, 0)
  ShipText(w / 2 - 300, 8, 600, "PC SYSTEM MONITOR DASHBOARD", 28, 1, ink, 1)
  BlueLine(w / 2 - 240, 45, w / 2 + 240, 45, ink, 1.2) : For i = 0 To 1 : AddPathCircle(w / 2 - 243 + i * 486, 45, 2.6) : VectorSourceColor(ink) : StrokePath(1.2) : Next
  ShipText(w / 2 - 240, 50, 480, Both("VERSION 1.0  •  BLUEPRINT SPECIFICATION", "VERSION 1.0  •  TECHNISCHES DATENBLATT"), 12, 0, ink, 1)
  ForEach gShipBox()
    With gShipBox()
      Select Left(\title, 1)
        Case "M"                          ; der große Rahmen mit Kopfleiste und Maßlinien
          ShipFill(\x, \y, \w, \h, RGBA(4, 44, 100, 90)) : BlueRect(\x - 3, \y - 3, \w + 6, \h + 6, soft, 1) : BlueRect(\x, \y, \w, \h, ink, 1.8) : BlueLine(\x, \y + 38, \x + \w, \y + 38, ink, 1.4)
          SpecIcon(0, \x + 26, \y + 19, 12) : ShipText(\x + 50, \y + 9, \w * 0.6, "PC SYSTEM MONITOR", 17, 1, ink, 0)
          SpecDim(\x, \y - 13, \w, 0, Str(\w)) : SpecDim(\x - 16, \y, \h, 1, Str(\h))
        Case "P"                          ; gestricheltes Feld mit Sinnbild
          Chamfer(\x, \y, \w, \h, 7) : VectorSourceColor(ink) : DashPath(1.3, 8) : i = Val(Mid(\title, 2, 1))
          FaceFont(gShipFaceBold, 15) : u = FaceWidth(Mid(\title, 3)) : If u > \w - 70 : u = \w - 70 : EndIf : x = \x + (\w - u - 42) / 2
          SpecIcon(i, x + 14, \y + 19, 10) : ShipText(x + 38, \y + 10, \w - 66, Mid(\title, 3), 15, 1, ink, 0)
        Case "G"                          ; Kreise und Teilung einer Ringanzeige
          x = \x + \w / 2 : y = \y + \h / 2 : r = \h / 2 - 3 : If r > \w / 2 - 3 : r = \w / 2 - 3 : EndIf
          AddPathCircle(x, y, r) : VectorSourceColor(ink) : StrokePath(1.4) : AddPathCircle(x, y, r * 0.96) : AddPathCircle(x, y, r * 0.81) : VectorSourceColor(soft) : StrokePath(1)
          For i = 0 To 49 : a = Radian(i * 7.2) : u = 0.76 - 0.04 * Every(i, 5) : MovePathCursor(x + Sin(a) * r * 0.79, y - Cos(a) * r * 0.79) : AddPathLine(x + Sin(a) * r * u, y - Cos(a) * r * u) : Next : VectorSourceColor(RGBA(255, 255, 255, 190)) : StrokePath(1)
          For i = 0 To 3 : a = Radian(i * 90) : BlueLine(x + Sin(a) * r * 0.96, y - Cos(a) * r * 0.96, x + Sin(a) * r * 1.05, y - Cos(a) * r * 1.05, ink, 1.4) : Next
        Case "N"                          ; Anmerkungen
          SteamRound(\x, \y, \w, \h, 5) : VectorSourceColor(ink) : DashPath(1.2, 5)
        Case "L" : ShipText(\x, \y, \w, Mid(\title, 2), 12, 1, ink, 0) : MovePathCursor(\x, \y - 6) : AddPathLine(\x + \w, \y - 6) : VectorSourceColor(soft) : DashPath(1.2, 6)
        Case "F"                          ; die Kästchen links, siehe SpecTop()
          u = \h / #SpecRows
          For i = 0 To 3
            y = \y + SpecTop(Val(StringField("0,3,6,10", i + 1, ",")), \h) - u * 0.3 : r = (Val(StringField("3,3,4,4", i + 1, ",")) + 0.6) * u
            BlueRect(\x, y, \w, r, ink, 1.2) : ShipFill(\x - 1.5, y - 1.5, 3, 3, ink) : ShipFill(\x + \w - 1.5, y - 1.5, 3, 3, ink) : ShipFill(\x - 1.5, y + r - 1.5, 3, 3, ink) : ShipFill(\x + \w - 1.5, y + r - 1.5, 3, 3, ink)
          Next
        Case "T"                          ; das Schriftfeld
          u = \h / 6 : BlueRect(\x, \y, \w, \h, ink, 1.4) : ShipText(\x + 4, \y + u * 0.2, \w - 8, "SYSTEM MONITOR", u * 0.62, 1, ink, 1) : ShipText(\x + 4, \y + u * 1.05, \w - 8, "BLUEPRINT", u * 0.62, 1, ink, 1)
          BlueLine(\x + \w * 0.52, \y + 2 * u, \x + \w * 0.52, \y + \h, ink, 1)
          For i = 0 To 3
            y = \y + (2 + i) * u : BlueLine(\x, y, \x + \w, y, ink, 1) : ShipText(\x + 5, y + u * 0.2, \w * 0.52 - 8, StringField(Both("DRAWING NO.,REV.,SHEET,SIZE", "ZEICHN.-NR.,REV.,BLATT,FORMAT"), i + 1, ","), u * 0.5, 0, ink, 0)
            ShipText(\x + \w * 0.52 + 2, y + u * 0.2, \w * 0.48 - 4, StringField("SM-720-01,A," + Both("1 OF 1", "1 VON 1") + "," + Str(w) + " × " + Str(h), i + 1, ","), u * 0.5, 0, ink, 1)
          Next
        Default                           ; Feld mit betonten Ecken
          BlueRect(\x, \y, \w, \h, soft, 1) : u = 9
          For i = 0 To 3 : x = \x + \w * Rest(i, 2) : y = \y + \h * Bool(i > 1) : r = 1 - 2 * Bool(i > 1) : a = 1 - 2 * Rest(i, 2) : MovePathCursor(x + a * u, y) : AddPathLine(x, y) : AddPathLine(x, y + r * u) : Next : VectorSourceColor(ink) : StrokePath(2)
      EndSelect
    EndWith
  Next
EndProcedure

Procedure BlueBack(w.d, h.d)
  Select th\ship
    Case #Ship_Machine : MachineBack(w, h)
    Case #Ship_House : HouseBack(w, h)
    Case #Ship_Spec : SpecBack(w, h)
    Default : CircuitBack(w, h)
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Anordnung

Procedure MachineLayout(w, h)
  Protected x0 = 38, y0 = 38, aw = w - 76, ah = h - 76, lw = aw * 0.5, rw, u, m, x, y, cw, i, tw
  u = ah * 0.38 : m = u : If m > lw * 0.46 : m = lw * 0.46 : EndIf
  ShipBoxAdd(x0, y0, m, u, "1|CPU") : ShipPart(#Part_Blue, #Blue_Gear, #Live_Move, x0 + 4, y0 + 22, m - 8, u - 26)
  x = x0 + m + 8 : cw = lw - m - 8
  ShipBoxAdd(x, y0, cw, u * 0.6, "2|" + Both("MEMORY", "SPEICHER")) : ShipPart(#Part_Blue, #Blue_Cylinder, #Live_Dial, x + 12, y0 + 24, cw - 24, u * 0.6 - 30)
  y = y0 + u * 0.6 + 8 : ShipBoxAdd(x, y, cw, u * 0.4 - 8, "3|" + Both("NETWORK", "NETZWERK")) : ShipPart(#Part_Blue, #Blue_Spindles, #Live_Dial, x + 12, y + 25, cw - 24, u * 0.4 - 38)
  y = y0 + u + 8 : m = ah * 0.24 : ShipBoxAdd(x0, y, lw, m, "4|" + Both("SECTION A-A: CORES", "SCHNITT A-A: KERNE")) : PlaceControl(gCores, x0 + 8, y + 26, lw - 16, m - 30)
  y + m + 8 : cw = (lw - 16) / 3
  For i = 0 To 2 : ShipBoxAdd(x0 + i * (cw + 8), y, cw, y0 + ah - y, "") : ShipChart(i, KitChart(i), x0 + i * (cw + 8), y, cw, y0 + ah - y, 2) : Next
  x = x0 + lw + 10 : rw = x0 + aw - x : u = ah * 0.6
  ShipBoxAdd(x, y0, rw, u, "5|" + Both("PARTS LIST: PROCESSES", "STÜCKLISTE: PROZESSE")) : ShipTable(x + 8, y0 + 28, rw - 16, u - 36)
  y = y0 + u + 8 : tw = rw * 0.46 : ShipBoxAdd(x, y, tw, y0 + ah - y, "") : ShipTabs(x + 5, y + 5, tw - 10, y0 + ah - y - 10)
  x + tw + 8 : tw = x0 + aw - x : u = y0 + ah - y - 52
  ShipPart(#Part_Blue, #Blue_Title, #Live_Data, x, y, tw, u) : PlaceControl(gTheme, x, y0 + ah - 46, tw, 26) : PlaceControl(gStatus, x, y0 + ah - 17, tw, 16)
  PlaceControl(gBar, 20, h - 26, w - 40, 18)
EndProcedure

Procedure HouseLayout(w, h)
  Protected top = 60, low = h - 32, all = low - top, lw = w * 0.32, x, y, rw, u, cw, i, m
  BioHead(w, 0) : PlaceControl(gStatus, 470, 20, w * 0.62 - 490, 17)
  ShipBoxAdd(18, top, lw - 10, 20, "T" + Both("SECTION A-A", "SCHNITT A-A")) : y = top + 24 : u = all * 0.62 - 24 : ShipBoxAdd(18, y, lw - 10, u, "H") : cw = lw - 10
  ShipPart(#Part_Blue, #Blue_Stores, #Live_Data, 18 + cw * 0.09, y + u * 0.245, cw * 0.32, u * 0.47)
  ShipPart(#Part_Blue, #Blue_Lift, #Live_Dial, 18 + cw * 0.47, y + u * 0.25, cw * 0.2, u * 0.46)
  ShipPart(#Part_Blue, #Blue_Tank, #Live_Dial, 18 + cw * 0.12, y + u * 0.76, cw * 0.36, u * 0.18)
  ShipPart(#Part_Blue, #Blue_Pipes, #Live_Move, 18 + cw * 0.52, y + u * 0.75, cw * 0.48, u * 0.22)
  y = top + all * 0.62 + 6 : ShipBoxAdd(18, y, lw - 10, 20, "T" + Both("SOUTH ELEVATION: CORES", "ANSICHT SÜD: KERNE")) : ShipBoxAdd(18, y + 28, lw - 10, low - y - 28, "F") : PlaceControl(gCores, 26, y + 32, lw - 26, low - y - 32)
  x = 18 + lw + 10 : rw = w - 20 - x : u = all * 0.54 : cw = rw * 0.66
  ShipBoxAdd(x, top + 4, cw, u, "R") : ShipTable(x + 14, top + 18, cw - 28, u - 28)
  ShipBoxAdd(x + cw, top + 4, rw - cw, u, "R") : ShipTabs(x + cw + 12, top + 16, rw - cw - 24, u - 24)
  y = top + 4 + u : m = low - y : i = rw * 0.4
  ShipBoxAdd(x, y, i, m, "R") : ShipChart(0, @gCpu, x, y, i, m, 8) : ShipBoxAdd(x + i, y, rw * 0.3, m, "R") : ShipChart(1, @gMem, x + i, y, rw * 0.3, m, 8) : ShipBoxAdd(x + i + rw * 0.3, y, rw * 0.3, m, "R") : ShipChart(2, @gNet, x + i + rw * 0.3, y, rw * 0.3, m, 8)
  ShipBoxAdd(x + i * 0.8, y, 26, 0, "D") : ShipBoxAdd(x + rw * 0.92, y, 26, 0, "D") : ShipBoxAdd(x + i, y + m * 0.8, 22, 0, "V") : ShipBoxAdd(x + i + rw * 0.3, y + m * 0.8, 22, 0, "V")
  PlaceControl(gBar, 0, h - 25, w, 22)
EndProcedure

Procedure CircuitLayout(w, h)
  Protected top = 60, low = h - 34, all = low - top, lw = w * 0.36, rw = w * 0.24, cx, cw, x, y, u, i, m, gap = 34
  BioHead(w, 430)
  u = all * 0.62 : ShipBoxAdd(12, top, lw, u, "") : ShipTable(20, top + 8, lw - 16, u - 16)
  y = top + u + 10 : ShipBoxAdd(12, y, lw, low - y, "") : ShipTabs(18, y + 6, lw - 12, low - y - 12)
  x = w - 12 - rw : u = (all - 20) / 3
  For i = 0 To 2 : ShipBoxAdd(x, top + i * (u + 10), rw, u, "") : ShipChart(i, KitChart(i), x, top + i * (u + 10), rw, u, 2) : Next
  cx = 12 + lw + gap : cw = x - gap - cx : m = all * 0.56
  PlaceControl(gCores, cx, top, cw, m) : ShipBoxAdd(cx + 2, top + m * 0.3, cw - 4, m * 0.4, "U") : ShipPart(#Part_Blue, #Blue_Chip, #Live_Dial, cx + cw * 0.14, top + m * 0.31, cw * 0.72, m * 0.38)
  y = top + m + 10 : u = (low - y - 10) / 2 : i = (cw - 10) / 2
  ShipBoxAdd(cx, y, i, u, "") : ShipPart(#Part_Blue, #Blue_Cap, #Live_Dial, cx + 8, y + 8, i - 14, u - 16)
  ShipBoxAdd(cx + i + 10, y, i, u, "CN1 " + Both("NETWORK", "NETZWERK")) : ShipPart(#Part_Blue, #Blue_Signals, #Live_Move, cx + i + 20, y + 24, i - 20, u - 32)
  y + u + 10 : ShipBoxAdd(cx, y, i, u, "C2-C5 " + Both("DRIVES", "LAUFWERKE")) : ShipPart(#Part_Blue, #Blue_Caps, #Live_Data, cx + 8, y + 24, i - 16, u - 30)
  ShipBoxAdd(cx + i + 10, y, i, u, "") : ShipPart(#Part_Blue, #Blue_Labels, #Live_Data, cx + i + 18, y + 8, i - 24, u - 16)
  PlaceControl(gBar, 0, h - 24, w, 22)
EndProcedure

Procedure SpecLayout(w, h)
  Protected top = 88, low = h - 38, all = low - top, side = w * 0.093, right = w * 0.118, mx = 14 + side + 36, mw, x, y, u, cw, i, tw, m
  mw = w - 16 - right - 14 - mx : PlaceControl(gTheme, w - 44 - 250, 12, 250, 26) : PlaceControl(gStatus, 48, 32, w / 2 - 340, 17)
  m = 126 : ShipBoxAdd(14, top, side, all - m - 8, "F") : ShipPart(#Part_Blue, #Blue_Facts, #Live_Data, 14, top, side, all - m - 8) : ShipBoxAdd(14, low - m, side, m, "T")
  ShipBoxAdd(mx, top, mw, all, "M") : ShipPart(#Part_Blue, #Blue_Time, #Live_Data, mx + mw - 126, top + 3, 118, 32)
  x = mx + 9 : y = top + 47 : cw = (mw - 18 - 24) / 4 : u = (all - 47 - 9 - 9) * 0.4
  For i = 0 To 3 : ShipBoxAdd(x + i * (cw + 8), y, cw, u, "P" + StringField("0,1,2,3", i + 1, ",") + StringField(Both("CPU LOAD,RAM MEMORY,NETWORK ACTIVITY,DISK STORAGE", "CPU-LAST,ARBEITSSPEICHER,NETZWERK,LAUFWERKE"), i + 1, ",")) : Next
  For i = 0 To 1 : ShipBoxAdd(x + i * (cw + 8) + 8, y + 36, cw - 16, u - 42, "G") : ShipPart(#Part_Blue, #Blue_Ring + i, #Live_Dial, x + i * (cw + 8) + 8, y + 36, cw - 16, u - 42) : Next
  ShipPart(#Part_Blue, #Blue_Traffic, #Live_Dial, x + 2 * (cw + 8) + 14, y + 40, cw - 28, u - 48) : ShipPart(#Part_Blue, #Blue_Disks, #Live_Data, x + 3 * (cw + 8) + 14, y + 40, cw - 28, u - 48)
  y + u + 9 : u = low - 9 - y : tw = (mw - 18) * 0.51 : ShipBoxAdd(x, y, tw, u, "") : ShipTable(x + 6, y + 6, tw - 12, u - 12)
  x + tw + 8 : cw = (mx + mw - 9 - x - 8) / 2 : m = (u - 8) / 2
  ShipBoxAdd(x, y, cw, m, "") : ShipChart(0, @gCpu, x, y, cw, m, 4) : ShipBoxAdd(x + cw + 8, y, cw, m, "") : ShipTabs(x + cw + 13, y + 5, cw - 10, m - 10)
  y + m + 8 : ShipBoxAdd(x, y, cw, m, "") : ShipChart(1, @gMem, x, y, cw, m, 4) : ShipBoxAdd(x + cw + 8, y, cw, m, "") : ShipChart(2, @gNet, x + cw + 8, y, cw, m, 4)
  x = w - 16 - right : u = 104 : ShipBoxAdd(x, top, right, u, "N") : ShipPart(#Part_Blue, #Blue_Notes, #Live_Data, x + 9, top + 7, right - 14, u - 12)
  y = top + u + 8 : u = all * 0.2 : ShipPart(#Part_Blue, #Blue_North, #Live_Data, x, y, right, u)
  y + u + 14 : ShipBoxAdd(x, y, right, 0, "L" + Both("SIGNAL TRACES: CORES", "SIGNALBAHNEN: KERNE")) : y + 20 : PlaceControl(gCores, x, y, right, low - y)
  PlaceControl(gBar, 24, h - 31, w - 48, 20)
EndProcedure

Procedure BlueLayout(w, h)
  Select th\ship
    Case #Ship_Machine : MachineLayout(w, h)
    Case #Ship_House : HouseLayout(w, h)
    Case #Ship_Spec : SpecLayout(w, h)
    Default : CircuitLayout(w, h)
  EndSelect
EndProcedure
