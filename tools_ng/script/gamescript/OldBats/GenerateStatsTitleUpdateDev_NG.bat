
CALL setenv.bat

p4 sync X:\gta5\build\dev_ng\common\data\spStatsSetup.xml -s
p4 sync X:\gta5\build\dev_ng\common\data\mpStatsSetup.xml -s

p4 sync X:\gta5_dlc\mpPacks\mpBeach\build\dev\common\data\spstatssetup.xml -s
p4 sync X:\gta5\titleupdate\dev\dlc_patch\mpBeach\common\data\mpStatsSetup.xml -s
p4 sync X:\gta5_dlc\mpPacks\mpBusiness\build\dev\common\data\spstatssetup.xml -s
p4 sync X:\gta5_dlc\mpPacks\mpBusiness\build\dev\common\data\mpstatssetup.xml -s
p4 sync X:\gta5_dlc\mpPacks\mpBusiness2\build\dev\common\data\spstatssetup.xml -s
p4 sync X:\gta5_dlc\mpPacks\mpBusiness2\build\dev\common\data\mpstatssetup.xml -s
p4 sync X:\gta5_dlc\mpPacks\mpValentines\build\dev\common\data\spstatssetup.xml -s
p4 sync X:\gta5_dlc\mpPacks\mpValentines\build\dev\common\data\mpstatssetup.xml -s
p4 sync x:\gta5_dlc\mpPacks\mpCNC\build\dev\common\data\mpStatsSetup.xml -s
p4 sync x:\gta5_dlc\spPacks\dlc_agentTrevor\build\dev\common\data\spStatsSetup.xml -s
p4 sync x:\gta5_dlc\spPacks\dlc_agentTrevor\build\dev\common\data\mpStatsSetup.xml -s
p4 sync x:\gta5_dlc\mpPacks\mpHeist\build\dev\common\data\mpStatsSetup.xml -s
p4 sync x:\gta5_dlc\mpPacks\mpHeist\build\dev\common\data\spStatsSetup.xml -s
p4 sync X:\gta5_dlc\mpPacks\mphipster\build\dev\common\data\spstatssetup.xml -s
p4 sync X:\gta5_dlc\mpPacks\mphipster\build\dev\common\data\mpstatssetup.xml -s
p4 sync X:\gta5_dlc\mpPacks\mpIndependence\build\dev\common\data\spstatssetup.xml -s
p4 sync X:\gta5_dlc\mpPacks\mpIndependence\build\dev\common\data\mpstatssetup.xml -s
p4 sync X:\gta5_dlc\mpPacks\mpPilot\build\dev\common\data\spstatssetup.xml -s
p4 sync X:\gta5_dlc\mpPacks\mpPilot\build\dev\common\data\mpstatssetup.xml -s
p4 sync X:\gta5_dlc\mpPacks\mpLTS\build\dev\common\data\spstatssetup.xml -s
p4 sync X:\gta5_dlc\mpPacks\mpLTS\build\dev\common\data\mpstatssetup.xml -s
p4 sync X:\gta5_dlc\spPacks\spUpgrade\build\dev_ng\common\data\spStatsSetup.xml -s
p4 sync x:\gta5_dlc\spPacks\spUpgrade\build\dev_ng\common\data\mpStatsSetup.xml  -s
p4 sync x:\gta5_dlc\spPacks\spUpgrade\build\dev_ng\common\data\spStatsSetup.xml  -s
p4 edit X:\gta5\script\dev_ng\multiplayer\include\public\net_stat_generator.sch
p4 edit x:\gta5\script\dev_ng\core\game\data\stats_enums.sch
%RS_TOOLSRUBY% generate_stats_enum_Dev_NG.rb

pause
