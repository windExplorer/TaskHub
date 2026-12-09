' TaskHub 真·后台启动器：隐藏窗口启动 pythonw，进程不附加任何控制台。
' 由 start_daemon.bat 调用；也可双击本文件直接后台启动（需先 uv sync）。
Option Explicit
Dim fso, ws, root, pyw, mainpy, logfile, cmd

Set fso = CreateObject("Scripting.FileSystemObject")
Set ws = CreateObject("WScript.Shell")

root = fso.GetParentFolderName(WScript.ScriptFullName)
pyw = root & "\.venv\Scripts\pythonw.exe"
mainpy = root & "\main.py"
logfile = root & "\logs\server.log"

If Not fso.FileExists(pyw) Then
    MsgBox "pythonw.exe not found. Run 'uv sync' first.", 16, "TaskHub"
    WScript.Quit 1
End If

' 确保 logs 目录存在
If Not fso.FolderExists(root & "\logs") Then
    fso.CreateFolder root & "\logs"
End If

' 引号包裹路径（防空格）。日志由 main.py 的 FileHandler 直接写 logs\server.log。
' 不要用 ws.Run：venv 的 pythonw.exe 是转发器，ws.Run 隐藏窗口启动后真正解释器的
' 进程会立刻退出（日志只到 "starting TaskHub"，托盘和端口都起不来）。
' ws.Exec 会正确保留子进程，且默认无窗口。
cmd = """" & pyw & """ """ & mainpy & """ start --tray --wait-free"
ws.Exec cmd
