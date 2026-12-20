; D2Stats opens in front of the running game and takes the focus more than once, so
; the game has to keep it for two seconds. Wine sends the mouse to the top window of
; its own stacking, which Xwayland leaves stale (Wine bug 61045), so the window in
; front goes on top.
#NoTrayIcon
Opt("MustDeclareVars", 1)

Local Const $SWP_KEEP = BitOR(0x1, 0x2, 0x10) ; SWP_NOSIZE, SWP_NOMOVE, SWP_NOACTIVATE
Local $start = TimerInit()
While Not BitAND(WinGetState("[CLASS:D2StatsMain]"), 2)
	If TimerDiff($start) > 30000 Then Exit 2
	Sleep(50)
WEnd
Local $since = TimerInit()
While TimerDiff($since) < 2000 And TimerDiff($start) < 40000
	If Not WinActive("[CLASS:Diablo II]") Then
		WinActivate("[CLASS:Diablo II]")
		$since = TimerInit()
	EndIf
	Sleep(50)
WEnd
Local $game = WinGetHandle("[CLASS:Diablo II]"), $stats = WinGetHandle("[CLASS:D2StatsMain]"), $last = 0, $front
While WinExists($game)
	$front = DllCall("user32.dll", "hwnd", "GetForegroundWindow")[0]
	If $front <> $last And ($front = $game Or $front = $stats) Then
		DllCall("user32.dll", "bool", "SetWindowPos", "hwnd", $front, "hwnd", 0, "int", 0, "int", 0, "int", 0, "int", 0, "uint", $SWP_KEEP)
	EndIf
	$last = $front
	Sleep(100)
WEnd
