@if "%1"=="" %0 build_tools
@setlocal
@pushd ..\..
@set BASEDIR=%CD%
@popd
C:\WINDOWS\Microsoft.NET\Framework\v3.5\msbuild.exe build_tools.proj /p:baseDir=%BASEDIR%;codeLine=Dev;importProjectFile=%1.targets;logDirectory=%CD%\Logs\DevLocal /t:Build
