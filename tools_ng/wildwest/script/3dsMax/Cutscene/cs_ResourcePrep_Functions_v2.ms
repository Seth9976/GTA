--filein "X:/wildwest/script/3dsMax/Cutscene/cs_ResourcePrep_Functions.ms"
RSTA_LoadCommonFunction #("FN_Materials.ms")

--cs_ResourcePrep functions file

-- format "Starting import\n"

filein "rockstar/export/settings.ms" -- This is fast

-- Figure out the project
theProjectRoot = RsConfigGetProjRootDir()
theProject = RSConfigGetProjectName()
theWildWest = RsConfigGetWildWestDir()

global noneSkelNodePrefixes = undefined

fn rsta_findSkelSetFromPedTypeList pedTypeList pedName = 
(
	local pedStyleList = #(
		"streamedpeds",
		"componentpeds",
		"cutspeds"
		)
	
	struct skeletalData (skelSetValue, boneListValue)
	local parsedData = skeletalData()
		
	if pedTypeList != undefined then
	(		
		local xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load pedTypeList
		local xmlRoot = xmlDoc.document.DocumentElement	

		local rootNodeElement = xmlRoot.childnodes
	
		for i = 0 to (rootNodeElement.Count - 1 ) do
		(
			local rootElement = rootNodeElement.itemof(i)
			
			for pedStyle in pedStyleList do 
			(
			--format ("rootElement.name: "+rootElement.name +"\n")
				if rootElement.name == pedStyle do
				(		
					if peName == undefined do 
					(
						local childNodeElement = rootElement.childNodes
										
						for obj = 0 to (childNodeElement.count - 1) do 
						(
							local childElement = childNodeElement.itemof(obj)
							
							--format ("childElement.name: "+(childElement.name)+"\n")
							if childElement.name == "file" do 
							(
-- 								local itemElem = childElement.childNodes						
								
								local assetName = childElement.getAttribute "asset_name"
								
								if assetName == pedName do 
								(
									local parsedSkelSetVal = childElement.getAttribute "skeletonSet"
									--now we need to find the proper file path for parsedSkelSetVal
									local skelSetVal = (skelSetFolder+parsedSkelSetVal+".skelSet")
									rsta_syncFile skelSetVal			

									local fileExists = doesFileExist skelSetVal
									if fileExists == true do 
									(
										parsedData.skelSetValue = skelSetVal
									)
									local boneListVal = childElement.getAttribute "boneList"
										parsedData.boneListValue = boneListVal
								)
							)						
						)
					)
				)
			)
		)
	)

	format ("returning: "+(parsedData as string)+"\n")
	
	return parsedData
)


fn rsta_findPedSkeletonSetFromMeta pedMetaFile pedTypeList nodeToFind = 
(
	local peName = undefined
	local fragName = undefined
	local skelSet = undefined
	
	if pedMetaFile != undefined then
	(		
		local xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load pedMetaFile
		local xmlRoot = xmlDoc.document.DocumentElement	

		-- Parse the XML
		local rootNodeElement = xmlRoot.childnodes
		--print "Beginning Normal XML Parse..."
	
		for i = 0 to (rootNodeElement.Count - 1 ) do
		(
			local rootElement = rootNodeElement.itemof(i)
						
			if rootElement.name == "InitDatas" do
			(		
				if peName == undefined do 
				(
					local childNodeElement = rootElement.childNodes
									
					for obj = 0 to (childNodeElement.count - 1) do 
					(
						local childElement = childNodeElement.itemof(obj)
						
						if childElement.name == "Item" do 
						(
							local itemElem = childElement.childNodes						
							
							for nI = 0 to (itemElem.count - 1) do 
							(
								local nextElem = itemElem.itemOf(nI)
																
								if nextElem.name == "Name" do
								(
									local thisName = nextElem.innerText 								
									if (thisName as string) == nodeToFind do
									(
										peName = nodeToFind
										format ("Setting ped name to "+peName+"\n")
										
										--ok go to next item
										
										for ind = 0 to (itemElem.count - 1) do 
										(
											local followingElem = itemElem.itemOf(ind)
											
											if followingElem.name == "FragName" do 
											(
												fragName = followingElem.innerText
												format ("FragName: "+fragName+"\n")
											)
										)
									)
								)
							)
						)
					)
				)
			)
		)
	)	
	
	pedTypes = #(
		"streamedpeds",
		"componentpeds",
		"cutspeds"
		)
	
	if fragName != undefined do 
	(
		local xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load pedTypeList
		local xmlRoot = xmlDoc.document.DocumentElement	

		-- Parse the XML
		local rootNodeElement = xmlRoot.childnodes
		--print "Beginning Normal XML Parse..."
	
		for i = 0 to (rootNodeElement.Count - 1 ) do
		(
			local rootElement = rootNodeElement.itemof(i)
			
			for pedType in pedTypes do
			(
				if rootElement.name == pedType do
				(		
					if skelSet == undefined do 
					(
						local childNodeElement = rootElement.childNodes
										
						for obj = 0 to (childNodeElement.count - 1) do 
						(
							local childElement = childNodeElement.itemof(obj)
							
							--format ("childElement.name: "+(childElement.name as string)+"\n")
							
							if childElement.name == "file" do 
							(
								format ("Found file in frag...\n")
								childElementAssetName = childElement.getAttribute "asset_name"
								
								if childElementAssetName == fragName do 
								(
									format ("Found "+(fragName)+"\n")
									
									skelSet = childElement.getAttribute "skeletonSet"
									
									format ("Derived that skelSet should be set to "+(skelSet as string)+"\n")
									
									skelSet = (skelSetFolder+skelSet+".skelSet")
								)
							)
						)
					)
				)
			)
		)
		
	)
	return skelSet
)

fn rsta_removeSceneRootObjects = 
(
	rootNodes = #()
	for obj in objects do
	(
		local objName = obj.name
		local objNameLength = objname.count
		if objNameLength > 2 then (
			if (substring objName (objNameLength - 2) -1) == "-L2"then
			(			
				for obK in obj.children do 
				(
					obk.parent = undefined
				)
			)
			else
			(
				if (substring objName (objNameLength - 1) -1) == "-L"then
				(
					for obK in obj.children do 
					(
						obk.parent = undefined
					)				
				)
			)
		)
		
		if obj.parent == undefined do 
		(
			if obj.children.count == 0 do
			(
				appendIfUnique rootNodes obj
			)
		)
		
		if findstring obj.name "CLOTHSIM_" != undefined do 
		(
			appendIfUnique rootNodes obj
		)
	)
	
	delete rootNodes 
)

fn GetSkeletonsFromFile skelfile = 
(
	local skels = #()
	
	if matchpattern skelfile pattern:"*.skelset" then
	(
		-- Loadup skelset file and append all skels
		local skelset = RsSkelset filename:skelfile
		append skels skelset.mainSkeleton
		for skel in skelset.additionalSkeletons do append skels skel
	)
	else if matchpattern skelfile pattern:"*.skel.meta" do
	(
		-- return this skel
		append skels skelfile
	)
	
	return skels
)


fn rsta_exportTmpExpression exprObjects exprFilePath = 
(	
	--to make this easier I am just going to export to the same xml file and then copy it to the valid path because the tools exporter requires the file to be set to a dict
		RsExpressionExportStruct = RsExpressionExport()
		
-- 		local exprFileName = getFilenameFile exprFilePath
-- 		local exprXML = exprFileName
		local exprFileName = getFilenameFile "PedAssetSetup"
		local exprXML = exprFileName

		local 	exprXMLAttributes = (exprFileName+".xml.attributes")
		local exprBin = (exprFileName+".expr")
		local exprHashnames = (exprFileName+".expr.hashnames")
					
		local selectedDict = "test"
		local expressionData = #(exprXml,exprXMLAttributes,exprBin,exprHashnames)
		local isFaceInit = false -- may need to swap this
		
		local exportMainFile = true
		local skipOptimisation = false
		local p4integration = false
		
		format ("Passing to expression expoerter...\n")
		
		--WHY THE FUCK IS THIS ALWAYS DOING LOADS OF OUTPUT TO THE LISTENER WINDOW?		
		format ("selectedDict: "+( selectedDict as string)+"\n")
		format ("exprObjects: "+( exprObjects as string)+"\n")
		format ("expressionData: "+( isFaceInit as string)+"\n")
		format ("isFaceInit: "+( isFaceInit as string)+"\n")
		format ("exportMainFile: "+( exportMainFile as string)+"\n")
		format ("skipOptimisation: "+( skipOptimisation as string)+"\n")
		format ("p4integration: "+( p4integration as string)+"\n")
		format ("exprFileName: "+(exprFileName as string)+"\n")
		
		RsExpressionExportStruct.ExportSelectedExpressionsMain selectedDict exprFileName
	
	local exprFolder = (theProjectRoot+"assets/anim/expressions/test/")
	local exprFile = (exprFolder+"PedAssetSetup.xml")
	
	exists = doesFileExist exprFile
	
	if exists == true then
	(
		format ("Copying "+exprFile+" to "+exprFilePath+"\n")
		
		copyFile exprFile exprFilePath
		
		exists = exprFilePath
				
		--now revert
		local nodesToRevert = #(
			".xml",
			".xml.attributes",
			".expr",
			".expr.hashnames"
			)
		
		for suffix in nodesToRevert do 
		(
			gRsPerforce.revert (exprFolder+"PedAssetSetup"+suffix)
		)
		
		
	)
	else
	(
		format ("Expression did not export to "+(exprFile as string)+" this is a problem!\n")
		messagebox ("Expression did not export to "+(exprFile as string)+" this is a problem!\n")
		break()
	)
	
	return exists
)

fn rsta_findSpring obj = 
(
	springNodes = #()
	if classof obj.rotation.controller == RsSpring then
	(
		appendIfUnique springNodes obj
	)

	if classof obj.rotation.controller == Rotation_List do
	(
		for i = 2 to obj.rotation.controller.count do --skip 1st controller as thats the frozen one
		(
			if classof obj.rotation.controller[i].controller == RsSpring then
			(
				appendIfUnique springNodes obj
			)
		)
	)
			
	if classof obj.position.controller == RsSpring then
	(
		appendIfUnique springNodes obj
	)
	
	if classof obj.position.controller == position_list do
	(
		for i = 1 to obj.position.controller.count do --skip 1st controller as thats the frozen one
		(
			if classof obj.position.controller[i].controller == RsSpring then
			(
				appendIfUnique springNodes obj
			)
		)	
	)
	return springNodes
)

fn rsta_moveTexturesAbout theProp fbxFilePath = 
(
			lOldTxtPath = undefined
			lMat = undefined
			if (ClassOf theProp.material) as string == "Standardmaterial" then 
			(
				lMat = theProp.material
				lOldTxtPath = lMat.diffusemap.filename
			)
			else 
			(
				lMat = theProp.material[1]
				lOldTxtPath = lMat.diffusemap.filename
			)
			
			lObjName = theProp.name
			lFileName = fbxFilePath
			filePath = getFilenamePath fbxFilePath
			lNewFilePath = filePath + "\\" + lFileName
			
			if lOldTxtPath != "" then 
			(
				
				lTxtNameArray = filterstring lOldTxtPath "\\"
				lTxtName = lTxtNameArray[lTxtNameArray.count]	
				
				fileName = getFilenameFile fbxFilePath
				lNewTxtFilePath = filePath + "\\" + fileName + ".fbm"
				
				lNewTxtPath  = lNewTxtFilePath +"\\"+ lTxtName
				makeDir lNewTxtFilePath
				
				if doesFileExist lNewTxtPath do 
				(
					print ("Deleting file "+lNewTxtPath)
					setFileAttribute lNewTxtPath #readOnly false
					deleteFile lNewTxtPath
				)
				
				if gRsPerforce.connected() == false then gRsPerforce.connect()
				gRsPerforce.sync lOldTxtPath silent:true 
				
				
				
				existing = doesFileExist lNewTxtPath
			
				if existing == true do  
				(
					gRsPerforce.sync lNewTxtPath silent:true 
					gRsPerforce.edit lNewTxtPath silent:true
					
					--this is a little messy but we'll now delete the file if it exists
					deleteFile lNewTxtPath
				)
				
				copyfile lOldTxtPath lNewTxtPath
				
				--now add the file to p4.
				
				gRsPerforce.add #(lNewTxtPath) silent:true
				print ("Added "+lNewTxtPath+" to p4.")
				
				lMat.diffusemap.filename = lNewTxtPath
			)
			else(
				print ("this item: " + item.name + " does not have a file linked to the material" )
			)
-- 		)
-- 	)
)

fn RSTA_isMeshSkinned MyObject = 
(
	isSkinned = undefined
	
	if MyObject.modifiers[#Skin] != undefined do
	(
		isSkinned = true
		
		format (MyObject.name+" is skinned.\n")
	)
		
	if MyObject.modifiers[#Skin] == undefined do
	(
		isSkinned = false
		format (MyObject.name+" isn't skinned.\n")
	)
		
	return isSkinned
)


fn findLodObjects = 
(
	lodStrings = #(
		"_LOD", --end of string
		"_SLOD", --end of string
		"_lod_" --anywhere in string
		)
	lodObjects = #()
		
	for obj in objects do 
	(
		if superclassof obj == GeometryClass do
		(
			nameCount = obj.name.count
			
			if (substring (toLower(obj.name)) (nameCount - 3) -1) == toLower(lodStrings[1]) do
			(
				appendIfUnique lodObjects obj
				--format ("Appending "+lodStrings[1]+" "+obj.name+" to lodObjects.\n")
			)
			
			if (findString (toLower(obj.name)) (toLower(lodStrings[2]))) != undefined do
			(
				appendIfUnique lodObjects obj
				--format ("Appending "+lodStrings[2]+" "+obj.name+" to lodObjects.\n")
			)
			
			if (findString (toLower(obj.name)) (toLower(lodStrings[3]))) != undefined do
			(
				appendIfUnique lodObjects obj
				--format ("Appending "+lodStrings[3]+" "+obj.name+" to lodObjects.\n")
			)
		)
	)
	
	return lodObjects
)
-- collects all children recursively. arguments:
-- found on http://forums.cgsociety.org/showpost.php?p=4427477&postcount=2
fn CollectChildren obj &allChildren includeParent:false includeHidden:false =
(
	-- check if object should be collected
	if (includeHidden or not obj.isHiddenInVpt) and includeParent and finditem allChildren obj == 0 then
	
	append allChildren obj

	-- collect current object's children
	for c in obj.children do CollectChildren c &allChildren includeParent:true includeHidden:includeHidden
) -- end collectChildren

-- tidy up the user defined properties by sorting it alphabetically
fn ReorderTags tagMe = 
(
		currentUDP = getUserPropbuffer tagMe
		filterUDP = filterString currentUDP "\r\n"
		alphUDP = sort filterUDP
		tag = ""	
		
		for t = 1 to alphUDP.count do
		(
			tag = tag + alphUDP[t] + "\r\n"
			setUserPropbuffer tagMe tag
		)
)-- end reorderTags


-- delete any mesh info tags.  this includes selection sets and meshnames
-- deleteFromThese = the meshes to delete from
fn DelFileInfoTags deleteThisMesh =
(
	keepUDP = #()
	currentUDP = getUserPropbuffer	deleteThisMesh
	filterUDP = filterString currentUDP "\r\n"

	for f = 1 to filterUDP.count do
	(
		tempUDP = uppercase filterUDP[f]
		shortUDP = substring tempUDP 1 7
		
		if (shortUDP != "MAXFILE") then
			append keepUDP tempUDP
	)

	tag = ""
	
	if keepUDP.count == 0 then
		setUserPropbuffer deleteThisMesh tag
	else 

	for k = 1 to keepUDP.count do
	(
		tag = tag + keepUDP[k] + "\r\n"
		setUserPropbuffer deleteThisMesh tag
	)
	
	ReorderTags deleteThisMesh
)-- end delFileInfoTags

-- go through all geometry and tag it with the maxscene name
fn TagFileNameInfo meshToTag =
(
	local tagThis = ""			
	tagThis = "MaxFile=" + maxfilepath + maxfilename
	local oldTag = getUserPropbuffer meshToTag
	
	--now we need ot get the revision number of the maxfile
	local versionNumber = undefined
	local fileRev = RSTA_getToolRevision (maxfilepath + maxfilename) versionNumber	
	
	tagThis = oldTag+"\r\n"+tagThis+"\r\n"+("revision = "+(fileRev[1] as string))
	tagThis = uppercase tagThis
	setUserPropbuffer meshToTag tagThis
	ReorderTags meshToTag --tidy up the tags
)-- end tagFileNameInfo



fn CaptureDisplay =
(
	filein (RsConfigGetWildWestDir() + "script/3dsMax/Cutscene/CutsceneCaptureSphereDisplay.ms") 
)




fn restoreMaterials rageMaterialsArray = 
(
	if rageMaterialsArray != undefined then
	(
		if rageMaterialsArray.count == 24 then
		(
			for i = 1 to rageMaterialsArray.count do
			(				
				meditMaterials[i] = rageMaterialsArray[i][1][1]
				rageMat = meditMaterials[i]
				
				if rageMaterialsArray[i][2].count > 0 then
				(
					for obj = 1 to rageMaterialsArray[i][2].count do
					(
						thisObj = rageMaterialsArray[i][2][obj]
						
						thisObj.material = rageMat
					)
				)
			)
			format ("Materials restored.")
		)
		else
		(
			format ("Could not find stored materials array.\n")
		)
	
	)
	else
	(
		messagebox ("Rage materials have not been stored so we cannot restore them. Sorry\n") beep:true
	)	
)


fn Export mode = 
(
	case mode of
	(
		#cutscene:
		(
			messagebox "Export #cutscene"
		)
		#game:
		(
			messagebox "Export #game"
		)
	)
)


fn PrepareVehicle =
(	
	print "Preparing vehicle"
	
	if selection.count != 0 then
	(
		vehicleMeshes = getCurrentSelection()
-- 		vehicleMeshes = #()
-- 		appendIfUnique vehicleMeshes driver
-- 		for obj in skelArray do 
-- 		(
-- 			appendIfUnique vehicleMeshes obj
-- 		)
		SortAndSwitch vehicleMeshes
		
		VehicleSetup()-- driver skelArray
	)
	else
	(
		if queryBox "Nothing selected.\r\nI will attempt to perform this on all objects in the scene.\r\nThis could take a while.\r\nDo you want to continue?" beep:false do
		(
			hideByCategory.none() -- unhide all by categry
			max unhide all -- unhide all
			max select all --select all
			vehicleMeshes = getCurrentSelection()
-- 			vehicleMeshes = #()
-- 			appendIfUnique vehicleMeshes driver
-- 			for obj in skelArray do 
-- 			(
-- 				appendIfUnique vehicleMeshes obj
-- 			)			
			
			clearSelection()
			SortAndSwitch vehicleMeshes
			VehicleSetup()
-- 			VehicleSetup driver skelArray
			
			
		)
	)
)

fn PrepareMap =
(
	print "Preparing map"

	if queryBox "I will attempt to delete all materials in the scene.\r\nDo you want to continue?" beep:false do
	(
-- 		clear_all_materials()
		
		format ("Cleared all materials...\n")
-- 		kill_materials()
		format ("Killed all materials...\n")
		CSMapExport()
		format ("CS Map Exported.\n")
	)
)

fn SetupEnvironment = 
(
	filein (RsConfigGetWildWestDir() + "script/3dsMax/Cutscene/cs_enviroment_setup.ms")	

)
	

------------------------------------------------------------------------------------------------------------------------------------------
--WORKHORSE FUNCTIONS
------------------------------------------------------------------------------------------------------------------------------------------

fn CullTextures =
(
	print "Cull Textures"
	local shaders = getClassInstances StandardMaterial
	local diffuseMaps = for item in shaders where item.diffuseMap != undefined collect item.diffuseMap
	local buffer = #()
	local mapKeepList = #()	--array of map id's that we are going to keep
	
	--work out which maps to keep
	(
		if (CutsceneDataPrepUI.AlphaCheckBox.Checked) then
			append mapKeepList 6
	)
	
-- 	clearlistener()
-- 		for item in diffuseMaps where item.bitmap != undefined  do
	for item in diffuseMaps  do
	(
		try
		(
			item.bitmap
			append  buffer item
		)
		catch (print "problem with " + item as string)
	)
	
	diffuseMaps = makeUniqueArray buffer
	
	for item in diffuseMaps do
	(
		print item.bitmap
	)
-- 		print diffuseMaps
)

fn UnskinnedProp theProp exportAlso fbxPath =
--theProp = a single mesh
(
	for m = theProp.modifiers.count to 1 by -1 do 
	(
		if classof theProp.modifiers[m] == Skin() do 
		(
			deleteModifier theProp m
		)
	)	
	
	--move selected to 0,0,0 worldspace
	in coordsys world theProp.pos = [0,0,0]	
	
	convertto theProp editable_poly --convert mesh to edit poly
	ResetTransform theProp --reset xforms
	convertto theProp editable_poly --convert mesh to edit poly again to be sure
	
	--move selected to 0,0,0 worldspace
	in coordsys world theProp.pos = [0,0,0]
	print "Prop defined and moved to center"		
	
-- 		newRootSystem = BuildRigRootSystem theProp
	RSTA_buildPropRoot theProp false false
	
-- 		rootObj = newRootSystem[2][1]--this should be the dummy
-- 		movObj = newRootSystem[2][2]--this should be the mover
	
	rootObj = getNodeByName ("Dummy_"+theProp.name)
	movObj = getNodeByName ("Mover_"+theProp.name)
	
	local newRootSystem = #(
		#(),
		#()
		)
	
	newRootSystem[1] = RSTA_getAllChildren rootObj arr:newRootSystem[1]#()		
	
	if classOf rootObj == Dummy do--we are going to tag the dummy with the filename
	(
		DelFileInfoTags rootObj --delete the tags off the children of the export dummy
		TagFileNameInfo rootObj --tag mesh information
	)
	
	for boneDel=1 to newRootSystem[1].count do 
	(
		if newRootSystem[1][boneDel] != rootObj then
		(
			if newRootSystem[1][boneDel] != movObj then
			(
				delete newRootSystem[1][boneDel]
			)
		)
	)

	theProp.parent = movObj--parent the prop to the mover		
	exportMeshes = #()
-- 	CollectChildren rootObj &exportMeshes includeParent:true includeHidden:true --collect all the skeleton heirarchy
-- 	appendIfUnique exportMeshes theProp		
	hideByCategory.none() -- unhide all by categry
	max unhide all -- unhide all		
	clearSelection()		
	exportMeshes = RSTA_getAllChildren rootObj arr:exportMeshes#()		

	select exportMeshes
	max hide inv
	
-- 	format ("Picked "+(exportMeshes.count as string)+" export meshes.\n")
	
	rsta_moveTexturesAbout theProp fbxPath
	
	if exportAlso == true do
	(
		--hacky export selected as method.  needs better way.
		actionMan.executeAction 0 "40373"  -- File: Export Selected
	)
)--end UnskinnedProp

--****************************************************************************************
fn SkinnedProp theProp exportAlso fbxPath =
--theProp = a single mesh
(
	exportMeshes = #(theProp)
	skinningBones = #()
	objectsToShow = #()
	rootObj = undefined

	if (RSTA_isMeshSkinned theProp) == true do--if the mesh is skinned
	(
		select theProp
		max modify mode
		skinMod = theProp.modifiers[#Skin]
		modPanel.setCurrentObject skinMod
		skinnedBoneCount = skinops.getNumberBones skinMod
		
		if skinnedBoneCount > 0 do --if there are bones in the skin modifier
		(
			realBone = getBoneFromSkin skinMod 1 --find a real bone in the scene
			rootObj = WWfindRootObject realBone --find the root of the heirarchy
			CollectChildren rootObj &skinningBones includeParent:true includeHidden:true --collect all the skeleton heirarchy
		)
	)--if the mesh is skinned remember it

	if classOf rootObj == Dummy do--we are going to tag the dummy with the filename
	(
		DelFileInfoTags rootObj --delete the tags off the children of the export dummy
		TagFileNameInfo rootObj --tag mesh information
	)

	objectsToShow = exportMeshes
	join objectsToShow skinningBones		
	selectionsets["*CS Export"] = objectsToShow --create selection set of everything		
	hideByCategory.none() -- unhide all by categry
	max unhide all -- unhide all		
	clearSelection()		
	select objectsToShow
	max hide inv
	
	rsta_moveTexturesAbout theProp fbxPath
	
	if exportAlso == true do
	(
		--hacky export selected as method.  needs better way.
		actionMan.executeAction 0 "40373"  -- File: Export Selected
	)

)--end SkinnedProp

--attempt to find the export dummy
fn findTheDummy =
(
	characterNode = undefined
	try
	(
		selectByWildCard (substring MaxFileName  1 (MaxFileName.count - 5))
		exportDummy = selection[1]
		exportDummy
	)catch()
)--end findTheDummy



fn ShowSkinningAndBones = 
(
	if ((progBar != undefined) and (progBar.isDisplayed)) do (destroyDialog progBar)
	
	CreateDialog progBar width:300 Height:30
	progBar.prog.color = [225, 110, 35] --green		
	max modify mode
	exportMeshes = #()
	skinningBones = #()
	objectsToShow = #()
	characterNode = FindTheDummy() --find the export dummy
	
	if classOf characterNode == Dummy do--we are going to tag the dummy with the filename
	(
		DelFileInfoTags characterNode --delete the tags off the children of the export dummy
		--TagFileNameInfo characterNode --tag mesh information
	)
	
	if characterNode != undefined then
	(
		progBar.prog.value = 20
		CollectChildren characterNode &exportMeshes includeParent:false includeHidden:true --collect all the skeleton heirarchy
		
		if  exportMeshes.count > 0 do
		(
			progBar.prog.value = 40
			
			for checkMesh = 1 to exportMeshes.count while skinningBones.count == 0 do
			(
				if (RSTA_isMeshSkinned exportMeshes[checkMesh]) == true do--if the mesh is skinned
				(
					progBar.prog.value = 60
					skinMod = exportMeshes[checkMesh].modifiers[#Skin]
					modPanel.setCurrentObject skinMod
					skinnedBoneCount = skinops.getNumberBones skinMod
					
					if skinnedBoneCount > 0 do --if there are bones in the skin modifier
					(
						progBar.prog.value = 80
						realBone = getBoneFromSkin skinMod 1 --find a real bone in the scene
						rootObj = WWfindRootObject realBone --find the root of the heirarchy
						CollectChildren rootObj &skinningBones includeParent:true includeHidden:true --collect all the skeleton heirarchy
						progBar.prog.value = 100
					)
				)--if the mesh is skinned remember it
			)
		)
		
		objectsToShow = exportMeshes
		join objectsToShow skinningBones
		appendIfUnique objectsToShow characterNode
		selectionsets["*CS Export"] = objectsToShow --create selection set of everything
		hideByCategory.none() -- unhide all by categry
		max unhide all -- unhide all
		clearSelection()
		select objectsToShow
		max hide inv
		(destroyDialog progBar)
	)
	else
	(
		progBar.prog.color = [255,0,0]--red
		progBar.prog.value = 100
		print "Couldn't find the export dummy!"
		(destroyDialog progBar)
	)
	
	exportMeshes--pass out the meshes for the shader change
)--end showSkinningAndBones

fn VehicleSetup =
--copied from vehicle_export_setup.ms
(
	savePath = theProjectRoot + "/art/animation/resources/vehicles/"
	
	maxName = undefined
	vehicleMesh = #()
	parentDummy = undefined
	vehicleSkel = #()
	everything = #()

	--this is a neater way of getting all children.  alt method to using actionMan.executeAction 0 "40180"
	fn selectHierarchy whatGeo =
	(
		for p in whatGeo do
		(
			if p.children != undefined do
			(
				selectmore p.children
			)
		)
	)--end selectHierarchy
	
	maxName = filterstring maxFileName "_" --this should get the prefix of vehicle name which is always vehiclename_skinned.max
	chassisBoneName = (maxName[1]+"_Skel")

	try (delete $Dummy01) catch()--try and delete a dummy mesh if it exists already
	
	parentDummy = dummy pos:[0,0,0]
	parentDummy.name = "Dummy01"
	skel = getNodeByName chassisBoneName

	
	if (skel != undefined) then
	(
		skel.parent = parentDummy
		print (chassisBoneName+" parented to "+parentDummy.name)		
		hideByCategory.none()--unhide everything by category
		unhide (for obj in objects where obj.ishidden collect obj) --unhide all		
		maxName = filterstring maxFileName "_"
		meshName = maxName[1] + "_skin"

		
		try
		(
			vehicleMesh = getNodeByName meshName
		) catch (print ("Couldn't find " +meshName))

		hideByCategory.none()--unhide everything by category
		unhide (for obj in objects where obj.ishidden collect obj) --unhide all
			
		try
		(
			selectHierarchy parentDummy --select the children (and children's children) of the parentdummy
-- 			clearSelection()
-- 			select skelArray
			selectmore parentDummy --add the dummy to the selection
			selectionsets["*vehicleSkel"] = selection --create selection set of everything
			vehicleSkel = getCurrentSelection()
			clearSelection()
			print "vehicle skeleton found"
		) catch (messagebox "Can't Find Parent Dummy" title:"Materials Export Manager") --attempt to select the export dummy

		everything = vehicleSkel
		appendIfUnique everything vehicleMesh
		select everything		
		saveFile = savePath + maxName[1]
		exportFile saveFile #noPrompt selectedOnly:true using:FBXEXP		
		messageText = maxName[1] + " exported as FBX to " + saveFile + ".fbx"
		messageBox messageText title:"Materials Export Manager"
	)
	else
	(
		messageBox "Selected vehicle has no skeleton." title:"Materials Export Manager"
	)
)--end vehicleSetup

--function for getting the shader/material values and storing them
fn SwitchRageToStd matID = 
(
	if classof mlib[MatID] == Multimaterial then  --if the material is a multisub then we want to look in it
	(
		for SubID = 1 to mlib[MatID].numSubs do --for every multisub in this material
		(
			if classof mlib[matid][subid] == Rage_Shader then
			(
				varValue = ""--set an undefined value for the bitmap path
				
				for x=1 to RstGetVariableCount mlib[matid][subid] do
				(
					--if the variable type is texmap, the map type is diffuse and the path is not undefined
					if (uppercase (RstGetVariableType mlib[matid][subid] x)) == "TEXMAP" and (findstring (uppercase (RstGetVariableName mlib[matid][subid] x)) "DIFFUSE TEXTURE") != undefined and (RstGetVariable mlib[matid][subid] x) != "" do 
					(
						varValue = RstGetVariable mlib[matid][subid] x--store the bitmap path
					)
				)
				mlib[matid][subid] = Standardmaterial () --change it to a standard material
				mlib[matid][subid].diffusemap = Bitmaptexture fileName:varValue --set the diffuse map to the value we found in the rage shader
				mlib[matid][subid].showInViewport = true
			)
			else
			(
				if classof mlib[matid][subid] == Standardmaterial then
				(
					if mlib[matid][subid].diffusemap != undefined do
					(
						varValue = mlib[matid][subid].diffusemap.filename
						if varValue != undefined do
						(
							mlib[matid][subid] = Standardmaterial () --change it to a standard material
							mlib[matid][subid].diffusemap = Bitmaptexture fileName:varValue --set the diffuse map to the value we found in the rage shader
							mlib[matid][subid].showInViewport = true
						)
					)
				)
				else()
			)
		)
	)
	else
	(
		if classof mlib[matid] == Rage_Shader then
		(
			varValue = ""--set an undefined value for the bitmap path
			
			for x=1 to RstGetVariableCount mlib[matid] do
			(
				--if the variable type is texmap, the map type is diffuse and the path is not undefined
				if (uppercase (RstGetVariableType mlib[matid] x)) == "TEXMAP" and (findstring (uppercase (RstGetVariableName mlib[matid] x)) "DIFFUSE TEXTURE") != undefined and (RstGetVariable mlib[matid] x != "") do 
				(
					varValue = RstGetVariable mlib[matid] x--store the bitmap path
				)
			)
			mlib[matid] = Standardmaterial () --change it to a standard material
			mlib[matid].diffusemap = Bitmaptexture fileName:varValue --set the diffuse map to the value we found in the rage shader
			mlib[matid].showInViewport = true
		)
		else
		(
			if classof mlib[matid] == Standardmaterial then
			(
				if mlib[matid].diffusemap != undefined do
				(
					varValue = mlib[matid].diffusemap.filename
					if varValue != undefined do
					(
						mlib[matid] = Standardmaterial () --change it to a standard material
						mlib[matid].diffusemap = Bitmaptexture fileName:varValue --set the diffuse map to the value we found in the rage shader
						mlib[matid].showInViewport = true
					)
				)
			)
			else()
		)
	)
)--end switchRageToStd

--function to filter selection and switch materials
fn SortAndSwitch meshesToSort =
(
	--meshesToSort = an array of objects
	--format ("Initialising sort and switch...\n")	
	meshesToChange = #()
	
	if meshesToSort.count > 0 do
	(
		if ((progBar != undefined) and (progBar.isDisplayed)) do (destroyDialog progBar)
		CreateDialog progBar width:300 Height:30
		progBar.prog.color = [10,210,10] --green		
		
		for allSel = 1 to meshesToSort.count do
		(
			if superClassOf meshesToSort[allSel] == GeometryClass do 
			(
				append meshesToChange meshesToSort[allSel]
				--format ("Added "+meshesToSort[allSel].name+" to meshesToChange.\n")
			)
		)
		
		format ((meshesToChange.count as string)+"")
		
		if meshesToChange.count > 0 do
		(	
			format "vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv\n"
			
			print "Starting Texture Swtich"
			startTimer = timestamp()
			print ("Converting "+ (meshesToChange.count as string) + " mesh materials.")

			for selMesh=1 to meshesToChange.count do
			(
				if meshesToChange[selMesh].material != undefined do
				(
					mlib[24] = meshesToChange[selMesh].material
					print ("Changing shader on "+meshesToChange[selMesh].name)
					SwitchRageToStd 24
					meshesToChange[selMesh].material = mlib[24]
				)
				progBar.prog.value = ((100* selMesh)/meshesToChange.count)
			)
			endTimer = timeStamp()
	
			print "Texture Switch Complete"
			format "Time taken: %s\n" ((endTimer - startTimer) / 1000.0)
			format "^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^\n"
		)
		destroyDialog progBar
	)
	
)--end sortAndSwitch



--function for writing out the selection sets to a text file
fn WriteSelectionSets =
(
	everything = #()		
	outputFolder = maxfilepath  --output folder is the same as the max file
	outputFile = outputFolder + "SelectionSets.txt"  --save the file as "SelectionSets.txt"
	selectionSetFile = createFile outputFile  --now we make the text file using the above settings
	
	--fileHeadText = ("Created on " + localtime)
	--print fileHeadText to: selectionSetFile --write the system time to the text file

	for ss = 1 to selectionsets.count do
	(
		singleSelSet = #(infoText = ("Selection Set " + ss as string + " of " + selectionsets.count as string)) --some header information
		selSetName = SelectionSets[ss].name --the name of the selection set
		append singleSelSet selSetName
		matchSS = for obj in SelectionSets[ss] collect obj.name --turn sel.set into array
		append singleSelSet matchSS			
		append everything singleSelSet
	)
	
	print everything to: selectionSetFile
	
	close selectionSetFile  --housekeeping.  this closes the txt file
)--end writeSelectionSets

--function to setup map for cs export
--copied code from cs_enviroment_setup.ms
fn CSMapExport =
(
	exportOk = false
	if maxFileName != undefined then
	(
		--CSMapExport()
		
		
		--Unhide & unfreeze the dummy01 node
			max unhide all
			max unfreeze all
				
		--Select the original scene root, it can be called either Dummy01 or Dummy001
		try( 
				select $Point01 
				$.name = "PointOrig"
		)catch(format ("couldn't find $point01\n"))

		try( 
				select $Point001 
				$.name = "PointOrig"
		)catch(format ("couldn't find $point01\n"))

		if $PointOrig != undefined then
		(
			--Copy the "Point Orig" and rename
					Copy $
					select $PointOrig001 
					$.name = "SetRoot"

			--Set selection filter to select the geo and parent selection to the setroot
					setSelectFilter 2 
					max select all
					$.parent = $SetRoot
					
			--Return Selection filter to all
					SetSelectFilter 1
					
			--Clear the selection
					clearSelection()
				
			--Create "PointZerod2"
					Point pos:[0,0,0] isSelected:on
					$.name = "PointZerod2"

			--Align Setroot to "PointZerod2"
					select $SetRoot
					$.pos = $PointZerod2.pos

			--Parent the "PointZerod2" &  "Point Orig" to the SetRoot 
					select  $PointZerod2
					$.parent = $SetRoot
					select $PointOrig
					$.parent = $SetRoot
					
			--Clear the selection
					clearSelection()
					
			--select the "PointOrig" & Get offset information 
					select $PointOrig
					offsetposition = $PointOrig.pos 
					Positionfilter = (offsetposition as string)
					Position_offset_values = filterstring Positionfilter "[ ]"
					PointOrigangle = $PointOrig.rotation as eulerAngles
					offsetrotation= PointOrigangle.Z
					Rotation_offset_values = (offsetrotation as string )
					
			--Time & user stamp 
					timedate = localtime 
					Updatedby = sysInfo.username
					Filename = maxFileName as string 
					Setname = filterString Filename "." 
			
				format ("Attempting to output offset file...\n")
				-- create an offset co-ordinate file 
				makeDir @"X:\gta5\art\animation\resources\sets\Offsets" 
				output_name =  ("X:\\gta5\\art\\animation\\resources\\sets\\Offsets\\"+ Setname[1] +".log")
				outputFile = createfile output_name
					format (("<<<<<< " +Setname[1] +" >>>>>>" )+"\n") to:outputFile
					format (("Last updated by " + Updatedby + " on the " + timedate)+"\n") to:outputFile
					format (("" )+"\n") to:outputFile
					format (("Position Offset = " + Position_offset_values[1] )+"\n") to:outputFile
					format (("Rotation Offset = " + Rotation_offset_values )+"\n") to:outputFile
				close outputFile
					
				format (output_name+" created.\n")
			exportOk = true
		)
		else
		(
			messagebox ("Couldn't prep and export map as Point001/point01 not found. \n")
			exportOk = false
		)
	)
	else
	(
		messagebox ("Please save your max file and try again.\n")
	)	
		
	return exportOk
)--csMapExport

fn PrepareProp exportAlso stripMaterialsState fbxPath =
(
	local initTrans = #(undefined, undefined)
	if selection.count == 1 then
	(
		thisProp = getCurrentSelection()
		--===========================================================================================================================
		--a section to handle gun magazine meshes - bug 808586
		gunMag == false			
		propName = upperCase thisProp[1].name --get the prop name
		filterPropName = filterString propName "_" --filter the name for breaks
		shortPropName = #() --an array to hold the shortened filter data
		for x= 1 to filterPropName.count do	(append shortPropName (subString filterPropName[x] 1 3))
		magCheck = findItem shortPropName "MAG"
		if magCheck !=0 do (if filterPropName[magCheck].count == 4 do gunMag = true)
		--===========================================================================================================================
		
		if rsta_NukeMaterials true stripMaterialsState == true do 
		(
			rsta_NukeMaterials true stripMaterialsState
		)
			
		if ((RSTA_isMeshSkinned thisProp[1]) == true) and (gunMag != true) then--if the mesh is skinned
		(
			--if the mesh is skinned we need to zero the root of the rig
				
			
			format "Preparing skinned prop...\n"
-- 			thisProp = getCurrentSelection()
			thisProp = $
			
			local rootObj = getNodeByName ("Dummy_"+thisProp.name+"_P_S")


			if rootObj == undefined do
			(
				format ("Failed to find a root obj for "+thisProp.name+" of the form "+"\""+"Dummy_"+thisProp.name+"\""+"\n")
				rootObj = getNodeByName (thisProp.name+"_Dummy")
			)
			
			if rootObj != undefined then 
			(
				initTrans[1] = rootObj
				initTrans[2] = rootObj.transform
				
				rootObj.position = [0,0,0]
				
				setUserProp rootObj "geoDummyNode" "true"				
			)
			else
			(
				format ("Failed to find a root obj for "+thisProp.name+" of the form "+"\""+thisProp.name+"_Dummy"+"\""+"\n")
				format ("No rig dummy found so skipping zeroing of position.\n")
			)
			
			SortAndSwitch #(thisProp)

			SkinnedProp thisProp exportAlso fbxPath
		)
		else
		(
			if queryBox "This appears to be an unskinned prop.\r\nI will attempt create a rig root setup for it.\r\nDo you want to continue?" beep:false title:"Materials Export Manager" do
			(
				--if the rig isnt skinned we zero its position first
				
				format "Preparing unskinned prop\n"
				thisProp = $
				
				initTrans[1] = thisProp
				initTrans[2] = thisProp.transform
				thisProp.position = [0,0,0]
				
				format (thisProp.name+".position = "+(thisProp.position as string)+"\n")
				
				SortAndSwitch #(thisProp)
				UnskinnedProp thisProp exportAlso fbxPath
				
			)
		)
	)
	else (messageBox "Please run with only one object selected.")
	
	return initTrans
)

fn PrepareCharacter  =
(
	print "Preparing character"
	local pedMeshes = ShowSkinningAndBones()
	SortAndSwitch pedMeshes
	
	WriteSelectionSets()
	
-- 		addDummyData()
	RSTA_addDummyData()

)

fn rsta_UnBuildMuscles = 
(
	--will remove muscle constraints and set back to valid pose
	local muscNodes = #()
	
	for obj in objects do 
	(
		if findstring (toLower(obj.name)) "muscle" != undefined do 
		(
			appendIfUnique muscNodes obj
		)
	)
	
	tmpNode = point pos:[0,0,0] name:"tmpNode"
	
	for obj in muscNodes do 
	(
		tmpNode.transform = obj.transform
		
		select obj
		rsta_freezeTransform()
		obj.transform = tmpNode.transform
		rsta_freezeTransform()
	)	
	
	delete tmpNode
	
	format ("Muscles un built\n")
)


fn PrepareExpressions pedNameAndPath exprNodesToUse =
(
	format "Preparing expressions\n"
	
	rsta_UnBuildMuscles()

	filein (RsConfigGetWildWestDir() + "script/3dsMax/Characters/Rigging/usefulScripts/RSTA_cleanExpressionControllersForMotionBuilder.ms")
	format "Controllers cleaned for mb.\n"
	--from "X:\gta5\tools\wildwest\script\3dsMax\Characters\Rigging\riggingToolsGUI.ms" lines 154 -> 155
	filein (RsConfigGetWildWestDir() + "script/3dsMax/Characters/Rigging/findExpressionObjects.ms")
	format "Expression set Created\n"		
	
	format ("Trying to save expressions on:\n")
	for obj in exprNodesToUse do
	(
		format (obj.name+"\n")
	)
	
	select exprNodesToUse	
	
	
	--from "X:\gta5\tools\wildwest\script\3dsMax\Characters\Rigging\ExpressionExporter\expressionGUI.ms" lines 161 -> 164
	filein (RsConfigGetWildWestDir() + "script/3dsMax/Characters/Rigging/ExpressionExporter/objectOutput.ms")	
	filein (RsConfigGetWildWestDir() + "script/3dsMax/Characters/Rigging/ExpressionExporter/expressionOutputXML.ms")	
	print "Expressions saved"
	
	local dummyObj = getNodeByName "Dummy01"
	local exprFile = undefined
	local thisPath = maxFilePath
	if thisPath != undefined do
	(
		if maxfileName != undefined do
		(				
			output_nameXML = (pedNameAndPath+"_RSNXML.xml")		
			if (doesFileExist output_NameXml) == true then
			(
				--deleteFile output_nameXML
				exprFile = output_nameXML
			)
		)
	)

	
			
-- 	if dummyObj != undefined do 
-- 	(
-- 		setUserProp dummyObj "exprFile" (exprFile as string)
-- 	)
-- 	
	
	return exprFile
)

fn rsta_exportFatExpressionXml fatXmlfileName = 
(
	format "Firing rsta_exportFatExpressionXml function\n"
	max unhide all
	
	local currsel = selection as array
-- 	local currsel = objects as array
	
	max unfreeze all
	
	tmpSel = objects as array
	
	select tmpSel
	
	max select all
-- 	local strName = filterstring fbxFileName "."
	
-- 	local fatxmlFile = strName[1]+".xml"
	
	global missingDriverObjects = #() --used to store missing objects required in the expressions
	global exprXmlFile = undefined -- used to store the name of the file the expressions will be saved to
	global expressionObjects = #() --used to store which objects are epression driven
	global ancilliaryLookAtNodes = #() --used to store look at targets / up vector nodes
	global caDriverObjects = #()
	global final_expressionData = #()--used to store all expression data
	global final_springData = #()--used to store all spring data
	global final_lookAtData = #() --used to store all lookAtData
	global final_customAttrData = #() --used to store all custom attribute info
	global controllersToZero = #() --used to store all expression controllers. We use this to zero their weights on export and then set back to 100%			
	
	
	RSTA_SaveExpressions fatXmlfileName undefined undefined

	--now empty those arrays
	global missingDriverObjects undefined
	global exprXmlFile = undefined -- used to store the name of the file the expressions will be saved to
	global expressionObjects = undefined
	global ancilliaryLookAtNodes = undefined
	global caDriverObjects = undefined
	global final_expressionData = undefined
	global final_springData = undefined
	global final_lookAtData = undefined
	global final_customAttrData = undefined
	global controllersToZero = undefined
	
	select currsel
	
	format ("Fat xml expression export complete.\n")	
)

fn rsta_findObjectsToKeep charDummy = 
(
	/**
	WILL FIND ALL CHILDREN OF NODES IN NODES TO KEEP AND ENSURE THAT THESE ARE PASSED THROUGH AS A SELECTION
	THIS CAN THEN BE USED TO FILTER WHAT WE TEMPORARILY DELETE FROM THE SCENE.
	**/
	objectsToKeep = #()
	nodesToTest = #(
		charDummy,
		"FaceFX",
		"Ambient_UI",
		"Dummy01",
		"faceControls_OFF",
		"FacialAttrGUI",
		"facialRoot_C_OFF",
		"TEXT_Normals",
		"WRINKLES_TEXT"
		)
		
	substArray = #(
		"RECT",
		"3Lateral_UFC_",
		"LOC_",
		"TEXT_",
		"CTRL_",
		"GRP_",
		"FRM_"
		)
	
	for obj in objects do 
	(
-- 		if substring obj.name 1 4 == "RECT" do 
-- 		(
-- 			appendIfUnique nodesToTest obj.name
-- 		)
		
		for str in substArray do
		(
			strLen = str.count
			
			if substring obj.name 1 strLen == str do
			(
				appendIfUnique nodesToTest obj.name
			)
		)
		
		if (findstring (toLower(obj.name)) "gui") != undefined do
		(
			appendIfUnique nodesToTest obj.name
		)
		
		if obj.name == "head" do
		(
			if classof obj == Dummy do
			(
				appendIfUnique nodesToTest obj.name
			)
		)
	)		
	
	for item in nodesToTest do
	(		
		thisNode = getNodeByName item

		if thisNode != undefined then
		(
			append objectsToKeep thisNode
			objectsToKeep = RSTA_getAllChildren thisNode arr:objectsToKeep#()
		)
		else
		(
			format ("Couldn't find "+(item as string)+"\n")
		)
	)
	
	return objectsToKeep	
)

fn rsta_exportFbx fbxFileName fbxVer exportSelected = 
(
	RSTA_addEditFileInPerforce fbxFileName	
		
	if fbxVer == 2010 then
	(
		--think i need to call the import here
		pluginManager.loadClass FBXEXP
		fbxExporterSetParam "FileVersion" "FBX 201000"
				
		exportFile fbxFileName #noPrompt selectedOnly:exportSelected using:FBXEXP		
		
		format ("Exported "+fbxFileName+" as FBX version "+(fbxVer as string)+"\n")
	)
	else
	(
		if fbxVer == 2012 then
		(
			version = 2012
			
			pluginManager.loadClass FBXEXP
			
			fbxExporterSetParam "FileVersion" "FBX201200"
			exportFile fbxFileName #noPrompt selectedOnly:exportSelected using:FBXEXP		
			
			format ("Exported "+fbxFileName+" as FBX version "+(fbxVer as string)+"\n")
		)	
		else
		(
			format ("Couldn't export fbx file as version was set to "+(fbxVer as string)+"\n")
			messagebox ("Couldn't export fbx file as version was set to "+(fbxVer as string)+"\n") beep:true title:"Save Error!"
		)
	)
)

fn rsta_prepForFBXExport = 
(
	fbxFileName = getSaveFileName caption:"FBX File" types:"FBX File (*.FBX)|*.fbx|All Files (*.*)|*.*|"
	if fbxFileName != undefined then
	(
		fbxVer = 2012
		rsta_exportFbx fbxFileName fbxVer
	)
	else
	(
		format ("No valid fbx file picked.\n")
	)	
)

fn ResetScaleBones RootBone =
(
-- 	select rootBone 
-- 	rsta_freezeTransform()
	ResetScale RootBone
	--print RootBone.name
	if RootBone.children.count>0 then
	(
		for i=1 to RootBone.children.count do 
		(
			ResetScaleBones RootBone.children[i]
		)
	)
)



fn rsta_findPedNodeInPedMeta pedMetaFile nodeToFind = 
(
	format ("Testing if "+nodeToFind+" is in "+pedMetaFile+"...\n")
	
	if pedMetaFile != undefined then
	(		
		struct pedDataStruct (peName, expressionSet, expressionDict, expressionName)
		
		local thisStructData = pedDataStruct()		
		
		local xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load pedMetaFile
		local xmlRoot = xmlDoc.document.DocumentElement	

		-- Parse the XML
		local rootNodeElement = xmlRoot.childnodes
		--print "Beginning Normal XML Parse..."
	
		for i = 0 to (rootNodeElement.Count - 1 ) do
		(
			local rootElement = rootNodeElement.itemof(i)
						
			if rootElement.name == "InitDatas" do
			(						
				local propertyArray = #(
					#(thisStructData.expressionSet, "ExpressionSetName", undefined),
					#(thisStructData.expressionDict, "ExpressionDictionaryName", undefined),
					#(thisStructData.expressionName, "ExpressionName", undefined)
					)
				
				for prop in propertyArray do
				(
					propStruct = prop[1]
					propName = prop[2]
					
					format ("Looking for "+propName+"\n")
					
					if propStruct == undefined do 
					(
						local childNodeElement = rootElement.childNodes
										
						for obj = 0 to (childNodeElement.count - 1) do 
						(
							local childElement = childNodeElement.itemof(obj)
							
							if childElement.name == "Item" do 
							(
								local itemElem = childElement.childNodes						
								
								for nI = 0 to (itemElem.count - 1) do 
								(
									local nextElem = itemElem.itemOf(nI)
									
									if nextElem.name == "Name" do
									(
										local thisNameText = nextElem.innerText 								
										if (thisNameText as string) == nodeToFind do
										(
											thisStructData.peName  = thisNameText
											
											for nIb = 0 to (itemElem.count - 1) do 
											(
												local tnextElem = itemElem.itemOf(nIb)
												
												if tNextElem.name == propName do 
												(
													prop[3] = tNextElem.innerText
													
													format ("Set "+propName+" to "+tNextElem.innerText+"\n")
												)
											)
										)
									)										
								)
							)
						)
					)
				)
				
				thisStructData.expressionSet = propertyArray[1][3]
				thisStructData.expressionDict = propertyArray[2][3]
				thisStructData.expressionName = propertyArray[3][3]
			)
		)
	)		
	
	format ("Returning "+(thisStructData as string)+"\n")
	return thisStructData
)

fn rsta_sourcePedName pedMetaFile = 
(
	local rootNodes = #()
	for obj in objects do 
	(
		if obj.parent == undefined do 
		(
			append rootNodes obj
		)
	)
					
	local pedName = undefined
	local characterNode = undefined
	
	local isCsPed = false
	
	local parsedData = undefined
	
	for pNameNode in rootNodes do
	( 
		if pedName == undefined do 
		(
			local pName = pNameNode.name
			
			local lowerCaseName = (toLower(substring pName 1 3))

			local noneSpecificName = (substring pName 4 -1)

			if lowerCaseName == "cs_" then 
			(				
				pName = ("CS_"+noneSpecificName) --for safety
			)
			else
			(
				if lowerCaseName == "ig_" then 
				(					
					pName = ("IG_"+noneSpecificName) --for safety
				)				
			)
			
			if (substring pName 1 3) == "IG_" then 
			(
				pName = substituteString pName "IG_" "CS_"
				isCsPed = true
			)
			else
			(
				if (substring pName 1 3) == "ig_" then 
				(
					pName = substituteString pName "ig_" "cs_"
					isCsPed = true
				)
			)
		
			parsedData = rsta_findPedNodeInPedMeta pedMetaFile pName
			
			pedName = parsedData.peName
			
			format ("pedName: "+(pedName as string)+"\n")
			
			if pedName == undefined do 
			(
				format ("Fallback parsing to "+(metaPedMetaFile as string)+"\n")
				parsedData = rsta_findPedNodeInPedMeta metaPedMetaFile pName
			)
			
			pedName = parsedData.peName
						
			if pedName != undefined then
			(
				characterNode = pNameNode
				format ("Set characterNode to "+(pNameNode as string)+"\n")
			)	
			else
			(
				--messagebox ("Doesnt look like ped parse worked...")
			)
		)
	)
-- 	return characterNode
	return parsedData
)	

fn rsta_scalePedFromMetaFile pedMetaFile charSex udpData = 
(
	format ("pre stored udp data: "+(udpSata as string)+"\n")
	
	--first we will query the peds.pso.meta to see if we actually need to scale the ped.
	local rootNodes = #()
	for obj in objects do 
	(
		if obj.parent == undefined do 
		(
			append rootNodes obj
		)
	)
					
	local pedName = undefined
	local characterNode = undefined
	local parsedStandardExportBonelist = undefined
	local isCsPed = true
-- 	local udpData = undefined
	
	parsedData = rsta_sourcePedName pedMetaFile
	
	format ("parsedData: "+(parsedData as string)+"\n")

	if parsedData.peName != undefined then
	(
-- format ("\n\nRRAAVVIINN! parsedData.peName: "+(parsedData.peName)+"\n"+("existing udpData: "+(udpData as string))+"\n\n\n")
		
		characterNode = getNodeByName parsedData.peName	
		
		if characterNode == undefined do 
		(		
			local pdName = (toLower(parsedData.peName))
			characterNode = getNodeByName (substituteString pdName "cs_" "ig_")
			
			if characterNode == undefined do 
			(
				characterNode = getNodeByName (substituteString pdName "ig_" "cs_")
			)
		)
		
		pedName = characterNode.name
		
		
		
		if (substring (toLower(pedName)) 1 3 ) == "ig_" then
		(
			isCsPed = false
		)
		
		if isCsPed == true then 
		(
			if pedName != undefined then
			(	
				if (substring pedName 1 3) == "IG_" then 
				(
					pedName = substituteString pedName "IG_" "CS_"
				)
				else
				(
					if (substring pedName 1 3) == "ig_" then 
					(
						pedName = substituteString pedName "ig_" "cs_"
					)
				)
				
				format ("Now using "+pedName+" as search string within "+pedMetaFile+"\n")
				
				local thisScaleVal = rsta_ParsePedsMetaForScale pedMetaFile pedName 
				
				local parsedSkelSetData = rsta_findSkelSetFromPedTypeList pedTypeList pedName
						
				local skelset = parsedSkelSetData.skelSetValue
				local parsedStandardExportBonelist = parsedSkelSetData.boneListValue
				
				if skelSet == undefined do 
				(
					format ("SkelSet could not be derived from "+pedTypeList+" falling back to meta parse...\n")
					local skelSet = rsta_findPedSkeletonSetFromMeta metaPedMetaFile pedTypeList pedName
					format ("SkelSet could not be derived from "+metaPedMetaFile+"\n")
					if skelSet == undefined do 
					(
						skelSet = rsta_findPedSkeletonSetFromMeta pedMetaFile  pedTypeList pedName
						
						if skelSet == undefined do 
						(
							format ("Skelset could not be correctly derived from "+pedMetaFile+" \nSkelset returned as undefined. This may cause errors.\n")
						)
					)
				)
				
				if thisScaleVal == 1.0 then --if scale is set to 1.0 then see if the ped is in metapeds file instead.
				(
					format ("Unable to find a CutsceneScale entry for "+ pedName+" in "+pedMetaFile+" this may break cs ped creation."+"\n")
					thisScaleVal = rsta_ParsePedsMetaForScale metaPedMetaFile pedName 
-- 					skelSet = rsta_findPedSkeletonSetFromMeta metaPedMetaFile pedTypeList pedName
				)
				else
				(
					format ("PEDSCALE: "+pedName+" should be scaled to "+(thisScaleVal as string)+"\n")
				)
				
				expressionData = 
				
				format ("We think SkelSet should be: "+(skelSet as string)+"\n")
				
				local skinpath = "c:/skins/"
				
				if thisScaleVal != undefined then
				(
					if thisScaleVal != 1.0 then
					(
						format ("Ped needs scaling to "+(thisScaleVal as string)+"\n")
						local skinnedMeshes = #()
								
						--SCALE THE SKELETON
						--first we need ot get the dummy. As this is a ped we know it's called Dummy01
						local rootObj = getNodeByName "Dummy01"
											
						local rigArray = #(rootObj)
						RSTA_getAllChildren rootObj arr:rigArray#() --get the rig array for use later						
						
						for o in characterNode.children do
						(
							xmlFile = ("c:/skins/tmpAsset_"+o.name+".vml")
							rsta_savePerComponentSkinning o skinSaveFileName:xmlFile
						)
						
						format ("Skinning saved.\n")					
						rootObj.scale=[thisScaleVal,thisScaleVal,thisScaleVal]
						
						for o in characterNode.children do
						(
							collapseStack o
						)
						format ("Skel scaled and stacks collapsed\n")

						ResetScaleBones rootObj

						for o in characterNode.children do
						(

							xmlFile = ("c:/skins/tmpAsset_"+o.name+".vml")
							try(
							rsta_importSkinWeightsFromXml xmlFile o)catch()
						)	
						
						format ("parsedData: "+(parsedData as string)+"\n")
						format ("Ped scaling to "+(thisScaleVal as string)+" done.\n")
					)
					else
					(
						format "No valid pedName nodes found within none parented objects.\n"
					)
									
					local exprName = parsedData.expressionName
					format ("exprName: "+(exprName as string)+"\n")
					
					if toLower(exprName) != "null" then
					(
						exprPath = (theProjectRoot+"assets\\anim\\expressions\\")
						exprDict = parsedData.expressionDict										
-- 						exprFile = (exprPath+exprDict+"\""+exprName+".xml"+"\r\n"+"ISEXPRSET = false")
						exprFile = (exprPath+exprDict+"\\"+exprName+".xml"+"\r\n"+"ISEXPRSET = false")
					)
					else
					(
						exprFile = (parsedData.expressionSet+"\r\n"+"ISEXPRSET = true")
					)
					
					local versionNumber = undefined
					local fileRev = RSTA_getToolRevision (maxfilepath + maxfilename) versionNumber	
					
					struct udpDatStruct (geoDummyNode, igToCsValue, maxFile, pedSex, skelSet, boneList, exprFile, revision)
					
					if udpData == undefined then
					(
						udpData = udpDatStruct()		
						
						udpData.geoDummyNode = "true"
						udpData.igToCsValue = (thisScaleVal as string)
						udpData.maxFile = (maxfilePath+maxFileName)
						udpData.pedSex = (charSex as string)
						udpData.skelSet = (skelSet)
						udpData.boneList = (parsedStandardExportBonelist)
						udpData.exprFile = (exprFile)
						udpData.revision = fileRev
						
						format ("Filled udpData struct: "+(udpData as string)+"\n")
					)
					else
					(
						format ("Using pre filled udpData...\n")
					)
				)
				else
				(
					format ("Unable to find a CutsceneScale entry for "+ pedName+" in "+pedMetaFile+" or "+metaPedMetaFile+" this may break cs ped creation."+"\n")
					messagebox ("Unable to find a CutsceneScale entry for "+ pedName+" in "+pedMetaFile+" or "+metaPedMetaFile" this may break cs ped creation."+"\n")
					characterNode = "DONOTCONTINUE"
				)
			)
			else
			(
				format ("Unable to find ped in "+(pedMetaFile as string)+"\n")
			)
		)
		else
		(		
			format ("This does not appear to be a CS_ ped so skipping scale process.\n")
		)	
	)
	else
	(
		format ("Parse failed.\n")
	)
-- 	return characterNode
	format ("Returning filled data struct as "+"#("+(characterNode as string)+", "+(udpData as string)+")"+"\n")
	return #(characterNode, udpData)
)

fn PrepAndExportCharacter fbxFileName stripMaterialsState pedMetaFile charSex exportAsOldSchoolStyle exportStyle metaPedMetaFile udpData = 
(
	struct returnStruct (pedDummyNode, udpData)
	format ("PED EXPORT PATH: "+fbxFileName+"\n")
-- 	messagebox ("PED EXPORT PATH: "+fbxFileName+"\n")
-- 	
-- 	break()
	
	start = timestamp()
	
	rsta_unHideUnFreezeLayers()
	
	local tmpDummy = getNodeByName "Dummy01"
	local pedDummyNode = undefined
	
	local returnDataFromFn = returnStruct ()
	
	if tmpDummy == undefined then
	(
		format "We could not find Dummy01. Please check the top most node of your skeletal hierarchy is named correctly.\n"
		messagebox "We could not find Dummy01. Please check the top most node of your skeletal hierarchy is named correctly." beep:true title:"ERROR!"
	)
	else
	(	
		undo label:"Prep and Export Character" on(
		
		--first off we need to pick the name and location of the fbx file to save
		
		if fbxFileName == undefined do 
		(
			fbxFileName = getSaveFileName caption:"FBX File" types:"FBX File (*.FBX)|*.fbx|All Files (*.*)|*.*|"
		)
		
		if fbxFileName != undefined then
		(	
			
			try (makedir "c:\\skins")catch()
			
			objArray = objects as array
						
			local perforceClNumber = undefined	
			--first off remove any template heads.
			filein (RsConfigGetWildWestDir() +"script\\3dsMax\\Characters\\Rigging\\ambientFacial\\removeGuideHead.ms")
				
--first off sync the ped meta files
			local df = doesFileExist pedMetaFile
						
			if df != true do 
			(
				rsta_syncFile pedMetaFile 
			)			
			
			df = doesFileExist metaPedMetaFile
						
			if df != true do 
			(
				rsta_syncFile metaPedMetaFile 
			)			
			--now we will delete unselected nodes	
	
			
			charDummy = findTheDummy()
			--format ("charDummy: "+(charDummy as string)+"\n")
						
			selArray = rsta_findObjectsToKeep charDummy.name

-- 			setUserProp charDummy "geoDummyNode" "true"
			
			select selArray
			
			pelvAux = getNodeByName "CTRLRIG_Pelvis_AUX"
			
			if pelvAux != undeifned do 
			(
				format ("Found "+pelvAux.name+"\n")
				appendIfUnique selArray pelvAux
				RSTA_getAllChildren pelvAux arr:selArray#()
				
			)
			
			gsPelvAux = getNodeByName "gs:CTRLRIG_Pelvis_AUX"
			if gsPelvAux != undeifned do 
			(
				format ("Found "+gsPelvAux.name+"\n")
				appendIfUnique selArray gsPelvAux
				RSTA_getAllChildren gsPelvAux arr:selArray#()
				
			)	
			
			gotData = rsta_scalePedFromMetaFile pedMetaFile charSex udpData

			pedDummyNode = gotData[1]			
			udpDataNew = gotData[2]

			if pedDummyNode != undefined then
			(		
				local objArray = objects as array
				rsta_killAllKeys objArray
				
				--this next bit gets around people who can't use a keyboard
				--ensures that if peds are named with a mismatch of case on their ig/cs identifier that it works ok
				local tmpPedDumNode = getNodeByName pedDummyNode.name
				
				lowerCaseName = (toLower(substring tmpPedDumNode.name 1 3))

				if lowerCaseName == "ig_" then 
				(
					local noneSpecificName = (substring tmpPedDumNode.name 4 -1)
					tmpPedDumNode.name = ("IG_"+noneSpecificName) --for safety
				)
				else
				(
					if lowerCaseName == "cs_" then 
					(
						local noneSpecificName = (substring tmpPedDumNode.name 4 -1)
						tmpPedDumNode.name = ("CS_"+noneSpecificName) --for safety
					)				
				)
				
				if pedDummyNode != "DONOTCONTINUE" then
				(					
					if (substring (toLower(pedDummyNode.name)) 1 3) == "ig_" do 
					(
						local scVal = undefined
						if udpDataNew != undefined do
						(
							scVal = udpDataNew.igToCsValue
						)
						
						if scVal == undefined do 
						(
							format ("No cutsceneScale value found setting to 1.0\n")
							if udpData != undefined do 
							(
								udpDataNew.igToCsValue = "1.0"
							)
						)					
					)
										
					select selArray
					selectionSets["*selArray"] = selection
					
					objArray = objects as array
					objToDelete = #()
					for o = objArray.count to 1 by -1 do 
					(
						obj = objArray[o]
						fnd = finditem selArray obj
						
						if fnd == 0 then
						(
							--format ("Couldn't find "+obj.name+" in selArray\n")
							
							if obj.name != "Target001" then
							(
								if obj.name != "LOD_Camera" then
								(
									appendIfUnique  objToDelete obj
								)
							)
							
							if (substring obj.name 1 12 ) == "3Lateral_UFC_" do
							(
								appendIfUnique objToDelete obj
							)
						)
					)	
					local foundMuscles = false
					
					for obj in objects do 
					(
						if (substring obj.name 1 12 ) == "3Lateral_UFC_" do
						(
							appendIfUnique  objToDelete obj
						)	
						
						fnd = (findString (toLower(obj.name)) "muscle")
						if fnd != undefined do 
						(
							foundMuscles = true
						)
						
						if classof obj == Col_Capsule do 
						(
							appendIfUnique objToDelete obj
						)					
					)
					
					delete objToDelete
					--now we need to export the expressions to fat xml					
					local strName = filterstring fbxFileName "."			
					local pedPath = (maxFilePath)
					local pedFileName = (getFilenameFile fbxFileName)
					local pedNameAndPath = (pedPath + pedFileName)			
					
					global predefinedExpressionStuff = undefined									
					
					if exportAsOldSchoolStyle == true do
					(
						local fatXmlfileName = (pedNameAndPath+"_fat.xml")
						format ("initialising fat xml export to "+fatXmlfileName+"\n")			
						faceShit = #()
						for obj in objects do 
						(
							if (findstring obj.name "FACIAL") != undefined do
							(
								appendIfUnique faceShit obj
							)
						)
						cursel = selection as array
						select faceShit
						rsta_freezeTransform()
						
						faceControls_OFF = getNodeByName "faceControls_OFF"
						if faceControls_OFF != undefined do
						(
							faceCtrls = #(faceControls_OFF)
							faceCtrls = RSTA_getAllChildren faceControls_OFF arr:faceCtrls#()
							select faceCtrls 
							rsta_freezeTransform()
						)
						
						FacialAttrGUI = getNodeByName "FacialAttrGUI"
						if FacialAttrGUI != undefined do 
						(
							faceCtrls = #(FacialAttrGUI)
							faceCtrls = RSTA_getAllChildren FacialAttrGUI arr:faceCtrls#()
							select faceCtrls 
							rsta_freezeTransform()		
						)

						facialRoot_C_OFF = getNodeByName "facialRoot_C_OFF"
						if facialRoot_C_OFF != undefined do 
						(
							faceCtrls = #(facialRoot_C_OFF)
							faceCtrls = RSTA_getAllChildren facialRoot_C_OFF arr:faceCtrls#()
							select faceCtrls 
							rsta_freezeTransform()							
						)
						
						select cursel						
						rsta_exportFatExpressionXml fatXmlfileName			
						format ("fatxml exported\n")			
								
						format ("Firing PrepareExpressions\n")
						
						predefinedExpressionStuff = pedNameAndPath --horrible way of forcing stuff through to the old expression outputter - had to do it this way to stop breaking it!					
					)
					
					local thisSel = selection as array
					
					local exprNodesToUse = #()
					for obj in thisSel do 
					(
						if (substring obj.name 1 7) != "FACIAL_" do
						(
							if findstring (toLower(obj.name)) "muscle" == undefined do 
							(
								isSpring = rsta_findSpring obj 
								
								if isSpring.count == 0 do
								(
									appendIfUnique exprNodesToUse obj
								)
							)
						)
					)
					
					format ("Beginning game style expression export...\n")
					select exprNodesToUse
			
					local exprFilePath = getFilenamePath fbxFileName
					local exprFileName = getFilenameFile fbxFileName
					local exprFile = (exprFilePath+exprFileName+"_expression.xml")
					
					local perforceClNumber = undefined
					
					if exportAsOldSchoolStyle == true then
					(
						PrepareExpressions pedNameAndPath exprNodesToUse
					)
					else
					(				
						--dont need to export expressions with new style as kat will parse via peds.pso.meta
					)

					format ("Initial cl number: "+(perforceClNumber as string)+"\n")
										
					format ("Firing PrepareCharacter\n")
					PrepareCharacter()
		
					select thisSel
						
					format ("Firing rsta_NukeMaterials\n")
					rageMaterials = rsta_NukeMaterials true stripMaterialsState

					local continueExport = true
					--now we need to save out a skel file
					if exportAsOldSchoolStyle != true do 
					(
						--we need to ensure that the masterlists folder is synched because the skel.meta generator from tools doesnt force this but crashes if it doesnt exist!
						local masterListFile = ("X:/rdr3/assets/metadata/characters/skeleton/masterlists/metaped.bonelist")
						local df = doesFileExist masterListFile
						
						if df != true do 
						(
							rsta_syncFile masterListFile 
						)
						
						skelFilePath = getFilenamePath fbxFileName
						skelFileName = getFilenameFile fbxFileName
						skelNameFile = (skelFilePath+skelFileName+".skel")
						
						chk_useExistingBoneListVal = false
						chk_updateExistingBoneListVal = false
						
						fileName = filterstring skelNameFile "."	
						--need to do a check here for if we wanna do a custom bonelist
						boneListFile = (fileName[1]+".bonelist")
						format ("boneListFile: "+boneListFile+"\n")
						
						bl = getFilenameFile fbxFileName
						
						standardExportBoneList = ("X:/rdr3/assets/metadata/characters/skeleton/masterlists/"+bl+".bonelist")
						if parsedStandardExportBonelist != undefined then
						(
							standardExportBoneList = parsedStandardExportBonelist
							format ("Set standardExportBoneList to: "+standardExportBoneList+" via "+parsedStandardExportBonelist+"\n")
						)

						a = doesFileExist standardExportBoneList
						
						if a == true then
						(
							format ("\n\n"+standardExportBoneList+" exists\n")
						)
						else
						(
							format ("\n\n"+standardExportBoneList+" doesn't exist.\n")
						)
												
						nodeToFind = pedDummyNode.name
												
						if nodeToFind != undefined then
						(
							--messagebox "Setting skelset"
							
							local skelset = udpDataNew.skelSet
							
							if skelSet == undefined do 
							(
								format "Attempting to re-find skelSet\n"
								skelSet = rsta_findPedSkeletonSetFromMeta metaPedMetaFile pedTypeList nodeToFind
							)
							
							local exprFilePath = getFilenamePath fbxFileName
							local exprFileName = getFilenameFile fbxFileName
							local exprFile = (exprFilePath+exprFileName+"_expression.xml")
							
							local perforceClNumber = undefined
							
							if exportAsOldSchoolStyle == true then
							(
								PrepareExpressions pedNameAndPath exprNodesToUse
							)
							else
							(				
								--dont need to export expressions with new style as kat will parse via peds.pso.meta
							)							
							
							--now we can revert clNo
							if clNo != undefined do 
							(
								--messagebox ("Reverting "+standardExportBoneList)
								format ("Reverting "+standardExportBoneList+"\n")							
								RSTA_revertFileInPerforce standardExportBoneList 
								
								--gonna revert the .bonelist and fatProperty too cos we dont need em
								
								boneListFile = (skelFilePath+skelFileName+".bonelist")
								fatPropFile = (skelFilePath+skelFileName+".fatProperty")
								RSTA_revertFileInPerforce boneListFile
								RSTA_revertFileInPerforce fatPropFile 
								RSTA_revertFileInPerforce skelMetaFile 
								--now delete the temp cl
								
								rsta_removeEmptyCl "temp Asset Setup Export Data"
							)
						)
						else
						(
							format ("Failed to derive ped name. Is this a metaPed? Setup cannot continue.\n")
							messagebox ("Failed to derive ped name. Is this a metaPed? Setup cannot continue.\n") beep:true title:"ERROR"
							continueExport = false
						)
					)					

					local igSclVal = 1.0
					--(geoDummyNode, igToCsValue, maxFile, pedSex, skelSet, exprFile, revision)
					if udpDataNew != undefined do 
					(
						igSclVal = udpDataNew.igToCsValue
					)
					if (substring (toLower(pedDummyNode.name)) 1 3) == "ig_" do 
					(
						igSclVal = 1.0
					)
					
					setUserPropBuffer pedDummyNode ""
				
					setUserProp pedDummyNode "GEODUMMYNODE" (udpDataNew.geoDummyNode as string)
					setUserProp pedDummyNode "IGTOCSVALUE" (igSclVal as string)
					setUserProp pedDummyNode "MAXFILE" (udpDataNew.maxFile as string)
					setUserProp pedDummyNode "PEDSEX" (udpDataNew.pedSex as string)
					setUserProp pedDummyNode "SKELSET" (udpDataNew.skelSet as string)
					setUserProp pedDummyNode "BONELIST" (udpDataNew.boneList as string)
					setUserProp pedDummyNode "EXPRFILE" (udpDataNew.exprFile as string)
					setUserProp pedDummyNode "REVISION" (udpDataNew.revision as string)
										
					if continueExport == true do 
					(
						--NOW WE CAN EXPORT
						--now if the character has an ambient ui then it needs to be exported as fbx2010 otherwise 2012
												
						ambientUINode = getNodeByName "Ambient_UI"
						local version = undefined
						
						--for safeties sake we'll try deleting the file
						try (
								deleteFile fbxFileName
							)catch()
						
						
						if ambientUINode != undefined then
						(
							fbxVer = 2010
							rsta_exportFbx fbxFileName fbxVer false
							
							--now need to add to p4
							RSTA_addEditFileInPerforce (fbxfilename) changelistNum:perforceClNumber
						)
						else
						(
							fbxVer = 2012
							rsta_exportFbx fbxFileName fbxVer false
							--messageBox "2012"
							--now need to add to p4
							
							RSTA_addEditFileInPerforce (fbxfilename) changelistNum:perforceClNumber
						)

						if foundMuscles == true do 
						(
							format ("Muscle nodes were found during expression output. These are not currently supported by this part of the asset setup process. They will be once Tools get the runtime expression system working inside motionbuilder.\n")
							messagebox ("Muscle nodes were found during expression output. These are not currently supported by this part of the asset setup process. They will be once Tools get the runtime expression system working inside motionbuilder.\n") beep:true title:"MUSCLES FOUND."
						)
					)
					
					returnDataFromFn.pedDummyNode = pedDummyNode
					returnDataFromFn.udpData = udpDataNew
				)	
				else
				(
					format ("We could not find a matching node inside the ped meta file for any object in the scene. We cannot continue.\n"+"Please sync "+pedMetaFile+" then try again. If the problem persists then tech art need to add this ped to the file.\n")
					messagebox ("We could not find a matching node inside the ped meta file for any object in the scene. We cannot continue.\n"+"Please sync "+pedMetaFile+" then try again. If the problem persists then tech art need to add this ped to the file.\n") beep:true title:"WARNING!"	
				)
			)	
			else
			(
				format ("We could not find a matching node inside the ped meta file for any object in the scene. We cannot continue.\n"+"Please sync "+pedMetaFile+" then try again. If the problem persists then tech art need to add this ped to the file.\n")
				messagebox ("We could not find a matching node inside the ped meta file for any object in the scene. We cannot continue.\n"+"Please sync "+pedMetaFile+" then try again. If the problem persists then tech art need to add this ped to the file.\n") beep:true title:"WARNING!"	
			)
		)
		else
		(
			format ("No valid fbx file specified.")
		)
	)
	
	
	format ("Returning pedDummyNode: "+(pedDummyNode as string)+"\n")
	)
-- 	return pedDummyNode
	return returnDataFromFn
)



-- fn PrepAndExportVehicle genType = 
fn PrepAndExportVehicle = 
(
	start = timestamp()
	local fbxFileName = undefined
	undo label:"Prep and Export Vehicle" on(
	
		selectedVehicle = selectByName title:"Pick Vehicle skin mesh." showHidden:true
		driver = selectedVehicle[1]
		format "You selected Vehicle:'%'!\n" driver.name
		
		filein ( theWildWest + "script/3dsMax/Cutscene/rsta_WheelDataXMLOutput.ms" )
		
-- 		if selection.count == 1 then
		if driver != undefined then
		(
			select driver
			format ("Exporting "+driver.name+"\n")
			if driver.modifiers[#Skin] != undefined then
			(
				--first off we need to pick the name and location of the fbx file to save
				fbxFileName = getSaveFileName caption:"FBX File" types:"FBX File (*.FBX)|*.fbx|All Files (*.*)|*.*|"				
				if fbxFileName != undefined then
				(
					format ("Exporting to "+fbxFileName+"\n")
					--now we will delete unselected nodes
					local mainName = filterstring driver.name "_"
					
					mnCount = driver.name.count
					if toLower(substring driver.name (mnCount - 4) 5) == "_skin" then
					(
						mainName = (substring driver.name 1 (mnCount - 5))
					)
					else
					(
						mainName = mainName[1]
					)
					
					format ("mainName set to "+(mainName)+"\n")
					
					local selArray = #()

					skelRootName = (mainName+"_"+"skel")
					skelRootNode = getNodeByName skelRootName
					
					if skelRootNode == undefined do 
					(
						format ("Coulldn't find "+(mainName+"_"+"skel"))
					)
					format ("skelRootNode: "+(skelRootNode as string)+"\n")
					
					skelArray = undefined
					if skelRootNode != undefined do 
					(
						append selArray skelRootNode
						selArray = RSTA_getAllChildren skelRootNode arr:selArray#()
						skelArray = deepcopy selArray
						
-- 						setUserProp skelRootNode "geoDummyNode" "true"	
					)
					append selArray driver
					
					objArray = objects as array
					objToDelete = #()
					for o = objArray.count to 1 by -1 do 
					(
						obj = objArray[o]
						fnd = finditem selArray obj
						
						if fnd == 0 then
						(
							--format ("Couldn't find "+obj.name+" in selArray\n")
							append objToDelete obj
						)
					)	
					
					delete objToDelete

					select selArray
-- 					PrepareVehicle driver skelArray
					local parentDummy = dummy pos:[0,0,0]
					parentDummy.name = "Dummy01"					
					skelRootNode.parent = parentDummy

					format ("Temp dummy generated.\n")
					meshesToSort = objects as array
					
					SortAndSwitch meshesToSort
					
					format ("Sort and switch complete.\n")
					
					--NOW WE CAN EXPORT
					--now if the character has an ambient ui then it needs to be exported as fbx2010 otherwise 2012
					
					fbxVer = 2012
					rsta_exportFbx fbxFileName fbxVer false

					format ("Exporting. This can take a little while...\n")
					--now we can undo everytihng.
					max undo
					format ("Scene reset to initial state.\n")
					fndFbx = doesFileExist fbxFileName
					
					end = timestamp()
					
					if fndFbx == true then
					(
						format ("Exported to "+fbxFileName+"\n")			
						format "Processing Prepare & Export took % seconds\n" ((end - start) / 1000.0)			
						messagebox ("Exported to "+fbxFileName+"\n") beep:true title:"Success!"
						
					)
					else
					(
						format "Processing Prepare & Export took % seconds\n" ((end - start) / 1000.0)			
						format ("Exporting appears to have failed. Please see the listener.\n") 
						messagebox ("Exporting appears to have failed. Please see the listener.") beep:true title:"WARNING!"
					)

				)
				else
				(
					format ("No valid fbx file specified.")
				)
			)
			else
			(
				format ("No skin modifier found on "+driver.name+"\n")
				messagebox ("No skin modifier found on "+driver.name+"\n") beep:true title:"WARNING!"
			)
		)
		else
		(
				format "Please select only your vehicle mesh."
				messagebox "Please select only your vehicle mesh." beep:true title:"Warning"			
			
		)
		
		
	)
)

fn EnvSetupPrepMapAndExport stripMaterialsState = 
(
	start = timestamp()
	local fbxFileName = undefined
	undo label:"Prep and Export Map" on(
		--first off we need to pick the name and location of the fbx file to save
		fbxFileName = getSaveFileName caption:"FBX File" types:"FBX File (*.FBX)|*.fbx|All Files (*.*)|*.*|"				
		if fbxFileName != undefined then
		(	
			rsta_NukeMaterials true stripMaterialsState
-- 			PrepareMap()
			
			filePath = "//depot/gta5/art/animation/resources/sets/Max_Files/"
			
			maxFile = filterString fbxFileName "."
			maxFile = (maxFile[1]+".max")
			
			if maxFile != undefined then
			(
				saveMaxFile maxFile
				
				exportOk = CSMapExport()
				
				if exportOk == true do
				(
					--format ("Exporting as fbx 2012\n")
					
					fbxVer = 2012
					rsta_exportFbx fbxFileName fbxVer false

					format ("Exporting. This can take a little while...\n")
					--now we can undo everytihng.
					max undo
					format ("Scene reset to initial state.\n")
					fndFbx = doesFileExist fbxFileName
					
					end = timestamp()
					
					if fndFbx == true then
					(
						format ("Exported to "+fbxFileName+"\n")			
						format "Processing Setup Prep and Export took % seconds\n" ((end - start) / 1000.0)			
						messagebox ("Exported to "+fbxFileName+"\n") beep:true title:"Success!"
						
					)
					else
					(
						format "Processing Setup Prep and Export took % seconds\n" ((end - start) / 1000.0)			
						messagebox ("Exporting appears to have failed. Please see the listener.") beep:true title:"WARNING!"
					)			
				)
			)
			else
			(
				format ("No max file name set")
			)
		)
		else
		(
			format ("No valid fbx file specified.")
		)
	)
)


fn ImportMapAssets interiorType = 
(
	success = true
	undo label:"Prep Map Data" on(
		
		viewpt = viewport.setLayout #layout_1
		
		viewport.SetRenderLevel #wireframe
		containerFileName  = undefined
		if interiorType == false then
		(
			containerFileName = getOpenFileName caption:"Container File" types:"Container File (*.MAXC)|*.maxc|All Files (*.*)|*.*|"				
		)
		else
		(
			containerFileName = getOpenFileName caption:"Interior File" types:"Interior File (*.MAX)|*.max|All Files (*.*)|*.*|"				
		)
		
		if containerFileName != undefined then
		(
			format ("Picked "+containerFileName+"...\n")

			if interiorType == false then
			(
				cont1 = Containers.CreateInheritedContainer containerFileName
				cont1.MakeUnique() 
				format "Made Unique\n"				
				--now unlink
				for obj in objects do 
				(
					obj.parent = undefined
				)
				
				delete cont1
				
				lodObjs = findLodObjects()
				delete lodObjs
				
				objToDelete = #()
				selArray = #()
				for obj in objects do 
				(
					if superclassof obj != GeometryClass do
					(
						append objToDelete obj
					)
				)
				
				delete objToDelete

			)
			else
			(
				mergemaxFile containerFileName #prompt 
				objToDelete = #()
				
				for obj in objects do 
				(
					if superclassof obj != GeometryClass then
					(
						append objToDelete obj
					)
				)
				
				delete objToDelete
			)
			
			format ("Initialising Editable_Mesh conversion...\n")
			for obj in objects do
			(
				convertTo obj Editable_Mesh
-- 				format ("Converted "+obj.name+" to Editable_Mesh\n")
			)
			
			noEmCount = 0
			for obj in objects do
			(
				if classof obj != Editable_mesh do
				(
					noEmCount = noEmCount + 1
					format (obj.name+" isnt Editable_mesh. It's "+((classof obj) as string)+"\n")
				)
			)
			
			format ("Total of "+(noEmCount as string)+" none Editable_Mesh objects\n")
		)
		else
		(
			format ("No container picked.\n")
		)
	)
	
	max unhide all
	
	if success == false do
	(
		max undo
	)
	
	messagebox ("Map Assets imported.") beep:true 
)

fn prepareAndExportProp = 
(	
	if selection.count == 1 then
	(
		if superclassof $ == GeometryClass then
		(
-- 			prepareAndExportProp $
	
			success = false
			undo label:"Prep and Export prop" on(
				fbxFileName = getSaveFileName caption:"FBX File" types:"FBX File (*.FBX)|*.fbx|All Files (*.*)|*.*|"
				if fbxFileName != undefined then
				(
					format ("Initialising Prep and Export Prop...\n")
					if selection.count == 1 then
					(						
-- 						select obj
						skipMatStrip = false

						initPos = PrepareProp false skipMatStrip fbxFileName
						format ("Prepared prop..\n")
						fbxVer = 2012
						rsta_exportFbx fbxFileName fbxVer true
						format ("Exported prop...\n")
						success = true
						
-- 						if initPos[1] != undefined do 
-- 						(
-- 							initPos[1].transform = initPos[2]
-- 							format ("Resetting transform on "+initPos[1].name+"\n")
-- 						)
					)
					else
					(
						format ("Please select only one object.\n")
						messagebox ("Please select only one object.\n") beep:true title:"WARNING!"
					)
				)
				else
				(
					format ("No valid fbx file picked.\n")
					success = false
				)	
			)

			if success == true do
			(
				format ("Trying to Restore scene state...\n")
				max undo
			)
			
			messagebox ("Prop Prepped and exported.") beep:true 	
		)
		else
		(
			format ($.name+" is not a valid geometry.\n")
			messagebox ($.name+" is not a valid geometry.\n") beep:true
		)
	)
	else
	(
		format ("Please only pick the prop mesh you wish to export.\n")
		messagebox ("Please only pick the prop mesh you wish to export.\n")
	)	
	
)

