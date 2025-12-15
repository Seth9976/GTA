
call setenv.bat

set BUILD_DIR=%1


%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/heightmeshes0.zip --uncompressed --filter=*.inh %BUILD_DIR%/0
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/heightmeshes1.zip --uncompressed --filter=*.inh %BUILD_DIR%/1
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/heightmeshes2.zip --uncompressed --filter=*.inh %BUILD_DIR%/2
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/heightmeshes3.zip --uncompressed --filter=*.inh %BUILD_DIR%/3
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/heightmeshes4.zip --uncompressed --filter=*.inh %BUILD_DIR%/4
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/heightmeshes5.zip --uncompressed --filter=*.inh %BUILD_DIR%/5
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/heightmeshes6.zip --uncompressed --filter=*.inh %BUILD_DIR%/6
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/heightmeshes7.zip --uncompressed --filter=*.inh %BUILD_DIR%/7
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/heightmeshes8.zip --uncompressed --filter=*.inh %BUILD_DIR%/8
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/data_mk_generic_zip.rb --project=%RS_PROJECT% --output=%BUILD_DIR%/heightmeshes9.zip --uncompressed --filter=*.inh %BUILD_DIR%/9



