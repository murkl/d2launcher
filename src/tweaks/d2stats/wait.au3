; The game loads on behind its first window, and a thread of D2Stats can block it
; then. It is ready once it answers for a second.
#NoTrayIcon
Opt("MustDeclareVars", 1)

If Not WinWait("[CLASS:Diablo II]", "", 300) Then Exit 2
Local $start = TimerInit(), $since = TimerInit(), $answer
While TimerDiff($since) < 1000
	If TimerDiff($start) > 60000 Then Exit 3
	$answer = DllCall("user32.dll", "lresult", "SendMessageTimeoutW", "hwnd", WinGetHandle("[CLASS:Diablo II]"), _
			"uint", 0, "wparam", 0, "lparam", 0, "uint", 0, "uint", 100, "dword_ptr*", 0)
	If @error Or Not $answer[0] Then $since = TimerInit()
	Sleep(20)
WEnd
