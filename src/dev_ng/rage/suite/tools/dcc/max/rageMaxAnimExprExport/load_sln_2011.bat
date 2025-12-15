call setenv.bat

SET TOOLS_DEV=%RAGE_DIR%\framework\tools\src\dev
SET MAX_DEPLOY=%RAGE_DIR%\framework\tools\dcc\current\max2011
start "" "C:\Program Files (x86)\Microsoft Visual Studio 9.0\Common7\IDE\devenv.exe" "%RAGE_DIR%\suite\tools\dcc\max\rageMaxAnimExprExport\rageMaxAnimExprExport_2008.sln"