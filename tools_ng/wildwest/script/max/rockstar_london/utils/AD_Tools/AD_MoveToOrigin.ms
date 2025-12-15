fn ADMoveToOrigin =
(
	for this in selection do
	(
		this.position = [0,0,0]
	)
)

ADMoveToOrigin()