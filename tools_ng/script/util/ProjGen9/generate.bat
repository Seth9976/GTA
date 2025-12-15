REM Single place to tune commandline parameters passed to the project generator executable
%RS_TOOLSBIN%\ProjectGeneratorGen9\ProjectGenerator.exe --nopopups -fastbuild %*
exit /b %ERRORLEVEL%
