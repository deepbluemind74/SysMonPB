; Die drei Cockpit-Designs, jedes mit eigener Anordnung und eigenem Aussehen:
;   Verkehrsflugzeug   blaugraues Instrumentenbrett mit Bildschirmen: Fluglage, Navigation, Triebwerke
;   Militärtransporter Blick durch die Scheiben auf Himmel und Landschaft, davor ein grünes Head-up-Display, unten Bildschirme mit Tasten
;   Bordingenieur      die hellgraue Wand eines alten Jumbos: je Kern ein Rundinstrument, Warntafel, Tankanzeigen, Zählwerke
; Teile, Hintergrundbild und Animation kommen aus SysMonPB_Ship.pbi. Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.

Enumeration
  #Fly_Pfd
  #Fly_Nav
  #Fly_Engine
  #Fly_Panel
  #Fly_Hud
  #Fly_Standby
  #Fly_Gauge0                             ; CPU, Speicher
  #Fly_Gauge1
  #Fly_Warn
  #Fly_Fuel
  #Fly_Counter
EndEnumeration

#FlyMagenta = $FF50F0
#FlyGreen = $50FF50
#FlyAmber = $28B4FF

; ---------------------------------------------------------------- gemeinsame Anzeigen

; Bandanzeige: eine Skala von 0 bis 100 läuft hinter einem Zeiger vorbei. side = 1: der Zeiger steht rechts
Procedure FlyTape(x.f, y.f, w.f, h.f, v.f, side, ink.l, back.l, text.s)
  Protected i, p.f, u.f = h / 50, mid.f = y + h / 2, l.f
  AUI::PaintClip(x, y, w, h)
  If back : AUI::PaintBox(x, y, w, h, back, 0, 0) : EndIf
  For i = 0 To 20
    p = mid - (i * 5 - v) * u : If p < y - 10 Or p > y + h + 10 : Continue : EndIf
    l = 5 + 5 * Every(i, 2)
    If side : AUI::PaintLine(x + w - l, p, x + w, p, ink, 1.2) : If Rest(i, 2) = 0 : Put(x, p - 7, w - 13, 14, Str(i * 5), ink, AUI::#Text_Right, 10, gFontUi) : EndIf
    Else : AUI::PaintLine(x, p, x + l, p, ink, 1.2) : If Rest(i, 2) = 0 : Put(x + 14, p - 7, w - 14, 14, Str(i * 5), ink, 0, 10, gFontUi) : EndIf : EndIf
  Next
  AUI::PaintBox(x + 1, mid - 11, w - 2, 22, RGB(0, 0, 0), 2, 0) : AUI::PaintBox(x + 1, mid - 11, w - 2, 22, ink, 2, 1)
  PutFit(x + 3, mid - 11, w - 6, 21, text, ink, AUI::#Text_Center, 14, gFontSemi)
  AUI::PaintClip(0, 0, 9999, 9999)
EndProcedure

; Neigung und Rollen: ruhig, wenn wenig los ist
Procedure.f FlyRoll()
  ProcedureReturn Sin(gAnim * 0.31) * (1.2 + gDialAt(0) * 0.07) + Sin(gAnim * 0.13) * 0.8
EndProcedure

Procedure.f FlyPitch()
  ProcedureReturn 2.5 + Sin(gAnim * 0.23) * (0.8 + gDialAt(0) * 0.03)
EndProcedure

; ---------------------------------------------------------------- Verkehrsflugzeug

; Hauptbildschirm: links die CPU, rechts der Speicher, unten das Netzwerk
Procedure FlyPfd(w.f, h.f)
  Protected tw.f = w * 0.17, x.f = tw + 10, aw.f = w - 2 * tw - 20 - 22, ah.f = h * 0.74, top.f = 24, cx.f = x + aw / 2, cy.f = top + ah / 2, roll.f = FlyRoll(), pitch.f = FlyPitch(), u.f = ah / 44
  Protected s.f = Sin(Radian(roll)), c.f = Cos(Radian(roll)), ox.f, oy.f, i, l.f, px.f, py.f, a.f, far.f = w * 1.4, white.l = RGB(255, 255, 255), v.f
  Put(0, 3, tw, 16, "CPU %", #FlyCyan, AUI::#Text_Center, 10, gFontSemi) : Put(x + aw + 10, 3, tw, 16, "RAM %", #FlyCyan, AUI::#Text_Center, 10, gFontSemi)
  PutFit(x, 3, aw, 16, "SPEED    LNAV    VNAV", #FlyGreen, AUI::#Text_Center, 11, gFontSemi)
  AUI::PaintClip(x, top, aw, ah)
  AUI::PaintBox(x, top, aw, ah, RGB(28, 130, 214), 0, 0)
  ox = cx + s * pitch * u : oy = cy + c * pitch * u      ; der Horizont, um roll gedreht
  AUI::PathMove(ox - c * far, oy + s * far) : AUI::PathLine(ox + c * far, oy - s * far) : AUI::PathLine(ox + c * far + s * far, oy - s * far + c * far) : AUI::PathLine(ox - c * far + s * far, oy + s * far + c * far) : AUI::PathClose()
  AUI::PathFill(RGB(126, 78, 34)) : AUI::PaintLine(ox - c * far, oy + s * far, ox + c * far, oy - s * far, white, 1.6)
  For i = -4 To 4                         ; Leiter, alle fünf Grad
    If i = 0 : Continue : EndIf
    l = aw * (0.06 + 0.06 * Bool(Rest(i, 2) = 0)) : px = cx + s * (pitch - i * 5) * u : py = cy + c * (pitch - i * 5) * u
    AUI::PaintLine(px - c * l, py + s * l, px + c * l, py - s * l, white, 1.2)
    If Rest(i, 2) = 0 : Put(px + c * l + 3, py - s * l - 6, 24, 12, Str(Abs(i * 5)), white, 0, 9, gFontUi) : EndIf
  Next
  AUI::PathArc(cx, cy, ah * 0.44, -45, 90) : AUI::PathStroke(white, 1.3)
  For i = -3 To 3 : a = Radian(i * 15) : AUI::PaintLine(cx + Sin(a) * ah * 0.44, cy - Cos(a) * ah * 0.44, cx + Sin(a) * ah * 0.47, cy - Cos(a) * ah * 0.47, white, 1.3) : Next
  a = Radian(-roll) : AUI::PathMove(cx + Sin(a) * ah * 0.43, cy - Cos(a) * ah * 0.43) : AUI::PathLine(cx + Sin(a - 0.05) * ah * 0.38, cy - Cos(a - 0.05) * ah * 0.38) : AUI::PathLine(cx + Sin(a + 0.05) * ah * 0.38, cy - Cos(a + 0.05) * ah * 0.38) : AUI::PathClose() : AUI::PathFill(RGB(255, 220, 40))
  For i = -1 To 1 Step 2                  ; das Flugzeugsymbol
    AUI::PathMove(cx + i * aw * 0.36, cy) : AUI::PathLine(cx + i * aw * 0.14, cy) : AUI::PathLine(cx + i * aw * 0.14, cy + 9) : AUI::PathStroke(RGB(0, 0, 0), 5)
    AUI::PathMove(cx + i * aw * 0.36, cy) : AUI::PathLine(cx + i * aw * 0.14, cy) : AUI::PathLine(cx + i * aw * 0.14, cy + 9) : AUI::PathStroke(RGB(255, 220, 40), 2.6)
  Next
  AUI::PaintBox(cx - 3, cy - 3, 6, 6, RGB(255, 220, 40), 0, 0)
  FlyTape(0, top, tw, ah, gDialAt(0), 1, LoadColor(gDialWant(0), white), RGB(44, 52, 60), Num(gDialWant(0), 1)) : FlyTape(x + aw + 10, top, tw, ah, gDialAt(1), 0, LoadColor(gDialWant(1), white), RGB(44, 52, 60), Num(gDialWant(1), 1))
  px = x + aw + tw + 14 : AUI::PaintBox(px, top + ah * 0.12, 18, ah * 0.76, RGB(44, 52, 60), 3, 0) : AUI::PaintLine(px + 2, cy, px + 16, cy, white, 1)
  AUI::PaintBox(px + 3, cy - ah * 0.36 * gDialAt(2) / 100 - 1, 12, ah * 0.36 * gDialAt(2) / 100 + 1, #FlyGreen, 0, 0) : AUI::PaintBox(px + 3, cy, 12, ah * 0.36 * gDialAt(3) / 100 + 1, #FlyMagenta, 0, 0)
  If *gLast
    v = top + ah + 6 : PutFit(0, v, w * 0.5, h - v, "▲ " + Tr("RECEIVED") + "  " + Rate(*gLast\netin), #FlyGreen, AUI::#Text_Center, 11, gFontSemi) : PutFit(w * 0.5, v, w * 0.5, h - v, "▼ " + Tr("SENT") + "  " + Rate(*gLast\netout), #FlyMagenta, AUI::#Text_Center, 11, gFontSemi)
  EndIf
EndProcedure

; Navigation: Die Route führt über die Prozesse mit der größten Last
Procedure FlyNav(w.f, h.f)
  Protected x.f = w / 2, y.f = h * 0.88, r.f = h * 0.74, i, a.f, head.f = 40 + Sin(gAnim * 0.05) * 14, white.l = RGB(255, 255, 255), n = gTopCount, px.f, py.f, lx.f, ly.f, l.f, d
  If r > w * 0.62 : r = w * 0.62 : EndIf
  For i = 1 To 2 : AUI::PathArc(x, y, r * i / 3, -90, 180) : AUI::PathStroke(RGBA(255, 255, 255, 70), 1) : Next
  AUI::PathArc(x, y, r, -78, 156) : AUI::PathStroke(white, 1.4)
  For i = 0 To 71                         ; Kompassrose
    a = i * 5 - head : While a < -180 : a + 360 : Wend : While a > 180 : a - 360 : Wend
    If Abs(a) > 76 : Continue : EndIf
    l = 0.965 - 0.025 * Every(i, 2) : a = Radian(a) : AUI::PaintLine(x + Sin(a) * r * l, y - Cos(a) * r * l, x + Sin(a) * r, y - Cos(a) * r, white, 1)
    If Rest(i, 6) = 0 : Put(x + Sin(a) * r * 0.89 - 12, y - Cos(a) * r * 0.89 - 7, 24, 14, Str(i / 2), white, AUI::#Text_Center, 10, gFontUi) : EndIf
  Next
  AUI::PathMove(x, y - r) : AUI::PathLine(x - 6, y - r - 10) : AUI::PathLine(x + 6, y - r - 10) : AUI::PathClose() : AUI::PathStroke(white, 1.4)
  If n > 6 : n = 6 : EndIf
  lx = x : ly = y - 8
  For i = 0 To n - 1                      ; Wegpunkte im Zickzack nach oben
    d = Rest(gTopPid(i), 60) - 30 : px = x + (d + 26 * (1 - 2 * Rest(i, 2))) * w / 190 : py = y - r * (0.16 + 0.76 * (i + 0.6) / n)
    AUI::PaintLine(lx, ly, px, py, #FlyMagenta, 2) : lx = px : ly = py
  Next
  For i = 0 To n - 1
    d = Rest(gTopPid(i), 60) - 30 : px = x + (d + 26 * (1 - 2 * Rest(i, 2))) * w / 190 : py = y - r * (0.16 + 0.76 * (i + 0.6) / n)
    AUI::PathMove(px, py - 6) : AUI::PathLine(px + 2, py - 2) : AUI::PathLine(px + 6, py) : AUI::PathLine(px + 2, py + 2) : AUI::PathLine(px, py + 6) : AUI::PathLine(px - 2, py + 2) : AUI::PathLine(px - 6, py) : AUI::PathLine(px - 2, py - 2) : AUI::PathClose() : AUI::PathFill(white)
    If px > w * 0.6 : Put(px - 108, py - 12, 100, 12, UCase(ShortName(gTopName(i), 12)), white, AUI::#Text_Right, 9.5, gFontUi) : Put(px - 108, py, 100, 12, Num(gTopLoad(i), 1) + " %", #FlyGreen, AUI::#Text_Right, 9, gFontUi)
    Else : Put(px + 9, py - 12, 100, 12, UCase(ShortName(gTopName(i), 12)), white, 0, 9.5, gFontUi) : Put(px + 9, py, 100, 12, Num(gTopLoad(i), 1) + " %", #FlyGreen, 0, 9, gFontUi) : EndIf
  Next
  AUI::PathMove(x, y - 14) : AUI::PathLine(x - 8, y + 6) : AUI::PathLine(x + 8, y + 6) : AUI::PathClose() : AUI::PathStroke(white, 1.8)
  If *gLast
    Put(6, 2, w * 0.4, 14, "PROC " + Str(*gLast\processes), white, 0, 10.5, gFontSemi) : Put(6, 16, w * 0.4, 14, "THR " + Str(*gLast\threads), #FlyGreen, 0, 10, gFontUi)
    Put(w * 0.6 - 6, 2, w * 0.4, 14, *gLast\clock, white, AUI::#Text_Right, 10.5, gFontSemi) : Put(w * 0.6 - 6, 16, w * 0.4, 14, "UP " + Uptime(*gLast\uptime), #FlyMagenta, AUI::#Text_Right, 10, gFontUi)
  EndIf
EndProcedure

; Triebwerke: zwei Bögen für CPU und Speicher, darunter die Tanks (Laufwerke) und die Meldungen
Procedure FlyEngine(w.f, h.f)
  Protected i, r.f = h * 0.17, x.f, y.f = h * 0.22, a.f, color.l, white.l = RGB(255, 255, 255), v.f, row.f, top.f, text.s, any
  If r > w * 0.17 : r = w * 0.17 : EndIf
  For i = 0 To 1
    x = w * (0.26 + 0.48 * i) : v = gDialAt(i) : color = LoadColor(v, white) : If v >= 80 And v < 92 : color = #FlyAmber : EndIf
    AUI::PathMove(x, y) : AUI::PathArc(x, y, r, 90, v * 2.1) : AUI::PathClose() : AUI::PathFill(RGB(70, 78, 86))
    AUI::PathArc(x, y, r, 90, 210) : AUI::PathStroke(white, 1.8) : AUI::PathArc(x, y, r, 283, 17) : AUI::PathStroke(RGB(255, 50, 40), 3)
    a = Radian(90 + v * 2.1) : AUI::PaintLine(x, y, x + Sin(a) * r, y - Cos(a) * r, color, 2.4)
    AUI::PaintBox(x + 2, y - r * 0.62, r * 1.05, r * 0.46, RGB(0, 0, 0), 0, 0) : AUI::PaintBox(x + 2, y - r * 0.62, r * 1.05, r * 0.46, white, 0, 1) : PutFit(x + 4, y - r * 0.62, r * 1.05 - 6, r * 0.45, Num(gDialWant(i), 1), color, AUI::#Text_Right, r * 0.34, gFontSemi)
    Put(x - r, y + r + 3, 2 * r, 14, StringField("CPU,RAM", i + 1, ",") + " %", #FlyCyan, AUI::#Text_Center, 10, gFontUi)
  Next
  top = h * 0.49 : AUI::PaintBox(4, Snap(top), w - 8, Hair(), RGB(120, 130, 140), 0, 0) : Put(6, top + 3, w - 12, 14, Tr("FUEL  /  FREE SPACE"), #FlyCyan, 0, 10, gFontUi)
  row = 15
  For i = 0 To gDrvCount - 1
    y = top + 20 + i * row : color = DriveColor(gDrvUsed(i), #FlyGreen) : If gDrvUsed(i) >= 90 And gDrvUsed(i) < 98 : color = #FlyAmber : EndIf
    Put(6, y, 24, row, gDrvName(i), white, 0, 10.5, gFontUi) : AUI::PaintBox(32, y + 4, w - 112, 7, RGB(60, 68, 76), 0, 0) : AUI::PaintBox(32, y + 4, (w - 112) * (100 - gDrvUsed(i)) / 100 + 1, 7, color, 0, 0) : Put(w - 78, y, 72, row, gDrvFree(i), color, AUI::#Text_Right, 10.5, gFontUi)
  Next
  top = h * 0.79 : AUI::PaintBox(4, Snap(top), w - 8, Hair(), RGB(120, 130, 140), 0, 0) : y = top + 4
  For i = 0 To 3
    If ShipState(i) = 0 Or y > h - 14 : Continue : EndIf
    color = #FlyAmber : If ShipState(i) = 2 : color = RGB(255, 60, 50) : EndIf
    text = Tr(StringField("CPU LOAD HIGH,DISK ALMOST FULL,NETWORK BUSY,MEMORY LOW", i + 1, ",")) : PutFit(6, y, w - 12, 15, text, color, 0, 11, gFontSemi) : y + 15 : any = 1
  Next
  If any = 0 : Put(6, y, w - 12, 15, Tr("ALL SYSTEMS NORMAL"), #FlyGreen, 0, 11, gFontSemi) : EndIf
EndProcedure

; Bedienfeld unter der Scheibe: fünf Fenster mit Ziffern
Procedure FlyPanel(w.f, h.f)
  Protected i, cell.f = w / 5, name.s, value.s
  If *gLast = 0 : ProcedureReturn : EndIf
  For i = 0 To 4
    Select i
      Case 0 : name = "GHz" : value = Num(*gLast\cpumhz / 1000, 2)
      Case 1 : name = "THREADS" : value = Str(*gLast\threads)
      Case 2 : name = "HANDLES" : value = Str(*gLast\handles)
      Case 3 : name = Tr("COMMITTED") : value = Num(*gLast\commit / #GB, 1)
      Default : name = Tr("UPTIME") : value = Str(*gLast\uptime / 3600) + ":" + Clock2((*gLast\uptime % 3600) / 60)
    EndSelect
    Put(i * cell, 0, cell, 12, name, RGB(236, 240, 244), AUI::#Text_Center, 9, gFontUi)
    AUI::PaintBox(i * cell + cell * 0.14, 13, cell * 0.72, h - 15, RGB(10, 10, 10), 3, 0) : AUI::PaintBox(i * cell + cell * 0.14, 13, cell * 0.72, h - 15, RGB(120, 128, 136), 3, 1)
    PutFit(i * cell + cell * 0.16, 13, cell * 0.68, h - 16, value, RGB(255, 236, 190), AUI::#Text_Center, 15, gFontSemi)
  Next
EndProcedure

; ---------------------------------------------------------------- Militärtransporter

; Head-up-Display, alles in einer Farbe
Procedure FlyHud(w.f, h.f)
  Protected ink.l = RGB(90, 255, 110), cx.f = w / 2, cy.f = h * 0.5, roll.f = FlyRoll() * 1.3, pitch.f = FlyPitch(), u.f = h / 34, s.f = Sin(Radian(roll)), c.f = Cos(Radian(roll)), i, k, l.f, px.f, py.f, a.f, gap.f = w * 0.06, tw.f = 58, head.f = 72 + Sin(gAnim * 0.05) * 12, dx.f, side, p.f
  AUI::PaintClip(tw + 20, 34, w - 2 * tw - 40, h - 60)
  For i = -4 To 4
    px = cx + s * (pitch - i * 5) * u : py = cy + c * (pitch - i * 5) * u : l = w * 0.13 : If i = 0 : l = w * 0.27 : EndIf
    For side = -1 To 1 Step 2
      If i >= 0
        AUI::PathMove(px + side * c * gap, py - side * s * gap) : AUI::PathLine(px + side * c * l, py - side * s * l) : If i : AUI::PathLine(px + side * c * l + s * 7, py - side * s * l + c * 7) : EndIf : AUI::PathStroke(ink, 1.6)
      Else                                ; unter dem Horizont gestrichelt
        For k = 0 To 2 : a = gap + (l - gap) * k / 3 : p = a + (l - gap) * 0.2 : AUI::PaintLine(px + side * c * a, py - side * s * a, px + side * c * p, py - side * s * p, ink, 1.6) : Next
      EndIf
      If i : Put(px + side * c * (l + 14) - 12, py - side * s * (l + 14) - 7, 24, 14, Str(i * 5), ink, AUI::#Text_Center, 10, gFontUi) : EndIf
    Next
  Next
  AUI::PaintClip(0, 0, w, h)
  AUI::PaintCircle(cx, cy, 8, ink, 1.8) : AUI::PaintLine(cx - 24, cy, cx - 8, cy, ink, 1.8) : AUI::PaintLine(cx + 8, cy, cx + 24, cy, ink, 1.8) : AUI::PaintLine(cx, cy - 16, cx, cy - 8, ink, 1.8)
  FlyTape(6, h * 0.16, tw, h * 0.68, gDialAt(0), 1, ink, 0, Num(gDialWant(0), 1)) : FlyTape(w - tw - 6, h * 0.16, tw, h * 0.68, gDialAt(1), 0, ink, 0, Num(gDialWant(1), 1))
  Put(6, h * 0.16 - 17, tw, 14, "CPU %", ink, AUI::#Text_Center, 10, gFontSemi) : Put(w - tw - 6, h * 0.16 - 17, tw, 14, "RAM %", ink, AUI::#Text_Center, 10, gFontSemi)
  AUI::PaintClip(cx - w * 0.2, 0, w * 0.4, 30)      ; Kurs oben
  For i = 0 To 71
    dx = i * 5 - head : If Abs(dx) > 40 : Continue : EndIf
    px = cx + dx * w * 0.0058 : AUI::PaintLine(px, 22 - 5 * Every(i, 2), px, 27, ink, 1.2) : If Rest(i, 2) = 0 : Put(px - 14, 3, 28, 13, RSet(Str(i / 2), 2, "0"), ink, AUI::#Text_Center, 9.5, gFontUi) : EndIf
  Next
  AUI::PaintClip(0, 0, w, h) : AUI::PathMove(cx, 28) : AUI::PathLine(cx - 5, 35) : AUI::PathLine(cx + 5, 35) : AUI::PathClose() : AUI::PathStroke(ink, 1.5)
  If *gLast
    Put(6, h * 0.86, 160, 14, "RX " + Rate(*gLast\netin), ink, 0, 11, gFontSemi) : Put(6, h * 0.86 + 15, 160, 14, "TX " + Rate(*gLast\netout), ink, 0, 11, gFontSemi)
    Put(w - 166, h * 0.86, 160, 14, "PROC " + Str(*gLast\processes), ink, AUI::#Text_Right, 11, gFontSemi) : Put(w - 166, h * 0.86 + 15, 160, 14, "UP " + Uptime(*gLast\uptime), ink, AUI::#Text_Right, 11, gFontSemi)
    If gTopCount : Put(cx - 130, h * 0.86 + 15, 260, 14, "TGT " + UCase(ShortName(gTopName(0), 16)) + "  " + Num(gTopLoad(0), 1) + " %", ink, AUI::#Text_Center, 11, gFontSemi) : EndIf
  EndIf
EndProcedure

; Ladeliste: die Laufwerke als Paletten im Frachtraum
Procedure FlyStandby(w.f, h.f)
  Protected i, row.f, ink.l = th\text, color.l, k, n = 20, y.f, lit
  Put(0, 0, w, 14, Tr("CARGO  /  DRIVES"), th\dim, 0, 9.5, gFontUi)
  If gDrvCount = 0 : ProcedureReturn : EndIf
  row = (h - 16) / gDrvCount : If row > 30 : row = 30 : EndIf
  For i = 0 To gDrvCount - 1
    y = 16 + i * row : color = DriveColor(gDrvUsed(i), th\accent) : Put(0, y, 26, row, gDrvName(i), ink, 0, 11, gFontSemi)
    For k = 0 To n - 1 : lit = Bool(gDrvUsed(i) >= (k + 0.5) * 100 / n) : AUI::PaintBox(28 + k * (w - 110) / n, y + row * 0.2, (w - 110) / n - 1.5, row * 0.6, Fade(color, 40 + 215 * lit), 0, 0) : Next
    Put(w - 78, y, 78, row, gDrvFree(i), color, AUI::#Text_Right, 10.5, gFontUi)
  Next
EndProcedure

; ---------------------------------------------------------------- Bordingenieur

; die beiden großen Rundinstrumente
Procedure FlyGauge(arg, w.f, h.f)
  Protected x.f = w / 2, y.f = h / 2, r.f = h / 2 - 3, ink.l = RGB(240, 240, 232) : If w < h : r = w / 2 - 3 : EndIf
  AUI::PaintCircle(x + 1, y + 2, r, RGBA(0, 0, 0, 90), 0) : AUI::PaintCircle(x, y, r, RGB(70, 72, 68), 0) : AUI::PaintCircle(x, y, r * 0.92, RGB(18, 19, 20), 0)
  KitScale(x, y, r * 0.94, ink, 1, r * 0.13)
  Put(x - r, y - r * 0.42, 2 * r, r * 0.3, StringField("CPU,RAM", arg + 1, ","), Fade(ink, 200), AUI::#Text_Center, r * 0.15, gFontUi)
  Put(x - r, y + r * 0.34, 2 * r, r * 0.4, DialText(arg), LoadColor(gDialAt(arg), ink), AUI::#Text_Center, r * 0.22, gFontSemi)
  KitHand(x, y, r * 0.92, gDialAt(arg), RGB(255, 255, 255), 2.8) : AUI::PaintCircle(x, y, r * 0.09, RGB(90, 92, 88), 0)
EndProcedure

; das Instrument eines Kerns: nur Wert und Zeiger, das Zifferblatt steht im Hintergrundbild
Procedure FlyCore(x.f, y.f, r.f, v.f, off)
  Put(x - r, y + r * 0.34, 2 * r, r * 0.4, Str(Round(v, #PB_Round_Nearest)), LoadColor(v, RGB(240, 240, 232)), AUI::#Text_Center, r * 0.32, gFontSemi)
  If off : AUI::PaintBox(x - r * 0.4, y - r * 0.1, r * 0.8, r * 0.3, RGB(214, 50, 36), 1, 0) : Put(x - r * 0.4, y - r * 0.1, r * 0.8, r * 0.29, Tr("OFF"), RGB(255, 255, 255), AUI::#Text_Center, r * 0.24, gFontSemi)
  Else : KitHand(x, y, r * 0.92, v, RGB(255, 255, 255), 1.4) : AUI::PaintCircle(x, y, r * 0.09, RGB(90, 92, 88), 0) : EndIf
EndProcedure

; Warntafel mit zwölf Feldern
Procedure FlyWarn(w.f, h.f)
  Protected i, cw.f = w / 4, ch.f = h / 3, text.s, lit, color.l, amber.l = RGB(255, 176, 30), red.l = RGB(255, 64, 44), green.l = RGB(110, 230, 120), over = 0, k
  For k = 1 To ArraySize(gCoreWant()) : If gCoreWant(k) >= 90 : over + 1 : EndIf : Next
  For i = 0 To 11
    lit = 0 : color = amber
    Select i
      Case 0 : text = Tr("CPU HIGH") : lit = Bool(gDialWant(0) >= 80) : If gDialWant(0) >= 92 : color = red : EndIf
      Case 1 : text = Tr("MEMORY LOW") : lit = Bool(gDialWant(1) >= 80) : If gDialWant(1) >= 92 : color = red : EndIf
      Case 2 : text = Tr("CORE AT LIMIT") : lit = Bool(over)
      Case 3 : text = Tr("NETWORK BUSY") : lit = Bool(ShipState(2))
      Case 4 To 7
        text = "" : If i - 4 < gDrvCount : text = gDrvName(i - 4) + " " + Tr("FULL") : lit = Bool(gDrvUsed(i - 4) >= 90) : If gDrvUsed(i - 4) >= 98 : color = red : EndIf : EndIf
      Case 8 : text = Tr("RECEIVE") : color = green : lit = Bool(gDialWant(2) > 0)
      Case 9 : text = Tr("SEND") : color = green : lit = Bool(gDialWant(3) > 0)
      Case 10 : text = "ADMIN" : color = green : lit = IsUserAnAdmin_()
      Default : text = Tr("NORMAL") : color = green : lit = Bool(ShipState(0) + ShipState(1) + ShipState(2) + ShipState(3) = 0)
    EndSelect
    AUI::PaintBox(Rest(i, 4) * cw + 2, Int(i / 4) * ch + 2, cw - 4, ch - 4, RGB(26, 26, 24), 3, 0)
    If lit : AUI::PaintBox(Rest(i, 4) * cw + 4, Int(i / 4) * ch + 4, cw - 8, ch - 8, color, 2, 0) : Else : AUI::PaintBox(Rest(i, 4) * cw + 4, Int(i / 4) * ch + 4, cw - 8, ch - 8, Mix(RGB(40, 40, 36), color, 0.12), 2, 0) : EndIf
    PutFit(Rest(i, 4) * cw + 5, Int(i / 4) * ch + 3, cw - 10, ch - 6, text, Mix(RGB(150, 146, 130), RGB(20, 16, 8), lit), AUI::#Text_Center, 10.5, gFontSemi)
  Next
EndProcedure

; Tankanzeigen: je Laufwerk ein Halbkreis, der Zeiger zeigt den freien Platz
Procedure FlyFuel(w.f, h.f)
  Protected i, k, cell.f, r.f, x.f, y.f, a.f, ink.l = RGB(240, 240, 232), v.f, color.l
  If gDrvCount = 0 : ProcedureReturn : EndIf
  cell = w / gDrvCount : r = h - 26 : If r > cell * 0.44 : r = cell * 0.44 : EndIf : y = r + 4 + (h - 26 - r) / 2
  For i = 0 To gDrvCount - 1
    x = (i + 0.5) * cell : v = 100 - gDrvUsed(i) : color = DriveColor(gDrvUsed(i), RGB(80, 170, 80))
    AUI::PathMove(x - r, y + 4) : AUI::PathLine(x - r, y) : AUI::PathArc(x, y, r, -90, 180) : AUI::PathLine(x + r, y + 4) : AUI::PathClose() : AUI::PathFill(RGB(18, 19, 20))
    AUI::PathArc(x, y, r * 0.86, -86, 18) : AUI::PathStroke(RGB(214, 50, 36), r * 0.07)
    For k = 0 To 8 : a = Radian(k * 21.5 - 86) : AUI::PaintLine(x + Sin(a) * r * 0.74, y - Cos(a) * r * 0.74, x + Sin(a) * r * 0.9, y - Cos(a) * r * 0.9, ink, 1 + 0.6 * Every(k, 4)) : Next
    Put(x - r * 0.84, y - r * 0.26, 16, 13, "E", ink, 0, 9.5, gFontUi) : Put(x + r * 0.84 - 16, y - r * 0.26, 16, 13, "F", ink, AUI::#Text_Right, 9.5, gFontUi)
    Put(x - 20, y - r * 0.5, 40, 16, gDrvName(i), ink, AUI::#Text_Center, 12, gFontSemi)
    a = Radian(v * 1.72 - 86) : AUI::PaintLine(x, y, x + Sin(a) * r * 0.82, y - Cos(a) * r * 0.82, RGB(255, 255, 255), 2) : AUI::PaintCircle(x, y, 5, RGB(90, 92, 88), 0)
    PutFit(i * cell, y + 6, cell, 17, gDrvFree(i) + Tr(" free"), Mix(th\text, color, Bool(gDrvUsed(i) >= 90) * 0.7), AUI::#Text_Center, 10.5, gFontSemi)
  Next
EndProcedure

; mechanische Zählwerke
Procedure FlyCounter(w.f, h.f)
  Protected i, k, cell.f = w / 4, name.s, value.s, x.f, dw.f, n
  If *gLast = 0 : ProcedureReturn : EndIf
  For i = 0 To 3
    Select i
      Case 0 : name = Tr("PROCESSES") : value = RSet(Str(*gLast\processes), 4, "0")
      Case 1 : name = "THREADS" : value = RSet(Str(*gLast\threads), 5, "0")
      Case 2 : name = "HANDLES" : value = RSet(Str(*gLast\handles), 6, "0")
      Default : name = Tr("HOURS") : value = RSet(Str(*gLast\uptime / 3600), 4, "0") + RSet(Str((*gLast\uptime % 3600) / 60), 2, "0")
    EndSelect
    n = Len(value) : dw = (cell - 16) / n : If dw > 15 : dw = 15 : EndIf : x = i * cell + (cell - dw * n) / 2
    Put(i * cell, 0, cell, 13, name, th\text, AUI::#Text_Center, 9.5, gFontSemi)
    AUI::PaintBox(x - 3, 14, dw * n + 6, h - 15, RGB(60, 62, 58), 2, 0)
    For k = 1 To n
      AUI::PaintBox(x + (k - 1) * dw, 16, dw - 1, h - 19, Mix(RGB(20, 20, 20), RGB(236, 232, 220), Bool(i = 3 And k > 4)), 1, 0) : AUI::PaintBox(x + (k - 1) * dw, 16, dw - 1, (h - 19) * 0.3, RGBA(0, 0, 0, 70), 0, 0)
      Put(x + (k - 1) * dw - 2, 15, dw + 3, h - 18, Mid(value, k, 1), Mix(RGB(250, 250, 244), RGB(20, 20, 20), Bool(i = 3 And k > 4)), AUI::#Text_Center, dw * 0.98, gFontSemi)
    Next
  Next
EndProcedure

Procedure FlyPart(arg, w.f, h.f)
  Select arg
    Case #Fly_Pfd : FlyPfd(w, h)
    Case #Fly_Nav : FlyNav(w, h)
    Case #Fly_Engine : FlyEngine(w, h)
    Case #Fly_Panel : FlyPanel(w, h)
    Case #Fly_Hud : FlyHud(w, h)
    Case #Fly_Standby : FlyStandby(w, h)
    Case #Fly_Gauge0, #Fly_Gauge1 : FlyGauge(arg - #Fly_Gauge0, w, h)
    Case #Fly_Warn : FlyWarn(w, h)
    Case #Fly_Fuel : FlyFuel(w, h)
    Case #Fly_Counter : FlyCounter(w, h)
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Hintergrund

Procedure AirlinerBack(w.d, h.d)
  Protected i, k, x.d, y.d
  VGrad(0, 0, w, h, RGBA(122, 138, 152, 255), RGBA(84, 98, 112, 255))
  RandomSeed(61) : For i = 1 To 1200 : ShipFill(Random(w), Random(h), 1, 1, RGBA(255 * Rest(i, 2), 255 * Rest(i, 2), 255 * Rest(i, 2), 16)) : Next
  VGrad(0, 0, w, 56, RGBA(34, 38, 44, 255), RGBA(20, 23, 28, 255)) : ShipFill(0, 56, w, 5, RGBA(0, 0, 0, 90))
  ShipText(18, 15, 360, Tr("LONG-HAUL FLIGHT 470"), 20, 1, RGBA(236, 242, 248, 255), 0)
  ForEach gShipBox()
    With gShipBox()
      If \title = "M"                     ; das Bedienfeld mit Drehknöpfen
        RoundGrad(\x, \y, \w, \h, 6, RGBA(70, 80, 90, 255), RGBA(48, 56, 64, 255)) : RoundLine(\x + 0.5, \y + 0.5, \w - 1, \h - 1, 6, RGBA(20, 24, 28, 255), 1)
        For i = 0 To 5 : x = \x + \w * i / 5 : If i = 0 : x + 11 : ElseIf i = 5 : x - 11 : EndIf : Disc(x + 1, \y + \h / 2 + 2, 9, RGBA(0, 0, 0, 120)) : Ball(x, \y + \h / 2, 9, RGBA(180, 188, 196, 255), RGBA(40, 44, 50, 255), 0.4) : ShipFill(x - 0.8, \y + \h / 2 - 8, 1.6, 7, RGBA(255, 255, 255, 230)) : Next
      Else                                ; ein Bildschirm
        RoundGrad(\x + 1, \y + 3, \w, \h, 9, RGBA(0, 0, 0, 90), RGBA(0, 0, 0, 90)) : RoundGrad(\x, \y, \w, \h, 9, RGBA(66, 72, 80, 255), RGBA(38, 43, 50, 255)) : RoundLine(\x + 1, \y + 1, \w - 2, \h - 2, 8, RGBA(170, 182, 194, 90), 1)
        RoundGrad(\x + 8, \y + 8, \w - 16, \h - 16, 5, RGBA(5, 7, 10, 255), RGBA(0, 0, 0, 255)) : RoundLine(\x + 8, \y + 8, \w - 16, \h - 16, 5, RGBA(0, 0, 0, 255), 1.5)
        For i = 0 To 1 : For k = 0 To 1 : Slot(\x + 4.5 + i * (\w - 9), \y + 4.5 + k * (\h - 9), 2, 20 + 60 * i + 40 * k) : Next : Next
      EndIf
    EndWith
  Next
  ShipFill(0, h - 26, w, 26, RGBA(24, 28, 33, 255)) : ShipFill(0, h - 27, w, 1, RGBA(170, 182, 194, 110))
EndProcedure

; Wolke aus vielen weichen Kreisen
Procedure FlyCloud(x.d, y.d, s.d, light)
  Protected i, cx.d, cy.d, r.d
  For i = 1 To 16
    cx = x + (Random(200) - 100) / 100 * s : cy = y - Random(100) / 100 * s * 0.2 * (1 - Abs(cx - x) / s * 0.8) : r = s * (0.14 + Random(100) / 500)
    AddPathEllipse(cx, cy, r * 1.4, r * 0.62) : VectorSourceColor(RGBA(255, 255, 255, light)) : FillPath()
  Next
EndProcedure

Procedure TransportBack(w.d, h.d)
  Protected i, k, x.d, y.d, a.d, hor.d = h * 0.33, glass.d = gShipY, n.d
  RandomSeed(88)
  AddPathBox(0, 0, w, hor + 2) : VectorSourceLinearGradient(0, 0, 0, hor) : VectorSourceGradientColor(RGBA(24, 66, 124, 255), 0) : VectorSourceGradientColor(RGBA(70, 126, 180, 255), 0.55) : VectorSourceGradientColor(RGBA(196, 214, 222, 255), 1) : FillPath()
  AddPathBox(0, hor, w, h - hor) : VectorSourceLinearGradient(0, hor, 0, h * 0.62) : VectorSourceGradientColor(RGBA(150, 168, 170, 255), 0) : VectorSourceGradientColor(RGBA(84, 108, 82, 255), 0.25) : VectorSourceGradientColor(RGBA(46, 66, 40, 255), 1) : FillPath()
  For k = 0 To 2                          ; Berge in der Ferne
    MovePathCursor(0, hor + 6 + k * 9) : x = 0
    While x <= w + 20 : AddPathLine(x, hor + 4 + k * 9 - Abs(Sin(x / (170 - k * 40) + k * 2) * (22 - k * 5)) - Sin(x / 37 + k) * 4 - Sin(x / 13 + k) * 2) : x + 8 : Wend
    AddPathLine(w + 20, hor + 40) : AddPathLine(0, hor + 40) : ClosePath()
    If k = 0 : VectorSourceColor(RGBA(132, 152, 166, 255)) : ElseIf k = 1 : VectorSourceColor(RGBA(100, 124, 126, 255)) : Else : VectorSourceColor(RGBA(80, 104, 88, 255)) : EndIf : FillPath()
  Next
  For i = 1 To 46                         ; Felder, nach vorn größer
    y = hor + 40 + Random(1000) / 1000 * (h * 0.24) : a = (y - hor) * 0.9 : x = Random(w) : MovePathCursor(x, y) : AddPathLine(x + a, y - a * 0.05) : AddPathLine(x + a * 1.2, y + a * 0.24) : AddPathLine(x + a * 0.1, y + a * 0.28) : ClosePath()
    If Rest(i, 3) = 0 : VectorSourceColor(RGBA(150, 150, 84, 70)) : ElseIf Rest(i, 3) = 1 : VectorSourceColor(RGBA(50, 84, 44, 90)) : Else : VectorSourceColor(RGBA(110, 130, 70, 70)) : EndIf : FillPath()
  Next
  MovePathCursor(w * 0.2, h * 0.7) : AddPathCurve(w * 0.4, h * 0.5, w * 0.5, h * 0.46, w * 0.62, hor + 34) : VectorSourceColor(RGBA(150, 186, 200, 150)) : StrokePath(6)      ; ein Fluss
  For i = 0 To 8 : FlyCloud(w * i / 8 + Random(60), hor * (0.3 + Random(60) / 100), 60 + Random(90), 26) : Next
  ; Rahmen der Scheiben
  For i = 0 To 1
    x = w * (0.235 + 0.53 * i) : k = 1 - 2 * i
    MovePathCursor(x - 15, 0) : AddPathLine(x + 15, 0) : AddPathLine(x + 15 - k * 34, glass) : AddPathLine(x - 15 - k * 34, glass) : ClosePath() : VectorSourceLinearGradient(x - 40, 0, x + 40, 0)
    VectorSourceGradientColor(RGBA(30, 34, 34, 255), 0) : VectorSourceGradientColor(RGBA(86, 92, 90, 255), 0.5) : VectorSourceGradientColor(RGBA(26, 29, 29, 255), 1) : FillPath()
    y = 60 : While y < glass - 10 : Disc(x - k * 34 * y / glass, y, 1.8, RGBA(14, 16, 16, 255)) : y + 34 : Wend
  Next
  VGrad(0, 0, w, 52, RGBA(44, 49, 47, 255), RGBA(30, 34, 33, 255)) : ShipFill(0, 52, w, 3, RGBA(0, 0, 0, 120))
  ShipText(18, 14, 360, Tr("AIRLIFT  /  HEAVY 17"), 20, 1, RGBA(196, 214, 190, 255), 0)
  RoundLine(gShipX - gShipW / 2 + 0.5, 60, gShipW - 1, glass - 72, 16, RGBA(160, 230, 200, 110), 2) : RoundGrad(gShipX - gShipW / 2, 60, gShipW, glass - 72, 16, RGBA(20, 50, 40, 74), RGBA(10, 30, 20, 108))      ; die Glasscheibe des Displays
  ; Instrumentenbrett
  MovePathCursor(0, glass + 12) : AddPathCurve(w * 0.2, glass - 14, w * 0.8, glass - 14, w, glass + 12) : AddPathLine(w, h) : AddPathLine(0, h) : ClosePath() : VectorSourceLinearGradient(0, glass - 14, 0, h) : VectorSourceGradientColor(RGBA(28, 31, 30, 255), 0) : VectorSourceGradientColor(RGBA(66, 72, 68, 255), 0.06) : VectorSourceGradientColor(RGBA(44, 49, 46, 255), 1) : FillPath()
  ForEach gShipBox()
    With gShipBox()
      RoundGrad(\x, \y, \w, \h, 7, RGBA(38, 42, 40, 255), RGBA(26, 29, 28, 255)) : RoundLine(\x + 0.5, \y + 0.5, \w - 1, \h - 1, 7, RGBA(98, 106, 100, 255), 1)
      n = Int((\w - 40) / 46)             ; Tasten rund um den Bildschirm
      For i = 0 To n - 1 : x = \x + 20 + (\w - 40) * (i + 0.5) / n - 9 : For k = 0 To 1 : y = \y + 2.5 + k * (\h - 12) : RoundGrad(x, y, 18, 7, 2, RGBA(150, 156, 150, 255), RGBA(84, 90, 86, 255)) : Next : Next
      ShipFill(\x + 9, \y + 12, \w - 18, \h - 24, RGBA(3, 12, 6, 255)) : AddPathBox(\x + 9, \y + 12, \w - 18, \h - 24) : VectorSourceColor(RGBA(0, 0, 0, 255)) : StrokePath(1.5)
    EndWith
  Next
  ShipFill(0, h - 25, w, 25, RGBA(20, 23, 22, 255)) : ShipFill(0, h - 26, w, 1, RGBA(120, 160, 120, 120))
EndProcedure

; das Zifferblatt eines Kerns
Procedure EngineerFace(x.d, y.d, r.d, name.s)
  Protected i, a.d, l.d, ink = RGBA(240, 240, 232, 255)
  Disc(x + 1, y + 2, r, RGBA(0, 0, 0, 90)) : Disc(x, y, r, RGBA(70, 72, 68, 255)) : Disc(x, y, r * 0.92, RGBA(18, 19, 20, 255))
  AddPathCircle(x, y, r * 0.8, 135, 324) : VectorSourceColor(RGBA(80, 170, 80, 255)) : StrokePath(r * 0.07) : AddPathCircle(x, y, r * 0.8, 324, 367) : VectorSourceColor(RGBA(230, 180, 40, 255)) : StrokePath(r * 0.07)
  AddPathCircle(x, y, r * 0.8, 7, 45) : VectorSourceColor(RGBA(214, 50, 36, 255)) : StrokePath(r * 0.07)
  For i = 0 To 10 : a = Radian(i * 27 - 135) : l = 0.62 - 0.06 * Every(i, 5) : MovePathCursor(x + Sin(a) * r * l, y - Cos(a) * r * l) : AddPathLine(x + Sin(a) * r * 0.76, y - Cos(a) * r * 0.76) : Next : VectorSourceColor(ink) : StrokePath(1)
  ShipText(x - r, y - r * 0.4, 2 * r, name, r * 0.24, 0, RGBA(240, 240, 232, 200), 1)
EndProcedure

Procedure EngineerBack(w.d, h.d)
  Protected i, k, x.d, y.d, r.d, c.CORECELL, name.s
  VGrad(0, 0, w, h, RGBA(196, 200, 184, 255), RGBA(170, 175, 158, 255))
  RandomSeed(71) : For i = 1 To 260 : x = Random(w) : y = Random(h) : MovePathCursor(x, y) : AddPathLine(x + Random(18) - 9, y + Random(6) - 3) : VectorSourceColor(RGBA(60, 60, 46, 26)) : StrokePath(0.6) : Next
  VGrad(0, 0, w, 52, RGBA(150, 156, 138, 255), RGBA(128, 134, 116, 255)) : ShipFill(0, 52, w, 2, RGBA(70, 74, 60, 255))
  ShipText(20, 13, 380, Tr("FLIGHT ENGINEER  747"), 21, 1, RGBA(34, 38, 32, 255), 0)
  ForEach gShipBox()
    With gShipBox()
      ShipFill(\x + 2, \y + 3, \w, \h, RGBA(40, 40, 30, 70)) : RoundGrad(\x, \y, \w, \h, 4, RGBA(218, 221, 206, 255), RGBA(198, 202, 186, 255)) : RoundLine(\x + 0.5, \y + 0.5, \w - 1, \h - 1, 4, RGBA(110, 114, 98, 255), 1) : RoundLine(\x + 2, \y + 2, \w - 4, \h - 4, 3, RGBA(255, 255, 246, 150), 1)
      For i = 0 To 1 : For k = 0 To 1 : Slot(\x + 9 + i * (\w - 18), \y + 9 + k * (\h - 18), 3.6, 25 + 65 * i + 40 * k) : Next : Next
      If \title = "S"                     ; ein Einsatz für Diagramme und Tabelle
        ShipFill(\x + 16, \y + 16, \w - 32, \h - 32, RGBA(250, 249, 240, 255)) : AddPathBox(\x + 16, \y + 16, \w - 32, \h - 32) : VectorSourceColor(RGBA(90, 94, 80, 255)) : StrokePath(1.4)
      ElseIf \title                       ; Beschriftung in einer Linie, wie auf den echten Tafeln
        FaceFont(gShipFaceBold, 12) : x = FaceWidth(\title) + 16 : MovePathCursor(\x + 22, \y + 22) : AddPathLine(\x + 22, \y + 14) : AddPathLine(\x + \w / 2 - x / 2, \y + 14) : MovePathCursor(\x + \w / 2 + x / 2, \y + 14) : AddPathLine(\x + \w - 22, \y + 14) : AddPathLine(\x + \w - 22, \y + 22)
        VectorSourceColor(RGBA(40, 44, 36, 255)) : StrokePath(1.5) : ShipText(\x, \y + 6, \w, \title, 12, 1, RGBA(34, 38, 32, 255), 1)
      EndIf
    EndWith
  Next
  If FindMapElement(gPlace(), Str(gCores))      ; je Kern ein Zifferblatt
    For i = 0 To ArraySize(gCoreAt())
      CoreCell(i, gPlace()\w, gPlace()\h, @c) : r = (c\bottom - c\top) / 2 - 2 : If c\right - c\left < c\bottom - c\top : r = (c\right - c\left) / 2 - 2 : EndIf
      name = Str(i - 1) : If i = 0 : name = "ALL" : EndIf
      EngineerFace(gPlace()\x + (c\left + c\right) / 2, gPlace()\y + (c\top + c\bottom) / 2, r, name)
    Next
  EndIf
  ShipFill(0, h - 26, w, 26, RGBA(150, 156, 138, 255)) : ShipFill(0, h - 27, w, 1, RGBA(70, 74, 60, 255))
EndProcedure

Procedure FlyBack(w.d, h.d)
  Select th\ship
    Case #Ship_Airliner : AirlinerBack(w, h)
    Case #Ship_Transport : TransportBack(w, h)
    Default : EngineerBack(w, h)
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Anordnung

Procedure AirlinerLayout(w, h)
  Protected top = 114, low = h - 34, all = low - top, u = all * 0.52, x, y, cw, rw, lw, high
  BioHead(w, 400) : PlaceControl(gTheme, w - 372, 15, 250, 26) : PlaceControl(gPart(0)\handle, w - 116, 12, 102, 32)
  ShipBoxAdd(w * 0.2, 62, w * 0.6, 46, "M") : ShipPart(#Part_Fly, #Fly_Panel, #Live_Data, w * 0.2 + 24, 66, w * 0.6 - 48, 38)
  cw = w * 0.25 : ShipBoxAdd(14, top, cw, u, "") : ShipPart(#Part_Fly, #Fly_Pfd, #Live_Move, 24, top + 10, cw - 20, u - 20)
  x = 14 + cw + 8 : cw = w * 0.24 : ShipBoxAdd(x, top, cw, u, "") : ShipPart(#Part_Fly, #Fly_Nav, #Live_Data, x + 10, top + 10, cw - 20, u - 20)
  x + cw + 8 : cw = w * 0.2 : ShipBoxAdd(x, top, cw, u, "") : ShipPart(#Part_Fly, #Fly_Engine, #Live_Dial, x + 10, top + 10, cw - 20, u - 20)
  x + cw + 8 : rw = w - 14 - x : ShipBoxAdd(x, top, rw, u, "") : ShipChart(0, @gCpu, x, top, rw, u - 58, 9) : PlaceControl(gCores, x + 14, top + u - 66, rw - 28, 54)
  y = top + u + 8 : lw = w * 0.25 : ShipBoxAdd(14, y, lw, low - y, "") : ShipTabs(23, y + 9, lw - 18, low - y - 18)
  x = 14 + lw + 8 : cw = w * 0.47 : ShipBoxAdd(x, y, cw, low - y, "") : ShipTable(x + 12, y + 12, cw - 24, low - y - 23)
  x + cw + 8 : rw = w - 14 - x : high = (low - y - 8) / 2
  ShipBoxAdd(x, y, rw, high, "") : ShipChart(1, @gMem, x, y, rw, high, 9) : ShipBoxAdd(x, y + high + 8, rw, high, "") : ShipChart(2, @gNet, x, y + high + 8, rw, high, 9)
  PlaceControl(gBar, 0, h - 25, w, 22)
EndProcedure

Procedure TransportLayout(w, h)
  Protected low = h - 32, y = 66 + (low - 66) * 0.44, x, cw, rw, high, all
  BioHead(w, 400) : PlaceControl(gTheme, w - 372, 13, 250, 26) : PlaceControl(gPart(0)\handle, w - 116, 10, 102, 32) : PlaceControl(gStatus, 400, 19, w - 790, 17)
  gShipX = w / 2 : gShipW = w * 0.44 : gShipY = y
  ShipPart(#Part_Fly, #Fly_Hud, #Live_Move, gShipX - gShipW / 2 + 6, 66, gShipW - 12, y - 84)
  y + 8 : all = low - y : cw = w * 0.23
  ShipBoxAdd(14, y, cw, all, "") : ShipChart(0, @gCpu, 14, y, cw, all - 62, 12) : PlaceControl(gCores, 28, y + all - 72, cw - 28, 58)
  x = 14 + cw + 8 : cw = w * 0.4 : ShipBoxAdd(x, y, cw, all, "") : ShipTable(x + 14, y + 16, cw - 28, all - 31)
  x + cw + 8 : cw = w * 0.17 : high = all * 0.32 : ShipBoxAdd(x, y, cw, high, "") : ShipPart(#Part_Fly, #Fly_Standby, #Live_Data, x + 14, y + 15, cw - 28, high - 30)
  ShipBoxAdd(x, y + high + 8, cw, all - high - 8, "") : ShipTabs(x + 11, y + high + 22, cw - 22, all - high - 36)
  x + cw + 8 : rw = w - 14 - x : high = (all - 8) / 2
  ShipBoxAdd(x, y, rw, high, "") : ShipChart(1, @gMem, x, y, rw, high, 11) : ShipBoxAdd(x, y + high + 8, rw, high, "") : ShipChart(2, @gNet, x, y + high + 8, rw, high, 11)
  PlaceControl(gBar, 0, h - 24, w, 22)
EndProcedure

Procedure EngineerLayout(w, h)
  Protected top = 62, low = h - 34, all = low - top, u = all * 0.54, lw = w * 0.4, cw = w * 0.33, x, y, rw, i, high, g
  BioHead(w, 420) : PlaceControl(gTheme, w - 372, 13, 250, 26) : PlaceControl(gPart(0)\handle, w - 116, 10, 102, 32) : PlaceControl(gStatus, 420, 19, w - 810, 17)
  ShipBoxAdd(14, top, lw, u, Tr("ENGINES 1-20  /  CORES")) : gShipBox()\title = ReplaceString(gShipBox()\title, "20", Str(ArraySize(gCoreAt())))
  PlaceControl(gCores, 26, top + 28, lw - 24, u - 38)
  x = 14 + lw + 8 : high = u * 0.52 : ShipBoxAdd(x, top, cw, high, Tr("MAIN GAUGES"))
  g = high - 36 : If g > (cw - 30) / 2 : g = (cw - 30) / 2 : EndIf
  For i = 0 To 1 : ShipPart(#Part_Fly, #Fly_Gauge0 + i, #Live_Dial, x + cw * (0.27 + 0.46 * i) - g / 2, top + 26 + (high - 34 - g) / 2, g, g) : Next
  y = top + high + 8 : high = u * 0.26 : ShipBoxAdd(x, y, cw, high, "") : ShipPart(#Part_Fly, #Fly_Warn, #Live_Data, x + 18, y + 8, cw - 36, high - 16)
  y + high + 8 : ShipBoxAdd(x, y, cw, top + u - y, "") : ShipPart(#Part_Fly, #Fly_Counter, #Live_Data, x + 18, y + (top + u - y) / 2 - 20, cw - 36, 40)
  x + cw + 8 : rw = w - 14 - x : high = (all - 16) / 3
  For i = 0 To 2 : y = top + i * (high + 8) : ShipBoxAdd(x, y, rw, high, "S") : ShipChart(i, KitChart(i), x, y, rw, high, 17) : Next
  y = top + u + 8 : rw = x - 8 - 14 : cw = w * 0.22 : high = (low - y) * 0.4
  ShipBoxAdd(14, y, cw, high, Tr("FUEL TANKS  /  DRIVES")) : ShipPart(#Part_Fly, #Fly_Fuel, #Live_Data, 28, y + 24, cw - 28, high - 30)
  ShipBoxAdd(14, y + high + 8, cw, low - y - high - 8, "S") : ShipTabs(30, y + high + 24, cw - 32, low - y - high - 40)
  ShipBoxAdd(14 + cw + 8, y, rw - cw - 8, low - y, "S") : ShipTable(14 + cw + 26, y + 20, rw - cw - 44, low - y - 38)
  PlaceControl(gBar, 0, h - 25, w, 22)
EndProcedure

Procedure FlyLayout(w, h)
  Select th\ship
    Case #Ship_Airliner : AirlinerLayout(w, h)
    Case #Ship_Transport : TransportLayout(w, h)
    Default : EngineerLayout(w, h)
  EndSelect
EndProcedure
