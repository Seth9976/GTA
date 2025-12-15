@echo off


cd X:\gta5\build\dev_ng\
del script.log

type %1 | findstr /R ^.*\[Script.*$ > script.log
