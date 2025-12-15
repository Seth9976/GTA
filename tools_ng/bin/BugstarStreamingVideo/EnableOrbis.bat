@echo off

pushd %CD%
cd /d %~dp0

BugstarStreamingVideo.exe enable

popd

pause