; Die drei Biohazard-Designs, jedes mit eigener Anordnung und eigenem Aussehen:
;   Hochsicherheitslabor  dunkelgrün: Petrischale mit einer Kultur je Kern, vier Tanks mit blubbernder Flüssigkeit
;   Chemiebunker          olivgrüner Stahl: Druckmesser, Fässer für die Laufwerke, Alarmstufen, Verläufe in einer Reihe unten
;   Erreger-Scanner       hell: ein rotierendes Virus mit einem Stachel je Kern, sechseckige Kacheln, ein DNA-Strang für den Speicher
; Teile, Hintergrundbild und Animation kommen aus SysMonPB_Ship.pbi. Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.

Enumeration
  #Bio_Dish
  #Bio_Tank0                              ; CPU, Speicher, empfangen, gesendet
  #Bio_Tank1
  #Bio_Tank2
  #Bio_Tank3
  #Bio_Gauge0                             ; CPU, Speicher
  #Bio_Gauge1
  #Bio_Barrels
  #Bio_Alarm
  #Bio_Hexes
  #Bio_Virus
  #Bio_Dna
EndEnumeration

#Spikes = 60

Global Dim gTankX.f(3), gTankY.f, gTankW.f, gTankH.f

; ---------------------------------------------------------------- Anzeigen

Procedure.f Fraction(v.f)
  ProcedureReturn v - Int(v)
EndProcedure

Procedure.l Mix(a.l, b.l, part.f)
  ProcedureReturn RGB(Red(a) + (Red(b) - Red(a)) * part, Green(a) + (Green(b) - Green(a)) * part, Blue(a) + (Blue(b) - Blue(a)) * part)
EndProcedure

; je Kern eine Kultur, sie wächst mit der Last. Die Schale selbst steht im Hintergrund
Procedure BioDish(w.f, h.f)
  Protected i, k, n = ArraySize(gCoreAt()), r.f = w / 2, a.f, d.f, x.f, y.f, size.f, color.l, b.f
  For i = 1 To n
    a = Radian(i * 137.508) : d = r * 0.8 * Sqr((i - 0.4) / n)
    x = r + Sin(a) * d : y = r - Cos(a) * d
    size = r * (0.045 + 0.13 * gCoreAt(i) / 100) * (1 + 0.05 * Sin(gAnim * 2 + i)) : color = LoadColor(gCoreAt(i), th\series[(i - 1) % 5])
    AUI::PaintCircle(x, y, size * 1.7, Fade(color, 34), 0) : AUI::PaintCircle(x, y, size * 1.25, Fade(color, 70), 0)
    For k = 0 To 5                        ; ausgefranster Rand
      b = Radian(k * 60 + i * 23 + gAnim * 9) : AUI::PaintCircle(x + Sin(b) * size * 0.8, y + Cos(b) * size * 0.8, size * 0.42, Fade(color, 150), 0)
    Next
    AUI::PaintCircle(x, y, size * 0.85, color, 0) : AUI::PaintCircle(x - size * 0.2, y - size * 0.25, size * 0.3, RGBA(255, 255, 255, 90), 0)
    Put(x - 14, y + size * 0.9, 28, 11, Str(i - 1), Fade(th\text, 170), AUI::#Text_Center, 8, gFontUi)
  Next
EndProcedure

; Glasröhre mit Flüssigkeit; Deckel und Boden stehen im Hintergrund
Procedure BioTank(arg, w.f, h.f)
  Protected i, v.f = gDialAt(arg), color.l = th\series[arg], top.f, bottom.f = h - 3, y.f, x.f, p.f, r.f, text.s
  If arg < 2 : color = LoadColor(v, color) : EndIf
  top = bottom - (h - 10) * v / 100 - 3
  If top < bottom - 6
    AUI::PaintClip(3, 0, w - 6, h)
    AUI::PathMove(3, bottom) : AUI::PathLine(3, top + Sin(gAnim * 2) * 1.5)       ; die Oberfläche schwappt
    AUI::PathCurve(w * 0.35, top - 4 - 2 * Sin(gAnim * 2.6), w * 0.65, top + 4 + 2 * Sin(gAnim * 2.6), w - 3, top - Sin(gAnim * 2) * 1.5)
    AUI::PathLine(w - 3, bottom) : AUI::PathClose() : AUI::PathFill(Fade(color, 150))
    AUI::PaintBox(3, top + (bottom - top) * 0.5, w - 6, (bottom - top) * 0.5, Fade(color, 50), 0, 0)
    For i = 0 To 8
      p = Fraction(gAnim * (0.12 + Rest(i, 4) * 0.05) + i * 0.37) : y = bottom - (bottom - top) * p : r = 1.5 + Rest(i, 3) * 1.3
      If y > top + r + 2 : AUI::PaintCircle(w * (0.16 + 0.085 * i) + Sin(gAnim * 3 + i) * 3, y, r, RGBA(255, 255, 255, 120), 1) : EndIf
    Next
    AUI::PaintClip(0, 0, w, h)
  EndIf
  For i = 1 To 9 : AUI::PaintLine(w - 4 - 6 - 5 * Bool(i = 5), h * i / 10, w - 4, h * i / 10, Fade(th\text, 130), 1) : Next      ; Messstriche
  AUI::PaintBox(w * 0.14, 4, w * 0.09, h - 8, RGBA(255, 255, 255, 34), 3, 0)      ; Glanz
  If arg < 2 : text = Str(Round(gDialWant(arg), #PB_Round_Nearest)) + " %" : ElseIf *gLast : If arg = 2 : text = Rate(*gLast\netin) : Else : text = Rate(*gLast\netout) : EndIf : EndIf
  AUI::PaintBox(3, h * 0.42, w - 6, 24, RGBA(4, 14, 6, 190), 4, 0) : r = 15 : If arg > 1 : r = 11 : EndIf
  If Wide(text, 0, r, gFontSemi) > w - 10 : r = r * (w - 10) / Wide(text, 0, r, gFontSemi) : EndIf
  Put(3, h * 0.42, w - 6, 23, text, color, AUI::#Text_Center, r, gFontSemi)
EndProcedure

; Druckmesser, 0 bis 100
Procedure BioGauge(arg, w.f, h.f)
  Protected i, x.f = w / 2, y.f = h / 2, r.f = h / 2 - 3, a.f, v.f = gDialAt(arg), ink.l = RGB(34, 32, 24), l.f
  AUI::PaintCircle(x + 1, y + 2, r + 2, RGBA(0, 0, 0, 120), 0) : AUI::PaintCircle(x, y, r, RGB(96, 98, 82), 0) : AUI::PaintCircle(x, y, r * 0.93, RGB(40, 42, 32), 0)
  AUI::PaintCircle(x, y, r * 0.88, RGB(226, 220, 192), 0) : AUI::PaintCircle(x, y + r * 0.1, r * 0.72, RGBA(255, 255, 255, 30), 0)
  AUI::PathArc(x, y, r * 0.78, -135, 189) : AUI::PathStroke(RGB(98, 130, 62), r * 0.08)
  AUI::PathArc(x, y, r * 0.78, 54, 43) : AUI::PathStroke(RGB(226, 176, 30), r * 0.08)
  AUI::PathArc(x, y, r * 0.78, 97, 38) : AUI::PathStroke(RGB(200, 50, 30), r * 0.08)
  For i = 0 To 20
    a = Radian(i * 13.5 - 135) : l = 0.7 - 0.07 * Every(i, 4)
    AUI::PaintLine(x + Sin(a) * r * l, y - Cos(a) * r * l, x + Sin(a) * r * 0.82, y - Cos(a) * r * 0.82, ink, 1 + Every(i, 4))
    If i % 4 = 0 : Put(x + Sin(a) * r * 0.5 - 14, y - Cos(a) * r * 0.5 - 7, 28, 14, Str(i * 5), ink, AUI::#Text_Center, r * 0.13, gFontUi) : EndIf
  Next
  Put(x - r, y + r * 0.2, 2 * r, r * 0.2, StringField("CPU,RAM", arg + 1, ","), ink, AUI::#Text_Center, r * 0.15, gFontSemi)
  Put(x - r, y + r * 0.46, 2 * r, r * 0.26, Num(gDialWant(arg), 0) + " %", ink, AUI::#Text_Center, r * 0.21, gFontSemi)
  a = Radian(v * 2.7 - 135)
  AUI::PaintLine(x - Sin(a) * r * 0.18 + 1, y + Cos(a) * r * 0.18 + 2, x + Sin(a) * r * 0.74 + 1, y - Cos(a) * r * 0.74 + 2, RGBA(0, 0, 0, 70), 3)
  AUI::PaintLine(x - Sin(a) * r * 0.18, y + Cos(a) * r * 0.18, x + Sin(a) * r * 0.74, y - Cos(a) * r * 0.74, RGB(176, 34, 20), 2.6)
  AUI::PaintCircle(x, y, r * 0.09, RGB(60, 58, 46), 0) : AUI::PaintCircle(x - 1, y - 1, r * 0.04, RGB(160, 156, 134), 0)
EndProcedure

; ein Fass je Laufwerk, höchstens vier. Die Marke an der Seite zeigt, wie voll es ist
Procedure BioBarrels(w.f, h.f)
  Protected i, k, n, x.f, bw.f, bh.f, y.f, v.f, color.l, body.l, shade.f, high.f
  If *gLast = 0 : ProcedureReturn : EndIf
  ForEach *gLast\drives() : If *gLast\drives()\total > 0 : n + 1 : EndIf : Next
  If n > 4 : n = 4 : EndIf : If n = 0 : ProcedureReturn : EndIf
  bw = w / n - 14 : If bw > h * 0.62 : bw = h * 0.62 : EndIf : bh = h - 34 : y = 4
  ForEach *gLast\drives()
    If *gLast\drives()\total <= 0 : Continue : EndIf
    v = (*gLast\drives()\total - *gLast\drives()\free) * 100.0 / *gLast\drives()\total
    color = RGB(130, 200, 90) : If v >= 98 : color = RGB(255, 70, 40) : ElseIf v >= 90 : color = RGB(255, 190, 40) : EndIf
    x = w * (i + 0.5) / n - bw / 2 : body = RGB(92, 104, 58) : If i & 1 : body = RGB(196, 150, 28) : EndIf
    AUI::PaintBox(x + 3, y + 4, bw, bh, RGBA(0, 0, 0, 110), 7, 0)
    For k = 0 To 11                       ; gewölbtes Blech aus zwölf Streifen
      shade = Sin(Radian(20 + k * 13)) : shade = 0.42 + 0.62 * shade * shade
      If shade > 1 : shade = 1 : EndIf
      AUI::PaintBox(x + k * bw / 12, y + 3 * Bool(k = 0 Or k = 11), bw / 12 + 0.6, bh - 6 * Bool(k = 0 Or k = 11), Mix(RGB(16, 18, 10), body, shade), 0, 0)
    Next
    For k = 0 To 3 : AUI::PaintBox(x - 2, y + bh * k / 3 - 2.5 * Bool(k > 0) - 2 * Bool(k = 3), bw + 4, 5, Mix(RGB(20, 22, 14), body, 0.75), 2, 0) : AUI::PaintBox(x - 2, y + bh * k / 3 - 2.5 * Bool(k > 0) - 2 * Bool(k = 3), bw + 4, 1.4, RGBA(255, 255, 230, 70), 1, 0) : Next
    high = bh / 3 - 12                    ; Aufkleber
    AUI::PaintBox(x + bw * 0.12, y + bh / 3 + 6, bw * 0.56, high, RGB(236, 230, 206), 2, 0)
    Put(x + bw * 0.12, y + bh / 3 + 6, bw * 0.56, high * 0.56, Left(*gLast\drives()\name, 2), RGB(30, 28, 20), AUI::#Text_Center, high * 0.42, gFontSemi)
    Put(x + bw * 0.12, y + bh / 3 + 6 + high * 0.5, bw * 0.56, high * 0.42, Str(Round(v, #PB_Round_Nearest)) + " %", RGB(150, 30, 18), AUI::#Text_Center, high * 0.27, gFontSemi)
    AUI::PaintBox(x + bw * 0.8, y + 9, bw * 0.1, bh - 18, RGB(14, 16, 8), 3, 0)      ; Standglas
    AUI::PaintBox(x + bw * 0.8 + 1.5, y + 9 + (bh - 18) * (1 - v / 100), bw * 0.1 - 3, (bh - 18) * v / 100, color, 2, 0)
    Put(x - 7, y + bh + 6, bw + 14, 18, GB(*gLast\drives()\free) + Tr(" free"), th\text, AUI::#Text_Center, 10, gFontUi)
    i + 1 : If i >= n : Break : EndIf
  Next
EndProcedure

; fünf Felder, 0 bis 4: je 20 % der höheren von CPU- und Speicherlast eins
Procedure BioAlarm(w.f, h.f)
  Protected i, v.f = gDialWant(0), level, cell.f = (w - 104) / 5, color.l
  If gDialWant(1) > v : v = gDialWant(1) : EndIf
  level = Int(v / 20) : If level > 4 : level = 4 : EndIf
  Put(0, 0, 100, h, Tr("ALARM LEVEL"), th\dim, AUI::#Text_Right, 10, gFontUi)
  For i = 0 To 4
    color = Mix(RGB(110, 190, 70), RGB(240, 190, 30), i / 2.0) : If i > 2 : color = Mix(RGB(240, 190, 30), RGB(230, 50, 30), (i - 2) / 2.0) : EndIf
    AUI::PaintBox(108 + i * cell, 0, cell - 4, h, RGB(16, 18, 10), 3, 0)
    If i <= level : AUI::PaintBox(110 + i * cell, 2, cell - 8, h - 4, color, 2, 0) : Else : AUI::PaintBox(110 + i * cell, 2, cell - 8, h - 4, Mix(RGB(16, 18, 10), color, 0.18), 2, 0) : EndIf
    Put(108 + i * cell, 0, cell - 4, h, Str(i), Mix(color, RGB(10, 10, 4), Bool(i <= level) * 0.9), AUI::#Text_Center, 12, gFontSemi)
  Next
EndProcedure

Procedure BioHexes(w.f, h.f)
  Protected i, cell.f = w / 8, name.s, value.s, color.l, c.f, size.f, k, pass, x.f, r.f = h / 2 - 1
  If *gLast = 0 : ProcedureReturn : EndIf
  For i = 0 To 7
    color = th\series[1]
    Select i
      Case 0 : name = "CPU" : value = Num(gDialWant(0), 1) + " %" : color = LoadColor(gDialWant(0), th\accent)
      Case 1 : name = Tr("MEMORY") : value = Num(gDialWant(1), 0) + " %" : color = LoadColor(gDialWant(1), th\accent)
      Case 2 : name = Tr("RECEIVED") : value = Rate(*gLast\netin)
      Case 3 : name = Tr("SENT") : value = Rate(*gLast\netout)
      Case 4 : name = Tr("PROCESSES") : value = Str(*gLast\processes) : color = th\series[2]
      Case 5 : name = "THREADS" : value = Str(*gLast\threads) : color = th\series[2]
      Case 6 : name = "HANDLES" : value = Str(*gLast\handles) : color = th\series[2]
      Default : name = Tr("UPTIME") : value = Uptime(*gLast\uptime) : color = th\series[4]
    EndSelect
    x = i * cell + 3 : c = h * 0.29
    For pass = 0 To 1                     ; langgestrecktes Sechseck
      AUI::PathMove(x + 1, h / 2) : AUI::PathLine(x + c, 1) : AUI::PathLine(x + cell - 6 - c, 1) : AUI::PathLine(x + cell - 7, h / 2) : AUI::PathLine(x + cell - 6 - c, h - 1) : AUI::PathLine(x + c, h - 1) : AUI::PathClose()
      If pass = 0 : AUI::PathFill(RGB(255, 255, 255)) : Else : AUI::PathStroke(color, 1.6) : EndIf
    Next
    Put(x + c * 0.6, h * 0.13, cell - 6 - c * 1.2, 14, name, th\dim, AUI::#Text_Center, 9.5, gFontUi)
    size = 18 : While size > 10 And Wide(value, 0, size, gFontSemi) > cell - 10 - c : size - 1 : Wend
    Put(x + c * 0.5, h * 0.36, cell - 6 - c, h * 0.48, value, color, AUI::#Text_Center, size, gFontSemi)
  Next
EndProcedure

; das Virus dreht sich; jeder Stachel gehört zu einem Kern, unter Last wird er länger und rot
Procedure BioVirus(w.f, h.f)
  Protected i, n = ArraySize(gCoreAt()), core, r.f, cx.f = w / 2, cy.f = h / 2, pass, a.f, x.f, y.f, z.f, d.f, turn.f = gAnim * 0.35, tx.f, ty.f, tz.f, l.f, color.l, load.f, sx.f, sy.f, k.f
  If n < 1 : ProcedureReturn : EndIf
  r = h * 0.27 : If w < h : r = w * 0.27 : EndIf
  For pass = 0 To 1                       ; erst die hinteren Stacheln, dann die Hülle, dann die vorderen
    If pass
      AUI::PaintCircle(cx, cy, r * 1.05, Fade(th\series[1], 40), 0) : AUI::PaintCircle(cx, cy, r, Mix(th\series[1], RGB(8, 40, 50), 0.35), 0)
      AUI::PaintCircle(cx - r * 0.1, cy - r * 0.12, r * 0.82, Fade(Mix(th\series[1], RGB(255, 255, 255), 0.1), 150), 0) : AUI::PaintCircle(cx - r * 0.24, cy - r * 0.28, r * 0.5, Fade(Mix(th\series[1], RGB(255, 255, 255), 0.4), 110), 0)
      AUI::PaintCircle(cx - r * 0.36, cy - r * 0.42, r * 0.2, RGBA(255, 255, 255, 90), 0)
    EndIf
    For i = 0 To #Spikes - 1              ; gleichmäßig auf der Kugel verteilt
      y = 1 - (i + 0.5) * 2 / #Spikes : d = Sqr(1 - y * y) : a = i * 2.39996 : x = Cos(a) * d : z = Sin(a) * d
      tx = x * Cos(turn) + z * Sin(turn) : tz = z * Cos(turn) - x * Sin(turn) : ty = y * 0.94 - tz * 0.34 : tz = tz * 0.94 + y * 0.34
      If Bool(tz >= 0) <> pass : Continue : EndIf
      core = i % n + 1 : load = gCoreAt(core) : color = Mix(RGB(236, 150, 84), th\red, load / 100)
      If pass = 0 : color = Mix(color, RGB(240, 246, 245), 0.5) : EndIf
      l = 1.2 + 0.5 * load / 100 : k = 1 + 0.16 * tz
      sx = cx + tx * r * l * k : sy = cy + ty * r * l * k
      AUI::PaintLine(cx + tx * r * 0.96, cy + ty * r * 0.96, sx, sy, color, r * 0.035 * k)
      AUI::PaintCircle(sx, sy, r * 0.075 * k, color, 0) : If pass : AUI::PaintCircle(sx - r * 0.02, sy - r * 0.025, r * 0.025, RGBA(255, 255, 255, 150), 0) : EndIf
    Next
  Next
  Put(9, 5, w * 0.5, 15, Tr("SPECIMEN: CPU"), th\dim, 0, 9.5, gFontUi) : Put(9, 19, w * 0.4, 20, Num(gDialWant(0), 1) + " %", LoadColor(gDialWant(0), th\text), 0, 14, gFontSemi)
EndProcedure

; der Strang ist so weit gefärbt, wie der Speicher belegt ist
Procedure BioDna(w.f, h.f)
  Protected i, n = Int((h - 44) / 9), y.f, a.f, x1.f, x2.f, r.f = w / 2 - 9, on, color.l, other.l, v.f = gDialAt(1), front
  For i = 0 To n
    y = h - 40 - i * 9 : a = i * 0.36 + gAnim * 0.9 : x1 = w / 2 + Sin(a) * r : x2 = w / 2 - Sin(a) * r : front = Bool(Cos(a) > 0)
    on = Bool(i * 100 / n <= v) : color = RGB(200, 212, 212) : other = color
    If on : color = LoadColor(v, th\accent) : other = th\series[1] : EndIf
    AUI::PaintLine(x1, y, w / 2, y, Fade(color, 150), 2) : AUI::PaintLine(w / 2, y, x2, y, Fade(other, 150), 2)
    If front : AUI::PaintCircle(x2, y, 3, other, 0) : AUI::PaintCircle(x1, y, 4.4, color, 0) : Else : AUI::PaintCircle(x1, y, 3, color, 0) : AUI::PaintCircle(x2, y, 4.4, other, 0) : EndIf
  Next
  Put(0, h - 28, w, 13, "RAM", th\dim, AUI::#Text_Center, 9.5, gFontUi) : Put(0, h - 16, w, 15, Str(Round(gDialWant(1), #PB_Round_Nearest)) + " %", th\text, AUI::#Text_Center, 12, gFontSemi)
EndProcedure

Procedure BioPart(arg, w.f, h.f)
  Select arg
    Case #Bio_Dish : BioDish(w, h)
    Case #Bio_Tank0 To #Bio_Tank3 : BioTank(arg - #Bio_Tank0, w, h)
    Case #Bio_Gauge0, #Bio_Gauge1 : BioGauge(arg - #Bio_Gauge0, w, h)
    Case #Bio_Barrels : BioBarrels(w, h)
    Case #Bio_Alarm : BioAlarm(w, h)
    Case #Bio_Hexes : BioHexes(w, h)
    Case #Bio_Virus : BioVirus(w, h)
    Case #Bio_Dna : BioDna(w, h)
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Hintergrund

; das Zeichen für Biogefahr, nach den Verhältnissen der Norm. back muss die Farbe des Grundes sein, damit werden die Lücken gemalt
Procedure BioSign(x.d, y.d, r.d, color, back)
  Protected k, u.d = r / 26, a.d
  For k = 0 To 2 : a = Radian(k * 120) : AddPathCircle(x + Sin(a) * 11 * u, y - Cos(a) * 11 * u, 15 * u) : VectorSourceColor(color) : FillPath() : Next
  For k = 0 To 2 : a = Radian(k * 120) : AddPathCircle(x + Sin(a) * 15 * u, y - Cos(a) * 15 * u, 10.5 * u) : VectorSourceColor(back) : FillPath() : Next
  For k = 0 To 2                          ; der Ring, nur innerhalb der Ausschnitte
    a = Radian(k * 120) : SaveVectorState()
    AddPathCircle(x + Sin(a) * 15 * u, y - Cos(a) * 15 * u, 9.5 * u) : ClipPath() : AddPathCircle(x, y, 12.7 * u) : VectorSourceColor(color) : StrokePath(3.5 * u)
    RestoreVectorState()
  Next
  AddPathCircle(x, y, 3 * u) : VectorSourceColor(back) : FillPath()
  For k = 0 To 2 : a = Radian(k * 120) : MovePathCursor(x, y) : AddPathLine(x + Sin(a) * 6 * u, y - Cos(a) * 6 * u) : VectorSourceColor(back) : StrokePath(1.1 * u) : Next
EndProcedure

; schräge Streifen in Schwarz und Gelb
Procedure BioStripes(x.d, y.d, w.d, h.d, a, b)
  Protected p.d = x - h
  SaveVectorState() : AddPathBox(x, y, w, h) : ClipPath() : ShipFill(x, y, w, h, a)
  While p < x + w : MovePathCursor(p, y + h) : AddPathLine(p + h, y) : AddPathLine(p + h * 2, y) : AddPathLine(p + h, y + h) : ClosePath() : p + 2 * h : Wend
  VectorSourceColor(b) : FillPath() : RestoreVectorState()
EndProcedure

; Totenkopf im roten Rhombus, das Zeichen für Gift
Procedure BioSkull(x.d, y.d, r.d)
  Protected i, ink = RGBA(24, 22, 18, 255), paper = RGBA(240, 236, 220, 255)
  MovePathCursor(x, y - r) : AddPathLine(x + r, y) : AddPathLine(x, y + r) : AddPathLine(x - r, y) : ClosePath() : VectorSourceColor(paper) : FillPath(#PB_Path_Preserve) : VectorSourceColor(RGBA(196, 36, 24, 255)) : StrokePath(r * 0.13)
  For i = -1 To 1 Step 2                  ; Knochen
    MovePathCursor(x - i * r * 0.42, y + r * 0.1) : AddPathLine(x + i * r * 0.42, y + r * 0.44) : VectorSourceColor(ink) : StrokePath(r * 0.09, #PB_Path_RoundEnd)
  Next
  AddPathCircle(x, y - r * 0.16, r * 0.33) : VectorSourceColor(ink) : FillPath()
  ShipFill(x - r * 0.17, y + r * 0.02, r * 0.34, r * 0.24, ink)
  For i = -1 To 1 Step 2 : AddPathCircle(x + i * r * 0.13, y - r * 0.12, r * 0.085) : VectorSourceColor(paper) : FillPath() : Next
  For i = -1 To 1 : ShipFill(x + i * r * 0.085 - r * 0.012, y + r * 0.13, r * 0.024, r * 0.12, paper) : Next
EndProcedure

Procedure LabPanel(x.d, y.d, w.d, h.d, title.s)
  Protected i
  SteamRound(x + 2, y + 4, w, h, 10) : VectorSourceColor(RGBA(0, 0, 0, 120)) : FillPath()
  SteamRound(x, y, w, h, 10) : VectorSourceLinearGradient(x, y - 1, x, y + h + 1)
  VectorSourceGradientColor(RGBA(96, 112, 96, 255), 0) : VectorSourceGradientColor(RGBA(46, 58, 48, 255), 0.5) : VectorSourceGradientColor(RGBA(76, 92, 78, 255), 1) : FillPath()
  SteamRound(x + 4, y + 4, w - 8, h - 8, 7) : VectorSourceLinearGradient(x, y, x, y + h)
  VectorSourceGradientColor(RGBA(12, 32, 17, 255), 0) : VectorSourceGradientColor(RGBA(6, 17, 9, 255), 1) : FillPath()
  For i = 1 To 3 : SteamRound(x + 4, y + 4, w - 8, h - 8, 7) : VectorSourceColor(RGBA(155, 227, 58, 16)) : StrokePath(i * 2) : Next
  If title
    AddPathCircle(x + 19, y + 18, 4.5) : VectorSourceColor(RGBA(155, 227, 58, 255)) : FillPath()
    ShipText(x + 30, y + 9, w - 50, title, 13, 1, RGBA(212, 247, 197, 255), 0)
  EndIf
EndProcedure

Procedure LabBack(w.d, h.d)
  Protected i, k, x.d, y.d, r.d, tx.d, ty.d, tw.d, th2.d
  RandomSeed(23)
  AddPathBox(0, 0, w, h) : VectorSourceLinearGradient(0, -1, 0, h + 1)
  VectorSourceGradientColor(RGBA(16, 34, 22, 255), 0) : VectorSourceGradientColor(RGBA(9, 22, 13, 255), 0.6) : VectorSourceGradientColor(RGBA(4, 11, 6, 255), 1) : FillPath()
  x = 0 : While x < w : ShipFill(x, 0, 1, h, RGBA(0, 0, 0, 70)) : ShipFill(x + 1, 0, 1, h, RGBA(150, 200, 150, 14)) : x + 74 : Wend      ; Kacheln
  y = 22 : While y < h : ShipFill(0, y, w, 1, RGBA(0, 0, 0, 70)) : ShipFill(0, y + 1, w, 1, RGBA(150, 200, 150, 14)) : y + 74 : Wend
  For i = 0 To 1
    AddPathBox(0, 0, w, h) : VectorSourceCircularGradient(w * (0.3 + i * 0.5), h * (0.3 + i * 0.5), w * 0.4)
    VectorSourceGradientColor(RGBA(120, 230, 40, 40), 0) : VectorSourceGradientColor(RGBA(60, 140, 30, 0), 1) : FillPath()
  Next
  ShipFill(0, 0, w, 52, RGBA(12, 20, 13, 255)) : BioStripes(0, 52, w, 7, RGBA(236, 200, 30, 255), RGBA(18, 20, 12, 255))
  BioSign(34, 28, 21, RGBA(236, 206, 40, 255), RGBA(12, 20, 13, 255))
  ShipText(66, 13, 420, Tr("CONTAINMENT LAB  /  LEVEL 4"), 19, 1, RGBA(236, 206, 40, 255), 0)
  ForEach gShipBox()
    With gShipBox()
      LabPanel(\x, \y, \w, \h, \title)
      If ListIndex(gShipBox()) = 0        ; die Petrischale
        r = gShipW : x = gShipX : y = gShipY
        For i = 4 To 1 Step -1 : AddPathCircle(x, y, r + i * 3) : VectorSourceColor(RGBA(155, 227, 58, 14)) : FillPath() : Next
        AddPathCircle(x, y, r + 5) : VectorSourceColor(RGBA(170, 200, 176, 150)) : FillPath() : AddPathCircle(x, y, r + 2) : VectorSourceColor(RGBA(24, 40, 26, 255)) : FillPath()
        AddPathCircle(x, y, r) : VectorSourceCircularGradient(x, y, r, -r * 0.3, -r * 0.3) : VectorSourceGradientColor(RGBA(74, 92, 40, 255), 0) : VectorSourceGradientColor(RGBA(40, 58, 24, 255), 0.7) : VectorSourceGradientColor(RGBA(24, 38, 16, 255), 1) : FillPath()
        For i = 1 To 3 : AddPathCircle(x, y, r * i / 4) : VectorSourceColor(RGBA(200, 255, 150, 22)) : StrokePath(1) : Next
        MovePathCursor(x - r, y) : AddPathLine(x + r, y) : MovePathCursor(x, y - r) : AddPathLine(x, y + r) : VectorSourceColor(RGBA(200, 255, 150, 22)) : StrokePath(1)
        AddPathCircle(x, y, r - 5, 200, 262) : VectorSourceColor(RGBA(255, 255, 255, 60)) : StrokePath(3)
      EndIf
    EndWith
  Next
  For i = 0 To 3                          ; die Tanks: Glas, Deckel, Boden, Schild
    tx = gTankX(i) : ty = gTankY : tw = gTankW : th2 = gTankH
    AddPathBox(tx, ty, tw, th2) : VectorSourceLinearGradient(tx - 1, 0, tx + tw + 1, 0)
    VectorSourceGradientColor(RGBA(150, 190, 160, 120), 0) : VectorSourceGradientColor(RGBA(20, 40, 26, 120), 0.16) : VectorSourceGradientColor(RGBA(10, 24, 14, 120), 0.7) : VectorSourceGradientColor(RGBA(140, 180, 150, 110), 1) : FillPath()
    For k = 0 To 1
      y = ty - 14 : If k : y = ty + th2 : EndIf
      SteamRound(tx - 5, y, tw + 10, 14, 4) : VectorSourceLinearGradient(tx - 6, 0, tx + tw + 6, 0)
      VectorSourceGradientColor(RGBA(50, 58, 52, 255), 0) : VectorSourceGradientColor(RGBA(190, 202, 192, 255), 0.35) : VectorSourceGradientColor(RGBA(120, 132, 122, 255), 0.6) : VectorSourceGradientColor(RGBA(44, 52, 46, 255), 1) : FillPath()
    Next
    ShipText(tx - 8, ty + th2 + 18, tw + 16, Tr(StringField("CPU,MEMORY,RECEIVE,SEND", i + 1, ",")), 10.5, 1, RGBA(212, 247, 197, 255), 1)
  Next
  ShipFill(0, h - 26, w, 26, RGBA(12, 20, 13, 255)) : ShipFill(0, h - 27, w, 1, RGBA(155, 227, 58, 130))
EndProcedure

Procedure BunkerPanel(x.d, y.d, w.d, h.d, title.s)
  Protected i, k
  ShipFill(x + 2, y + 4, w, h, RGBA(0, 0, 0, 90))
  AddPathBox(x, y, w, h) : VectorSourceLinearGradient(x, y - 1, x, y + h + 1) : VectorSourceGradientColor(RGBA(112, 118, 84, 255), 0) : VectorSourceGradientColor(RGBA(70, 75, 50, 255), 1) : FillPath()
  AddPathBox(x + 0.5, y + 0.5, w - 1, h - 1) : VectorSourceColor(RGBA(26, 28, 16, 255)) : StrokePath(1)
  ShipFill(x + 7, y + 7, w - 14, h - 14, RGBA(20, 23, 14, 255)) : ShipFill(x + 7, y + 7, w - 14, 3, RGBA(0, 0, 0, 120))
  For i = 0 To 1 : For k = 0 To 1 : AddPathCircle(x + 4 + i * (w - 8), y + 4 + k * (h - 8), 2) : VectorSourceColor(RGBA(30, 32, 20, 255)) : FillPath() : Next : Next
  If title
    BioStripes(x + 7, y + 7, w - 14, 20, RGBA(20, 23, 14, 255), RGBA(38, 42, 26, 255))
    ShipText(x + 16, y + 7, w - 32, title, 14, 0, RGBA(242, 194, 26, 255), 0)
  EndIf
EndProcedure

Procedure BunkerBack(w.d, h.d)
  Protected i, x.d, y.d, a.d, r.d
  RandomSeed(31)
  AddPathBox(0, 0, w, h) : VectorSourceLinearGradient(0, -1, 0, h + 1)
  VectorSourceGradientColor(RGBA(98, 104, 74, 255), 0) : VectorSourceGradientColor(RGBA(78, 84, 57, 255), 0.6) : VectorSourceGradientColor(RGBA(56, 60, 40, 255), 1) : FillPath()
  For i = 1 To 26                         ; Rost
    x = Random(w) : y = Random(h) : r = 14 + Random(60)
    AddPathCircle(x, y, r) : VectorSourceCircularGradient(x, y, r) : VectorSourceGradientColor(RGBA(120, 62, 22, 54), 0) : VectorSourceGradientColor(RGBA(110, 60, 26, 0), 1) : FillPath()
  Next
  For i = 1 To 420
    x = Random(w) : y = Random(h) : MovePathCursor(x, y) : AddPathLine(x + Random(30) - 15, y + Random(8) - 4)
    If i & 1 : VectorSourceColor(RGBA(20, 22, 10, 34)) : Else : VectorSourceColor(RGBA(200, 204, 160, 24)) : EndIf : StrokePath(0.5 + Random(10) / 10)
  Next
  ShipFill(0, 0, w, 54, RGBA(38, 42, 26, 255)) : BioStripes(0, 54, w, 9, RGBA(242, 194, 26, 255), RGBA(20, 20, 12, 255))
  BioSkull(32, 27, 22)
  ShipText(64, 11, 330, Tr("CHEMICAL DEPOT  C-7"), 25, 0, RGBA(230, 226, 196, 255), 0)
  ForEach gShipBox() : BunkerPanel(gShipBox()\x, gShipBox()\y, gShipBox()\w, gShipBox()\h, gShipBox()\title) : Next
  ShipFill(0, h - 26, w, 26, RGBA(20, 23, 14, 255))
EndProcedure

Procedure ScanBack(w.d, h.d)
  Protected i, k, x.d, y.d, r.d = 26, a.d, row
  RandomSeed(37)
  AddPathBox(0, 0, w, h) : VectorSourceLinearGradient(0, -1, 0, h + 1) : VectorSourceGradientColor(RGBA(247, 250, 249, 255), 0) : VectorSourceGradientColor(RGBA(222, 232, 231, 255), 1) : FillPath()
  y = 0 : While y < h + r                 ; Wabenmuster
    x = 0 : If row & 1 : x = r * 1.5 : EndIf
    While x < w + r
      For i = 0 To 2 : a = Radian(i * 60) : MovePathCursor(x + Cos(a) * r, y + Sin(a) * r) : AddPathLine(x + Cos(a + Radian(60)) * r, y + Sin(a + Radian(60)) * r) : Next
      VectorSourceColor(RGBA(14, 140, 140, 20)) : StrokePath(1)
      x + r * 3
    Wend
    y + r * 0.866 : row + 1
  Wend
  For i = 1 To 16                         ; Zellen, unscharf im Hintergrund
    x = Random(w) : y = 60 + Random(h - 60) : a = 20 + Random(46) : k = Random(1)
    AddPathCircle(x, y, a) : VectorSourceCircularGradient(x, y, a)
    If k : VectorSourceGradientColor(RGBA(217, 72, 28, 26), 0) : VectorSourceGradientColor(RGBA(217, 72, 28, 8), 0.7) : VectorSourceGradientColor(RGBA(217, 72, 28, 0), 1) : Else : VectorSourceGradientColor(RGBA(14, 140, 140, 28), 0) : VectorSourceGradientColor(RGBA(14, 140, 140, 9), 0.7) : VectorSourceGradientColor(RGBA(14, 140, 140, 0), 1) : EndIf : FillPath()
  Next
  ShipFill(0, 0, w, 54, RGBA(255, 255, 255, 235)) : ShipFill(0, 54, w, 3, RGBA(217, 72, 28, 255))
  BioSign(32, 28, 21, RGBA(217, 72, 28, 255), RGBA(255, 255, 255, 255))
  ShipText(64, 12, 330, Tr("PATHOGEN SCANNER"), 21, 1, RGBA(29, 50, 56, 255), 0)
  ForEach gShipBox()
    With gShipBox()
      For i = 5 To 1 Step -1 : SteamRound(\x - i, \y - i + 3, \w + 2 * i, \h + 2 * i, 9 + i) : VectorSourceColor(RGBA(40, 70, 78, 9)) : FillPath() : Next
      SteamRound(\x, \y, \w, \h, 9) : VectorSourceColor(RGBA(255, 255, 255, 244)) : FillPath(#PB_Path_Preserve) : VectorSourceColor(RGBA(190, 208, 208, 255)) : StrokePath(1)
      If \title = "V"                     ; Fadenkreuz des Mikroskops hinter dem Virus
        x = \x + \w / 2 : y = \y + \h / 2 : a = \h * 0.46 : If \w < \h : a = \w * 0.46 : EndIf
        AddPathCircle(x, y, a) : VectorSourceCircularGradient(x, y, a) : VectorSourceGradientColor(RGBA(214, 234, 233, 255), 0) : VectorSourceGradientColor(RGBA(240, 246, 246, 255), 1) : FillPath()
        For i = 0 To 71 : k = Every(i, 6) : MovePathCursor(x + Cos(Radian(i * 5)) * a * (0.965 - 0.03 * k), y + Sin(Radian(i * 5)) * a * (0.965 - 0.03 * k)) : AddPathLine(x + Cos(Radian(i * 5)) * a, y + Sin(Radian(i * 5)) * a) : Next
        VectorSourceColor(RGBA(14, 140, 140, 170)) : StrokePath(1) : AddPathCircle(x, y, a) : VectorSourceColor(RGBA(14, 140, 140, 120)) : StrokePath(1.2)
        For i = -1 To 1 Step 2 : MovePathCursor(x + i * a, y) : AddPathLine(x + i * a * 0.72, y) : MovePathCursor(x, y + i * a) : AddPathLine(x, y + i * a * 0.72) : Next : VectorSourceColor(RGBA(217, 72, 28, 200)) : StrokePath(1.6)
      EndIf
    EndWith
  Next
  ShipFill(0, h - 26, w, 26, RGBA(255, 255, 255, 235)) : ShipFill(0, h - 27, w, 1, RGBA(190, 208, 208, 255))
EndProcedure

Procedure BioBack(w.d, h.d)
  Select th\ship
    Case #Ship_Lab : LabBack(w, h)
    Case #Ship_Bunker : BunkerBack(w, h)
    Default : ScanBack(w, h)
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Anordnung

Procedure BioHead(w, titleWidth)
  PlaceControl(gTheme, w - 372, 14, 250, 26)
  ShipPart(#Part_Clock, 0, #Live_Data, w - 116, 11, 102, 32)
  PlaceControl(gStatus, titleWidth, 20, w - titleWidth - 390, 17)
EndProcedure

Procedure LabLayout(w, h)
  Protected top = 70, low = h - 38, all = low - top, u = all * 0.54, dw = w * 0.25, tw = w * 0.25, x, y, cw, high, i, s, cell.f
  BioHead(w, 500)
  ShipBoxAdd(14, top, dw, u, Tr("CORE CULTURES"))
  s = u - 48 : If s > dw - 36 : s = dw - 36 : EndIf
  gShipX = 14 + dw / 2 : gShipY = top + 32 + (u - 40) / 2 : gShipW = s / 2
  ShipPart(#Part_Bio, #Bio_Dish, #Live_Move, gShipX - s / 2, gShipY - s / 2, s, s)
  x = 14 + dw + 12
  ShipBoxAdd(x, top, tw, u, Tr("REACTION TANKS"))
  cell = (tw - 24) / 4 : gTankW = cell - 24 : gTankY = top + 50 : gTankH = u - 50 - 44
  For i = 0 To 3
    gTankX(i) = Int(x + 12 + i * cell + 12) : ShipPart(#Part_Bio, #Bio_Tank0 + i, #Live_Move, gTankX(i), gTankY, gTankW, gTankH)
  Next
  x + tw + 12 : cw = w - 14 - x : high = u * 0.56
  ShipBoxAdd(x, top, cw, high, "") : ShipChart(0, @gCpu, x, top, cw, high - 50, 8) : PlaceControl(gCores, x + 12, top + high - 56, cw - 24, 48)
  y = top + high + 10
  ShipBoxAdd(x, y, cw / 2 - 5, u - high - 10, "") : ShipChart(1, @gMem, x, y, cw / 2 - 5, u - high - 10, 8)
  ShipBoxAdd(x + cw / 2 + 5, y, cw / 2 - 5, u - high - 10, "") : ShipChart(2, @gNet, x + cw / 2 + 5, y, cw / 2 - 5, u - high - 10, 8)
  y = top + u + 12 : cw = w * 0.34
  ShipBoxAdd(14, y, cw, low - y, "") : ShipTabs(22, y + 8, cw - 16, low - y - 16)
  x = 14 + cw + 12 : ShipBoxAdd(x, y, w - 14 - x, low - y, "") : ShipTable(x + 12, y + 12, w - 14 - x - 24, low - y - 24)
  PlaceControl(gBar, 0, h - 25, w, 22)
EndProcedure

Procedure BunkerLayout(w, h)
  Protected top = 74, low = h - 36, all = low - top, c = all * 0.29, u = all - c - 12, lw = w * 0.235, cw = w * 0.5, x, y, high, i, g, rw, *c.CHART
  BioHead(w, 330)
  PlaceControl(gStatus, 330, 20, w - 330 - 390 - 330, 17)
  ShipPart(#Part_Bio, #Bio_Alarm, #Live_Data, w - 372 - 330, 13, 316, 28)
  high = u * 0.44 : ShipBoxAdd(14, top, lw, high, Tr("PRESSURE"))
  g = high - 46 : If g > (lw - 34) / 2 : g = (lw - 34) / 2 : EndIf
  For i = 0 To 1 : ShipPart(#Part_Bio, #Bio_Gauge0 + i, #Live_Dial, 14 + lw * (0.27 + 0.46 * i) - g / 2, top + 30 + (high - 40 - g) / 2, g, g) : Next
  y = top + high + 12 : ShipBoxAdd(14, y, lw, u - high - 12, "") : ShipTabs(23, y + 9, lw - 18, u - high - 30)
  x = 14 + lw + 12 : ShipBoxAdd(x, top, cw, u, "") : ShipTable(x + 14, top + 14, cw - 28, u - 28)
  x + cw + 12 : rw = w - 14 - x
  high = u * 0.45 : ShipBoxAdd(x, top, rw, high, Tr("STORED AGENTS")) : ShipPart(#Part_Bio, #Bio_Barrels, #Live_Data, x + 12, top + 32, rw - 24, high - 42)
  y = top + high + 12 : high = u * 0.27 : ShipBoxAdd(x, y, rw, high, Tr("FILTER BANK")) : PlaceControl(gCores, x + 12, y + 32, rw - 24, high - 42)
  y + high + 12 : ShipBoxAdd(x, y, rw, top + u - y, Tr("GAS LEVELS")) : ShipPart(#Part_Meter, 0, #Live_Dial, x + 14, y + 30, rw - 26, top + u - y - 40)
  y = top + u + 12 : cw = (w - 28 - 24) / 3
  For i = 0 To 2
    *c = @gCpu : If i = 1 : *c = @gMem : ElseIf i = 2 : *c = @gNet : EndIf
    ShipBoxAdd(14 + i * (cw + 12), y, cw, c, "") : ShipChart(i, *c, 14 + i * (cw + 12), y, cw, c, 9)
  Next
  PlaceControl(gBar, 0, h - 24, w, 22)
EndProcedure

Procedure ScanLayout(w, h)
  Protected top = 150, low = h - 38, all = low - top, tw = w * 0.4, cw = w * 0.25, x, y, high, i, rw, dna = 62, *c.CHART
  BioHead(w, 330)
  ShipPart(#Part_Bio, #Bio_Hexes, #Live_Data, 11, 68, w - 22, 72)
  ShipBoxAdd(14, top, tw, all, "") : ShipTable(24, top + 10, tw - 20, all - 20)
  x = 14 + tw + 12 : high = all * 0.5
  ShipBoxAdd(x, top, cw, high, "V") : ShipPart(#Part_Bio, #Bio_Virus, #Live_Move, x + 4, top + 4, cw - 8, high - 8)
  y = top + high + 10 : ShipBoxAdd(x, y, cw, 66, "") : PlaceControl(gCores, x + 8, y + 5, cw - 16, 58)
  y + 76 : ShipBoxAdd(x, y, cw, low - y, "") : ShipTabs(x + 6, y + 6, cw - 12, low - y - 12)
  x + cw + 12 : ShipBoxAdd(x, top, dna, all, "") : ShipPart(#Part_Bio, #Bio_Dna, #Live_Move, x + 2, top + 6, dna - 4, all - 12)
  x + dna + 12 : rw = w - 14 - x : high = (all - 20) / 3
  For i = 0 To 2
    *c = @gCpu : If i = 1 : *c = @gMem : ElseIf i = 2 : *c = @gNet : EndIf
    y = top + i * (high + 10) : ShipBoxAdd(x, y, rw, high, "") : ShipChart(i, *c, x, y, rw, high, 6)
  Next
  PlaceControl(gBar, 0, h - 25, w, 22)
EndProcedure

Procedure BioLayout(w, h)
  Select th\ship
    Case #Ship_Lab : LabLayout(w, h)
    Case #Ship_Bunker : BunkerLayout(w, h)
    Default : ScanLayout(w, h)
  EndSelect
EndProcedure
