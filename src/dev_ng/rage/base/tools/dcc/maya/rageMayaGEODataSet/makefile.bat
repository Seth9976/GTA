call ..\..\libs\rex\setmayapath.bat
set XDEFINE=NT_PLUGIN
set XPROJ=%RAGE_DIR%\base\src
set LIBS=%LIBS% %RAGE_CORE_LIBS% parser
set TESTER_BASE=maya_plugin
set TESTERS=rageMayaGeoDataSet
set RESOURCES=pluginMain.cpp rageMayaGeoDataSet.h rageMayaGeoDataSetCmd.cpp rageMayaGeoDataSetCmd.h