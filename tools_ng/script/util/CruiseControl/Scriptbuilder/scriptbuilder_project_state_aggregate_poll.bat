@echo off
n:
cd N:\RSGEDI\Builders\CruiseControl\live
echo SCRIPTBUILDER_PROJECT_STATE_AGGREGATE_POLL.BAT is aggregating projects by polling
ruby %RS_TOOLSROOT%/lib/util/cruisecontrol/change_report_project_state_aggregate_poll.rb --run="%RS_TOOLSROOT%\script\util\cruisecontrol\scriptbuilder\scriptbuilder_project_state_aggregate.bat" --poll_interval="5"
echo scriptbuilder_project_state_aggregate_poll.bat completed.