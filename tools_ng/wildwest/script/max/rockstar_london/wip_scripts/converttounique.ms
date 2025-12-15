for i in objects do
(
	if (InstanceMgr.CanMakeObjectsUnique i) then
	(
		InstanceMgr.MakeObjectsUnique i #prompt
	)
)