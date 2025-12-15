@echo off

set LOG_DIR=\\rsgsanfil2\p4metrics$\SyncLogs\
set LATEST_CL_FILE=\\rsgsanp4d1\cachefill\lastsyncedchangelist.txt

call %~dp0GetLatest_Base.bat