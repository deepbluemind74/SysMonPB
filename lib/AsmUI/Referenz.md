# AsmUI 1.7.0 – Referenz

AsmUI zeichnet moderne Controls in normale PureBasic-Fenster. Es gehört zum Programm, eine DLL ist
nicht nötig. Voraussetzung: PureBasic 6.50 x64 mit ASM- oder C-Backend, Windows 10 oder neuer. Für C, C# und andere
Sprachen gibt es `asmui.dll` und `asmui_svg.dll`, siehe „Andere Sprachen“.

## Einbinden

`AsmUI.pbi` und `asmui.obj` in einen gemeinsamen Ordner legen und die `.pbi` einbinden:

```purebasic
EnableExplicit
XIncludeFile "AsmUI\AsmUI.pbi"

Define view, button, event
If AUI::Init() = 0 : End 1 : EndIf
OpenWindow(0, 0, 0, 420, 200, "Demo", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
view = AUI::ViewCreate(WindowID(0), 0, 0, 420, 200)
button = AUI::ButtonCreate(view, 20, 20, 150, 40, "Übernehmen")

Repeat
  event = WaitWindowEvent()
  If event = AUI::#Event And EventType() = AUI::#Event_Click And EventData() = button
    Debug "Geklickt"
  EndIf
Until event = #PB_Event_CloseWindow
AUI::Shutdown()
```

- **View:** Eine View ist die Fläche im Fenster, auf der die Controls liegen. Daneben haben normale
  Gadgets Platz, auch mehrere Views sind möglich.
- **Maße:** Alle Maße zählen wie bei Gadgets. Mit der Compiler-Option „Enable DPI aware executable“
  (`/DPIAWARE`) richtet sich die Darstellung nach dem Hauptbildschirm. Mit `/DPIWINDOWAWARE` folgt sie
  der Skalierung des Bildschirms, auf dem das Fenster gerade liegt.
- **Thread:** Alle Funktionen gehören in den Thread, der `AUI::Init()` aufgerufen hat.

Bei jeder Funktion steht ein kurzes Beispiel. `view` ist darin eine View, `event` das Ergebnis von `WaitWindowEvent()`, andere Namen
stehen für Controls, die es schon gibt. Variablen sind der Kürze halber nicht vereinbart, mit `EnableExplicit` gehört ein `Define` oder
`Protected` davor.

## Was sich nicht mehr ändert

Seit Version 1.0 gilt für alle Versionen, die mit 1 beginnen: Jede öffentliche Funktion behält Namen, Parameter und Ergebnis, jede Konstante
ihren Wert. Ein Programm für 1.0 lässt sich mit jeder späteren Version 1.x ohne Änderung übersetzen. Neues kommt nur dazu. Damit das
gutgeht, gilt für das Programm:

- **`AsmUI.pbi` und `asmui.obj` gehören zusammen,** beide immer aus derselben Version nehmen. `AUI::Version()` prüft das.
- **Neue Ereignisse und Nachrichten sind möglich.** Ein unbekannter `EventType()` wird übergangen, die Prozedur eines eigenen Controls gibt bei
  einer unbekannten Nachricht 0 zurück. Das geschieht von selbst, wenn nur behandelt wird, was das Programm kennt.
- **Übrige Werte sind für später reserviert.** Als Flag, Rolle, Design und so weiter nur übergeben, was hier steht, auch wenn anderes
  derzeit keinen Fehler ergibt.
- **Aussehen im Einzelnen ist nicht festgelegt:** Farbtöne, Abstände im Control und Textbreiten dürfen sich um Kleinigkeiten ändern. Ein Handle ist
  nur eine Kennung, sein Zahlenwert sagt nichts aus.

## Fehler

Scheitert eine Funktion, liefert sie 0 und `AUI::LastError()` den Grund. Ein falsches oder schon
freigegebenes Handle führt nie zum Absturz.

| Konstante | Bedeutung |
|---|---|
| `#ErrorCode_None` | alles in Ordnung |
| `#ErrorCode_NotInitialized` | Init() fehlt |
| `#ErrorCode_AlreadyInitialized` | zweites Init() ohne Shutdown() |
| `#ErrorCode_WrongThread` | nicht der Thread, der Init() aufgerufen hat |
| `#ErrorCode_InvalidHandle` | Handle war nie gültig oder ist freigegeben |
| `#ErrorCode_WrongType` | Handle gehört zu einem anderen Objekttyp |
| `#ErrorCode_OutOfMemory` | Speicher reicht nicht, oder es passt nichts mehr hinein |
| `#ErrorCode_System` | eine Windows-Funktion ist fehlgeschlagen |
| `#ErrorCode_InvalidWindow` | das übergebene Fensterhandle gibt es nicht |
| `#ErrorCode_NotFocusable` | Control oder Fenster nimmt den Fokus gerade nicht an |
| `#ErrorCode_TextTooLong` | zu viel für ein Textfeld (32767 Zeichen) oder einen Editor |
| `#ErrorCode_LayoutConflict` | passt nicht in dieses Layout, siehe LayoutAdd() |
| `#ErrorCode_Busy` | ViewCreate(), ObjectFree() oder Shutdown() läuft noch |
| `#ErrorCode_FileNotFound` | Datei fehlt oder ist nicht lesbar |
| `#ErrorCode_InvalidSvg` | kein gültiges SVG |
| `#ErrorCode_PictureTooBig` | mehr Punkte, Elemente, Text, Schachtelung oder Pixel, als AsmUI zeichnet |
| `#ErrorCode_NameNotFound` | die Oberfläche hat kein Control mit diesem Namen |
| `#ErrorCode_WrongView` | die Gruppe des Optionsfelds liegt in einer anderen View |
| `#ErrorCode_InvalidIndex` | diesen Eintrag, diese Reihe oder diese Stelle gibt es nicht |
| `#ErrorCode_InvalidColor` | diese Farbe gibt es im Design nicht, oder ihr Wert ist ungültig |
| `#ErrorCode_InvalidCallback` | CustomCreate() bekam nicht die Adresse einer Prozedur |
| `#ErrorCode_NotPainting` | Paint- und Path-Funktionen gehen nur während #Custom_Paint |
| `#ErrorCode_WrongVersion` | asmui_svg.dll und asmui.dll stammen aus verschiedenen Versionen |
| `#ErrorCode_InvalidPicture` | kein Bild, das sich lesen lässt, oder abgeschnitten |
| `#ErrorCode_NotAsked` | CustomRow() geht nur während #Custom_Row |
| `#ErrorCode_InvalidFont` | keine Schrift, die sich lesen lässt, oder abgeschnitten |

## Ereignisse

`WaitWindowEvent()` liefert `AUI::#Event`. `EventType()` sagt, was geschah, `EventData()` ist das Handle
des Controls und `EventWindow()` das Fenster. Gemeldet wird nur, was der Benutzer tut, nicht was das
Programm selbst setzt. Eine Ausnahme ist `#Event_Theme`, siehe „Hoher Kontrast“.

| Konstante | Bedeutung |
|---|---|
| `#Event_Click` | Button oder Menüeintrag betätigt, Doppelklick oder Eingabetaste auf einer Zeile |
| `#Event_Change` | der Benutzer hat Wert oder Text geändert |
| `#Event_Theme` | Windows hat andere Farben, EventData() ist eine View |
| `#Event_Sort` | der Benutzer hat eine Tabelle sortiert |
| `#Event_Zoom` | der Benutzer hat ein Diagramm vergrößert oder verschoben oder den Zoom einer View geändert |
| `#Event_Close` | der Benutzer will eine Seite schließen, EventData() ist die Seite |
| `#Event_Move` | der Benutzer hat einen Reiter verschoben, EventData() ist seine Seite |
| `#Event_Drop` | der Benutzer hat etwas abgelegt, EventData() ist das Ziel |
| `#Event_Drag` | der Benutzer will etwas ziehen, EventData() ist die Quelle |

## Framework

### Init

`Ergebnis.l = AUI::Init()`

Startet das Framework; der aufrufende Thread wird zum UI-Thread.

**Ausgabe:** 1, bei Fehler 0

```purebasic
If AUI::Init() = 0
  MessageRequester("Fehler", "AsmUI startet nicht, Fehlercode " + Str(AUI::LastError()))
  End 1
EndIf
```

### Shutdown

`Ergebnis.l = AUI::Shutdown()`

Gibt alle noch vorhandenen Objekte frei und beendet das Framework. Danach ist Init wieder möglich.
Während ViewCreate oder ObjectFree noch läuft, zum Beispiel in einem SetWindowCallback(), geht es
nicht: Dann ist der Fehlercode AUI::#ErrorCode_Busy.

**Ausgabe:** Anzahl der Speicherblöcke und Windows-Objekte, die trotzdem übrig waren (0 = kein Leck),
bei Fehler -1

```purebasic
If AUI::Shutdown() > 0
  Debug "AsmUI hat nicht alles freigegeben."     ; das wäre ein Fehler in AsmUI
EndIf
```

### LastError

`Ergebnis.l = AUI::LastError()`

Fehlercode des letzten Aufrufs, 0 = erfolgreich. Ändert ihn nicht.

```purebasic
If AUI::ButtonCreate(view, 20, 20, 150, 40, "Übernehmen") = 0
  Select AUI::LastError()
    Case AUI::#ErrorCode_InvalidHandle : Debug "Diese View gibt es nicht."
    Case AUI::#ErrorCode_OutOfMemory   : Debug "Der Speicher reicht nicht."
  EndSelect
EndIf
```

### Version

`Ergebnis.l = AUI::Version()`

Liefert die Version des gelinkten Objekts, sie ist gleich AUI::#Version.

**Ausgabe:** Version, 10203 bedeutet 1.2.3

```purebasic
If AUI::Version() <> AUI::#Version
  MessageRequester("Fehler", "AsmUI.pbi und asmui.obj passen nicht zusammen.")
EndIf
```

## View

### ViewCreate

`Ergebnis.i = AUI::ViewCreate(parent.i, x.l, y.l, width.l, height.l)`

Legt eine View in einem Fenster oder Container des Programms an.

**Eingabe:** parent = WindowID() oder GadgetID(), x bis height wie bei einem Gadget

**Ausgabe:** Handle, bei Fehler 0

```purebasic
view = AUI::ViewCreate(WindowID(0), 0, 0, WindowWidth(0), WindowHeight(0))   ; das ganze Fenster
kopf = AUI::ViewCreate(GadgetID(1), 0, 0, 200, 40)                           ; oder in einem ContainerGadget
```

### ViewResize

`Ergebnis.l = AUI::ViewResize(view.i, x.l, y.l, width.l, height.l)`

Ändert Lage und Größe, Werte wie bei ViewCreate.

**Ausgabe:** 1, bei Fehler 0

```purebasic
; in einer Prozedur, die BindEvent(#PB_Event_SizeWindow, …) aufruft
AUI::ViewResize(view, 0, 0, WindowWidth(0), WindowHeight(0))
```

### ViewSetZoom

`Ergebnis.l = AUI::ViewSetZoom(view.i, percent.l)`

Vergrößert oder verkleinert alles in einer View: Controls, Schrift, Bilder und Abstände. Menüs, Tooltips und
Aufklappfenster der View gehen mit. Lage und Größe der View selbst ändern sich nicht, und alle anderen Maße im Programm
bleiben, wie sie sind: Ein Button mit der Breite 120 ist bei 200 % doppelt so breit zu sehen, hat aber weiter die Breite
120. Eine View, die 800 breit ist, zeigt dann nur noch 400 Einheiten; LayoutFill ordnet ihren Inhalt darin neu an.
Offene Menüs und Klapplisten der View schließen sich dabei.

**Eingabe:** percent = 25 bis 400, am Anfang 100; darunter und darüber wird begrenzt

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ViewSetZoom(view, 125)                      ; alles in der View um ein Viertel größer, auch die Schrift
```

### ViewGetZoom

`Ergebnis.l = AUI::ViewGetZoom(view.i)`

**Ausgabe:** Zoom der View in Prozent, bei Fehler 0

```purebasic
AUI::ViewSetZoom(view, AUI::ViewGetZoom(view) - 25) ; eine Stufe kleiner, zum Beispiel für Strg und Minus
```

### ViewEnableZoom

`Ergebnis.l = AUI::ViewEnableZoom(view.i, on.l)`

Lässt den Benutzer den Zoom der View mit Strg+Mausrad ändern (on <> 0), am Anfang ist es aus. Eine Raste ändert ihn um
10 Prozent, die Grenzen sind die von ViewSetZoom. Danach kommt #Event_Zoom mit der View in EventData(), dort ordnet das
Programm neu an, was nicht in einem Layout liegt. Es gilt überall in der View, auch über einem eigenen Control.
Ausgeschaltet bekommt das Fenster des Programms #WM_MOUSEWHEEL.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ViewEnableZoom(view, #True)                 ; Strg+Mausrad vergrößert und verkleinert

; in der Hauptschleife
If EventType() = AUI::#Event_Zoom And EventData() = view
  Debug AUI::ViewGetZoom(view)                   ; jetzt anordnen, was nicht in einem Layout liegt
EndIf
```

### ViewGetFocus

`Ergebnis.i = AUI::ViewGetFocus(view.i)`

Sagt, welches Control der View gerade die Tastatur hat. Ob es sie durch Klick, Tab oder ControlFocus bekam, ist gleich.
Bei Reitern ist es das Handle aus TabsCreate, ein Control auf einer Seite nennt sich selbst. Hat ein Gadget, eine andere
View oder ein anderes Programm die Tastatur, ist es 0. Ein Ereignis für den Wechsel gibt es nicht. Wer zum Beispiel um
ein Feld ohne Rahmen einen eigenen zeichnet, fragt in einem Timer nach und zeichnet nur bei einer Änderung neu.

**Ausgabe:** Handle des Controls, 0 = keines, auch bei Fehler

```purebasic
; in einer Prozedur, die ein Timer alle 50 ms aufruft, fokus ist global
If AUI::ViewGetFocus(view) <> fokus
  fokus = AUI::ViewGetFocus(view)
  AUI::CustomRedraw(anzeige)                     ; Farbe des eigenen Rahmens
EndIf
```

### ViewWindow

`Ergebnis.i = AUI::ViewWindow(view.i)`

Fensterhandle der View für eigene Windows-Aufrufe. Bei einem Scrollbereich ist es das seiner View.

**Ausgabe:** HWND, bei Fehler 0

```purebasic
GetClientRect_(AUI::ViewWindow(view), @innen.RECT)
Debug innen\right                                ; Breite in echten Pixeln, bei 150 % also mehr als in ViewCreate
```

### ObjectFree

`Ergebnis.l = AUI::ObjectFree(handle.i)`

Gibt eine View mit allen Controls oder ein einzelnes Control frei. Schließt das Programm das
Fenster, werden seine Views von selbst frei.

**Ausgabe:** 1, bei Fehler 0

```purebasic
hinweis = AUI::LabelCreate(view, 20, 20, 200, 24, "Nur kurz zu sehen", AUI::#Label_Left)
AUI::ObjectFree(hinweis)
```

### Eine View als Bild

Schickt das Programm dem Fenster einer View `#WM_PRINTCLIENT`, zeichnet sie sich in ein Bild, zum Speichern oder Drucken:

```purebasic
GetClientRect_(AUI::ViewWindow(view), @innen.RECT)
CreateImage(0, innen\right, innen\bottom, 24)
dc = StartDrawing(ImageOutput(0))
SendMessage_(AUI::ViewWindow(view), #WM_PRINTCLIENT, dc, #PRF_CLIENT)
StopDrawing()
SaveImage(0, "fenster.bmp")
```

- **Das Bild** ist genau das, was auf dem Bildschirm steht, in echten Pixeln. Es ist auch dann vollständig, wenn die View verdeckt oder
  versteckt ist.
- **Nicht dabei** sind Gadgets des Programms und was gerade darüber offen ist, also Menüs, Klapplisten und Tooltips. Was aus einem
  Scrollbereich herausragt, fehlt wie auf dem Bildschirm.
- **Drucken:** Die View vergrößert sich dabei nicht selbst. Erst in ein Bild zeichnen, dann dieses mit `DrawImage()` in der gewünschten
  Größe auf `PrinterOutput()`.

## Controls anlegen

### LabelCreate

`Ergebnis.i = AUI::LabelCreate(view.i, x.l, y.l, width.l, height.l, text.s, flags.l)`

Text ohne Bedienung. Zu langer Text endet mit "…". Enthält er selbst Zeilenumbrüche und reicht die
Höhe nicht, fehlen die letzten Zeilen ohne Hinweis.

**Eingabe:** view = Handle der View, flags = AUI::#Label_...; rechtsbündig und zentriert zugleich zählt wie linksbündig

**Ausgabe:** Handle, bei Fehler 0

```purebasic
AUI::LabelCreate(view, 20, 20, 100, 30, "Name", AUI::#Label_Right)
AUI::LabelCreate(view, 20, 60, 300, 60, "Ein längerer Text, der über mehrere Zeilen läuft.", AUI::#Label_Left | AUI::#Label_Wrap)
```

### ButtonCreate

`Ergebnis.i = AUI::ButtonCreate(view.i, x.l, y.l, width.l, height.l, text.s)`

Schaltfläche, meldet AUI::#Event_Click.

**Ausgabe:** Handle, bei Fehler 0

```purebasic
speichern = AUI::ButtonCreate(view, 20, 20, 150, 40, "Speichern")

; in der Ereignisschleife
If event = AUI::#Event And EventType() = AUI::#Event_Click And EventData() = speichern
  Debug "Der Benutzer will speichern."
EndIf
```

### ImageCreate

`Ergebnis.i = AUI::ImageCreate(view.i, x.l, y.l, width.l, height.l, picture.i)`

Zeigt ein Bild, so groß es in die Fläche passt, mittig und ohne es zu verzerren.

**Eingabe:** picture = Handle von PictureLoad(), PictureFromImage(), AUISvg::Load() oder AUISvg::Parse(), 0 = noch
keins

**Ausgabe:** Handle, bei Fehler 0

```purebasic
logo = AUISvg::Load("logo.svg")
AUI::ImageCreate(view, 20, 20, 64, 64, logo)
AUI::ObjectFree(logo)                            ; das Control zeigt es weiter
```

### CheckboxCreate

`Ergebnis.i = AUI::CheckboxCreate(view.i, x.l, y.l, width.l, height.l, text.s)`

Kästchen mit Haken, Wert 0 oder 1, meldet AUI::#Event_Change.

**Ausgabe:** Handle, bei Fehler 0

```purebasic
start = AUI::CheckboxCreate(view, 20, 20, 250, 28, "Beim Start öffnen")
AUI::ControlSetValue(start, 1)                   ; mit Haken

; in der Ereignisschleife
If event = AUI::#Event And EventType() = AUI::#Event_Change And EventData() = start
  Debug AUI::ControlGetValue(start)              ; 1 oder 0
EndIf
```

### OptionCreate

`Ergebnis.i = AUI::OptionCreate(view.i, x.l, y.l, width.l, height.l, text.s, group.i)`

Optionsfeld, Wert 0 oder 1. Wählt der Benutzer eines, gehen die anderen seiner Gruppe aus; nur das
gewählte meldet AUI::#Event_Change. Am Anfang ist keines gewählt, das macht ControlSetValue.

**Eingabe:** group = 0 beginnt eine neue Gruppe, sonst Handle eines Optionsfelds, zu dem es gehört

**Ausgabe:** Handle, bei Fehler 0. AUI::#ErrorCode_WrongView heißt: Die Gruppe liegt in einer anderen View.

```purebasic
klein = AUI::OptionCreate(view, 20, 20, 150, 28, "Klein", 0)       ; beginnt eine Gruppe
gross = AUI::OptionCreate(view, 20, 50, 150, 28, "Groß", klein)    ; gehört dazu
AUI::ControlSetValue(gross, 1)
```

### SwitchCreate

`Ergebnis.i = AUI::SwitchCreate(view.i, x.l, y.l, width.l, height.l, text.s)`

Schalter, Wert 0 oder 1, meldet AUI::#Event_Change.

**Ausgabe:** Handle, bei Fehler 0

```purebasic
ton = AUI::SwitchCreate(view, 20, 20, 200, 28, "Ton")
AUI::ControlSetValue(ton, 1)                     ; eingeschaltet
```

### SliderCreate

`Ergebnis.i = AUI::SliderCreate(view.i, x.l, y.l, width.l, height.l, minimum.l, maximum.l)`

Waagerechter Schieberegler, meldet AUI::#Event_Change. Der Wert beginnt bei minimum. Hat er den Fokus, ändert ihn
auch das Mausrad über ihm, je Raste um ein Fünfzigstel des Bereichs, mindestens um 1.

**Ausgabe:** Handle, bei Fehler 0

```purebasic
helligkeit = AUI::SliderCreate(view, 20, 20, 200, 28, 0, 100)
AUI::ControlSetValue(helligkeit, 80)
```

### KnobCreate

`Ergebnis.i = AUI::KnobCreate(view.i, x.l, y.l, width.l, height.l, minimum.l, maximum.l)`

Drehregler, meldet AUI::#Event_Change. Der Wert beginnt bei minimum. Er ist so groß, wie er rund in die
Fläche passt. Bedient wird er mit der Maus im Kreis, mit dem Mausrad und mit denselben Tasten wie der Slider.

**Ausgabe:** Handle, bei Fehler 0

```purebasic
lautstaerke = AUI::KnobCreate(view, 20, 20, 60, 60, 0, 127)
AUI::ControlSetValue(lautstaerke, 64)
```

### ProgressCreate

`Ergebnis.i = AUI::ProgressCreate(view.i, x.l, y.l, width.l, height.l, minimum.l, maximum.l)`

Fortschrittsbalken. Der Wert beginnt bei minimum.

**Ausgabe:** Handle, bei Fehler 0

```purebasic
balken = AUI::ProgressCreate(view, 20, 20, 200, 8, 0, 500)
AUI::ControlSetValue(balken, 125)                ; ein Viertel ist geschafft
```

### TextFieldCreate

`Ergebnis.i = AUI::TextFieldCreate(view.i, x.l, y.l, width.l, height.l, text.s)`

Einzeiliges Textfeld, meldet AUI::#Event_Change. Der Text hat höchstens 32767 Zeichen,
Zeilenumbrüche und Tabulatoren werden Leerzeichen, andere Steuerzeichen fallen weg.

**Ausgabe:** Handle, bei Fehler 0

```purebasic
AUI::LabelCreate(view, 20, 20, 60, 30, "Name", AUI::#Label_Left)   ; benennt das Feld auch für Screenreader
name = AUI::TextFieldCreate(view, 90, 20, 200, 30, "")
```

### EditorCreate

`Ergebnis.i = AUI::EditorCreate(view.i, x.l, y.l, width.l, height.l, text.s)`

Mehrzeiliges Textfeld mit Bildlaufleisten, meldet AUI::#Event_Change. Es bricht an Wortgrenzen um, siehe
EditorSetWrap. Die Funktionen für Textfelder gehen auch hier, nur nicht TextFieldSetPassword. Der Text hat
höchstens 16777216 Zeichen. Jeder Zeilenumbruch darin wird zu einem Zeichen, #LF$, und so liefert ihn auch
ControlGetText. Tabulatoren bleiben, andere Steuerzeichen fallen weg.

**Ausgabe:** Handle, bei Fehler 0

```purebasic
notiz = AUI::EditorCreate(view, 20, 20, 400, 200, "Erste Zeile" + #LF$ + "Zweite Zeile")
```

### NumberFieldCreate

`Ergebnis.i = AUI::NumberFieldCreate(view.i, x.l, y.l, width.l, height.l, minimum.l, maximum.l)`

Eingabefeld für Zahlen mit zwei Pfeilen am rechten Rand, Kommazahlen erlaubt NumberFieldSetDecimals. Der Wert beginnt bei minimum und bleibt
im Bereich. Ändert ihn der Benutzer, kommt AUI::#Event_Change, auch schon beim Tippen, sobald eine
erlaubte Zahl dasteht. Mit der Eingabetaste oder ohne Fokus wird aus allem anderen wieder eine Zahl aus dem
Bereich. ControlSetValue, ControlGetValue und ControlSetRange gelten wie beim Slider, dazu
TextFieldSetReadOnly und TextFieldSelect. ControlGetText liefert, was gerade dasteht.

**Ausgabe:** Handle, bei Fehler 0

```purebasic
anzahl = AUI::NumberFieldCreate(view, 20, 20, 100, 30, 1, 99)
AUI::ControlSetValue(anzahl, 5)
```

### GroupCreate

`Ergebnis.i = AUI::GroupCreate(view.i, x.l, y.l, width.l, height.l, text.s)`

Rahmen mit Titel. Controls kommen hinein, indem sie beim Anlegen statt der View diesen Rahmen bekommen.
Ihre Lage zählt ab seiner linken oberen Ecke, der Titel belegt davon die ersten 24 Einheiten. Ein Layout
mit LayoutFill() beginnt von selbst darunter. Versteckt man ihn, verschwindet auch der Inhalt, und
ObjectFree gibt ihn mit frei.

**Eingabe:** text = Titel, leer = nur der Rahmen

**Ausgabe:** Handle, bei Fehler 0. AUI::#ErrorCode_LayoutConflict heißt: mehr als 32 Bereiche ineinander.

```purebasic
rahmen = AUI::GroupCreate(view, 20, 20, 300, 140, "Rechnung an")
AUI::TextFieldCreate(rahmen, 12, 40, 276, 30, "")                  ; 12, 40 ab der Ecke des Rahmens
```

Optionsfelder gehören über das Handle zusammen, nicht über die Reihenfolge:

```purebasic
klein = AUI::OptionCreate(view, 20, 20, 150, 28, "Klein", 0)       ; beginnt eine Gruppe
gross = AUI::OptionCreate(view, 20, 50, 150, 28, "Groß", klein)    ; gehört dazu
AUI::ControlSetValue(klein, 1)
```

In einen Gruppenrahmen kommen Controls genauso wie in einen Scrollbereich, siehe unten:

```purebasic
rahmen = AUI::GroupCreate(view, 20, 20, 300, 140, "Rechnung an")
AUI::TextFieldCreate(rahmen, 12, 40, 276, 30, "")                  ; 12, 40 ab der Ecke des Rahmens
```

Flags für `LabelCreate`, `#Label_Wrap` lässt sich mit den anderen verknüpfen:

| Konstante | Bedeutung |
|---|---|
| `#Label_Left` | linksbündig |
| `#Label_Right` | rechtsbündig |
| `#Label_Center` | zentriert |
| `#Label_Wrap` | mehrzeilig ab der Oberkante, sonst senkrecht mittig |

## Controls benutzen

Passt eine Funktion nicht zum Control, liefert sie `#ErrorCode_WrongType`.

### ControlSetText

`Ergebnis.l = AUI::ControlSetText(control.i, text.s)`

Ändert die Beschriftung von Label, Button, Checkbox, Optionsfeld, Schalter, Gruppenrahmen oder Reiter
(dafür die Seite angeben) oder den Inhalt eines Textfelds oder Editors.
Scheitert es, bleibt der alte Text. Ein Ereignis gibt es dafür nicht.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ControlSetText(status, "3 Dateien kopiert")
```

### ControlGetText

`Text.s = AUI::ControlGetText(control.i)`

Liefert die Beschriftung oder den Inhalt des Textfelds, bei einem Fehler einen leeren Text.

```purebasic
If Trim(AUI::ControlGetText(name)) = ""
  Debug "Bitte einen Namen eingeben."
EndIf
```

### ControlSetValue

`Ergebnis.l = AUI::ControlSetValue(control.i, value.l)`

Setzt den Wert, begrenzt auf den erlaubten Bereich (Checkbox, Optionsfeld und Schalter: 0 und 1). Ein
Optionsfeld mit dem Wert 1 schaltet die anderen seiner Gruppe aus. Bei Liste und ComboBox ist es die
Nummer des gewählten Eintrags, -1 = keiner, bei Reitern die Nummer der sichtbaren Seite. Ein Ereignis
gibt es dafür nicht, das melden nur Eingaben des Benutzers.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ControlSetValue(balken, 50)
AUI::ControlSetValue(liste, 0)                   ; wählt den ersten Eintrag
```

### ControlGetValue

`Ergebnis.l = AUI::ControlGetValue(control.i)`

**Ausgabe:** Wert, bei Fehler 0; ob es ein Fehler war, sagt LastError

```purebasic
zeile = AUI::ControlGetValue(liste)
If zeile >= 0
  Debug "Gewählt ist " + AUI::ListGetText(liste, zeile)
EndIf
```

### ControlSetRange

`Ergebnis.l = AUI::ControlSetRange(control.i, minimum.l, maximum.l)`

Ändert den Bereich von Slider, Drehregler, Zahlenfeld oder Fortschrittsbalken, der Wert wird darauf
begrenzt. Ist maximum kleiner als minimum, zählt es wie minimum.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ControlSetRange(balken, 0, dateien)         ; so viele sind zu kopieren
AUI::ControlSetValue(balken, 0)
```

### ControlResize

`Ergebnis.l = AUI::ControlResize(control.i, x.l, y.l, width.l, height.l)`

Ändert Lage und Größe innerhalb der View. Was in einem Layout liegt, bekommt von diesem bei der
nächsten Änderung wieder seinen Platz. Die Seite eines Reiters liegt immer unter den Reitern.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ControlResize(speichern, 20, 80, 200, 40)
```

### ControlGetX

`Ergebnis.l = AUI::ControlGetX(control.i)`

Waagerechte Lage eines Controls, gezählt wie bei ControlResize: ab der Ecke der View oder dessen, worin es liegt, also des
Scrollbereichs, der Seite oder des Gruppenrahmens. Es zählt, wo es gerade liegt, auch wenn ein Layout es dorthin gelegt hat.
Zoom und Scrollen ändern daran nichts.

**Ausgabe:** x, bei Fehler 0

```purebasic
AUI::ControlResize(speichern, AUI::ControlGetX(speichern) + 10, AUI::ControlGetY(speichern), 120, 34) ; ein Stück nach rechts
```

### ControlGetY

`Ergebnis.l = AUI::ControlGetY(control.i)`

Senkrechte Lage eines Controls, sonst wie ControlGetX.

**Ausgabe:** y, bei Fehler 0

```purebasic
unten = AUI::ControlGetY(speichern) + AUI::ControlGetHeight(speichern) ; dort ist darunter wieder Platz
```

### ControlGetWidth

`Ergebnis.l = AUI::ControlGetWidth(control.i)`

Breite eines Controls, auch wenn ein Layout sie bestimmt.

**Ausgabe:** Breite, bei Fehler 0

```purebasic
AUI::ControlResize(name, 20, 20, AUI::ControlGetWidth(speichern), 30)  ; so breit wie der Button
```

### ControlGetHeight

`Ergebnis.l = AUI::ControlGetHeight(control.i)`

Höhe eines Controls, sonst wie ControlGetWidth.

**Ausgabe:** Höhe, bei Fehler 0

```purebasic
Debug AUI::ControlGetHeight(speichern)
```

### ControlShow

`Ergebnis.l = AUI::ControlShow(control.i, visible.l)`

Zeigt (visible <> 0) oder versteckt ein Control. In einem Layout rücken die übrigen nach. Für ein
Layout selbst geht es nicht, dort die Controls darin verstecken, und auch nicht für die Seite eines Reiters.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ControlShow(fehler, #False)                 ; verstecken
AUI::ControlShow(fehler, #True)                  ; wieder zeigen
```

### ControlGetVisible

`Ergebnis.l = AUI::ControlGetVisible(control.i)`

Sagt, ob ein Control zu sehen ist. Ob es gerade aus dem Bild gescrollt oder verdeckt ist, zählt nicht. Bei der Seite eines
Reiters heißt 1, dass sie gewählt ist.

**Ausgabe:** 1 = zu sehen; 2 = nicht selbst versteckt, aber es liegt auf einer Seite oder in einem Bereich, der nicht zu sehen
ist; 0 = versteckt mit ControlShow, auch bei Fehler

```purebasic
AUI::ControlShow(fehler, Bool(AUI::ControlGetVisible(fehler) = 0))     ; umschalten
```

### ControlEnable

`Ergebnis.l = AUI::ControlEnable(control.i, enabled.l)`

Entsperrt (enabled <> 0) oder sperrt ein Control, aber nichts, worin andere liegen: kein Layout, keinen
Scrollbereich, keinen Gruppenrahmen, keine Menüleiste und nicht das, was TabsCreate liefert. Bei der Seite eines
Reiters lässt sich nur der Reiter nicht mehr wählen.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ControlEnable(speichern, Bool(AUI::ControlGetText(name) <> ""))   ; nur mit Namen
```

### ControlFocus

`Ergebnis.l = AUI::ControlFocus(control.i)`

Gibt einem Control den Tastaturfokus, bei Reitern dem gewählten. Nimmt sein Fenster ihn gerade nicht an, zum Beispiel hinter
einem modalen Dialog, ist das ein Fehler.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ControlFocus(name)                          ; der Benutzer kann gleich tippen
```

### ControlSetPicture

`Ergebnis.l = AUI::ControlSetPicture(control.i, picture.i)`

Gibt einem Button oder Bild ein anderes Bild. Im Button steht es klein vor der Beschriftung, ohne
Beschriftung füllt es ihn. Formen mit der Farbe currentColor bekommen die Textfarbe des Designs.
Das Bild darf danach mit ObjectFree() freigegeben werden, das Control zeigt es weiter.

**Eingabe:** picture = Handle von PictureLoad(), PictureFromImage(), AUISvg::Load() oder AUISvg::Parse(), 0 = keins

**Ausgabe:** 1, bei Fehler 0

```purebasic
diskette = AUISvg::Load("speichern.svg")
AUI::ControlSetPicture(speichern, diskette)
AUI::ObjectFree(diskette)                        ; der Button zeigt sie weiter
```

## Schriften

Controls benutzen Segoe UI in der Größe 12. Eine andere Schrift legt das Programm einmal an und gibt sie beliebig vielen
Controls, jedem in seiner Größe. In einem eigenen Control wählt `PaintSetFont` die Schrift.

```purebasic
code = AUI::FontCreate("Consolas", 0, 0, 0)
AUI::ControlSetFont(AUI::EditorCreate(view, 20, 20, 400, 200, ""), code, 14)
AUI::ControlSetFont(AUI::LabelCreate(view, 20, 240, 400, 40, "Überschrift", 0), 0, 24)   ; nur größer
AUI::ObjectFree(code)                                              ; der Editor behält sie
```

- **Größe:** Sie zählt in denselben Einheiten wie die Maße und wächst mit der Skalierung und dem Zoom der View. Ein Control wird durch eine
  größere Schrift nicht größer, `FontTextWidth` und `FontTextHeight` sagen, wie viel Platz ein Text braucht.
- **Fehlende Schriften:** Gibt es die Schrift auf dem Rechner nicht, nimmt Windows eine andere, ohne Fehler. Zeichen, die einer Schrift
  fehlen, zum Beispiel Emoji, kommen wie überall in Windows aus einer anderen.
- **Welche Controls:** Label, Button, Checkbox, Schalter, Optionsfeld, Textfeld, Zahlenfeld und Editor. Listen, Tabellen, Reiter, Gruppenrahmen und
  Menüs bleiben bei der üblichen Schrift, `ControlSetFont` liefert dort `#ErrorCode_WrongType`.

**Eigene Schriftdateien** lädt `FontFromMemory`, ohne sie zu installieren. Soll die Schrift in der EXE stecken, liest
`FontFromMemory(?Schrift, ?SchriftEnde - ?Schrift, 0, 0, 0)` eine Datei, die mit `IncludeBinary` eingebunden ist.

- **Name:** Jede geladene Schrift gilt bis `Shutdown()` auch unter ihrem Namen, in `FontCreate` und für Text in SVG. Sie geht vor einer
  installierten mit demselben Namen. Es ist der Name der Familie, bei „Inter Bold“ also `Inter`.
- **Mehrere Stärken:** Normal, fett und kursiv sind meist eigene Dateien. Alle am Anfang laden, bevor ein Control sie benutzt, dann
  findet `FontCreate` zu jeder Stärke die richtige. Fehlt die fette Datei, macht Windows die normale künstlich fetter.
- **Formate:** TTF, OTF und TTC, aus einer TTC gehört das Handle zur ersten Familie. Webschriften (WOFF, WOFF2) vorher umwandeln. Was
  keine Schrift ist, ergibt `#ErrorCode_InvalidFont`.
- **Windows:** Nötig ist Windows 10 ab Version 1703, sonst ist der Fehlercode `#ErrorCode_System`.
- **Lizenz:** Nicht jede Schrift darf man mit einem Programm weitergeben.

### FontCreate

`Ergebnis.i = AUI::FontCreate(family.s, weight.l, spacing.f, flags.l)`

Legt eine Schrift an, für PaintSetFont und ControlSetFont. Ihre Größe steht erst dort, so genügt eine für alle Größen. Sie
darf mit ObjectFree() freigegeben werden, sobald sie gesetzt ist: Was sie benutzt, behält sie.

**Eingabe:** family = Name wie "Consolas", leer = Schrift der Controls; gesucht wird erst unter den Schriften aus
FontFromMemory(), dann unter den installierten. Fehlt sie überall, nimmt Windows eine andere. weight = Stärke von 1 bis 999, 400 = normal, 700 = fett, 0 = 400; spacing = zusätzlicher Abstand hinter jedem
Zeichen, auch negativ, 0 = keiner; flags = AUI::#Font_... oder 0

**Ausgabe:** Handle, bei Fehler 0

```purebasic
uhr = AUI::FontCreate("Segoe UI", 600, 0.5, AUI::#Font_Tabular)   ; halbfett, etwas gesperrt, die Ziffern springen nicht
AUI::ControlSetFont(AUI::LabelCreate(view, 20, 20, 120, 40, "12:59:31", 0), uhr, 24)
```

### FontFromMemory

`Ergebnis.i = AUI::FontFromMemory(memory.i, size.l, weight.l, spacing.f, flags.l)`

Lädt eine Schrift aus dem Speicher, zum Beispiel aus IncludeBinary oder ReadFile(), und legt sie an wie FontCreate().
Installiert wird nichts, kein anderes Programm sieht sie. Danach finden auch FontCreate() und Text in SVG sie unter
ihrem Namen, vor einer installierten. Der Speicher darf sofort wieder frei werden.

**Eingabe:** memory = Adresse einer Datei im Format TTF, OTF oder TTC, size = ihre Länge in Byte; weight = Stärke von 1 bis
999, 0 = wie in der Datei; spacing und flags wie bei FontCreate(), eine kursive Datei bleibt ohne #Font_Italic kursiv

**Ausgabe:** Handle, bei Fehler 0

```purebasic
datei = ReadFile(#PB_Any, "hausschrift.ttf")
If datei
  *daten = AllocateMemory(Lof(datei))
  ReadData(datei, *daten, MemorySize(*daten))
  CloseFile(datei)
  schrift = AUI::FontFromMemory(*daten, MemorySize(*daten), 0, 0, 0)
  FreeMemory(*daten)                             ; AsmUI hat eine Kopie
  AUI::ControlSetFont(label, schrift, 20)
EndIf
```

### ControlSetFont

`Ergebnis.l = AUI::ControlSetFont(control.i, font.i, size.f)`

Gibt einem Label, Button, Optionsfeld, Textfeld, Zahlenfeld oder Editor, einer Checkbox oder einem Schalter eine andere Schrift
oder nur eine andere Größe. Lage und Größe des Controls ändern sich dadurch nicht. Im Textfeld und im Editor bleiben
Cursor und Auswahl. Die Schrift darf danach mit ObjectFree() freigegeben werden, das Control behält sie.

**Eingabe:** font = Handle von FontCreate(), 0 = die übliche; size = Schriftgröße in denselben Einheiten wie die Maße,
0 = die übliche (12)

**Ausgabe:** 1, bei Fehler 0

```purebasic
schrift = AUI::FontCreate("Consolas", 0, 0, 0)
AUI::ControlSetFont(editor, schrift, 14)
AUI::ObjectFree(schrift)                         ; der Editor behält sie
```

### FontTextWidth

`Ergebnis.f = AUI::FontTextWidth(font.i, size.f, text.s)`

Breite eines einzeiligen Texts, auch außerhalb von #Custom_Paint. Bei mehreren Zeilen zählt die breiteste. Das Ergebnis ist
genau und nicht gerundet. Für den Kasten eines PaintText nimmt man PaintTextWidth, das auf ganze Pixel aufrundet.

**Eingabe:** font = Handle von FontCreate, 0 = Schrift der Controls; size = Schriftgröße in denselben Einheiten wie die Maße,
0 = wie bei den Controls (12)

**Ausgabe:** Breite, bei Fehler 0

```purebasic
; ein Label, das genau so breit ist wie sein Text
platz = Round(AUI::FontTextWidth(schrift, 24, "Überschrift"), #PB_Round_Up) + 1
AUI::ControlSetFont(AUI::LabelCreate(view, 20, 20, platz, 36, "Überschrift", 0), schrift, 24)
```

### FontTextHeight

`Ergebnis.f = AUI::FontTextHeight(font.i, size.f, text.s, width.f)`

Höhe eines Texts, der bei dieser Breite umbricht, so wie ihn PaintText mit #Text_Wrap zeichnet. Ein leerer Text ist eine
Zeile hoch. Das Ergebnis ist genau und nicht gerundet.

**Eingabe:** font und size wie bei FontTextWidth, width = Breite des Kastens, 0 = nur an Zeilenumbrüchen im Text umbrechen

**Ausgabe:** Höhe, bei Fehler 0

```purebasic
; ein Label mit Umbruch, 300 breit und so hoch, wie der Text es braucht
hoehe = Round(AUI::FontTextHeight(0, 0, hinweis$, 300), #PB_Round_Up)
AUI::LabelCreate(view, 20, 20, 300, hoehe, hinweis$, AUI::#Label_Wrap)
```

| Konstante | Bedeutung |
|---|---|
| `#Font_Italic` | kursiv |
| `#Font_Tabular` | alle Ziffern gleich breit, für Zahlen untereinander und laufende Uhren |

## Scrollbereich

Überall, wo eine Create-Funktion die View erwartet, geht auch ein Scrollbereich. Das Control liegt dann
in dessen Inhalt, und `x` und `y` zählen ab der linken oberen Ecke des Inhalts:

```purebasic
bereich = AUI::ScrollAreaCreate(view, 20, 20, 300, 200)
For i = 0 To 99
  AUI::CheckboxCreate(bereich, 0, i * 32, 280, 28, "Eintrag " + i)
Next
```

Wie hoch der Inhalt ist, ergibt sich aus den Controls. Die Bildlaufleiste erscheint, sobald sie nötig ist,
und verdeckt rechts 14 Einheiten. Das Mausrad bewegt den Bereich unter der Maus; ist er am Ende, den
Bereich darum herum. Kommt der Fokus auf ein Control, das nicht zu sehen ist, scrollt es ins Bild.
Eine Spalte mit `LayoutFill` nutzt den Bereich in der ganzen Breite und lässt der Leiste ihren Platz.

Was rechts über den Bereich hinausragt, ist zunächst abgeschnitten. Mit `AUI::ScrollAreaSetHorizontal(bereich, #True)`
scrollt er auch waagerecht, und unten erscheint bei Bedarf eine zweite Leiste. Eine Spalte mit `LayoutFill` ist dann
mindestens so breit wie ihre Einträge. Für die Seiten eines Reiters geht das genauso.

### ScrollAreaCreate

`Ergebnis.i = AUI::ScrollAreaCreate(view.i, x.l, y.l, width.l, height.l)`

Ausschnitt mit Bildlaufleiste. Controls, Zeilen, Spalten und weitere Scrollbereiche kommen hinein,
indem sie beim Anlegen statt der View diesen Bereich bekommen. Ihre Lage zählt ab seiner linken oberen
Ecke. Er scrollt senkrecht, sobald ein Control tiefer liegt. Was zu breit ist, wird abgeschnitten, bis
ScrollAreaSetHorizontal() auch waagerechtes Scrollen erlaubt.
ControlSetValue und ControlGetValue sind die Stelle, 0 = ganz oben. Scrollt der Benutzer, kommt
AUI::#Event_Change. ObjectFree gibt den Inhalt mit frei.

**Ausgabe:** Handle, bei Fehler 0. AUI::#ErrorCode_LayoutConflict heißt: mehr als 32 Bereiche ineinander.

```purebasic
bereich = AUI::ScrollAreaCreate(view, 20, 20, 300, 200)
For i = 0 To 99
  AUI::CheckboxCreate(bereich, 0, i * 32, 280, 28, "Eintrag " + i)
Next
```

### ScrollAreaSetHorizontal

`Ergebnis.l = AUI::ScrollAreaSetHorizontal(area.i, on.l)`

Lässt einen Scrollbereich oder die Seite eines Reiters auch waagerecht scrollen, sobald ein Control weiter
rechts endet. Die Leiste dafür erscheint unten. Layouts mit LayoutFill() werden dann nie schmaler als ihre
Einträge. Der Benutzer scrollt mit der Leiste, mit Umschalt und Mausrad, mit einem waagerechten Mausrad oder
Touchpad und mit den Pfeiltasten, wenn sie das Control mit dem Fokus nicht selbst braucht.

**Eingabe:** on = 1 oder 0, nach dem Anlegen ist es 0

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ScrollAreaSetHorizontal(bereich, #True)
AUI::LabelCreate(bereich, 0, 0, 1000, 28, "Breiter als der Bereich", AUI::#Label_Left)
```

### ControlSetScrollX

`Ergebnis.l = AUI::ControlSetScrollX(control.i, value.l)`

Scrollt eine Tabelle oder einen Scrollbereich waagerecht an eine Stelle, begrenzt auf den Inhalt. Ein
Ereignis gibt es dafür nicht. Senkrecht geht es beim Scrollbereich mit ControlSetValue().

**Eingabe:** value = so viel ist links nicht mehr zu sehen, 0 = ganz links

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ControlSetScrollX(tabelle, 0)               ; wieder ganz nach links
```

### ControlGetScrollX

`Ergebnis.l = AUI::ControlGetScrollX(control.i)`

**Ausgabe:** Stelle, an die eine Tabelle oder ein Scrollbereich waagerecht gescrollt ist, 0 = ganz links, auch
bei Fehler

```purebasic
links = AUI::ControlGetScrollX(tabelle)
AUI::ListClear(tabelle)                          ; … und neu füllen
AUI::ControlSetScrollX(tabelle, links)
```

### ControlReveal

`Ergebnis.l = AUI::ControlReveal(control.i)`

Scrollt so weit, dass ein Control zu sehen ist, auch durch mehrere Bereiche. Ein Ereignis gibt es dafür
nicht. Mit Tab und ControlFocus geschieht das von selbst. Die Seite eines Reiters wechselt es nicht, das macht
ControlSetValue.

**Ausgabe:** 1, auch wenn nichts zu tun war, bei Fehler 0

```purebasic
neu = AUI::ButtonCreate(bereich, 0, 900, 200, 30, "Ganz unten")
AUI::ControlReveal(neu)
```

## Reiter

```purebasic
reiter    = AUI::TabsCreate(view, 20, 20, 400, 260)
allgemein = AUI::TabsAdd(reiter, "Allgemein")
farben    = AUI::TabsAdd(reiter, "Farben")
AUI::CheckboxCreate(allgemein, 12, 12, 300, 28, "Beim Start öffnen")   ; liegt auf der ersten Seite
AUI::SliderCreate(farben, 12, 12, 300, 28, 0, 255)
AUI::ControlSetValue(reiter, 1)                                        ; zeigt die zweite
```

Eine Seite ist ein Scrollbereich: Sie scrollt, wenn ihr Inhalt höher ist, und eine Spalte mit `LayoutFill`
füllt sie aus. Die Reiter selbst sind 36 Einheiten hoch. Sind sie zusammen breiter als die Fläche, werden
alle schmaler und kürzen ihren Text. Controls auf einer verborgenen Seite behalten ihren Zustand, bekommen aber
weder Fokus noch Maus.

`#Event_Change` kommt vom Handle aus `TabsCreate`, `ControlGetValue` nennt dann die neue Seite. Die Handles
der Seiten sind für ihre Controls da, dazu gehen `ControlSetText`, `ControlGetText`, `ControlEnable` und
`ControlSetTooltip` für den Reiter sowie `ObjectFree`.

**Schließen.** Nach `TabsSetClosable` steht in jedem Reiter ein Kreuz. Will der Benutzer eine Seite schließen, kommt `#Event_Close`, und das
Programm entscheidet. Schließen heißt, sie mit allem darin freizugeben; war sie zu sehen, erscheint die nächste:

```purebasic
AUI::TabsSetClosable(reiter, #True)      ; alle, auch die später angelegten
AUI::TabsSetClosable(allgemein, #False)  ; diese eine nicht

; in der Ereignisschleife
If event = AUI::#Event And EventType() = AUI::#Event_Close
  AUI::ObjectFree(EventData())           ; oder vorher fragen, ob gesichert werden soll
EndIf
```

Entf auf dem Reiter und Strg+F4 von überall in der Seite melden dasselbe, ebenso die mittlere Maustaste. Wird es eng, verschwinden die Kreuze,
der Rest geht weiter.

**Verschieben.** Nach `TabsSetMovable` zieht der Benutzer die Reiter mit der Maus oder verschiebt sie mit Strg+Umschalt+Pfeil. Dann
ändern sich die Nummern der Seiten, ihre Handles bleiben. `#Event_Move` kommt einmal am Ende.

### TabsCreate

`Ergebnis.i = AUI::TabsCreate(view.i, x.l, y.l, width.l, height.l)`

Fläche mit Reitern, zuerst ohne Seiten. TabsAdd() legt sie an. ControlSetValue und ControlGetValue sind
die Nummer der sichtbaren Seite ab 0, -1 = keine da. Wechselt der Benutzer sie, kommt
AUI::#Event_Change. ObjectFree gibt alle Seiten mit frei.

**Ausgabe:** Handle, bei Fehler 0. AUI::#ErrorCode_LayoutConflict heißt: mehr als 32 Bereiche ineinander.

```purebasic
reiter = AUI::TabsCreate(view, 20, 20, 400, 260)
AUI::TabsAdd(reiter, "Allgemein")
AUI::TabsAdd(reiter, "Farben")
AUI::ControlSetValue(reiter, 1)                  ; zeigt die zweite Seite
```

### TabsAdd

`Ergebnis.i = AUI::TabsAdd(tabs.i, text.s)`

Hängt eine Seite an. Controls kommen hinein, indem sie beim Anlegen statt der View diese Seite bekommen.
Ihre Lage zählt ab der linken oberen Ecke unter den Reitern, und reicht die Höhe nicht, scrollt die
Seite. ControlSetText, ControlEnable und ControlSetTooltip gelten bei einer Seite für ihren Reiter,
ObjectFree nimmt sie heraus.

**Eingabe:** text = Beschriftung des Reiters

**Ausgabe:** Handle der Seite, bei Fehler 0

```purebasic
farben = AUI::TabsAdd(reiter, "Farben")
AUI::SliderCreate(farben, 12, 12, 300, 28, 0, 255)                 ; liegt auf dieser Seite
```

### TabsCount

`Ergebnis.l = AUI::TabsCount(tabs.i)`

Zahl der Seiten.

**Ausgabe:** bei Fehler 0

```purebasic
anzahl = AUI::TabsCount(reiter)
Debug Str(anzahl) + " Seiten"
```

### TabsGetPage

`Ergebnis.i = AUI::TabsGetPage(tabs.i, index.l)`

Die Seite mit dieser Nummer, von links gezählt ab 0.

**Ausgabe:** Handle der Seite, bei Fehler 0

```purebasic
For i = 0 To AUI::TabsCount(reiter) - 1
  seite = AUI::TabsGetPage(reiter, i)
  Debug AUI::ControlGetText(seite)               ; Beschriftung des Reiters
Next
```

### TabsGetIndex

`Ergebnis.l = AUI::TabsGetIndex(page.i)`

Die Nummer einer Seite, von links gezählt ab 0. Verschiebt der Benutzer Reiter, ändert sie sich.

**Ausgabe:** bei Fehler -1

```purebasic
stelle = AUI::TabsGetIndex(farben) + 1
Debug "Die Seite steht an Stelle " + Str(stelle)
```

### TabsMove

`Ergebnis.l = AUI::TabsMove(page.i, index.l)`

Setzt eine Seite an eine andere Stelle, begrenzt auf die vorhandenen. Die sichtbare Seite bleibt dieselbe, ein
Ereignis gibt es nicht.

**Eingabe:** index = Nummer, die die Seite danach hat, ab 0

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::TabsMove(farben, 0)                         ; ganz nach links
```

### TabsSetClosable

`Ergebnis.l = AUI::TabsSetClosable(object.i, on.l)`

Lässt den Benutzer eine Seite schließen (on <> 0): mit dem Kreuz im Reiter, der mittleren Maustaste, Entf auf dem
Reiter oder Strg+F4. Dann kommt #Event_Close, und EventData() ist die Seite. Sie verschwindet nicht von selbst: Das
Programm gibt sie mit ObjectFree frei oder lässt sie stehen, etwa weil noch etwas zu sichern ist.

**Eingabe:** object = eine Seite, oder das Handle von TabsCreate für alle, auch die später mit TabsAdd angelegten

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::TabsSetClosable(reiter, #True)

; in der Ereignisschleife
If event = AUI::#Event And EventType() = AUI::#Event_Close
  AUI::ObjectFree(EventData())                   ; die Seite mit allem darin
EndIf
```

### TabsSetMovable

`Ergebnis.l = AUI::TabsSetMovable(tabs.i, on.l)`

Lässt den Benutzer Reiter verschieben (on <> 0): durch Ziehen mit der Maus, mit Strg+Umschalt+Pfeil auf dem Reiter
oder mit Strg+Umschalt+Bild auf und ab von überall in der Seite. Danach kommt #Event_Move, und EventData() ist die
Seite; ihre neue Nummer sagt TabsGetIndex. Escape beim Ziehen setzt den Reiter zurück.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::TabsSetMovable(reiter, #True)

; in der Ereignisschleife
If event = AUI::#Event And EventType() = AUI::#Event_Move
  Debug "Neue Stelle: " + Str(AUI::TabsGetIndex(EventData()) + 1)
EndIf
```

## Liste

```purebasic
liste = AUI::ListCreate(view, 20, 20, 200, 180)
For i = 1 To 100000
  AUI::ListAdd(liste, "Eintrag " + i)
Next
AUI::ControlSetValue(liste, 0)                ; wählt den ersten
```

Eine Zeile ist 28 Einheiten hoch. Auch bei sehr vielen Einträgen kostet das Zeichnen nur die sichtbaren.
`#Event_Change` heißt, der Benutzer hat einen anderen Eintrag gewählt; `ControlGetValue` nennt ihn.

`ListSetPicture` setzt ein Bild vor einen Eintrag, bei der ComboBox genauso. Alle Texte rücken dann so weit
ein, dass sie untereinander stehen. Ein Bild darf bei beliebig vielen Einträgen stehen.

Mit `ListSetMultiSelect` wählt der Benutzer mehrere Einträge. `ControlGetValue` nennt dann den, auf dem er
steht, gewählt sind diese:

```purebasic
AUI::ListSetMultiSelect(liste, #True)
; ...
zeile = AUI::ListNextSelected(liste, -1)
While zeile >= 0
  Debug AUI::ListGetText(liste, zeile)
  zeile = AUI::ListNextSelected(liste, zeile)
Wend
```

### ListCreate

`Ergebnis.i = AUI::ListCreate(view.i, x.l, y.l, width.l, height.l)`

Liste, aus der der Benutzer einen Eintrag wählt. ControlSetValue und ControlGetValue sind seine Nummer
ab 0, -1 = keiner; ControlGetText liefert seinen Text. Wählt der Benutzer, kommt AUI::#Event_Change,
bei Doppelklick und Eingabetaste AUI::#Event_Click. Tippen springt zum nächsten passenden Eintrag.

**Ausgabe:** Handle, bei Fehler 0

```purebasic
liste = AUI::ListCreate(view, 20, 20, 200, 180)
AUI::ListAdd(liste, "Hammer")
AUI::ListAdd(liste, "Zange")

; in der Ereignisschleife
If event = AUI::#Event And EventData() = liste
  Select EventType()
    Case AUI::#Event_Change : Debug "Gewählt: " + AUI::ControlGetText(liste)
    Case AUI::#Event_Click  : Debug "Doppelklick oder Eingabetaste"
  EndSelect
EndIf
```

### ListAdd

`Ergebnis.l = AUI::ListAdd(list.i, text.s)`

Hängt einen Eintrag an eine Liste, ComboBox oder Tabelle an, höchstens 4.194.304. Bei einer Tabelle trennt
Chr(10) die Spalten.

**Ausgabe:** Zahl der Einträge danach, bei Fehler 0

```purebasic
AUI::ListAdd(liste, "Hammer")
AUI::ListAdd(tabelle, "Hammer" + #LF$ + "Halle 3" + #LF$ + "12,50")   ; drei Spalten
```

### ListInsert

`Ergebnis.l = AUI::ListInsert(list.i, index.l, text.s)`

Fügt einen Eintrag vor einem anderen ein. Der gewählte bleibt gewählt, auch wenn sich seine Nummer
ändert.

**Eingabe:** index = Nummer des neuen Eintrags, von 0 bis zur Zahl der Einträge

**Ausgabe:** Zahl der Einträge danach, bei Fehler 0

```purebasic
AUI::ListInsert(liste, 0, "Steht jetzt ganz oben")
```

### ListRemove

`Ergebnis.l = AUI::ListRemove(list.i, index.l)`

Entfernt einen Eintrag. War er gewählt, ist er es danach nicht mehr. Ein Ereignis gibt es dafür nicht.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ListRemove(liste, AUI::ControlGetValue(liste))                ; den gewählten Eintrag
```

### ListClear

`Ergebnis.l = AUI::ListClear(list.i)`

Entfernt alle Einträge.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ListClear(liste)
```

### ListCount

`Ergebnis.l = AUI::ListCount(list.i)`

**Ausgabe:** Zahl der Einträge, bei Fehler 0

```purebasic
For i = 0 To AUI::ListCount(liste) - 1
  Debug AUI::ListGetText(liste, i)
Next
```

### ListSetText

`Ergebnis.l = AUI::ListSetText(list.i, index.l, text.s)`

Ändert den Text eines Eintrags, bei einer Tabelle die ganze Zeile. Sein Bild, sein Datenwert und die Auswahl
bleiben. Scheitert es, bleibt der alte.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ListSetText(liste, 0, "Hammer (ausverkauft)")
```

### ListSetPicture

`Ergebnis.l = AUI::ListSetPicture(list.i, index.l, picture.i)`

Gibt einem Eintrag ein kleines Bild vor dem Text, auch in einer ComboBox. Sobald ein Eintrag eines
hat, rücken alle Texte so weit ein, dass sie untereinander stehen. Formen mit der Farbe currentColor
bekommen die Textfarbe. Das Bild darf danach mit ObjectFree() freigegeben werden.

**Eingabe:** picture = Handle von PictureLoad(), PictureFromImage(), AUISvg::Load() oder AUISvg::Parse(), 0 = keins

**Ausgabe:** 1, bei Fehler 0

```purebasic
ordner = AUISvg::Load("ordner.svg")
AUI::ListSetPicture(liste, 0, ordner)
AUI::ListSetPicture(liste, 1, ordner)
AUI::ObjectFree(ordner)
```

### ListSetData

`Ergebnis.l = AUI::ListSetData(list.i, index.l, value.i)`

Merkt sich zu einem Eintrag eine beliebige Zahl, zum Beispiel einen Zeiger oder die Nummer eines Datensatzes.
Sie bleibt bei ihm, auch wenn eine Tabelle sortiert wird oder andere Einträge kommen und gehen.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ListAdd(liste, "Hammer")
AUI::ListSetData(liste, AUI::ListCount(liste) - 1, 4711)           ; Artikelnummer
```

### ListGetData

`Ergebnis.i = AUI::ListGetData(list.i, index.l)`

**Ausgabe:** Zahl von ListSetData(), ohne sie und bei Fehler 0

```purebasic
artikel = AUI::ListGetData(liste, AUI::ControlGetValue(liste))     ; die Nummer aus ListSetData
```

### ListSetMultiSelect

`Ergebnis.l = AUI::ListSetMultiSelect(list.i, on.l)`

Lässt den Benutzer mehrere Einträge einer Liste wählen: mit Strg und Umschalt, Maus, Pfeiltasten und
Leertaste, wie in Windows. ControlGetValue ist dann der Eintrag, auf dem die Tastatur steht, auch wenn er
nicht gewählt ist; ControlSetValue wählt nur diesen einen. AUI::#Event_Change kommt, wenn sich die
Auswahl ändert.

**Eingabe:** on = 1 oder 0. Beim Ausschalten bleibt höchstens ein Eintrag gewählt. Eine ComboBox kann das nicht.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ListSetMultiSelect(liste, #True)
```

### ListSelect

`Ergebnis.l = AUI::ListSelect(list.i, index.l, selected.l)`

Wählt einen Eintrag oder wählt ihn ab. Die übrigen bleiben, wie sie sind, wenn die Liste mehrere erlaubt.
Sonst ist höchstens einer gewählt, wie mit ControlSetValue. Ein Ereignis gibt es dafür nicht.

**Eingabe:** index = Nummer, -1 = alle, ohne Mehrfachauswahl nur zum Abwählen; selected = 1 oder 0

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ListSelect(liste, -1, #True)                ; alle wählen
AUI::ListSelect(liste, 0, #False)                ; nur den ersten nicht
```

### ListIsSelected

`Ergebnis.l = AUI::ListIsSelected(list.i, index.l)`

**Ausgabe:** 1, wenn der Eintrag gewählt ist, sonst 0, auch bei Fehler

```purebasic
If AUI::ListIsSelected(liste, 0)
  Debug "Der erste Eintrag ist gewählt."
EndIf
```

### ListSelectedCount

`Ergebnis.l = AUI::ListSelectedCount(list.i)`

**Ausgabe:** Zahl der gewählten Einträge, bei Fehler 0

```purebasic
AUI::ControlEnable(loeschen, Bool(AUI::ListSelectedCount(liste) > 0))
```

### ListNextSelected

`Ergebnis.l = AUI::ListNextSelected(list.i, after.l)`

Geht die gewählten Einträge von oben nach unten durch: mit after = -1 beginnen, danach das letzte
Ergebnis übergeben.

**Ausgabe:** Nummer des nächsten gewählten Eintrags nach after, -1 = keiner mehr oder Fehler

```purebasic
zeile = AUI::ListNextSelected(liste, -1)
While zeile >= 0
  Debug AUI::ListGetText(liste, zeile)
  zeile = AUI::ListNextSelected(liste, zeile)
Wend
```

### ListGetText

`Text.s = AUI::ListGetText(list.i, index.l)`

Liefert den Text eines Eintrags, bei einem Fehler einen leeren Text. Bei einer Tabelle ist es der Text der ersten
Spalte.

```purebasic
Debug AUI::ListGetText(liste, 0)                 ; der erste Eintrag
```

## Tabelle

```purebasic
tabelle = AUI::TableCreate(view, 20, 20, 420, 240)
AUI::TableAddColumn(tabelle, "Artikel", 180, AUI::#Column_Left)
AUI::TableAddColumn(tabelle, "Lager", 90, AUI::#Column_Center)
AUI::TableAddColumn(tabelle, "Preis", 90, AUI::#Column_Right | AUI::#Column_Number)
For i = 1 To 100000
  AUI::ListAdd(tabelle, "Artikel " + i + #LF$ + "Halle " + Str(i % 7) + #LF$ + StrF(i * 0.25, 2))
  AUI::ListSetData(tabelle, i - 1, i)                             ; Nummer des Datensatzes
Next
```

Eine Tabelle ist eine Liste mit Spalten. `Chr(10)` trennt die Spalten einer Zeile wie beim ListIconGadget. Alle
Funktionen für Listen gelten auch hier: `ListInsert`, `ListRemove`, `ListCount`, `ListSetPicture` für ein Bild in der
ersten Spalte, `ListSetMultiSelect` und so weiter. `#Event_Change` und `#Event_Click` kommen wie bei der Liste.

| Konstante | Bedeutung |
|---|---|
| `#Column_Left` | linksbündig |
| `#Column_Right` | rechtsbündig |
| `#Column_Center` | zentriert |
| `#Column_Number` | nach Zahlen sortieren, sonst nach Text |
| `#Column_Unsorted` | ein Klick auf die Überschrift sortiert nicht |

- **Sortieren:** Ein Klick auf eine Überschrift sortiert aufsteigend, der nächste absteigend, danach kommt `#Event_Sort`.
  Zeilen mit gleichem Inhalt behalten dabei ihre Reihenfolge. Wer erst nach Preis und dann nach Lager sortiert, sieht also
  in jedem Lager die Preise geordnet. Ein Datum sortiert richtig, wenn es mit dem Jahr beginnt, zum Beispiel `2026-12-24`,
  in einer Spalte ohne `#Column_Number`.
- **Zahlen:** Mit `#Column_Number` zählt die erste Zahl in der Zelle, Text davor und dahinter stört nicht: `€ 4,99`, `Regal 12`.
  Ein Strich ist nur dann ein Minus, wenn er nicht direkt hinter einem Buchstaben oder einer Ziffer steht, `A-12` ist also 12. Punkt und
  Komma gelten beide. Kommen beide vor, ist das letzte das Dezimalzeichen; steht dasselbe mehrmals da, gliedert es Tausender. Gibt es nur ein einziges
  und folgen genau drei Ziffern, entscheidet Windows: `1.234` ist auf einem deutschen Rechner 1234, auf einem englischen 1,234. Nach einer 0 oder
  mehr als drei Ziffern kann es nur das Dezimalzeichen sein, `0.125` ist überall ein Achtel. Vorsicht mit `StrD(x, 3)`, das immer einen Punkt schreibt:
  Zwei oder vier Stellen sind überall eindeutig. Zellen ohne Zahl kommen aufsteigend zuerst.
- **Zeilen wiederfinden:** Beim Sortieren ändern sich die Nummern der Zeilen. Was zu welcher gehört, sagt `ListGetData`:

```purebasic
If event = AUI::#Event And EventType() = AUI::#Event_Change And EventData() = tabelle
  Debug "Datensatz " + AUI::ListGetData(tabelle, AUI::ControlGetValue(tabelle))
EndIf
```

- **Breite:** Am rechten Rand einer Überschrift zieht der Benutzer die Spalte breiter oder schmaler, mindestens auf 24.
  Damit sie beim nächsten Start wieder so ist, speichert das Programm am Ende `TableGetColumnWidth`.
- **Waagerecht scrollen:** Sind die Spalten zusammen breiter als die Tabelle, erscheint unten eine zweite Leiste. Dazu gehören
  `ControlSetScrollX` und `ControlGetScrollX`.

Ein fertiges Beispiel ist `examples\Deutsch\Tabelle.pb`.

### TableCreate

`Ergebnis.i = AUI::TableCreate(view.i, x.l, y.l, width.l, height.l)`

Tabelle mit Kopfzeile, zuerst ohne Spalten. Ihre Zeilen sind Einträge wie in einer Liste: ListAdd() hängt
eine an, Chr(10) trennt die Spalten, und alle Funktionen für Listen gelten auch hier. ListGetText() und
ControlGetText() liefern den Text der ersten Spalte. Ein Klick auf eine Überschrift sortiert danach und
meldet AUI::#Event_Sort, am Rand einer Überschrift zieht der Benutzer die Spalte breiter oder schmaler. Ist
nicht für alle Spalten Platz, scrollt die Tabelle waagerecht.

**Ausgabe:** Handle, bei Fehler 0

```purebasic
tabelle = AUI::TableCreate(view, 20, 20, 420, 240)
AUI::TableAddColumn(tabelle, "Artikel", 180, AUI::#Column_Left)
AUI::TableAddColumn(tabelle, "Preis", 90, AUI::#Column_Right | AUI::#Column_Number)
AUI::ListAdd(tabelle, "Hammer" + #LF$ + "12,50")
```

### TableAddColumn

`Ergebnis.l = AUI::TableAddColumn(table.i, title.s, width.l, flags.l)`

Hängt rechts eine Spalte an. Das geht auch, wenn es schon Zeilen gibt. Höchstens 255 passen hinein, danach ist der
Fehlercode AUI::#ErrorCode_OutOfMemory.

**Eingabe:** width = Breite in Pixeln bei 100 %, 0 bis 10000, 0 versteckt sie; flags = AUI::#Column_..., mit |
verbunden

**Ausgabe:** Zahl der Spalten danach, bei Fehler 0

```purebasic
AUI::TableAddColumn(tabelle, "Bestand", 80, AUI::#Column_Right | AUI::#Column_Number)
```

### TableColumnCount

`Ergebnis.l = AUI::TableColumnCount(table.i)`

**Ausgabe:** Zahl der Spalten, auch versteckter, bei Fehler 0

```purebasic
zeile$ = ""
For spalte = 0 To AUI::TableColumnCount(tabelle) - 1
  zeile$ + AUI::TableGetText(tabelle, 0, spalte) + ";"             ; die erste Zeile für eine CSV-Datei
Next
```

### TableSetColumnTitle

`Ergebnis.l = AUI::TableSetColumnTitle(table.i, column.l, title.s)`

Ändert die Überschrift einer Spalte.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::TableSetColumnTitle(tabelle, 1, "Preis in Euro")
```

### TableSetColumnWidth

`Ergebnis.l = AUI::TableSetColumnWidth(table.i, column.l, width.l)`

Ändert die Breite einer Spalte. Ein Ereignis gibt es dafür nicht, auch nicht, wenn der Benutzer zieht.

**Eingabe:** width = Breite in Pixeln bei 100 %, begrenzt auf 0 bis 10000, 0 versteckt sie

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::TableSetColumnWidth(tabelle, 1, 120)
AUI::TableSetColumnWidth(tabelle, 2, 0)          ; versteckt die dritte Spalte
```

### TableGetColumnWidth

`Ergebnis.l = AUI::TableGetColumnWidth(table.i, column.l)`

**Ausgabe:** Breite einer Spalte in Pixeln bei 100 %, auch vom Benutzer gezogen, 0 = versteckt oder Fehler

```purebasic
; vor dem Beenden, damit die Spalten beim nächsten Start so breit sind wie jetzt
WritePreferenceInteger("Breite", AUI::TableGetColumnWidth(tabelle, 0))
```

### TableSetText

`Ergebnis.l = AUI::TableSetText(table.i, row.l, column.l, text.s)`

Ändert den Text einer Zelle, Chr(10) darin wird zu einem Leerzeichen. Die Reihenfolge der Zeilen bleibt, auch
in einer sortierten Tabelle. Scheitert es, bleibt der alte Text.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::TableSetText(tabelle, 0, 1, "13,90")        ; erste Zeile, zweite Spalte
```

### TableSort

`Ergebnis.l = AUI::TableSort(table.i, column.l, descending.l)`

Sortiert die Zeilen nach einer Spalte, wie ein Klick auf ihre Überschrift, aber ohne Ereignis. Zeilen mit
gleichem Inhalt behalten ihre Reihenfolge. Text wird so verglichen, wie es der Benutzer aus Windows kennt:
ohne Groß- und Kleinschreibung, und „Bild 9“ steht vor „Bild 10“. Mit AUI::#Column_Number zählt die erste Zahl
im Text, mit Komma oder Punkt; Zeilen ohne Zahl stehen vor allen anderen. Ein Strich direkt hinter einem Buchstaben
ist kein Minus. Ob „1.234“ mehr als tausend oder etwas mehr als eins ist, richtet sich nach den Einstellungen von
Windows. Die Auswahl bleibt bei ihren Zeilen, deren Nummern ändern sich. Spätere Änderungen sortiert die Tabelle nicht
ein.

**Eingabe:** column = Spalte ab 0, -1 = nicht sortieren, nur den Pfeil entfernen; descending = 1 absteigend,
0 aufsteigend

**Ausgabe:** 1, bei Fehler 0, dann bleibt die Reihenfolge

```purebasic
AUI::TableSort(tabelle, 1, #True)                ; nach der zweiten Spalte, das Größte oben
```

### TableSortedBy

`Ergebnis.l = AUI::TableSortedBy(table.i)`

**Ausgabe:** Spalte, nach der zuletzt sortiert wurde, -1 = keine oder Fehler

```purebasic
; nach neuen Zeilen wieder so sortieren wie vorher
AUI::ListAdd(tabelle, "Zange" + #LF$ + "9,80")
If AUI::TableSortedBy(tabelle) >= 0
  AUI::TableSort(tabelle, AUI::TableSortedBy(tabelle), AUI::TableIsDescending(tabelle))
EndIf
```

### TableIsDescending

`Ergebnis.l = AUI::TableIsDescending(table.i)`

**Ausgabe:** 1, wenn die Tabelle absteigend sortiert ist, sonst 0, auch bei Fehler

```purebasic
; ein Button, der die Reihenfolge umkehrt
AUI::TableSort(tabelle, 0, 1 - AUI::TableIsDescending(tabelle))
```

### TableGetText

`Text.s = AUI::TableGetText(table.i, row.l, column.l)`

Liefert den Text einer Zelle, bei einem Fehler einen leeren Text.

```purebasic
Debug AUI::TableGetText(tabelle, 0, 1)           ; erste Zeile, zweite Spalte
```

## ComboBox

```purebasic
combo = AUI::ComboCreate(view, 20, 20, 200, 30)
AUI::ListAdd(combo, "Hell")
AUI::ListAdd(combo, "Dunkel")
AUI::ControlSetValue(combo, 0)
```

Die Einträge verwalten dieselben Funktionen wie bei der Liste. Aufgeklappt sind höchstens acht Zeilen zu
sehen, das Übrige scrollt. Ändert das Programm währenddessen Einträge oder Auswahl, klappt sie zu.

### ComboCreate

`Ergebnis.i = AUI::ComboCreate(view.i, x.l, y.l, width.l, height.l)`

Auswahl aus einer Liste, die erst beim Anklicken aufklappt. Einträge bekommt sie mit ListAdd() und den
anderen Funktionen für Listen. ControlSetValue und ControlGetValue sind die Nummer des gewählten
Eintrags, -1 = keiner; ControlGetText liefert seinen Text. Meldet AUI::#Event_Change. Hat sie den Fokus, wählt auch
das Mausrad über ihr den nächsten oder vorigen Eintrag.

**Ausgabe:** Handle, bei Fehler 0

```purebasic
groesse = AUI::ComboCreate(view, 20, 20, 200, 30)
AUI::ListAdd(groesse, "Klein")
AUI::ListAdd(groesse, "Groß")
AUI::ControlSetValue(groesse, 0)
```

## Menü

```purebasic
menu    = AUI::MenuCreate(view)
oeffnen = AUI::MenuAdd(menu, "Öffnen" + Chr(9) + "Strg+O")
AUI::MenuAdd(menu, "")                        ; Trennlinie
raster  = AUI::MenuAdd(menu, "Raster zeigen")
AUI::ControlSetValue(raster, 1)               ; mit Häkchen

AUI::MenuShow(menu, button)                   ; klappt unter einem Button auf
AUI::MenuShow(menu, 0)                        ; an der Maus, zum Beispiel bei #WM_CONTEXTMENU
```

Wählt der Benutzer einen Eintrag, meldet dieser `#Event_Click`. Das Häkchen ändert sich dabei nicht von
selbst. `MenuAddSub` hängt statt eines Eintrags ein Untermenü an.

Eine Menüleiste enthält Menüs, die sofort aufklappen. Sie gehört an den oberen Rand der View:

```purebasic
leiste = AUI::MenuBarCreate(view, 0, 0, 600, 32)
datei  = AUI::MenuAddSub(leiste, "&Datei")      ; Alt+D öffnet es
neu    = AUI::MenuAdd(datei, "&Neu" + Chr(9) + "Strg+N")
export = AUI::MenuAddSub(datei, "&Exportieren") ; ein Untermenü
png    = AUI::MenuAdd(export, "als &PNG")
```

Alt oder F10 allein geht in die Leiste, auch wenn ein Gadget von PureBasic im selben Fenster den Fokus hat.
Die Unterstriche sind wie in Windows erst zu sehen, wenn der Benutzer die Tastatur nimmt. `&` hat nur in
Menüs diese Bedeutung, in der Beschriftung anderer Controls ist es ein gewöhnliches Zeichen. Wie lange die Maus
auf einem Eintrag ruhen muss, bis sein Untermenü aufklappt, bestimmt ebenfalls Windows. Gibt es im
Fenster mehrere Leisten, gilt die zuerst angelegte.

### MenuCreate

`Ergebnis.i = AUI::MenuCreate(view.i)`

Legt ein leeres Menü an, zu sehen ist es erst mit MenuShow(). ObjectFree gibt es samt Einträgen frei,
das geschieht auch mit der View.

**Ausgabe:** Handle, bei Fehler 0

```purebasic
menue = AUI::MenuCreate(view)
oeffnen = AUI::MenuAdd(menue, "Öffnen")
loeschen = AUI::MenuAdd(menue, "Löschen")

; in der Ereignisschleife
If event = AUI::#Event And EventData() = oeffnen
  Debug "Öffnen gewählt"
EndIf
```

### MenuAdd

`Ergebnis.i = AUI::MenuAdd(menu.i, text.s)`

Hängt einen Eintrag an, an ein Menü oder ein Untermenü. Wählt ihn der Benutzer, meldet er
AUI::#Event_Click. Ein & vor einem Buchstaben oder einer Ziffer unterstreicht das Zeichen: Mit ihm wählt
der Benutzer den Eintrag im offenen Menü, && ergibt ein &. Was hinter Chr(9) steht, erscheint rechts, zum
Beispiel ein Tastenkürzel; auslösen muss es das Programm. Ein leerer Text ergibt eine Trennlinie.
ControlEnable, ControlShow, ControlSetText und ControlSetPicture gehen wie bei anderen Controls,
ControlSetValue mit 1 setzt ein Häkchen.

**Eingabe:** menu = Handle von MenuCreate() oder MenuAddSub()

**Ausgabe:** Handle des Eintrags, bei Fehler 0

```purebasic
sichern = AUI::MenuAdd(menue, "&Speichern" + Chr(9) + "Strg+S")
AUI::MenuAdd(menue, "")                          ; Trennlinie
raster = AUI::MenuAdd(menue, "&Raster zeigen")
AUI::ControlSetValue(raster, 1)                  ; mit Häkchen
```

### MenuAddSub

`Ergebnis.i = AUI::MenuAddSub(menu.i, text.s)`

Hängt ein Untermenü an, bei einer Menüleiste ein Menü. Seine Einträge bekommt es mit MenuAdd() und
MenuAddSub(). Das Handle steht auch für den Eintrag, der es öffnet: ControlSetText, ControlEnable und
ControlShow ändern ihn, ObjectFree entfernt ihn mit allem darin.

**Eingabe:** menu = Handle von MenuBarCreate(), MenuCreate() oder MenuAddSub(); text wie bei MenuAdd

**Ausgabe:** Handle, bei Fehler 0. AUI::#ErrorCode_LayoutConflict heißt: mehr als 32 Menüs ineinander.

```purebasic
datei  = AUI::MenuAddSub(leiste, "&Datei")       ; ein Menü in der Leiste
export = AUI::MenuAddSub(datei, "&Exportieren")  ; ein Untermenü darin
png    = AUI::MenuAdd(export, "als &PNG")
```

### MenuShow

`Ergebnis.l = AUI::MenuShow(menu.i, control.i)`

Öffnet ein Menü und kehrt sofort zurück. Es schließt sich, wenn der Benutzer etwas wählt, Escape drückt
oder daneben klickt. Ohne sichtbare Einträge erscheint es nicht.

**Eingabe:** control = Control, unter dem es aufklappt, 0 = an der Maus

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::MenuShow(menue, 0)                          ; an der Maus
AUI::MenuShow(menue, mehr)                       ; oder unter einem Button
```

### MenuBarCreate

`Ergebnis.i = AUI::MenuBarCreate(view.i, x.l, y.l, width.l, height.l)`

Menüleiste, zuerst leer. Menüs bekommt sie mit MenuAddSub(), zum Beispiel "&Datei": Alt+D öffnet es dann,
Alt oder F10 allein geht in die Leiste. Reicht die Breite nicht, werden alle schmaler. ObjectFree gibt
alle Menüs mit frei.

**Ausgabe:** Handle, bei Fehler 0

```purebasic
leiste  = AUI::MenuBarCreate(view, 0, 0, 600, 32)
datei   = AUI::MenuAddSub(leiste, "&Datei")      ; Alt+D öffnet es
beenden = AUI::MenuAdd(datei, "&Beenden")
```

## Tooltip

An einem Eintrag eines Menüs kann er erklären, was dieser tut oder warum er gerade gesperrt ist. Bei einem Eintrag mit Untermenü ist
er selten zu sehen, weil das Untermenü meist vorher aufgeht. Screenreader bekommen den Tooltip als Hilfetext, auch wenn ihn die
Maus nicht zeigt.

### ControlSetTooltip

`Ergebnis.l = AUI::ControlSetTooltip(control.i, text.s)`

Gibt einem Control einen Tooltip. Er erscheint, wenn die Maus darauf ruht, auch wenn es gesperrt ist,
und verschwindet bei jedem Klick und Tastendruck. Lange Texte brechen um, Chr(10) beginnt eine Zeile.
Keinen gibt es bei Zeilen, Spalten, Scrollbereichen, Gruppenrahmen, Menüleisten, Trennlinien und bei
dem, was TabsCreate liefert; die Seite eines Reiters nimmt ihn für diesen an. Einträge von Menüs und Menüleisten
können einen haben; geht das Untermenü eines Eintrags auf, verschwindet der Tooltip. In #Custom_MouseMove aufgerufen,
kann jede Stelle eines eigenen Controls ihren eigenen haben.

**Eingabe:** text = Hinweis, leer = keiner

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ControlSetTooltip(loeschen, "Löscht die gewählten Dateien" + #LF$ + "Das lässt sich nicht zurücknehmen.")
```

## Textfeld

### TextFieldSelect

`Ergebnis.l = AUI::TextFieldSelect(field.i, start.l, count.l)`

Wählt Text aus und setzt den Cursor dahinter, im Editor scrollt er dorthin. Die Stelle zählt ab 0 und wird auf den Text begrenzt,
count = 0 setzt nur den Cursor, count < 0 wählt bis zum Ende. Angeschnittene Zeichen kommen ganz in
die Auswahl.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ControlFocus(name)
AUI::TextFieldSelect(name, 0, -1)                ; alles wählen, Tippen ersetzt es
```

### TextFieldReplace

`Ergebnis.l = AUI::TextFieldReplace(field.i, text.s)`

Ersetzt die Auswahl oder fügt Text am Cursor ein, der Cursor steht danach dahinter. Anders als bei ControlSetText
bleibt der Verlauf: Der Benutzer kann es mit Strg+Z in einem Schritt zurücknehmen. Ein leerer Text löscht die
Auswahl. Das geht auch, wenn der Text für den Benutzer schreibgeschützt ist. Ein Ereignis gibt es nicht. Wird der
Text zu lang, bleibt alles, wie es war. Bei Zahlenfeldern geht es nicht.

**Ausgabe:** 1, bei Fehler 0

```purebasic
; fügt das Datum am Cursor ein, Strg+Z nimmt es zurück
AUI::TextFieldReplace(notiz, FormatDate("%dd.%mm.%yyyy", Date()))
```

### TextFieldSelectionStart

`Ergebnis.l = AUI::TextFieldSelectionStart(field.i)`

**Ausgabe:** Anfang der Auswahl oder Stelle des Cursors, ab 0; bei Fehler 0, siehe LastError

```purebasic
vor$ = Left(AUI::ControlGetText(notiz), AUI::TextFieldSelectionStart(notiz))
Debug "Der Cursor steht in Zeile " + Str(CountString(vor$, #LF$) + 1)
```

### TextFieldSelectionLength

`Ergebnis.l = AUI::TextFieldSelectionLength(field.i)`

**Ausgabe:** Anzahl der ausgewählten Zeichen, bei Fehler 0, siehe LastError

```purebasic
wahl$ = Mid(AUI::ControlGetText(notiz), AUI::TextFieldSelectionStart(notiz) + 1, AUI::TextFieldSelectionLength(notiz))
Debug "Ausgewählt: " + wahl$
```

### TextFieldSetPassword

`Ergebnis.l = AUI::TextFieldSetPassword(field.i, on.l)`

Macht daraus ein Passwortfeld (on <> 0) oder wieder ein normales. Es zeigt je Zeichen einen Punkt,
Kopieren und Ausschneiden gehen dann nicht. ControlGetText liefert weiter den Text. Bei Zahlenfeld und
Editor geht es nicht.

**Ausgabe:** 1, bei Fehler 0

```purebasic
passwort = AUI::TextFieldCreate(view, 20, 20, 200, 30, "")
AUI::TextFieldSetPassword(passwort, #True)
```

### TextFieldSetReadOnly

`Ergebnis.l = AUI::TextFieldSetReadOnly(field.i, on.l)`

Schützt den Text vor Änderungen durch den Benutzer (on <> 0) oder gibt ihn wieder frei. Auswählen und
Kopieren gehen weiter, auch ControlSetText.

**Ausgabe:** 1, bei Fehler 0

```purebasic
pfad = AUI::TextFieldCreate(view, 20, 20, 400, 30, "C:\Bilder\Urlaub")
AUI::TextFieldSetReadOnly(pfad, #True)           ; lesen und kopieren, nicht ändern
```

### TextFieldSetFrame

`Ergebnis.l = AUI::TextFieldSetFrame(field.i, on.l)`

Zeigt Textfeld oder Editor ohne Rahmen (on = 0) oder wieder mit, so beginnt jedes. Ohne Rahmen zeichnet es nur Text,
Auswahl und Cursor, was darunter liegt, bleibt zu sehen. Der Text beginnt genau an der linken Kante, im Editor auch
genau an der oberen. Dass das Feld den Fokus hat, zeigt dann nur noch der Cursor; das Programm erfährt es mit
ViewGetFocus. Der Editor behält seine Bildlaufleisten. Beim Zahlenfeld geht es nicht.

**Ausgabe:** 1, bei Fehler 0

```purebasic
suche = AUI::TextFieldCreate(view, 32, 24, 176, 24, "")   ; die Fläche dafür zeichnet ein eigenes Control mit runden Ecken
AUI::TextFieldSetFrame(suche, #False)
```

Ein Rechtsklick, die Menütaste oder Umschalt+F10 öffnen im Textfeld ein Kontextmenü. Es ist deutsch, wenn
Windows deutsch eingestellt ist, sonst englisch; die Windows-Funktion `SetThreadUILanguage` ändert das für das Programm, in
PureBasic mit `Import "kernel32.lib"`. Bei
allen anderen Controls bekommt das übergeordnete Fenster die Nachricht `#WM_CONTEXTMENU`. Dort lässt sich mit
`MenuShow` ein eigenes Menü öffnen, siehe `examples\Deutsch\Aufgaben.pb`.

`TextFieldReplace` fügt Text am Cursor ein oder ersetzt die Auswahl, auch im Editor. Anders als nach `ControlSetText` kann der Benutzer
das mit Strg+Z zurücknehmen. So wird alles auf einmal ersetzt, als ein Schritt:

```purebasic
neu$ = ReplaceString(AUI::ControlGetText(notiz), "alt", "neu")
AUI::TextFieldSelect(notiz, 0, -1)
AUI::TextFieldReplace(notiz, neu$)
```

## Editor

### EditorSetWrap

`Ergebnis.l = AUI::EditorSetWrap(editor.i, on.l)`

Bricht zu lange Zeilen um (on <> 0, so beginnt jeder Editor) oder zeigt sie in einer und lässt dafür
waagerecht scrollen. Eine Zeile mit mehr als 4096 Zeichen wird auch dann geteilt.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::EditorSetWrap(notiz, #False)                ; lange Zeilen nicht umbrechen
```

### EditorAppend

`Ergebnis.l = AUI::EditorAppend(editor.i, text.s)`

Hängt Text an, zum Beispiel eine Zeile an ein Protokoll. Das geht auch bei sehr langem Text schnell.
Cursor, Auswahl und Rückgängig bleiben, wie sie sind, und ein Ereignis gibt es nicht. War das Ende des Texts
zu sehen, scrollt der Editor mit. Ein Zeilenende #CRLF$ darf auf zwei Aufrufe verteilt sein.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::EditorAppend(protokoll, FormatDate("%hh:%ii:%ss", Date()) + "  Verbindung steht" + #LF$)
```

Der Editor ist ein Textfeld mit mehreren Zeilen. `ControlGetText`, `ControlSetText`, `TextFieldSelect`, `TextFieldReplace`,
`TextFieldSelectionStart`, `TextFieldSelectionLength`, `TextFieldSetReadOnly` und `TextFieldSetFrame` gehen bei ihm genauso, auch
Kontextmenü, Rückgängig und Eingabemethoden.

```purebasic
notiz = AUI::EditorCreate(view, 20, 20, 400, 200, "Erste Zeile" + #LF$ + "Zweite Zeile")
zeilen = CountString(AUI::ControlGetText(notiz), #LF$) + 1

protokoll = AUI::EditorCreate(view, 20, 240, 400, 120, "")
AUI::TextFieldSetReadOnly(protokoll, #True)
AUI::EditorSetWrap(protokoll, #False)
AUI::EditorAppend(protokoll, "Gestartet" + #LF$)                   ; scrollt mit, solange das Ende zu sehen ist
```

**Zeilen.** Im Text steht für jeden Zeilenumbruch ein Zeichen, `#LF$`, auch wenn er mit `#CRLF$` gesetzt oder eingefügt
wurde. Dadurch zählt `TextFieldSelect` dieselben Zeichen wie `Mid` und `FindString`, nur ab 0 statt ab 1:
`TextFieldSelect(notiz, FindString(text$, "x") - 1, 1)` wählt den ersten Treffer. In die Zwischenablage kopiert der Editor
`#CRLF$`, wie es andere Programme erwarten. Wer den Text als Datei speichert, schreibt je nach Bedarf
`ReplaceString(text$, #LF$, #CRLF$)`.

**Tabulator.** Tab wechselt wie überall das Control, damit niemand in einem Editor festsitzt. Einen Tabulator fügt
Strg+Tab ein, in einem Reiter wechselt das dessen Seite; Einfügen aus der Zwischenablage geht immer.

**Lange Texte.** Ein Editor fasst 16.777.216 Zeichen. Mehr lehnt `ControlSetText` mit `#ErrorCode_TextTooLong` ab, und der
alte Text bleibt. Gesetzt wird nur, was zu sehen ist. Auf einem i7-12700K dauert ein Tastendruck bis zum fertigen Bild:

| Text | üblich | längster |
|---|---|---|
| 1.000 bis 1.000.000 Zeichen | 0,4 bis 0,6 ms | 2 ms |
| 16 Millionen Zeichen in Zeilen zu 80 | 0,5 bis 2,4 ms | 8 ms |
| 16 Millionen Zeichen in einer einzigen Zeile, mit Umbruch | 5 ms | 25 ms |
| dasselbe ohne Umbruch | 5 ms | 110 ms |

Der Text belegt 2,2 Byte je Zeichen, beim Schreiben wegen der Reserve bis zu 3,6. Rückgängig reicht 1.000 Schritte zurück und merkt
sich dafür höchstens 16 Millionen Zeichen. Weil nicht jede Reihe gesetzt ist, schätzt die Bildlaufleiste in langen Texten mit Umbruch
deren Zahl und wird beim Scrollen genauer. Ohne Umbruch kennt sie nur die Breite der Zeilen, die schon einmal zu sehen
waren. Eine Zeile mit mehr als 4096 Zeichen teilt der Editor auch ohne Umbruch, möglichst an einem Leerzeichen.

Für ein Protokoll ist `EditorAppend` der richtige Weg. `ControlSetText` mit dem ganzen Text baut alles neu auf, setzt den Cursor
an den Anfang und leert den Verlauf.

Ein fertiges Beispiel ist `examples\Deutsch\Notizen.pb`.

## Zahlenfeld

### NumberFieldSetDecimals

`Ergebnis.l = AUI::NumberFieldSetDecimals(field.i, decimals.l)`

Stellt ein Zahlenfeld auf Kommazahlen um. Es zeigt immer so viele Nachkommastellen, mit dem Zeichen aus den
Einstellungen von Windows; tippen lassen sich Komma und Punkt. Wert und Bereich bleiben ganze Zahlen und zählen die
kleinste Stelle: Bei zwei Stellen steht 1250 für 12,50, und ControlSetRange(feld, 0, 10000) erlaubt 0 bis 100. Beim
Zählen rundet so nie etwas. Der Wert selbst ändert sich hier nicht.

**Eingabe:** decimals = 0 bis 9, 0 = ganze Zahlen; anderes zählt wie der nächste erlaubte Wert

**Ausgabe:** 1, bei Fehler 0

```purebasic
preis = AUI::NumberFieldCreate(view, 20, 20, 120, 30, 0, 100000)   ; 0,00 bis 1000,00
AUI::NumberFieldSetDecimals(preis, 2)
AUI::ControlSetValue(preis, 1995)                ; zeigt 19,95
Debug AUI::ControlGetValue(preis) / 100.0        ; 19.95
```

### NumberFieldSetStep

`Ergebnis.l = AUI::NumberFieldSetStep(field.i, units.l)`

Ändert, wie weit Pfeile, Pfeiltasten und Mausrad zählen. Bild auf und ab zählen zehnmal so weit. Am Anfang ist es 1.

**Eingabe:** units = Schritt in der kleinsten Stelle, bei zwei Nachkommastellen also 25 für 0,25; unter 1 zählt wie 1

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::NumberFieldSetStep(preis, 25)               ; bei zwei Stellen zählen die Pfeile um 0,25
```

```purebasic
preis = AUI::NumberFieldCreate(view, 20, 20, 120, 30, 0, 100000)   ; 0,00 bis 1000,00
AUI::NumberFieldSetDecimals(preis, 2)
AUI::NumberFieldSetStep(preis, 25)                                 ; die Pfeile zählen in Schritten von 0,25
AUI::ControlSetValue(preis, 1995)                                  ; 19,95
Debug AUI::ControlGetValue(preis) / 100.0
```

Weil Wert und Bereich 32 Bit haben, reicht es mit zwei Stellen bis rund 21 Millionen. Eingefügter Text wird nur
übernommen, wenn er ganz als Zahl passt: Aus „1.234,50“ mit Tausenderpunkt wird nichts anderes.

## Fotos und andere Bilder

`PictureLoad` liest PNG, JPEG, BMP, TIFF und GIF, `PictureFromImage` übernimmt ein Bild von PureBasic. Danach geht es überall, wo auch
eines aus SVG geht: in `ImageCreate`, `ControlSetPicture`, `ListSetPicture` und in eigenen Controls mit `PaintPicture`. Einen Decoder wie
`UsePNGImageDecoder()` braucht `PictureLoad` nicht, das erledigt Windows.

```purebasic
foto = AUI::PictureLoad("urlaub.jpg")
AUI::ImageCreate(view, 20, 20, 300, 200, foto)
AUI::ObjectFree(foto)                        ; das Control zeigt es weiter
```

- **Größe:** Ein Foto erscheint so groß, wie es in die Fläche passt, ohne es zu verzerren. Beim Verkleinern zählt jedes Pixel mit, feine
  Muster flimmern deshalb nicht. Passt es genau, bleibt jedes Pixel, wie es ist.
- **Speicher:** Jedes Pixel braucht vier Byte, ein Foto mit 24 Millionen Pixeln also 96 MB. Zeigt ein Programm viele kleine Vorschaubilder,
  verkleinert es sie besser vorher mit `ResizeImage()` und nimmt `PictureFromImage`.
- **Grenzen:** Mehr als 64 Millionen Pixel oder 1 GB große Dateien ergeben `#ErrorCode_PictureTooBig`. Kaputte und abgeschnittene Dateien ergeben
  `#ErrorCode_InvalidPicture`, fehlende `#ErrorCode_FileNotFound`.
- **Drehung:** Steht in einem JPEG oder TIFF, wie herum die Kamera gehalten wurde, kommt das Foto aufrecht. In PNG gilt diese Angabe nicht.
- **Nicht beachtet** werden Farbprofile und alle weiteren Bilder in GIF und TIFF. Formate wie WebP oder HEIC gehen nur, wenn Windows sie auf
  dem Rechner lesen kann, zugesagt sind sie nicht.

### PictureLoad

`Ergebnis.i = AUI::PictureLoad(file.s)`

Liest ein Foto oder ein anderes Bild aus einer Datei: PNG, JPEG, BMP, TIFF oder GIF, davon das erste Bild. Es geht überall, wo
auch ein Bild aus SVG geht. Handyfotos kommen aufrecht, transparente Stellen bleiben transparent.

**Ausgabe:** Handle, frei mit ObjectFree(), bei Fehler 0

```purebasic
foto = AUI::PictureLoad("urlaub.jpg")
If foto = 0
  Debug "Nicht geladen, Fehlercode " + Str(AUI::LastError())
EndIf
```

### PictureFromImage

`Ergebnis.i = AUI::PictureFromImage(image.i)`

Macht aus einem Bild von PureBasic eines für AsmUI, zum Beispiel nach CatchImage() oder wenn das Programm es selbst
gezeichnet hat, dann erst nach StopDrawing(). Es ist eine Kopie, FreeImage() darf danach kommen.

**Eingabe:** image = ImageID() eines Bildes. Bei 32 Bit gilt sein Alphakanal; ist er überall 0, zählt das Bild als deckend

**Ausgabe:** Handle, frei mit ObjectFree(), bei Fehler 0

```purebasic
farben = CreateImage(#PB_Any, 256, 40)           ; ein Farbverlauf, den das Programm selbst zeichnet
If StartDrawing(ImageOutput(farben))
  For x = 0 To 255
    Line(x, 0, 1, 40, RGB(x, 0, 255 - x))
  Next
  StopDrawing()
EndIf
bild = AUI::PictureFromImage(ImageID(farben))
FreeImage(farben)                                ; AsmUI hat eine Kopie
AUI::ImageCreate(view, 20, 20, 256, 40, bild)
AUI::ObjectFree(bild)
```

### PictureWidth

`Ergebnis.f = AUI::PictureWidth(picture.i)`

Breite eines Fotos in Pixeln, bei einem SVG die Breite, die darin steht, in Pixeln bei 100 % Skalierung.

**Ausgabe:** Breite, bei Fehler 0

```purebasic
AUI::ImageCreate(view, 20, 20, AUI::PictureWidth(bild), AUI::PictureHeight(bild), bild)   ; in Originalgröße
```

### PictureHeight

`Ergebnis.f = AUI::PictureHeight(picture.i)`

Höhe eines Fotos in Pixeln, bei einem SVG die Höhe, die darin steht, in Pixeln bei 100 % Skalierung.

**Ausgabe:** Höhe, bei Fehler 0

```purebasic
; 300 breit und so hoch, dass nichts leer bleibt
AUI::ImageCreate(view, 20, 20, 300, 300 * AUI::PictureHeight(bild) / AUI::PictureWidth(bild), bild)
```

## Bilder aus SVG

AsmUI liest SVG-Dateien und zeichnet sie in jeder Größe scharf, als eigenes Control oder als Icon in einem
Button. Der Leser steckt in `AsmUI_Svg.pbi`. Diese Datei statt `AsmUI.pbi` einbinden, das Programm wird
dadurch rund 350 KB größer.

```purebasic
XIncludeFile "AsmUI\AsmUI_Svg.pbi"

bild = AUISvg::Load("speichern.svg")
AUI::ImageCreate(view, 20, 20, 64, 64, bild)
AUI::ControlSetPicture(button, bild)
AUI::ObjectFree(bild)                        ; beide Controls zeigen es weiter
```

Soll das SVG im Programm stecken, liest `AUISvg::Parse(PeekS(?Bild, ?BildEnde - ?Bild, #PB_UTF8 | #PB_ByteLength))`
eine Datei, die mit `IncludeBinary` eingebunden ist.

Unterstützt werden alle Grundformen und Pfade, Gruppen, `use` und `symbol`, `transform`, `viewBox`, Flächen
und Konturen, auch gestrichelte, Deckkraft, lineare und radiale Verläufe, rechteckige Ausschnitte und einfache
Regeln in `<style>`. Nicht gezeichnet werden eingebettete Bilder, Filter, Masken, Muster und Pfeilspitzen. Wie im Browser ist von `symbol`
und einem inneren `svg` nur zu sehen, was in ihrer Fläche liegt, außer mit `overflow="visible"`. Sind sie schräg gedreht, gilt das kleinste
gerade Rechteck darum, und `Report()` nennt `gedrehter Ausschnitt`. Selbst vereinbarte Abkürzungen
(`<!ENTITY name "...">`) wirken in Attributen, im Text einer Zeichnung bleiben sie als `&name;` stehen.

**SVG aus fremder Quelle** darf beliebig kaputt sein: Was nicht geht, liefert 0 und einen Fehlercode. Zu groß, zu tief verschachtelt oder zu
aufwendig bedeutet `#ErrorCode_PictureTooBig`. Eine kleine Datei kann trotzdem lange dauern, denn mit `use` und Strichmustern beschreiben wenige
Zeichen Tausende Formen. Wer Dateien von Unbekannten öffnet, sollte damit rechnen, dass eine absichtlich bösartige das Fenster aufhält: beim Lesen
einige Sekunden, beim Zeichnen in einer großen Fläche auch länger. Mit eingeschaltetem Debugger dauert das Lesen ein Mehrfaches.

**Gestrichelte Linien** folgen `stroke-dasharray`, `stroke-dashoffset` und `pathLength`. Durchgezogen bleibt eine Linie,
wenn ihr Muster ungültig ist oder mehr als 128 Längen hat, dann nennt es `Report()`, und wenn mehr als 65.536 Striche und
Lücken entstünden.

**Text** in der Zeichnung wird zu einer Form wie jede andere: Drehen, Verläufe und Konturen funktionieren. Es
gelten Schriftart, Größe, Stärke, kursiv, `letter-spacing`, `text-anchor`, `dominant-baseline`, `tspan` mit
eigenem Platz und `text-decoration` für Striche unter, über und durch den Text. Zu beachten ist:

- Fehlt die Schrift auf dem Rechner und unter denen aus `FontFromMemory`, erscheint die nächste aus `font-family`, sonst Segoe UI. Dann ist der Text
  anders breit, und `Report()` nennt die Schrift.
- Schriften, die im SVG stecken, Text an einem Pfad und automatischer Umbruch werden nicht unterstützt.
- Striche am Text liegen, wo die Schrift es vorgibt. Gepunktete, gewellte und doppelte erscheinen als einfacher
  Strich, eine eigene Dicke oder ein eigener Abstand gilt nicht. `Report()` nennt beides.
- Sehr kleine Schrift wirkt etwas weicher als die eines Labels.
- Screenreader lesen den Text eines Bildes nicht. Seinen Sinn nennt `AUI::ControlSetAccessibleName`. Anders ist es im
  Hintergrund einer Oberfläche, siehe „Oberfläche aus SVG“.

### Farben des Designs in SVG

Eine Farbe in der Zeichnung kann aus dem Design kommen. Sie wechselt dann mit hell und dunkel, mit eigenen
Farben und mit dem hohen Kontrast von Windows, in Bildern, Icons und Oberflächen. Eine Datei reicht so für alle Designs.

| Name | Farbe |
|---|---|
| `theme-background` | Grund der View |
| `theme-surface` | Fläche von Buttons und Karten |
| `theme-field` | Grund von Eingabefeldern und Listen |
| `theme-text` | Schrift |
| `theme-border` | Ränder und Linien |
| `theme-accent` | Akzentfarbe |
| `theme-accent-text` | Schrift auf der Akzentfarbe |
| `theme-disabled-text` | Schrift gesperrter Controls |

Es sind dieselben Farben wie bei `ThemeGetColor`. Es gibt zwei Schreibweisen, beide für Flächen, Konturen und Verläufe:

- **Im Zeichenprogramm als Farbmuster.** In Inkscape bei „Füllung und Kontur“ die Art „Farbmuster“ wählen und das Farbmuster
  `theme-accent` nennen. Seine Farbe gilt im Zeichenprogramm, in AsmUI gilt die des Designs. Allgemein ist das ein Verlauf mit
  nur einer Farbe, dessen `id` oder Bezeichnung so heißt.
- **Von Hand als Variable:** `fill="var(--theme-accent, #0067c0)"`. Die zweite Farbe gilt in Browsern. Inkscape zeigt
  solche Flächen schwarz, lässt die Angabe beim Speichern aber stehen.

```xml
<rect width="560" height="60" fill="var(--theme-accent, #0067c0)"/>
<text x="20" y="38" fill="var(--theme-accent-text, #fff)">Einstellungen</text>
```

Einen vertippten Namen nennt `AUISvg::Report()` als `Farbe --theme-akzent`. Was bei hohem Kontrast gilt, steht unter „Hoher
Kontrast“. Beispiele sind `examples\Deutsch\SvgFormular.pb` mit Farbmustern und `examples\Deutsch\SvgReiter.pb` mit Variablen.

### AUISvg::Load

`Ergebnis.i = AUISvg::Load(file$)`

Liest ein Bild aus einer SVG-Datei, höchstens 16 MB groß.

**Ausgabe:** Handle des Bildes, bei Fehler 0

```purebasic
logo = AUISvg::Load("logo.svg")
If logo = 0
  Debug "Nicht geladen, Fehlercode " + Str(AUI::LastError())
EndIf
```

### AUISvg::Parse

`Ergebnis.i = AUISvg::Parse(svg$)`

Liest ein Bild aus einem Text, der das SVG enthält.

**Ausgabe:** Handle des Bildes, bei Fehler 0

```purebasic
haken = AUISvg::Parse("<svg viewBox='0 0 16 16'><path d='M3 8l4 4 6-8' fill='none' stroke='currentColor' stroke-width='2'/></svg>")
uebernehmen = AUI::ButtonCreate(view, 20, 20, 150, 40, "Übernehmen")
AUI::ControlSetPicture(uebernehmen, haken)
AUI::ObjectFree(haken)
```

### AUISvg::Report

`Text.s = AUISvg::Report()`

Nennt, was im zuletzt gelesenen SVG nicht unterstützt ist, je Zeile mit der Anzahl, zum Beispiel
`filter: 2` oder `Schrift Frutiger: 1`, bei einer Oberfläche auch fragliche Namen wie `doppelter Name button-save: 1`. Leer bedeutet:
Es gibt nichts zu melden. Nach 1000 verschiedenen Zeilen zählt `weitere` den Rest.

```purebasic
logo = AUISvg::Load("logo.svg")
If AUISvg::Report() <> ""
  Debug "Im Bild fehlt:" + #LF$ + AUISvg::Report()
EndIf
```

## Oberfläche aus SVG

Ein ganzes Formular lässt sich in Inkscape, Figma oder einem anderen Zeichenprogramm gestalten. Für jedes
Control liegt dort ein Rechteck oder eine Gruppe, deren Name sagt, was daraus wird. Alles ohne einen
solchen Namen bleibt Bild und liegt als Hintergrund darunter.

```xml
<svg xmlns="http://www.w3.org/2000/svg" width="420" height="200">
  <rect id="back-card-lrtb" x="10" y="10" width="400" height="180" rx="8" fill="#fff"/>
  <text id="label-name" x="30" y="50">Name</text>
  <rect id="field-name-lr" x="100" y="30" width="290" height="30"/>
  <g id="button-save-rb"><rect x="270" y="140" width="120" height="34"/><text>Speichern</text></g>
</svg>
```

```purebasic
XIncludeFile "AsmUI\AsmUI_Svg.pbi"

gui = AUISvg::GuiLoad(view, "formular.svg")
AUI::LayoutFill(gui, 0)                      ; wächst mit der View
speichern = AUISvg::GuiControl(gui, "button-save")
name      = AUISvg::GuiControl(gui, "field-name")
```

Der Name besteht aus Art, eigenem Namen und auf Wunsch den Rändern: `button-save-rb`. In Inkscape ist das die
Bezeichnung oder die ID in den Objekteigenschaften, in Figma der Name der Ebene (beim Export „id“-Attribut
einschalten). Groß- und Kleinschreibung ist egal.

| Name | Ergebnis |
|---|---|
| `label-…` | Label. Es darf auch direkt ein Text sein, dann steht es an dessen Stelle |
| `button-…` | Button |
| `checkbox-…`, `switch-…` | Checkbox, Schalter |
| `option-farbe-rot` | Optionsfeld. Alle mit demselben Mittelteil, hier `option-farbe-`, gehören zu einer Gruppe |
| `field-…`, `password-…`, `readonly-…` | Textfeld, Passwortfeld, Nur-Lesen-Feld |
| `editor-…` | Editor; mehrere Zeilen setzt das Programm mit `ControlSetText` |
| `number-…` | Zahlenfeld von 0 bis 100 |
| `slider-…`, `knob-…`, `progress-…` | Slider, Drehregler, Fortschrittsbalken von 0 bis 100 |
| `list-…`, `combo-…` | Liste, ComboBox; die Einträge fügt das Programm mit `ListAdd` hinzu |
| `table-…` | Tabelle; die Spalten fügt das Programm mit `TableAddColumn` hinzu |
| `menubar-…` | Menüleiste; die Menüs fügt das Programm mit `MenuAddSub` hinzu |
| `group-…` | Gruppenrahmen mit den Controls, die in dieser Gruppe der Zeichnung liegen |
| `tabs-…`, darin `page-…` | Reiter und ihre Seiten |
| `scroll-…` | Scrollbereich |
| `image-…` | Bild-Control, das genau diesen Teil der Zeichnung zeigt |
| `back-…` | bleibt Hintergrund, geht aber mit der Größe mit, siehe Ränder |

Den Bereich 0 bis 100 ändert `ControlSetRange`.

**Ränder.** Die Buchstaben am Ende sagen, woran etwas haftet, wenn die Oberfläche größer wird als der
Entwurf: `l` links, `r` rechts, `t` oben, `b` unten. `lr` wird also breiter, `rb` bleibt in der rechten
unteren Ecke, ohne Angabe gilt links oben. Eine Fläche `back-…-lr` wird breiter, ohne dass sich runde Ecken
oder Linien verziehen; bei einer Gruppe gilt das für alles darin, auch für Controls ohne eigene Ränder. Text
darin wird nicht breiter: Er rückt mit dem Rand, auf dessen Seite er steht, über der Mitte bleibt er mittig.
Kleiner als der Entwurf wird nichts, dann ist nur ein Ausschnitt zu sehen.

**Behälter.** Gruppenrahmen, Seiten und Scrollbereiche enthalten, was in ihrer Gruppe der Zeichnung einen Namen
hat, jedes an der Stelle, an der es gezeichnet ist. Auch Behälter dürfen darin liegen. Alles ohne Namen ist nur
Platzhalter: Seine Fläche bestimmt die Größe, gezeichnet wird es nicht. Was zu sehen sein soll, heißt
`image-…` oder `back-…`. Ränder zählen innerhalb eines Behälters bis zu dessen Rand.

```xml
<g id="tabs-main-lrtb"><rect x="20" y="20" width="400" height="260"/>
  <g id="page-allgemein"><title>Allgemein</title>
    <g id="group-kunde"><rect x="36" y="70" width="180" height="90"/><text x="44" y="82">Kunde</text>
      <rect id="field-name" x="48" y="106" width="150" height="30"/></g></g>
  <g id="page-anzeige" display="none"><title>Anzeige</title>
    <g id="option-farbe-rot"><rect x="36" y="70" width="120" height="24"/><text>Rot</text></g>
    <g id="option-farbe-blau"><rect x="36" y="98" width="120" height="24"/><text>Blau</text></g></g>
</g>
```

Die Seiten liegen in der Zeichnung übereinander, am besten als Ebenen. Sie zählen auch dann, wenn ihre Ebene
gerade ausgeblendet ist. Die Reiter selbst sind 36 hoch, darunter beginnt die Seite. In einem Scrollbereich
darf der Inhalt unten über die Fläche hinausragen, rechts sind 14 für die Leiste freizuhalten. Ein
Ausschnitt (`clip-path`) darf nicht um die Controls liegen, er schneidet sie ab.

**Beschriftung.** Es gilt der Titel des Elements (`<title>`, in Inkscape in den Objekteigenschaften), sonst
der Text in der Gruppe, bei Rahmen und Seiten der erste, der zu keinem Control darin gehört. Bei Textfeld,
Nur-Lesen-Feld und Editor ist es der Inhalt. Controls zeichnen sich selbst: Von einem
Platzhalter zählt nur die Fläche, nicht Farbe oder Schrift. Ein Label, das aus einem Text entsteht, ist genau
so breit wie dieser. Soll das Programm später einen längeren Text eintragen, besser ein Rechteck nehmen.

**Name für Screenreader.** Eine Beschreibung (`<desc>`, in Inkscape in den Objekteigenschaften) wirkt wie
`AUI::ControlSetAccessibleName`. Bei Controls ohne eigene Beschriftung genügt dafür der Titel. Nötig ist
das nur, wenn sich kein Name von selbst ergibt, siehe „Barrierefreiheit“.

**Text im Hintergrund.** Was in der Zeichnung ein `<text>` ohne eigenen Namen ist, lesen Screenreader an seiner Stelle vor,
auch wenn der Hintergrund mit der Größe mitgeht. Zu tun ist dafür nichts. Zu beachten ist:

- Er benennt kein Feld. Steht der Text für ein Eingabefeld, gehört er in ein Label: `label-…` unmittelbar vor dem Feld.
- Nicht vorgelesen wird, was niemand sieht: ausgeblendeter Text, solcher ganz außerhalb der Zeichnung oder ganz hinter Button,
  Eingabefeld, Liste, Tabelle, ComboBox oder Menüleiste, und Zeichen aus Symbolschriften.
- In Pfade umgewandelter Text ist kein Text mehr. Figma exportiert Schrift so, solange „Outline text“ eingeschaltet ist.
- Text in `image-…` gehört zum Bild, dort gilt dessen Titel oder Beschreibung.
- Nach 2.000 Texten ist Schluss, dann nennt `Report()` den Rest.
- Bei hohem Kontrast verschwindet Text in festen Farben vom Bildschirm, vorgelesen wird er trotzdem.

**Reihenfolge.** Die Tabulatortaste folgt der Reihenfolge in der Datei, also der Ebenenliste von unten nach
oben. Der Hintergrund liegt immer unter allen Controls.

Doppelte, unvollständige und vermutlich vertippte Namen nennt `AUISvg::Report()`, von mehreren gleichen
Namen entsteht nur das erste Control, auch wenn sie in verschiedenen Behältern liegen. Ausgeblendete Elemente
ergeben kein Control, außer Seiten. Fertige Beispiele sind
`examples\Deutsch\SvgFormular.pb` und `examples\Deutsch\SvgReiter.pb`.

Das Handle verhält sich wie das einer Zeile oder Spalte: `LayoutFill`, `LayoutAdd` in ein anderes Layout und
`ControlResize` funktionieren, eigene Einträge nimmt es nicht an. `AUI::ObjectFree` entfernt die Oberfläche
samt allen Controls darin.

### AUISvg::GuiLoad

`Ergebnis.i = AUISvg::GuiLoad(view, file$)`

Legt alle Controls aus einer SVG-Datei an, höchstens 16 MB groß. Sie stehen zuerst links oben, so groß wie
im Entwurf. Scheitert etwas, bleibt nichts zurück.

**Ausgabe:** Handle der Oberfläche, bei Fehler 0

```purebasic
gui = AUISvg::GuiLoad(view, "formular.svg")
If gui
  AUI::LayoutFill(gui, 0)                        ; wächst mit der View
EndIf
```

### AUISvg::GuiParse

`Ergebnis.i = AUISvg::GuiParse(view, svg$)`

Wie `GuiLoad`, aber aus einem Text, der das SVG enthält.

**Ausgabe:** Handle der Oberfläche, bei Fehler 0

```purebasic
gui = AUISvg::GuiParse(view, PeekS(?Formular, ?FormularEnde - ?Formular, #PB_UTF8 | #PB_ByteLength))

DataSection
  Formular: : IncludeBinary "formular.svg" : FormularEnde:
EndDataSection
```

### AUISvg::GuiControl

`Ergebnis.i = AUISvg::GuiControl(gui, name$)`

Sucht ein Control nach Art und Namen ohne die Ränder, zum Beispiel `"button-save"`.

**Ausgabe:** Handle des Controls, bei Fehler 0. `AUI::#ErrorCode_NameNotFound` heißt: Es gibt keins mit
diesem Namen.

```purebasic
speichern = AUISvg::GuiControl(gui, "button-save")
name = AUISvg::GuiControl(gui, "field-name")
AUI::ControlFocus(name)
```

### AUISvg::GuiWidth

`Ergebnis.l = AUISvg::GuiWidth(gui)`

Breite des Entwurfs in logischen Einheiten, zum Beispiel als kleinste Breite des Fensters.

**Ausgabe:** Breite, bei Fehler 0

```purebasic
WindowBounds(0, AUISvg::GuiWidth(gui), AUISvg::GuiHeight(gui), #PB_Ignore, #PB_Ignore)   ; nicht kleiner als der Entwurf
```

### AUISvg::GuiHeight

`Ergebnis.l = AUISvg::GuiHeight(gui)`

Höhe des Entwurfs in logischen Einheiten.

**Ausgabe:** Höhe, bei Fehler 0

```purebasic
ResizeWindow(0, #PB_Ignore, #PB_Ignore, AUISvg::GuiWidth(gui), AUISvg::GuiHeight(gui))   ; so groß wie der Entwurf
```

## Zeilen und Spalten

Ein Layout berechnet Lage und Größe seiner Controls. Beim Anlegen genügen dann überall Nullen. Zeilen und
Spalten lassen sich schachteln. Am schnellsten geht der Aufbau, wenn `LayoutFill` zuletzt kommt.

```purebasic
seite = AUI::ColumnCreate(view, 10)
zeile = AUI::RowCreate(view, 10)
AUI::LayoutAdd(zeile, AUI::LabelCreate(view, 0, 0, 0, 0, "Name", 0), 80, 0)  ; 80 breit
AUI::LayoutAdd(zeile, AUI::TextFieldCreate(view, 0, 0, 0, 0, ""), 100, 1)    ; der Rest, mindestens 100
AUI::LayoutAdd(seite, zeile, 30, 0)                                          ; 30 hoch
AUI::LayoutFill(seite, 20)
```

Beim Ändern der Fenstergröße genügt ein `AUI::ViewResize()`, am besten in einer Prozedur, die
`BindEvent(#PB_Event_SizeWindow, …)` aufruft: So läuft es schon, während der Benutzer am Rand zieht. Die
Tab-Reihenfolge ist die, in der die Controls angelegt wurden. Fertig zum Ausprobieren steht das im
Beispiel `examples\Deutsch\Formular.pb`.

### RowCreate

`Ergebnis.i = AUI::RowCreate(view.i, gap.l)`

Legt eine Zeile an: Ihre Einträge stehen nebeneinander und sind so hoch wie die Zeile. Sie braucht
danach LayoutFill, LayoutAdd oder ControlResize, um einen Platz zu bekommen.

**Eingabe:** gap = Abstand zwischen zwei Einträgen

**Ausgabe:** Handle, bei Fehler 0

```purebasic
zeile = AUI::RowCreate(view, 10)
AUI::LayoutAdd(zeile, AUI::ButtonCreate(view, 0, 0, 0, 0, "Ja"), 100, 0)
AUI::LayoutAdd(zeile, AUI::ButtonCreate(view, 0, 0, 0, 0, "Nein"), 100, 0)
AUI::ControlResize(zeile, 20, 20, 210, 34)
```

### ColumnCreate

`Ergebnis.i = AUI::ColumnCreate(view.i, gap.l)`

Legt eine Spalte an: Ihre Einträge stehen untereinander und sind so breit wie die Spalte. Sonst wie
RowCreate.

**Ausgabe:** Handle, bei Fehler 0

```purebasic
seite = AUI::ColumnCreate(view, 10)
AUI::LayoutAdd(seite, AUI::TextFieldCreate(view, 0, 0, 0, 0, ""), 30, 0)   ; 30 hoch
AUI::LayoutAdd(seite, AUI::ListCreate(view, 0, 0, 0, 0), 100, 1)           ; der Rest, mindestens 100
AUI::LayoutFill(seite, 20)
```

### LayoutAdd

`Ergebnis.l = AUI::LayoutAdd(layout.i, control.i, size.l, grow.l)`

Hängt ein Control oder ein weiteres Layout derselben View hinten an. Ab jetzt bestimmt das Layout
dessen Lage und Größe. Versteckte Controls belegen keinen Platz.

**Eingabe:** size = Mindestbreite in einer Zeile, Mindesthöhe in einer Spalte; grow = Anteil am Platz,
der übrig bleibt, 0 = feste Größe. Beide werden auf 0 bis 65535 begrenzt.

**Ausgabe:** 1, bei Fehler 0. AUI::#ErrorCode_LayoutConflict heißt: Das Control ist schon in einem
Layout, gehört zu einer anderen View oder einem anderen Scrollbereich, das Layout enthielte sich selbst oder mehr als 32 Ebenen.

```purebasic
zeile = AUI::RowCreate(view, 10)
AUI::LayoutAdd(zeile, AUI::LabelCreate(view, 0, 0, 0, 0, "Name", AUI::#Label_Left), 80, 0)   ; 80 breit
AUI::LayoutAdd(zeile, AUI::TextFieldCreate(view, 0, 0, 0, 0, ""), 100, 1)                    ; der Rest
AUI::LayoutAdd(seite, zeile, 30, 0)                                                          ; 30 hoch
```

### LayoutSpace

`Ergebnis.l = AUI::LayoutSpace(layout.i, size.l, grow.l)`

Hängt einen leeren Zwischenraum an, Werte wie bei LayoutAdd. LayoutSpace(Zeile, 0, 1) schiebt alles
Folgende an den rechten Rand.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::LayoutSpace(zeile, 0, 1)                    ; schiebt den Button an den rechten Rand
AUI::LayoutAdd(zeile, AUI::ButtonCreate(view, 0, 0, 0, 0, "Schließen"), 120, 0)
```

### LayoutFill

`Ergebnis.l = AUI::LayoutFill(layout.i, margin.l)`

Lässt ein Layout die ganze View ausfüllen, auch nach jedem ViewResize. ControlResize beendet das. Liegt
es in einem Scrollbereich, füllt es diesen und wird höher, wenn seine Einträge mehr Platz brauchen:
Dann erscheint die Bildlaufleiste.

**Eingabe:** margin = Rand auf allen vier Seiten

**Ausgabe:** 1, bei Fehler 0. AUI::#ErrorCode_LayoutConflict heißt: Es liegt selbst in einem Layout.

```purebasic
AUI::LayoutFill(seite, 20)                       ; ringsum 20 Rand
```

## Helles und dunkles Design

| Konstante | Bedeutung |
|---|---|
| `#Theme_Light` | Hintergrund wie die Fenster von Windows |
| `#Theme_Dark` | heller Text auf dunklem Grund |
| `#Theme_System` | hell oder dunkel, wie in Windows für Apps eingestellt |

Mit `AUI::ThemeSet(AUI::#Theme_System)` sind die Views so hell oder dunkel, wie es in Windows für Apps
eingestellt ist, und folgen auch einem Wechsel im laufenden Betrieb. Jede View meldet ihn mit `#Event_Theme`,
`EventData()` ist dann die View. Das Fenster daneben gehört dem Programm. Eine kleine Prozedur passt es an:

```purebasic
Procedure Anpassen()
  SetWindowColor(0, AUI::ThemeBackground())
  AUI::ThemeTitleBar(WindowID(0))
  SetGadgetColor(#Liste, #PB_Gadget_BackColor, AUI::ThemeGetColor(AUI::#Palette_Field))
  SetGadgetColor(#Liste, #PB_Gadget_FrontColor, AUI::ThemeGetColor(AUI::#Palette_Text))
EndProcedure

AUI::ThemeSet(AUI::#Theme_System)
Anpassen()
; … und in der Ereignisschleife:
If event = AUI::#Event And EventType() = AUI::#Event_Theme
  Anpassen()
EndIf
```

Ohne `ThemeTitleBar` bleibt die Titelleiste, wie sie ist. Nicht jedes Gadget von PureBasic lässt sich färben:
Buttons und Bildlaufleisten zeichnet Windows immer hell.

### Eigene Farben

| Konstante | Bedeutung |
|---|---|
| `#Palette_Background` | Hintergrund der Views |
| `#Palette_Surface` | Flächen, zum Beispiel von Buttons |
| `#Palette_Field` | Textfelder, Listen, Menüs und Tooltips |
| `#Palette_Text` | Schrift |
| `#Palette_Border` | Rahmen |
| `#Palette_Accent` | Haken, Fortschritt, Auswahl und Fokus |
| `#Palette_AccentText` | Schrift auf der Akzentfarbe, nur für ThemeGetColor() |
| `#Palette_DisabledText` | gesperrte Schrift, nur für ThemeGetColor() |
| `#Palette_Default` | Wert für ThemeSetColor(): die Farbe von AsmUI |
| `#Palette_System` | Wert für ThemeSetColor(): die Akzentfarbe von Windows |

Sechs Farben genügen für eine eigene Palette, alle anderen leitet AsmUI daraus ab. Jedes Design hat seine
eigenen. Wer nur die Akzentfarbe ändern will, setzt nur diese:

```purebasic
AUI::ThemeSetColor(AUI::#Theme_System, AUI::#Palette_Accent, RGB(16, 124, 16))          ; in beiden Designs grün
AUI::ThemeSetColor(AUI::#Theme_System, AUI::#Palette_Accent, AUI::#Palette_System)        ; oder wie in Windows
AUI::ThemeSetColor(AUI::#Theme_Dark, AUI::#Palette_Background, RGB(24, 26, 38))         ; dunkelblauer Grund
If AUI::ThemeContrast(AUI::#Theme_Dark) < 4.5
  Debug "Mit diesen Farben ist nicht jede Schrift gut zu lesen."
EndIf
```

Die Schrift auf der Akzentfarbe wählt AsmUI selbst, Schwarz oder Weiß, sie ist deshalb immer lesbar. Die
Akzentfarbe von Windows wird dafür bei Bedarf etwas dunkler oder heller. Eine eigene Akzentfarbe bleibt, wie sie
ist. Ob sie sich genug vom Hintergrund abhebt, prüft `ThemeContrast` nicht, es betrachtet nur Schrift.

### Hoher Kontrast

Schaltet der Benutzer in Windows den hohen Kontrast ein, zeigen alle Views sofort nur noch dessen Farben,
gleich welches Design und welche eigenen Farben gewählt sind. Dafür ist nichts zu tun. Jede View meldet den
Wechsel mit `#Event_Theme`, die Prozedur von oben passt dann auch das Fenster an.

Bilder behalten ihre festen Farben. Einfarbige Icons zeichnet man deshalb am besten mit `currentColor`, dann gehen
sie mit der Schrift mit. Farben des Designs gehen immer mit, siehe „Farben des Designs in SVG“.

Vom gezeichneten Hintergrund einer Oberfläche aus SVG bleibt nur, was Farben des Designs oder `currentColor` hat.
Alles mit festen Farben fällt weg, sonst wäre die Schrift darauf vielleicht nicht zu lesen. Durchscheinendes wird ganz
deckend, unter 50 % Deckkraft entfällt es, und von einem Verlauf gilt nur die erste Farbe. Schrift auf einer Fläche
braucht deshalb die passende Farbe, auf `theme-accent` also `theme-accent-text`. Was mit festen Farben sichtbar bleiben
muss, gehört in ein `image-…`.

### ThemeSet

`Ergebnis.l = AUI::ThemeSet(theme.l)`

Schaltet alle Views auf ein anderes Design um. Nach Init gilt das helle. Fenster und Gadgets von
PureBasic ändern sich nicht mit, dafür gibt es ThemeBackground, ThemeGetColor und ThemeTitleBar. Mit
#Theme_System folgen die Views Windows auch später, jede meldet das mit #Event_Theme. Bei hohem Kontrast
ist das Design erst wieder zu sehen, wenn der Benutzer ihn ausschaltet.

**Eingabe:** theme = AUI::#Theme_Light, #Theme_Dark oder #Theme_System, andere Werte zählen wie #Theme_Dark

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ThemeSet(AUI::#Theme_System)                ; hell oder dunkel wie in Windows
```

### ThemeGet

`Ergebnis.l = AUI::ThemeGet()`

**Ausgabe:** der Wert von ThemeSet, bei Fehler 0. Ob es gerade hell oder dunkel ist, sagt ThemeIsDark

```purebasic
AUI::ControlSetValue(eintrag, Bool(AUI::ThemeGet() = AUI::#Theme_Dark))   ; Häkchen im Menü
```

### ThemeIsDark

`Ergebnis.l = AUI::ThemeIsDark()`

Haben die Views gerade einen dunklen Hintergrund? Das berücksichtigt auch #Theme_System, eigene Farben und
hohen Kontrast, zum Beispiel für die Wahl passender Bilder.

**Ausgabe:** 1 oder 0, bei Fehler 0

```purebasic
If AUI::ThemeIsDark()
  bild = AUISvg::Load("logo-hell.svg")
Else
  bild = AUISvg::Load("logo.svg")
EndIf
AUI::ControlSetPicture(logo, bild)
AUI::ObjectFree(bild)
```

### ThemeBackground

`Ergebnis.l = AUI::ThemeBackground()`

Hintergrundfarbe der Views, passend für SetWindowColor() und SetGadgetColor(). Sie ändert sich mit
ThemeSet und mit #Event_Theme.

**Ausgabe:** Farbe wie von RGB(), bei Fehler 0

```purebasic
SetWindowColor(0, AUI::ThemeBackground())        ; das Fenster sieht aus wie die View
```

### ThemeGetColor

`Ergebnis.l = AUI::ThemeGetColor(index.l)`

Eine Farbe, mit der die Views gerade zeichnen, passend für SetGadgetColor(): So sehen auch Gadgets von
PureBasic zum Design passend aus. Sie ändert sich mit ThemeSet, ThemeSetColor und #Event_Theme.

**Eingabe:** index = AUI::#Palette_Background bis #Palette_DisabledText

**Ausgabe:** Farbe wie von RGB(), bei Fehler 0

```purebasic
SetGadgetColor(2, #PB_Gadget_BackColor, AUI::ThemeGetColor(AUI::#Palette_Field))
SetGadgetColor(2, #PB_Gadget_FrontColor, AUI::ThemeGetColor(AUI::#Palette_Text))
```

### ThemeSetColor

`Ergebnis.l = AUI::ThemeSetColor(theme.l, index.l, color.l)`

Setzt eine Farbe des hellen oder dunklen Designs. Daraus leitet AsmUI alle ab, die davon abhängen, etwa
die unter der Maus und die Schrift auf der Akzentfarbe. Bei hohem Kontrast gelten weiter die von Windows.

**Eingabe:** theme = AUI::#Theme_Light oder #Theme_Dark, mit #Theme_System beide; index = AUI::#Palette_Background
bis #Palette_Accent; color = Farbe von RGB(), nicht von RGBA(), oder #Palette_Default, für #Palette_Accent auch
#Palette_System. Andere Werte für theme zählen wie #Theme_Dark

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ThemeSetColor(AUI::#Theme_System, AUI::#Palette_Accent, RGB(16, 124, 16))   ; in beiden Designs grün
```

### ThemeContrast

`Ergebnis.f = AUI::ThemeContrast(theme.l)`

Der kleinste Kontrast zwischen Schrift und Grund, der in einem Design vorkommt, von 1 (unsichtbar) bis 21
(Schwarz auf Weiß). Gut lesbar ist Schrift ab 4,5. Damit lassen sich eigene Farben prüfen; die Farben von
AsmUI liegen darüber. Gesperrte Schrift zählt nicht mit.

**Eingabe:** theme = AUI::#Theme_Light oder #Theme_Dark, mit #Theme_System der kleinere Wert von beiden. Andere Werte
zählen wie #Theme_Dark

**Ausgabe:** Kontrast nach WCAG 2, bei Fehler 0

```purebasic
AUI::ThemeSetColor(AUI::#Theme_Light, AUI::#Palette_Text, RGB(90, 90, 90))
If AUI::ThemeContrast(AUI::#Theme_Light) < 4.5
  Debug "Diese Schrift ist schlecht zu lesen."
EndIf
```

### ThemeTitleBar

`Ergebnis.l = AUI::ThemeTitleBar(window.i)`

Macht die Titelleiste eines Fensters hell oder dunkel, passend zu den Views. Das gilt bis zum nächsten
Aufruf, also nach ThemeSet und bei #Event_Theme wieder aufrufen. Von selbst ändert AsmUI kein Fenster. Geht
ab Windows 10 Version 2004.

**Eingabe:** window = WindowID()

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ThemeSet(AUI::#Theme_Dark)
AUI::ThemeTitleBar(WindowID(0))
```

### ThemeHighContrast

`Ergebnis.l = AUI::ThemeHighContrast()`

Hat der Benutzer in Windows hohen Kontrast eingeschaltet? Dann zeigen alle Views nur noch dessen
Farben. Eigene Gadgets und Bilder sollte das Programm anpassen, wenn #Event_Theme kommt.

**Ausgabe:** 1 oder 0, bei Fehler 0

```purebasic
; in der Ereignisschleife
If event = AUI::#Event And EventType() = AUI::#Event_Theme
  If AUI::ThemeHighContrast() : Debug "Jetzt gelten nur die Farben von Windows." : EndIf
EndIf
```

## Drag-and-drop

**Annehmen.** `DropEnable` macht ein Control oder die ganze View zum Ziel, für Text, für Dateien aus dem Explorer oder für beides. Während der
Benutzer etwas darüber zieht, bekommt das Ziel einen Rahmen, in Listen, Tabellen und Texten zeigt ein Strich die Stelle, und am Rand scrollt es
von selbst. Beim Loslassen kommt `#Event_Drop`:

```purebasic
AUI::DropEnable(liste, AUI::#Drop_Files)
AUI::DropEnable(notiz, AUI::#Drop_Text)

; in der Ereignisschleife
If event = AUI::#Event And EventType() = AUI::#Event_Drop
  Select EventData()
    Case liste
      dateien$ = AUI::DropText()                                     ; volle Pfade, getrennt durch Chr(10)
      For i = CountString(dateien$, #LF$) + 1 To 1 Step -1
        AUI::ListInsert(liste, AUI::DropIndex(), StringField(dateien$, i, #LF$))
      Next
    Case notiz
      AUI::TextFieldSelect(notiz, AUI::DropIndex(), 0)
      AUI::TextFieldReplace(notiz, AUI::DropText())
  EndSelect
EndIf
```

AsmUI fügt nichts selbst ein, darüber entscheidet das Programm. Was die Drop-Funktionen liefern, gilt bis zum nächsten Ablegen oder `DragStart`.

**Ziehen lassen.** Nach `DragEnable` meldet eine Liste, eine Tabelle, ein Bild oder ein Label `#Event_Drag`, sobald der Benutzer daran zieht.
Mit `DragStart` gibt das Programm die Daten heraus, auch an andere Programme. Ein eigenes Control ruft `DragStart` selbst auf, wenn die
Maustaste unten ist und sich die Maus bewegt.

```purebasic
AUI::DragEnable(liste, #True)

; in der Ereignisschleife
If event = AUI::#Event And EventType() = AUI::#Event_Drag
  zeile = AUI::ControlGetValue(liste)
  ergebnis = AUI::DragStart(liste, AUI::#Drop_Text, AUI::ListGetText(liste, zeile), AUI::#Drag_Copy | AUI::#Drag_Move)
  If ergebnis = AUI::#Drag_Move And AUI::DropSource() = 0
    AUI::ListRemove(liste, zeile)                                    ; ein anderes Programm hat ihn übernommen
  EndIf
EndIf
```

Landen die Daten im eigenen Programm, sagt `DropSource`, woher sie kamen. Dann erledigt am besten `#Event_Drop` beides, einfügen und
entfernen: Es kommt erst nach der Rückkehr von `DragStart`, und nur dort steht fest, wohin die Zeile soll. `#Drop_Private` nimmt man für
Daten, mit denen andere Programme nichts anfangen können, zum Beispiel eine Nummer.

Mit Strg kopiert der Benutzer, mit Umschalt verschiebt er, Escape bricht ab. Mit der Tastatur geht Drag-and-drop in Windows nicht; dafür
gehört dieselbe Aufgabe auch in ein Menü oder auf Tasten.

OLE steckt in Windows hinter alldem. Im Hauptthread hat PureBasic es schon eingeschaltet. Läuft AsmUI in einem anderen Thread, ruft dieser
vor `DropEnable` einmal `OleInitialize_(0)` auf, sonst ist der Fehlercode `#ErrorCode_System`.

| Konstante | Bedeutung |
|---|---|
| `#Drop_Text` | Text |
| `#Drop_Files` | Dateien und Ordner |
| `#Drop_Private` | Daten nur für das eigene Programm, andere nehmen sie nicht an |

| Konstante | Bedeutung |
|---|---|
| `#Drag_None` | nichts, der Benutzer hat abgebrochen |
| `#Drag_Copy` | kopieren |
| `#Drag_Move` | verschieben |

### DropEnable

`Ergebnis.l = AUI::DropEnable(target.i, formats.l)`

Macht ein Control oder eine ganze View zum Ziel für Drag-and-drop. Legt der Benutzer dort etwas ab, kommt
AUI::#Event_Drop, EventData() ist das Ziel. Was es war und wohin es soll, sagen DropText, DropFormat, DropAction,
DropSource, DropIndex, DropX und DropY. Liegen mehrere Ziele übereinander, zählt das oberste, das die Daten nimmt.
Gesperrte Controls und Textfelder, die nur lesbar sind, nehmen nichts an. Zeilen, Spalten, SVG-Oberflächen und Menüs
können kein Ziel sein.

**Eingabe:** target = Control oder View, formats = Summe aus AUI::#Drop_..., 0 = kein Ziel mehr

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::DropEnable(liste, AUI::#Drop_Files | AUI::#Drop_Text)

; in der Ereignisschleife
If event = AUI::#Event And EventType() = AUI::#Event_Drop And EventData() = liste
  AUI::ListInsert(liste, AUI::DropIndex(), StringField(AUI::DropText(), 1, #LF$))
EndIf
```

### DropFormat

`Ergebnis.l = AUI::DropFormat()`

Art der zuletzt abgelegten Daten.

**Ausgabe:** AUI::#Drop_..., 0 = noch nichts abgelegt oder Fehler

```purebasic
If AUI::DropFormat() = AUI::#Drop_Files
  Debug "Dateien: " + AUI::DropText()
EndIf
```

### DropAction

`Ergebnis.l = AUI::DropAction()`

Was der Benutzer beim letzten Ablegen wollte. Mit Strg kopiert er, mit Umschalt verschiebt er. Ohne Taste wird
verschoben, was aus dem eigenen Programm kommt, und kopiert, was von außen kommt. Dateien aus anderen Programmen
werden immer kopiert.

**Ausgabe:** AUI::#Drag_Copy oder AUI::#Drag_Move, 0 = noch nichts abgelegt oder Fehler

```purebasic
If AUI::DropAction() = AUI::#Drag_Move
  AUI::ListRemove(liste, zeile)                  ; verschoben: am alten Platz entfernen
EndIf
```

### DropSource

`Ergebnis.i = AUI::DropSource()`

Woher das zuletzt Abgelegte kam.

**Ausgabe:** Control oder View aus DragStart, 0 = aus einem anderen Programm, noch nichts abgelegt oder Fehler

```purebasic
If AUI::DropSource() = liste
  Debug "Der Benutzer ordnet die Liste um."
EndIf
```

### DropIndex

`Ergebnis.l = AUI::DropIndex()`

Stelle, an die das zuletzt Abgelegte gehört. In Liste und Tabelle ist es die Nummer der Zeile, vor der es stehen
soll, am Ende die Zahl der Zeilen. In Textfeld und Editor ist es die Stelle im Text wie bei TextFieldSelect.

**Ausgabe:** Stelle ab 0, bei allen anderen Zielen -1; auch -1, wenn noch nichts abgelegt wurde oder bei Fehler

```purebasic
AUI::TextFieldSelect(notiz, AUI::DropIndex(), 0)
AUI::TextFieldReplace(notiz, AUI::DropText())    ; Text dort einfügen, wo er abgelegt wurde
```

### DropX

`Ergebnis.l = AUI::DropX()`

Waagerechte Stelle des letzten Ablegens. In View, Scrollbereich, Gruppenrahmen und Seite ist es die Stelle, an der
dort ein neues Control anzulegen wäre, sonst zählt sie ab der linken Kante des Controls.

**Ausgabe:** logische Einheiten, 0 = noch nichts abgelegt oder Fehler

```purebasic
AUI::LabelCreate(view, AUI::DropX(), AUI::DropY(), 200, 30, AUI::DropText(), 0)
```

### DropY

`Ergebnis.l = AUI::DropY()`

Senkrechte Stelle des letzten Ablegens, siehe DropX.

**Ausgabe:** logische Einheiten, 0 = noch nichts abgelegt oder Fehler

```purebasic
AUI::ButtonCreate(view, AUI::DropX(), AUI::DropY(), 100, 30, "Hier")
```

### DragEnable

`Ergebnis.l = AUI::DragEnable(control.i, on.l)`

Lässt den Benutzer aus einer Liste, einer Tabelle, einem Bild oder einem Label etwas herausziehen (on <> 0). Sobald
er beginnt, kommt AUI::#Event_Drag, EventData() ist das Control. Das Programm antwortet mit DragStart. In Liste und
Tabelle wählt Ziehen dann keine Zeilen mehr aus. Ein eigenes Control braucht diese Funktion nicht, es kennt die Maus
selbst.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::DragEnable(liste, #True)

; in der Ereignisschleife
If event = AUI::#Event And EventType() = AUI::#Event_Drag
  AUI::DragStart(EventData(), AUI::#Drop_Text, AUI::ControlGetText(EventData()), AUI::#Drag_Copy)
EndIf
```

### DragStart

`Ergebnis.l = AUI::DragStart(source.i, format.l, text.s, actions.l)`

Beginnt Drag-and-drop und kehrt erst zurück, wenn der Benutzer loslässt oder abbricht, zum Beispiel mit Escape.
Der richtige Moment dafür ist AUI::#Event_Drag. Ist die Maustaste schon wieder oben, geschieht nichts. Hat ein Ziel
im eigenen Programm die Daten bekommen, ist DropSource() danach gleich source, und AUI::#Event_Drop kommt erst noch.
Bis zur Rückkehr geht kein zweites DragStart und kein Shutdown. Wird source freigegeben, bricht das Ziehen ab.

**Eingabe:** source = Control oder View, format = AUI::#Drop_..., andere Werte zählen wie #Drop_Text, text = Text, bei
#Drop_Files die vollen Pfade, getrennt durch Chr(10), actions = AUI::#Drag_Copy, #Drag_Move oder die Summe, was der
Benutzer damit tun darf, andere Werte zählen wie die Summe

**Ausgabe:** AUI::#Drag_Copy, #Drag_Move oder #Drag_None, auch bei Fehler; ob es einer war, sagt LastError

```purebasic
Select AUI::DragStart(bild, AUI::#Drop_Files, datei$, AUI::#Drag_Copy | AUI::#Drag_Move)
  Case AUI::#Drag_Copy : Debug "kopiert"
  Case AUI::#Drag_Move : Debug "verschoben"
  Case AUI::#Drag_None : Debug "abgebrochen"
EndSelect
```

### DropText

`Text.s = AUI::DropText()`

Liefert den zuletzt abgelegten Text, bei Dateien ihre vollen Pfade, getrennt durch `Chr(10)`. Wurde noch nichts abgelegt und bei einem Fehler ist
er leer.

```purebasic
dateien$ = AUI::DropText()
For i = 1 To CountString(dateien$, #LF$) + 1
  Debug StringField(dateien$, i, #LF$)           ; Pfad einer Datei
Next
```

## Weiche Übergänge

```purebasic
AUI::AnimationEnable(#True)
```

Danach blenden Buttons, Kästchen, Schalter, Optionsfelder, Regler, ComboBoxen und Reiter ihre Farben über, statt zu springen, und
Schalter und Fortschrittsbalken gleiten zum neuen Wert. Das dauert 150 Millisekunden und gilt für alle Views. Für das Programm ändert sich
sonst nichts: `ControlGetValue` kennt den neuen Wert sofort, und Ereignisse kommen wie immer.

Hat der Benutzer in Windows Animationen abgeschaltet oder hohen Kontrast eingeschaltet, springt alles weiter wie ohne. Gezeichnet wird nur,
solange sich etwas bewegt; danach braucht AsmUI wieder keine Rechenzeit. Eigene Controls blenden nicht von selbst über. Animieren sie selbst,
sagt `AnimationIsActive`, ob der Benutzer das möchte.

### AnimationEnable

`Ergebnis.l = AUI::AnimationEnable(on.l)`

Schaltet weiche Übergänge ein (on <> 0) oder aus, für alle Views. Nach Init sind sie aus. Dann blenden Buttons,
Kästchen, Schalter, Optionsfelder, Regler, ComboBoxen und Reiter ihre Farben über, Schalter und
Fortschrittsbalken gleiten zum neuen Wert. Was die Funktionen liefern, ändert sich nicht: ControlGetValue()
kennt den neuen Wert sofort. Hat der Benutzer Animationen in Windows abgeschaltet oder hohen Kontrast
eingeschaltet, gibt es keine.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::AnimationEnable(#True)                      ; einmal nach AUI::Init()
```

### AnimationIsActive

`Ergebnis.l = AUI::AnimationIsActive()`

Gibt es gerade weiche Übergänge? Dafür müssen sie mit AnimationEnable eingeschaltet und in Windows erlaubt sein.
Damit richten sich eigene Animationen des Programms danach.

**Ausgabe:** 1 oder 0, bei Fehler 0

```purebasic
If AUI::AnimationIsActive()
  AddWindowTimer(0, 1, 20)                       ; der Benutzer möchte Bewegung sehen
Else
  Debug "Gleich das fertige Bild zeigen."
EndIf
```

## Eigene Controls

Fehlt ein Control, zeichnet das Programm es selbst. AsmUI kümmert sich um den Rest: Es liegt in Layout und
Scrollbereich wie jedes andere, wird bei jeder Skalierung scharf gezeichnet, nimmt den Fokus an, kennt alle
Funktionen für Controls von `ControlResize` bis `ControlSetTooltip`, und Screenreader lesen und bedienen es.

Alles, was mit dem Control geschieht, erfährt eine Prozedur. Diese hier macht daraus eine Bewertung mit fünf
Punkten:

```purebasic
Procedure.l Bewertung(Control.i, *Info, Event.l, Value.l, X.f, Y.f)
  Protected i, farbe
  Select Event
    Case AUI::#Custom_Paint
      For i = 1 To 5
        farbe = AUI::ThemeGetColor(AUI::#Palette_Border)
        If i <= AUI::ControlGetValue(Control) : farbe = AUI::ThemeGetColor(AUI::#Palette_Accent) : EndIf
        AUI::PaintCircle(i * 24 - 12, Y / 2, 9, farbe, 0)
      Next
      AUI::PaintFocus()
    Case AUI::#Custom_MouseDown
      AUI::CustomChange(Control, X / 24 + 0.5)
      ProcedureReturn 1
  EndSelect
EndProcedure

sterne = AUI::CustomCreate(view, 20, 20, 120, 30, "Bewertung", AUI::#Role_Slider, @Bewertung(), 0)
AUI::ControlSetRange(sterne, 0, 5)
```

Mehr ist nicht nötig: Die Pfeiltasten, der Fokus und die Meldung `#Event_Change` kommen von der Rolle. Ein größeres
Beispiel ist `examples\Deutsch\EigeneControls.pb`.

| Konstante | Bedeutung |
|---|---|
| `#Role_General` | nimmt Fokus und Eingaben an, bedient wird es nur von der Prozedur |
| `#Role_Button` | Maus, Leertaste und Eingabetaste melden #Event_Click |
| `#Role_Switch` | Maus und Leertaste wechseln den Wert zwischen 0 und 1 |
| `#Role_Slider` | Wert mit Bereich, Tasten und Mausrad wirken wie beim Slider |
| `#Role_Progress` | Wert mit Bereich, nur Anzeige ohne Fokus und Maus |
| `#Role_Image` | nur Anzeige ohne Fokus und Maus |
| `#Role_Text` | nur Anzeige ohne Fokus und Maus, für Screenreader Text statt Bild |
| `#Role_List` | Liste mit Zeilen, der Wert ist die gewählte Zeile, -1 = keine |

Die Prozedur bekommt das Handle, den eigenen Wert `Info`, die Nachricht und dazu, was unter der Nachricht steht.
`X` und `Y` sind bei der Maus ihre Stelle im Control. Sie zählen wie alle Maße in Einheiten, die mit der Skalierung
und dem Zoom der View wachsen.

| Konstante | Bedeutung |
|---|---|
| `#Custom_Paint` | zeichnen, X und Y sind Breite und Höhe |
| `#Custom_MouseDown` | linke Maustaste gedrückt |
| `#Custom_MouseMove` | Maus bewegt, Value = 1, solange die Taste unten ist, sonst 0 |
| `#Custom_MouseUp` | losgelassen, Value = 1, wenn die Maus noch über dem Control steht |
| `#Custom_MouseCancel` | kommt statt #Custom_MouseUp, wenn etwas dazwischenkam |
| `#Custom_MouseWheel` | Value = Drehung, 120 je Raste, positiv nach oben |
| `#Custom_KeyDown` | Value = Taste, zum Beispiel #VK_LEFT |
| `#Custom_KeyUp` | ebenso, auch wenn die Taste schon woanders gedrückt wurde |
| `#Custom_Char` | Value = getipptes Zeichen |
| `#Custom_Free` | das Control ist freigegeben, jetzt darf auch *Info weg |
| `#Custom_RightDown` | rechte Maustaste gedrückt; nur bei 1 folgt #Custom_RightUp |
| `#Custom_RightUp` | losgelassen, Value wie bei #Custom_MouseUp; bei 0 folgt #Custom_Menu |
| `#Custom_Menu` | Kontextmenü gewünscht: Value = 0 mit der Maus, 1 mit der Tastatur |
| `#Custom_Row` | nur #Role_List: Was steht in Zeile Value? Die Antwort gibt CustomRow() |
| `#Custom_RowShow` | nur #Role_List: Zeile Value soll in den sichtbaren Teil rollen |
| `#Custom_DoubleClick` | Doppelklick mit links, kommt nach dem zweiten #Custom_MouseDown |

- **Rechte Maustaste:** Um ein Kontextmenü zu öffnen, genügt `#Custom_Menu`, diese Nachricht kommt auch mit der
  Menütaste und Umschalt+F10. Wer mit der rechten Taste etwas ziehen will, gibt bei `#Custom_RightDown` 1 zurück: Dann
  gehört die Maus dem Control, bis `#Custom_RightUp` oder `#Custom_MouseCancel` kommt. `Value` von `#Custom_MouseMove`
  bleibt dabei 0. Benutzt die Prozedur nichts davon, bekommt das Fenster des Programms wie überall `#WM_CONTEXTMENU`.
- **Rückgabewert:** 1 heißt „erledigt“. Bei 0 macht das Control, was zu seiner Rolle gehört. Benutzt auch die
  Rolle Mausrad oder Taste nicht, scrollt der Bereich, in dem das Control liegt. Mit `#Role_Slider` ändert das Mausrad
  den Wert, solange das Control den Fokus hat.
- **Doppelklick:** Der zweite schnelle Klick an derselben Stelle meldet erst `#Custom_MouseDown` und gleich danach
  `#Custom_DoubleClick`, dann `#Custom_MouseUp`. Zeit und Abstand richten sich nach Windows, der dritte Klick beginnt von vorn. Der
  Rückgabewert ist hier gleich. Soll der Doppelklick auslösen wie die Eingabetaste, genügt `CustomClick`.
- **Umschalt und Strg:** `GetKeyState_(#VK_SHIFT) & $8000` sagt, ob die Taste bei der Eingabe unten ist.
- **Tooltip je Stelle:** `ControlSetTooltip` in `#Custom_MouseMove` aufrufen, wenn die Maus die Stelle wechselt, mit leerem
  Text, wo es keinen geben soll. Nicht bei jeder Bewegung: Auch derselbe Text schließt den Tooltip, der gerade zu sehen ist.
  Rollen, die nur anzeigen (`#Role_Progress`, `#Role_Image`, `#Role_Text`), bekommen keine Maus.
  `examples\Deutsch\EigeneControls.pb` zeigt es an der Farbwahl.
- **Eigene Daten:** Mit `AllocateStructure()` bekommt jedes Control seine eigenen, `Info` ist der Zeiger darauf.
  Freigeben mit `FreeStructure(*Info)` bei `#Custom_Free`: Diese Nachricht kommt genau einmal, auch wenn der
  Benutzer nur das Fenster schließt. Das Handle gilt dann nicht mehr.
- **Freigaben:** Die Prozedur darf jedes Control freigeben, auch ihr eigenes, und sogar das Fenster schließen. Nur
  `Shutdown()` geht dort nicht, der Fehlercode ist dann `#ErrorCode_Busy`.
- **Dialoge:** `MessageRequester()` und die Dateiauswahl gehen auch in der Prozedur, eine Schleife mit
  `WaitWindowEvent()` nicht: Das erlaubt PureBasic in keinem Rückruf. Ein eigenes Dialogfenster öffnet das Programm
  deshalb in seiner Hauptschleife, wenn das Ereignis des Controls dort ankommt.

```purebasic
Case AUI::#Custom_Menu
  If Value : AUI::MenuShow(menu, Control) : Else : AUI::MenuShow(menu, 0) : EndIf ; mit der Maus an der Maus
  ProcedureReturn 1
```

### CustomCreate

`Ergebnis.i = AUI::CustomCreate(view.i, x.l, y.l, width.l, height.l, text.s, role.l, callback.i, info.i)`

Eigenes Control. Alles, was mit ihm geschieht, erfährt eine Prozedur des Programms:
Procedure.l MeinControl(Control.i, *Info, Event.l, Value.l, X.f, Y.f)
Event ist eine der Konstanten AUI::#Custom_..., X und Y zählen in denselben Einheiten wie alle Maße, ab der linken
oberen Ecke des Controls. Liefert die Prozedur bei einer Eingabe 1, ist diese erledigt; bei 0 macht das Control
damit, was zu seiner Rolle gehört, und Mausrad und Tasten bewegen sonst den Scrollbereich. Gezeichnet wird nur bei
#Custom_Paint, aufgerufen wird es von selbst, sobald sich Größe, Zustand, Wert, Text oder Design ändern.
Die Prozedur darf alles aufrufen, auch ObjectFree() für ihr eigenes Control, nur nicht Shutdown().

**Eingabe:** text = Name für Screenreader, zeichnen muss ihn das Control selbst; role = AUI::#Role_..., andere Werte
zählen wie #Role_General. Der Wert geht mit #Role_Slider und #Role_Progress von 0 bis 100, das
ändert ControlSetRange(); callback = @MeinControl(); info = beliebiger Wert oder Zeiger, bei #Custom_Free wird er
nicht mehr gebraucht. Scheitert CustomCreate, kommt kein #Custom_Free

**Ausgabe:** Handle, bei Fehler 0

```purebasic
sterne = AUI::CustomCreate(view, 20, 20, 120, 30, "Bewertung", AUI::#Role_Slider, @Bewertung(), 0)
AUI::ControlSetRange(sterne, 0, 5)
```

### CustomInfo

`Ergebnis.i = AUI::CustomInfo(control.i)`

Der Wert, den CustomCreate als info bekam. So finden eigene Funktionen zu einem Control seine Daten.

**Ausgabe:** info, bei Fehler 0

```purebasic
*daten.Messung = AUI::CustomInfo(anzeige)        ; der Zeiger aus CustomCreate
*daten\Einheit = "°C"
AUI::CustomRedraw(anzeige)
```

### CustomRedraw

`Ergebnis.l = AUI::CustomRedraw(control.i)`

Lässt ein eigenes Control neu zeichnen, zum Beispiel, weil sich seine Daten geändert haben. Mehrere Aufrufe
hintereinander kosten nichts, gezeichnet wird einmal danach. Während es selbst zeichnet, bleibt der Aufruf
ohne Wirkung.

**Ausgabe:** 1, bei Fehler 0

```purebasic
temperatur.f = 21.5                              ; neue Daten, von denen AsmUI nichts weiß
AUI::CustomRedraw(anzeige)
```

### CustomState

`Ergebnis.l = AUI::CustomState(control.i)`

Zustand eines eigenen Controls: AUI::#State_..., mit | verknüpft. Ändert er sich, zeichnet es von selbst neu.

**Ausgabe:** Zustand, bei Fehler 0; ob es ein Fehler war, sagt LastError

```purebasic
; in #Custom_Paint
farbe = AUI::ThemeGetColor(AUI::#Palette_Border)
If AUI::CustomState(Control) & AUI::#State_Hover : farbe = AUI::ThemeGetColor(AUI::#Palette_Accent) : EndIf
```

### CustomWidth

`Ergebnis.l = AUI::CustomWidth(control.i)`

Breite eines eigenen Controls, auch wenn ein Layout sie bestimmt.

**Ausgabe:** Breite, bei Fehler 0

```purebasic
; in #Custom_MouseDown: in welcher von fünf gleich breiten Spalten liegt die Maus?
spalte = X * 5 / AUI::CustomWidth(Control)
```

### CustomHeight

`Ergebnis.l = AUI::CustomHeight(control.i)`

Höhe eines eigenen Controls, sonst wie CustomWidth.

**Ausgabe:** Höhe, bei Fehler 0

```purebasic
; in #Custom_MouseDown: obere oder untere Hälfte?
oben = Bool(Y < AUI::CustomHeight(Control) / 2)
```

### CustomClick

`Ergebnis.l = AUI::CustomClick(control.i)`

Meldet #Event_Click, als hätte der Benutzer das Control betätigt. Mit #Role_Switch wechselt dabei der Wert wie
bei einem echten Klick, gemeldet wird dann #Event_Change.

**Ausgabe:** 1, bei Fehler 0

```purebasic
; mit #Role_General in #Custom_KeyDown: Die Eingabetaste wirkt wie ein Klick
If Value = #VK_RETURN
  AUI::CustomClick(Control)
  ProcedureReturn 1
EndIf
```

### CustomChange

`Ergebnis.l = AUI::CustomChange(control.i, value.l)`

Der Benutzer hat den Wert geändert: begrenzt ihn auf den Bereich, setzt ihn und meldet #Event_Change, wenn er
wirklich anders ist. Das geht mit #Role_Switch, #Role_Slider, #Role_Progress und #Role_List. Ohne Ereignis setzt ihn
ControlSetValue().

**Ausgabe:** 1, bei Fehler 0

```purebasic
; in #Custom_MouseDown: X von links nach rechts ergibt 0 bis 100
AUI::CustomChange(Control, X * 100 / AUI::CustomWidth(Control))
```

### CustomSetCursor

`Ergebnis.l = AUI::CustomSetCursor(control.i, cursor.l)`

Gibt einem eigenen Control einen anderen Mauszeiger. Er gilt, solange die Maus darüber steht oder etwas damit zieht,
und ändert sich sofort. In #Custom_MouseMove aufgerufen, kann jede Stelle des Controls ihren eigenen haben.

**Eingabe:** cursor = AUI::#Cursor_..., andere Werte zählen wie #Cursor_Arrow

**Ausgabe:** 1, bei Fehler 0

```purebasic
; in #Custom_MouseMove: am rechten Rand lässt sich ziehen
If X > AUI::CustomWidth(Control) - 5
  AUI::CustomSetCursor(Control, AUI::#Cursor_SizeX)
Else
  AUI::CustomSetCursor(Control, AUI::#Cursor_Arrow)
EndIf
```

### CustomSetCursorHandle

`Ergebnis.l = AUI::CustomSetCursorHandle(control.i, cursor.i)`

Wie CustomSetCursor, aber mit einem Mauszeiger von Windows, zum Beispiel aus LoadCursor_(), LoadCursorFromFile_() oder
CreateCursor_(). Er gehört weiter dem Programm und muss so lange bestehen, wie das Control ihn benutzt. CustomSetCursor
ersetzt ihn wieder. Ist er ungültig oder schon zerstört, erscheint der Pfeil.

**Eingabe:** cursor = Handle von Windows (HCURSOR), 0 = Pfeil

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::CustomSetCursorHandle(Control, LoadCursor_(0, #IDC_UPARROW))   ; ein Zeiger, den #Cursor_... nicht nennt
```

### CustomSetRowCount

`Ergebnis.l = AUI::CustomSetRowCount(control.i, count.l)`

Sagt, wie viele Zeilen ein eigenes Control mit #Role_List hat, am Anfang 0. Was darin steht, behält das Programm: AsmUI
fragt mit #Custom_Row nach einer Zeile, wenn ein Screenreader sie wissen will. Haben sich nur Texte oder Reihenfolge
geändert, erfährt ein Screenreader davon durch einen Aufruf mit derselben Zahl. Gibt es die gewählte Zeile nicht mehr,
ist danach keine gewählt. Ein Ereignis kommt dafür nicht.

**Eingabe:** count = Zahl der Zeilen, höchstens 4194304, negative zählen wie 0

**Ausgabe:** 1, bei Fehler 0

```purebasic
anzahl + 1
lied(anzahl - 1) = "Steht jetzt ganz unten"
AUI::CustomSetRowCount(playlist, anzahl)
AUI::CustomRedraw(playlist)
```

### CustomRow

`Ergebnis.l = AUI::CustomRow(text.s, x.f, y.f, width.f, height.f)`

Beantwortet #Custom_Row, geht also nur in der Prozedur eines eigenen Controls, während sie diese Nachricht bekommt. Die
Lage zählt wie bei PaintBox. Sie muss auch bei Zeilen stimmen, die gerade nicht zu sehen sind, und liegt dann über oder
unter dem Control: Daran erkennt ein Screenreader, welche Zeile unter der Maus steht. Dafür müssen die Zeilen der Reihe
nach untereinander liegen, verschieden hoch dürfen sie sein.

**Eingabe:** text = was ein Screenreader zu dieser Zeile vorliest; x bis height = ihre Lage ab der linken oberen Ecke des
Controls. Beim zweiten Aufruf gilt die neue Antwort

**Ausgabe:** 1, bei Fehler 0

```purebasic
; in #Custom_Row: Zeilen, die je 40 Einheiten hoch sind
AUI::CustomRow(lied(Value), 0, Value * 40 - rollen, AUI::CustomWidth(Control), 40)
```

| Konstante | Bedeutung |
|---|---|
| `#State_Hover` | die Maus steht darüber |
| `#State_Pressed` | gedrückt, mit der Maus oder der Leertaste |
| `#State_Focused` | hat den Tastaturfokus |
| `#State_Disabled` | gesperrt |

| Konstante | Bedeutung |
|---|---|
| `#Cursor_Arrow` | Pfeil, so ist es am Anfang |
| `#Cursor_Hand` | Hand wie über einem Link |
| `#Cursor_Text` | Strich wie in einem Textfeld |
| `#Cursor_Cross` | Fadenkreuz |
| `#Cursor_SizeX` | Doppelpfeil waagerecht |
| `#Cursor_SizeY` | Doppelpfeil senkrecht |
| `#Cursor_Move` | Pfeile in alle vier Richtungen |
| `#Cursor_Forbidden` | hier geht es nicht |
| `#Cursor_Wait` | bitte warten |
| `#Cursor_Help` | Pfeil mit Fragezeichen |

### Listen und Texte

Für eine Liste, die es so noch nicht gibt, ist `#Role_List` da: eine Wiedergabeliste mit Bildern oder Zeilen in
verschiedener Höhe. Das Programm zeichnet die Zeilen, rollt sie und behält ihre Daten. AsmUI kennt nur ihre Zahl aus
`CustomSetRowCount` und die gewählte Zeile, das ist der Wert des Controls. Will ein Screenreader wissen, was in einer Zeile
steht, fragt AsmUI die Prozedur mit `#Custom_Row`:

```purebasic
Global Dim lied.s(99999), anzahl, rollen.f         ; rollen = so weit ist nach unten gerollt

Procedure.l Playlist(Control.i, *Info, Event.l, Value.l, X.f, Y.f)
  Protected zeile, farbe
  Select Event
    Case AUI::#Custom_Paint
      For zeile = Int(rollen / 40) To anzahl - 1
        If zeile * 40 >= rollen + Y : Break : EndIf
        farbe = AUI::ThemeGetColor(AUI::#Palette_Text)
        If zeile = AUI::ControlGetValue(Control) : farbe = AUI::ThemeGetColor(AUI::#Palette_Accent) : EndIf
        AUI::PaintText(12, zeile * 40 - rollen, X - 24, 40, lied(zeile), farbe, 0, 0)
      Next
      AUI::PaintFocus()
    Case AUI::#Custom_Row                          ; Was steht in Zeile Value, und wo liegt sie?
      AUI::CustomRow(lied(Value), 0, Value * 40 - rollen, AUI::CustomWidth(Control), 40)
    Case AUI::#Custom_RowShow                      ; Zeile Value soll zu sehen sein
      If Value * 40 < rollen : rollen = Value * 40 : EndIf
      If Value * 40 + 40 > rollen + AUI::CustomHeight(Control) : rollen = Value * 40 + 40 - AUI::CustomHeight(Control) : EndIf
      AUI::CustomRedraw(Control)
    Case AUI::#Custom_MouseDown
      zeile = Int((rollen + Y) / 40)
      If zeile < anzahl : AUI::CustomChange(Control, zeile) : EndIf
      ProcedureReturn 1
  EndSelect
EndProcedure

playlist = AUI::CustomCreate(view, 20, 20, 300, 200, "Playlist", AUI::#Role_List, @Playlist(), 0)
AUI::CustomSetRowCount(playlist, anzahl)
```

- **Tasten:** Pfeil auf und ab, Pos1 und Ende wählen eine Zeile und melden `#Event_Change`, die Eingabetaste meldet
  `#Event_Click`. Danach kommt jedes Mal `#Custom_RowShow`. Bild auf und ab macht die Prozedur bei `#Custom_KeyDown` selbst, denn
  nur sie weiß, wie viele Zeilen zu sehen sind.
- **Screenreader** lesen, wählen, lösen aus und rollen jede Zeile. Gefragt wird nur nach Zeilen, für die sich einer interessiert:
  Auch 100.000 Zeilen kosten nichts, und ohne Screenreader kommt `#Custom_Row` nie.
- **Antworten:** Bei `#Custom_Row` nur antworten und nichts ändern. Ohne Aufruf von `CustomRow` hat die Zeile keinen Namen und
  keine Lage.
- **Geänderte Daten:** Nach jeder Änderung an den Zeilen `CustomSetRowCount` aufrufen, auch wenn ihre Zahl gleich bleibt. Sind
  sie auch anders zu zeichnen, gehört `CustomRedraw` dazu.

Ein größeres Beispiel ist `examples\Deutsch\EigeneListe.pb`, ein Adressbuch mit Fotos, eigenen Schriften, Suchfeld und Zoom.

`#Role_Text` ist für Text, den das Programm selbst zeichnet, zum Beispiel eine große Uhr oder eine Laufschrift. Ein Screenreader
liest den Text des Controls vor. `ControlSetText` hält ihn aktuell, und mit `ControlSetAccessibleLive` sagt der Screenreader jede
Änderung von selbst an. Ohne Text gilt das Control als Schmuck und wird übergangen.

### Zeichnen

Die folgenden Funktionen gehen nur, während die Prozedur `#Custom_Paint` bekommt, sonst ist der Fehlercode
`#ErrorCode_NotPainting`. Jedes Mal beginnt sie auf leerer Fläche, durch die der Hintergrund der View scheint. Was sie
zeichnet, merkt sich AsmUI: Beim Scrollen oder wenn ein anderes Fenster zur Seite geht, wird sie nicht noch einmal
aufgerufen. Ändern sich Daten, von denen AsmUI nichts weiß, hilft `CustomRedraw`. Beim Zeichnen selbst sollte das Control
weder Text noch Wert ändern, denn danach zeichnet es wieder.

Farben kommen am besten aus `ThemeGetColor`, dann passt das Control zu hellem und dunklem Design und zu hohem
Kontrast. `RGBA(r, g, b, 128)` zeichnet halb durchsichtig. Eine Deckkraft von 0 zählt wie `RGB()`, also deckend.

Rechtecke und gerade Linien liegen auf ganzen Pixeln, alles andere wird geglättet.

```purebasic
; ein Tortenstück von oben bis zum ersten Viertel, mit Rand
AUI::PathMove(50, 50)
AUI::PathArc(50, 50, 40, 0, 90)
AUI::PathClose()
AUI::PathFill(RGB(0, 103, 192))
AUI::PathStroke(RGB(255, 255, 255), 2)
```

### PaintBox

`Ergebnis.l = AUI::PaintBox(x.f, y.f, width.f, height.f, color.l, radius.f, line.f)`

Zeichnet ein Rechteck. Alle Paint- und Path-Funktionen gehen nur in der Prozedur eines eigenen Controls, während
diese #Custom_Paint bekommt, siehe CustomCreate. Was über das Control hinausragt, ist nicht zu sehen.

**Eingabe:** x bis height wie bei Controls, ab der linken oberen Ecke des eigenen; color = Farbe von RGB(), mit RGBA()
auch halb durchsichtig, nur Deckkraft 0 zählt als deckend; radius = runde Ecken oder 0; line = Dicke eines Rahmens
nach innen, 0 = gefüllt

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::PaintBox(0, 0, X, Y, AUI::ThemeGetColor(AUI::#Palette_Surface), 6, 0)   ; Fläche mit runden Ecken
AUI::PaintBox(0, 0, X, Y, AUI::ThemeGetColor(AUI::#Palette_Border), 6, 1)    ; Rahmen darum
```

### PaintCircle

`Ergebnis.l = AUI::PaintCircle(x.f, y.f, radius.f, color.l, line.f)`

Zeichnet einen Kreis.

**Eingabe:** x, y = Mitte, color wie bei PaintBox, line = Dicke eines Rahmens nach innen, 0 = gefüllt

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::PaintCircle(X / 2, Y / 2, 10, RGB(196, 43, 28), 0)                      ; roter Punkt in der Mitte
AUI::PaintCircle(X / 2, Y / 2, 14, RGB(196, 43, 28), 2)                      ; Ring darum
```

### PaintLine

`Ergebnis.l = AUI::PaintLine(x1.f, y1.f, x2.f, y2.f, color.l, width.f)`

Zeichnet eine gerade Linie. Waagerechte und senkrechte liegen auf ganzen Pixeln, sind also immer scharf.

**Eingabe:** x1, y1, x2, y2 = Anfang und Ende, color wie bei PaintBox, width = Dicke

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::PaintLine(0, Y - 1, X, Y - 1, AUI::ThemeGetColor(AUI::#Palette_Border), 1)
```

### PaintSetFont

`Ergebnis.l = AUI::PaintSetFont(font.i)`

Ab jetzt zeichnen PaintText und PaintTextWidth in dieser Schrift, bis zum nächsten Aufruf oder bis #Custom_Paint endet.
Beim nächsten Mal beginnt es wieder mit der Schrift der Controls. #Text_Bold geht vor der Stärke der Schrift.

**Eingabe:** font = Handle von FontCreate, 0 = wieder die Schrift der Controls

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::PaintSetFont(schrift)                       ; zum Beispiel aus FontCreate("Georgia", 700, 0, AUI::#Font_Italic)
AUI::PaintText(0, 0, X, 30, "Titel", AUI::ThemeGetColor(AUI::#Palette_Text), 0, 22)
AUI::PaintSetFont(0)                             ; ab hier wieder wie bei den Controls
AUI::PaintText(0, 32, X, 20, "Name des Künstlers", AUI::ThemeGetColor(AUI::#Palette_Text), 0, 0)
```

### PaintText

`Ergebnis.l = AUI::PaintText(x.f, y.f, width.f, height.f, text.s, color.l, flags.l, size.f)`

Zeichnet Text in der Schrift der Controls oder der von PaintSetFont. Ist er zu lang für seinen Kasten, endet er mit "…".

**Eingabe:** x bis height = Kasten, color wie bei PaintBox, flags = AUI::#Text_..., size = Schriftgröße in
denselben Einheiten wie die Maße, 0 = wie bei den Controls (12)

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::PaintText(0, 0, X, Y, Str(AUI::ControlGetValue(Control)) + " %", AUI::ThemeGetColor(AUI::#Palette_Text), AUI::#Text_Center | AUI::#Text_Bold, 0)
```

### PaintTextWidth

`Ergebnis.f = AUI::PaintTextWidth(text.s, flags.l, size.f)`

Breite eines einzeiligen Texts, so wie PaintText ihn zeichnet.

**Eingabe:** size und flags wie bei PaintText, von flags zählt nur AUI::#Text_Bold

**Ausgabe:** Breite, bei Fehler 0

```purebasic
; ein Schild, so breit wie sein Text
breite.f = AUI::PaintTextWidth("Neu", AUI::#Text_Bold, 10) + 12
AUI::PaintBox(0, 0, breite, 18, AUI::ThemeGetColor(AUI::#Palette_Accent), 9, 0)
AUI::PaintText(0, 0, breite, 18, "Neu", AUI::ThemeGetColor(AUI::#Palette_AccentText), AUI::#Text_Center | AUI::#Text_Bold, 10)
```

### PaintPicture

`Ergebnis.l = AUI::PaintPicture(x.f, y.f, width.f, height.f, picture.i, color.l, alpha.l)`

Zeichnet ein Bild so groß, wie es in den Kasten passt, mittig und ohne es zu verzerren.

**Eingabe:** picture = Handle von PictureLoad(), PictureFromImage(), AUISvg::Load() oder AUISvg::Parse(), es
darf danach freigegeben werden; color = Farbe für Formen mit currentColor; alpha = Deckkraft von 0 bis 255

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::PaintPicture(4, 4, 24, 24, bild, AUI::ThemeGetColor(AUI::#Palette_Text), 255)
```

### PaintFocus

`Ergebnis.l = AUI::PaintFocus()`

Zeichnet den Fokusrahmen um das ganze Control, wenn es den Fokus hat und zuletzt die Tastatur benutzt wurde. So
machen es alle Controls, am besten steht der Aufruf am Ende.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::PaintFocus()                                ; als Letztes
```

### PaintClip

`Ergebnis.l = AUI::PaintClip(x.f, y.f, width.f, height.f)`

Ab jetzt ist nur noch zu sehen, was in diesem Rechteck liegt. Der nächste Aufruf ersetzt es, mit der Größe
des Controls gilt wieder die ganze Fläche.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::PaintClip(0, 0, X / 2, Y)                   ; nur die linke Hälfte füllen
AUI::PaintCircle(X / 2, Y / 2, Y / 2, RGB(0, 103, 192), 0)
AUI::PaintClip(0, 0, X, Y)                       ; wieder alles
```

| Konstante | Bedeutung |
|---|---|
| `#Text_Left` | linksbündig |
| `#Text_Right` | rechtsbündig |
| `#Text_Center` | zentriert |
| `#Text_Top` | oben, sonst senkrecht mittig |
| `#Text_Bottom` | unten |
| `#Text_Wrap` | mehrzeilig |
| `#Text_Bold` | fett |

### PathMove

`Ergebnis.l = AUI::PathMove(x.f, y.f)`

Beginnt eine Linie oder Fläche an einer Stelle. Ein Pfad darf aus mehreren solchen Teilen bestehen. Gezeichnet
wird er erst mit PathFill und PathStroke; was danach kommt, beginnt einen neuen.

**Ausgabe:** 1, bei Fehler 0

```purebasic
; ein Pfeil nach unten
AUI::PathMove(4, 6)
AUI::PathLine(8, 10)
AUI::PathLine(12, 6)
AUI::PathStroke(AUI::ThemeGetColor(AUI::#Palette_Text), 1.5)
```

### PathLine

`Ergebnis.l = AUI::PathLine(x.f, y.f)`

Gerade Linie von der letzten Stelle bis hierher. Ganz am Anfang wirkt es wie PathMove.

**Ausgabe:** 1, bei Fehler 0

```purebasic
; ein Dreieck
AUI::PathMove(10, 0)
AUI::PathLine(20, 18)
AUI::PathLine(0, 18)
AUI::PathFill(RGB(255, 185, 0))
```

### PathCurve

`Ergebnis.l = AUI::PathCurve(x1.f, y1.f, x2.f, y2.f, x.f, y.f)`

Bézierkurve von der letzten Stelle bis x, y.

**Eingabe:** x1, y1 und x2, y2 = Kontrollpunkte am Anfang und am Ende

**Ausgabe:** 1, bei Fehler 0

```purebasic
; eine Welle über die ganze Breite
AUI::PathMove(0, Y / 2)
AUI::PathCurve(X / 3, 0, X * 2 / 3, Y, X, Y / 2)
AUI::PathStroke(AUI::ThemeGetColor(AUI::#Palette_Accent), 2)
```

### PathArc

`Ergebnis.l = AUI::PathArc(x.f, y.f, radius.f, start.f, sweep.f)`

Kreisbogen. Hat der Teil schon einen Anfang, führt eine gerade Linie zum Bogen: Mit PathMove in die Mitte, PathArc
und PathClose entsteht ein Tortenstück.

**Eingabe:** x, y = Mitte; start = Winkel in Grad, 0 ist oben, 90 rechts; sweep = Länge in Grad, negativ gegen den
Uhrzeigersinn, höchstens ein ganzer Kreis

**Ausgabe:** 1, bei Fehler 0

```purebasic
; ein Tortenstück von oben bis zum ersten Viertel
AUI::PathMove(50, 50)
AUI::PathArc(50, 50, 40, 0, 90)
AUI::PathClose()
AUI::PathFill(RGB(0, 103, 192))
```

### PathClose

`Ergebnis.l = AUI::PathClose()`

Schließt den Teil mit einer geraden Linie zu seinem Anfang.

**Ausgabe:** 1, bei Fehler 0

```purebasic
; ein Rechteck aus vier Linien, die letzte zieht PathClose
AUI::PathMove(2, 2) : AUI::PathLine(30, 2) : AUI::PathLine(30, 20) : AUI::PathLine(2, 20)
AUI::PathClose()
AUI::PathStroke(RGB(0, 0, 0), 1)
```

### PathFill

`Ergebnis.l = AUI::PathFill(color.l)`

Füllt den Pfad. Offene Teile zählen dabei als geschlossen.

**Eingabe:** color wie bei PaintBox, nach PathGradient der Anfang des Verlaufs

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::PathArc(20, 20, 16, 0, 360)
AUI::PathArc(20, 20, 8, 0, -360)                 ; andersherum: Es bleibt ein Loch
AUI::PathFill(RGBA(0, 103, 192, 128))            ; halb durchsichtig
```

### PathStroke

`Ergebnis.l = AUI::PathStroke(color.l, width.f)`

Zeichnet den Pfad als Linie mit runden Ecken und Enden. Striche von PathDash enden gerade.

**Eingabe:** color wie bei PaintBox, nach PathGradient der Anfang des Verlaufs; width = Dicke

**Ausgabe:** 1, bei Fehler 0

```purebasic
; ein Bogen wie an einem Tacho, je nach Wert
AUI::PathArc(40, 40, 32, -120, 240 * AUI::ControlGetValue(Control) / 100)
AUI::PathStroke(AUI::ThemeGetColor(AUI::#Palette_Accent), 5)
```

**Farbverläufe und Striche** gehören zum Pfad wie seine Linien und stehen vor `PathFill` oder `PathStroke`. Ein Verlauf gilt für den
nächsten dieser beiden Aufrufe, ein Muster aus Strichen für das nächste `PathStroke`. Danach ist er verbraucht.

```purebasic
; eine Fläche, die nach unten verschwindet, mit gestricheltem Rand
AUI::PathMove(10, 60) : AUI::PathLine(40, 20) : AUI::PathLine(90, 60) : AUI::PathClose()
AUI::PathGradient(0, 20, 0, 60, RGBA(0, 103, 192, 1))
AUI::PathFill(RGB(0, 103, 192))
AUI::PathDash(6, 3, 0)
AUI::PathStroke(RGB(0, 62, 115), 2)
```

Weil eine Deckkraft von 0 wie `RGB()` zählt, endet ein Verlauf ins Durchsichtige mit einer Deckkraft von 1. Zu sehen ist sie nicht.

### PathGradient

`Ergebnis.l = AUI::PathGradient(x1.f, y1.f, x2.f, y2.f, color2.l)`

Gibt dem nächsten PathFill oder PathStroke einen Farbverlauf entlang einer Strecke. Er beginnt mit der Farbe, die dort
steht, und endet mit color2. Davor und dahinter geht es mit diesen beiden Farben weiter.

**Eingabe:** x1, y1, x2, y2 = Anfang und Ende der Strecke; color2 wie color bei PaintBox

**Ausgabe:** 1, bei Fehler 0

```purebasic
; oben hell, unten dunkel, über die ganze Fläche
AUI::PathMove(0, 0) : AUI::PathLine(X, 0) : AUI::PathLine(X, Y) : AUI::PathLine(0, Y)
AUI::PathGradient(0, 0, 0, Y, RGB(0, 62, 115))
AUI::PathFill(RGB(76, 194, 255))
```

### PathGradientRadial

`Ergebnis.l = AUI::PathGradientRadial(x.f, y.f, radius.f, color2.l)`

Wie PathGradient, aber von einer Mitte aus in alle Richtungen, zum Beispiel für ein Glanzlicht.

**Eingabe:** x, y = Mitte, dort gilt die Farbe aus PathFill oder PathStroke; radius = Abstand, ab dem color2 gilt

**Ausgabe:** 1, bei Fehler 0

```purebasic
; eine Kugel mit einem Glanzlicht links oben
AUI::PathArc(40, 40, 30, 0, 360)
AUI::PathGradientRadial(30, 28, 44, RGB(0, 62, 115))
AUI::PathFill(RGB(200, 235, 255))
```

### PathGradientColor

`Ergebnis.l = AUI::PathGradientColor(position.f, color.l)`

Eine weitere Farbe mitten im Verlauf, beliebig viele in beliebiger Reihenfolge. Zwei an derselben Stelle ergeben eine
scharfe Kante.

**Eingabe:** position = Stelle von 0 (Anfang) bis 1 (Ende), color wie bei PaintBox

**Ausgabe:** 1, bei Fehler 0

```purebasic
; ein Balken von Grün über Gelb nach Rot
AUI::PathMove(0, Y / 2) : AUI::PathLine(X, Y / 2)
AUI::PathGradient(0, 0, X, 0, RGB(196, 43, 28))
AUI::PathGradientColor(0.6, RGB(255, 200, 0))
AUI::PathStroke(RGB(16, 124, 16), 10)
```

### PathDash

`Ergebnis.l = AUI::PathDash(dash.f, gap.f, offset.f)`

Zeichnet das nächste PathStroke gestrichelt. Mehrere Aufrufe hintereinander ergeben zusammen ein Muster, zum Beispiel
Strich und Punkt. In jedem Teil des Pfads beginnt es von vorn.

**Eingabe:** dash = Länge der Striche, gap = der Lücken danach; mit dash 0 entstehen runde Punkte, so breit wie die Linie, dann
enden alle Striche rund; offset = so weit ist das Muster am Anfang schon, sonst 0. Wer ihn laufend ändert, lässt die
Striche wandern. Bei mehreren Aufrufen zählt die Summe

**Ausgabe:** 1, bei Fehler 0

```purebasic
; Strich und Punkt im Wechsel
AUI::PathMove(0, Y / 2) : AUI::PathLine(X, Y / 2)
AUI::PathDash(12, 4, 0)
AUI::PathDash(2, 4, 0)
AUI::PathStroke(AUI::ThemeGetColor(AUI::#Palette_Text), 2)
```

## Diagramme

Linien, Balken und Kreise aus Zahlenreihen, auf Wunsch mit Zeitachse und Zoom. Sie stecken in `AsmUI_Chart.pbi`. Wer Diagramme braucht, bindet diese Datei
statt `AsmUI.pbi` ein; mit `AsmUI_Svg.pbi` zusammen geht es auch.

```purebasic
XIncludeFile "AsmUI\AsmUI_Chart.pbi"

umsatz = AUIChart::Create(view, 20, 20, 400, 240, "Umsatz", AUIChart::#Type_Bar)
AUIChart::SeriesAdd(umsatz, "2025")                 ; Reihe 0
AUIChart::SeriesAdd(umsatz, "2026")                 ; Reihe 1
AUIChart::ValueAdd(umsatz, 0, 12.5)
AUIChart::ValueAdd(umsatz, 0, 14)
AUIChart::ValueAdd(umsatz, 1, 13)
AUIChart::ValueAdd(umsatz, 1, NaN())                ; noch kein Wert
AUIChart::LabelSet(umsatz, 0, "Januar")
AUIChart::LabelSet(umsatz, 1, "Februar")
AUIChart::FormatSet(umsatz, 1, "T€")
```

| Konstante | Bedeutung |
|---|---|
| `AUIChart::#Type_Line` | Linien |
| `AUIChart::#Type_Bar` | senkrechte Balken, mehrere Reihen stehen nebeneinander |
| `AUIChart::#Type_Pie` | Kreis aus einer Reihe |
| `AUIChart::#Type_BarStacked` | senkrechte Balken, die Reihen stehen übereinander (seit 1.1) |
| `AUIChart::#Type_BarHorizontal` | waagerechte Balken, die erste Stelle ist oben; gut für lange Beschriftungen (seit 1.1) |
| `AUIChart::#Type_BarHorizontalStacked` | waagerechte Balken, die Reihen liegen hintereinander (seit 1.1) |
| `AUIChart::#Color_Auto` | Farbe von AsmUI, passend zu hellem und dunklem Design und zu hohem Kontrast |

- **Ein Control wie jedes andere:** Layout, Scrollbereich, `ControlResize`, `ControlEnable`, Tooltip und `ObjectFree`
  funktionieren. `ControlSetText` ändert den Titel. Bereich und Namen für Screenreader setzt das Diagramm selbst, deshalb
  liefern `ControlSetRange` und `ControlSetAccessibleName` hier `#ErrorCode_WrongType`.
- **Werte lesen:** Unter der Maus erscheint ein Kasten mit den Werten dieser Stelle. Hat das Diagramm den Fokus, wandert er
  mit Pfeiltasten, Bild auf und ab, Pos1 und Ende. Screenreader lesen dabei denselben Text vor, den `ValueText` liefert.
- **Ereignis:** Geht der Benutzer mit Klick oder Taste an eine andere Stelle, kommt `AUI::#Event_Change`.
  `AUI::ControlGetValue` nennt sie, 0 ist die erste. `AUI::ControlSetValue` setzt sie.
- **Leere Werte** sind `NaN()`. Eine Linie hat dort eine Lücke, ein Balken fehlt. Unendlich und Zahlen über 1e300 zählen auch als
  leer. Im Kreis haben leere und negative Werte kein Stück, vorgelesen werden sie trotzdem.
- **Viele Werte:** Eine Reihe fasst 4.194.304. Liegen mehrere auf einer Einheit, zeigt das Bild deren kleinsten und größten Wert,
  Spitzen gehen also nicht verloren. Für viele Werte auf einmal ist `SeriesSetValues` am schnellsten.
- **Gestapelt:** Positive Werte wachsen von der Null aus in die eine Richtung, negative in die andere. Das Ende eines Stapels ist
  also die Summe seiner positiven oder seiner negativen Werte.
- **Viele Reihen:** Ab der neunten wiederholen sich die Farben, bei hohem Kontrast ab der fünften. Der Kasten zeigt höchstens acht,
  `ValueText` nennt alle.
- Zahlen erscheinen mit den Trennzeichen, die in Windows eingestellt sind. Eigene Texte wie „leer“ sind deutsch oder englisch wie das
  Kontextmenü des Textfelds.

**Zeitachse (seit 1.1).** Kommen Messwerte nicht in gleichen Abständen, bekommt jede Stelle mit `TimeSet` oder `TimeSetValues` ihre Zeit.
Das geht bei Linien und Balken. Sobald eine Stelle eine Zeit hat, liegt jede dort, wo sie zeitlich hingehört, und unter der Fläche
stehen runde Uhrzeiten, Tage, Monate oder Jahre, je nachdem, was zu sehen ist. Bei waagerechten Balken läuft die Zeit von oben nach
unten, und die Zeiten stehen links (seit 1.2).

```purebasic
messung = AUIChart::Create(view, 20, 20, 400, 240, "Temperatur", AUIChart::#Type_Line)
AUIChart::SeriesAdd(messung, "Keller")
stelle = AUIChart::ValueAdd(messung, 0, 17.5) - 1
AUIChart::TimeSet(messung, stelle, Date())
AUIChart::ZoomEnable(messung, #True)
```

- **Zeiten** sind Sekunden wie von `Date()`, Bruchteile gehen auch. AsmUI zeigt sie so an, wie sie sind, ohne Zeitzone und Sommerzeit.
- **Pausen** in der Messung überbrückt die Linie. Soll dort eine Lücke sein, gehört ein leerer Wert mit einer Zeit dazwischen.
- **Reihenfolge:** Tasten und Screenreader gehen die Stellen nach ihrer Nummer durch. Springt die Zeit zurück, etwa am Ende der Sommerzeit,
  geht die Linie ebenfalls zurück.
- **Ohne Zeit** ist eine Stelle im Bild nicht zu sehen, mit Tasten und Screenreader aber zu lesen.
- **Beschriftung:** Ohne `LabelSet` nennen Kasten und `ValueText` Datum und Uhrzeit, so genau, wie die Zeiten es sind. Mit `LabelSet`
  steht dort der eigene Text, an der Achse stehen trotzdem Zeiten.
- **Balken** sind höchstens so breit wie der kleinste Abstand zweier Zeiten.

**Zoom (seit 1.1).** Ein Diagramm kann einen Ausschnitt zeigen. Ein kleiner Balken am Rand zeigt dann, welcher Teil zu sehen
ist. Das Programm bestimmt ihn mit `ZoomSet`, der Benutzer nur, wenn `ZoomEnable` es erlaubt:

| Eingabe | Wirkung |
|---|---|
| Mausrad | vergrößert und verkleinert an der Maus; ist schon alles zu sehen, scrollt es rückwärts den Bereich um das Diagramm |
| Umschalt+Mausrad, Ziehen mit der Maus | verschiebt den Ausschnitt |
| Plus und Minus | vergrößern und verkleinern um die Stelle, auf der der Benutzer steht |
| 0 | zeigt wieder alles |

Alle Werte bleiben erreichbar: Geht der Benutzer mit Tasten oder ein Screenreader zu einer Stelle außerhalb, rückt der Ausschnitt nach.
Die Achse der Werte ändert sich beim Zoomen nicht. Reicht der Ausschnitt bis zum Ende und kommen neue Werte dazu, bleibt er am Ende.

**Kreis (seit 1.2).** Mit `ZoomEnable` vergrößert der Benutzer auch einen Kreis, mit denselben Eingaben und bis auf das Fünfzigfache. So
sind auch schmale Stücke zu treffen. Ziehen verschiebt den Kreis in jede Richtung, ein kleiner Kreis in der Ecke zeigt, welcher Teil zu
sehen ist, und die Legende bleibt stehen. Eine erste und letzte Stelle hat dieser Ausschnitt nicht, deshalb gelten `ZoomSet`, `ZoomFrom`
und `ZoomTill` hier nicht. `Clear` und `ZoomEnable(chart, #False)` zeigen wieder den ganzen Kreis.

**Ereignis (seit 1.2).** Ändert der Benutzer mit Maus oder Tastatur, was zu sehen ist, kommt `AUI::#Event_Zoom`. Das gilt auch, wenn der
Ausschnitt nachrückt, weil er mit den Pfeiltasten über den Rand geht; davor kommt dann `#Event_Change`. `ZoomSet`, neue Werte und
`ControlSetValue` melden nichts. Zwei Diagramme zeigen damit immer denselben Ausschnitt:

```purebasic
If event = AUI::#Event And EventType() = AUI::#Event_Zoom And EventData() = messung
  AUIChart::ZoomSet(zweite, AUIChart::ZoomFrom(messung), AUIChart::ZoomTill(messung))
EndIf
```

### AUIChart::Create

`Ergebnis.i = AUIChart::Create(parent, x.l, y.l, width.l, height.l, title$, type.l)`

Legt ein leeres Diagramm an. In sehr niedrigen Diagrammen fallen erst die Legende, dann die Beschriftung und der Titel weg.

**Eingabe:** parent = View oder Behälter darin; title$ = Überschrift und Name für Screenreader; type = `#Type_…`, andere
Werte zählen wie `#Type_Line`

**Ausgabe:** Handle, bei Fehler 0

```purebasic
umsatz = AUIChart::Create(view, 20, 20, 400, 240, "Umsatz", AUIChart::#Type_Bar)
AUIChart::SeriesAdd(umsatz, "2026")
AUIChart::ValueAdd(umsatz, 0, 12.5)
AUIChart::ValueAdd(umsatz, 0, 14)
```

### AUIChart::SeriesAdd

`Ergebnis.l = AUIChart::SeriesAdd(chart, name$, color.l = #Color_Auto)`

Fügt eine leere Reihe hinzu. Die erste hat die Nummer 0. Ein Kreis hat nur eine, eine zweite ergibt
`#ErrorCode_WrongType`.

**Eingabe:** name$ = Name in Legende und Kasten; color = Farbe von `RGB()`

**Ausgabe:** Zahl der Reihen danach, bei Fehler 0

```purebasic
AUIChart::SeriesAdd(umsatz, "Nord")                                ; Reihe 0, Farbe von AsmUI
AUIChart::SeriesAdd(umsatz, "Süd", RGB(16, 124, 16))               ; Reihe 1, grün
```

### AUIChart::SeriesSetValues

`Ergebnis.l = AUIChart::SeriesSetValues(chart, series.l, Array values.d(1))`

Ersetzt alle Werte einer Reihe durch die eines Arrays, vom Index 0 bis zu seinem Ende.

**Ausgabe:** 1, bei Fehler 0

```purebasic
Dim werte.d(999)
For i = 0 To 999 : werte(i) = Sin(i / 50) : Next
AUIChart::SeriesSetValues(messung, 0, werte())
```

### AUIChart::SeriesSetColor

`Ergebnis.l = AUIChart::SeriesSetColor(chart, series.l, color.l)`

Ändert die Farbe einer Reihe, beim Kreis die eines Stücks: `series` ist dann dessen Nummer. Bei hohem Kontrast gelten nur
die Farben von Windows.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUIChart::SeriesSetColor(umsatz, 0, RGB(196, 43, 28))
```

### AUIChart::ValueAdd

`Ergebnis.l = AUIChart::ValueAdd(chart, series.l, value.d)`

Hängt einen Wert an eine Reihe an.

**Ausgabe:** Zahl der Werte in dieser Reihe danach, bei Fehler 0

```purebasic
AUIChart::ValueAdd(messung, 0, 21.5)             ; hängt an Reihe 0 einen Wert an
AUIChart::ValueAdd(messung, 0, NaN())            ; hier fehlt einer
```

### AUIChart::ValueSet

`Ergebnis.l = AUIChart::ValueSet(chart, series.l, index.l, value.d)`

Ändert einen Wert. Liegt die Stelle hinter dem Ende der Reihe, wird sie länger, dazwischen entstehen leere Werte.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUIChart::ValueSet(umsatz, 0, 1, 15.2)           ; der zweite Wert der ersten Reihe
```

### AUIChart::ValueGet

`Ergebnis.d = AUIChart::ValueGet(chart, series.l, index.l)`

**Ausgabe:** Wert, `NaN()`, wenn er leer ist oder bei einem Fehler. Ob es ein Fehler war, sagt `AUI::LastError()`

```purebasic
wert.d = AUIChart::ValueGet(umsatz, 0, 1)
If IsNaN(wert) = 0
  Debug "Zweiter Wert: " + StrD(wert, 1)
EndIf
```

### AUIChart::ValueCount

`Ergebnis.l = AUIChart::ValueCount(chart)`

**Ausgabe:** Zahl der Stellen, das ist die Länge der längsten Reihe, bei Fehler 0

```purebasic
AUI::ControlSetValue(umsatz, AUIChart::ValueCount(umsatz) - 1)     ; der Kasten zeigt die letzte Stelle
```

### AUIChart::ValueText

`Text.s = AUIChart::ValueText(chart, index.l)`

Alle Werte einer Stelle als Text, zum Beispiel `Januar: 2025 12,5 T€; 2026 13,0 T€`.

**Ausgabe:** Text, bei Fehler leer

```purebasic
; in der Ereignisschleife: Der Benutzer ist an eine andere Stelle gegangen
AUI::ControlSetText(status, AUIChart::ValueText(umsatz, AUI::ControlGetValue(umsatz)))
```

### AUIChart::LabelSet

`Ergebnis.l = AUIChart::LabelSet(chart, index.l, text$)`

Beschriftet eine Stelle, beim Kreis ein Stück. Ohne Text gilt die Nummer, gezählt ab 1. Gezeichnet werden unter der Achse nur so
viele, wie nebeneinander passen.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUIChart::LabelSet(umsatz, 0, "Januar")
AUIChart::LabelSet(umsatz, 1, "Februar")
```

### AUIChart::RangeSet

`Ergebnis.l = AUIChart::RangeSet(chart, minimum.d, maximum.d)`

Legt fest, was die Achse der Werte zeigt. Werte außerhalb werden abgeschnitten. Ist `maximum` nicht größer als `minimum`, passt
sich die Achse wieder von selbst an.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUIChart::RangeSet(auslastung, 0, 100)           ; die Achse geht immer von 0 bis 100
```

### AUIChart::FormatSet

`Ergebnis.l = AUIChart::FormatSet(chart, decimals.l, unit$)`

Bestimmt, wie Werte erscheinen.

**Eingabe:** decimals = Stellen nach dem Komma bis 12, -1 = so viele wie nötig, höchstens sechs geltende Ziffern; unit$ = Einheit oder leer.
Die Striche an der Achse haben immer so viele Stellen, wie sie brauchen

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUIChart::FormatSet(umsatz, 1, "T€")             ; zum Beispiel 12,5 T€
```

### AUIChart::Clear

`Ergebnis.l = AUIChart::Clear(chart)`

Entfernt alle Reihen, Beschriftungen, Farben und Zeiten, danach ist wieder alles zu sehen. Titel, Bereich, Format und `ZoomEnable` bleiben.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUIChart::Clear(umsatz)                          ; leer, für neue Reihen
```

### AUIChart::TimeSet

`Ergebnis.l = AUIChart::TimeSet(chart, index.l, time.d)`

Gibt einer Stelle ihre Zeit, auch schon, bevor sie Werte hat. Ein Kreis ergibt `#ErrorCode_WrongType`, bis 1.1 auch
waagerechte Balken. Seit 1.1.

**Eingabe:** time = Sekunden wie von `Date()`, von 1601 bis 9999; `NaN()` und alles außerhalb nehmen der Stelle ihre Zeit wieder. Hat
keine mehr eine, liegen alle wieder in gleichen Abständen

**Ausgabe:** 1, bei Fehler 0

```purebasic
stelle = AUIChart::ValueAdd(messung, 0, 21.5) - 1
AUIChart::TimeSet(messung, stelle, Date())       ; gemessen gerade eben
```

### AUIChart::TimeSetValues

`Ergebnis.l = AUIChart::TimeSetValues(chart, Array times.d(1))`

Ersetzt alle Zeiten durch die eines Arrays, vom Index 0 bis zu seinem Ende. Seit 1.1.

**Ausgabe:** 1, bei Fehler 0

```purebasic
Dim zeiten.d(6)
For i = 0 To 6 : zeiten(i) = Date(2026, 12, 1 + i, 8, 0, 0) : Next
AUIChart::TimeSetValues(messung, zeiten())       ; jeden Tag um 8 Uhr
```

### AUIChart::TimeGet

`Ergebnis.d = AUIChart::TimeGet(chart, index.l)`

Seit 1.1.

**Ausgabe:** Zeit einer Stelle, `NaN()`, wenn sie keine hat oder bei einem Fehler. Ob es ein Fehler war, sagt `AUI::LastError()`

```purebasic
zeit.d = AUIChart::TimeGet(messung, AUI::ControlGetValue(messung))
If IsNaN(zeit) = 0
  Debug FormatDate("%dd.%mm.%yyyy %hh:%ii", zeit)
EndIf
```

### AUIChart::ZoomEnable

`Ergebnis.l = AUIChart::ZoomEnable(chart, on.l)`

Erlaubt dem Benutzer, mit Maus und Tastatur zu zoomen. Am Anfang ist es aus, denn über dem Diagramm scrollt das Mausrad dann nicht mehr
den Bereich darum. Ausschalten lässt den Ausschnitt stehen, nur ein Kreis ist danach wieder ganz zu sehen. Seit 1.1, im Kreis seit 1.2.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUIChart::ZoomEnable(messung, #True)             ; Mausrad, Ziehen, Plus, Minus und 0
```

### AUIChart::ZoomSet

`Ergebnis.l = AUIChart::ZoomSet(chart, from.d, till.d)`

Zeigt nur einen Teil des Diagramms. Es muss dafür schon Werte haben, sonst ist der Fehlercode `#ErrorCode_InvalidIndex`. Ein Kreis ergibt
`#ErrorCode_WrongType`. Seit 1.1.

**Eingabe:** from, till = erste und letzte Stelle, 0 ist die erste; mit Zeitachse stattdessen Zeiten. Was darüber hinausreicht, wird
verschoben oder gekürzt, kleiner als eine Stelle oder eine Hundertstelsekunde wird der Ausschnitt nicht. Ist `till` kleiner als `from`,
ist wieder alles zu sehen

**Ausgabe:** 1, bei Fehler 0

```purebasic
letzte = AUIChart::ValueCount(messung) - 1
AUIChart::ZoomSet(messung, letzte - 49, letzte)  ; die letzten 50 Werte
```

### AUIChart::ZoomFrom

`Ergebnis.d = AUIChart::ZoomFrom(chart)`

Seit 1.1.

**Ausgabe:** Anfang dessen, was zu sehen ist, gezählt wie bei `ZoomSet`. Hat der Benutzer den Ausschnitt verschoben, liegt er oft
zwischen zwei Stellen. Bei Fehler 0

```purebasic
; zeigt in einem zweiten Diagramm denselben Ausschnitt
AUIChart::ZoomSet(zweite, AUIChart::ZoomFrom(messung), AUIChart::ZoomTill(messung))
```

### AUIChart::ZoomTill

`Ergebnis.d = AUIChart::ZoomTill(chart)`

Seit 1.1.

**Ausgabe:** Ende dessen, was zu sehen ist, sonst wie `ZoomFrom`

```purebasic
If AUIChart::ZoomTill(messung) = AUIChart::ValueCount(messung) - 1
  Debug "Das Ende ist zu sehen"
EndIf
```

## Barrierefreiheit

Hilfsmittel wie Screenreader lesen und bedienen alle Controls über UI Automation, die Schnittstelle von
Windows dafür. Einzuschalten ist nichts. Sie erfahren Art, Name, Zustand, Wert und Lage jedes Controls und
jedes Eintrags in Listen, Tabellen und Menüs, und sie erfahren, wenn sich Fokus, Auswahl oder Wert ändern. Was ein
Hilfsmittel auslöst, meldet AsmUI mit denselben Ereignissen wie bei Maus und Tastatur. Aus einem
Passwortfeld ist nur zu erfahren, dass es eines ist und wie viele Zeichen darin stehen.

Von einer Tabelle erfahren sie außerdem Zeile, Spalte und Überschrift jeder Zelle und wonach sie sortiert ist. Eine Zeile lesen
sie im Ganzen vor, zum Beispiel „Hammer; Gruppe: Werkzeug; Bestand: 12“. Eine Überschrift auszulösen wirkt wie ein Klick darauf.

Bei Liste, Tabelle, Scrollbereich und Editor erfahren sie, welcher Teil zu sehen ist, und können ihn verschieben. In langen Texten mit
Umbruch ist die Stelle wie bei der Bildlaufleiste geschätzt, Anfang und Ende stimmen immer.

**Namen.** Ein Screenreader liest zu jedem Control einen Namen vor. Es gilt der erste, den es gibt:

1. der von `ControlSetAccessibleName`
2. die eigene Beschriftung, bei Textfeld und Editor zählt der Inhalt nicht dazu
3. bei Textfeld, Editor, Zahlenfeld, Slider, Drehregler, Fortschrittsbalken, Liste, Tabelle, ComboBox und eigenen Controls mit `#Role_Slider`,
   `#Role_Progress` oder `#Role_List` das Label, das unmittelbar davor angelegt wurde
4. der Tooltip

Selbst sorgen muss man also nur für Buttons, die bloß ein Icon zeigen, für Bilder und für Controls, deren
Label an anderer Stelle angelegt wird. Ein Bild ohne Namen gilt als Schmuck und wird übergangen. Die Namen der Zeilen eines eigenen
Controls mit `#Role_List` nennt das Programm, siehe `CustomRow`.

```purebasic
suchen = AUI::ButtonCreate(view, 20, 20, 34, 34, "")
AUI::ControlSetPicture(suchen, lupe)
AUI::ControlSetAccessibleName(suchen, "Suchen")
```

Ob alles seinen Namen hat, zeigt das Programm Accessibility Insights von Microsoft oder die
Sprachausgabe von Windows (Strg+Windows+Eingabetaste).

**Überschriften und Bereiche.** Benutzer eines Screenreaders springen gern von Überschrift zu Überschrift oder von Bereich zu
Bereich, statt jedes Control zu hören. In einem Fenster mit mehreren Abschnitten lohnt sich das, bei drei Buttons nicht:

```purebasic
AUI::ControlSetAccessibleHeading(titel, 1)                         ; ein Label
AUI::ControlSetAccessibleLandmark(suche, AUI::#Landmark_Search)    ; ein Gruppenrahmen
```

**Meldungen.** Ändert das Programm ein Label, merkt ein Screenreader das, liest es aber nicht vor, denn der Benutzer ist gerade
woanders. Mit `ControlSetAccessibleLive` tut er es doch. Dafür muss das Label schon da sein, wenn die Meldung kommt: Am besten
legt das Programm es leer oder versteckt an.

```purebasic
AUI::ControlSetAccessibleLive(status, AUI::#Live_Polite)
AUI::ControlSetText(status, "Gespeichert") ; wird vorgelesen
```

### ControlSetAccessibleName

`Ergebnis.l = AUI::ControlSetAccessibleName(control.i, text.s)`

Gibt einem Control einen Namen für Screenreader. Nötig ist das nur, wenn er sich nicht von selbst
ergibt, nämlich aus der eigenen Beschriftung, bei Textfeld, Editor, Zahlenfeld, Slider, Drehregler,
Fortschrittsbalken, Liste, Tabelle und ComboBox aus dem Label, das unmittelbar davor angelegt wurde, und sonst aus dem Tooltip. Zu sehen ist
er nirgends. Zeilen, Spalten und SVG-Oberflächen haben keinen, ein Diagramm nennt sich selbst.

**Eingabe:** text = Name, leer = wieder der von selbst

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ControlSetAccessibleName(suchen, "Suchen")  ; der Button zeigt nur eine Lupe
```

### ControlSetAccessibleHeading

`Ergebnis.l = AUI::ControlSetAccessibleHeading(control.i, level.l)`

Macht ein Control, meistens ein Label, für Screenreader zur Überschrift. Ihre Benutzer springen damit von Abschnitt zu
Abschnitt. Zu sehen ist davon nichts.

**Eingabe:** level = Ebene 1 bis 9, 1 ist die oberste, 0 = keine Überschrift; anderes zählt wie der nächste erlaubte Wert

**Ausgabe:** 1, bei Fehler 0

```purebasic
titel = AUI::LabelCreate(view, 20, 20, 300, 30, "Einstellungen", AUI::#Label_Left)
AUI::ControlSetAccessibleHeading(titel, 1)
```

### ControlSetAccessibleLandmark

`Ergebnis.l = AUI::ControlSetAccessibleLandmark(control.i, landmark.l)`

Macht aus einem Gruppenrahmen, einem Scrollbereich, der Seite eines Reiters oder einer ganzen View einen Bereich, zu
dem Benutzer eines Screenreaders direkt springen können. Gibt es mehrere derselben Art, unterscheidet sie ihr Name,
siehe ControlSetAccessibleName. Eine View hat keinen. Zu sehen ist davon nichts.

**Eingabe:** control = Control oder View, landmark = AUI::#Landmark_..., andere Werte zählen wie #Landmark_None

**Ausgabe:** 1, bei Fehler 0

```purebasic
filter = AUI::GroupCreate(view, 20, 20, 300, 140, "Filter")
AUI::ControlSetAccessibleLandmark(filter, AUI::#Landmark_Search)
```

### ControlSetAccessibleLive

`Ergebnis.l = AUI::ControlSetAccessibleLive(control.i, mode.l)`

Lässt Screenreader jede Änderung am Text eines Controls von selbst vorlesen, zum Beispiel bei einem Label mit dem
Stand einer Aufgabe oder einer Fehlermeldung. Das gilt für ControlSetText und auch, wenn ein verstecktes Control
erscheint. Setzt das Programm denselben Text noch einmal, geschieht nichts. Zu oft eingesetzt stört es.

**Eingabe:** mode = AUI::#Live_..., andere Werte zählen wie #Live_Off

**Ausgabe:** 1, bei Fehler 0

```purebasic
status = AUI::LabelCreate(view, 20, 20, 300, 24, "", AUI::#Label_Left)
AUI::ControlSetAccessibleLive(status, AUI::#Live_Polite)
AUI::ControlSetText(status, "Gespeichert")       ; ein Screenreader liest das vor
```

| Konstante | Bedeutung |
|---|---|
| `#Landmark_None` | kein Bereich |
| `#Landmark_Main` | Hauptteil, davon nur einer je Fenster |
| `#Landmark_Navigation` | Navigation |
| `#Landmark_Search` | Suche |
| `#Landmark_Form` | Formular |
| `#Landmark_Region` | ein anderer, ihn beschreibt sein Name |

| Konstante | Bedeutung |
|---|---|
| `#Live_Off` | nur auf Nachfrage vorlesen |
| `#Live_Polite` | vorlesen, sobald der Screenreader mit seinem Satz fertig ist |
| `#Live_Assertive` | sofort, nur für Dringendes |

## Tastatur

| Control | Tasten |
|---|---|
| alle | Tab und Umschalt+Tab wechseln das Control, dann das Gadget |
| Reiter | Pfeil links und rechts, Pos1, Ende; Strg+Tab, Strg+Umschalt+Tab und Strg+Bild auf und ab wechseln von jedem Control darin aus |
| Reiter, mit `TabsSetClosable` | Entf auf dem Reiter; Strg+F4 von jedem Control darin aus |
| Reiter, mit `TabsSetMovable` | Strg+Umschalt+Pfeil links und rechts auf dem Reiter; Strg+Umschalt+Bild auf und ab von jedem Control darin aus |
| Button | Leertaste, Eingabetaste |
| Button, Checkbox, Optionsfeld, Schalter, Label | Alt+Buchstabe, wenn `ViewSetAccessKeys` es einschaltet |
| Checkbox, Schalter | Leertaste |
| Optionsfeld | Pfeile wählen in der Gruppe, Leertaste; Tab hält in jeder Gruppe nur einmal |
| Slider, Drehregler | Pfeile, Bild auf und ab, Pos1, Ende |
| eigene Controls | mit `#Role_Button`, `#Role_Switch` und `#Role_Slider` wie Button, Schalter und Slider; mit `#Role_List` Pfeil auf und ab, Pos1, Ende und Eingabetaste; sonst was ihre Prozedur vorsieht |
| Diagramm | wie Slider: von Stelle zu Stelle; bei waagerechten Balken gehen Pfeil ab und Bild ab nach unten; mit `ZoomEnable` dazu Plus, Minus und 0 |
| Zahlenfeld | Pfeil auf und ab, Bild auf und ab; Eingabetaste übernimmt die getippte Zahl; sonst wie Textfeld |
| Liste | Pfeile, Bild auf und ab, Pos1, Ende; Tippen springt zum Eintrag, der so beginnt |
| Liste mit Mehrfachauswahl | dazu Umschalt für einen Bereich, Strg zum Bewegen ohne zu wählen, Strg+Leertaste schaltet um, Strg+A wählt alle |
| Tabelle | wie Liste, gesucht wird in der ersten Spalte; Pfeil links und rechts scrollen waagerecht |
| ComboBox | dieselben Tasten wie Liste; Leertaste, F4 und Alt+Pfeil klappen auf, Eingabetaste, Tab und F4 übernehmen, Escape verwirft |
| Menü | Pfeile, Pos1, Ende; unterstrichener Buchstabe, sonst Anfangsbuchstabe; Eingabetaste und Leertaste wählen; Pfeil rechts öffnet ein Untermenü, Pfeil links und Escape schließen es |
| Menüleiste | Alt oder F10 geht hinein und hinaus, Alt+Buchstabe öffnet ein Menü; darin Pfeil links und rechts zum nächsten, Pfeil ab und Eingabetaste öffnen, Escape verlässt sie |
| Scrollbereich | Pfeile, auch links und rechts, wenn er waagerecht scrollt, Bild auf und ab, Pos1 und Ende, wenn das Control darin sie nicht selbst braucht |
| Textfeld | Pfeile, Pos1, Ende, mit Strg wortweise, mit Umschalt auswählend; Strg+A, C, X, V, Z, Y; Menütaste |
| Editor | dazu Pfeil auf und ab, mit Strg absatzweise, Bild auf und ab; Pos1 und Ende gelten für die Reihe, mit Strg für den Text; Strg+Tab fügt einen Tabulator ein, außer in einem Reiter |

**Mausrad.** Slider, Drehregler, Zahlenfeld und eine zugeklappte ComboBox ändern ihren Wert, wenn sie den Fokus haben und die
Maus über ihnen steht. Ohne Fokus scrollt der Bereich, in dem sie liegen: So verstellt niemand beim Scrollen aus Versehen etwas.
Mit Strg ändert es den Zoom der ganzen View, wenn das Programm es mit `ViewEnableZoom` erlaubt. Sonst bekommt es das Fenster des Programms.

**Alt+Buchstabe.** In Menüs wirkt ein `&` immer. Für Buttons und andere Beschriftungen schaltet das Programm es je View
ein:

```purebasic
AUI::ViewSetAccessKeys(view, #True)
AUI::LabelCreate(view, 20, 20, 80, 30, "&Name", AUI::#Label_Left)   ; Alt+N geht in das Feld dahinter
name = AUI::TextFieldCreate(view, 100, 20, 200, 30, "")
sichern = AUI::ButtonCreate(view, 100, 60, 200, 34, "&Speichern && schließen")   ; Alt+S, zu sehen ist ein &
```

Die Buchstaben sind wie in Windows erst unterstrichen, wenn der Benutzer Alt drückt. `ControlGetText` liefert den Text mit
`&`, ein Screenreader den ohne. Benutzt das Programm Alt+Buchstabe selbst mit `AddKeyboardShortcut`, geht das vor.

### ViewSetAccessKeys

`Ergebnis.l = AUI::ViewSetAccessKeys(view.i, on.l)`

Schaltet Alt+Buchstabe für eine View ein (on <> 0) oder aus. Danach unterstreicht ein & in der Beschriftung von
Buttons, Checkboxen, Optionsfeldern, Schaltern und Labels den Buchstaben oder die Ziffer dahinter, "&Speichern"
reagiert zum Beispiel auf Alt+S. Bei einem Label bekommt das Control danach den Fokus. && steht für ein &. Haben
mehrere denselben Buchstaben, geht der Fokus reihum und nichts wird ausgelöst. Eine Menüleiste hat Vorrang. Am
Anfang ist es aus, dann ist & ein gewöhnliches Zeichen.

**Ausgabe:** 1, bei Fehler 0

```purebasic
AUI::ViewSetAccessKeys(view, #True)
sichern = AUI::ButtonCreate(view, 20, 20, 150, 40, "&Speichern")   ; Alt+S
```

## Andere Sprachen

Im Ordner `dll` liegt AsmUI als DLL für Windows x64. Sie enthält dieselben Funktionen, PureBasic ist dafür nicht nötig:

| Datei | Wofür |
|---|---|
| `asmui.dll` | gehört neben das fertige Programm |
| `asmui.h`, `asmui.lib` | für C und C++ |
| `AsmUI.cs` | für C#, einfach mit übersetzen |
| `asmui_svg.dll` | nur für Bilder und Oberflächen aus SVG, gehört dann daneben |
| `asmui_svg.h`, `asmui_svg.lib`, `AsmUI_Svg.cs` | dasselbe wie oben für `asmui_svg.dll` |

**Namen.** Aus `AUI::ButtonCreate()` wird in C `AUI_ButtonCreate()` und in C# `AUI.ButtonCreate()`, aus `AUI::#Event_Click` wird
`AUI_Event_Click` und `AUI.Event_Click`. `AUISvg::Load()` heißt `AUISvg_Load()` und `AUISvg.Load()`. Damit gilt alles in dieser Referenz auch dort. Wer eine andere Sprache benutzt, übersetzt die Typen so:

| PureBasic | C | C# | Größe |
|---|---|---|---|
| `.i` Handle, Fenster, Zeiger | `intptr_t` | `IntPtr` | 64 Bit |
| `.l` Zahl | `int32_t` | `int` | 32 Bit |
| `.f` | `float` | `float` | 32 Bit |
| `.s` Text | `const wchar_t *` | `string` | UTF-16, am Ende eine Null |

**Ereignisse** kommen über einen Rückruf statt über `WaitWindowEvent()`. AsmUI ruft ihn auf, sobald die Nachrichtenschleife des Programms
an der Reihe ist, nie mitten in einem Aufruf. Er darf deshalb alles, auch Controls freigeben, Dialoge zeigen und `Shutdown()` aufrufen:

```c
static void on_event(intptr_t window, int32_t event, intptr_t handle, intptr_t info)
{
    if (event == AUI_Event_Click && handle == button) AUI_ControlSetText(label, L"Geklickt");
}

AUI_Init();
AUI_EventSetCallback(on_event, 0);                          /* nach jedem Init neu */
view = AUI_ViewCreate((intptr_t)window, 0, 0, 420, 200);
button = AUI_ButtonCreate(view, 20, 20, 150, 40, L"Übernehmen");
```

`AUI_EventSetCallback(callback, info)` gibt es nur in der DLL. `info` ist ein beliebiger Wert, den der Rückruf wiederbekommt, 0 als `callback`
schaltet ihn ab. Das Ergebnis ist 1, bei einem Fehler 0. Der Rückruf bekommt das Fenster, in dem die View liegt, das Ereignis und das Handle.
Wo in dieser Referenz `EventType()` und `EventData()` stehen, sind diese beiden gemeint.

In C# geht es genauso:

```csharp
AUI.EventSetCallback(delegate(IntPtr window, int type, IntPtr handle, IntPtr info)
{
    if (type == AUI.Event_Click && handle == button) AUI.ControlSetText(label, "Geklickt");
}, IntPtr.Zero);
```

**Bilder und Oberflächen aus SVG** liest `asmui_svg.dll`. Die Handles daraus gelten in `asmui.dll` und umgekehrt, den Fehlercode nennt immer
`AUI_LastError()`:

```c
#include "asmui_svg.h"                                      /* bindet asmui.h mit ein */

icon = AUISvg_Load(L"speichern.svg");
AUI_ControlSetPicture(button, icon);
AUI_ObjectFree(icon);
gui = AUISvg_GuiLoad(view, L"formular.svg");
save = AUISvg_GuiControl(gui, L"button-anlegen");
AUI_LayoutFill(gui, 0);
```

- **Beide DLLs müssen aus derselben Version stammen.** Sonst liefern alle Funktionen von `asmui_svg.dll` 0 und `AUI_LastError()`
  `AUI_ErrorCode_WrongVersion`. `asmui.dll` muss dafür ihren Namen behalten.
- **Den Text von `AUISvg_Report()`** gibt es in C bis zum nächsten Aufruf davon, er ist nie `NULL`.
- **`asmui.dll` exportiert auch Namen, die mit `AUI_Private_` anfangen.** Sie gehören `asmui_svg.dll` und ändern sich ohne Ankündigung.

Außerdem gilt für beide DLLs:

- **Texte:** `ControlGetText`, `ListGetText`, `TableGetText` und `DropText` liefern in C einen Zeiger auf den Text in AsmUI. Er gilt bis zur nächsten
  Änderung, wer ihn länger braucht, kopiert ihn. Bei einem Fehler ist er `NULL`. In C# kommt immer eine Kopie, bei einem Fehler ein leerer Text.
- **Maße:** AsmUI rechnet in Einheiten, die mit der Skalierung wachsen. In einem Programm, das die Skalierung selbst beachtet, sind das Pixel mal 96
  geteilt durch `GetDpiForWindow()`. Der Zoom einer View ändert daran nichts.
- **Eigene Controls** gehen ebenso, `AUI_CustomProc` in `asmui.h` und `AUI.CustomProc` in `AsmUI.cs` zeigen die Parameter.
- **Ausnahmen:** Aus einem Rückruf darf in C++ und C# keine Ausnahme nach außen dringen, sie muss vorher abgefangen sein.
- **Tasten:** Schleifen mit `IsDialogMessage()` brauchen nichts weiter. Windows Forms behält Pfeiltasten und Eingabetaste sonst für sich, die Klasse
  `AsmView` in `examples\Deutsch\dll\AsmView.cs` ändert das und lässt sich so übernehmen.
- **Drag-and-drop:** Vor `DropEnable` gehört in C einmal `OleInitialize(NULL)`. In Windows Forms genügt `[STAThread]` über `Main` zusammen mit
  `Application.OleRequired()`.
- **Entladen:** `FreeLibrary()` lässt `asmui.dll` im Speicher, bis das Programm endet. Ein Screenreader darf sie noch benutzen. `asmui_svg.dll`
  verschwindet wirklich, ihre Bilder und Oberflächen bleiben.
- **Nicht enthalten** sind Diagramme.

Fertige Beispiele stehen in `examples\Deutsch\dll`: `HalloWelt.c` und `HalloWelt.cs` nur mit `asmui.dll`, `SvgFormular.c` und `SvgFormular.cs` mit einer
Oberfläche aus SVG.

## Grenzen dieser Version

- Eigene Controls haben keine Eingabemethode für Chinesisch, Japanisch oder Koreanisch.
- Tabellen sortiert der Benutzer mit der Maus, für die Tastatur sieht das Programm bei Bedarf einen Button mit `TableSort` vor. Spalten
  lassen sich anhängen und verstecken, aber nicht umordnen oder entfernen. Zellen ändert nur das Programm.
- Emoji erscheinen einfarbig, Beschriftungen laufen immer von links nach rechts.
- Das dunkle Design ändert von selbst nur Views. Gadgets von PureBasic färbt das Programm, soweit sie es zulassen.
- Drag-and-drop überträgt Text und Dateien, keine Bilder und keinen formatierten Text. In breiten Tabellen scrollt es dabei nur senkrecht.
- Diagramme gibt es nur in PureBasic, nicht in den DLLs für andere Sprachen.
- In Menüs überspringt die Tastatur gesperrte Einträge. Alt+Buchstabe gibt es nicht für Reiter und Gruppenrahmen.

### Noch nicht geprüft

Alles andere in dieser Referenz ist auf Windows 10 (22H2) mit beiden Compilern von PureBasic 6.50 geprüft, beide DLLs außerdem mit C# (.NET Framework 4.8), GCC und
Visual C++. Offen ist:

- **Windows 11.** AsmUI benutzt nichts, was es dort nicht gibt, gelaufen ist es dort aber noch nicht.
- **Ein Mensch mit einem Screenreader.** Geprüft ist die Schnittstelle von Windows, über die alle Screenreader lesen und bedienen, mit zwei
  verschiedenen Programmen dafür.
- **Eine echte Eingabemethode** für Chinesisch, Japanisch oder Koreanisch. Sie ist eingebaut und mit nachgestellten Eingaben geprüft.
- **Mehrere Bildschirme mit verschiedener Skalierung.** Der Wechsel dazwischen ist nur nachgestellt, der Prüfrechner hat überall 100 %.
- **Eine in Figma oder Illustrator gestaltete Oberfläche** mit Text und benannten Controls. Bilder aus beiden Programmen sind geprüft, Oberflächen
  nur aus Inkscape.
- **Ziehen mit vertauschten Maustasten.** `DragStart` berücksichtigt die Einstellung von Windows, ausprobiert ist es nicht.
- **Beide DLLs in WPF, in .NET ab Version 5 und in weiteren Sprachen.**
- **Alt+Tab, bei dem die Tab-Taste erst nach dem Wechsel losgelassen wird.**
