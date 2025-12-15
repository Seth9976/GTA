if "%1"=="" goto needname

XGConsole %1 /rebuild /openmonitor

goto done

:needname
echo Error: Missing name of XML file to run.
goto done

:done
