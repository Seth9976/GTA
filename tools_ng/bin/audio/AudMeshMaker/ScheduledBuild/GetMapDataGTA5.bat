echo off

echo Getting latest map data for %RS_PROJECT%

set p4user
p4 login -s

call setenv.bat

p4 sync //depot/gta5/build/dev/common/data/gameconfig.xml
p4 sync //depot/%RS_PROJECT%/build/dev/pc/levels/...


REM pause
