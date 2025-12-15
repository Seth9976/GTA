@echo off

pushd %CD%
cd /d %~dp0

BugstarStreamingVideo.exe disable prospero

popd

pause