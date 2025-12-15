@echo off
pushd vcproj
for /d %%i in (*.*) do (
echo Regen vcproj for %%~ni...
call ..\..\..\..\rage\build\pbh %%~ni
)
popd
