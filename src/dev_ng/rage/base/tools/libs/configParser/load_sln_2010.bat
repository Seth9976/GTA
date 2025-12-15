SET RAGE_DIR=x:\gta5\src\dev\rage
SET VISUAL_STUDIO="C:\Program Files\Microsoft Visual Studio 10.0\Common7\IDE\devenv.exe"
SET VISUAL_STUDIO_X86="C:\Program Files (x86)\Microsoft Visual Studio 10.0\Common7\IDE\devenv.exe"
SET SOLUTION="%CD%\configParser_2010.sln"

IF /I "%PROCESSOR_ARCHITECTURE%"=="AMD64" ( 
	ECHO x64 detected, starting Visual Studio 2010
	start "" %VISUAL_STUDIO_X86% %SOLUTION%
) ELSE (
	ECHO x86 detected, starting Visual Studio 2010
	start "" %VISUAL_STUDIO% %SOLUTION%
)
