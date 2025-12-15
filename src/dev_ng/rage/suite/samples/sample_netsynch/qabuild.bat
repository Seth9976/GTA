setlocal

pushd ..\..\..

qa\qabuild /build base\samples\sample_net_physics\qabuild.txt %1

popd
