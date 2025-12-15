
filein (RsConfigGetWildWestDir() + "script/max/Rockstar_North/character/includes/FN_oldWWTU.ms")
OldWWCollectToolUsageData (getThisScriptFilename())
	
IMcatnode = $pup_allBlends



im_Attr = custAttributes.getDefs IMcatnode.modifiers[#Attribute_Holder]


for objDef in (im_Attr) do (
	

	format "\t%\n" objDef
	format "\tname: %\n" objDef.name
	format "\tattribute id: %\n" objDef.attribID

	
	format "\tParameter Blocks:"
	pbArray = custAttributes.getPBlockDefs objdef

	for a = 1 to pbArray.count do 
	(

		itms = pbArray[a]
	)
	
)	