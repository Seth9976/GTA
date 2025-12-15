@ECHO OFF
CALL setenv.bat >NUL
SET P4_CHANGELIST_FILES=%RS_TOOLSROOT%\ironlib\util\perforce\p4_changelist_files.rb

CALL %RS_TOOLSROOT%\ironlib\prompt.bat %RS_TOOLSIR% %P4_CHANGELIST_FILES% %*
