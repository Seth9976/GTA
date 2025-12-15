if selection.count > 0 then
(
	for this in selection do
	(
		addModifier this (uvw_xform())
	)
)
else
(
	messagebox "no objects selected"
)