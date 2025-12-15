for %%f in (*.frag) do echo #define DEBUG_SPU_JOB_NAME "%%~nf" > %%~nf_frag.cpp
for %%f in (*.frag) do echo #include "%%~nf.frag" >> %%~nf_frag.cpp
