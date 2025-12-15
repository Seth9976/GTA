@echo off
setlocal

pushd %~dp0
call .\rebuild_vcproj.bat
popd
