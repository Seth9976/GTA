rem Contents of test.bat
@echo %1

@echo off
setlocal enabledelayedexpansion

Set CL1=%1

@echo on
p4 describe -s %CL1% >> X:\gta5\tools_ng\script\util\BuildDept\GTA5_TU_BuildTools\BugOutput.txt

