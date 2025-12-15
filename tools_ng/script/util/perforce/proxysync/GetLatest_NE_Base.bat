@echo off

set LOG_DIR=\\RSGNWESYN1\nweprecache\SyncLogs\
set LATEST_CL_FILE=\\RSGNWESYN1\nweprecache\lastsyncedchangelist.txt

call %~dp0GetLatest_Base.bat