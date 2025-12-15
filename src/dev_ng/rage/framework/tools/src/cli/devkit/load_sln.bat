CALL setenv.bat

SET RAGE_DIR=X:\gta5\src\dev\rage
set BUILD_FOLDER=x:\gta5\build\dev
set SCE_PS3_ROOT=X:\ps3sdk\dev\usr\local\360_001\cell
SET VISUAL_STUDIO="C:\Program Files (x86)\Microsoft Visual Studio 10.0\Common7\IDE\devenv.exe"
SET SOLUTION="%cd%\DevKit.sln"

start "" %VISUAL_STUDIO% %SOLUTION%
