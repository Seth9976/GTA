@echo off

if exist %RS_BUILDBRANCH%\common\data\version.txt start notepad++ %RS_BUILDBRANCH%\common\data\version.txt
else echo Cant find version txt
