@echo off

set LOG_DIR=\\RSGNWESYN1\nweprecache\SyncLogs\
set SYNC_PLATFORM=ps3,xbox360
set SYNC_TITLE=gta5
set SYNC_LEVELS_FOLDER_ONLY=1
REM	set SYNC_RESOLVE=1

set LATEST_CL_FILE=\\RSGNWESYN1\nweprecache\lastsyncedchangelist.txt

call GetLatest_Base.bat