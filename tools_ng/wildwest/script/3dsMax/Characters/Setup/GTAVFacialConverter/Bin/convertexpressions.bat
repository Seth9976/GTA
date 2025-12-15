@ECHO OFF
if "%~x1" == ".xml" (
	%RS_TOOLSROOT%/wildwest/script/3dsMax/Characters/Setup/GTAVFacialConverter/Bin/convertexpressions.exe -tracknames "%RS_TOOLSROOT%/wildwest/script/3dsMax/Characters/Setup/GTAVFacialConverter/Config/fatXML_tracknames.txt" -exprdata "%~dp1%~n1.xml" -out x:\gta5\art\animation\resources\characters\solver_assets\temp\expr.xml
)

REM PAUSE