function AD_AppendSelectionSet setName =
(
	objset = #()
	if selectionSets[setName] != undefined then print "yay"
	for this in selectionSets[setName] do append objset this
	for this in selection do appendIfUnique objset this
	selectionSets[setName] = objset
)


AD_AppendSelectionSet "AD_containers"