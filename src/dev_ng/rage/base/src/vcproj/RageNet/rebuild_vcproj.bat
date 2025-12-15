@echo off
if "%1"=="VS2010" goto VS2010
call %RS_TOOLSROOT%\script\coding\projbuild\convert_dir.bat
if "%1"=="VS2008" goto END
:VS2010
call %RS_TOOLSROOT%\script\util\projgen\rebuildRageNetLibrary.bat RageNet.txt %2 %3
:END