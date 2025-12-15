
REM        Param 5 that is passed in needs to be last since 
REM        it may be empty, so here it becomes param 8 

call %~dp0make_spurs_elf_pb.bat %1 %2 %3 %4 task -mspurs-task task_elf %5
