
CALL setenv.bat >NUL
CALL %RS_TOOLSROOT%\ironlib\prompt.bat %RS_TOOLSIR% %RS_TOOLSROOT%\ironlib\util\anim\ingame\zip_animations_single_dlc.rb --checkout --branch "dev_ng" --dlc "patchDay5NG" --titleupdate "@2015/06/09:11:00:00,#head"
ECHO Press key to continue...
PAUSE