@echo off
for /F "usebackq tokens=1,2 delims==" %%i in (`wmic os get LocalDateTime /VALUE 2^>NUL`) do if '.%%i.'=='.LocalDateTime.' set ldt=%%j
set ldt=%ldt:~0,4%-%ldt:~4,2%-%ldt:~6,2%
FOR /F "tokens=* skip=2" %%G IN ('dir B:\ /b /o:-n') DO del B:\%%G /F /Q
pushd \\rsgedisan1n1\stats$
mysqldump -ursgeditools --password="t00lst4r*" stats_production > stats_production%ldt%.sql
popd