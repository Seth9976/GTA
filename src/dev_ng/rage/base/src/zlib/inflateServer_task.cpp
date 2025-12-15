#define DEBUG_SPU_JOB_NAME "inflateServer"
#define NO_GZIP
#include "inflateServer.task" 
#include "inflate.cpp"
// edgezlib_inffast.spu.s 
#include "inftrees.cpp"
#include "zutil.cpp"
