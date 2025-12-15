@echo OFF

call "C:\Program Files (x86)\Microsoft Visual Studio 11.0\Common7\Tools\vsvars32.bat"

rem -- Lists the tests in the dll
rem VSTest.Console.exe /listTests:netUnitTest_win64_beta_2012/netUnitTest.dll /Settings:test.runsettings /InIsolation

VSTest.Console.exe netUnitTest_win64_beta_2012/netUnitTest.dll /Settings:test.runsettings /InIsolation

pause
