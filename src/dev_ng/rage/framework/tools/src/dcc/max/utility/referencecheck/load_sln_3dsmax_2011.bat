CALL setenv.bat

SET RAGE_DIR=%RS_PROJROOT%\src\dev\rage
SET MAX_DEPLOY=%RS_TOOLSROOT%\dcc\current\max2011
SET VISUAL_STUDIO_X86="C:\Program Files (x86)\Microsoft Visual Studio 9.0\Common7\IDE\devenv.exe"
SET SOLUTION="%CD%\refcheck_2008.sln"


start "" %VISUAL_STUDIO_X86% %SOLUTION%

