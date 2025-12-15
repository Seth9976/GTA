objSet = for this in geometry where  (getAttrClass this == "Gta Object") collect this
for this in objSet do unfreeze this