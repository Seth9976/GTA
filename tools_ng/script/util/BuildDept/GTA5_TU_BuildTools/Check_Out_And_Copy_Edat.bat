p4 edit //depot/gta5/patches/ps3/EU/01.26/build/USRDIR/dlc/dlc_mpLuxe2/DLC.edat
p4 edit //depot/gta5/patches/ps3/EU/01.26_HDD/build/USRDIR/dlc/dlc_mpLuxe2/DLC.edat
p4 edit //depot/gta5/patches/ps3/JAPAN/02.23/build/USRDIR/dlc/dlc_mpLuxe2/DLC.edat
p4 edit //depot/gta5/patches/ps3/JAPAN/01.22_HDD/build/USRDIR/dlc/dlc_mpLuxe2/DLC.edat
p4 edit //depot/gta5/patches/ps3/US/01.26/build/USRDIR/dlc/dlc_mpLuxe2/DLC.edat
p4 edit //depot/gta5/patches/ps3/US/01.26_HDD/build/USRDIR/dlc/dlc_mpLuxe2/DLC.edat
echo Press any key to continue and copy edats from mpLuxe2 to the 01.26 Patch Dir
pause
robocopy X:\gta5_dlc\Packages\mpLuxe2\ps3\pkgs\US x:\gta5\patches\ps3\US\01.26\build\USRDIR\dlc\dlc_mpLuxe2\ *.*
robocopy X:\gta5_dlc\Packages\mpLuxe2\ps3\pkgs\US x:\gta5\patches\ps3\US\01.26_HDD\build\USRDIR\dlc\dlc_mpLuxe2\ *.*
robocopy X:\gta5_dlc\Packages\mpLuxe2\ps3\pkgs\EU x:\gta5\patches\ps3\EU\01.26\build\USRDIR\dlc\dlc_mpLuxe2\ *.*
robocopy X:\gta5_dlc\Packages\mpLuxe2\ps3\pkgs\EU x:\gta5\patches\ps3\EU\01.26_HDD\build\USRDIR\dlc\dlc_mpLuxe2\ *.*
robocopy X:\gta5_dlc\Packages\mpLuxe2\ps3\pkgs\JN x:\gta5\patches\ps3\JAPAN\01.22_HDD\build\USRDIR\dlc\dlc_mpLuxe2\ *.*
robocopy X:\gta5_dlc\Packages\mpLuxe2\ps3\pkgs\JN x:\gta5\patches\ps3\JAPAN\02.23\build\USRDIR\dlc\dlc_mpLuxe2\ *.*
pause