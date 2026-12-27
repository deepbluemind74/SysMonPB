; Die Spaceship-Designs, jedes mit eigener Anordnung und eigenem Aussehen:
;   Hologramm-Cockpit  schwebende Glasflächen mit Neonkanten in drei Spalten
;   Kommandobrücke     flache Farbblöcke auf Schwarz, in der Mitte eine Reaktorsäule
;   Flugdisplay        gewölbte Anzeigen in der Scheibe, zwei große Rundinstrumente (SysMonPB_Hud.pbi)
;   Frachter           Industriepaneele mit Röhrenmonitoren, Radar und Lämpchen
; Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.
;
; Wie bei Steampunk ist alles Unbewegliche ein Bild unter den Controls. Die Anzeigen darüber sind "Teile" aus einem
; gemeinsamen Vorrat, jedes Layout holt sich mit ShipPart(), was es braucht. Bewegt wird immer nur Kleines: Das ganze
; Fenster ständig neu zu zeichnen, würde die Messung verfälschen.

#Timer_Ship = 4
#ShipStep = 50                            ; ms zwischen zwei Schritten der Animation
#PartMax = 24
#Motes = 24                               ; schwebende Lichtpunkte

Enumeration 1                             ; THEME\ship
  #Ship_Holo
  #Ship_Bridge
  #Ship_Freighter
  #Ship_Hud                               ; Flugdisplay, siehe SysMonPB_Hud.pbi
  #Ship_Lab                               ; die drei Biohazard-Designs, siehe SysMonPB_Bio.pbi
  #Ship_Bunker
  #Ship_Scan
  #Ship_Dive                              ; Submarine: Zentrale, Sonarraum, Tauchkapsel, siehe SysMonPB_Sub.pbi
  #Ship_Sonar
  #Ship_Deep
  #Ship_Airliner                          ; Cockpit: Verkehrsflugzeug, Militärtransporter, Bordingenieur, siehe SysMonPB_Fly.pbi
  #Ship_Transport
  #Ship_Engineer
  #Ship_Mixer                             ; Audio: Mischpult, Modularsynthesizer, Studio-Software, siehe SysMonPB_Audio.pbi
  #Ship_Modular
  #Ship_Daw
  #Ship_Machine                           ; Blueprint: Maschinenzeichnung, Bauplan, Schaltplan, Datenblatt, siehe SysMonPB_Blue.pbi
  #Ship_House
  #Ship_Circuit
  #Ship_Spec
  #Ship_Pencil                            ; Notebook: Bleistift, Kugelschreiber, Gelstifte, abgerissenes Blatt, siehe SysMonPB_Note.pbi
  #Ship_Pen
  #Ship_Gel
  #Ship_Page
  #Ship_Sunny                             ; Kids: Sonnentag, Dinosaurier, Rakete, siehe SysMonPB_Kids.pbi
  #Ship_Dino
  #Ship_Rocket
EndEnumeration

Enumeration 1                             ; was ein Teil zeigt
  #Part_Arc                               ; Ringinstrument, arg = 0 CPU, 1 Speicher
  #Part_Memory
  #Part_Vessel
  #Part_Ring                              ; pulsierender Ring um das Schiff
  #Part_Tiles                             ; vier Kacheln unter dem Schiff
  #Part_Storage
  #Part_Net                               ; arg = 0 empfangen, 1 gesendet
  #Part_Lights
  #Part_Clock
  #Part_Block                             ; Farbblock am Rand der Brücke, arg = Nummer
  #Part_Reactor
  #Part_Radar
  #Part_Meter
  #Part_Segment                           ; Siebensegmentanzeige, arg = 0 Uhr, 1 Laufzeit, 2 Prozesse
  #Part_Model                             ; das Schiff, das sich dreht
  #Part_Hud                               ; arg = #Hud_...
  #Part_Bio                               ; arg = #Bio_...
  #Part_Sub                               ; arg = #Sub_...
  #Part_Fly                               ; arg = #Fly_...
  #Part_Audio                             ; arg = #Aud_...
  #Part_Blue                              ; arg = #Blue_...
  #Part_Note                              ; arg = #Note_...
  #Part_Kids                              ; arg = #Kid_...
EndEnumeration

#Live_Data = 1                            ; neu zeichnen, wenn neue Messwerte da sind
#Live_Dial = 2                            ; auch, solange ein Zeiger oder Bogen gleitet
#Live_Move = 3                            ; ständig in Bewegung

Structure SHIPPARTS
  handle.i : kind.i : arg.i : live.i
EndStructure

Structure SHIPBOX
  x.f : y.f : w.f : h.f
  title.s
EndStructure

Global gShipBack, gShipPicture, gShipKey.s, gShipShown = -1, gShipTimer, gShipInfo, gCores, gCoreKey = -1, gCoreHot = -1
Global Dim gPart.SHIPPARTS(#PartMax - 1), gPartCount, Dim gMote(#Motes - 1), Dim gMoteX.f(#Motes - 1), Dim gMoteY.f(#Motes - 1), gScanLine, gScanY.f
Global Dim gCoreAt.f(0), Dim gCoreWant.f(0)
Global NewList gShipBox.SHIPBOX(), gShipFace, gShipFaceBold, gShipFaceName.s
Global gShipTurn.f, gShipFlow.f, gShipRate, gShipFrames, gShipFrameAt.q, gShipX.f, gShipY.f, gShipW.f, gShipMid.f, gPadY.f, gPadW.f

Global gShipYaw.f = 214                    ; so weit ist das Schiff gedreht
Global gAnim.f                            ; Sekunden, solange sich etwas bewegt
Global gHudView, gHudSwitch, gHudKey.s     ; was in der Mitte des Flugdisplays steht; der Umschalter dafür

Declare HudPart(arg, w.f, h.f)
Declare HudLayout(w, h)
Declare HudBack(w.d, h.d)
Declare.l HudSwitchProc(control.i, info.i, event.l, value.l, x.f, y.f)
Declare BioPart(arg, w.f, h.f)
Declare BioLayout(w, h)
Declare BioBack(w.d, h.d)
Declare SubPart(arg, w.f, h.f)
Declare SubLayout(w, h)
Declare SubBack(w.d, h.d)
Declare FlyPart(arg, w.f, h.f)
Declare FlyLayout(w, h)
Declare FlyBack(w.d, h.d)
Declare AudioPart(arg, w.f, h.f)
Declare AudioLayout(w, h)
Declare AudioBack(w.d, h.d)
Declare BluePart(arg, w.f, h.f)
Declare BlueLayout(w, h)
Declare BlueBack(w.d, h.d)
Declare NotePart(arg, w.f, h.f)
Declare NoteLayout(w, h)
Declare NoteBack(w.d, h.d)
Declare KidsPart(arg, w.f, h.f)
Declare KidsLayout(w, h)
Declare KidsBack(w.d, h.d)
Declare.s Both(english.s, german.s)
Declare PutFit(x.f, y.f, w.f, h.f, text.s, color.l, flags, size.f, font)
Declare.l Mix(a.l, b.l, part.f)
Declare CorePaint(i, x.f, y.f, w.f, h.f, v.f, hidden, color.l, name.s)
Declare KitStats(*s.sysmon_stats)
Declare ModelBuild(kind)
Declare ModelTurn(yaw.f, pitch.f)
Declare ModelPaint(x.f, y.f, w.f)
Declare ShipLayout(w, h)
Declare ShowPanelMenu(control, keyboard)
Declare ShipBuild(w, h)

#NeonCyan = $FFDC00
#NeonMint = $B4FF00
#NeonAmber = $00B4FF
#NeonRed = $5032FF

; ---------------------------------------------------------------- Hilfen

; % und & gehen nicht in Ausdrücken mit Kommazahlen, deshalb diese beiden
Procedure Rest(i, n)
  ProcedureReturn i % n
EndProcedure

Procedure Every(i, n)
  ProcedureReturn Bool(i % n = 0)
EndProcedure

; Farbe einer Auslastung
Procedure.l LoadColor(percent.f, normal.l)
  If percent >= 92 : ProcedureReturn th\red : EndIf
  If percent >= 80
    If th\ship = #Ship_Holo : ProcedureReturn #NeonAmber : EndIf
    If th\light : ProcedureReturn RGB(214, 138, 0) : EndIf
    ProcedureReturn RGB(255, 204, 60)
  EndIf
  ProcedureReturn normal
EndProcedure

; Bogen mit Schein
Procedure GlowArc(x.f, y.f, r.f, start.f, sweep.f, color.l, width.f)
  If Abs(sweep) < 0.5 : ProcedureReturn : EndIf
  AUI::PathArc(x, y, r, start, sweep) : AUI::PathStroke(Fade(color, 28), width * 2.6)
  AUI::PathArc(x, y, r, start, sweep) : AUI::PathStroke(Fade(color, 60), width * 1.6)
  AUI::PathArc(x, y, r, start, sweep) : AUI::PathStroke(color, width)
EndProcedure

; ein kleiner Verlauf ohne Achsen
Procedure Sparkline(*d.CHARTDATA, series, x.f, y.f, w.f, h.f, color.l)
  Protected k, pass, top.d, v.d, run
  If series > ArraySize(*d\s()) Or *d\count < 2 : ProcedureReturn : EndIf
  For k = 0 To *d\count - 1
    v = *d\s(series)\v(k) : If IsNaN(v) = 0 And v > top : top = v : EndIf
  Next
  If top <= 0 : top = 1 : EndIf
  AUI::PaintBox(x, Snap(y + h), w, Hair(), Fade(color, 60), 0, 0)
  For pass = 1 To 2
    run = 0
    For k = 0 To *d\count - 1
      v = *d\s(series)\v(k)
      If IsNaN(v) : run = 0 : Continue : EndIf
      If run : AUI::PathLine(x + w * k / (*d\count - 1), y + h - h * v / top) : Else : AUI::PathMove(x + w * k / (*d\count - 1), y + h - h * v / top) : run = 1 : EndIf
    Next
    If pass = 1 : AUI::PathStroke(Fade(color, 55), 4) : Else : AUI::PathStroke(color, 1.3) : EndIf
  Next
EndProcedure

Procedure.s Clock2(v)
  ProcedureReturn RSet(Str(v), 2, "0")
EndProcedure

; Zustand der vier Lampen: 0 = in Ordnung, 1 = erhöht, 2 = kritisch
Procedure ShipState(lamp)
  Protected v.f, warn.f = 80, bad.f = 92
  Select lamp
    Case 0 : v = gDialWant(0)              ; PWR: CPU
    Case 1                                 ; NAV: das vollste Laufwerk
      warn = 90 : bad = 98
      If *gLast
        ForEach *gLast\drives()
          If *gLast\drives()\total > 0 And (*gLast\drives()\total - *gLast\drives()\free) * 100.0 / *gLast\drives()\total > v
            v = (*gLast\drives()\total - *gLast\drives()\free) * 100.0 / *gLast\drives()\total
          EndIf
        Next
      EndIf
    Case 2 : v = gDialWant(2) : If gDialWant(3) > v : v = gDialWant(3) : EndIf      ; COM: Netzwerk
    Case 3 : v = gDialWant(1)              ; LIFE: Speicher
  EndSelect
  If v >= bad : ProcedureReturn 2 : ElseIf v >= warn : ProcedureReturn 1 : EndIf
  ProcedureReturn 0
EndProcedure

; Siebensegmentziffern mit dunklen Balken dahinter
Procedure PaintSegments(x.f, y.f, w.f, h.f, text.s, color.l)
  Protected i, k, char.s, bits, lit, t.f = w * 0.15, a.f, b.f, on.l
  For i = 1 To Len(text)
    char = Mid(text, i, 1)
    If char = ":"
      AUI::PaintCircle(x + w * 0.2, y + h * 0.32, t * 0.6, color, 0) : AUI::PaintCircle(x + w * 0.2, y + h * 0.68, t * 0.6, color, 0)
      x + w * 0.5 : Continue
    EndIf
    bits = Val(StringField("63,6,91,79,102,109,125,7,127,111", Val(char) + 1, ","))
    If char = " " : bits = 0 : EndIf
    For k = 0 To 6
      lit = (bits >> k) & 1 : on = Fade(color, 24) : If lit : on = color : EndIf
      Select k
        Case 0 : AUI::PaintBox(x + t, y, w - 2 * t, t, on, t / 2, 0)
        Case 1 : AUI::PaintBox(x + w - t, y + t * 0.7, t, h / 2 - t, on, t / 2, 0)
        Case 2 : AUI::PaintBox(x + w - t, y + h / 2 + t * 0.3, t, h / 2 - t, on, t / 2, 0)
        Case 3 : AUI::PaintBox(x + t, y + h - t, w - 2 * t, t, on, t / 2, 0)
        Case 4 : AUI::PaintBox(x, y + h / 2 + t * 0.3, t, h / 2 - t, on, t / 2, 0)
        Case 5 : AUI::PaintBox(x, y + t * 0.7, t, h / 2 - t, on, t / 2, 0)
        Case 6 : AUI::PaintBox(x + t, y + h / 2 - t / 2, w - 2 * t, t, on, t / 2, 0)
      EndSelect
    Next
    x + w * 1.28
  Next
EndProcedure

; Designs, in denen Knöpfe nur einen Umriss haben. Ihre Schrift hat dann die Farbe des Textes
Procedure ShipHollow()
  ProcedureReturn Bool(th\ship = #Ship_Holo Or th\ship = #Ship_Hud Or (th\ship >= #Ship_Machine And th\ship <= #Ship_Page))
EndProcedure

; Fläche hinter dem gewählten Reiter und den Überschriften der Tabelle. Ausgabe: Farbe der Schrift darauf
Procedure.l ShipHead(x.f, y.f, w.f, h.f)
  If th\ship < #Ship_Machine : AUI::PaintBox(x, y, w, h, th\accent, th\radius, 0) : ProcedureReturn th\onaccent : EndIf
  If gHand = 0 : AUI::PaintBox(x, y, w, h, Fade(th\accent, 44), 0, 0) : AUI::PaintBox(x, y + h - 2, w, 2, th\accent, 0, 0) : ProcedureReturn th\text : EndIf
  gHandSeed = 11 : AUI::PaintBox(x, y, w, h, Fade(th\accent, 30 + 16 * gHand), 4, 0)
  HandLine(x + 2, y + h - 1.6, x + w - 2, y + h - 1.6, th\accent, 1 + gHand)
  ProcedureReturn th\text
EndProcedure

; Knopf im Stil des Designs
Procedure ShipButton(w.f, h.f, color.l, hover)
  Select th\ship
    Case #Ship_Holo
      AUI::PaintBox(0, 0, w, h, Fade(color, 40 + 40 * hover), 0, 0) : AUI::PaintBox(0, 0, w, h, color, 0, Hair())
    Case #Ship_Bridge
      AUI::PaintBox(0, 0, w, h, color, h / 2, 0)
      If hover : AUI::PaintBox(0, 0, w, h, RGBA(255, 255, 255, 50), h / 2, 0) : EndIf
    Case #Ship_Hud                        ; abgeschrägte Ecken
      AUI::PathMove(6, 0.5) : AUI::PathLine(w - 6, 0.5) : AUI::PathLine(w - 0.5, 6) : AUI::PathLine(w - 0.5, h - 6) : AUI::PathLine(w - 6, h - 0.5) : AUI::PathLine(6, h - 0.5) : AUI::PathLine(0.5, h - 6) : AUI::PathLine(0.5, 6) : AUI::PathClose()
      AUI::PathFill(Fade(color, 34 + 40 * hover))
      AUI::PathMove(6, 0.5) : AUI::PathLine(w - 6, 0.5) : AUI::PathLine(w - 0.5, 6) : AUI::PathLine(w - 0.5, h - 6) : AUI::PathLine(w - 6, h - 0.5) : AUI::PathLine(6, h - 0.5) : AUI::PathLine(0.5, h - 6) : AUI::PathLine(0.5, 6) : AUI::PathClose()
      AUI::PathStroke(color, 1)
    Case #Ship_Lab, #Ship_Scan, #Ship_Sonar, #Ship_Deep, #Ship_Airliner, #Ship_Modular, #Ship_Daw
      AUI::PaintBox(0, 0, w, h, color, th\radius, 0)
      If hover : AUI::PaintBox(0, 0, w, h, RGBA(255, 255, 255, 50), th\radius, 0) : EndIf
    Case #Ship_Machine To #Ship_Page      ; nur ein Umriss, in den Notizbüchern mit der Hand gezogen
      AUI::PaintBox(0, 0, w, h, Fade(color, 18 + 60 * hover), 0, 0)
      If gHand : gHandSeed = 3 : HandBox(3, 3, w - 6, h - 6, color, 1.8) : Else : AUI::PaintBox(0, 0, w, h, color, th\radius, 1.4) : EndIf
    Case #Ship_Sunny To #Ship_Rocket
      AUI::PaintBox(2, 2, w - 4, h - 4, color, th\radius, 0) : gHandSeed = 3 : HandBox(3, 3, w - 6, h - 6, Mix(color, RGB(40, 30, 30), 0.4), 2.6)
      If hover : AUI::PaintBox(2, 2, w - 4, h - 4, RGBA(255, 255, 255, 60), th\radius, 0) : EndIf
    Default                               ; eine dicke Taste
      AUI::PaintBox(0, 0, w, h, RGB(30, 27, 22), 4, 0)
      AUI::PaintBox(1, 1, w - 2, h - 4, color, 3, 0)
      AUI::PaintBox(2, 1, w - 4, 2, RGBA(255, 255, 255, 90 + 60 * hover), 1, 0)
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Prozessorkerne: zugleich die Legende des CPU-Diagramms

Structure CORECELL
  left.f : top.f : right.f : bottom.f
EndStructure

; Platz eines Feldes, 0 = alle zusammen
Procedure CoreCell(item, w.f, h.f, *r.CORECELL)
  Protected n = ArraySize(gCoreAt()) + 1, columns, rows, cw.f, ch.f
  If th\ship = #Ship_Holo                 ; Balken untereinander, bei vielen Kernen in Spalten
    columns = Round(n * 11 / h, #PB_Round_Up) : If columns < 1 : columns = 1 : EndIf
    rows = Round(n / columns, #PB_Round_Up) : cw = w / columns : ch = h / rows : If ch > 20 : ch = 20 : EndIf
    *r\left = Int(item / rows) * cw : *r\top = Rest(item, rows) * ch : *r\right = *r\left + cw - 8 * Bool(columns > 1) : *r\bottom = *r\top + ch
  ElseIf th\ship = #Ship_Circuit          ; die Anschlüsse des Chips, eine Reihe oben, eine unten
    columns = Round(n / 2, #PB_Round_Up) : rows = Bool(item >= columns) : cw = w / columns
    *r\left = (item - rows * columns) * cw : *r\right = *r\left + cw : *r\top = h * 0.7 * rows : *r\bottom = *r\top + h * 0.3
  ElseIf th\ship = #Ship_Engineer Or th\ship = #Ship_Rocket Or th\ship = #Ship_Page          ; Rundinstrumente in Reihen, die Felder möglichst quadratisch
    columns = Round(Sqr(n * w / h), #PB_Round_Up) : If columns > n : columns = n : EndIf
    rows = Round(n / columns, #PB_Round_Up) : cw = w / columns : ch = h / rows
    *r\left = Rest(item, columns) * cw : *r\right = (Rest(item, columns) + 1) * cw : *r\top = Int(item / columns) * ch : *r\bottom = Int(item / columns + 1) * ch
  ElseIf th\ship = #Ship_Daw Or th\ship = #Ship_Spec               ; eine Spur unter der anderen
    ch = h / n : *r\left = 0 : *r\right = w : *r\top = item * ch : *r\bottom = (item + 1) * ch
  Else
    cw = w / n
    *r\left = item * cw : *r\right = (item + 1) * cw : *r\top = 0 : *r\bottom = h
  EndIf
EndProcedure

Procedure CoreToggle(item)
  Protected *d = gCpu\d
  gCpu\d = @mCpu : ChartToggle(@gCpu, item) : gCpu\d = *d
  AUI::CustomRedraw(gCores)
EndProcedure

Procedure.l CoresProc(control.i, info.i, event.l, value.l, x.f, y.f)
  Protected i, k, n = ArraySize(gCoreAt()), r.CORECELL, v.f, color.l, name.s, w.f, h.f, hidden, a, size.f
  If th\ship = 0 : ProcedureReturn 0 : EndIf
  Select event
    Case AUI::#Custom_Paint
      If AUI::CustomState(control) & AUI::#State_Hover = 0 : gCoreHot = -1 : EndIf
      For i = 0 To n
        CoreCell(i, x, y, @r) : v = gCoreAt(i) : w = r\right - r\left : h = r\bottom - r\top
        name = Str(i - 1) : If th\ship = #Ship_Holo : name = "C" + name : EndIf : If i = 0 : name = "ALL" : EndIf
        hidden = 0 : color = th\text
        If i <= ArraySize(mCpu\s()) : hidden = mCpu\s(i)\hidden : color = SeriesColor(@mCpu\s(i)) : EndIf
        If i = gCoreHot Or (i = gCoreKey And AUI::CustomState(control) & AUI::#State_Focused) : AUI::PaintBox(r\left, r\top, w, h, Fade(th\text, 34), 2, 0) : EndIf
        If CorePaint(i, r\left, r\top, w, h, v, hidden, color, name) : Continue : EndIf
        Select th\ship
          Case #Ship_Holo
            size = h * 0.85 : If size > 10 : size = 10 : EndIf
            Put(r\left + 2, r\top, 26, h, name, th\dim, 0, size, gFontUi)
            AUI::PaintBox(r\left + 30, r\top + h / 2 - 2, w - 62, 4, Fade(color, 34), 0, 0)
            If hidden = 0 And v > 0.4
              AUI::PaintBox(r\left + 30, r\top + h / 2 - 4, (w - 62) * v / 100, 8, Fade(color, 40), 3, 0)
              AUI::PaintBox(r\left + 30, r\top + h / 2 - 2, (w - 62) * v / 100, 4, color, 0, 0)
            EndIf
            Put(r\left + w - 30, r\top, 28, h, Str(Round(v, #PB_Round_Nearest)), th\text, AUI::#Text_Right, size, gFontUi)
          Case #Ship_Bridge, #Ship_Hud, #Ship_Lab, #Ship_Scan, #Ship_Sonar, #Ship_Deep, #Ship_Airliner, #Ship_Transport
            size = w * 0.42 : If size > 10 : size = 10 : EndIf
            AUI::PaintBox(r\left + w * 0.14, 4, w * 0.72, h - 20, Fade(color, 40), w * 0.3, 0)
            If hidden = 0 And v > 0.4
              a = (h - 20) * v / 100 : If a < w * 0.5 : a = w * 0.5 : EndIf
              AUI::PaintBox(r\left + w * 0.14, 4 + h - 20 - a, w * 0.72, a, color, w * 0.3, 0)
            EndIf
            Put(r\left - 4, h - 15, w + 8, 14, name, th\dim, AUI::#Text_Center, size, gFontUi)
          Default                         ; zehn Lämpchen übereinander
            For k = 0 To 9
              color = RGB(90, 230, 90) : If k > 5 : color = RGB(255, 184, 40) : EndIf : If k > 7 : color = RGB(255, 60, 30) : EndIf
              size = (h - 18) / 10
              If hidden Or v < k * 10 + 3 : color = RGB(Red(color) * 0.2, Green(color) * 0.2, Blue(color) * 0.2) : EndIf
              AUI::PaintBox(r\left + w * 0.16, h - 16 - (k + 1) * size + 1, w * 0.68, size - 2, color, 1.5, 0)
            Next
            size = w * 0.42 : If size > 9 : size = 9 : EndIf
            Put(r\left - 4, h - 15, w + 8, 14, name, th\dim, AUI::#Text_Center, size, gFontUi)
        EndSelect
        If hidden : AUI::PaintLine(r\left + 2, r\top + h / 2, r\right - 2, r\top + h / 2, Fade(th\red, 200), 1.5) : EndIf
      Next
      AUI::PaintFocus()
    Case AUI::#Custom_MouseMove, AUI::#Custom_MouseDown
      a = -1
      For i = 0 To n
        CoreCell(i, AUI::CustomWidth(control), AUI::CustomHeight(control), @r)
        If x >= r\left And x < r\right And y >= r\top And y < r\bottom : a = i : Break : EndIf
      Next
      If event = AUI::#Custom_MouseDown
        gCoreKey = -1 : If a >= 0 : gClickUsed = 1 : CoreToggle(a) : EndIf
        ProcedureReturn 1
      EndIf
      If a <> gCoreHot : gCoreHot = a : AUI::CustomRedraw(control) : EndIf
      If a >= 0 : AUI::CustomSetCursor(control, AUI::#Cursor_Hand) : Else : AUI::CustomSetCursor(control, AUI::#Cursor_Arrow) : EndIf
    Case AUI::#Custom_KeyDown
      Select value
        Case #VK_LEFT, #VK_UP : gCoreKey - 1 : If gCoreKey < 0 : gCoreKey = n : EndIf
        Case #VK_RIGHT, #VK_DOWN : gCoreKey + 1 : If gCoreKey > n : gCoreKey = 0 : EndIf
        Case #VK_SPACE : If gCoreKey >= 0 : CoreToggle(gCoreKey) : EndIf
        Default : ProcedureReturn 0
      EndSelect
      AUI::CustomRedraw(control)
      ProcedureReturn 1
    Case AUI::#Custom_Menu : ShowPanelMenu(gCpu\handle, value) : ProcedureReturn 1
  EndSelect
  ProcedureReturn 0
EndProcedure

; ---------------------------------------------------------------- die Teile

Procedure PaintReactor(w.f, h.f)
  Protected i, n = Int((h / 2 - 52) / 15), y.f, k.f, part.f, color.l = RGB(120, 160, 255), cy.f = h / 2, side
  color = LoadColor(gDialAt(0), color)
  AUI::PaintBox(w * 0.2, 0, w * 0.6, h, RGB(18, 18, 34), 14, 0)
  For side = -1 To 1 Step 2
    For i = 0 To n - 1                    ; Wellen laufen von außen zur Mitte
      y = cy + side * (50 + i * 15) - 5
      k = Mod(i + gShipFlow, 5) / 5 : part = 1 - k : part * part
      AUI::PaintBox(w * 0.26, y, w * 0.48, 10, Fade(color, 45 + 205 * part), 5, 0)
    Next
  Next
  AUI::PaintCircle(w / 2, cy, 44, Fade(color, 50), 0)
  AUI::PaintCircle(w / 2, cy, 38, RGB(8, 8, 18), 0)
  AUI::PaintCircle(w / 2, cy, 38, color, 4)
  Put(0, cy - 17, w, 24, Str(Round(gDialWant(0), #PB_Round_Nearest)) + "%", RGB(255, 255, 255), AUI::#Text_Center, 20, gFontSemi)
  Put(0, cy + 6, w, 14, "CPU", color, AUI::#Text_Center, 10, gFontUi)
EndProcedure

Procedure PaintRadar(w.f, h.f)
  Protected r.f = w / 2 - 4, c.f = w / 2, i, n = ArraySize(gCoreAt()), a.f, d.f, dist.f, light, ink.l = th\text
  If th\ship = #Ship_Hud : ink = th\accent : EndIf
  If h < w : r = h / 2 - 4 : EndIf
  For i = 1 To 4 : AUI::PaintCircle(c, h / 2, r * i / 4, Fade(ink, 60), Hair()) : Next
  AUI::PaintLine(c - r, h / 2, c + r, h / 2, Fade(ink, 50), Hair()) : AUI::PaintLine(c, h / 2 - r, c, h / 2 + r, Fade(ink, 50), Hair())
  For i = 0 To 11                         ; der Strahl zieht eine Spur
    AUI::PathMove(c, h / 2) : AUI::PathArc(c, h / 2, r, gShipTurn - (i + 1) * 5, 5.4) : AUI::PathClose() : AUI::PathFill(Fade(ink, 92 - i * 7.4))
  Next
  For i = 1 To n                          ; je Kern ein Punkt: Je stärker belastet, desto näher an der Mitte
    a = (i - 1) * 360.0 / n : d = gShipTurn - a
    While d < 0 : d + 360 : Wend : While d >= 360 : d - 360 : Wend
    light = 255 - d * 0.55 : dist = r * (0.94 - gCoreAt(i) * 0.0084)
    AUI::PaintCircle(c + Sin(Radian(a)) * dist, h / 2 - Cos(Radian(a)) * dist, 5.5, Fade(LoadColor(gCoreAt(i), ink), light / 4), 0)
    AUI::PaintCircle(c + Sin(Radian(a)) * dist, h / 2 - Cos(Radian(a)) * dist, 2.8, Fade(LoadColor(gCoreAt(i), ink), light), 0)
  Next
EndProcedure

Procedure PaintMeters(w.f, h.f)
  Protected i, k, n = 24, row.f = h / 4, v.f, color.l, lw.f, text.s
  For i = 0 To 3
    v = gDialAt(i)
    text = StringField("CPU,MEM,RX,TX", i + 1, ",")
    Put(0, i * row, 34, row, text, th\text, 0, 11, gFontSemi)
    lw = (w - 40 - 62) / n
    For k = 0 To n - 1
      color = RGB(90, 230, 90) : If k >= n * 0.7 : color = RGB(255, 184, 40) : EndIf : If k >= n * 0.85 : color = RGB(255, 60, 30) : EndIf
      If v < (k + 0.5) * 100 / n : color = RGB(Red(color) * 0.18, Green(color) * 0.18, Blue(color) * 0.18) : EndIf
      AUI::PaintBox(36 + k * lw, i * row + row * 0.24, lw - 1.5, row * 0.52, color, 1, 0)
    Next
    If i < 2 : text = Str(Round(gDialWant(i), #PB_Round_Nearest)) + " %" : ElseIf *gLast : If i = 2 : text = Rate(*gLast\netin) : Else : text = Rate(*gLast\netout) : EndIf : EndIf
    Put(w - 64, i * row, 64, row, text, th\text, AUI::#Text_Right, 9, gFontUi)
  Next
EndProcedure

Procedure PaintVessel(w.f, h.f)
  Protected i, name.s, value.s, line.f = h / 5
  If *gLast = 0 : ProcedureReturn : EndIf
  If line > 24 : line = 24 : EndIf
  For i = 0 To 4
    name = StringField("HULL ID,OS CORE,ARCH,UPTIME,PROCESSES", i + 1, ",")
    Select i
      Case 0 : value = *gLast\computer
      Case 1 : value = *gLast\os
      Case 2 : value = "x64, " + Str(*gLast\physcores) + "C/" + Str(*gLast\cores) + "T"
      Case 3
        value = "" : If *gLast\uptime >= 86400 : value = Str(*gLast\uptime / 86400) + "d " : EndIf
        value + Clock2((*gLast\uptime % 86400) / 3600) + "h " + Clock2((*gLast\uptime % 3600) / 60) + "m " + Clock2(*gLast\uptime % 60) + "s"
      Default : value = Str(*gLast\processes)
    EndSelect
    Put(0, i * line, 78, line, Tr(name), th\dim, 0, 11, gFontUi)
    Put(78, i * line, 10, line, ":", th\dim, 0, 11, gFontUi)
    Put(90, i * line, w - 90, line, value, th\text, 0, 11.5, gFontUi)
  Next
EndProcedure

Procedure PaintBlock(index, w.f, h.f)
  Protected label.s, value.s, color.l, size.f = 21
  If *gLast = 0 : ProcedureReturn : EndIf
  Select index
    Case 0 : label = "CPU" : value = Str(Round(gDialWant(0), #PB_Round_Nearest)) + " %" : color = LoadColor(gDialWant(0), RGB(255, 153, 102))
    Case 1 : label = Tr("Memory") : value = Str(Round(gDialWant(1), #PB_Round_Nearest)) + " %" : color = LoadColor(gDialWant(1), RGB(204, 153, 204))
    Case 2 : label = Tr("Received") : value = Rate(*gLast\netin) : color = RGB(153, 153, 255)
    Case 3 : label = Tr("Sent") : value = Rate(*gLast\netout) : color = RGB(119, 187, 221)
    Case 4 : label = Tr("Processes") : value = Str(*gLast\processes) : color = RGB(255, 204, 153)
    Case 5 : label = "Threads" : value = Str(*gLast\threads) : color = RGB(204, 153, 204)
    Case 6 : label = Tr("Up for") : value = Uptime(*gLast\uptime) : color = RGB(153, 153, 255)
    Default : label = "Handles" : value = Str(*gLast\handles) : color = RGB(255, 153, 102)
  EndSelect
  AUI::PaintBox(0, 0, w, h, color, 0, 0)
  Put(10, 4, w - 18, 13, UCase(label), RGB(0, 0, 0), AUI::#Text_Top, 10, gFontUi)
  While size > 11 And Wide(value, 0, size, gFontSemi) > w - 20 : size - 1 : Wend
  Put(10, h - size - 9, w - 18, size + 6, value, RGB(0, 0, 0), AUI::#Text_Right, size, gFontSemi)
EndProcedure

Procedure PaintLights(w.f, h.f)
  Protected i, state, color.l, cell.f = w / 4, x.f
  For i = 0 To 3
    state = ShipState(i) : color = #NeonMint : If state = 1 : color = #NeonAmber : ElseIf state = 2 : color = #NeonRed : EndIf
    x = cell * (i + 0.5)
    If th\ship = #Ship_Holo
      AUI::PaintCircle(x, h * 0.34, 10, Fade(color, 26), 0) : AUI::PaintCircle(x, h * 0.34, 7.5, Fade(color, 60), 0) : AUI::PaintCircle(x, h * 0.34, 4.5, color, 0)
      Put(x - cell / 2, h * 0.6, cell, h * 0.38, StringField("PWR,NAV,COM,LIFE", i + 1, ","), th\dim, AUI::#Text_Center, 10, gFontUi)
    Else                                  ; ein Leuchtfeld mit Beschriftung
      AUI::PaintBox(i * cell + 2, 0, cell - 4, h, RGB(24, 21, 16), 3, 0)
      AUI::PaintBox(i * cell + 4, 2, cell - 8, h - 4, color, 2, 0)
      Put(i * cell + 2, 0, cell - 4, h, StringField("PWR,NAV,COM,LIFE", i + 1, ","), RGB(10, 20, 10), AUI::#Text_Center, 10, gFontSemi)
    EndIf
  Next
EndProcedure

Procedure.l PartProc(control.i, index.i, event.l, value.l, x.f, y.f)
  Protected v.f, color.l, r.f, arg = gPart(index)\arg, text.s, used.q, i, best, w.f
  If event <> AUI::#Custom_Paint Or th\ship = 0 Or index >= gPartCount : ProcedureReturn 0 : EndIf
  Select gPart(index)\kind
    Case #Part_Arc
      v = gDialAt(arg) : r = x / 2 - 13 : If y < x : r = y / 2 - 13 : EndIf
      color = #NeonCyan : If arg : color = #NeonMint : EndIf : color = LoadColor(v, color)
      AUI::PathArc(x / 2, y / 2, r, -135, 270) : AUI::PathStroke(Fade(color, 36), 7)
      For i = 0 To 27 Step 3 : AUI::PathArc(x / 2, y / 2, r - 9, -135 + i * 10 - 0.6, 1.2) : AUI::PathStroke(Fade(color, 130), 3) : Next
      GlowArc(x / 2, y / 2, r, -135, 2.7 * v, color, 6)
      Put(0, y / 2 - r * 0.42, x, r * 0.7, Str(Round(gDialWant(arg), #PB_Round_Nearest)) + "%", th\text, AUI::#Text_Center, r * 0.5, gFontSemi)
      Put(0, y / 2 + r * 0.32, x, 14, Tr(StringField("CPU LOAD,RAM LOAD", arg + 1, ",")), th\dim, AUI::#Text_Center, 9 - 1.5 * Bool(r < 45), gFontUi)
    Case #Part_Memory
      If *gLast And *gLast\memtotal > 0
        used = *gLast\memtotal - *gLast\memavail
        Put(0, 0, x * 0.62, 20, Num(used / #GB, 1) + " / " + Num(*gLast\memtotal / #GB, 1) + " GB", th\text, 0, 16, gFontSemi)
        Put(x * 0.62, 0, x * 0.38, 20, GB(*gLast\memavail) + Tr(" free"), th\dim, AUI::#Text_Right, 11, gFontUi)
        color = LoadColor(gDialAt(1), #NeonMint)
        AUI::PaintBox(0, 25, x, 7, Fade(color, 36), 0, 0)
        AUI::PaintBox(0, 22, x * gDialAt(1) / 100, 13, Fade(color, 36), 3, 0) : AUI::PaintBox(0, 25, x * gDialAt(1) / 100, 7, color, 0, 0)
      EndIf
    Case #Part_Vessel : PaintVessel(x, y)
    Case #Part_Ring
      v = (Sin(Radian(gShipTurn * 2)) + 1) / 2
      AUI::PathMove(1, y / 2) : AUI::PathCurve(1, -y * 0.16, x - 1, -y * 0.16, x - 1, y / 2) : AUI::PathCurve(x - 1, y * 1.16, 1, y * 1.16, 1, y / 2)
      AUI::PathStroke(Fade(#NeonCyan, 20 + 40 * v), 7)
      AUI::PathMove(1, y / 2) : AUI::PathCurve(1, -y * 0.16, x - 1, -y * 0.16, x - 1, y / 2) : AUI::PathCurve(x - 1, y * 1.16, 1, y * 1.16, 1, y / 2)
      AUI::PathStroke(Fade(#NeonCyan, 90 + 140 * v), 1.4)
    Case #Part_Model
      ModelBuild(1) : ModelTurn(gShipYaw, 17)
      ModelPaint(x / 2, y * 0.54, x / 2.5)
    Case #Part_Hud : HudPart(arg, x, y)
    Case #Part_Bio : BioPart(arg, x, y)
    Case #Part_Sub : SubPart(arg, x, y)
    Case #Part_Fly : FlyPart(arg, x, y)
    Case #Part_Audio : AudioPart(arg, x, y)
    Case #Part_Blue : BluePart(arg, x, y)
    Case #Part_Note : NotePart(arg, x, y)
    Case #Part_Kids : KidsPart(arg, x, y)
    Case #Part_Tiles
      If *gLast
        For i = 0 To 3
          w = (x - 30) / 4 : r = i * (w + 10)
          Select i
            Case 0 : text = Num(*gLast\cpumhz / 1000, 2) + " GHz"
            Case 1 : text = Str(*gLast\threads)
            Case 2 : text = Str(*gLast\handles)
            Default : text = GB(*gLast\commit)
          EndSelect
          AUI::PathMove(r + 8, 1) : AUI::PathLine(r + w - 8, 1) : AUI::PathLine(r + w - 1, 8) : AUI::PathLine(r + w - 1, y - 8) : AUI::PathLine(r + w - 8, y - 1)
          AUI::PathLine(r + 8, y - 1) : AUI::PathLine(r + 1, y - 8) : AUI::PathLine(r + 1, 8) : AUI::PathClose() : AUI::PathStroke(Fade(#NeonCyan, 120), 1)
          Put(r, 6, w, 14, Tr(StringField("CLOCK,THREADS,HANDLES,COMMITTED", i + 1, ",")), th\dim, AUI::#Text_Center, 10, gFontUi)
          Put(r + 3, 20, w - 6, y - 26, text, #NeonCyan, AUI::#Text_Center, 15, gFontSemi)
        Next
      EndIf
    Case #Part_Storage                     ; das Laufwerk, auf dem Windows liegt
      If *gLast
        text = Left(GetEnvironmentVariable("SystemDrive"), 2)
        ForEach *gLast\drives()
          If Left(*gLast\drives()\name, 2) = text And *gLast\drives()\total > 0
            v = (*gLast\drives()\total - *gLast\drives()\free) * 100.0 / *gLast\drives()\total
            color = #NeonCyan : If v >= 98 : color = #NeonRed : ElseIf v >= 90 : color = #NeonAmber : EndIf
            Put(0, 0, x - 90, 16, Num(v, 1) + "%  —  " + UCase(GB(*gLast\drives()\free) + Tr(" free")) + " / " + GB(*gLast\drives()\total), th\text, 0, 11, gFontUi)
            Put(x - 90, 0, 90, 16, "MOUNT: " + text, th\dim, AUI::#Text_Right, 10, gFontUi)
            AUI::PaintBox(0, 21, x, 10, Fade(color, 36), 0, 0)
            AUI::PaintBox(0, 18, x * v / 100, 16, Fade(color, 34), 3, 0) : AUI::PaintBox(0, 21, x * v / 100, 10, color, 0, 0)
            Break
          EndIf
        Next
      EndIf
    Case #Part_Net
      If *gLast
        color = #NeonCyan : text = "▲ UPLINK" : w = *gLast\netout : If arg = 0 : color = #NeonMint : text = "▼ DOWNLINK" : w = *gLast\netin : EndIf
        Put(0, 0, 86, y, text, color, 0, 11, gFontSemi)
        Put(86, 0, 84, y, Rate(w), th\text, 0, 11.5, gFontUi)
        Sparkline(@mNet, 1 - Bool(arg = 0), 176, 3, x - 178, y - 7, color)
      EndIf
    Case #Part_Lights : PaintLights(x, y)
    Case #Part_Clock
      If *gLast : PutFit(0, 0, x, y, *gLast\clock, th\accent, AUI::#Text_Right, 19, gFontSemi) : EndIf
    Case #Part_Block : PaintBlock(arg, x, y)
    Case #Part_Reactor : PaintReactor(x, y)
    Case #Part_Radar : PaintRadar(x, y)
    Case #Part_Meter : PaintMeters(x, y)
    Case #Part_Segment
      If *gLast
        text = *gLast\clock : If arg = 2 : text = Str(*gLast\processes) : EndIf
        If arg = 1 : text = Str(*gLast\uptime / 3600) + ":" + Clock2((*gLast\uptime % 3600) / 60) + ":" + Clock2(*gLast\uptime % 60) : If Len(text) < 8 : text = "0" + text : EndIf : EndIf
        w = 0 : For i = 1 To Len(text) : If Mid(text, i, 1) = ":" : w + 0.5 : Else : w + 1.28 : EndIf : Next
        v = y * 0.56 : If v * w > x : v = x / w : EndIf
        PaintSegments(x - v * w + v * 0.2, 1, v, y - 2, text, RGB(255, 60, 30))
      EndIf
  EndSelect
  ProcedureReturn 0
EndProcedure

Procedure.l ShipBackProc(control.i, info.i, event.l, value.l, x.f, y.f)
  If event = AUI::#Custom_Paint And gShipPicture And th\ship : AUI::PaintPicture(0, 0, x, y, gShipPicture, 0, 255) : EndIf
  ProcedureReturn 0
EndProcedure

; info = 0: ein Lichtpunkt, 1: die wandernde Zeile
Procedure.l MoteProc(control.i, info.i, event.l, value.l, x.f, y.f)
  If event = AUI::#Custom_Paint
    If info
      AUI::PaintBox(0, 0, x, y, RGBA(0, 220, 255, 16), 0, 0) : AUI::PaintBox(0, 1, x, 1, RGBA(0, 220, 255, 34), 0, 0)
    Else
      AUI::PaintCircle(x / 2, y / 2, x / 2, RGBA(0, 220, 255, 40), 0) : AUI::PaintCircle(x / 2, y / 2, x / 5, RGBA(190, 245, 255, 200), 0)
    EndIf
  EndIf
  ProcedureReturn 0
EndProcedure

; unter allem anderen
Procedure ShipCreate()
  Protected i
  gShipBack = AUI::CustomCreate(gView, 0, 0, 0, 0, "", AUI::#Role_Image, @ShipBackProc(), 0)
  For i = 0 To #PartMax - 1 : gPart(i)\handle = AUI::CustomCreate(gView, 0, 0, 0, 0, "", AUI::#Role_Image, @PartProc(), i) : Next
  gShipInfo = AUI::CustomCreate(gView, 0, 0, 1, 1, "", AUI::#Role_Text, @MoteProc(), 2)       ; liest der Screenreader statt der Bilder
EndProcedure

; über den Diagrammen, aber unter dem Dialog
Procedure ShipCreateTop()
  Protected i
  gCores = AUI::CustomCreate(gView, 0, 0, 0, 0, "CPU", AUI::#Role_General, @CoresProc(), 0)
  gHudSwitch = AUI::CustomCreate(gView, 0, 0, 0, 0, "", AUI::#Role_General, @HudSwitchProc(), 0)
  gScanLine = AUI::CustomCreate(gView, 0, 0, 0, 0, "", AUI::#Role_Image, @MoteProc(), 1)
  For i = 0 To #Motes - 1 : gMote(i) = AUI::CustomCreate(gView, 0, 0, 0, 0, "", AUI::#Role_Image, @MoteProc(), 0) : Next
EndProcedure

; ---------------------------------------------------------------- Bewegung

Procedure ShipRedraw(live)
  Protected i
  For i = 0 To gPartCount - 1 : If gPart(i)\live & live : AUI::CustomRedraw(gPart(i)\handle) : EndIf : Next
EndProcedure

Procedure ShipTick()
  Protected i, d.f, moved, cores, w = WinW(), h = WinH(), group, k
  Static n
  If th\ship = 0 Or IsIconic_(WindowID(#Win)) : ProcedureReturn : EndIf
  n + 1 : gShipFrames + 1 : gAnim + #ShipStep / 1000.0
  gShipYaw + 0.3 : If gShipYaw >= 360 : gShipYaw - 360 : EndIf      ; eine Umdrehung in einer Minute
  For i = 0 To 3
    d = gDialWant(i) - gDialAt(i)
    If d : moved = 1 : If Abs(d) < 0.3 : gDialAt(i) = gDialWant(i) : Else : gDialAt(i) + d * 0.25 : EndIf : EndIf
  Next
  For i = 0 To ArraySize(gCoreAt())
    d = gCoreWant(i) - gCoreAt(i)
    If d : cores = 1 : If Abs(d) < 0.5 : gCoreAt(i) = gCoreWant(i) : Else : gCoreAt(i) + d * 0.3 : EndIf : EndIf
  Next
  gShipTurn + 2.4 : If gShipTurn >= 360 : gShipTurn - 360 : EndIf
  gShipFlow + 0.07 + gDialAt(0) * 0.006 : If gShipFlow >= 5 : gShipFlow - 5 : EndIf
  For i = 0 To gPartCount - 1
    If (gPart(i)\live = #Live_Dial And moved) Or (gPart(i)\live = #Live_Move And n & 1) : AUI::CustomRedraw(gPart(i)\handle) : EndIf
  Next
  If (cores And n & 1) Or (th\ship = #Ship_Modular And n % 5 = 0) : AUI::CustomRedraw(gCores) : EndIf      ; dort läuft ein Licht durch die Kerne
  If th\ship = #Ship_Holo
    If n & 1                              ; im Wechsel: die Zeile oder zwei benachbarte Punkte
      gScanY + 2 : If gScanY > h - 32 : gScanY = 56 : EndIf
      AUI::ControlResize(gScanLine, 0, gScanY, w, 3)
    Else
      group = ((n / 2) % (#Motes / 2)) * 2   ; ohne die inneren Klammern rechnet PureBasic erst %
      For i = group To group + 1
        k = i % 3 : gMoteY(i) - 1.5 - k : gMoteX(i) + Sin(gMoteY(i) / 30) * 1.2
        If gMoteY(i) < 58 : gMoteY(i) = h - 40 : EndIf
        AUI::ControlResize(gMote(i), gMoteX(i), gMoteY(i), 5 + i % 4, 5 + i % 4)
      Next
    EndIf
  EndIf
EndProcedure

; die neue Messung, läuft wie SteamStats() auch in den anderen Designs mit
Procedure ShipStats(*s.sysmon_stats)
  Protected fresh, i, n = ListSize(*s\cpus()), now.q = ElapsedMilliseconds(), text.s
  If ArraySize(gCoreAt()) <> n : ReDim gCoreAt(n) : ReDim gCoreWant(n) : fresh = 1 : EndIf
  gCoreWant(0) = *s\cpu
  ForEach *s\cpus() : gCoreWant(ListIndex(*s\cpus()) + 1) = *s\cpus()\load : Next
  If now > gShipFrameAt And gShipFrameAt : gShipRate = Round(gShipFrames * 1000.0 / (now - gShipFrameAt), #PB_Round_Nearest) : EndIf
  gShipFrames = 0 : gShipFrameAt = now
  If th\ship
    If th\ship >= #Ship_Dive : KitStats(*s) : EndIf
    If fresh : Layout() : EndIf             ; einige Hintergründe zeigen ein Feld je Kern
    If gShipTimer = 0 : CopyArray(gCoreWant(), gCoreAt()) : CopyArray(gDialWant(), gDialAt()) : EndIf
    ShipRedraw(3)
    AUI::CustomRedraw(gCores)
    For i = 0 To 4 : text + AUI::ControlGetText(gNow(i)\caption) + ": " + AUI::ControlGetText(gNow(i)\value) + ", " + AUI::ControlGetText(gNow(i)\note) + ". " : Next
    If AUI::ControlGetText(gShipInfo) <> text : AUI::ControlSetText(gShipInfo, text) : EndIf
  EndIf
EndProcedure

; ---------------------------------------------------------------- Fußzeile und Überschriften

Procedure ShipFooter(w.f, h.f)
  Protected i, worst, text.s, color.l = th\text
  For i = 0 To 3 : If i <> 1 And ShipState(i) > worst : worst = ShipState(i) : EndIf : Next
  text = Tr(StringField("SYSTEMS NOMINAL,LOAD ELEVATED,CRITICAL LOAD", worst + 1, ","))
  If worst = 0 And ShipState(1) : worst = ShipState(1) : text = Tr("DISK ALMOST FULL") : EndIf      ; keine Last, nur ein volles Laufwerk
  Select th\ship
    Case #Ship_Holo
      color = #NeonMint : If worst = 1 : color = #NeonAmber : ElseIf worst = 2 : color = #NeonRed : EndIf
      Put(14, 0, 180, h, "◈  " + text, color, 0, 11, gFontSemi)
      Put(200, 0, 330, h, "•  " + Tr("PRESS [ESC] TO EXIT  •  [F11] FULLSCREEN"), th\dim, 0, 11, gFontUi)
      Put(540, 0, w - 540 - 290, h, gFootLeft, th\dim, 0, 10, gFontUi)
      Put(w - 284, 0, 180, h, gFootRight, th\dim, AUI::#Text_Right, 10, gFontUi)
      Put(w - 104, 0, 90, h, "FRAME " + Str(gShipRate) + " Hz", #NeonCyan, AUI::#Text_Right, 11, gFontUi)
    Case #Ship_Bridge
      Put(174, 0, 170, h, text, LoadColor(Bool(worst > 0) * 80 + Bool(worst > 1) * 15, RGB(255, 153, 102)), 0, 11.5, gFontSemi)
      Put(350, 0, w - 350 - 190, h, gFootLeft, th\dim, 0, 11, gFontUi)
      Put(w - 190, 0, 172, h, gFootRight, th\text, AUI::#Text_Right, 11, gFontUi)
    Default
      If th\ship = #Ship_Sunny : color = RGB(255, 255, 255) : EndIf      ; steht dort auf brauner Erde
      Put(24, 0, w - 230, h, text + "  /  " + gFootLeft, color, 0, 9.5 + 0.8 * Bool(gHand), gFontUi)
      Put(w - 200, 0, 176, h, gFootRight, color, AUI::#Text_Right, 9.5 + 0.8 * Bool(gHand), gFontUi)
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Hintergrund

Procedure ShipText(x.d, y.d, w.d, text.s, size.d, bold, color, align)
  Protected tw.d
  If bold : FaceFont(gShipFaceBold, size) : Else : FaceFont(gShipFace, size) : EndIf
  tw = FaceWidth(text)
  While tw > w And size > 6 : size - 0.5 : If bold : FaceFont(gShipFaceBold, size) : Else : FaceFont(gShipFace, size) : EndIf : tw = FaceWidth(text) : Wend
  If align = 1 : x + (w - tw) / 2 : ElseIf align = 2 : x + w - tw : EndIf
  VectorSourceColor(color) : MovePathCursor(x, y) : FaceText(text)
EndProcedure

Procedure ShipFill(x.d, y.d, w.d, h.d, color)
  AddPathBox(x, y, w, h) : VectorSourceColor(color) : FillPath()
EndProcedure

; Umriss mit abgeschrägten Ecken
Procedure Chamfer(x.d, y.d, w.d, h.d, c.d)
  MovePathCursor(x + c, y) : AddPathLine(x + w - c, y) : AddPathLine(x + w, y + c) : AddPathLine(x + w, y + h - c) : AddPathLine(x + w - c, y + h)
  AddPathLine(x + c, y + h) : AddPathLine(x, y + h - c) : AddPathLine(x, y + c) : ClosePath()
EndProcedure

; eine schwebende Glasfläche mit Neonkanten, an den Ecken heller
Procedure HoloPanel(x.d, y.d, w.d, h.d, title.s)
  Protected i, sx, sy, cx.d, cy.d, dx, dy, c.d = 12
  Chamfer(x + 5, y + 8, w, h, c) : VectorSourceColor(RGBA(0, 0, 0, 90)) : FillPath()
  For i = 6 To 1 Step -1 : Chamfer(x, y, w, h, c) : VectorSourceColor(RGBA(0, 220, 255, 13)) : StrokePath(i * 3) : Next
  Chamfer(x, y, w, h, c) : VectorSourceColor(RGBA(6, 14, 26, 190)) : FillPath()
  Chamfer(x, y, w, h, c)
  VectorSourceLinearGradient(x, y - 1, x, y + h + 1)
  VectorSourceGradientColor(RGBA(0, 220, 255, 34), 0) : VectorSourceGradientColor(RGBA(0, 220, 255, 6), 0.3) : VectorSourceGradientColor(RGBA(0, 255, 180, 14), 1) : FillPath()
  Chamfer(x + 0.5, y + 0.5, w - 1, h - 1, c) : VectorSourceColor(RGBA(0, 220, 255, 120)) : StrokePath(1.2)
  For sx = 0 To 1 : For sy = 0 To 1
    cx = x + sx * w : cy = y + sy * h : dx = 1 - 2 * sx : dy = 1 - 2 * sy
    For i = 1 To 2
      MovePathCursor(cx, cy + dy * 30) : AddPathLine(cx, cy + dy * c) : AddPathLine(cx + dx * c, cy) : AddPathLine(cx + dx * 34, cy)
      If i = 1 : VectorSourceColor(RGBA(0, 220, 255, 60)) : StrokePath(6) : Else : VectorSourceColor(RGBA(120, 240, 255, 255)) : StrokePath(2) : EndIf
    Next
  Next : Next
  If title
    ShipText(x + 16, y + 6, w - 32, title, 12.5, 1, RGBA(0, 220, 255, 255), 0)
    ShipFill(x + 12, y + 24, w - 24, 1, RGBA(0, 220, 255, 70)) : ShipFill(x + 12, y + 23, 46, 2, RGBA(0, 255, 180, 220))
  EndIf
EndProcedure

; ---- das Schiff: ein kleines Modell aus Vierecken. Gebaut wird es einmal, gedreht und beleuchtet bei jedem Zeichnen

Structure MODELQUAD
  x.f[4] : y.f[4] : z.f[4]
  nx.f : ny.f : nz.f                      ; zeigt nach außen
  cx.f : cy.f : cz.f
  both.l                                  ; eine Platte, von beiden Seiten zu sehen
  lamp.l                                  ; eine Luke mit Licht
EndStructure

Structure MODELFACE
  x.f[4] : y.f[4]
  depth.f : light.f
  lamp.l
EndStructure

Global NewList gModel.MODELQUAD(), gModelKind, Dim gFace.MODELFACE(0), gFaceCount

; Bug bei x = 1, y oben, z zur Seite. r = ein Punkt im Inneren des Bauteils, davon weg zeigt die Außenseite
Procedure HoloQuad(x1.f, y1.f, z1.f, x2.f, y2.f, z2.f, x3.f, y3.f, z3.f, x4.f, y4.f, z4.f, rx.f, ry.f, rz.f, both = 0)
  Protected l.f, ax.f = x3 - x1, ay.f = y3 - y1, az.f = z3 - z1, bx.f = x4 - x2, by.f = y4 - y2, bz.f = z4 - z2
  AddElement(gModel())
  With gModel()
    \x[0] = x1 : \x[1] = x2 : \x[2] = x3 : \x[3] = x4 : \y[0] = y1 : \y[1] = y2 : \y[2] = y3 : \y[3] = y4 : \z[0] = z1 : \z[1] = z2 : \z[2] = z3 : \z[3] = z4
    \cx = (x1 + x2 + x3 + x4) / 4 : \cy = (y1 + y2 + y3 + y4) / 4 : \cz = (z1 + z2 + z3 + z4) / 4
    \nx = ay * bz - az * by : \ny = az * bx - ax * bz : \nz = ax * by - ay * bx
    l = Sqr(\nx * \nx + \ny * \ny + \nz * \nz) : If l = 0 : l = 1 : EndIf
    If \nx * (\cx - rx) + \ny * (\cy - ry) + \nz * (\cz - rz) < 0 : l = -l : EndIf
    \nx / l : \ny / l : \nz / l
    \both = both : \lamp = Bool(Random(5) = 0)
  EndWith
EndProcedure

Procedure HoloBox(x1.f, x2.f, y1.f, y2.f, z1.f, z2.f, n)
  Protected i, a.f, b.f, rx.f = (x1 + x2) / 2, ry.f = (y1 + y2) / 2, rz.f = (z1 + z2) / 2
  For i = 0 To n - 1
    a = x1 + (x2 - x1) * i / n : b = x1 + (x2 - x1) * (i + 1) / n
    HoloQuad(a, y2, z1, b, y2, z1, b, y2, z2, a, y2, z2, rx, ry, rz) : HoloQuad(a, y1, z1, b, y1, z1, b, y1, z2, a, y1, z2, rx, ry, rz)
    HoloQuad(a, y1, z1, b, y1, z1, b, y2, z1, a, y2, z1, rx, ry, rz) : HoloQuad(a, y1, z2, b, y1, z2, b, y2, z2, a, y2, z2, rx, ry, rz)
  Next
  HoloQuad(x2, y1, z1, x2, y2, z1, x2, y2, z2, x2, y1, z2, rx, ry, rz) : HoloQuad(x1, y1, z1, x1, y2, z1, x1, y2, z2, x1, y1, z2, rx, ry, rz)
EndProcedure

; Flügel oder Flosse zwischen vier Punkten, in n x m Felder geteilt
Procedure HoloPlate(x1.f, y1.f, z1.f, x2.f, y2.f, z2.f, x3.f, y3.f, z3.f, x4.f, y4.f, z4.f, n, m)
  Protected i, k, q, u.f, v.f, Dim x.f(3), Dim y.f(3), Dim z.f(3)
  For i = 0 To n - 1 : For k = 0 To m - 1
    For q = 0 To 3
      u = (i + Bool(q = 1 Or q = 2)) / n : v = (k + Bool(q > 1)) / m
      x(q) = (x1 * (1 - u) + x2 * u) * (1 - v) + (x4 * (1 - u) + x3 * u) * v
      y(q) = (y1 * (1 - u) + y2 * u) * (1 - v) + (y4 * (1 - u) + y3 * u) * v
      z(q) = (z1 * (1 - u) + z2 * u) * (1 - v) + (z4 * (1 - u) + z3 * u) * v
    Next
    HoloQuad(x(0), y(0), z(0), x(1), y(1), z(1), x(2), y(2), z(2), x(3), y(3), z(3), 0, 0, 0, 1)
  Next : Next
EndProcedure

; Rumpf aus Querschnitten: Stützstellen "x Breite oben unten" vom Heck zum Bug
Procedure HoloHull(list.s, side.f, up.f, n, round)
  Protected i, k, p, count = CountString(list, ",") + 1, t.f, f.f, a.s, b.s, ang.f, Dim v.f(n, 3), Dim py.f(1, round), Dim pz.f(1, round), m
  For i = 0 To n
    t = i * (count - 1) / n : p = Int(t) : If p > count - 2 : p = count - 2 : EndIf : f = t - p
    a = StringField(list, p + 1, ",") : b = StringField(list, p + 2, ",")
    For k = 0 To 3 : v(i, k) = ValF(StringField(a, k + 1, " ")) * (1 - f) + ValF(StringField(b, k + 1, " ")) * f : Next
  Next
  For i = 0 To n - 1
    For m = 0 To 1 : For k = 0 To round
      ang = Radian(360 * (k + 0.5) / round)
      pz(m, k) = side + Sin(ang) * v(i + m, 1) : If Cos(ang) > 0 : py(m, k) = up + Cos(ang) * v(i + m, 2) : Else : py(m, k) = up + Cos(ang) * v(i + m, 3) : EndIf
    Next : Next
    For k = 0 To round - 1
      HoloQuad(v(i, 0), py(0, k), pz(0, k), v(i + 1, 0), py(1, k), pz(1, k), v(i + 1, 0), py(1, k + 1), pz(1, k + 1), v(i, 0), py(0, k + 1), pz(0, k + 1), (v(i, 0) + v(i + 1, 0)) / 2, up, side)
    Next
  Next
  ; das Heck ist zu
  For k = 0 To round / 2 - 1
    ang = Radian(360 * (k + 0.5) / round)
    t = Cos(ang) : f = Cos(Radian(360 * (k + 1.5) / round))
    HoloQuad(v(0, 0), up + t * v(0, 2), side + Sin(ang) * v(0, 1), v(0, 0), up + f * v(0, 2), side + Sin(Radian(360 * (k + 1.5) / round)) * v(0, 1),
             v(0, 0), up + f * v(0, 2), side - Sin(Radian(360 * (k + 1.5) / round)) * v(0, 1), v(0, 0), up + t * v(0, 2), side - Sin(ang) * v(0, 1), v(0, 0) + 0.5, up, side)
  Next
EndProcedure

; 1 = der Kreuzer im Hologramm-Cockpit, 2 = der Jäger im Flugdisplay
Procedure ModelBuild(kind)
  Protected side
  If kind = gModelKind : ProcedureReturn : EndIf
  gModelKind = kind : ClearList(gModel()) : RandomSeed(42)
  If kind = 1
    HoloHull("-0.95 0.16 0.13 0.12,-0.7 0.22 0.17 0.15,-0.3 0.25 0.18 0.16,0.1 0.21 0.15 0.13,0.5 0.14 0.1 0.09,0.85 0.07 0.05 0.05,1.05 0.02 0.015 0.02", 0, 0, 20, 10)
    HoloHull("-1.05 0.08 0.08 0.08,-0.8 0.1 0.1 0.1,-0.35 0.09 0.09 0.09,-0.1 0.03 0.03 0.03", 0.32, -0.03, 8, 8)
    HoloHull("-1.05 0.08 0.08 0.08,-0.8 0.1 0.1 0.1,-0.35 0.09 0.09 0.09,-0.1 0.03 0.03 0.03", -0.32, -0.03, 8, 8)
    HoloBox(-0.62, -0.22, 0.14, 0.25, -0.1, 0.1, 4) : HoloBox(-0.56, -0.3, 0.25, 0.32, -0.05, 0.05, 3) : HoloBox(-0.5, -0.36, 0.32, 0.36, -0.13, 0.13, 2)
    HoloBox(0.12, 0.36, 0.1, 0.16, -0.06, 0.06, 3) : HoloBox(-0.6, -0.1, -0.24, -0.13, -0.07, 0.07, 4)
  Else
    HoloHull("-0.75 0.17 0.16 0.12,-0.4 0.24 0.22 0.15,0 0.26 0.25 0.16,0.35 0.22 0.2 0.14,0.7 0.13 0.11 0.1,1.05 0.02 0.02 0.03", 0, 0, 18, 12)
    HoloHull("-0.98 0.09 0.09 0.09,-0.75 0.12 0.12 0.12,-0.3 0.11 0.11 0.1,0.05 0.03 0.03 0.03", 0.36, -0.06, 8, 8)
    HoloHull("-0.98 0.09 0.09 0.09,-0.75 0.12 0.12 0.12,-0.3 0.11 0.11 0.1,0.05 0.03 0.03 0.03", -0.36, -0.06, 8, 8)
    For side = -1 To 1 Step 2
      HoloPlate(0.12, -0.04, side * 0.24, -0.62, -0.04, side * 0.3, -0.86, -0.12, side * 0.78, -0.5, -0.12, side * 0.78, 5, 4)
      HoloPlate(-0.4, 0.06, side * 0.36, -0.86, 0.06, side * 0.36, -1.08, 0.5, side * 0.44, -0.84, 0.5, side * 0.44, 4, 4)
    Next
  EndIf
  ReDim gFace(ListSize(gModel()))
EndProcedure

; dreht das Modell und legt die sichtbaren Flächen, die hinterste zuerst, in gFace() ab. Größe 1 = halbe Länge
Procedure ModelTurn(yaw.f, pitch.f)
  Protected sy.f = Sin(Radian(yaw)), cy.f = Cos(Radian(yaw)), sp.f = Sin(Radian(pitch)), cp.f = Cos(Radian(pitch)), i, a.f, b.f, far.f, back.f, up.f
  gFaceCount = 0
  ForEach gModel()
    With gModel()
      b = \nx * sy + \nz * cy : back = b * cp + \ny * sp : up = \ny * cp - b * sp
      If \both And back > 0 : back = -back : up = -up : EndIf
      If back > 0.04 : Continue : EndIf   ; abgewandt
      For i = 0 To 3
        a = \x[i] * cy - \z[i] * sy : b = \x[i] * sy + \z[i] * cy : far = b * cp + \y[i] * sp
        gFace(gFaceCount)\x[i] = a * (1 - far * 0.16) : gFace(gFaceCount)\y[i] = -(\y[i] * cp - b * sp) * (1 - far * 0.16)
      Next
      gFace(gFaceCount)\depth = (\cx * sy + \cz * cy) * cp + \cy * sp
      gFace(gFaceCount)\light = 0.2 - back * 0.35 + 0.45 * up * Bool(up > 0) : gFace(gFaceCount)\lamp = \lamp
      gFaceCount + 1
    EndWith
  Next
  If gFaceCount > 1 : SortStructuredArray(gFace(), #PB_Sort_Descending, OffsetOf(MODELFACE\depth), TypeOf(MODELFACE\depth), 0, gFaceCount - 1) : EndIf
EndProcedure

; in einem Control
Procedure ModelPaint(x.f, y.f, w.f)
  Protected i
  For i = 0 To gFaceCount - 1
    With gFace(i)
      AUI::PathMove(x + \x[0] * w, y + \y[0] * w) : AUI::PathLine(x + \x[1] * w, y + \y[1] * w) : AUI::PathLine(x + \x[2] * w, y + \y[2] * w) : AUI::PathLine(x + \x[3] * w, y + \y[3] * w) : AUI::PathClose()
      AUI::PathFill(RGBA(4 + 22 * \light, 26 + 104 * \light, 48 + 132 * \light, 238))
      ; zwei Kanten reichen, die anderen beiden zeichnen die Nachbarn
      AUI::PathMove(x + \x[0] * w, y + \y[0] * w) : AUI::PathLine(x + \x[1] * w, y + \y[1] * w) : AUI::PathLine(x + \x[2] * w, y + \y[2] * w) : AUI::PathStroke(RGBA(60, 210, 255, 90 + 150 * \light), 0.8)
      If \lamp : AUI::PaintLine(x + (\x[0] + \x[2]) * w / 2, y + (\y[0] + \y[2]) * w / 2, x + (\x[0] * 0.3 + \x[2] * 0.3 + \x[1] * 0.4) * w, y + (\y[0] * 0.3 + \y[2] * 0.3 + \y[1] * 0.4) * w, RGBA(200, 250, 255, 220), 1.5) : EndIf
    EndWith
  Next
EndProcedure

; dasselbe für ein Bild
Procedure ModelDraw(x.d, y.d, w.d)
  Protected i, k
  For i = 0 To gFaceCount - 1
    With gFace(i)
      MovePathCursor(x + \x[0] * w, y + \y[0] * w) : For k = 1 To 3 : AddPathLine(x + \x[k] * w, y + \y[k] * w) : Next : ClosePath()
      VectorSourceColor(RGBA(6, 34 + 60 * \light, 42 + 64 * \light, 240)) : FillPath(#PB_Path_Preserve) : VectorSourceColor(RGBA(80, 235, 245, 90 + 150 * \light)) : StrokePath(0.8)
    EndWith
  Next
EndProcedure

; die Plattform darunter
Procedure HoloPad(x.d, y.d, rx.d)
  Protected i, k, a.d, ry.d = rx * 0.26
  AddPathEllipse(x, y, rx, ry) : VectorSourceColor(RGBA(0, 160, 255, 16)) : FillPath()
  For i = 1 To 7
    k = i & 1 : AddPathEllipse(x, y, rx * (0.2 + i * 0.12), ry * (0.2 + i * 0.12)) : VectorSourceColor(RGBA(0, 220, 255, 50 + 60 * k)) : StrokePath(0.8 + 0.6 * k)
  Next
  For i = 0 To 71
    a = Radian(i * 5) : k = Bool(i % 6 = 0)
    MovePathCursor(x + Cos(a) * rx * 0.93, y + Sin(a) * ry * 0.93) : AddPathLine(x + Cos(a) * rx * (0.97 + 0.05 * k), y + Sin(a) * ry * (0.97 + 0.05 * k))
    VectorSourceColor(RGBA(0, 220, 255, 150)) : StrokePath(1)
  Next
  AddPathCircle(x, y, 2.5) : VectorSourceColor(RGBA(200, 250, 255, 255)) : FillPath()
EndProcedure

Procedure HoloBack(w.d, h.d)
  Protected i, k, x.d, a.d, r.d, l.d
  RandomSeed(5)
  AddPathBox(0, 0, w, h) : VectorSourceLinearGradient(0, -1, 0, h + 1)
  VectorSourceGradientColor(RGBA(5, 8, 15, 255), 0) : VectorSourceGradientColor(RGBA(10, 16, 24, 255), 1) : FillPath()
  For i = 1 To 260 : AddPathCircle(Random(w), Random(h), 0.4 + Random(8) / 10) : VectorSourceColor(RGBA(180, 220, 255, 40 + Random(150))) : FillPath() : Next
  For i = 0 To 2                          ; Lichtschleier
    k = 20 : If i = 1 : k = 85 : EndIf
    AddPathBox(0, 0, w, h) : VectorSourceCircularGradient(w * (0.12 + i * 0.4), h * k / 100, w * 0.36)
    VectorSourceGradientColor(RGBA(0, 200, 255, 34), 0) : VectorSourceGradientColor(RGBA(0, 120, 200, 12), 0.5) : VectorSourceGradientColor(RGBA(0, 60, 120, 0), 1) : FillPath()
  Next
  For i = 1 To 520                        ; Streifen im Hyperraum, von der Mitte nach außen
    a = Radian(Random(3600) / 10) : r = w * (0.18 + Random(1000) / 2200) : l = r * (0.03 + Random(100) / 500)
    MovePathCursor(w / 2 + Cos(a) * r, h * 0.44 + Sin(a) * r * 0.8) : AddPathLine(w / 2 + Cos(a) * (r + l), h * 0.44 + Sin(a) * (r + l) * 0.8)
    If i % 4 : VectorSourceColor(RGBA(80, 170, 220, 24 + Random(70))) : Else : VectorSourceColor(RGBA(200, 235, 255, 40 + Random(100))) : EndIf
    StrokePath(0.6 + Random(16) / 10)
  Next
  x = 0 : While x < w : ShipFill(x, 0, 1, h, RGBA(0, 220, 255, 7)) : x + 4 : Wend      ; einzeln: Ein Pfad mit allen Streifen dauert 60-mal so lange
  ShipFill(0, 0, w, 52, RGBA(6, 12, 22, 225)) : ShipFill(0, 51, w, 1, RGBA(0, 220, 255, 230)) : ShipFill(0, 52, w, 4, RGBA(0, 220, 255, 36))
  ShipFill(0, h - 28, w, 28, RGBA(6, 12, 22, 225)) : ShipFill(0, h - 28, w, 1, RGBA(0, 220, 255, 230)) : ShipFill(0, h - 32, w, 4, RGBA(0, 220, 255, 30))
  ShipText(16, 16, 380, Tr("◈  COCKPIT SYSTEMS  //  TELEMETRY"), 17, 1, RGBA(0, 220, 255, 255), 0)
EndProcedure

; feine waagerechte Zeilen über allem
Procedure HoloLines(w.d, h.d)
  Protected y.d
  While y < h : AddPathBox(0, y, w, 1) : y + 4 : Wend
  VectorSourceColor(RGBA(0, 0, 0, 40)) : FillPath()
EndProcedure

; ein Winkelstück der Brücke: senkrechter Block, der in einen waagerechten Balken übergeht. down = Balken oben, Block darunter
Procedure Elbow(x.d, y.d, side.d, high.d, long.d, bar.d, down, color)
  Protected o.d = 40, r.d = 22
  If down
    MovePathCursor(x, y + high) : AddPathLine(x, y + o) : AddPathArc(x, y, x + o, y, o) : AddPathLine(x + long, y) : AddPathLine(x + long, y + bar)
    AddPathLine(x + side + r, y + bar) : AddPathArc(x + side, y + bar, x + side, y + bar + r, r) : AddPathLine(x + side, y + high)
  Else
    MovePathCursor(x, y) : AddPathLine(x, y + high - o) : AddPathArc(x, y + high, x + o, y + high, o) : AddPathLine(x + long, y + high) : AddPathLine(x + long, y + high - bar)
    AddPathLine(x + side + r, y + high - bar) : AddPathArc(x + side, y + high - bar, x + side, y + high - bar - r, r) : AddPathLine(x + side, y)
  EndIf
  ClosePath() : VectorSourceColor(color) : FillPath()
EndProcedure

Procedure BridgeBack(w.d, h.d)
  Protected x.d, i, mid.d = gShipMid, name.s = Tr("BRIDGE CONTROL"), tw.d
  ShipFill(0, 0, w, h, RGBA(0, 0, 0, 255))
  Elbow(10, 8, 150, 60, 300, 32, 1, RGBA(255, 153, 102, 255))
  FaceFont(gShipFaceBold, 30) : tw = FaceWidth(name)
  ShipText(322, 9, 420, name, 30, 1, RGBA(255, 204, 153, 255), 0)
  x = 322 + tw + 14
  If w - 290 - x > 0
    ShipFill(x, 8, (w - 290 - x) * 0.6, 32, RGBA(204, 153, 204, 255)) : ShipFill(x + (w - 290 - x) * 0.6 + 6, 8, (w - 290 - x) * 0.4 - 6, 32, RGBA(153, 153, 255, 255))
  EndIf
  SteamRound(w - 32, 8, 22, 32, 11) : VectorSourceColor(RGBA(255, 153, 102, 255)) : FillPath() : ShipFill(w - 32, 8, 10, 32, RGBA(255, 153, 102, 255))
  ; zwei Winkel trennen oben und unten
  Elbow(10, mid - 58, 150, 52, w * 0.34, 12, 0, RGBA(204, 153, 204, 255)) : Elbow(10, mid + 2, 150, 52, w * 0.34, 12, 1, RGBA(153, 153, 255, 255))
  x = 10 + w * 0.34 + 6
  ShipFill(x, mid - 18, w * 0.22, 12, RGBA(255, 204, 153, 255)) : ShipFill(x, mid + 2, w * 0.14, 12, RGBA(255, 153, 102, 255))
  ShipFill(x + w * 0.22 + 6, mid - 18, w - 10 - x - w * 0.22 - 6, 12, RGBA(255, 153, 102, 255)) : ShipFill(x + w * 0.14 + 6, mid + 2, w - 10 - x - w * 0.14 - 6, 12, RGBA(204, 153, 204, 255))
  ; unten schließt ein Winkel ab
  Elbow(10, h - 70, 150, 40, w - 20, 5, 0, RGBA(255, 153, 102, 255))
EndProcedure

Procedure Screw(x.d, y.d)
  AddPathCircle(x, y, 4.5) : VectorSourceColor(RGBA(60, 56, 48, 255)) : FillPath()
  AddPathCircle(x - 0.4, y - 0.4, 3.6) : VectorSourceColor(RGBA(156, 150, 134, 255)) : FillPath()
  MovePathCursor(x - 2.4, y - 1.4) : AddPathLine(x + 2, y + 1) : VectorSourceColor(RGBA(50, 46, 38, 255)) : StrokePath(1.1)
EndProcedure

; eine Röhre in dickem Rahmen
Procedure Tube(x.d, y.d, w.d, h.d, label.s)
  Protected i, yy.d
  SteamRound(x, y, w, h, 12) : VectorSourceLinearGradient(x, y - 1, x, y + h + 1)
  VectorSourceGradientColor(RGBA(74, 70, 60, 255), 0) : VectorSourceGradientColor(RGBA(40, 37, 31, 255), 0.5) : VectorSourceGradientColor(RGBA(58, 54, 46, 255), 1) : FillPath()
  SteamRound(x + 0.5, y + 0.5, w - 1, h - 1, 12) : VectorSourceColor(RGBA(20, 18, 14, 255)) : StrokePath(1)
  SteamRound(x + 9, y + 9, w - 18, h - 18, 12) : VectorSourceColor(RGBA(8, 6, 4, 255)) : FillPath()
  SteamRound(x + 11, y + 11, w - 22, h - 22, 11)
  VectorSourceCircularGradient(x + w / 2, y + h / 2, Sqr(w * w + h * h) / 2)
  VectorSourceGradientColor(RGBA(46, 27, 7, 255), 0) : VectorSourceGradientColor(RGBA(26, 15, 4, 255), 0.6) : VectorSourceGradientColor(RGBA(10, 5, 1, 255), 1) : FillPath()
  yy = y + 13 : While yy < y + h - 13 : AddPathBox(x + 12, yy, w - 24, 1) : yy + 3 : Wend : VectorSourceColor(RGBA(0, 0, 0, 70)) : FillPath()
  If label
    ShipFill(x + 18, y - 5, Len(label) * 7 + 14, 13, RGBA(28, 25, 20, 255)) : ShipText(x + 25, y - 5, 300, label, 9.5, 1, RGBA(224, 216, 196, 255), 0)
  EndIf
EndProcedure

; eine dunkle Vertiefung für Lämpchen und Ziffern
Procedure Recess(x.d, y.d, w.d, h.d)
  SteamRound(x, y, w, h, 5) : VectorSourceColor(RGBA(92, 87, 75, 255)) : FillPath()
  SteamRound(x + 2, y + 2, w - 4, h - 4, 4) : VectorSourceColor(RGBA(20, 17, 12, 255)) : FillPath()
EndProcedure

Procedure FreighterBack(w.d, h.d)
  Protected i, x.d, y.d, a.d
  RandomSeed(79)
  AddPathBox(0, 0, w, h) : VectorSourceLinearGradient(0, -1, 0, h + 1)
  VectorSourceGradientColor(RGBA(186, 179, 160, 255), 0) : VectorSourceGradientColor(RGBA(156, 149, 131, 255), 0.6) : VectorSourceGradientColor(RGBA(122, 115, 99, 255), 1) : FillPath()
  For i = 1 To 500                        ; Kratzer und Schmutz
    x = Random(w) : y = Random(h) : a = Random(40) - 20
    MovePathCursor(x, y) : AddPathLine(x + a, y + Random(10) - 5)
    If i & 1 : VectorSourceColor(RGBA(70, 60, 44, 26)) : Else : VectorSourceColor(RGBA(255, 250, 235, 30)) : EndIf : StrokePath(0.5 + Random(10) / 10)
  Next
  x = 0 : While x < w                     ; Fugen zwischen den Platten
    ShipFill(x, 0, 1.5, h, RGBA(70, 64, 52, 150)) : ShipFill(x + 1.5, 0, 1, h, RGBA(255, 250, 235, 70))
    For i = 0 To Int(h / 170) : Screw(x + 10, 60 + i * 170) : Next
    x + 236
  Wend
  ShipFill(0, 0, w, 48, RGBA(52, 48, 40, 255)) : ShipFill(0, 46, w, 2, RGBA(20, 18, 14, 255))
  SaveVectorState() : AddPathBox(0, 48, w, 7) : ClipPath()      ; Warnstreifen
  ShipFill(0, 48, w, 7, RGBA(228, 170, 30, 255))
  x = -10 : While x < w : MovePathCursor(x, 55) : AddPathLine(x + 7, 48) : AddPathLine(x + 17, 48) : AddPathLine(x + 10, 55) : ClosePath() : x + 20 : Wend
  VectorSourceColor(RGBA(24, 22, 18, 255)) : FillPath()
  RestoreVectorState()
EndProcedure

; zeichnet den Hintergrund neu, wenn sich etwas daran geändert hat
Procedure ShipBuild(w, h)
  Protected key.s = Str(w) + "|" + Str(h) + "|" + Str(th\ship) + "|" + Str(gGerman) + "|" + StrF(gScale, 3) + "|" + Str(ArraySize(gCoreAt())) + "|" + gHudKey, i, image, face.s = "Consolas"
  If key = gShipKey : ProcedureReturn : EndIf
  Select th\ship
    Case #Ship_Holo
    Case #Ship_Bunker : face = "Impact"
    Case #Ship_Lab : face = "Trebuchet MS"
    Case #Ship_Scan, #Ship_Daw : face = "Segoe UI"
    Case #Ship_Dive, #Ship_Engineer : face = "Franklin Gothic Medium"
    Case #Ship_Deep : face = "Trebuchet MS"
    Case #Ship_Airliner, #Ship_Mixer : face = "Tahoma"
    Case #Ship_Modular : face = "Verdana"
    Case #Ship_Transport : face = "Consolas"
    Case #Ship_Machine To #Ship_Rocket : face = th\font
    Default : face = "Bahnschrift"
  EndSelect
  If face <> gShipFaceName
    If gShipFace : FaceFree(gShipFace) : FaceFree(gShipFaceBold) : EndIf
    gShipFace = FaceLoad(face, 0) : gShipFaceBold = FaceLoad(face, 1) : gShipFaceName = face
  EndIf
  image = CreateImage(#PB_Any, Round(w * gScale, #PB_Round_Nearest), Round(h * gScale, #PB_Round_Nearest), 32)
  If image = 0 : ProcedureReturn : EndIf
  If StartVectorDrawing(ImageVectorOutput(image))
    ScaleCoordinates(gScale, gScale)
    Select th\ship
      Case #Ship_Holo
        HoloBack(w, h)
        ForEach gShipBox() : HoloPanel(gShipBox()\x, gShipBox()\y, gShipBox()\w, gShipBox()\h, gShipBox()\title) : Next
        HoloPad(gShipX, gPadY, gPadW)
        For i = 1 To 3                    ; der Schein um das Schiff
          AddPathEllipse(gShipX, gShipY, gShipW * (0.75 + i * 0.12), gShipW * (0.2 + i * 0.07)) : VectorSourceColor(RGBA(0, 180, 255, 11)) : FillPath()
        Next
        HoloLines(w, h)
      Case #Ship_Bridge : BridgeBack(w, h)
      Case #Ship_Hud : HudBack(w, h)
      Case #Ship_Lab, #Ship_Bunker, #Ship_Scan : BioBack(w, h)
      Case #Ship_Dive, #Ship_Sonar, #Ship_Deep : SubBack(w, h)
      Case #Ship_Airliner, #Ship_Transport, #Ship_Engineer : FlyBack(w, h)
      Case #Ship_Mixer, #Ship_Modular, #Ship_Daw : AudioBack(w, h)
      Case #Ship_Machine, #Ship_House, #Ship_Circuit, #Ship_Spec : BlueBack(w, h)
      Case #Ship_Pencil, #Ship_Pen, #Ship_Gel, #Ship_Page : NoteBack(w, h)
      Case #Ship_Sunny, #Ship_Dino, #Ship_Rocket : KidsBack(w, h)
      Default
        FreighterBack(w, h)
        ForEach gShipBox()
          If Left(gShipBox()\title, 1) = "#" : Recess(gShipBox()\x, gShipBox()\y, gShipBox()\w, gShipBox()\h)
            ShipText(gShipBox()\x + 2, gShipBox()\y - 13, gShipBox()\w - 4, Mid(gShipBox()\title, 2), 10, 1, RGBA(44, 40, 32, 255), 0)
          Else : Tube(gShipBox()\x, gShipBox()\y, gShipBox()\w, gShipBox()\h, gShipBox()\title) : EndIf
        Next
        ShipText(18, 12, 300, Tr("FREIGHTER K-79"), 21, 1, RGBA(228, 220, 200, 255), 0)
        SteamRound(8, h - 26, w - 16, 22, 4) : VectorSourceColor(RGBA(20, 15, 8, 255)) : FillPath()
    EndSelect
    StopVectorDrawing()
    If gShipPicture : AUI::ObjectFree(gShipPicture) : EndIf
    gShipPicture = AUI::PictureFromImage(ImageID(image))
    If gShipPicture : gShipKey = key : EndIf
  EndIf
  FreeImage(image)
  AUI::CustomRedraw(gShipBack)
EndProcedure

; ---------------------------------------------------------------- Anordnung

Procedure ShipPart(kind, arg, live, x, y, w, h)
  If gPartCount >= #PartMax : ProcedureReturn : EndIf
  With gPart(gPartCount)
    \kind = kind : \arg = arg : \live = live
    PlaceControl(\handle, x, y, w, h) : ShowControl(\handle, #True) : AUI::CustomRedraw(\handle)
  EndWith
  gPartCount + 1
EndProcedure

Procedure ShipBoxAdd(x, y, w, h, title.s)
  AddElement(gShipBox()) : gShipBox()\x = x : gShipBox()\y = y : gShipBox()\w = w : gShipBox()\h = h : gShipBox()\title = title
EndProcedure

; ein Diagramm; pad = Abstand zum Rand des Bereichs, der ins Bild kommt, wenn man ihn kopiert
Procedure ShipChart(index, *c.CHART, x, y, w, h, pad)
  SetRect_(@gArea(index), x, y, x + w, y + h)
  PlaceControl(*c\handle, x + pad, y + pad, w - 2 * pad, h - 2 * pad)
EndProcedure

Procedure ShipTabs(x, y, w, h)
  Protected top = y + 2 + th\tab
  SetRect_(@gArea(3), x, y, x + w, y + h)
  PlaceControl(gPanel, x, y, w, h)
  PlaceControl(gDisk\handle, x + 1, top, w - 2, h - 3 - th\tab)
  PlaceControl(gInfo, x + 1, top, w - 2, h - 3 - th\tab)
  PlaceControl(gClocks\handle, x + 1, top, w - 2, h - 3 - th\tab)
EndProcedure

Procedure ShipTable(x, y, w, h)
  PlaceControl(gPick, x + 2, y + 5, w - 136 - gFinding * 250, 16)
  PlaceControl(gFindLabel, x + w - 124 - 254, y + 5, 44, 16)
  PlaceControl(gFind, x + w - 124 - 8 - 196, y, 196, 22)
  PlaceControl(gKill, x + w - 124, y, 124, 22)
  PlaceControl(gTable, x, y + 27, w, h - 27)
EndProcedure

; Hologramm-Cockpit. w, h = das ganze Fenster
Procedure HoloLayout(w, h)
  Protected top = 66, low = h - 42, all = low - top, tight = Bool(low - top < 800), lw = (w - 56) * 0.28, cw = (w - 56) * 0.31, x, y, g, high, rw, m.f
  ; Kopfzeile
  PlaceControl(gStatus, 400, 18, w - 400 - 632, 17)
  PlaceControl(gTheme, w - 624, 14, 240, 24)
  ShipPart(#Part_Lights, 0, #Live_Data, w - 372, 6, 230, 42)
  ShipPart(#Part_Clock, 0, #Live_Data, w - 134, 10, 118, 32)
  ; links: Kerne, Speicher und Laufwerke
  high = all * (0.4 - 0.05 * tight) : g = high * 0.5 : If g > lw * 0.36 : g = lw * 0.36 : EndIf
  ShipBoxAdd(14, top, lw, high, Tr("CPU CORE MATRIX"))
  ShipPart(#Part_Arc, 0, #Live_Dial, 20, top + 28, g, g)
  ShipChart(0, @gCpu, 18 + g, top + 26, lw - g - 6, g + 2, 1)
  PlaceControl(gCores, 26, top + 32 + g, lw - 24, high - g - 40)
  y = top + high + 14 : high = all * 0.28
  ShipBoxAdd(14, y, lw, high, Tr("MEMORY BANKS"))
  g = high - 74 : If g > lw * 0.36 : g = lw * 0.36 : EndIf
  ShipPart(#Part_Arc, 1, #Live_Dial, 20, y + 27, g, g)
  ShipChart(1, @gMem, 18 + g, y + 26, lw - g - 6, high - 72, 1)
  ShipPart(#Part_Memory, 0, #Live_Dial, 28, y + high - 44, lw - 28, 38)
  y + high + 14 : high = low - y
  ShipBoxAdd(14, y, lw, high, Tr("STORAGE BAYS"))
  ShipPart(#Part_Storage, 0, #Live_Data, 28, y + 29, lw - 28, 36)
  ShipTabs(22, y + 67, lw - 16, high - 74)
  ; Mitte: das Schiff, darunter das Netzwerk
  x = 14 + lw + 14 : high = all * 0.6
  ShipBoxAdd(x, top, cw, high, Tr("VESSEL STATUS"))
  ShipPart(#Part_Vessel, 0, #Live_Data, x + 16, top + 34, cw - 32, 100)
  m = high - 34 - 100 - 62                ; so hoch ist der Platz für Schiff und Plattform
  gShipW = cw * 0.42 : If gShipW > m * 0.72 : gShipW = m * 0.72 : EndIf
  gShipX = x + cw / 2 : gShipY = top + 134 + m * 0.4
  gPadW = cw * 0.42 : If gPadW > m * 0.95 : gPadW = m * 0.95 : EndIf
  gPadY = top + 134 + m - gPadW * 0.27 - 4
  ShipPart(#Part_Ring, 0, #Live_Move, gShipX - gPadW * 0.8, gPadY - gPadW * 0.21, gPadW * 1.6, gPadW * 0.42)
  ShipPart(#Part_Model, 0, #Live_Move, gShipX - gShipW * 1.25, gShipY - gShipW * 0.81, gShipW * 2.5, gShipW * 1.5)
  ShipPart(#Part_Tiles, 0, #Live_Data, x + 14, top + high - 58, cw - 28, 48)
  y = top + high + 14 : high = low - y
  ShipBoxAdd(x, y, cw, high, Tr("COMMS / NETWORK"))
  ShipPart(#Part_Net, 1, #Live_Data, x + 14, y + 29, cw - 28, 25) : ShipPart(#Part_Net, 0, #Live_Data, x + 14, y + 55, cw - 28, 25)
  ShipChart(2, @gNet, x, y + 81, cw, high - 83, 3)
  ; rechts: Prozesse
  x + cw + 14 : rw = w - 14 - x
  ShipBoxAdd(x, top, rw, all, Tr("ACTIVE PROCESSES"))
  ShipTable(x + 10, top + 34, rw - 20, all - 44)
  AUI::ControlResize(gScanLine, 0, gScanY, w, 3)
  PlaceControl(gBar, 0, h - 27, w, 27)
EndProcedure

; Kommandobrücke
Procedure BridgeLayout(w, h)
  Protected x = 176, all = w - x - 12, top = 72, low = h - 40, mid = top + (low - top) * 0.53, cw = all * 0.42, react = 124, i, y, high, bottom, n
  gShipMid = mid
  PlaceControl(gStatus, x, 49, all, 17)
  PlaceControl(gTheme, w - 280, 12, 240, 24)
  ; Blöcke am Rand, oben und unten je vier
  For i = 0 To 7
    If i < 4 : y = 72 : bottom = mid - 62 : Else : y = mid + 58 : bottom = h - 74 : EndIf
    high = (bottom - y + 4) / 4
    ShipPart(#Part_Block, i, #Live_Data, 10, y + (i % 4) * high, 150, high - 4)
  Next
  high = mid - 26 - top
  ShipChart(0, @gCpu, x, top, cw, high * 0.66, 0)
  PlaceControl(gCores, x + 6, top + high * 0.66 + 4, cw - 12, high * 0.34 - 4)
  ShipPart(#Part_Reactor, 0, #Live_Move, x + cw + 6, top, react - 12, high)
  i = x + cw + react : n = w - 12 - i
  ShipChart(1, @gMem, i, top, n, high / 2 - 3, 0) : ShipChart(2, @gNet, i, top + high / 2 + 3, n, high / 2 - 3, 0)
  y = mid + 24 : n = all * 0.62
  ShipTable(x, y, n, low - y)
  ShipTabs(x + n + 14, y, all - n - 14, low - y)
  PlaceControl(gBar, 0, h - 28, w, 24)
EndProcedure

; Frachter
Procedure FreighterLayout(w, h)
  Protected top = 66, low = h - 34, all = low - top, lw = w * 0.225, rw = w * 0.275, s, x, y, cw, high, i, *c.CHART
  ShipBoxAdd(196, 8, w - 196 - 720, 30, "# ")
  PlaceControl(gStatus, 206, 15, w - 196 - 740, 17)
  ShipPart(#Part_Lights, 0, #Live_Data, w - 712, 11, 220, 26)
  PlaceControl(gTheme, w - 482, 11, 240, 26)
  ShipBoxAdd(w - 230, 5, 216, 38, "# ") : ShipPart(#Part_Segment, 0, #Live_Data, w - 222, 10, 196, 28)
  ; links Radar, Lämpchen, Anzeigen
  s = all * 0.36 : If s > lw : s = lw : EndIf
  ShipBoxAdd(14 + (lw - s) / 2, top, s, s, Tr("CORE RADAR"))
  ShipPart(#Part_Radar, 0, #Live_Move, 14 + (lw - s) / 2 + 16, top + 16, s - 32, s - 32)
  y = top + s + 22 : high = (low - y) * 0.38
  ShipBoxAdd(14, y, lw, high, "#" + Tr("CORE LOAD")) : PlaceControl(gCores, 20, y + 6, lw - 12, high - 9)
  y + high + 20
  ShipBoxAdd(14, y, lw * 0.36, 40, "#" + UCase(Tr("Processes"))) : ShipPart(#Part_Segment, 2, #Live_Data, 20, y + 6, lw * 0.36 - 14, 28)
  ShipBoxAdd(14 + lw * 0.4, y, lw * 0.6, 40, "#" + UCase(Tr("Up for"))) : ShipPart(#Part_Segment, 1, #Live_Data, 20 + lw * 0.4, y + 6, lw * 0.6 - 14, 28)
  y + 60
  ShipBoxAdd(14, y, lw, low - y, "#" + Tr("LEVELS")) : ShipPart(#Part_Meter, 0, #Live_Dial, 22, y + 5, lw - 16, low - y - 10)
  ; Mitte: der große Monitor mit den Prozessen, darunter die Reiter
  x = 14 + lw + 14 : cw = w - 14 - rw - 14 - x : high = all * 0.62
  ShipBoxAdd(x, top, cw, high, UCase(Tr("Processes"))) : ShipTable(x + 16, top + 18, cw - 32, high - 34)
  y = top + high + 14
  ShipBoxAdd(x, y, cw, low - y, UCase(Tr("System"))) : ShipTabs(x + 16, y + 16, cw - 32, low - y - 32)
  ; rechts drei Monitore mit den Verläufen
  x = w - 14 - rw : y = top
  For i = 0 To 2
    high = (all - 28) * 0.31 : *c = @gMem : If i = 0 : *c = @gCpu : high = (all - 28) * 0.38 : ElseIf i = 2 : *c = @gNet : high = low - y : EndIf
    ShipBoxAdd(x, y, rw, high, "") : ShipChart(i, *c, x, y, rw, high, 14)
    y + high + 14
  Next
  PlaceControl(gBar, 0, h - 26, w, 22)
EndProcedure

; im Flugdisplay sind entweder die Reiter oder die Verläufe zu sehen, überall sonst alles
Procedure ShipViews()
  Protected hud = Bool(th\ship = #Ship_Hud), charts = Bool(hud = 0 Or gHudView = 1)
  gTabsHidden = Bool(hud And gHudView <> 0)
  ShowControl(gCpu\handle, charts) : ShowControl(gMem\handle, charts) : ShowControl(gNet\handle, charts)
  ShowControl(gCores, Bool(th\ship And charts)) : ShowControl(gHudSwitch, hud)
  ShowControl(gPanel, 1 - gTabsHidden)
  ShowControl(gDisk\handle, Bool(gTab = 0 And gTabsHidden = 0)) : ShowControl(gInfo, Bool(gTab = 1 And gTabsHidden = 0)) : ShowControl(gClocks\handle, Bool(gTab = 2 And gTabsHidden = 0))
EndProcedure

; was nur hier zu sehen ist oder nur in den anderen Designs
Procedure ShipShow(on)
  Protected i, timer
  If gShipShown <> on
    gShipShown = on
    ShowControl(gShipBack, #True) : If on = 0 : PlaceControl(gShipBack, 0, 0, 1, 1) : AUI::CustomRedraw(gShipBack) : EndIf      ; ganz verschwindet er in Tidy()
     ShowControl(gShipInfo, on)
    ShowControl(gFrame, 1 - on) : ShowControl(gThemeLabel, 1 - on)
    For i = 0 To 4
      ShowControl(gNow(i)\caption, 1 - on) : ShowControl(gNow(i)\value, 1 - on) : ShowControl(gNow(i)\note, 1 - on)
      If gNow(i)\bar : ShowControl(gNow(i)\bar, 1 - on) : EndIf
    Next
    If on = 0
      For i = 0 To #PartMax - 1 : ShowControl(gPart(i)\handle, 0) : Next : gPartCount = 0
      If gShipPicture : AUI::ObjectFree(gShipPicture) : gShipPicture = 0 : EndIf
      gShipKey = "" : ShipViews()
    EndIf
  EndIf
  timer = Bool(on And SteamMoves())
  If timer <> gShipTimer
    gShipTimer = timer
    If timer : AddWindowTimer(#Win, #Timer_Ship, #ShipStep) : Else : RemoveWindowTimer(#Win, #Timer_Ship) : gShipRate = 0 : EndIf
  EndIf
  For i = 0 To #Motes - 1 : AUI::ControlShow(gMote(i), Bool(timer And th\ship = #Ship_Holo)) : Next
  AUI::ControlShow(gScanLine, Bool(timer And th\ship = #Ship_Holo))
EndProcedure

; h ist hier die Höhe des ganzen Fensters
Procedure ShipLayout(w, h)
  Protected i, before = gPartCount
  ShipShow(#True) : If th\ship >= #Ship_Dive : KitStats(*gLast) : EndIf
  ClearList(gShipBox()) : gPartCount = 0 : gHudKey = ""
  PlaceControl(gShipBack, 0, 0, w, h)
  Select th\ship
    Case #Ship_Holo : HoloLayout(w, h)
    Case #Ship_Bridge : BridgeLayout(w, h)
    Case #Ship_Hud : HudLayout(w, h)
    Case #Ship_Lab, #Ship_Bunker, #Ship_Scan : BioLayout(w, h)
    Case #Ship_Dive, #Ship_Sonar, #Ship_Deep : SubLayout(w, h)
    Case #Ship_Airliner, #Ship_Transport, #Ship_Engineer : FlyLayout(w, h)
    Case #Ship_Mixer, #Ship_Modular, #Ship_Daw : AudioLayout(w, h)
    Case #Ship_Machine, #Ship_House, #Ship_Circuit, #Ship_Spec : BlueLayout(w, h)
    Case #Ship_Pencil, #Ship_Pen, #Ship_Gel, #Ship_Page : NoteLayout(w, h)
    Case #Ship_Sunny, #Ship_Dino, #Ship_Rocket : KidsLayout(w, h)
    Default : FreighterLayout(w, h)
  EndSelect
  ShipViews()
  For i = gPartCount To #PartMax - 1 : ShowControl(gPart(i)\handle, 0) : Next
  If gScanY = 0 Or gMoteX(#Motes - 1) > w
    gScanY = 60
    For i = 0 To #Motes - 1 : gMoteX(i) = (i / 2) * (w - 40) / (#Motes / 2) + Random(60) : gMoteY(i) = 70 + Random(h - 120) : AUI::ControlResize(gMote(i), gMoteX(i), gMoteY(i), 5 + i % 4, 5 + i % 4) : Next
  EndIf
  ShipBuild(w, h)
EndProcedure
