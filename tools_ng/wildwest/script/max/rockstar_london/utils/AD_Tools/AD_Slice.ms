if (selection.count == 1) and (classOf $ == Editable_Poly) then
(
	if (subObjectLevel == 5) then
	(
		subObjectLevel = 4
	)
	
	if (subObjectLevel == 4) then
	(
		print ("applied to polygons in " + AD_SliceAxis as string)
	)
	else
	(
		subObjectLevel = 0
		print ("applied to object in " + AD_SliceAxis as string)
		addModifier $ (sliceModifier rotation: )
		subObjectLevel = 1
	)
)
else
(
	messagebox "Please select a single valid object"
)