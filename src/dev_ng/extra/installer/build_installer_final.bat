@ECHO OFF


SET BUILD_VERSION_NUMBER="1.00.0000"


IF NOT EXIST %RS_BUILDBRANCH%\args.txt (

	ECHO args.txt does not exist at %RS_BUILDBRANCH%; creating empty file
	ECHO. 2>%RS_BUILDBRANCH%\args.txt

) ELSE (

	ECHO args.txt found.

)


pause

"C:\Program Files (x86)\InstallShield\2012\System\IsCmdBld.exe" -p "X:\gta5\src\dev_temp\extra\installer\Installer.ism" -r "Final Release"

pause
exit 