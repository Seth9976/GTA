set PH_LIBS=%RAGE_PH_LIBS%
set BASE_LIBS=%RAGE_CORE_LIBS% curve devcam 
set BASE_LIBS=%BASE_LIBS% 
set TEST_LIBS=%RAGE_SAMPLE_GRCORE_LIBS% parser parsercore
set LIBS=qa_physics %PH_LIBS% %BASE_LIBS% %TEST_LIBS% %RAGE_GFX_LIBS%
set XPROJ=%RAGE_DIR%\base\src %RAGE_DIR%\base\qa %RAGE_DIR%\base\samples
