
call setenv.bat

set BUILD_DIR=%1


%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/audmeshes0.zip --uncompressed --filter=*.iam %BUILD_DIR%/0
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/audmeshes1.zip --uncompressed --filter=*.iam %BUILD_DIR%/1
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/audmeshes2.zip --uncompressed --filter=*.iam %BUILD_DIR%/2
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/audmeshes3.zip --uncompressed --filter=*.iam %BUILD_DIR%/3
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/audmeshes4.zip --uncompressed --filter=*.iam %BUILD_DIR%/4
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/audmeshes5.zip --uncompressed --filter=*.iam %BUILD_DIR%/5
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/audmeshes6.zip --uncompressed --filter=*.iam %BUILD_DIR%/6
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/audmeshes7.zip --uncompressed --filter=*.iam %BUILD_DIR%/7
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/audmeshes8.zip --uncompressed --filter=*.iam %BUILD_DIR%/8
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/audmeshes9.zip --uncompressed --filter=*.iam %BUILD_DIR%/9



