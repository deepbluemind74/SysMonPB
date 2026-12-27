; Schriften. Ist die Schrift eines Designs auf dem Rechner vorhanden, wird sie benutzt. Fehlt sie, springt eine freie Schrift ein,
; die im Programm steckt und dieselben Maße hat, siehe Ordner assets\fonts. Installiert wird dabei nichts.
;   AsmUI zeichnet mit DirectWrite. Das kennt nur installierte Schriften, deshalb bekommt es die eingebauten in FontHook() untergeschoben
;   Die Hintergrundbilder entstehen mit VectorDrawing (GDI+), das sie gar nicht annimmt. Dort zeichnet FaceText() die Umrisse selbst
; Wird von SysMonPB.pb eingebunden, läuft im Hauptthread.

#FontForce = 0                            ; 1 = zum Testen: so tun, als wäre keine der Schriften vorhanden

Structure OWNFONT
  face.s                                  ; Name der eingebauten Schrift
  *normal : *normalEnd : *bold : *boldEnd
  missing.i                               ; 1 = die eigentliche Schrift gibt es hier nicht
  added.i                                 ; 1 = für GDI angemeldet
  *collection                             ; IDWriteFontCollection1 nur mit dieser Schrift
EndStructure

Structure DRAWFACE                            ; eine Schrift für VectorDrawing
  big.i                                   ; HFONT, #FaceEm hoch, 0 = eine installierte, die zeichnet PureBasic selbst
  ascent.i : height.i
EndStructure

#FaceEm = 2048

Prototype.l DW_Factory(type.l, *iid, *out)
Prototype.l DW_One(*this, a)
Prototype.l DW_Two(*this, a, b)
Prototype.l DW_File(*this, *factory, *font, size.l, *owner, *out)
Prototype.l DW_Format(*this, *family, *collection, weight.l, style.l, stretch.l, size.f, *locale, *out)
Prototype.l GDI_Index(dc, *text, count.l, *index, flags.l)
Prototype.i GDI_AddFont(*font, size.l, reserved, *count)

; Name einer Funktion für GetProcAddress_(), dort ohne Unicode
Procedure.i Ascii7(name.s)
  Static Dim text.b(63)
  PokeS(@text(), name, 63, #PB_Ascii)
  ProcedureReturn @text()
EndProcedure

Global NewMap gOwnFont.OWNFONT(), NewMap gFaceList.DRAWFACE(), *gFaceNow.DRAWFACE, gFaceSize.d, gFaceDC, gFontFound
Global *gDwFactory, *gDwLoader, gDwFormat.DW_Format

Macro DwCall(object, index)
  PeekI(PeekI(object) + (index) * SizeOf(Integer))
EndMacro

Procedure.l FontSeen(*font, *metric, type.l, param)
  gFontFound = 1
  ProcedureReturn 0
EndProcedure

Procedure FontInstalled(name.s)
  Protected f.LOGFONT, dc = GetDC_(0)
  gFontFound = 0 : f\lfCharSet = #DEFAULT_CHARSET : PokeS(@f\lfFaceName, name, 31)
  EnumFontFamiliesEx_(dc, @f, @FontSeen(), 0, 0) : ReleaseDC_(0, dc)
  ProcedureReturn Bool(gFontFound And #FontForce = 0)
EndProcedure

; ---------------------------------------------------------------- DirectWrite

; Die Nummern sind die Plätze der Funktionen in IDWriteFactory5, IDWriteInMemoryFontFileLoader und IDWriteFontSetBuilder1
Procedure FontCollection(*o.OWNFONT)
  Protected one.DW_One, two.DW_Two, load.DW_File, *file, *builder, *set, i, *from, *till, ok
  one = DwCall(*gDwFactory, 43) : If one(*gDwFactory, @*builder) Or *builder = 0 : ProcedureReturn : EndIf      ; CreateFontSetBuilder
  For i = 0 To 1
    *from = *o\normal : *till = *o\normalEnd : If i : *from = *o\bold : *till = *o\boldEnd : EndIf
    If *from = 0 : Continue : EndIf
    ; mit einem Besitzer legt DirectWrite keine Kopie an: Die Schrift steht ja ständig im Programm
    load = DwCall(*gDwLoader, 4) : *file = 0
    If load(*gDwLoader, *gDwFactory, *from, *till - *from, *gDwFactory, @*file) = 0 And *file
      one = DwCall(*builder, 7) : If one(*builder, *file) = 0 : ok = 1 : EndIf      ; AddFontFile
      one = DwCall(*file, 2) : one(*file, 0)                                      ; Release
    EndIf
  Next
  one = DwCall(*builder, 6)               ; CreateFontSet
  If ok And one(*builder, @*set) = 0 And *set
    two = DwCall(*gDwFactory, 37) : If two(*gDwFactory, *set, @*o\collection) : *o\collection = 0 : EndIf      ; CreateFontCollectionFromFontSet
    one = DwCall(*set, 2) : one(*set, 0)
  EndIf
  one = DwCall(*builder, 2) : one(*builder, 0)
EndProcedure

; steht an der Stelle von IDWriteFactory::CreateTextFormat
Procedure.l FontFormat(*this, *family, *collection, weight.l, style.l, stretch.l, size.f, *locale, *out)
  Protected *o.OWNFONT
  If *family And *collection = 0
    *o = FindMapElement(gOwnFont(), PeekS(*family))
    If *o And *o\missing
      If *o\collection = 0 : FontCollection(*o) : EndIf
      If *o\collection : *family = @*o\face : *collection = *o\collection : EndIf
    EndIf
  EndIf
  ProcedureReturn gDwFormat(*this, *family, *collection, weight, style, stretch, size, *locale, *out)
EndProcedure

; braucht Windows 10 ab Version 1703; davor nimmt Windows wie bisher irgendeine andere Schrift
Procedure FontHook()
  Protected dll = LoadLibrary_("dwrite.dll"), create.DW_Factory, one.DW_One, *slot, was.l
  If dll = 0 : ProcedureReturn : EndIf
  create = GetProcAddress_(dll, Ascii7("DWriteCreateFactory"))
  If create = 0 : ProcedureReturn : EndIf
  If create(0, ?IID_IDWriteFactory5, @*gDwFactory) Or *gDwFactory = 0 : ProcedureReturn : EndIf
  one = DwCall(*gDwFactory, 44) : If one(*gDwFactory, @*gDwLoader) Or *gDwLoader = 0 : ProcedureReturn : EndIf      ; CreateInMemoryFontFileLoader
  one = DwCall(*gDwFactory, 13) : If one(*gDwFactory, *gDwLoader) : ProcedureReturn : EndIf                         ; RegisterFontFileLoader
  *slot = PeekI(*gDwFactory) + 15 * SizeOf(Integer)
  If VirtualProtect_(*slot, SizeOf(Integer), #PAGE_READWRITE, @was)
    gDwFormat = PeekI(*slot) : PokeI(*slot, @FontFormat()) : VirtualProtect_(*slot, SizeOf(Integer), was, @was)
  EndIf
EndProcedure

; vor AUI::Init() aufrufen
Procedure FontStart()
  Protected name.s, missing
  Restore OwnFonts
  Repeat
    Read.s name : If name = "" : Break : EndIf
    AddMapElement(gOwnFont(), name)
    With gOwnFont()
      Read.s \face : Read.i \normal : Read.i \normalEnd : Read.i \bold : Read.i \boldEnd
      \missing = 1 - FontInstalled(name) : missing + \missing
    EndWith
  ForEver
  If missing : FontHook() : EndIf
EndProcedure

; ---------------------------------------------------------------- VectorDrawing

; wie LoadFont(#PB_Any, name, 12), nur auch für die eingebauten Schriften
Procedure FaceLoad(name.s, bold)
  Protected *o.OWNFONT = FindMapElement(gOwnFont(), name), font, add.GDI_AddFont, count.l, metric.TEXTMETRIC, before
  If *o And *o\missing
    If *o\added = 0
      add = GetProcAddress_(GetModuleHandle_("gdi32.dll"), Ascii7("AddFontMemResourceEx"))
      If add : add(*o\normal, *o\normalEnd - *o\normal, 0, @count) : If *o\bold : add(*o\bold, *o\boldEnd - *o\bold, 0, @count) : EndIf : EndIf
      *o\added = 1
    EndIf
    name = *o\face
  Else : *o = 0 : EndIf
  font = LoadFont(#PB_Any, name, 12, #PB_Font_Bold * Bool(bold)) : If font = 0 : ProcedureReturn 0 : EndIf
  AddMapElement(gFaceList(), Str(font))
  If *o
    If gFaceDC = 0 : gFaceDC = CreateCompatibleDC_(0) : EndIf
    gFaceList()\big = CreateFont_(-#FaceEm, 0, 0, 0, 400 + 300 * Bool(bold), 0, 0, 0, #DEFAULT_CHARSET, #OUT_TT_PRECIS, 0, 0, 0, @name)
    before = SelectObject_(gFaceDC, gFaceList()\big) : GetTextMetrics_(gFaceDC, @metric) : SelectObject_(gFaceDC, before)
    gFaceList()\ascent = metric\tmAscent : gFaceList()\height = metric\tmHeight
  EndIf
  ProcedureReturn font
EndProcedure

Procedure FaceFree(font)
  If FindMapElement(gFaceList(), Str(font))
    If *gFaceNow = @gFaceList() : *gFaceNow = 0 : EndIf
    If gFaceList()\big : DeleteObject_(gFaceList()\big) : EndIf
    DeleteMapElement(gFaceList())
  EndIf
  FreeFont(font)
EndProcedure

; wie VectorFont(), VectorTextWidth(), VectorTextHeight() und DrawVectorText()
Procedure FaceFont(font, size.d)
  *gFaceNow = FindMapElement(gFaceList(), Str(font)) : gFaceSize = size
  If *gFaceNow And *gFaceNow\big : ProcedureReturn : EndIf
  *gFaceNow = 0 : VectorFont(FontID(font), size)
EndProcedure

Procedure.d FaceWidth(text.s)
  Protected size.SIZE, before
  If *gFaceNow = 0 : ProcedureReturn VectorTextWidth(text) : EndIf
  before = SelectObject_(gFaceDC, *gFaceNow\big) : GetTextExtentPoint32_(gFaceDC, @text, Len(text), @size) : SelectObject_(gFaceDC, before)
  ProcedureReturn size\cx * gFaceSize / #FaceEm
EndProcedure

Procedure.d FaceHeight(text.s)
  If *gFaceNow = 0 : ProcedureReturn VectorTextHeight(text) : EndIf
  ProcedureReturn *gFaceNow\height * gFaceSize / #FaceEm
EndProcedure

Macro GlyphX(offset)
  x + PeekL(*p + offset) / 65536.0 * k
EndMacro
Macro GlyphY(offset)
  y - PeekL(*p + offset + 4) / 65536.0 * k
EndMacro

; Pfeil mit der Spitze bei x, y; high < 0 zeigt nach unten
Procedure FaceArrow(x.d, y.d, high.d)
  Protected w.d = Abs(high) * 0.32, t.d = Abs(high) * 0.07
  MovePathCursor(x, y) : AddPathLine(x + w, y + high * 0.45) : AddPathLine(x + t, y + high * 0.45) : AddPathLine(x + t, y + high)
  AddPathLine(x - t, y + high) : AddPathLine(x - t, y + high * 0.45) : AddPathLine(x - w, y + high * 0.45) : ClosePath()
EndProcedure

; malt ab der Stelle des Pfads in der laufenden Farbe
Procedure FaceText(text.s)
  Protected i, n, kind, before, bytes, size.SIZE, x.d, y.d, k.d = gFaceSize / #FaceEm, *data, *p, *shape, *end, glyph.GLYPHMETRICS, turn.MAT2, index.w, find.GDI_Index
  If *gFaceNow = 0 : DrawVectorText(text) : ProcedureReturn : EndIf
  x = PathCursorX() : y = PathCursorY() + *gFaceNow\ascent * k : turn\eM11\value = 1 : turn\eM22\value = 1
  find = GetProcAddress_(GetModuleHandle_("gdi32.dll"), Ascii7("GetGlyphIndicesW"))
  before = SelectObject_(gFaceDC, *gFaceNow\big)
  For i = 1 To Len(text)
    kind = Asc(Mid(text, i, 1))
    find(gFaceDC, @text + (i - 1) * SizeOf(Character), 1, @index, 1)
    If index = -1                         ; dieses Zeichen hat sie nicht: so breit wie in FaceWidth(), Pfeile selbst gezeichnet
      GetTextExtentPoint32_(gFaceDC, @text + (i - 1) * SizeOf(Character), 1, @size) : n = size\cx
      If kind = '▲' : MovePathCursor(x + n * k * 0.1, y) : AddPathLine(x + n * k * 0.9, y) : AddPathLine(x + n * k * 0.5, y - gFaceSize * 0.5) : ClosePath() : EndIf
      If kind = '▼' : MovePathCursor(x + n * k * 0.1, y - gFaceSize * 0.5) : AddPathLine(x + n * k * 0.9, y - gFaceSize * 0.5) : AddPathLine(x + n * k * 0.5, y) : ClosePath() : EndIf
      If kind = '↑' : FaceArrow(x + n * k * 0.5, y - gFaceSize * 0.7, gFaceSize * 0.7) : EndIf
      If kind = '↓' : FaceArrow(x + n * k * 0.5, y, gFaceSize * -0.7) : EndIf
      x + n * k : Continue
    EndIf
    bytes = GetGlyphOutline_(gFaceDC, kind, 3 | $100, @glyph, 0, 0, @turn) & $FFFFFFFF      ; #GGO_BEZIER | #GGO_UNHINTED
    If bytes = $FFFFFFFF : Continue : EndIf
    If bytes
      *data = AllocateMemory(bytes)
      If *data
        GetGlyphOutline_(gFaceDC, kind, 3 | $100, @glyph, bytes, *data, @turn) : *shape = *data
        While *shape < *data + bytes      ; TTPOLYGONHEADER, dahinter die Kurven als TTPOLYCURVE
          *end = *shape + PeekL(*shape) : *p = *shape + 8 : MovePathCursor(GlyphX(0), GlyphY(0)) : *p + 8
          While *p < *end
            kind = PeekW(*p) : n = PeekW(*p + 2) : *p + 4
            If kind = 1 : While n > 0 : AddPathLine(GlyphX(0), GlyphY(0)) : *p + 8 : n - 1 : Wend
            Else : While n > 2 : AddPathCurve(GlyphX(0), GlyphY(0), GlyphX(8), GlyphY(8), GlyphX(16), GlyphY(16)) : *p + 24 : n - 3 : Wend : *p + n * 8 : EndIf
          Wend
          ClosePath() : *shape = *end
        Wend
        FreeMemory(*data)
      EndIf
    EndIf
    x + glyph\gmCellIncX * k
  Next
  SelectObject_(gFaceDC, before) : FillPath(#PB_Path_Winding)
EndProcedure

; wie VectorParagraphHeight() und (draw = 1) DrawVectorParagraph(): bricht zwischen Wörtern um, ergibt die Höhe
Procedure.d FaceParagraph(text.s, width.d, draw)
  Protected i, k, x.d, y.d, line.s, word.s, part.s, high.d, lines
  If *gFaceNow = 0
    If draw : DrawVectorParagraph(text, width, 1000) : EndIf
    ProcedureReturn VectorParagraphHeight(text, width, 1000)
  EndIf
  x = PathCursorX() : y = PathCursorY() : high = FaceHeight("X") : text = ReplaceString(text, #CR$, "")
  For i = 1 To CountString(text, #LF$) + 1
    part = StringField(text, i, #LF$) : line = StringField(part, 1, " ")
    For k = 2 To CountString(part, " ") + 1
      word = StringField(part, k, " ")
      If FaceWidth(line + " " + word) > width
        If draw : MovePathCursor(x, y + lines * high) : FaceText(line) : EndIf
        lines + 1 : line = word
      Else : line + " " + word : EndIf
    Next
    If draw : MovePathCursor(x, y + lines * high) : FaceText(line) : EndIf
    lines + 1
  Next
  ProcedureReturn lines * high
EndProcedure

DataSection
  IID_IDWriteFactory5:
  Data.l $958DB99A : Data.w $BE2A, $4F09 : Data.b $AF, $7D, $65, $18, $98, $03, $D1, $D3
  OwnFonts:                               ; Schrift des Designs, die eingebaute dafür, ihre Daten: normal, fett
  Data.s "Segoe UI", "SysMon Text" : Data.i ?F0, ?F0End, ?B0, ?B0End
  Data.s "JetBrains Mono", "SysMon Code" : Data.i ?F1, ?F1End, ?B1, ?B1End
  Data.s "Georgia", "SysMon Paper" : Data.i ?F2, ?F2End, ?B2, ?B2End
  Data.s "Palatino Linotype", "SysMon Brass" : Data.i ?F3, ?F3End, ?B3, ?B3End
  Data.s "Consolas", "SysMon Console" : Data.i ?F4, ?F4End, ?B4, ?B4End
  Data.s "Bahnschrift", "SysMon Sign" : Data.i ?F5, ?F5End, ?B5, ?B5End
  Data.s "Lucida Console", "SysMon Freight" : Data.i ?F6, ?F6End, ?B6, ?B6End
  Data.s "Trebuchet MS", "SysMon Lab" : Data.i ?F7, ?F7End, ?B7, ?B7End
  Data.s "Franklin Gothic Medium", "SysMon Panel" : Data.i ?F8, ?F8End, ?B8, ?B8End
  Data.s "Tahoma", "SysMon Flight" : Data.i ?F9, ?F9End, ?B9, ?B9End
  Data.s "Verdana", "SysMon Wide" : Data.i ?F10, ?F10End, ?B10, ?B10End
  Data.s "ISOCPEUR", "SysMon Draft" : Data.i ?F11, ?F11End, 0, 0
  Data.s "Segoe Print", "SysMon Pencil" : Data.i ?F12, ?F12End, ?B12, ?B12End
  Data.s "Ink Free", "SysMon Ink" : Data.i ?F13, ?F13End, 0, 0
  Data.s "Comic Sans MS", "SysMon Crayon" : Data.i ?F14, ?F14End, ?B14, ?B14End
  Data.s "Impact", "SysMon Alarm" : Data.i ?F15, ?F15End, 0, 0
  Data.s "Arial", "SysMon Chart" : Data.i ?F16, ?F16End, ?B16, ?B16End
  Data.s ""
  F0: : IncludeBinary "..\assets\fonts\Text.ttf" : F0End:
  B0: : IncludeBinary "..\assets\fonts\Text-Bold.ttf" : B0End:
  F1: : IncludeBinary "..\assets\fonts\Code.ttf" : F1End:
  B1: : IncludeBinary "..\assets\fonts\Code-Bold.ttf" : B1End:
  F2: : IncludeBinary "..\assets\fonts\Paper.ttf" : F2End:
  B2: : IncludeBinary "..\assets\fonts\Paper-Bold.ttf" : B2End:
  F3: : IncludeBinary "..\assets\fonts\Brass.ttf" : F3End:
  B3: : IncludeBinary "..\assets\fonts\Brass-Bold.ttf" : B3End:
  F4: : IncludeBinary "..\assets\fonts\Console.ttf" : F4End:
  B4: : IncludeBinary "..\assets\fonts\Console-Bold.ttf" : B4End:
  F5: : IncludeBinary "..\assets\fonts\Sign.ttf" : F5End:
  B5: : IncludeBinary "..\assets\fonts\Sign-Bold.ttf" : B5End:
  F6: : IncludeBinary "..\assets\fonts\Freight.ttf" : F6End:
  B6: : IncludeBinary "..\assets\fonts\Freight-Bold.ttf" : B6End:
  F7: : IncludeBinary "..\assets\fonts\Lab.ttf" : F7End:
  B7: : IncludeBinary "..\assets\fonts\Lab-Bold.ttf" : B7End:
  F8: : IncludeBinary "..\assets\fonts\Panel.ttf" : F8End:
  B8: : IncludeBinary "..\assets\fonts\Panel-Bold.ttf" : B8End:
  F9: : IncludeBinary "..\assets\fonts\Flight.ttf" : F9End:
  B9: : IncludeBinary "..\assets\fonts\Flight-Bold.ttf" : B9End:
  F10: : IncludeBinary "..\assets\fonts\Wide.ttf" : F10End:
  B10: : IncludeBinary "..\assets\fonts\Wide-Bold.ttf" : B10End:
  F11: : IncludeBinary "..\assets\fonts\Draft.ttf" : F11End:
  F12: : IncludeBinary "..\assets\fonts\Pencil.ttf" : F12End:
  B12: : IncludeBinary "..\assets\fonts\Pencil-Bold.ttf" : B12End:
  F13: : IncludeBinary "..\assets\fonts\Ink.ttf" : F13End:
  F14: : IncludeBinary "..\assets\fonts\Crayon.ttf" : F14End:
  B14: : IncludeBinary "..\assets\fonts\Crayon-Bold.ttf" : B14End:
  F15: : IncludeBinary "..\assets\fonts\Alarm.ttf" : F15End:
  F16: : IncludeBinary "..\assets\fonts\Chart.ttf" : F16End:
  B16: : IncludeBinary "..\assets\fonts\Chart-Bold.ttf" : B16End:
EndDataSection
