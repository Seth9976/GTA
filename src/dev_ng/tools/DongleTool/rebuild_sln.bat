@echo off
setlocal

%RS_TOOLSROOT%\script\coding\projbuild\helper.rb --project=DongleTool_sln --in_format=ragegen --out_type=solution type=solution

IF "%PAUSEOPTION%"=="" PAUSE
