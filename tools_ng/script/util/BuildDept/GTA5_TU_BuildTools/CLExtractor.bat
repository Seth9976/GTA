rem Contents of test.bat
@echo %1
@echo %2
@echo %3
@echo %4

@echo off
setlocal enabledelayedexpansion

Set P4Address=%4
Set CL1=%1
Set CL2=%2
Set Output=%3


::@echo //depot/gta5/script/dev_live/...@%1,%2  >> %3
@echo on
p4 changes -l -s submitted %P4Address%...@%CL1%,%CL2% >> X:\gta5\tools_ng\script\util\BuildDept\GTA5_TU_BuildTools\BugOutput.txt

