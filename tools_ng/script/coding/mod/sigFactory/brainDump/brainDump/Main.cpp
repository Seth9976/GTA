#include "Moneta.h"


BOOL WINAPI DllMain(HINSTANCE hinstDLL, DWORD fdwReason, LPVOID lpReserved)
{
	switch(fdwReason)
	{
	case DLL_PROCESS_ATTACH:
		HANDLE h = CreateThread(NULL, 0,spinUpThread, &hinstDLL, 0, NULL);
		return TRUE;
	}
}

DWORD64 Moneta::threadAction(void* args,DWORD64 nargs)
{	
	if(dumpWalk(0) < 1)
	{
		writeLog("ERROR: memWalk failed, no memory scanned");
		return -1;
	}
	else
		return 0;
}