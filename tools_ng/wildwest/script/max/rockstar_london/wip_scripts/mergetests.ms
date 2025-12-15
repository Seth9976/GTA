clearlistener()
filename =  "W:\\projects\\payne\\payne_art\\Maps\\c_nyc\\nyc_bar_ext.max"

objectlist = getMAXFileObjectNames filename


for i in objectlist do
(
	test3 = #()
	append test3 i
	
	
	try 
	(
		print ("merging in "+i as string)
		mergeMAXFile filename test3 #useMergedMtlDups #renameMtlDups #alwaysReparent #mergeDups
	)
	catch
	(
		print ("failed to merge in "+ i as string)
	)
)

