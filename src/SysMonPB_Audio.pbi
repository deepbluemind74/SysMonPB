; Die drei Audio-Designs, jedes mit eigener Anordnung und eigenem Aussehen:
;   Mischpult          je Kern ein Kanalzug mit Regler, Pegel und Mute-Taste, darüber beleuchtete Zeigerinstrumente
;   Modularsynthesizer helle Aluminium-Module im Holzrahmen: Oszilloskop, Drehknöpfe, bunte Kabel, Stufensequenzer aus den Kernen
;   Studio-Software    flaches Programmfenster: je Kern eine Spur mit seiner Wellenform, Spektrum, Transportleiste
; Hier steht auch, wie die Kernanzeige in den Designs aussieht, die sie nicht als schmale Säulen zeigen (CorePaint).
; Teile, Hintergrundbild und Animation kommen aus SysMonPB_Ship.pbi. Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.

Enumeration
  #Aud_Vu0                                ; CPU, Speicher
  #Aud_Vu1
  #Aud_Leds
  #Aud_Counter
  #Aud_Scope
  #Aud_Knobs
  #Aud_Lanes
  #Aud_Spectrum
  #Aud_Transport
EndEnumeration

Global Dim gPeak.f(0), gPeakAt.f

; ---------------------------------------------------------------- Kernanzeige

Declare BluePiston(x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
Declare BlueWindows(x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
Declare BluePin(i, x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
Declare SpecTrace(i, x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
Declare PageMug(x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
Declare NoteBar(x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
Declare NoteClimber(i, x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
Declare NoteBulb(x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s, t.f)
Declare KidsFlower(i, x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
Declare KidsPlate(x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s, t.f)
Declare KidsPlanet(i, x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)

; ein Kanalzug: Mute-Taste, Pegel und Regler; ganz links die Summe
Procedure AudioStrip(i, x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
  Protected k, n = 18, top.f = y + 40, long.f = h - 40 - 24, fx.f = x + w * 0.36, ky.f, lit, led.l, kw.f = w * 0.5, size.f = w * 0.36
  If size > 10 : size = 10 : EndIf
  If kw > 24 : kw = 24 : EndIf
  AUI::PaintBox(x + w * 0.14, y + 6, w * 0.72, 18, RGB(20, 21, 23), 3, 0)      ; Mute
  If hidden : AUI::PaintBox(x + w * 0.14 + 1.5, y + 7.5, w * 0.72 - 3, 15, RGB(255, 60, 44), 2, 0) : Else : AUI::PaintBox(x + w * 0.14 + 1.5, y + 7.5, w * 0.72 - 3, 15, RGB(84, 88, 94), 2, 0) : EndIf
  Put(x, y + 6, w, 17, "M", RGB(255, 255, 255), AUI::#Text_Center, 9.5, gFontSemi)
  AUI::PaintBox(fx - 2, top, 4, long, RGB(8, 8, 9), 2, 0)
  For k = 0 To 10 : AUI::PaintLine(fx - 9 - 3 * Every(k, 5), top + long * k / 10, fx - 5, top + long * k / 10, RGBA(255, 255, 255, 90), 1) : Next
  For k = 0 To n - 1                      ; Leuchtkette
    led = RGB(70, 220, 90) : If k > 12 : led = RGB(255, 200, 40) : EndIf : If k > 15 : led = RGB(255, 60, 44) : EndIf
    lit = Bool(hidden = 0 And v >= (k + 0.5) * 100 / n) : If lit = 0 : led = Mix(RGB(10, 10, 11), led, 0.16) : EndIf
    AUI::PaintBox(x + w * 0.74, top + long - (k + 1) * long / n + 1, w * 0.16, long / n - 1.5, led, 1, 0)
  Next
  ky = top + (long - 4) * (1 - v / 100) + 2      ; Reglerkappe
  AUI::PaintBox(fx - kw / 2 + 1, ky - 6, kw, 16, RGBA(0, 0, 0, 120), 3, 0) : AUI::PaintBox(fx - kw / 2, ky - 8, kw, 16, RGB(60, 63, 68), 3, 0) : AUI::PaintBox(fx - kw / 2, ky - 8, kw, 4, RGB(130, 134, 140), 2, 0) : AUI::PaintBox(fx - kw / 2 + 2, ky - 1, kw - 4, 2, RGB(255, 255, 255), 0, 0)
  AUI::PaintBox(x + 2, y + h - 19, w - 4, 16, Mix(color, RGB(255, 255, 255), 0.35), 2, 0) : Put(x, y + h - 19, w, 15, name, RGB(20, 20, 24), AUI::#Text_Center, size, gFontSemi)
EndProcedure

; Mitte und Radius einer Stufe des Sequenzers
Procedure.f StepRadius(w.f, h.f)
  Protected r.f = w * 0.4
  If r > h * 0.27 : r = h * 0.27 : EndIf
  ProcedureReturn r
EndProcedure

; eine Stufe: der Ring füllt sich mit der Last, ein Licht läuft durch. Ring, Knopf und Nummer stehen im Hintergrundbild
Procedure AudioStep(i, x.f, y.f, w.f, h.f, v.f, hidden)
  Protected cx.f = x + w / 2, r.f = StepRadius(w, h), cy.f = y + 16 + r, a.f = Radian(v * 2.8 - 140)
  If Rest(Int(gAnim * 4), ArraySize(gCoreAt()) + 1) = i : AUI::PaintCircle(cx, y + 6, 7, RGBA(255, 70, 50, 60), 0) : AUI::PaintCircle(cx, y + 6, 3.4, RGB(255, 70, 50), 0) : EndIf
  If hidden = 0 And v > 0.5 : AUI::PathArc(cx, cy, r, -140, 2.8 * v) : AUI::PathStroke(LoadColor(v, RGB(222, 84, 30)), 3) : EndIf
  AUI::PaintLine(cx + Sin(a) * r * 0.2, cy - Cos(a) * r * 0.2, cx + Sin(a) * r * 0.66, cy - Cos(a) * r * 0.66, RGB(255, 255, 255), 1.8)
  Put(x, cy + r + 1, w, 14, Str(Round(v, #PB_Round_Nearest)), th\text, AUI::#Text_Center, 9.5, gFontSemi)
EndProcedure

; Kopf einer Spur: Farbe, Nummer, Mute, Pegel
Procedure AudioTrack(i, x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
  Protected size.f = h * 0.6 : If size > 11 : size = 11 : EndIf
  AUI::PaintBox(x, y + 0.5, w, h - 1, RGB(56, 58, 64), 2, 0) : AUI::PaintBox(x, y + 0.5, 4, h - 1, color, 1, 0)
  If i : name = "CPU " + name : Else : name = "MASTER" : EndIf
  Put(x + 9, y, 54, h, name, th\text, 0, size, gFontUi)
  AUI::PaintBox(x + 64, y + h * 0.16, h * 0.9, h * 0.68, Mix(RGB(78, 81, 88), RGB(255, 90, 70), hidden), 2, 0) : Put(x + 64, y, h * 0.9, h, "M", RGB(255, 255, 255), AUI::#Text_Center, size * 0.85, gFontSemi)
  AUI::PaintBox(x + 70 + h, y + h * 0.36, w - 76 - h, h * 0.28, RGB(28, 29, 33), 1, 0)
  If hidden = 0 And v > 0.4 : AUI::PaintBox(x + 70 + h, y + h * 0.36, (w - 76 - h) * v / 100, h * 0.28, LoadColor(v, RGB(80, 220, 150)), 1, 0) : EndIf
EndProcedure

; 1 = gezeichnet, 0 = die Kernanzeige soll aussehen wie sonst
Procedure CorePaint(i, x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
  Protected r.f = h / 2 - 2, n = ArraySize(gCoreAt()) + 1
  gHandSeed = 200 + i * 7                 ; siehe SysMonPB_Hand.pbi
  Select th\ship
    Case #Ship_Engineer : If w < h : r = w / 2 - 2 : EndIf : FlyCore(x + w / 2, y + h / 2, r, v, hidden)
    Case #Ship_Mixer : AudioStrip(i, x, y, w, h, v, hidden, color, name)
    Case #Ship_Modular : AudioStep(i, x, y, w, h, v, hidden)
    Case #Ship_Daw : AudioTrack(i, x, y, w, h, v, hidden, color, name)
    Case #Ship_Machine : BluePiston(x, y, w, h, v, hidden, color, name)
    Case #Ship_House : BlueWindows(x, y, w, h, v, hidden, color, name)
    Case #Ship_Circuit : BluePin(i, x, y, w, h, v, hidden, color, name)
    Case #Ship_Spec : SpecTrace(i, x, y, w, h, v, hidden, color, name)
    Case #Ship_Pencil : NoteBar(x, y, w, h, v, hidden, color, name)
    Case #Ship_Pen : NoteClimber(i, x, y, w, h, v, hidden, color, name)
    Case #Ship_Gel : NoteBulb(x, y, w, h, v, hidden, color, name, (i + 0.5) / n)
    Case #Ship_Page : PageMug(x, y, w, h, v, hidden, color, name)
    Case #Ship_Sunny : KidsFlower(i, x, y, w, h, v, hidden, color, name)
    Case #Ship_Dino : KidsPlate(x, y, w, h, v, hidden, color, name, (i + 0.5) / n)
    Case #Ship_Rocket : KidsPlanet(i, x, y, w, h, v, hidden, color, name)
    Default : ProcedureReturn 0
  EndSelect
  ProcedureReturn 1
EndProcedure

; ---------------------------------------------------------------- Mischpult

; beleuchtetes Zeigerinstrument
Procedure AudioVu(arg, w.f, h.f)
  Protected cx.f = w / 2, cy.f = h * 1.06, r.f = h * 0.8, i, a.f, ink.l = RGB(50, 34, 18), l.f, v.f = gDialAt(arg)
  If r > w * 0.62 : r = w * 0.62 : EndIf
  AUI::PaintBox(0, 0, w, h, RGB(250, 224, 164), 5, 0) : AUI::PaintCircle(cx, h * 0.96, h * 0.62, RGBA(255, 246, 214, 90), 0)
  AUI::PathArc(cx, cy, r, -48, 77) : AUI::PathStroke(ink, 1.6) : AUI::PathArc(cx, cy, r, 29, 19) : AUI::PathStroke(RGB(206, 40, 26), 4)
  For i = 0 To 20
    a = Radian(i * 4.8 - 48) : l = 1.05 + 0.035 * Every(i, 4) : AUI::PaintLine(cx + Sin(a) * r, cy - Cos(a) * r, cx + Sin(a) * r * l, cy - Cos(a) * r * l, Mix(ink, RGB(206, 40, 26), Bool(i > 15)), 1.4)
    If Rest(i, 4) = 0 : Put(cx + Sin(a) * r * 1.16 - 14, cy - Cos(a) * r * 1.16 - 7, 28, 14, Str(i * 5), Mix(ink, RGB(206, 40, 26), Bool(i > 15)), AUI::#Text_Center, 10, gFontUi) : EndIf
  Next
  Put(0, h * 0.5, w, h * 0.17, StringField("CPU,RAM", arg + 1, ","), ink, AUI::#Text_Center, h * 0.12, gFontSemi) : Put(0, h * 0.66, w, h * 0.2, DialText(arg), ink, AUI::#Text_Center, h * 0.15, gFontSemi)
  a = Radian(v * 0.96 - 48) : AUI::PaintClip(0, 0, w, h - 9)
  AUI::PaintLine(cx + 2, cy + 2, cx + Sin(a) * r * 1.03 + 2, cy - Cos(a) * r * 1.03 + 3, RGBA(80, 50, 20, 70), 2.2) : AUI::PaintLine(cx, cy, cx + Sin(a) * r * 1.03, cy - Cos(a) * r * 1.03, RGB(24, 18, 14), 1.8)
  AUI::PaintClip(0, 0, w, h) : AUI::PaintBox(0, h - 9, w, 9, RGB(30, 30, 32), 3, 0) : AUI::PaintBox(0, 0, w, h, RGB(24, 24, 26), 5, 3) : AUI::PaintBox(5, 5, w - 10, h * 0.16, RGBA(255, 255, 255, 60), 4, 0)
EndProcedure

; Summenpegel: empfangen und gesendet
Procedure AudioLeds(w.f, h.f)
  Protected i, k, n = 30, x.f, led.l, lit, row.f = h / 2, v.f
  For i = 0 To 1
    v = gDialAt(2 + i) : Put(0, i * row, 26, row * 0.56, StringField("RX,TX", i + 1, ","), th\text, 0, 11, gFontSemi) : PutFit(26, i * row, w - 26, row * 0.56, DialText(2 + i), th\accent, AUI::#Text_Right, 14, gFontSemi)
    For k = 0 To n - 1
      led = RGB(70, 220, 90) : If k > 21 : led = RGB(255, 200, 40) : EndIf : If k > 26 : led = RGB(255, 60, 44) : EndIf
      lit = Bool(v >= (k + 0.5) * 100 / n) : If lit = 0 : led = Mix(RGB(14, 14, 16), led, 0.16) : EndIf
      AUI::PaintBox(k * w / n, i * row + row * 0.58, w / n - 1.5, row * 0.3, led, 1, 0)
    Next
  Next
EndProcedure

; Bandzählwerk: Laufzeit, dazu Prozesse und Threads
Procedure AudioCounter(w.f, h.f)
  Protected text.s, v.f, i, wide.f
  If *gLast = 0 : ProcedureReturn : EndIf
  text = RSet(Str(*gLast\uptime / 3600), 2, "0") + ":" + Clock2((*gLast\uptime % 3600) / 60) + ":" + Clock2(*gLast\uptime % 60)
  For i = 1 To Len(text) : If Mid(text, i, 1) = ":" : wide + 0.5 : Else : wide + 1.28 : EndIf : Next
  v = h * 0.24 : If v * wide > w - 8 : v = (w - 8) / wide : EndIf
  Put(0, 0, w, 14, Tr("UPTIME"), th\dim, AUI::#Text_Center, 9.5, gFontUi) : PaintSegments((w - v * wide + v * 0.28) / 2, 17, v, h * 0.42, text, RGB(255, 70, 50))
  PutFit(0, h * 0.42 + 22, w, 15, Str(*gLast\processes) + " " + Tr("PROCESSES"), th\text, AUI::#Text_Center, 11, gFontSemi) : PutFit(0, h * 0.42 + 37, w, 15, Str(*gLast\threads) + " THREADS", th\dim, AUI::#Text_Center, 10.5, gFontUi)
EndProcedure

; ---------------------------------------------------------------- Modularsynthesizer

; Oszilloskop: Je höher die CPU-Last, desto höher und dichter die Welle; Oberwellen kommen von den ersten Kernen
Procedure AudioScope(w.f, h.f)
  Protected i, x.f, y.f, a.f, p.f, pass, green.l = RGB(110, 255, 170), amp.f = 0.12 + gDialAt(0) * 0.0068, f.f = 2 + gDialAt(0) * 0.05, n = ArraySize(gCoreAt()), Dim c.f(4)
  For i = 1 To 4 : If i <= n : c(i) = gCoreAt(i) / 260 : EndIf : Next
  AUI::PaintBox(0, 0, w, h, RGB(8, 26, 20), 8, 0)
  For i = 1 To 9 : AUI::PaintBox(Snap(w * i / 10), 0, Hair(), h, RGBA(110, 255, 170, 30 + 40 * Bool(i = 5)), 0, 0) : Next : For i = 1 To 5 : AUI::PaintBox(0, Snap(h * i / 6), w, Hair(), RGBA(110, 255, 170, 30 + 40 * Bool(i = 3)), 0, 0) : Next
  For pass = 0 To 1
    For i = 0 To 90
      p = i / 90.0 : x = p * w : a = p * 6.283 * f - gAnim * 2.4
      y = Sin(a) * 0.7 + Sin(a * 2 + gAnim) * c(1) + Sin(a * 3 - gAnim * 0.7) * c(2) + Sin(a * 5) * c(3) + Sin(a * 7 + gAnim * 1.3) * c(4)
      y = h / 2 - y * amp * h * 0.55 : If y < 3 : y = 3 : ElseIf y > h - 3 : y = h - 3 : EndIf
      If i : AUI::PathLine(x, y) : Else : AUI::PathMove(x, y) : EndIf
    Next
    If pass : AUI::PathStroke(green, 1.7) : Else : AUI::PathStroke(Fade(green, 60), 6) : EndIf
  Next
  Put(9, 5, w * 0.5, 14, "CPU " + Num(gDialWant(0), 1) + " %", green, 0, 11, gFontSemi) : If *gLast : Put(w * 0.5 - 9, 5, w * 0.5, 14, Num(*gLast\cpumhz / 1000, 2) + " GHz", green, AUI::#Text_Right, 11, gFontUi) : EndIf
EndProcedure

; acht Drehknöpfe mit Skala: vier Messwerte, darunter bis zu vier Laufwerke
Procedure AudioKnobs(w.f, h.f)
  Protected i, cw.f = w / 4, ch.f = h / 2, x.f, y.f, r.f, v.f, a.f, k, name.s, value.s, color.l, cap.l
  For i = 0 To 3 + gDrvCount
    If i < 4 : v = gDialAt(i) : name = StringField("CPU,RAM,RX,TX", i + 1, ",") : value = DialText(i) : color = th\accent : If i < 2 : color = LoadColor(v, color) : EndIf : cap = th\series[i]
    Else : v = gDrvUsed(i - 4) : name = gDrvName(i - 4) : value = Str(Round(v, #PB_Round_Nearest)) + " %" : color = DriveColor(v, th\accent) : cap = RGB(240, 240, 236) : EndIf
    r = ch * 0.3 : If r > cw * 0.34 : r = cw * 0.34 : EndIf
    x = (Rest(i, 4) + 0.5) * cw : y = Int(i / 4) * ch + 15 + r * 1.1
    For k = 0 To 10 : a = Radian(k * 28 - 140) : AUI::PaintLine(x + Sin(a) * r * 0.98, y - Cos(a) * r * 0.98, x + Sin(a) * r * 1.12, y - Cos(a) * r * 1.12, th\text, 1.2) : Next
    AUI::PathArc(x, y, r * 0.98, -140, 2.8 * v + 0.6) : AUI::PathStroke(color, 2.6)
    AUI::PaintCircle(x + 1.5, y + 3, r * 0.8, RGBA(0, 0, 0, 80), 0) : AUI::PaintCircle(x, y, r * 0.8, RGB(30, 31, 34), 0) : AUI::PaintCircle(x, y, r * 0.56, cap, 0) : AUI::PaintCircle(x - r * 0.1, y - r * 0.14, r * 0.36, RGBA(255, 255, 255, 60), 0)
    a = Radian(v * 2.8 - 140) : AUI::PaintLine(x + Sin(a) * r * 0.3, y - Cos(a) * r * 0.3, x + Sin(a) * r * 0.78, y - Cos(a) * r * 0.78, RGB(255, 255, 255), 2.6)
    Put(x - cw / 2, Int(i / 4) * ch, cw, 13, name, th\text, AUI::#Text_Center, 10, gFontSemi) : PutFit(x - cw / 2, y + r * 1.02, cw, 14, value, th\text, AUI::#Text_Center, 10, gFontUi)
  Next
EndProcedure

; ---------------------------------------------------------------- Studio-Software

; je Kern eine Spur, darin seine letzte Minute als Wellenform
Procedure AudioLanes(w.f, h.f)
  Protected i, k, n = ArraySize(gCoreAt()), row.f = h / (n + 1), count = mCpu\count, first, v.f, x.f, bw.f, color.l, mid.f, tall.f
  If count < 2 Or n < 1 : ProcedureReturn : EndIf
  bw = w / count
  For i = 0 To n
    If i > ArraySize(mCpu\s()) : Break : EndIf
    mid = (i + 0.5) * row : AUI::PaintBox(0, i * row + 0.5, w, row - 1, Mix(RGB(36, 38, 43), RGB(42, 44, 50), Rest(i, 2)), 0, 0)
    color = SeriesColor(@mCpu\s(i)) : If mCpu\s(i)\hidden : color = RGB(104, 108, 116) : EndIf
    first = 0 : While first < count And IsNaN(mCpu\s(i)\v(first)) : first + 1 : Wend
    If first < count
      AUI::PaintBox(first * bw, i * row + 1.5, w - first * bw, row - 3, Fade(color, 58), 3, 0) : AUI::PaintBox(first * bw, i * row + 1.5, w - first * bw, row - 3, Fade(color, 150), 3, Hair())
      For k = first To count - 1
        If IsNaN(mCpu\s(i)\v(k)) : Continue : EndIf
        v = mCpu\s(i)\v(k) : tall = (row - 5) * (0.05 + 0.95 * Sqr(v / 100)) : x = k * bw
        AUI::PaintBox(x + bw * 0.1, mid - tall / 2, bw * 0.34, tall, color, 0, 0) : tall * 0.62 : AUI::PaintBox(x + bw * 0.56, mid - tall / 2, bw * 0.34, tall, color, 0, 0)
      Next
    EndIf
  Next
  For k = 0 To 6 : AUI::PaintBox(Snap(w * k / 6) - 0.5, 0, Hair(), h, RGBA(255, 255, 255, 26), 0, 0) : Next
  AUI::PaintBox(w - 2, 0, 2, h, RGB(255, 255, 255), 0, 0)      ; Abspielposition
EndProcedure

; Spektrum: je Kern ein Band, darüber bleibt die Spitze kurz stehen
Procedure AudioSpectrum(w.f, h.f)
  Protected i, n = ArraySize(gCoreAt()), bw.f, v.f, delta.f, base.f = h - 15, color.l, k
  If n < 1 : ProcedureReturn : EndIf
  If ArraySize(gPeak()) <> n : ReDim gPeak(n) : EndIf
  delta = gAnim - gPeakAt : If delta < 0 Or delta > 0.5 : delta = 0 : EndIf : gPeakAt = gAnim
  bw = w / n
  For k = 0 To 4 : AUI::PaintBox(0, Snap(4 + (base - 4) * k / 4), w, Hair(), RGBA(255, 255, 255, 24), 0, 0) : Next
  For i = 1 To n
    v = gCoreAt(i) : If v > gPeak(i) : gPeak(i) = v : Else : gPeak(i) - delta * 14 : If gPeak(i) < v : gPeak(i) = v : EndIf : EndIf
    color = Mix(RGB(70, 220, 200), RGB(200, 90, 255), (i - 1) / n) : If v >= 80 : color = LoadColor(v, color) : EndIf
    AUI::PaintBox((i - 1) * bw + 1, base - (base - 4) * v / 100 - 1, bw - 2, (base - 4) * v / 100 + 1, Fade(color, 200), 1, 0)
    AUI::PaintBox((i - 1) * bw + 1, base - (base - 4) * gPeak(i) / 100 - 3, bw - 2, 2, RGB(255, 255, 255), 0, 0)
    If n < 26 Or Rest(i, 2) : Put((i - 1) * bw - 6, h - 13, bw + 12, 13, Str(i - 1), th\dim, AUI::#Text_Center, 8.5, gFontUi) : EndIf
  Next
EndProcedure

; Transportleiste: Tasten, Zeitanzeige und vier Kennzahlen
Procedure AudioTransport(w.f, h.f)
  Protected x.f, i, name.s, value.s, cell.f, m.f = h / 2, blink = Bool(Fraction(gAnim) < 0.5)
  If *gLast = 0 : ProcedureReturn : EndIf
  For i = 0 To 3 : AUI::PaintBox(i * 34, 2, 31, h - 4, RGB(64, 66, 73), 4, 0) : Next
  AUI::PathMove(20, m - 6) : AUI::PathLine(11, m) : AUI::PathLine(20, m + 6) : AUI::PathClose() : AUI::PathFill(th\text) : AUI::PaintBox(9, m - 6, 2, 12, th\text, 0, 0)
  AUI::PaintBox(34 + 10, m - 5.5, 11, 11, th\text, 1, 0)
  AUI::PathMove(68 + 11, m - 7) : AUI::PathLine(68 + 22, m) : AUI::PathLine(68 + 11, m + 7) : AUI::PathClose() : AUI::PathFill(RGB(80, 220, 150))
  AUI::PaintCircle(102 + 15.5, m, 6, Mix(RGB(150, 40, 40), RGB(255, 70, 70), blink), 0)
  x = 146 : AUI::PaintBox(x, 0, 158, h, RGB(22, 23, 27), 4, 0) : Put(x, 0, 158, h, RSet(Str(*gLast\uptime / 3600), 2, "0") + ":" + Clock2((*gLast\uptime % 3600) / 60) + ":" + Clock2(*gLast\uptime % 60), RGB(120, 240, 220), AUI::#Text_Center, 21, gFontSemi)
  x + 166 : cell = (w - x) / 5
  For i = 0 To 4
    Select i
      Case 0 : name = "CPU" : value = Num(gDialWant(0), 1) + " %"
      Case 1 : name = "RAM" : value = Num(gDialWant(1), 0) + " %"
      Case 2 : name = "RX" : value = Rate(*gLast\netin)
      Case 3 : name = "TX" : value = Rate(*gLast\netout)
      Default : name = Tr("PROCESSES") : value = Str(*gLast\processes)
    EndSelect
    Put(x + i * cell, 1, cell, 12, name, th\dim, AUI::#Text_Center, 9, gFontUi) : PutFit(x + i * cell, 13, cell - 3, h - 14, value, th\text, AUI::#Text_Center, 13.5, gFontSemi)
  Next
EndProcedure

Procedure AudioPart(arg, w.f, h.f)
  Select arg
    Case #Aud_Vu0, #Aud_Vu1 : AudioVu(arg - #Aud_Vu0, w, h)
    Case #Aud_Leds : AudioLeds(w, h)
    Case #Aud_Counter : AudioCounter(w, h)
    Case #Aud_Scope : AudioScope(w, h)
    Case #Aud_Knobs : AudioKnobs(w, h)
    Case #Aud_Lanes : AudioLanes(w, h)
    Case #Aud_Spectrum : AudioSpectrum(w, h)
    Case #Aud_Transport : AudioTransport(w, h)
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Hintergrund

; Holz mit senkrechter Maserung für die Seitenteile
Procedure AudioWood(x.d, y.d, w.d, h.d)
  Protected i, gx.d
  SaveVectorState() : AddPathBox(x, y, w, h) : ClipPath() : AddPathBox(x, y, w, h) : VectorSourceLinearGradient(x, 0, x + w, 0) : VectorSourceGradientColor(RGBA(120, 66, 32, 255), 0) : VectorSourceGradientColor(RGBA(166, 98, 50, 255), 0.5) : VectorSourceGradientColor(RGBA(104, 56, 26, 255), 1) : FillPath()
  For i = 1 To 14 : gx = x + Random(1000) / 1000 * w : MovePathCursor(gx, y) : AddPathCurve(gx + 5, y + h * 0.3, gx - 6, y + h * 0.6, gx + 2, y + h) : VectorSourceColor(RGBA(70, 34, 14, 70)) : StrokePath(0.7 + Random(10) / 10) : Next
  RestoreVectorState() : ShipFill(x, y, 1, h, RGBA(255, 220, 180, 60)) : ShipFill(x + w - 1, y, 1, h, RGBA(0, 0, 0, 110))
EndProcedure

Procedure MixerBack(w.d, h.d)
  Protected i, x.d, n, cell.d
  VGrad(0, 0, w, h, RGBA(74, 77, 84, 255), RGBA(48, 50, 56, 255))
  RandomSeed(91) : For i = 1 To 900 : ShipFill(Random(w), Random(h), 1, 1, RGBA(255 * Rest(i, 2), 255 * Rest(i, 2), 255 * Rest(i, 2), 14)) : Next
  VGrad(0, 0, w, 52, RGBA(34, 36, 40, 255), RGBA(24, 25, 28, 255)) : ShipFill(0, 52, w, 2, RGBA(242, 182, 50, 220))
  ShipText(40, 13, 380, Tr("MIXING CONSOLE  SM-24"), 21, 1, RGBA(244, 244, 246, 255), 0)
  AudioWood(0, 0, 24, h) : AudioWood(w - 24, 0, 24, h)
  ForEach gShipBox()
    With gShipBox()
      Select \title
        Case "K"                          ; die Kanalzüge: Trennlinien, Knopfreihe steht im Control
          RoundGrad(\x, \y, \w, \h, 5, RGBA(92, 96, 104, 255), RGBA(66, 69, 76, 255)) : RoundLine(\x + 0.5, \y + 0.5, \w - 1, \h - 1, 5, RGBA(20, 21, 24, 255), 1)
          n = ArraySize(gCoreAt()) + 1 : cell = (\w - 16) / n
          For i = 1 To n - 1 : ShipFill(\x + 8 + i * cell - 0.5, \y + 4, 1, \h - 8, RGBA(20, 21, 24, 150)) : ShipFill(\x + 8 + i * cell + 0.5, \y + 4, 1, \h - 8, RGBA(255, 255, 255, 26)) : Next
          ShipFill(\x + 8, \y + 4, cell, \h - 8, RGBA(242, 182, 50, 30))
        Case "B"                          ; die Instrumentenbrücke
          RoundGrad(\x, \y, \w, \h, 5, RGBA(40, 42, 46, 255), RGBA(28, 29, 32, 255)) : RoundLine(\x + 0.5, \y + 0.5, \w - 1, \h - 1, 5, RGBA(10, 10, 12, 255), 1) : For i = 0 To 1 : Slot(\x + 9 + i * (\w - 18), \y + 9, 3, 40 + i * 70) : Slot(\x + 9 + i * (\w - 18), \y + \h - 9, 3, 10 + i * 70) : Next
        Default                           ; ein Bildschirm im Pult
          RoundGrad(\x, \y, \w, \h, 6, RGBA(24, 25, 28, 255), RGBA(18, 19, 21, 255)) : RoundLine(\x + 0.5, \y + 0.5, \w - 1, \h - 1, 6, RGBA(120, 124, 132, 150), 1)
      EndSelect
    EndWith
  Next
  ShipFill(24, h - 26, w - 48, 26, RGBA(24, 25, 28, 255))
EndProcedure

; eine Buchse
Procedure AudioJack(x.d, y.d)
  Disc(x + 0.6, y + 1.2, 7.4, RGBA(0, 0, 0, 90)) : Ball(x, y, 7, RGBA(236, 236, 232, 255), RGBA(120, 122, 124, 255), 0.4) : Disc(x, y, 3.8, RGBA(16, 16, 18, 255))
EndProcedure

Procedure ModularBack(w.d, h.d)
  Protected i, x.d, y.d, x2.d, y2.d, n, color, sag.d, r.d, c.CORECELL, name.s
  VGrad(0, 0, w, h, RGBA(40, 41, 44, 255), RGBA(28, 29, 31, 255))
  RandomSeed(95) : AudioWood(0, 0, 26, h) : AudioWood(w - 26, 0, 26, h)
  VGrad(26, 0, w - 52, 52, RGBA(236, 235, 230, 255), RGBA(206, 205, 200, 255)) : ShipFill(26, 52, w - 52, 2, RGBA(20, 20, 22, 255))
  ShipText(44, 12, 380, Tr("MODULAR SYSTEM  PB-3"), 21, 1, RGBA(30, 31, 34, 255), 0)
  ForEach gShipBox()
    With gShipBox()
      If \title = "J" : y = \y : y2 = \h : Continue : EndIf
      VGrad(\x, \y, \w, \h, RGBA(240, 239, 234, 255), RGBA(214, 213, 207, 255)) : i = 0
      ShipFill(\x, \y, 1, \h, RGBA(255, 255, 255, 220)) : ShipFill(\x + \w - 1, \y, 1, \h, RGBA(120, 120, 116, 255))
      Slot(\x + 11, \y + 9, 3.6, 40) : Slot(\x + \w - 11, \y + 9, 3.6, 110) : Slot(\x + 11, \y + \h - 9, 3.6, 75) : Slot(\x + \w - 11, \y + \h - 9, 3.6, 15)
      If \title : ShipText(\x + 24, \y + 3, \w - 48, \title, 12, 1, RGBA(30, 31, 34, 255), 1) : EndIf
    EndWith
  Next
  If FindMapElement(gPlace(), Str(gCores))      ; der Sequenzer, siehe AudioStep()
    For i = 0 To ArraySize(gCoreAt())
      CoreCell(i, gPlace()\w, gPlace()\h, @c) : r = StepRadius(c\right - c\left, c\bottom - c\top) : x = gPlace()\x + (c\left + c\right) / 2 : sag = gPlace()\y + c\top + 16 + r
      Disc(x, gPlace()\y + c\top + 6, 3.4, RGBA(90, 20, 16, 255)) : AddPathCircle(x, sag, r, 130, 410) : VectorSourceColor(RGBA(188, 188, 182, 255)) : StrokePath(3)
      Disc(x + 0.8, sag + 1.6, r * 0.7, RGBA(0, 0, 0, 80)) : Disc(x, sag, r * 0.7, RGBA(38, 39, 42, 255)) : Disc(x, sag, r * 0.5, RGBA(62, 64, 68, 255))
      name = Str(i - 1) : If i = 0 : name = "ALL" : EndIf : ShipText(x - 30, gPlace()\y + c\bottom - 14, 60, name, 9, 0, RGBA(94, 95, 96, 255), 1)
    Next
  EndIf
  VGrad(26, y, w - 52, y2, RGBA(226, 225, 219, 255), RGBA(204, 203, 197, 255))      ; das Steckfeld mit zwei Reihen Buchsen und den Kabeln
  n = Int((w - 110) / 44)
  For i = 0 To n : x = 55 + (w - 110) * i / n : AudioJack(x, y + 13) : AudioJack(x, y + y2 - 13) : Next
  For i = 0 To Int(n * 0.55)
    x = 55 + (w - 110) * Random(n) / n : x2 = x + (Random(8) - 4) * (w - 110) / n : If x2 < 55 : x2 = 55 : ElseIf x2 > w - 55 : x2 = w - 55 : EndIf
    Select Rest(i, 6) : Case 0 : color = RGBA(222, 60, 40, 255) : Case 1 : color = RGBA(240, 180, 30, 255) : Case 2 : color = RGBA(40, 130, 210, 255) : Case 3 : color = RGBA(50, 160, 90, 255) : Case 4 : color = RGBA(34, 35, 38, 255) : Default : color = RGBA(150, 80, 190, 255) : EndSelect
    sag = y + y2 * (0.6 + Random(40) / 100)
    If sag > y + y2 - 4 : sag = y + y2 - 4 : EndIf
    MovePathCursor(x + 1, y + 16) : AddPathCurve(x + 4, sag + 3, x2 - 4, sag + 3, x2 + 1, y + 13 + (y2 - 26) * Rest(i, 2) + 3) : VectorSourceColor(RGBA(0, 0, 0, 60)) : StrokePath(5, #PB_Path_RoundEnd)
    MovePathCursor(x, y + 13) : AddPathCurve(x + 4, sag, x2 - 4, sag, x2, y + 13 + (y2 - 26) * Rest(i, 2)) : VectorSourceColor(color) : StrokePath(4.4, #PB_Path_RoundEnd)
    Disc(x, y + 13, 5, color) : Disc(x2, y + 13 + (y2 - 26) * Rest(i, 2), 5, color) : Disc(x, y + 13, 2, RGBA(255, 255, 255, 120)) : Disc(x2, y + 13 + (y2 - 26) * Rest(i, 2), 2, RGBA(255, 255, 255, 120))
  Next
  ShipFill(26, h - 26, w - 52, 26, RGBA(226, 225, 219, 255)) : ShipFill(26, h - 27, w - 52, 1, RGBA(20, 20, 22, 255))
EndProcedure

Procedure DawBack(w.d, h.d)
  Protected i, x.d
  ShipFill(0, 0, w, h, RGBA(30, 31, 35, 255)) : ShipFill(0, 0, w, 58, RGBA(48, 50, 56, 255)) : ShipFill(0, 58, w, 1, RGBA(12, 12, 14, 255))
  ForEach gShipBox()
    With gShipBox()
      RoundGrad(\x, \y, \w, \h, 6, RGBA(43, 45, 50, 255), RGBA(43, 45, 50, 255))
      If \title = "T"                     ; Zeitlineal über den Spuren
        ShipFill(\x, \y + 4, \w, 18, RGBA(54, 57, 63, 255))
        For i = 0 To 6 : x = \x + 178 + (\w - 190) * i / 6 : ShipFill(x, \y + 12, 1, 10, RGBA(255, 255, 255, 110)) : If i < 6 : ShipText(x + 4, \y + 6, 60, "-" + Str(60 - i * 10) + " s", 10, 0, RGBA(170, 174, 184, 255), 0) : EndIf : Next
        ShipText(\x + 10, \y + 5, 150, Tr("TRACKS"), 11, 1, RGBA(230, 232, 238, 255), 0)
      ElseIf \title : ShipText(\x + 12, \y + 6, \w - 24, \title, 11.5, 1, RGBA(230, 232, 238, 255), 0) : EndIf
    EndWith
  Next
  ShipFill(0, h - 25, w, 25, RGBA(48, 50, 56, 255))
EndProcedure

Procedure AudioBack(w.d, h.d)
  Select th\ship
    Case #Ship_Mixer : MixerBack(w, h)
    Case #Ship_Modular : ModularBack(w, h)
    Default : DawBack(w, h)
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Anordnung

Procedure MixerLayout(w, h)
  Protected top = 62, low = h - 34, all = low - top, lw = w * 0.56, rw, x, y, i, high, cw, m
  BioHead(w, 420) : PlaceControl(gTheme, w - 392, 13, 250, 26) : PlaceControl(gPart(0)\handle, w - 136, 10, 102, 32) : PlaceControl(gStatus, 420, 19, w - 830, 17)
  high = all * 0.22 : ShipBoxAdd(32, top, lw, high, "B") : cw = high * 1.7 : If cw > lw * 0.27 : cw = lw * 0.27 : EndIf
  For i = 0 To 1 : ShipPart(#Part_Audio, #Aud_Vu0 + i, #Live_Dial, 52 + i * (cw + 12), top + 10, cw, high - 20) : Next
  x = 52 + 2 * (cw + 12) + 6 : m = (32 + lw - 20 - x) * 0.56
  ShipPart(#Part_Audio, #Aud_Leds, #Live_Dial, x, top + 14, m, high - 24) : ShipPart(#Part_Audio, #Aud_Counter, #Live_Data, x + m + 14, top + 12, 32 + lw - 20 - x - m - 14, high - 20)
  y = top + high + 8 : high = all * 0.42 : ShipBoxAdd(32, y, lw, high, "K") : PlaceControl(gCores, 40, y + 4, lw - 16, high - 8)
  y + high + 8 : cw = (lw - 16) / 3
  For i = 0 To 2 : ShipBoxAdd(32 + i * (cw + 8), y, cw, low - y, "") : ShipChart(i, KitChart(i), 32 + i * (cw + 8), y, cw, low - y, 4) : Next
  x = 32 + lw + 8 : rw = w - 32 - x : high = all * 0.62
  ShipBoxAdd(x, top, rw, high, "") : ShipTable(x + 8, top + 8, rw - 16, high - 16)
  y = top + high + 8 : ShipBoxAdd(x, y, rw, low - y, "") : ShipTabs(x + 7, y + 7, rw - 14, low - y - 14)
  PlaceControl(gBar, 24, h - 25, w - 48, 22)
EndProcedure

Procedure ModularLayout(w, h)
  Protected top = 56, low = h - 30, all = low - top, u = all * 0.42, x, y, cw, rw, i, jack = 62, sq
  BioHead(w, 420) : PlaceControl(gTheme, w - 392, 13, 250, 26) : PlaceControl(gPart(0)\handle, w - 136, 10, 102, 32) : PlaceControl(gStatus, 420, 19, w - 830, 17)
  cw = w * 0.25 : ShipBoxAdd(28, top, cw, u, Tr("OSCILLOSCOPE")) : ShipPart(#Part_Audio, #Aud_Scope, #Live_Move, 42, top + 22, cw - 28, u - 40)
  x = 28 + cw + 2 : cw = w * 0.25 : ShipBoxAdd(x, top, cw, u, Tr("VOICE CONTROL")) : ShipPart(#Part_Audio, #Aud_Knobs, #Live_Dial, x + 12, top + 24, cw - 24, u - 42)
  x + cw + 2 : rw = w - 28 - x : ShipBoxAdd(x, top, rw, u, "") : ShipTable(x + 12, top + 20, rw - 24, u - 38)
  y = top + u + 2 : ShipBoxAdd(26, y, w - 52, jack, "J")
  y + jack + 2 : sq = all * 0.17 : If sq > 124 : sq = 124 : EndIf
  ShipBoxAdd(28, y, w - 56, sq, Tr("STEP SEQUENCER  /  CORES")) : PlaceControl(gCores, 44, y + 18, w - 88, sq - 22)
  y + sq + 2 : cw = (w - 56 - 6) / 4
  ShipBoxAdd(28, y, cw, low - y, "") : ShipTabs(38, y + 18, cw - 20, low - y - 36)
  For i = 0 To 2 : x = 28 + (i + 1) * (cw + 2) : ShipBoxAdd(x, y, cw, low - y, "") : ShipChart(i, KitChart(i), x, y, cw, low - y, 12) : Next
  PlaceControl(gBar, 26, h - 25, w - 52, 22)
EndProcedure

Procedure DawLayout(w, h)
  Protected top = 66, low = h - 32, all = low - top, u = all * 0.58, x, y, cw, lw = w * 0.52, i
  BioHead(w, 0) : PlaceControl(gTheme, w - 252, 6, 240, 24) : PlaceControl(gPart(0)\handle, 0, 0, 0, 0) : PlaceControl(gStatus, w - 300, 36, 288, 17)
  ShipPart(#Part_Audio, #Aud_Transport, #Live_Data, 14, 11, w - 330, 36)
  ShipBoxAdd(8, top, lw, u, "T") : PlaceControl(gCores, 14, top + 24, 168, u - 30) : ShipPart(#Part_Audio, #Aud_Lanes, #Live_Data, 186, top + 24, lw - 190, u - 30)
  x = 8 + lw + 6 : ShipBoxAdd(x, top, w - 8 - x, u, "") : ShipTable(x + 8, top + 8, w - 24 - x, u - 16)
  y = top + u + 6 : cw = w * 0.22 : ShipBoxAdd(8, y, cw, low - y, "") : ShipTabs(14, y + 6, cw - 12, low - y - 12)
  x = 8 + cw + 6 : cw = w * 0.21 : ShipBoxAdd(x, y, cw, low - y, Tr("SPECTRUM  /  CORES")) : ShipPart(#Part_Audio, #Aud_Spectrum, #Live_Move, x + 10, y + 26, cw - 20, low - y - 32)
  x + cw + 6 : cw = (w - 8 - x - 12) / 3
  For i = 0 To 2 : ShipBoxAdd(x + i * (cw + 6), y, cw, low - y, "") : ShipChart(i, KitChart(i), x + i * (cw + 6), y, cw, low - y, 1) : Next
  PlaceControl(gBar, 0, h - 24, w, 22)
EndProcedure

Procedure AudioLayout(w, h)
  Select th\ship
    Case #Ship_Mixer : MixerLayout(w, h)
    Case #Ship_Modular : ModularLayout(w, h)
    Default : DawLayout(w, h)
  EndSelect
EndProcedure
