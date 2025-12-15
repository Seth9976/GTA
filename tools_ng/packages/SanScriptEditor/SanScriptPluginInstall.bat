@echo Installing
regedit.exe /s ResetColorCache.reg
rem XCOPY %cd%\Content "C:\Program Files (x86)\Microsoft Visual Studio 11.0\Common7\IDE\CommonExtensions\Rockstar\SanScript Project\1.0\" /s /y /i
XCOPY %cd%\Content\SanScript.targets "%LOCALAPPDATA%\Microsoft\VisualStudio\11.0\Extensions\Rockstar Games\SanScript\1.0\" /s /y /i
XCOPY %cd%\Content\SanScript.CompilerTask.dll "%LOCALAPPDATA%\Microsoft\VisualStudio\11.0\Extensions\Rockstar Games\SanScript\1.0\" /s /y /i
SanScript.Project.vsix