--creates an edge loop from a selected edge
try
(
	$.SelectEdgeRing()
	$.ConnectEdges()
)
catch(messagebox "nothing selected")