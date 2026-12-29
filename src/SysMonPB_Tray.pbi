; Infobereich neben der Uhr und "Immer im Vordergrund". Das Symbol zeigt die CPU-Last als Zahl: grün, ab 80 % gelb, ab 92 % rot.
; Minimiert verschwindet das Fenster aus der Taskleiste, gemessen wird weiter. Es bleibt dabei für Windows minimiert (IsIconic),
; deshalb zeichnet und bewegt sich nichts. Das Menü am Symbol ist eines von Windows: Eines von AsmUI braucht ein sichtbares Fenster.
; Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.

#Tray = 1
#TrayMenu = 1

Enumeration 200                           ; Einträge im Menü am Symbol, weit weg von den Tasten in SysMonPB.pb
  #Tray_Open
  #Tray_OnTop
  #Tray_Quit
EndEnumeration

Global gTrayShown, gTrayIcon, gTrayLoad = -1, gTrayTip.s, gTrayFont

; das Symbol mit der Zahl (-1 = Ausrufezeichen für eine Warnung), in der Größe, die Windows dort zeigt
Procedure TrayPicture(load)
  Protected size = GetSystemMetrics_(#SM_CXSMICON), image, icon, info.ICONINFO, text.s = Str(load), high.d, back = RGBA(22, 122, 62, 255), ink = RGBA(255, 255, 255, 255)
  If load < 0 : text = "!" : load = 100 : EndIf
  If load >= 92 : back = RGBA(200, 32, 32, 255) : ElseIf load >= 80 : back = RGBA(255, 200, 40, 255) : ink = RGBA(0, 0, 0, 255) : EndIf
  If gTrayFont = 0 : gTrayFont = FaceLoad("Tahoma", 1) : EndIf
  image = CreateImage(#PB_Any, size, size, 32, #PB_Image_Transparent) : If image = 0 : ProcedureReturn 0 : EndIf
  If StartVectorDrawing(ImageVectorOutput(image))
    AddPathBox(0, 0, size, size) : VectorSourceColor(back) : FillPath()
    high = size * 0.95
    FaceFont(gTrayFont, high)
    While FaceWidth(text) > size And high > 4 : high - 0.25 : FaceFont(gTrayFont, high) : Wend
    VectorSourceColor(ink) : MovePathCursor((size - FaceWidth(text)) / 2, (size - FaceHeight(text)) / 2) : FaceText(text)
    StopVectorDrawing()
  EndIf
  info\fIcon = 1 : info\hbmColor = ImageID(image) : info\hbmMask = CreateBitmap_(size, size, 1, 1, 0)
  icon = CreateIconIndirect_(@info)
  DeleteObject_(info\hbmMask) : FreeImage(image)
  ProcedureReturn icon
EndProcedure

; nach jeder Messung, auch minimiert. Ein neues Bild gibt es nur für eine neue Zahl
Procedure TrayUpdate(*s.sysmon_stats)
  Protected load, shown, icon, tip.s, gpu.d
  If gTrayShown = 0 Or *s = 0 : ProcedureReturn : EndIf
  load = Round(*s\cpu, #PB_Round_Nearest) : If load < 0 : load = 0 : ElseIf load > 100 : load = 100 : EndIf
  If gAlertBlink And IsIconic_(WindowID(#Win)) = 0 : gAlertBlink = 0 : EndIf
  shown = load : If gAlertBlink And gTrayLoad >= 0 : shown = -1 : EndIf      ; im Wechsel mit der Zahl
  If shown <> gTrayLoad
    icon = TrayPicture(shown)
    If icon
      ChangeSysTrayIcon(#Tray, icon)
      If gTrayIcon : DestroyIcon_(gTrayIcon) : EndIf
      gTrayIcon = icon : gTrayLoad = shown
    EndIf
  EndIf
  tip = #Title$ + #LF$ + Tr("CPU") + " " + Str(load) + Percent() + #LF$ + Tr("Memory") + " " + GB(*s\memtotal - *s\memavail) + " " + Tr("of ") + GB(*s\memtotal)
  ForEach *s\gpus() : If *s\gpus()\load > gpu : gpu = *s\gpus()\load : EndIf : Next
  If ListSize(*s\gpus()) : tip + #LF$ + "GPU " + StrD(gpu, 0) + Percent() : EndIf
  If gAlertBlink : tip = #Title$ + #LF$ + Left(gAlertText, 115) : EndIf
  If tip <> gTrayTip : gTrayTip = tip : SysTrayIconToolTip(#Tray, tip) : EndIf
EndProcedure

Procedure TrayHide()
  If gTrayShown : RemoveSysTrayIcon(#Tray) : gTrayShown = 0 : EndIf
  If gTrayIcon : DestroyIcon_(gTrayIcon) : gTrayIcon = 0 : EndIf
EndProcedure

Procedure TrayShow()
  If gTrayShown Or gTrayWanted = 0 : ProcedureReturn : EndIf
  gTrayIcon = TrayPicture(0) : If gTrayIcon = 0 : ProcedureReturn : EndIf
  gTrayLoad = 0 : gTrayTip = ""
  gTrayShown = Bool(AddSysTrayIcon(#Tray, WindowID(#Win), gTrayIcon))
  If gTrayShown = 0 : TrayHide() : EndIf
  TrayUpdate(*gLast)
EndProcedure

; Der Explorer ist neu gestartet, dabei gehen alle Symbole verloren
Procedure TrayAgain()
  TrayHide() : TrayShow()
  If gTrayShown = 0 And IsWindowVisible_(WindowID(#Win)) = 0 : ShowWindow_(WindowID(#Win), #SW_SHOWMINNOACTIVE) : EndIf      ; sonst wäre es unerreichbar
EndProcedure

; Das Fenster ist gerade minimiert worden
Procedure TrayMinimize()
  If gTrayShown = 0 Or IsIconic_(WindowID(#Win)) = 0 : ProcedureReturn : EndIf
  TipHide() : HintHide()
  ShowWindow_(WindowID(#Win), #SW_HIDE)
  SetProcessWorkingSetSize_(GetCurrentProcess_(), -1, -1)
EndProcedure

Procedure TrayOpen()
  Protected window = WindowID(#Win)
  If IsIconic_(window) : ShowWindow_(window, #SW_RESTORE) : OnRestore() : EndIf
  SetForegroundWindow_(window)
EndProcedure

; NOTIFYICONDATA auf x64, die Lücken ausgeschrieben. Es müssen genau 976 Byte sein, sonst zeigt Windows nichts an und meldet trotzdem Erfolg
Structure TRAYNOTE
  size.l : pad1.l : window.i : id.l : flags.l : message.l : pad2.l : icon.i
  tip.u[128] : state.l : stateMask.l
  info.u[256] : version.l
  title.u[64] : infoFlags.l : guid.a[16] : balloonIcon.i
EndStructure

; eine Meldung von Windows am Symbol. Ausgabe: hat Windows sie angenommen?
Procedure TrayNote(text.s)
  Protected note.TRAYNOTE
  If gTrayShown = 0 : ProcedureReturn 0 : EndIf
  note\size = SizeOf(TRAYNOTE) : note\window = WindowID(#Win) : note\id = #Tray : note\flags = $10 : note\infoFlags = 2 | $80      ; NIF_INFO; Warnzeichen, nicht während einer Ruhezeit
  PokeS(@note\info, text, 255, #PB_Unicode) : PokeS(@note\title, #Title$, 63, #PB_Unicode)
  ProcedureReturn Shell_NotifyIcon_(1, @note)      ; NIM_MODIFY
EndProcedure

Procedure TrayPopup()
  If CreatePopupMenu(#TrayMenu) = 0 : ProcedureReturn : EndIf
  MenuItem(#Tray_Open, Tr("Open SysMonPB")) : MenuItem(#Tray_OnTop, Tr("Always on top")) : SetMenuItemState(#TrayMenu, #Tray_OnTop, gOnTop)
  MenuBar() : MenuItem(#Tray_Quit, Tr("Quit"))
  SetMenuDefaultItem_(MenuID(#TrayMenu), #Tray_Open, 0)
  SetForegroundWindow_(WindowID(#Win))    ; sonst schließt es sich nicht, wenn man daneben klickt
  DisplayPopupMenu(#TrayMenu, WindowID(#Win))
EndProcedure

Procedure TrayWant(on)
  Protected i
  gTrayWanted = on : If on : TrayShow() : Else : TrayHide() : EndIf
  For i = 0 To 2 : AUI::ControlSetValue(gCommon(i)\tray, on) : Next
  If on And gTrayShown = 0 : ShowStatus("Windows did not accept the icon.") : EndIf
EndProcedure

Procedure AlwaysOnTop(on)
  Protected i
  gOnTop = on : StickyWindow(#Win, on)
  For i = 0 To 2 : AUI::ControlSetValue(gCommon(i)\onTop, on) : Next
EndProcedure
