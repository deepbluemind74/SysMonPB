; AsmUI_Svg - liest SVG-Dateien und macht daraus Bilder und ganze Oberflächen für AsmUI
;
; Vorlage wie AsmUI.pbi, sie bindet AsmUI.pbi mit ein:
;
;   XIncludeFile "AsmUI\AsmUI_Svg.pbi"
;
; Eigene Datei, weil PureBasic auch unbenutzte Prozeduren samt ihrer Bibliotheken in das Programm
; packt. Gezeichnet wird in src\gfx\picture.inc, hier werden aus allen Formen Pfade aus Linien und
; Kurven. Alles, was nicht unterstützt ist, landet in Report().
;
; Bei einer Oberfläche wird aus jedem Element mit einem Namen wie "button-save" ein Control. Alles
; andere bleibt Bild und liegt als Hintergrund darunter, siehe src\widget\board.inc.

XIncludeFile "AsmUI.pbi"

DeclareModule AUISvg
  Declare.i Load(file$)
  Declare.i Parse(svg$)
  Declare.i GuiLoad(view, file$)
  Declare.i GuiParse(view, svg$)
  Declare.i GuiControl(gui, name$)
  Declare.l GuiWidth(gui)
  Declare.l GuiHeight(gui)
  Declare.s Report()
EndDeclareModule

Module AUISvg
  EnableExplicit

  Import #PB_Compiler_FilePath + "asmui.obj"
    ErrorSet.l(code.l) As "AUI_ErrorSet"
    PictureCreate.i(width.f, height.f) As "AUI_PictureCreate"
    PictureAdd.l(picture.i, shape.i) As "AUI_PictureAdd"
    OutlineCreate.i(family.s, size.f, weight.l, italic.l, spacing.f, text.s) As "AUI_OutlineCreate"
    OutlineFree.l(outline.i) As "AUI_OutlineFree"
    OutlineFamily.l(family.s) As "AUI_OutlineFamily"
    BoardCreate.i(view.i, width.l, height.l, picture.i) As "AUI_BoardCreate"
    BoardAdd.l(board.i, control.i, x.l, y.l, width.l, height.l, edges.l) As "AUI_BoardAdd"
    BoardName.l(board.i, control.i, key.s) As "AUI_BoardName"
    BoardFind.i(board.i, key.s) As "AUI_BoardFind"
    BoardSize.l(board.i, axis.l) As "AUI_BoardSize"
    BoardText.i(view.i, text.s) As "AUI_BoardText"
    BoardTextWidth.l(view.i, text.s) As "AUI_BoardTextWidth"
  EndImport

  #SvgBytesMax = 16 << 20    ; größte Datei
  #SvgNodesMax = 1000000     ; besuchte Elemente, durch <use> kann eins mehrfach zählen
  #SvgDepthMax = 100         ; Schachtelung einschließlich <use>
  #SvgTextMax = 100000       ; Zeichen in einem <text>
  #SvgSpokenMax = 2000       ; Texte einer Oberfläche, die Screenreader finden
  #SvgDashesMax = 128        ; Zahlen in stroke-dasharray
  #SvgParsedMax = 10000000   ; gelesene Punkte, auch von unsichtbaren Pfaden und mit <use> mehrfach
  #SvgWorkMax = 5000000000   ; Arbeit insgesamt, siehe SvgSpend. Echte Dateien brauchen selten ein Hundertstel davon
  #SvgToldMax = 4000000      ; Zeichen in allen Beschriftungen zusammen
  #SvgRulesMax = 100000      ; Regeln aus <style>
  #SvgListMax = 1000         ; Zeichen in font-family und ähnlichen Aufzählungen
  #SvgNameMax = 256          ; Zeichen in einem Verweis wie url(#name)
  #SvgNotesMax = 1000        ; verschiedene Zeilen in Report()
  #SvgFreeDepth = 1000       ; so tief darf FreeXML() absteigen, es ruft sich selbst auf
  #SvgSlots = 64             ; Fächer für die Namen der Elemente, eine Zweierpotenz. Es werden mit ihnen mehr

  ; Kommandos, Farben und Formen wie in path.inc und picture.inc
  #SvgMove = 0 : #SvgLine = 1 : #SvgCubic = 2 : #SvgClose = 3
  #SvgNone = 0 : #SvgSolid = 1 : #SvgCurrent = 2 : #SvgTheme = 3 : #SvgLinear = 4 : #SvgRadial = 5
  #SvgStops = 2      ; dazu bei Verläufen: Die Farben stehen erst beim Zeichnen fest
  #SvgStopsMax = 64
  #SvgShape = 0 : #SvgLayer = 1 : #SvgEnd = 2

  ; Ränder wie in board.inc
  #SvgLeft = 1 : #SvgRight = 2 : #SvgTop = 4 : #SvgBottom = 8
  #SvgCenter = 16 : #SvgMiddle = 32 ; nur für Text: rückt um die Hälfte mit

  ; Was SvgSurvey misst
  #SvgMeasurePlace = 1   ; Platz eines Controls: Umriss ohne Kontur, von Text nur, wo er steht
  #SvgMeasureOutline = 2 ; Umriss ohne Kontur, mit Text
  #SvgMeasureAll = 3     ; Umriss mit Kontur und Text

  ; Angaben zu einem Zeichen von <text>
  #SvgSetX = 1 : #SvgSetY = 2 : #SvgSetDx = 4 : #SvgSetDy = 8
  ; Striche an Text, auch die Reihenfolge in SvgState
  #SvgUnder = 0 : #SvgOver = 1 : #SvgStrike = 2
  #SvgFont = "Segoe UI" ; ohne Angabe oder ohne passende Schrift

  #SvgKinds = ",label,button,checkbox,option,switch,slider,knob,progress,field,password,readonly,editor,number,list,table,combo,menubar,image,group,tabs,page,scroll,back,"
  #SvgContainers = ",group,tabs,page,scroll," ; darin zählen die Namen weiter
  ; Anfänge üblicher Namen, die kein vertipptes Control sind
  #SvgCommon = ",path,rect,rectangle,circle,ellipse,line,polyline,polygon,shape,vector,group,page,layer,ebene,gruppe,frame,text,tspan,svg,use,symbol,defs,clip,mask,filter,gradient,linear,radial,pattern,marker,style,icon,logo,bg,background,"
  #SvgOpaque = ",button,field,password,readonly,editor,number,list,table,combo,menubar," ; verdecken, was hinter ihnen gezeichnet ist
  #SvgLabelHeight = 18 ; eine Zeile in der Schrift der Controls
  #SvgStrip = 36       ; Höhe der Reiter, wie TAB_STRIP in tabs.inc
  #SvgBar = 14         ; Breite der Bildlaufleiste, wie BAR_WIDTH in scroll.inc

  Structure SvgPicturePaint ; PICPAINT
    type.l
    color.l
    *colors
    matrix.f[6]
  EndStructure

  Structure SvgPictureShape ; PICSHAPE
    type.l
    rule.l
    matrix.f[6]
    clip.f[4]
    opacity.f
    behind.l
    edges.l
    reserved.l
    box.f[4]
    fill.SvgPicturePaint
    stroke.SvgPicturePaint
    half.f
    miter.f
    cap.l
    join.l
    commandCount.l
    pointCount.l
    *commands
    *points
    *dashes ; PTHDASH
    dashCount.l
    dashOffset.f
    dashPath.f
    reserved2.l
  EndStructure

  Structure SvgOutline ; Anfang von OUTLINE in outline.inc
    width.f
    ascent.f
    descent.f
    xHeight.f
    commandCount.l
    pointCount.l
    *commands
    *points
    x.f
    failed.l
    underTop.f
    underSize.f
    strikeTop.f
    strikeSize.f
  EndStructure

  Structure SvgMatrix ; x' = a*x + c*y + e, y' = b*x + d*y + f
    a.d
    b.d
    c.d
    d.d
    e.d
    f.d
  EndStructure

  Structure SvgBox
    left.d
    top.d
    right.d
    bottom.d
  EndStructure

  Structure SvgPaint
    type.l   ; #SvgNone, #SvgSolid, #SvgCurrent oder #SvgTheme
    color.l  ; 0x00RRGGBB, bei #SvgTheme eine Farbe AUI::#Palette_...
    alpha.d
    url$     ; Name eines Verlaufs, dann sind type und color der Ersatz
  EndStructure

  Structure SvgState
    ; vererbt
    matrix.SvgMatrix
    clip.SvgBox
    fill.SvgPaint
    stroke.SvgPaint
    current.SvgPaint ; Eigenschaft color
    fillOpacity.d
    strokeOpacity.d
    width.d
    miter.d
    cap.l
    join.l
    rule.l
    behind.l
    hidden.l
    *dash.String ; stroke-dasharray wie im SVG, 0 oder leer = durchgezogen, siehe SvgKeep
    dashOffset.d
    fontSize.d
    anchor.l ; 0 links, 1 mittig, 2 rechts
    *family.String ; wie im SVG, mehrere mit Komma, siehe SvgKeep
    weight.l
    italic.l
    spacing.d
    spacingEm.l ; spacing zählt noch in Schriftgrößen
    baseline.l  ; 0 Grundlinie, 1 middle, 2 central, 3 hanging, 4 oben, 5 unten
    keep.l      ; Leerzeichen bleiben alle stehen
    odd$        ; was die Umrisse von Text nicht können, je mit Komma dahinter
    *line[3]    ; SvgState des Elements, das den Strich angibt: Von dort kommt seine Farbe, oder 0
    *face[3]    ; und das, nach dessen Schrift sich Lage und Dicke richten
    ruled.l     ; <> 0: die nächsten beiden stimmen
    ruleTop.f[3]
    ruleSize.f[3]
    ; nur für das Element selbst
    lines.l            ; Bit je Strich, den es angibt
    lineColor.SvgPaint ; ohne Angabe #SvgNone
    lineOdd$           ; was daran nicht unterstützt ist
    opacity.d
    pathLength.d ; Attribut pathLength, 0 = keins
    display.l
    open.l       ; overflow="visible"
    clipPath$
    stop.SvgPaint
    stopOpacity.d
  EndStructure

  Structure SvgRule
    tag$
    id$
    class$ ; mit Leerzeichen davor und dahinter
    weight.l
    order.l
    *style.String  ; siehe SvgKeep
    *after.SvgRule ; die nächste mit demselben Schlüssel, siehe SvgRuleKey
    *last.SvgRule  ; nur in der ersten: die letzte davon
  EndStructure

  Structure SvgItem ; ein Control der Oberfläche
    kind$
    name$
    text$
    spoken$ ; Name für Screenreader, leer = der von selbst
    box.SvgBox
    edges.l
    flags.l ; für Labels
    picture.i ; Bild oder Hintergrund eines Behälters
    ; Lage zählt im Behälter, 0 = keiner. Ein Brett bekommt er nur, wenn etwas darin liegt
    *owner.SvgItem
    used.l
    width.l  ; Größe seines Bretts
    height.l
    control.i
    board.i
  EndStructure

  Structure SvgLetter ; ein Zeichen von <text>
    code.c       ; 0 = zählt nicht
    flags.l      ; #SvgSet...
    *state.SvgState
    x.d
    y.d
    dx.d
    dy.d
  EndStructure

  Structure SvgPiece ; Zeichen, die zusammen gesetzt werden
    *state.SvgState
    *outline.SvgOutline
    x.d
    y.d
  EndStructure

  Structure SvgId ; Element mit einem Namen
    name$
    node.i
    *after.SvgId ; das nächste im selben Fach
  EndStructure

  Structure SvgReader
    work.q         ; siehe SvgSpend
    picture.i
    view.i         ; <> 0: Oberfläche statt Bild
    List items.SvgItem()
    Map names.l()
    inside.l       ; > 0: in <use>, Namen darin zählen nicht
    edges.l        ; Ränder der umgebenden Gruppe "back-..."
    edgeBox.SvgBox ; und deren Umriss
    fade.d         ; Deckkraft der umgebenden Gruppen
    *owner.SvgItem ; Behälter, in dem gerade gelesen wird
    alone.l        ; <> 0: in einem Bild-Control, Text darin gehört zu keinem Hintergrund
    spoken.l       ; Texte im Hintergrund bisher
    silent.l       ; <> 0: Platzhalter eines Behälters, nur Namen darin zählen
    bare.l         ; <> 0: beim Messen zählt nicht mit, was einen Namen hat
    shown.i        ; Element, das auch ausgeblendet zählt
    measure.l      ; <> 0: nicht zeichnen, nur messen, #SvgMeasure...
    box.SvgBox     ; Ergebnis davon
    hasText.l      ; Lage des ersten Textes, x und y im Bild
    textX.d
    textY.d
    textSize.d
    textAnchor.l
    isText.l       ; der Pfad ist Text, dann ist textBox sein Kasten
    textBox.SvgBox
    List textStates.SvgState()
    List pieces.SvgPiece()
    Array letters.SvgLetter(0)
    letterCount.l
    Map fonts.l()  ; gibt es diese Schrift?
    failed.l
    nodes.l
    parsed.l    ; Punkte bisher
    told.l      ; Zeichen in Beschriftungen bisher
    viewWidth.d ; Bezug für Prozentangaben
    viewHeight.d
    sized.i       ; <svg>, dem ein <use> die Größe vorgibt
    sizedWidth.d  ; kleiner als 0: die eigene
    sizedHeight.d
    List ids.SvgId() ; auch die Schlüssel der Regeln, siehe SvgRuleKey
    Array *idSlot.SvgId(#SvgSlots - 1) ; eine Map hätte nur 512 Fächer, bei Landkarten mit 100.000 Namen dauerte das lange
    Map texts.String() ; siehe SvgKeep
    Map report.l()
    List rules.SvgRule()
    Array *heads.SvgRule(15) ; siehe SvgRules
    headCount.l
    Array commands.a(0)
    Array points.f(0)
    Array dashes.f(0)
    commandCount.l
    pointCount.l
    x.d ; aktueller Punkt
    y.d
  EndStructure

  Structure SvgStop ; PICSTOP
    offset.f
    type.l
    color.l
    reserved.l
  EndStructure

  Structure SvgColors
    StructureUnion
      c.l[256]
      stop.SvgStop[#SvgStopsMax]
    EndStructureUnion
  EndStructure

  Global SvgReport$

  ; Hinter Select steht hier nie ein berechneter Text, sondern immer erst eine Variable. PureBasic 6.50 gibt den Speicher
  ; des Ergebnisses sonst nicht frei, wenn es einen Zweig Default gibt oder die Prozedur in einem Zweig endet. Der Build prüft das.

  ; --- Kleine Helfer ---

  Procedure SvgNote(*r.SvgReader, text$)
    If *r\measure Or *r\silent Or *r\failed : ProcedureReturn : EndIf
    If MapSize(*r\report()) >= #SvgNotesMax And FindMapElement(*r\report(), text$) = 0 : text$ = "weitere" : EndIf
    *r\report(text$) + 1
  EndProcedure

  Procedure SvgFail(*r.SvgReader, code)
    If *r\failed = 0 : *r\failed = code : EndIf
  EndProcedure

  ; Zählt die Arbeit mit, grob in Nanosekunden: Durch <use>, Regeln und Verläufe können wenige Zeichen beliebig viel davon
  ; bedeuten. Ausgabe: 0, wenn es zu viel wird
  Procedure SvgSpend(*r.SvgReader, count.q)
    *r\work + count
    If *r\work > #SvgWorkMax : SvgFail(*r, AUI::#ErrorCode_PictureTooBig) : ProcedureReturn #False : EndIf
    ProcedureReturn #True
  EndProcedure

  ; Merkt sich einen Text, den viele SvgState oder Regeln brauchen, nur einmal: Er kann lang sein, und jedes <tspan> hat
  ; einen eigenen
  Procedure SvgKeep(*r.SvgReader, text$)
    Protected *text.String
    If text$ = "" Or SvgSpend(*r, 100 + MapSize(*r\texts()) / 25) = 0 : ProcedureReturn 0 : EndIf ; die Map hat nur 512 Fächer
    *text = FindMapElement(*r\texts(), text$)
    If *text = 0 : *text = AddMapElement(*r\texts(), text$) : If *text : *text\s = text$ : EndIf : EndIf
    ProcedureReturn *text
  EndProcedure

  Procedure.s SvgKept(*text.String)
    If *text : ProcedureReturn *text\s : EndIf
  EndProcedure

  Procedure SvgSlot(*r.SvgReader, name$)
    Protected *c.Character = @name$, hash.l
    If *c : While *c\c : hash = hash * 31 + *c\c : *c + SizeOf(Character) : Wend : EndIf
    ProcedureReturn hash & ArraySize(*r\idSlot())
  EndProcedure

  Procedure SvgAddId(*r.SvgReader, name$, node)
    Protected slot, last = ArraySize(*r\idSlot())
    If ListSize(*r\ids()) > last * 2 And last < 32767 ; zu voll: achtmal so viele Fächer, alle neu verteilen
      last = last * 8 + 7
      Dim *r\idSlot(last)
      If ArraySize(*r\idSlot()) <> last : SvgFail(*r, AUI::#ErrorCode_OutOfMemory) : ProcedureReturn : EndIf
      ForEach *r\ids()
        slot = SvgSlot(*r, *r\ids()\name$) : *r\ids()\after = *r\idSlot(slot) : *r\idSlot(slot) = @*r\ids()
      Next
    EndIf
    If AddElement(*r\ids()) = 0 : SvgFail(*r, AUI::#ErrorCode_OutOfMemory) : ProcedureReturn : EndIf
    slot = SvgSlot(*r, name$) : *r\ids()\name$ = name$ : *r\ids()\node = node
    *r\ids()\after = *r\idSlot(slot) : *r\idSlot(slot) = @*r\ids()
  EndProcedure

  Procedure SvgId(*r.SvgReader, name$) ; Element mit genau diesem Namen oder 0
    Protected *id.SvgId, length = Len(name$)
    If SvgSpend(*r, 20 + length * 2) : *id = *r\idSlot(SvgSlot(*r, name$)) : EndIf
    While *id And SvgSpend(*r, 10 + length)
      If *id\name$ = name$ : ProcedureReturn *id\node : EndIf
      *id = *id\after
    Wend
  EndProcedure

  ; Gibt das XML frei. FreeXML() und DeleteXMLNode() rufen sich je Ebene selbst auf, bei 22.000 reicht der Stack nicht mehr.
  ; Was tief liegt, verschwindet deshalb vorher von innen nach außen
  Procedure SvgFreeXml(xml)
    Protected root = RootXMLNode(xml), node = root, other, depth
    While node
      other = ChildXMLNode(node)
      If other : node = other : depth + 1 : Continue : EndIf
      Repeat ; node ist fertig, weiter mit dem Nachbarn oder nach oben
        If node = root : Break 2 : EndIf
        other = NextXMLNode(node)
        If other
          If depth > #SvgFreeDepth : DeleteXMLNode(node) : EndIf
          node = other : Break
        EndIf
        other = ParentXMLNode(node)
        If depth > #SvgFreeDepth : DeleteXMLNode(node) : EndIf
        node = other : depth - 1
      Until node = 0
    Wend
    FreeXML(xml)
  EndProcedure

  Procedure SvgMultiply(*m.SvgMatrix, *n.SvgMatrix) ; *m = *m * *n, *n wirkt also zuerst
    Protected t.SvgMatrix
    t\a = *m\a * *n\a + *m\c * *n\b
    t\b = *m\b * *n\a + *m\d * *n\b
    t\c = *m\a * *n\c + *m\c * *n\d
    t\d = *m\b * *n\c + *m\d * *n\d
    t\e = *m\a * *n\e + *m\c * *n\f + *m\e
    t\f = *m\b * *n\e + *m\d * *n\f + *m\f
    CopyStructure(@t, *m, SvgMatrix)
  EndProcedure

  Procedure SvgMatrixSet(*m.SvgMatrix, a.d, b.d, c.d, d.d, e.d, f.d)
    *m\a = a : *m\b = b : *m\c = c : *m\d = d : *m\e = e : *m\f = f
  EndProcedure

  Procedure SvgInvert(*m.SvgMatrix) ; 0, wenn es keine Umkehrung gibt
    Protected t.SvgMatrix, det.d = *m\a * *m\d - *m\b * *m\c
    If Not (Abs(det) > 1e-30 And Abs(det) < 1e30) : ProcedureReturn #False : EndIf
    t\a = *m\d / det : t\b = -*m\b / det : t\c = -*m\c / det : t\d = *m\a / det
    t\e = -(t\a * *m\e + t\c * *m\f) : t\f = -(t\b * *m\e + t\d * *m\f)
    CopyStructure(@t, *m, SvgMatrix)
    ProcedureReturn #True
  EndProcedure

  Procedure SvgUpright(*m.SvgMatrix) ; Bleibt ein Rechteck damit eins? Auch nach rotate(90), das genau genommen knapp daneben liegt
    Protected straight.d = Abs(*m\a) + Abs(*m\d), across.d = Abs(*m\b) + Abs(*m\c)
    ProcedureReturn Bool(across <= straight * 1e-9 Or straight <= across * 1e-9)
  EndProcedure

  Procedure SvgMatrixStore(*m.SvgMatrix, *target.SvgPicturePaint)
    *target\matrix[0] = *m\a : *target\matrix[1] = *m\b : *target\matrix[2] = *m\c
    *target\matrix[3] = *m\d : *target\matrix[4] = *m\e : *target\matrix[5] = *m\f
  EndProcedure

  Procedure SvgSkip(*p.Integer) ; *p zeigt auf den Zeiger in den Text
    Protected *c.Character = *p\i
    While *c\c = ' ' Or (*c\c >= 9 And *c\c <= 13) Or *c\c = ',' : *c + SizeOf(Character) : Wend
    *p\i = *c
  EndProcedure

  ; Liest eine Zahl, *p steht danach dahinter. 0, wenn dort keine steht
  Procedure SvgNumber(*p.Integer, *value.Double)
    Protected *c.Character, *start, *e.Character, sign.d = 1, value.d, digits, shift, power, powerSign = 1
    SvgSkip(*p)
    *c = *p\i
    If *c\c = '-' : sign = -1 : *c + SizeOf(Character) : ElseIf *c\c = '+' : *c + SizeOf(Character) : EndIf
    While *c\c >= '0' And *c\c <= '9' : value * 10 + *c\c - '0' : digits + 1 : *c + SizeOf(Character) : Wend
    If *c\c = '.'
      *c + SizeOf(Character)
      While *c\c >= '0' And *c\c <= '9' : value * 10 + *c\c - '0' : digits + 1 : shift - 1 : *c + SizeOf(Character) : Wend
    EndIf
    If digits = 0 : ProcedureReturn #False : EndIf
    If *c\c = 'e' Or *c\c = 'E' ; nur mit Ziffern dahinter, sonst ist es zum Beispiel die Einheit em
      *e = *c + SizeOf(Character)
      If *e\c = '-' : powerSign = -1 : *e + SizeOf(Character) : ElseIf *e\c = '+' : *e + SizeOf(Character) : EndIf
      If *e\c >= '0' And *e\c <= '9'
        While *e\c >= '0' And *e\c <= '9'
          If power < 1000 : power * 10 + *e\c - '0' : EndIf
          *e + SizeOf(Character)
        Wend
        shift + power * powerSign : *c = *e
      EndIf
    EndIf
    If shift : value * Pow(10, shift) : EndIf
    *value\d = sign * value
    *p\i = *c
    ProcedureReturn #True
  EndProcedure

  ; Länge in Pixeln, full = Bezug für Prozent, missing = Ergebnis, wenn keine Zahl dasteht
  Procedure.d SvgLength(text$, full.d, missing.d = 0)
    Protected *p = @text$, value.d, unit$
    If *p = 0 Or SvgNumber(@*p, @value) = 0 : ProcedureReturn missing : EndIf
    If PeekC(*p) = 0 : ProcedureReturn value : EndIf
    unit$ = LCase(Trim(PeekS(*p)))
    Select unit$
      Case "mm" : value * 96 / 25.4
      Case "cm" : value * 96 / 2.54
      Case "in" : value * 96
      Case "pt" : value * 96 / 72
      Case "pc" : value * 16
      Case "em", "rem" : value * 16
      Case "ex" : value * 8
      Case "%" : value * full / 100
    EndSelect
    ProcedureReturn value
  EndProcedure

  Procedure.d SvgUnit(text$) ; Deckkraft oder Stelle im Verlauf, 0 bis 1
    Protected value.d = SvgLength(text$, 1, 1)
    If Not value > 0 : ProcedureReturn 0 : EndIf
    If value > 1 : ProcedureReturn 1 : EndIf
    ProcedureReturn value
  EndProcedure

  Procedure SvgByte(value.d)
    If Not value > 0 : ProcedureReturn 0 : EndIf
    If value > 255 : ProcedureReturn 255 : EndIf
    ProcedureReturn Round(value, #PB_Round_Nearest)
  EndProcedure

  ; --- Farben ---

  Procedure SvgColorName(name$) ; 0x00RRGGBB oder -1
    Protected names$, position
    names$ = ",aliceblue=f0f8ff,antiquewhite=faebd7,aqua=00ffff,aquamarine=7fffd4,azure=f0ffff,beige=f5f5dc,bisque=ffe4c4,black=000000,blanchedalmond=ffebcd,blue=0000ff,blueviolet=8a2be2,brown=a52a2a,burlywood=deb887,cadetblue=5f9ea0,chartreuse=7fff00,chocolate=d2691e,coral=ff7f50,cornflowerblue=6495ed,cornsilk=fff8dc,crimson=dc143c,cyan=00ffff,darkblue=00008b,darkcyan=008b8b,darkgoldenrod=b8860b,darkgray=a9a9a9,darkgreen=006400,darkgrey=a9a9a9,darkkhaki=bdb76b,darkmagenta=8b008b,darkolivegreen=556b2f,darkorange=ff8c00,darkorchid=9932cc,darkred=8b0000,darksalmon=e9967a,darkseagreen=8fbc8f,darkslateblue=483d8b,darkslategray=2f4f4f,darkslategrey=2f4f4f,darkturquoise=00ced1,darkviolet=9400d3,deeppink=ff1493,deepskyblue=00bfff,dimgray=696969,dimgrey=696969,dodgerblue=1e90ff,firebrick=b22222,floralwhite=fffaf0,forestgreen=228b22,fuchsia=ff00ff,gainsboro=dcdcdc,ghostwhite=f8f8ff,gold=ffd700,goldenrod=daa520,gray=808080,green=008000,greenyellow=adff2f,grey=808080,honeydew=f0fff0,hotpink=ff69b4,indianred=cd5c5c,indigo=4b0082,ivory=fffff0,khaki=f0e68c,"
    names$ + "lavender=e6e6fa,lavenderblush=fff0f5,lawngreen=7cfc00,lemonchiffon=fffacd,lightblue=add8e6,lightcoral=f08080,lightcyan=e0ffff,lightgoldenrodyellow=fafad2,lightgray=d3d3d3,lightgreen=90ee90,lightgrey=d3d3d3,lightpink=ffb6c1,lightsalmon=ffa07a,lightseagreen=20b2aa,lightskyblue=87cefa,lightslategray=778899,lightslategrey=778899,lightsteelblue=b0c4de,lightyellow=ffffe0,lime=00ff00,limegreen=32cd32,linen=faf0e6,magenta=ff00ff,maroon=800000,mediumaquamarine=66cdaa,mediumblue=0000cd,mediumorchid=ba55d3,mediumpurple=9370db,mediumseagreen=3cb371,mediumslateblue=7b68ee,mediumspringgreen=00fa9a,mediumturquoise=48d1cc,mediumvioletred=c71585,midnightblue=191970,mintcream=f5fffa,mistyrose=ffe4e1,moccasin=ffe4b5,navajowhite=ffdead,navy=000080,oldlace=fdf5e6,olive=808000,olivedrab=6b8e23,orange=ffa500,orangered=ff4500,orchid=da70d6,palegoldenrod=eee8aa,palegreen=98fb98,paleturquoise=afeeee,palevioletred=db7093,papayawhip=ffefd5,peachpuff=ffdab9,peru=cd853f,pink=ffc0cb,plum=dda0dd,powderblue=b0e0e6,purple=800080,rebeccapurple=663399,red=ff0000,rosybrown=bc8f8f,royalblue=4169e1,saddlebrown=8b4513,salmon=fa8072,sandybrown=f4a460,seagreen=2e8b57,seashell=fff5ee,sienna=a0522d,silver=c0c0c0,skyblue=87ceeb,slateblue=6a5acd,slategray=708090,slategrey=708090,snow=fffafa,springgreen=00ff7f,steelblue=4682b4,tan=d2b48c,teal=008080,thistle=d8bfd8,tomato=ff6347,turquoise=40e0d0,violet=ee82ee,wheat=f5deb3,white=ffffff,whitesmoke=f5f5f5,yellow=ffff00,yellowgreen=9acd32,"
    position = FindString(names$, "," + name$ + "=")
    If position = 0 Or name$ = "" : ProcedureReturn -1 : EndIf
    ProcedureReturn Val("$" + Mid(names$, position + Len(name$) + 2, 6))
  EndProcedure

  Procedure SvgRole(name$) ; Farbe des Designs mit diesem Namen oder -1
    name$ = LCase(name$)
    Select name$
      Case "theme-background" : ProcedureReturn AUI::#Palette_Background
      Case "theme-surface" : ProcedureReturn AUI::#Palette_Surface
      Case "theme-field" : ProcedureReturn AUI::#Palette_Field
      Case "theme-text" : ProcedureReturn AUI::#Palette_Text
      Case "theme-border" : ProcedureReturn AUI::#Palette_Border
      Case "theme-accent" : ProcedureReturn AUI::#Palette_Accent
      Case "theme-accent-text" : ProcedureReturn AUI::#Palette_AccentText
      Case "theme-disabled-text" : ProcedureReturn AUI::#Palette_DisabledText
    EndSelect
    ProcedureReturn -1
  EndProcedure

  ; Farbe ohne url(). Ist sie unbekannt, bleibt *paint unverändert
  Procedure SvgColor(*r.SvgReader, text$, *paint.SvgPaint)
    Protected value, i, hex$, *p, part.d, Dim c.d(3)
    text$ = LCase(Trim(text$))
    While Left(text$, 4) = "var(" ; var(--theme-text, #000): Nur wenn der Name unbekannt ist, gilt die Farbe dahinter
      If Right(text$, 1) = ")" : text$ = Left(text$, Len(text$) - 1) : EndIf
      hex$ = Trim(StringField(Mid(text$, 5), 1, ",")) : i = FindString(text$, ",") : value = -1
      If Left(hex$, 2) = "--" : value = SvgRole(Mid(hex$, 3)) : EndIf
      If value >= 0 : *paint\type = #SvgTheme : *paint\color = value : *paint\alpha = 1 : *paint\url$ = "" : ProcedureReturn : EndIf
      SvgNote(*r, "Farbe " + Left(hex$, 30))
      If i = 0 : ProcedureReturn : EndIf
      text$ = Trim(Mid(text$, i + 1))
    Wend
    Select text$
      Case "none", "transparent" : *paint\type = #SvgNone : *paint\url$ = "" : ProcedureReturn
      Case "currentcolor", "context-fill", "context-stroke" : *paint\type = #SvgCurrent : *paint\alpha = 1 : *paint\url$ = "" : ProcedureReturn
      Case "inherit", "" : ProcedureReturn
    EndSelect
    c(3) = 1 : value = -1
    If Left(text$, 1) = "#"
      hex$ = Mid(text$, 2)
      For i = 1 To Len(hex$)
        If FindString("0123456789abcdef", Mid(hex$, i, 1)) = 0 : hex$ = "" : EndIf
      Next
      If Len(hex$) = 3 Or Len(hex$) = 4 ; jede Ziffer doppelt
        For i = Len(hex$) To 1 Step -1 : hex$ = InsertString(hex$, Mid(hex$, i, 1), i) : Next
      EndIf
      If Len(hex$) = 8 : c(3) = Val("$" + Right(hex$, 2)) / 255 : hex$ = Left(hex$, 6) : EndIf
      If Len(hex$) = 6 : value = Val("$" + hex$) : EndIf
    ElseIf Left(text$, 4) = "rgb(" Or Left(text$, 5) = "rgba("
      text$ = ReplaceString(Mid(text$, FindString(text$, "(") + 1), "/", " ")
      *p = @text$
      For i = 0 To 3
        If SvgNumber(@*p, @part) = 0 : Break : EndIf
        If PeekC(*p) = '%' : *p + SizeOf(Character) : part / 100 : If i < 3 : part * 255 : EndIf : EndIf
        c(i) = part
      Next
      If i >= 3 : value = SvgByte(c(0)) << 16 | SvgByte(c(1)) << 8 | SvgByte(c(2)) : EndIf
    Else
      value = SvgColorName(text$)
    EndIf
    If value < 0 : SvgNote(*r, "Farbe " + Left(text$, 20)) : ProcedureReturn : EndIf
    If Not c(3) > 0 : c(3) = 0 : ElseIf c(3) > 1 : c(3) = 1 : EndIf
    *paint\type = #SvgSolid : *paint\color = value : *paint\alpha = c(3) : *paint\url$ = ""
  EndProcedure

  Procedure.s SvgUrl(text$) ; Name aus url(#name), sonst leer
    Protected start = FindString(text$, "#"), stop = FindString(text$, ")")
    If LCase(Left(text$, 4)) <> "url(" Or start = 0 Or stop < start Or stop - start > #SvgNameMax : ProcedureReturn "" : EndIf
    ProcedureReturn Trim(Trim(Trim(Mid(text$, start + 1, stop - start - 1)), "'"), #DQUOTE$)
  EndProcedure

  Procedure SvgPaintSet(*r.SvgReader, text$, *paint.SvgPaint)
    Protected name$
    text$ = Trim(text$)
    If LCase(Left(text$, 4)) = "url("
      name$ = SvgUrl(text$)
      text$ = Trim(Mid(text$, FindString(text$, ")") + 1)) ; Ersatzfarbe
      *paint\type = #SvgNone : *paint\url$ = ""
      SvgColor(*r, text$, *paint)
      *paint\url$ = name$
    Else
      SvgColor(*r, text$, *paint)
    EndIf
  EndProcedure

  ; --- Eigenschaften ---

  ; Eine Angabe zu Text, die nicht unterstützt wird. Gemeldet wird sie erst, wenn es dort Text gibt
  Procedure SvgOdd(*s.SvgState, name$, odd)
    *s\odd$ = ReplaceString(*s\odd$, name$ + ",", "")
    If odd : *s\odd$ + name$ + "," : EndIf
  EndProcedure

  Procedure SvgLineColor(*r.SvgReader, *s.SvgState, value$)
    *s\lineColor\type = #SvgNone ; dann ist der Strich gefüllt wie der Text des Elements
    If value$ <> "currentcolor" : SvgColor(*r, value$, @*s\lineColor) : EndIf
  EndProcedure

  ; Striche an Text, zum Beispiel "underline line-through red"
  Procedure SvgLines(*r.SvgReader, *s.SvgState, value$)
    Protected i, part$, start, stop
    value$ = Left(value$, #SvgListMax) : start = FindString(value$, "(") : stop = Len(value$)
    If start ; eine Farbe wie rgb(9 9 9) enthält selbst Leerzeichen
      While stop > start And Mid(value$, stop, 1) <> ")" : stop - 1 : Wend
      While start > 1 And Mid(value$, start - 1, 1) <> " " : start - 1 : Wend
      SvgLineColor(*r, *s, Mid(value$, start, stop - start + 1))
      value$ = Left(value$, start - 1) + Mid(value$, stop + 1)
    EndIf
    *s\lines = 0
    For i = 1 To CountString(value$, " ") + 1
      part$ = StringField(value$, i, " ")
      Select part$
        Case "", "none", "solid", "auto", "from-font"
        Case "underline" : *s\lines | 1 << #SvgUnder
        Case "overline" : *s\lines | 1 << #SvgOver
        Case "line-through" : *s\lines | 1 << #SvgStrike
        Case "dotted", "dashed", "double", "wavy" : *s\lineOdd$ = "text-decoration-style"
        Case "blink", "spelling-error", "grammar-error" : SvgNote(*r, "text-decoration")
        Default
          If FindString(".0123456789", Left(part$, 1)) : *s\lineOdd$ = "text-decoration-thickness" : Else : SvgLineColor(*r, *s, part$) : EndIf
      EndSelect
    Next
  EndProcedure

  Procedure SvgWeight(*s.SvgState, value$)
    Protected weight = Val(value$)
    Select value$
      Case "normal" : weight = 400
      Case "bold" : weight = 700
      Case "bolder" : If *s\weight < 350 : weight = 400 : ElseIf *s\weight < 550 : weight = 700 : Else : weight = 900 : EndIf
      Case "lighter" : If *s\weight < 550 : weight = 100 : ElseIf *s\weight < 750 : weight = 400 : Else : weight = 700 : EndIf
    EndSelect
    If weight > 999 : weight = 999 : EndIf
    If weight > 0 : *s\weight = weight : EndIf
  EndProcedure

  Procedure SvgFontSize(*s.SvgState, value$)
    If Right(value$, 1) = "%"
      *s\fontSize * SvgLength(value$, 1, 1)
    ElseIf Right(value$, 2) = "em" And Right(value$, 3) <> "rem"
      *s\fontSize * SvgLength(value$, 1, 16) / 16
    Else
      *s\fontSize = SvgLength(value$, 1, *s\fontSize)
    EndIf
  EndProcedure

  ; Eigenschaft font, zum Beispiel "italic bold 12px/1.5 Arial, sans-serif"
  Procedure SvgFontShorthand(*r.SvgReader, *s.SvgState, value$)
    Protected i, count, part$, next$, family$ = SvgKept(*s\family)
    value$ = Left(value$, #SvgListMax) : count = CountString(value$, " ") + 1
    *s\italic = 0 : *s\weight = 400
    For i = 1 To count
      part$ = LCase(StringField(value$, i, " ")) : next$ = StringField(value$, i + 1, " ")
      Select part$
        Case "", "normal"
        Case "italic", "oblique" : *s\italic = 1
        Case "bold", "bolder", "lighter" : SvgWeight(*s, part$)
        Case "small-caps" : SvgOdd(*s, "font-variant", #True)
        Default
          If FindString("0123456789", Left(next$, 1)) And next$ ; die Größe kommt erst danach
            SvgWeight(*s, part$)
          ElseIf FindString(".0123456789", Left(part$, 1))
            SvgFontSize(*s, StringField(part$, 1, "/")) : family$ = ""
            For i = i + 1 To count : family$ + " " + StringField(value$, i, " ") : Next
          EndIf
      EndSelect
    Next
    *s\family = SvgKeep(*r, Trim(family$))
  EndProcedure

  Procedure SvgProperty(*r.SvgReader, *s.SvgState, name$, value$)
    If SvgSpend(*r, 500 + (Len(name$) + Len(value$)) * 10) = 0 : ProcedureReturn : EndIf
    value$ = Trim(ReplaceString(value$, "!important", ""))
    If value$ = "" Or value$ = "inherit" : ProcedureReturn : EndIf
    Select name$
      Case "fill" : SvgPaintSet(*r, value$, @*s\fill)
      Case "stroke" : SvgPaintSet(*r, value$, @*s\stroke)
      Case "color" : If LCase(value$) <> "currentcolor" : SvgColor(*r, value$, @*s\current) : EndIf
      Case "stop-color" : SvgColor(*r, value$, @*s\stop)
      Case "stop-opacity" : *s\stopOpacity = SvgUnit(value$)
      Case "fill-opacity" : *s\fillOpacity = SvgUnit(value$)
      Case "stroke-opacity" : *s\strokeOpacity = SvgUnit(value$)
      Case "opacity" : *s\opacity = SvgUnit(value$)
      Case "stroke-width" : *s\width = SvgLength(value$, Sqr((*r\viewWidth * *r\viewWidth + *r\viewHeight * *r\viewHeight) / 2), *s\width)
      Case "stroke-miterlimit" : *s\miter = SvgLength(value$, 1, *s\miter)
      Case "fill-rule" : *s\rule = Bool(value$ = "evenodd")
      Case "stroke-linecap" : *s\cap = Bool(value$ = "round") + 2 * Bool(value$ = "square")
      Case "stroke-linejoin" : *s\join = Bool(value$ = "round") + 2 * Bool(value$ = "bevel")
      Case "stroke-dasharray" : *s\dash = 0 : If value$ <> "none" : *s\dash = SvgKeep(*r, value$) : EndIf
      Case "stroke-dashoffset" : *s\dashOffset = SvgLength(value$, Sqr((*r\viewWidth * *r\viewWidth + *r\viewHeight * *r\viewHeight) / 2))
      Case "paint-order" : *s\behind = Bool(Left(value$, 6) = "stroke" Or value$ = "markers stroke" Or value$ = "markers stroke fill")
      Case "visibility" : *s\hidden = Bool(value$ <> "visible")
      Case "display" : *s\display = Bool(value$ <> "none")
      Case "overflow" : *s\open = Bool(value$ = "visible" Or value$ = "auto")
      Case "clip-path" : *s\clipPath$ = Left(value$, #SvgNameMax + 10)
      Case "font-size" : SvgFontSize(*s, value$)
      Case "font-family" : *s\family = SvgKeep(*r, Left(value$, #SvgListMax))
      Case "font-weight" : SvgWeight(*s, value$)
      Case "font-style" : *s\italic = Bool(Left(value$, 6) = "italic" Or Left(value$, 7) = "oblique")
      Case "font" : SvgFontShorthand(*r, *s, value$)
      Case "letter-spacing"
        *s\spacing = SvgLength(value$, 1) : *s\spacingEm = Bool(Right(value$, 2) = "em" And Right(value$, 3) <> "rem")
        If *s\spacingEm : *s\spacing / 16 : EndIf
      Case "dominant-baseline"
        Select value$
          Case "middle" : *s\baseline = 1
          Case "central" : *s\baseline = 2
          Case "hanging" : *s\baseline = 3
          Case "text-before-edge", "text-top" : *s\baseline = 4
          Case "text-after-edge", "text-bottom", "ideographic" : *s\baseline = 5
          Default : *s\baseline = 0
        EndSelect
      Case "xml:space" : *s\keep = Bool(value$ = "preserve")
      Case "white-space" : *s\keep = Bool(value$ = "pre" Or value$ = "pre-wrap" Or value$ = "break-spaces")
      Case "text-decoration" : *s\lineColor\type = #SvgNone : *s\lineOdd$ = "" : SvgLines(*r, *s, LCase(value$))
      Case "text-decoration-line" : SvgLines(*r, *s, LCase(value$))
      Case "text-decoration-color" : SvgLineColor(*r, *s, LCase(value$))
      Case "text-decoration-style" : If value$ <> "solid" : *s\lineOdd$ = name$ : EndIf
      Case "text-decoration-thickness", "text-underline-offset" : If value$ <> "auto" And value$ <> "from-font" : *s\lineOdd$ = name$ : EndIf
      Case "word-spacing" : SvgOdd(*s, name$, Bool(SvgLength(value$, 1)))
      Case "baseline-shift" : SvgOdd(*s, name$, Bool(value$ = "sub" Or value$ = "super" Or SvgLength(value$, 1)))
      Case "writing-mode" : SvgOdd(*s, name$, Bool(Left(value$, 2) <> "lr" And value$ <> "horizontal-tb"))
      Case "direction" : SvgOdd(*s, name$, Bool(value$ <> "ltr"))
      Case "font-stretch" : SvgOdd(*s, name$, Bool(value$ <> "normal" And value$ <> "100%"))
      Case "font-variant" : SvgOdd(*s, name$, Bool(value$ <> "normal" And value$ <> "none"))
      Case "text-transform" : SvgOdd(*s, name$, Bool(value$ <> "none"))
      Case "text-anchor" : *s\anchor = Bool(value$ = "middle") + 2 * Bool(value$ = "end")
      Case "mask", "filter", "marker-start", "marker-mid", "marker-end"
        If value$ <> "none" : SvgNote(*r, name$) : EndIf
      Case "mix-blend-mode", "vector-effect"
        If value$ <> "normal" And value$ <> "none" : SvgNote(*r, name$) : EndIf
    EndSelect
  EndProcedure

  Procedure SvgDeclarations(*r.SvgReader, *s.SvgState, text$)
    Protected *c.Character = @text$, *start = *c, part$, colon
    If SvgSpend(*r, Len(text$) * 2) = 0 : ProcedureReturn : EndIf
    While *c
      If *c\c = ';' Or *c\c = 0
        If *c > *start
          If SvgSpend(*r, 150) = 0 : ProcedureReturn : EndIf
          part$ = PeekS(*start, (*c - *start) / SizeOf(Character)) : colon = FindString(part$, ":")
          If colon : SvgProperty(*r, *s, LCase(Trim(Left(part$, colon - 1), " ")), Mid(part$, colon + 1)) : EndIf
        EndIf
        If *c\c = 0 : Break : EndIf
        *start = *c + SizeOf(Character)
      EndIf
      *c + SizeOf(Character)
    Wend
  EndProcedure

  Procedure.s SvgFlat(text$) ; Zeilenumbrüche und Tabulatoren zu Leerzeichen
    ProcedureReturn ReplaceString(ReplaceString(ReplaceString(text$, #TAB$, " "), #CR$, " "), #LF$, " ")
  EndProcedure

  Procedure.s SvgTrim(text$) ; Leerraum wie in SVG üblich zusammenfassen
    text$ = SvgFlat(text$)
    While FindString(text$, "  ") : text$ = ReplaceString(text$, "  ", " ") : Wend
    ProcedureReturn Trim(text$)
  EndProcedure

  Procedure.s SvgName(node) ; Name des Elements ohne "svg:", bei fremden Elementen leer
    Protected name$ = GetXMLNodeName(node), colon = FindString(name$, ":")
    If colon And Left(name$, colon) <> "svg:" : ProcedureReturn "" : EndIf
    ProcedureReturn Mid(name$, colon + 1)
  EndProcedure

  ; Unter diesem Namen steht eine Regel zwischen den Elementen, in XML kommt Chr(1) nicht vor
  Procedure.s SvgRuleKey(tag$, id$, class$)
    If id$ : ProcedureReturn Chr(1) + "#" + id$ : EndIf
    If class$ : ProcedureReturn Chr(1) + "." + Trim(class$) : EndIf
    ProcedureReturn Chr(1) + tag$
  EndProcedure

  ; Ordnet die Regeln und verkettet die mit demselben Schlüssel: Ein Element sieht dann nur noch die, die zu ihm passen könnten
  Procedure SvgRulesSort(*r.SvgReader)
    Protected *first.SvgRule, key$
    SortStructuredList(*r\rules(), #PB_Sort_Ascending, OffsetOf(SvgRule\weight), #PB_Long)
    ForEach *r\rules()
      If *r\failed : Break : EndIf
      *r\rules()\order = ListIndex(*r\rules())
      key$ = SvgRuleKey(*r\rules()\tag$, *r\rules()\id$, *r\rules()\class$) : *first = SvgId(*r, key$)
      If *first
        *first\last\after = @*r\rules() : *first\last = @*r\rules()
      Else
        *r\rules()\last = @*r\rules() : SvgAddId(*r, key$, @*r\rules())
      EndIf
    Next
  EndProcedure

  Procedure SvgRulesHead(*r.SvgReader, key$)
    Protected *rule = SvgId(*r, key$)
    If SvgSpend(*r, 100) = 0 Or *rule = 0 : ProcedureReturn : EndIf
    If *r\headCount > ArraySize(*r\heads()) : ReDim *r\heads(*r\headCount * 2) : EndIf
    *r\heads(*r\headCount) = *rule : *r\headCount + 1
  EndProcedure

  ; Wendet die Regeln an, die für ein Element gelten, in ihrer Reihenfolge
  Procedure SvgRules(*r.SvgReader, *s.SvgState, name$, id$, class$)
    Protected *c.Character = @class$, *start, *rule.SvgRule, *last, i, best
    *r\headCount = 0
    SvgRulesHead(*r, SvgRuleKey("", "", "")) : SvgRulesHead(*r, SvgRuleKey(name$, "", ""))
    If id$ : SvgRulesHead(*r, SvgRuleKey("", id$, "")) : EndIf
    While *c And *c\c And *r\failed = 0
      While *c\c = ' ' : *c + SizeOf(Character) : Wend
      *start = *c
      While *c\c And *c\c <> ' ' : *c + SizeOf(Character) : Wend
      If *c > *start : SvgRulesHead(*r, SvgRuleKey("", "", PeekS(*start, (*c - *start) / SizeOf(Character)))) : EndIf
    Wend
    While *r\headCount And SvgSpend(*r, 50 + *r\headCount * 5)
      best = 0
      For i = 1 To *r\headCount - 1 : If *r\heads(i)\order < *r\heads(best)\order : best = i : EndIf : Next
      *rule = *r\heads(best)
      If *rule\after : *r\heads(best) = *rule\after : Else : *r\headCount - 1 : *r\heads(best) = *r\heads(*r\headCount) : EndIf
      With *rule
        ; Eine Klasse braucht hier nur zu suchen, wer unter seinem #namen in der Kette steht
        If *rule <> *last And (\tag$ = "" Or \tag$ = name$) And (\id$ = "" Or \class$ = "" Or (SvgSpend(*r, Len(class$)) And FindString(class$, \class$))) : SvgDeclarations(*r, *s, SvgKept(\style)) : EndIf
      EndWith
      *last = *rule
    Wend
  EndProcedure

  ; Attribute, dann Regeln aus <style>, dann das Attribut style
  Procedure SvgStyle(*r.SvgReader, *s.SvgState, node, name$)
    Protected class$, id$, style$, key$, i
    *s\lines = 0 : *s\lineColor\type = #SvgNone : *s\lineOdd$ = ""
    *s\opacity = 1 : *s\display = #True : *s\clipPath$ = "" : *s\open = #False : *s\stopOpacity = 1
    *s\stop\type = #SvgSolid : *s\stop\color = 0 : *s\stop\alpha = 1
    If SvgSpend(*r, 500) And ExamineXMLAttributes(node)
      While NextXMLAttribute(node) And *r\failed = 0
        key$ = XMLAttributeName(node)
        Select key$
          Case "d", "points", "transform"
          Case "style" : style$ = SvgFlat(XMLAttributeValue(node))
          Case "id" : id$ = XMLAttributeValue(node)
          Case "class" : class$ = " " + SvgFlat(XMLAttributeValue(node)) + " "
          Default : SvgProperty(*r, *s, key$, SvgFlat(XMLAttributeValue(node)))
        EndSelect
      Wend
    EndIf
    SvgSpend(*r, (Len(style$) + Len(class$) + Len(id$)) * 10)
    If ListSize(*r\rules()) : SvgRules(*r, *s, name$, id$, class$) : EndIf
    SvgDeclarations(*r, *s, style$)
    If *s\spacingEm : *s\spacing * *s\fontSize : *s\spacingEm = #False : EndIf ; jetzt steht die Schriftgröße fest
    For i = #SvgUnder To #SvgStrike ; "none" nimmt nur die eigenen zurück, nicht die von weiter außen
      If *s\lines & 1 << i : *s\line[i] = *s : EndIf
    Next
  EndProcedure

  ; Merkt sich eine Regel für ein Element, eine .klasse, einen #namen oder Element.klasse
  Procedure SvgRuleAdd(*r.SvgReader, one$, *style.String)
    Protected tag$, id$, class$, weight, name = FindString(one$, "#"), class = FindString(one$, ".")
    If one$ = "" : ProcedureReturn : EndIf
    tag$ = StringField(StringField(one$, 1, "."), 1, "#")
    If name : id$ = Mid(one$, name + 1) : weight + 100 : EndIf
    If class : class$ = Mid(one$, class + 1) : weight + 10 : EndIf
    If tag$ = "*" : tag$ = "" : ElseIf tag$ : weight + 1 : EndIf
    If (name And id$ = "") Or (class And class$ = "") Or FindString(class$ + id$, ".") Or FindString(class$, "#") Or FindString(one$, " ") Or FindString(one$, ":") Or FindString(one$, "[") Or FindString(one$, ">")
      SvgNote(*r, "CSS " + Left(one$, 30)) : ProcedureReturn
    EndIf
    If ListSize(*r\rules()) >= #SvgRulesMax : SvgFail(*r, AUI::#ErrorCode_PictureTooBig) : ProcedureReturn : EndIf
    LastElement(*r\rules())
    If AddElement(*r\rules()) = 0 : SvgFail(*r, AUI::#ErrorCode_OutOfMemory) : ProcedureReturn : EndIf
    If class : class$ = " " + class$ + " " : EndIf
    *r\rules()\tag$ = tag$ : *r\rules()\id$ = id$ : *r\rules()\class$ = class$ : *r\rules()\weight = weight : *r\rules()\style = *style
  EndProcedure

  ; Regeln aus <style>, auch mehrere mit Komma. Der Text wird nur einmal durchlaufen, er kann Megabytes lang sein
  Procedure SvgSheet(*r.SvgReader, text$)
    Protected *c.Character = @text$, *to.Character = *c, *start, *stop, *next.Character, *style, depth, char
    If *c = 0 : ProcedureReturn : EndIf
    While *c\c ; ein Kommentar wird ein Leerzeichen, ein Zeilenumbruch auch
      char = *c\c : *c + SizeOf(Character)
      If char = '/' And *c\c = '*'
        *c + SizeOf(Character) : char = ' '
        While *c\c And (*c\c <> '*' Or PeekC(*c + SizeOf(Character)) <> '/') : *c + SizeOf(Character) : Wend
        If *c\c : *c + 2 * SizeOf(Character) : EndIf
      ElseIf char = 9 Or char = 10 Or char = 13
        char = ' '
      EndIf
      *to\c = char : *to + SizeOf(Character)
    Wend
    *to\c = 0 : *c = @text$
    While *r\failed = 0
      While *c\c = ' ' : *c + SizeOf(Character) : Wend
      *start = *c
      If *c\c = '@' ; zum Beispiel @import bis zum Strichpunkt, @media oder @font-face samt innerer Klammern
        While *c\c And *c\c <> ' ' And *c\c <> ';' And *c\c <> '{' : *c + SizeOf(Character) : Wend
        *stop = *c
        While *c\c And *c\c <> ';' And *c\c <> '{' : *c + SizeOf(Character) : Wend
        If *c\c = 0 : Break : EndIf
        depth = Bool(*c\c = '{') : *c + SizeOf(Character)
        If *stop - *start > 30 * SizeOf(Character) : *stop = *start + 30 * SizeOf(Character) : EndIf
        If PeekS(*start, 8) <> "@charset" : SvgNote(*r, "CSS " + PeekS(*start, (*stop - *start) / SizeOf(Character))) : EndIf
        While depth And *c\c
          depth + Bool(*c\c = '{') - Bool(*c\c = '}') : *c + SizeOf(Character)
        Wend
        Continue
      EndIf
      While *c\c And *c\c <> '{' : *c + SizeOf(Character) : Wend
      If *c\c = 0 : Break : EndIf
      *stop = *c : *c + SizeOf(Character) : *next = *c
      While *c\c And *c\c <> '}' : *c + SizeOf(Character) : Wend
      *style = 0 : If *c > *next : *style = SvgKeep(*r, PeekS(*next, (*c - *next) / SizeOf(Character))) : EndIf
      If *c\c : *c + SizeOf(Character) : EndIf
      *next = *start
      Repeat
        If *next = *stop Or *next\c = ','
          If *next > *start : SvgRuleAdd(*r, Trim(PeekS(*start, (*next - *start) / SizeOf(Character))), *style) : EndIf
          *start = *next + SizeOf(Character)
        EndIf
        *next + SizeOf(Character)
      Until *next > *stop Or *r\failed
    Wend
  EndProcedure

  Procedure SvgTransform(*r.SvgReader, *m.SvgMatrix, text$)
    Protected *p.Character = @text$, *start, *stop, name$, count, n.SvgMatrix, Dim v.d(6)
    If *p = 0 Or SvgSpend(*r, Len(text$) * 8) = 0 : ProcedureReturn : EndIf
    Repeat
      SvgSkip(@*p) : *start = *p : *stop = *p
      While *p\c And *p\c <> '(' : *p + SizeOf(Character) : If PeekC(*p - SizeOf(Character)) > ' ' : *stop = *p : EndIf : Wend
      If *p\c = 0 : Break : EndIf
      name$ = "" : If *stop > *start : name$ = PeekS(*start, (*stop - *start) / SizeOf(Character)) : EndIf
      *p + SizeOf(Character)
      For count = 0 To 5 : If SvgNumber(@*p, @v(count)) = 0 : Break : EndIf : Next
      SvgSkip(@*p)
      SvgMatrixSet(@n, 1, 0, 0, 1, 0, 0)
      If *p\c <> ')' : name$ = "?" : EndIf
      name$ + Str(count)
      Select name$
        Case "matrix6" : SvgMatrixSet(@n, v(0), v(1), v(2), v(3), v(4), v(5))
        Case "translate1" : n\e = v(0)
        Case "translate2" : n\e = v(0) : n\f = v(1)
        Case "scale1" : n\a = v(0) : n\d = v(0)
        Case "scale2" : n\a = v(0) : n\d = v(1)
        Case "skewX1" : n\c = Tan(Radian(v(0)))
        Case "skewY1" : n\b = Tan(Radian(v(0)))
        Case "rotate1", "rotate3"
          If count = 1 : v(1) = 0 : v(2) = 0 : EndIf
          n\a = Cos(Radian(v(0))) : n\b = Sin(Radian(v(0))) : n\c = -n\b : n\d = n\a
          n\e = v(1) - n\a * v(1) - n\c * v(2) : n\f = v(2) - n\b * v(1) - n\d * v(2)
        Default : SvgNote(*r, "transform") : ProcedureReturn
      EndSelect
      SvgMultiply(*m, @n)
      *p + SizeOf(Character)
    ForEver
  EndProcedure

  ; --- Pfade ---

  Procedure SvgPoint(*r.SvgReader, x.d, y.d)
    If *r\pointCount * 2 + 1 > ArraySize(*r\points()) : ReDim *r\points(*r\pointCount * 4 + 255) : EndIf
    *r\points(*r\pointCount * 2) = x : *r\points(*r\pointCount * 2 + 1) = y : *r\pointCount + 1
    *r\x = x : *r\y = y
  EndProcedure

  Procedure SvgCommand(*r.SvgReader, command)
    If *r\commandCount > ArraySize(*r\commands()) : ReDim *r\commands(*r\commandCount * 2 + 63) : EndIf
    *r\commands(*r\commandCount) = command : *r\commandCount + 1
  EndProcedure

  Procedure SvgMoveTo(*r.SvgReader, x.d, y.d)
    SvgCommand(*r, #SvgMove) : SvgPoint(*r, x, y)
  EndProcedure

  Procedure SvgLineTo(*r.SvgReader, x.d, y.d)
    SvgCommand(*r, #SvgLine) : SvgPoint(*r, x, y)
  EndProcedure

  Procedure SvgCurveTo(*r.SvgReader, x1.d, y1.d, x2.d, y2.d, x.d, y.d)
    SvgCommand(*r, #SvgCubic) : SvgPoint(*r, x1, y1) : SvgPoint(*r, x2, y2) : SvgPoint(*r, x, y)
  EndProcedure

  ; Ellipsenbogen, siehe SVG 1.1, Anhang F.6. Je Viertel eine Kurve
  Procedure SvgArcTo(*r.SvgReader, rx.d, ry.d, angle.d, large, sweep, x.d, y.d)
    Protected x0.d = *r\x, y0.d = *r\y, co.d = Cos(Radian(angle)), si.d = Sin(Radian(angle))
    Protected px.d, py.d, k.d, cx.d, cy.d, mx.d, my.d, t0.d, dt.d, steps, i, t1.d, h.d, c0.d, s0.d, c1.d, s1.d
    rx = Abs(rx) : ry = Abs(ry)
    If x = x0 And y = y0 : ProcedureReturn : EndIf
    If Not (rx > 0 And ry > 0) : SvgLineTo(*r, x, y) : ProcedureReturn : EndIf
    px = (co * (x0 - x) + si * (y0 - y)) / 2 : py = (-si * (x0 - x) + co * (y0 - y)) / 2
    k = px * px / (rx * rx) + py * py / (ry * ry)
    If k > 1 : rx * Sqr(k) : ry * Sqr(k) : k = 0 : Else : k = (1 - k) / k : EndIf
    k = Sqr(k) : If large = sweep : k = -k : EndIf
    mx = k * rx * py / ry : my = -k * ry * px / rx
    cx = co * mx - si * my + (x0 + x) / 2 : cy = si * mx + co * my + (y0 + y) / 2
    t0 = ATan2((px - mx) / rx, (py - my) / ry)
    dt = ATan2((-px - mx) / rx, (-py - my) / ry) - t0
    If sweep And dt < 0 : dt + 2 * #PI : ElseIf sweep = 0 And dt > 0 : dt - 2 * #PI : EndIf
    steps = Round(Abs(dt) / (#PI / 2) - 1e-6, #PB_Round_Up)
    If steps < 1 : steps = 1 : ElseIf steps > 4 : steps = 4 : EndIf
    dt / steps : h = 4 / 3 * Tan(dt / 4)
    c0 = Cos(t0) : s0 = Sin(t0)
    For i = 1 To steps
      t1 = t0 + i * dt : c1 = Cos(t1) : s1 = Sin(t1)
      px = rx * (c0 - h * s0) : py = ry * (s0 + h * c0)
      mx = rx * (c1 + h * s1) : my = ry * (s1 - h * c1)
      If i < steps
        x0 = cx + co * rx * c1 - si * ry * s1 : y0 = cy + si * rx * c1 + co * ry * s1
      Else
        x0 = x : y0 = y
      EndIf
      SvgCurveTo(*r, cx + co * px - si * py, cy + si * px + co * py, cx + co * mx - si * my, cy + si * mx + co * my, x0, y0)
      c0 = c1 : s0 = s1
    Next
  EndProcedure

  Procedure SvgEllipse(*r.SvgReader, cx.d, cy.d, rx.d, ry.d)
    SvgMoveTo(*r, cx + rx, cy)
    SvgArcTo(*r, rx, ry, 0, 0, 1, cx, cy + ry) : SvgArcTo(*r, rx, ry, 0, 0, 1, cx - rx, cy)
    SvgArcTo(*r, rx, ry, 0, 0, 1, cx, cy - ry) : SvgArcTo(*r, rx, ry, 0, 0, 1, cx + rx, cy)
    SvgCommand(*r, #SvgClose)
  EndProcedure

  ; Attribut d. Nach einem Fehler bleibt der Teil davor stehen, so verlangt es der Standard
  Procedure SvgPath(*r.SvgReader, text$)
    Protected *p, *c.Character, command, last, relative, need, i, ox.d, oy.d, sx.d, sy.d, hx.d, hy.d, Dim v.d(6)
    *p = @text$
    If *p = 0 Or SvgSpend(*r, Len(text$) * 8) = 0 : ProcedureReturn : EndIf
    Repeat
      SvgSkip(@*p) : *c = *p
      If *c\c = 0 : Break : EndIf
      If (*c\c >= 'a' And *c\c <= 'z') Or (*c\c >= 'A' And *c\c <= 'Z')
        command = *c\c : relative = Bool(command >= 'a') : *p + SizeOf(Character)
        If relative : command - 32 : EndIf
      ElseIf command = 'M' : command = 'L' ; weitere Zahlen nach M sind Linien
      ElseIf command = 'Z' : command = 0
      EndIf
      Select command
        Case 'M', 'L', 'T' : need = 2
        Case 'H', 'V' : need = 1
        Case 'S', 'Q' : need = 4
        Case 'C' : need = 6
        Case 'A' : need = 7
        Case 'Z' : need = 0
        Default : need = -1
      EndSelect
      If need < 0 Or (last = 0 And command <> 'M') : SvgNote(*r, "Pfad mit Fehler") : Break : EndIf
      For i = 0 To need - 1
        If command = 'A' And (i = 3 Or i = 4) ; Schalter dürfen ohne Trennung stehen
          SvgSkip(@*p) : *c = *p
          If *c\c <> '0' And *c\c <> '1' : Break : EndIf
          v(i) = *c\c - '0' : *p + SizeOf(Character)
        ElseIf SvgNumber(@*p, @v(i)) = 0
          Break
        EndIf
      Next
      If i < need : SvgNote(*r, "Pfad mit Fehler") : Break : EndIf
      ox = 0 : oy = 0 : If relative : ox = *r\x : oy = *r\y : EndIf
      If last = 'Z' And command <> 'M' And command <> 'Z' : SvgMoveTo(*r, *r\x, *r\y) : EndIf
      Select command
        Case 'M' : SvgMoveTo(*r, ox + v(0), oy + v(1)) : sx = *r\x : sy = *r\y
        Case 'L' : SvgLineTo(*r, ox + v(0), oy + v(1))
        Case 'H' : SvgLineTo(*r, ox + v(0), *r\y)
        Case 'V' : SvgLineTo(*r, *r\x, oy + v(0))
        Case 'C'
          hx = ox + v(2) : hy = oy + v(3)
          SvgCurveTo(*r, ox + v(0), oy + v(1), hx, hy, ox + v(4), oy + v(5))
        Case 'S'
          If last <> 'C' And last <> 'S' : hx = *r\x : hy = *r\y : EndIf
          hx = 2 * *r\x - hx : hy = 2 * *r\y - hy : v(4) = hx : v(5) = hy
          hx = ox + v(0) : hy = oy + v(1)
          SvgCurveTo(*r, v(4), v(5), hx, hy, ox + v(2), oy + v(3))
        Case 'Q', 'T'
          If command = 'Q'
            hx = ox + v(0) : hy = oy + v(1) : v(0) = v(2) : v(1) = v(3)
          Else
            If last <> 'Q' And last <> 'T' : hx = *r\x : hy = *r\y : EndIf
            hx = 2 * *r\x - hx : hy = 2 * *r\y - hy
          EndIf
          v(0) + ox : v(1) + oy
          SvgCurveTo(*r, (*r\x + 2 * hx) / 3, (*r\y + 2 * hy) / 3, (v(0) + 2 * hx) / 3, (v(1) + 2 * hy) / 3, v(0), v(1))
        Case 'A' : SvgArcTo(*r, v(0), v(1), v(2), Bool(v(3)), Bool(v(4)), ox + v(5), oy + v(6))
        Case 'Z' : If last <> 'Z' : SvgCommand(*r, #SvgClose) : EndIf : *r\x = sx : *r\y = sy
      EndSelect
      last = command
    ForEver
  EndProcedure

  Procedure SvgPolygon(*r.SvgReader, text$, closed)
    Protected *p = @text$, x.d, y.d
    If *p = 0 Or SvgSpend(*r, Len(text$) * 8) = 0 : ProcedureReturn : EndIf
    While SvgNumber(@*p, @x)
      If SvgNumber(@*p, @y) = 0 : SvgNote(*r, "Pfad mit Fehler") : Break : EndIf
      If *r\pointCount = 0 : SvgMoveTo(*r, x, y) : Else : SvgLineTo(*r, x, y) : EndIf
    Wend
    If closed And *r\pointCount : SvgCommand(*r, #SvgClose) : EndIf
  EndProcedure

  Procedure SvgRect(*r.SvgReader, node)
    Protected x.d = SvgLength(GetXMLAttribute(node, "x"), *r\viewWidth), y.d = SvgLength(GetXMLAttribute(node, "y"), *r\viewHeight)
    Protected w.d = SvgLength(GetXMLAttribute(node, "width"), *r\viewWidth), h.d = SvgLength(GetXMLAttribute(node, "height"), *r\viewHeight)
    Protected rx.d = SvgLength(GetXMLAttribute(node, "rx"), *r\viewWidth, -1), ry.d = SvgLength(GetXMLAttribute(node, "ry"), *r\viewHeight, -1)
    If Not (w > 0 And h > 0) : ProcedureReturn : EndIf
    If rx < 0 : rx = ry : EndIf : If ry < 0 : ry = rx : EndIf
    If rx > w / 2 : rx = w / 2 : EndIf : If ry > h / 2 : ry = h / 2 : EndIf
    If rx > 0 And ry > 0
      SvgMoveTo(*r, x + rx, y) : SvgLineTo(*r, x + w - rx, y) : SvgArcTo(*r, rx, ry, 0, 0, 1, x + w, y + ry)
      SvgLineTo(*r, x + w, y + h - ry) : SvgArcTo(*r, rx, ry, 0, 0, 1, x + w - rx, y + h)
      SvgLineTo(*r, x + rx, y + h) : SvgArcTo(*r, rx, ry, 0, 0, 1, x, y + h - ry)
      SvgLineTo(*r, x, y + ry) : SvgArcTo(*r, rx, ry, 0, 0, 1, x + rx, y)
    Else
      SvgMoveTo(*r, x, y) : SvgLineTo(*r, x + w, y) : SvgLineTo(*r, x + w, y + h) : SvgLineTo(*r, x, y + h)
    EndIf
    SvgCommand(*r, #SvgClose)
  EndProcedure

  ; --- Verläufe ---

  Procedure SvgBounds(*r.SvgReader, *box.SvgBox) ; Umriss des Pfads ohne Kontur
    Protected i, j, k, n, axis, a.d, b.d, c.d, t.d, u.d, root.d, value.d, Dim low.d(1), Dim high.d(1), Dim p.d(3)
    low(0) = 1e30 : low(1) = 1e30 : high(0) = -1e30 : high(1) = -1e30
    For i = 0 To *r\commandCount - 1
      Select *r\commands(i)
        Case #SvgClose : Continue
        Case #SvgCubic : n = 3
        Default : n = 1
      EndSelect
      For axis = 0 To 1
        value = *r\points((k + n - 1) * 2 + axis)
        If value < low(axis) : low(axis) = value : EndIf : If value > high(axis) : high(axis) = value : EndIf
        If n = 3 ; Kurve: dazu die Stellen, an denen sie umkehrt
          For j = 0 To 3 : p(j) = *r\points((k - 1 + j) * 2 + axis) : Next
          a = -p(0) + 3 * p(1) - 3 * p(2) + p(3) : b = 2 * (p(0) - 2 * p(1) + p(2)) : c = p(1) - p(0)
          root = b * b - 4 * a * c
          For j = -1 To 1 Step 2
            If Abs(a) > 1e-12
              If root < 0 : Break : EndIf
              t = (-b + j * Sqr(root)) / (2 * a)
            ElseIf b <> 0
              t = -c / b
            EndIf
            If t > 0 And t < 1
              u = 1 - t : value = u*u*u*p(0) + 3*u*u*t*p(1) + 3*u*t*t*p(2) + t*t*t*p(3)
              If value < low(axis) : low(axis) = value : EndIf : If value > high(axis) : high(axis) = value : EndIf
            EndIf
          Next
        EndIf
      Next
      k + n
    Next
    *box\left = low(0) : *box\top = low(1) : *box\right = high(0) : *box\bottom = high(1)
  EndProcedure

  Procedure SvgHex(char) ; Wert einer Hexziffer oder -1
    Select char
      Case '0' To '9' : ProcedureReturn char - '0'
      Case 'a' To 'f' : ProcedureReturn char - 'a' + 10
      Case 'A' To 'F' : ProcedureReturn char - 'A' + 10
    EndSelect
    ProcedureReturn -1
  EndProcedure

  ; Element mit einer id oder 0. In einem Verweis stehen manche Zeichen als %20, Figma schreibt Leerzeichen so
  Procedure SvgNode(*r.SvgReader, id$)
    Protected *bytes, i, count, code, node = SvgId(*r, id$)
    If node Or FindString(id$, "%") = 0 : ProcedureReturn node : EndIf
    *bytes = UTF8(id$) : If *bytes = 0 : ProcedureReturn 0 : EndIf
    Repeat
      code = PeekA(*bytes + i)
      If code = '%' And SvgHex(PeekA(*bytes + i + 1)) >= 0 And SvgHex(PeekA(*bytes + i + 2)) >= 0
        code = SvgHex(PeekA(*bytes + i + 1)) << 4 | SvgHex(PeekA(*bytes + i + 2)) : i + 2
      EndIf
      PokeA(*bytes + count, code) : count + 1 : i + 1
    Until code = 0
    id$ = PeekS(*bytes, -1, #PB_UTF8) : FreeMemory(*bytes)
    ProcedureReturn SvgId(*r, id$)
  EndProcedure

  Procedure SvgLinked(*r.SvgReader, node) ; Ziel von href oder 0
    Protected link$ = GetXMLAttribute(node, "href")
    If link$ = "" : link$ = GetXMLAttribute(node, "xlink:href") : EndIf
    If SvgSpend(*r, 100 + Len(link$) * 2) And Left(link$, 1) = "#" : ProcedureReturn SvgNode(*r, Mid(link$, 2)) : EndIf
  EndProcedure

  ; Attribut eines Verlaufs, notfalls aus dem, auf den er verweist
  Procedure.s SvgInherited(*r.SvgReader, node, name$)
    Protected i, value$
    For i = 1 To 8
      value$ = GetXMLAttribute(node, name$) : If value$ And SvgSpend(*r, Len(value$) * 10) : ProcedureReturn value$ : EndIf
      node = SvgLinked(*r, node) : If node = 0 : Break : EndIf
    Next
  EndProcedure

  Procedure SvgStops(*r.SvgReader, node) ; das Element, in dem die Farben stehen, oder 0
    Protected i, child
    For i = 1 To 8
      child = ChildXMLNode(node)
      While child And SvgSpend(*r, 100)
        If XMLNodeType(child) = #PB_XML_Normal And SvgName(child) = "stop" : ProcedureReturn node : EndIf
        child = NextXMLNode(child)
      Wend
      node = SvgLinked(*r, node) : If node = 0 : Break : EndIf
    Next
  EndProcedure

  Procedure SvgArgb(color, alpha.d)
    Protected a = SvgByte(alpha * 255)
    ProcedureReturn color | a << 24
  EndProcedure

  Procedure SvgMix(color1, color2, t.d) ; je Kanal, t = 0 bis 1
    Protected shift, c1, c2, value, result
    For shift = 0 To 24 Step 8
      c1 = color1 >> shift & 255 : c2 = color2 >> shift & 255
      value = Round(c1 + (c2 - c1) * t, #PB_Round_Nearest)
      result | value << shift
    Next
    ProcedureReturn result
  EndProcedure

  ; Ein Verlauf mit nur einer Farbe ist in Inkscape ein Farbmuster. Heißt es wie eine Farbe des Designs, ist
  ; es sie. Ausgabe: AUI::#Palette_... oder -1
  Procedure SvgSwatch(*r.SvgReader, node)
    Protected i, name$, role
    For i = 1 To 2
      name$ = GetXMLAttribute(node, "id") : If i = 2 : name$ = GetXMLAttribute(node, "inkscape:label") : EndIf
      role = SvgRole(name$) : If role >= 0 : ProcedureReturn role : EndIf
      If LCase(Left(name$, 6)) = "theme-" : SvgNote(*r, "Farbe " + Left(name$, 30)) : EndIf
    Next
    ProcedureReturn -1
  EndProcedure

  ; Setzt die Farbe einer Fläche oder Kontur, für Verläufe kommen 256 Farben oder die Stellen nach *colors
  Procedure SvgResolve(*r.SvgReader, *s.SvgState, *paint.SvgPaint, opacity.d, *target.SvgPicturePaint, *colors.SvgColors)
    Protected node, stops, child, name$, count, i, k, live, role, t.d, units$, spread$, x1.d, y1.d, x2.d, y2.d, w.d, h.d, color
    Protected m.SvgMatrix, n.SvgMatrix, box.SvgBox, s.SvgState, Dim offset.d(0), Dim value.l(0), Dim type.l(0)
    Protected whole.d = opacity ; was für einen Verlauf gilt, die Farbe daneben ist nur sein Ersatz
    *target\type = *paint\type : color = *paint\color : opacity * *paint\alpha
    If *paint\type = #SvgCurrent And *s\current\type ; im SVG festgelegt
      *target\type = *s\current\type : color = *s\current\color : opacity * *s\current\alpha
    EndIf
    If *paint\url$ : node = SvgNode(*r, *paint\url$) : EndIf
    If node
      name$ = SvgName(node)
      If name$ = "linearGradient" Or name$ = "radialGradient"
        opacity = whole : *target\type = #SvgNone
        stops = SvgStops(*r, node)
        If stops : child = ChildXMLNode(stops) : EndIf
        While child And SvgSpend(*r, 1000)
          If XMLNodeType(child) = #PB_XML_Normal And SvgName(child) = "stop"
            CopyStructure(*s, @s, SvgState) : SvgStyle(*r, @s, child, "stop")
            ReDim offset(count) : ReDim value(count) : ReDim type(count)
            offset(count) = SvgUnit(GetXMLAttribute(child, "offset")) : If GetXMLAttribute(child, "offset") = "" : offset(count) = 0 : EndIf
            If count And offset(count) < offset(count - 1) : offset(count) = offset(count - 1) : EndIf
            If s\stop\type = #SvgCurrent
              s\stop\color = s\current\color
              If s\current\type : s\stop\type = s\current\type : s\stop\alpha = s\current\alpha : EndIf
            ElseIf s\stop\type = #SvgNone
              s\stop\type = #SvgSolid : s\stop\alpha = 0
            EndIf
            type(count) = s\stop\type : live | Bool(s\stop\type <> #SvgSolid)
            value(count) = SvgArgb(s\stop\color, s\stop\alpha * s\stopOpacity * opacity)
            count + 1
          EndIf
          child = NextXMLNode(child)
        Wend
        If count = 0 Or *r\failed : ProcedureReturn : EndIf
        If count = 1
          role = SvgSwatch(*r, stops)
          If role >= 0 : type(0) = #SvgTheme : value(0) = value(0) & $FF000000 | role : EndIf
        ElseIf live And count > #SvgStopsMax
          SvgNote(*r, "Verlauf mit mehr als " + Str(#SvgStopsMax) + " Stellen") : count = #SvgStopsMax
        EndIf

        units$ = SvgInherited(*r, node, "gradientUnits") : w = 1 : h = 1
        If units$ = "userSpaceOnUse" : w = *r\viewWidth : h = *r\viewHeight : EndIf
        If name$ = "linearGradient"
          x1 = SvgLength(SvgInherited(*r, node, "x1"), w) : y1 = SvgLength(SvgInherited(*r, node, "y1"), h)
          x2 = SvgLength(SvgInherited(*r, node, "x2"), w, w) : y2 = SvgLength(SvgInherited(*r, node, "y2"), h)
          SvgMatrixSet(@n, x2 - x1, y2 - y1, y1 - y2, x2 - x1, x1, y1)
        Else
          x1 = SvgLength(SvgInherited(*r, node, "cx"), w, w / 2) : y1 = SvgLength(SvgInherited(*r, node, "cy"), h, h / 2)
          t = Sqr((w * w + h * h) / 2) : t = SvgLength(SvgInherited(*r, node, "r"), t, t / 2)
          SvgMatrixSet(@n, t, 0, 0, t, x1, y1)
          x2 = SvgLength(SvgInherited(*r, node, "fx"), w, x1) : y2 = SvgLength(SvgInherited(*r, node, "fy"), h, y1)
          If Abs(x2 - x1) + Abs(y2 - y1) > t * 0.01 : SvgNote(*r, "Verlauf mit Brennpunkt") : EndIf
        EndIf
        spread$ = SvgInherited(*r, node, "spreadMethod") : If spread$ And spread$ <> "pad" : SvgNote(*r, "spreadMethod") : EndIf
        CopyStructure(@*s\matrix, @m, SvgMatrix)
        If units$ <> "userSpaceOnUse"
          If *r\isText : CopyStructure(@*r\textBox, @box, SvgBox) : Else : SvgBounds(*r, @box) : EndIf
          If Not (box\right > box\left And box\bottom > box\top) : ProcedureReturn : EndIf
          SvgMatrixSet(@m, box\right - box\left, 0, 0, box\bottom - box\top, box\left, box\top)
          CopyStructure(@*s\matrix, @s\matrix, SvgMatrix) : SvgMultiply(@s\matrix, @m) : CopyStructure(@s\matrix, @m, SvgMatrix)
        EndIf
        SvgTransform(*r, @m, SvgInherited(*r, node, "gradientTransform")) : SvgMultiply(@m, @n)
        If count = 1 Or SvgInvert(@m) = 0 ; ohne Ausdehnung gilt die letzte Farbe
          *target\type = type(count - 1) : *target\color = value(count - 1) : ProcedureReturn
        EndIf
        SvgMatrixStore(@m, *target)
        *target\type = #SvgLinear : If name$ = "radialGradient" : *target\type = #SvgRadial : EndIf
        *target\colors = *colors
        If live
          *target\type + #SvgStops : *target\color = count
          For i = 0 To count - 1
            *colors\stop[i]\offset = offset(i) : *colors\stop[i]\type = type(i) : *colors\stop[i]\color = value(i)
          Next
          ProcedureReturn
        EndIf
        For i = 0 To 255 ; genauso rechnet pic_Blend
          t = i / 255
          While k < count And offset(k) <= t : k + 1 : Wend ; k = erste Farbe hinter t
          If k = 0
            *colors\c[i] = value(0)
          ElseIf k = count
            *colors\c[i] = value(count - 1)
          Else
            t = (t - offset(k - 1)) / (offset(k) - offset(k - 1))
            *colors\c[i] = SvgMix(value(k - 1), value(k), t)
          EndIf
        Next
        ProcedureReturn
      EndIf
      SvgNote(*r, name$)
    EndIf
    *target\color = SvgArgb(color, opacity)
    If *target\type And *target\color >> 24 & 255 = 0 : *target\type = #SvgNone : EndIf
  EndProcedure

  ; --- Elemente ---

  Procedure SvgAdd(*r.SvgReader, *shape.SvgPictureShape)
    If *r\measure = 0 And *r\silent = 0 And *r\failed = 0 And PictureAdd(*r\picture, *shape) = 0 : *r\failed = AUI::LastError() : EndIf
  EndProcedure

  Procedure SvgLayerBegin(*r.SvgReader, opacity.d)
    Protected shape.SvgPictureShape
    shape\type = #SvgLayer : shape\opacity = opacity : SvgAdd(*r, @shape)
  EndProcedure

  Procedure SvgLayerEnd(*r.SvgReader)
    Protected shape.SvgPictureShape
    shape\type = #SvgEnd : SvgAdd(*r, @shape)
  EndProcedure

  ; Rechnet den Pfad in Einheiten des Bildes um
  Procedure SvgBake(*r.SvgReader, *m.SvgMatrix)
    Protected i, x.d, y.d
    For i = 0 To *r\pointCount - 1
      x = *r\points(i * 2) : y = *r\points(i * 2 + 1)
      *r\points(i * 2) = *m\a * x + *m\c * y + *m\e : *r\points(i * 2 + 1) = *m\b * x + *m\d * y + *m\f
    Next
  EndProcedure

  ; Macht einen Pfad dehnbar, der auf der Mitte einen Punkt hat, zum Beispiel einen Kreis: Gehören die
  ; Stücke davor und dahinter zu verschiedenen Hälften, bekommt jede ihren eigenen Punkt. Was zur
  ; rechten oder unteren Hälfte gehört, liegt danach eine kleinste Stufe jenseits der Mitte und
  ; rückt mit, siehe pic_Stretch. axis = 0 waagerecht, 1 senkrecht, middle in Einheiten des Bildes
  Procedure SvgSplitMiddle(*r.SvgReader, axis, middle.f)
    Protected i, j, k, n, count = *r\commandCount, side, last, found, start, beyond.f, sum.d, limit.d
    Protected Dim commands.a(count), Dim points.f(*r\pointCount * 2 + 1)
    If middle = 0 : middle = 0 : EndIf ; auch aus -0
    PokeL(@beyond, PeekL(@middle) + 1 - 2 * Bool(middle < 0)) ; die nächste Zahl dahinter
    limit = Abs(middle) * 1e-6 + 1e-5
    For i = 0 To *r\pointCount - 1
      points(i * 2) = *r\points(i * 2) : points(i * 2 + 1) = *r\points(i * 2 + 1)
      If Abs(points(i * 2 + axis) - middle) <= limit : points(i * 2 + axis) = middle : found = #True : EndIf
    Next
    If found = #False : ProcedureReturn : EndIf
    For i = 0 To count - 1 : commands(i) = *r\commands(i) : Next
    *r\commandCount = 0 : *r\pointCount = 0
    For i = 0 To count - 1
      Select commands(i)
        Case #SvgClose ; die Strecke zurück zum Anfang, falls sie eine Mitte berührt
          If k > start + 1 And (points(start * 2) <> points(k * 2 - 2) Or points(start * 2 + 1) <> points(k * 2 - 1))
            side = Bool(points(start * 2 + axis) + points((k - 1) * 2 + axis) > middle * 2)
            If side <> last And points((k - 1) * 2 + axis) = middle
              SvgLineTo(*r, points((k - 1) * 2), points((k - 1) * 2 + 1))
              If side : *r\points(*r\pointCount * 2 - 2 + axis) = beyond : EndIf
            EndIf
            If points(start * 2 + axis) = middle
              SvgLineTo(*r, points(start * 2), points(start * 2 + 1))
              If side : *r\points(*r\pointCount * 2 - 2 + axis) = beyond : EndIf
            EndIf
          EndIf
          SvgCommand(*r, #SvgClose) : Continue
        Case #SvgMove : start = k : n = 1 : j = k + 1 ; der Anfang richtet sich nach dem ersten Stück
          side = #False
          If i + 1 < count And commands(i + 1) <> #SvgMove And commands(i + 1) <> #SvgClose
            side = Bool(points(j * 2 + axis) > middle)
            If commands(i + 1) = #SvgCubic : side = Bool(points(j * 2 + axis) + points(j * 2 + 2 + axis) + points(j * 2 + 4 + axis) > middle * 3) : EndIf
          EndIf
        Default
          n = 1 + 2 * Bool(commands(i) = #SvgCubic) : sum = points((k - 1) * 2 + axis) - middle
          For j = 0 To n - 1 : sum + points((k + j) * 2 + axis) - middle : Next
          side = Bool(sum > limit)
          If side <> last And points((k - 1) * 2 + axis) = middle
            SvgLineTo(*r, points((k - 1) * 2), points((k - 1) * 2 + 1))
            If side : *r\points(*r\pointCount * 2 - 2 + axis) = beyond : EndIf
          EndIf
      EndSelect
      SvgCommand(*r, commands(i))
      For j = k To k + n - 1
        SvgPoint(*r, points(j * 2), points(j * 2 + 1))
        If side And points(j * 2 + axis) = middle : *r\points(*r\pointCount * 2 - 2 + axis) = beyond : EndIf
      Next
      k + n : last = side
    Next
  EndProcedure

  Procedure SvgBoxPoint(*box.SvgBox, x.d, y.d) ; dehnt *box bis zu diesem Punkt aus
    If x < *box\left : *box\left = x : EndIf : If x > *box\right : *box\right = x : EndIf
    If y < *box\top : *box\top = y : EndIf : If y > *box\bottom : *box\bottom = y : EndIf
  EndProcedure

  ; Was zwischen zwei Rändern der Gruppe *group liegt, haftet an dem, auf dessen Seite es ganz steht.
  ; Ausgabe: Ränder, center und middle treten an die Stelle beider, wenn es über der Mitte liegt
  Procedure SvgSide(*box.SvgBox, *group.SvgBox, edges, center, middle)
    Protected x.d = (*group\left + *group\right) / 2, y.d = (*group\top + *group\bottom) / 2, both
    both = #SvgLeft | #SvgRight
    If edges & both = both
      edges & ~both
      If *box\left > x : edges | #SvgRight : ElseIf *box\right <= x : edges | #SvgLeft : Else : edges | center : EndIf
    EndIf
    both = #SvgTop | #SvgBottom
    If edges & both = both
      edges & ~both
      If *box\top > y : edges | #SvgBottom : ElseIf *box\bottom <= y : edges | #SvgTop : Else : edges | middle : EndIf
    EndIf
    ProcedureReturn edges
  EndProcedure

  ; Nimmt den Pfad in den gemessenen Umriss auf, soweit der Ausschnitt ihn zeigt
  Procedure SvgMeasure(*r.SvgReader, *s.SvgState)
    Protected box.SvgBox, half.d
    SvgBake(*r, @*s\matrix) : SvgBounds(*r, @box)
    If *r\measure = #SvgMeasureAll And (*s\stroke\type Or *s\stroke\url$)
      half = *s\width / 2 * Sqr(Abs(*s\matrix\a * *s\matrix\d - *s\matrix\b * *s\matrix\c))
      box\left - half : box\top - half : box\right + half : box\bottom + half
    EndIf
    If box\left < *s\clip\left : box\left = *s\clip\left : EndIf : If box\right > *s\clip\right : box\right = *s\clip\right : EndIf
    If box\top < *s\clip\top : box\top = *s\clip\top : EndIf : If box\bottom > *s\clip\bottom : box\bottom = *s\clip\bottom : EndIf
    If box\left > box\right Or box\top > box\bottom : ProcedureReturn : EndIf
    SvgBoxPoint(@*r\box, box\left, box\top) : SvgBoxPoint(@*r\box, box\right, box\bottom)
  EndProcedure

  ; Text in einer Gruppe "back-..." wird nicht breiter oder höher: Zwischen zwei Rändern rückt er mit dem,
  ; auf dessen Seite er steht, über der Mitte um die Hälfte. Ausgabe: Ränder für ihn
  Procedure SvgTextEdges(*r.SvgReader, *m.SvgMatrix)
    Protected edges = *r\edges, box.SvgBox, i, x.d, y.d
    box\left = 1e30 : box\top = 1e30 : box\right = -1e30 : box\bottom = -1e30
    For i = 0 To 3
      x = *r\textBox\left : If i & 1 : x = *r\textBox\right : EndIf
      y = *r\textBox\top : If i & 2 : y = *r\textBox\bottom : EndIf
      SvgBoxPoint(@box, *m\a * x + *m\c * y + *m\e, *m\b * x + *m\d * y + *m\f)
    Next
    ProcedureReturn SvgSide(@box, @*r\edgeBox, edges, #SvgCenter, #SvgMiddle)
  EndProcedure

  ; Muster einer gestrichelten Kontur, eine ungerade Zahl von Längen zählt doppelt. Stimmt etwas nicht, bleibt sie
  ; durchgezogen. Eingabe: scale = Maßstab der Konturbreite. Mit pathLength zählt das Muster nach diesem, dann macht
  ; pth_Dash daraus Längen
  Procedure SvgDashes(*r.SvgReader, *s.SvgState, *shape.SvgPictureShape, scale.d)
    Protected *c.Character, *start, count, i, value.d, sum.d, offset.d
    Protected full.d = Sqr((*r\viewWidth * *r\viewWidth + *r\viewHeight * *r\viewHeight) / 2)
    If *s\dash = 0 : ProcedureReturn : EndIf
    *c = @*s\dash\s
    If ArraySize(*r\dashes()) = 0 : ReDim *r\dashes(#SvgDashesMax * 2 - 1) : EndIf
    If *s\pathLength > 0 : scale = 1 : EndIf
    Repeat
      SvgSkip(@*c) : *start = *c
      While *c\c > ' ' And *c\c <> ',' : *c + SizeOf(Character) : Wend
      If *c = *start : Break : EndIf
      value = SvgLength(PeekS(*start, (*c - *start) / SizeOf(Character)), full, -1) * scale
      If count = #SvgDashesMax Or Not (value >= 0 And value < 1e9) : SvgNote(*r, "stroke-dasharray") : ProcedureReturn : EndIf
      *r\dashes(count) = value : sum + value : count + 1
    ForEver
    If Not sum > 0 : ProcedureReturn : EndIf
    If count & 1
      For i = 0 To count - 1 : *r\dashes(count + i) = *r\dashes(i) : Next
      count * 2 : sum * 2
    EndIf
    offset = *s\dashOffset * scale
    If Abs(offset) < 1e15 : offset - Round(offset / sum, #PB_Round_Down) * sum : Else : offset = 0 : EndIf
    If Not (offset > 0 And offset < sum) : offset = 0 : EndIf
    *shape\dashes = @*r\dashes() : *shape\dashCount = count : *shape\dashOffset = offset : *shape\dashPath = *s\pathLength
  EndProcedure

  ; Der Pfad ist fertig, *s sagt, wie er aussieht
  Procedure SvgDraw(*r.SvgReader, *s.SvgState)
    Protected shape.SvgPictureShape, fillColors.SvgColors, strokeColors.SvgColors, opacity.d = *s\opacity, layer
    Protected one.d, two.d, scale.d = 1
    If *r\commandCount = 0 : ProcedureReturn : EndIf
    *r\parsed + *r\pointCount
    If *r\parsed > #SvgParsedMax : SvgFail(*r, AUI::#ErrorCode_PictureTooBig) : ProcedureReturn : EndIf
    If *s\hidden : ProcedureReturn : EndIf
    If *r\measure : SvgMeasure(*r, *s) : ProcedureReturn : EndIf
    If *s\stroke\type Or *s\stroke\url$
      layer = Bool(opacity < 1 And (*s\fill\type Or *s\fill\url$))
    EndIf
    If layer : opacity = 1 : EndIf
    SvgResolve(*r, *s, @*s\fill, *s\fillOpacity * opacity, @shape\fill, @fillColors)
    If *s\width > 0
      SvgResolve(*r, *s, @*s\stroke, *s\strokeOpacity * opacity, @shape\stroke, @strokeColors)
    EndIf
    If shape\fill\type = #SvgNone And shape\stroke\type = #SvgNone : ProcedureReturn : EndIf
    shape\rule = *s\rule : shape\behind = *s\behind
    shape\half = *s\width / 2 : shape\miter = *s\miter : shape\cap = *s\cap : shape\join = *s\join
    shape\matrix[0] = *s\matrix\a : shape\matrix[1] = *s\matrix\b : shape\matrix[2] = *s\matrix\c
    shape\matrix[3] = *s\matrix\d : shape\matrix[4] = *s\matrix\e : shape\matrix[5] = *s\matrix\f
    shape\clip[0] = *s\clip\left : shape\clip[1] = *s\clip\top : shape\clip[2] = *s\clip\right : shape\clip[3] = *s\clip\bottom
    If *r\edges & (#SvgRight | #SvgBottom) ; wächst mit der Oberfläche, dafür in Einheiten des Bildes
      shape\edges = *r\edges : If *r\isText : shape\edges = SvgTextEdges(*r, @*s\matrix) : EndIf
      shape\box[0] = *r\edgeBox\left : shape\box[1] = *r\edgeBox\top : shape\box[2] = *r\edgeBox\right : shape\box[3] = *r\edgeBox\bottom
      one = Sqr(*s\matrix\a * *s\matrix\a + *s\matrix\b * *s\matrix\b) : two = Sqr(*s\matrix\c * *s\matrix\c + *s\matrix\d * *s\matrix\d)
      If shape\stroke\type And (Abs(one - two) > (one + two) * 0.005 Or Abs(*s\matrix\a * *s\matrix\c + *s\matrix\b * *s\matrix\d) > one * two * 0.01)
        SvgNote(*r, "verzerrte Kontur in back-…")
      EndIf
      scale = Sqr(Abs(*s\matrix\a * *s\matrix\d - *s\matrix\b * *s\matrix\c))
      shape\half * scale
      SvgBake(*r, @*s\matrix)
      If shape\edges & #SvgLeft And shape\edges & #SvgRight : SvgSplitMiddle(*r, 0, (shape\box[0] + shape\box[2]) * 0.5) : EndIf
      If shape\edges & #SvgTop And shape\edges & #SvgBottom : SvgSplitMiddle(*r, 1, (shape\box[1] + shape\box[3]) * 0.5) : EndIf
      shape\matrix[0] = 1 : shape\matrix[1] = 0 : shape\matrix[2] = 0 : shape\matrix[3] = 1 : shape\matrix[4] = 0 : shape\matrix[5] = 0
    EndIf
    shape\commandCount = *r\commandCount : shape\pointCount = *r\pointCount
    shape\commands = @*r\commands() : shape\points = @*r\points()
    If shape\stroke\type : SvgDashes(*r, *s, @shape, scale) : EndIf
    If layer : SvgLayerBegin(*r, *s\opacity) : EndIf
    SvgAdd(*r, @shape)
    If layer : SvgLayerEnd(*r) : EndIf
  EndProcedure

  ; Schneidet am Rechteck von (0, 0) bis (w, h) ab, wie es SVG für <symbol> und ein <svg> im Bild vorsieht. Ist es gedreht,
  ; gilt das kleinste Rechteck darum
  Procedure SvgClipView(*r.SvgReader, *s.SvgState, w.d, h.d)
    Protected box.SvgBox, i, x.d, y.d
    If *s\open : ProcedureReturn : EndIf
    If SvgUpright(@*s\matrix) = 0 : SvgNote(*r, "gedrehter Ausschnitt") : EndIf
    box\left = 1e30 : box\top = 1e30 : box\right = -1e30 : box\bottom = -1e30
    For i = 0 To 3
      x = 0 : If i & 1 : x = w : EndIf
      y = 0 : If i & 2 : y = h : EndIf
      SvgBoxPoint(@box, *s\matrix\a * x + *s\matrix\c * y + *s\matrix\e, *s\matrix\b * x + *s\matrix\d * y + *s\matrix\f)
    Next
    If box\left > *s\clip\left : *s\clip\left = box\left : EndIf : If box\right < *s\clip\right : *s\clip\right = box\right : EndIf
    If box\top > *s\clip\top : *s\clip\top = box\top : EndIf : If box\bottom < *s\clip\bottom : *s\clip\bottom = box\bottom : EndIf
  EndProcedure

  Procedure SvgWeigh(*r.SvgReader, node) ; zählt die Attribute eines Elements mit, das nicht durch SvgStyle läuft
    If ExamineXMLAttributes(node)
      While NextXMLAttribute(node) And SvgSpend(*r, 100 + Len(XMLAttributeValue(node)) * 10) : Wend
    EndIf
  EndProcedure

  ; Ausschnitt: nur ein einzelnes Rechteck ohne Drehung
  Procedure SvgClip(*r.SvgReader, *s.SvgState)
    Protected node, child, rect, count, m.SvgMatrix, x.d, y.d, w.d, h.d, x2.d, y2.d
    If *s\clipPath$ = "" Or *s\clipPath$ = "none" : ProcedureReturn : EndIf
    node = SvgNode(*r, SvgUrl(*s\clipPath$)) : If node = 0 : ProcedureReturn : EndIf
    child = ChildXMLNode(node)
    While child And count < 2 And SvgSpend(*r, 100)
      If XMLNodeType(child) = #PB_XML_Normal And SvgName(child) : count + 1 : rect = child : EndIf
      child = NextXMLNode(child)
    Wend
    SvgWeigh(*r, node) : If count = 1 : SvgWeigh(*r, rect) : EndIf
    If count = 1 And *r\failed = 0 And SvgName(rect) = "rect" And GetXMLAttribute(rect, "rx") = "" And GetXMLAttribute(rect, "ry") = "" And GetXMLAttribute(node, "clipPathUnits") <> "objectBoundingBox"
      CopyStructure(@*s\matrix, @m, SvgMatrix)
      SvgTransform(*r, @m, GetXMLAttribute(node, "transform")) : SvgTransform(*r, @m, GetXMLAttribute(rect, "transform"))
      If SvgUpright(@m)
        x = SvgLength(GetXMLAttribute(rect, "x"), *r\viewWidth) : y = SvgLength(GetXMLAttribute(rect, "y"), *r\viewHeight)
        w = SvgLength(GetXMLAttribute(rect, "width"), *r\viewWidth) : h = SvgLength(GetXMLAttribute(rect, "height"), *r\viewHeight)
        x2 = m\a * (x + w) + m\c * (y + h) + m\e : y2 = m\b * (x + w) + m\d * (y + h) + m\f
        w = m\a * x + m\c * y + m\e : h = m\b * x + m\d * y + m\f
        If w > x2 : Swap w, x2 : EndIf : If h > y2 : Swap h, y2 : EndIf
        If w > *s\clip\left : *s\clip\left = w : EndIf : If x2 < *s\clip\right : *s\clip\right = x2 : EndIf
        If h > *s\clip\top : *s\clip\top = h : EndIf : If y2 < *s\clip\bottom : *s\clip\bottom = y2 : EndIf
        ProcedureReturn
      EndIf
    EndIf
    SvgNote(*r, "clip-path")
  EndProcedure

  ; --- Text ---

  ; Länge in <text>, dort zählt em nach der Schriftgröße
  Procedure.d SvgTextLength(text$, full.d, size.d)
    Protected value.d = SvgLength(text$, full), unit$ = LCase(Right(text$, 2))
    If (unit$ = "em" And LCase(Right(text$, 3)) <> "rem") Or unit$ = "ex" : value * size / 16 : EndIf
    ProcedureReturn value
  EndProcedure

  ; Hängt Zeichen an. Leerraum wird zu einem einzigen Leerzeichen, am Anfang entfällt er
  Procedure SvgTextAdd(*r.SvgReader, *state.SvgState, *c.Character, count)
    Protected code
    If SvgSpend(*r, count * 5) = 0 : ProcedureReturn : EndIf
    If *r\letterCount + count > ArraySize(*r\letters())
      If *r\letterCount + count > #SvgTextMax : SvgFail(*r, AUI::#ErrorCode_PictureTooBig) : ProcedureReturn : EndIf
      ReDim *r\letters((*r\letterCount + count) * 2 + 63)
    EndIf
    While count > 0
      code = *c\c : *c + SizeOf(Character) : count - 1
      If code >= 9 And code <= 13 : code = ' ' : EndIf
      If code = ' ' And *state\keep = 0
        If *r\letterCount = 0 : Continue : EndIf
        If *r\letters(*r\letterCount - 1)\code = ' ' : Continue : EndIf
      EndIf
      *r\letters(*r\letterCount)\code = code : *r\letters(*r\letterCount)\state = *state : *r\letters(*r\letterCount)\flags = 0
      *r\letterCount + 1
    Wend
  EndProcedure

  ; Verteilt x, y, dx oder dy auf die Zeichen ab first, das innere Element geht vor
  Procedure SvgTextSet(*r.SvgReader, text$, first, flag, full.d, size.d)
    Protected *c.Character = @text$, *start, value.d, i = first
    If text$ = "" : ProcedureReturn : EndIf
    Repeat
      SvgSkip(@*c) : *start = *c
      While *c\c > ' ' And *c\c <> ',' : *c + SizeOf(Character) : Wend
      If *c = *start Or i >= *r\letterCount : Break : EndIf
      value = SvgTextLength(PeekS(*start, (*c - *start) / SizeOf(Character)), full, size)
      With *r\letters(i)
        If \flags & flag = 0
          \flags | flag
          Select flag
            Case #SvgSetX : \x = value
            Case #SvgSetY : \y = value
            Case #SvgSetDx : \dx = value
            Case #SvgSetDy : \dy = value
          EndSelect
        EndIf
      EndWith
      i + 1
      If i < *r\letterCount And *r\letters(i)\code & $FC00 = $DC00 : i + 1 : EndIf ; zweite Hälfte eines Zeichens
    ForEver
  EndProcedure

  ; Sammelt die Zeichen eines <text> oder <tspan> samt allem darin
  Procedure SvgTextCollect(*r.SvgReader, node, *s.SvgState, odd$, depth)
    Protected first = *r\letterCount, text$ = GetXMLNodeText(node), length = Len(text$), child = ChildXMLNode(node)
    Protected position, offset, more$, name$, i, *state.SvgState, s.SvgState
    *r\nodes + 1
    If *r\nodes > #SvgNodesMax Or depth > #SvgDepthMax : SvgFail(*r, AUI::#ErrorCode_PictureTooBig) : ProcedureReturn : EndIf
    LastElement(*r\textStates()) : AddElement(*r\textStates())
    *state = @*r\textStates() : CopyStructure(*s, *state, SvgState)
    For i = #SvgUnder To #SvgStrike
      If *state\line[i] = *s ; *s gilt nur bis zum nächsten Element
        *state\line[i] = *state : *state\face[i] = *state
      ElseIf *state\line[i] And ListSize(*r\textStates()) = 1 ; von außerhalb: die Schrift ist die von <text>
        *state\face[i] = *state
      EndIf
    Next
    While child And *r\failed = 0
      offset = position + GetXMLNodeOffset(child) ; gezählt ab dem vorigen Unterelement
      If offset > length : offset = length : EndIf
      If offset > position : SvgTextAdd(*r, *state, @text$ + position * SizeOf(Character), offset - position) : position = offset : EndIf
      Select XMLNodeType(child)
        Case #PB_XML_CData : more$ = GetXMLNodeText(child) : SvgTextAdd(*r, *state, @more$, Len(more$))
        Case #PB_XML_Normal
          name$ = SvgName(child)
          Select name$
            Case "tspan", "a"
              CopyStructure(*state, @s, SvgState) : SvgStyle(*r, @s, child, name$) : s\opacity * *state\opacity
              If s\display : SvgTextCollect(*r, child, @s, *state\odd$, depth + 1) : EndIf
            Case "", "title", "desc", "metadata", "style", "script"
            Default : SvgNote(*r, name$)
          EndSelect
      EndSelect
      child = NextXMLNode(child)
    Wend
    If position < length : SvgTextAdd(*r, *state, @text$ + position * SizeOf(Character), length - position) : EndIf
    If *r\letterCount = first Or *r\failed : ProcedureReturn : EndIf
    SvgTextSet(*r, GetXMLAttribute(node, "x"), first, #SvgSetX, *r\viewWidth, *state\fontSize)
    SvgTextSet(*r, GetXMLAttribute(node, "y"), first, #SvgSetY, *r\viewHeight, *state\fontSize)
    SvgTextSet(*r, GetXMLAttribute(node, "dx"), first, #SvgSetDx, *r\viewWidth, *state\fontSize)
    SvgTextSet(*r, GetXMLAttribute(node, "dy"), first, #SvgSetDy, *r\viewHeight, *state\fontSize)
    If GetXMLAttribute(node, "rotate") : SvgNote(*r, "rotate") : EndIf
    If GetXMLAttribute(node, "textLength") : SvgNote(*r, "textLength") : EndIf
    For i = 1 To CountString(*state\odd$, ",") ; nur, was nicht schon außen galt
      name$ = StringField(*state\odd$, i, ",") : If FindString(odd$, name$ + ",") = 0 : SvgNote(*r, name$) : EndIf
    Next
  EndProcedure

  Procedure SvgFontExists(*r.SvgReader, name$)
    Protected key$ = LCase(name$), exists
    If FindMapElement(*r\fonts(), key$) : ProcedureReturn *r\fonts() : EndIf
    exists = OutlineFamily(name$)
    If exists = 0 And AUI::LastError() : SvgFail(*r, AUI::LastError()) : EndIf
    *r\fonts(key$) = exists
    ProcedureReturn exists
  EndProcedure

  ; Sucht aus font-family die erste Schrift, die es gibt. Steht am Ende des Namens eine Stärke, wie bei
  ; "Segoe UI Semibold", darf auch nur die Familie davor da sein, dann kommt die Stärke nach *weight
  Procedure.s SvgFamily(*r.SvgReader, list$, *weight.Long)
    Protected i, name$, first$, last$, position
    For i = 1 To CountString(list$, ",") + 1
      If SvgSpend(*r, 1000) = 0 : Break : EndIf
      name$ = Trim(Trim(Trim(Trim(StringField(list$, i, ",")), "'"), #DQUOTE$))
      last$ = LCase(name$)
      Select last$
        Case "" : Continue
        Case "sans-serif", "system-ui", "ui-sans-serif", "-apple-system", "blinkmacsystemfont" : name$ = #SvgFont
        Case "serif", "ui-serif" : name$ = "Times New Roman"
        Case "monospace", "ui-monospace" : name$ = "Consolas"
      EndSelect
      If first$ = "" : first$ = name$ : EndIf
      If SvgFontExists(*r, name$) : ProcedureReturn name$ : EndIf
      last$ = StringField(name$, CountString(name$, " ") + 1, " ")
      position = FindString(",thin=100,extralight=200,light=300,semilight=350,regular=400,medium=500,semibold=600,demibold=600,bold=700,extrabold=800,black=900,heavy=900,", "," + LCase(last$) + "=")
      If position And Len(last$) < Len(name$) And last$
        name$ = RTrim(Left(name$, Len(name$) - Len(last$)))
        If SvgFontExists(*r, name$)
          *weight\l = Val(Mid(",thin=100,extralight=200,light=300,semilight=350,regular=400,medium=500,semibold=600,demibold=600,bold=700,extrabold=800,black=900,heavy=900,", position + Len(last$) + 2, 3))
          ProcedureReturn name$
        EndIf
      EndIf
    Next
    If first$ : SvgNote(*r, "Schrift " + Left(first$, 40)) : EndIf
    ProcedureReturn #SvgFont
  EndProcedure

  ; Holt die Umrisse der Zeichen first bis last und hängt sie an die Stücke. Ausgabe: 0, wenn keins entsteht
  Procedure SvgTextPiece(*r.SvgReader, first, last)
    Protected *state.SvgState = *r\letters(first)\state, text$ = Space(last - first + 1), i, size.d = *state\fontSize, weight.l = *state\weight, family$, *outline
    If Not (size > 0 And size < 1e6) : ProcedureReturn #False : EndIf
    For i = first To last : PokeC(@text$ + (i - first) * SizeOf(Character), *r\letters(i)\code) : Next
    family$ = SvgFamily(*r, SvgKept(*state\family), @weight)
    If *r\failed : ProcedureReturn #False : EndIf
    If SvgSpend(*r, 10000) = 0 : ProcedureReturn #False : EndIf
    *outline = OutlineCreate(family$, size, weight, *state\italic, *state\spacing, text$)
    If *outline = 0 : SvgFail(*r, AUI::LastError()) : ProcedureReturn #False : EndIf
    LastElement(*r\pieces()) : AddElement(*r\pieces())
    *r\pieces()\outline = *outline : *r\pieces()\state = *state
    ProcedureReturn #True
  EndProcedure

  ; Hängt ein Stück an den Pfad an
  Procedure SvgTextPath(*r.SvgReader, *piece.SvgPiece)
    Protected i, *o.SvgOutline = *piece\outline, *command.Ascii = *o\commands, *point.Float = *o\points
    If *r\commandCount + *o\commandCount > ArraySize(*r\commands()) : ReDim *r\commands((*r\commandCount + *o\commandCount) * 2) : EndIf
    For i = 1 To *o\commandCount : *r\commands(*r\commandCount) = *command\a : *r\commandCount + 1 : *command + 1 : Next
    If (*r\pointCount + *o\pointCount) * 2 > ArraySize(*r\points()) : ReDim *r\points((*r\pointCount + *o\pointCount) * 4) : EndIf
    For i = *r\pointCount To *r\pointCount + *o\pointCount - 1
      *r\points(i * 2) = *piece\x + *point\f : *point + 4
      *r\points(i * 2 + 1) = *piece\y + *point\f : *point + 4
    Next
    *r\pointCount + *o\pointCount
  EndProcedure

  ; Schiebt die Stücke ab *first nach text-anchor, zusammen reichen sie von start bis stop
  Procedure SvgTextAnchor(*r.SvgReader, *first.SvgPiece, start.d, stop.d)
    Protected shift.d
    If *first = 0 : ProcedureReturn : EndIf
    shift = (start - stop) * *first\state\anchor / 2
    ChangeCurrentElement(*r\pieces(), *first)
    Repeat : *r\pieces()\x + shift : Until NextElement(*r\pieces()) = 0
  EndProcedure

  ; Bestimmt Lage und Dicke der Striche nach der Schrift von *s
  Procedure SvgRuler(*r.SvgReader, *s.SvgState)
    Protected weight.l = *s\weight, silent = *r\silent, family$, *o.SvgOutline
    If *s\ruled : ProcedureReturn : EndIf
    *s\ruled = #True
    If Not (*s\fontSize > 0 And *s\fontSize < 1e6) : ProcedureReturn : EndIf
    *r\silent = #True : family$ = SvgFamily(*r, SvgKept(*s\family), @weight) : *r\silent = silent ; eine fehlende Schrift meldet schon der Text
    If *r\failed : ProcedureReturn : EndIf
    *o = OutlineCreate(family$, *s\fontSize, weight, *s\italic, 0, " ")
    If *o = 0 : SvgFail(*r, AUI::LastError()) : ProcedureReturn : EndIf
    *s\ruleTop[#SvgUnder] = *o\underTop : *s\ruleSize[#SvgUnder] = *o\underSize
    *s\ruleTop[#SvgOver] = -*o\ascent : *s\ruleSize[#SvgOver] = *o\underSize
    *s\ruleTop[#SvgStrike] = *o\strikeTop : *s\ruleSize[#SvgStrike] = *o\strikeSize
    OutlineFree(*o)
  EndProcedure

  Procedure SvgLineBox(*r.SvgReader, *box.SvgBox) ; hängt ein Rechteck an und leert es
    If *box\right > *box\left And *box\bottom > *box\top
      SvgMoveTo(*r, *box\left, *box\top) : SvgLineTo(*r, *box\right, *box\top) : SvgLineTo(*r, *box\right, *box\bottom) : SvgLineTo(*r, *box\left, *box\bottom)
      SvgCommand(*r, #SvgClose)
    EndIf
    *box\right = *box\left
  EndProcedure

  ; Zeichnet die gesammelten Rechtecke: Sichtbar und deckend wie der Text dort, Farbe von dem Element, das den
  ; Strich angibt
  Procedure SvgLineDraw(*r.SvgReader, *state.SvgState, line)
    Protected s.SvgState, *from.SvgState = *state\line[line]
    CopyStructure(*state, @s, SvgState) : s\rule = 0
    CopyStructure(@*from\fill, @s\fill, SvgPaint) : CopyStructure(@*from\stroke, @s\stroke, SvgPaint) : CopyStructure(@*from\current, @s\current, SvgPaint)
    s\fillOpacity = *from\fillOpacity : s\strokeOpacity = *from\strokeOpacity : s\width = *from\width : s\miter = *from\miter
    s\join = *from\join : s\behind = *from\behind : s\dash = *from\dash : s\dashOffset = *from\dashOffset
    If *from\lineColor\type
      CopyStructure(@*from\lineColor, @s\fill, SvgPaint) : s\fillOpacity = 1 : s\stroke\type = #SvgNone : s\stroke\url$ = ""
    EndIf
    If *from\lineOdd$ And *r\commandCount : SvgNote(*r, *from\lineOdd$) : EndIf
    SvgDraw(*r, @s)
    *r\commandCount = 0 : *r\pointCount = 0
  EndProcedure

  ; Zieht eine Art von Strichen an allen Stücken. Was nahtlos aneinander liegt, wird ein Rechteck
  Procedure SvgTextLines(*r.SvgReader, line)
    Protected box.SvgBox, top.d, size.d, *state.SvgState, *last.SvgState, *face.SvgState
    *r\commandCount = 0 : *r\pointCount = 0
    ForEach *r\pieces()
      With *r\pieces()
        *state = \state
        If *last And (*state\line[line] <> *last\line[line] Or *state\opacity <> *last\opacity Or *state\hidden <> *last\hidden)
          SvgLineBox(*r, @box) : SvgLineDraw(*r, *last, line) : *last = 0
        EndIf
        If *state\line[line]
          *last = *state : *face = *state\face[line] : SvgRuler(*r, *face)
          top = \y + *face\ruleTop[line] : size = *face\ruleSize[line]
          If box\right > box\left And Abs(\x - box\right) < size * 0.01 And Abs(top - box\top) < size * 0.01
            box\right = \x + \outline\width
          Else
            SvgLineBox(*r, @box)
            box\left = \x : box\right = \x + \outline\width : box\top = top : box\bottom = top + size
          EndIf
        EndIf
      EndWith
      If *r\failed : ProcedureReturn : EndIf
    Next
    If *last : SvgLineBox(*r, @box) : SvgLineDraw(*r, *last, line) : EndIf
  EndProcedure

  Procedure SvgSeen(*s.SvgState) ; ist von einem Text mit diesen Eigenschaften etwas zu sehen?
    If *s\hidden Or Not (*s\opacity > 0 And *s\fontSize > 0) : ProcedureReturn #False : EndIf
    If (*s\fill\url$ Or (*s\fill\type And *s\fill\alpha > 0)) And *s\fillOpacity > 0 : ProcedureReturn #True : EndIf
    ProcedureReturn Bool((*s\stroke\url$ Or (*s\stroke\type And *s\stroke\alpha > 0)) And *s\strokeOpacity > 0 And *s\width > 0)
  EndProcedure

  ; Merkt sich einen Text im Hintergrund der Oberfläche, damit ihn Screenreader finden. Seine Lage ist *r\textBox
  Procedure SvgSpeak(*r.SvgReader, *s.SvgState, text$)
    Protected box.SvgBox, i, x.d, y.d, width.d = AUI::PictureWidth(*r\picture), height.d = AUI::PictureHeight(*r\picture)
    text$ = SvgTrim(text$)
    If text$ = "" : ProcedureReturn : EndIf
    box\left = 1e30 : box\top = 1e30 : box\right = -1e30 : box\bottom = -1e30
    For i = 0 To 3
      x = *r\textBox\left : If i & 1 : x = *r\textBox\right : EndIf
      y = *r\textBox\top : If i & 2 : y = *r\textBox\bottom : EndIf
      SvgBoxPoint(@box, *s\matrix\a * x + *s\matrix\c * y + *s\matrix\e, *s\matrix\b * x + *s\matrix\d * y + *s\matrix\f)
    Next
    If box\left < *s\clip\left : box\left = *s\clip\left : EndIf : If box\right > *s\clip\right : box\right = *s\clip\right : EndIf
    If box\top < *s\clip\top : box\top = *s\clip\top : EndIf : If box\bottom > *s\clip\bottom : box\bottom = *s\clip\bottom : EndIf
    If box\left < 0 : box\left = 0 : EndIf : If box\right > width : box\right = width : EndIf
    If box\top < 0 : box\top = 0 : EndIf : If box\bottom > height : box\bottom = height : EndIf
    If Not (box\right > box\left And box\bottom > box\top) : ProcedureReturn : EndIf ; steht außerhalb
    *r\spoken + 1
    If *r\spoken > #SvgSpokenMax : SvgNote(*r, "mehr als " + Str(#SvgSpokenMax) + " Texte, für Screenreader fehlt der Rest") : ProcedureReturn : EndIf
    LastElement(*r\items()) : AddElement(*r\items())
    With *r\items()
      \kind$ = "text" : \text$ = text$ : \owner = *r\owner
      \box\left = Round(box\left, #PB_Round_Down) : \box\top = Round(box\top, #PB_Round_Down)
      \box\right = Round(box\right, #PB_Round_Up) : \box\bottom = Round(box\bottom, #PB_Round_Up)
      \edges = #SvgLeft | #SvgTop : If *r\edges & (#SvgRight | #SvgBottom) : \edges = SvgTextEdges(*r, @*s\matrix) : EndIf
    EndWith
  EndProcedure

  ; Zeichnet oder misst ein <text>. Gesetzt wird in Stücken gleicher Eigenschaft, danach ist Text ein Pfad
  ; wie jeder andere. Mit x oder y beginnt ein neuer Abschnitt, jeder richtet sich für sich aus
  Procedure SvgTextDraw(*r.SvgReader, *s.SvgState, node, depth)
    Protected i, j, k, last, x.d, y.d, start.d, *chunk.SvgPiece, *state.SvgState, shift.d, *o.SvgOutline
    Protected spoken$, *spoken.Character, oldX.d, oldY.d, speak = Bool(*r\view And *r\measure = 0 And *r\silent = 0 And *r\alone = 0)
    *r\letterCount = 0 : ClearList(*r\textStates()) : ClearList(*r\pieces())
    SvgTextCollect(*r, node, *s, "", depth) : SvgSpend(*r, *r\letterCount * 300)
    last = *r\letterCount - 1
    If speak : spoken$ = Space(*r\letterCount * 2) : *spoken = @spoken$ : speak = Bool(*spoken) : EndIf
    For i = 0 To last ; Leerzeichen am Ende eines Abschnitts zählen nicht
      If *r\letters(i)\code = ' ' And *r\letters(i)\state\keep = 0
        If i = last : *r\letters(i)\code = 0 : ElseIf *r\letters(i + 1)\flags & (#SvgSetX | #SvgSetY) : *r\letters(i)\code = 0 : EndIf
      EndIf
    Next
    i = 0
    While i <= last And *r\failed = 0
      With *r\letters(i)
        *state = \state : oldX = x : oldY = y
        If \flags & (#SvgSetX | #SvgSetY)
          SvgTextAnchor(*r, *chunk, start, x) : *chunk = 0
          If \flags & #SvgSetX : x = \x : EndIf
          If \flags & #SvgSetY : y = \y : EndIf
        EndIf
        If \flags & #SvgSetDx : x + \dx : EndIf
        If \flags & #SvgSetDy : y + \dy : EndIf
      EndWith
      j = i
      While j < last And *r\letters(j + 1)\flags = 0 And *r\letters(j + 1)\state = *state And *r\letters(j + 1)\code : j + 1 : Wend
      If speak And SvgSeen(*state)
        ; Eine neue Zeile oder eine Lücke trennt Wörter, bloßes Unterschneiden und Hochstellen nicht
        If Abs(y - oldY) > *state\fontSize * 0.5 Or x - oldX > *state\fontSize * 0.2 Or oldX - x > *state\fontSize * 0.5 : *spoken\c = ' ' : *spoken + SizeOf(Character) : EndIf
        For k = i To j ; ohne die Zeichen von Symbolschriften
          If *r\letters(k)\code And (*r\letters(k)\code < $E000 Or *r\letters(k)\code > $F8FF) : *spoken\c = *r\letters(k)\code : *spoken + SizeOf(Character) : EndIf
        Next
      EndIf
      If *r\letters(i)\code And SvgTextPiece(*r, i, j)
        With *r\pieces()
          *o = \outline : \x = x
          Select *state\baseline
            Case 1 : shift = *o\xHeight / 2
            Case 2 : shift = (*o\ascent - *o\descent) / 2
            Case 3 : shift = *o\ascent * 0.8
            Case 4 : shift = *o\ascent
            Case 5 : shift = -*o\descent
            Default : shift = 0
          EndSelect
          \y = y + shift
          If *chunk = 0 : *chunk = @*r\pieces() : start = x : EndIf
          x + *o\width
        EndWith
      EndIf
      i = j + 1
    Wend
    SvgTextAnchor(*r, *chunk, start, x)

    *r\textBox\left = 1e30 : *r\textBox\top = 1e30 : *r\textBox\right = -1e30 : *r\textBox\bottom = -1e30
    ForEach *r\pieces()
      With *r\pieces()
        SvgBoxPoint(@*r\textBox, \x, \y - \outline\ascent)
        SvgBoxPoint(@*r\textBox, \x + \outline\width, \y + \outline\descent)
      EndWith
    Next
    If speak : *spoken\c = 0 : EndIf
    If speak And *r\failed = 0 : SvgSpeak(*r, *s, PeekS(@spoken$)) : EndIf ; PeekS, damit auch die Länge stimmt
    *r\isText = #True : *state = 0
    If *r\failed = 0 : SvgTextLines(*r, #SvgUnder) : EndIf
    If *r\failed = 0 : SvgTextLines(*r, #SvgOver) : EndIf
    ForEach *r\pieces() ; Stücke mit demselben Aussehen ergeben zusammen eine Form
      If *r\pieces()\state <> *state
        If *state And *r\failed = 0 : SvgDraw(*r, *state) : EndIf
        *state = *r\pieces()\state : *state\rule = 0 : *r\commandCount = 0 : *r\pointCount = 0
      EndIf
      SvgTextPath(*r, @*r\pieces())
    Next
    If *state And *r\failed = 0 : SvgDraw(*r, *state) : EndIf
    If *r\failed = 0 : SvgTextLines(*r, #SvgStrike) : EndIf
    ForEach *r\pieces() : OutlineFree(*r\pieces()\outline) : Next
    *r\isText = #False : ClearList(*r\pieces())
  EndProcedure

  ; Passt eine viewBox in ein Rechteck mit der Ecke (0, 0) ein. 0, wenn sie unbrauchbar ist
  Procedure SvgViewBox(*r.SvgReader, *m.SvgMatrix, node, width.d, height.d)
    Protected text$ = GetXMLAttribute(node, "viewBox"), *p = @text$, i, sx.d, sy.d, align$, n.SvgMatrix, Dim v.d(3)
    If text$ = "" : ProcedureReturn #False : EndIf
    For i = 0 To 3 : If SvgNumber(@*p, @v(i)) = 0 : ProcedureReturn #False : EndIf : Next
    If Not (v(2) > 0 And v(3) > 0) : ProcedureReturn #False : EndIf
    sx = width / v(2) : sy = height / v(3)
    align$ = GetXMLAttribute(node, "preserveAspectRatio")
    If FindString(align$, "none") = 0
      If FindString(align$, "slice") : If sy > sx : sx = sy : EndIf : ElseIf sy < sx : sx = sy : EndIf
      sy = sx
    EndIf
    SvgMatrixSet(@n, sx, 0, 0, sy, 0, 0)
    If FindString(align$, "xMax") : n\e = width - v(2) * sx : ElseIf FindString(align$, "xMin") = 0 : n\e = (width - v(2) * sx) / 2 : EndIf
    If FindString(align$, "YMax") : n\f = height - v(3) * sy : ElseIf FindString(align$, "YMin") = 0 : n\f = (height - v(3) * sy) / 2 : EndIf
    n\e - v(0) * sx : n\f - v(1) * sy
    SvgMultiply(*m, @n) : *r\viewWidth = v(2) : *r\viewHeight = v(3)
    ProcedureReturn #True
  EndProcedure

  Declare SvgElement(*r.SvgReader, node, *parent.SvgState, depth)
  Declare SvgSurvey(*r.SvgReader, node, *parent.SvgState, depth, measure)
  Declare SvgContent(*r.SvgReader, node, *parent.SvgState, depth)
  Declare.s SvgNamed(*r.SvgReader, node, *name.String, *edges.Long, report)

  Procedure SvgChosen(*r.SvgReader, node) ; Zeigt <switch> dieses Element, wenn es das erste solche ist?
    SvgWeigh(*r, node)
    ProcedureReturn Bool(SvgName(node) And GetXMLAttribute(node, "requiredExtensions") = "" And GetXMLAttribute(node, "systemLanguage") = "")
  EndProcedure

  Procedure SvgChildren(*r.SvgReader, node, *s.SvgState, depth, first = #False)
    Protected child = ChildXMLNode(node)
    While child And *r\failed = 0 And SvgSpend(*r, 20)
      If XMLNodeType(child) = #PB_XML_Normal
        If first = #False
          SvgElement(*r, child, *s, depth)
        ElseIf SvgChosen(*r, child)
          SvgElement(*r, child, *s, depth) : Break ; <switch>
        EndIf
      EndIf
      child = NextXMLNode(child)
    Wend
  EndProcedure

  ; --- Oberfläche ---

  ; Zerlegt einen Namen wie "button-save-rb". Ausgabe: Art oder leer, *name nur "button-save",
  ; *edges die Ränder oder 0, wenn keine dastehen
  Procedure.s SvgSplit(text$, *name.String, *edges.Long)
    Protected kind$, last$, i, bit, edges, count
    text$ = LCase(Trim(ReplaceString(ReplaceString(text$, "_x2D_", "-", #PB_String_NoCase), "_x5F_", "_", #PB_String_NoCase)))
    *edges\l = 0 : *name\s = text$
    count = CountString(text$, "-") + 1 : last$ = StringField(text$, count, "-") : kind$ = StringField(text$, 1, "-")
    If kind$ = "" Or FindString(kind$, ",") : ProcedureReturn "" : EndIf
    If FindString(#SvgKinds, "," + kind$ + ",") = 0 : ProcedureReturn "" : EndIf
    If kind$ <> "back" And StringField(text$, 2, "-") = "" : ProcedureReturn "" : EndIf ; der Name fehlt
    If count > 1
      If count > 2 Or kind$ = "back"
        For i = 1 To Len(last$)
          bit = FindString("lrtb", Mid(last$, i, 1))
          If bit = 0 Or edges & (1 << (bit - 1)) : edges = 0 : Break : EndIf
          edges | 1 << (bit - 1)
        Next
      EndIf
      If edges
        *name\s = Left(text$, Len(text$) - Len(last$) - 1)
        If edges & (#SvgLeft | #SvgRight) = 0 : edges | #SvgLeft : EndIf
        If edges & (#SvgTop | #SvgBottom) = 0 : edges | #SvgTop : EndIf
        *edges\l = edges
      EndIf
    EndIf
    ProcedureReturn kind$
  EndProcedure

  Procedure.s SvgLetters(text$) ; der Anfang aus a bis z
    Protected *c.Character = @text$, count
    If *c : While *c\c >= 'a' And *c\c <= 'z' : *c + SizeOf(Character) : count + 1 : Wend : EndIf
    ProcedureReturn Left(text$, count)
  EndProcedure

  ; Sieht ein Name, der keiner ist, nach einem vertippten aus? Zum Beispiel "buton-save", "button_save"
  ; oder nur "button"
  Procedure SvgSuspect(text$)
    Protected first$, next$
    text$ = LCase(Trim(text$)) : first$ = SvgLetters(text$) : next$ = Mid(text$, Len(first$) + 1)
    If FindString(#SvgCommon, "," + first$ + ",") : ProcedureReturn #False : EndIf ; auch "Group 5"
    If (next$ = "" Or next$ = "-") And first$ <> "back" : ProcedureReturn Bool(first$ <> "" And FindString(#SvgKinds, "," + first$ + ",")) : EndIf
    If first$ = "" Or SvgLetters(Mid(next$, 2)) = "" : ProcedureReturn #False : EndIf
    If Left(next$, 1) = "-" : ProcedureReturn #True : EndIf
    ProcedureReturn Bool(FindString("_.: ", Left(next$, 1)) And FindString(#SvgKinds, "," + first$ + ","))
  EndProcedure

  ; Sammelt in *r\letters() den sichtbaren Text eines Elements samt <tspan> darin. *s\keep muss 0 sein
  Procedure SvgText(*r.SvgReader, node, *s.SvgState, depth)
    Protected text$ = GetXMLNodeText(node), length = Len(text$), child = ChildXMLNode(node), position, offset, more$, name$, s.SvgState
    *r\nodes + 1
    If *r\nodes > #SvgNodesMax Or depth > #SvgDepthMax : SvgFail(*r, AUI::#ErrorCode_PictureTooBig) : ProcedureReturn : EndIf
    If SvgSpend(*r, length * 10) = 0 : ProcedureReturn : EndIf
    While child And *r\failed = 0 And SvgSpend(*r, 20)
      offset = position + GetXMLNodeOffset(child) ; wie in SvgTextCollect
      If offset > length : offset = length : EndIf
      If offset > position And *s\hidden = 0 : SvgTextAdd(*r, *s, @text$ + position * SizeOf(Character), offset - position) : EndIf
      If offset > position : position = offset : EndIf
      Select XMLNodeType(child)
        Case #PB_XML_CData : more$ = GetXMLNodeText(child) : If *s\hidden = 0 And more$ : SvgTextAdd(*r, *s, @more$, Len(more$)) : EndIf
        Case #PB_XML_Normal
          name$ = SvgName(child)
          Select name$
            Case "", "title", "desc", "metadata", "style", "script"
            Default
              CopyStructure(*s, @s, SvgState) : SvgStyle(*r, @s, child, name$) : s\keep = #False
              If s\display
                If GetXMLAttribute(child, "x") Or GetXMLAttribute(child, "y") Or GetXMLAttribute(child, "dy") : SvgTextAdd(*r, @s, @" ", 1) : EndIf ; neue Zeile
                SvgText(*r, child, @s, depth + 1)
              EndIf
          EndSelect
      EndSelect
      child = NextXMLNode(child)
    Wend
    If position < length And *s\hidden = 0 : SvgTextAdd(*r, *s, @text$ + position * SizeOf(Character), length - position) : EndIf
  EndProcedure

  Procedure SvgAbout(node, name$) ; <title> oder <desc> des Elements oder 0
    Protected child = ChildXMLNode(node)
    While child
      If XMLNodeType(child) = #PB_XML_Normal And SvgName(child) = name$ : Break : EndIf
      child = NextXMLNode(child)
    Wend
    ProcedureReturn child
  EndProcedure

  ; Sammelt alle <text> darin, die zu sehen sind. Das Element selbst zählt immer, es ist nur ein Platzhalter. Bei einem
  ; Behälter (first <> 0) endet das nach dem ersten Text, der zu keinem Control darin gehört, und ein <title> geht vor
  Procedure SvgTexts(*r.SvgReader, node, *parent.SvgState, depth, first)
    Protected child, name$ = SvgName(node), s.SvgState, id.String, edges.l
    *r\nodes + 1
    If *r\nodes > #SvgNodesMax Or depth > #SvgDepthMax : SvgFail(*r, AUI::#ErrorCode_PictureTooBig) : ProcedureReturn : EndIf
    CopyStructure(*parent, @s, SvgState) : SvgStyle(*r, @s, node, name$) : s\keep = #False
    If depth = 0 : s\hidden = #False : ElseIf s\display = 0 : ProcedureReturn : EndIf
    Select name$
      Case "text" : SvgTextAdd(*r, @s, @" ", 1) : SvgText(*r, node, @s, depth)
      Case "use"
        child = SvgLinked(*r, node)
        If child : *r\inside + 1 : SvgTexts(*r, child, @s, depth + 1, first) : *r\inside - 1 : EndIf ; Namen darin zählen nicht
      Case "g", "a", "svg", "switch", "symbol"
        If first And depth
          child = SvgAbout(node, "title") : If child : SvgText(*r, child, @s, depth) : ProcedureReturn : EndIf
        EndIf
        child = ChildXMLNode(node)
        While child And *r\failed = 0 And (first = 0 Or *r\letterCount = 0) And SvgSpend(*r, 20)
          If XMLNodeType(child) = #PB_XML_Normal And SvgName(child) <> "symbol" And (name$ <> "switch" Or SvgChosen(*r, child))
            If first = 0 Or *r\inside Or SvgNamed(*r, child, @id, @edges, #False) = "" : SvgTexts(*r, child, @s, depth + 1, first) : EndIf
            If name$ = "switch" : Break : EndIf
          EndIf
          child = NextXMLNode(child)
        Wend
    EndSelect
  EndProcedure

  ; Ausgabe: der Text im Element about, zum Beispiel <title>. Ohne about der, den man in node sieht, siehe SvgTexts
  Procedure.s SvgTold(*r.SvgReader, about, node = 0, *parent.SvgState = 0, first = #False)
    Protected text$, *c.Character, i, measure = *r\measure, s.SvgState
    *r\letterCount = 0 : *r\measure = #SvgMeasurePlace ; hier ohne Meldungen
    If about : SvgText(*r, about, @s, 0) : ElseIf node : SvgTexts(*r, node, *parent, 0, first) : EndIf
    *r\measure = measure
    If *r\letterCount : If *r\letters(*r\letterCount - 1)\code = ' ' : *r\letterCount - 1 : EndIf : EndIf
    *r\told + *r\letterCount
    If *r\told > #SvgToldMax : SvgFail(*r, AUI::#ErrorCode_PictureTooBig) : EndIf
    If *r\letterCount = 0 Or *r\failed : ProcedureReturn "" : EndIf
    text$ = Space(*r\letterCount) : *c = @text$
    For i = 0 To *r\letterCount - 1 : *c\c = *r\letters(i)\code : *c + SizeOf(Character) : Next
    ProcedureReturn text$
  EndProcedure

  Procedure SvgNested(*r.SvgReader, node, depth) ; Controls in einem Control gibt es nicht
    Protected child = ChildXMLNode(node), name.String, edges.l
    If depth > #SvgDepthMax : ProcedureReturn : EndIf
    While child
      If XMLNodeType(child) = #PB_XML_Normal
        If SvgNamed(*r, child, @name, @edges, #False) <> "" : SvgNote(*r, "Name in einem Control " + name\s) : EndIf
        SvgNested(*r, child, depth + 1)
      EndIf
      child = NextXMLNode(child)
    Wend
  EndProcedure

  ; Liest ein Element in ein eigenes Bild, so groß wie in *item angegeben. Ausgabe: das Bild, bei Fehler 0
  Procedure SvgInto(*r.SvgReader, node, *parent.SvgState, depth, *item.SvgItem)
    Protected s.SvgState, picture = *r\picture, result, layer = Bool(*r\fade < 1)
    With *item\box
      *r\picture = PictureCreate(*item\width, *item\height)
      If *r\picture = 0
        SvgFail(*r, AUI::LastError())
      Else
        CopyStructure(*parent, @s, SvgState)
        s\matrix\e - \left : s\matrix\f - \top
        s\clip\left - \left : s\clip\right - \left : s\clip\top - \top : s\clip\bottom - \top
        If layer : SvgLayerBegin(*r, *r\fade) : EndIf ; in einem Behälter erst um "back-..."
        SvgContent(*r, node, @s, depth)
        If layer : SvgLayerEnd(*r) : EndIf
      EndIf
    EndWith
    result = *r\picture : *r\picture = picture
    ProcedureReturn result
  EndProcedure

  ; Liest, was in einem Behälter liegt: Namen und Gruppen "back-...", alles andere ist sein Platzhalter
  Procedure SvgContainer(*r.SvgReader, node, *parent.SvgState, depth, *item.SvgItem)
    Protected *owner = *r\owner, silent = *r\silent, edges = *r\edges, shown = *r\shown
    *r\owner = *item : *r\silent = #True : *r\edges = 0
    If *item\kind$ = "page" : *r\shown = node : EndIf
    *item\picture = SvgInto(*r, node, *parent, depth, *item)
    *r\owner = *owner : *r\silent = silent : *r\edges = edges : *r\shown = shown
  EndProcedure

  ; Merkt sich ein Control. Das Element selbst ist nur ein Platzhalter, außer bei Bildern
  Procedure SvgControl(*r.SvgReader, node, *parent.SvgState, depth, kind$, name$, edges)
    Protected item.SvgItem, *item.SvgItem, oldEdges, about, width.d, container = Bool(FindString(#SvgContainers, "," + kind$ + ","))
    If container = 0 : SvgNested(*r, node, depth) : EndIf
    If FindMapElement(*r\names(), name$) : SvgNote(*r, "doppelter Name " + name$) : ProcedureReturn : EndIf
    item\kind$ = kind$ : item\name$ = name$ : item\owner = *r\owner
    If kind$ = "page" ; so groß wie die Fläche unter den Reitern
      item\box\top = #SvgStrip : item\box\right = item\owner\box\right - item\owner\box\left : item\box\bottom = item\owner\box\bottom - item\owner\box\top
      CopyStructure(@item\box, @*r\box, SvgBox)
    ElseIf container ; seine Fläche ist das, was keinen Namen hat
      *r\bare = #True : SvgSurvey(*r, node, *parent, depth, #SvgMeasurePlace) : *r\bare = #False
      If *r\box\left > *r\box\right : SvgSurvey(*r, node, *parent, depth, #SvgMeasurePlace) : EndIf
    ElseIf kind$ = "image" : SvgSurvey(*r, node, *parent, depth, #SvgMeasureAll)
    Else : SvgSurvey(*r, node, *parent, depth, #SvgMeasurePlace) : EndIf
    If *r\failed : ProcedureReturn : EndIf
    CopyStructure(@*r\box, @item\box, SvgBox)
    Select kind$
      Case "label", "button", "checkbox", "option", "switch", "field", "readonly", "editor" : item\text$ = SvgTold(*r, SvgAbout(node, "title"), node, *parent)
      Case "group", "page"
        item\text$ = SvgTold(*r, SvgAbout(node, "title"), node, *parent, #True)
        If kind$ = "page" And item\text$ = "" : item\text$ = Mid(name$, 6) : EndIf ; ein Reiter ohne Text wäre nicht zu finden
      Default : item\spoken$ = SvgTold(*r, SvgAbout(node, "title")) ; zu sehen ist er nirgends
    EndSelect
    about = SvgAbout(node, "desc") : If about : item\spoken$ = SvgTold(*r, about) : EndIf
    If *r\failed : ProcedureReturn : EndIf
    If kind$ = "label"
      If *r\hasText And *r\textAnchor = 1 : item\flags = AUI::#Label_Center : ElseIf *r\hasText And *r\textAnchor = 2 : item\flags = AUI::#Label_Right : EndIf
      If *r\hasText And item\box\left > item\box\right ; nur Text: Platz nach der Schrift der Controls
        width = BoardTextWidth(*r\view, item\text$) + 2
        item\box\left = *r\textX - width * *r\textAnchor / 2 : item\box\right = item\box\left + width
        item\box\top = *r\textY - *r\textSize * 0.35 - #SvgLabelHeight / 2 : item\box\bottom = item\box\top + #SvgLabelHeight
      EndIf
    EndIf
    With item\box
      If kind$ = "image"
        \left = Round(\left + 0.01, #PB_Round_Down) : \top = Round(\top + 0.01, #PB_Round_Down)
        \right = Round(\right - 0.01, #PB_Round_Up) : \bottom = Round(\bottom - 0.01, #PB_Round_Up)
      Else
        \left = Round(\left + 0.5, #PB_Round_Down) : \top = Round(\top + 0.5, #PB_Round_Down)
        \right = Round(\right + 0.5, #PB_Round_Down) : \bottom = Round(\bottom + 0.5, #PB_Round_Down)
      EndIf
      If Not (\right > \left And \bottom > \top And \left > -1e6 And \top > -1e6 And \right < 1e6 And \bottom < 1e6)
        SvgNote(*r, "ohne Fläche " + name$) : ProcedureReturn
      EndIf
      If edges = 0 And *r\edges ; wie ein Teil der Gruppe "back-...", zu der es gehört
        edges = SvgSide(@item\box, @*r\edgeBox, *r\edges, #SvgLeft | #SvgRight, #SvgTop | #SvgBottom)
      EndIf
      If edges = 0 : edges = #SvgLeft | #SvgTop : EndIf
      item\edges = edges
      If item\owner : item\owner\used = #True : EndIf
      item\width = \right - \left : item\height = \bottom - \top
      If kind$ = "scroll" ; darin darf der Inhalt unten hinausragen, dann nimmt die Leiste rechts Platz weg
        SvgSurvey(*r, node, *parent, depth, #SvgMeasureOutline)
        If *r\box\bottom > \bottom
          item\height = Round(*r\box\bottom - \top, #PB_Round_Up) : If item\width > #SvgBar : item\width - #SvgBar : EndIf
        EndIf
      EndIf
    EndWith
    *r\names(name$) = 1
    LastElement(*r\items()) : AddElement(*r\items()) : CopyStructure(@item, @*r\items(), SvgItem)
    *item = @*r\items()
    If kind$ = "image"
      oldEdges = *r\edges : *r\edges = 0 : *r\inside + 1 ; das Bild wächst als Ganzes
      *r\alone + 1 : *item\picture = SvgInto(*r, node, *parent, depth, *item)
      *r\edges = oldEdges : *r\inside - 1 : *r\alone - 1
    ElseIf container
      SvgContainer(*r, node, *parent, depth, *item)
    EndIf
  EndProcedure

  Procedure SvgTextPlace(*r.SvgReader, *s.SvgState, node) ; merkt sich, wo der erste Text steht
    Protected child, x$ = GetXMLAttribute(node, "x"), y$ = GetXMLAttribute(node, "y"), x.d, y.d
    If *r\hasText Or *s\hidden : ProcedureReturn : EndIf
    child = ChildXMLNode(node)
    While child And (x$ = "" Or y$ = "") And SvgSpend(*r, 200)
      If XMLNodeType(child) = #PB_XML_Normal
        If x$ = "" : x$ = GetXMLAttribute(child, "x") : EndIf : If y$ = "" : y$ = GetXMLAttribute(child, "y") : EndIf
      EndIf
      child = NextXMLNode(child)
    Wend
    x = SvgLength(x$, *r\viewWidth) : y = SvgLength(y$, *r\viewHeight)
    *r\hasText = #True : *r\textAnchor = *s\anchor
    *r\textX = *s\matrix\a * x + *s\matrix\c * y + *s\matrix\e : *r\textY = *s\matrix\b * x + *s\matrix\d * y + *s\matrix\f
    *r\textSize = *s\fontSize * Sqr(Abs(*s\matrix\a * *s\matrix\d - *s\matrix\b * *s\matrix\c))
  EndProcedure

  ; Misst ein Element samt Inhalt nach *r\box und merkt sich seinen ersten Text
  Procedure SvgSurvey(*r.SvgReader, node, *parent.SvgState, depth, measure)
    *r\box\left = 1e30 : *r\box\top = 1e30 : *r\box\right = -1e30 : *r\box\bottom = -1e30 : *r\hasText = 0
    *r\measure = measure : SvgContent(*r, node, *parent, depth) : *r\measure = 0
  EndProcedure

  ; Hat das Element einen Namen für ein Control? Ausgabe: Art oder leer. Der Name aus Inkscape
  ; (Objekteigenschaften, "Bezeichnung") geht vor
  Procedure.s SvgNamed(*r.SvgReader, node, *name.String, *edges.Long, report)
    Protected kind$, label$ = GetXMLAttribute(node, "inkscape:label"), id$ = GetXMLAttribute(node, "id")
    If label$ : kind$ = SvgSplit(label$, *name, *edges) : EndIf
    If kind$ = "" And id$ : kind$ = SvgSplit(id$, *name, *edges) : EndIf
    If kind$ = "" And report
      If SvgSuspect(label$) : SvgNote(*r, "unbekannter Name " + Left(label$, 40))
      ElseIf SvgSuspect(id$) : SvgNote(*r, "unbekannter Name " + Left(id$, 40)) : EndIf
    EndIf
    ProcedureReturn kind$
  EndProcedure

  ; Ein Element: Control, Teil des Hintergrunds mit eigenen Rändern oder einfach Bild
  Procedure SvgElement(*r.SvgReader, node, *parent.SvgState, depth)
    Protected kind$, name$, id.String, edges.l, oldEdges = *r\edges, box.SvgBox, s.SvgState, silent = *r\silent, layer
    If *r\view And (*r\measure = 0 Or *r\bare) And *r\inside = 0 And *r\failed = 0
      name$ = SvgName(node)
      Select name$
        Case "g", "a", "svg", "switch", "use", "path", "rect", "circle", "ellipse", "line", "polyline", "polygon", "text", "image"
          *r\silent = #False : kind$ = SvgNamed(*r, node, @id, @edges, #True)
          If *r\measure
            If kind$ <> "" : *r\silent = silent : ProcedureReturn : EndIf
          ElseIf *r\owner And *r\owner\kind$ = "tabs" ; dort liegen nur Seiten
            If kind$ = "back" : kind$ = "" : ElseIf kind$ And kind$ <> "page" : SvgNote(*r, "keine Seite in tabs " + id\s) : kind$ = "" : EndIf
          ElseIf kind$ = "page"
            SvgNote(*r, "Seite ohne tabs " + id\s) : kind$ = ""
          EndIf
          *r\silent = silent
      EndSelect
    EndIf
    Select kind$
      Case "" : SvgContent(*r, node, *parent, depth)
      Case "back"
        SvgSurvey(*r, node, *parent, depth, #SvgMeasureOutline)
        If *r\box\left > *r\box\right : edges = 0 : EndIf
        CopyStructure(@*r\edgeBox, @box, SvgBox) : CopyStructure(@*r\box, @*r\edgeBox, SvgBox) : *r\edges = edges
        If *r\owner : *r\owner\used = #True : EndIf
        *r\silent = #False : layer = Bool(silent And *r\fade < 1) : If layer : SvgLayerBegin(*r, *r\fade) : EndIf
        SvgContent(*r, node, *parent, depth)
        If layer : SvgLayerEnd(*r) : EndIf : *r\silent = silent
        CopyStructure(@box, @*r\edgeBox, SvgBox) : *r\edges = oldEdges
      Default
        CopyStructure(*parent, @s, SvgState)
        *r\measure = #SvgMeasurePlace : SvgStyle(*r, @s, node, SvgName(node)) : *r\measure = 0 ; hier ohne Meldungen
        If (s\display And s\hidden = 0) Or kind$ = "page" ; die Ebenen der übrigen Seiten sind oft ausgeblendet
          *r\silent = #False : SvgControl(*r, node, *parent, depth, kind$, id\s, edges) : *r\silent = silent
        EndIf
    EndSelect
  EndProcedure

  Procedure SvgContent(*r.SvgReader, node, *parent.SvgState, depth)
    Protected name$ = SvgName(node), s.SvgState, m.SvgMatrix, target, target$, empty, w.d, h.d, viewWidth.d, viewHeight.d, layer, inner, fade.d = *r\fade
    *r\nodes + 1
    If *r\nodes > #SvgNodesMax Or depth > #SvgDepthMax : SvgFail(*r, AUI::#ErrorCode_PictureTooBig) : ProcedureReturn : EndIf
    Select name$
      Case "g", "a", "svg", "switch", "use", "path", "rect", "circle", "ellipse", "line", "polyline", "polygon", "text", "image"
      Case "", "defs", "title", "desc", "metadata", "style", "script", "symbol", "clipPath", "mask", "filter", "marker", "pattern", "linearGradient", "radialGradient", "font", "color-profile", "view", "cursor"
        ProcedureReturn ; nichts zu sehen, oder nur über einen Verweis
      Default
        SvgNote(*r, name$) : ProcedureReturn
    EndSelect
    CopyStructure(*parent, @s, SvgState)
    SvgStyle(*r, @s, node, name$)
    If node = *r\shown : s\display = #True : s\hidden = #False : EndIf
    If s\display = 0 Or (s\opacity <= 0 And *r\measure = 0) : ProcedureReturn : EndIf
    SvgTransform(*r, @s\matrix, GetXMLAttribute(node, "transform"))
    SvgClip(*r, @s)

    If *r\silent And *r\measure = 0 And FindString(",g,a,svg,switch,use,", "," + name$ + ",") = 0 : ProcedureReturn : EndIf
    *r\commandCount = 0 : *r\pointCount = 0 : *r\x = 0 : *r\y = 0
    w = *r\viewWidth : h = *r\viewHeight
    s\pathLength = SvgLength(GetXMLAttribute(node, "pathLength"), 1) : If Not (s\pathLength > 1e-6 And s\pathLength < 1e9) : s\pathLength = 0 : EndIf
    Select name$
      Case "text"
        s\pathLength = 0
        If *r\measure = #SvgMeasurePlace : SvgTextPlace(*r, @s, node) : Else : SvgTextDraw(*r, @s, node, depth) : EndIf
        ProcedureReturn
      Case "image" ; als Platzhalter zählt nur die Fläche
        If *r\measure = 0 : SvgNote(*r, name$) : ProcedureReturn : EndIf
        SvgRect(*r, node)
      Case "path" : SvgPath(*r, GetXMLAttribute(node, "d"))
      Case "rect" : SvgRect(*r, node)
      Case "polyline" : SvgPolygon(*r, GetXMLAttribute(node, "points"), #False)
      Case "polygon" : SvgPolygon(*r, GetXMLAttribute(node, "points"), #True)
      Case "line"
        SvgMoveTo(*r, SvgLength(GetXMLAttribute(node, "x1"), w), SvgLength(GetXMLAttribute(node, "y1"), h))
        SvgLineTo(*r, SvgLength(GetXMLAttribute(node, "x2"), w), SvgLength(GetXMLAttribute(node, "y2"), h))
      Case "circle", "ellipse"
        If name$ = "circle"
          viewWidth = SvgLength(GetXMLAttribute(node, "r"), Sqr((w * w + h * h) / 2)) : viewHeight = viewWidth
        Else
          viewWidth = SvgLength(GetXMLAttribute(node, "rx"), w) : viewHeight = SvgLength(GetXMLAttribute(node, "ry"), h)
        EndIf
        If viewWidth > 0 And viewHeight > 0
          SvgEllipse(*r, SvgLength(GetXMLAttribute(node, "cx"), w), SvgLength(GetXMLAttribute(node, "cy"), h), viewWidth, viewHeight)
        EndIf
      Default
        *r\fade * s\opacity
        layer = Bool(s\opacity < 1) : If layer : SvgLayerBegin(*r, s\opacity) : EndIf
        viewWidth = w : viewHeight = h
        If name$ = "use" Or name$ = "svg"
          SvgMatrixSet(@m, 1, 0, 0, 1, SvgLength(GetXMLAttribute(node, "x"), w), SvgLength(GetXMLAttribute(node, "y"), h))
          SvgMultiply(@s\matrix, @m)
          w = SvgLength(GetXMLAttribute(node, "width"), w, -1) : h = SvgLength(GetXMLAttribute(node, "height"), h, -1)
          If name$ = "use"
            target = SvgLinked(*r, node) : If target : target$ = SvgName(target) : EndIf
            *r\sized = 0 : If target$ = "svg" : *r\sized = target : *r\sizedWidth = w : *r\sizedHeight = h : EndIf
          ElseIf *r\sized = node ; was am <use> steht, geht vor
            If *r\sizedWidth >= 0 : w = *r\sizedWidth : EndIf : If *r\sizedHeight >= 0 : h = *r\sizedHeight : EndIf
            *r\sized = 0
          EndIf
          If w < 0 : w = viewWidth : EndIf : If h < 0 : h = viewHeight : EndIf
          empty = Bool((name$ = "svg" Or target$ = "symbol") And (w = 0 Or h = 0)) ; dann ist davon nichts zu sehen
        EndIf
        If empty
        ElseIf name$ = "use"
          *r\inside + 1 ; Namen im Ziel zählen nicht
          If target
            If target$ = "symbol"
              SvgStyle(*r, @s, target, "symbol") : SvgClipView(*r, @s, w, h) : SvgViewBox(*r, @s\matrix, target, w, h)
              If s\opacity > 0 Or *r\measure
                inner = Bool(s\opacity < 1) : *r\fade * s\opacity : If inner : SvgLayerBegin(*r, s\opacity) : EndIf
                SvgChildren(*r, target, @s, depth + 1)
                If inner : SvgLayerEnd(*r) : EndIf
              EndIf
            Else
              SvgElement(*r, target, @s, depth + 1)
            EndIf
          ElseIf GetXMLAttribute(node, "href") <> "" Or GetXMLAttribute(node, "xlink:href") <> ""
            SvgNote(*r, "use ohne Ziel")
          EndIf
          *r\inside - 1 : *r\sized = 0
        Else
          If name$ = "svg" : SvgClipView(*r, @s, w, h) : SvgViewBox(*r, @s\matrix, node, w, h) : EndIf
          SvgChildren(*r, node, @s, depth + 1, Bool(name$ = "switch"))
        EndIf
        *r\viewWidth = viewWidth : *r\viewHeight = viewHeight : *r\fade = fade
        If layer : SvgLayerEnd(*r) : EndIf
        ProcedureReturn
    EndSelect
    SvgDraw(*r, @s)
  EndProcedure

  ; Merkt sich alle Namen und die Regeln aus <style>
  Procedure SvgCollect(*r.SvgReader, node, depth)
    Protected child, id$, css$
    *r\nodes + 1
    If *r\nodes > #SvgNodesMax Or depth > #SvgDepthMax : SvgFail(*r, AUI::#ErrorCode_PictureTooBig) : ProcedureReturn : EndIf
    If Len(GetXMLNodeName(node)) > #SvgNameMax : SvgFail(*r, AUI::#ErrorCode_InvalidSvg) : ProcedureReturn : EndIf ; er wird ständig verglichen
    id$ = GetXMLAttribute(node, "id")
    If id$ And SvgId(*r, id$) = 0 : SvgAddId(*r, id$, node) : EndIf
    If SvgName(node) = "style"
      css$ = GetXMLNodeText(node) : child = ChildXMLNode(node)
      While child ; CDATA-Abschnitte sind eigene Knoten
        If XMLNodeType(child) = #PB_XML_CData : css$ + GetXMLNodeText(child) : EndIf
        child = NextXMLNode(child)
      Wend
      SvgSheet(*r, css$)
    EndIf
    child = ChildXMLNode(node)
    While child And *r\failed = 0
      If XMLNodeType(child) = #PB_XML_Normal : SvgCollect(*r, child, depth + 1) : EndIf
      child = NextXMLNode(child)
    Wend
  EndProcedure

  ; Streicht Texte, die ganz hinter einem Control liegen: Niemand sieht sie, zum Beispiel den Text eines gezeichneten
  ; Musters unter dem echten Button
  Procedure SvgUncover(*r.SvgReader)
    Protected NewList *covers.SvgItem(), *cover.SvgItem
    If *r\spoken = 0 : ProcedureReturn : EndIf
    ForEach *r\items()
      If FindString(#SvgOpaque, "," + *r\items()\kind$ + ",") : AddElement(*covers()) : *covers() = @*r\items() : EndIf
    Next
    ForEach *r\items()
      With *r\items()
        If \kind$ = "text"
          ForEach *covers()
            *cover = *covers()
            If *cover\owner = \owner And \box\left >= *cover\box\left - 1 And \box\right <= *cover\box\right + 1 And \box\top >= *cover\box\top - 1 And \box\bottom <= *cover\box\bottom + 1
              DeleteElement(*r\items()) : Break
            EndIf
          Next
        EndIf
      EndWith
    Next
  EndProcedure

  ; Legt die Controls in der Reihenfolge der Datei an, so läuft auch die Tabulatortaste.
  ; Ausgabe: Handle des Bretts, bei Fehler 0, dann ist nichts übrig
  Procedure SvgBoard(*r.SvgReader, width.d, height.d)
    Protected board, parent, area, control, ok, x, y, w, h, group$, designWidth = Round(width, #PB_Round_Nearest), designHeight = Round(height, #PB_Round_Nearest)
    Protected NewMap options() ; je Gruppe von Optionsfeldern das erste
    If designWidth < 1 : designWidth = 1 : EndIf : If designHeight < 1 : designHeight = 1 : EndIf
    board = BoardCreate(*r\view, designWidth, designHeight, *r\picture)
    ok = board
    SvgUncover(*r)
    ForEach *r\items()
      If ok = 0 : Break : EndIf
      With *r\items()
        x = \box\left : y = \box\top : w = \box\right - \box\left : h = \box\bottom - \box\top
        parent = board : area = *r\view : If \owner : parent = \owner\board : area = \owner\control : EndIf
        Select \kind$
          Case "text" : control = BoardText(area, \text$)
          Case "label" : control = AUI::LabelCreate(area, x, y, w, h, \text$, \flags)
          Case "button" : control = AUI::ButtonCreate(area, x, y, w, h, \text$)
          Case "checkbox" : control = AUI::CheckboxCreate(area, x, y, w, h, \text$)
          Case "switch" : control = AUI::SwitchCreate(area, x, y, w, h, \text$)
          Case "slider" : control = AUI::SliderCreate(area, x, y, w, h, 0, 100)
          Case "progress" : control = AUI::ProgressCreate(area, x, y, w, h, 0, 100)
          Case "field" : control = AUI::TextFieldCreate(area, x, y, w, h, \text$)
          Case "image" : control = AUI::ImageCreate(area, x, y, w, h, \picture)
          Case "option" ; "option-farbe-rot" und "option-farbe-blau" gehören zusammen, wenn beide im selben Behälter liegen
            group$ = Str(area) + Left(\name$, Len(\name$) - Len(StringField(\name$, CountString(\name$, "-") + 1, "-")))
            control = AUI::OptionCreate(area, x, y, w, h, \text$, options(group$))
            If options(group$) = 0 : options(group$) = control : EndIf
          Case "password"
            control = AUI::TextFieldCreate(area, x, y, w, h, "") : If control : ok = AUI::TextFieldSetPassword(control, #True) : EndIf
          Case "readonly"
            control = AUI::TextFieldCreate(area, x, y, w, h, \text$) : If control : ok = AUI::TextFieldSetReadOnly(control, #True) : EndIf
          Case "editor" : control = AUI::EditorCreate(area, x, y, w, h, \text$)
          Case "number" : control = AUI::NumberFieldCreate(area, x, y, w, h, 0, 100)
          Case "knob" : control = AUI::KnobCreate(area, x, y, w, h, 0, 100)
          Case "list" : control = AUI::ListCreate(area, x, y, w, h)
          Case "table" : control = AUI::TableCreate(area, x, y, w, h)
          Case "combo" : control = AUI::ComboCreate(area, x, y, w, h)
          Case "menubar" : control = AUI::MenuBarCreate(area, x, y, w, h)
          Case "group" : control = AUI::GroupCreate(area, x, y, w, h, \text$)
          Case "scroll" : control = AUI::ScrollAreaCreate(area, x, y, w, h)
          Case "tabs" : control = AUI::TabsCreate(area, x, y, w, h)
          Case "page" : control = AUI::TabsAdd(area, \text$)
        EndSelect
        If control = 0 : ok = 0 : EndIf
        If ok And \spoken$ : ok = AUI::ControlSetAccessibleName(control, \spoken$) : EndIf
        If ok And \kind$ <> "page" : ok = BoardAdd(parent, control, x, y, w, h, \edges) : EndIf
        If ok = 0
          SvgFail(*r, AUI::LastError())
          If control : AUI::ObjectFree(control) : EndIf
        EndIf
        If ok And \name$ : ok = BoardName(board, control, \name$) : EndIf
        \control = control
        If ok And \used And \kind$ <> "tabs" ; was darin liegt, bekommt ein eigenes Brett
          \board = BoardCreate(control, \width, \height, \picture) : ok = \board
          If ok : ok = AUI::LayoutFill(\board, 0) : EndIf
        EndIf
      EndWith
    Next
    If ok : ok = AUI::ControlResize(board, 0, 0, designWidth, designHeight) : EndIf
    If ok = 0
      SvgFail(*r, AUI::LastError())
      If board : AUI::ObjectFree(board) : board = 0 : EndIf
    EndIf
    ProcedureReturn board
  EndProcedure

  ; Baut das Bild oder, wenn view nicht 0 ist, die Oberfläche aus dem fertig gelesenen XML und gibt
  ; dieses frei
  Procedure SvgBuild(xml, view)
    Protected *r.SvgReader, root, s.SvgState, w.d, h.d, result
    SvgReport$ = ""
    If xml And XMLStatus(xml) = #PB_XML_Success : root = MainXMLNode(xml) : EndIf
    If root = 0 Or SvgName(root) <> "svg"
      If xml : SvgFreeXml(xml) : EndIf
      ErrorSet(AUI::#ErrorCode_InvalidSvg) : ProcedureReturn 0
    EndIf
    *r = AllocateStructure(SvgReader)
    If *r = 0 : SvgFreeXml(xml) : ErrorSet(AUI::#ErrorCode_OutOfMemory) : ProcedureReturn 0 : EndIf
    SvgCollect(*r, root, 0)
    SvgRulesSort(*r)

    ; Größe: Prozent und fehlende Angaben richten sich nach der viewBox
    SvgMatrixSet(@s\matrix, 1, 0, 0, 1, 0, 0)
    *r\viewWidth = 300 : *r\viewHeight = 150
    SvgViewBox(*r, @s\matrix, root, 1, 1)
    w = SvgLength(GetXMLAttribute(root, "width"), *r\viewWidth, *r\viewWidth)
    h = SvgLength(GetXMLAttribute(root, "height"), *r\viewHeight, *r\viewHeight)
    If GetXMLAttribute(root, "width") = "" And GetXMLAttribute(root, "height") : w = h * *r\viewWidth / *r\viewHeight : EndIf
    If GetXMLAttribute(root, "height") = "" And GetXMLAttribute(root, "width") : h = w * *r\viewHeight / *r\viewWidth : EndIf
    If Not (w > 0 And h > 0 And w < 1e6 And h < 1e6) : SvgFail(*r, AUI::#ErrorCode_InvalidSvg) : EndIf
    SvgMatrixSet(@s\matrix, 1, 0, 0, 1, 0, 0)
    If SvgViewBox(*r, @s\matrix, root, w, h) = 0 : *r\viewWidth = w : *r\viewHeight = h : EndIf

    s\clip\left = -1e30 : s\clip\top = -1e30 : s\clip\right = 1e30 : s\clip\bottom = 1e30
    s\fill\type = #SvgSolid : s\fill\alpha = 1 : s\stroke\alpha = 1
    s\fillOpacity = 1 : s\strokeOpacity = 1 : s\width = 1 : s\miter = 4 : s\fontSize = 16 : s\weight = 400
    *r\view = view : *r\fade = 1
    If *r\failed = 0
      *r\picture = PictureCreate(w, h)
      If *r\picture = 0 : *r\failed = AUI::LastError() : EndIf
    EndIf
    If *r\failed = 0
      SvgStyle(*r, @s, root, "svg")
      If s\display And s\opacity > 0
        *r\fade = s\opacity
        If s\opacity < 1 : SvgLayerBegin(*r, s\opacity) : EndIf
        SvgChildren(*r, root, @s, 1)
        If s\opacity < 1 : SvgLayerEnd(*r) : EndIf
      EndIf
    EndIf

    ForEach *r\report() : SvgReport$ + MapKey(*r\report()) + ": " + Str(*r\report()) + #LF$ : Next
    result = *r\picture
    If view
      If *r\failed = 0 : result = SvgBoard(*r, w, h) : EndIf
      ForEach *r\items() : If *r\items()\picture : AUI::ObjectFree(*r\items()\picture) : EndIf : Next
      If *r\picture : AUI::ObjectFree(*r\picture) : EndIf ; das Brett behält es
      If *r\failed : result = 0 : EndIf
    ElseIf *r\failed And result
      AUI::ObjectFree(result) : result = 0
    EndIf
    ErrorSet(*r\failed)
    FreeStructure(*r) : SvgFreeXml(xml)
    ProcedureReturn result
  EndProcedure

  Procedure SvgFile(file$, view)
    Protected file, size.q, *memory, xml
    If file$ : file = ReadFile(#PB_Any, file$, #PB_File_SharedRead | #PB_File_SharedWrite) : EndIf
    If file = 0 : ErrorSet(AUI::#ErrorCode_FileNotFound) : ProcedureReturn 0 : EndIf
    size = Lof(file)
    If size > #SvgBytesMax : CloseFile(file) : ErrorSet(AUI::#ErrorCode_PictureTooBig) : ProcedureReturn 0 : EndIf
    If size > 0
      *memory = AllocateMemory(size) : If *memory = 0 : CloseFile(file) : ErrorSet(AUI::#ErrorCode_OutOfMemory) : ProcedureReturn 0 : EndIf
    EndIf
    If *memory
      size = ReadData(file, *memory, size)
      If size > 0 : xml = CatchXML(#PB_Any, *memory, size) : EndIf
      FreeMemory(*memory)
    EndIf
    CloseFile(file)
    ProcedureReturn SvgBuild(xml, view)
  EndProcedure

  Procedure SvgString(svg$, view)
    If Len(svg$) * SizeOf(Character) > #SvgBytesMax * 2 : ErrorSet(AUI::#ErrorCode_PictureTooBig) : ProcedureReturn 0 : EndIf
    ProcedureReturn SvgBuild(ParseXML(#PB_Any, svg$), view)
  EndProcedure

  ; --- Öffentlich ---

  Procedure Load(file$)
    If ErrorSet(AUI::#ErrorCode_None) : ProcedureReturn SvgFile(file$, 0) : EndIf
  EndProcedure

  Procedure Parse(svg$)
    If ErrorSet(AUI::#ErrorCode_None) : ProcedureReturn SvgString(svg$, 0) : EndIf
  EndProcedure

  Procedure GuiLoad(view, file$)
    If AUI::ViewWindow(view) : ProcedureReturn SvgFile(file$, view) : EndIf
  EndProcedure

  Procedure GuiParse(view, svg$)
    If AUI::ViewWindow(view) : ProcedureReturn SvgString(svg$, view) : EndIf
  EndProcedure

  Procedure GuiControl(gui, name$)
    ProcedureReturn BoardFind(gui, LCase(name$))
  EndProcedure

  Procedure.l GuiWidth(gui)
    ProcedureReturn BoardSize(gui, 0)
  EndProcedure

  Procedure.l GuiHeight(gui)
    ProcedureReturn BoardSize(gui, 1)
  EndProcedure

  Procedure.s Report()
    ProcedureReturn SvgReport$
  EndProcedure
EndModule
