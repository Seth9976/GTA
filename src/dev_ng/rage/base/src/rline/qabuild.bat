setlocal

pushd ..\..\..

qa\qabuild /build base\src\rline\qabuild.txt %1

popd
