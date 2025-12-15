set TESTERS=viewgraph
set PH_LIBS=phbound phcore devcam
set SAMPLE_LIBS=%RAGE_SAMPLE_GRCORE_LIBS% parser parsercore
set BASE_LIBS=%RAGE_CORE_LIBS% %RAGE_GFX_LIBS% %RAGE_IM_LIBS% curve
set BASE_LIBS=%BASE_LIBS% 
set LIBS=%PH_LIBS% %SAMPLE_LIBS% %BASE_LIBS%
set XPROJ=%RAGE_DIR%\base\src %RAGE_DIR%\base\samples
