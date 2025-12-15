@echo off
x: 
cd gta5
p4 sync -f //gta5_dlc/mpPacks/*/*.xml
p4 sync -f //gta5_dlc/spPacks/*/*.xml
p4 sync -f //gta5_dlc/patchPacks/*/*.xml
p4 sync -f //gta5_dlc/cashPacks/*/*.xml
p4 sync -f //gta5_dlc/preOrder/*/*.xml
p4 sync -f //gta5_dlc/testPacks/*/*.xml
p4 sync -f //gta5_dlc/dlc_anim_test/*.xml
p4 sync -f //depot/gta5/tools_ng/config.xml

PAUSE