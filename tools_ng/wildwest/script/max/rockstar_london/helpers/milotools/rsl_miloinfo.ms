--- Show Portal info ---
clearlistener()
max select none

miloList = #(Gta_MILO,GtaMloRoom)
for m in miloList do
(

list = for i in getClassInstances m asTrackViewPick:true collect (i.client)



for i in list do
(
	tab = "\t"
	if classof i == Gta_MILO then tab = ""
	format (tab+i.name +" "+i.pos as string+"\n")
	
)
)