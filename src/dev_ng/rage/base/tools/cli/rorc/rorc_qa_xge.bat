if [%1]==[] %0 rscbeta

xgconsole /command="make BUILD=%1 -j16 -B" /openmonitor /allowremote=rorc_win32_%1 
