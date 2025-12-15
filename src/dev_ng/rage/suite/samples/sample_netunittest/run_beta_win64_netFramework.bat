@echo off


pushd %~dp0

cd netUnitTestConsole_win64_beta_2012

netUnitTestConsole_win64_beta.exe -failsOnly -autoquitOnSuccess

popd

