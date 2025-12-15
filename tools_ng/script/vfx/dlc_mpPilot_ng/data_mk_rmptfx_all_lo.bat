CALL setenv.bat >NUL
SET PTFX_OVERRIDE_DIR=base
SET IPT_PATH=x:\gta5_dlc\mpPacks\mpPilot\assets_ng\export\data\effects\%PTFX_OVERRIDE_DIR%
SET CACHE_PATH=x:\cache

CALL del %IPT_PATH%\*.* /s /q
CALL del %CACHE_PATH%\*.* /s /q

IF "%USE_XGE%" NEQ "" (
	SET DOJOB=xgSubmit.exe /group=Build /allowremote=off /command
	SET WAITJOBS=xgWait.exe /group=Build
) ELSE (
	SET DOJOB=CALL
	SET WAITJOBS=
)

REM don't use XGE on the stub file - because all the parallel jobs need to copy stub.ipt somewhere so we need to make sure it exists.
REM CALL data_mk_rmptfx_ipt stub

REM ===========================
REM Builds the Lo set of IPTs
REM ===========================

CALL data_mk_rmptfx_ipt_dlc_mpPilot.bat lo %PTFX_OVERRIDE_DIR%

%WAITJOBS%

IF "%USE_XGE%" == "" (
REM Caller needs to do this for XGE builds - since internally it'll start its own XGE build.
CALL data_mk_rmptfx_rpf.bat lo %PTFX_OVERRIDE_DIR%
)
