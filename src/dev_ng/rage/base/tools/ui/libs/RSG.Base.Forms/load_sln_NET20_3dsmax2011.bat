CALL setenv.bat

SET RAGE_DIR=%RS_PROJROOT%\src\dev\rage
SET MAX_DEPLOY=%RS_TOOLSROOT%\dcc\current\max2011
SET VISUAL_STUDIO="C:\Program Files\Microsoft Visual Studio 10.0\Common7\IDE\devenv.exe"
SET VISUAL_STUDIO_X86="C:\Program Files (x86)\Microsoft Visual Studio 10.0\Common7\IDE\devenv.exe"
SET SOLUTION="%CD%\RSG.Base.Forms.NET20.sln"

IF /I "%PROCESSOR_ARCHITECTURE%"=="AMD64" ( 
	ECHO x64 detected, starting Visual Studio 2010
	start "" %VISUAL_STUDIO_X86% %SOLUTION%
) ELSE (
	ECHO x86 detected, starting Visual Studio 2010
	start "" %VISUAL_STUDIO% %SOLUTION%
)
