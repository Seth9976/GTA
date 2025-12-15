
CALL setenv.bat >NUL
CALL %RS_TOOLSROOT%\ironlib\prompt.bat %RS_TOOLSIR% %RS_TOOLSROOT%\ironlib\util\anim\ingame\zip_animations_single_dlc.rb --checkout --branch "dev_ng" --dlc "patchDay1NG" --titleupdate "@2014/10/23,#head"
ECHO Press key to continue...
PAUSE