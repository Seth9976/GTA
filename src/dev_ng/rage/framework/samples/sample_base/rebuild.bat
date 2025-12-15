@echo off
setlocal

%RS_TOOLSROOT%\script\coding\projbuild\helper.rb --project=game --in_format=ragegen type=project template=templates\tester_2005

%RS_TOOLSROOT%\script\coding\projbuild\helper.rb --project=game --in_format=ragegen --out_type=solution type=solution