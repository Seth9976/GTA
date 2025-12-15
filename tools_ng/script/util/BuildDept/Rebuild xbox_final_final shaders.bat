@ECHO OFF
cd /d %~dp0

pushd X:\gta5\src\dev\game\shader_source\VS_Project\batch\

rsm_rebuild_360.bat final

popd
pause

