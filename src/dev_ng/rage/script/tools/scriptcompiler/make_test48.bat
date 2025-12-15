@echo off
echo SCRIPT > test48.sc
echo INT A >> test48.sc
for /l %%I in (1,1,12000) do echo A = A + 1 >> test48.sc
echo ENDSCRIPT >> test48.sc
