// AsmUI.cs - AsmUI 1.7.0 für C# und andere .NET-Sprachen, Windows x64
//
// Erzeugt von tools\Build.ps1. Jede Funktion heißt wie in Referenz.md, statt AUI::ButtonCreate() also
// AUI.ButtonCreate(), jede Konstante ebenso: AUI.Event_Click statt AUI::#Event_Click. Was für andere Sprachen anders
// ist, steht dort unter "Andere Sprachen". asmui.dll gehört neben das Programm, und dieses muss als x64 laufen.

using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;

public static class AUI
{
    public const int Version_Binding = 10700; // muss zu Version() passen

    public const int ErrorCode_None = 0; // alles in Ordnung
    public const int ErrorCode_NotInitialized = 1; // Init() fehlt
    public const int ErrorCode_AlreadyInitialized = 2; // zweites Init() ohne Shutdown()
    public const int ErrorCode_WrongThread = 3; // nicht der Thread, der Init() aufgerufen hat
    public const int ErrorCode_InvalidHandle = 4; // Handle war nie gültig oder ist freigegeben
    public const int ErrorCode_WrongType = 5; // Handle gehört zu einem anderen Objekttyp
    public const int ErrorCode_OutOfMemory = 6; // Speicher reicht nicht, oder es passt nichts mehr hinein
    public const int ErrorCode_System = 7; // eine Windows-Funktion ist fehlgeschlagen
    public const int ErrorCode_InvalidWindow = 8; // das übergebene Fensterhandle gibt es nicht
    public const int ErrorCode_NotFocusable = 9; // Control oder Fenster nimmt den Fokus gerade nicht an
    public const int ErrorCode_TextTooLong = 10; // zu viel für ein Textfeld (32767 Zeichen) oder einen Editor
    public const int ErrorCode_LayoutConflict = 11; // passt nicht in dieses Layout, siehe LayoutAdd()
    public const int ErrorCode_Busy = 12; // ViewCreate(), ObjectFree() oder Shutdown() läuft noch
    public const int ErrorCode_FileNotFound = 13; // Datei fehlt oder ist nicht lesbar
    public const int ErrorCode_InvalidSvg = 14; // kein gültiges SVG
    public const int ErrorCode_PictureTooBig = 15; // mehr Punkte, Elemente, Text, Schachtelung oder Pixel, als AsmUI zeichnet
    public const int ErrorCode_NameNotFound = 16; // die Oberfläche hat kein Control mit diesem Namen
    public const int ErrorCode_WrongView = 17; // die Gruppe des Optionsfelds liegt in einer anderen View
    public const int ErrorCode_InvalidIndex = 18; // diesen Eintrag, diese Reihe oder diese Stelle gibt es nicht
    public const int ErrorCode_InvalidColor = 19; // diese Farbe gibt es im Design nicht, oder ihr Wert ist ungültig
    public const int ErrorCode_InvalidCallback = 20; // CustomCreate() bekam nicht die Adresse einer Prozedur
    public const int ErrorCode_NotPainting = 21; // Paint- und Path-Funktionen gehen nur während Custom_Paint
    public const int ErrorCode_WrongVersion = 22; // asmui_svg.dll und asmui.dll stammen aus verschiedenen Versionen
    public const int ErrorCode_InvalidPicture = 23; // kein Bild, das sich lesen lässt, oder abgeschnitten
    public const int ErrorCode_NotAsked = 24; // CustomRow() geht nur während Custom_Row
    public const int ErrorCode_InvalidFont = 25; // keine Schrift, die sich lesen lässt, oder abgeschnitten
    public const int Event_Click = 1; // Button oder Menüeintrag betätigt, Doppelklick oder Eingabetaste auf einer Zeile
    public const int Event_Change = 2; // der Benutzer hat Wert oder Text geändert
    public const int Event_Theme = 3; // Windows hat andere Farben, handle ist eine View
    public const int Event_Sort = 4; // der Benutzer hat eine Tabelle sortiert
    public const int Event_Zoom = 5; // der Benutzer hat ein Diagramm vergrößert oder verschoben oder den Zoom einer View geändert
    public const int Event_Close = 6; // der Benutzer will eine Seite schließen, handle ist die Seite
    public const int Event_Move = 7; // der Benutzer hat einen Reiter verschoben, handle ist seine Seite
    public const int Event_Drop = 8; // der Benutzer hat etwas abgelegt, handle ist das Ziel
    public const int Event_Drag = 9; // der Benutzer will etwas ziehen, handle ist die Quelle
    public const int Landmark_None = 0; // kein Bereich
    public const int Landmark_Main = 1; // Hauptteil, davon nur einer je Fenster
    public const int Landmark_Navigation = 2; // Navigation
    public const int Landmark_Search = 3; // Suche
    public const int Landmark_Form = 4; // Formular
    public const int Landmark_Region = 5; // ein anderer, ihn beschreibt sein Name
    public const int Live_Off = 0; // nur auf Nachfrage vorlesen
    public const int Live_Polite = 1; // vorlesen, sobald der Screenreader mit seinem Satz fertig ist
    public const int Live_Assertive = 2; // sofort, nur für Dringendes
    public const int Font_Italic = 1; // kursiv
    public const int Font_Tabular = 2; // alle Ziffern gleich breit, für Zahlen untereinander und laufende Uhren
    public const int Label_Left = 0; // linksbündig
    public const int Label_Right = 1; // rechtsbündig
    public const int Label_Center = 2; // zentriert
    public const int Label_Wrap = 16; // mehrzeilig ab der Oberkante, sonst senkrecht mittig
    public const int Role_General = 0; // nimmt Fokus und Eingaben an, bedient wird es nur von der Prozedur
    public const int Role_Button = 1; // Maus, Leertaste und Eingabetaste melden Event_Click
    public const int Role_Switch = 2; // Maus und Leertaste wechseln den Wert zwischen 0 und 1
    public const int Role_Slider = 3; // Wert mit Bereich, Tasten und Mausrad wirken wie beim Slider
    public const int Role_Progress = 4; // Wert mit Bereich, nur Anzeige ohne Fokus und Maus
    public const int Role_Image = 5; // nur Anzeige ohne Fokus und Maus
    public const int Role_Text = 6; // nur Anzeige ohne Fokus und Maus, für Screenreader Text statt Bild
    public const int Role_List = 7; // Liste mit Zeilen, der Wert ist die gewählte Zeile, -1 = keine
    public const int Custom_Paint = 1; // zeichnen, X und Y sind Breite und Höhe
    public const int Custom_MouseDown = 2; // linke Maustaste gedrückt
    public const int Custom_MouseMove = 3; // Maus bewegt, Value = 1, solange die Taste unten ist, sonst 0
    public const int Custom_MouseUp = 4; // losgelassen, Value = 1, wenn die Maus noch über dem Control steht
    public const int Custom_MouseCancel = 5; // kommt statt Custom_MouseUp, wenn etwas dazwischenkam
    public const int Custom_MouseWheel = 6; // Value = Drehung, 120 je Raste, positiv nach oben
    public const int Custom_KeyDown = 7; // Value = Taste, zum Beispiel VK_LEFT
    public const int Custom_KeyUp = 8; // ebenso, auch wenn die Taste schon woanders gedrückt wurde
    public const int Custom_Char = 9; // Value = getipptes Zeichen
    public const int Custom_Free = 10; // das Control ist freigegeben, jetzt darf auch *Info weg
    public const int Custom_RightDown = 11; // rechte Maustaste gedrückt; nur bei 1 folgt Custom_RightUp
    public const int Custom_RightUp = 12; // losgelassen, Value wie bei Custom_MouseUp; bei 0 folgt Custom_Menu
    public const int Custom_Menu = 13; // Kontextmenü gewünscht: Value = 0 mit der Maus, 1 mit der Tastatur
    public const int Custom_Row = 14; // nur Role_List: Was steht in Zeile Value? Die Antwort gibt CustomRow()
    public const int Custom_RowShow = 15; // nur Role_List: Zeile Value soll in den sichtbaren Teil rollen
    public const int Custom_DoubleClick = 16; // Doppelklick mit links, kommt nach dem zweiten Custom_MouseDown
    public const int State_Hover = 1; // die Maus steht darüber
    public const int State_Pressed = 2; // gedrückt, mit der Maus oder der Leertaste
    public const int State_Focused = 4; // hat den Tastaturfokus
    public const int State_Disabled = 8; // gesperrt
    public const int Cursor_Arrow = 0; // Pfeil, so ist es am Anfang
    public const int Cursor_Hand = 1; // Hand wie über einem Link
    public const int Cursor_Text = 2; // Strich wie in einem Textfeld
    public const int Cursor_Cross = 3; // Fadenkreuz
    public const int Cursor_SizeX = 4; // Doppelpfeil waagerecht
    public const int Cursor_SizeY = 5; // Doppelpfeil senkrecht
    public const int Cursor_Move = 6; // Pfeile in alle vier Richtungen
    public const int Cursor_Forbidden = 7; // hier geht es nicht
    public const int Cursor_Wait = 8; // bitte warten
    public const int Cursor_Help = 9; // Pfeil mit Fragezeichen
    public const int Text_Left = 0; // linksbündig
    public const int Text_Right = 1; // rechtsbündig
    public const int Text_Center = 2; // zentriert
    public const int Text_Top = 4; // oben, sonst senkrecht mittig
    public const int Text_Bottom = 8; // unten
    public const int Text_Wrap = 16; // mehrzeilig
    public const int Text_Bold = 32; // fett
    public const int Column_Left = 0; // linksbündig
    public const int Column_Right = 1; // rechtsbündig
    public const int Column_Center = 2; // zentriert
    public const int Column_Number = 4; // nach Zahlen sortieren, sonst nach Text
    public const int Column_Unsorted = 16; // ein Klick auf die Überschrift sortiert nicht
    public const int Theme_Light = 0; // Hintergrund wie die Fenster von Windows
    public const int Theme_Dark = 1; // heller Text auf dunklem Grund
    public const int Theme_System = 2; // hell oder dunkel, wie in Windows für Apps eingestellt
    public const int Palette_Background = 0; // Hintergrund der Views
    public const int Palette_Surface = 1; // Flächen, zum Beispiel von Buttons
    public const int Palette_Field = 2; // Textfelder, Listen, Menüs und Tooltips
    public const int Palette_Text = 3; // Schrift
    public const int Palette_Border = 4; // Rahmen
    public const int Palette_Accent = 5; // Haken, Fortschritt, Auswahl und Fokus
    public const int Palette_AccentText = 6; // Schrift auf der Akzentfarbe, nur für ThemeGetColor()
    public const int Palette_DisabledText = 7; // gesperrte Schrift, nur für ThemeGetColor()
    public const int Palette_Default = 16777216; // Wert für ThemeSetColor(): die Farbe von AsmUI
    public const int Palette_System = 33554432; // Wert für ThemeSetColor(): die Akzentfarbe von Windows
    public const int Drop_Text = 1; // Text
    public const int Drop_Files = 2; // Dateien und Ordner
    public const int Drop_Private = 4; // Daten nur für das eigene Programm, andere nehmen sie nicht an
    public const int Drag_None = 0; // nichts, der Benutzer hat abgebrochen
    public const int Drag_Copy = 1; // kopieren
    public const int Drag_Move = 2; // verschieben

    // Bekommt die Ereignisse, siehe EventSetCallback(). window ist das Fenster, in dem die View liegt, type = Event_...,
    // handle = Control oder View, info = der Wert aus EventSetCallback()
    [UnmanagedFunctionPointer(CallingConvention.Winapi)]
    public delegate void EventProc(IntPtr window, int type, IntPtr handle, IntPtr info);

    // Ein eigenes Control, siehe CustomCreate(). message = Custom_...
    [UnmanagedFunctionPointer(CallingConvention.Winapi)]
    public delegate int CustomProc(IntPtr control, IntPtr info, int message, int value, float x, float y);

    // IntPtr steht für Handles, Fenster und Zeiger
    public static int AnimationEnable(int on) { return Native.AnimationEnable(on); }
    public static int AnimationIsActive() { return Native.AnimationIsActive(); }
    public static IntPtr ButtonCreate(IntPtr view, int x, int y, int width, int height, string text) { return Native.ButtonCreate(view, x, y, width, height, text); }
    public static IntPtr CheckboxCreate(IntPtr view, int x, int y, int width, int height, string text) { return Native.CheckboxCreate(view, x, y, width, height, text); }
    public static IntPtr ColumnCreate(IntPtr view, int gap) { return Native.ColumnCreate(view, gap); }
    public static IntPtr ComboCreate(IntPtr view, int x, int y, int width, int height) { return Native.ComboCreate(view, x, y, width, height); }
    public static int ControlEnable(IntPtr control, int enabled) { return Native.ControlEnable(control, enabled); }
    public static int ControlFocus(IntPtr control) { return Native.ControlFocus(control); }
    public static int ControlGetHeight(IntPtr control) { return Native.ControlGetHeight(control); }
    public static int ControlGetScrollX(IntPtr control) { return Native.ControlGetScrollX(control); }
    public static string ControlGetText(IntPtr control) { return Text(Native.ControlGetText(control)); }
    public static int ControlGetValue(IntPtr control) { return Native.ControlGetValue(control); }
    public static int ControlGetVisible(IntPtr control) { return Native.ControlGetVisible(control); }
    public static int ControlGetWidth(IntPtr control) { return Native.ControlGetWidth(control); }
    public static int ControlGetX(IntPtr control) { return Native.ControlGetX(control); }
    public static int ControlGetY(IntPtr control) { return Native.ControlGetY(control); }
    public static int ControlResize(IntPtr control, int x, int y, int width, int height) { return Native.ControlResize(control, x, y, width, height); }
    public static int ControlReveal(IntPtr control) { return Native.ControlReveal(control); }
    public static int ControlSetAccessibleHeading(IntPtr control, int level) { return Native.ControlSetAccessibleHeading(control, level); }
    public static int ControlSetAccessibleLandmark(IntPtr control, int landmark) { return Native.ControlSetAccessibleLandmark(control, landmark); }
    public static int ControlSetAccessibleLive(IntPtr control, int mode) { return Native.ControlSetAccessibleLive(control, mode); }
    public static int ControlSetAccessibleName(IntPtr control, string text) { return Native.ControlSetAccessibleName(control, text); }
    public static int ControlSetFont(IntPtr control, IntPtr font, float size) { return Native.ControlSetFont(control, font, size); }
    public static int ControlSetPicture(IntPtr control, IntPtr picture) { return Native.ControlSetPicture(control, picture); }
    public static int ControlSetRange(IntPtr control, int minimum, int maximum) { return Native.ControlSetRange(control, minimum, maximum); }
    public static int ControlSetScrollX(IntPtr control, int value) { return Native.ControlSetScrollX(control, value); }
    public static int ControlSetText(IntPtr control, string text) { return Native.ControlSetText(control, text); }
    public static int ControlSetTooltip(IntPtr control, string text) { return Native.ControlSetTooltip(control, text); }
    public static int ControlSetValue(IntPtr control, int value) { return Native.ControlSetValue(control, value); }
    public static int ControlShow(IntPtr control, int visible) { return Native.ControlShow(control, visible); }
    public static int CustomChange(IntPtr control, int value) { return Native.CustomChange(control, value); }
    public static int CustomClick(IntPtr control) { return Native.CustomClick(control); }
    public static IntPtr CustomCreate(IntPtr view, int x, int y, int width, int height, string text, int role, CustomProc callback, IntPtr info) { return Native.CustomCreate(view, x, y, width, height, text, role, Keep(callback), info); }
    public static int CustomHeight(IntPtr control) { return Native.CustomHeight(control); }
    public static IntPtr CustomInfo(IntPtr control) { return Native.CustomInfo(control); }
    public static int CustomRedraw(IntPtr control) { return Native.CustomRedraw(control); }
    public static int CustomRow(string text, float x, float y, float width, float height) { return Native.CustomRow(text, x, y, width, height); }
    public static int CustomSetCursor(IntPtr control, int cursor) { return Native.CustomSetCursor(control, cursor); }
    public static int CustomSetCursorHandle(IntPtr control, IntPtr cursor) { return Native.CustomSetCursorHandle(control, cursor); }
    public static int CustomSetRowCount(IntPtr control, int count) { return Native.CustomSetRowCount(control, count); }
    public static int CustomState(IntPtr control) { return Native.CustomState(control); }
    public static int CustomWidth(IntPtr control) { return Native.CustomWidth(control); }
    public static int DragEnable(IntPtr control, int on) { return Native.DragEnable(control, on); }
    public static int DragStart(IntPtr source, int format, string text, int actions) { return Native.DragStart(source, format, text, actions); }
    public static int DropAction() { return Native.DropAction(); }
    public static int DropEnable(IntPtr target, int formats) { return Native.DropEnable(target, formats); }
    public static int DropFormat() { return Native.DropFormat(); }
    public static int DropIndex() { return Native.DropIndex(); }
    public static IntPtr DropSource() { return Native.DropSource(); }
    public static string DropText() { return Text(Native.DropText()); }
    public static int DropX() { return Native.DropX(); }
    public static int DropY() { return Native.DropY(); }
    public static int EditorAppend(IntPtr editor, string text) { return Native.EditorAppend(editor, text); }
    public static IntPtr EditorCreate(IntPtr view, int x, int y, int width, int height, string text) { return Native.EditorCreate(view, x, y, width, height, text); }
    public static int EditorSetWrap(IntPtr editor, int on) { return Native.EditorSetWrap(editor, on); }
    public static int EventSetCallback(EventProc callback, IntPtr info) { return Native.EventSetCallback(Keep(callback), info); }
    public static IntPtr FontCreate(string family, int weight, float spacing, int flags) { return Native.FontCreate(family, weight, spacing, flags); }
    public static IntPtr FontFromMemory(IntPtr memory, int size, int weight, float spacing, int flags) { return Native.FontFromMemory(memory, size, weight, spacing, flags); }
    public static float FontTextHeight(IntPtr font, float size, string text, float width) { return Native.FontTextHeight(font, size, text, width); }
    public static float FontTextWidth(IntPtr font, float size, string text) { return Native.FontTextWidth(font, size, text); }
    public static IntPtr GroupCreate(IntPtr view, int x, int y, int width, int height, string text) { return Native.GroupCreate(view, x, y, width, height, text); }
    public static IntPtr ImageCreate(IntPtr view, int x, int y, int width, int height, IntPtr picture) { return Native.ImageCreate(view, x, y, width, height, picture); }
    public static int Init() { return Native.Init(); }
    public static IntPtr KnobCreate(IntPtr view, int x, int y, int width, int height, int minimum, int maximum) { return Native.KnobCreate(view, x, y, width, height, minimum, maximum); }
    public static IntPtr LabelCreate(IntPtr view, int x, int y, int width, int height, string text, int flags) { return Native.LabelCreate(view, x, y, width, height, text, flags); }
    public static int LastError() { return Native.LastError(); }
    public static int LayoutAdd(IntPtr layout, IntPtr control, int size, int grow) { return Native.LayoutAdd(layout, control, size, grow); }
    public static int LayoutFill(IntPtr layout, int margin) { return Native.LayoutFill(layout, margin); }
    public static int LayoutSpace(IntPtr layout, int size, int grow) { return Native.LayoutSpace(layout, size, grow); }
    public static int ListAdd(IntPtr list, string text) { return Native.ListAdd(list, text); }
    public static int ListClear(IntPtr list) { return Native.ListClear(list); }
    public static int ListCount(IntPtr list) { return Native.ListCount(list); }
    public static IntPtr ListCreate(IntPtr view, int x, int y, int width, int height) { return Native.ListCreate(view, x, y, width, height); }
    public static IntPtr ListGetData(IntPtr list, int index) { return Native.ListGetData(list, index); }
    public static string ListGetText(IntPtr list, int index) { return Text(Native.ListGetText(list, index)); }
    public static int ListInsert(IntPtr list, int index, string text) { return Native.ListInsert(list, index, text); }
    public static int ListIsSelected(IntPtr list, int index) { return Native.ListIsSelected(list, index); }
    public static int ListNextSelected(IntPtr list, int after) { return Native.ListNextSelected(list, after); }
    public static int ListRemove(IntPtr list, int index) { return Native.ListRemove(list, index); }
    public static int ListSelect(IntPtr list, int index, int selected) { return Native.ListSelect(list, index, selected); }
    public static int ListSelectedCount(IntPtr list) { return Native.ListSelectedCount(list); }
    public static int ListSetData(IntPtr list, int index, IntPtr value) { return Native.ListSetData(list, index, value); }
    public static int ListSetMultiSelect(IntPtr list, int on) { return Native.ListSetMultiSelect(list, on); }
    public static int ListSetPicture(IntPtr list, int index, IntPtr picture) { return Native.ListSetPicture(list, index, picture); }
    public static int ListSetText(IntPtr list, int index, string text) { return Native.ListSetText(list, index, text); }
    public static IntPtr MenuAdd(IntPtr menu, string text) { return Native.MenuAdd(menu, text); }
    public static IntPtr MenuAddSub(IntPtr menu, string text) { return Native.MenuAddSub(menu, text); }
    public static IntPtr MenuBarCreate(IntPtr view, int x, int y, int width, int height) { return Native.MenuBarCreate(view, x, y, width, height); }
    public static IntPtr MenuCreate(IntPtr view) { return Native.MenuCreate(view); }
    public static int MenuShow(IntPtr menu, IntPtr control) { return Native.MenuShow(menu, control); }
    public static IntPtr NumberFieldCreate(IntPtr view, int x, int y, int width, int height, int minimum, int maximum) { return Native.NumberFieldCreate(view, x, y, width, height, minimum, maximum); }
    public static int NumberFieldSetDecimals(IntPtr field, int decimals) { return Native.NumberFieldSetDecimals(field, decimals); }
    public static int NumberFieldSetStep(IntPtr field, int units) { return Native.NumberFieldSetStep(field, units); }
    public static int ObjectFree(IntPtr handle) { return Native.ObjectFree(handle); }
    public static IntPtr OptionCreate(IntPtr view, int x, int y, int width, int height, string text, IntPtr group) { return Native.OptionCreate(view, x, y, width, height, text, group); }
    public static int PaintBox(float x, float y, float width, float height, int color, float radius, float line) { return Native.PaintBox(x, y, width, height, color, radius, line); }
    public static int PaintCircle(float x, float y, float radius, int color, float line) { return Native.PaintCircle(x, y, radius, color, line); }
    public static int PaintClip(float x, float y, float width, float height) { return Native.PaintClip(x, y, width, height); }
    public static int PaintFocus() { return Native.PaintFocus(); }
    public static int PaintLine(float x1, float y1, float x2, float y2, int color, float width) { return Native.PaintLine(x1, y1, x2, y2, color, width); }
    public static int PaintPicture(float x, float y, float width, float height, IntPtr picture, int color, int alpha) { return Native.PaintPicture(x, y, width, height, picture, color, alpha); }
    public static int PaintSetFont(IntPtr font) { return Native.PaintSetFont(font); }
    public static int PaintText(float x, float y, float width, float height, string text, int color, int flags, float size) { return Native.PaintText(x, y, width, height, text, color, flags, size); }
    public static float PaintTextWidth(string text, int flags, float size) { return Native.PaintTextWidth(text, flags, size); }
    public static int PathArc(float x, float y, float radius, float start, float sweep) { return Native.PathArc(x, y, radius, start, sweep); }
    public static int PathClose() { return Native.PathClose(); }
    public static int PathCurve(float x1, float y1, float x2, float y2, float x, float y) { return Native.PathCurve(x1, y1, x2, y2, x, y); }
    public static int PathDash(float dash, float gap, float offset) { return Native.PathDash(dash, gap, offset); }
    public static int PathFill(int color) { return Native.PathFill(color); }
    public static int PathGradient(float x1, float y1, float x2, float y2, int color2) { return Native.PathGradient(x1, y1, x2, y2, color2); }
    public static int PathGradientColor(float position, int color) { return Native.PathGradientColor(position, color); }
    public static int PathGradientRadial(float x, float y, float radius, int color2) { return Native.PathGradientRadial(x, y, radius, color2); }
    public static int PathLine(float x, float y) { return Native.PathLine(x, y); }
    public static int PathMove(float x, float y) { return Native.PathMove(x, y); }
    public static int PathStroke(int color, float width) { return Native.PathStroke(color, width); }
    public static IntPtr PictureFromImage(IntPtr image) { return Native.PictureFromImage(image); }
    public static float PictureHeight(IntPtr picture) { return Native.PictureHeight(picture); }
    public static IntPtr PictureLoad(string file) { return Native.PictureLoad(file); }
    public static float PictureWidth(IntPtr picture) { return Native.PictureWidth(picture); }
    public static IntPtr ProgressCreate(IntPtr view, int x, int y, int width, int height, int minimum, int maximum) { return Native.ProgressCreate(view, x, y, width, height, minimum, maximum); }
    public static IntPtr RowCreate(IntPtr view, int gap) { return Native.RowCreate(view, gap); }
    public static IntPtr ScrollAreaCreate(IntPtr view, int x, int y, int width, int height) { return Native.ScrollAreaCreate(view, x, y, width, height); }
    public static int ScrollAreaSetHorizontal(IntPtr area, int on) { return Native.ScrollAreaSetHorizontal(area, on); }
    public static int Shutdown() { return Native.Shutdown(); }
    public static IntPtr SliderCreate(IntPtr view, int x, int y, int width, int height, int minimum, int maximum) { return Native.SliderCreate(view, x, y, width, height, minimum, maximum); }
    public static IntPtr SwitchCreate(IntPtr view, int x, int y, int width, int height, string text) { return Native.SwitchCreate(view, x, y, width, height, text); }
    public static int TableAddColumn(IntPtr table, string title, int width, int flags) { return Native.TableAddColumn(table, title, width, flags); }
    public static int TableColumnCount(IntPtr table) { return Native.TableColumnCount(table); }
    public static IntPtr TableCreate(IntPtr view, int x, int y, int width, int height) { return Native.TableCreate(view, x, y, width, height); }
    public static int TableGetColumnWidth(IntPtr table, int column) { return Native.TableGetColumnWidth(table, column); }
    public static string TableGetText(IntPtr table, int row, int column) { return Text(Native.TableGetText(table, row, column)); }
    public static int TableIsDescending(IntPtr table) { return Native.TableIsDescending(table); }
    public static int TableSetColumnTitle(IntPtr table, int column, string title) { return Native.TableSetColumnTitle(table, column, title); }
    public static int TableSetColumnWidth(IntPtr table, int column, int width) { return Native.TableSetColumnWidth(table, column, width); }
    public static int TableSetText(IntPtr table, int row, int column, string text) { return Native.TableSetText(table, row, column, text); }
    public static int TableSort(IntPtr table, int column, int descending) { return Native.TableSort(table, column, descending); }
    public static int TableSortedBy(IntPtr table) { return Native.TableSortedBy(table); }
    public static IntPtr TabsAdd(IntPtr tabs, string text) { return Native.TabsAdd(tabs, text); }
    public static int TabsCount(IntPtr tabs) { return Native.TabsCount(tabs); }
    public static IntPtr TabsCreate(IntPtr view, int x, int y, int width, int height) { return Native.TabsCreate(view, x, y, width, height); }
    public static int TabsGetIndex(IntPtr page) { return Native.TabsGetIndex(page); }
    public static IntPtr TabsGetPage(IntPtr tabs, int index) { return Native.TabsGetPage(tabs, index); }
    public static int TabsMove(IntPtr page, int index) { return Native.TabsMove(page, index); }
    public static int TabsSetClosable(IntPtr @object, int on) { return Native.TabsSetClosable(@object, on); }
    public static int TabsSetMovable(IntPtr tabs, int on) { return Native.TabsSetMovable(tabs, on); }
    public static IntPtr TextFieldCreate(IntPtr view, int x, int y, int width, int height, string text) { return Native.TextFieldCreate(view, x, y, width, height, text); }
    public static int TextFieldReplace(IntPtr field, string text) { return Native.TextFieldReplace(field, text); }
    public static int TextFieldSelect(IntPtr field, int start, int count) { return Native.TextFieldSelect(field, start, count); }
    public static int TextFieldSelectionLength(IntPtr field) { return Native.TextFieldSelectionLength(field); }
    public static int TextFieldSelectionStart(IntPtr field) { return Native.TextFieldSelectionStart(field); }
    public static int TextFieldSetFrame(IntPtr field, int on) { return Native.TextFieldSetFrame(field, on); }
    public static int TextFieldSetPassword(IntPtr field, int on) { return Native.TextFieldSetPassword(field, on); }
    public static int TextFieldSetReadOnly(IntPtr field, int on) { return Native.TextFieldSetReadOnly(field, on); }
    public static int ThemeBackground() { return Native.ThemeBackground(); }
    public static float ThemeContrast(int theme) { return Native.ThemeContrast(theme); }
    public static int ThemeGet() { return Native.ThemeGet(); }
    public static int ThemeGetColor(int index) { return Native.ThemeGetColor(index); }
    public static int ThemeHighContrast() { return Native.ThemeHighContrast(); }
    public static int ThemeIsDark() { return Native.ThemeIsDark(); }
    public static int ThemeSet(int theme) { return Native.ThemeSet(theme); }
    public static int ThemeSetColor(int theme, int index, int color) { return Native.ThemeSetColor(theme, index, color); }
    public static int ThemeTitleBar(IntPtr window) { return Native.ThemeTitleBar(window); }
    public static int Version() { return Native.Version(); }
    public static IntPtr ViewCreate(IntPtr parent, int x, int y, int width, int height) { return Native.ViewCreate(parent, x, y, width, height); }
    public static int ViewEnableZoom(IntPtr view, int on) { return Native.ViewEnableZoom(view, on); }
    public static IntPtr ViewGetFocus(IntPtr view) { return Native.ViewGetFocus(view); }
    public static int ViewGetZoom(IntPtr view) { return Native.ViewGetZoom(view); }
    public static int ViewResize(IntPtr view, int x, int y, int width, int height) { return Native.ViewResize(view, x, y, width, height); }
    public static int ViewSetAccessKeys(IntPtr view, int on) { return Native.ViewSetAccessKeys(view, on); }
    public static int ViewSetZoom(IntPtr view, int percent) { return Native.ViewSetZoom(view, percent); }
    public static IntPtr ViewWindow(IntPtr view) { return Native.ViewWindow(view); }

    // Was AsmUI aufruft, darf .NET nicht wegräumen
    static readonly HashSet<Delegate> kept = new HashSet<Delegate>();

    static T Keep<T>(T callback) where T : class
    {
        Delegate method = callback as Delegate;
        if (method != null) lock (kept) kept.Add(method);
        return callback;
    }

    // Texte gehören AsmUI, .NET bekommt eine Kopie
    static string Text(IntPtr text)
    {
        return text == IntPtr.Zero ? "" : Marshal.PtrToStringUni(text);
    }

    static class Native
    {
        const string Dll = "asmui.dll";

        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_AnimationEnable")]
        public static extern int AnimationEnable(int on);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_AnimationIsActive")]
        public static extern int AnimationIsActive();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ButtonCreate")]
        public static extern IntPtr ButtonCreate(IntPtr view, int x, int y, int width, int height, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_CheckboxCreate")]
        public static extern IntPtr CheckboxCreate(IntPtr view, int x, int y, int width, int height, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ColumnCreate")]
        public static extern IntPtr ColumnCreate(IntPtr view, int gap);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ComboCreate")]
        public static extern IntPtr ComboCreate(IntPtr view, int x, int y, int width, int height);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlEnable")]
        public static extern int ControlEnable(IntPtr control, int enabled);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlFocus")]
        public static extern int ControlFocus(IntPtr control);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlGetHeight")]
        public static extern int ControlGetHeight(IntPtr control);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlGetScrollX")]
        public static extern int ControlGetScrollX(IntPtr control);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlGetText")]
        public static extern IntPtr ControlGetText(IntPtr control);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlGetValue")]
        public static extern int ControlGetValue(IntPtr control);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlGetVisible")]
        public static extern int ControlGetVisible(IntPtr control);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlGetWidth")]
        public static extern int ControlGetWidth(IntPtr control);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlGetX")]
        public static extern int ControlGetX(IntPtr control);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlGetY")]
        public static extern int ControlGetY(IntPtr control);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlResize")]
        public static extern int ControlResize(IntPtr control, int x, int y, int width, int height);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlReveal")]
        public static extern int ControlReveal(IntPtr control);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlSetAccessibleHeading")]
        public static extern int ControlSetAccessibleHeading(IntPtr control, int level);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlSetAccessibleLandmark")]
        public static extern int ControlSetAccessibleLandmark(IntPtr control, int landmark);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlSetAccessibleLive")]
        public static extern int ControlSetAccessibleLive(IntPtr control, int mode);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlSetAccessibleName")]
        public static extern int ControlSetAccessibleName(IntPtr control, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlSetFont")]
        public static extern int ControlSetFont(IntPtr control, IntPtr font, float size);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlSetPicture")]
        public static extern int ControlSetPicture(IntPtr control, IntPtr picture);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlSetRange")]
        public static extern int ControlSetRange(IntPtr control, int minimum, int maximum);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlSetScrollX")]
        public static extern int ControlSetScrollX(IntPtr control, int value);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlSetText")]
        public static extern int ControlSetText(IntPtr control, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlSetTooltip")]
        public static extern int ControlSetTooltip(IntPtr control, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlSetValue")]
        public static extern int ControlSetValue(IntPtr control, int value);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ControlShow")]
        public static extern int ControlShow(IntPtr control, int visible);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_CustomChange")]
        public static extern int CustomChange(IntPtr control, int value);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_CustomClick")]
        public static extern int CustomClick(IntPtr control);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_CustomCreate")]
        public static extern IntPtr CustomCreate(IntPtr view, int x, int y, int width, int height, string text, int role, CustomProc callback, IntPtr info);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_CustomHeight")]
        public static extern int CustomHeight(IntPtr control);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_CustomInfo")]
        public static extern IntPtr CustomInfo(IntPtr control);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_CustomRedraw")]
        public static extern int CustomRedraw(IntPtr control);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_CustomRow")]
        public static extern int CustomRow(string text, float x, float y, float width, float height);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_CustomSetCursor")]
        public static extern int CustomSetCursor(IntPtr control, int cursor);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_CustomSetCursorHandle")]
        public static extern int CustomSetCursorHandle(IntPtr control, IntPtr cursor);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_CustomSetRowCount")]
        public static extern int CustomSetRowCount(IntPtr control, int count);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_CustomState")]
        public static extern int CustomState(IntPtr control);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_CustomWidth")]
        public static extern int CustomWidth(IntPtr control);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_DragEnable")]
        public static extern int DragEnable(IntPtr control, int on);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_DragStart")]
        public static extern int DragStart(IntPtr source, int format, string text, int actions);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_DropAction")]
        public static extern int DropAction();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_DropEnable")]
        public static extern int DropEnable(IntPtr target, int formats);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_DropFormat")]
        public static extern int DropFormat();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_DropIndex")]
        public static extern int DropIndex();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_DropSource")]
        public static extern IntPtr DropSource();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_DropText")]
        public static extern IntPtr DropText();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_DropX")]
        public static extern int DropX();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_DropY")]
        public static extern int DropY();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_EditorAppend")]
        public static extern int EditorAppend(IntPtr editor, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_EditorCreate")]
        public static extern IntPtr EditorCreate(IntPtr view, int x, int y, int width, int height, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_EditorSetWrap")]
        public static extern int EditorSetWrap(IntPtr editor, int on);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_EventSetCallback")]
        public static extern int EventSetCallback(EventProc callback, IntPtr info);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_FontCreate")]
        public static extern IntPtr FontCreate(string family, int weight, float spacing, int flags);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_FontFromMemory")]
        public static extern IntPtr FontFromMemory(IntPtr memory, int size, int weight, float spacing, int flags);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_FontTextHeight")]
        public static extern float FontTextHeight(IntPtr font, float size, string text, float width);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_FontTextWidth")]
        public static extern float FontTextWidth(IntPtr font, float size, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_GroupCreate")]
        public static extern IntPtr GroupCreate(IntPtr view, int x, int y, int width, int height, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ImageCreate")]
        public static extern IntPtr ImageCreate(IntPtr view, int x, int y, int width, int height, IntPtr picture);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_Init")]
        public static extern int Init();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_KnobCreate")]
        public static extern IntPtr KnobCreate(IntPtr view, int x, int y, int width, int height, int minimum, int maximum);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_LabelCreate")]
        public static extern IntPtr LabelCreate(IntPtr view, int x, int y, int width, int height, string text, int flags);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_LastError")]
        public static extern int LastError();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_LayoutAdd")]
        public static extern int LayoutAdd(IntPtr layout, IntPtr control, int size, int grow);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_LayoutFill")]
        public static extern int LayoutFill(IntPtr layout, int margin);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_LayoutSpace")]
        public static extern int LayoutSpace(IntPtr layout, int size, int grow);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ListAdd")]
        public static extern int ListAdd(IntPtr list, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ListClear")]
        public static extern int ListClear(IntPtr list);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ListCount")]
        public static extern int ListCount(IntPtr list);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ListCreate")]
        public static extern IntPtr ListCreate(IntPtr view, int x, int y, int width, int height);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ListGetData")]
        public static extern IntPtr ListGetData(IntPtr list, int index);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ListGetText")]
        public static extern IntPtr ListGetText(IntPtr list, int index);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ListInsert")]
        public static extern int ListInsert(IntPtr list, int index, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ListIsSelected")]
        public static extern int ListIsSelected(IntPtr list, int index);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ListNextSelected")]
        public static extern int ListNextSelected(IntPtr list, int after);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ListRemove")]
        public static extern int ListRemove(IntPtr list, int index);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ListSelect")]
        public static extern int ListSelect(IntPtr list, int index, int selected);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ListSelectedCount")]
        public static extern int ListSelectedCount(IntPtr list);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ListSetData")]
        public static extern int ListSetData(IntPtr list, int index, IntPtr value);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ListSetMultiSelect")]
        public static extern int ListSetMultiSelect(IntPtr list, int on);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ListSetPicture")]
        public static extern int ListSetPicture(IntPtr list, int index, IntPtr picture);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ListSetText")]
        public static extern int ListSetText(IntPtr list, int index, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_MenuAdd")]
        public static extern IntPtr MenuAdd(IntPtr menu, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_MenuAddSub")]
        public static extern IntPtr MenuAddSub(IntPtr menu, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_MenuBarCreate")]
        public static extern IntPtr MenuBarCreate(IntPtr view, int x, int y, int width, int height);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_MenuCreate")]
        public static extern IntPtr MenuCreate(IntPtr view);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_MenuShow")]
        public static extern int MenuShow(IntPtr menu, IntPtr control);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_NumberFieldCreate")]
        public static extern IntPtr NumberFieldCreate(IntPtr view, int x, int y, int width, int height, int minimum, int maximum);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_NumberFieldSetDecimals")]
        public static extern int NumberFieldSetDecimals(IntPtr field, int decimals);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_NumberFieldSetStep")]
        public static extern int NumberFieldSetStep(IntPtr field, int units);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ObjectFree")]
        public static extern int ObjectFree(IntPtr handle);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_OptionCreate")]
        public static extern IntPtr OptionCreate(IntPtr view, int x, int y, int width, int height, string text, IntPtr group);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PaintBox")]
        public static extern int PaintBox(float x, float y, float width, float height, int color, float radius, float line);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PaintCircle")]
        public static extern int PaintCircle(float x, float y, float radius, int color, float line);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PaintClip")]
        public static extern int PaintClip(float x, float y, float width, float height);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PaintFocus")]
        public static extern int PaintFocus();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PaintLine")]
        public static extern int PaintLine(float x1, float y1, float x2, float y2, int color, float width);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PaintPicture")]
        public static extern int PaintPicture(float x, float y, float width, float height, IntPtr picture, int color, int alpha);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PaintSetFont")]
        public static extern int PaintSetFont(IntPtr font);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PaintText")]
        public static extern int PaintText(float x, float y, float width, float height, string text, int color, int flags, float size);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PaintTextWidth")]
        public static extern float PaintTextWidth(string text, int flags, float size);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PathArc")]
        public static extern int PathArc(float x, float y, float radius, float start, float sweep);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PathClose")]
        public static extern int PathClose();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PathCurve")]
        public static extern int PathCurve(float x1, float y1, float x2, float y2, float x, float y);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PathDash")]
        public static extern int PathDash(float dash, float gap, float offset);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PathFill")]
        public static extern int PathFill(int color);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PathGradient")]
        public static extern int PathGradient(float x1, float y1, float x2, float y2, int color2);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PathGradientColor")]
        public static extern int PathGradientColor(float position, int color);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PathGradientRadial")]
        public static extern int PathGradientRadial(float x, float y, float radius, int color2);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PathLine")]
        public static extern int PathLine(float x, float y);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PathMove")]
        public static extern int PathMove(float x, float y);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PathStroke")]
        public static extern int PathStroke(int color, float width);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PictureFromImage")]
        public static extern IntPtr PictureFromImage(IntPtr image);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PictureHeight")]
        public static extern float PictureHeight(IntPtr picture);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PictureLoad")]
        public static extern IntPtr PictureLoad(string file);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_PictureWidth")]
        public static extern float PictureWidth(IntPtr picture);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ProgressCreate")]
        public static extern IntPtr ProgressCreate(IntPtr view, int x, int y, int width, int height, int minimum, int maximum);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_RowCreate")]
        public static extern IntPtr RowCreate(IntPtr view, int gap);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ScrollAreaCreate")]
        public static extern IntPtr ScrollAreaCreate(IntPtr view, int x, int y, int width, int height);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ScrollAreaSetHorizontal")]
        public static extern int ScrollAreaSetHorizontal(IntPtr area, int on);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_Shutdown")]
        public static extern int Shutdown();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_SliderCreate")]
        public static extern IntPtr SliderCreate(IntPtr view, int x, int y, int width, int height, int minimum, int maximum);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_SwitchCreate")]
        public static extern IntPtr SwitchCreate(IntPtr view, int x, int y, int width, int height, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TableAddColumn")]
        public static extern int TableAddColumn(IntPtr table, string title, int width, int flags);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TableColumnCount")]
        public static extern int TableColumnCount(IntPtr table);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TableCreate")]
        public static extern IntPtr TableCreate(IntPtr view, int x, int y, int width, int height);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TableGetColumnWidth")]
        public static extern int TableGetColumnWidth(IntPtr table, int column);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TableGetText")]
        public static extern IntPtr TableGetText(IntPtr table, int row, int column);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TableIsDescending")]
        public static extern int TableIsDescending(IntPtr table);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TableSetColumnTitle")]
        public static extern int TableSetColumnTitle(IntPtr table, int column, string title);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TableSetColumnWidth")]
        public static extern int TableSetColumnWidth(IntPtr table, int column, int width);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TableSetText")]
        public static extern int TableSetText(IntPtr table, int row, int column, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TableSort")]
        public static extern int TableSort(IntPtr table, int column, int descending);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TableSortedBy")]
        public static extern int TableSortedBy(IntPtr table);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TabsAdd")]
        public static extern IntPtr TabsAdd(IntPtr tabs, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TabsCount")]
        public static extern int TabsCount(IntPtr tabs);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TabsCreate")]
        public static extern IntPtr TabsCreate(IntPtr view, int x, int y, int width, int height);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TabsGetIndex")]
        public static extern int TabsGetIndex(IntPtr page);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TabsGetPage")]
        public static extern IntPtr TabsGetPage(IntPtr tabs, int index);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TabsMove")]
        public static extern int TabsMove(IntPtr page, int index);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TabsSetClosable")]
        public static extern int TabsSetClosable(IntPtr @object, int on);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TabsSetMovable")]
        public static extern int TabsSetMovable(IntPtr tabs, int on);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TextFieldCreate")]
        public static extern IntPtr TextFieldCreate(IntPtr view, int x, int y, int width, int height, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TextFieldReplace")]
        public static extern int TextFieldReplace(IntPtr field, string text);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TextFieldSelect")]
        public static extern int TextFieldSelect(IntPtr field, int start, int count);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TextFieldSelectionLength")]
        public static extern int TextFieldSelectionLength(IntPtr field);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TextFieldSelectionStart")]
        public static extern int TextFieldSelectionStart(IntPtr field);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TextFieldSetFrame")]
        public static extern int TextFieldSetFrame(IntPtr field, int on);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TextFieldSetPassword")]
        public static extern int TextFieldSetPassword(IntPtr field, int on);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_TextFieldSetReadOnly")]
        public static extern int TextFieldSetReadOnly(IntPtr field, int on);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ThemeBackground")]
        public static extern int ThemeBackground();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ThemeContrast")]
        public static extern float ThemeContrast(int theme);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ThemeGet")]
        public static extern int ThemeGet();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ThemeGetColor")]
        public static extern int ThemeGetColor(int index);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ThemeHighContrast")]
        public static extern int ThemeHighContrast();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ThemeIsDark")]
        public static extern int ThemeIsDark();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ThemeSet")]
        public static extern int ThemeSet(int theme);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ThemeSetColor")]
        public static extern int ThemeSetColor(int theme, int index, int color);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ThemeTitleBar")]
        public static extern int ThemeTitleBar(IntPtr window);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_Version")]
        public static extern int Version();
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ViewCreate")]
        public static extern IntPtr ViewCreate(IntPtr parent, int x, int y, int width, int height);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ViewEnableZoom")]
        public static extern int ViewEnableZoom(IntPtr view, int on);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ViewGetFocus")]
        public static extern IntPtr ViewGetFocus(IntPtr view);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ViewGetZoom")]
        public static extern int ViewGetZoom(IntPtr view);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ViewResize")]
        public static extern int ViewResize(IntPtr view, int x, int y, int width, int height);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ViewSetAccessKeys")]
        public static extern int ViewSetAccessKeys(IntPtr view, int on);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ViewSetZoom")]
        public static extern int ViewSetZoom(IntPtr view, int percent);
        [DllImport(Dll, CharSet = CharSet.Unicode, ExactSpelling = true, EntryPoint = "AUI_ViewWindow")]
        public static extern IntPtr ViewWindow(IntPtr view);
    }
}
