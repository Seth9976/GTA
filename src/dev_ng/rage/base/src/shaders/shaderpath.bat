REM Need the trailing backslash!
IF "%RAGE_ASSET_ROOT%"=="" SET RAGE_ASSET_ROOT=x:\rage\assets
IF "%ARCHIVE%"=="" set SHADERPATH=%RAGE_ASSET_ROOT%\tune\shaders\lib\
IF NOT "%ARCHIVE%"=="" set SHADERPATH=$(RAGE_ASSET_ROOT)\tune\shaders\lib\
