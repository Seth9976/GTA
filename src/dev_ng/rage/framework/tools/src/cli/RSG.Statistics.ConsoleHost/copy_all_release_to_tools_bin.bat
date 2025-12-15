call copy_release_to_tools_bin.bat skippause 

call ..\RSG.Statistics.DataMigration\copy_release_to_tools_bin.bat skippause 
call ..\RSG.Statistics.GenerateAssetStats\copy_release_to_tools_bin.bat skippause 
call ..\RSG.Statistics.PopulateCaptureStats\copy_release_to_tools_bin.bat skippause 
call ..\RSG.Statistics.PopulateResourcingStats\copy_release_to_tools_bin.bat skippause 
call ..\RSG.Statistics.Console\copy_release_to_tools_bin.bat skippause 
call ..\RSG.Statistics.VerticaConsoleHost\copy_release_to_tools_bin.bat skippause 

echo Finished.
pause