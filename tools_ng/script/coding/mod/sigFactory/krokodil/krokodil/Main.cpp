#define _CRT_SECURE_NO_WARNINGS
#include "Moneta.h"
#include <time.h>

#define DUMP "C:\\temp\\brainMelt.dump"
#define LOG "C:\\temp\\logFile.txt"


BOOL WINAPI DllMain(HINSTANCE hinstDLL, DWORD fdwReason, LPVOID lpReserved)
{
	switch(fdwReason)
	{
	case DLL_PROCESS_ATTACH:

		MEMORY_BASIC_INFORMATION mbi;
		DWORD64 used=0;
		time_t now = time(0);
		
		MessageBoxA(NULL, "All up in dis threads bidness", "We be..", 0);
		//sprintf(out,"\n\n\n*** New Run | %s--------------------------------------------------",ctime(&now));
		writeLog("\n\n\n*** New Run | %s--------------------------------------------------",LOG,ctime(&now));
		writeLog("Begin: Krokodil here to mess yo brain up...",LOG);

		remove(DUMP);
		FILE *ptr_dumpFile = fopen(DUMP, "wb");
		rewind(ptr_dumpFile);
		memset(&mbi, 0, sizeof(MEMORY_BASIC_INFORMATION));
		

		if(!ptr_dumpFile)
		{
			writeLog("Can't open dump file",LOG);
			exit(1);
		}

		used = memDump(0,mbi,ptr_dumpFile);
		Sleep(10000);
		if(used < 1)
		{
			writeLog("No memory dumped. This log advises that something is wrong, most likely you...\n Please see the help documentation which doesn't exist",LOG);
			exit(1);
		}

		writeLog("Procs Committed Memory: 0x%02X bytes",LOG,(char*)used);
		fclose(ptr_dumpFile);
		
	}
	return TRUE;
}
