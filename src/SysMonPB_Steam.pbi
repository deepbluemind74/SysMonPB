; Die drei Steampunk-Designs: eigene Anordnung des Fensters, Rundinstrumente, Nixie-Röhren und Zahnräder.
; Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.
;
; Alles Unbewegliche (Holz, Rohre, Rahmen, Zifferblätter) ist ein einziges Bild unter den Controls. Es entsteht neu,
; wenn sich Fenstergröße, Design oder Sprache ändern. Darüber liegen Zeiger, Ziffern und Zahnräder als eigene Controls.
; Tabelle, Diagramme, Reiter, Suche und Menüs sind dieselben wie in den anderen Designs, sie bekommen nur andere Plätze.

#Timer_Steam = 3
#SteamStep = 50                           ; ms zwischen zwei Bildern der Animation
#SteamWidth = 1400                        ; so groß muss das Fenster mindestens sein
#SteamHeight = 800
#Rim = 8                                  ; Dicke der Messingrahmen
#SteamGap = 14                            ; Abstand zwischen den Rahmen
#SteamTop = 40                            ; darüber stehen Status und Auswahl des Designs
#GearMax = 5
#GearFrames = 24                          ; dann sieht jedes Zahnrad wieder aus wie am Anfang

Enumeration 1                             ; THEME\steam
  #Steam_Panel                            ; Instrumententafel
  #Steam_Engine                           ; Maschinenraum
  #Steam_Main                             ; Hauptinstrument
EndEnumeration

Structure STEAMDIAL
  handle.i
  cx.f : cy.f : r.f
  plate.f                                 ; Breite des Schilds darunter
EndStructure

Structure STEAMNIXIE
  handle.i
  text.s                                  ; Ziffern stehen in Röhren, Buchstaben dazwischen
  x.f : y.f : tube.f : high.f
EndStructure

Structure STEAMGEAR
  handle.i
  used.i
  cx.f : cy.f
  teeth.i : pitch.i                      ; Radius = Zähne * Modul / 2
  phase.f                                 ; Winkel eines Zahns im ersten Bild
  dir.i
  key.s
  picture.i[#GearFrames]
EndStructure

Structure STEAMPIPE
  x1.f : y1.f : x2.f : y2.f
  valve.i
EndStructure

Global gSteamBack, gSteamPicture, gSteamKey.s, gSteamShown = -1, gSteamTimer
Global Dim gDial.STEAMDIAL(2), Dim gNixie.STEAMNIXIE(1), Dim gGear.STEAMGEAR(#GearMax - 1)
Global Dim gDialWant.f(3), Dim gDialAt.f(3)       ; in % der Skala: CPU, Speicher, empfangen, gesendet
Global NewList gSteamBox.RECT(), NewList gSteamPipe.STEAMPIPE(), gBoiler.RECT, gTablePlate.f, gTablePlateY.f
Global gGearTurn.f, gGearSpeed.f, gFontNixie, gFontFace, gFontFaceBold

; ---------------------------------------------------------------- was sich bewegt

Procedure SteamNeedle(cx.f, cy.f, angle.f, long.f, wide.f, color.l)
  Protected s.f = Sin(Radian(angle)), c.f = Cos(Radian(angle)), pass, dx.f, dy.f, ink.l
  For pass = 1 To 2                       ; erst der Schatten
    dx = 0 : dy = 0 : ink = color
    If pass = 1 : dx = 1.5 : dy = 2.5 : ink = RGBA(40, 20, 5, 70) : EndIf
    AUI::PathMove(cx + dx - s * long * 0.24 - c * wide, cy + dy + c * long * 0.24 - s * wide)
    AUI::PathLine(cx + dx + s * long, cy + dy - c * long)
    AUI::PathLine(cx + dx - s * long * 0.24 + c * wide, cy + dy + c * long * 0.24 + s * wide)
    AUI::PathClose() : AUI::PathFill(ink)
  Next
EndProcedure

Procedure.l SteamDialProc(control.i, index.i, event.l, value.l, x.f, y.f)
  Protected cx.f, cy.f, r.f, high.f, lamp.f, on, glow.l
  If event <> AUI::#Custom_Paint Or th\steam = 0 : ProcedureReturn : EndIf
  r = gDial(index)\r : cx = x / 2 : cy = 10 + r
  If index < 2
    Put(cx - r * 0.5, cy + r * 0.18, r, r * 0.26, Str(Round(gDialWant(index), #PB_Round_Nearest)) + " %", $16233A, AUI::#Text_Center, r * 0.19, gFontSemi)
    on = Bool(gDialWant(index) >= 80)
    SteamNeedle(cx, cy, -135 + 2.7 * gDialAt(index), r * 0.72, r * 0.035, $0E1626)
  Else                                    ; zwei Zeiger: empfangen dunkel, gesendet rot
    Put(cx - r * 0.42, cy + r * 0.18, r * 0.4, r * 0.26, "↓", $16233A, AUI::#Text_Right, r * 0.2, gFontUi)
    Put(cx + r * 0.02, cy + r * 0.18, r * 0.4, r * 0.26, "↑", $1B2F8C, 0, r * 0.2, gFontUi)
    on = Bool(gDialWant(2) >= 80 Or gDialWant(3) >= 80)
    SteamNeedle(cx, cy, -135 + 2.7 * gDialAt(3), r * 0.6, r * 0.035, $1B2F8C)
    SteamNeedle(cx, cy, -135 + 2.7 * gDialAt(2), r * 0.72, r * 0.035, $0E1626)
  EndIf
  AUI::PaintCircle(cx, cy, r * 0.1, $1C3A5A, 0)
  AUI::PaintCircle(cx, cy, r * 0.082, $4FA0CF, 0)
  AUI::PaintCircle(cx - r * 0.02, cy - r * 0.025, r * 0.04, $A8E0F8, 0)
  ; die Warnlampe sitzt oben auf dem Ring
  lamp = r * 0.075 : If lamp < 6 : lamp = 6 : EndIf
  If lamp > 9 : lamp = 9 : EndIf
  high = 11
  If on
    AUI::PaintCircle(cx, high, lamp + 4, RGBA(255, 70, 20, 60), 0)
    AUI::PaintCircle(cx, high, lamp + 2, RGBA(255, 90, 30, 90), 0)
  EndIf
  AUI::PaintCircle(cx, high, lamp + 1, $123050, 0)
  glow = $101C48 : If on : glow = $2040FF : EndIf
  AUI::PaintCircle(cx, high, lamp - 1, glow, 0)
  glow = RGBA(255, 200, 170, 70) : If on : glow = RGBA(255, 240, 200, 230) : EndIf
  AUI::PaintCircle(cx - lamp * 0.25, high - lamp * 0.3, lamp * 0.3, glow, 0)
EndProcedure

; Platz einer Röhre oder eines Buchstabens, gerechnet in Röhrenbreiten
Procedure.f NixiePart(char.s)
  If FindString("0123456789", char) : ProcedureReturn 1 : EndIf
  ProcedureReturn 0.5
EndProcedure

Procedure.f NixieWide(text.s)
  Protected i, sum.f
  For i = 1 To Len(text) : sum + NixiePart(Mid(text, i, 1)) : Next
  ProcedureReturn sum
EndProcedure

Procedure.l SteamNixieProc(control.i, index.i, event.l, value.l, x.f, y.f)
  Protected i, char.s, left.f, size.f = y * 0.62, tube.f = gNixie(index)\tube, k, dx, dy
  If event <> AUI::#Custom_Paint Or th\steam = 0 : ProcedureReturn : EndIf
  For i = 1 To Len(gNixie(index)\text)
    char = Mid(gNixie(index)\text, i, 1)
    If NixiePart(char) = 1
      Put(left, 0, tube, y * 1.02, "8", RGBA(255, 150, 80, 22), AUI::#Text_Center, size, gFontNixie)      ; die dunklen Drähte dahinter
      AUI::PaintCircle(left + tube / 2, y * 0.52, tube * 0.42, RGBA(255, 90, 10, 26), 0)
      AUI::PaintCircle(left + tube / 2, y * 0.52, tube * 0.3, RGBA(255, 100, 20, 30), 0)
      For k = 0 To 3                      ; der Schein um die Ziffer
        dx = k & 1 : dy = k >> 1
        Put(left + dx * 2.4 - 1.2, dy * 2.4 - 1.2, tube, y * 1.02, char, RGBA(255, 80, 10, 90), AUI::#Text_Center, size, gFontNixie)
      Next
      Put(left, 0, tube, y * 1.02, char, RGB(255, 196, 120), AUI::#Text_Center, size, gFontNixie)
    Else
      Put(left, y * 0.55, tube * 0.5, y * 0.35, char, th\dim, AUI::#Text_Center, y * 0.24, gFontUi)
    EndIf
    left + tube * NixiePart(char)
  Next
EndProcedure

Procedure.l SteamGearProc(control.i, index.i, event.l, value.l, x.f, y.f)
  Protected k
  If event <> AUI::#Custom_Paint Or th\steam = 0 : ProcedureReturn : EndIf
  k = Int(gGearTurn) * gGear(index)\dir % #GearFrames : If k < 0 : k + #GearFrames : EndIf
  If gGear(index)\picture[k] : AUI::PaintPicture(0, 0, x, y, gGear(index)\picture[k], 0, 255) : EndIf
EndProcedure

Procedure.l SteamBackProc(control.i, info.i, event.l, value.l, x.f, y.f)
  If event = AUI::#Custom_Paint And gSteamPicture And th\steam : AUI::PaintPicture(0, 0, x, y, gSteamPicture, 0, 255) : EndIf
EndProcedure

; vor allen anderen anlegen: Was zuletzt kommt, liegt oben
Procedure SteamCreate()
  Protected i
  gSteamBack = AUI::CustomCreate(gView, 0, 0, 0, 0, "", AUI::#Role_Image, @SteamBackProc(), 0)
  For i = 0 To #GearMax - 1 : gGear(i)\handle = AUI::CustomCreate(gView, 0, 0, 0, 0, "", AUI::#Role_Image, @SteamGearProc(), i) : Next
  For i = 0 To 2 : gDial(i)\handle = AUI::CustomCreate(gView, 0, 0, 0, 0, "", AUI::#Role_Image, @SteamDialProc(), i) : Next
  For i = 0 To 1 : gNixie(i)\handle = AUI::CustomCreate(gView, 0, 0, 0, 0, "", AUI::#Role_Text, @SteamNixieProc(), i) : Next
  gNixie(0)\text = "0000" : gNixie(1)\text = "00d00h00m"
EndProcedure

; Windows kann Animationen abschalten
Procedure SteamMoves()
  Protected on.l = 1
  SystemParametersInfo_($1042, 0, @on, 0)      ; SPI_GETCLIENTAREAANIMATION
  ProcedureReturn on
EndProcedure

; ein Schritt der Animation: Die Zeiger gleiten, die Zahnräder drehen sich mit der CPU-Last schneller
Procedure SteamTick()
  Protected i, d.f, moved, before = Int(gGearTurn), Dim redraw(2)
  If th\steam = 0 Or IsIconic_(WindowID(#Win)) : ProcedureReturn : EndIf
  For i = 0 To 3
    d = gDialWant(i) - gDialAt(i)
    If d = 0 : Continue : EndIf
    If Abs(d) < 0.15 : gDialAt(i) = gDialWant(i) : Else : gDialAt(i) + d * 0.22 : EndIf
    moved = i : If moved > 2 : moved = 2 : EndIf
    redraw(moved) = 1
  Next
  For i = 0 To 2 : If redraw(i) : AUI::CustomRedraw(gDial(i)\handle) : EndIf : Next
  gGearSpeed + (0.12 + gDialWant(0) * 0.022 - gGearSpeed) * 0.1
  gGearTurn + gGearSpeed : If gGearTurn >= #GearFrames : gGearTurn - #GearFrames : EndIf
  If Int(gGearTurn) <> before
    For i = 0 To #GearMax - 1 : If gGear(i)\used : AUI::CustomRedraw(gGear(i)\handle) : EndIf : Next
  EndIf
EndProcedure

; Stelle auf der Skala für Netzwerk: je Zehnerpotenz gleich weit, von 1 KB/s bis 1 GB/s
Procedure.f NetScale(v.d)
  Protected p.d
  If v > 1024 : p = Log10(v / 1024) / 6 * 100 : EndIf
  If p > 100 : p = 100 : EndIf
  ProcedureReturn p
EndProcedure

Declare SteamBuild(w, h)
Declare Layout()

; die neue Messung. Läuft auch in den anderen Designs mit, dann stimmt beim Umschalten schon alles
Procedure SteamStats(*s.sysmon_stats)
  Protected i, text.s, wide
  gDialWant(0) = *s\cpu : If gDialWant(0) > 100 : gDialWant(0) = 100 : EndIf
  If *s\memtotal > 0 : gDialWant(1) = (*s\memtotal - *s\memavail) * 100.0 / *s\memtotal : EndIf
  gDialWant(2) = NetScale(*s\netin) : gDialWant(3) = NetScale(*s\netout)
  For i = 0 To 1
    If i = 0
      text = RSet(Str(*s\processes), 4, "0")
    Else
      text = Str(*s\uptime / 86400) : If Len(text) < 2 : text = "0" + text : EndIf
      text + "d" + RSet(Str((*s\uptime % 86400) / 3600), 2, "0") + "h" + RSet(Str((*s\uptime % 3600) / 60), 2, "0") + "m"
    EndIf
    If text <> gNixie(i)\text
      If Len(text) <> Len(gNixie(i)\text) : wide = 1 : EndIf
      gNixie(i)\text = text : AUI::CustomRedraw(gNixie(i)\handle)
    EndIf
    text = AUI::ControlGetText(gNow(3 + i)\value)
    If AUI::ControlGetText(gNixie(i)\handle) <> text : AUI::ControlSetText(gNixie(i)\handle, text) : EndIf
  Next
  If th\steam
    If wide : Layout() : EndIf            ; eine Röhre mehr oder weniger
    If gSteamTimer = 0 : CopyArray(gDialWant(), gDialAt()) : EndIf
    For i = 0 To 2 : AUI::CustomRedraw(gDial(i)\handle) : Next
  EndIf
EndProcedure

; ---------------------------------------------------------------- Zeichnen des Hintergrunds (in Einheiten, nicht in Pixeln)

Procedure SteamRound(x.d, y.d, w.d, h.d, r.d)
  If r > w / 2 : r = w / 2 : EndIf : If r > h / 2 : r = h / 2 : EndIf
  If r <= 0 : AddPathBox(x, y, w, h) : ProcedureReturn : EndIf
  MovePathCursor(x + r, y)
  AddPathArc(x + w, y, x + w, y + h, r) : AddPathArc(x + w, y + h, x, y + h, r)
  AddPathArc(x, y + h, x, y, r) : AddPathArc(x, y, x + w, y, r)
  ClosePath()
EndProcedure

; Messing, von x1, y1 nach x2, y2 dunkler. Jenseits davon begänne der Verlauf von vorn, die Form muss also dazwischen liegen
Procedure SteamBrass(x1.d, y1.d, x2.d, y2.d)
  VectorSourceLinearGradient(x1, y1, x2, y2)
  VectorSourceGradientColor(RGBA(250, 224, 150, 255), 0)
  VectorSourceGradientColor(RGBA(206, 158, 78, 255), 0.25)
  VectorSourceGradientColor(RGBA(150, 104, 44, 255), 0.6)
  VectorSourceGradientColor(RGBA(196, 148, 72, 255), 0.82)
  VectorSourceGradientColor(RGBA(104, 68, 26, 255), 1)
EndProcedure

Procedure SteamRivet(x.d, y.d, r.d)
  AddPathCircle(x + 0.6, y + 0.9, r + 0.6) : VectorSourceColor(RGBA(20, 10, 2, 150)) : FillPath()
  AddPathCircle(x, y, r)
  VectorSourceCircularGradient(x, y, r * 1.2, -r * 0.4, -r * 0.4)
  VectorSourceGradientColor(RGBA(255, 238, 180, 255), 0) : VectorSourceGradientColor(RGBA(190, 140, 66, 255), 0.5) : VectorSourceGradientColor(RGBA(84, 52, 18, 255), 1)
  FillPath()
EndProcedure

Procedure SteamWood(w.d, h.d)
  Protected y.d, x.d, i, gy.d, tint, plank.d = 88, shift.d
  RandomSeed(11)                          ; die Maserung bleibt immer dieselbe
  While y < h
    tint = Random(14)
    VectorSourceLinearGradient(0, y, 0, y + plank)
    VectorSourceGradientColor(RGBA(62 + tint, 36 + tint / 2, 21 + tint / 3, 255), 0)
    VectorSourceGradientColor(RGBA(50 + tint, 28 + tint / 2, 16 + tint / 3, 255), 0.5)
    VectorSourceGradientColor(RGBA(38 + tint, 20 + tint / 2, 11 + tint / 3, 255), 1)
    AddPathBox(0, y, w, plank) : FillPath()
    For i = 1 To 11
      gy = y + 4 + Random(80) : shift = Random(100) / 10 - 5
      MovePathCursor(0, gy)
      x = 0
      While x < w
        AddPathCurve(x + 110, gy + shift, x + 220, gy - shift, x + 330, gy + shift * 0.3)
        x + 330
      Wend
      If i % 3 = 0 : VectorSourceColor(RGBA(150, 92, 50, 34)) : Else : VectorSourceColor(RGBA(14, 6, 2, 60)) : EndIf
      StrokePath(0.6 + Random(14) / 10)
    Next
    AddPathBox(0, y + plank - 2, w, 2) : VectorSourceColor(RGBA(8, 3, 1, 200)) : FillPath()
    AddPathBox(0, y, w, 1) : VectorSourceColor(RGBA(170, 110, 66, 50)) : FillPath()
    y + plank
  Wend
  AddPathBox(0, 0, w, h)                  ; zum Rand hin dunkler
  VectorSourceCircularGradient(w / 2, h / 2, Sqr(w * w + h * h) / 2)
  VectorSourceGradientColor(RGBA(0, 0, 0, 0), 0) : VectorSourceGradientColor(RGBA(0, 0, 0, 20), 0.55) : VectorSourceGradientColor(RGBA(0, 0, 0, 150), 1)
  FillPath()
EndProcedure

; ein Rahmen aus Messing mit Nieten, innen dunkel
Procedure SteamFrame(x.d, y.d, w.d, h.d)
  Protected i, n
  SteamRound(x + 2, y + 4, w, h, 6) : VectorSourceColor(RGBA(0, 0, 0, 110)) : FillPath()
  SteamRound(x, y, w, h, 5) : SteamBrass(x, y - 1, x, y + h + 1) : FillPath()
  SteamRound(x + 0.5, y + 0.5, w - 1, h - 1, 5) : VectorSourceColor(RGBA(60, 34, 10, 255)) : StrokePath(1)
  AddPathBox(x + #Rim - 1.5, y + #Rim - 1.5, w - 2 * #Rim + 3, h - 2 * #Rim + 3) : VectorSourceColor(RGBA(48, 26, 8, 255)) : FillPath()
  AddPathBox(x + #Rim, y + #Rim, w - 2 * #Rim, h - 2 * #Rim) : VectorSourceColor(RGBA(34, 21, 13, 255)) : FillPath()
  n = Round(w / 130, #PB_Round_Up)
  For i = 0 To n : SteamRivet(x + 5 + (w - 10) * i / n, y + 4, 2) : SteamRivet(x + 5 + (w - 10) * i / n, y + h - 4, 2) : Next
  n = Round(h / 130, #PB_Round_Up)
  For i = 1 To n - 1 : SteamRivet(x + 4, y + 5 + (h - 10) * i / n, 2) : SteamRivet(x + w - 4, y + 5 + (h - 10) * i / n, 2) : Next
EndProcedure

; ein graviertes Schild, ohne Text ein dunkles für helle Schrift
Procedure SteamPlate(x.d, y.d, w.d, h.d, text.s)
  Protected tw.d
  SteamRound(x + 1, y + 2, w, h, 4) : VectorSourceColor(RGBA(0, 0, 0, 120)) : FillPath()
  SteamRound(x, y, w, h, 4) : SteamBrass(x, y - 1, x, y + h + 1) : FillPath()
  If text = ""
    SteamRound(x + 2.5, y + 2.5, w - 5, h - 5, 3) : VectorSourceColor(RGBA(28, 17, 10, 255)) : FillPath()
  Else
    SteamRound(x + 1.5, y + 1.5, w - 3, h - 3, 3) : VectorSourceColor(RGBA(70, 40, 12, 200)) : StrokePath(0.8)
    FaceFont(gFontFaceBold, h * 0.72) : tw = FaceWidth(text)
    VectorSourceColor(RGBA(50, 28, 8, 255))
    MovePathCursor(x + (w - tw) / 2, y + (h - FaceHeight(text)) / 2) : FaceText(text)
    SteamRivet(x + 7, y + h / 2, 1.8) : SteamRivet(x + w - 7, y + h / 2, 1.8)
  EndIf
EndProcedure

Procedure SteamLine(x1.d, y1.d, x2.d, y2.d, wide.d, color)
  MovePathCursor(x1, y1) : AddPathLine(x2, y2) : VectorSourceColor(color) : StrokePath(wide)
EndProcedure

Procedure SteamPipePaint(*p.STEAMPIPE)
  Protected x.d, y.d, i, a.d, dx.d, dy.d, k
  With *p
    dx = Bool(\y1 = \y2) : dy = 1 - dx     ; Richtung: waagerecht oder senkrecht
    SteamLine(\x1 + 2, \y1 + 4, \x2 + 2, \y2 + 4, 13, RGBA(0, 0, 0, 90))
    SteamLine(\x1, \y1, \x2, \y2, 13, RGBA(74, 32, 14, 255))
    SteamLine(\x1, \y1, \x2, \y2, 10, RGBA(146, 72, 36, 255))
    SteamLine(\x1 - dy * 1.5, \y1 - dx * 1.5, \x2 - dy * 1.5, \y2 - dx * 1.5, 5, RGBA(196, 112, 62, 255))
    SteamLine(\x1 - dy * 2.5, \y1 - dx * 2.5, \x2 - dy * 2.5, \y2 - dx * 2.5, 1.6, RGBA(255, 206, 160, 210))
    If \valve
      x = (\x1 + \x2) / 2 : y = (\y1 + \y2) / 2
      For k = -1 To 1 Step 2              ; zwei Flansche
        AddPathBox(x + dx * k * 13 - 3 - dy * 7, y + dy * k * 13 - 3 - dx * 7, 6 + dy * 14, 6 + dx * 14)
        SteamBrass(x - 10, y - 10, x + 10, y + 10) : FillPath()
      Next
      AddPathCircle(x + 1.5, y + 3, 14) : VectorSourceColor(RGBA(0, 0, 0, 90)) : StrokePath(5)
      AddPathCircle(x, y, 14) : VectorSourceColor(RGBA(84, 18, 10, 255)) : StrokePath(5.5)
      AddPathCircle(x, y, 14) : VectorSourceColor(RGBA(176, 48, 30, 255)) : StrokePath(3.5)
      For i = 0 To 4
        a = Radian(i * 72 + 15) : SteamLine(x, y, x + Sin(a) * 12, y - Cos(a) * 12, 3, RGBA(150, 38, 24, 255))
      Next
      SteamRivet(x, y, 4)
    EndIf
  EndWith
EndProcedure

Procedure SteamBoilerPaint()
  Protected x.d = gBoiler\left, y.d = gBoiler\top, w.d = gBoiler\right - x, h.d = gBoiler\bottom - y, i, k, by.d
  If w <= 0 : ProcedureReturn : EndIf
  SteamRound(x + 3, y + 6, w, h, 34) : VectorSourceColor(RGBA(0, 0, 0, 130)) : FillPath()
  SteamRound(x, y, w, h, 34)
  VectorSourceLinearGradient(x, 0, x + w, 0)
  VectorSourceGradientColor(RGBA(52, 22, 10, 255), 0) : VectorSourceGradientColor(RGBA(150, 78, 42, 255), 0.16)
  VectorSourceGradientColor(RGBA(200, 118, 70, 255), 0.3) : VectorSourceGradientColor(RGBA(126, 62, 32, 255), 0.6)
  VectorSourceGradientColor(RGBA(78, 36, 18, 255), 0.86) : VectorSourceGradientColor(RGBA(40, 16, 8, 255), 1)
  FillPath()
  For i = 0 To 3                          ; genietete Bänder
    by = y + 26 + (h - 66) * i / 3
    AddPathBox(x - 2, by, w + 4, 14) : SteamBrass(x - 3, 0, x + w + 3, 0) : FillPath()
    AddPathBox(x - 2, by + 13, w + 4, 2) : VectorSourceColor(RGBA(20, 8, 2, 150)) : FillPath()
    For k = 0 To Int(w / 24) : SteamRivet(x + 8 + (w - 16) * k / Int(w / 24), by + 7, 2.2) : Next
  Next
EndProcedure

Procedure.d SteamAngle(percent.d)
  ProcedureReturn Radian(-135 + 2.7 * percent)
EndProcedure

Procedure SteamDialPaint(index)
  Protected cx.d = gDial(index)\cx, cy.d = gDial(index)\cy, r.d = gDial(index)\r, i, n, a.d, long.d, text.s, size.d, k.d, w.d
  AddPathCircle(cx + 2, cy + 5, r + 1) : VectorSourceColor(RGBA(0, 0, 0, 130)) : FillPath()
  AddPathCircle(cx, cy, r) : SteamBrass(cx - r * 0.72, cy - r * 0.72, cx + r * 0.72, cy + r * 0.72) : FillPath()
  AddPathCircle(cx, cy, r - 0.5) : VectorSourceColor(RGBA(58, 32, 8, 255)) : StrokePath(1)
  AddPathCircle(cx, cy, r * 0.92) : SteamBrass(cx + r * 0.7, cy + r * 0.7, cx - r * 0.7, cy - r * 0.7) : FillPath()
  AddPathCircle(cx, cy, r * 0.875) : VectorSourceColor(RGBA(46, 26, 8, 255)) : FillPath()
  AddPathCircle(cx, cy, r * 0.86)
  VectorSourceCircularGradient(cx, cy, r * 0.86, -r * 0.2, -r * 0.25)
  VectorSourceGradientColor(RGBA(252, 243, 218, 255), 0) : VectorSourceGradientColor(RGBA(243, 228, 190, 255), 0.6) : VectorSourceGradientColor(RGBA(204, 176, 122, 255), 1)
  FillPath()
  For i = 0 To 7                          ; Schrauben im Ring
    a = Radian(i * 45 + 22.5) : SteamRivet(cx + Sin(a) * r * 0.955, cy - Cos(a) * r * 0.955, r * 0.022 + 0.6)
  Next
  ; Skala: der rote Bereich beginnt bei 80 %
  AddPathCircle(cx, cy, r * 0.79, -225, 45) : VectorSourceColor(RGBA(58, 35, 22, 255)) : StrokePath(1)
  AddPathCircle(cx, cy, r * 0.755, -9, 45) : VectorSourceColor(RGBA(184, 44, 26, 235)) : StrokePath(r * 0.07)
  n = 50 : If index = 2 : n = 30 : EndIf
  For i = 0 To n
    a = SteamAngle(i * 100.0 / n) : long = 0.04 : If i % 5 = 0 : long = 0.09 : EndIf
    SteamLine(cx + Sin(a) * r * 0.79, cy - Cos(a) * r * 0.79, cx + Sin(a) * r * (0.79 - long), cy - Cos(a) * r * (0.79 - long), 0.6 + r * 0.008 * Bool(i % 5 = 0), RGBA(58, 35, 22, 255))
  Next
  size = r * 0.125 : If size < 8.5 : size = 8.5 : EndIf
  If index = 2 : size * 0.88 : EndIf
  FaceFont(gFontFaceBold, size) : VectorSourceColor(RGBA(58, 35, 22, 255))
  n = 5 : If index = 2 : n = 6 : ElseIf r > 110 : n = 10 : EndIf
  For i = 0 To n
    If index = 2 : text = StringField("1K,10K,100K,1M,10M,100M,1G", i + 1, ",") : Else : text = Str(i * 100 / n) : EndIf
    a = SteamAngle(i * 100.0 / n) : k = r * (0.57 - 0.03 * Bool(index = 2)) : w = FaceWidth(text)
    MovePathCursor(cx + Sin(a) * k - w / 2, cy - Cos(a) * k - FaceHeight(text) / 2) : FaceText(text)
  Next
  If th\steam = #Steam_Main And index = 0      ; durch ein Fenster sieht man ins Uhrwerk
    AddPathCircle(cx, cy - r * 0.27, r * 0.185) : SteamBrass(cx, cy - r * 0.46, cx, cy - r * 0.08) : FillPath()
    AddPathCircle(cx, cy - r * 0.27, r * 0.165) : VectorSourceColor(RGBA(30, 17, 9, 255)) : FillPath()
  EndIf
  SteamPlate(cx - gDial(index)\plate / 2, cy + r + 5, gDial(index)\plate, 39, "")
EndProcedure

Procedure SteamNixiePaint(index)
  Protected i, x.d = gNixie(index)\x, y.d = gNixie(index)\y, w.d = gNixie(index)\tube, h.d = gNixie(index)\high, char.s, all.d = w * NixieWide(gNixie(index)\text)
  SteamRound(x - 9, y + h - 9, all + 18, 17, 4) : SteamBrass(x, y + h - 10, x, y + h + 9) : FillPath()      ; der Sockel
  SteamRound(x - 8.5, y + h - 8.5, all + 17, 16, 4) : VectorSourceColor(RGBA(56, 32, 10, 255)) : StrokePath(1)
  SteamRivet(x - 3, y + h, 2) : SteamRivet(x + all + 3, y + h, 2)
  For i = 1 To Len(gNixie(index)\text)
    char = Mid(gNixie(index)\text, i, 1)
    If NixiePart(char) = 1
      SteamRound(x + 1.5, y, w - 3, h - 2, w * 0.42)
      VectorSourceLinearGradient(x, 0, x + w, 0)
      VectorSourceGradientColor(RGBA(96, 60, 38, 255), 0) : VectorSourceGradientColor(RGBA(34, 18, 12, 255), 0.25)
      VectorSourceGradientColor(RGBA(22, 11, 8, 255), 0.7) : VectorSourceGradientColor(RGBA(78, 46, 28, 255), 1)
      FillPath()
      SteamRound(x + 1.5, y, w - 3, h - 2, w * 0.42) : VectorSourceColor(RGBA(214, 170, 130, 120)) : StrokePath(1)
      SteamLine(x + w * 0.22, y + h * 0.2, x + w * 0.22, y + h * 0.75, w * 0.06, RGBA(255, 236, 210, 60))      ; Glanz auf dem Glas
      AddPathBox(x + 2, y + h - 9, w - 4, 7) : SteamBrass(x, 0, x + w, 0) : FillPath()
    EndIf
    x + w * NixiePart(char)
  Next
EndProcedure

; ---------------------------------------------------------------- Zahnräder

Procedure SteamGearPath(c.d, r.d, m.d, teeth, angle.d)
  Protected i, k, a.d, p.d = 360 / teeth, Dim at.d(3), Dim rad.d(3)
  at(0) = -0.30 : at(1) = -0.14 : at(2) = 0.14 : at(3) = 0.30
  rad(0) = r - m * 1.05 : rad(1) = r + m * 0.85 : rad(2) = rad(1) : rad(3) = rad(0)
  For i = 0 To teeth - 1
    For k = 0 To 3
      a = Radian(angle + (i + at(k)) * p)
      If i = 0 And k = 0 : MovePathCursor(c + Sin(a) * rad(k), c - Cos(a) * rad(k)) : Else : AddPathLine(c + Sin(a) * rad(k), c - Cos(a) * rad(k)) : EndIf
    Next
  Next
  ClosePath()
EndProcedure

Procedure SteamGearFree(*g.STEAMGEAR)
  Protected k
  For k = 0 To #GearFrames - 1 : If *g\picture[k] : AUI::ObjectFree(*g\picture[k]) : *g\picture[k] = 0 : EndIf : Next
EndProcedure

; alle Bilder eines Zahnrads. Je drei Zähne steht eine Speiche, nach drei Zähnen beginnt es also von vorn
Procedure SteamGearBuild(*g.STEAMGEAR)
  Protected key.s = Str(*g\teeth) + "|" + Str(*g\pitch) + "|" + StrF(*g\phase, 2) + "|" + StrF(gScale, 3), k, i, image
  Protected m.d = *g\pitch, r.d = *g\teeth * m / 2, half.d = r + m + 3, c.d = half, angle.d, p.d = 360 / *g\teeth, spokes = *g\teeth / 3, a.d, inner.d
  If key = *g\key : ProcedureReturn : EndIf
  *g\key = key
  SteamGearFree(*g)
  For k = 0 To #GearFrames - 1
    image = CreateImage(#PB_Any, Round(2 * half * gScale, #PB_Round_Nearest), Round(2 * half * gScale, #PB_Round_Nearest), 32, #PB_Image_Transparent)
    If image = 0 : Continue : EndIf
    If StartVectorDrawing(ImageVectorOutput(image))
      ScaleCoordinates(gScale, gScale)
      angle = *g\phase + 3 * p * k / #GearFrames
      inner = r - m * 2.3
      SteamGearPath(c + 1.5, r, m, *g\teeth, angle) : VectorSourceColor(RGBA(0, 0, 0, 90)) : FillPath()
      SteamGearPath(c, r, m, *g\teeth, angle) : SteamBrass(c - (r + m) * 0.72, c - (r + m) * 0.72, c + (r + m) * 0.72, c + (r + m) * 0.72) : FillPath()
      SteamGearPath(c, r, m, *g\teeth, angle) : VectorSourceColor(RGBA(60, 34, 10, 255)) : StrokePath(0.9)
      AddPathCircle(c, c, inner) : VectorSourceColor(RGBA(30, 17, 9, 255)) : FillPath()
      For i = 0 To spokes - 1
        a = Radian(angle + i * 360 / spokes)
        SteamLine(c, c, c + Sin(a) * (inner + 1), c - Cos(a) * (inner + 1), m * 1.15 + 1.4, RGBA(60, 34, 10, 255))
        SteamLine(c, c, c + Sin(a) * (inner + 1), c - Cos(a) * (inner + 1), m * 1.15, RGBA(190, 142, 68, 255))
      Next
      AddPathCircle(c, c, inner) : VectorSourceColor(RGBA(60, 34, 10, 255)) : StrokePath(1)
      AddPathCircle(c, c, m * 1.5) : SteamBrass(c + m * 1.1, c + m * 1.1, c - m * 1.1, c - m * 1.1) : FillPath()
      AddPathCircle(c, c, m * 1.5) : VectorSourceColor(RGBA(60, 34, 10, 255)) : StrokePath(0.9)
      SteamRivet(c, c, m * 0.6)
      StopVectorDrawing()
      *g\picture[k] = AUI::PictureFromImage(ImageID(image))
    EndIf
    FreeImage(image)
  Next
EndProcedure

Procedure SteamGearSet(index, cx.f, cy.f, teeth, pitch, phase.f, dir)
  Protected half.f = teeth * pitch / 2 + pitch + 3
  With gGear(index)
    \used = 1 : \cx = cx : \cy = cy : \teeth = teeth : \pitch = pitch : \phase = phase : \dir = dir
    SteamGearBuild(@gGear(index))
    PlaceControl(\handle, Round(cx - half, #PB_Round_Nearest), Round(cy - half, #PB_Round_Nearest), Round(2 * half, #PB_Round_Nearest), Round(2 * half, #PB_Round_Nearest))
  EndWith
EndProcedure

; setzt ein Zahnrad so an ein anderes, dass die Zähne ineinandergreifen. toward = Richtung in Grad, 0 ist oben
Procedure SteamGearMesh(index, other, teeth, toward.f)
  Protected *o.STEAMGEAR = @gGear(other), away.f = (*o\teeth + teeth) * *o\pitch / 2.0, u.f, p.f = 360.0 / teeth
  u = (toward - *o\phase) / (360.0 / *o\teeth) : u - Round(u, #PB_Round_Down)
  SteamGearSet(index, *o\cx + Sin(Radian(toward)) * away, *o\cy - Cos(Radian(toward)) * away, teeth, *o\pitch, toward + 180 + (u - 0.5) * p, -*o\dir)
EndProcedure

; ---------------------------------------------------------------- Anordnung

Procedure SteamPipeAdd(x1.f, y1.f, x2.f, y2.f, valve)
  AddElement(gSteamPipe())
  gSteamPipe()\x1 = x1 : gSteamPipe()\y1 = y1 : gSteamPipe()\x2 = x2 : gSteamPipe()\y2 = y2 : gSteamPipe()\valve = valve
EndProcedure

Procedure SteamDialSet(index, cx, cy, r, plate)
  With gDial(index)
    \cx = cx : \cy = cy : \r = r : \plate = plate
    PlaceControl(\handle, cx - r - 4, cy - r - 10, 2 * r + 8, 2 * r + 14)
  EndWith
  PlaceControl(gNow(index)\caption, cx - r * 0.6, cy + r * 0.48, r * 1.2, r * 0.26)
  PlaceControl(gNow(index)\value, cx - plate / 2 + 4, cy + r + 9, plate - 8, 18)
  PlaceControl(gNow(index)\note, cx - plate / 2 + 4, cy + r + 26, plate - 8, 15)
EndProcedure

; Röhren mitten in den Bereich, darüber die Überschrift, darunter die Einzelheiten
Procedure SteamNixieSet(index, x, y, w, tube.f, high)
  Protected all.f = tube * NixieWide(gNixie(index)\text)
  With gNixie(index)
    \tube = tube : \high = high : \x = Int(x + (w - all) / 2) : \y = y + 17
    PlaceControl(\handle, \x, \y, Round(all, #PB_Round_Up), high - 8)
  EndWith
  PlaceControl(gNow(3 + index)\caption, x, y, w, 16)
  PlaceControl(gNow(3 + index)\note, x, y + 17 + high + 9, w, 15)
EndProcedure

Procedure SteamBoxAdd(x, y, w, h)
  AddElement(gSteamBox()) : SetRect_(@gSteamBox(), x, y, x + w, y + h)
EndProcedure

Procedure SteamChartSet(index, *c.CHART, x, y, w, h)
  SteamBoxAdd(x, y, w, h)
  SetRect_(@gArea(index), x, y, x + w, y + h)
  PlaceControl(*c\handle, x + #Rim, y + #Rim, w - 2 * #Rim, h - 2 * #Rim)
EndProcedure

Procedure SteamPanelSet(x, y, w, h)
  Protected top
  SteamBoxAdd(x, y, w, h)
  SetRect_(@gArea(3), x, y, x + w, y + h)
  x + #Rim : y + #Rim : w - 2 * #Rim : h - 2 * #Rim : top = y + 2 + th\tab
  PlaceControl(gPanel, x, y, w, h)
  PlaceControl(gDisk\handle, x + 1, top, w - 2, h - 3 - th\tab)
  PlaceControl(gInfo, x + 1, top, w - 2, h - 3 - th\tab)
  PlaceControl(gClocks\handle, x + 1, top, w - 2, h - 3 - th\tab)
EndProcedure

Procedure SteamTableSet(x, y, w, h)
  SteamBoxAdd(x, y, w, h)
  gTablePlate = x + w / 2 : gTablePlateY = y - 6
  x + #Rim : y + #Rim : w - 2 * #Rim : h - 2 * #Rim
  PlaceControl(gPick, x + 6, y + 8, w - 6 - 134 - gFinding * 250, 16)
  PlaceControl(gFindLabel, x + w - 4 - 124 - 254, y + 8, 44, 16)
  PlaceControl(gFind, x + w - 4 - 124 - 8 - 196, y + 4, 196, 22)
  PlaceControl(gKill, x + w - 4 - 124, y + 4, 124, 22)
  PlaceControl(gTable, x, y + 30, w, h - 30)
EndProcedure

; drei Räder untereinander in einem Bereich
Procedure SteamTrain(cx.f, y.f, h.f)
  Protected m = Int(h / 37)
  If m > 8 : m = 8 : EndIf
  If m < 3 : m = 3 : EndIf
  SteamGearSet(0, cx + m * 1.5, y + h / 2 - m * 7, 18, m, 0, 1)
  SteamGearMesh(1, 0, 12, 200)
  SteamGearMesh(2, 1, 9, 118)
EndProcedure

; oben die Instrumente, darunter die Verläufe, unten Reiter und Prozesse
Procedure SteamPanelLayout(w, h)
  Protected high = h * 0.31, cw = w / 5, r, i, y, rest, chart, x, left, tube.f, tall, zone
  If high > 330 : high = 330 : EndIf
  r = (high - 60) / 2 : If r > cw / 2 - 14 : r = cw / 2 - 14 : EndIf
  For i = 0 To 2 : SteamDialSet(i, 14 + cw * i + cw / 2, #SteamTop + 12 + r, r, 212) : Next
  y = #SteamTop + high + #SteamGap
  SteamPipeAdd(gDial(0)\cx, gDial(0)\cy, gDial(1)\cx, gDial(0)\cy, 1)
  SteamPipeAdd(gDial(1)\cx, gDial(0)\cy, gDial(2)\cx, gDial(0)\cy, 1)
  left = 14 + 3 * cw + 6 : zone = w - 14 - left
  SteamPipeAdd(gDial(2)\cx, gDial(0)\cy, left + 40, gDial(0)\cy, 0)
  For i = 0 To 2 : SteamPipeAdd(gDial(i)\cx, gDial(i)\cy, gDial(i)\cx, y + 4, 0) : Next
  tall = (high - 114) / 2 : tube = tall * 0.56
  If tube * 7.8 > zone - 170 : tube = (zone - 170) / 7.8 : EndIf
  SteamBoxAdd(left, #SteamTop, zone - 160, high)
  SteamNixieSet(0, left + #Rim, #SteamTop + 10, zone - 160 - 2 * #Rim, tube, tall)
  SteamNixieSet(1, left + #Rim, #SteamTop + 10 + tall + 47, zone - 160 - 2 * #Rim, tube, tall)
  SteamTrain(w - 14 - 76, #SteamTop, high)
  rest = h - 8 - y : chart = (rest - #SteamGap) * 0.48
  cw = (w - 28 - 2 * #SteamGap) / 3 : x = 14 + cw + #SteamGap
  SteamChartSet(0, @gCpu, 14, y, cw, chart)
  SteamChartSet(1, @gMem, x, y, cw, chart)
  SteamChartSet(2, @gNet, x + cw + #SteamGap, y, w - 14 - x - cw - #SteamGap, chart)
  y + chart + #SteamGap
  SteamPanelSet(14, y, cw, h - 8 - y)
  SteamTableSet(x, y, w - 14 - x, h - 8 - y)
EndProcedure

; links der Kessel mit den Instrumenten, Rohre führen zu den Verläufen, rechts die Prozesse
Procedure SteamEngineLayout(w, h)
  Protected low = h * 0.25, row, r, i, col, x, y, cw, left, tube.f, tall, top, *c.CHART
  If low < 176 : low = 176 : EndIf
  row = (h - 8 - #SteamTop - low - #SteamGap) / 3 : r = (row - 62) / 2
  col = 2 * r + 50 : If col < 236 : col = 236 : EndIf
  SetRect_(@gBoiler, 14, #SteamTop, 14 + col, #SteamTop + 3 * row)
  x = 14 + col + 46 : cw = (w - 14 - x) * 0.44 : If w < 1700 : cw = (w - 14 - x) * 0.35 : EndIf
  For i = 0 To 2
    y = #SteamTop + i * row
    SteamDialSet(i, 14 + col / 2, y + 13 + r, r, 212)
    SteamPipeAdd(14 + col - 6, y + 13 + r, x + 4, y + 13 + r, 1)
    *c = @gCpu : If i = 1 : *c = @gMem : ElseIf i = 2 : *c = @gNet : EndIf
    ; der CPU-Verlauf hat eine lange Legende und wird deshalb höher
    top = #SteamTop : If i : top + 3 * row * (0.1 + 0.3 * i) : EndIf
    tall = 3 * row * 0.3 : If i = 0 : tall = 3 * row * 0.4 : EndIf
    SteamChartSet(i, *c, x, top, cw, tall - #SteamGap)
  Next
  SteamTableSet(x + cw + #SteamGap, #SteamTop, w - 14 - x - cw - #SteamGap, 3 * row - #SteamGap)
  y = #SteamTop + 3 * row
  SteamPipeAdd(14 + col / 2, y - 4, 14 + col / 2, y + #SteamGap + 4, 0)
  y + #SteamGap : low = h - 8 - y
  tall = (low - 114) / 2 : If tall > 90 : tall = 90 : EndIf
  tube = tall * 0.6 : left = 14 + tube * 7.6 + 40 : If left < 14 + col : left = 14 + col : EndIf
  SteamBoxAdd(14, y, left - 14, low)
  SteamNixieSet(0, 22, y + 10 + (low - 114 - 2 * tall) / 4, left - 30, tube, tall)
  SteamNixieSet(1, 22, y + 10 + tall + 47 + (low - 114 - 2 * tall) / 2, left - 30, tube, tall)
  SteamTrain(w - 14 - 76, y, low)
  SteamPanelSet(left + #SteamGap, y, w - 14 - 160 - left - #SteamGap, low)
EndProcedure

; in der Mitte das große CPU-Instrument, daneben Speicher und Netzwerk, unten CPU-Verlauf, Reiter und Prozesse
Procedure SteamMainLayout(w, h)
  Protected low = h * 0.36, high, r, big, side, cx = w / 2, cy, chart, y, i, x, tube.f, tall, zone, m, cw, pw, sx, sy
  If low < 236 : low = 236 : EndIf
  high = h - 8 - #SteamTop - low - #SteamGap
  big = (high - 62) / 2 : If big > (w - 28 - 48 - 860) / 2 : big = (w - 28 - 48 - 860) / 2 : EndIf
  If big > 270 : big = 270 : EndIf
  side = cx - big - 24 - 14
  cy = #SteamTop + 12 + big + (high - 62 - 2 * big) / 2
  chart = high * 0.5 : y = #SteamTop + chart
  r = (high - chart - 66) / 2 : If r > 110 : r = 110 : EndIf
  x = 14 + side - 112
  SteamPipeAdd(x, y + 14 + r, cx, y + 14 + r, 0) : SteamPipeAdd(cx, y + 14 + r, w - x, y + 14 + r, 0)
  SteamPipeAdd(x, y - 6, x, y + 14 + r, 0) : SteamPipeAdd(w - x, y - 6, w - x, y + 14 + r, 0)
  SteamPipeAdd(cx, cy, cx, h - 8 - low + 4, 0)
  SteamPipeAdd(14 + side - 6, #SteamTop + chart / 2, cx, #SteamTop + chart / 2, 0) : SteamPipeAdd(cx, #SteamTop + chart / 2, w - 8 - side, #SteamTop + chart / 2, 0)
  SteamDialSet(0, cx, cy, big, 230)
  SteamDialSet(1, x, y + 14 + r, r, 212) : SteamDialSet(2, w - x, y + 14 + r, r, 212)
  SteamChartSet(1, @gMem, 14, #SteamTop, side, chart) : SteamChartSet(2, @gNet, w - 14 - side, #SteamTop, side, chart)
  zone = side - 232
  tube = (zone - 44) / 7.5 : If tube > 46 : tube = 46 : EndIf
  tall = tube * 1.75 : If tall > high - chart - 70 : tall = high - chart - 70 : EndIf
  i = y + (high - chart - tall - 42) / 2
  SteamBoxAdd(14, i - 14, zone, tall + 68) : SteamBoxAdd(w - 14 - zone, i - 14, zone, tall + 68)
  SteamNixieSet(0, 14, i, zone, tube, tall) : SteamNixieSet(1, w - 14 - zone, i, zone, tube, tall)
  m = Int(big * 0.16 / 5.6) : If m < 3 : m = 3 : EndIf
  For i = 0 To 3                          ; in jeder Ecke um das Instrument eins
    sx = 1 - 2 * (i & 1) : sy = 1 - (i & 2)
    SteamGearSet(i, cx + sx * big * 0.87, cy + sy * big * 0.87, 9, m, 10, sx)
  Next
  m = Int(big * 0.16 / 7) : If m < 2 : m = 2 : EndIf
  SteamGearSet(4, cx, cy - big * 0.27, 12, m, 0, 1)
  y = h - 8 - low
  cw = (w - 28 - 2 * #SteamGap) * 0.27 : pw = (w - 28 - 2 * #SteamGap) * 0.25
  If w < 1700 : cw = (w - 28 - 2 * #SteamGap) * 0.25 : pw = (w - 28 - 2 * #SteamGap) * 0.21 : EndIf      ; die Tabelle braucht den Platz
  SteamChartSet(0, @gCpu, 14, y, cw, low)
  SteamPanelSet(14 + cw + #SteamGap, y, pw, low)
  x = 14 + cw + pw + 2 * #SteamGap
  SteamTableSet(x, y, w - 14 - x, low)
EndProcedure

; was nur in diesen Designs zu sehen ist oder nur in den anderen
Procedure SteamShow(on)
  Protected i, timer
  If gSteamShown <> on
    gSteamShown = on
    ShowControl(gSteamBack, #True) : If on = 0 : PlaceControl(gSteamBack, 0, 0, 1, 1) : AUI::CustomRedraw(gSteamBack) : EndIf      ; ganz verschwindet er in Tidy()
     ShowControl(gFrame, 1 - on)
    For i = 0 To 2 : ShowControl(gDial(i)\handle, on) : Next
    For i = 0 To 1
      ShowControl(gNixie(i)\handle, on) : ShowControl(gNow(3 + i)\value, 1 - on)
      ShowControl(gNow(i)\bar, 1 - on)
    Next
    If on = 0
      For i = 0 To #GearMax - 1 : ShowControl(gGear(i)\handle, 0) : SteamGearFree(@gGear(i)) : gGear(i)\key = "" : Next
      If gSteamPicture : AUI::ObjectFree(gSteamPicture) : gSteamPicture = 0 : EndIf
      gSteamKey = ""
    EndIf
  EndIf
  timer = Bool(on And SteamMoves())
  If timer <> gSteamTimer
    gSteamTimer = timer
    If timer : AddWindowTimer(#Win, #Timer_Steam, #SteamStep) : Else : RemoveWindowTimer(#Win, #Timer_Steam) : EndIf
  EndIf
EndProcedure

; h ohne die Statusleiste
Procedure SteamLayout(w, h)
  Protected i
  SteamShow(#True)
  ClearList(gSteamBox()) : ClearList(gSteamPipe()) : SetRect_(@gBoiler, 0, 0, 0, 0)
  For i = 0 To #GearMax - 1 : gGear(i)\used = 0 : Next
  PlaceControl(gSteamBack, 0, 0, w, h + 22)
  PlaceControl(gStatus, 24, 12, w - 24 - 350, 17)
  PlaceControl(gThemeLabel, w - 330, 12, 60, 17)
  PlaceControl(gTheme, w - 262, 7, 240, 24)
  Select th\steam
    Case #Steam_Panel : SteamPanelLayout(w, h)
    Case #Steam_Engine : SteamEngineLayout(w, h)
    Default : SteamMainLayout(w, h)
  EndSelect
  For i = 0 To #GearMax - 1 : ShowControl(gGear(i)\handle, gGear(i)\used) : Next
  PlaceControl(gBar, 0, h, w, 22)
  SteamBuild(w, h + 22)
EndProcedure

; zeichnet den Hintergrund neu, wenn sich etwas daran geändert hat
Procedure SteamBuild(w, h)
  Protected key.s = Str(w) + "|" + Str(h) + "|" + Str(th\steam) + "|" + Str(gGerman) + "|" + StrF(gScale, 3) + "|" + Str(Len(gNixie(0)\text)) + "|" + Str(Len(gNixie(1)\text))
  Protected image, i, tw.d, text.s = Tr("Processes")
  If key = gSteamKey : ProcedureReturn : EndIf
  If gFontFace = 0
    gFontFace = FaceLoad("Palatino Linotype", 0) : gFontFaceBold = FaceLoad("Palatino Linotype", 1)
  EndIf
  image = CreateImage(#PB_Any, Round(w * gScale, #PB_Round_Nearest), Round(h * gScale, #PB_Round_Nearest), 32)
  If image = 0 : ProcedureReturn : EndIf
  If StartVectorDrawing(ImageVectorOutput(image))
    ScaleCoordinates(gScale, gScale)
    SteamWood(w, h)
    SteamPlate(14, 6, w - 28, 27, "")
    SteamBoilerPaint()
    ForEach gSteamPipe() : SteamPipePaint(@gSteamPipe()) : Next
    ForEach gSteamBox() : SteamFrame(gSteamBox()\left, gSteamBox()\top, gSteamBox()\right - gSteamBox()\left, gSteamBox()\bottom - gSteamBox()\top) : Next
    For i = 0 To 2 : SteamDialPaint(i) : Next
    For i = 0 To 1 : SteamNixiePaint(i) : Next
    FaceFont(gFontFaceBold, 13) : tw = FaceWidth(text) + 44
    SteamPlate(gTablePlate - tw / 2, gTablePlateY, tw, 18, text)
    AddPathBox(0, h - 22, w, 22) : VectorSourceColor(RGBA(20, 12, 7, 235)) : FillPath()
    StopVectorDrawing()
    If gSteamPicture : AUI::ObjectFree(gSteamPicture) : EndIf
    gSteamPicture = AUI::PictureFromImage(ImageID(image))
    If gSteamPicture : gSteamKey = key : EndIf
  EndIf
  FreeImage(image)
  AUI::CustomRedraw(gSteamBack)
EndProcedure

; Schrift der Texte zu den Instrumenten: 0 = wie sonst, 1 = auf dem Zifferblatt, 2 = mittig
Procedure SteamTextKind(control)
  Protected i
  If th\steam
    For i = 0 To 4
      If control = gNow(i)\caption : If i < 3 : ProcedureReturn 1 : EndIf : ProcedureReturn 2 : EndIf
      If control = gNow(i)\value Or control = gNow(i)\note : ProcedureReturn 2 : EndIf
    Next
  EndIf
  ProcedureReturn 0
EndProcedure
