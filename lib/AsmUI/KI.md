# AsmUI benutzen – Kurzanleitung für KI-Assistenten

Für alle, die mit AsmUI ein Programm in PureBasic 6.50 x64 bauen oder eine Oberfläche darauf umstellen. Diese Datei ganz lesen, alles
andere nur gezielt durchsuchen. Der Quelltext von AsmUI wird dafür nicht gebraucht.

## 1. Was wo steht

Alles liegt im selben Ordner wie diese Datei.

| Frage | Quelle |
|---|---|
| Welche Funktionen gibt es, welche Parameter? | `AsmUI.pbi`, rund 380 kurze Zeilen, darf man ganz lesen |
| Was macht eine Funktion genau? | `Referenz.md`, über 4.000 Zeilen, **nie ganz lesen**: nach `### ButtonCreate` suchen und rund 25 Zeilen lesen, bei SVG und Diagrammen nach `### AUISvg::Load` |
| Wie funktioniert ein Thema? | `Referenz.md`, nach `^## ` suchen und nur diesen Abschnitt lesen |
| SVG, Diagramme | in den beiden anderen `.pbi` nur nach `Declare` suchen |

Funktionen und Konstanten nie raten. Was in den `.pbi` nicht steht, gibt es nicht.

## 2. Einrichten

1. Den ganzen Ordner `AsmUI` ins Projekt kopieren und darin nichts ändern. `AsmUI.pbi` und `asmui.obj` müssen aus derselben Version sein.
2. Genau das einbinden, was gebraucht wird: `AsmUI.pbi`, für SVG `AsmUI_Svg.pbi` (EXE rund 350 KB größer), für Diagramme `AsmUI_Chart.pbi`
   (rund 135 KB). Die beiden letzten binden `AsmUI.pbi` selbst ein und gehen auch zusammen.
3. Mit `/DPIAWARE` übersetzen, sonst ist die Schrift bei mehr als 100 % Skalierung unscharf.

```powershell
pbcompiler Programm.pb /CHECK /QUIET                          # nur prüfen
pbcompiler Programm.pb /DPIAWARE /QUIET /OUTPUT Programm.exe  # bauen
```

Eine DLL kommt nicht mit. Quelltexte als UTF-8 mit BOM speichern, sonst werden Umlaute falsch.

## 3. Grundgerüst

Lässt sich so übersetzen und ist der richtige Anfang für jedes Fenster:

```purebasic
EnableExplicit
XIncludeFile "AsmUI\AsmUI.pbi"

Global view, page

Procedure ResizeView()
  AUI::ViewResize(view, 0, 0, WindowWidth(0), WindowHeight(0))
EndProcedure

Procedure ShowTheme()                                 ; Fenster und Titelleiste färbt AsmUI nicht selbst
  SetWindowColor(0, AUI::ThemeBackground())
  AUI::ThemeTitleBar(WindowID(0))
EndProcedure

Procedure AddField(title$, text$)                     ; eine Zeile: Beschriftung und Textfeld
  Protected row = AUI::RowCreate(view, 10), field
  AUI::LayoutAdd(row, AUI::LabelCreate(view, 0, 0, 0, 0, title$, AUI::#Label_Left), 80, 0)
  field = AUI::TextFieldCreate(view, 0, 0, 0, 0, text$)
  AUI::LayoutAdd(row, field, 100, 1)                  ; mindestens 100 breit, bekommt den übrigen Platz
  AUI::LayoutAdd(page, row, 30, 0)                    ; 30 hoch
  ProcedureReturn field
EndProcedure

Define name, list, buttons, add

If AUI::Init() = 0
  MessageRequester("Fehler", "AsmUI startet nicht, Fehlercode " + Str(AUI::LastError()))
  End 1
EndIf
OpenWindow(0, 0, 0, 460, 320, "Demo", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered | #PB_Window_Invisible)
WindowBounds(0, 320, 240, #PB_Ignore, #PB_Ignore)
view = AUI::ViewCreate(WindowID(0), 0, 0, WindowWidth(0), WindowHeight(0))
page = AUI::ColumnCreate(view, 10)

name = AddField("Name", "")
list = AUI::ListCreate(view, 0, 0, 0, 0)
AUI::ControlSetAccessibleName(list, "Namen")
AUI::LayoutAdd(page, list, 100, 1)
buttons = AUI::RowCreate(view, 10)
AUI::LayoutSpace(buttons, 0, 1)                       ; schiebt den Button nach rechts
add = AUI::ButtonCreate(view, 0, 0, 0, 0, "Hinzufügen")
AUI::LayoutAdd(buttons, add, 120, 0)
AUI::LayoutAdd(page, buttons, 34, 0)
AUI::LayoutFill(page, 20)                             ; zuletzt, 20 = Rand

AUI::ThemeSet(AUI::#Theme_System)
ShowTheme()
BindEvent(#PB_Event_SizeWindow, @ResizeView(), 0)
HideWindow(0, #False)
AUI::ControlFocus(name)

Repeat
  Select WaitWindowEvent()
    Case AUI::#Event
      Select EventType()
        Case AUI::#Event_Theme : ShowTheme()
        Case AUI::#Event_Click
          Select EventData()
            Case add
              If AUI::ControlGetText(name) <> ""
                AUI::ListAdd(list, AUI::ControlGetText(name))
                AUI::ControlSetText(name, "")
              EndIf
              AUI::ControlFocus(name)
          EndSelect
      EndSelect
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver
AUI::Shutdown()
```

## 4. Regeln, gegen die man leicht verstößt

- **Handles statt Nummern:** Jede Create-Funktion liefert ein Handle (`.i`), bei Fehler 0. Den Grund nennt `AUI::LastError()` direkt danach.
  Handles nicht mit `#Gadget`-Nummern mischen: `SetGadgetText` und `EventGadget` gelten für AsmUI nicht.
- **Ereignisse:** `WaitWindowEvent()` liefert `AUI::#Event`, `EventType()` die Art, `EventData()` das Handle, `EventWindow()` das Fenster.
  Gemeldet wird nur, was der Benutzer tut. Nach `ControlSetValue` und `ControlSetText` kommt nichts, abhängige Anzeigen also selbst nachführen.
- **Klick oder Änderung:** `#Event_Click` kommt von Buttons, Menüeinträgen und beim Doppelklick auf eine Zeile. Die Auswahl in Liste, Tabelle,
  ComboBox und Reitern, Kästchen, Schalter, Regler und Texteingaben melden `#Event_Change`.
- **Ein Thread:** Alle Aufrufe gehören in den Thread von `AUI::Init()`. Arbeits-Threads schicken ihr Ergebnis mit `PostEvent()` an die
  Hauptschleife und rufen AsmUI nie selbst auf.
- **Eltern:** Das erste Argument einer Create-Funktion ist die View, ein Scrollbereich, ein Gruppenrahmen oder die Seite eines Reiters. Ein Layout
  ist nie Elternteil, dort hinein kommt ein Control mit `LayoutAdd`. Layout und Control brauchen denselben Elternteil.
- **`LayoutAdd(layout, control, size, grow)`:** `size` ist in einer Zeile die Breite, in einer Spalte die Höhe. `grow` 0 heißt fest, sonst der
  Anteil am übrigen Platz. Übliche Höhen: Eingabefelder 30, Buttons 34, Kästchen und Schalter 28.
- **Layouts lassen sich nicht verstecken oder sperren,** nur die Controls darin. Ganze Ansichten wechselt man mit Reitern oder mehreren Views.
- **Zahlen:** Werte sind ganze 32-Bit-Zahlen. Kommazahlen macht `NumberFieldSetDecimals`, 19,95 ist dann der Wert 1995.
- **Listen und Tabellen:** Zeilen und Spalten zählen ab 0, -1 heißt keine Auswahl. `ListAdd` liefert die neue **Anzahl**, nicht die Nummer. Spalten
  trennt `#LF$`. Der Benutzer kann Tabellen sortieren, deshalb die Kennung des Datensatzes mit `ListSetData` merken, nie die Zeilennummer.
- **Texte:** Ein Zeilenumbruch im Editor ist `#LF$`. Ein Textfeld fasst 32.767 Zeichen, ein Editor 16 Millionen. Für Protokolle `EditorAppend` nehmen.
- **Bilder:** Nach dem Zuweisen darf das Programm sein Handle mit `ObjectFree` freigeben, das Control zeigt das Bild weiter.
- **Tasten:** `"Öffnen" + #TAB$ + "Strg+O"` im Menü zeigt die Taste nur an. Wirken lässt sie `AddKeyboardShortcut()`.
- **Farben** aus `ThemeGetColor` nehmen, keine festen, sonst passen dunkles Design und hoher Kontrast nicht.
- **Barrierefreiheit:** Ein Label unmittelbar vor seinem Feld anlegen, dann benennt es dieses. Buttons nur mit Icon und Felder ohne Label
  brauchen `ControlSetAccessibleName`.
- **Mehrere Fenster:** Jedes bekommt seine eigene View, alle Ereignisse kommen in derselben Hauptschleife an.

## 5. Eine WebView2-Oberfläche umstellen

**Zuerst bestandsaufnehmen, dann bauen.** HTML, CSS und JavaScript des alten Projekts durchgehen und eine Tabelle anlegen: Ansicht, Element,
was es auslöst, welcher PureBasic-Code dahintersteht. Was sich nicht abbilden lässt, dem Benutzer nennen, bevor Code entsteht. Beim Aussehen
zählt die Bedienung, nicht das einzelne Pixel: AsmUI hat eigene Controls und kein CSS.

| Im Web | In AsmUI |
|---|---|
| `<button>`, `<input type="checkbox">`, Umschalter | `ButtonCreate`, `CheckboxCreate`, `SwitchCreate` |
| `<input type="radio">` | `OptionCreate`, das letzte Argument ist das Handle des ersten der Gruppe |
| `<input type="text">`, `password`, `number`, `range` | `TextFieldCreate`, dazu `TextFieldSetPassword`, `NumberFieldCreate`, `SliderCreate` |
| `<textarea>`, Protokoll | `EditorCreate`, dazu `TextFieldSetReadOnly` |
| `<select>`, Liste, `<table>` | `ComboCreate`, `ListCreate`, `TableCreate` |
| `<progress>`, `<img>`, Icons | `ProgressCreate`, `ImageCreate`, `ControlSetPicture` (SVG mit `AUISvg::Load`) |
| Flexbox, `gap`, `padding`, `flex-grow` | `RowCreate`, `ColumnCreate`, Abstand als zweites Argument, `LayoutFill` mit Rand, `grow` |
| `overflow: auto`, Karten, Tabs | `ScrollAreaCreate`, `GroupCreate`, `TabsCreate` und `TabsAdd` |
| Kontextmenü, Menüleiste, `title` | `MenuCreate` und `MenuShow`, `MenuBarCreate`, `ControlSetTooltip` |
| `@font-face` | `FontFromMemory` mit einer TTF oder OTF, WOFF vorher umwandeln |
| Dark Mode, CSS-Variablen | `ThemeSet`, `ThemeSetColor` |
| `<canvas>`, besondere Elemente | `CustomCreate` mit eigener Zeichenprozedur, zuerst „Eigene Controls“ in der Referenz lesen |
| `createLinearGradient`, `createRadialGradient`, `setLineDash` | im eigenen Control `PathGradient`, `PathGradientRadial`, `PathDash` vor `PathFill` oder `PathStroke` |
| `dblclick` | im eigenen Control `#Custom_DoubleClick`, in Liste und Tabelle `#Event_Click` |
| Strg+Mausrad, Zoom des Browsers | `ViewEnableZoom`, `ViewSetZoom` |
| `offsetLeft`, `offsetWidth`, Abfrage von `display` | `ControlGetX`, `ControlGetWidth`, `ControlGetVisible` |
| `window.print`, Bildschirmfoto | „Eine View als Bild“ in der Referenz lesen |
| Chart.js und Ähnliches | `AUIChart::Create` |
| `alert`, `confirm`, Dateiauswahl | `MessageRequester`, `OpenFileRequester`, `SaveFileRequester` |
| Modaler Dialog | eigenes Fenster mit eigener View, das andere so lange mit `DisableWindow` sperren |
| `setInterval`, `fetch` | `AddWindowTimer`, HTTP in PureBasic, Langes in einem Thread mit `PostEvent` |

**Gibt es nicht:** HTML anzeigen, Text mit gemischten Formaten, anklickbare Links im Text, Video, Baumansicht, Kalender, farbige Emoji,
Zellen direkt in der Tabelle bearbeiten, Schrift von rechts nach links. Auswege: ein Gadget von PureBasic neben der View (zum Beispiel
`TreeGadget`, `DateGadget`), ein eigenes Control, oder für echten Web-Inhalt ein `WebViewGadget` nur für diesen Teil. View und Gadget dürfen
sich dabei nicht überlappen.

**Vorgehen:**

1. Die Programmlogik in PureBasic behalten und von der Brücke zum Browser trennen. Logik, die nur in JavaScript steckt, nach PureBasic übertragen.
2. Je Fenster eine Prozedur zum Aufbau und je Ansicht eine zum Aktualisieren schreiben. Ein Rückruf aus `BindWebViewCallback` wird zum Zweig in
   der Ereignisschleife, ein `WebViewExecuteScript` zum direkten `ControlSetText`, `ListAdd` und so weiter. Das JSON dazwischen entfällt.
3. Ansicht für Ansicht umstellen, nach jeder übersetzen und ausprobieren. Den alten Stand behalten, bis der Benutzer die neue abgenommen hat.
4. Daten in `localStorage`, `IndexedDB` oder Cookies liegen im Browserprofil und nicht in PureBasic. Vor dem Entfernen klären, ob sie übernommen
   werden müssen.
5. Zum Schluss entfernen, was niemand mehr braucht: HTML, CSS, JavaScript, Loader-DLL, Prüfung und Installation der WebView2-Runtime.

## 6. Vor dem Abschluss prüfen

- Übersetzt mit eingeschaltetem `EnableExplicit`, das Programm startet, jedes Control löst das Richtige aus.
- Das Fenster lässt sich vergrößern und verkleinern, ohne dass etwas verschwindet; helles und dunkles Design sehen richtig aus.
- Alles ist mit Tab und Tastatur erreichbar.
- `AUI::Shutdown()` liefert 0. Fehlt etwas auf dem Bildschirm, zuerst `AUI::LastError()` direkt nach dem Anlegen prüfen.
- Weitergeben: `LICENSE.txt` von AsmUI beilegen, bei SVG auch `THIRD-PARTY.txt`. Beide stehen im Paket und auf
  https://github.com/deepbluemind74/AsmUI.
