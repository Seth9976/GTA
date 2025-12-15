if selection.count > 0 then
(
	for this in selection do
	(
		if this.boxMode == true then
		(
			this.boxMode = false
		)
		else
		(
			this.boxMode = true
		)
	)
)
else
(
	messagebox "no objects selected"
)