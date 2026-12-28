# Using AsmUI – short guide for AI assistants

For anyone who builds a program with AsmUI in PureBasic 6.50 x64 or converts a user interface to it. Read this file completely and only
search everything else for what you need. The source code of AsmUI is not needed for this.

## 1. What is where

Everything is in the same folder as this file.

| Question | Source |
|---|---|
| Which functions are there, which parameters? | `AsmUI.pbi`, around 380 short lines, may be read completely |
| What exactly does a function do? | `Reference.md`, over 4,000 lines, **never read it completely**: search for `### ButtonCreate` and read around 25 lines, for SVG and charts search for `### AUISvg::Load` |
| How does a topic work? | `Reference.md`, search for `^## ` and read only that section |
| SVG, charts | in the other two `.pbi` files search only for `Declare` |

Never guess functions and constants. What is not in the `.pbi` files does not exist.

## 2. Setting up

1. Copy the whole `AsmUI` folder into the project and change nothing in it. `AsmUI.pbi` and `asmui.obj` must be from the same version.
2. Include exactly what is needed: `AsmUI.pbi`, for SVG `AsmUI_Svg.pbi` (EXE around 350 KB larger), for charts `AsmUI_Chart.pbi`
   (around 135 KB). The last two include `AsmUI.pbi` themselves and also work together.
3. Compile with `/DPIAWARE`, otherwise the text is blurred at more than 100 % scaling.

```powershell
pbcompiler Program.pb /CHECK /QUIET                         # check only
pbcompiler Program.pb /DPIAWARE /QUIET /OUTPUT Program.exe  # build
```

No DLL has to be shipped. Save source files as UTF-8 with BOM, otherwise umlauts and other special characters come out wrong.

## 3. Basic structure

Compiles as it is and is the right start for every window:

```purebasic
EnableExplicit
XIncludeFile "AsmUI\AsmUI.pbi"

Global view, page

Procedure ResizeView()
  AUI::ViewResize(view, 0, 0, WindowWidth(0), WindowHeight(0))
EndProcedure

Procedure ShowTheme()                                 ; AsmUI does not color the window and title bar itself
  SetWindowColor(0, AUI::ThemeBackground())
  AUI::ThemeTitleBar(WindowID(0))
EndProcedure

Procedure AddField(title$, text$)                     ; one row: label and text field
  Protected row = AUI::RowCreate(view, 10), field
  AUI::LayoutAdd(row, AUI::LabelCreate(view, 0, 0, 0, 0, title$, AUI::#Label_Left), 80, 0)
  field = AUI::TextFieldCreate(view, 0, 0, 0, 0, text$)
  AUI::LayoutAdd(row, field, 100, 1)                  ; at least 100 wide, gets the remaining space
  AUI::LayoutAdd(page, row, 30, 0)                    ; 30 high
  ProcedureReturn field
EndProcedure

Define name, list, buttons, add

If AUI::Init() = 0
  MessageRequester("Error", "AsmUI does not start, error code " + Str(AUI::LastError()))
  End 1
EndIf
OpenWindow(0, 0, 0, 460, 320, "Demo", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered | #PB_Window_Invisible)
WindowBounds(0, 320, 240, #PB_Ignore, #PB_Ignore)
view = AUI::ViewCreate(WindowID(0), 0, 0, WindowWidth(0), WindowHeight(0))
page = AUI::ColumnCreate(view, 10)

name = AddField("Name", "")
list = AUI::ListCreate(view, 0, 0, 0, 0)
AUI::ControlSetAccessibleName(list, "Names")
AUI::LayoutAdd(page, list, 100, 1)
buttons = AUI::RowCreate(view, 10)
AUI::LayoutSpace(buttons, 0, 1)                       ; pushes the button to the right
add = AUI::ButtonCreate(view, 0, 0, 0, 0, "Add")
AUI::LayoutAdd(buttons, add, 120, 0)
AUI::LayoutAdd(page, buttons, 34, 0)
AUI::LayoutFill(page, 20)                             ; last, 20 = margin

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

## 4. Rules that are easy to break

- **Handles instead of numbers:** Every Create function returns a handle (`.i`), on error 0. `AUI::LastError()` gives the reason right after it.
  Do not mix handles with `#Gadget` numbers: `SetGadgetText` and `EventGadget` do not apply to AsmUI.
- **Events:** `WaitWindowEvent()` returns `AUI::#Event`, `EventType()` the kind, `EventData()` the handle, `EventWindow()` the window.
  Only what the user does is reported. Nothing comes after `ControlSetValue` and `ControlSetText`, so update dependent displays yourself.
- **Click or change:** `#Event_Click` comes from buttons, menu items and a double-click on a row. The selection in a list, table,
  combo box and tabs, check boxes, switches, sliders and text input report `#Event_Change`.
- **One thread:** All calls belong in the thread of `AUI::Init()`. Worker threads send their result to the main loop with `PostEvent()`
  and never call AsmUI themselves.
- **Parents:** The first argument of a Create function is the view, a scroll area, a group box or the page of a tab. A layout
  is never a parent, a control gets into it with `LayoutAdd`. Layout and control need the same parent.
- **`LayoutAdd(layout, control, size, grow)`:** `size` is the width in a row and the height in a column. `grow` 0 means fixed, otherwise the
  share of the remaining space. Usual heights: input fields 30, buttons 34, check boxes and switches 28.
- **Layouts cannot be hidden or disabled,** only the controls in them. Switch whole pages with tabs or several views.
- **Numbers:** Values are 32-bit integers. `NumberFieldSetDecimals` provides decimals, 19.95 is then the value 1995.
- **Lists and tables:** Rows and columns count from 0, -1 means no selection. `ListAdd` returns the new **count**, not the index. `#LF$`
  separates columns. The user can sort tables, so remember the ID of the record with `ListSetData`, never the row number.
- **Texts:** A line break in the editor is `#LF$`. A text field holds 32,767 characters, an editor 16 million. Use `EditorAppend` for logs.
- **Pictures:** After assigning a picture the program may free its handle with `ObjectFree`, the control keeps showing the picture.
- **Keys:** `"Open" + #TAB$ + "Ctrl+O"` in a menu only displays the key. `AddKeyboardShortcut()` makes it work.
- **Colors:** Take them from `ThemeGetColor`, not fixed ones, otherwise the dark theme and high contrast do not match.
- **Accessibility:** Create a label immediately before its field, then it names the field. Buttons with only an icon and fields without a label
  need `ControlSetAccessibleName`.
- **Several windows:** Each gets its own view, all events arrive in the same main loop.

## 5. Converting a WebView2 user interface

**Take stock first, then build.** Go through the HTML, CSS and JavaScript of the old project and make a table: page, element,
what it triggers, which PureBasic code is behind it. Tell the user what cannot be reproduced before any code is written. For the appearance,
what counts is how it is used, not the single pixel: AsmUI has its own controls and no CSS.

| On the web | In AsmUI |
|---|---|
| `<button>`, `<input type="checkbox">`, toggle | `ButtonCreate`, `CheckboxCreate`, `SwitchCreate` |
| `<input type="radio">` | `OptionCreate`, the last argument is the handle of the first one in the group |
| `<input type="text">`, `password`, `number`, `range` | `TextFieldCreate`, with `TextFieldSetPassword`, `NumberFieldCreate`, `SliderCreate` |
| `<textarea>`, log | `EditorCreate`, with `TextFieldSetReadOnly` |
| `<select>`, list, `<table>` | `ComboCreate`, `ListCreate`, `TableCreate` |
| `<progress>`, `<img>`, icons | `ProgressCreate`, `ImageCreate`, `ControlSetPicture` (SVG with `AUISvg::Load`) |
| Flexbox, `gap`, `padding`, `flex-grow` | `RowCreate`, `ColumnCreate`, gap as the second argument, `LayoutFill` with margin, `grow` |
| `overflow: auto`, cards, tabs | `ScrollAreaCreate`, `GroupCreate`, `TabsCreate` and `TabsAdd` |
| Context menu, menu bar, `title` | `MenuCreate` and `MenuShow`, `MenuBarCreate`, `ControlSetTooltip` |
| `@font-face` | `FontFromMemory` with a TTF or OTF, convert WOFF beforehand |
| Dark mode, CSS variables | `ThemeSet`, `ThemeSetColor` |
| `<canvas>`, special elements | `CustomCreate` with your own drawing procedure, first read "Custom controls" in the reference |
| `createLinearGradient`, `createRadialGradient`, `setLineDash` | in a custom control `PathGradient`, `PathGradientRadial`, `PathDash` before `PathFill` or `PathStroke` |
| `dblclick` | in a custom control `#Custom_DoubleClick`, in list and table `#Event_Click` |
| Ctrl+mouse wheel, browser zoom | `ViewEnableZoom`, `ViewSetZoom` |
| `offsetLeft`, `offsetWidth`, querying `display` | `ControlGetX`, `ControlGetWidth`, `ControlGetVisible` |
| `window.print`, screenshot | read "A view as a picture" in the reference |
| Chart.js and similar | `AUIChart::Create` |
| `alert`, `confirm`, file selection | `MessageRequester`, `OpenFileRequester`, `SaveFileRequester` |
| Modal dialog | a separate window with its own view, disable the other one with `DisableWindow` in the meantime |
| `setInterval`, `fetch` | `AddWindowTimer`, HTTP in PureBasic, long tasks in a thread with `PostEvent` |

**Not available:** displaying HTML, text with mixed formats, clickable links in text, video, tree view, calendar, color emoji,
editing cells directly in the table, right-to-left text. Alternatives: a PureBasic gadget next to the view (for example
`TreeGadget`, `DateGadget`), a custom control, or for real web content a `WebViewGadget` for this part only. View and gadget must
not overlap.

**Procedure:**

1. Keep the program logic in PureBasic and separate it from the bridge to the browser. Move logic that exists only in JavaScript to PureBasic.
2. Write one procedure per window that builds it and one per page that updates it. A callback from `BindWebViewCallback` becomes a branch in
   the event loop, a `WebViewExecuteScript` becomes a direct `ControlSetText`, `ListAdd` and so on. The JSON in between is no longer needed.
3. Convert page by page, compile and try it out after each one. Keep the old state until the user has accepted the new one.
4. Data in `localStorage`, `IndexedDB` or cookies is in the browser profile and not in PureBasic. Before removing it, clarify whether it has to
   be carried over.
5. At the end remove what nobody needs any more: HTML, CSS, JavaScript, loader DLL, check and installation of the WebView2 runtime.

## 6. Check before finishing

- Compiles with `EnableExplicit` turned on, the program starts, every control triggers the right thing.
- The window can be made larger and smaller without anything disappearing; the light and dark theme look right.
- Everything can be reached with Tab and the keyboard.
- `AUI::Shutdown()` returns 0. If something is missing on the screen, first check `AUI::LastError()` right after creating it.
- Distribution: include `LICENSE.txt` of AsmUI, with SVG also `THIRD-PARTY.txt`. Both are in the package and at
  https://github.com/deepbluemind74/AsmUI.
