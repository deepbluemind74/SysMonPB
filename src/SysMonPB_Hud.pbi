; Das Flugdisplay unter den Spaceship-Designs: leicht gewölbte Anzeigen in der Cockpitscheibe, oben zwei große Rundinstrumente.
; Alle Maße sind die der Vorlage mit 1280 x 720 Punkten, gHx und gHy strecken sie auf das Fenster, gHs ist der kleinere
; Faktor, für Schrift und Kreise. Die Vorlage hat keinen Platz für die Verläufe und die ganze Prozesstabelle, deshalb gibt es in
; der Mitte einen Umschalter (gHudView): 0 = Instrumente wie in der Vorlage, 1 = Verläufe, 2 = Prozesstabelle.
; Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.

Enumeration
  #Hud_Cpu                                ; die beiden Rundinstrumente
  #Hud_Mem
  #Hud_Strip                              ; der Streifen darunter
  #Hud_Vehicle
  #Hud_Monitor
  #Hud_Target
  #Hud_Nav
  #Hud_Checks
  #Hud_Telemetry
  #Hud_Power
  #Hud_Network
  #Hud_Reserve
  #Hud_Process
EndEnumeration

#HudGreen = $96FF78                       ; $BBGGRR

Global gHx.f = 1, gHy.f = 1, gHs.f = 1

; ---------------------------------------------------------------- Hilfen

Procedure HudText(x.f, y.f, w.f, text.s, color.l, flags, size.f, font)
  Put(x * gHx, y * gHy, w * gHx, (size + 6) * gHs, text, color, flags, size * gHs, font)
EndProcedure

; Balken aus lauter Strichen
Procedure HudBar(x.f, y.f, w.f, h.f, percent.f, color.l)
  Protected n = Int(w / 5.2), i, cell.f
  x * gHx : y * gHy : w * gHx : h * gHy
  AUI::PaintBox(x, y, w, h, Fade(color, 110), 0, Hair())
  cell = (w - 4) / n
  For i = 0 To n - 1
    If (i + 0.5) * 100 / n > percent : Break : EndIf
    AUI::PaintBox(x + 2 + i * cell, y + 2, cell - 1.2, h - 4, color, 0, 0)
  Next
  AUI::PaintBox(x, y - 1, (w - 4) * percent / 100 + 2, h + 2, Fade(color, 34), 2, 0)
EndProcedure

; Ring von oben im Uhrzeigersinn, x, y und r schon in Einheiten des Fensters
Procedure HudRing(x.f, y.f, r.f, percent.f, color.l, width.f)
  AUI::PaintCircle(x, y, r, Fade(color, 46), width)
  AUI::PaintCircle(x, y, r + width, Fade(color, 70), Hair())
  GlowArc(x, y, r, 0, percent * 3.6, color, width)
EndProcedure

Procedure HudLine(x1.f, y.f, x2.f)
  AUI::PaintBox(x1 * gHx, Snap(y * gHy), (x2 - x1) * gHx, Hair(), Fade(th\accent, 90), 0, 0)
EndProcedure

Procedure.s HudState(state)
  ProcedureReturn Tr(StringField("NOMINAL,ELEVATED,CRITICAL", state + 1, ","))
EndProcedure

Procedure.l HudStateColor(state)
  If state = 1 : ProcedureReturn RGB(255, 196, 70) : ElseIf state = 2 : ProcedureReturn th\red : EndIf
  ProcedureReturn #HudGreen
EndProcedure

Procedure.f HudDisk(total.q, free.q)
  If total <= 0 : ProcedureReturn 0 : EndIf
  ProcedureReturn (total - free) * 100.0 / total
EndProcedure

Procedure.l HudDiskColor(percent.f)
  If percent >= 98 : ProcedureReturn th\red : ElseIf percent >= 90 : ProcedureReturn RGB(255, 196, 70) : EndIf
  ProcedureReturn th\accent
EndProcedure

; das Laufwerk mit Windows, in Prozent belegt
Procedure.f HudSystemDrive()
  Protected name.s = Left(GetEnvironmentVariable("SystemDrive"), 2)
  ForEach *gLast\drives()
    If Left(*gLast\drives()\name, 2) = name : ProcedureReturn HudDisk(*gLast\drives()\total, *gLast\drives()\free) : EndIf
  Next
  ProcedureReturn 0
EndProcedure

; ---------------------------------------------------------------- Anzeigen

; Rundinstrument: Skala und Zahlen daran stehen im Hintergrund. Mitte = Mitte des Controls
Procedure HudGauge(arg, w.f, h.f)
  Protected x.f = w / 2, y.f = h / 2, r.f = h / 2 - 10 * gHs, v.f = gDialAt(arg), a.f = Radian(v * 2.7 - 135), color.l = LoadColor(v, th\accent), big.s, small.s
  GlowArc(x, y, r, -135, 2.7 * v, color, 4.5 * gHs)
  AUI::PaintLine(x + Sin(a) * r * 0.62, y - Cos(a) * r * 0.62, x + Sin(a) * r * 0.97, y - Cos(a) * r * 0.97, Fade(color, 70), 6 * gHs)
  AUI::PaintLine(x + Sin(a) * r * 0.62, y - Cos(a) * r * 0.62, x + Sin(a) * r * 0.97, y - Cos(a) * r * 0.97, RGB(220, 255, 255), 2 * gHs)
  If arg = 0
    big = Num(gDialWant(0), 1) : small = Tr("CLOCK") + " " : If *gLast : small + Num(*gLast\cpumhz / 1000, 2) + " GHz" : EndIf
  ElseIf *gLast
    big = Num((*gLast\memtotal - *gLast\memavail) / #GB, 1) : small = Tr("FREE ") + GB(*gLast\memavail)
  EndIf
  Put(0, y - r * 0.32, w, r * 0.52, big, color, AUI::#Text_Center, r * 0.44, gFontUi)
  Put(0, y + r * 0.17, w, r * 0.24, small, th\text, AUI::#Text_Center, r * 0.145, gFontUi)
EndProcedure

Procedure HudVehicle()
  Protected i, name.s, value.s, state, color.l
  For i = 0 To 3 : If ShipState(i) > state : state = ShipState(i) : EndIf : Next
  For i = 0 To 5
    name = Tr(StringField("COMPUTER,SYSTEM,CORES,UPTIME,PROCESSES,CHECK", i + 1, ",")) : color = th\text
    Select i
      Case 0 : value = *gLast\computer
      Case 1 : value = *gLast\os
      Case 2 : value = Str(*gLast\physcores) + "C / " + Str(*gLast\cores) + "T"
      Case 3 : value = Uptime(*gLast\uptime)
      Case 4 : value = Str(*gLast\processes)
      Default : value = HudState(state) : color = HudStateColor(state)
    EndSelect
    HudText(248, 44 + i * 21, 70, name, th\dim, 0, 10, gFontUi)
    HudText(308, 44 + i * 21, 78, value, color, AUI::#Text_Right, 10, gFontUi)
  Next
  HudText(22, 178, 300, "SYS-STAT-04   |   " + Tr("UPDATED ") + *gLast\clock, th\dim, 0, 9.5, gFontUi)
EndProcedure

Procedure HudMonitor()
  Protected i, v.f, color.l
  For i = 0 To 5
    Select i
      Case 0 : v = gDialWant(0)
      Case 1 : v = gDialWant(1)
      Case 2 : v = 0 : If *gLast\commitlimit > 0 : v = *gLast\commit * 100.0 / *gLast\commitlimit : EndIf
      Case 3 : v = HudSystemDrive()
      Case 4 : v = gDialWant(2)
      Default : v = gDialWant(3)
    EndSelect
    color = LoadColor(v, th\accent) : If i = 3 : color = HudDiskColor(v) : EndIf
    HudText(18, 34 + i * 20, 86, Tr(StringField("PROCESSOR,MEMORY,COMMITTED,DRIVES,RECEIVE,SEND", i + 1, ",")), th\text, 0, 10, gFontUi)
    HudBar(105, 36 + i * 20, 118, 11, v, color)
    HudText(220, 34 + i * 20, 40, Str(Round(v, #PB_Round_Nearest)) + "%", color, AUI::#Text_Right, 10.5, gFontUi)
  Next
EndProcedure

; der gewählte Prozess, sonst der mit der größten Last
Procedure HudTarget()
  Protected i, pid = -1, most.d = -1, name.s = gSelName, share.f, ram.d, x.f, y.f
  ForEach *gLast\procs()                  ; nicht aus der Tabelle, dort kann die Suche ihn ausblenden
    With *gLast\procs()
      If (gSelPid >= 0 And \pid = gSelPid) Or (gSelPid < 0 And \pid > 4 And \cpu > most)
        pid = \pid : name = \name : most = \cpu : share = \cpu : ram = \priv / #MB
        If gSelPid >= 0 : Break : EndIf
      EndIf
    EndWith
  Next
  HudText(22, 162, 210, Tr("TARGET") + ":  " + name, th\text, 0, 11, gFontSemi)
  If pid >= 0
    HudText(22, 179, 110, "PID:  " + Str(pid), th\text, 0, 10.5, gFontUi)
    HudText(22, 195, 110, "CPU:  " + Num(share, 1) + " %", th\text, 0, 10.5, gFontUi)
    HudText(22, 211, 110, "RAM:  " + Num(ram, 0) + " MB", th\text, 0, 10.5, gFontUi)
  EndIf
  ; Anteil an der ganzen Last des Rechners
  If gDialWant(0) > 0 : share = share * 100 / gDialWant(0) : EndIf : If share > 100 : share = 100 : EndIf
  HudText(0, 230, 248, Tr("LOAD SHARE"), th\text, AUI::#Text_Center, 9.5, gFontUi)
  For i = 0 To 40
    x = (24 + i * 5) * gHx : AUI::PaintLine(x, (254 - 3 * Every(i, 5)) * gHy, x, 258 * gHy, Fade(th\accent, 190), 1)
  Next
  HudLine(24, 258, 224)
  x = (24 + share * 2) * gHx : y = 260 * gHy
  AUI::PathMove(x, y) : AUI::PathLine(x + 5 * gHs, y + 8 * gHs) : AUI::PathLine(x - 5 * gHs, y + 8 * gHs) : AUI::PathClose() : AUI::PathFill(th\accent)
  HudText(22, 266, 70, Tr("LOW"), th\text, 0, 9.5, gFontUi) : HudText(154, 266, 70, Tr("HIGH"), th\text, AUI::#Text_Right, 9.5, gFontUi)
EndProcedure

Procedure HudNav()
  Protected i, hot, most.f = -1
  For i = 1 To ArraySize(gCoreWant()) : If gCoreWant(i) > most : most = gCoreWant(i) : hot = i : EndIf : Next
  For i = 0 To 3
    HudText(164, 40 + i * 32, 58, Tr(StringField("CORES,HOTTEST,LOAD,CLOCK", i + 1, ",")), th\dim, 0, 9.5, gFontUi)
  Next
  HudText(164, 53, 58, Str(*gLast\physcores) + " / " + Str(*gLast\cores), th\text, 0, 12, gFontUi)
  HudText(164, 85, 58, "C" + Str(hot - 1), th\text, 0, 12, gFontUi)
  HudText(164, 117, 58, Num(most, 0) + " %", LoadColor(most, th\text), 0, 12, gFontUi)
  HudText(164, 149, 58, Num(*gLast\cpumhz / 1000, 2) + " GHz", th\text, 0, 12, gFontUi)
EndProcedure

Procedure HudChecks()
  Protected i, k, state, worst, x.f, y.f, r.f = 6 * gHs
  For i = 0 To 3
    state = ShipState(Val(StringField("0,3,1,2", i + 1, ","))) : If state > worst : worst = state : EndIf
    x = 25 * gHx : y = (52 + i * 30) * gHy
    AUI::PaintCircle(x, y, r, th\accent, 1.2) : AUI::PaintCircle(x, y, r * 0.35, HudStateColor(state), 0)
    For k = 0 To 3 : AUI::PaintLine(x + Sin(Radian(k * 90)) * r * 0.8, y + Cos(Radian(k * 90)) * r * 0.8, x + Sin(Radian(k * 90)) * r * 1.6, y + Cos(Radian(k * 90)) * r * 1.6, th\accent, 1.4) : Next
    HudText(42, 44 + i * 30, 100, Tr(StringField("PROCESSOR,MEMORY,DRIVES,NETWORK", i + 1, ",")), th\text, 0, 10.5, gFontUi)
    HudText(134, 44 + i * 30, 76, HudState(state), HudStateColor(state), AUI::#Text_Right, 10, gFontUi)
  Next
  HudLine(12, 159, 211)
  HudText(16, 164, 200, "CHK-04   |   " + Tr("SYSTEM") + ": " + HudState(worst), th\dim, 0, 9.5, gFontUi)
EndProcedure

Procedure HudPower()
  Protected i, x.f, y.f = 84 * gHy, r.f = 40 * gHs, v.f, color.l, total.q, free.q
  ForEach *gLast\drives()
    If *gLast\drives()\total <= 0 : Continue : EndIf
    total + *gLast\drives()\total : free + *gLast\drives()\free
    If i < 3
      v = HudDisk(*gLast\drives()\total, *gLast\drives()\free) : color = HudDiskColor(v)
      x = (64 + i * 98) * gHx
      HudRing(x, y, r, v, color, 5 * gHs)
      Put(x - r, y - r * 0.62, 2 * r, r * 0.4, Left(*gLast\drives()\name, 2), th\text, AUI::#Text_Center, 10.5 * gHs, gFontUi)
      Put(x - r, y - r * 0.28, 2 * r, r * 0.58, Str(Round(v, #PB_Round_Nearest)) + "%", color, AUI::#Text_Center, 18 * gHs, gFontUi)
      Put(x - r, y + r * 0.34, 2 * r, r * 0.36, Num(*gLast\drives()\free / #GB, 0) + " GB", th\dim, AUI::#Text_Center, 9 * gHs, gFontUi)
    EndIf
    i + 1
  Next
  While i < 3                             ; weniger als drei Laufwerke
    x = (64 + i * 98) * gHx : HudRing(x, y, r, 0, th\border, 5 * gHs) : Put(x - r, y - 8, 2 * r, 16, "--", th\dim, AUI::#Text_Center, 14 * gHs, gFontUi) : i + 1
  Wend
  HudLine(14, 136, 306)
  v = HudDisk(total, free)
  HudText(20, 143, 110, Tr("TOTAL USED"), th\text, 0, 10.5, gFontUi) : HudBar(122, 145, 118, 12, v, th\accent) : HudText(244, 141, 62, Num(v, 1) + "%", th\text, AUI::#Text_Right, 14, gFontUi)
EndProcedure

Procedure HudNetwork()
  Protected i, k, x.f, y.f, r.f = 36 * gHs, cx.f = 66 * gHx, cy.f = 76 * gHy, v.f, most.d, d.d, text.s, name.s, Dim px.f(6), Dim py.f(6)
  For i = 0 To 6
    px(i) = cx + Sin(Radian(i * 51.4 + 8)) * (42 + 5 * Rest(i, 2)) * gHs : py(i) = cy - Cos(Radian(i * 51.4 + 8)) * (40 - 4 * Rest(i, 2)) * gHs
  Next
  For i = 0 To 6                          ; ein Netz, das heller wird, je mehr übertragen wird
    k = (i + 1) % 7 : AUI::PaintLine(px(i), py(i), px(k), py(k), Fade(th\accent, 90), 1)
    k = (i + 3) % 7 : AUI::PaintLine(px(i), py(i), px(k), py(k), Fade(th\accent, 46), 1)
    AUI::PaintLine(cx, cy, px(i), py(i), Fade(th\accent, 80 + 1.6 * gDialWant(2 + Rest(i, 2))), 1.2)
  Next
  For i = 0 To 6 : AUI::PaintCircle(px(i), py(i), 4.5 * gHs, Fade(th\accent, 60), 0) : AUI::PaintCircle(px(i), py(i), 2.6 * gHs, RGB(210, 252, 255), 0) : Next
  AUI::PaintCircle(cx, cy, 9 * gHs, Fade(th\accent, 60), 0) : AUI::PaintCircle(cx, cy, 6 * gHs, th\accent, 1.5) : AUI::PaintCircle(cx, cy, 3 * gHs, RGB(230, 255, 255), 0)
  For k = 0 To mNet\count - 1
    For i = 0 To 1 : d = mNet\s(i)\v(k) : If IsNaN(d) = 0 And d > most : most = d : EndIf : Next
  Next
  For i = 0 To 2
    x = (172 + i * 82) * gHx : y = cy
    Select i
      Case 0 : name = "UPLINK" : v = gDialWant(3) : text = Rate(*gLast\netout)
      Case 1 : name = "DOWNLINK" : v = gDialWant(2) : text = Rate(*gLast\netin)
      Default : name = Tr("PEAK") : v = NetScale(most * 1024) : text = Rate(most * 1024)
    EndSelect
    HudRing(x, y, r, v, th\accent, 3.5 * gHs)
    Put(x - r, y - r * 0.62, 2 * r, r * 0.42, name, th\text, AUI::#Text_Center, 8.5 * gHs, gFontUi)
    Put(x - r, y - r * 0.18, 2 * r, r * 0.46, StringField(text, 1, " "), th\accent, AUI::#Text_Center, 14 * gHs, gFontUi)
    Put(x - r, y + r * 0.26, 2 * r, r * 0.4, StringField(text, 2, " "), th\dim, AUI::#Text_Center, 8.5 * gHs, gFontUi)
  Next
  HudLine(12, 139, 372)
  HudText(18, 146, 350, "NET-07   |   " + Tr("MAX. LAST MINUTE ") + Rate(most * 1024), th\dim, 0, 9.5, gFontUi)
EndProcedure

Procedure HudReserve()
  Protected i, v.f, color.l
  For i = 0 To 2
    Select i
      Case 0 : v = 100 - gDialWant(1)
      Case 1 : v = 100 - HudSystemDrive()
      Default : v = 100 - gDialWant(0)
    EndSelect
    color = LoadColor(100 - v, th\accent) : If i = 1 : color = HudDiskColor(100 - v) : EndIf
    HudText(16, 42 + i * 31, 52, StringField("RAM," + Left(GetEnvironmentVariable("SystemDrive"), 2) + ",CPU", i + 1, ","), th\text, 0, 10.5, gFontUi)
    HudBar(62, 43 + i * 31, 96, 13, v, color)
    HudText(158, 42 + i * 31, 50, Num(v, 1) + "%", color, AUI::#Text_Right, 11, gFontUi)
  Next
  HudLine(12, 139, 210)
  HudText(16, 146, 200, "RES-02   |   " + Tr("UPDATED ") + *gLast\clock, th\dim, 0, 9.5, gFontUi)
EndProcedure

; unter der Liste steht die ganze Last. Ist die Tabelle in der Mitte, stehen hier die größten Verbraucher
Procedure HudProcess()
  Protected i, k, Dim name.s(6), Dim load.d(6)
  If gHudView = 2
    ForEach *gLast\procs()                ; die sieben größten, einsortiert
      If *gLast\procs()\pid = 0 Or *gLast\procs()\cpu <= load(6) : Continue : EndIf
      i = 6
      While i > 0 And *gLast\procs()\cpu > load(i - 1) : load(i) = load(i - 1) : name(i) = name(i - 1) : i - 1 : Wend
      load(i) = *gLast\procs()\cpu : name(i) = *gLast\procs()\name
    Next
    For k = 0 To 6
      If load(k) > 0 : HudText(16, 32 + k * 17.5, 170, name(k), th\text, 0, 10, gFontUi) : HudText(180, 32 + k * 17.5, 64, Num(load(k), 1), th\text, AUI::#Text_Right, 10, gFontUi) : EndIf
    Next
  EndIf
  HudText(16, 163, 230, "PROC-09   |   " + Tr("TOTAL CPU ") + Num(gDialWant(0), 1) + " %", th\dim, 0, 9.5, gFontUi)
EndProcedure

Procedure HudPart(arg, w.f, h.f)
  If *gLast = 0 : ProcedureReturn : EndIf
  Select arg
    Case #Hud_Cpu, #Hud_Mem : HudGauge(arg, w, h)
    Case #Hud_Strip
      HudText(16, 3, 130, Tr("COMMITTED") + "  " + GB(*gLast\commit), th\text, 0, 10, gFontUi)
      If *gLast\commitlimit > 0 : HudBar(146, 5, 90, 11, *gLast\commit * 100.0 / *gLast\commitlimit, th\accent) : EndIf
    Case #Hud_Vehicle : HudVehicle()
    Case #Hud_Monitor : HudMonitor()
    Case #Hud_Target : HudTarget()
    Case #Hud_Nav : HudNav()
    Case #Hud_Checks : HudChecks()
    Case #Hud_Power : HudPower()
    Case #Hud_Network : HudNetwork()
    Case #Hud_Reserve : HudReserve()
    Case #Hud_Process : HudProcess()
  EndSelect
EndProcedure

; ---------------------------------------------------------------- Umschalter in der Mitte

Procedure HudShow(view)
  gHudView = view
  AUI::ControlSetText(gHudSwitch, Tr("Centre of the display: ") + Tr(StringField("INSTRUMENTS,HISTORY,PROCESS TABLE", view + 1, ",")))
  ShipLayout(WinW(), WinH())
  AUI::CustomRedraw(gHudSwitch) : AUI::CustomRedraw(gTable) : AUI::CustomRedraw(gPanel)
EndProcedure

Procedure.l HudSwitchProc(control.i, info.i, event.l, value.l, x.f, y.f)
  Protected i, w.f, color.l
  Select event
    Case AUI::#Custom_Paint
      w = x / 3
      For i = 0 To 2
        color = th\dim
        If i = gHudView : AUI::PaintBox(i * w + 1, 1, w - 2, y - 2, Fade(th\accent, 60), 0, 0) : AUI::PaintBox(i * w + 1, y - 3, w - 2, 2, th\accent, 0, 0) : color = th\text : EndIf
        AUI::PaintBox(i * w + 1, 0.5, w - 2, y - 1, th\border, 0, Hair())
        Put(i * w + 3, 0, w - 6, y - 1, Tr(StringField("INSTRUMENTS,HISTORY,PROCESS TABLE", i + 1, ",")), color, AUI::#Text_Center, 8.6 * gHs, gFontUi)
      Next
      AUI::PaintFocus()
    Case AUI::#Custom_MouseMove : AUI::CustomSetCursor(control, AUI::#Cursor_Hand)
    Case AUI::#Custom_MouseDown
      gClickUsed = 1 : i = Int(x * 3 / AUI::CustomWidth(control)) : If i < 0 : i = 0 : ElseIf i > 2 : i = 2 : EndIf
      HudShow(i) : ProcedureReturn 1
    Case AUI::#Custom_KeyDown
      Select value
        Case #VK_LEFT : HudShow((gHudView + 2) % 3) : ProcedureReturn 1
        Case #VK_RIGHT : HudShow((gHudView + 1) % 3) : ProcedureReturn 1
      EndSelect
  EndSelect
  ProcedureReturn 0
EndProcedure

; ---------------------------------------------------------------- Hintergrund

; eine Anzeige zwischen vier Ecken (links oben, rechts oben, rechts unten, links unten), dadurch steht sie leicht schräg im Raum
Procedure HudFrame(x1.d, y1.d, x2.d, y2.d, x3.d, y3.d, x4.d, y4.d, title.s)
  Protected i, k, pass, a.d, b.d, l.d, c.d = 11, Dim x.d(5), Dim y.d(5)
  x(1) = x1 * gHx : x(2) = x2 * gHx : x(3) = x3 * gHx : x(4) = x4 * gHx : y(1) = y1 * gHy : y(2) = y2 * gHy : y(3) = y3 * gHy : y(4) = y4 * gHy
  x(0) = x(4) : y(0) = y(4) : x(5) = x(1) : y(5) = y(1)
  For pass = 0 To 7
    For i = 1 To 4                        ; jede Ecke ist abgeschnitten
      a = x(i - 1) - x(i) : b = y(i - 1) - y(i) : l = Sqr(a * a + b * b)
      If i = 1 : MovePathCursor(x(i) + a * c / l, y(i) + b * c / l) : Else : AddPathLine(x(i) + a * c / l, y(i) + b * c / l) : EndIf
      a = x(i + 1) - x(i) : b = y(i + 1) - y(i) : l = Sqr(a * a + b * b)
      AddPathLine(x(i) + a * c / l, y(i) + b * c / l)
    Next
    ClosePath()
    Select pass
      Case 0 To 4 : VectorSourceColor(RGBA(63, 224, 232, 9)) : StrokePath((6 - pass) * 3)
      Case 5 : VectorSourceColor(RGBA(4, 17, 22, 222)) : FillPath()
      Case 6
        VectorSourceLinearGradient(0, y(1) - 20, 0, y(3) + 20)
        VectorSourceGradientColor(RGBA(63, 224, 232, 26), 0) : VectorSourceGradientColor(RGBA(63, 224, 232, 4), 0.4) : VectorSourceGradientColor(RGBA(63, 224, 232, 12), 1) : FillPath()
      Default : VectorSourceColor(RGBA(96, 226, 232, 215)) : StrokePath(1.3)
    EndSelect
  Next
  For i = 1 To 3 Step 2                   ; zwei Ecken leuchten
    a = x(i - 1) - x(i) : b = y(i - 1) - y(i) : l = Sqr(a * a + b * b) : MovePathCursor(x(i) + a * 34 / l, y(i) + b * 34 / l) : AddPathLine(x(i) + a * c / l, y(i) + b * c / l)
    a = x(i + 1) - x(i) : b = y(i + 1) - y(i) : l = Sqr(a * a + b * b) : AddPathLine(x(i) + a * c / l, y(i) + b * c / l) : AddPathLine(x(i) + a * 34 / l, y(i) + b * 34 / l)
    VectorSourceColor(RGBA(190, 250, 255, 255)) : StrokePath(2.2)
  Next
  If title                                ; der Titel folgt der Neigung der Oberkante
    a = Degree(ATan2(x(2) - x(1), y(2) - y(1)))
    SaveVectorState() : RotateCoordinates(x(1) + 20 * gHx, y(1) + 20 * gHy, a)
    ShipText(x(1) + 20 * gHx, y(1) + 9 * gHy, x(2) - x(1) - 40 * gHx, title, 13.5 * gHs, 1, RGBA(214, 250, 252, 255), 0)
    ShipFill(x(1) + 14 * gHx, y(1) + 28 * gHy, x(2) - x(1) - 30 * gHx, 1, RGBA(63, 224, 232, 80))
    ShipFill(x(2) - 62 * gHx, y(1) + 15 * gHy, 34 * gHx, 1, RGBA(63, 224, 232, 120))
    RestoreVectorState()
  EndIf
EndProcedure

; Skala eines Rundinstruments; labels = Zahlen von links unten bis rechts unten
Procedure HudScale(x.d, y.d, r.d, title.s, unit.s, labels.s)
  Protected i, a.d, n = CountString(labels, ","), l.d
  x * gHx : y * gHy : r * gHs
  AddPathCircle(x, y, r * 1.12) : VectorSourceCircularGradient(x, y, r * 1.12) : VectorSourceGradientColor(RGBA(8, 40, 50, 210), 0) : VectorSourceGradientColor(RGBA(3, 14, 20, 180), 0.8) : VectorSourceGradientColor(RGBA(3, 14, 20, 0), 1) : FillPath()
  For i = 1 To 5 : AddPathCircle(x, y, r, 135, 405) : VectorSourceColor(RGBA(63, 224, 232, 12)) : StrokePath(i * 4) : Next
  AddPathCircle(x, y, r, 135, 405) : VectorSourceColor(RGBA(63, 224, 232, 90)) : StrokePath(4.5 * gHs)
  AddPathCircle(x, y, r * 1.07, 128, 412) : VectorSourceColor(RGBA(120, 236, 240, 200)) : StrokePath(1)
  AddPathCircle(x, y, r * 0.7) : VectorSourceColor(RGBA(63, 224, 232, 60)) : StrokePath(1)
  For i = 0 To 100
    a = Radian(i * 2.7 - 135) : l = 0.93 - 0.04 * Every(i, 5) - 0.04 * Every(i, 10)
    MovePathCursor(x + Sin(a) * r * l, y - Cos(a) * r * l) : AddPathLine(x + Sin(a) * r * 0.955, y - Cos(a) * r * 0.955)
  Next
  VectorSourceColor(RGBA(120, 236, 240, 170)) : StrokePath(0.9)
  For i = 0 To n
    a = Radian(i * 270 / n - 135) : l = r * 1.2
    ShipText(x + Sin(a) * l - 25 * gHs + Sin(a) * 6 * gHs, y - Cos(a) * l - 8 * gHs, 50 * gHs, StringField(labels, i + 1, ","), 11 * gHs, 0, RGBA(200, 244, 246, 255), 1)
  Next
  If n % 2 = 0 : y - 15 * gHs : EndIf     ; oben steht eine Zahl, der Titel muss höher
  ShipText(x - r, y - r * 1.12 - 36 * gHs, 2 * r, title, 15 * gHs, 1, RGBA(200, 250, 252, 255), 1) : ShipText(x - r, y - r * 1.12 - 19 * gHs, 2 * r, unit, 11 * gHs, 0, RGBA(170, 226, 230, 255), 1)
  If n % 2 = 0 : y + 15 * gHs : EndIf
  MovePathCursor(x, y + r * 0.92) : AddPathLine(x + 7 * gHs, y + r * 1.05) : AddPathLine(x - 7 * gHs, y + r * 1.05) : ClosePath() : VectorSourceColor(RGBA(100, 236, 242, 255)) : FillPath()
EndProcedure

; das kleine Schiff im Zielfeld, von oben
Procedure HudJet(x.d, y.d, s.d)
  Protected side
  For side = -1 To 1 Step 2
    MovePathCursor(x, y - 30 * s) : AddPathCurve(x + side * 8 * s, y - 16 * s, x + side * 8 * s, y, x + side * 8 * s, y + 10 * s) : AddPathLine(x + side * 22 * s, y + 24 * s) : AddPathLine(x + side * 20 * s, y + 29 * s)
    AddPathLine(x + side * 9 * s, y + 21 * s) : AddPathLine(x + side * 6 * s, y + 28 * s) : AddPathLine(x, y + 22 * s) : ClosePath()
    VectorSourceColor(RGBA(20, 90, 100, 180)) : FillPath(#PB_Path_Preserve) : VectorSourceColor(RGBA(120, 240, 246, 255)) : StrokePath(1.1)
    MovePathCursor(x + side * 3 * s, y - 14 * s) : AddPathLine(x + side * 4 * s, y + 18 * s) : MovePathCursor(x + side * 8 * s, y + 10 * s) : AddPathLine(x + side * 16 * s, y + 24 * s) : VectorSourceColor(RGBA(120, 240, 246, 130)) : StrokePath(0.8)
  Next
  AddPathEllipse(x, y - 10 * s, 2.6 * s, 6 * s) : VectorSourceColor(RGBA(190, 250, 255, 200)) : FillPath()
EndProcedure

Procedure HudBack(w.d, h.d)
  Protected i, k, a.d, r.d, l.d, x.d, y.d, top.s, total.d, labels.s
  RandomSeed(17)
  AddPathBox(0, 0, w, h) : VectorSourceLinearGradient(0, -1, 0, h + 1)
  VectorSourceGradientColor(RGBA(3, 9, 14, 255), 0) : VectorSourceGradientColor(RGBA(4, 13, 19, 255), 0.6) : VectorSourceGradientColor(RGBA(2, 6, 9, 255), 1) : FillPath()
  For i = 1 To 230 : AddPathCircle(Random(w), Random(h * 0.75), 0.4 + Random(9) / 9) : VectorSourceColor(RGBA(120, 220, 240, 40 + Random(150))) : FillPath() : Next
  For i = 0 To 1                          ; blauer Schein links und rechts
    AddPathBox(0, 0, w, h) : VectorSourceCircularGradient(w * (0.22 + i * 0.56), h * 0.6, w * 0.28)
    VectorSourceGradientColor(RGBA(20, 110, 150, 54), 0) : VectorSourceGradientColor(RGBA(10, 60, 90, 20), 0.5) : VectorSourceGradientColor(RGBA(0, 30, 50, 0), 1) : FillPath()
  Next
  For i = 1 To 260                        ; Spiegelungen an den Seiten der Kanzel
    k = 1 : If i & 1 : k = -1 : EndIf
    a = Radian(Random(90) - 30) : r = w * (0.26 + Random(1000) / 3400) : l = w * (0.03 + Random(100) / 700)
    MovePathCursor(w / 2 + k * Cos(a) * r, h * 0.52 + Sin(a) * r * 0.7) : AddPathLine(w / 2 + k * Cos(a) * (r + l), h * 0.52 + Sin(a) * (r + l) * 0.7)
    VectorSourceColor(RGBA(130, 190, 205, 8 + Random(30))) : StrokePath(0.6 + Random(40) / 10)
  Next
  For i = 0 To 2                          ; der Rahmen der Scheibe
    MovePathCursor(-10, h * (0.1 + i * 0.012)) : AddPathCurve(w * 0.2, -h * 0.06 + i * 7, w * 0.8, -h * 0.06 + i * 7, w + 10, h * (0.1 + i * 0.012)) : VectorSourceColor(RGBA(90, 150, 165, 46 - i * 12)) : StrokePath(7 - i * 2)
    MovePathCursor(w * 0.1, h + 10) : AddPathCurve(w * 0.3, h * 0.955 - i * 6, w * 0.7, h * 0.955 - i * 6, w * 0.9, h + 10) : VectorSourceColor(RGBA(90, 150, 165, 40 - i * 10)) : StrokePath(5 - i)
  Next

  HudFrame(26, 14, 424, 34, 424, 217, 26, 214, Tr("SYSTEM STATUS"))
  ModelBuild(2) : ModelTurn(206, 20) : ModelDraw(150 * gHx, 122 * gHy, 96 * gHs)
  HudFrame(27, 225, 293, 228, 293, 386, 27, 390, Tr("SYSTEMS MONITOR"))
  HudFrame(1003, 28, 1251, 14, 1251, 313, 1003, 311, Tr("TARGET PROCESS"))
  x = 1023 * gHx : y = 56 * gHy           ; das Zielfeld
  AddPathBox(x, y, 208 * gHx, 128 * gHy) : VectorSourceColor(RGBA(2, 10, 14, 200)) : FillPath(#PB_Path_Preserve) : VectorSourceColor(RGBA(63, 224, 232, 130)) : StrokePath(1)
  For i = 1 To 12 : ShipFill(x + i * 16 * gHx, y, 1, 128 * gHy, RGBA(63, 224, 232, 16)) : If i < 8 : ShipFill(x, y + i * 16 * gHy, 208 * gHx, 1, RGBA(63, 224, 232, 16)) : EndIf : Next
  x = 1127 * gHx : y = 120 * gHy : HudJet(x, y, 1.25 * gHs)
  For i = -1 To 1 Step 2 : For k = -1 To 1 Step 2
    MovePathCursor(x + i * 54 * gHs, y + k * 34 * gHs) : AddPathLine(x + i * 54 * gHs, y + k * 48 * gHs) : AddPathLine(x + i * 38 * gHs, y + k * 48 * gHs)
  Next
    MovePathCursor(x + i * 54 * gHs, y) : AddPathLine(x + i * 34 * gHs, y)
  Next
  VectorSourceColor(RGBA(150, 246, 250, 255)) : StrokePath(2)

  If *gLast : total = *gLast\memtotal / #GB : EndIf
  For i = 0 To 4 : labels + Str(Round(total * i / 4, #PB_Round_Nearest)) : If i < 4 : labels + "," : EndIf : Next
  HudScale(605, 163, 94, Tr("CPU LOAD"), "%", "0,20,40,60,80,100")
  HudScale(870, 163, 76, Tr("MEMORY"), "GB", labels)
  x = 482 * gHx : y = 270 * gHy : l = 253 * gHx : r = 21 * gHy
  MovePathCursor(x, y + r / 2) : AddPathLine(x + r * 0.6, y) : AddPathLine(x + l - r * 0.6, y) : AddPathLine(x + l, y + r / 2) : AddPathLine(x + l - r * 0.6, y + r) : AddPathLine(x + r * 0.6, y + r) : ClosePath()
  VectorSourceColor(RGBA(4, 17, 22, 220)) : FillPath(#PB_Path_Preserve) : VectorSourceColor(RGBA(96, 226, 232, 200)) : StrokePath(1.1)

  Select gHudView
    Case 0
      HudFrame(298, 299, 523, 299, 523, 476, 298, 476, Tr("CORE RADAR")) : HudFrame(528, 301, 751, 301, 751, 487, 528, 487, Tr("SYSTEM CHECKS")) : HudFrame(757, 300, 999, 299, 999, 489, 757, 488, "")
    Case 1
      HudFrame(298, 299, 523, 299, 523, 487, 298, 487, "") : HudFrame(528, 301, 751, 301, 751, 487, 528, 487, "") : HudFrame(757, 300, 999, 299, 999, 489, 757, 488, "")
    Default
      HudFrame(362, 299, 979, 299, 979, 671, 362, 671, "")
  EndSelect
  HudFrame(27, 493, 351, 487, 351, 663, 27, 675, Tr("STORAGE DISTRIBUTION"))
  If gHudView < 2
    HudFrame(362, 497, 746, 497, 746, 668, 362, 668, Tr("NETWORK STATUS")) : HudFrame(757, 500, 979, 500, 979, 671, 757, 671, Tr("RESOURCE RESERVES"))
  EndIf
  top = Tr("PROCESS LIST") : If gHudView = 2 : top = Tr("TOP PROCESSES") : EndIf
  HudFrame(991, 491, 1251, 494, 1251, 682, 991, 674, top)
EndProcedure

; ---------------------------------------------------------------- Anordnung

Procedure HudPlace(arg, live, x, y, w, h)
  ShipPart(#Part_Hud, arg, live, x * gHx, y * gHy, w * gHx, h * gHy)
EndProcedure

; w, h = das ganze Fenster
Procedure HudLayout(w, h)
  Protected high, total, x, y, cw
  gHx = w / 1280.0 : gHy = h / 720.0 : gHs = gHy : If gHx < gHy : gHs = gHx : EndIf
  If *gLast : total = *gLast\memtotal / #GB : EndIf
  gHudKey = Str(gHudView) + "|" + Str(total)
  HudPlace(#Hud_Vehicle, #Live_Data, 26, 14, 398, 203) : HudPlace(#Hud_Monitor, #Live_Data, 27, 225, 266, 163) : HudPlace(#Hud_Target, #Live_Data, 1003, 28, 248, 283)
  high = 208 * gHs : ShipPart(#Part_Hud, #Hud_Cpu, #Live_Dial, 605 * gHx - high / 2, 163 * gHy - high / 2, high, high)
  high = 172 * gHs : ShipPart(#Part_Hud, #Hud_Mem, #Live_Dial, 870 * gHx - high / 2, 163 * gHy - high / 2, high, high)
  HudPlace(#Hud_Strip, #Live_Data, 482, 270, 253, 21)
  HudPlace(#Hud_Power, #Live_Data, 27, 490, 324, 180) : HudPlace(#Hud_Process, #Live_Data, 991, 493, 260, 186)
  PlaceControl(gHudSwitch, 742 * gHx, 268 * gHy, 256 * gHx, 23 * gHy)
  PlaceControl(gTheme, 30 * gHx, 400 * gHy, 256 * gHx, 26)
  PlaceControl(gStatus, 32 * gHx, 436 * gHy, 256 * gHx, 34)
  PlaceControl(gBar, 0, h - 24, w, 22)
  PlaceControl(gPanel, 0, 0, 0, 0)
  Select gHudView
    Case 0
      high = 138 * gHs
      ShipPart(#Part_Radar, 0, #Live_Move, 381 * gHx - high / 2, 402 * gHy - high / 2, high, high)
      HudPlace(#Hud_Nav, #Live_Data, 298, 299, 225, 177) : HudPlace(#Hud_Checks, #Live_Data, 528, 301, 223, 186)
      ShipTabs(764 * gHx, 307 * gHy, 228 * gHx, 175 * gHy)
    Case 1
      y = 304 * gHy : high = 178 * gHy : cw = 40
      ShipChart(0, @gCpu, 303 * gHx, y, 215 * gHx, high - cw, 1) : PlaceControl(gCores, 306 * gHx, y + high - cw, 209 * gHx, cw - 2)
      ShipChart(1, @gMem, 533 * gHx, y, 213 * gHx, high, 1) : ShipChart(2, @gNet, 762 * gHx, y, 232 * gHx, high, 1)
  EndSelect
  If gHudView < 2
    HudPlace(#Hud_Network, #Live_Data, 362, 497, 384, 171) : HudPlace(#Hud_Reserve, #Live_Data, 757, 500, 222, 171)
    x = 1001 * gHx : cw = 240 * gHx
    PlaceControl(gTable, x, 524 * gHy, cw, 130 * gHy)
    PlaceControl(gFindLabel, 0, 0, 0, 0) : PlaceControl(gFind, x + cw * 0.5, 496 * gHy, cw * 0.5, 22)
    PlaceControl(gKill, 1128 * gHx, 210 * gHy, 114 * gHx, 24)
    PlaceControl(gPick, 364 * gHx, 676 * gHy, 612 * gHx, 16)
  Else
    ShipTable(374 * gHx, 310 * gHy, 593 * gHx, 350 * gHy)
  EndIf
EndProcedure
