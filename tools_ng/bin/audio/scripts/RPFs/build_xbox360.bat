call %RS_TOOLSROOT%\bin\audio\scripts\RPFs\buildenv.bat
pushd %RS_TOOLSROOT%\bin\audio\scripts\RPFs\
set platform=xbox360
call python %RS_TOOLSROOT%\bin\audio\scripts\\RPFs\create_audio_rpfs.py full
popd