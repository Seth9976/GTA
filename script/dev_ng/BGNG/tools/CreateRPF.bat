@echo off
::
:: When creating a new branch, make sure the following variables are updated:
::	* BUILD_BRANCH - branch as specified in $(toolsconfig)\project.xml
::	* EXPORT_FILE - path to the exported zip file.
::	* RPF_OUTPUT_FILE - path to the resulting rpf file.
::
call setenv_gen9_sga.bat
setlocal enabledelayedexpansion

:: Set some global variables
set BUILD_BRANCH=dev_ng_live
set BUILD_CONFIGURATION=%~1
set BUILD_PLATFORM=%~2
set BUILD_FOLDER=%~3

set RPF_CREATE=%RS_TOOLSROOT%\ironlib\lib\RSG.Pipeline.RpfCreate.exe
set RPF_CREATE_FILELIST=%~dp0\rpf_create_filelist.txt
set MANIFEST_FILE=%~dp0..\BGScript\bgscripts.xml

:: Delete all .sco files in the preview folder
set PREVIEW_FOLDER="%BUILD_FOLDER%\preview"
if exist %PREVIEW_FOLDER%\*.sco del %PREVIEW_FOLDER%\*.sco

:: Compile the script.zip in the assets\export folder
set INPUT_FOLDER=%~dp0\..\BGScript\%BUILD_CONFIGURATION%
set EXPORT_FILE=%RS_PROJROOT%\assets_gen9_sga\export\levels\gta5\script\BGScript.zip

:: Validate the input arguments
if "%BUILD_CONFIGURATION%"=="" (
	echo ERROR! Build configuration wasn't supplied to the post-compile batch script.
	exit 1
	goto :eof
)
if "%BUILD_PLATFORM%"=="" (
	echo ERROR! Build platform wasn't supplied to the post-compile batch script.
	exit 1
	goto :eof
)
if "%BUILD_FOLDER%"=="" (
	echo ERROR! Build folder wasn't supplied to the post-compile batch script.
	exit 1
	goto :eof
)

set INPUT=%MANIFEST_FILE%
ruby %~dp0\readResourcesFromXml.rb %MANIFEST_FILE% > tempFile
for /F "usebackq delims=" %%i in ("tempFile") do (
	set INPUT=!INPUT! %INPUT_FOLDER%\%%i.sco
)

pushd %INPUT_FOLDER%
attrib -r %EXPORT_FILE%
%RS_TOOLSRUBY% %RS_TOOLSLIB%\util\data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%EXPORT_FILE% %INPUT%

:: Build the script rpf for the requested platform.
if "%BUILD_PLATFORM%"=="XboxOne" (
	set PLATFORM_PREFIX=d
	set PLATFORM_PATH=xboxone
) else if "%BUILD_PLATFORM%"=="PS4" (
	set PLATFORM_PREFIX=o
	set PLATFORM_PATH=ps4
) else if "%BUILD_PLATFORM%"=="PS5" (
	set PLATFORM_PREFIX=p
	set PLATFORM_PATH=ps5
) else if "%BUILD_PLATFORM%"=="XBSX" (
	set PLATFORM_PREFIX=z
	set PLATFORM_PATH=xbsx
) else if "%BUILD_PLATFORM%"=="Win64" (
	set PLATFORM_PREFIX=y
	set PLATFORM_PATH=x64
) else if "%BUILD_PLATFORM%"=="Xbox360" (
	set PLATFORM_PREFIX=x
	set PLATFORM_PATH=xbox360
) else if "%BUILD_PLATFORM%"=="PS3" (
	set PLATFORM_PREFIX=c
	set PLATFORM_PATH=ps3
) else (
	echo Unsupported build platform '%BUILD_PLATFORM%'.  No RPF file will be generated.
	goto :eof
)

:: Clear out any compiled script files from the preview folder.
if exist %PREVIEW_FOLDER%\*.%PLATFORM_PREFIX%sc del %PREVIEW_FOLDER%\*.%PLATFORM_PREFIX%sc

:: Create the file list to use in the RpfCreate process.a@echo off
::
:: When creating a new branch, make sure the following variables are updated:
::	* BUILD_BRANCH - branch as specified in $(toolsconfig)\project.xml
::	* EXPORT_FILE - path to the exported zip file.
::	* RPF_OUTPUT_FILE - path to the resulting rpf file.
::
call setenv_gen9_sga.bat
setlocal enabledelayedexpansion

:: Set some global variables
set BUILD_BRANCH=dev_ng_live
set BUILD_CONFIGURATION=%~1
set BUILD_PLATFORM=%~2
set BUILD_FOLDER=%~3

set RPF_CREATE=%RS_TOOLSROOT%\ironlib\lib\RSG.Pipeline.RpfCreate.exe
set RPF_CREATE_FILELIST=%~dp0\rpf_create_filelist.txt
set MANIFEST_FILE=%~dp0..\BGScript\bgscripts.xml

:: Delete all .sco files in the preview folder
set PREVIEW_FOLDER="%BUILD_FOLDER%\preview"
if exist %PREVIEW_FOLDER%\*.sco del %PREVIEW_FOLDER%\*.sco

:: Compile the script.zip in the assets\export folder
set INPUT_FOLDER=%~dp0\..\BGScript\%BUILD_CONFIGURATION%
set EXPORT_FILE=%RS_PROJROOT%\assets_gen9_sga\export\levels\gta5\script\BGScript.zip

:: Validate the input arguments
if "%BUILD_CONFIGURATION%"=="" (
	echo ERROR! Build configuration wasn't supplied to the post-compile batch script.
	exit 1
	goto :eof
)
if "%BUILD_PLATFORM%"=="" (
	echo ERROR! Build platform wasn't supplied to the post-compile batch script.
	exit 1
	goto :eof
)
if "%BUILD_FOLDER%"=="" (
	echo ERROR! Build folder wasn't supplied to the post-compile batch script.
	exit 1
	goto :eof
)

set INPUT=%MANIFEST_FILE%
ruby %~dp0\readResourcesFromXml.rb %MANIFEST_FILE% > tempFile
for /F "usebackq delims=" %%i in ("tempFile") do (
	set INPUT=!INPUT! %INPUT_FOLDER%\%%i.sco
)

pushd %INPUT_FOLDER%
attrib -r %EXPORT_FILE%
%RS_TOOLSRUBY% %RS_TOOLSLIB%\util\data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%EXPORT_FILE% %INPUT%

:: Build the script rpf for the requested platform.
if "%BUILD_PLATFORM%"=="XboxOne" (
	set PLATFORM_PREFIX=d
	set PLATFORM_PATH=xboxone
) else if "%BUILD_PLATFORM%"=="PS4" (
	set PLATFORM_PREFIX=o
	set PLATFORM_PATH=ps4
) else if "%BUILD_PLATFORM%"=="PS5" (
	set PLATFORM_PREFIX=p
	set PLATFORM_PATH=ps5
) else if "%BUILD_PLATFORM%"=="XBSX" (
	set PLATFORM_PREFIX=z
	set PLATFORM_PATH=xbsx
) else if "%BUILD_PLATFORM%"=="Win64" (
	set PLATFORM_PREFIX=y
	set PLATFORM_PATH=x64
) else if "%BUILD_PLATFORM%"=="Xbox360" (
	set PLATFORM_PREFIX=x
	set PLATFORM_PATH=xbox360
) else if "%BUILD_PLATFORM%"=="PS3" (
	set PLATFORM_PREFIX=c
	set PLATFORM_PATH=ps3
) else (
	echo Unsupported build platform '%BUILD_PLATFORM%'.  No RPF file will be generated.
	goto :eof
)

:: Clear out any compiled script files from the preview folder.
if exist %PREVIEW_FOLDER%\*.%PLATFORM_PREFIX%sc del %PREVIEW_FOLDER%\*.%PLATFORM_PREFIX%sc

:: Create the file list to use in the RpfCreate process.
set SOURCE_FOLDER=%INPUT_FOLDER%\%BUILD_PLATFORM%
set SOURCE_FILES=%SOURCE_FOLDER%\*.%PLATFORM_PREFIX%sc

if exist %RPF_CREATE_FILELIST% del %RPF_CREATE_FILELIST%
ruby %~dp0\readResourcesFromXml.rb %MANIFEST_FILE% > tempFile
for /F "usebackq delims=" %%i in ("tempFile") do (
	echo %%i
	echo %SOURCE_FOLDER%\%%i.%PLATFORM_PREFIX%sc %%i.%PLATFORM_PREFIX%sc >> %RPF_CREATE_FILELIST%
)
echo %MANIFEST_FILE% bgscripts.xml >> %RPF_CREATE_FILELIST% 

set RPF_OUTPUT_FILE=%~dp0..\%BUILD_CONFIGURATION%\build\%PLATFORM_PATH%\BgScript.rpf
attrib -r %RPF_OUTPUT_FILE%
%RPF_CREATE% --branch %BUILD_BRANCH% --platform %BUILD_PLATFORM% --filelist %RPF_CREATE_FILELIST% --output %RPF_OUTPUT_FILE%
if errorlevel 0 (
	echo %RPF_OUTPUT_FILE% successfully converted.
) else (
	echo Conversion failed!  Check for previous errors to determine what went wrong.
)

popd
set SOURCE_FOLDER=%INPUT_FOLDER%\%BUILD_PLATFORM%
set SOURCE_FILES=%SOURCE_FOLDER%\*.%PLATFORM_PREFIX%sc

if exist %RPF_CREATE_FILELIST% del %RPF_CREATE_FILELIST%
ruby %~dp0\readResourcesFromXml.rb %MANIFEST_FILE% > tempFile
for /F "usebackq delims=" %%i in ("tempFile") do (
	echo %%i
	echo %SOURCE_FOLDER%\%%i.%PLATFORM_PREFIX%sc %%i.%PLATFORM_PREFIX%sc >> %RPF_CREATE_FILELIST%
)
echo %MANIFEST_FILE% bgscripts.xml >> %RPF_CREATE_FILELIST% 

set RPF_OUTPUT_FILE=%~dp0..\%BUILD_CONFIGURATION%\build\%PLATFORM_PATH%\BgScript.rpf
attrib -r %RPF_OUTPUT_FILE%
%RPF_CREATE% --branch %BUILD_BRANCH% --platform %BUILD_PLATFORM% --filelist %RPF_CREATE_FILELIST% --output %RPF_OUTPUT_FILE%
if errorlevel 0 (
	echo %RPF_OUTPUT_FILE% successfully converted.
) else (
	echo Conversion failed!  Check for previous errors to determine what went wrong.
)

popd