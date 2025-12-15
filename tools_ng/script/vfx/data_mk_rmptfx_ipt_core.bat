SET PTFX_OVERRIDE_DIR=%1
p4 edit %RS_PROJROOT%\art\ng\VFX\rmptfx\fxlists\core\core.texlist
CALL data_mk_rmptfx_ipt.bat core %PTFX_OVERRIDE_DIR%


