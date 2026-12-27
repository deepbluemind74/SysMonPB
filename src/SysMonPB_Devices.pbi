; GPU-Last und Aktivität der Laufwerke, ohne Treiber und ohne Administratorrechte.
; Wird von SysMonPB_Data.pbi eingebunden und läuft wie alles dort im Arbeits-Thread, unter der Sperre von Sysmon_Read().
;
; GPU: Die Leistungszähler von Windows (ab Windows 10 1709) nennen je Prozess und Einheit einer Grafikkarte (3D, Kopieren,
; Video ...) die Auslastung. Die Last der Karte ist wie im Task-Manager die ihrer am stärksten belegten Einheit. Den Namen der
; Karte kennen die Zähler nicht, den liefert gdi32. Auch die Last käme von dort, der Aufruf dauert aber zehnmal so lange.
; Laufwerke: IOCTL_DISK_PERFORMANCE zählt gelesene und geschriebene Bytes und die Zeit, in der nichts zu tun war.

Structure _SysmonDisk                     ; letzte Lesung
  read.q : write.q : idle.q : at.q        ; at und idle in 100 ns
EndStructure

Structure _SysmonGpu
  luid.q
  name.s
EndStructure

Structure _SysmonGpuAsk                   ; D3DKMT_QUERYADAPTERINFO auf x64
  adapter.l : type.l : *data : size.l : pad.l
EndStructure

Prototype.l _SysmonKmt(*in)
Global _gSysmonPdhGpu.i                    ; der Zähler, 0 = Windows hat ihn nicht
Global NewList _gSysmonGpus._SysmonGpu(), _gSysmonGpuWait.i
Global NewMap _gSysmonDisks._SysmonDisk()

; die Grafikkarten, die selbst zeichnen. Der Ersatztreiber von Windows gehört nicht dazu
Procedure _SysmonGpuFind()
  Protected gdi, i, n, flags.l, *it, Dim all.a(4 + 16 * 20), Dim text.u(1040), ask._SysmonGpuAsk
  Protected Enumerate._SysmonKmt, Info._SysmonKmt, CloseIt._SysmonKmt
  gdi = OpenLibrary(#PB_Any, "gdi32.dll") : If gdi = 0 : ProcedureReturn : EndIf
  Enumerate = GetFunction(gdi, "D3DKMTEnumAdapters") : Info = GetFunction(gdi, "D3DKMTQueryAdapterInfo") : CloseIt = GetFunction(gdi, "D3DKMTCloseAdapter")
  If Enumerate And Info And CloseIt
    If Enumerate(@all()) = 0
      ClearList(_gSysmonGpus())
      n = PeekL(@all()) : If n > 16 : n = 16 : EndIf
      For i = 0 To n - 1                  ; D3DKMT_ADAPTERINFO, 20 Byte: Handle, LUID, zwei weitere Zahlen
        *it = @all() + 4 + i * 20 : flags = 0
        ask\adapter = PeekL(*it) : ask\type = 15 : ask\data = @flags : ask\size = 4      ; KMTQAITYPE_ADAPTERTYPE
        If Info(@ask) = 0 And flags & 1 And flags & 4 = 0
          AddElement(_gSysmonGpus()) : _gSysmonGpus()\luid = PeekQ(*it + 4) : _gSysmonGpus()\name = "GPU"
          ask\type = 8 : ask\data = @text() : ask\size = 2080      ; KMTQAITYPE_ADAPTERREGISTRYINFO, der Name steht vorn
          If Info(@ask) = 0 And PeekU(@text()) : _gSysmonGpus()\name = Trim(PeekS(@text(), 259, #PB_Unicode)) : EndIf
        EndIf
        CloseIt(*it)
      Next
    EndIf
  EndIf
  CloseLibrary(gdi)
EndProcedure

; nach _SysmonCpuDetails(), dort werden die Zähler abgefragt
Procedure _SysmonGpuLoad(*out.sysmon_stats)
  Protected GetArray._SysmonPdhGetFormattedCounterArray = _gSysmonPdhArray, size.l, count.l, *buf, *it, i, at, name.s, luid.q
  Protected NewMap busy.d(), NewMap most.d()
  If _gSysmonPdhGpu = 0 : ProcedureReturn : EndIf
  If GetArray(_gSysmonPdhGpu, #_SYSMON_PdhDouble, @size, @count, 0) & $FFFFFFFF <> $800007D2 Or size <= 0 : ProcedureReturn : EndIf      ; PDH_MORE_DATA
  *buf = AllocateMemory(size) : If *buf = 0 : ProcedureReturn : EndIf
  If GetArray(_gSysmonPdhGpu, #_SYSMON_PdhDouble, @size, @count, *buf) = 0
    For i = 0 To count - 1                ; "pid_1234_luid_0x00000000_0x0000D1F5_phys_0_eng_3_engtype_3D": alle Prozesse einer Einheit zusammen
      *it = *buf + i * 24
      If PeekL(*it + 8) = 0 Or PeekL(*it + 8) = 1
        name = PeekS(PeekI(*it), -1, #PB_Unicode) : at = FindString(name, "luid_") : If at : busy(Mid(name, at)) + PeekD(*it + 16) : EndIf
      EndIf
    Next
  EndIf
  FreeMemory(*buf)
  ForEach busy()
    luid = Val("$" + Mid(MapKey(busy()), 8, 8)) << 32 | Val("$" + Mid(MapKey(busy()), 19, 8))
    If busy() > most(Str(luid)) : most(Str(luid)) = busy() : EndIf
  Next
  If _gSysmonGpuWait > 0 : _gSysmonGpuWait - 1 : EndIf
  If _gSysmonGpuWait = 0 : _gSysmonGpuWait = 300 : _SysmonGpuFind() : EndIf      ; alle fünf Minuten, eine Karte kann dazukommen oder nach einem neuen Treiber anders heißen
  ForEach _gSysmonGpus()
    AddElement(*out\gpus()) : *out\gpus()\name = _gSysmonGpus()\name
    If FindMapElement(most(), Str(_gSysmonGpus()\luid)) : *out\gpus()\load = most() : If most() > 100 : *out\gpus()\load = 100 : EndIf : EndIf
  Next
EndProcedure

; das gerade gewählte Laufwerk in *out\drives(). Es wird ohne Lese- und Schreibzugriff geöffnet, eine ruhende Platte läuft davon nicht an
Procedure _SysmonDiskActivity(*out.sysmon_stats)
  Protected handle, got.l, secs.d, root.s = Left(*out\drives()\name, 2), Dim p.q(10), *d._SysmonDisk
  *out\drives()\active = -1
  If *out\drives()\kind = "network" : ProcedureReturn : EndIf
  handle = CreateFile_("\\.\" + root, 0, 3, 0, 3, 0, 0)      ; geteilt, OPEN_EXISTING
  If handle = -1 : ProcedureReturn : EndIf
  If DeviceIoControl_(handle, $70020, 0, 0, @p(), 88, @got, 0) And got >= 64      ; gelesen 0, geschrieben 8, Leerlauf 32, Uhr 56
    *d = FindMapElement(_gSysmonDisks(), root)
    If *d = 0
      *d = AddMapElement(_gSysmonDisks(), root)
    ElseIf p(7) > *d\at And p(0) >= *d\read And p(1) >= *d\write And p(4) >= *d\idle      ; sonst ist es ein anderes Laufwerk
      secs = (p(7) - *d\at) / 10000000.0
      *out\drives()\read = (p(0) - *d\read) / secs : *out\drives()\write = (p(1) - *d\write) / secs
      *out\drives()\active = 100 - (p(4) - *d\idle) / 100000.0 / secs : If *out\drives()\active < 0 : *out\drives()\active = 0 : EndIf
    EndIf
    *d\read = p(0) : *d\write = p(1) : *d\idle = p(4) : *d\at = p(7)
  EndIf
  CloseHandle_(handle)
EndProcedure
