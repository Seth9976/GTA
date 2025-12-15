@setlocal
@PATH %PATH%;%SCE_PS3_ROOT:/=\%\host-win32\ppu\bin;%SCE_PS3_ROOT:/=\%\host-win32\spu\bin;%SCE_PS3_ROOT:/=\%\host-win32\sn\bin

ps3ppusnc -mprx -zgenprx --oformat=fsprx -Xsmallppu=0 -g -O2 -Wl,-strip-unused-data -Wl,--notocrestore -I x:\gta5\src\dev\rage\script\src\script -I x:\gta5\script\dev\singleplayer\scripts controllers.cpp -o x:\gta5\build\dev\controllers.sprx 
ps3bin -dsi x:\gta5\build\dev\controllers.sprx
