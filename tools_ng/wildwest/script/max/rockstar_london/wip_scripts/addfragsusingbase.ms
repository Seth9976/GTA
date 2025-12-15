objectArray = selection as array

for object in objectArray do
(
	objXRefMgr.dupMtlNameAction = #useXRefed
	local xrefRec = objXRefMgr.AddXRefItemsFromFile object.filename objNames:(object.objectName + "_base") --(substituteString object.objectName "_base" "")

	local xrefItem = (xrefRec.GetItem 1 #XRefObjectType)
	local XrefArray
	xrefItem.GetNodes &XrefArray
	local xref = XrefArray[1]
	
	xref.name = uniqueName xref.objectName
-- 	xref.name = object.name
	xref.transform = object.transform
	xref.isHidden = false
	
-- 	delete object
)
