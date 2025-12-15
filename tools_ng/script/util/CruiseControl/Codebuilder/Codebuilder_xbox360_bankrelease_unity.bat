@ECHO OFF
REM
REM File:: 
REM Description:: Launches Cruise Control Server
REM
REM Author:: Derek Ward <derek.ward@rockstarnorth.com>
REM date:: 18th August 2009

CALL %RS_TOOLSROOT%\bin\setenv.bat

set CC=CruiseControl
set PROJECT_TYPE=codebuilder
set PROJECT=%RS_PROJECT%
set PLATFORM=xbox360
set BUILD=bankrelease
set UNITY=_unity

REM ======>START SERVER
pushd %RS_TOOLSBIN%\CruiseControl
"%RS_TOOLSBIN%\%CC%\ccnet.exe" -config:%RS_TOOLSCONFIG%\%CC%\%PROJECT_TYPE%\%PROJECT_TYPE%_game_build_rebuild_unity_plus_release_root.xml
popd

pause
REM ===>CRUISE CONTROL EXIT

