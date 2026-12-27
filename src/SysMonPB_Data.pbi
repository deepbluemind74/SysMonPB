; Systemmonitor: Messwerte lesen und Prozesse beenden, ohne Oberfläche.
; Übernommen aus der alten Fassung mit WebView2, nur die Bridge ist entfernt.
;
;   Sysmon_Read(*out.sysmon_stats)                       alles, was das Fenster zeigt
;   Sysmon_Kill(*in.sysmon_kill, *out.sysmon_killed)     einen Prozessbaum beenden, nie mit kritischen Prozessen darin
;   Sysmon_Critical(pid, name)                           ist es ein solcher?
;   Sysmon_Path(pid, name)                               die Programmdatei
;
; Beide laufen in Arbeits-Threads, deshalb mit /THREAD übersetzen.

Structure sysmon_drive
  name.s          ; "C:\"
  label.s         ; the volume's label
  fs.s            ; NTFS, FAT32, ...
  kind.s          ; fixed, removable, network
  total.q         ; bytes
  free.q          ; bytes available to this user
  active.d        ; percent of the time it was busy since the last call, -1 = not known
  read.d          ; bytes a second
  write.d
EndStructure

Structure sysmon_gpu
  name.s
  load.d          ; percent, its busiest engine as in the Task Manager
EndStructure

Structure sysmon_cpu
  load.d          ; percent busy since the last call, one logical processor
  mhz.i           ; its speed as Windows reports it
  util.d          ; percent as the Task Manager counts it: turbo speed included
EndStructure

Structure sysmon_proc
  pid.i
  name.s
  cpu.d           ; percent of the whole machine since the last call
  priv.q          ; private bytes
  ws.q            ; working set, bytes
  util.d          ; percent as the Task Manager counts it: its part of util below
  wspriv.q        ; private working set, bytes: the Task Manager's memory column
  threads.i
  handles.i
  ioread.d        ; bytes a second
  iowrite.d
EndStructure

Structure sysmon_cache
  level.i         ; 1, 2, 3
  kind.s          ; Data, Instruction, Unified
  count.i         ; how many alike (one per core, or one shared)
  kb.i            ; each one's size
  ways.i          ; associativity
  line.i          ; line size, bytes
EndStructure

Structure sysmon_temp
  zone.s          ; the ACPI thermal zone, e.g. "\_TZ.TZ00"
  celsius.d
EndStructure

Structure sysmon_stats
  clock.s         ; the machine's time, hh:mm:ss
  computer.s
  os.s
  cores.i
  cpu.d           ; percent busy since the last call
  cpuuser.d       ; the part of it in programs (user mode)
  cpukernel.d     ; and in Windows and drivers (kernel mode)
  util.d          ; percent as the Task Manager counts it: turbo speed included
  cpuname.s       ; the processor, e.g. "11th Gen Intel(R) Core(TM) i5-11500 @ 2.70GHz"
  basemhz.i
  sockets.i
  physcores.i
  cpuvendor.s     ; "GenuineIntel", "AuthenticAMD"
  cpuident.s      ; "Intel64 Family 6 Model 167 Stepping 1"
  cpufamily.i
  cpumodel.i
  cpustepping.i
  microcode.s     ; "0x40"
  instructions.s  ; "MMX, SSE, ..., AVX2, ..."
  cpumhz.d        ; the live speed, all logical processors on average
  memtotal.q      ; physical memory, bytes
  memavail.q
  commit.q        ; committed memory and its limit, bytes
  commitlimit.q
  processes.i
  threads.i
  handles.i
  uptime.q        ; seconds since the PC was switched on or restarted, sleep included
  uptimeall.q     ; the same as Windows counts it; larger after Fast Startup
  awake.q         ; uptime without sleep, -1 = unknown
  netin.d         ; bytes a second, received and sent, over the last few seconds
  netout.d
  netintotal.q    ; bytes since the adapters started
  netouttotal.q
  List cpus.sysmon_cpu()       ; each logical processor, in Windows' order
  List caches.sysmon_cache()   ; L1 data, L1 instruction, L2, L3
  List temps.sysmon_temp()     ; the ACPI thermal zones Windows reports
  List procs.sysmon_proc()     ; every process but the idle one, by pid
  List drives.sysmon_drive()
  List gpus.sysmon_gpu()       ; empty when Windows does not count it
EndStructure

; Sysmon_Kill: end a process and every process it started
Structure sysmon_kill
  pid.i
  name.s          ; as the table showed it: it is refused if the pid is now another program's
EndStructure

Structure sysmon_killed
  killed.i        ; processes ended
  failed.i        ; and not (access denied)
  denied.s        ; which, "name (pid), ..."
  message.s
EndStructure

Structure _SysmonMemStatus      ; MEMORYSTATUSEX
  dwLength.l
  dwMemoryLoad.l
  ullTotalPhys.q
  ullAvailPhys.q
  ullTotalPageFile.q
  ullAvailPageFile.q
  ullTotalVirtual.q
  ullAvailVirtual.q
  ullAvailExtendedVirtual.q
EndStructure

Structure _SysmonPerfInfo       ; PERFORMANCE_INFORMATION, 104 bytes (SIZE_T fields are 8 bytes on x64)
  cb.l
  _pad1.l                       ; PureBasic does not align: the C padding, written out
  CommitTotal.i
  CommitLimit.i
  CommitPeak.i
  PhysicalTotal.i
  PhysicalAvailable.i
  SystemCache.i
  KernelTotal.i
  KernelPaged.i
  KernelNonpaged.i
  PageSize.i
  HandleCount.l
  ProcessCount.l
  ThreadCount.l
  _pad2.l
EndStructure

; MIB_IF_ROW2 is 1352 bytes on x64; the members read here, by offset
#_SYSMON_RowSize    = 1352
#_SYSMON_RowType    = 1128     ; IFTYPE: 24 = loopback
#_SYSMON_RowFlags   = 1152     ; InterfaceAndOperStatusFlags, bit 0 HardwareInterface
#_SYSMON_RowOper    = 1156     ; IF_OPER_STATUS: 1 = up
#_SYSMON_RowInOct   = 1208     ; InOctets, .q
#_SYSMON_RowOutOct  = 1280     ; OutOctets, .q

Prototype.l _SysmonGetSystemTimes(*idle, *kernel, *user)
Prototype.l _SysmonGlobalMemoryStatusEx(*m)
Prototype.l _SysmonGetPerformanceInfo(*p, cb.l)
Prototype.q _SysmonGetTickCount64()
Prototype.l _SysmonGetIfTable2(*ppTable)
Prototype _SysmonFreeMibTable(*table)
Prototype.l _SysmonGetIfEntry2(*row)
Prototype.l _SysmonNtQuerySystemInformation(class.l, *buf, size.l, *needed)
Prototype.i _SysmonCreateToolhelp32Snapshot(flags.l, pid.l)
Prototype.l _SysmonProcess32W(snap.i, *entry)
Prototype.l _SysmonGetProcessTimes(h.i, *create, *exit, *kernel, *user)

; PROCESSENTRY32W on x64, 568 bytes: what is read, by offset
#_SYSMON_PeSize    = 568
#_SYSMON_PePid     = 8          ; th32ProcessID .l
#_SYSMON_PeName    = 44         ; szExeFile, 260 wide characters
; SYSTEM_PROCESS_INFORMATION on x64: what is read, by offset
#_SYSMON_PiThreads = 4          ; .l
#_SYSMON_PiWSPriv  = 8          ; WorkingSetPrivateSize .q
#_SYSMON_PiCycles  = 24         ; CycleTime .q
#_SYSMON_PiCreated = 32         ; .q, 100 ns, like the next two
#_SYSMON_PiUser    = 40
#_SYSMON_PiKernel  = 48
#_SYSMON_PiName    = 56         ; UNICODE_STRING: length in bytes .u, the text's address at 8
#_SYSMON_PiPid     = 80         ; .i
#_SYSMON_PiHandles = 96         ; .l
#_SYSMON_PiWS      = 144        ; WorkingSetSize
#_SYSMON_PiPriv    = 200        ; PrivatePageCount, in bytes
#_SYSMON_PiRead    = 232        ; ReadTransferCount .q
#_SYSMON_PiWrite   = 240        ; WriteTransferCount .q

; a process's last reading, for the differences
Structure _SysmonProcPrev
  created.q       ; its creation time: a pid used again by a new process starts afresh
  cpu.q           ; kernel + user time, 100 ns
  cycles.q
  rd.q
  wr.q
  at.q            ; ElapsedMilliseconds of the reading
  seen.i
EndStructure

; SYSTEM_PROCESSOR_PERFORMANCE_INFORMATION: 48 bytes a processor
#_SYSMON_CpuMax      = 64
#_SYSMON_CpuInfoSize = 48       ; IdleTime .q @0, KernelTime .q @8 (includes idle), UserTime .q @16

Global _gSysmonLock.i = CreateMutex()
Global _gSysmonReady.i
Global _gSysmonTimes.i, _gSysmonMem.i, _gSysmonPerf.i, _gSysmonTick.i, _gSysmonIfTable.i, _gSysmonFreeMib.i
Global _gSysmonIdle.q, _gSysmonBusy.q, _gSysmonHave.i
Global _gSysmonUser.q                          ; user time at the last call
Global _gSysmonCpuName.s, _gSysmonBaseMhz.i, _gSysmonSockets.i, _gSysmonPhys.i
Global _gSysmonPowerInfo.i                     ; CallNtPowerInformation
Prototype.l _SysmonCallNtPowerInformation(level.l, *in, inSize.l, *out, outSize.l)
Prototype.l _SysmonGetLogicalProcessorInformation(*buf, *size)
Global _gSysmonNtQuery.i
Global _gSysmonIfEntry.i, Dim _gSysmonLuid.q(15), _gSysmonLuidCount.i, _gSysmonLuidAge.i   ; the real adapters, see _SysmonNet()
Global Dim _gSysmonCpuIdle.q(#_SYSMON_CpuMax - 1), Dim _gSysmonCpuBusy.q(#_SYSMON_CpuMax - 1)
Global _gSysmonCpuCount.i       ; processors in the last reading, 0 before the first
Global _gSysmonCpuAt.q          ; when that reading was taken (ElapsedMilliseconds)
Global _gSysmonSnap.i, _gSysmonP32First.i, _gSysmonP32Next.i, _gSysmonPTimes.i
Global NewMap _gSysmonPrev._SysmonProcPrev()   ; by Str(pid)

; Windows updates the adapters' byte counters in bursts, so the change over one
; second is often 0 and then a double share. The rates are taken over the last
; few seconds instead: the readings of the last #_SYSMON_NetSpan ms are kept.
#_SYSMON_NetSamples = 16
#_SYSMON_NetSpan = 3000
Structure _SysmonNetSample
  at.q
  in.q
  out.q
EndStructure
Global Dim _gSysmonNet._SysmonNetSample(#_SYSMON_NetSamples - 1)
Global _gSysmonNetCount.i

; ---- the processor in detail (the window's CPU tab, after CPU-Z)
;
; Live speed: the performance counter "% Processor Performance" (Processor
; Information object), as Task Manager shows it: the base speed times that
; percentage, which goes past 100 under turbo (PDH_FMT_NOCAP100). Each logical
; processor has its own, instance "0,N" (group 0, processor N).
; Temperature: the ACPI thermal zones' counter, "Thermal Zone Information",
; which is a firmware sensor (often the motherboard's), not the cores. Core
; temperatures and voltages, as CPU-Z shows them, are read from the
; processor's model-specific registers, which needs a kernel driver: this app
; installs none.
; Identification: the registry (VendorIdentifier, Identifier with family, model
; and stepping, Update Revision = the microcode), the caches from
; GetLogicalProcessorInformation (RelationCache entries), the instruction sets
; from IsProcessorFeaturePresent.

Prototype.l _SysmonPdhOpenQuery(*source, user.i, *query)
Prototype.l _SysmonPdhAddEnglishCounter(query.i, path.p-unicode, user.i, *counter)
Prototype.l _SysmonPdhCollectQueryData(query.i)
Prototype.l _SysmonPdhGetFormattedCounterArray(counter.i, format.l, *size, *count, *items)
Prototype.l _SysmonIsProcessorFeaturePresent(feature.l)

#_SYSMON_PdhDouble = $200 | $8000     ; PDH_FMT_DOUBLE | PDH_FMT_NOCAP100

Global _gSysmonPdhCollect.i, _gSysmonPdhArray.i
Global _gSysmonPdhQuery.i, _gSysmonPdhPerf.i, _gSysmonPdhUtil.i, _gSysmonPdhTempHP.i, _gSysmonPdhTemp.i
Global _gSysmonVendor.s, _gSysmonIdent.s, _gSysmonFamily.i, _gSysmonModel.i, _gSysmonStepping.i
Global _gSysmonMicrocode.s, _gSysmonInstructions.s
Global NewList _gSysmonCaches.sysmon_cache()

XIncludeFile "SysMonPB_Devices.pbi"
XIncludeFile "SysMonPB_Uptime.pbi"

; the API functions, looked up once (all present since Windows 7)
Procedure _SysmonInit()
  Protected k, ip, GetTickCount64._SysmonGetTickCount64
  If _gSysmonReady : ProcedureReturn : EndIf
  k = OpenLibrary(#PB_Any, "kernel32.dll")
  If k
    _gSysmonTimes = GetFunction(k, "GetSystemTimes")
    _gSysmonMem = GetFunction(k, "GlobalMemoryStatusEx")
    _gSysmonPerf = GetFunction(k, "K32GetPerformanceInfo")
    _gSysmonTick = GetFunction(k, "GetTickCount64")
    _gSysmonSnap = GetFunction(k, "CreateToolhelp32Snapshot")
    _gSysmonP32First = GetFunction(k, "Process32FirstW")
    _gSysmonP32Next = GetFunction(k, "Process32NextW")
    _gSysmonPTimes = GetFunction(k, "GetProcessTimes")
    _gSysmonUnbiased = GetFunction(k, "QueryUnbiasedInterruptTime")
    GetTickCount64 = _gSysmonTick : If GetTickCount64 : _SysmonFindStart(GetTickCount64() / 1000) : EndIf
  EndIf
  k = OpenLibrary(#PB_Any, "ntdll.dll")
  If k
    _gSysmonNtQuery = GetFunction(k, "NtQuerySystemInformation")
  EndIf
  ; the processor: its name and base speed from the registry, sockets and
  ; physical cores from GetLogicalProcessorInformation (24-32 bytes an entry:
  ; Relationship .l at 8; 0 = a core, 3 = a package, that is a socket)
  Protected hKey.i, type.l, size.l, mhz.l, buf.s, GLPI._SysmonGetLogicalProcessorInformation, *lp, lpSize.l, e.i
  If RegOpenKeyEx_(#HKEY_LOCAL_MACHINE, "HARDWARE\DESCRIPTION\System\CentralProcessor\0", 0, #KEY_READ, @hKey) = 0
    buf = Space(256) : size = 512
    If RegQueryValueEx_(hKey, "ProcessorNameString", 0, @type, @buf, @size) = 0
      _gSysmonCpuName = Trim(PeekS(@buf))
    EndIf
    size = 4
    If RegQueryValueEx_(hKey, "~MHz", 0, @type, @mhz, @size) = 0 : _gSysmonBaseMhz = mhz : EndIf
    buf = Space(256) : size = 512
    If RegQueryValueEx_(hKey, "VendorIdentifier", 0, @type, @buf, @size) = 0
      _gSysmonVendor = Trim(PeekS(@buf))
    EndIf
    ; "Intel64 Family 6 Model 167 Stepping 1"
    buf = Space(256) : size = 512
    If RegQueryValueEx_(hKey, "Identifier", 0, @type, @buf, @size) = 0
      _gSysmonIdent = Trim(PeekS(@buf))
      _gSysmonFamily = Val(StringField(_gSysmonIdent, 3, " "))
      _gSysmonModel = Val(StringField(_gSysmonIdent, 5, " "))
      _gSysmonStepping = Val(StringField(_gSysmonIdent, 7, " "))
    EndIf
    ; the microcode revision: the high 32 bits of an 8-byte binary value
    Protected rev.q
    size = 8
    If RegQueryValueEx_(hKey, "Update Revision", 0, @type, @rev, @size) = 0 And size = 8
      _gSysmonMicrocode = "0x" + Hex((rev >> 32) & $FFFFFFFF)
    EndIf
    RegCloseKey_(hKey)
  EndIf
  k = OpenLibrary(#PB_Any, "kernel32.dll")          ; (k held ntdll by now)
  If k
    GLPI = GetFunction(k, "GetLogicalProcessorInformation")
    If GLPI
      lpSize = 0
      GLPI(0, @lpSize)
      If lpSize > 0
        *lp = AllocateMemory(lpSize)
        If *lp And GLPI(*lp, @lpSize)
          For e = 0 To lpSize / 32 - 1
            Select PeekL(*lp + e * 32 + 8)
              Case 0 : _gSysmonPhys + 1
              Case 3 : _gSysmonSockets + 1
              Case 2
                ; a cache: CACHE_DESCRIPTOR at 16 -- Level .a, Associativity .a,
                ; LineSize .w, Size .l (bytes), Type .l (0 unified, 1 instruction,
                ; 2 data); alike ones (one per core) are counted together
                Protected lvl = PeekA(*lp + e * 32 + 16), ways = PeekA(*lp + e * 32 + 17)
                Protected line = PeekW(*lp + e * 32 + 18) & $FFFF, csize = PeekL(*lp + e * 32 + 20)
                Protected kind.s, ctype = PeekL(*lp + e * 32 + 24), seen = #False
                Select ctype
                  Case 1 : kind = "Instruction"
                  Case 2 : kind = "Data"
                  Default : kind = "Unified"
                EndSelect
                ForEach _gSysmonCaches()
                  If _gSysmonCaches()\level = lvl And _gSysmonCaches()\kind = kind And _gSysmonCaches()\kb = csize / 1024
                    _gSysmonCaches()\count + 1 : seen = #True
                  EndIf
                Next
                If Not seen
                  AddElement(_gSysmonCaches())
                  _gSysmonCaches()\level = lvl : _gSysmonCaches()\kind = kind
                  _gSysmonCaches()\count = 1 : _gSysmonCaches()\kb = csize / 1024
                  _gSysmonCaches()\ways = ways : _gSysmonCaches()\line = line
                EndIf
            EndSelect
          Next
          SortStructuredList(_gSysmonCaches(), #PB_Sort_Ascending, OffsetOf(sysmon_cache\level), TypeOf(sysmon_cache\level))
        EndIf
        If *lp : FreeMemory(*lp) : EndIf
      EndIf
    EndIf
  EndIf
  k = OpenLibrary(#PB_Any, "powrprof.dll")
  If k
    _gSysmonPowerInfo = GetFunction(k, "CallNtPowerInformation")
  EndIf

  ; the instruction sets Windows reports (PF_* numbers, winnt.h)
  Protected Feature._SysmonIsProcessorFeaturePresent, ins.s
  k = OpenLibrary(#PB_Any, "kernel32.dll")
  If k : Feature = GetFunction(k, "IsProcessorFeaturePresent") : EndIf
  If Feature
    If Feature(3) : ins + ", MMX" : EndIf
    If Feature(6) : ins + ", SSE" : EndIf
    If Feature(10) : ins + ", SSE2" : EndIf
    If Feature(13) : ins + ", SSE3" : EndIf
    If Feature(36) : ins + ", SSSE3" : EndIf
    If Feature(37) : ins + ", SSE4.1" : EndIf
    If Feature(38) : ins + ", SSE4.2" : EndIf
    If Feature(39) : ins + ", AVX" : EndIf
    If Feature(40) : ins + ", AVX2" : EndIf
    If Feature(41) : ins + ", AVX-512F" : EndIf
    If Feature(28) : ins + ", RDRAND" : EndIf
    If Feature(12) : ins + ", NX" : EndIf
    If Feature(21) : ins + ", virtualization on" : EndIf
    _gSysmonInstructions = Mid(ins, 3)
  EndIf

  ; the performance counters: one query, collected on each call
  Protected Open._SysmonPdhOpenQuery, Add._SysmonPdhAddEnglishCounter, Collect._SysmonPdhCollectQueryData
  k = OpenLibrary(#PB_Any, "pdh.dll")
  If k
    Open = GetFunction(k, "PdhOpenQueryW")
    Add = GetFunction(k, "PdhAddEnglishCounterW")
    Collect = GetFunction(k, "PdhCollectQueryData")
    _gSysmonPdhCollect = Collect
    _gSysmonPdhArray = GetFunction(k, "PdhGetFormattedCounterArrayW")
    If Open And Add And Collect And _gSysmonPdhArray And Open(0, 0, @_gSysmonPdhQuery) = 0
      Add(_gSysmonPdhQuery, "\Processor Information(*)\% Processor Performance", 0, @_gSysmonPdhPerf)
      Add(_gSysmonPdhQuery, "\Processor Information(*)\% Processor Utility", 0, @_gSysmonPdhUtil)
      Add(_gSysmonPdhQuery, "\Thermal Zone Information(*)\High Precision Temperature", 0, @_gSysmonPdhTempHP)
      Add(_gSysmonPdhQuery, "\Thermal Zone Information(*)\Temperature", 0, @_gSysmonPdhTemp)
      If Add(_gSysmonPdhQuery, "\GPU Engine(*)\Utilization Percentage", 0, @_gSysmonPdhGpu) : _gSysmonPdhGpu = 0 : EndIf
      Collect(_gSysmonPdhQuery)                         ; the first sample: rates need two
    EndIf
  EndIf
  ip = OpenLibrary(#PB_Any, "iphlpapi.dll")
  If ip
    _gSysmonIfTable = GetFunction(ip, "GetIfTable2")
    _gSysmonFreeMib = GetFunction(ip, "FreeMibTable")
    _gSysmonIfEntry = GetFunction(ip, "GetIfEntry2")
  EndIf
  _gSysmonReady = #True
EndProcedure

Procedure.s _SysmonOS()
  CompilerIf Defined(PB_OS_Windows_11, #PB_Constant)
    If OSVersion() >= #PB_OS_Windows_11 : ProcedureReturn "Windows 11" : EndIf
  CompilerEndIf
  CompilerIf Defined(PB_OS_Windows_10, #PB_Constant)
    If OSVersion() >= #PB_OS_Windows_10 : ProcedureReturn "Windows 10" : EndIf
  CompilerEndIf
  ProcedureReturn "Windows"
EndProcedure

; the byte counters of the adapters found last time. Windows lists far more adapters
; (filters and the like) than there are: asking only for the real ones takes a
; fraction of the time. #False when the whole table has to be read
Procedure.i _SysmonNetQuick(*in.Quad, *out.Quad)
  Protected GetIfEntry2._SysmonGetIfEntry2 = _gSysmonIfEntry, Dim row.q(#_SYSMON_RowSize / 8), i.i, *row = @row()
  If GetIfEntry2 = 0 Or _gSysmonLuidCount = 0 Or _gSysmonLuidAge >= 10 : ProcedureReturn #False : EndIf
  _gSysmonLuidAge + 1
  *in\q = 0 : *out\q = 0
  For i = 0 To _gSysmonLuidCount - 1
    FillMemory(*row, #_SYSMON_RowSize)
    row(0) = _gSysmonLuid(i)            ; InterfaceLuid
    If GetIfEntry2(*row) <> 0 : ProcedureReturn #False : EndIf      ; unplugged
    If PeekL(*row + #_SYSMON_RowOper) = 1
      *in\q + PeekQ(*row + #_SYSMON_RowInOct)
      *out\q + PeekQ(*row + #_SYSMON_RowOutOct)
    EndIf
  Next
  ProcedureReturn #True
EndProcedure

; the network adapters' byte counters, summed; #False when there is no GetIfTable2.
; The whole table is read every ten seconds, that finds new adapters
Procedure.i _SysmonNet(*in.Quad, *out.Quad)
  Protected GetIfTable2._SysmonGetIfTable2 = _gSysmonIfTable, FreeMibTable._SysmonFreeMibTable = _gSysmonFreeMib
  Protected *table, *row, n.i, i.i
  If _SysmonNetQuick(*in, *out) : ProcedureReturn #True : EndIf
  *in\q = 0 : *out\q = 0 : _gSysmonLuidCount = 0 : _gSysmonLuidAge = 0
  If GetIfTable2 = 0 Or FreeMibTable = 0 : ProcedureReturn #False : EndIf
  If GetIfTable2(@*table) <> 0 Or *table = 0 : ProcedureReturn #False : EndIf
  n = PeekL(*table)                     ; NumEntries, then the rows from offset 8
  For i = 0 To n - 1
    *row = *table + 8 + i * #_SYSMON_RowSize
    If PeekA(*row + #_SYSMON_RowFlags) & 1 And PeekL(*row + #_SYSMON_RowType) <> 24
      If _gSysmonLuidCount <= ArraySize(_gSysmonLuid()) : _gSysmonLuid(_gSysmonLuidCount) = PeekQ(*row) : _gSysmonLuidCount + 1 : Else : _gSysmonLuidAge = 10 : EndIf
      If PeekL(*row + #_SYSMON_RowOper) = 1
        *in\q + PeekQ(*row + #_SYSMON_RowInOct)
        *out\q + PeekQ(*row + #_SYSMON_RowOutOct)
      EndIf
    EndIf
  Next
  FreeMibTable(*table)
  ProcedureReturn #True
EndProcedure

; the memory committed. GetPerformanceInfo gives it too, but counts all processes and handles
; for it, which takes longer than all the rest; those figures come from _SysmonProcs()
Procedure.i _SysmonCommit(*out.sysmon_stats)
  Protected NtQuery._SysmonNtQuerySystemInformation = _gSysmonNtQuery, Dim buf.q(127), needed.l, info.SYSTEM_INFO
  If NtQuery = 0 Or *out\processes = 0 : ProcedureReturn #False : EndIf
  If NtQuery(2, @buf(), 1024, @needed) <> 0 Or needed < 56 : ProcedureReturn #False : EndIf    ; 2 = SystemPerformanceInformation
  GetSystemInfo_(@info)
  *out\commit = (PeekL(@buf() + 48) & $FFFFFFFF) * info\dwPageSize         ; CommittedPages, CommitLimit
  *out\commitlimit = (PeekL(@buf() + 52) & $FFFFFFFF) * info\dwPageSize
  ProcedureReturn Bool(*out\commit > 0 And *out\commitlimit >= *out\commit)
EndProcedure

; each logical processor's load since the last call, into *out\cpus() (called
; under the lock: it keeps the previous times). The load is the busy time over
; the time that passed, not busy / (busy + idle): a processor asleep for the
; whole second gets almost no idle time counted (it is added when it wakes), so
; busy / (busy + idle) read 100% for an idle processor.
Procedure _SysmonCpus(*out.sysmon_stats)
  Protected NtQuery._SysmonNtQuerySystemInformation = _gSysmonNtQuery
  Protected *buf, needed.l, n.i, i.i, *p, idle.q, busy.q, dBusy.q, now.q, span.q, load.d
  If NtQuery = 0 : ProcedureReturn : EndIf
  *buf = AllocateMemory(#_SYSMON_CpuMax * #_SYSMON_CpuInfoSize)
  If *buf = 0 : ProcedureReturn : EndIf
  If NtQuery(8, *buf, #_SYSMON_CpuMax * #_SYSMON_CpuInfoSize, @needed) = 0   ; 8 = SystemProcessorPerformanceInformation
    n = needed / #_SYSMON_CpuInfoSize
    If n > #_SYSMON_CpuMax : n = #_SYSMON_CpuMax : EndIf
    now = ElapsedMilliseconds()
    span = (now - _gSysmonCpuAt) * 10000            ; in the times' 100 ns units
    For i = 0 To n - 1
      *p = *buf + i * #_SYSMON_CpuInfoSize
      idle = PeekQ(*p)
      busy = PeekQ(*p + 8) + PeekQ(*p + 16) - idle
      AddElement(*out\cpus())
      If _gSysmonCpuCount = n And span > 0
        dBusy = busy - _gSysmonCpuBusy(i)
        load = dBusy * 100.0 / span
        If load < 0 : load = 0 : EndIf
        If load > 100 : load = 100 : EndIf
        *out\cpus()\load = load : *out\cpus()\util = load
      EndIf
      _gSysmonCpuIdle(i) = idle : _gSysmonCpuBusy(i) = busy
    Next
    _gSysmonCpuCount = n : _gSysmonCpuAt = now
  EndIf
  FreeMemory(*buf)
  ; each one's speed: PROCESSOR_POWER_INFORMATION, 24 bytes, CurrentMhz .l at 8
  Protected Power._SysmonCallNtPowerInformation = _gSysmonPowerInfo, *pw, cnt.i = ListSize(*out\cpus())
  If Power And cnt > 0
    *pw = AllocateMemory(cnt * 24)
    If *pw And Power(11, 0, 0, *pw, cnt * 24) = 0     ; 11 = ProcessorInformation
      i = 0
      ForEach *out\cpus()
        *out\cpus()\mhz = PeekL(*pw + i * 24 + 8)
        i + 1
      Next
    EndIf
    If *pw : FreeMemory(*pw) : EndIf
  EndIf
EndProcedure

; one wildcard counter's values, by instance name; #False when it gave none
Procedure.i _SysmonPdhRead(counter.i, Map values.d())
  Protected GetArray._SysmonPdhGetFormattedCounterArray = _gSysmonPdhArray
  Protected size.l, count.l, r.l, *buf, i.i, *it
  ClearMap(values())
  If counter = 0 Or GetArray = 0 : ProcedureReturn #False : EndIf
  r = GetArray(counter, #_SYSMON_PdhDouble, @size, @count, 0)
  If (r & $FFFFFFFF) <> $800007D2 Or size <= 0 : ProcedureReturn #False : EndIf   ; PDH_MORE_DATA
  *buf = AllocateMemory(size)
  If *buf = 0 : ProcedureReturn #False : EndIf
  If GetArray(counter, #_SYSMON_PdhDouble, @size, @count, *buf) = 0
    ; PDH_FMT_COUNTERVALUE_ITEM_W, 24 bytes: name pointer, CStatus .l at 8, the double at 16
    For i = 0 To count - 1
      *it = *buf + i * 24
      If PeekL(*it + 8) = 0 Or PeekL(*it + 8) = 1    ; PDH_CSTATUS_VALID_DATA / NEW_DATA
        values(PeekS(PeekI(*it), -1, #PB_Unicode)) = PeekD(*it + 16)
      EndIf
    Next
  EndIf
  FreeMemory(*buf)
  ProcedureReturn Bool(MapSize(values()) > 0)
EndProcedure

; the CPU tab's figures: what the processor is, its live speed (on average and
; each logical processor's) and the thermal zones. Called under the lock.
Procedure _SysmonCpuDetails(*out.sysmon_stats)
  Protected Collect._SysmonPdhCollectQueryData = _gSysmonPdhCollect
  Protected NewMap v.d(), name.s, n.i, total.d
  *out\cpuvendor = _gSysmonVendor : *out\cpuident = _gSysmonIdent
  *out\cpufamily = _gSysmonFamily : *out\cpumodel = _gSysmonModel : *out\cpustepping = _gSysmonStepping
  *out\microcode = _gSysmonMicrocode : *out\instructions = _gSysmonInstructions
  ForEach _gSysmonCaches()
    AddElement(*out\caches())
    *out\caches() = _gSysmonCaches()
  Next
  If _gSysmonPdhQuery = 0 Or Collect = 0 : ProcedureReturn : EndIf
  Collect(_gSysmonPdhQuery)

  ; live speed: base x % Processor Performance; instances "0,N" and "_Total"
  If _SysmonPdhRead(_gSysmonPdhPerf, v())
    ForEach v()
      name = MapKey(v())
      If name = "_Total"
        *out\cpumhz = _gSysmonBaseMhz * v() / 100
      ElseIf FindString(name, "_Total") = 0 And StringField(name, 1, ",") = "0"
        n = Val(StringField(name, 2, ","))
        If SelectElement(*out\cpus(), n)
          *out\cpus()\mhz = _gSysmonBaseMhz * v() / 100
        EndIf
      EndIf
    Next
  EndIf

  ; the load as the Task Manager shows it; above 100 when the turbo runs
  If _SysmonPdhRead(_gSysmonPdhUtil, v())
    ForEach v()
      name = MapKey(v())
      If v() > 100 : v() = 100 : EndIf
      If name = "_Total"
        *out\util = v()
      ElseIf FindString(name, "_Total") = 0 And StringField(name, 1, ",") = "0"
        If SelectElement(*out\cpus(), Val(StringField(name, 2, ","))) : *out\cpus()\util = v() : EndIf
      EndIf
    Next
  EndIf

  ; the thermal zones: tenths of a kelvin, or kelvin from the older counter
  If _SysmonPdhRead(_gSysmonPdhTempHP, v())
    ForEach v()
      AddElement(*out\temps())
      *out\temps()\zone = MapKey(v())
      *out\temps()\celsius = v() / 10.0 - 273.15
    Next
  ElseIf _SysmonPdhRead(_gSysmonPdhTemp, v())
    ForEach v()
      AddElement(*out\temps())
      *out\temps()\zone = MapKey(v())
      *out\temps()\celsius = v() - 273.15
    Next
  EndIf
EndProcedure

; every process, into *out\procs(), sorted by pid (the order
; new processes are added to the table). Called under the lock: it keeps _gSysmonPrev.
; Every process in one call, no process has to be opened: it is quick, and the
; services' figures can be read without administrator rights
Procedure _SysmonProcs(*out.sysmon_stats)
  Static size.l = 1048576
  Protected NtQuery._SysmonNtQuerySystemInformation = _gSysmonNtQuery
  Protected *buf, *p, needed.l, status.l, try.i, pid.i, key.s, now.q, ms.q, cores.i, created.q, cpu.q, rd.q, wr.q, fresh.i
  Protected cycles.q, allCycles.d
  If NtQuery = 0 : ProcedureReturn : EndIf
  For try = 1 To 5                                    ; the list can grow between two calls
    *buf = AllocateMemory(size, #PB_Memory_NoClear)
    If *buf = 0 : ProcedureReturn : EndIf
    status = NtQuery(5, *buf, size, @needed)          ; SystemProcessInformation
    If status = 0 : Break : EndIf
    FreeMemory(*buf) : *buf = 0
    If status <> $C0000004 : ProcedureReturn : EndIf  ; STATUS_INFO_LENGTH_MISMATCH
    size = needed + 262144
  Next
  If *buf = 0 : ProcedureReturn : EndIf
  now = ElapsedMilliseconds()
  cores = CountCPUs(#PB_System_ProcessCPUs)
  If cores < 1 : cores = 1 : EndIf
  ForEach _gSysmonPrev() : _gSysmonPrev()\seen = #False : Next
  *p = *buf
  Repeat
    pid = PeekI(*p + #_SYSMON_PiPid)
    *out\processes + 1 : *out\threads + PeekL(*p + #_SYSMON_PiThreads) : *out\handles + PeekL(*p + #_SYSMON_PiHandles)
    If pid <> 0                                       ; not the System Idle Process
      AddElement(*out\procs())
      *out\procs()\pid = pid
      If PeekI(*p + #_SYSMON_PiName + 8) : *out\procs()\name = PeekS(PeekI(*p + #_SYSMON_PiName + 8), PeekU(*p + #_SYSMON_PiName) / 2, #PB_Unicode) : EndIf
      *out\procs()\threads = PeekL(*p + #_SYSMON_PiThreads)
      *out\procs()\handles = PeekL(*p + #_SYSMON_PiHandles)
      *out\procs()\ws = PeekQ(*p + #_SYSMON_PiWS)
      *out\procs()\priv = PeekQ(*p + #_SYSMON_PiPriv)
      *out\procs()\wspriv = PeekQ(*p + #_SYSMON_PiWSPriv)
      cycles = PeekQ(*p + #_SYSMON_PiCycles)
      created = PeekQ(*p + #_SYSMON_PiCreated) : cpu = PeekQ(*p + #_SYSMON_PiUser) + PeekQ(*p + #_SYSMON_PiKernel)
      rd = PeekQ(*p + #_SYSMON_PiRead) : wr = PeekQ(*p + #_SYSMON_PiWrite)
      key = Str(pid)
      fresh = #True
      If FindMapElement(_gSysmonPrev(), key)
        If _gSysmonPrev()\created = created : fresh = #False : EndIf
      Else
        AddMapElement(_gSysmonPrev(), key)
      EndIf
      If Not fresh
        ms = now - _gSysmonPrev()\at
        If ms > 0
          If cpu >= _gSysmonPrev()\cpu
            *out\procs()\cpu = (cpu - _gSysmonPrev()\cpu) * 100.0 / (ms * 10000.0 * cores)
            If *out\procs()\cpu > 100 : *out\procs()\cpu = 100 : EndIf
          EndIf
          If cycles > _gSysmonPrev()\cycles               ; turned into percent below
            *out\procs()\util = cycles - _gSysmonPrev()\cycles : allCycles + *out\procs()\util
          EndIf
          If rd >= _gSysmonPrev()\rd : *out\procs()\ioread = (rd - _gSysmonPrev()\rd) * 1000.0 / ms : EndIf
          If wr >= _gSysmonPrev()\wr : *out\procs()\iowrite = (wr - _gSysmonPrev()\wr) * 1000.0 / ms : EndIf
        EndIf
      EndIf
      _gSysmonPrev()\created = created : _gSysmonPrev()\cpu = cpu : _gSysmonPrev()\cycles = cycles
      _gSysmonPrev()\rd = rd : _gSysmonPrev()\wr = wr
      _gSysmonPrev()\at = now : _gSysmonPrev()\seen = #True
    EndIf
    needed = PeekL(*p) : *p + needed
  Until needed = 0
  FreeMemory(*buf)
  ; the Task Manager's way: the whole load, shared out by the clock cycles each process took
  If allCycles > 0
    ForEach *out\procs() : *out\procs()\util * *out\util / allCycles : Next
  EndIf
  ; forget the processes that have gone
  ForEach _gSysmonPrev()
    If Not _gSysmonPrev()\seen : DeleteMapElement(_gSysmonPrev()) : EndIf
  Next
  SortStructuredList(*out\procs(), #PB_Sort_Ascending, OffsetOf(sysmon_proc\pid), TypeOf(sysmon_proc\pid))
EndProcedure

Procedure _SysmonDrives(*out.sysmon_stats)
  Protected buf.s = Space(1024), n.i, p.i, root.s, kind.i, kindName.s
  Protected label.s, fs.s, free.q, total.q, totalFree.q, mode.l
  n = GetLogicalDriveStrings_(1023, @buf)
  ; GetVolumeInformation on an empty card reader or DVD drive must not put up
  ; a "no disk" box on the worker thread
  mode = SetErrorMode_(1)                ; SEM_FAILCRITICALERRORS
  p = 0
  While p < n
    root = PeekS(@buf + p * SizeOf(Character))
    If root = "" : Break : EndIf
    p + Len(root) + 1
    kind = GetDriveType_(root)
    Select kind
      Case 2 : kindName = "removable"    ; DRIVE_REMOVABLE
      Case 3 : kindName = "fixed"        ; DRIVE_FIXED
      Case 4 : kindName = "network"      ; DRIVE_REMOTE
      Default : Continue                 ; CD-ROM, RAM disk, unknown
    EndSelect
    free = 0 : total = 0 : totalFree = 0
    If GetDiskFreeSpaceEx_(root, @free, @total, @totalFree) = 0 Or total = 0
      Continue                           ; no medium in it
    EndIf
    label = Space(261) : fs = Space(261)
    If GetVolumeInformation_(root, @label, 261, 0, 0, 0, @fs, 261) = 0
      label = "" : fs = ""
    EndIf
    AddElement(*out\drives())
    *out\drives()\name = root
    *out\drives()\label = PeekS(@label)   ; the API wrote into the buffer: read up to its zero
    *out\drives()\fs = PeekS(@fs)
    *out\drives()\kind = kindName
    *out\drives()\total = total
    *out\drives()\free = free
    _SysmonDiskActivity(*out)
  Wend
  SetErrorMode_(mode)
EndProcedure

; everything the window shows, read now
Procedure Sysmon_Read(*out.sysmon_stats)
  Protected GetSystemTimes._SysmonGetSystemTimes, GlobalMemoryStatusEx._SysmonGlobalMemoryStatusEx
  Protected GetPerformanceInfo._SysmonGetPerformanceInfo, GetTickCount64._SysmonGetTickCount64
  Protected idle.q, kernel.q, user.q, busy.q, dIdle.q, dBusy.q, netIn.q, netOut.q, now.q, secs.d
  Protected mem._SysmonMemStatus, perf._SysmonPerfInfo, haveNet.i, i.i

  LockMutex(_gSysmonLock)
  _SysmonInit()
  GetSystemTimes = _gSysmonTimes : GlobalMemoryStatusEx = _gSysmonMem
  GetPerformanceInfo = _gSysmonPerf : GetTickCount64 = _gSysmonTick

  *out\clock = FormatDate("%hh:%ii:%ss", Date())
  *out\computer = ComputerName()
  *out\os = _SysmonOS()
  *out\cores = CountCPUs(#PB_System_ProcessCPUs)

  *out\cpuname = _gSysmonCpuName : *out\basemhz = _gSysmonBaseMhz
  *out\sockets = _gSysmonSockets : *out\physcores = _gSysmonPhys

  ; CPU: the change since the last call, all of it and its user / kernel parts
  now = ElapsedMilliseconds()
  If GetSystemTimes And GetSystemTimes(@idle, @kernel, @user)
    busy = kernel + user - idle
  EndIf
  If _gSysmonHave
    dIdle = idle - _gSysmonIdle : dBusy = busy - _gSysmonBusy
    If dIdle + dBusy > 0
      *out\cpu = dBusy * 100.0 / (dIdle + dBusy)
      *out\cpuuser = (user - _gSysmonUser) * 100.0 / (dIdle + dBusy)
      *out\cpukernel = *out\cpu - *out\cpuuser
      If *out\cpukernel < 0 : *out\cpukernel = 0 : EndIf
    EndIf
  EndIf
  _gSysmonIdle = idle : _gSysmonBusy = busy : _gSysmonUser = user : _gSysmonHave = #True
  *out\util = *out\cpu                    ; until the counter says better
  _SysmonCpus(*out)
  _SysmonCpuDetails(*out)
  _SysmonGpuLoad(*out)
  _SysmonProcs(*out)

  ; network: the change since the oldest reading of the last few seconds
  haveNet = _SysmonNet(@netIn, @netOut)
  If haveNet
    ; forget readings older than the span, but keep at least the newest one
    While _gSysmonNetCount > 1 And now - _gSysmonNet(1)\at >= #_SYSMON_NetSpan
      For i = 1 To _gSysmonNetCount - 1 : _gSysmonNet(i - 1) = _gSysmonNet(i) : Next
      _gSysmonNetCount - 1
    Wend
    If _gSysmonNetCount > 0
      secs = (now - _gSysmonNet(0)\at) / 1000.0
      If secs > 0
        If netIn >= _gSysmonNet(0)\in : *out\netin = (netIn - _gSysmonNet(0)\in) / secs : EndIf
        If netOut >= _gSysmonNet(0)\out : *out\netout = (netOut - _gSysmonNet(0)\out) / secs : EndIf
      EndIf
    EndIf
    If _gSysmonNetCount = #_SYSMON_NetSamples   ; full: the oldest goes
      For i = 1 To _gSysmonNetCount - 1 : _gSysmonNet(i - 1) = _gSysmonNet(i) : Next
      _gSysmonNetCount - 1
    EndIf
    _gSysmonNet(_gSysmonNetCount)\at = now
    _gSysmonNet(_gSysmonNetCount)\in = netIn
    _gSysmonNet(_gSysmonNetCount)\out = netOut
    _gSysmonNetCount + 1
  EndIf
  *out\netintotal = netIn : *out\netouttotal = netOut

  mem\dwLength = SizeOf(_SysmonMemStatus)
  If GlobalMemoryStatusEx And GlobalMemoryStatusEx(@mem)
    *out\memtotal = mem\ullTotalPhys
    *out\memavail = mem\ullAvailPhys
  EndIf
  perf\cb = SizeOf(_SysmonPerfInfo)
  If _SysmonCommit(*out) = 0 And GetPerformanceInfo And GetPerformanceInfo(@perf, SizeOf(_SysmonPerfInfo))
    *out\processes = perf\ProcessCount
    *out\threads = perf\ThreadCount
    *out\handles = perf\HandleCount
    *out\commit = perf\CommitTotal * perf\PageSize
    *out\commitlimit = perf\CommitLimit * perf\PageSize
  EndIf
  If GetTickCount64 : _SysmonUptime(*out, GetTickCount64() / 1000) : EndIf
  _SysmonDrives(*out)
  UnlockMutex(_gSysmonLock)
EndProcedure

; ---------------------------------------------------------------- ending a process tree

Prototype.l _SysmonQueryFullProcessImageName(h.i, flags.l, *path, *size)
Global Sysmon_German.i          ; the messages' language

Procedure.s _SysmonSay(english.s, german.s)
  If Sysmon_German : ProcedureReturn german : EndIf
  ProcedureReturn english
EndProcedure

; the program's file, "" when Windows does not tell or the pid is another program's by now
Procedure.s Sysmon_Path(pid, name.s)
  Protected h.i, path.s = Space(1024), size.l = 1023, ok.l
  Static k.i, Query._SysmonQueryFullProcessImageName
  If k = 0
    k = OpenLibrary(#PB_Any, "kernel32.dll")
    If k : Query = GetFunction(k, "QueryFullProcessImageNameW") : EndIf
  EndIf
  h = OpenProcess_($1000, 0, pid)                     ; PROCESS_QUERY_LIMITED_INFORMATION
  If h
    If Query : ok = Query(h, 0, @path, @size) : EndIf
    CloseHandle_(h)
  EndIf
  If ok = 0 : ProcedureReturn "" : EndIf
  path = PeekS(@path)
  If LCase(GetFilePart(path)) <> LCase(name) : ProcedureReturn "" : EndIf
  ProcedureReturn path
EndProcedure

Prototype.l _SysmonIsProcessCritical(h.i, *critical)

; Gehört der Prozess zu denen, ohne die Windows abstürzt oder den Benutzer abmeldet? Windows kennzeichnet die meisten
; selbst (IsProcessCritical, ab 8.1), auch die wichtigen unter den vielen svchost.exe. Der Name entscheidet, wenn sich
; der Prozess ohne Adminrechte nicht öffnen lässt.
Procedure.i Sysmon_Critical(pid, name.s)
  Static library, IsCritical._SysmonIsProcessCritical
  Protected h.i, critical.l
  If pid <= 4 : ProcedureReturn #True : EndIf
  Select LCase(name)
    Case "smss.exe", "csrss.exe", "wininit.exe", "winlogon.exe", "services.exe", "lsass.exe", "lsaiso.exe", "registry", "secure system", "memory compression", "vmmem"
      ProcedureReturn #True
  EndSelect
  If library = 0
    library = OpenLibrary(#PB_Any, "kernel32.dll")
    If library : IsCritical = GetFunction(library, "IsProcessCritical") : EndIf
  EndIf
  If IsCritical
    h = OpenProcess_($1000, 0, pid)                   ; PROCESS_QUERY_LIMITED_INFORMATION
    If h
      If IsCritical(h, @critical) = 0 : critical = 0 : EndIf
      CloseHandle_(h)
    EndIf
  EndIf
  ProcedureReturn Bool(critical <> 0)
EndProcedure

; One process from a snapshot, for walking the tree
Structure _SysmonTreeProc
  pid.l
  parent.l
  name.s
  created.q       ; creation time, 0 when it could not be read
EndStructure

; End a process and every process it started (its children, their
; children, ...), the deepest first, as Task Manager's "End process tree".
; Refused: the System Idle Process and System (pids 0 and 4), a pid that now
; belongs to a program of another name (the one the window showed has ended and
; the pid was used again), and a tree that holds this monitor itself.
; A child counts only if it started after its parent: Windows reuses pids, so a
; process whose parent pid belongs to a newer, unrelated process is not taken.
; Ausgabe: #True, wenn der Baum bearbeitet wurde, sonst #False und in *out\message der Grund.
Procedure.i Sysmon_Kill(*in.sysmon_kill, *out.sysmon_killed)
  Protected Snap._SysmonCreateToolhelp32Snapshot, First._SysmonProcess32W, Next_._SysmonProcess32W
  Protected Times._SysmonGetProcessTimes
  Protected snapH.i, *pe, ok.l, h.i, self.l, i.i, j.i, n.i, found.i, exited.q, k.q, u.q
  Protected NewList all._SysmonTreeProc(), NewList tree._SysmonTreeProc()
  Protected *root._SysmonTreeProc, *cur._SysmonTreeProc, rootName.s

  If *in\name = ""                                    ; without it a reused pid would go unnoticed
    *out\message = _SysmonSay("no process name given", "kein Prozessname angegeben")
    ProcedureReturn #False
  EndIf
  If *in\pid <= 4
    *out\message = _SysmonSay("System processes cannot be ended", "Systemprozesse lassen sich nicht beenden")
    ProcedureReturn #False
  EndIf
  LockMutex(_gSysmonLock)
  _SysmonInit()
  UnlockMutex(_gSysmonLock)
  Snap = _gSysmonSnap : First = _gSysmonP32First : Next_ = _gSysmonP32Next : Times = _gSysmonPTimes
  If Snap = 0 Or First = 0 Or Next_ = 0
    *out\message = _SysmonSay("cannot list processes", "die Prozesse lassen sich nicht auflisten")
    ProcedureReturn #False
  EndIf

  ; every process: pid, parent, name, creation time
  snapH = Snap(2, 0)
  If snapH = -1 Or snapH = 0
    *out\message = _SysmonSay("cannot list processes", "die Prozesse lassen sich nicht auflisten")
    ProcedureReturn #False
  EndIf
  *pe = AllocateMemory(#_SYSMON_PeSize)
  PokeL(*pe, #_SYSMON_PeSize)
  ok = First(snapH, *pe)
  While ok
    AddElement(all())
    all()\pid = PeekL(*pe + #_SYSMON_PePid)
    all()\parent = PeekL(*pe + 32)                    ; th32ParentProcessID
    all()\name = PeekS(*pe + #_SYSMON_PeName, 260, #PB_Unicode)
    h = OpenProcess_($1000, 0, all()\pid)             ; PROCESS_QUERY_LIMITED_INFORMATION
    If h
      If Times : Times(h, @all()\created, @exited, @k, @u) : EndIf
      CloseHandle_(h)
    EndIf
    ok = Next_(snapH, *pe)
  Wend
  CloseHandle_(snapH)
  FreeMemory(*pe)

  ; the root: still there, still the same program
  ForEach all()
    If all()\pid = *in\pid : *root = @all() : EndIf
  Next
  If *root = 0
    *out\message = *in\name + " (" + Str(*in\pid) + ") " + _SysmonSay("is no longer running", "läuft nicht mehr")
    ProcedureReturn #False
  EndIf
  If *in\name <> "" And LCase(*root\name) <> LCase(*in\name)
    *out\message = "PID " + Str(*in\pid) + _SysmonSay(" is now ", " ist jetzt ") + *root\name + _SysmonSay(", not ", ", nicht ") + *in\name + _SysmonSay(": nothing was ended", ": nichts wurde beendet")
    ProcedureReturn #False
  EndIf
  rootName = *root\name

  ; the tree, breadth first: the root, its children, theirs...
  AddElement(tree()) : CopyStructure(*root, @tree(), _SysmonTreeProc)
  i = 0
  While i < ListSize(tree())
    SelectElement(tree(), i)
    *cur = @tree()
    ForEach all()
      If all()\parent = *cur\pid And all()\pid <> *cur\pid And *cur\created And all()\created >= *cur\created
        found = #False
        PushListPosition(tree())
        ForEach tree()
          If tree()\pid = all()\pid : found = #True : EndIf
        Next
        PopListPosition(tree())
        If Not found
          LastElement(tree()) : AddElement(tree()) : tree() = all()
          SelectElement(tree(), i) : *cur = @tree()
        EndIf
      EndIf
    Next
    i + 1
  Wend

  self = GetCurrentProcessId_()
  ForEach tree()
    If tree()\pid = self
      *out\message = _SysmonSay("that tree holds this system monitor itself: nothing was ended", "zu diesem Baum gehört der Systemmonitor selbst: nichts wurde beendet")
      ProcedureReturn #False
    EndIf
    If Sysmon_Critical(tree()\pid, tree()\name)
      *out\message = tree()\name + " (" + Str(tree()\pid) + _SysmonSay(") is critical, Windows would crash without it: nothing was ended", ") ist kritisch, ohne ihn stürzt Windows ab: nichts wurde beendet")
      ProcedureReturn #False
    EndIf
  Next

  ; the deepest first, so no parent starts a replacement for a child just ended
  If LastElement(tree())
    Repeat
      h = OpenProcess_($0001, 0, tree()\pid)          ; PROCESS_TERMINATE
      If h And TerminateProcess_(h, 1)
        *out\killed + 1
      Else
        *out\failed + 1
        If *out\denied <> "" : *out\denied + ", " : EndIf
        *out\denied + tree()\name + " (" + Str(tree()\pid) + ")"
      EndIf
      If h : CloseHandle_(h) : EndIf
    Until PreviousElement(tree()) = 0
  EndIf
  *out\message = _SysmonSay("Ended ", "Beendet: ") + Str(*out\killed) + _SysmonSay(" of ", " von ") + Str(ListSize(tree())) + _SysmonSay(" processes in the tree of ", " Prozessen im Baum von ") + rootName + " (" + Str(*in\pid) + ")"
  If *out\failed
    *out\message + "; " + Str(*out\failed) + _SysmonSay(" could not be ended (access denied): ", " nicht beendet (Zugriff verweigert): ") + *out\denied
  EndIf
  ProcedureReturn #True
EndProcedure
