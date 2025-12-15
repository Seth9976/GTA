if selection.count > 0 then
(
	for this in selection do
	(
		addModifier this (skin())
	)
)
else
(
	messagebox "no objects selected"
)