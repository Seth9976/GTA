copy bin\Debug\ragePerforceChangeCommitTrigger.exe N:\RSGSAN\RAGE\P4Triggers
copy bin\Debug\*.dll N:\RSGSAN\RAGE\P4Triggers
del  N:\RSGSAN\RAGE\P4Triggers\p4review.py
copy p4review.py  N:\RSGSAN\RAGE\P4Triggers
del  N:\RSGSAN\RAGE\P4Triggers\triggerConfig*.xml
copy triggerConfig*.xml N:\RSGSAN\RAGE\P4Triggers
del  N:\RSGSAN\RAGE\P4Triggers\styles*.css
copy styles*.css N:\RSGSAN\RAGE\P4Triggers

