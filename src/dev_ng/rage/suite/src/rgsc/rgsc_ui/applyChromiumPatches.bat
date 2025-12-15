@echo on
for /f %%a IN ('dir /b ..\..\..\..\3rdParty\Berkelium\patches\*.*') do patch --directory=..\..\..\..\3rdParty\chromium\chromium\src\ --binary --verbose -p0 --backup -B ..\..\..\Berkelium\UnpatchedChromiumBackups\chromium\chromium\src\ --input=..\..\..\Berkelium\patches\%%a
pause

