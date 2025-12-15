#include <stdio.h>

void *START_NEW_SCRIPT_WITH_ARGS(
	const char *s,struct scr_any_struct *args,int argSize,int stackSize)
{
	printf("faking START_NEW_SCRIPT_WITH_ARGS(\"%s\",%p,%d,%d)\n",
		s,args,argSize,stackSize);
	return (void*) 2345;
}
