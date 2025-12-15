start /WAIT %~dp0commitEmailComposer.exe %1
if EXIST %LOGNAME%.commit-release-file.bat (
	call %LOGNAME%.commit-release-file.bat
	del %LOGNAME%.commit-release-file.bat
)
