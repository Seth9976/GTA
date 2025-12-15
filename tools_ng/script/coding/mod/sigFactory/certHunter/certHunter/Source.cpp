#include "Moneta.h"
#include <time.h>

#define LOG "C:\\temp\\dragonLog.txt"

BOOL WINAPI DllMain(HINSTANCE hinstDLL, DWORD fdwReason, LPVOID lpReserved)
{
	switch(fdwReason)
	{
	case DLL_PROCESS_ATTACH:
		MEMORY_BASIC_INFORMATION mbi;
		time_t now = time(0);
		memset(&mbi, 0, sizeof(MEMORY_BASIC_INFORMATION));

		msgbxPrint("We've decrypted all the firewalls...");
		
		DWORD64* matches = memScan(0,mbi,"COMPUTERNAME=NYCW-CWALSH","xxxxxxxxxxxxxxxxxxxxx");
		DWORD64 count = matches[0];

		writeLog("MAtches found: ",(char*)count);
	}
}