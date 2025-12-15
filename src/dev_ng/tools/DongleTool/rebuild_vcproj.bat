@echo off
%RS_TOOLSROOT%\script\coding\projbuild\helper.rb --project=DongleTool --in_format=ragegen --unity_build_enabled type=project template=templates\tester_2005

IF "%PAUSEOPTION%"=="" PAUSE
