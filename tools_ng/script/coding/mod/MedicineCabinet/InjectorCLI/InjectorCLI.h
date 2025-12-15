#include <stdio.h>
#include <tchar.h>
#include <Windows.h>
#include <string>
#include <Psapi.h>

bool IsModuleLoaded(PVOID processPtr, char *dllBaseName);