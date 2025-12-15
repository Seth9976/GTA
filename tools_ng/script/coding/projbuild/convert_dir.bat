@ECHO off
set BASE_DIR=%CD%
REM %RS_TOOLSROOT%\script\coding\projbuild\convert.rb --dir=%BASE_DIR% --out_format=vs2005 %1 %2 %3 %4 %5 %6 %7 %8
%RS_TOOLSRUBY% %RS_TOOLSROOT%\script\coding\projbuild\convert.rb --dir=%BASE_DIR% --out_format=vs2008 --unity_build_enabled %1 %2 %3 %4 %5 %6 %7 %8
REM %RS_TOOLSROOT%\script\coding\projbuild\convert.rb --dir=%BASE_DIR% --out_format=vs2010 --unity_build_enabled %1 %2 %3 %4 %5 %6 %7 %8