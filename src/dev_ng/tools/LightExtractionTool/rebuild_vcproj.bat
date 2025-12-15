@echo off

REM Currently these are just generating 2010 projects, not sure if they are still required for 2008

REM if "%1"=="VS2010" goto VS2010
REM call %RS_TOOLSROOT%\script\coding\projbuild\rebuild_library.bat game1_lib
REM if "%1"=="VS2008" goto END
REM :VS2010
call %RS_TOOLSROOT%\script\util\projgen\rebuildGameTool.bat make.txt %2 %3
call %RS_TOOLSROOT%\script\util\projgen\rebuildGameTool.bat LightExtractionTool.slndef %2 %3
REM :END