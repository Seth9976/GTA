SETLOCAL
pushd %RS_CODEBRANCH%
%RS_TOOLSROOT%\bin\ruby\bin\ruby.exe %RS_TOOLSROOT%\script\coding\rebuild_parser_files.rb %*
ENDLOCAL
