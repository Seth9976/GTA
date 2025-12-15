ps3ppusnc -g -c -Xassumecorrectsign=1 -Xassumecorrectalignment=1 -Xsmallabi=1 -Xsmallppu=1 -O2 -Xswbr=0 -Xnotocrestore=2 -D__PS3=1 -D__FINAL=0 -DSTREAMABLE_PROGRAMS=1 threadrun.cpp
p4 edit ..\..\..\lib\libdbg_threadrun.a
del ..\..\..\lib\libdbg_threadrun.a
ps3snarl r ..\..\..\lib\libdbg_threadrun.a threadrun.o

ps3ppusnc -c -Xassumecorrectsign=1 -Xassumecorrectalignment=1 -Xsmallabi=1 -Xsmallppu=1 -O2 -Xswbr=0 -Xnotocrestore=2 -D__PS3=1 -D__FINAL=1 -DSTREAMABLE_PROGRAMS=1 threadrun.cpp
p4 edit ..\..\..\lib\libthreadrun.a
del ..\..\..\lib\libthreadrun.a
ps3snarl r ..\..\..\lib\libthreadrun.a threadrun.o
