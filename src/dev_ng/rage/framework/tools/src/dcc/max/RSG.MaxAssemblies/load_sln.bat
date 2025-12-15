CALL setenv.bat
SET MAX_DEPLOY=%RS_TOOLSROOT%\dcc\current\max2012\plugins
SET VISUAL_STUDIO="C:\Program Files\Microsoft Visual Studio 11.0\Common7\IDE\devenv.exe"
SET VISUAL_STUDIO_X86="C:\Program Files (x86)\Microsoft Visual Studio 11.0\Common7\IDE\devenv.exe"
SET SOLUTION="%CD%\RSG.MaxAssemblies.sln"
SET RAGE_3RDPARTY=X:\3RDPARTY\dev

IF /I "%PROCESSOR_ARCHITECTURE%"=="AMD64" ( 
	ECHO x64 detected, starting Visual Studio 2010
	start "" %VISUAL_STUDIO_X86% %SOLUTION%
) ELSE (
	ECHO x86 detected, starting Visual Studio 2010
	start "" %VISUAL_STUDIO% %SOLUTION%
)
