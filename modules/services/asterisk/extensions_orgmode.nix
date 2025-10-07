let
orgmode_task_schedule_extension  = builtins.readFile ./extensions_orgmode.conf;
in
''
; ------------------------------------------------------------------
; extensions.conf
; ------------------------------------------------------------------

[general]
static=yes
writeprotect=no

[from-internal]
exten => _00.,1,NoOp(Outbound via Speedport: ''${EXTEN})
 same => n,Dial(PJSIP/''${EXTEN}@speedport,45)
 same => n,Hangup()


${orgmode_task_schedule_extension}


''
