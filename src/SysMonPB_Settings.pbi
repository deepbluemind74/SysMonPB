; Einstellungen: SysMonPB.ini im Ordner der exe. Gelesen wird sie einmal beim Start, geschrieben nur, wenn sich etwas geändert
; hat: alle paar Sekunden, beim Beenden und beim Herunterfahren von Windows. Fehlt sie oder ein Eintrag darin, gilt die
; Vorgabe, die Sprache ist dann die von Windows. Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.

#SettingsFile$ = "SysMonPB.ini"
#SettingsEvery = 5                        ; nach so vielen Messungen wird nachgesehen, ob sich etwas geändert hat

Global gSaved.s, gSaveFailed, gPlaceSaved.WINDOWPLACEMENT, gPlaceKnown, gPlaceZoom = 100, gPlaceBackW, gPlaceBackH

Prototype.u UILANGUAGE()

Procedure.s SettingsPath()
  ProcedureReturn GetPathPart(ProgramFilename()) + #SettingsFile$
EndProcedure

; alles, was gespeichert wird, als Text der Datei
Procedure.s SettingsText()
  Protected i, text.s, place.WINDOWPLACEMENT, big
  place\length = SizeOf(WINDOWPLACEMENT)
  If gFullscreen : CopyStructure(@gBefore, @place, WINDOWPLACEMENT) : Else : GetWindowPlacement_(WindowID(#Win), @place) : EndIf
  big = Bool(place\showCmd = #SW_SHOWMAXIMIZED Or (place\showCmd = #SW_SHOWMINIMIZED And place\flags & 2))      ; 2 = WPF_RESTORETOMAXIMIZED
  text = "[General]" + #CRLF$ + "Language = " + StringField("en,de", gGerman + 1, ",") + #CRLF$
  text + "Theme = " + gThemes(gThemeIndex)\name + #CRLF$ + "Zoom = " + Str(gZoom) + #CRLF$
  text + "LikeTaskManager = " + Str(gLikeTm) + #CRLF$ + "AlwaysOnTop = " + Str(gOnTop) + #CRLF$ + "NotificationArea = " + Str(gTrayWanted) + #CRLF$
  text + #CRLF$ + "[Charts]" + #CRLF$ + "Minutes = " + Str(gSpan) + #CRLF$
  text + #CRLF$ + "[Alerts]" + #CRLF$ + "Cpu = " + Str(gAlertCpu) + #CRLF$ + "CpuPercent = " + Str(gAlertCpuAt) + #CRLF$ + "CpuSeconds = " + Str(gAlertCpuFor) + #CRLF$
  text + "Memory = " + Str(gAlertMem) + #CRLF$ + "MemoryPercent = " + Str(gAlertMemAt) + #CRLF$
  text + "Drive = " + Str(gAlertDrive) + #CRLF$ + "DriveFreePercent = " + Str(gAlertFree) + #CRLF$
  text + #CRLF$ + "[Window]" + #CRLF$ + "Left = " + Str(place\rcNormalPosition\left) + #CRLF$ + "Top = " + Str(place\rcNormalPosition\top) + #CRLF$
  text + "Width = " + Str(place\rcNormalPosition\right - place\rcNormalPosition\left) + #CRLF$
  text + "Height = " + Str(place\rcNormalPosition\bottom - place\rcNormalPosition\top) + #CRLF$ + "Maximized = " + Str(big) + #CRLF$
  ; Ist das Fenster für ein Design oder den Zoom gewachsen, gehört die Größe davor dazu
  If big = 0 And gFullscreen = 0 And IsIconic_(WindowID(#Win)) = 0
    gPlaceBackW = 0 : gPlaceBackH = 0
    If WindowWidth(#Win) = gGrownW And WindowHeight(#Win) = gGrownH And (gBackW <> gGrownW Or gBackH <> gGrownH) : gPlaceBackW = gBackW : gPlaceBackH = gBackH : EndIf
  EndIf
  text + "WidthBefore = " + Str(gPlaceBackW) + #CRLF$ + "HeightBefore = " + Str(gPlaceBackH) + #CRLF$
  text + #CRLF$ + "[Table]" + #CRLF$ + "SortColumn = " + Str(gSortBy) + #CRLF$ + "Descending = " + Str(gSortDown) + #CRLF$ + "Widths = "
  For i = 0 To #Columns - 1 : text + Str(gWidth(i)) : If i < #Columns - 1 : text + "," : EndIf : Next
  ProcedureReturn text + #CRLF$
EndProcedure

; Erst entsteht eine zweite Datei, die dann die alte ersetzt: So bleibt auch bei einem Stromausfall eine ganze übrig
Procedure SettingsSave()
  Protected text.s = SettingsText(), file, temp.s = SettingsPath() + ".tmp", path.s = SettingsPath(), ok
  If text = gSaved : ProcedureReturn : EndIf
  gSaved = text                           ; auch wenn es misslingt: Der nächste Versuch kommt erst mit der nächsten Änderung
  file = CreateFile(#PB_Any, temp)
  If file
    ok = WriteString(file, text, #PB_Ascii) : CloseFile(file)
    If ok : ok = MoveFileEx_(@temp, @path, 1) : EndIf      ; 1 = MOVEFILE_REPLACE_EXISTING
    If ok = 0 : DeleteFile(temp) : EndIf
  EndIf
  If ok = 0 And gSaveFailed = 0 : ShowStatus("Settings cannot be saved: the program folder is write-protected.") : EndIf
  gSaveFailed = 1 - Bool(ok)
EndProcedure

Procedure SettingsTick()
  Static count
  count + 1 : If count >= #SettingsEvery : count = 0 : SettingsSave() : EndIf
EndProcedure

; nach LoadThemes(), bevor es das Fenster gibt. Was nicht stimmen kann, wird übergangen
Procedure SettingsLoad()
  Protected i, v, text.s, language.UILANGUAGE = GetProcAddress_(GetModuleHandle_("kernel32.dll"), Ascii7("GetUserDefaultUILanguage"))
  If language : gGerman = Bool((language() & $3FF) = 7) : EndIf      ; 7 = LANG_GERMAN, auch in Österreich und der Schweiz
  If OpenPreferences(SettingsPath()) = 0 : ProcedureReturn : EndIf
  PreferenceGroup("General")
  text = LCase(ReadPreferenceString("Language", "")) : If text = "de" : gGerman = 1 : ElseIf text = "en" : gGerman = 0 : EndIf
  text = ReadPreferenceString("Theme", "")
  For i = 0 To #ThemeCount - 1 : If gThemes(i)\name = text : gThemeIndex = i : Break : EndIf : Next
  v = ReadPreferenceLong("Zoom", 100)
  For i = 1 To #Zooms : If Val(StringField(#ZoomSteps, i, ",")) = v : gPlaceZoom = v : Break : EndIf : Next
  gLikeTm = Bool(ReadPreferenceLong("LikeTaskManager", gLikeTm)) : gOnTop = Bool(ReadPreferenceLong("AlwaysOnTop", gOnTop))
  gTrayWanted = Bool(ReadPreferenceLong("NotificationArea", gTrayWanted))
  PreferenceGroup("Charts")
  v = ReadPreferenceLong("Minutes", 1)
  For i = 1 To 4 : If Val(StringField(#Spans, i, ",")) = v : gSpan = v : Break : EndIf : Next
  PreferenceGroup("Alerts")
  gAlertCpu = Bool(ReadPreferenceLong("Cpu", gAlertCpu)) : gAlertMem = Bool(ReadPreferenceLong("Memory", gAlertMem)) : gAlertDrive = Bool(ReadPreferenceLong("Drive", gAlertDrive))
  v = ReadPreferenceLong("CpuPercent", gAlertCpuAt) : If v >= 10 And v <= 100 : gAlertCpuAt = v : EndIf
  v = ReadPreferenceLong("CpuSeconds", gAlertCpuFor) : If v >= 5 And v <= 3000 : gAlertCpuFor = v : EndIf
  v = ReadPreferenceLong("MemoryPercent", gAlertMemAt) : If v >= 10 And v <= 100 : gAlertMemAt = v : EndIf
  v = ReadPreferenceLong("DriveFreePercent", gAlertFree) : If v >= 1 And v <= 90 : gAlertFree = v : EndIf
  PreferenceGroup("Window")
  With gPlaceSaved\rcNormalPosition
    \left = ReadPreferenceLong("Left", 0) : \top = ReadPreferenceLong("Top", 0)
    \right = \left + ReadPreferenceLong("Width", 0) : \bottom = \top + ReadPreferenceLong("Height", 0)
    gPlaceKnown = Bool(\right - \left >= 200 And \bottom - \top >= 150 And MonitorFromRect_(@gPlaceSaved\rcNormalPosition, 0))      ; der Bildschirm kann fehlen
  EndWith
  gPlaceSaved\length = SizeOf(WINDOWPLACEMENT) : gPlaceSaved\showCmd = #SW_SHOWNORMAL
  If ReadPreferenceLong("Maximized", 0) : gPlaceSaved\showCmd = #SW_SHOWMAXIMIZED : EndIf
  gPlaceBackW = ReadPreferenceLong("WidthBefore", 0) : gPlaceBackH = ReadPreferenceLong("HeightBefore", 0)
  PreferenceGroup("Table")
  v = ReadPreferenceLong("SortColumn", gSortBy) : If v >= 0 And v < #Columns : gSortBy = v : EndIf
  gSortDown = Bool(ReadPreferenceLong("Descending", gSortDown))
  text = ReadPreferenceString("Widths", "")
  For i = 1 To #Columns - 1 : v = Val(StringField(text, i + 1, ",")) : If v >= #Narrow And v <= 2000 : gWidth(i) = v : EndIf : Next
  ClosePreferences()
EndProcedure

; Zoom, Lage und Größe, solange das Fenster noch unsichtbar ist. Die Lage kommt zweimal: Von ihr hängt ab, welcher Zoom auf den
; Bildschirm passt, und vom Zoom, wie klein das Fenster sein darf
Procedure SettingsWindow()
  Protected big
  If gPlaceKnown
    big = Bool(gPlaceSaved\showCmd = #SW_SHOWMAXIMIZED) : gPlaceSaved\showCmd = #SW_HIDE
    SetWindowPlacement_(WindowID(#Win), @gPlaceSaved)
  EndIf
  SetZoom(gPlaceZoom)
  If gPlaceKnown
    SetWindowPlacement_(WindowID(#Win), @gPlaceSaved) : SizeForTheme()
    If gPlaceBackW > 0 And gPlaceBackH > 0 : gBackW = gPlaceBackW : gBackH = gPlaceBackH : EndIf
  EndIf
  ProcedureReturn big
EndProcedure
