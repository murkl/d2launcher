; Game.exe denies every program access to itself, and Wine lets no privilege past
; that. Its owner may still replace the list, once the game window is there.
#NoTrayIcon
Opt("MustDeclareVars", 1)

Local Const $WRITE_DAC = 0x40000, $DACL_SECURITY_INFORMATION = 4
; Every access for administrators, which every program of the prefix is
Local Const $ACCESS = "D:(A;;0x1FFFFF;;;BA)"

If Not WinWait("[CLASS:Diablo II]", "", 300) Then Exit 2
; The game loads on behind its first window, and a thread of D2Stats can block it
; then. It is ready once it answers for a second.
Local $start = TimerInit(), $since = TimerInit(), $answer
While TimerDiff($since) < 1000
	If TimerDiff($start) > 60000 Then Exit 6
	$answer = DllCall("user32.dll", "lresult", "SendMessageTimeoutW", "hwnd", WinGetHandle("[CLASS:Diablo II]"), _
			"uint", 0, "wparam", 0, "lparam", 0, "uint", 0, "uint", 100, "dword_ptr*", 0)
	If @error Or Not $answer[0] Then $since = TimerInit()
	Sleep(20)
WEnd
Local $pid = WinGetProcess("[CLASS:Diablo II]")
Local $game = DllCall("kernel32.dll", "handle", "OpenProcess", "dword", $WRITE_DAC, "bool", False, "dword", $pid)
If @error Or Not $game[0] Then Exit 3
Local $list = DllCall("advapi32.dll", "bool", "ConvertStringSecurityDescriptorToSecurityDescriptorW", _
		"wstr", $ACCESS, "dword", 1, "ptr*", 0, "ptr", 0)
If @error Or Not $list[0] Then Exit 4
Local $set = DllCall("advapi32.dll", "bool", "SetKernelObjectSecurity", _
		"handle", $game[0], "dword", $DACL_SECURITY_INFORMATION, "ptr", $list[3])
If @error Or Not $set[0] Then Exit 5
