set NSIS_DIR="C:\\Program Files (x86)\\NSIS\\Unicode\\MakeNSIS.exe"
set DLL_DIR_X64="%USERPROFILE%\\Desktop\\Rockstar Games\\x64\\Social Club Debug"
set DLL_DIR_X86="%USERPROFILE%\\Desktop\\Rockstar Games\\x86\\Social Club Debug"
set OUT_DIR="X:\\gta5\\src\\dev_ng\\rage\\suite\\src\\rgsc\\installer"
BuildRGSC.exe %NSIS_DIR% %DLL_DIR_X64% %DLL_DIR_X86% %OUT_DIR% -debug

pause