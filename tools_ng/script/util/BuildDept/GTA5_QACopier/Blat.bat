@echo off
echo.

cd /d %~dp0

set EmailTo=ross.mckinstray@rockstarnorth.com,neil.walker@rockstarnorth.com
set EmailFrom=ross.mckinstray@rockstarnorth.com
set Subject=-s "blat subject error"
set Server=-server rsgediexg1.rockstar.t2.corp
set OutFile=C:\GTA5copyLog.txt

set /P statusFlag= <C:\GTA5_QACopier\statusFile.txt

if %statusFlag%==Start (
	set Subject=-s "Starting QA Copy of latest GTA5 build..."
)
if %statusFlag%==Status (
	set Subject=-s "[Status Update] - QA Copy of GTA5 build progress..."
)
if %statusFlag%==Finish (
	set Subject=-s "Finished QA Copy of GTA5 build"
)
if %statusFlag%==Error (
	set Subject=-s "Failure of QA Copy of GTA5 build!"
)


C:\"Program Files (x86)"\blat262\full\blat.exe %OutFile% -to %EmailTo% -f %EmailFrom% %Subject% %Server%
