#Requires AutoHotkey v2.0
#SingleInstance Force

; Minimal foreground-only F repeater for Genshin Impact.
; It does not read or modify the game process. It only sends F while enabled.

SetTitleMatchMode 2

enabled := false
intervalMs := 180
noticeGui := 0
exitArmed := false

F8:: {
    global enabled
    enabled := !enabled
    if enabled {
        ShowNotice("Genshin F repeater", "ON - sending F", "4ADE80")
    } else {
        ShowNotice("Genshin F repeater", "OFF - paused", "FACC15")
    }
}

F9:: {
    global exitArmed

    if !exitArmed {
        exitArmed := true
        ShowNotice("Genshin F repeater", "Press F9 again to exit", "FB7185", 1800)
        SetTimer DisarmExit, -2200
        return
    }

    exitArmed := false
    ShowNotice("Genshin F repeater", "EXIT - closing", "FB7185", 650)
    SetTimer () => ExitApp(), -750
}

SetTimer RepeatF, intervalMs

RepeatF() {
    global enabled
    if !enabled {
        return
    }

    title := WinGetTitle("A")
    process := WinGetProcessName("A")

    if (process = "YuanShen.exe" || process = "GenshinImpact.exe" || InStr(title, "Genshin Impact")) {
        Send "{f}"
    }
}

ShowNotice(title, status, accentColor := "FFFFFF", durationMs := 1100) {
    global noticeGui

    HideNotice()

    noticeGui := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x20")
    noticeGui.BackColor := "171717"
    noticeGui.MarginX := 16
    noticeGui.MarginY := 12

    noticeGui.SetFont("s10 cFFFFFF", "Segoe UI Semibold")
    noticeGui.AddText("w270", title)

    noticeGui.SetFont("s9 c" accentColor, "Segoe UI")
    noticeGui.AddText("xm y+5 w270", status)

    noticeGui.SetFont("s8 cA3A3A3", "Segoe UI")
    noticeGui.AddText("xm y+8 w270", "F8 toggle    F9 exit")

    noticeGui.Show("AutoSize NoActivate")
    WinSetTransparent 236, "ahk_id " noticeGui.Hwnd

    noticeGui.GetPos(, , &width, &height)
    x := A_ScreenWidth - width - 28
    y := A_ScreenHeight - height - 72
    noticeGui.Show("x" x " y" y " NoActivate")

    SetTimer HideNotice, -durationMs
}

HideNotice() {
    global noticeGui
    if IsObject(noticeGui) {
        try noticeGui.Destroy()
    }
    noticeGui := 0
}

DisarmExit() {
    global exitArmed
    exitArmed := false
}
