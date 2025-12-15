@setlocal
call setenv.bat
p4 edit %RS_SCRIPTBRANCH%\scannative.exe
copy x64\RscRelease\scannative_2012.exe %RS_SCRIPTBRANCH%\scannative.exe
