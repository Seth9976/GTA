pushd "%RS_TOOLSROOT%\bin"
p4 edit eeaddin.dll
pushd "%~dp0"
copy %CD%\Debug\eeaddin.dll "%RS_TOOLSROOT%\bin\eeaddin.dll"
