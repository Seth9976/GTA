--ListTXDs.ms

objSet = for this in geometry where (GetAttrClass this == "Gta Object") and (classOf this != XRefObject) collect this
print objSet.count
TXDList = #()
TXDString = ""
for this in objSet do
(
	appendIfUnique TXDList (getattr this (getattrindex "Gta Object" "TXD"))
)
for this in TXDList do TXDString = (TXDString + this + "\n ")
TXDString = substring TXDString 1 (TXDString.count - 3)
messagebox TXDString