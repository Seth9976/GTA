
call setenv.bat

set BUILD_DIR=%1


%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/navmeshes0.zip --uncompressed --filter=*.inv %BUILD_DIR%/0
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/navmeshes1.zip --uncompressed --filter=*.inv %BUILD_DIR%/1
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/navmeshes2.zip --uncompressed --filter=*.inv %BUILD_DIR%/2
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/navmeshes3.zip --uncompressed --filter=*.inv %BUILD_DIR%/3
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/navmeshes4.zip --uncompressed --filter=*.inv %BUILD_DIR%/4
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/navmeshes5.zip --uncompressed --filter=*.inv %BUILD_DIR%/5
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/navmeshes6.zip --uncompressed --filter=*.inv %BUILD_DIR%/6
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/navmeshes7.zip --uncompressed --filter=*.inv %BUILD_DIR%/7
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/navmeshes8.zip --uncompressed --filter=*.inv %BUILD_DIR%/8
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/navmeshes9.zip --uncompressed --filter=*.inv %BUILD_DIR%/9

REM %RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/navnodes.zip --uncompressed --filter=*.ihn %BUILD_DIR%

REM %RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/audmeshes.zip --uncompressed --filter=*.iam %BUILD_DIR%



