@ECHO OFF


SET BUILD_VERSION_NUMBER="1.0.0.9"


IF NOT EXIST %RS_BUILDBRANCH%\args.txt (

	ECHO args.txt does not exist at %RS_BUILDBRANCH%; creating empty file
	ECHO. 2>%RS_BUILDBRANCH%\args.txt

) ELSE (

	ECHO args.txt found.

)


"C:\Program Files (x86)\InstallShield\2012\System\IsCmdBld.exe" -p "X:\gta5\src\dev_ng\extra\installer\Installer.ism" -r "Digital Release"

pause
exit 