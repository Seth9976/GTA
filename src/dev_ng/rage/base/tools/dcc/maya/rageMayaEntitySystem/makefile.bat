set ARCHIVE=rageMayaEntitySystemHelpers
call ..\..\libs\rex\setmayapath.bat
set XDEFINE=NT_PLUGIN
set XPROJ=%RAGE_DIR%\base\src
set LIBS=%LIBS% %RAGE_CORE_LIBS% parsercore parser
set FILES=parameter bitfieldparameter intparameter floatparameter stringparameter entitytype nodeparameter value bitfieldvalue intvalue floatvalue stringvalue nodevalue entity entitytypesdatabase entitiesdatabase
set TESTER_BASE=maya_plugin
set PARSE=parameter bitfieldparameter intparameter floatparameter stringparameter entitytype nodeparameter value bitfieldvalue intvalue floatvalue stringvalue nodevalue entity 
set TESTERS=rageMayaEntitySystem

