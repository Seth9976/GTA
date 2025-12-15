rem @echo off
TITLE Importing stats for TODAY into DB
call setenv.bat
call %RS_TOOLSROOT%\script\util\stats\importDB.bat %DATE:~6,4%%DATE:~3,2%%DATE:~0,2% perfstats
exit ERRORLEVEL

