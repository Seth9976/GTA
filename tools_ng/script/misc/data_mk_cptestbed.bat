@setlocal
call data_mk_common.bat %*
pushd levels
title Converting levels\cptestbed . . .
%CONVERT% --recursive cptestbed
title data_mk_cptestbed complete.
popd
