@echo off
n:
cd N:\RSGEDI\Builders\CruiseControl\live
echo CODEBUILDER_PROJECT_STATE_AGGREGATE_POLL_2010.BAT is aggregating projects by polling
ruby %RS_TOOLSROOT%/lib/util/cruisecontrol/change_report_project_state_aggregate_poll.rb --run="%RS_TOOLSROOT%\script\util\cruisecontrol\codebuilder\codebuilder_project_state_aggregate_2008_2010.bat"
echo codebuilder_project_state_aggregate_poll_2010.bat completed.