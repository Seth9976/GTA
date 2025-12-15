@ECHO OFF
CALL setenv.bat >NUL

pushd %RS_TOOLSROOT%\script\util
CALL data_get_current_tools.bat "f"
popd
