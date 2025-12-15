clearlistener()

mapped fn updatemesh list =
(
	colname = GetAttr list (GetAttrIndex "Gta Collision" "Coll Type")
	print colname

)

list = for i in getClassInstances Col_Box asTrackViewPick:true collect (i.client)

updatemesh list