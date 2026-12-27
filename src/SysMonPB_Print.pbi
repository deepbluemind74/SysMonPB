; Bilder der Bereiche und Drucken. Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.
;
; Eine View zeichnet sich mit WM_PRINTCLIENT in jedes Bild, auch wenn ihr Fenster unsichtbar ist. Für die
; Zwischenablage und Dateien ist das die View des Programms, zum Drucken eine eigene, vierfach vergrößerte.

UsePNGImageEncoder()
UseJPEGImageEncoder()

#PrintWidth = 440                         ; so groß wird ein Diagramm für den Druck gezeichnet
#PrintHeight = 340
#Gap = 4                                  ; zwischen den Diagrammen in mm
#Margin = 12                              ; Rand der Seite in mm

; Inhalt einer View als Bild in Bildschirmpixeln, 0 = Fehler
Procedure ViewImage(view)
  Protected window = AUI::ViewWindow(view), area.RECT, image, dc
  RedrawWindow_(window, 0, 0, #RDW_INVALIDATE | #RDW_UPDATENOW)
  GetClientRect_(window, @area)
  If area\right < 1 Or area\bottom < 1 : ProcedureReturn 0 : EndIf
  image = CreateImage(#PB_Any, area\right, area\bottom, 24)
  If image = 0 : ProcedureReturn 0 : EndIf
  dc = StartDrawing(ImageOutput(image))
  If dc = 0 : FreeImage(image) : ProcedureReturn 0 : EndIf
  SendMessage_(window, #WM_PRINTCLIENT, dc, 4)      ; PRF_CLIENT
  GdiFlush_()
  StopDrawing()
  ProcedureReturn image
EndProcedure

; Diagramm in einem Bereich, 0 = der Reiter CPU, dort steht eine Tabelle
Procedure PanelChart(panel)
  Select panel
    Case 0 : ProcedureReturn @gCpu
    Case 1 : ProcedureReturn @gMem
    Case 2 : ProcedureReturn @gNet
  EndSelect
  If gTab = 0 : ProcedureReturn @gDisk : EndIf
  If gTab = 2 : ProcedureReturn @gClocks : EndIf
  If gTab = 3 : ProcedureReturn @gAct : EndIf
  If gTab = 4 : ProcedureReturn @gGpu : EndIf
  ProcedureReturn 0
EndProcedure

Procedure.s PanelTitle(panel)
  Protected *c.CHART = PanelChart(panel)
  If *c : ProcedureReturn Tr(*c\d\title) + *c\d\suffix : EndIf
  ProcedureReturn Tr("Processor")
EndProcedure

; ein Bereich, wie er gerade zu sehen ist, nur ohne den Kasten unter der Maus
Procedure PanelImage(panel)
  Protected *c.CHART = PanelChart(panel), all, image, x, y
  If *c : *c\hot = -1 : AUI::CustomRedraw(*c\handle) : Else : gInfoHot = -1 : AUI::CustomRedraw(gInfo) : EndIf
  all = ViewImage(gView)
  If all = 0 : ProcedureReturn 0 : EndIf
  With gArea(panel)
    x = Round(\left * gScale, #PB_Round_Nearest) : y = Round(\top * gScale, #PB_Round_Nearest)
    image = GrabImage(all, #PB_Any, x, y, Round(\right * gScale, #PB_Round_Nearest) - x, Round(\bottom * gScale, #PB_Round_Nearest) - y)
  EndWith
  FreeImage(all)
  ProcedureReturn image
EndProcedure

Procedure CopyPanel(panel)
  Protected image = PanelImage(panel)
  If image = 0 : ShowStatus("The picture could not be made.") : ProcedureReturn : EndIf
  SetClipboardImage(image)
  FreeImage(image)
  ShowStatus("Picture copied.")
EndProcedure

; fragt nach einem Dateinamen, die Uhrzeit steht schon darin. filter wie "PNG (*.png)|*.png|". Ausgabe: "" = abgebrochen, in *index der gewählte Eintrag
Procedure.s AskFile(name.s, filter.s, extension.s, *index.Integer)
  Protected dialog.OPENFILENAME, file.s = Space(2048), i, *filter
  For i = 1 To 9 : name = ReplaceString(name, Mid("\/:*?<>|" + Chr(34), i, 1), "-") : Next
  PokeS(@file, RemoveString(name, ",") + FormatDate(" %yyyy-%mm-%dd %hh-%ii-%ss", Date()), 2000)
  *filter = AllocateMemory((Len(filter) + 2) * SizeOf(Character)) : If *filter = 0 : ProcedureReturn "" : EndIf
  PokeS(*filter, filter)
  For i = 0 To Len(filter) - 1            ; Windows trennt die Einträge mit einem Nullzeichen
    If PeekC(*filter + i * SizeOf(Character)) = '|' : PokeC(*filter + i * SizeOf(Character), 0) : EndIf
  Next
  dialog\lStructSize = SizeOf(OPENFILENAME) : dialog\hwndOwner = WindowID(#Win)
  dialog\lpstrFilter = *filter : dialog\nFilterIndex = 1 : dialog\lpstrFile = @file : dialog\nMaxFile = 2048 : dialog\lpstrDefExt = @extension
  dialog\Flags = #OFN_OVERWRITEPROMPT | #OFN_PATHMUSTEXIST | #OFN_HIDEREADONLY | #OFN_NOCHANGEDIR | #OFN_EXPLORER
  i = GetSaveFileName_(@dialog) : *index\i = dialog\nFilterIndex
  FreeMemory(*filter)
  If i = 0 : ProcedureReturn "" : EndIf
  ProcedureReturn PeekS(@file)
EndProcedure

Procedure SavePanel(panel)
  Protected image = PanelImage(panel), file.s, index, format = #PB_ImagePlugin_PNG, ok
  If image = 0 : ShowStatus("The picture could not be made.") : ProcedureReturn : EndIf
  file = AskFile(PanelTitle(panel), "PNG (*.png)|*.png|JPEG (*.jpg)|*.jpg|BMP (*.bmp)|*.bmp|", "png", @index)
  If file
    Select LCase(GetExtensionPart(file))
      Case "jpg", "jpeg" : format = #PB_ImagePlugin_JPEG
      Case "bmp" : format = #PB_ImagePlugin_BMP
      Case "png"
      Default : If index = 2 : format = #PB_ImagePlugin_JPEG : ElseIf index = 3 : format = #PB_ImagePlugin_BMP : EndIf
    EndSelect
    If format = #PB_ImagePlugin_JPEG : ok = SaveImage(image, file, format, 9) : Else : ok = SaveImage(image, file, format) : EndIf
    If ok : ShowStatus(Tr("Picture saved: ") + file) : Else : ShowStatus(Tr("Could not be saved: ") + file) : EndIf
  EndIf
  FreeImage(image)
EndProcedure

; ---------------------------------------------------------------- Drucken

; ein Diagramm groß und auf weißem Grund, auch wenn sein Reiter gerade verdeckt ist
Procedure ChartPicture(*c.CHART)
  Protected own.CHART, look.THEME, scale.f = gScale, font = gFontChart, hand = gHand, grow.f = gGrow, zoom = 400 / DesktopResolutionX(), window, view, image, i
  CopyStructure(@th, @look, THEME)
  CopyStructure(@gThemes(2), @th, THEME)  ; "Light"
  gFontChart = gFontArial : gHand = 0 : gGrow = 1
  th\radius = 0 : gScale = DesktopResolutionX() * zoom / 100
  window = OpenWindow(#PB_Any, 0, 0, 100, 100, "", #PB_Window_BorderLess | #PB_Window_Invisible | #PB_Window_NoActivate)
  If window : view = AUI::ViewCreate(WindowID(window), 0, 0, #PrintWidth * zoom / 100, #PrintHeight * zoom / 100) : EndIf
  If view
    AUI::ViewSetZoom(view, zoom)
    ChartCreate(view, @own, *c\kind, *c\d, *c\legend)
    AUI::ControlResize(own\handle, 0, 0, #PrintWidth, #PrintHeight)
    image = ViewImage(view)
    AUI::ObjectFree(view)
    For i = 0 To ArraySize(own\tilted()) : If own\tilted(i) : AUI::ObjectFree(own\tilted(i)) : EndIf : Next
  EndIf
  If window : CloseWindow(window) : EndIf
  gScale = scale : gFontChart = font : gHand = hand : gGrow = grow
  CopyStructure(@look, @th, THEME)
  AUI::CustomRedraw(*c\handle)            ; merkt sich wieder, wo die Legende für die Maus liegt
  ProcedureReturn image
EndProcedure

Global gPrintFont, gPrintBold

; Text in mm, h = Schriftgröße. Zu langer Text wird gekürzt. align: 0 = links, 1 = rechts
Procedure PrintText(x.d, y.d, w.d, h.d, text.s, font, align)
  FaceFont(font, h)
  If FaceWidth(text) > w
    While Len(text) > 1 And FaceWidth(text + "...") > w : text = Left(text, Len(text) - 1) : Wend
    text + "..."
  EndIf
  If align : x + w - FaceWidth(text) : EndIf
  MovePathCursor(x, y)
  FaceText(text)
EndProcedure

; Kopf der Seite. Ausgabe: wo der Inhalt beginnt
Procedure.d PrintHead(title.s, page, pages)
  Protected w.d = VectorOutputWidth() - 2 * #Margin, form.s = "%yyyy-%mm-%dd %hh:%ii:%ss", right.s
  If gGerman : form = "%dd.%mm.%yyyy %hh:%ii:%ss" : EndIf
  right = FormatDate(form, Date()) : If pages > 1 : right + "   " + Str(page) + " / " + Str(pages) : EndIf
  VectorSourceColor(RGBA(0, 0, 0, 255))
  PrintText(#Margin, #Margin, w - 60, 4.6, title, gPrintBold, 0)
  PrintText(#Margin + w - 58, #Margin + 1, 58, 3.2, right, gPrintFont, 1)
  VectorSourceColor(RGBA(90, 90, 90, 255))
  If *gLast : PrintText(#Margin, #Margin + 6.5, w, 3.2, *gLast\computer + ", " + *gLast\os + ", " + *gLast\cpuname, gPrintFont, 0) : EndIf
  MovePathCursor(#Margin, #Margin + 12) : AddPathLine(#Margin + w, #Margin + 12) : StrokePath(0.2)
  VectorSourceColor(RGBA(0, 0, 0, 255))
  ProcedureReturn #Margin + 16
EndProcedure

; Bild in einen Kasten, Seiten im richtigen Verhältnis, oben links
Procedure PrintImage(image, x.d, y.d, w.d, h.d)
  Protected part.d
  If image = 0 : ProcedureReturn : EndIf
  part = w / ImageWidth(image) : If part * ImageHeight(image) > h : part = h / ImageHeight(image) : EndIf
  MovePathCursor(x, y)
  DrawVectorImage(ImageID(image), 255, ImageWidth(image) * part, ImageHeight(image) * part)
  FreeImage(image)
EndProcedure

; Eigenschaften des Prozessors, die Schrift so groß, wie es der Kasten erlaubt
Procedure PrintProcessor(x.d, y.d, w.d, h.d)
  Protected size.d = 3, name.d = w * 0.3, sum.d, high.d, pass, top.d
  Repeat                                  ; erst messen, dann zeichnen
    FaceFont(gPrintFont, size)
    sum = size * 2
    ForEach gInfoRows()
      high = FaceParagraph(gInfoRows()\value, w - name, 0) : top = FaceParagraph(gInfoRows()\name, name - 2, 0)
      If top > high : high = top : EndIf
      gInfoRows()\height = high + size * 0.35 : sum + gInfoRows()\height
    Next
    If sum <= h Or size < 1.4 : Break : EndIf
    size - 0.1
  ForEver
  PrintText(x, y, w, size * 1.15, Tr("Processor"), gPrintBold, 0)
  FaceFont(gPrintFont, size)
  y + size * 2
  ForEach gInfoRows()
    MovePathCursor(x, y) : FaceParagraph(gInfoRows()\name, name - 2, 1)
    MovePathCursor(x + name, y) : FaceParagraph(gInfoRows()\value, w - name, 1)
    y + gInfoRows()\height
    MovePathCursor(x, y - size * 0.15) : AddPathLine(x + w, y - size * 0.15)
    VectorSourceColor(RGBA(200, 200, 200, 255)) : StrokePath(0.1) : VectorSourceColor(RGBA(0, 0, 0, 255))
  Next
EndProcedure

; die erste Seite: die Werte von oben, alle Diagramme und der Prozessor
Procedure PrintOverview(pages)
  Protected w.d = VectorOutputWidth() - 2 * #Margin, y.d = PrintHead(Tr("System monitor"), 1, pages), i, n = 4 + Bool(gTabs > 4), cell.d = w / (n + 1), high.d, room.d, x.d
  Protected columns = 2, column, line, Dim *c.CHART(6)
  If VectorOutputWidth() > VectorOutputHeight() : columns = 3 : EndIf
  x = #Margin
  For i = 0 To n
    If n > 4 : cell = w * Val(StringField("86,100,130,108,60,86", i + 1, ",")) / 570 : EndIf      ; mit GPU: jede Spalte so breit, wie sie es braucht
    PrintText(x, y, cell - 2, 2.8, AUI::ControlGetText(gNow(i)\caption), gPrintFont, 0)
    PrintText(x, y + 3.6, cell - 2, 3.4, AUI::ControlGetText(gNow(i)\value), gPrintBold, 0)
    PrintText(x, y + 8.4, cell - 2, 2.4, AUI::ControlGetText(gNow(i)\note), gPrintFont, 0)
    x + cell
  Next
  y + 15
  *c(0) = @gCpu : *c(1) = @gMem : *c(2) = @gNet : *c(3) = @gDisk : *c(4) = @gClocks : *c(5) = @gAct : *c(6) = @gGpu
  n = 6 + Bool(gTabs > 4)                 ; so viele Diagramme, danach kommt der Prozessor
  cell = (w - (columns - 1) * #Gap) / columns : high = cell * #PrintHeight / #PrintWidth
  room = (VectorOutputHeight() - #Margin - y + #Gap) / Round((n + 1) / columns, #PB_Round_Up) - #Gap
  If high > room : high = room : EndIf
  For i = 0 To n
    column = i % columns : line = i / columns
    If i < n
      PrintImage(ChartPicture(*c(i)), #Margin + column * (cell + #Gap), y + line * (high + #Gap), cell, high)
    Else                                  ; sie darf den Rest der Seite nutzen
      PrintProcessor(#Margin + column * (cell + #Gap), y + line * (high + #Gap), cell, VectorOutputHeight() - #Margin - y - line * (high + #Gap))
    EndIf
  Next
EndProcedure

; so viele Prozesse passen auf eine Seite
Procedure RowsPerPage()
  Protected fit = Int((VectorOutputHeight() - 2 * #Margin - 16 - 6) / 4.4)
  If fit < 1 : fit = 1 : EndIf
  ProcedureReturn fit
EndProcedure

; die Prozesse ab Seite 2, sortiert und gefiltert wie im Fenster
Procedure PrintTable(pages)
  Protected w.d = VectorOutputWidth() - 2 * #Margin, y.d, i, row, page, fit = RowsPerPage(), cell.d = w * 0.095, name.d = w - 8 * cell, text.s
  For page = 2 To pages
    NewVectorPage()
    y = PrintHead(Tr("Processes"), page, pages)
    For i = 0 To #Columns - 1
      text = ColumnName(i) : If i = gSortBy : If gSortDown : text + " ▼" : Else : text + " ▲" : EndIf : EndIf
      If i : PrintText(#Margin + name + (i - 1) * cell, y, cell - 1, 2.1, text, gPrintBold, 1) : Else : PrintText(#Margin, y, name - 2, 2.1, text, gPrintBold, 0) : EndIf
    Next
    y + 5
    For row = (page - 2) * fit To (page - 1) * fit - 1
      If row >= gRowCount : Break : EndIf
      For i = 0 To #Columns - 1
        If i : PrintText(#Margin + name + (i - 1) * cell, y, cell - 1, 2.8, CellText(gRows(row), i), gPrintFont, 1) : Else : PrintText(#Margin, y, name - 2, 2.8, gRows(row)\name, gPrintFont, 0) : EndIf
      Next
      MovePathCursor(#Margin, y + 3.9) : AddPathLine(#Margin + w, y + 3.9)
      VectorSourceColor(RGBA(200, 200, 200, 255)) : StrokePath(0.1) : VectorSourceColor(RGBA(0, 0, 0, 255))
      y + 4.4
    Next
  Next
EndProcedure

; druckt alles: die Werte, alle Diagramme, den Prozessor und die ganze Prozessliste
Procedure PrintOut()
  Protected ok, pages
  If *gLast = 0 Or PrintRequester() = 0 : ProcedureReturn : EndIf
  If gPrintFont = 0 : gPrintFont = FaceLoad("Segoe UI", 0) : gPrintBold = FaceLoad("Segoe UI", 1) : EndIf
  ShowDrives(*gLast) : ShowCpuTab(*gLast) : ShowClocks(*gLast) : ChartUpdate(@gAct) : ChartUpdate(@gGpu)      ; sonst wird nur der sichtbare Reiter fortgeschrieben
  If StartPrinting(Tr("System monitor"))
    If StartVectorDrawing(PrinterVectorOutput(#PB_Unit_Millimeter))
      pages = 1 + Round(gRowCount / RowsPerPage(), #PB_Round_Up)
      PrintOverview(pages)
      PrintTable(pages)
      StopVectorDrawing() : ok = 1
    EndIf
    StopPrinting()
  EndIf
  If ok : ShowStatus("Sent to the printer.") : Else : ShowStatus("Could not be printed.") : EndIf
EndProcedure
