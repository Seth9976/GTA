@setlocal
call setenv.bat
pushd %RS_SCRIPTBRANCH%
p4 edit randomizenatives.exe
popd
copy win32_toolrelease_2008\randomizenatives_win32_toolrelease_2008.exe %RS_SCRIPTBRANCH%\randomizenatives.exe
