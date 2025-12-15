@setlocal
call setenv.bat
pushd %RS_SCRIPTBRANCH%
p4 edit sc.exe sc.cmp
popd
copy win64_beta_2012\sc_2012.exe %RS_SCRIPTBRANCH%\sc.exe
copy win64_beta_2012\sc_2012.cmp %RS_SCRIPTBRANCH%\sc.cmp
