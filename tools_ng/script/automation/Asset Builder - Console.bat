@ECHO OFF
CALL setenv.bat >NUL
SET AUTOMATION_PROCESS=%RS_TOOLSROOT%/ironlib/lib/RSG.Pipeline.Automation.Console.exe
SET ARGS=--host RSGEDIABLD5 --nopopups

CALL %AUTOMATION_PROCESS% %ARGS%