@setlocal
call setenv.bat
pushd %RS_SCRIPTBRANCH%
p4 edit scriptrc_x64.exe
popd
copy x64\Beta\scriptrc_2012.exe %RS_SCRIPTBRANCH%\scriptrc_x64.exe
