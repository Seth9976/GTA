Project sample_memtest 
ConfigurationType exe 
RootDirectory . 
Files { 
sample_memtest.cpp 
} 
Libraries { 
 ..\sample_system\sample_system 
 %RAGE_DIR%\base\samples\sample_system\sample_system 
 %RAGE_DIR%\base\src\vcproj\RageCore\RageCore 
 %RAGE_DIR%\base\src\vcproj\RageNet\RageNet 
} 
