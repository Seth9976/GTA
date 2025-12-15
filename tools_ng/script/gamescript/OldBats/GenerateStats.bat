
CALL setenv.bat

p4 sync X:\gta5\build\dev\common\data\spStatsSetup.xml -s
p4 edit X:\gta5\script\dev\multiplayer\include\public\net_stat_generator.sch
p4 edit x:\gta5\script\dev\core\game\data\stats_enums.sch
%RS_TOOLSRUBY% generate_stats_enum.rb

pause
