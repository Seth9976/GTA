CALL setenv.bat

SET RAGE_DIR=%TOOLSDRIVE%\%TOOLSPROJECT%\src\dev\rage
SET MAX_DEPLOY=%RAGE_DIR%\framework\tools\dcc\current\max2009

SET VISUAL_STUDIO="C:\Program Files\Microsoft Visual Studio 8\Common7\IDE\devenv.exe"
SET VISUAL_STUDIO_X86="C:\Program Files (x86)\Microsoft Visual Studio 8\Common7\IDE\devenv.exe"
SET SOLUTION="%CD%\rageMaxLODHierarchy.sln"

IF /I "%PROCESSOR_ARCHITECTURE%"=="AMD64" ( 
	ECHO x64 detected, starting Visual Studio 2008
	start "" %VISUAL_STUDIO_X86% %SOLUTION%
) ELSE (
	ECHO x86 detected, starting Visual Studio 2008
	start "" %VISUAL_STUDIO% %SOLUTION%
)
