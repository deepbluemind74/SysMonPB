/* asmui.h - AsmUI 1.7.0 für C und C++, Windows x64

   Erzeugt von tools\Build.ps1. Jede Funktion heißt wie in Referenz.md, statt AUI::ButtonCreate() also
   AUI_ButtonCreate(), jede Konstante ebenso: AUI_Event_Click statt AUI::#Event_Click. Was für andere Sprachen anders
   ist, steht dort unter "Andere Sprachen".

   Linken mit asmui.lib oder, bei MinGW, direkt mit asmui.dll. */

#ifndef ASMUI_H
#define ASMUI_H

#include <stddef.h>
#include <stdint.h>

#define AUI_VERSION 10700 /* muss zu AUI_Version() passen */

#define AUI_ErrorCode_None 0 /* alles in Ordnung */
#define AUI_ErrorCode_NotInitialized 1 /* Init() fehlt */
#define AUI_ErrorCode_AlreadyInitialized 2 /* zweites Init() ohne Shutdown() */
#define AUI_ErrorCode_WrongThread 3 /* nicht der Thread, der Init() aufgerufen hat */
#define AUI_ErrorCode_InvalidHandle 4 /* Handle war nie gültig oder ist freigegeben */
#define AUI_ErrorCode_WrongType 5 /* Handle gehört zu einem anderen Objekttyp */
#define AUI_ErrorCode_OutOfMemory 6 /* Speicher reicht nicht, oder es passt nichts mehr hinein */
#define AUI_ErrorCode_System 7 /* eine Windows-Funktion ist fehlgeschlagen */
#define AUI_ErrorCode_InvalidWindow 8 /* das übergebene Fensterhandle gibt es nicht */
#define AUI_ErrorCode_NotFocusable 9 /* Control oder Fenster nimmt den Fokus gerade nicht an */
#define AUI_ErrorCode_TextTooLong 10 /* zu viel für ein Textfeld (32767 Zeichen) oder einen Editor */
#define AUI_ErrorCode_LayoutConflict 11 /* passt nicht in dieses Layout, siehe LayoutAdd() */
#define AUI_ErrorCode_Busy 12 /* ViewCreate(), ObjectFree() oder Shutdown() läuft noch */
#define AUI_ErrorCode_FileNotFound 13 /* Datei fehlt oder ist nicht lesbar */
#define AUI_ErrorCode_InvalidSvg 14 /* kein gültiges SVG */
#define AUI_ErrorCode_PictureTooBig 15 /* mehr Punkte, Elemente, Text, Schachtelung oder Pixel, als AsmUI zeichnet */
#define AUI_ErrorCode_NameNotFound 16 /* die Oberfläche hat kein Control mit diesem Namen */
#define AUI_ErrorCode_WrongView 17 /* die Gruppe des Optionsfelds liegt in einer anderen View */
#define AUI_ErrorCode_InvalidIndex 18 /* diesen Eintrag, diese Reihe oder diese Stelle gibt es nicht */
#define AUI_ErrorCode_InvalidColor 19 /* diese Farbe gibt es im Design nicht, oder ihr Wert ist ungültig */
#define AUI_ErrorCode_InvalidCallback 20 /* CustomCreate() bekam nicht die Adresse einer Prozedur */
#define AUI_ErrorCode_NotPainting 21 /* Paint- und Path-Funktionen gehen nur während AUI_Custom_Paint */
#define AUI_ErrorCode_WrongVersion 22 /* asmui_svg.dll und asmui.dll stammen aus verschiedenen Versionen */
#define AUI_ErrorCode_InvalidPicture 23 /* kein Bild, das sich lesen lässt, oder abgeschnitten */
#define AUI_ErrorCode_NotAsked 24 /* CustomRow() geht nur während AUI_Custom_Row */
#define AUI_ErrorCode_InvalidFont 25 /* keine Schrift, die sich lesen lässt, oder abgeschnitten */
#define AUI_Event_Click 1 /* Button oder Menüeintrag betätigt, Doppelklick oder Eingabetaste auf einer Zeile */
#define AUI_Event_Change 2 /* der Benutzer hat Wert oder Text geändert */
#define AUI_Event_Theme 3 /* Windows hat andere Farben, handle ist eine View */
#define AUI_Event_Sort 4 /* der Benutzer hat eine Tabelle sortiert */
#define AUI_Event_Zoom 5 /* der Benutzer hat ein Diagramm vergrößert oder verschoben oder den Zoom einer View geändert */
#define AUI_Event_Close 6 /* der Benutzer will eine Seite schließen, handle ist die Seite */
#define AUI_Event_Move 7 /* der Benutzer hat einen Reiter verschoben, handle ist seine Seite */
#define AUI_Event_Drop 8 /* der Benutzer hat etwas abgelegt, handle ist das Ziel */
#define AUI_Event_Drag 9 /* der Benutzer will etwas ziehen, handle ist die Quelle */
#define AUI_Landmark_None 0 /* kein Bereich */
#define AUI_Landmark_Main 1 /* Hauptteil, davon nur einer je Fenster */
#define AUI_Landmark_Navigation 2 /* Navigation */
#define AUI_Landmark_Search 3 /* Suche */
#define AUI_Landmark_Form 4 /* Formular */
#define AUI_Landmark_Region 5 /* ein anderer, ihn beschreibt sein Name */
#define AUI_Live_Off 0 /* nur auf Nachfrage vorlesen */
#define AUI_Live_Polite 1 /* vorlesen, sobald der Screenreader mit seinem Satz fertig ist */
#define AUI_Live_Assertive 2 /* sofort, nur für Dringendes */
#define AUI_Font_Italic 1 /* kursiv */
#define AUI_Font_Tabular 2 /* alle Ziffern gleich breit, für Zahlen untereinander und laufende Uhren */
#define AUI_Label_Left 0 /* linksbündig */
#define AUI_Label_Right 1 /* rechtsbündig */
#define AUI_Label_Center 2 /* zentriert */
#define AUI_Label_Wrap 16 /* mehrzeilig ab der Oberkante, sonst senkrecht mittig */
#define AUI_Role_General 0 /* nimmt Fokus und Eingaben an, bedient wird es nur von der Prozedur */
#define AUI_Role_Button 1 /* Maus, Leertaste und Eingabetaste melden AUI_Event_Click */
#define AUI_Role_Switch 2 /* Maus und Leertaste wechseln den Wert zwischen 0 und 1 */
#define AUI_Role_Slider 3 /* Wert mit Bereich, Tasten und Mausrad wirken wie beim Slider */
#define AUI_Role_Progress 4 /* Wert mit Bereich, nur Anzeige ohne Fokus und Maus */
#define AUI_Role_Image 5 /* nur Anzeige ohne Fokus und Maus */
#define AUI_Role_Text 6 /* nur Anzeige ohne Fokus und Maus, für Screenreader Text statt Bild */
#define AUI_Role_List 7 /* Liste mit Zeilen, der Wert ist die gewählte Zeile, -1 = keine */
#define AUI_Custom_Paint 1 /* zeichnen, X und Y sind Breite und Höhe */
#define AUI_Custom_MouseDown 2 /* linke Maustaste gedrückt */
#define AUI_Custom_MouseMove 3 /* Maus bewegt, Value = 1, solange die Taste unten ist, sonst 0 */
#define AUI_Custom_MouseUp 4 /* losgelassen, Value = 1, wenn die Maus noch über dem Control steht */
#define AUI_Custom_MouseCancel 5 /* kommt statt AUI_Custom_MouseUp, wenn etwas dazwischenkam */
#define AUI_Custom_MouseWheel 6 /* Value = Drehung, 120 je Raste, positiv nach oben */
#define AUI_Custom_KeyDown 7 /* Value = Taste, zum Beispiel AUI_VK_LEFT */
#define AUI_Custom_KeyUp 8 /* ebenso, auch wenn die Taste schon woanders gedrückt wurde */
#define AUI_Custom_Char 9 /* Value = getipptes Zeichen */
#define AUI_Custom_Free 10 /* das Control ist freigegeben, jetzt darf auch *Info weg */
#define AUI_Custom_RightDown 11 /* rechte Maustaste gedrückt; nur bei 1 folgt AUI_Custom_RightUp */
#define AUI_Custom_RightUp 12 /* losgelassen, Value wie bei AUI_Custom_MouseUp; bei 0 folgt AUI_Custom_Menu */
#define AUI_Custom_Menu 13 /* Kontextmenü gewünscht: Value = 0 mit der Maus, 1 mit der Tastatur */
#define AUI_Custom_Row 14 /* nur AUI_Role_List: Was steht in Zeile Value? Die Antwort gibt CustomRow() */
#define AUI_Custom_RowShow 15 /* nur AUI_Role_List: Zeile Value soll in den sichtbaren Teil rollen */
#define AUI_Custom_DoubleClick 16 /* Doppelklick mit links, kommt nach dem zweiten AUI_Custom_MouseDown */
#define AUI_State_Hover 1 /* die Maus steht darüber */
#define AUI_State_Pressed 2 /* gedrückt, mit der Maus oder der Leertaste */
#define AUI_State_Focused 4 /* hat den Tastaturfokus */
#define AUI_State_Disabled 8 /* gesperrt */
#define AUI_Cursor_Arrow 0 /* Pfeil, so ist es am Anfang */
#define AUI_Cursor_Hand 1 /* Hand wie über einem Link */
#define AUI_Cursor_Text 2 /* Strich wie in einem Textfeld */
#define AUI_Cursor_Cross 3 /* Fadenkreuz */
#define AUI_Cursor_SizeX 4 /* Doppelpfeil waagerecht */
#define AUI_Cursor_SizeY 5 /* Doppelpfeil senkrecht */
#define AUI_Cursor_Move 6 /* Pfeile in alle vier Richtungen */
#define AUI_Cursor_Forbidden 7 /* hier geht es nicht */
#define AUI_Cursor_Wait 8 /* bitte warten */
#define AUI_Cursor_Help 9 /* Pfeil mit Fragezeichen */
#define AUI_Text_Left 0 /* linksbündig */
#define AUI_Text_Right 1 /* rechtsbündig */
#define AUI_Text_Center 2 /* zentriert */
#define AUI_Text_Top 4 /* oben, sonst senkrecht mittig */
#define AUI_Text_Bottom 8 /* unten */
#define AUI_Text_Wrap 16 /* mehrzeilig */
#define AUI_Text_Bold 32 /* fett */
#define AUI_Column_Left 0 /* linksbündig */
#define AUI_Column_Right 1 /* rechtsbündig */
#define AUI_Column_Center 2 /* zentriert */
#define AUI_Column_Number 4 /* nach Zahlen sortieren, sonst nach Text */
#define AUI_Column_Unsorted 16 /* ein Klick auf die Überschrift sortiert nicht */
#define AUI_Theme_Light 0 /* Hintergrund wie die Fenster von Windows */
#define AUI_Theme_Dark 1 /* heller Text auf dunklem Grund */
#define AUI_Theme_System 2 /* hell oder dunkel, wie in Windows für Apps eingestellt */
#define AUI_Palette_Background 0 /* Hintergrund der Views */
#define AUI_Palette_Surface 1 /* Flächen, zum Beispiel von Buttons */
#define AUI_Palette_Field 2 /* Textfelder, Listen, Menüs und Tooltips */
#define AUI_Palette_Text 3 /* Schrift */
#define AUI_Palette_Border 4 /* Rahmen */
#define AUI_Palette_Accent 5 /* Haken, Fortschritt, Auswahl und Fokus */
#define AUI_Palette_AccentText 6 /* Schrift auf der Akzentfarbe, nur für ThemeGetColor() */
#define AUI_Palette_DisabledText 7 /* gesperrte Schrift, nur für ThemeGetColor() */
#define AUI_Palette_Default 16777216 /* Wert für ThemeSetColor(): die Farbe von AsmUI */
#define AUI_Palette_System 33554432 /* Wert für ThemeSetColor(): die Akzentfarbe von Windows */
#define AUI_Drop_Text 1 /* Text */
#define AUI_Drop_Files 2 /* Dateien und Ordner */
#define AUI_Drop_Private 4 /* Daten nur für das eigene Programm, andere nehmen sie nicht an */
#define AUI_Drag_None 0 /* nichts, der Benutzer hat abgebrochen */
#define AUI_Drag_Copy 1 /* kopieren */
#define AUI_Drag_Move 2 /* verschieben */

#ifdef __cplusplus
extern "C" {
#endif

/* Bekommt die Ereignisse, siehe AUI_EventSetCallback(). window ist das Fenster, in dem die View liegt,
   event = AUI_Event_..., handle = Control oder View, info = der Wert aus AUI_EventSetCallback() */
typedef void (*AUI_EventProc)(intptr_t window, int32_t event, intptr_t handle, intptr_t info);

/* Ein eigenes Control, siehe AUI_CustomCreate(). message = AUI_Custom_... */
typedef int32_t (*AUI_CustomProc)(intptr_t control, intptr_t info, int32_t message, int32_t value, float x, float y);

/* intptr_t steht für Handles, Fenster (HWND) und Zeiger. Texte sind UTF-16 mit einer Null am Ende. Was AUI_...GetText()
   und AUI_DropText() liefern, gehört AsmUI und gilt bis zur nächsten Änderung, bei einem Fehler ist es NULL. */
__declspec(dllimport) int32_t AUI_AnimationEnable(int32_t on);
__declspec(dllimport) int32_t AUI_AnimationIsActive(void);
__declspec(dllimport) intptr_t AUI_ButtonCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height, const wchar_t *text);
__declspec(dllimport) intptr_t AUI_CheckboxCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height, const wchar_t *text);
__declspec(dllimport) intptr_t AUI_ColumnCreate(intptr_t view, int32_t gap);
__declspec(dllimport) intptr_t AUI_ComboCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height);
__declspec(dllimport) int32_t AUI_ControlEnable(intptr_t control, int32_t enabled);
__declspec(dllimport) int32_t AUI_ControlFocus(intptr_t control);
__declspec(dllimport) int32_t AUI_ControlGetHeight(intptr_t control);
__declspec(dllimport) int32_t AUI_ControlGetScrollX(intptr_t control);
__declspec(dllimport) const wchar_t *AUI_ControlGetText(intptr_t control);
__declspec(dllimport) int32_t AUI_ControlGetValue(intptr_t control);
__declspec(dllimport) int32_t AUI_ControlGetVisible(intptr_t control);
__declspec(dllimport) int32_t AUI_ControlGetWidth(intptr_t control);
__declspec(dllimport) int32_t AUI_ControlGetX(intptr_t control);
__declspec(dllimport) int32_t AUI_ControlGetY(intptr_t control);
__declspec(dllimport) int32_t AUI_ControlResize(intptr_t control, int32_t x, int32_t y, int32_t width, int32_t height);
__declspec(dllimport) int32_t AUI_ControlReveal(intptr_t control);
__declspec(dllimport) int32_t AUI_ControlSetAccessibleHeading(intptr_t control, int32_t level);
__declspec(dllimport) int32_t AUI_ControlSetAccessibleLandmark(intptr_t control, int32_t landmark);
__declspec(dllimport) int32_t AUI_ControlSetAccessibleLive(intptr_t control, int32_t mode);
__declspec(dllimport) int32_t AUI_ControlSetAccessibleName(intptr_t control, const wchar_t *text);
__declspec(dllimport) int32_t AUI_ControlSetFont(intptr_t control, intptr_t font, float size);
__declspec(dllimport) int32_t AUI_ControlSetPicture(intptr_t control, intptr_t picture);
__declspec(dllimport) int32_t AUI_ControlSetRange(intptr_t control, int32_t minimum, int32_t maximum);
__declspec(dllimport) int32_t AUI_ControlSetScrollX(intptr_t control, int32_t value);
__declspec(dllimport) int32_t AUI_ControlSetText(intptr_t control, const wchar_t *text);
__declspec(dllimport) int32_t AUI_ControlSetTooltip(intptr_t control, const wchar_t *text);
__declspec(dllimport) int32_t AUI_ControlSetValue(intptr_t control, int32_t value);
__declspec(dllimport) int32_t AUI_ControlShow(intptr_t control, int32_t visible);
__declspec(dllimport) int32_t AUI_CustomChange(intptr_t control, int32_t value);
__declspec(dllimport) int32_t AUI_CustomClick(intptr_t control);
__declspec(dllimport) intptr_t AUI_CustomCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height, const wchar_t *text, int32_t role, AUI_CustomProc callback, intptr_t info);
__declspec(dllimport) int32_t AUI_CustomHeight(intptr_t control);
__declspec(dllimport) intptr_t AUI_CustomInfo(intptr_t control);
__declspec(dllimport) int32_t AUI_CustomRedraw(intptr_t control);
__declspec(dllimport) int32_t AUI_CustomRow(const wchar_t *text, float x, float y, float width, float height);
__declspec(dllimport) int32_t AUI_CustomSetCursor(intptr_t control, int32_t cursor);
__declspec(dllimport) int32_t AUI_CustomSetCursorHandle(intptr_t control, intptr_t cursor);
__declspec(dllimport) int32_t AUI_CustomSetRowCount(intptr_t control, int32_t count);
__declspec(dllimport) int32_t AUI_CustomState(intptr_t control);
__declspec(dllimport) int32_t AUI_CustomWidth(intptr_t control);
__declspec(dllimport) int32_t AUI_DragEnable(intptr_t control, int32_t on);
__declspec(dllimport) int32_t AUI_DragStart(intptr_t source, int32_t format, const wchar_t *text, int32_t actions);
__declspec(dllimport) int32_t AUI_DropAction(void);
__declspec(dllimport) int32_t AUI_DropEnable(intptr_t target, int32_t formats);
__declspec(dllimport) int32_t AUI_DropFormat(void);
__declspec(dllimport) int32_t AUI_DropIndex(void);
__declspec(dllimport) intptr_t AUI_DropSource(void);
__declspec(dllimport) const wchar_t *AUI_DropText(void);
__declspec(dllimport) int32_t AUI_DropX(void);
__declspec(dllimport) int32_t AUI_DropY(void);
__declspec(dllimport) int32_t AUI_EditorAppend(intptr_t editor, const wchar_t *text);
__declspec(dllimport) intptr_t AUI_EditorCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height, const wchar_t *text);
__declspec(dllimport) int32_t AUI_EditorSetWrap(intptr_t editor, int32_t on);
__declspec(dllimport) int32_t AUI_EventSetCallback(AUI_EventProc callback, intptr_t info);
__declspec(dllimport) intptr_t AUI_FontCreate(const wchar_t *family, int32_t weight, float spacing, int32_t flags);
__declspec(dllimport) intptr_t AUI_FontFromMemory(intptr_t memory, int32_t size, int32_t weight, float spacing, int32_t flags);
__declspec(dllimport) float AUI_FontTextHeight(intptr_t font, float size, const wchar_t *text, float width);
__declspec(dllimport) float AUI_FontTextWidth(intptr_t font, float size, const wchar_t *text);
__declspec(dllimport) intptr_t AUI_GroupCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height, const wchar_t *text);
__declspec(dllimport) intptr_t AUI_ImageCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height, intptr_t picture);
__declspec(dllimport) int32_t AUI_Init(void);
__declspec(dllimport) intptr_t AUI_KnobCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height, int32_t minimum, int32_t maximum);
__declspec(dllimport) intptr_t AUI_LabelCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height, const wchar_t *text, int32_t flags);
__declspec(dllimport) int32_t AUI_LastError(void);
__declspec(dllimport) int32_t AUI_LayoutAdd(intptr_t layout, intptr_t control, int32_t size, int32_t grow);
__declspec(dllimport) int32_t AUI_LayoutFill(intptr_t layout, int32_t margin);
__declspec(dllimport) int32_t AUI_LayoutSpace(intptr_t layout, int32_t size, int32_t grow);
__declspec(dllimport) int32_t AUI_ListAdd(intptr_t list, const wchar_t *text);
__declspec(dllimport) int32_t AUI_ListClear(intptr_t list);
__declspec(dllimport) int32_t AUI_ListCount(intptr_t list);
__declspec(dllimport) intptr_t AUI_ListCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height);
__declspec(dllimport) intptr_t AUI_ListGetData(intptr_t list, int32_t index);
__declspec(dllimport) const wchar_t *AUI_ListGetText(intptr_t list, int32_t index);
__declspec(dllimport) int32_t AUI_ListInsert(intptr_t list, int32_t index, const wchar_t *text);
__declspec(dllimport) int32_t AUI_ListIsSelected(intptr_t list, int32_t index);
__declspec(dllimport) int32_t AUI_ListNextSelected(intptr_t list, int32_t after);
__declspec(dllimport) int32_t AUI_ListRemove(intptr_t list, int32_t index);
__declspec(dllimport) int32_t AUI_ListSelect(intptr_t list, int32_t index, int32_t selected);
__declspec(dllimport) int32_t AUI_ListSelectedCount(intptr_t list);
__declspec(dllimport) int32_t AUI_ListSetData(intptr_t list, int32_t index, intptr_t value);
__declspec(dllimport) int32_t AUI_ListSetMultiSelect(intptr_t list, int32_t on);
__declspec(dllimport) int32_t AUI_ListSetPicture(intptr_t list, int32_t index, intptr_t picture);
__declspec(dllimport) int32_t AUI_ListSetText(intptr_t list, int32_t index, const wchar_t *text);
__declspec(dllimport) intptr_t AUI_MenuAdd(intptr_t menu, const wchar_t *text);
__declspec(dllimport) intptr_t AUI_MenuAddSub(intptr_t menu, const wchar_t *text);
__declspec(dllimport) intptr_t AUI_MenuBarCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height);
__declspec(dllimport) intptr_t AUI_MenuCreate(intptr_t view);
__declspec(dllimport) int32_t AUI_MenuShow(intptr_t menu, intptr_t control);
__declspec(dllimport) intptr_t AUI_NumberFieldCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height, int32_t minimum, int32_t maximum);
__declspec(dllimport) int32_t AUI_NumberFieldSetDecimals(intptr_t field, int32_t decimals);
__declspec(dllimport) int32_t AUI_NumberFieldSetStep(intptr_t field, int32_t units);
__declspec(dllimport) int32_t AUI_ObjectFree(intptr_t handle);
__declspec(dllimport) intptr_t AUI_OptionCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height, const wchar_t *text, intptr_t group);
__declspec(dllimport) int32_t AUI_PaintBox(float x, float y, float width, float height, int32_t color, float radius, float line);
__declspec(dllimport) int32_t AUI_PaintCircle(float x, float y, float radius, int32_t color, float line);
__declspec(dllimport) int32_t AUI_PaintClip(float x, float y, float width, float height);
__declspec(dllimport) int32_t AUI_PaintFocus(void);
__declspec(dllimport) int32_t AUI_PaintLine(float x1, float y1, float x2, float y2, int32_t color, float width);
__declspec(dllimport) int32_t AUI_PaintPicture(float x, float y, float width, float height, intptr_t picture, int32_t color, int32_t alpha);
__declspec(dllimport) int32_t AUI_PaintSetFont(intptr_t font);
__declspec(dllimport) int32_t AUI_PaintText(float x, float y, float width, float height, const wchar_t *text, int32_t color, int32_t flags, float size);
__declspec(dllimport) float AUI_PaintTextWidth(const wchar_t *text, int32_t flags, float size);
__declspec(dllimport) int32_t AUI_PathArc(float x, float y, float radius, float start, float sweep);
__declspec(dllimport) int32_t AUI_PathClose(void);
__declspec(dllimport) int32_t AUI_PathCurve(float x1, float y1, float x2, float y2, float x, float y);
__declspec(dllimport) int32_t AUI_PathDash(float dash, float gap, float offset);
__declspec(dllimport) int32_t AUI_PathFill(int32_t color);
__declspec(dllimport) int32_t AUI_PathGradient(float x1, float y1, float x2, float y2, int32_t color2);
__declspec(dllimport) int32_t AUI_PathGradientColor(float position, int32_t color);
__declspec(dllimport) int32_t AUI_PathGradientRadial(float x, float y, float radius, int32_t color2);
__declspec(dllimport) int32_t AUI_PathLine(float x, float y);
__declspec(dllimport) int32_t AUI_PathMove(float x, float y);
__declspec(dllimport) int32_t AUI_PathStroke(int32_t color, float width);
__declspec(dllimport) intptr_t AUI_PictureFromImage(intptr_t image);
__declspec(dllimport) float AUI_PictureHeight(intptr_t picture);
__declspec(dllimport) intptr_t AUI_PictureLoad(const wchar_t *file);
__declspec(dllimport) float AUI_PictureWidth(intptr_t picture);
__declspec(dllimport) intptr_t AUI_ProgressCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height, int32_t minimum, int32_t maximum);
__declspec(dllimport) intptr_t AUI_RowCreate(intptr_t view, int32_t gap);
__declspec(dllimport) intptr_t AUI_ScrollAreaCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height);
__declspec(dllimport) int32_t AUI_ScrollAreaSetHorizontal(intptr_t area, int32_t on);
__declspec(dllimport) int32_t AUI_Shutdown(void);
__declspec(dllimport) intptr_t AUI_SliderCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height, int32_t minimum, int32_t maximum);
__declspec(dllimport) intptr_t AUI_SwitchCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height, const wchar_t *text);
__declspec(dllimport) int32_t AUI_TableAddColumn(intptr_t table, const wchar_t *title, int32_t width, int32_t flags);
__declspec(dllimport) int32_t AUI_TableColumnCount(intptr_t table);
__declspec(dllimport) intptr_t AUI_TableCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height);
__declspec(dllimport) int32_t AUI_TableGetColumnWidth(intptr_t table, int32_t column);
__declspec(dllimport) const wchar_t *AUI_TableGetText(intptr_t table, int32_t row, int32_t column);
__declspec(dllimport) int32_t AUI_TableIsDescending(intptr_t table);
__declspec(dllimport) int32_t AUI_TableSetColumnTitle(intptr_t table, int32_t column, const wchar_t *title);
__declspec(dllimport) int32_t AUI_TableSetColumnWidth(intptr_t table, int32_t column, int32_t width);
__declspec(dllimport) int32_t AUI_TableSetText(intptr_t table, int32_t row, int32_t column, const wchar_t *text);
__declspec(dllimport) int32_t AUI_TableSort(intptr_t table, int32_t column, int32_t descending);
__declspec(dllimport) int32_t AUI_TableSortedBy(intptr_t table);
__declspec(dllimport) intptr_t AUI_TabsAdd(intptr_t tabs, const wchar_t *text);
__declspec(dllimport) int32_t AUI_TabsCount(intptr_t tabs);
__declspec(dllimport) intptr_t AUI_TabsCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height);
__declspec(dllimport) int32_t AUI_TabsGetIndex(intptr_t page);
__declspec(dllimport) intptr_t AUI_TabsGetPage(intptr_t tabs, int32_t index);
__declspec(dllimport) int32_t AUI_TabsMove(intptr_t page, int32_t index);
__declspec(dllimport) int32_t AUI_TabsSetClosable(intptr_t object, int32_t on);
__declspec(dllimport) int32_t AUI_TabsSetMovable(intptr_t tabs, int32_t on);
__declspec(dllimport) intptr_t AUI_TextFieldCreate(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height, const wchar_t *text);
__declspec(dllimport) int32_t AUI_TextFieldReplace(intptr_t field, const wchar_t *text);
__declspec(dllimport) int32_t AUI_TextFieldSelect(intptr_t field, int32_t start, int32_t count);
__declspec(dllimport) int32_t AUI_TextFieldSelectionLength(intptr_t field);
__declspec(dllimport) int32_t AUI_TextFieldSelectionStart(intptr_t field);
__declspec(dllimport) int32_t AUI_TextFieldSetFrame(intptr_t field, int32_t on);
__declspec(dllimport) int32_t AUI_TextFieldSetPassword(intptr_t field, int32_t on);
__declspec(dllimport) int32_t AUI_TextFieldSetReadOnly(intptr_t field, int32_t on);
__declspec(dllimport) int32_t AUI_ThemeBackground(void);
__declspec(dllimport) float AUI_ThemeContrast(int32_t theme);
__declspec(dllimport) int32_t AUI_ThemeGet(void);
__declspec(dllimport) int32_t AUI_ThemeGetColor(int32_t index);
__declspec(dllimport) int32_t AUI_ThemeHighContrast(void);
__declspec(dllimport) int32_t AUI_ThemeIsDark(void);
__declspec(dllimport) int32_t AUI_ThemeSet(int32_t theme);
__declspec(dllimport) int32_t AUI_ThemeSetColor(int32_t theme, int32_t index, int32_t color);
__declspec(dllimport) int32_t AUI_ThemeTitleBar(intptr_t window);
__declspec(dllimport) int32_t AUI_Version(void);
__declspec(dllimport) intptr_t AUI_ViewCreate(intptr_t parent, int32_t x, int32_t y, int32_t width, int32_t height);
__declspec(dllimport) int32_t AUI_ViewEnableZoom(intptr_t view, int32_t on);
__declspec(dllimport) intptr_t AUI_ViewGetFocus(intptr_t view);
__declspec(dllimport) int32_t AUI_ViewGetZoom(intptr_t view);
__declspec(dllimport) int32_t AUI_ViewResize(intptr_t view, int32_t x, int32_t y, int32_t width, int32_t height);
__declspec(dllimport) int32_t AUI_ViewSetAccessKeys(intptr_t view, int32_t on);
__declspec(dllimport) int32_t AUI_ViewSetZoom(intptr_t view, int32_t percent);
__declspec(dllimport) intptr_t AUI_ViewWindow(intptr_t view);

#ifdef __cplusplus
}
#endif

#endif
