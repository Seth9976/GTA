Project sample_session 
ConfigurationType exe 
RootDirectory . 
TitleId 0x545407EA
AdditionalSections 545407EA=assets\sample_session.spa

Files { 
sample_session.cpp 
} 
Libraries { 
 %RAGE_DIR%\base\src\vcproj\RageCore\RageCore 
 %RAGE_DIR%\base\src\vcproj\RageGraphics\RageGraphics 
 %RAGE_DIR%\base\src\vcproj\RageNet\RageNet 
 %RAGE_DIR%\base\src\vcproj\RageAudio\RageAudio 
 %RAGE_DIR%\suite\src\snet\snet 
 %RAGE_DIR%\suite\src\avchat\avchat 
 ..\sample_snet\sample_snet 
} 
