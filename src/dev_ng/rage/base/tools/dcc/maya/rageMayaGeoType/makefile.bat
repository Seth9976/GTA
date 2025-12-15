call ..\..\libs\rex\setmayapath.bat
set XDEFINE=NT_PLUGIN
set XPROJ=%RAGE_DIR%\base\src
set LIBS=%LIBS% %RAGE_CORE_LIBS%
set TESTER_BASE=maya_plugin
set TESTERS=rageMayaGeoType
set RESOURCES=pluginMain.cpp pluginMain.h rageMayaGeoType.cpp rageMayaGeoType.h
