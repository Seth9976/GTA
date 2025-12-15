echo off

call setenv.bat

REM --------------------------------
REM Sync to the current (CB) build
REM --------------------------------

p4 sync -f //depot/gta5/build/dev/...@[CB]_GTAV_current


