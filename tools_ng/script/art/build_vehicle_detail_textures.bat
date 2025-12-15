call setenv.bat

%RS_TOOLSBIN%\rageTextureConvert.exe -makearray=%RS_PROJROOT%\art\vehicles\detail\detailAtlas.txt -out=%RS_BUILDBRANCH%\common\data\vehicle_detailAtlas.dds
pause