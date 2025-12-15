CALL setenv.bat

SET RAGE_DIR=%RS_PROJROOT%\src\dev\rage
SET MAX_DEPLOY=%RS_TOOLSROOT%\dcc\current\max2012
SET RAGE_3RDPARTY=x:\3RDPARTY\dev
SET VISUAL_STUDIO="C:\Program Files\Microsoft Visual Studio 9.0\Common7\IDE\devenv.exe"
SET VISUAL_STUDIO_X86="C:\Program Files (x86)\Microsoft Visual Studio 9.0\Common7\IDE\devenv.exe"
SET SOLUTION="%CD%\RsGWPrims_2008.sln"

IF /I "%PROCESSOR_ARCHITECTURE%"=="AMD64" ( 
	ECHO x64 detected, starting Visual Studio 2008
	start "" %VISUAL_STUDIO_X86% %SOLUTION%
) ELSE (
	ECHO x86 detected, starting Visual Studio 2008
	start "" %VISUAL_STUDIO% %SOLUTION%
)
