; When the PC was last switched on. With Fast Startup "Shut down" only sends the Windows kernel into hibernation, and GetTickCount64
; goes on counting from the last real restart. Windows logs every start as event 27 of Kernel-Boot in the System log, with its kind:
; 0 = a real start, 1 = Fast Startup, 2 = back from hibernation. Included by SysMonPB_Data.pbi, read once: during Fast Startup no
; program keeps running.

Prototype.i _SysmonEvtQuery(session.i, *path, *query, flags.l)
Prototype.l _SysmonEvtNext(result.i, count.l, *events, timeout.l, flags.l, *returned)
Prototype.l _SysmonEvtRender(context.i, event.i, flags.l, size.l, *buffer, *used, *properties)
Prototype.l _SysmonEvtClose(handle.i)
Prototype.l _SysmonUnbiasedTime(*time)

Global _gSysmonGap.q                      ; seconds GetTickCount64 counts too many: everything before the last Fast Startup
Global _gSysmonUnbiased.i

; One event as XML. now = UTC as Date(), tick = seconds the kernel has been up.
; Returns the seconds to leave out, 0 for a real start, -1 = look at the next older event
Procedure.q _SysmonGapFrom(xml.s, now.q, tick.q)
  Protected p, kind, time.s, since.q
  p = FindString(xml, "'BootType'>") : If p = 0 : ProcedureReturn -1 : EndIf
  kind = Val(ReplaceString(StringField(Mid(xml, p + 11, 12), 1, "<"), "0x", "$"))
  p = FindString(xml, "SystemTime='") : If p = 0 : ProcedureReturn -1 : EndIf
  time = Mid(xml, p + 12, 19)             ; 2026-12-27T11:11:10, UTC
  since = ParseDate("%yyyy-%mm-%ddT%hh:%ii:%ss", time) : If since <= 0 : ProcedureReturn -1 : EndIf
  since = now - since
  If since > tick : ProcedureReturn 0 : EndIf      ; from before the last real start
  If kind = 2 : ProcedureReturn -1 : EndIf
  If kind <> 1 Or since < 0 : ProcedureReturn 0 : EndIf
  ProcedureReturn tick - since
EndProcedure

Procedure _SysmonFindStart(tick.q)
  Protected EvtQuery._SysmonEvtQuery, EvtNext._SysmonEvtNext, EvtRender._SysmonEvtRender, EvtClose._SysmonEvtClose
  Protected lib = OpenLibrary(#PB_Any, "wevtapi.dll"), result, event, got.l, used.l, count.l, n, gap.q = -1, t.SYSTEMTIME, now.q
  Protected path.s = "System", query.s = "*[System[Provider[@Name='Microsoft-Windows-Kernel-Boot'] and EventID=27]]", *xml
  If lib = 0 : ProcedureReturn : EndIf
  EvtQuery = GetFunction(lib, "EvtQuery") : EvtNext = GetFunction(lib, "EvtNext") : EvtRender = GetFunction(lib, "EvtRender") : EvtClose = GetFunction(lib, "EvtClose")
  If EvtQuery And EvtNext And EvtRender And EvtClose
    GetSystemTime_(@t) : now = Date(t\wYear, t\wMonth, t\wDay, t\wHour, t\wMinute, t\wSecond)
    result = EvtQuery(0, @path, @query, $201)      ; EvtQueryChannelPath | EvtQueryReverseDirection, the newest first
    *xml = AllocateMemory(16386)
    While result And *xml And gap < 0 And n < 100
      event = 0 : n + 1
      If EvtNext(result, 1, @event, 1000, 0, @got) = 0 Or got = 0 : Break : EndIf
      FillMemory(*xml, 16386)
      If EvtRender(0, event, 1, 16384, *xml, @used, @count) : gap = _SysmonGapFrom(PeekS(*xml), now, tick) : EndIf      ; 1 = EvtRenderEventXml
      EvtClose(event)
    Wend
    If *xml : FreeMemory(*xml) : EndIf
    If result : EvtClose(result) : EndIf
  EndIf
  CloseLibrary(lib)
  If gap > 0 : _gSysmonGap = gap : EndIf
EndProcedure

; sets uptime, and awake where it is known. Under the lock
Procedure _SysmonUptime(*out.sysmon_stats, tick.q)
  Protected Unbiased._SysmonUnbiasedTime = _gSysmonUnbiased, time.q
  *out\uptime = tick - _gSysmonGap : *out\uptimeall = tick : *out\awake = -1
  If _gSysmonGap = 0 And Unbiased And Unbiased(@time) : *out\awake = time / 10000000 : EndIf
EndProcedure
