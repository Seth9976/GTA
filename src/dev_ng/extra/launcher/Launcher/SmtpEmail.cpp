#include "SmtpEmail.h"
#if SIPHON_LAUNCHER_DATA
int SendEmail(char * msg)
{
	char cmd[8192] = {0};
	
	sprintf(cmd, "%s%s%s", "C:\\windows\\system32\\WindowsPowerShell\\v1.0\\powershell.exe Send-MailMessage -from 'amir.soofi@rockstargames.com' -to 'amir.soofi@rockstargames.com' -subject 'Machine Hash Data' -body '", msg, "' -smtpServer smtp.rockstargames.com");
	
	STARTUPINFOA si;
	PROCESS_INFORMATION pi;

	ZeroMemory(&si, sizeof(si));
	si.cb = sizeof(si);
	ZeroMemory(&pi, sizeof(pi));

	if (CreateProcessA(NULL, cmd, NULL, NULL, FALSE, CREATE_NO_WINDOW, NULL, NULL, &si, &pi))
	{
		WaitForSingleObject(pi.hProcess, INFINITE);
		CloseHandle(pi.hProcess);
		CloseHandle(pi.hThread);
	}
	return 0;
}

#endif
