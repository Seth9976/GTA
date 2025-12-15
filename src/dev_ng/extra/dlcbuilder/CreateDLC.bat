::@ECHO OFF

set nsisdir=C:\Program Files (x86)\NSIS\
set nsistool=makensis.exe
set nsiscmd=/v4
set patchdir=X:\gta5\src\dev_ng\extra\dlcbuilder
set patchfile=%patchdir%\GTAV_DLCBuilder.nsi

cd /d %nsisdir%
makensis.exe /v4 %patchfile%
exit



