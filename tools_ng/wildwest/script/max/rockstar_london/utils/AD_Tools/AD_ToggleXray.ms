print "toggle xray"
objSet = for this in selection where (getAttrClass this == "Gta Object" or getAttrClass this == "GtaCullzone") and (classOf this != XrefObject) collect this
if objSet.count > 0 then
(
	for this in objSet do
	(
		if this.xray == true then
		(
			this.xray = false
		)
		else
		(
			this.xray = true
		)
	)
)
else messagebox "Please select an object"