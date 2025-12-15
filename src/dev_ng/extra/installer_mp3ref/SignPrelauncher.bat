@echo on
set SIGNING_KEY=X:\payne\tools\installer\project\installer_test_gta5\rockstar.pfx
"%VS80COMNTOOLS%\bin\signtool.exe" sign /f "%SIGNING_KEY%" /p CRAPwh@ckIT /t http://timestamp.verisign.com/scripts/timstamp.dll /v "GTAV_Prelauncher_1_0_0_1.exe"

