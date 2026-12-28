# AsmUI 1.7.0 – Reference

AsmUI draws modern controls in ordinary PureBasic windows. It is linked into your program, no DLL is needed. Requirements: PureBasic 6.50 x64 with the ASM or C backend, Windows 10 or later. For C, C# and other languages there are `asmui.dll` and `asmui_svg.dll`, see "Other languages".

## Getting started

Put `AsmUI.pbi` and `asmui.obj` into the same folder and include the `.pbi`:

```purebasic
EnableExplicit
XIncludeFile "AsmUI\AsmUI.pbi"

Define view, button, event
If AUI::Init() = 0 : End 1 : EndIf
OpenWindow(0, 0, 0, 420, 200, "Demo", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
view = AUI::ViewCreate(WindowID(0), 0, 0, 420, 200)
button = AUI::ButtonCreate(view, 20, 20, 150, 40, "Apply")

Repeat
  event = WaitWindowEvent()
  If event = AUI::#Event And EventType() = AUI::#Event_Click And EventData() = button
    Debug "Clicked"
  EndIf
Until event = #PB_Event_CloseWindow
AUI::Shutdown()
```

- **View:** A view is the area of a window that holds the controls. There is room for normal gadgets next to it, and a window can have several views.
- **Units:** All sizes count as they do for gadgets. With the compiler option "Enable DPI aware executable" (`/DPIAWARE`) the display follows the primary monitor. With `/DPIWINDOWAWARE` it follows the scaling of the monitor the window is currently on.
- **Thread:** All functions belong to the thread that called `AUI::Init()`.

Every function comes with a short example. In it, `view` is a view, `event` is the result of `WaitWindowEvent()`, and other names stand for controls that already exist. Variables are not declared, for brevity; with `EnableExplicit` you need a `Define` or `Protected` first.

## What will not change

Since version 1.0, the following holds for all versions starting with 1: every public function keeps its name, parameters and result, and every constant keeps its value. A program written for 1.0 compiles unchanged with any later version 1.x. Things are only ever added. For this to work, your program should observe the following:

- **`AsmUI.pbi` and `asmui.obj` belong together,** always take both from the same version. `AUI::Version()` checks this.
- **New events and messages are possible.** Ignore an unknown `EventType()`, and let the procedure of a custom control return 0 for an unknown message. This happens by itself if you only handle what your program knows.
- **All other values are reserved.** As a flag, role, theme and so on, only pass what is listed here, even if other values currently cause no error.
- **The exact appearance is not fixed:** shades, spacing inside controls and text widths may change slightly. A handle is only an identifier, its numeric value means nothing.

## Errors

If a function fails, it returns 0 and `AUI::LastError()` gives the reason. A wrong or already freed handle never causes a crash.

| Constant | Meaning |
|---|---|
| `#ErrorCode_None` | everything is fine |
| `#ErrorCode_NotInitialized` | Init() is missing |
| `#ErrorCode_AlreadyInitialized` | second Init() without Shutdown() |
| `#ErrorCode_WrongThread` | not the thread that called Init() |
| `#ErrorCode_InvalidHandle` | the handle was never valid or has been freed |
| `#ErrorCode_WrongType` | the handle belongs to a different type of object |
| `#ErrorCode_OutOfMemory` | not enough memory, or no more room |
| `#ErrorCode_System` | a Windows function failed |
| `#ErrorCode_InvalidWindow` | the window handle passed does not exist |
| `#ErrorCode_NotFocusable` | the control or window does not accept the focus right now |
| `#ErrorCode_TextTooLong` | too much for a text field (32767 characters) or an editor |
| `#ErrorCode_LayoutConflict` | does not fit into this layout, see LayoutAdd() |
| `#ErrorCode_Busy` | ViewCreate(), ObjectFree() or Shutdown() is still running |
| `#ErrorCode_FileNotFound` | the file is missing or cannot be read |
| `#ErrorCode_InvalidSvg` | not a valid SVG |
| `#ErrorCode_PictureTooBig` | more points, elements, text, nesting or pixels than AsmUI draws |
| `#ErrorCode_NameNotFound` | the GUI has no control with this name |
| `#ErrorCode_WrongView` | the group of the radio button is in a different view |
| `#ErrorCode_InvalidIndex` | this item, series or position does not exist |
| `#ErrorCode_InvalidColor` | the theme has no such color, or its value is invalid |
| `#ErrorCode_InvalidCallback` | CustomCreate() was not given the address of a procedure |
| `#ErrorCode_NotPainting` | paint and path functions only work during #Custom_Paint |
| `#ErrorCode_WrongVersion` | asmui_svg.dll and asmui.dll come from different versions |
| `#ErrorCode_InvalidPicture` | not a picture that can be read, or cut off |
| `#ErrorCode_NotAsked` | CustomRow() only works during #Custom_Row |
| `#ErrorCode_InvalidFont` | not a font that can be read, or cut off |

## Events

`WaitWindowEvent()` returns `AUI::#Event`. `EventType()` says what happened, `EventData()` is the handle of the control and `EventWindow()` the window. Only what the user does is reported, not what the program sets itself. The one exception is `#Event_Theme`, see "High contrast".

| Constant | Meaning |
|---|---|
| `#Event_Click` | button or menu item activated, double click or Enter on a row |
| `#Event_Change` | the user changed a value or text |
| `#Event_Theme` | Windows has different colors, EventData() is a view |
| `#Event_Sort` | the user sorted a table |
| `#Event_Zoom` | the user zoomed or moved a chart or changed the zoom of a view |
| `#Event_Close` | the user wants to close a page, EventData() is the page |
| `#Event_Move` | the user moved a tab, EventData() is its page |
| `#Event_Drop` | the user dropped something, EventData() is the target |
| `#Event_Drag` | the user wants to drag something, EventData() is the source |

## Framework

### Init

`Result.l = AUI::Init()`

Starts the framework; the calling thread becomes the UI thread.

**Returns:** 1, or 0 on error

```purebasic
If AUI::Init() = 0
  MessageRequester("Error", "AsmUI does not start, error code " + Str(AUI::LastError()))
  End 1
EndIf
```

### Shutdown

`Result.l = AUI::Shutdown()`

Frees all remaining objects and shuts the framework down. Init is possible again afterwards. It does not work while ViewCreate or ObjectFree is still running, for example inside a SetWindowCallback(): the error code is then AUI::#ErrorCode_Busy.

**Returns:** number of memory blocks and Windows objects that were left over anyway (0 = no leak), or -1 on error

```purebasic
If AUI::Shutdown() > 0
  Debug "AsmUI did not free everything."         ; that would be a bug in AsmUI
EndIf
```

### LastError

`Result.l = AUI::LastError()`

Error code of the last call, 0 = success. Does not change it.

```purebasic
If AUI::ButtonCreate(view, 20, 20, 150, 40, "Apply") = 0
  Select AUI::LastError()
    Case AUI::#ErrorCode_InvalidHandle : Debug "This view does not exist."
    Case AUI::#ErrorCode_OutOfMemory   : Debug "Not enough memory."
  EndSelect
EndIf
```

### Version

`Result.l = AUI::Version()`

Returns the version of the linked object, it equals AUI::#Version.

**Returns:** version, 10203 means 1.2.3

```purebasic
If AUI::Version() <> AUI::#Version
  MessageRequester("Error", "AsmUI.pbi and asmui.obj do not match.")
EndIf
```

## View

### ViewCreate

`Result.i = AUI::ViewCreate(parent.i, x.l, y.l, width.l, height.l)`

Creates a view in a window or container of the program.

**Parameters:** parent = WindowID() or GadgetID(), x to height as for a gadget

**Returns:** handle, or 0 on error

```purebasic
view = AUI::ViewCreate(WindowID(0), 0, 0, WindowWidth(0), WindowHeight(0))   ; the whole window
header = AUI::ViewCreate(GadgetID(1), 0, 0, 200, 40)                         ; or in a ContainerGadget
```

### ViewResize

`Result.l = AUI::ViewResize(view.i, x.l, y.l, width.l, height.l)`

Changes position and size, values as for ViewCreate.

**Returns:** 1, or 0 on error

```purebasic
; in a procedure called by BindEvent(#PB_Event_SizeWindow, …)
AUI::ViewResize(view, 0, 0, WindowWidth(0), WindowHeight(0))
```

### ViewSetZoom

`Result.l = AUI::ViewSetZoom(view.i, percent.l)`

Enlarges or shrinks everything in a view: controls, text, pictures and spacing. The view's menus, tooltips and popup windows follow. Position and size of the view itself do not change, and all other sizes in the program stay as they are: a button with a width of 120 appears twice as wide at 200 %, but its width is still 120. A view that is 800 wide then shows only 400 units; LayoutFill rearranges its content within them. Open menus and drop-down lists of the view are closed.

**Parameters:** percent = 25 to 400, initially 100; values below or above are limited

**Returns:** 1, or 0 on error

```purebasic
AUI::ViewSetZoom(view, 125)                      ; everything in the view a quarter larger, including the text
```

### ViewGetZoom

`Result.l = AUI::ViewGetZoom(view.i)`

**Returns:** zoom of the view in percent, or 0 on error

```purebasic
AUI::ViewSetZoom(view, AUI::ViewGetZoom(view) - 25) ; one step smaller, for example for Ctrl and minus
```

### ViewEnableZoom

`Result.l = AUI::ViewEnableZoom(view.i, on.l)`

Lets the user change the zoom of the view with Ctrl+mouse wheel (on <> 0); initially this is off. One notch changes it by 10 percent, the limits are those of ViewSetZoom. Afterwards #Event_Zoom is sent with the view in EventData(); there the program rearranges whatever is not in a layout. It applies everywhere in the view, also above a custom control. When it is off, the window of the program receives #WM_MOUSEWHEEL.

**Returns:** 1, or 0 on error

```purebasic
AUI::ViewEnableZoom(view, #True)                 ; Ctrl+mouse wheel enlarges and shrinks

; in the main loop
If EventType() = AUI::#Event_Zoom And EventData() = view
  Debug AUI::ViewGetZoom(view)                   ; now arrange whatever is not in a layout
EndIf
```

### ViewGetFocus

`Result.i = AUI::ViewGetFocus(view.i)`

Tells which control of the view has the keyboard focus right now, no matter whether it came by a click, by Tab or by ControlFocus. For tabs it is the handle from TabsCreate; a control on a page is returned itself. If a gadget, another view or another program has the keyboard, it is 0. There is no event for the change. To draw your own frame around a field without one, for example, ask in a timer and redraw only when something has changed.

**Returns:** handle of the control, 0 = none, also on error

```purebasic
; in a procedure called by a timer every 50 ms, focus is global
If AUI::ViewGetFocus(view) <> focus
  focus = AUI::ViewGetFocus(view)
  AUI::CustomRedraw(gauge)                       ; color of your own frame
EndIf
```

### ViewWindow

`Result.i = AUI::ViewWindow(view.i)`

Window handle of the view for your own Windows calls. For a scroll area it is that of its view.

**Returns:** HWND, or 0 on error

```purebasic
GetClientRect_(AUI::ViewWindow(view), @inner.RECT)
Debug inner\right                                ; width in real pixels, so at 150 % more than in ViewCreate
```

### ObjectFree

`Result.l = AUI::ObjectFree(handle.i)`

Frees a view with all its controls, or a single control. When the program closes the window, its views are freed automatically.

**Returns:** 1, or 0 on error

```purebasic
hint = AUI::LabelCreate(view, 20, 20, 200, 24, "Only visible briefly", AUI::#Label_Left)
AUI::ObjectFree(hint)
```

### A view as a picture

If the program sends `#WM_PRINTCLIENT` to the window of a view, the view draws itself into an image, for saving or printing:

```purebasic
GetClientRect_(AUI::ViewWindow(view), @inner.RECT)
CreateImage(0, inner\right, inner\bottom, 24)
dc = StartDrawing(ImageOutput(0))
SendMessage_(AUI::ViewWindow(view), #WM_PRINTCLIENT, dc, #PRF_CLIENT)
StopDrawing()
SaveImage(0, "fenster.bmp")
```

- **The image** is exactly what is on the screen, in real pixels. It is complete even if the view is covered or hidden.
- **Not included** are gadgets of the program and whatever is open above the view, that is menus, drop-down lists and tooltips. Whatever extends beyond a scroll area is missing, as on the screen.
- **Printing:** The view does not enlarge itself. First draw into an image, then draw that image in the desired size to `PrinterOutput()` with `DrawImage()`.

## Creating controls

### LabelCreate

`Result.i = AUI::LabelCreate(view.i, x.l, y.l, width.l, height.l, text.s, flags.l)`

Text without interaction. Text that is too long ends with "…". If it contains line breaks itself and the height is not sufficient, the last lines are missing without any hint.

**Parameters:** view = handle of the view, flags = AUI::#Label_...; right-aligned and centered together count as left-aligned

**Returns:** handle, or 0 on error

```purebasic
AUI::LabelCreate(view, 20, 20, 100, 30, "Name", AUI::#Label_Right)
AUI::LabelCreate(view, 20, 60, 300, 60, "A longer text that runs over several lines.", AUI::#Label_Left | AUI::#Label_Wrap)
```

### ButtonCreate

`Result.i = AUI::ButtonCreate(view.i, x.l, y.l, width.l, height.l, text.s)`

Push button, reports AUI::#Event_Click.

**Returns:** handle, or 0 on error

```purebasic
save = AUI::ButtonCreate(view, 20, 20, 150, 40, "Save")

; in the event loop
If event = AUI::#Event And EventType() = AUI::#Event_Click And EventData() = save
  Debug "The user wants to save."
EndIf
```

### ImageCreate

`Result.i = AUI::ImageCreate(view.i, x.l, y.l, width.l, height.l, picture.i)`

Shows a picture as large as fits the area, centered and without distortion.

**Parameters:** picture = handle from PictureLoad(), PictureFromImage(), AUISvg::Load() or AUISvg::Parse(), 0 = none yet

**Returns:** handle, or 0 on error

```purebasic
logo = AUISvg::Load("logo.svg")
AUI::ImageCreate(view, 20, 20, 64, 64, logo)
AUI::ObjectFree(logo)                            ; the control continues to show it
```

### CheckboxCreate

`Result.i = AUI::CheckboxCreate(view.i, x.l, y.l, width.l, height.l, text.s)`

Check box, value 0 or 1, reports AUI::#Event_Change.

**Returns:** handle, or 0 on error

```purebasic
start = AUI::CheckboxCreate(view, 20, 20, 250, 28, "Open at startup")
AUI::ControlSetValue(start, 1)                   ; checked

; in the event loop
If event = AUI::#Event And EventType() = AUI::#Event_Change And EventData() = start
  Debug AUI::ControlGetValue(start)              ; 1 or 0
EndIf
```

### OptionCreate

`Result.i = AUI::OptionCreate(view.i, x.l, y.l, width.l, height.l, text.s, group.i)`

Radio button, value 0 or 1. When the user selects one, the others in its group are cleared; only the selected one reports AUI::#Event_Change. Initially none is selected, use ControlSetValue for that.

**Parameters:** group = 0 starts a new group, otherwise the handle of a radio button it belongs to

**Returns:** handle, or 0 on error. AUI::#ErrorCode_WrongView means: the group is in a different view.

```purebasic
small = AUI::OptionCreate(view, 20, 20, 150, 28, "Small", 0)       ; starts a group
large = AUI::OptionCreate(view, 20, 50, 150, 28, "Large", small)   ; belongs to it
AUI::ControlSetValue(large, 1)
```

### SwitchCreate

`Result.i = AUI::SwitchCreate(view.i, x.l, y.l, width.l, height.l, text.s)`

Toggle switch, value 0 or 1, reports AUI::#Event_Change.

**Returns:** handle, or 0 on error

```purebasic
ton = AUI::SwitchCreate(view, 20, 20, 200, 28, "Sound")
AUI::ControlSetValue(ton, 1)                     ; switched on
```

### SliderCreate

`Result.i = AUI::SliderCreate(view.i, x.l, y.l, width.l, height.l, minimum.l, maximum.l)`

Horizontal slider, reports AUI::#Event_Change. The value starts at minimum. While it has the focus, the mouse wheel over it changes it too, by one fiftieth of the range per notch, at least by 1.

**Returns:** handle, or 0 on error

```purebasic
brightness = AUI::SliderCreate(view, 20, 20, 200, 28, 0, 100)
AUI::ControlSetValue(brightness, 80)
```

### KnobCreate

`Result.i = AUI::KnobCreate(view.i, x.l, y.l, width.l, height.l, minimum.l, maximum.l)`

Rotary knob, reports AUI::#Event_Change. The value starts at minimum. It is as large as a circle fits the area. It is operated by moving the mouse in a circle, with the mouse wheel and with the same keys as the slider.

**Returns:** handle, or 0 on error

```purebasic
volume = AUI::KnobCreate(view, 20, 20, 60, 60, 0, 127)
AUI::ControlSetValue(volume, 64)
```

### ProgressCreate

`Result.i = AUI::ProgressCreate(view.i, x.l, y.l, width.l, height.l, minimum.l, maximum.l)`

Progress bar. The value starts at minimum.

**Returns:** handle, or 0 on error

```purebasic
bars = AUI::ProgressCreate(view, 20, 20, 200, 8, 0, 500)
AUI::ControlSetValue(bars, 125)                  ; a quarter is done
```

### TextFieldCreate

`Result.i = AUI::TextFieldCreate(view.i, x.l, y.l, width.l, height.l, text.s)`

Single-line text field, reports AUI::#Event_Change. The text has at most 32767 characters, line breaks and tabs become spaces, other control characters are dropped.

**Returns:** handle, or 0 on error

```purebasic
AUI::LabelCreate(view, 20, 20, 60, 30, "Name", AUI::#Label_Left)   ; also names the field for screen readers
name = AUI::TextFieldCreate(view, 90, 20, 200, 30, "")
```

### EditorCreate

`Result.i = AUI::EditorCreate(view.i, x.l, y.l, width.l, height.l, text.s)`

Multi-line text field with scroll bars, reports AUI::#Event_Change. It wraps at word boundaries, see EditorSetWrap. The functions for text fields work here too, except TextFieldSetPassword. The text has at most 16777216 characters. Every line break in it becomes one character, #LF$, and that is how ControlGetText returns it. Tabs are kept, other control characters are dropped.

**Returns:** handle, or 0 on error

```purebasic
note = AUI::EditorCreate(view, 20, 20, 400, 200, "First line" + #LF$ + "Second line")
```

### NumberFieldCreate

`Result.i = AUI::NumberFieldCreate(view.i, x.l, y.l, width.l, height.l, minimum.l, maximum.l)`

Input field for numbers with two arrows at the right edge; NumberFieldSetDecimals allows decimals. The value starts at minimum and stays within the range. When the user changes it, AUI::#Event_Change is sent, even while typing, as soon as a permitted number is present. With Enter or when the focus is lost, anything else turns back into a number within the range. ControlSetValue, ControlGetValue and ControlSetRange work as for the slider, and so do TextFieldSetReadOnly and TextFieldSelect. ControlGetText returns what is currently shown.

**Returns:** handle, or 0 on error

```purebasic
count = AUI::NumberFieldCreate(view, 20, 20, 100, 30, 1, 99)
AUI::ControlSetValue(count, 5)
```

### GroupCreate

`Result.i = AUI::GroupCreate(view.i, x.l, y.l, width.l, height.l, text.s)`

Frame with a title. Controls are placed inside by passing this frame instead of the view when creating them. Their position counts from its top left corner, of which the title takes the first 24 units. A layout with LayoutFill() automatically starts below it. Hiding the frame hides its content too, and ObjectFree frees the content with it.

**Parameters:** text = title, empty = just the frame

**Returns:** handle, or 0 on error. AUI::#ErrorCode_LayoutConflict means: more than 32 nested areas.

```purebasic
frame = AUI::GroupCreate(view, 20, 20, 300, 140, "Bill to")
AUI::TextFieldCreate(frame, 12, 40, 276, 30, "")                   ; 12, 40 from the corner of the frame
```

Radio buttons belong together through the handle, not through their order:

```purebasic
small = AUI::OptionCreate(view, 20, 20, 150, 28, "Small", 0)       ; starts a group
large = AUI::OptionCreate(view, 20, 50, 150, 28, "Large", small)   ; belongs to it
AUI::ControlSetValue(small, 1)
```

Controls are placed in a group frame in the same way as in a scroll area, see below:

```purebasic
frame = AUI::GroupCreate(view, 20, 20, 300, 140, "Bill to")
AUI::TextFieldCreate(frame, 12, 40, 276, 30, "")                   ; 12, 40 from the corner of the frame
```

Flags for `LabelCreate`, `#Label_Wrap` can be combined with the others:

| Constant | Meaning |
|---|---|
| `#Label_Left` | left-aligned |
| `#Label_Right` | right-aligned |
| `#Label_Center` | centered |
| `#Label_Wrap` | multi-line from the top edge, otherwise vertically centered |

## Using controls

If a function does not suit the control, it returns `#ErrorCode_WrongType`.

### ControlSetText

`Result.l = AUI::ControlSetText(control.i, text.s)`

Changes the caption of a label, button, check box, radio button, switch, group frame or tab (pass the page for that), or the content of a text field or editor. If it fails, the old text remains. It sends no event.

**Returns:** 1, or 0 on error

```purebasic
AUI::ControlSetText(status, "3 files copied")
```

### ControlGetText

`Text.s = AUI::ControlGetText(control.i)`

Returns the caption or the content of the text field, an empty text on error.

```purebasic
If Trim(AUI::ControlGetText(name)) = ""
  Debug "Please enter a name."
EndIf
```

### ControlSetValue

`Result.l = AUI::ControlSetValue(control.i, value.l)`

Sets the value, limited to the permitted range (check box, radio button and switch: 0 and 1). A radio button with the value 1 clears the others in its group. For lists and combo boxes it is the number of the selected item, -1 = none, for tabs the number of the visible page. It sends no event, only user input does.

**Returns:** 1, or 0 on error

```purebasic
AUI::ControlSetValue(bars, 50)
AUI::ControlSetValue(list, 0)                    ; selects the first item
```

### ControlGetValue

`Result.l = AUI::ControlGetValue(control.i)`

**Returns:** value, or 0 on error; LastError tells whether it was an error

```purebasic
row = AUI::ControlGetValue(list)
If row >= 0
  Debug "Selected: " + AUI::ListGetText(list, row)
EndIf
```

### ControlSetRange

`Result.l = AUI::ControlSetRange(control.i, minimum.l, maximum.l)`

Changes the range of a slider, knob, number field or progress bar; the value is limited to it. If maximum is less than minimum, it counts as minimum.

**Returns:** 1, or 0 on error

```purebasic
AUI::ControlSetRange(bars, 0, files)             ; this many are to be copied
AUI::ControlSetValue(bars, 0)
```

### ControlResize

`Result.l = AUI::ControlResize(control.i, x.l, y.l, width.l, height.l)`

Changes position and size within the view. Whatever is in a layout gets its place back from the layout at the next change. The page of a tab is always below the tabs.

**Returns:** 1, or 0 on error

```purebasic
AUI::ControlResize(save, 20, 80, 200, 40)
```

### ControlGetX

`Result.l = AUI::ControlGetX(control.i)`

Horizontal position of a control, counted as for ControlResize: from the corner of the view or of whatever it lies in, that is the scroll area, the page or the group frame. What counts is where it currently is, even if a layout put it there. Zoom and scrolling do not change it.

**Returns:** x, 0 on error

```purebasic
AUI::ControlResize(save, AUI::ControlGetX(save) + 10, AUI::ControlGetY(save), 120, 34) ; a bit to the right
```

### ControlGetY

`Result.l = AUI::ControlGetY(control.i)`

Vertical position of a control, otherwise like ControlGetX.

**Returns:** y, 0 on error

```purebasic
unten = AUI::ControlGetY(save) + AUI::ControlGetHeight(save) ; below that there is space again
```

### ControlGetWidth

`Result.l = AUI::ControlGetWidth(control.i)`

Width of a control, even if a layout determines it.

**Returns:** width, or 0 on error

```purebasic
AUI::ControlResize(name, 20, 20, AUI::ControlGetWidth(save), 30)       ; as wide as the button
```

### ControlGetHeight

`Result.l = AUI::ControlGetHeight(control.i)`

Height of a control, otherwise like ControlGetWidth.

**Returns:** height, or 0 on error

```purebasic
Debug AUI::ControlGetHeight(save)
```

### ControlShow

`Result.l = AUI::ControlShow(control.i, visible.l)`

Shows (visible <> 0) or hides a control. In a layout the others move up. It does not work for a layout itself, hide the controls inside it instead, nor for the page of a tab.

**Returns:** 1, or 0 on error

```purebasic
AUI::ControlShow(error, #False)                  ; hide
AUI::ControlShow(error, #True)                   ; show again
```

### ControlGetVisible

`Result.l = AUI::ControlGetVisible(control.i)`

Tells whether a control is visible. Whether it is currently scrolled out of sight or covered does not count. For the page of a tab, 1 means that it is selected.

**Returns:** 1 = visible; 2 = not hidden itself, but it lies on a page or in an area that is not visible; 0 = hidden with ControlShow, also on error

```purebasic
AUI::ControlShow(error, Bool(AUI::ControlGetVisible(error) = 0))       ; toggle
```

### ControlEnable

`Result.l = AUI::ControlEnable(control.i, enabled.l)`

Enables (enabled <> 0) or disables a control, but nothing that contains others: no layout, scroll area, group frame or menu bar, and not what TabsCreate returns. For the page of a tab, only the tab can no longer be selected.

**Returns:** 1, or 0 on error

```purebasic
AUI::ControlEnable(save, Bool(AUI::ControlGetText(name) <> ""))        ; only with a name
```

### ControlFocus

`Result.l = AUI::ControlFocus(control.i)`

Gives a control the keyboard focus, for tabs the selected one. If its window does not accept the focus right now, for example behind a modal dialog, that is an error.

**Returns:** 1, or 0 on error

```purebasic
AUI::ControlFocus(name)                          ; the user can type right away
```

### ControlSetPicture

`Result.l = AUI::ControlSetPicture(control.i, picture.i)`

Gives a button or image a different picture. In a button it is shown small in front of the caption; without a caption it fills the button. Shapes with the color currentColor get the text color of the theme. The picture may be freed with ObjectFree() afterwards, the control continues to show it.

**Parameters:** picture = handle from PictureLoad(), PictureFromImage(), AUISvg::Load() or AUISvg::Parse(), 0 = none

**Returns:** 1, or 0 on error

```purebasic
disk = AUISvg::Load("save.svg")
AUI::ControlSetPicture(save, disk)
AUI::ObjectFree(disk)                            ; the button continues to show it
```

## Fonts

Controls use Segoe UI at size 12. A program creates another font once and gives it to as many controls as it likes, each at its own size. In a custom control, `PaintSetFont` selects the font.

```purebasic
code = AUI::FontCreate("Consolas", 0, 0, 0)
AUI::ControlSetFont(AUI::EditorCreate(view, 20, 20, 400, 200, ""), code, 14)
AUI::ControlSetFont(AUI::LabelCreate(view, 20, 240, 400, 40, "Heading", 0), 0, 24)       ; only larger
AUI::ObjectFree(code)                                              ; the editor keeps it
```

- **Size:** It counts in the same units as the sizes of controls and grows with the scaling and with the zoom of the view. A larger font does not make a control larger; `FontTextWidth` and `FontTextHeight` tell how much space a text needs.
- **Missing fonts:** If the font does not exist on the computer, Windows uses another one, without an error. Characters missing from a font, such as emoji, come from another font, as everywhere in Windows.
- **Which controls:** label, button, checkbox, switch, radio button, text field, number field and editor. Lists, tables, tabs, group frames and menus keep the usual font; `ControlSetFont` returns `#ErrorCode_WrongType` there.

**Font files of your own** are loaded by `FontFromMemory` without installing them. To embed the font in the EXE, `FontFromMemory(?Font, ?FontEnd - ?Font, 0, 0, 0)` reads a file included with `IncludeBinary`.

- **Name:** Until `Shutdown()`, every loaded font can also be used by its name, in `FontCreate` and for text in SVG. It takes precedence over an installed one with the same name. The name is that of the family, so for "Inter Bold" it is `Inter`.
- **Several weights:** Regular, bold and italic are usually separate files. Load all of them at the start, before a control uses them; `FontCreate` then finds the right one for every weight. If the bold file is missing, Windows makes the regular one artificially bolder.
- **Formats:** TTF, OTF and TTC; for a TTC the handle belongs to the first family. Convert web fonts (WOFF, WOFF2) beforehand. Anything that is not a font gives `#ErrorCode_InvalidFont`.
- **Windows:** Windows 10 version 1703 or later is required, otherwise the error code is `#ErrorCode_System`.
- **License:** Not every font may be distributed with a program.

### FontCreate

`Result.i = AUI::FontCreate(family.s, weight.l, spacing.f, flags.l)`

Creates a font for PaintSetFont and ControlSetFont. Its size is given only there, so one font is enough for all sizes. It may be freed with ObjectFree() as soon as it has been set: whatever uses it keeps it.

**Parameters:** family = name such as "Consolas", empty = font of the controls; the fonts from FontFromMemory() are searched first, then the installed ones. If it is missing everywhere, Windows uses another one. weight = 1 to 999, 400 = normal, 700 = bold, 0 = 400; spacing = extra space after each character, may be negative, 0 = none; flags = AUI::#Font_... or 0

**Returns:** handle, or 0 on error

```purebasic
clock = AUI::FontCreate("Segoe UI", 600, 0.5, AUI::#Font_Tabular) ; semibold, slightly spaced, the digits do not jump
AUI::ControlSetFont(AUI::LabelCreate(view, 20, 20, 120, 40, "12:59:31", 0), clock, 24)
```

### FontFromMemory

`Result.i = AUI::FontFromMemory(memory.i, size.l, weight.l, spacing.f, flags.l)`

Loads a font from memory, for example from IncludeBinary or ReadFile(), and creates it like FontCreate(). Nothing is installed, no other program sees it. Afterwards FontCreate() and text in SVG also find it by its name, before an installed one. The memory may be freed immediately.

**Parameters:** memory = address of a file in TTF, OTF or TTC format, size = its length in bytes; weight = 1 to 999, 0 = as in the file; spacing and flags as for FontCreate(), an italic file stays italic without #Font_Italic

**Returns:** handle, or 0 on error

```purebasic
file = ReadFile(#PB_Any, "hausschrift.ttf")
If file
  *record = AllocateMemory(Lof(file))
  ReadData(file, *record, MemorySize(*record))
  CloseFile(file)
  font = AUI::FontFromMemory(*record, MemorySize(*record), 0, 0, 0)
  FreeMemory(*record)                            ; AsmUI has a copy
  AUI::ControlSetFont(label, font, 20)
EndIf
```

### ControlSetFont

`Result.l = AUI::ControlSetFont(control.i, font.i, size.f)`

Gives a label, button, checkbox, switch, radio button, text field, number field or editor another font or just another size. Position and size of the control do not change. In a text field and in an editor, caret and selection stay. Afterwards the font may be freed with ObjectFree(); the control keeps it.

**Parameters:** font = handle from FontCreate(), 0 = the usual one; size = font size in the same units as the sizes of controls, 0 = the usual one (12)

**Returns:** 1, or 0 on error

```purebasic
font = AUI::FontCreate("Consolas", 0, 0, 0)
AUI::ControlSetFont(editor, font, 14)
AUI::ObjectFree(font)                            ; the editor keeps it
```

### FontTextWidth

`Result.f = AUI::FontTextWidth(font.i, size.f, text.s)`

Width of a single-line text, also outside #Custom_Paint. With several lines, the widest one counts. The result is exact and not rounded. For the box of a PaintText use PaintTextWidth, which rounds up to whole pixels.

**Parameters:** font = handle from FontCreate, 0 = font of the controls; size = font size in the same units as the sizes of controls, 0 = as for the controls (12)

**Returns:** width, or 0 on error

```purebasic
; a label exactly as wide as its text
space = Round(AUI::FontTextWidth(font, 24, "Heading"), #PB_Round_Up) + 1
AUI::ControlSetFont(AUI::LabelCreate(view, 20, 20, space, 36, "Heading", 0), font, 24)
```

### FontTextHeight

`Result.f = AUI::FontTextHeight(font.i, size.f, text.s, width.f)`

Height of a text that wraps at this width, as PaintText draws it with #Text_Wrap. An empty text is one line high. The result is exact and not rounded.

**Parameters:** font and size as for FontTextWidth, width = width of the box, 0 = break only at line breaks in the text

**Returns:** height, or 0 on error

```purebasic
; a wrapping label, 300 wide and as high as the text needs
height = Round(AUI::FontTextHeight(0, 0, hint$, 300), #PB_Round_Up)
AUI::LabelCreate(view, 20, 20, 300, height, hint$, AUI::#Label_Wrap)
```

| Constant | Meaning |
|---|---|
| `#Font_Italic` | italic |
| `#Font_Tabular` | all digits equally wide, for numbers below each other and running clocks |

## Scroll area

Wherever a Create function expects the view, a scroll area works too. The control then lies in its content, and `x` and `y` count from the top left corner of the content:

```purebasic
area = AUI::ScrollAreaCreate(view, 20, 20, 300, 200)
For i = 0 To 99
  AUI::CheckboxCreate(area, 0, i * 32, 280, 28, "Item " + i)
Next
```

The height of the content follows from the controls. The scroll bar appears as soon as it is needed and covers 14 units on the right. The mouse wheel moves the area under the mouse; once that has reached its end, the area around it. When a control that is not visible gets the focus, it scrolls into view. A column with `LayoutFill` uses the full width of the area and leaves room for the bar.

Whatever extends beyond the right edge of the area is initially cut off. With `AUI::ScrollAreaSetHorizontal(area, #True)` it also scrolls horizontally, and a second bar appears at the bottom when needed. A column with `LayoutFill` is then at least as wide as its items. The same works for the pages of tabs.

### ScrollAreaCreate

`Result.i = AUI::ScrollAreaCreate(view.i, x.l, y.l, width.l, height.l)`

Section with a scroll bar. Controls, rows, columns and further scroll areas are placed inside by passing this area instead of the view when creating them. Their position counts from its top left corner. It scrolls vertically as soon as a control lies further down. Whatever is too wide is cut off until ScrollAreaSetHorizontal() allows horizontal scrolling as well. ControlSetValue and ControlGetValue are the position, 0 = at the top. When the user scrolls, AUI::#Event_Change is sent. ObjectFree frees the content with it.

**Returns:** handle, or 0 on error. AUI::#ErrorCode_LayoutConflict means: more than 32 nested areas.

```purebasic
area = AUI::ScrollAreaCreate(view, 20, 20, 300, 200)
For i = 0 To 99
  AUI::CheckboxCreate(area, 0, i * 32, 280, 28, "Item " + i)
Next
```

### ScrollAreaSetHorizontal

`Result.l = AUI::ScrollAreaSetHorizontal(area.i, on.l)`

Lets a scroll area or the page of a tab also scroll horizontally as soon as a control ends further to the right. The bar for this appears at the bottom. Layouts with LayoutFill() then never become narrower than their items. The user scrolls with the bar, with Shift and the mouse wheel, with a horizontal mouse wheel or touchpad, and with the arrow keys if the control with the focus does not need them itself.

**Parameters:** on = 1 or 0, it is 0 after creation

**Returns:** 1, or 0 on error

```purebasic
AUI::ScrollAreaSetHorizontal(area, #True)
AUI::LabelCreate(area, 0, 0, 1000, 28, "Wider than the area", AUI::#Label_Left)
```

### ControlSetScrollX

`Result.l = AUI::ControlSetScrollX(control.i, value.l)`

Scrolls a table or scroll area horizontally to a position, limited to the content. It sends no event. For vertical scrolling of a scroll area use ControlSetValue().

**Parameters:** value = how much is no longer visible on the left, 0 = leftmost

**Returns:** 1, or 0 on error

```purebasic
AUI::ControlSetScrollX(table, 0)                 ; back to the far left
```

### ControlGetScrollX

`Result.l = AUI::ControlGetScrollX(control.i)`

**Returns:** position to which a table or scroll area is scrolled horizontally, 0 = leftmost, also on error

```purebasic
leftmost = AUI::ControlGetScrollX(table)
AUI::ListClear(table)                            ; … and refill
AUI::ControlSetScrollX(table, leftmost)
```

### ControlReveal

`Result.l = AUI::ControlReveal(control.i)`

Scrolls far enough for a control to be visible, even through several areas. It sends no event. With Tab and ControlFocus this happens automatically. It does not switch the page of a tab, ControlSetValue does that.

**Returns:** 1, even if there was nothing to do, or 0 on error

```purebasic
added = AUI::ButtonCreate(area, 0, 900, 200, 30, "At the very bottom")
AUI::ControlReveal(added)
```

## Tabs

```purebasic
tabs    = AUI::TabsCreate(view, 20, 20, 400, 260)
general = AUI::TabsAdd(tabs, "General")
colors    = AUI::TabsAdd(tabs, "Colors")
AUI::CheckboxCreate(general, 12, 12, 300, 28, "Open at startup")       ; is on the first page
AUI::SliderCreate(colors, 12, 12, 300, 28, 0, 255)
AUI::ControlSetValue(tabs, 1)                                          ; shows the second one
```

A page is a scroll area: it scrolls if its content is taller, and a column with `LayoutFill` fills it. The tabs themselves are 36 units high. If together they are wider than the area, all of them become narrower and shorten their text. Controls on a hidden page keep their state but receive neither focus nor mouse.

`#Event_Change` comes from the handle returned by `TabsCreate`; `ControlGetValue` then gives the new page. The page handles are there for their controls; `ControlSetText`, `ControlGetText`, `ControlEnable` and `ControlSetTooltip` work on them for the tab, and so does `ObjectFree`.

**Closing.** After `TabsSetClosable` every tab has a cross. When the user wants to close a page, `#Event_Close` is sent and the program decides. Closing means freeing the page with everything in it; if it was visible, the next one appears:

```purebasic
AUI::TabsSetClosable(tabs, #True)        ; all, including those created later
AUI::TabsSetClosable(general, #False)    ; not this one

; in the event loop
If event = AUI::#Event And EventType() = AUI::#Event_Close
  AUI::ObjectFree(EventData())           ; or ask first whether to save
EndIf
```

Del on the tab and Ctrl+F4 from anywhere in the page report the same, and so does the middle mouse button. When space gets tight, the crosses disappear, the rest keeps working.

**Moving.** After `TabsSetMovable` the user drags the tabs with the mouse or moves them with Ctrl+Shift+arrow. The numbers of the pages then change, their handles stay. `#Event_Move` is sent once at the end.

### TabsCreate

`Result.i = AUI::TabsCreate(view.i, x.l, y.l, width.l, height.l)`

Area with tabs, initially without pages. TabsAdd() creates them. ControlSetValue and ControlGetValue are the number of the visible page starting at 0, -1 = there is none. When the user switches, AUI::#Event_Change is sent. ObjectFree frees all pages with it.

**Returns:** handle, or 0 on error. AUI::#ErrorCode_LayoutConflict means: more than 32 nested areas.

```purebasic
tabs = AUI::TabsCreate(view, 20, 20, 400, 260)
AUI::TabsAdd(tabs, "General")
AUI::TabsAdd(tabs, "Colors")
AUI::ControlSetValue(tabs, 1)                    ; shows the second page
```

### TabsAdd

`Result.i = AUI::TabsAdd(tabs.i, text.s)`

Appends a page. Controls are placed inside by passing this page instead of the view when creating them. Their position counts from the top left corner below the tabs, and if the height is not sufficient, the page scrolls. For a page, ControlSetText, ControlEnable and ControlSetTooltip apply to its tab; ObjectFree removes it.

**Parameters:** text = caption of the tab

**Returns:** handle of the page, or 0 on error

```purebasic
colors = AUI::TabsAdd(tabs, "Colors")
AUI::SliderCreate(colors, 12, 12, 300, 28, 0, 255)                 ; is on this page
```

### TabsCount

`Result.l = AUI::TabsCount(tabs.i)`

Number of pages.

**Returns:** 0 on error

```purebasic
count = AUI::TabsCount(tabs)
Debug Str(count) + " pages"
```

### TabsGetPage

`Result.i = AUI::TabsGetPage(tabs.i, index.l)`

The page with this number, counted from the left starting at 0.

**Returns:** handle of the page, or 0 on error

```purebasic
For i = 0 To AUI::TabsCount(tabs) - 1
  page = AUI::TabsGetPage(tabs, i)
  Debug AUI::ControlGetText(page)                ; caption of the tab
Next
```

### TabsGetIndex

`Result.l = AUI::TabsGetIndex(page.i)`

The number of a page, counted from the left starting at 0. It changes when the user moves tabs.

**Returns:** -1 on error

```purebasic
position = AUI::TabsGetIndex(colors) + 1
Debug "The page is at position " + Str(position)
```

### TabsMove

`Result.l = AUI::TabsMove(page.i, index.l)`

Moves a page to a different position, limited to the existing ones. The visible page stays the same, no event is sent.

**Parameters:** index = number the page has afterwards, starting at 0

**Returns:** 1, or 0 on error

```purebasic
AUI::TabsMove(colors, 0)                         ; to the far left
```

### TabsSetClosable

`Result.l = AUI::TabsSetClosable(object.i, on.l)`

Lets the user close a page (on <> 0): with the cross in the tab, the middle mouse button, Del on the tab or Ctrl+F4. #Event_Close is then sent, and EventData() is the page. It does not disappear by itself: the program frees it with ObjectFree or leaves it, for instance because something still has to be saved.

**Parameters:** object = a page, or the handle from TabsCreate for all of them, including those added later with TabsAdd

**Returns:** 1, or 0 on error

```purebasic
AUI::TabsSetClosable(tabs, #True)

; in the event loop
If event = AUI::#Event And EventType() = AUI::#Event_Close
  AUI::ObjectFree(EventData())                   ; the page with everything in it
EndIf
```

### TabsSetMovable

`Result.l = AUI::TabsSetMovable(tabs.i, on.l)`

Lets the user move tabs (on <> 0): by dragging with the mouse, with Ctrl+Shift+arrow on the tab or with Ctrl+Shift+Page Up and Page Down from anywhere in the page. #Event_Move is sent afterwards, and EventData() is the page; TabsGetIndex tells its new number. Escape while dragging puts the tab back.

**Returns:** 1, or 0 on error

```purebasic
AUI::TabsSetMovable(tabs, #True)

; in the event loop
If event = AUI::#Event And EventType() = AUI::#Event_Move
  Debug "New position: " + Str(AUI::TabsGetIndex(EventData()) + 1)
EndIf
```

## List

```purebasic
list = AUI::ListCreate(view, 20, 20, 200, 180)
For i = 1 To 100000
  AUI::ListAdd(list, "Item " + i)
Next
AUI::ControlSetValue(list, 0)                 ; selects the first one
```

A row is 28 units high. Even with a very large number of items, drawing only costs the visible ones. `#Event_Change` means the user has selected a different item; `ControlGetValue` gives it.

`ListSetPicture` puts a picture in front of an item, for combo boxes too. All texts are then indented so that they line up. Any number of items may have a picture.

With `ListSetMultiSelect` the user can select several items. `ControlGetValue` then gives the one the user is on; the selected ones are:

```purebasic
AUI::ListSetMultiSelect(list, #True)
; ...
row = AUI::ListNextSelected(list, -1)
While row >= 0
  Debug AUI::ListGetText(list, row)
  row = AUI::ListNextSelected(list, row)
Wend
```

### ListCreate

`Result.i = AUI::ListCreate(view.i, x.l, y.l, width.l, height.l)`

List from which the user selects an item. ControlSetValue and ControlGetValue are its number starting at 0, -1 = none; ControlGetText returns its text. When the user selects, AUI::#Event_Change is sent, on double click and Enter AUI::#Event_Click. Typing jumps to the next matching item.

**Returns:** handle, or 0 on error

```purebasic
list = AUI::ListCreate(view, 20, 20, 200, 180)
AUI::ListAdd(list, "Hammer")
AUI::ListAdd(list, "Pliers")

; in the event loop
If event = AUI::#Event And EventData() = list
  Select EventType()
    Case AUI::#Event_Change : Debug "Selected: " + AUI::ControlGetText(list)
    Case AUI::#Event_Click  : Debug "double click or Enter"
  EndSelect
EndIf
```

### ListAdd

`Result.l = AUI::ListAdd(list.i, text.s)`

Appends an item to a list, combo box or table, at most 4,194,304. For a table, Chr(10) separates the columns.

**Returns:** number of items afterwards, or 0 on error

```purebasic
AUI::ListAdd(list, "Hammer")
AUI::ListAdd(table, "Hammer" + #LF$ + "Hall 3" + #LF$ + "12,50")      ; three columns
```

### ListInsert

`Result.l = AUI::ListInsert(list.i, index.l, text.s)`

Inserts an item before another one. The selected one stays selected, even if its number changes.

**Parameters:** index = number of the new item, from 0 to the number of items

**Returns:** number of items afterwards, or 0 on error

```purebasic
AUI::ListInsert(list, 0, "Now at the very top")
```

### ListRemove

`Result.l = AUI::ListRemove(list.i, index.l)`

Removes an item. If it was selected, it no longer is. It sends no event.

**Returns:** 1, or 0 on error

```purebasic
AUI::ListRemove(list, AUI::ControlGetValue(list))                  ; the selected item
```

### ListClear

`Result.l = AUI::ListClear(list.i)`

Removes all items.

**Returns:** 1, or 0 on error

```purebasic
AUI::ListClear(list)
```

### ListCount

`Result.l = AUI::ListCount(list.i)`

**Returns:** number of items, or 0 on error

```purebasic
For i = 0 To AUI::ListCount(list) - 1
  Debug AUI::ListGetText(list, i)
Next
```

### ListSetText

`Result.l = AUI::ListSetText(list.i, index.l, text.s)`

Changes the text of an item, for a table the whole row. Its picture, its data value and the selection remain. If it fails, the old text remains.

**Returns:** 1, or 0 on error

```purebasic
AUI::ListSetText(list, 0, "Hammer (sold out)")
```

### ListSetPicture

`Result.l = AUI::ListSetPicture(list.i, index.l, picture.i)`

Gives an item a small picture in front of the text, in a combo box too. As soon as one item has one, all texts are indented so that they line up. Shapes with the color currentColor get the text color. The picture may be freed with ObjectFree() afterwards.

**Parameters:** picture = handle from PictureLoad(), PictureFromImage(), AUISvg::Load() or AUISvg::Parse(), 0 = none

**Returns:** 1, or 0 on error

```purebasic
folder = AUISvg::Load("folder.svg")
AUI::ListSetPicture(list, 0, folder)
AUI::ListSetPicture(list, 1, folder)
AUI::ObjectFree(folder)
```

### ListSetData

`Result.l = AUI::ListSetData(list.i, index.l, value.i)`

Stores any number with an item, for example a pointer or the number of a record. It stays with the item, even when a table is sorted or other items come and go.

**Returns:** 1, or 0 on error

```purebasic
AUI::ListAdd(list, "Hammer")
AUI::ListSetData(list, AUI::ListCount(list) - 1, 4711)             ; item number
```

### ListGetData

`Result.i = AUI::ListGetData(list.i, index.l)`

**Returns:** number from ListSetData(), 0 without it and on error

```purebasic
record = AUI::ListGetData(list, AUI::ControlGetValue(list))        ; the number from ListSetData
```

### ListSetMultiSelect

`Result.l = AUI::ListSetMultiSelect(list.i, on.l)`

Lets the user select several items of a list: with Ctrl and Shift, mouse, arrow keys and Space, as in Windows. ControlGetValue is then the item the keyboard is on, even if it is not selected; ControlSetValue selects only this one. AUI::#Event_Change is sent when the selection changes.

**Parameters:** on = 1 or 0. When switched off, at most one item stays selected. A combo box cannot do this.

**Returns:** 1, or 0 on error

```purebasic
AUI::ListSetMultiSelect(list, #True)
```

### ListSelect

`Result.l = AUI::ListSelect(list.i, index.l, selected.l)`

Selects or deselects an item. The others stay as they are if the list allows several. Otherwise at most one is selected, as with ControlSetValue. It sends no event.

**Parameters:** index = number, -1 = all, without multiple selection only for deselecting; selected = 1 or 0

**Returns:** 1, or 0 on error

```purebasic
AUI::ListSelect(list, -1, #True)                 ; select all
AUI::ListSelect(list, 0, #False)                 ; except the first one
```

### ListIsSelected

`Result.l = AUI::ListIsSelected(list.i, index.l)`

**Returns:** 1 if the item is selected, otherwise 0, also on error

```purebasic
If AUI::ListIsSelected(list, 0)
  Debug "The first item is selected."
EndIf
```

### ListSelectedCount

`Result.l = AUI::ListSelectedCount(list.i)`

**Returns:** number of selected items, or 0 on error

```purebasic
AUI::ControlEnable(remove, Bool(AUI::ListSelectedCount(list) > 0))
```

### ListNextSelected

`Result.l = AUI::ListNextSelected(list.i, after.l)`

Goes through the selected items from top to bottom: start with after = -1, then pass the last result.

**Returns:** number of the next selected item after after, -1 = no more or error

```purebasic
row = AUI::ListNextSelected(list, -1)
While row >= 0
  Debug AUI::ListGetText(list, row)
  row = AUI::ListNextSelected(list, row)
Wend
```

### ListGetText

`Text.s = AUI::ListGetText(list.i, index.l)`

Returns the text of an item, an empty text on error. For a table it is the text of the first column.

```purebasic
Debug AUI::ListGetText(list, 0)                  ; the first item
```

## Table

```purebasic
table = AUI::TableCreate(view, 20, 20, 420, 240)
AUI::TableAddColumn(table, "Item", 180, AUI::#Column_Left)
AUI::TableAddColumn(table, "Warehouse", 90, AUI::#Column_Center)
AUI::TableAddColumn(table, "Price", 90, AUI::#Column_Right | AUI::#Column_Number)
For i = 1 To 100000
  AUI::ListAdd(table, "Item " + i + #LF$ + "Hall " + Str(i % 7) + #LF$ + StrF(i * 0.25, 2))
  AUI::ListSetData(table, i - 1, i)                               ; number of the record
Next
```

A table is a list with columns. `Chr(10)` separates the columns of a row, as in the ListIconGadget. All functions for lists apply here too: `ListInsert`, `ListRemove`, `ListCount`, `ListSetPicture` for a picture in the first column, `ListSetMultiSelect` and so on. `#Event_Change` and `#Event_Click` are sent as for the list.

| Constant | Meaning |
|---|---|
| `#Column_Left` | left-aligned |
| `#Column_Right` | right-aligned |
| `#Column_Center` | centered |
| `#Column_Number` | sort by number, otherwise by text |
| `#Column_Unsorted` | clicking the header does not sort |

- **Sorting:** A click on a header sorts ascending, the next one descending, then `#Event_Sort` is sent. Rows with the same content keep their order. So if you sort by price first and then by warehouse, you see the prices in order within each warehouse. A date sorts correctly if it starts with the year, for example `2026-12-24`, in a column without `#Column_Number`.
- **Numbers:** With `#Column_Number` the first number in the cell counts, text before and after it does no harm: `€ 4,99`, `Regal 12`. A dash is only a minus sign if it does not directly follow a letter or digit, so `A-12` is 12. Period and comma are both accepted. If both occur, the last one is the decimal separator; if the same one occurs several times, it groups thousands. If there is only a single one followed by exactly three digits, Windows decides: `1.234` is 1234 on a German computer and 1.234 on an English one. After a 0 or with more than three digits it can only be the decimal separator, `0.125` is one eighth everywhere. Be careful with `StrD(x, 3)`, which always writes a period: two or four places are unambiguous everywhere. Cells without a number come first in ascending order.
- **Finding rows again:** Sorting changes the row numbers. `ListGetData` tells what belongs to which:

```purebasic
If event = AUI::#Event And EventType() = AUI::#Event_Change And EventData() = table
  Debug "Record " + AUI::ListGetData(table, AUI::ControlGetValue(table))
EndIf
```

- **Width:** At the right edge of a header the user drags the column wider or narrower, at least 24. To restore it at the next start, the program saves `TableGetColumnWidth` at the end.
- **Horizontal scrolling:** If the columns together are wider than the table, a second bar appears at the bottom. `ControlSetScrollX` and `ControlGetScrollX` belong to it.

`examples\English\Table.pb` is a complete example.

### TableCreate

`Result.i = AUI::TableCreate(view.i, x.l, y.l, width.l, height.l)`

Table with a header row, initially without columns. Its rows are items as in a list: ListAdd() appends one, Chr(10) separates the columns, and all functions for lists apply here too. ListGetText() and ControlGetText() return the text of the first column. A click on a header sorts by it and reports AUI::#Event_Sort; at the edge of a header the user drags the column wider or narrower. If there is no room for all columns, the table scrolls horizontally.

**Returns:** handle, or 0 on error

```purebasic
table = AUI::TableCreate(view, 20, 20, 420, 240)
AUI::TableAddColumn(table, "Item", 180, AUI::#Column_Left)
AUI::TableAddColumn(table, "Price", 90, AUI::#Column_Right | AUI::#Column_Number)
AUI::ListAdd(table, "Hammer" + #LF$ + "12,50")
```

### TableAddColumn

`Result.l = AUI::TableAddColumn(table.i, title.s, width.l, flags.l)`

Appends a column on the right. This also works when there are already rows. At most 255 fit, after that the error code is AUI::#ErrorCode_OutOfMemory.

**Parameters:** width = width in pixels at 100 %, 0 to 10000, 0 hides it; flags = AUI::#Column_..., combined with |

**Returns:** number of columns afterwards, or 0 on error

```purebasic
AUI::TableAddColumn(table, "Stock", 80, AUI::#Column_Right | AUI::#Column_Number)
```

### TableColumnCount

`Result.l = AUI::TableColumnCount(table.i)`

**Returns:** number of columns, including hidden ones, or 0 on error

```purebasic
row$ = ""
For column = 0 To AUI::TableColumnCount(table) - 1
  row$ + AUI::TableGetText(table, 0, column) + ";"                 ; the first line of a CSV file
Next
```

### TableSetColumnTitle

`Result.l = AUI::TableSetColumnTitle(table.i, column.l, title.s)`

Changes the header of a column.

**Returns:** 1, or 0 on error

```purebasic
AUI::TableSetColumnTitle(table, 1, "Price in euros")
```

### TableSetColumnWidth

`Result.l = AUI::TableSetColumnWidth(table.i, column.l, width.l)`

Changes the width of a column. It sends no event, not even when the user drags.

**Parameters:** width = width in pixels at 100 %, limited to 0 to 10000, 0 hides it

**Returns:** 1, or 0 on error

```purebasic
AUI::TableSetColumnWidth(table, 1, 120)
AUI::TableSetColumnWidth(table, 2, 0)            ; hides the third column
```

### TableGetColumnWidth

`Result.l = AUI::TableGetColumnWidth(table.i, column.l)`

**Returns:** width of a column in pixels at 100 %, also as dragged by the user, 0 = hidden or error

```purebasic
; before exiting, so that the columns are as wide at the next start as they are now
WritePreferenceInteger("Width", AUI::TableGetColumnWidth(table, 0))
```

### TableSetText

`Result.l = AUI::TableSetText(table.i, row.l, column.l, text.s)`

Changes the text of a cell, Chr(10) in it becomes a space. The order of the rows stays, even in a sorted table. If it fails, the old text remains.

**Returns:** 1, or 0 on error

```purebasic
AUI::TableSetText(table, 0, 1, "13,90")          ; first row, second column
```

### TableSort

`Result.l = AUI::TableSort(table.i, column.l, descending.l)`

Sorts the rows by a column, like a click on its header but without an event. Rows with the same content keep their order. Text is compared the way the user knows it from Windows: ignoring case, and "Image 9" comes before "Image 10". With AUI::#Column_Number the first number in the text counts, with comma or period; rows without a number come before all others. A dash directly after a letter is not a minus sign. Whether "1.234" is more than a thousand or slightly more than one depends on the Windows settings. The selection stays with its rows, their numbers change. The table does not sort later changes into place.

**Parameters:** column = column starting at 0, -1 = do not sort, only remove the arrow; descending = 1 descending, 0 ascending

**Returns:** 1, or 0 on error, in which case the order stays

```purebasic
AUI::TableSort(table, 1, #True)                  ; by the second column, largest on top
```

### TableSortedBy

`Result.l = AUI::TableSortedBy(table.i)`

**Returns:** column last sorted by, -1 = none or error

```purebasic
; after new rows, sort the same way as before
AUI::ListAdd(table, "Pliers" + #LF$ + "9,80")
If AUI::TableSortedBy(table) >= 0
  AUI::TableSort(table, AUI::TableSortedBy(table), AUI::TableIsDescending(table))
EndIf
```

### TableIsDescending

`Result.l = AUI::TableIsDescending(table.i)`

**Returns:** 1 if the table is sorted in descending order, otherwise 0, also on error

```purebasic
; a button that reverses the order
AUI::TableSort(table, 0, 1 - AUI::TableIsDescending(table))
```

### TableGetText

`Text.s = AUI::TableGetText(table.i, row.l, column.l)`

Returns the text of a cell, an empty text on error.

```purebasic
Debug AUI::TableGetText(table, 0, 1)             ; first row, second column
```

## ComboBox

```purebasic
combo = AUI::ComboCreate(view, 20, 20, 200, 30)
AUI::ListAdd(combo, "Light")
AUI::ListAdd(combo, "Dark")
AUI::ControlSetValue(combo, 0)
```

Items are managed with the same functions as for the list. At most eight rows are visible when open, the rest scrolls. If the program changes items or selection in the meantime, it closes.

### ComboCreate

`Result.i = AUI::ComboCreate(view.i, x.l, y.l, width.l, height.l)`

Selection from a list that only opens when clicked. It gets its items with ListAdd() and the other functions for lists. ControlSetValue and ControlGetValue are the number of the selected item, -1 = none; ControlGetText returns its text. Reports AUI::#Event_Change. While it has the focus, the mouse wheel over it also selects the next or previous item.

**Returns:** handle, or 0 on error

```purebasic
size = AUI::ComboCreate(view, 20, 20, 200, 30)
AUI::ListAdd(size, "Small")
AUI::ListAdd(size, "Large")
AUI::ControlSetValue(size, 0)
```

## Menu

```purebasic
menu    = AUI::MenuCreate(view)
open = AUI::MenuAdd(menu, "Open" + Chr(9) + "Ctrl+O")
AUI::MenuAdd(menu, "")                        ; separator
grid  = AUI::MenuAdd(menu, "Show grid")
AUI::ControlSetValue(grid, 1)                 ; with a check mark

AUI::MenuShow(menu, button)                   ; opens below a button
AUI::MenuShow(menu, 0)                        ; at the mouse, for example on #WM_CONTEXTMENU
```

When the user chooses an item, that item reports `#Event_Click`. Its check mark does not change by itself. `MenuAddSub` appends a submenu instead of an item.

A menu bar contains menus that open immediately. It belongs at the top edge of the view:

```purebasic
bar = AUI::MenuBarCreate(view, 0, 0, 600, 32)
file  = AUI::MenuAddSub(bar, "&File")           ; Alt+F opens it
added    = AUI::MenuAdd(file, "&New" + Chr(9) + "Ctrl+N")
export = AUI::MenuAddSub(file, "&Export") ; a submenu
png    = AUI::MenuAdd(export, "as &PNG")
```

Alt or F10 alone enters the bar, even if a PureBasic gadget in the same window has the focus. As in Windows, the underlines only become visible when the user turns to the keyboard. `&` has this meaning only in menus; in the caption of other controls it is an ordinary character. Windows also determines how long the mouse must rest on an item before its submenu opens. If a window has several bars, the one created first counts.

### MenuCreate

`Result.i = AUI::MenuCreate(view.i)`

Creates an empty menu; it only becomes visible with MenuShow(). ObjectFree frees it with its items, and so does freeing the view.

**Returns:** handle, or 0 on error

```purebasic
menu = AUI::MenuCreate(view)
open = AUI::MenuAdd(menu, "Open")
remove = AUI::MenuAdd(menu, "Delete")

; in the event loop
If event = AUI::#Event And EventData() = open
  Debug "Open chosen"
EndIf
```

### MenuAdd

`Result.i = AUI::MenuAdd(menu.i, text.s)`

Appends an item to a menu or submenu. When the user chooses it, it reports AUI::#Event_Click. An & before a letter or digit underlines that character: the user chooses the item with it in the open menu; && yields an &. Whatever follows Chr(9) appears on the right, for example a keyboard shortcut; triggering it is up to the program. An empty text yields a separator. ControlEnable, ControlShow, ControlSetText and ControlSetPicture work as for other controls, ControlSetValue with 1 sets a check mark.

**Parameters:** menu = handle from MenuCreate() or MenuAddSub()

**Returns:** handle of the item, or 0 on error

```purebasic
save = AUI::MenuAdd(menu, "&Save" + Chr(9) + "Ctrl+S")
AUI::MenuAdd(menu, "")                           ; separator
grid = AUI::MenuAdd(menu, "Show &grid")
AUI::ControlSetValue(grid, 1)                    ; with a check mark
```

### MenuAddSub

`Result.i = AUI::MenuAddSub(menu.i, text.s)`

Appends a submenu, for a menu bar a menu. It gets its items with MenuAdd() and MenuAddSub(). The handle also stands for the item that opens it: ControlSetText, ControlEnable and ControlShow change that item, ObjectFree removes it with everything in it.

**Parameters:** menu = handle from MenuBarCreate(), MenuCreate() or MenuAddSub(); text as for MenuAdd

**Returns:** handle, or 0 on error. AUI::#ErrorCode_LayoutConflict means: more than 32 nested menus.

```purebasic
file  = AUI::MenuAddSub(bar, "&File")            ; a menu in the bar
export = AUI::MenuAddSub(file, "&Export")        ; a submenu in it
png    = AUI::MenuAdd(export, "as &PNG")
```

### MenuShow

`Result.l = AUI::MenuShow(menu.i, control.i)`

Opens a menu and returns immediately. It closes when the user chooses something, presses Escape or clicks elsewhere. Without visible items it does not appear.

**Parameters:** control = control below which it opens, 0 = at the mouse

**Returns:** 1, or 0 on error

```purebasic
AUI::MenuShow(menu, 0)                           ; at the mouse
AUI::MenuShow(menu, more)                        ; or below a button
```

### MenuBarCreate

`Result.i = AUI::MenuBarCreate(view.i, x.l, y.l, width.l, height.l)`

Menu bar, initially empty. It gets its menus with MenuAddSub(), for example "&File": Alt+F then opens it, Alt or F10 alone enters the bar. If there is not enough width, all of them become narrower. ObjectFree frees all menus with it.

**Returns:** handle, or 0 on error

```purebasic
bar  = AUI::MenuBarCreate(view, 0, 0, 600, 32)
file   = AUI::MenuAddSub(bar, "&File")           ; Alt+F opens it
quit = AUI::MenuAdd(file, "E&xit")
```

## Tooltip

On a menu item it can explain what the item does or why it is currently disabled. On an item with a submenu it is rarely seen, because the submenu usually opens first. Screen readers receive the tooltip as help text, even if the mouse does not show it.

### ControlSetTooltip

`Result.l = AUI::ControlSetTooltip(control.i, text.s)`

Gives a control a tooltip. It appears when the mouse rests on the control, even if the control is disabled, and disappears on every click and key press. Long texts wrap, Chr(10) starts a new line. There is none for rows, columns, scroll areas, group frames, menu bars, separators and what TabsCreate returns; the page of a tab accepts it for that tab. Items of menus and menu bars can have one; when the submenu of an item opens, the tooltip disappears. When called in #Custom_MouseMove, every spot of a custom control can have its own.

**Parameters:** text = hint, empty = none

**Returns:** 1, or 0 on error

```purebasic
AUI::ControlSetTooltip(remove, "Deletes the selected files" + #LF$ + "This cannot be undone.")
```

## Text field

### TextFieldSelect

`Result.l = AUI::TextFieldSelect(field.i, start.l, count.l)`

Selects text and places the cursor after it; an editor scrolls there. The position counts from 0 and is limited to the text, count = 0 only sets the cursor, count < 0 selects to the end. Partially covered characters are included as a whole.

**Returns:** 1, or 0 on error

```purebasic
AUI::ControlFocus(name)
AUI::TextFieldSelect(name, 0, -1)                ; select everything, typing replaces it
```

### TextFieldReplace

`Result.l = AUI::TextFieldReplace(field.i, text.s)`

Replaces the selection or inserts text at the cursor; the cursor is then placed after it. Unlike ControlSetText, the history is kept: the user can undo it in one step with Ctrl+Z. An empty text deletes the selection. This also works when the text is read-only for the user. No event is sent. If the text would become too long, everything stays as it was. It does not work for number fields.

**Returns:** 1, or 0 on error

```purebasic
; inserts the date at the cursor, Ctrl+Z undoes it
AUI::TextFieldReplace(note, FormatDate("%dd.%mm.%yyyy", Date()))
```

### TextFieldSelectionStart

`Result.l = AUI::TextFieldSelectionStart(field.i)`

**Returns:** start of the selection or position of the cursor, starting at 0; 0 on error, see LastError

```purebasic
before$ = Left(AUI::ControlGetText(note), AUI::TextFieldSelectionStart(note))
Debug "The cursor is in line " + Str(CountString(before$, #LF$) + 1)
```

### TextFieldSelectionLength

`Result.l = AUI::TextFieldSelectionLength(field.i)`

**Returns:** number of selected characters, 0 on error, see LastError

```purebasic
choice$ = Mid(AUI::ControlGetText(note), AUI::TextFieldSelectionStart(note) + 1, AUI::TextFieldSelectionLength(note))
Debug "Selected: " + choice$
```

### TextFieldSetPassword

`Result.l = AUI::TextFieldSetPassword(field.i, on.l)`

Turns the field into a password field (on <> 0) or back into a normal one. It shows a dot per character, and copying and cutting are disabled. ControlGetText still returns the text. It does not work for number fields and editors.

**Returns:** 1, or 0 on error

```purebasic
password = AUI::TextFieldCreate(view, 20, 20, 200, 30, "")
AUI::TextFieldSetPassword(password, #True)
```

### TextFieldSetReadOnly

`Result.l = AUI::TextFieldSetReadOnly(field.i, on.l)`

Protects the text against changes by the user (on <> 0) or releases it again. Selecting and copying still work, and so does ControlSetText.

**Returns:** 1, or 0 on error

```purebasic
path = AUI::TextFieldCreate(view, 20, 20, 400, 30, "C:\Pictures\Holiday")
AUI::TextFieldSetReadOnly(path, #True)           ; read and copy, do not change
```

### TextFieldSetFrame

`Result.l = AUI::TextFieldSetFrame(field.i, on.l)`

Shows a text field or an editor without its frame (on = 0) or with it again, as each one starts. Without the frame it draws only text, selection and caret; whatever lies beneath stays visible. The text starts exactly at the left edge, and in an editor exactly at the top edge too. Only the caret then shows that the field has the focus; the program finds out with ViewGetFocus. The editor keeps its scroll bars. It does not work for a number field.

**Returns:** 1, or 0 on error

```purebasic
searchGroup = AUI::TextFieldCreate(view, 32, 24, 176, 24, "") ; the surface for it is drawn by a custom control with rounded corners
AUI::TextFieldSetFrame(searchGroup, #False)
```

A right click, the menu key or Shift+F10 opens a context menu in the text field. It is German if Windows is set to German, otherwise English; the Windows function `SetThreadUILanguage` changes this for the program, in PureBasic with `Import "kernel32.lib"`. For all other controls the parent window receives the message `#WM_CONTEXTMENU`. There you can open your own menu with `MenuShow`, see `examples\English\Tasks.pb`.

`TextFieldReplace` inserts text at the cursor or replaces the selection, in an editor too. Unlike after `ControlSetText`, the user can undo this with Ctrl+Z. This is how to replace everything at once, as a single step:

```purebasic
added$ = ReplaceString(AUI::ControlGetText(note), "old", "new")
AUI::TextFieldSelect(note, 0, -1)
AUI::TextFieldReplace(note, added$)
```

## Editor

### EditorSetWrap

`Result.l = AUI::EditorSetWrap(editor.i, on.l)`

Wraps lines that are too long (on <> 0, every editor starts this way) or shows them as one line and scrolls horizontally instead. A line with more than 4096 characters is split even then.

**Returns:** 1, or 0 on error

```purebasic
AUI::EditorSetWrap(note, #False)                 ; do not wrap long lines
```

### EditorAppend

`Result.l = AUI::EditorAppend(editor.i, text.s)`

Appends text, for example a line to a log. This is fast even with very long text. Cursor, selection and undo stay as they are, and no event is sent. If the end of the text was visible, the editor scrolls along. A line ending #CRLF$ may be spread over two calls.

**Returns:** 1, or 0 on error

```purebasic
AUI::EditorAppend(log, FormatDate("%hh:%ii:%ss", Date()) + "  Connection established" + #LF$)
```

The editor is a text field with several lines. `ControlGetText`, `ControlSetText`, `TextFieldSelect`, `TextFieldReplace`, `TextFieldSelectionStart`, `TextFieldSelectionLength`, `TextFieldSetReadOnly` and `TextFieldSetFrame` work in the same way, and so do context menu, undo and input methods.

```purebasic
note = AUI::EditorCreate(view, 20, 20, 400, 200, "First line" + #LF$ + "Second line")
lines = CountString(AUI::ControlGetText(note), #LF$) + 1

log = AUI::EditorCreate(view, 20, 240, 400, 120, "")
AUI::TextFieldSetReadOnly(log, #True)
AUI::EditorSetWrap(log, #False)
AUI::EditorAppend(log, "Started" + #LF$)                           ; scrolls along while the end is visible
```

**Lines.** In the text, every line break is one character, `#LF$`, even if it was set or pasted as `#CRLF$`. `TextFieldSelect` therefore counts the same characters as `Mid` and `FindString`, only from 0 instead of 1: `TextFieldSelect(note, FindString(text$, "x") - 1, 1)` selects the first match. The editor copies `#CRLF$` to the clipboard, as other programs expect. To save the text as a file, write `ReplaceString(text$, #LF$, #CRLF$)` as needed.

**Tab.** Tab moves to the next control as everywhere else, so that nobody gets stuck in an editor. Ctrl+Tab inserts a tab character; inside tabs it switches the page instead. Pasting one from the clipboard always works.

**Long texts.** An editor holds 16,777,216 characters. `ControlSetText` rejects more with `#ErrorCode_TextTooLong`, and the old text remains. Only what is visible is laid out. On an i7-12700K, a key press takes this long until the finished image:

| Text | typical | longest |
|---|---|---|
| 1,000 to 1,000,000 characters | 0.4 to 0.6 ms | 2 ms |
| 16 million characters in lines of 80 | 0.5 to 2.4 ms | 8 ms |
| 16 million characters in a single line, wrapped | 5 ms | 25 ms |
| the same without wrapping | 5 ms | 110 ms |

The text takes 2.2 bytes per character, up to 3.6 while writing because of the reserve. Undo goes back 1,000 steps and keeps at most 16 million characters for this. Because not every row is laid out, the scroll bar estimates their number in long wrapped texts and becomes more accurate while scrolling. Without wrapping it only knows the width of lines that have been visible before. The editor splits a line with more than 4096 characters even without wrapping, at a space if possible.

For a log, `EditorAppend` is the right way. `ControlSetText` with the whole text rebuilds everything, moves the cursor to the start and clears the history.

`examples\English\Notes.pb` is a complete example.

## Number field

### NumberFieldSetDecimals

`Result.l = AUI::NumberFieldSetDecimals(field.i, decimals.l)`

Switches a number field to decimals. It always shows this many decimal places, with the separator from the Windows settings; both comma and period can be typed. Value and range remain integers and count the smallest place: with two places, 1250 stands for 12.50, and ControlSetRange(field, 0, 10000) allows 0 to 100. This way counting never rounds. The value itself does not change here.

**Parameters:** decimals = 0 to 9, 0 = integers; anything else counts as the nearest permitted value

**Returns:** 1, or 0 on error

```purebasic
price = AUI::NumberFieldCreate(view, 20, 20, 120, 30, 0, 100000)   ; 0.00 to 1000.00
AUI::NumberFieldSetDecimals(price, 2)
AUI::ControlSetValue(price, 1995)                ; shows 19.95
Debug AUI::ControlGetValue(price) / 100.0        ; 19.95
```

### NumberFieldSetStep

`Result.l = AUI::NumberFieldSetStep(field.i, units.l)`

Changes how far arrows, arrow keys and mouse wheel count. Page Up and Page Down count ten times as far. Initially it is 1.

**Parameters:** units = step in the smallest place, so 25 for 0.25 with two decimal places; less than 1 counts as 1

**Returns:** 1, or 0 on error

```purebasic
AUI::NumberFieldSetStep(price, 25)               ; with two places the arrows count by 0.25
```

```purebasic
price = AUI::NumberFieldCreate(view, 20, 20, 120, 30, 0, 100000)   ; 0.00 to 1000.00
AUI::NumberFieldSetDecimals(price, 2)
AUI::NumberFieldSetStep(price, 25)                                 ; the arrows count in steps of 0.25
AUI::ControlSetValue(price, 1995)                                  ; 19,95
Debug AUI::ControlGetValue(price) / 100.0
```

Because value and range have 32 bits, two places are enough for up to about 21 million. Pasted text is only accepted if it fits as a number as a whole: "1.234,50" with a thousands separator is not turned into something else.

## Photos and other pictures

`PictureLoad` reads PNG, JPEG, BMP, TIFF and GIF, `PictureFromImage` takes over a PureBasic image. After that the picture works wherever one from SVG does: in `ImageCreate`, `ControlSetPicture`, `ListSetPicture`, and in custom controls with `PaintPicture`. `PictureLoad` needs no decoder such as `UsePNGImageDecoder()`, Windows takes care of that.

```purebasic
photo = AUI::PictureLoad("holiday.jpg")
AUI::ImageCreate(view, 20, 20, 300, 200, photo)
AUI::ObjectFree(photo)                       ; the control continues to show it
```

- **Size:** A photo is shown as large as fits into the area without distorting it. When it is reduced, every pixel counts, so fine patterns do not shimmer. If it fits exactly, every pixel stays as it is.
- **Memory:** Every pixel takes four bytes, so a photo with 24 million pixels takes 96 MB. A program that shows many small previews should reduce them first with `ResizeImage()` and use `PictureFromImage`.
- **Limits:** More than 64 million pixels or files of 1 GB and more give `#ErrorCode_PictureTooBig`. Broken and truncated files give `#ErrorCode_InvalidPicture`, missing ones `#ErrorCode_FileNotFound`.
- **Rotation:** If a JPEG or TIFF states how the camera was held, the photo comes out upright. In PNG this information is ignored.
- **Ignored** are color profiles and all further images in GIF and TIFF. Formats such as WebP or HEIC only work if Windows can read them on that computer; they are not guaranteed.

### PictureLoad

`Result.i = AUI::PictureLoad(file.s)`

Reads a photo or another picture from a file: PNG, JPEG, BMP, TIFF or GIF, the first image in it. It works wherever a picture from SVG does. Phone photos come out upright, transparent areas stay transparent.

**Returns:** handle, free it with ObjectFree(), or 0 on error

```purebasic
photo = AUI::PictureLoad("holiday.jpg")
If photo = 0
  Debug "Not loaded, error code " + Str(AUI::LastError())
EndIf
```

### PictureFromImage

`Result.i = AUI::PictureFromImage(image.i)`

Turns a PureBasic image into a picture for AsmUI, for example after CatchImage() or when the program has drawn it itself, in that case only after StopDrawing(). It is a copy, FreeImage() may follow.

**Parameters:** image = ImageID() of an image. With 32 bits its alpha channel applies; if that is 0 everywhere, the image counts as opaque

**Returns:** handle, free it with ObjectFree(), or 0 on error

```purebasic
colors = CreateImage(#PB_Any, 256, 40)           ; a gradient the program draws itself
If StartDrawing(ImageOutput(colors))
  For x = 0 To 255
    Line(x, 0, 1, 40, RGB(x, 0, 255 - x))
  Next
  StopDrawing()
EndIf
picture = AUI::PictureFromImage(ImageID(colors))
FreeImage(colors)                                ; AsmUI has a copy
AUI::ImageCreate(view, 20, 20, 256, 40, picture)
AUI::ObjectFree(picture)
```

### PictureWidth

`Result.f = AUI::PictureWidth(picture.i)`

Width of a photo in pixels; for an SVG the width stated in it, in pixels at 100 % scaling.

**Returns:** width, or 0 on error

```purebasic
AUI::ImageCreate(view, 20, 20, AUI::PictureWidth(picture), AUI::PictureHeight(picture), picture) ; in original size
```

### PictureHeight

`Result.f = AUI::PictureHeight(picture.i)`

Height of a photo in pixels; for an SVG the height stated in it, in pixels at 100 % scaling.

**Returns:** height, or 0 on error

```purebasic
; 300 wide and just high enough to leave nothing empty
AUI::ImageCreate(view, 20, 20, 300, 300 * AUI::PictureHeight(picture) / AUI::PictureWidth(picture), picture)
```

## Pictures from SVG

AsmUI reads SVG files and draws them sharply at any size, as a control of their own or as an icon in a button. The reader is in `AsmUI_Svg.pbi`. Include this file instead of `AsmUI.pbi`; it makes the program about 350 KB larger.

```purebasic
XIncludeFile "AsmUI\AsmUI_Svg.pbi"

picture = AUISvg::Load("save.svg")
AUI::ImageCreate(view, 20, 20, 64, 64, picture)
AUI::ControlSetPicture(button, picture)
AUI::ObjectFree(picture)                     ; both controls continue to show it
```

To embed the SVG in the program, `AUISvg::Parse(PeekS(?Picture, ?PictureEnd - ?Picture, #PB_UTF8 | #PB_ByteLength))` reads a file included with `IncludeBinary`.

Supported are all basic shapes and paths, groups, `use` and `symbol`, `transform`, `viewBox`, fills and strokes including dashed ones, opacity, linear and radial gradients, rectangular clipping and simple rules in `<style>`. Embedded images, filters, masks, patterns and markers are not drawn. As in a browser, of `symbol` and an inner `svg` only what lies within their area is visible, except with `overflow="visible"`. If they are rotated at an angle, the smallest upright rectangle around them applies, and `Report()` lists `gedrehter Ausschnitt` (rotated clipping). Self-defined abbreviations (`<!ENTITY name "...">`) work in attributes; in the text of a drawing they remain as `&name;`.

**SVG from unknown sources** may be as broken as it likes: whatever does not work returns 0 and an error code. Too large, too deeply nested or too complex means `#ErrorCode_PictureTooBig`. A small file can still take long, because with `use` and dash patterns a few characters describe thousands of shapes. If you open files from strangers, expect that a deliberately malicious one can hold up the window: a few seconds while reading, longer when drawing in a large area. With the debugger on, reading takes several times as long.

**Dashed lines** follow `stroke-dasharray`, `stroke-dashoffset` and `pathLength`. A line stays solid if its pattern is invalid or has more than 128 lengths, in which case `Report()` lists it, and if more than 65,536 dashes and gaps would result.

**Text** in the drawing becomes a shape like any other: rotation, gradients and strokes work. Font family, size, weight, italic, `letter-spacing`, `text-anchor`, `dominant-baseline`, `tspan` with its own position and `text-decoration` for lines under, over and through the text are applied. Please note:

- If the font is missing on the computer and among those from `FontFromMemory`, the next one from `font-family` appears, otherwise Segoe UI. The text then has a different width, and `Report()` names the font.
- Fonts embedded in the SVG, text on a path and automatic wrapping are not supported.
- Lines on text are placed where the font specifies. Dotted, wavy and double ones appear as a single line; a custom thickness or offset does not apply. `Report()` lists both.
- Very small type looks slightly softer than that of a label.
- Screen readers do not read the text of a picture. `AUI::ControlSetAccessibleName` states its meaning. This is different in the background of a GUI, see "GUI from SVG".

### Theme colors in SVG

A color in the drawing can come from the theme. It then changes with light and dark, with custom colors and with the high contrast of Windows, in pictures, icons and GUIs. One file is thus enough for all themes.

| Name | Color |
|---|---|
| `theme-background` | background of the view |
| `theme-surface` | surface of buttons and cards |
| `theme-field` | background of input fields and lists |
| `theme-text` | text |
| `theme-border` | borders and lines |
| `theme-accent` | accent color |
| `theme-accent-text` | text on the accent color |
| `theme-disabled-text` | text of disabled controls |

These are the same colors as for `ThemeGetColor`. There are two notations, both for fills, strokes and gradients:

- **As a swatch in the drawing program.** In Inkscape, choose the type "Swatch" under "Fill and Stroke" and name the swatch `theme-accent`. Its color applies in the drawing program, in AsmUI that of the theme applies. In general terms, this is a gradient with only one color whose `id` or label has this name.
- **By hand as a variable:** `fill="var(--theme-accent, #0067c0)"`. The second color applies in browsers. Inkscape shows such fills in black but keeps the value when saving.

```xml
<rect width="560" height="60" fill="var(--theme-accent, #0067c0)"/>
<text x="20" y="38" fill="var(--theme-accent-text, #fff)">Settings</text>
```

`AUISvg::Report()` lists a misspelled name as `Farbe --theme-akzent` (Farbe = color). What applies with high contrast is described under "High contrast". Examples are `examples\English\SvgForm.pb` with swatches and `examples\English\SvgTabs.pb` with variables.

### AUISvg::Load

`Result.i = AUISvg::Load(file$)`

Reads a picture from an SVG file of at most 16 MB.

**Returns:** handle of the picture, or 0 on error

```purebasic
logo = AUISvg::Load("logo.svg")
If logo = 0
  Debug "Not loaded, error code " + Str(AUI::LastError())
EndIf
```

### AUISvg::Parse

`Result.i = AUISvg::Parse(svg$)`

Reads a picture from a text containing the SVG.

**Returns:** handle of the picture, or 0 on error

```purebasic
check = AUISvg::Parse("<svg viewBox='0 0 16 16'><path d='M3 8l4 4 6-8' fill='none' stroke='currentColor' stroke-width='2'/></svg>")
apply = AUI::ButtonCreate(view, 20, 20, 150, 40, "Apply")
AUI::ControlSetPicture(apply, check)
AUI::ObjectFree(check)
```

### AUISvg::Report

`Text.s = AUISvg::Report()`

Lists what is not supported in the SVG read last, one line each with a count, for example `filter: 2` or `Schrift Frutiger: 1` (Schrift = font), for a GUI also questionable names such as `doppelter Name button-save: 1` (duplicate name). The messages are in German. Empty means: there is nothing to report. After 1000 different lines, `weitere` (more) counts the rest.

```purebasic
logo = AUISvg::Load("logo.svg")
If AUISvg::Report() <> ""
  Debug "Missing in the picture:" + #LF$ + AUISvg::Report()
EndIf
```

## GUI from SVG

A complete form can be designed in Inkscape, Figma or another drawing program. For each control there is a rectangle or group in it whose name says what it becomes. Everything without such a name stays a picture and lies underneath as the background.

```xml
<svg xmlns="http://www.w3.org/2000/svg" width="420" height="200">
  <rect id="back-card-lrtb" x="10" y="10" width="400" height="180" rx="8" fill="#fff"/>
  <text id="label-name" x="30" y="50">Name</text>
  <rect id="field-name-lr" x="100" y="30" width="290" height="30"/>
  <g id="button-save-rb"><rect x="270" y="140" width="120" height="34"/><text>Save</text></g>
</svg>
```

```purebasic
XIncludeFile "AsmUI\AsmUI_Svg.pbi"

gui = AUISvg::GuiLoad(view, "form.svg")
AUI::LayoutFill(gui, 0)                      ; grows with the view
save = AUISvg::GuiControl(gui, "button-save")
name      = AUISvg::GuiControl(gui, "field-name")
```

The name consists of the kind, a name of your own and optionally the edges: `button-save-rb`. In Inkscape this is the label or the ID in the object properties, in Figma the name of the layer (switch on the "id" attribute when exporting). Upper and lower case do not matter.

| Name | Result |
|---|---|
| `label-…` | Label. It may also be a text directly, then it takes its place |
| `button-…` | Button |
| `checkbox-…`, `switch-…` | Check box, switch |
| `option-color-red` | Radio button. All with the same middle part, here `option-color-`, belong to one group |
| `field-…`, `password-…`, `readonly-…` | Text field, password field, read-only field |
| `editor-…` | Editor; the program sets several lines with `ControlSetText` |
| `number-…` | Number field from 0 to 100 |
| `slider-…`, `knob-…`, `progress-…` | Slider, knob, progress bar from 0 to 100 |
| `list-…`, `combo-…` | List, combo box; the program adds the items with `ListAdd` |
| `table-…` | Table; the program adds the columns with `TableAddColumn` |
| `menubar-…` | Menu bar; the program adds the menus with `MenuAddSub` |
| `group-…` | Group frame with the controls that lie in this group of the drawing |
| `tabs-…`, inside it `page-…` | Tabs and their pages |
| `scroll-…` | Scroll area |
| `image-…` | Image control showing exactly this part of the drawing |
| `back-…` | stays background but follows the size, see Edges |

`ControlSetRange` changes the range 0 to 100.

**Edges.** The letters at the end say what something sticks to when the GUI becomes larger than the design: `l` left, `r` right, `t` top, `b` bottom. So `lr` becomes wider, `rb` stays in the bottom right corner, and without letters it is the top left. A shape `back-…-lr` becomes wider without distorting round corners or lines; for a group this applies to everything in it, including controls without edges of their own. Text in it does not become wider: it moves with the edge on whose side it is; across the middle it stays centered. Nothing becomes smaller than the design, then only a section is visible.

**Containers.** Group frames, pages and scroll areas contain whatever has a name in their group of the drawing, each at the place where it is drawn. Containers may be nested. Everything without a name is only a placeholder: its area determines the size, it is not drawn. Whatever should be visible is named `image-…` or `back-…`. Inside a container, edges count to the edge of that container.

```xml
<g id="tabs-main-lrtb"><rect x="20" y="20" width="400" height="260"/>
  <g id="page-general"><title>General</title>
    <g id="group-customer"><rect x="36" y="70" width="180" height="90"/><text x="44" y="82">Customer</text>
      <rect id="field-name" x="48" y="106" width="150" height="30"/></g></g>
  <g id="page-display" display="none"><title>Display</title>
    <g id="option-color-red"><rect x="36" y="70" width="120" height="24"/><text>Red</text></g>
    <g id="option-color-blue"><rect x="36" y="98" width="120" height="24"/><text>Blue</text></g></g>
</g>
```

The pages lie on top of each other in the drawing, preferably as layers. They count even if their layer is currently hidden. The tabs themselves are 36 high, the page starts below. In a scroll area the content may extend beyond the bottom of the area; keep 14 free on the right for the bar. A clip (`clip-path`) must not surround the controls, it cuts them off.

**Caption.** The title of the element applies (`<title>`, in Inkscape in the object properties), otherwise the text in the group, for frames and pages the first one that does not belong to a control inside. For text field, read-only field and editor it is the content. Controls draw themselves: only the area of a placeholder counts, not its color or font. A label made from a text is exactly as wide as that text. If the program is to enter a longer text later, better use a rectangle.

**Name for screen readers.** A description (`<desc>`, in Inkscape in the object properties) works like `AUI::ControlSetAccessibleName`. For controls without a caption of their own the title is enough. This is only necessary if no name results by itself, see "Accessibility".

**Text in the background.** Whatever is a `<text>` without a name of its own in the drawing is read by screen readers at its place, even if the background follows the size. There is nothing to do for this. Please note:

- It does not name a field. If the text belongs to an input field, put it in a label: `label-…` directly before the field.
- What nobody sees is not read: hidden text, text entirely outside the drawing or entirely behind a button, input field, list, table, combo box or menu bar, and characters from symbol fonts.
- Text converted to paths is no longer text. Figma exports type this way as long as "Outline text" is on.
- Text in `image-…` belongs to the picture, whose title or description applies there.
- After 2,000 texts it stops, and `Report()` lists the rest.
- With high contrast, text in fixed colors disappears from the screen but is still read.

**Order.** The Tab key follows the order in the file, that is, the layer list from bottom to top. The background always lies below all controls.

`AUISvg::Report()` lists duplicate, incomplete and presumably misspelled names. Of several identical names, only the first control is created, even if they are in different containers. Hidden elements yield no control, except pages. Complete examples are `examples\English\SvgForm.pb` and `examples\English\SvgTabs.pb`.

The handle behaves like that of a row or column: `LayoutFill`, `LayoutAdd` into another layout and `ControlResize` work; it does not accept items of its own. `AUI::ObjectFree` removes the GUI with all controls in it.

### AUISvg::GuiLoad

`Result.i = AUISvg::GuiLoad(view, file$)`

Creates all controls from an SVG file of at most 16 MB. They are initially at the top left, as large as in the design. If something fails, nothing is left behind.

**Returns:** handle of the GUI, or 0 on error

```purebasic
gui = AUISvg::GuiLoad(view, "form.svg")
If gui
  AUI::LayoutFill(gui, 0)                        ; grows with the view
EndIf
```

### AUISvg::GuiParse

`Result.i = AUISvg::GuiParse(view, svg$)`

Like `GuiLoad`, but from a text containing the SVG.

**Returns:** handle of the GUI, or 0 on error

```purebasic
gui = AUISvg::GuiParse(view, PeekS(?Form, ?FormEnd - ?Form, #PB_UTF8 | #PB_ByteLength))

DataSection
  Form: : IncludeBinary "form.svg" : FormEnd:
EndDataSection
```

### AUISvg::GuiControl

`Result.i = AUISvg::GuiControl(gui, name$)`

Finds a control by kind and name without the edges, for example `"button-save"`.

**Returns:** handle of the control, or 0 on error. `AUI::#ErrorCode_NameNotFound` means: there is none with this name.

```purebasic
save = AUISvg::GuiControl(gui, "button-save")
name = AUISvg::GuiControl(gui, "field-name")
AUI::ControlFocus(name)
```

### AUISvg::GuiWidth

`Result.l = AUISvg::GuiWidth(gui)`

Width of the design in logical units, for example as the minimum width of the window.

**Returns:** width, or 0 on error

```purebasic
WindowBounds(0, AUISvg::GuiWidth(gui), AUISvg::GuiHeight(gui), #PB_Ignore, #PB_Ignore)   ; not smaller than the design
```

### AUISvg::GuiHeight

`Result.l = AUISvg::GuiHeight(gui)`

Height of the design in logical units.

**Returns:** height, or 0 on error

```purebasic
ResizeWindow(0, #PB_Ignore, #PB_Ignore, AUISvg::GuiWidth(gui), AUISvg::GuiHeight(gui))   ; as large as the design
```

## Rows and columns

A layout calculates the position and size of its controls. Zeros are then sufficient everywhere when creating them. Rows and columns can be nested. Setup is fastest if `LayoutFill` comes last.

```purebasic
page = AUI::ColumnCreate(view, 10)
row = AUI::RowCreate(view, 10)
AUI::LayoutAdd(row, AUI::LabelCreate(view, 0, 0, 0, 0, "Name", 0), 80, 0)    ; 80 wide
AUI::LayoutAdd(row, AUI::TextFieldCreate(view, 0, 0, 0, 0, ""), 100, 1)      ; the rest, at least 100
AUI::LayoutAdd(page, row, 30, 0)                                             ; 30 high
AUI::LayoutFill(page, 20)
```

When the window size changes, one `AUI::ViewResize()` is enough, preferably in a procedure called by `BindEvent(#PB_Event_SizeWindow, …)`: it then already runs while the user drags the edge. The tab order is the order in which the controls were created. The example `examples\English\Form.pb` has it ready to try.

### RowCreate

`Result.i = AUI::RowCreate(view.i, gap.l)`

Creates a row: its items stand side by side and are as high as the row. It then needs LayoutFill, LayoutAdd or ControlResize to get a place.

**Parameters:** gap = space between two items

**Returns:** handle, or 0 on error

```purebasic
row = AUI::RowCreate(view, 10)
AUI::LayoutAdd(row, AUI::ButtonCreate(view, 0, 0, 0, 0, "Yes"), 100, 0)
AUI::LayoutAdd(row, AUI::ButtonCreate(view, 0, 0, 0, 0, "No"), 100, 0)
AUI::ControlResize(row, 20, 20, 210, 34)
```

### ColumnCreate

`Result.i = AUI::ColumnCreate(view.i, gap.l)`

Creates a column: its items stand one below the other and are as wide as the column. Otherwise like RowCreate.

**Returns:** handle, or 0 on error

```purebasic
page = AUI::ColumnCreate(view, 10)
AUI::LayoutAdd(page, AUI::TextFieldCreate(view, 0, 0, 0, 0, ""), 30, 0)    ; 30 high
AUI::LayoutAdd(page, AUI::ListCreate(view, 0, 0, 0, 0), 100, 1)            ; the rest, at least 100
AUI::LayoutFill(page, 20)
```

### LayoutAdd

`Result.l = AUI::LayoutAdd(layout.i, control.i, size.l, grow.l)`

Appends a control or another layout of the same view. From now on the layout determines its position and size. Hidden controls take no space.

**Parameters:** size = minimum width in a row, minimum height in a column; grow = share of the remaining space, 0 = fixed size. Both are limited to 0 to 65535.

**Returns:** 1, or 0 on error. AUI::#ErrorCode_LayoutConflict means: the control is already in a layout, belongs to a different view or a different scroll area, or the layout would contain itself or more than 32 levels.

```purebasic
row = AUI::RowCreate(view, 10)
AUI::LayoutAdd(row, AUI::LabelCreate(view, 0, 0, 0, 0, "Name", AUI::#Label_Left), 80, 0)     ; 80 wide
AUI::LayoutAdd(row, AUI::TextFieldCreate(view, 0, 0, 0, 0, ""), 100, 1)                      ; the rest
AUI::LayoutAdd(page, row, 30, 0)                                                             ; 30 high
```

### LayoutSpace

`Result.l = AUI::LayoutSpace(layout.i, size.l, grow.l)`

Appends an empty space, values as for LayoutAdd. LayoutSpace(row, 0, 1) pushes everything that follows to the right edge.

**Returns:** 1, or 0 on error

```purebasic
AUI::LayoutSpace(row, 0, 1)                      ; pushes the button to the right edge
AUI::LayoutAdd(row, AUI::ButtonCreate(view, 0, 0, 0, 0, "Close"), 120, 0)
```

### LayoutFill

`Result.l = AUI::LayoutFill(layout.i, margin.l)`

Lets a layout fill the whole view, also after every ViewResize. ControlResize ends this. If it is in a scroll area, it fills that area and grows taller if its items need more room: the scroll bar then appears.

**Parameters:** margin = margin on all four sides

**Returns:** 1, or 0 on error. AUI::#ErrorCode_LayoutConflict means: it is itself in a layout.

```purebasic
AUI::LayoutFill(page, 20)                        ; margin of 20 all around
```

## Light and dark theme

| Constant | Meaning |
|---|---|
| `#Theme_Light` | background like the windows of Windows |
| `#Theme_Dark` | light text on a dark background |
| `#Theme_System` | light or dark, as set in Windows for apps |

With `AUI::ThemeSet(AUI::#Theme_System)` the views are as light or dark as set in Windows for apps, and they also follow a change at runtime. Every view reports it with `#Event_Theme`; `EventData()` is then the view. The window around it belongs to the program. A small procedure adapts it:

```purebasic
Procedure Adapt()
  SetWindowColor(0, AUI::ThemeBackground())
  AUI::ThemeTitleBar(WindowID(0))
  SetGadgetColor(#List, #PB_Gadget_BackColor, AUI::ThemeGetColor(AUI::#Palette_Field))
  SetGadgetColor(#List, #PB_Gadget_FrontColor, AUI::ThemeGetColor(AUI::#Palette_Text))
EndProcedure

AUI::ThemeSet(AUI::#Theme_System)
Adapt()
; … and in the event loop:
If event = AUI::#Event And EventType() = AUI::#Event_Theme
  Adapt()
EndIf
```

Without `ThemeTitleBar` the title bar stays as it is. Not every PureBasic gadget can be colored: Windows always draws buttons and scroll bars light.

### Custom colors

| Constant | Meaning |
|---|---|
| `#Palette_Background` | background of the views |
| `#Palette_Surface` | surfaces, for example of buttons |
| `#Palette_Field` | text fields, lists, menus and tooltips |
| `#Palette_Text` | text |
| `#Palette_Border` | borders |
| `#Palette_Accent` | check marks, progress, selection and focus |
| `#Palette_AccentText` | text on the accent color, only for ThemeGetColor() |
| `#Palette_DisabledText` | disabled text, only for ThemeGetColor() |
| `#Palette_Default` | value for ThemeSetColor(): the color of AsmUI |
| `#Palette_System` | value for ThemeSetColor(): the accent color of Windows |

Six colors are enough for a palette of your own, AsmUI derives all others from them. Each theme has its own. If you only want to change the accent color, set only that one:

```purebasic
AUI::ThemeSetColor(AUI::#Theme_System, AUI::#Palette_Accent, RGB(16, 124, 16))          ; green in both themes
AUI::ThemeSetColor(AUI::#Theme_System, AUI::#Palette_Accent, AUI::#Palette_System)        ; or as in Windows
AUI::ThemeSetColor(AUI::#Theme_Dark, AUI::#Palette_Background, RGB(24, 26, 38))         ; dark blue background
If AUI::ThemeContrast(AUI::#Theme_Dark) < 4.5
  Debug "Not all text is well legible with these colors."
EndIf
```

AsmUI chooses the text on the accent color itself, black or white, so it is always legible. For this purpose the accent color of Windows is made slightly darker or lighter if necessary. An accent color of your own stays as it is. `ThemeContrast` does not check whether it stands out enough from the background, it only considers text.

### High contrast

When the user turns on high contrast in Windows, all views immediately show only its colors, whatever theme and custom colors are chosen. There is nothing to do for this. Every view reports the change with `#Event_Theme`; the procedure above then adapts the window too.

Pictures keep their fixed colors. Single-color icons are therefore best drawn with `currentColor`, then they follow the text. Theme colors always follow, see "Theme colors in SVG".

Of the drawn background of a GUI from SVG, only what uses theme colors or `currentColor` remains. Everything with fixed colors is dropped, otherwise the text on it might not be legible. Translucent parts become fully opaque, below 50 % opacity they are dropped, and of a gradient only the first color applies. Text on a surface therefore needs the matching color, on `theme-accent` that is `theme-accent-text`. Whatever must stay visible with fixed colors belongs in an `image-…`.

### ThemeSet

`Result.l = AUI::ThemeSet(theme.l)`

Switches all views to a different theme. After Init the light one applies. PureBasic windows and gadgets do not change with it, use ThemeBackground, ThemeGetColor and ThemeTitleBar for that. With #Theme_System the views also follow Windows later, each reports it with #Event_Theme. With high contrast the theme only becomes visible again when the user turns it off.

**Parameters:** theme = AUI::#Theme_Light, #Theme_Dark or #Theme_System, other values count as #Theme_Dark

**Returns:** 1, or 0 on error

```purebasic
AUI::ThemeSet(AUI::#Theme_System)                ; light or dark as in Windows
```

### ThemeGet

`Result.l = AUI::ThemeGet()`

**Returns:** the value from ThemeSet, or 0 on error. ThemeIsDark tells whether it is currently light or dark

```purebasic
AUI::ControlSetValue(item, Bool(AUI::ThemeGet() = AUI::#Theme_Dark))      ; check mark in the menu
```

### ThemeIsDark

`Result.l = AUI::ThemeIsDark()`

Do the views currently have a dark background? This also takes #Theme_System, custom colors and high contrast into account, for example to choose matching pictures.

**Returns:** 1 or 0, 0 on error

```purebasic
If AUI::ThemeIsDark()
  picture = AUISvg::Load("logo-light.svg")
Else
  picture = AUISvg::Load("logo.svg")
EndIf
AUI::ControlSetPicture(logo, picture)
AUI::ObjectFree(picture)
```

### ThemeBackground

`Result.l = AUI::ThemeBackground()`

Background color of the views, suitable for SetWindowColor() and SetGadgetColor(). It changes with ThemeSet and with #Event_Theme.

**Returns:** color as from RGB(), or 0 on error

```purebasic
SetWindowColor(0, AUI::ThemeBackground())        ; the window looks like the view
```

### ThemeGetColor

`Result.l = AUI::ThemeGetColor(index.l)`

A color the views currently draw with, suitable for SetGadgetColor(): this way PureBasic gadgets match the theme too. It changes with ThemeSet, ThemeSetColor and #Event_Theme.

**Parameters:** index = AUI::#Palette_Background to #Palette_DisabledText

**Returns:** color as from RGB(), or 0 on error

```purebasic
SetGadgetColor(2, #PB_Gadget_BackColor, AUI::ThemeGetColor(AUI::#Palette_Field))
SetGadgetColor(2, #PB_Gadget_FrontColor, AUI::ThemeGetColor(AUI::#Palette_Text))
```

### ThemeSetColor

`Result.l = AUI::ThemeSetColor(theme.l, index.l, color.l)`

Sets a color of the light or dark theme. AsmUI derives all dependent colors from it, such as the one under the mouse and the text on the accent color. With high contrast those of Windows still apply.

**Parameters:** theme = AUI::#Theme_Light or #Theme_Dark, both with #Theme_System; index = AUI::#Palette_Background to #Palette_Accent; color = color from RGB(), not from RGBA(), or #Palette_Default, for #Palette_Accent also #Palette_System. Other values for theme count as #Theme_Dark

**Returns:** 1, or 0 on error

```purebasic
AUI::ThemeSetColor(AUI::#Theme_System, AUI::#Palette_Accent, RGB(16, 124, 16))   ; green in both themes
```

### ThemeContrast

`Result.f = AUI::ThemeContrast(theme.l)`

The lowest contrast between text and background that occurs in a theme, from 1 (invisible) to 21 (black on white). Text is well legible from 4.5. Use it to check your own colors; the colors of AsmUI are above that. Disabled text does not count.

**Parameters:** theme = AUI::#Theme_Light or #Theme_Dark, with #Theme_System the lower value of both. Other values count as #Theme_Dark

**Returns:** contrast according to WCAG 2, or 0 on error

```purebasic
AUI::ThemeSetColor(AUI::#Theme_Light, AUI::#Palette_Text, RGB(90, 90, 90))
If AUI::ThemeContrast(AUI::#Theme_Light) < 4.5
  Debug "This text is hard to read."
EndIf
```

### ThemeTitleBar

`Result.l = AUI::ThemeTitleBar(window.i)`

Makes the title bar of a window light or dark to match the views. This applies until the next call, so call it again after ThemeSet and on #Event_Theme. AsmUI never changes a window by itself. Works from Windows 10 version 2004.

**Parameters:** window = WindowID()

**Returns:** 1, or 0 on error

```purebasic
AUI::ThemeSet(AUI::#Theme_Dark)
AUI::ThemeTitleBar(WindowID(0))
```

### ThemeHighContrast

`Result.l = AUI::ThemeHighContrast()`

Has the user turned on high contrast in Windows? All views then show only its colors. The program should adapt its own gadgets and pictures when #Event_Theme is sent.

**Returns:** 1 or 0, 0 on error

```purebasic
; in the event loop
If event = AUI::#Event And EventType() = AUI::#Event_Theme
  If AUI::ThemeHighContrast() : Debug "Only the colors of Windows apply now." : EndIf
EndIf
```

## Drag and drop

**Accepting.** `DropEnable` turns a control or the whole view into a target, for text, for files from Explorer or for both. While the user drags something over it, the target gets a frame; in lists, tables and texts a line shows the position, and at the edge it scrolls by itself. On release, `#Event_Drop` is sent:

```purebasic
AUI::DropEnable(list, AUI::#Drop_Files)
AUI::DropEnable(note, AUI::#Drop_Text)

; in the event loop
If event = AUI::#Event And EventType() = AUI::#Event_Drop
  Select EventData()
    Case list
      files$ = AUI::DropText()                                       ; full paths, separated by Chr(10)
      For i = CountString(files$, #LF$) + 1 To 1 Step -1
        AUI::ListInsert(list, AUI::DropIndex(), StringField(files$, i, #LF$))
      Next
    Case note
      AUI::TextFieldSelect(note, AUI::DropIndex(), 0)
      AUI::TextFieldReplace(note, AUI::DropText())
  EndSelect
EndIf
```

AsmUI inserts nothing itself, that is up to the program. What the Drop functions return is valid until the next drop or `DragStart`.

**Letting the user drag.** After `DragEnable` a list, table, image or label reports `#Event_Drag` as soon as the user drags it. With `DragStart` the program hands out the data, also to other programs. A custom control calls `DragStart` itself when the mouse button is down and the mouse moves.

```purebasic
AUI::DragEnable(list, #True)

; in the event loop
If event = AUI::#Event And EventType() = AUI::#Event_Drag
  row = AUI::ControlGetValue(list)
  result = AUI::DragStart(list, AUI::#Drop_Text, AUI::ListGetText(list, row), AUI::#Drag_Copy | AUI::#Drag_Move)
  If result = AUI::#Drag_Move And AUI::DropSource() = 0
    AUI::ListRemove(list, row)                                       ; another program has taken it
  EndIf
EndIf
```

If the data lands in your own program, `DropSource` tells where it came from. It is then best to let `#Event_Drop` do both, inserting and removing: it is sent only after `DragStart` has returned, and only there is it known where the row should go. Use `#Drop_Private` for data other programs cannot use, for example a number.

With Ctrl the user copies, with Shift they move, Escape cancels. Drag and drop does not work with the keyboard in Windows; the same task should therefore also be available in a menu or through keys.

Behind all this is OLE in Windows. In the main thread PureBasic has already switched it on. If AsmUI runs in another thread, that thread calls `OleInitialize_(0)` once before `DropEnable`, otherwise the error code is `#ErrorCode_System`.

| Constant | Meaning |
|---|---|
| `#Drop_Text` | text |
| `#Drop_Files` | files and folders |
| `#Drop_Private` | data for your own program only, others do not accept it |

| Constant | Meaning |
|---|---|
| `#Drag_None` | nothing, the user cancelled |
| `#Drag_Copy` | copy |
| `#Drag_Move` | move |

### DropEnable

`Result.l = AUI::DropEnable(target.i, formats.l)`

Turns a control or a whole view into a target for drag and drop. When the user drops something there, AUI::#Event_Drop is sent, EventData() is the target. What it was and where it should go is told by DropText, DropFormat, DropAction, DropSource, DropIndex, DropX and DropY. If several targets overlap, the topmost one that accepts the data counts. Disabled controls and read-only text fields accept nothing. Rows, columns, SVG GUIs and menus cannot be a target.

**Parameters:** target = control or view, formats = sum of AUI::#Drop_..., 0 = no longer a target

**Returns:** 1, or 0 on error

```purebasic
AUI::DropEnable(list, AUI::#Drop_Files | AUI::#Drop_Text)

; in the event loop
If event = AUI::#Event And EventType() = AUI::#Event_Drop And EventData() = list
  AUI::ListInsert(list, AUI::DropIndex(), StringField(AUI::DropText(), 1, #LF$))
EndIf
```

### DropFormat

`Result.l = AUI::DropFormat()`

Kind of the data dropped last.

**Returns:** AUI::#Drop_..., 0 = nothing dropped yet or error

```purebasic
If AUI::DropFormat() = AUI::#Drop_Files
  Debug "Files: " + AUI::DropText()
EndIf
```

### DropAction

`Result.l = AUI::DropAction()`

What the user wanted at the last drop. With Ctrl they copy, with Shift they move. Without a key, data from your own program is moved and data from outside is copied. Files from other programs are always copied.

**Returns:** AUI::#Drag_Copy or AUI::#Drag_Move, 0 = nothing dropped yet or error

```purebasic
If AUI::DropAction() = AUI::#Drag_Move
  AUI::ListRemove(list, row)                     ; moved: remove it at the old place
EndIf
```

### DropSource

`Result.i = AUI::DropSource()`

Where the data dropped last came from.

**Returns:** control or view from DragStart, 0 = from another program, nothing dropped yet or error

```purebasic
If AUI::DropSource() = list
  Debug "The user reorders the list."
EndIf
```

### DropIndex

`Result.l = AUI::DropIndex()`

Position where the data dropped last belongs. In a list and table it is the number of the row it should be placed before, at the end the number of rows. In a text field and editor it is the position in the text as for TextFieldSelect.

**Returns:** position starting at 0, -1 for all other targets; also -1 if nothing has been dropped yet or on error

```purebasic
AUI::TextFieldSelect(note, AUI::DropIndex(), 0)
AUI::TextFieldReplace(note, AUI::DropText())     ; insert text where it was dropped
```

### DropX

`Result.l = AUI::DropX()`

Horizontal position of the last drop. In a view, scroll area, group frame and page it is the position where a new control would be created there, otherwise it counts from the left edge of the control.

**Returns:** logical units, 0 = nothing dropped yet or error

```purebasic
AUI::LabelCreate(view, AUI::DropX(), AUI::DropY(), 200, 30, AUI::DropText(), 0)
```

### DropY

`Result.l = AUI::DropY()`

Vertical position of the last drop, see DropX.

**Returns:** logical units, 0 = nothing dropped yet or error

```purebasic
AUI::ButtonCreate(view, AUI::DropX(), AUI::DropY(), 100, 30, "Here")
```

### DragEnable

`Result.l = AUI::DragEnable(control.i, on.l)`

Lets the user drag something out of a list, table, image or label (on <> 0). As soon as they start, AUI::#Event_Drag is sent, EventData() is the control. The program answers with DragStart. In a list and table, dragging then no longer selects rows. A custom control does not need this function, it knows the mouse itself.

**Returns:** 1, or 0 on error

```purebasic
AUI::DragEnable(list, #True)

; in the event loop
If event = AUI::#Event And EventType() = AUI::#Event_Drag
  AUI::DragStart(EventData(), AUI::#Drop_Text, AUI::ControlGetText(EventData()), AUI::#Drag_Copy)
EndIf
```

### DragStart

`Result.l = AUI::DragStart(source.i, format.l, text.s, actions.l)`

Starts drag and drop and only returns when the user releases or cancels, for example with Escape. The right moment for it is AUI::#Event_Drag. If the mouse button is already up again, nothing happens. If a target in your own program received the data, DropSource() afterwards equals source, and AUI::#Event_Drop is still to come. Until it returns, neither a second DragStart nor Shutdown works. If source is freed, dragging is cancelled.

**Parameters:** source = control or view, format = AUI::#Drop_..., other values count as #Drop_Text, text = text, for #Drop_Files the full paths separated by Chr(10), actions = AUI::#Drag_Copy, #Drag_Move or the sum, what the user may do with it, other values count as the sum

**Returns:** AUI::#Drag_Copy, #Drag_Move or #Drag_None, also on error; LastError tells whether it was one

```purebasic
Select AUI::DragStart(picture, AUI::#Drop_Files, file$, AUI::#Drag_Copy | AUI::#Drag_Move)
  Case AUI::#Drag_Copy : Debug "copied"
  Case AUI::#Drag_Move : Debug "moved"
  Case AUI::#Drag_None : Debug "cancelled"
EndSelect
```

### DropText

`Text.s = AUI::DropText()`

Returns the text dropped last, for files their full paths separated by `Chr(10)`. It is empty if nothing has been dropped yet and on error.

```purebasic
files$ = AUI::DropText()
For i = 1 To CountString(files$, #LF$) + 1
  Debug StringField(files$, i, #LF$)             ; path of a file
Next
```

## Smooth transitions

```purebasic
AUI::AnimationEnable(#True)
```

After this, buttons, check boxes, switches, radio buttons, sliders, combo boxes and tabs fade between their colors instead of jumping, and switches and progress bars glide to the new value. This takes 150 milliseconds and applies to all views. Nothing else changes for the program: `ControlGetValue` knows the new value immediately, and events are sent as always.

If the user has turned off animations or turned on high contrast in Windows, everything still jumps as before. Drawing only happens while something moves; after that AsmUI again needs no CPU time. Custom controls do not fade by themselves. If they animate on their own, `AnimationIsActive` tells whether the user wants that.

### AnimationEnable

`Result.l = AUI::AnimationEnable(on.l)`

Turns smooth transitions on (on <> 0) or off, for all views. They are off after Init. Buttons, check boxes, switches, radio buttons, sliders, combo boxes and tabs then fade between their colors, switches and progress bars glide to the new value. What the functions return does not change: ControlGetValue() knows the new value immediately. If the user has turned off animations or turned on high contrast in Windows, there are none.

**Returns:** 1, or 0 on error

```purebasic
AUI::AnimationEnable(#True)                      ; once after AUI::Init()
```

### AnimationIsActive

`Result.l = AUI::AnimationIsActive()`

Are smooth transitions active? They must be turned on with AnimationEnable and permitted in Windows. The program's own animations can follow this.

**Returns:** 1 or 0, 0 on error

```purebasic
If AUI::AnimationIsActive()
  AddWindowTimer(0, 1, 20)                       ; the user wants to see motion
Else
  Debug "Show the finished image right away."
EndIf
```

## Custom controls

If a control is missing, the program draws it itself. AsmUI takes care of the rest: it lies in layouts and scroll areas like any other, is drawn sharply at any scaling, accepts the focus, supports all functions for controls from `ControlResize` to `ControlSetTooltip`, and screen readers read and operate it.

A procedure learns about everything that happens to the control. This one makes a rating with five dots out of it:

```purebasic
Procedure.l Rating(Control.i, *Info, Event.l, Value.l, X.f, Y.f)
  Protected i, color
  Select Event
    Case AUI::#Custom_Paint
      For i = 1 To 5
        color = AUI::ThemeGetColor(AUI::#Palette_Border)
        If i <= AUI::ControlGetValue(Control) : color = AUI::ThemeGetColor(AUI::#Palette_Accent) : EndIf
        AUI::PaintCircle(i * 24 - 12, Y / 2, 9, color, 0)
      Next
      AUI::PaintFocus()
    Case AUI::#Custom_MouseDown
      AUI::CustomChange(Control, X / 24 + 0.5)
      ProcedureReturn 1
  EndSelect
EndProcedure

stars = AUI::CustomCreate(view, 20, 20, 120, 30, "Rating", AUI::#Role_Slider, @Rating(), 0)
AUI::ControlSetRange(stars, 0, 5)
```

Nothing more is needed: the arrow keys, the focus and the `#Event_Change` report come from the role. A larger example is `examples\English\CustomControls.pb`.

| Constant | Meaning |
|---|---|
| `#Role_General` | accepts focus and input, operated only by the procedure |
| `#Role_Button` | mouse, Space and Enter report #Event_Click |
| `#Role_Switch` | mouse and Space toggle the value between 0 and 1 |
| `#Role_Slider` | value with a range, keys and mouse wheel work as for the slider |
| `#Role_Progress` | value with a range, display only without focus and mouse |
| `#Role_Image` | display only without focus and mouse |
| `#Role_Text` | display only without focus and mouse, text instead of a picture for screen readers |
| `#Role_List` | list with rows, the value is the selected row, -1 = none |

The procedure receives the handle, your own value `Info`, the message, and in addition what is stated with the message. For the mouse, `X` and `Y` are its position in the control. Like all sizes they count in units that grow with the scaling and with the zoom of the view.

| Constant | Meaning |
|---|---|
| `#Custom_Paint` | draw, X and Y are width and height |
| `#Custom_MouseDown` | left mouse button pressed |
| `#Custom_MouseMove` | mouse moved, Value = 1 while the button is down, otherwise 0 |
| `#Custom_MouseUp` | released, Value = 1 if the mouse is still over the control |
| `#Custom_MouseCancel` | sent instead of #Custom_MouseUp if something interfered |
| `#Custom_MouseWheel` | Value = rotation, 120 per notch, positive is up |
| `#Custom_KeyDown` | Value = key, for example #VK_LEFT |
| `#Custom_KeyUp` | likewise, even if the key was already pressed elsewhere |
| `#Custom_Char` | Value = typed character |
| `#Custom_Free` | the control has been freed, *Info may now go too |
| `#Custom_RightDown` | right mouse button pressed; #Custom_RightUp only follows on 1 |
| `#Custom_RightUp` | released, Value as for #Custom_MouseUp; #Custom_Menu follows on 0 |
| `#Custom_Menu` | context menu wanted: Value = 0 with the mouse, 1 with the keyboard |
| `#Custom_Row` | #Role_List only: what is in row Value? CustomRow() gives the answer |
| `#Custom_RowShow` | #Role_List only: row Value should be scrolled into the visible part |
| `#Custom_DoubleClick` | double click with the left button, sent after the second #Custom_MouseDown |

- **Right mouse button:** To open a context menu, `#Custom_Menu` is sufficient; this message also comes with the menu key and Shift+F10. If you want to drag something with the right button, return 1 for `#Custom_RightDown`: the mouse then belongs to the control until `#Custom_RightUp` or `#Custom_MouseCancel` is sent. `Value` of `#Custom_MouseMove` stays 0 meanwhile. If the procedure uses none of this, the program's window receives `#WM_CONTEXTMENU` as everywhere else.
- **Return value:** 1 means "handled". On 0 the control does what belongs to its role. If the role does not use the mouse wheel or key either, the area containing the control scrolls. With `#Role_Slider` the mouse wheel changes the value while the control has the focus.
- **Double click:** The second quick click at the same spot sends `#Custom_MouseDown` first and right after it `#Custom_DoubleClick`, then `#Custom_MouseUp`. Time and distance follow the Windows settings; the third click starts over. The return value does not matter here. If the double click is to act like the Enter key, `CustomClick` is enough.
- **Shift and Ctrl:** `GetKeyState_(#VK_SHIFT) & $8000` tells whether the key is down during input.
- **A tooltip for each spot:** Call `ControlSetTooltip` in `#Custom_MouseMove` when the mouse moves to another spot, with an empty text where there should be none. Do not call it on every movement: even the same text closes the tooltip that is showing. The roles that only display (`#Role_Progress`, `#Role_Image`, `#Role_Text`) receive no mouse input. `examples\English\CustomControls.pb` shows it with the color picker.
- **Your own data:** With `AllocateStructure()` every control gets its own, `Info` is the pointer to it. Free it with `FreeStructure(*Info)` on `#Custom_Free`: this message comes exactly once, even if the user just closes the window. The handle is no longer valid then.
- **Freeing:** The procedure may free any control, including its own, and even close the window. Only `Shutdown()` does not work there, the error code is then `#ErrorCode_Busy`.
- **Dialogs:** `MessageRequester()` and the file requesters also work in the procedure, a loop with `WaitWindowEvent()` does not: PureBasic does not allow that in any callback. The program therefore opens a dialog window of its own in its main loop, when the event of the control arrives there.

```purebasic
Case AUI::#Custom_Menu
  If Value : AUI::MenuShow(menu, Control) : Else : AUI::MenuShow(menu, 0) : EndIf ; with the mouse, at the mouse
  ProcedureReturn 1
```

### CustomCreate

`Result.i = AUI::CustomCreate(view.i, x.l, y.l, width.l, height.l, text.s, role.l, callback.i, info.i)`

Custom control. A procedure of the program learns about everything that happens to it: Procedure.l MyControl(Control.i, *Info, Event.l, Value.l, X.f, Y.f). Event is one of the constants AUI::#Custom_..., X and Y count in the same units as all sizes, from the top left corner of the control. If the procedure returns 1 for an input, that input is handled; on 0 the control does what belongs to its role, and otherwise mouse wheel and keys move the scroll area. Drawing only happens on #Custom_Paint, which is called automatically as soon as size, state, value, text or theme change. The procedure may call everything, even ObjectFree() for its own control, except Shutdown().

**Parameters:** text = name for screen readers, the control must draw it itself; role = AUI::#Role_..., other values count as #Role_General. With #Role_Slider and #Role_Progress the value goes from 0 to 100, ControlSetRange() changes that; callback = @MyControl(); info = any value or pointer, it is no longer needed on #Custom_Free. If CustomCreate fails, no #Custom_Free is sent

**Returns:** handle, or 0 on error

```purebasic
stars = AUI::CustomCreate(view, 20, 20, 120, 30, "Rating", AUI::#Role_Slider, @Rating(), 0)
AUI::ControlSetRange(stars, 0, 5)
```

### CustomInfo

`Result.i = AUI::CustomInfo(control.i)`

The value CustomCreate received as info. This is how your own functions find the data of a control.

**Returns:** info, or 0 on error

```purebasic
*record.Reading = AUI::CustomInfo(gauge)         ; the pointer from CustomCreate
*record\unit = "°C"
AUI::CustomRedraw(gauge)
```

### CustomRedraw

`Result.l = AUI::CustomRedraw(control.i)`

Has a custom control redrawn, for example because its data has changed. Several calls in a row cost nothing, it is drawn once afterwards. While it is drawing itself, the call has no effect.

**Returns:** 1, or 0 on error

```purebasic
temperature.f = 21.5                             ; new data that AsmUI knows nothing about
AUI::CustomRedraw(gauge)
```

### CustomState

`Result.l = AUI::CustomState(control.i)`

State of a custom control: AUI::#State_..., combined with |. When it changes, the control redraws by itself.

**Returns:** state, or 0 on error; LastError tells whether it was an error

```purebasic
; in #Custom_Paint
color = AUI::ThemeGetColor(AUI::#Palette_Border)
If AUI::CustomState(Control) & AUI::#State_Hover : color = AUI::ThemeGetColor(AUI::#Palette_Accent) : EndIf
```

### CustomWidth

`Result.l = AUI::CustomWidth(control.i)`

Width of a custom control, even if a layout determines it.

**Returns:** width, or 0 on error

```purebasic
; in #Custom_MouseDown: which of five equally wide columns is the mouse in?
column = X * 5 / AUI::CustomWidth(Control)
```

### CustomHeight

`Result.l = AUI::CustomHeight(control.i)`

Height of a custom control, otherwise like CustomWidth.

**Returns:** height, or 0 on error

```purebasic
; in #Custom_MouseDown: upper or lower half?
upper = Bool(Y < AUI::CustomHeight(Control) / 2)
```

### CustomClick

`Result.l = AUI::CustomClick(control.i)`

Reports #Event_Click as if the user had activated the control. With #Role_Switch the value toggles as on a real click, and #Event_Change is reported instead.

**Returns:** 1, or 0 on error

```purebasic
; with #Role_General in #Custom_KeyDown: Enter works like a click
If Value = #VK_RETURN
  AUI::CustomClick(Control)
  ProcedureReturn 1
EndIf
```

### CustomChange

`Result.l = AUI::CustomChange(control.i, value.l)`

The user has changed the value: limits it to the range, sets it and reports #Event_Change if it really differs. This works with #Role_Switch, #Role_Slider, #Role_Progress and #Role_List. ControlSetValue() sets it without an event.

**Returns:** 1, or 0 on error

```purebasic
; in #Custom_MouseDown: X from left to right yields 0 to 100
AUI::CustomChange(Control, X * 100 / AUI::CustomWidth(Control))
```

### CustomSetCursor

`Result.l = AUI::CustomSetCursor(control.i, cursor.l)`

Gives a custom control a different mouse pointer. It applies while the mouse is over the control or dragging with it, and changes immediately. When called in #Custom_MouseMove, every spot of the control can have its own.

**Parameters:** cursor = AUI::#Cursor_..., other values count as #Cursor_Arrow

**Returns:** 1, or 0 on error

```purebasic
; in #Custom_MouseMove: the right edge can be dragged
If X > AUI::CustomWidth(Control) - 5
  AUI::CustomSetCursor(Control, AUI::#Cursor_SizeX)
Else
  AUI::CustomSetCursor(Control, AUI::#Cursor_Arrow)
EndIf
```

### CustomSetCursorHandle

`Result.l = AUI::CustomSetCursorHandle(control.i, cursor.i)`

Like CustomSetCursor, but with a mouse pointer from Windows, for example from LoadCursor_(), LoadCursorFromFile_() or CreateCursor_(). It still belongs to the program and must exist as long as the control uses it. CustomSetCursor replaces it again. If it is invalid or already destroyed, the arrow appears.

**Parameters:** cursor = handle from Windows (HCURSOR), 0 = arrow

**Returns:** 1, or 0 on error

```purebasic
AUI::CustomSetCursorHandle(Control, LoadCursor_(0, #IDC_UPARROW))   ; a pointer that #Cursor_... does not offer
```

### CustomSetRowCount

`Result.l = AUI::CustomSetRowCount(control.i, count.l)`

Tells how many rows a custom control with #Role_List has, 0 at first. The program keeps what is in them: AsmUI asks for a row with #Custom_Row when a screen reader wants to know it. If only texts or the order have changed, a call with the same number lets a screen reader know. If the selected row no longer exists, none is selected afterwards. No event is sent for this.

**Parameters:** count = number of rows, at most 4194304, negative numbers count as 0

**Returns:** 1, or 0 on error

```purebasic
count + 1
song(count - 1) = "Now at the very bottom"
AUI::CustomSetRowCount(playlist, count)
AUI::CustomRedraw(playlist)
```

### CustomRow

`Result.l = AUI::CustomRow(text.s, x.f, y.f, width.f, height.f)`

Answers #Custom_Row, so it only works in the procedure of a custom control while it receives this message. The position counts as for PaintBox. It must also be right for rows that are not visible at the moment, and then lies above or below the control: this is how a screen reader finds the row under the mouse. For this the rows must lie one below the other in order; they may differ in height.

**Parameters:** text = what a screen reader reads out for this row; x to height = its position from the top left corner of the control. On a second call the new answer counts

**Returns:** 1, or 0 on error

```purebasic
; in #Custom_Row: rows that are 40 units high each
AUI::CustomRow(song(Value), 0, Value * 40 - scroll, AUI::CustomWidth(Control), 40)
```

| Constant | Meaning |
|---|---|
| `#State_Hover` | the mouse is over it |
| `#State_Pressed` | pressed, with the mouse or Space |
| `#State_Focused` | has the keyboard focus |
| `#State_Disabled` | disabled |

| Constant | Meaning |
|---|---|
| `#Cursor_Arrow` | arrow, as it is initially |
| `#Cursor_Hand` | hand as over a link |
| `#Cursor_Text` | line as in a text field |
| `#Cursor_Cross` | crosshair |
| `#Cursor_SizeX` | horizontal double arrow |
| `#Cursor_SizeY` | vertical double arrow |
| `#Cursor_Move` | arrows in all four directions |
| `#Cursor_Forbidden` | not possible here |
| `#Cursor_Wait` | please wait |
| `#Cursor_Help` | arrow with question mark |

### Lists and texts

`#Role_List` is for a list that does not exist yet: a playlist with pictures, or rows of different heights. The program draws the rows, scrolls them and keeps their data. AsmUI only knows their number from `CustomSetRowCount` and the selected row, which is the value of the control. When a screen reader wants to know what is in a row, AsmUI asks the procedure with `#Custom_Row`:

```purebasic
Global Dim song.s(99999), count, scroll.f          ; scroll = how far it is scrolled down

Procedure.l Playlist(Control.i, *Info, Event.l, Value.l, X.f, Y.f)
  Protected row, color
  Select Event
    Case AUI::#Custom_Paint
      For row = Int(scroll / 40) To count - 1
        If row * 40 >= scroll + Y : Break : EndIf
        color = AUI::ThemeGetColor(AUI::#Palette_Text)
        If row = AUI::ControlGetValue(Control) : color = AUI::ThemeGetColor(AUI::#Palette_Accent) : EndIf
        AUI::PaintText(12, row * 40 - scroll, X - 24, 40, song(row), color, 0, 0)
      Next
      AUI::PaintFocus()
    Case AUI::#Custom_Row                          ; What is in row Value, and where is it?
      AUI::CustomRow(song(Value), 0, Value * 40 - scroll, AUI::CustomWidth(Control), 40)
    Case AUI::#Custom_RowShow                      ; Row Value should be visible
      If Value * 40 < scroll : scroll = Value * 40 : EndIf
      If Value * 40 + 40 > scroll + AUI::CustomHeight(Control) : scroll = Value * 40 + 40 - AUI::CustomHeight(Control) : EndIf
      AUI::CustomRedraw(Control)
    Case AUI::#Custom_MouseDown
      row = Int((scroll + Y) / 40)
      If row < count : AUI::CustomChange(Control, row) : EndIf
      ProcedureReturn 1
  EndSelect
EndProcedure

playlist = AUI::CustomCreate(view, 20, 20, 300, 200, "Playlist", AUI::#Role_List, @Playlist(), 0)
AUI::CustomSetRowCount(playlist, count)
```

- **Keys:** Up, Down, Home and End select a row and report `#Event_Change`, Enter reports `#Event_Click`. `#Custom_RowShow` follows each time. The procedure handles Page Up and Page Down itself on `#Custom_KeyDown`, because only it knows how many rows are visible.
- **Screen readers** read, select, activate and scroll every row. Only rows that one is interested in are asked for: even 100,000 rows cost nothing, and without a screen reader `#Custom_Row` is never sent.
- **Answers:** On `#Custom_Row` only answer and change nothing. Without a call of `CustomRow` the row has no name and no position.
- **Changed data:** Call `CustomSetRowCount` after every change to the rows, even if their number stays the same. If they also have to be drawn differently, call `CustomRedraw` as well.

A larger example is `examples\English\CustomList.pb`, an address book with photos, your own fonts, a search field and zoom.

`#Role_Text` is for text that the program draws itself, for example a large clock or a ticker. A screen reader reads out the text of the control. `ControlSetText` keeps it up to date, and with `ControlSetAccessibleLive` the screen reader announces every change by itself. Without text the control counts as decoration and is skipped.

### Drawing

The following functions only work while the procedure receives `#Custom_Paint`, otherwise the error code is `#ErrorCode_NotPainting`. It starts on an empty area each time, through which the background of the view shows. AsmUI remembers what it draws: when scrolling or when another window moves aside, it is not called again. If data changes that AsmUI knows nothing about, `CustomRedraw` helps. While drawing, the control should change neither text nor value, because it would draw again afterwards.

Colors are best taken from `ThemeGetColor`, then the control matches the light and dark theme and high contrast. `RGBA(r, g, b, 128)` draws half transparent. An opacity of 0 counts as `RGB()`, that is, opaque.

Rectangles and straight lines lie on whole pixels, everything else is antialiased.

```purebasic
; a slice of pie from the top to the first quarter, with a border
AUI::PathMove(50, 50)
AUI::PathArc(50, 50, 40, 0, 90)
AUI::PathClose()
AUI::PathFill(RGB(0, 103, 192))
AUI::PathStroke(RGB(255, 255, 255), 2)
```

### PaintBox

`Result.l = AUI::PaintBox(x.f, y.f, width.f, height.f, color.l, radius.f, line.f)`

Draws a rectangle. All paint and path functions only work in the procedure of a custom control while it receives #Custom_Paint, see CustomCreate. Whatever extends beyond the control is not visible.

**Parameters:** x to height as for controls, from the top left corner of the custom control; color = color from RGB(), with RGBA() also half transparent, only opacity 0 counts as opaque; radius = round corners or 0; line = thickness of an inward border, 0 = filled

**Returns:** 1, or 0 on error

```purebasic
AUI::PaintBox(0, 0, X, Y, AUI::ThemeGetColor(AUI::#Palette_Surface), 6, 0)   ; area with round corners
AUI::PaintBox(0, 0, X, Y, AUI::ThemeGetColor(AUI::#Palette_Border), 6, 1)    ; frame around it
```

### PaintCircle

`Result.l = AUI::PaintCircle(x.f, y.f, radius.f, color.l, line.f)`

Draws a circle.

**Parameters:** x, y = center, color as for PaintBox, line = thickness of an inward border, 0 = filled

**Returns:** 1, or 0 on error

```purebasic
AUI::PaintCircle(X / 2, Y / 2, 10, RGB(196, 43, 28), 0)                      ; red dot in the center
AUI::PaintCircle(X / 2, Y / 2, 14, RGB(196, 43, 28), 2)                      ; ring around it
```

### PaintLine

`Result.l = AUI::PaintLine(x1.f, y1.f, x2.f, y2.f, color.l, width.f)`

Draws a straight line. Horizontal and vertical ones lie on whole pixels, so they are always sharp.

**Parameters:** x1, y1, x2, y2 = start and end, color as for PaintBox, width = thickness

**Returns:** 1, or 0 on error

```purebasic
AUI::PaintLine(0, Y - 1, X, Y - 1, AUI::ThemeGetColor(AUI::#Palette_Border), 1)
```

### PaintSetFont

`Result.l = AUI::PaintSetFont(font.i)`

From now on PaintText and PaintTextWidth use this font, until the next call or until #Custom_Paint ends. The next time it starts with the font of the controls again. #Text_Bold takes precedence over the weight of the font.

**Parameters:** font = handle from FontCreate, 0 = the font of the controls again

**Returns:** 1, or 0 on error

```purebasic
AUI::PaintSetFont(font)                          ; for example from FontCreate("Georgia", 700, 0, AUI::#Font_Italic)
AUI::PaintText(0, 0, X, 30, "Titel", AUI::ThemeGetColor(AUI::#Palette_Text), 0, 22)
AUI::PaintSetFont(0)                             ; from here on as in the controls again
AUI::PaintText(0, 32, X, 20, "Name of the artist", AUI::ThemeGetColor(AUI::#Palette_Text), 0, 0)
```

### PaintText

`Result.l = AUI::PaintText(x.f, y.f, width.f, height.f, text.s, color.l, flags.l, size.f)`

Draws text in the font of the controls or the one from PaintSetFont. If it is too long for its box, it ends with "…".

**Parameters:** x to height = box, color as for PaintBox, flags = AUI::#Text_..., size = font size in the same units as the sizes, 0 = as for the controls (12)

**Returns:** 1, or 0 on error

```purebasic
AUI::PaintText(0, 0, X, Y, Str(AUI::ControlGetValue(Control)) + " %", AUI::ThemeGetColor(AUI::#Palette_Text), AUI::#Text_Center | AUI::#Text_Bold, 0)
```

### PaintTextWidth

`Result.f = AUI::PaintTextWidth(text.s, flags.l, size.f)`

Width of a single-line text as PaintText draws it.

**Parameters:** size and flags as for PaintText, of flags only AUI::#Text_Bold counts

**Returns:** width, or 0 on error

```purebasic
; a badge as wide as its text
columnWidth.f = AUI::PaintTextWidth("New", AUI::#Text_Bold, 10) + 12
AUI::PaintBox(0, 0, columnWidth, 18, AUI::ThemeGetColor(AUI::#Palette_Accent), 9, 0)
AUI::PaintText(0, 0, columnWidth, 18, "New", AUI::ThemeGetColor(AUI::#Palette_AccentText), AUI::#Text_Center | AUI::#Text_Bold, 10)
```

### PaintPicture

`Result.l = AUI::PaintPicture(x.f, y.f, width.f, height.f, picture.i, color.l, alpha.l)`

Draws a picture as large as fits the box, centered and without distortion.

**Parameters:** picture = handle from PictureLoad(), PictureFromImage(), AUISvg::Load() or AUISvg::Parse(), it may be freed afterwards; color = color for shapes with currentColor; alpha = opacity from 0 to 255

**Returns:** 1, or 0 on error

```purebasic
AUI::PaintPicture(4, 4, 24, 24, picture, AUI::ThemeGetColor(AUI::#Palette_Text), 255)
```

### PaintFocus

`Result.l = AUI::PaintFocus()`

Draws the focus frame around the whole control if it has the focus and the keyboard was used last. All controls do it this way; the call is best placed at the end.

**Returns:** 1, or 0 on error

```purebasic
AUI::PaintFocus()                                ; last
```

### PaintClip

`Result.l = AUI::PaintClip(x.f, y.f, width.f, height.f)`

From now on only what lies in this rectangle is visible. The next call replaces it; with the size of the control the whole area applies again.

**Returns:** 1, or 0 on error

```purebasic
AUI::PaintClip(0, 0, X / 2, Y)                   ; fill only the left half
AUI::PaintCircle(X / 2, Y / 2, Y / 2, RGB(0, 103, 192), 0)
AUI::PaintClip(0, 0, X, Y)                       ; everything again
```

| Constant | Meaning |
|---|---|
| `#Text_Left` | left-aligned |
| `#Text_Right` | right-aligned |
| `#Text_Center` | centered |
| `#Text_Top` | top, otherwise vertically centered |
| `#Text_Bottom` | bottom |
| `#Text_Wrap` | multi-line |
| `#Text_Bold` | bold |

### PathMove

`Result.l = AUI::PathMove(x.f, y.f)`

Starts a line or area at a point. A path may consist of several such parts. It is only drawn with PathFill and PathStroke; whatever follows starts a new one.

**Returns:** 1, or 0 on error

```purebasic
; an arrow pointing down
AUI::PathMove(4, 6)
AUI::PathLine(8, 10)
AUI::PathLine(12, 6)
AUI::PathStroke(AUI::ThemeGetColor(AUI::#Palette_Text), 1.5)
```

### PathLine

`Result.l = AUI::PathLine(x.f, y.f)`

Straight line from the last point to here. At the very start it works like PathMove.

**Returns:** 1, or 0 on error

```purebasic
; a triangle
AUI::PathMove(10, 0)
AUI::PathLine(20, 18)
AUI::PathLine(0, 18)
AUI::PathFill(RGB(255, 185, 0))
```

### PathCurve

`Result.l = AUI::PathCurve(x1.f, y1.f, x2.f, y2.f, x.f, y.f)`

Bézier curve from the last point to x, y.

**Parameters:** x1, y1 and x2, y2 = control points at the start and at the end

**Returns:** 1, or 0 on error

```purebasic
; a wave across the whole width
AUI::PathMove(0, Y / 2)
AUI::PathCurve(X / 3, 0, X * 2 / 3, Y, X, Y / 2)
AUI::PathStroke(AUI::ThemeGetColor(AUI::#Palette_Accent), 2)
```

### PathArc

`Result.l = AUI::PathArc(x.f, y.f, radius.f, start.f, sweep.f)`

Circular arc. If the part already has a start, a straight line leads to the arc: PathMove to the center, PathArc and PathClose make a slice of pie.

**Parameters:** x, y = center; start = angle in degrees, 0 is up, 90 right; sweep = length in degrees, negative is counterclockwise, at most a full circle

**Returns:** 1, or 0 on error

```purebasic
; a slice of pie from the top to the first quarter
AUI::PathMove(50, 50)
AUI::PathArc(50, 50, 40, 0, 90)
AUI::PathClose()
AUI::PathFill(RGB(0, 103, 192))
```

### PathClose

`Result.l = AUI::PathClose()`

Closes the part with a straight line to its start.

**Returns:** 1, or 0 on error

```purebasic
; a rectangle of four lines, PathClose draws the last one
AUI::PathMove(2, 2) : AUI::PathLine(30, 2) : AUI::PathLine(30, 20) : AUI::PathLine(2, 20)
AUI::PathClose()
AUI::PathStroke(RGB(0, 0, 0), 1)
```

### PathFill

`Result.l = AUI::PathFill(color.l)`

Fills the path. Open parts count as closed.

**Parameters:** color as for PaintBox, after PathGradient the start of the gradient

**Returns:** 1, or 0 on error

```purebasic
AUI::PathArc(20, 20, 16, 0, 360)
AUI::PathArc(20, 20, 8, 0, -360)                 ; the other way round: a hole remains
AUI::PathFill(RGBA(0, 103, 192, 128))            ; half transparent
```

### PathStroke

`Result.l = AUI::PathStroke(color.l, width.f)`

Draws the path as a line with round corners and ends. Dashes from PathDash have straight ends.

**Parameters:** color as for PaintBox, after PathGradient the start of the gradient; width = thickness

**Returns:** 1, or 0 on error

```purebasic
; an arc as on a speedometer, depending on the value
AUI::PathArc(40, 40, 32, -120, 240 * AUI::ControlGetValue(Control) / 100)
AUI::PathStroke(AUI::ThemeGetColor(AUI::#Palette_Accent), 5)
```

**Gradients and dashes** belong to the path like its lines and come before `PathFill` or `PathStroke`. A gradient applies to the next of these two calls, a dash pattern to the next `PathStroke`. After that it is used up.

```purebasic
; an area that fades out towards the bottom, with a dashed border
AUI::PathMove(10, 60) : AUI::PathLine(40, 20) : AUI::PathLine(90, 60) : AUI::PathClose()
AUI::PathGradient(0, 20, 0, 60, RGBA(0, 103, 192, 1))
AUI::PathFill(RGB(0, 103, 192))
AUI::PathDash(6, 3, 0)
AUI::PathStroke(RGB(0, 62, 115), 2)
```

Because an opacity of 0 counts like `RGB()`, a gradient to transparent ends with an opacity of 1. It is not visible.

### PathGradient

`Result.l = AUI::PathGradient(x1.f, y1.f, x2.f, y2.f, color2.l)`

Gives the next PathFill or PathStroke a color gradient along a line. It starts with the color given there and ends with color2. Before and beyond, these two colors continue.

**Parameters:** x1, y1, x2, y2 = start and end of the line; color2 like color for PaintBox

**Returns:** 1, or 0 on error

```purebasic
; light at the top, dark at the bottom, over the whole area
AUI::PathMove(0, 0) : AUI::PathLine(X, 0) : AUI::PathLine(X, Y) : AUI::PathLine(0, Y)
AUI::PathGradient(0, 0, 0, Y, RGB(0, 62, 115))
AUI::PathFill(RGB(76, 194, 255))
```

### PathGradientRadial

`Result.l = AUI::PathGradientRadial(x.f, y.f, radius.f, color2.l)`

Like PathGradient, but from a center in all directions, for example for a highlight.

**Parameters:** x, y = center, where the color from PathFill or PathStroke applies; radius = distance from which color2 applies

**Returns:** 1, or 0 on error

```purebasic
; a ball with a highlight at the top left
AUI::PathArc(40, 40, 30, 0, 360)
AUI::PathGradientRadial(30, 28, 44, RGB(0, 62, 115))
AUI::PathFill(RGB(200, 235, 255))
```

### PathGradientColor

`Result.l = AUI::PathGradientColor(position.f, color.l)`

Another color within the gradient, any number of them in any order. Two at the same position make a sharp edge.

**Parameters:** position = place from 0 (start) to 1 (end), color as for PaintBox

**Returns:** 1, or 0 on error

```purebasic
; a bar from green through yellow to red
AUI::PathMove(0, Y / 2) : AUI::PathLine(X, Y / 2)
AUI::PathGradient(0, 0, X, 0, RGB(196, 43, 28))
AUI::PathGradientColor(0.6, RGB(255, 200, 0))
AUI::PathStroke(RGB(16, 124, 16), 10)
```

### PathDash

`Result.l = AUI::PathDash(dash.f, gap.f, offset.f)`

Draws the next PathStroke dashed. Several calls in a row make up one pattern, for example dash and dot. It starts anew in every part of the path.

**Parameters:** dash = length of the dashes, gap = of the gaps after them; dash 0 makes round dots as wide as the line, then all dashes have round ends; offset = how far the pattern already is at the start, otherwise 0. Changing it continuously makes the dashes move. With several calls the sum counts

**Returns:** 1, or 0 on error

```purebasic
; dash and dot alternating
AUI::PathMove(0, Y / 2) : AUI::PathLine(X, Y / 2)
AUI::PathDash(12, 4, 0)
AUI::PathDash(2, 4, 0)
AUI::PathStroke(AUI::ThemeGetColor(AUI::#Palette_Text), 2)
```

## Charts

Lines, bars and pies from series of numbers, optionally with a time axis and zoom. They are in `AsmUI_Chart.pbi`. If you need charts, include this file instead of `AsmUI.pbi`; it also works together with `AsmUI_Svg.pbi`.

```purebasic
XIncludeFile "AsmUI\AsmUI_Chart.pbi"

sales = AUIChart::Create(view, 20, 20, 400, 240, "Sales", AUIChart::#Type_Bar)
AUIChart::SeriesAdd(sales, "2025")                  ; series 0
AUIChart::SeriesAdd(sales, "2026")                  ; series 1
AUIChart::ValueAdd(sales, 0, 12.5)
AUIChart::ValueAdd(sales, 0, 14)
AUIChart::ValueAdd(sales, 1, 13)
AUIChart::ValueAdd(sales, 1, NaN())                 ; no value yet
AUIChart::LabelSet(sales, 0, "January")
AUIChart::LabelSet(sales, 1, "February")
AUIChart::FormatSet(sales, 1, "T€")
```

| Constant | Meaning |
|---|---|
| `AUIChart::#Type_Line` | lines |
| `AUIChart::#Type_Bar` | vertical bars, several series stand side by side |
| `AUIChart::#Type_Pie` | pie from one series |
| `AUIChart::#Type_BarStacked` | vertical bars, the series are stacked (since 1.1) |
| `AUIChart::#Type_BarHorizontal` | horizontal bars, the first position is at the top; good for long labels (since 1.1) |
| `AUIChart::#Type_BarHorizontalStacked` | horizontal bars, the series follow one another (since 1.1) |
| `AUIChart::#Color_Auto` | color from AsmUI, matching the light and dark theme and high contrast |

- **A control like any other:** layout, scroll area, `ControlResize`, `ControlEnable`, tooltip and `ObjectFree` work. `ControlSetText` changes the title. The chart sets its range and the name for screen readers itself, so `ControlSetRange` and `ControlSetAccessibleName` return `#ErrorCode_WrongType` here.
- **Reading values:** A box with the values of the position appears under the mouse. If the chart has the focus, the box moves with the arrow keys, Page Up and Page Down, Home and End. Screen readers read the same text that `ValueText` returns.
- **Event:** When the user goes to a different position with a click or key, `AUI::#Event_Change` is sent. `AUI::ControlGetValue` gives it, 0 is the first. `AUI::ControlSetValue` sets it.
- **Empty values** are `NaN()`. A line has a gap there, a bar is missing. Infinity and numbers above 1e300 also count as empty. In a pie, empty and negative values have no slice, but they are still read out.
- **Many values:** A series holds 4,194,304. If several share one unit, the image shows their lowest and highest value, so peaks are not lost. For many values at once, `SeriesSetValues` is fastest.
- **Stacked:** Positive values grow from zero in one direction, negative ones in the other. The end of a stack is thus the sum of its positive or its negative values.
- **Many series:** From the ninth on the colors repeat, with high contrast from the fifth. The box shows at most eight, `ValueText` lists all.
- Numbers appear with the separators set in Windows. Built-in texts such as "empty" are German or English, like the context menu of the text field.

**Time axis (since 1.1).** If measurements do not come at equal intervals, each position gets its time with `TimeSet` or `TimeSetValues`. This works for lines and bars. As soon as one position has a time, each lies where it belongs in time, and below the area there are round times, days, months or years, depending on what is visible. For horizontal bars, time runs from top to bottom and the times are on the left (since 1.2).

```purebasic
chart = AUIChart::Create(view, 20, 20, 400, 240, "Temperature", AUIChart::#Type_Line)
AUIChart::SeriesAdd(chart, "Basement")
position = AUIChart::ValueAdd(chart, 0, 17.5) - 1
AUIChart::TimeSet(chart, position, Date())
AUIChart::ZoomEnable(chart, #True)
```

- **Times** are seconds as from `Date()`, fractions work too. AsmUI shows them as they are, without time zone or daylight saving time.
- **Pauses** in the measurement are bridged by the line. If there should be a gap, put an empty value with a time in between.
- **Order:** Keys and screen readers go through the positions by number. If time jumps back, for instance at the end of daylight saving time, the line goes back too.
- **Without a time** a position is not visible in the image but can be read with keys and a screen reader.
- **Labels:** Without `LabelSet`, the box and `ValueText` state date and time as precisely as the times are. With `LabelSet` your own text appears there, the axis still shows times.
- **Bars** are at most as wide as the smallest distance between two times.

**Zoom (since 1.1).** A chart can show a section. A small bar at the edge then shows which part is visible. The program determines it with `ZoomSet`, the user only if `ZoomEnable` allows it:

| Input | Effect |
|---|---|
| Mouse wheel | zooms in and out at the mouse; if everything is already visible, turning backwards scrolls the area around the chart |
| Shift+mouse wheel, dragging with the mouse | moves the section |
| Plus and minus | zoom in and out around the position the user is on |
| 0 | shows everything again |

All values stay reachable: if the user goes to a position outside with keys or a screen reader, the section follows. The value axis does not change when zooming. If the section reaches the end and new values are added, it stays at the end.

**Pie (since 1.2).** With `ZoomEnable` the user can also zoom a pie, with the same input and up to fifty times. This makes narrow slices easy to hit. Dragging moves the pie in any direction, a small circle in the corner shows which part is visible, and the legend stays in place. This section has no first and last position, so `ZoomSet`, `ZoomFrom` and `ZoomTill` do not apply here. `Clear` and `ZoomEnable(chart, #False)` show the whole pie again.

**Event (since 1.2).** When the user changes what is visible with mouse or keyboard, `AUI::#Event_Zoom` is sent. This also applies when the section follows because the user goes past the edge with the arrow keys; `#Event_Change` is sent first in that case. `ZoomSet`, new values and `ControlSetValue` report nothing. This keeps two charts showing the same section:

```purebasic
If event = AUI::#Event And EventType() = AUI::#Event_Zoom And EventData() = chart
  AUIChart::ZoomSet(second, AUIChart::ZoomFrom(chart), AUIChart::ZoomTill(chart))
EndIf
```

### AUIChart::Create

`Result.i = AUIChart::Create(parent, x.l, y.l, width.l, height.l, title$, type.l)`

Creates an empty chart. In very low charts first the legend, then the labels and the title are omitted.

**Parameters:** parent = view or container in it; title$ = heading and name for screen readers; type = `#Type_…`, other values count as `#Type_Line`

**Returns:** handle, or 0 on error

```purebasic
sales = AUIChart::Create(view, 20, 20, 400, 240, "Sales", AUIChart::#Type_Bar)
AUIChart::SeriesAdd(sales, "2026")
AUIChart::ValueAdd(sales, 0, 12.5)
AUIChart::ValueAdd(sales, 0, 14)
```

### AUIChart::SeriesAdd

`Result.l = AUIChart::SeriesAdd(chart, name$, color.l = #Color_Auto)`

Adds an empty series. The first has the number 0. A pie has only one, a second results in `#ErrorCode_WrongType`.

**Parameters:** name$ = name in legend and box; color = color from `RGB()`

**Returns:** number of series afterwards, or 0 on error

```purebasic
AUIChart::SeriesAdd(sales, "North")                                ; series 0, color from AsmUI
AUIChart::SeriesAdd(sales, "South", RGB(16, 124, 16))              ; series 1, green
```

### AUIChart::SeriesSetValues

`Result.l = AUIChart::SeriesSetValues(chart, series.l, Array values.d(1))`

Replaces all values of a series with those of an array, from index 0 to its end.

**Returns:** 1, or 0 on error

```purebasic
Dim values.d(999)
For i = 0 To 999 : values(i) = Sin(i / 50) : Next
AUIChart::SeriesSetValues(chart, 0, values())
```

### AUIChart::SeriesSetColor

`Result.l = AUIChart::SeriesSetColor(chart, series.l, color.l)`

Changes the color of a series, for a pie that of a slice: `series` is then its number. With high contrast only the colors of Windows apply.

**Returns:** 1, or 0 on error

```purebasic
AUIChart::SeriesSetColor(sales, 0, RGB(196, 43, 28))
```

### AUIChart::ValueAdd

`Result.l = AUIChart::ValueAdd(chart, series.l, value.d)`

Appends a value to a series.

**Returns:** number of values in this series afterwards, or 0 on error

```purebasic
AUIChart::ValueAdd(chart, 0, 21.5)               ; appends a value to series 0
AUIChart::ValueAdd(chart, 0, NaN())              ; one is missing here
```

### AUIChart::ValueSet

`Result.l = AUIChart::ValueSet(chart, series.l, index.l, value.d)`

Changes a value. If the position lies beyond the end of the series, the series becomes longer, with empty values in between.

**Returns:** 1, or 0 on error

```purebasic
AUIChart::ValueSet(sales, 0, 1, 15.2)            ; the second value of the first series
```

### AUIChart::ValueGet

`Result.d = AUIChart::ValueGet(chart, series.l, index.l)`

**Returns:** value, `NaN()` if it is empty or on error. `AUI::LastError()` tells whether it was an error

```purebasic
value.d = AUIChart::ValueGet(sales, 0, 1)
If IsNaN(value) = 0
  Debug "Second value: " + StrD(value, 1)
EndIf
```

### AUIChart::ValueCount

`Result.l = AUIChart::ValueCount(chart)`

**Returns:** number of positions, that is the length of the longest series, or 0 on error

```purebasic
AUI::ControlSetValue(sales, AUIChart::ValueCount(sales) - 1)       ; the box shows the last position
```

### AUIChart::ValueText

`Text.s = AUIChart::ValueText(chart, index.l)`

All values of a position as text, for example `January: 2025 12.5 k€; 2026 13.0 k€`.

**Returns:** text, empty on error

```purebasic
; in the event loop: the user has gone to a different position
AUI::ControlSetText(status, AUIChart::ValueText(sales, AUI::ControlGetValue(sales)))
```

### AUIChart::LabelSet

`Result.l = AUIChart::LabelSet(chart, index.l, text$)`

Labels a position, for a pie a slice. Without text the number applies, counted from 1. Below the axis only as many are drawn as fit side by side.

**Returns:** 1, or 0 on error

```purebasic
AUIChart::LabelSet(sales, 0, "January")
AUIChart::LabelSet(sales, 1, "February")
```

### AUIChart::RangeSet

`Result.l = AUIChart::RangeSet(chart, minimum.d, maximum.d)`

Determines what the value axis shows. Values outside are cut off. If `maximum` is not greater than `minimum`, the axis adapts by itself again.

**Returns:** 1, or 0 on error

```purebasic
AUIChart::RangeSet(load, 0, 100)                 ; the axis always goes from 0 to 100
```

### AUIChart::FormatSet

`Result.l = AUIChart::FormatSet(chart, decimals.l, unit$)`

Determines how values appear.

**Parameters:** decimals = decimal places up to 12, -1 = as many as needed, at most six significant digits; unit$ = unit or empty. The tick labels on the axis always have as many places as they need

**Returns:** 1, or 0 on error

```purebasic
AUIChart::FormatSet(sales, 1, "T€")              ; for example 12.5 k€
```

### AUIChart::Clear

`Result.l = AUIChart::Clear(chart)`

Removes all series, labels, colors and times; everything is visible again afterwards. Title, range, format and `ZoomEnable` remain.

**Returns:** 1, or 0 on error

```purebasic
AUIChart::Clear(sales)                           ; empty, for new series
```

### AUIChart::TimeSet

`Result.l = AUIChart::TimeSet(chart, index.l, time.d)`

Gives a position its time, even before it has values. A pie results in `#ErrorCode_WrongType`, up to 1.1 horizontal bars too. Since 1.1.

**Parameters:** time = seconds as from `Date()`, from 1601 to 9999; `NaN()` and everything outside take the time away from the position again. If none has one any more, all lie at equal intervals again

**Returns:** 1, or 0 on error

```purebasic
position = AUIChart::ValueAdd(chart, 0, 21.5) - 1
AUIChart::TimeSet(chart, position, Date())       ; measured just now
```

### AUIChart::TimeSetValues

`Result.l = AUIChart::TimeSetValues(chart, Array times.d(1))`

Replaces all times with those of an array, from index 0 to its end. Since 1.1.

**Returns:** 1, or 0 on error

```purebasic
Dim times.d(6)
For i = 0 To 6 : times(i) = Date(2026, 12, 1 + i, 8, 0, 0) : Next
AUIChart::TimeSetValues(chart, times())          ; every day at 8 o'clock
```

### AUIChart::TimeGet

`Result.d = AUIChart::TimeGet(chart, index.l)`

Since 1.1.

**Returns:** time of a position, `NaN()` if it has none or on error. `AUI::LastError()` tells whether it was an error

```purebasic
time.d = AUIChart::TimeGet(chart, AUI::ControlGetValue(chart))
If IsNaN(time) = 0
  Debug FormatDate("%dd.%mm.%yyyy %hh:%ii", time)
EndIf
```

### AUIChart::ZoomEnable

`Result.l = AUIChart::ZoomEnable(chart, on.l)`

Allows the user to zoom with mouse and keyboard. It is off initially, because the mouse wheel over the chart then no longer scrolls the area around it. Switching it off keeps the section, only a pie is fully visible again afterwards. Since 1.1, for pies since 1.2.

**Returns:** 1, or 0 on error

```purebasic
AUIChart::ZoomEnable(chart, #True)               ; mouse wheel, dragging, plus, minus and 0
```

### AUIChart::ZoomSet

`Result.l = AUIChart::ZoomSet(chart, from.d, till.d)`

Shows only a part of the chart. The chart must already have values, otherwise the error code is `#ErrorCode_InvalidIndex`. A pie results in `#ErrorCode_WrongType`. Since 1.1.

**Parameters:** from, till = first and last position, 0 is the first; with a time axis, times instead. Whatever extends beyond is moved or shortened; the section never becomes smaller than one position or a hundredth of a second. If `till` is less than `from`, everything is visible again

**Returns:** 1, or 0 on error

```purebasic
last = AUIChart::ValueCount(chart) - 1
AUIChart::ZoomSet(chart, last - 49, last)        ; the last 50 values
```

### AUIChart::ZoomFrom

`Result.d = AUIChart::ZoomFrom(chart)`

Since 1.1.

**Returns:** start of what is visible, counted as for `ZoomSet`. If the user has moved the section, it often lies between two positions. 0 on error

```purebasic
; shows the same section in a second chart
AUIChart::ZoomSet(second, AUIChart::ZoomFrom(chart), AUIChart::ZoomTill(chart))
```

### AUIChart::ZoomTill

`Result.d = AUIChart::ZoomTill(chart)`

Since 1.1.

**Returns:** end of what is visible, otherwise like `ZoomFrom`

```purebasic
If AUIChart::ZoomTill(chart) = AUIChart::ValueCount(chart) - 1
  Debug "The end is visible"
EndIf
```

## Accessibility

Assistive tools such as screen readers read and operate all controls through UI Automation, the Windows interface for this. Nothing needs to be switched on. They learn the kind, name, state, value and position of every control and every item in lists, tables and menus, and they learn when focus, selection or value change. AsmUI reports what an assistive tool triggers with the same events as for mouse and keyboard. Of a password field they only learn that it is one and how many characters it holds.

Of a table they also learn row, column and header of every cell and what it is sorted by. They read a row as a whole, for example "Hammer; Group: Tools; Stock: 12". Triggering a header works like a click on it.

For lists, tables, scroll areas and editors they learn which part is visible and can move it. In long wrapped texts the position is estimated as for the scroll bar; start and end are always correct.

**Names.** A screen reader reads a name for every control. The first one that exists applies:

1. the one from `ControlSetAccessibleName`
2. its own caption; for text field and editor the content does not count
3. for text field, editor, number field, slider, knob, progress bar, list, table, combo box and custom controls with `#Role_Slider`, `#Role_Progress` or `#Role_List`, the label created immediately before
4. the tooltip

So you only have to take care of buttons that show nothing but an icon, of images, and of controls whose label is created elsewhere. An image without a name counts as decoration and is skipped. The program names the rows of a custom control with `#Role_List`, see `CustomRow`.

```purebasic
searchButton = AUI::ButtonCreate(view, 20, 20, 34, 34, "")
AUI::ControlSetPicture(searchButton, magnifier)
AUI::ControlSetAccessibleName(searchButton, "Search")
```

Whether everything has its name can be checked with Accessibility Insights from Microsoft or with Windows Narrator (Ctrl+Windows+Enter).

**Headings and landmarks.** Users of a screen reader like to jump from heading to heading or from region to region instead of hearing every control. In a window with several sections this is worthwhile, with three buttons it is not:

```purebasic
AUI::ControlSetAccessibleHeading(heading, 1)                       ; a label
AUI::ControlSetAccessibleLandmark(searchGroup, AUI::#Landmark_Search) ; a group frame
```

**Messages.** When the program changes a label, a screen reader notices but does not read it, because the user is elsewhere at that moment. With `ControlSetAccessibleLive` it does. The label must already exist when the message comes: it is best to create it empty or hidden.

```purebasic
AUI::ControlSetAccessibleLive(status, AUI::#Live_Polite)
AUI::ControlSetText(status, "Saved") ; is read out
```

### ControlSetAccessibleName

`Result.l = AUI::ControlSetAccessibleName(control.i, text.s)`

Gives a control a name for screen readers. This is only necessary if it does not result by itself, namely from its own caption, for text field, editor, number field, slider, knob, progress bar, list, table and combo box from the label created immediately before, and otherwise from the tooltip. It is not visible anywhere. Rows, columns and SVG GUIs have none, a chart names itself.

**Parameters:** text = name, empty = the automatic one again

**Returns:** 1, or 0 on error

```purebasic
AUI::ControlSetAccessibleName(searchButton, "Search") ; the button shows only a magnifying glass
```

### ControlSetAccessibleHeading

`Result.l = AUI::ControlSetAccessibleHeading(control.i, level.l)`

Makes a control, usually a label, a heading for screen readers. Their users jump from section to section with it. Nothing of this is visible.

**Parameters:** level = level 1 to 9, 1 is the topmost, 0 = no heading; anything else counts as the nearest permitted value

**Returns:** 1, or 0 on error

```purebasic
heading = AUI::LabelCreate(view, 20, 20, 300, 30, "Settings", AUI::#Label_Left)
AUI::ControlSetAccessibleHeading(heading, 1)
```

### ControlSetAccessibleLandmark

`Result.l = AUI::ControlSetAccessibleLandmark(control.i, landmark.l)`

Turns a group frame, a scroll area, the page of a tab or a whole view into a landmark that users of a screen reader can jump to directly. If there are several of the same kind, their name distinguishes them, see ControlSetAccessibleName. A view has none. Nothing of this is visible.

**Parameters:** control = control or view, landmark = AUI::#Landmark_..., other values count as #Landmark_None

**Returns:** 1, or 0 on error

```purebasic
filter = AUI::GroupCreate(view, 20, 20, 300, 140, "Filter")
AUI::ControlSetAccessibleLandmark(filter, AUI::#Landmark_Search)
```

### ControlSetAccessibleLive

`Result.l = AUI::ControlSetAccessibleLive(control.i, mode.l)`

Has screen readers read every change to the text of a control automatically, for example for a label with the progress of a task or an error message. This applies to ControlSetText and also when a hidden control appears. If the program sets the same text again, nothing happens. Used too often, it is annoying.

**Parameters:** mode = AUI::#Live_..., other values count as #Live_Off

**Returns:** 1, or 0 on error

```purebasic
status = AUI::LabelCreate(view, 20, 20, 300, 24, "", AUI::#Label_Left)
AUI::ControlSetAccessibleLive(status, AUI::#Live_Polite)
AUI::ControlSetText(status, "Saved")             ; a screen reader reads this
```

| Constant | Meaning |
|---|---|
| `#Landmark_None` | no landmark |
| `#Landmark_Main` | main part, only one per window |
| `#Landmark_Navigation` | navigation |
| `#Landmark_Search` | search |
| `#Landmark_Form` | form |
| `#Landmark_Region` | another one, described by its name |

| Constant | Meaning |
|---|---|
| `#Live_Off` | read only on request |
| `#Live_Polite` | read as soon as the screen reader has finished its sentence |
| `#Live_Assertive` | immediately, only for urgent matters |

## Keyboard

| Control | Keys |
|---|---|
| all | Tab and Shift+Tab move to the next or previous control, then gadget |
| Tabs | Left and Right, Home, End; Ctrl+Tab, Ctrl+Shift+Tab and Ctrl+Page Up and Page Down switch from any control inside |
| Tabs with `TabsSetClosable` | Del on the tab; Ctrl+F4 from any control inside |
| Tabs with `TabsSetMovable` | Ctrl+Shift+Left and Right on the tab; Ctrl+Shift+Page Up and Page Down from any control inside |
| Button | Space, Enter |
| Button, check box, radio button, switch, label | Alt+letter, if `ViewSetAccessKeys` turns it on |
| Check box, switch | Space |
| Radio button | arrows select within the group, Space; Tab stops only once in each group |
| Slider, knob | arrows, Page Up and Page Down, Home, End |
| Custom controls | with `#Role_Button`, `#Role_Switch` and `#Role_Slider` like button, switch and slider; with `#Role_List` Up, Down, Home, End and Enter; otherwise whatever their procedure provides |
| Chart | like slider: from position to position; for horizontal bars, Down and Page Down go down; with `ZoomEnable` also plus, minus and 0 |
| Number field | Up and Down, Page Up and Page Down; Enter accepts the typed number; otherwise like text field |
| List | arrows, Page Up and Page Down, Home, End; typing jumps to the item starting with it |
| List with multiple selection | in addition Shift for a range, Ctrl to move without selecting, Ctrl+Space toggles, Ctrl+A selects all |
| Table | like list, the first column is searched; Left and Right scroll horizontally |
| ComboBox | the same keys as list; Space, F4 and Alt+arrow open it, Enter, Tab and F4 accept, Escape discards |
| Menu | arrows, Home, End; underlined letter, otherwise first letter; Enter and Space choose; Right opens a submenu, Left and Escape close it |
| Menu bar | Alt or F10 enters and leaves, Alt+letter opens a menu; inside, Left and Right go to the next, Down and Enter open, Escape leaves it |
| Scroll area | arrows, also left and right if it scrolls horizontally, Page Up and Page Down, Home and End, if the control inside does not need them itself |
| Text field | arrows, Home, End, by word with Ctrl, selecting with Shift; Ctrl+A, C, X, V, Z, Y; menu key |
| Editor | in addition Up and Down, by paragraph with Ctrl, Page Up and Page Down; Home and End apply to the row, with Ctrl to the text; Ctrl+Tab inserts a tab character, except inside tabs |

**Mouse wheel.** Slider, knob, number field and a closed combo box change their value when they have the focus and the mouse is over them. Without the focus, the area containing them scrolls, so nobody changes anything by accident while scrolling. With Ctrl it changes the zoom of the whole view if the program allows it with `ViewEnableZoom`. Otherwise the window of the program receives it.

**Alt+letter.** In menus an `&` always works. For buttons and other captions the program turns it on per view:

```purebasic
AUI::ViewSetAccessKeys(view, #True)
AUI::LabelCreate(view, 20, 20, 80, 30, "&Name", AUI::#Label_Left)   ; Alt+N goes to the field after it
name = AUI::TextFieldCreate(view, 100, 20, 200, 30, "")
save = AUI::ButtonCreate(view, 100, 60, 200, 34, "&Save && close")               ; Alt+S, an & is visible
```

As in Windows, the letters are only underlined when the user presses Alt. `ControlGetText` returns the text with `&`, a screen reader the one without. If the program itself uses Alt+letter with `AddKeyboardShortcut`, that takes precedence.

### ViewSetAccessKeys

`Result.l = AUI::ViewSetAccessKeys(view.i, on.l)`

Turns Alt+letter on (on <> 0) or off for a view. An & in the caption of buttons, check boxes, radio buttons, switches and labels then underlines the letter or digit after it; "&Save", for example, reacts to Alt+S. For a label, the control after it gets the focus. && stands for an &. If several have the same letter, the focus cycles and nothing is triggered. A menu bar takes precedence. It is off initially, then & is an ordinary character.

**Returns:** 1, or 0 on error

```purebasic
AUI::ViewSetAccessKeys(view, #True)
save = AUI::ButtonCreate(view, 20, 20, 150, 40, "&Save")           ; Alt+S
```

## Other languages

The folder `dll` contains AsmUI as a DLL for Windows x64. It contains the same functions; PureBasic is not needed for it:

| File | Purpose |
|---|---|
| `asmui.dll` | belongs next to the finished program |
| `asmui.h`, `asmui.lib` | for C and C++ |
| `AsmUI.cs` | for C#, simply compile it along |
| `asmui_svg.dll` | only for pictures and GUIs from SVG, then belongs next to it |
| `asmui_svg.h`, `asmui_svg.lib`, `AsmUI_Svg.cs` | the same as above for `asmui_svg.dll` |

**Names.** `AUI::ButtonCreate()` becomes `AUI_ButtonCreate()` in C and `AUI.ButtonCreate()` in C#, `AUI::#Event_Click` becomes `AUI_Event_Click` and `AUI.Event_Click`. `AUISvg::Load()` is called `AUISvg_Load()` and `AUISvg.Load()`. Everything in this reference thus applies there too. If you use another language, translate the types like this:

| PureBasic | C | C# | Size |
|---|---|---|---|
| `.i` handle, window, pointer | `intptr_t` | `IntPtr` | 64 bits |
| `.l` number | `int32_t` | `int` | 32 bits |
| `.f` | `float` | `float` | 32 bits |
| `.s` text | `const wchar_t *` | `string` | UTF-16, null-terminated |

**Events** come through a callback instead of `WaitWindowEvent()`. AsmUI calls it as soon as the program's message loop gets its turn, never in the middle of a call. It may therefore do everything, including freeing controls, showing dialogs and calling `Shutdown()`:

```c
static void on_event(intptr_t window, int32_t event, intptr_t handle, intptr_t info)
{
    if (event == AUI_Event_Click && handle == button) AUI_ControlSetText(label, L"Clicked");
}

AUI_Init();
AUI_EventSetCallback(on_event, 0);                          /* again after every Init */
view = AUI_ViewCreate((intptr_t)window, 0, 0, 420, 200);
button = AUI_ButtonCreate(view, 20, 20, 150, 40, L"Apply");
```

`AUI_EventSetCallback(callback, info)` exists only in the DLL. `info` is any value that the callback gets back, 0 as `callback` switches it off. The result is 1, or 0 on error. The callback receives the window containing the view, the event and the handle. Wherever this reference says `EventType()` and `EventData()`, these two are meant.

It works the same way in C#:

```csharp
AUI.EventSetCallback(delegate(IntPtr window, int type, IntPtr handle, IntPtr info)
{
    if (type == AUI.Event_Click && handle == button) AUI.ControlSetText(label, "Clicked");
}, IntPtr.Zero);
```

**Pictures and GUIs from SVG** are read by `asmui_svg.dll`. Its handles are valid in `asmui.dll` and vice versa; the error code always comes from `AUI_LastError()`:

```c
#include "asmui_svg.h"                                      /* includes asmui.h */

icon = AUISvg_Load(L"save.svg");
AUI_ControlSetPicture(button, icon);
AUI_ObjectFree(icon);
gui = AUISvg_GuiLoad(view, L"form.svg");
save = AUISvg_GuiControl(gui, L"button-create");
AUI_LayoutFill(gui, 0);
```

- **Both DLLs must come from the same version.** Otherwise all functions of `asmui_svg.dll` return 0 and `AUI_LastError()` returns `AUI_ErrorCode_WrongVersion`. `asmui.dll` must keep its name for this.
- **The text of `AUISvg_Report()`** is valid in C until the next call to it, it is never `NULL`.
- **`asmui.dll` also exports names starting with `AUI_Private_`.** They belong to `asmui_svg.dll` and change without notice.

In addition, the following applies to both DLLs:

- **Texts:** In C, `ControlGetText`, `ListGetText`, `TableGetText` and `DropText` return a pointer to the text inside AsmUI. It is valid until the next change; copy it if you need it longer. On error it is `NULL`. In C# you always get a copy, on error an empty text.
- **Units:** AsmUI calculates in units that grow with the scaling. In a program that handles scaling itself, these are pixels times 96 divided by `GetDpiForWindow()`. The zoom of a view does not change that.
- **Custom controls** work too, `AUI_CustomProc` in `asmui.h` and `AUI.CustomProc` in `AsmUI.cs` show the parameters.
- **Exceptions:** In C++ and C#, no exception may escape from a callback, it must be caught before that.
- **Keys:** Loops with `IsDialogMessage()` need nothing else. Windows Forms otherwise keeps arrow keys and Enter for itself; the class `AsmView` in `examples\English\dll\AsmView.cs` changes that and can be used as it is.
- **Drag and drop:** In C, `OleInitialize(NULL)` must be called once before `DropEnable`. In Windows Forms, `[STAThread]` above `Main` together with `Application.OleRequired()` is enough.
- **Unloading:** `FreeLibrary()` leaves `asmui.dll` in memory until the program ends. A screen reader may still be using it. `asmui_svg.dll` really disappears, its pictures and GUIs remain.
- **Not included** are charts.

Complete examples are in `examples\English\dll`: `HelloWorld.c` and `HelloWorld.cs` with `asmui.dll` only, `SvgForm.c` and `SvgForm.cs` with a GUI from SVG.

## Limits of this version

- Custom controls have no input method for Chinese, Japanese or Korean.
- The user sorts tables with the mouse; for the keyboard, the program provides a button with `TableSort` if needed. Columns can be appended and hidden, but not reordered or removed. Only the program changes cells.
- Emoji appear in a single color, captions always run from left to right.
- The dark theme only changes views by itself. The program colors PureBasic gadgets as far as they allow it.
- Drag and drop transfers text and files, no images and no formatted text. In wide tables it only scrolls vertically while dragging.
- Charts exist only in PureBasic, not in the DLLs for other languages.
- In menus, the keyboard skips disabled items. Alt+letter does not exist for tabs and group frames.

### Not yet tested

Everything else in this reference has been tested on Windows 10 (22H2) with both compilers of PureBasic 6.50, both DLLs also with C# (.NET Framework 4.8), GCC and Visual C++. Still open:

- **Windows 11.** AsmUI uses nothing that does not exist there, but it has not run there yet.
- **A person using a screen reader.** The Windows interface through which all screen readers read and operate has been tested, with two different programs for it.
- **A real input method** for Chinese, Japanese or Korean. Support is built in and tested with simulated input.
- **Several monitors with different scaling.** Moving between them has only been simulated, the test computer is at 100 % everywhere.
- **A GUI designed in Figma or Illustrator** with text and named controls. Pictures from both programs have been tested, GUIs only from Inkscape.
- **Dragging with swapped mouse buttons.** `DragStart` respects the Windows setting, but it has not been tried out.
- **Both DLLs in WPF, in .NET 5 and later, and in further languages.**
- **Alt+Tab where the Tab key is only released after switching.**
