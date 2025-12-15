#include <stdio.h>

void* START_NEW_SCRIPT(const char* a,int b)
{
	printf("faking START_NEW_SCRIPT(\"%s\",%d)\n",a,b);
	return (void*)1234;
}
