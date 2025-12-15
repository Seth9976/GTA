@echo off
n:
cd N:\RSGEDI\Builders\CruiseControl\live
echo CODEBUILDER_PROJECT_STATE_AGGREGATE_POLL_unity_nonunity.BAT is aggregating projects by polling
ruby %RS_TOOLSROOT%/lib/util/cruisecontrol/change_report_project_state_aggregate_poll.rb --run="%RS_TOOLSROOT%\script\util\cruisecontrol\codebuilder\codebuilder_project_state_aggregate_unity_nonunity.bat" --poll_interval="5"
echo codebuilder_project_state_aggregate_poll_unity_nonunity.bat completed.