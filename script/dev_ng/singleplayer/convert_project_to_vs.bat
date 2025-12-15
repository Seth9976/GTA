echo Ragescript Input - x:\gta5\script\dev_ng\singleplayer\GTA5_SP.scproj
echo Visual Studio Output - x:\gta5\script\dev_ng\GTA5_SP.ssproj
echo.

call %RS_TOOLSROOT%\packages\SanScriptEditor\ProjectConverter\SanScriptProjectConverter.exe -input %RS_SCRIPTBRANCH%\singleplayer\GTA5_SP.scproj -outputdir %RS_SCRIPTBRANCH%
