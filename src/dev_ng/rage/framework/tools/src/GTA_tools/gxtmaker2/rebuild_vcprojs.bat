@echo off
call %RS_TOOLSROOT%\script\util\projgen\rebuildGameTool.bat gxtmaker2.makefile %2 %3
call %RS_TOOLSROOT%\script\util\projgen\rebuildGameTool.bat gxtmaker2.slndef %2 %3
REM :END
