call ..\..\libs\rex\setmayapath.bat
set XDEFINE=NT_PLUGIN
set XPROJ=%RAGE_DIR%\base\src
set LIBS=%LIBS% %RAGE_CORE_LIBS%
set TESTER_BASE=maya_plugin
set TESTERS=rageMayaRollada
set RESOURCES=pluginMain.cpp rageExportRolladaFileCmd.cpp rageExportRolladaFileCmd.h rageImportRolladaFileCmd.cpp rageImportRolladaFileCmd.h rageMayaRolladaCallbacks.cpp rageMayaRolladaCallbacks.h
