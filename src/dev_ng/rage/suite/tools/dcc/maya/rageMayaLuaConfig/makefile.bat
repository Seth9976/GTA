call ..\rex\setmayapath.bat
set XDEFINE=NT_PLUGIN
set LIBS=%RAGE_DIR%\3rdParty\GrinningLizard\TinyXML\TinyXML.vcproj %RAGE_CORE_LIBS% 
set XPROJ=%RAGE_DIR%\base\src %RAGE_DIR%\3rdParty\GrinningLizard\TinyXML\
set TESTER_BASE=maya_plugin
set TESTERS=rageMayaLuaConfig
set RESOURCES=pluginMain.cpp rageMayaAttribute.cpp rageMayaAttribute.h rageMayaMarkupWriter.cpp rageMayaMarkupWriter.h
