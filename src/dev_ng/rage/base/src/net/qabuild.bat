setlocal

pushd ..\..\..

qa\qabuild /build base\src\net\qabuild.txt %1

popd
