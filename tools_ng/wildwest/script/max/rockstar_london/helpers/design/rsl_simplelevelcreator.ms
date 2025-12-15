
global RSL_SimpleLevelOps


filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\utils\\RSL_dotNetUIOps.ms")
filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\utils\\RSL_INIOperations.ms")
filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\utils\\RSL_BoundOps.ms")
filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\utils\\RSL_XmlOps.ms")

struct RSL_Prop
(
	name,
	isFragment = false,
	isDynamic = false,
	dontExport = false,
	dontAdd = false,
	design = false,
	type,
	offset = [0,0,0]
)

struct RSL_mapFile
(
	name,
	path,
	children
)

struct RSL_LevelData
(
	name,
	file,
	mapFiles = #(),
	interiorFiles = #(),
	propFiles = #(),
	buildingFiles = #()
)

struct RSL_SimpleLevelCreator
(
	localConfigINI = (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\helpers\\RSL_SimpleLevelCreator.ini"),
	levelsRoot = RsConfigGetIndMapDir(),
	commonData = (RsConfigGetCommonDir() + "data\\levels\\"),
	designDatFile = (RsConfigGetProjRootDir()+ "script\\dev\\map_files_that_the_script_needs_to_know_about.dat"),
	levels = #(#(),#()),
	mapFiles = #(),
	levelData,
	fragmentBoundArray = #(),
	parsingFragment = false,
	
	designMapFiles = #(),
	
	mapFilesToProcess = #(),
	interiorFilesToProcess = #(),
	
	designPropArray = #(),
	standardPropArray = #(),
	dynamicPropArray = #(),
	fragmentPropArray = #(),
	deletePropArray = #(),
	
	propTypeArray = #(),
	fixedXMLArray = #(),
	
	dontExport = getAttrIndex "Gta Object" "Dont Export",
	dontAdd = getAttrIndex "Gta Object" "Dont Add To IPL",
	
	simpleLevelForm,
	levelList,singleCheck,versusCheck,coopCheck,testCheck,deadCheck,
	mapFilesList,mapFilesTree,datCheck,
	randomColourCheck,userNameCheck,
	WireDialog,levelWireButton,designWireButton,standardWireButton,dynamicWireButton,fragmentWireButton,
	designCheck,standardCheck,dynamicCheck,fragmentCheck,
	dontAddDontExportCheck,
	minimumHeightNumeric,
	progressLabel,progress1,
	
	fn gatherLevelNames = 
	(
		local levelDirectories = getDirectories (levelsRoot + "*")
		
		levels = #(#(),#())
		
		for directory in levelDirectories do
		(
			local dataStream = directory as stringStream
			skipToString dataStream "\\levels\\"
			local mapName = readDelimitedString dataStream "\\"
			
			if matchPattern mapName pattern:"s_*" and singleCheck.checked do
			(
				append levels[1] mapName
				append levels[2] directory
			)
			if matchPattern mapName pattern:"c_*" and coopCheck.checked do
			(
				append levels[1] mapName
				append levels[2] directory
			)
			if matchPattern mapName pattern:"v_*" and versusCheck.checked do
			(
				append levels[1] mapName
				append levels[2] directory
			)
			if matchPattern mapName pattern:"t_*" and testCheck.checked do
			(
				append levels[1] mapName
				append levels[2] directory
			)
			if matchPattern mapName pattern:"d_*" and deadCheck.checked do
			(
				append levels[1] mapName
				append levels[2] directory
			)
		)
	),
	
	fn populateLevelList =
	(
		levelList.Items.Clear()
		levelList.columns.Clear()
		
		levelList.view = (dotNetClass "System.Windows.Forms.View").Details
		levelList.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Nonclickable
		levelList.fullRowSelect = true
		levelList.HideSelection = false
		levelList.columns.add "Levels" (levelList.width - 22)
		
		local levelArray = #()
		
		for level in levels[1] do
		(
			local entry = dotNetObject "System.Windows.Forms.ListViewItem" level
			
			append levelArray entry
		)
		
		levelList.Items.AddRange levelArray
	),
	
	fn isMapInDatFile datFile levelName mapFile type:"/" =
	(
		local result = false
		local dataStream = openFile datFile
		local datEntry = toLower ("IDE platform:/LEVELS/" + levelName + type + mapFile + ".IDE")
		
		while not (eof dataStream) do
		(
			local line = readLine dataStream
			
			if (toLower line) == datEntry then
			(
				result = true
			)
		)
		
		close dataStream
		
		result
	),
	
	fn getInteriorsFromXml xmlFile =
	(
		local result = #()
		
		local xml = XmlDocument()
		xml.init()
		xml.load xmlFile
		
		local levelIndex = levelList.selectedItems.Item[0].Index + 1
		local objectsElement = getXMLNodeByName xml.document.DocumentElement "objects"
		
		for i = 0 to objectsElement.ChildNodes.Count - 1 do
		(
			local object = objectsElement.ChildNodes.Item[i]
			local class = (object.Attributes.ItemOf "class").value
			local attributesElement = getXMLNodeByName object "attributes"
			local attributesClass = (attributesElement.Attributes.ItemOf "class").value
			
			case of
			(
				(class == "xref_object" and attributesClass == "Gta MILOTri"):
				(
					local refFile = (object.Attributes.ItemOf "reffile").value
					local imageFile = (levels[2][levelIndex] + "interiors\\" + (getFilenameFile refFile) + ".rpf")
					
					append result imageFile
				)
			)
		)
		
		result
	),
	
	fn getMapInteriors iplFile levelName =
	(
		local result = #()
		local interiorIDEs = getFiles ((getFilenamePath iplFile) + "interiors\\*.ide")
		local iplObjects = #()
		
		local dataStream = openFile iplFile
		skipToString dataStream "inst"
		skipToNextLine dataStream
		
		local line = readLine dataStream
		
		while line != "end" do
		(
			append iplObjects (filterString line ", 	")[1]
			
			line = readLine dataStream
		)
		
		close dataStream
		
		
		for ide in interiorIDEs do
		(
			dataStream = openFile ide
			
			----------------------------------------------------------------------------------------
			--------- Need to add a loop for multipile Mlo objects
			----------------------------------------------------------------------------------
			
			skipToString dataStream "mlo"
			skipToNextLine dataStream
			
			local mloName = (filterString (readLine dataStream) ", 	")[1]
			
			
			if (findItem iplObjects mloName) > 0 then
			(--"\\" + 
				
				
				local interior = dataPair parent:((getFilenamePath iplFile) + (getFilenameFile iplFile) + ".rpf") file:((getFilenamePath iplFile) + "interiors\\" + (getFilenameFile ide) + ".rpf")
				
-- 				print interior
				
				if datCheck.checked then
				(
					local datFile = commonData + levelName + "/" + levelName +".dat"
					
					if (doesFileExist datFile) then
					(
						if (isMapInDatFile datFile levelName (getFilenameFile interior.file) type:"/interiors/") then
						(
							append result interior
						)
					)
				)
				else
				(
					append result interior
				)
			)
			
			close dataStream
		)
		
		result
	),
	
	fn getDatEntries datFile =
	(
		local result
		local dataStream = openFile datFile
		
		if dataStream != undefined then
		(
			result = RSL_LevelData name:(getFilenameFile datFile) file:datFile
			
			while not (eof dataStream) do
			(
				local line = readLine dataStream
				
				case of
				(
					(matchPattern (toLower line) pattern:"ipl platform:*"):
					(
						local basePath = (substituteString (toLower line) "ipl platform:" "")
						local mapEntry = project.independent + (getFilenamePath basePath) + (getFilenameFile basePath) + ".rpf"
						
						if (doesFileExist mapEntry) then
						(
							append result.mapFiles mapEntry
						)
						else
						(
							format "Data Error: Unable to find rpf: %\n" mapEntry
						)
					)
					(matchPattern (toLower line) pattern:"ide platform:*"):
					(
						local basePath = (substituteString (toLower line) "ide platform:" "")
						
						case of
						(
							(matchPattern basePath pattern:"*/interiors/*"):
							(
								local mapEntry = project.independent + (getFilenamePath basePath) + (getFilenameFile basePath) + ".rpf"
								
								if (doesFileExist mapEntry) then
								(
									append result.interiorFiles mapEntry
								)
								else
								(
									format "Data Error: Unable to find rpf: %\n" mapEntry
								)
							)
							(matchPattern basePath pattern:"*/props/*"):
							(
								local mapEntry = project.independent + (getFilenamePath basePath) + (getFilenameFile basePath) + ".rpf"
								
								if (doesFileExist mapEntry) then
								(
									append result.propFiles mapEntry
								)
								else
								(
									format "Data Error: Unable to find rpf: %\n" mapEntry
								)
							)
							(matchPattern basePath pattern:"*/buildings/*"):
							(
								local mapEntry = project.independent + (getFilenamePath basePath) + (getFilenameFile basePath) + ".rpf"
								
								if (doesFileExist mapEntry) then
								(
									append result.buildingFiles mapEntry
								)
								else
								(
									format "Data Error: Unable to find rpf: %\n" mapEntry
								)
							)
						)
					)
				)
				
			)
			
			close dataStream
		)
		
		result
	),
	
	fn gatherMapFiles levelName mapDirectory =
	(
		local levelIndex = levelList.selectedItems.Item[0].Index + 1
		
		local datFile = commonData + levelName + "/" + levelName +".dat"
		local tempMapFiles = getFiles (mapDirectory + "*.rpf")
		levelData = getDatEntries datFile
		--print levelData
		--print tempMapFiles
		
		if levelData != undefined then
		(
			if not datCheck.checked then
			(
				
				for entry in tempMapFiles do
				(
					local found = false
					
					for mapPath in levelData.mapFiles do
					(
						if (toLower (getFilenameFile entry)) == (toLower (getFilenameFile mapPath)) then
						(
							found = true
						)
					)
					
					if not found then
					(
						append levelData.mapFiles entry
					)
				)
			)
			
			for mapFile in levelData.mapFiles do
			(
				local iplFile = (getFilenamePath mapFile) + (getFilenameFile mapFile) + ".ipl"
				
				
				if (doesFileExist iplFile) then
				(
					local newMapFile = RSL_mapFile name:(getFilenameFile mapFile) path:mapFile --type:"map"
					newMapFile.children = getMapInteriors iplFile levelName
-- 					print newMapFile.children 
					append mapFiles newMapFile
				)
				else
				(
					format "Data Error: Unable to find ipl: %\n" iplFile
				)
			)
		)
		else
		(
			format "Data Error: Unable to gather level data: % %\n" datFile (doesFileExist datFile)
		)
	),
	
	
	-----------------------------------------------------------------
	-- Will populate the listview with map files  from the level selected
	-----------------------------------------------------------------
	fn populateMapFiles index =
	(
		format "Updating Map Files....\n"
		mapFiles = #()
		
		local levelName = levels[1][index]
		local levelDirectory = levels[2][index]
		
		gatherMapFiles levelName levelDirectory
		
		mapFilesTree.nodes.Clear()
		
		for map in mapFiles do
		(
			local mapRoot = mapFilesTree.Nodes.Add map.name
			mapRoot.tag = dotNetMXSValue map
			
			for entry in map.children do
			(
				local child = mapRoot.Nodes.add (getFilenameFile entry.file)
				child.tag = dotNetMXSValue entry
			)
		)			
		
		mapFilesTree.ExpandAll()
	),
	
	fn decimalToFloat control =
	(
		local dValue = getProperty control #value asDotNetObject:true
		local fValue = (dotNetClass "System.Decimal").ToSingle dValue
	),
	
	fn cleanSceneMaterials =
	(
		while scenematerials.count > 0 do deleteitem scenematerials 1
	),
	
	fn getMasterNode refName type =
	(
		local result
		local nodeArray = getNodeByName refName exact:true all:true
		
		for entry in nodeArray do
		(
			if (getAttrClass entry) == "Gta Object" then
			(
				if not dontAddDontExportCheck.checked then
				(
					-- Need to check if the object is a fragement or not as we will be bringing 
					-- in the proxy which will by default have 'don export' and 'don't add to ipl' enabled
					if type == "fragment" then
					(
						result = entry
					)					
					else if not (getAttr entry dontExport) and not (getAttr entry dontAdd) then
					(
						result = entry
					)
					else
					(
						format "Master Node:%\n\tDont Export:%\n\tDont Add:%\n" refName (getAttr entry dontExport) (getAttr entry dontAdd)
						try (delete entry) catch()
					)
				)
				else
				(
					result = entry
				)
			)
			else
			(
				try (delete entry) catch()
			)
		)
		
		result
	),
	
	fn findProp refName =
	(
		local result = 0
		
		for i = 1 to propTypeArray.count do
		(
			local entry = propTypeArray[i]
			if entry.name == refName then
			(
				result = i
			)
		)
		
		result
	),
	
	fn mergeProp refName refFile type matrix layer:undefined =
	(
		local masterNode = getNodeByName (refName + "_MASTER") exact:true
		local mergedNode
		
		if masterNode != undefined then
		(
			progressLabel.text = toUpper ("Progress: Instancing " + refName)
			mergedNode = instance masterNode
			mergedNode.name = uniqueName (refName + "_PROP")
			mergedNode.transform = matrix
			
-- 			mergedNode.pos = offset
-- 			rotate mergedNode rotationEuler
		)
		else
		(
-- 			format "% : % : %\n" refName refFile type
			
			local merged = mergeMAXFile refFile #(refName) #useSceneMtlDups quiet:true
			masterNode = getMasterNode refName type -- Added Type to check for fragment objects which will import proxies and have don't export set.
			
			if merged and (isValidNode masterNode ) then
			(
				progressLabel.text = toUpper ("Progress: Merging " + refName)
				masterNode.name += "_MASTER"
				
				setCVertMode masterNode false
				masterNode.material = undefined
				append deletePropArray masterNode
				
				local index = findProp refName
				
				local before = masterNode.pivot
				resetPivot masterNode
				local offset = masterNode.pivot - before
				
				propTypeArray[index].offset = offset
				
				ResetXForm masterNode
				
				mergedNode = instance masterNode
				mergedNode.name = uniqueName (refName + "_PROP")
				mergedNode.transform = matrix
				
-- 				mergedNode.pos = offset
-- 				rotate mergedNode rotationEuler
				
				cleanSceneMaterials()
			)
			else
			(
				local exists = doesFileExist refFile
				
				format "Failed to merge prop:%\nFile:%\nExists:%\nMerged:%\nValid Node:%\n\n" refName refFile exists merged (isValidNode masterNode)
			)
		)
		
		if mergedNode != undefined then
		(
			case type of
			(
				"design":
				(
					mergedNode.wireColor = (color designWireButton.backColor.r designWireButton.backColor.g designWireButton.backColor.b)
					
					append designPropArray mergedNode
				)
				"standard":
				(
					mergedNode.wireColor = (color standardWireButton.backColor.r standardWireButton.backColor.g standardWireButton.backColor.b)
					
					append standardPropArray mergedNode
				)
				"dynamic":
				(
					mergedNode.wireColor = (color dynamicWireButton.backColor.r dynamicWireButton.backColor.g dynamicWireButton.backColor.b)
					
					append dynamicPropArray mergedNode
				)
				"fragment":
				(
					mergedNode.wireColor = (color fragmentWireButton.backColor.r fragmentWireButton.backColor.g fragmentWireButton.backColor.b)
					
					append fragmentPropArray mergedNode
				)
			)
			
			if layer != undefined then
			(
				layer.addNode mergedNode
			)
		)
	),
	
-- 	fn mergeProp refName refFile type offset rotationEuler layer:undefined =
-- 	(
-- 		local masterNode = getNodeByName (refName + "_MASTER") exact:true
-- 		local mergedNode
-- 		
-- 		if masterNode != undefined then
-- 		(
-- 			progressLabel.text = toUpper ("Progress: Instancing " + refName)
-- 			mergedNode = instance masterNode
-- 			mergedNode.name = uniqueName (refName + "_PROP")
-- 			mergedNode.pos = offset
-- 			rotate mergedNode rotationEuler
-- 		)
-- 		else
-- 		(
-- 			local merged = mergeMAXFile refFile #(refName) #useSceneMtlDups quiet:true
-- 			masterNode = getMasterNode refName
-- 			
-- 			if merged and (isValidNode masterNode) then
-- 			(
-- 				progressLabel.text = toUpper ("Progress: Merging " + refName)
-- 				masterNode.name += "_MASTER"
-- 				
-- 				setCVertMode masterNode false
-- 				masterNode.material = undefined
-- 				append deletePropArray masterNode
-- 				
-- 				mergedNode = instance masterNode
-- 				mergedNode.name = uniqueName (refName + "_PROP")
-- 				mergedNode.pos = offset
-- 				rotate mergedNode rotationEuler
-- 				
-- 				cleanSceneMaterials()
-- 			)
-- 			else
-- 			(
-- 				format "Failed to merge prop:% from:%\n" refName refFile
-- 			)
-- 		)
-- 		
-- 		if mergedNode != undefined then
-- 		(
-- 			case type of
-- 			(
-- 				"design":
-- 				(
-- 					mergedNode.wireColor = (color designWireButton.backColor.r designWireButton.backColor.g designWireButton.backColor.b)
-- 					
-- 					append designPropArray mergedNode
-- 				)
-- 				"standard":
-- 				(
-- 					mergedNode.wireColor = (color standardWireButton.backColor.r standardWireButton.backColor.g standardWireButton.backColor.b)
-- 					
-- 					append standardPropArray mergedNode
-- 				)
-- 				"dynamic":
-- 				(
-- 					mergedNode.wireColor = (color dynamicWireButton.backColor.r dynamicWireButton.backColor.g dynamicWireButton.backColor.b)
-- 					
-- 					append dynamicPropArray mergedNode
-- 				)
-- 				"fragment":
-- 				(
-- 					mergedNode.wireColor = (color fragmentWireButton.backColor.r fragmentWireButton.backColor.g fragmentWireButton.backColor.b)
-- 					
-- 					append fragmentPropArray mergedNode
-- 				)
-- 			)
-- 			
-- 			if layer != undefined then
-- 			(
-- 				layer.addNode mergedNode
-- 			)
-- 		)
-- 	),
	fn existFile fname = (getfiles fname).count != 0,
	
	fn getDesignMapFiles =
	(
		if existFile designDatFile then
		(
			local dataStream = openFile designDatFile
			
			while not (eof dataStream) do
			(
				local line  = toLower (readLine dataStream)
				
				if matchPattern line pattern:("ide platform:*") then
				(
					local stream = line as stringStream
					skipToString stream "ide platform:"
					
					append designMapFiles (toLower (getFilenameFile (readline stream)))
				)
			)
			
			close dataStream
		)
		else (
			messagebox ("Warning: "+designDatFile as string+" not found!, no scripted props will be included")
		)
	),
	
	fn findType refName =
	(
		local result
		
		for entry in propTypeArray do
		(
			if entry.name == refName then
			(
				result = entry.type
			)
		)
		
		result
	),
	
	fn getPropType refName =
	(
		local result
		
		for entry in propTypeArray do
		(
			if (toLower entry.name) == (toLower refName) then
			(
				result = entry.type
			)
		)
		
		result
	),
	
	fn isValidMapFile name =
	(
		local result = false
		
		for entry in mapFilesToProcess do
		(
			if (toLower entry.name) == (toLower name) then
			(
				result = true
			)
		)
		
		result
	),
	
	fn isValidInteriorFile name =
	(
		local result = false
		
		for entry in interiorFilesToProcess do
		(
			if (getFilenameFile (toLower entry.file)) == (toLower name) then
			(
				result = true
			)
		)
		
		result
	),
	
	fn readXML xmlFile type:"map" miloOffset:[0,0,0] miloRotation:(quat 0 0 0 0) =
	(
		progressEnd()
		progressStart ("Reading " + (getFilenameFile xmlFile))
		
		local xml = XmlDocument()
		xml.init()
		xml.load xmlFile
		
		local levelIndex = levelList.selectedItems.Item[0].Index + 1
		
		local objectsElement = RSL_Xml.getXMLNodeByName xml.document.DocumentElement "objects"
		local classArray = #()
		
		local imageName = substituteString (pathConfig.stripPathToLeaf (getFilenamePath xmlFile)) "\\" ""
		local currentLayer = LayerManager.getLayerFromName imageName
		
		local processProps
		
		if type ==  "map" then
		(
			processProps = isValidMapFile imageName
		)
		else
		(
			processProps = isValidInteriorFile imageName
		)
		
		if currentLayer == undefined then
		(
-- 			format "Xml:% Image Name:%\n" (getFilenameFile xmlFile) imageName 
			currentLayer = LayerManager.newLayer()
			currentLayer.setname imageName
		)
		
		for i = 0 to objectsElement.ChildNodes.Count - 1 do
		(
			local object = objectsElement.ChildNodes.Item[i]
			local class = (object.Attributes.ItemOf "class").value
			local attributesElement = RSL_Xml.getXMLNodeByName object "attributes"
			local attributesClass = (attributesElement.Attributes.ItemOf "class").value
			
			progressLabel.text = toUpper ("Progress: Reading " + class)
			
			local updateValue = (i as float / objectsElement.ChildNodes.Count) * 100.0
			progressUpdate updateValue
			progress1.value = updateValue
			
			case class of
			(
				"xref_object":
				(
					local refName = (object.Attributes.ItemOf "refname").value 
					local refFile = (object.Attributes.ItemOf "reffile").value
					
					local positionElement = RSL_Xml.getXMLNodeByName (RSL_Xml.getXMLNodeByName (RSL_Xml.getXMLNodeByName object "transform") "object") "position"
					local offset = [(positionElement.Attributes.ItemOf "x").value as float, \
										(positionElement.Attributes.ItemOf "y").value as float, \
										(positionElement.Attributes.ItemOf "z").value as float]
					
					local rotationElement = RSL_Xml.getXMLNodeByName (RSL_Xml.getXMLNodeByName (RSL_Xml.getXMLNodeByName object "transform") "object") "rotation"
					local rotationQuat = quat 0 0 0 0
					
					if rotationElement != undefined then
					(
						rotationQuat = (quat ((rotationElement.Attributes.ItemOf "x").value as float) \
											((rotationElement.Attributes.ItemOf "y").value as float) \
											((rotationElement.Attributes.ItemOf "z").value as float) \
											((rotationElement.Attributes.ItemOf "w").value as float))
					)
					
					local finalMatrix = rotationQuat as matrix3
					finalMatrix.row4 = offset
					
					case attributesClass of
					(
						"Gta MILOTri":
						(
							if type == "map" then
							(
								if (isValidInteriorFile (getFilenameFile refFile)) then
								(
-- 									format "MILO:%\nOffset:%\nRotation:%\n\n" refName offset rotationQuat
									
									local imageFile = (levels[2][levelIndex] + "interiors\\" + (getFilenameFile refFile) + ".rpf")
									
									local ibdList = RSL_bndOps.extract levels[1][levelIndex] #(imageFile) "ibd" mapType:"interiors"
									local bndList = RSL_bndOps.extract levels[1][levelIndex] ibdList "bnd" mapType:"interiors"
									local MILOxmlFile = ("c:\\temp_xml\\" + levels[1][levelIndex] + "\\interiors\\" + (getFilenameFile refFile) + "\\" + (getFilenameFile refFile) + ".xml")
									RSL_Xml.fixXml MILOxmlFile
									
									RSL_bndOps.parseBoundFiles bndList levels[1][levelIndex] offset:offset quat:rotationQuat interiorXml:MILOxmlFile layer:currentLayer wireColour:(color levelWireButton.backColor.r levelWireButton.backColor.g levelWireButton.backColor.b) randomColour:randomColourCheck.checked userName:userNameCheck.checked
									
									gc()
									
									readXML MILOxmlFile type:"interior" miloOffset:offset miloRotation:rotationQuat
								)
							)
						)
						"Gta Object":
						(
							if processProps then
							(
								local boundNode = RSL_Xml.getXMLNodeByName object "boundingbox3"	
								-- [HB] 09/08/2010
								-- The sceneXML plugins have changed and now support World and local position data for the xrefs. 
								-- For now I have just updated to use the local pos but we could instead use the world pos
								local localbb = RSL_Xml.getXMLNodeByName boundNode "local"
								
								local bMinElem
								local bMaxElem
								
								if localbb != undefined then
								(
									bMinElem = RSL_Xml.getXMLNodeByName localbb "min"
									bMaxElem = RSL_Xml.getXMLNodeByName localbb "max"
								)
								else
								(
									bMinElem = RSL_Xml.getXMLNodeByName boundNode "min"
									bMaxElem = RSL_Xml.getXMLNodeByName boundNode "max"
								)
								
								local bounds = #([(bMinElem.Attributes.ItemOf "x").value as float, (bMinElem.Attributes.ItemOf "y").value as float, (bMinElem.Attributes.ItemOf "z").value as float], \
														[(bMaxElem.Attributes.ItemOf "x").value as float, (bMaxElem.Attributes.ItemOf "y").value as float, (bMaxElem.Attributes.ItemOf "z").value as float])
														
														
								local okToContinue = false
								
								local propType = getPropType refName
								
								case of
								(
									(propType == "standard" and standardCheck.checked):okToContinue = true
									(propType == "dynamic" and dynamicCheck.checked):okToContinue = true
									(propType == "fragment" and fragmentCheck.checked):okToContinue = true
									(propType == "design" and designCheck.checked):okToContinue = true
								)
								
								local height = abs (bounds[2].z - bounds[1].z)
								
								if height < (decimalToFloat minimumHeightNumeric) and propType != "design" then
								(
									okToContinue = false
								)
								
-- 								format "Name:% - Type:% - Continue:%\n" refName propType okToContinue
								
								if okToContinue then
								(
									local filtered = (filterString refFile "\\/")
									local levelFromFile = filtered[filtered.count - 2]
									local parentDir = filtered[filtered.count - 1]
									
									local finalFile = project.art + "\\Maps\\" + levelFromFile + "\\" + parentDir + "\\" + (filenameFromPath refFile)
-- 									mergeProp refName refFile propType offset (rotationQuat as eulerAngles) layer:currentLayer
									mergeProp refName finalFile propType finalMatrix layer:currentLayer --refFile
								)
							)
						)
					)
					
				)
				"gta_milo":
				(
					local mainChildrenElement = RSL_Xml.getXMLNodeByName object "children"
					
					for i = 0 to mainChildrenElement.ChildNodes.Count - 1 do
					(
						local miloRoomNode = mainChildrenElement.ChildNodes.Item[i]
						local nodeClass = (miloRoomNode.Attributes.ItemOf "class").value
						
						if nodeClass == "gtamloroom" then
						(
							local miloRoomChildren = RSL_Xml.getXMLNodeByName miloRoomNode "children"
							
							if miloRoomChildren != undefined then
							(
								for s = 0 to miloRoomChildren.ChildNodes.Count - 1 do
								(
									local childNode = miloRoomChildren.ChildNodes.Item[s]
									local childClass = (childNode.Attributes.ItemOf "class").value
									
									local childAttributesElement = RSL_Xml.getXMLNodeByName childNode "attributes"
									local childAttributesClass = (childAttributesElement.Attributes.ItemOf "class").value
									
									if childClass == "xref_object" and childAttributesClass == "Gta Object" and processProps then
									(
										local refName = (childNode.Attributes.ItemOf "refname").value 
										local refFile = (childNode.Attributes.ItemOf "reffile").value
										
										local childPositionElement = RSL_Xml.getXMLNodeByName (RSL_Xml.getXMLNodeByName (RSL_Xml.getXMLNodeByName childNode "transform") "object") "position"
										local childOffset = [(childPositionElement.Attributes.ItemOf "x").value as float, \
																	(childPositionElement.Attributes.ItemOf "y").value as float, \
																	(childPositionElement.Attributes.ItemOf "z").value as float]
										
										local childRotationElement = RSL_Xml.getXMLNodeByName (RSL_Xml.getXMLNodeByName (RSL_Xml.getXMLNodeByName childNode "transform") "object") "rotation"
										local childRotationQuat = quat 0 0 0 0
										
										if childRotationElement != undefined then
										(
											childRotationQuat = (quat ((childRotationElement.Attributes.ItemOf "x").value as float) \
																				((childRotationElement.Attributes.ItemOf "y").value as float) \
																				((childRotationElement.Attributes.ItemOf "z").value as float) \
																				((childRotationElement.Attributes.ItemOf "w").value as float))
										)
										
										local finalMILOMatrix = miloRotation as matrix3 --transMatrix miloOffset
										finalMILOMatrix.row4 = miloOffset
										
										local finalChildMatrix = childRotationQuat as matrix3
										finalChildMatrix.row4 = childOffset
										
										local finalMatrix = finalChildMatrix * finalMILOMatrix
										
										
-- 										if (matchPattern refName pattern:"CB_RiotShield*") then
-- 										(
-- 											format "Prop:%\nMILO Position:%\nChild Position:%\nFinal Position:%\n\n" refName miloOffset childOffset (miloOffset + childOffset)
-- 										)
										
										local boundNode = RSL_Xml.getXMLNodeByName childNode "boundingbox3"
										local localbb = RSL_Xml.getXMLNodeByName boundNode "local"
										
										local bMinElem
										local bMaxElem
										
										if localbb != undefined then
										(								
											bMinElem = RSL_Xml.getXMLNodeByName localbb "min"
											bMaxElem = RSL_Xml.getXMLNodeByName localbb "max"
										)
										else
										(
											bMinElem = RSL_Xml.getXMLNodeByName boundNode "min"
											bMaxElem = RSL_Xml.getXMLNodeByName boundNode "max"
										)
										
										local bounds = #([(bMinElem.Attributes.ItemOf "x").value as float, (bMinElem.Attributes.ItemOf "y").value as float, (bMinElem.Attributes.ItemOf "z").value as float], \
																[(bMaxElem.Attributes.ItemOf "x").value as float, (bMaxElem.Attributes.ItemOf "y").value as float, (bMaxElem.Attributes.ItemOf "z").value as float])
										
										local okToContinue = false
										
										local propType = getPropType refName
										
										case of
										(
											(propType == "standard" and standardCheck.checked):okToContinue = true
											(propType == "dynamic" and dynamicCheck.checked):okToContinue = true
											(propType == "fragment" and fragmentCheck.checked):okToContinue = true
											(propType == "design" and designCheck.checked):okToContinue = true
										)
										
										local height = abs (bounds[2].z - bounds[1].z)
										
										if height < (decimalToFloat minimumHeightNumeric) and propType != "design" then
										(
											okToContinue = false
										)
										
										if okToContinue then
										(
											local childEuler = (childRotationQuat as eulerAngles)
											local finalEuler = (miloRotation as eulerAngles)
											finalEuler.x += childEuler.x
											finalEuler.y += childEuler.y
											finalEuler.z += childEuler.z
											
											local filtered = (filterString refFile "\\/")
											local levelFromFile = filtered[filtered.count - 2]
											local parentDir = filtered[filtered.count - 1]
											
											local finalFile = project.art + "\\Maps\\" + levelFromFile + "\\" + parentDir + "\\" + (filenameFromPath refFile)
-- 											format "Name:%\nType:%\nMILO Offset:% Child Offset:% Final Offset:%\n" refName propType miloOffset childOffset (miloOffset + childOffset)
											
-- 											mergeProp refName refFile propType (miloOffset + childOffset) finalEuler layer:currentLayer
											mergeProp refName finalFile propType finalMatrix layer:currentLayer --refFile
										)
									)
								)
							)
						)
					)
				)
			)
		)
		
		progressEnd()
	),
	
	fn gatherPropData xmlFile =
	(
		local xml = XmlDocument()
		xml.init()
		xml.load xmlFile
		
		local objectsElement = RSL_Xml.getXMLNodeByName xml.document.DocumentElement "objects"
		
		for i = 0 to objectsElement.ChildNodes.Count - 1 do
		(
			local object = objectsElement.ChildNodes.Item[i]
			
			local name = (object.Attributes.ItemOf "name").value
			local class = (object.Attributes.ItemOf "class").value
			local attributesElement = RSL_Xml.getXMLNodeByName object "attributes"
			local attributesClass = (attributesElement.Attributes.ItemOf "class").value
			
			if attributesClass == "Gta Object" then
			(
				local newProp = RSL_Prop name:name
				
				for a = 0 to attributesElement.ChildNodes.Count - 1 do
				(
					local attribute = attributesElement.ChildNodes.Item[a]
					
					local type = (attribute.Attributes.ItemOf "name").value
					local value = (attribute.Attributes.ItemOf "value").value
					
					case of
					(
						(type == "Dont Export" and value == "true"):newProp.dontExport = true
						(type == "Dont Add To IPL" and value == "true"):newProp.dontAdd = true
						(type == "Is Fragment" and value == "true"):newProp.isFragment = true
						(type == "Is Dynamic" and value == "true"):newProp.isDynamic = true
						((findItem designMapFiles (toLower (getFilenameFile xmlFile))) > 0):newProp.design = true
					)
				)
				
-- 				format "%" name
				
				if (getPropType name) == undefined then
				(
-- 					format " added to list.\n"
					append propTypeArray newProp
				)
				else
				(
-- 					format " not added.\n"
				)
			)
		)
		
		for i = 1 to propTypeArray.count do
		(
			case of
			(
				(propTypeArray[i].dontExport):propTypeArray[i].type = "dont export"
				(propTypeArray[i].dontAdd):propTypeArray[i].type = "dont add"
				(propTypeArray[i].design and not propTypeArray[i].dontExport and not propTypeArray[i].dontAdd):propTypeArray[i].type = "design"
				(propTypeArray[i].isFragment and not propTypeArray[i].design and not propTypeArray[i].dontExport and not propTypeArray[i].dontAdd):propTypeArray[i].type = "fragment"
				(propTypeArray[i].isDynamic and not propTypeArray[i].design and not propTypeArray[i].isFragment and not propTypeArray[i].dontExport and not propTypeArray[i].dontAdd):propTypeArray[i].type = "dynamic"
				(not propTypeArray[i].isDynamic and not propTypeArray[i].design and not propTypeArray[i].isFragment and not propTypeArray[i].dontExport and not propTypeArray[i].dontAdd):propTypeArray[i].type = "standard"
			)
		)
	),
	
	mapped fn fixPivots object =
	(
		local before = object.pivot
		
		resetPivot object
		
		local offset = object.pivot - before
		
		object.pos -= offset
		
		resetXform object
	),
	
	fn processLevel =
	(
		format "Extracting Data...\n"
		
		HiddenDOSCommand ("del /S /Q c:\\temp_ibn\\*.*") startpath:"c:\\"	
		HiddenDOSCommand ("del /S /Q c:\\temp_ibd\\*.*") startpath:"c:\\"	
		HiddenDOSCommand ("del /S /Q c:\\temp_bnd\\*.*") startpath:"c:\\"	
		HiddenDOSCommand ("del /S /Q c:\\temp_xml\\*.*") startpath:"c:\\"	
		
		propTypeArray = #()
		deletePropArray = #()
		
		fixedXMLArray = #()
		
		designPropArray = #()
		standardPropArray = #()
		dynamicPropArray = #()
		fragmentPropArray = #()
		
		local levelIndex = levelList.selectedItems.Item[0].Index + 1
		local imageArray = #()
		for entry in interiorFilesToProcess collect entry.parent
		
		if mapFilesToProcess.count > 0 then
		(
			local iArray = for entry in mapFilesToProcess collect (toLower entry.path)
			
			imageArray += iArray
		)
		
		if interiorFilesToProcess.count > 0 then
		(
			local interiorPath = levels[2][levelIndex] + "interiors\\*.rpf"
			local iArray = (getFiles interiorPath)
			
			RSL_bndOps.extract levels[1][levelIndex] iArray "xml" mapType:"interiors"
			
			for entry in interiorFilesToProcess do
			(
				appendIfUnique imageArray (toLower entry.parent)
			)
		)
		
		local xmlList = RSL_bndOps.extract levels[1][levelIndex] imageArray "xml"
		
		if mapFilesToProcess.count > 0 then
		(
			local iArray = for entry in mapFilesToProcess collect (toLower entry.path)
			
			local ibnList = RSL_bndOps.extract levels[1][levelIndex] iArray "ibn"
			local bndList = RSL_bndOps.extract levels[1][levelIndex] ibnList "bnd"
			
			RSL_bndOps.parseBoundFiles bndList levels[1][levelIndex] wireColour:(color levelWireButton.backColor.r levelWireButton.backColor.g levelWireButton.backColor.b) randomColour:randomColourCheck.checked userName:userNameCheck.checked
		)
		
		imageArray = levelData.propFiles
		local propXmlFiles = RSL_bndOps.extract levels[1][levelIndex] imageArray "xml" mapType:"props"
		imageArray = levelData.buildingFiles
		propXmlFiles += RSL_bndOps.extract levels[1][levelIndex] imageArray "xml" mapType:"buildings"
		
		if standardCheck.checked or dynamicCheck.checked or fragmentCheck.checked or designCheck.checked then
		(
			progressStart "Gathering Prop Data"
			
			for i = 1 to propXmlFiles.count do
			(
				local xmlFile = propXmlFiles[i]
				progressLabel.text = toUpper ("Progress: Reading " + (filenameFromPath xmlFile))
				
				RSL_Xml.fixXml xmlFile
				gatherPropData xmlFile
				
				local updateValue = (i as float / propXmlFiles.count) * 100.0
				progressUpdate updateValue
				progress1.value = updateValue
			)
			
			progressEnd()
		)
		
		if standardCheck.checked or dynamicCheck.checked or fragmentCheck.checked or designCheck.checked or interiorFilesToProcess.count > 0 then
		(
			for i = 1 to xmlList.count do
			(
				local xml = xmlList[i]
				
				RSL_Xml.fixXml xml
				
				readXML xml
				gc()
			)
		)
		
		progressLabel.text = toUpper ("Progress: Complete")
		progressEnd()
		
		try (delete deletePropArray) catch(print "Failed to delete deletePropArray")
		
		if selectionSets["Design Props"] != undefined then
		(
			for i = 1 to selectionSets["Design Props"].count do
			(
				append designPropArray selectionSets["Design Props"][i]
			)
		)
		
		selectionSets["Design Props"] = designPropArray
		
		if selectionSets["Standard Props"] != undefined then
		(
			for i = 1 to selectionSets["Standard Props"].count do
			(
				append standardPropArray selectionSets["Standard Props"][i]
			)
		)
		
		selectionSets["Standard Props"] = standardPropArray
		
		if selectionSets["Dynamic Props"] != undefined then
		(
			for i = 1 to selectionSets["Dynamic Props"].count do
			(
				append dynamicPropArray selectionSets["Dynamic Props"][i]
			)
		)
		
		selectionSets["Dynamic Props"] = dynamicPropArray
		
		if selectionSets["Fragment Props"] != undefined then
		(
			for i = 1 to selectionSets["Fragment Props"].count do
			(
				append fragmentPropArray selectionSets["Fragment Props"][i]
			)
		)
		
		selectionSets["Fragment Props"] = fragmentPropArray
	),
	
	fn populateProcessArrays nodes =
	(
		if nodes.count > 0 then
		(
			for i = 0 to nodes.count - 1 do
			(
				local treeNode = nodes.Item[i]
				
				if (treeNode.Checked) then
				(
					if treeNode.parent == undefined then
					(
						append mapFilesToProcess treeNode.tag.value
					)
					else
					(
						append interiorFilesToProcess treeNode.tag.value
					)
				)
				
				populateProcessArrays treeNode.nodes
			)
		)
	),
	
	
	--------------------
	----Event Handlers
	--------------------
	
	
	fn dispatchLevelListClick s e =
	(
		RSL_SimpleLevelOps.levelListClick s e
	),
	
	fn levelListClick s e =
	(
		if levelList.selectedItems.Count == 1 then
		(
			local index = levelList.selectedItems.Item[0].Index + 1
			
			populateMapFiles index
		)
	),
	
	fn dispatchLevelTypeCheck s e =
	(
		RSL_SimpleLevelOps.levelTypeCheck s e
	),
	
	fn levelTypeCheck s e =
	(
		gatherLevelNames()
		populateLevelList()
	),
	
	fn dispatchTreeAfterCheck s e =
	(
		RSL_SimpleLevelOps.treeAfterCheck s e
	),
	
	fn treeAfterCheck s e =
	(
		mapFilesToProcess = #()
		interiorFilesToProcess = #()
		
		populateProcessArrays mapFilesTree.Nodes
		
-- 		print mapFilesToProcess
-- 		print "-=-=-=-=-=-=-=-=-"
-- 		print interiorFilesToProcess
	),
	
	fn dispatchDATCheckClick s e =
	(
		RSL_SimpleLevelOps.DATCheckClick s e
	),
	
	fn DATCheckClick s e =
	(
		if levelList.selectedItems.Count == 1 then
		(
			local index = levelList.selectedItems.Item[0].Index + 1
			
			populateMapFiles index
		)
	),
	
	fn dispatchWireButtonClick s e =
	(
		RSL_SimpleLevelOps.wireButtonClick s e
	),
	
	fn wireButtonClick s e =
	(
		WireDialog.Color = s.backColor
		
		if (WireDialog.ShowDialog()) == (dotNetClass "DialogResult").ok then
		(
			s.backColor = WireDialog.Color
		)
	),
	
	fn dispatchCreateClick s e =
	(
		RSL_SimpleLevelOps.createClick s e
	),
	
	fn createClick s e =
	(
		if levelList.selectedItems.Count == 1 and mapFilesToProcess.count > 0 or interiorFilesToProcess.count > 0 then
		(
			local commandPanelOpen = cui.commandPanelOpen
			
			processLevel()
			
-- 			fixPivots objects
			convertToMesh objects
			
			local layerDeleteArray = #()
			
			for i = 1 to LayerManager.count do
			(
				local currentLayer = LayerManager.getLayer i
				
				if currentLayer != undefined then
				(
					currentLayer.nodes &nodeArray
					
					if nodeArray.count == 0 then
					(
						append layerDeleteArray currentLayer.name
					)
				)
			)
			
			if layerDeleteArray.count > 0 then
			(
				for entry in layerDeleteArray do
				(
					LayerManager.deleteLayerByName entry
				)
			)
			
			if commandPanelOpen then
			(
				cui.commandPanelOpen = false
				cui.commandPanelOpen = true
			)
		)
	),
	
	fn dispatchOnFormClosing s e =
	(
		RSL_SimpleLevelOps.onFormClosing s e
	),
	
	fn onFormClosing s e =
	(
		local variableArray = #(dataPair name:"RSL_SimpleLevelOps.levelWireButton.BackColor" value:[levelWireButton.BackColor.r, levelWireButton.BackColor.g, levelWireButton.BackColor.b], \
										dataPair name:"RSL_SimpleLevelOps.designWireButton.BackColor" value:[designWireButton.BackColor.r, designWireButton.BackColor.g, designWireButton.BackColor.b], \
										dataPair name:"RSL_SimpleLevelOps.standardWireButton.BackColor" value:[standardWireButton.BackColor.r, standardWireButton.BackColor.g, standardWireButton.BackColor.b], \
										dataPair name:"RSL_SimpleLevelOps.dynamicWireButton.BackColor" value:[dynamicWireButton.BackColor.r, dynamicWireButton.BackColor.g, dynamicWireButton.BackColor.b], \
										dataPair name:"RSL_SimpleLevelOps.fragmentWireButton.BackColor" value:[fragmentWireButton.BackColor.r, fragmentWireButton.BackColor.g, fragmentWireButton.BackColor.b])
		
		RSL_INIOps.writeLocalConfigINIDotNetForm simpleLevelForm localConfigINI variableArray:variableArray
		
		gc()
	),
	
	fn createForm =
	(
		clearListener()
		
		simpleLevelForm = RS_dotNetUI.maxForm "simpleLevelForm" text:"R* Simple Level Creator V2.1" size:[220,746] min:[220,746] borderStyle:RS_dotNetPreset.FB_SizableToolWindow
		simpleLevelForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		dotnet.addEventHandler simpleLevelForm "FormClosing" dispatchOnFormClosing
		
		levelListLabel = RS_dotNetUI.Label "levelListLabel" text:(toUpper "  Levels:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill 
		
		levelList = RS_dotNetUI.listView "levelList" dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler levelList "click" dispatchLevelListClick
		
		singleCheck = RS_dotNetUI.checkBox "singleCheck" text:(toUpper "Single") \
								textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleLeft \
								dockStyle:RS_dotNetPreset.DS_Fill
		singleCheck.checked = true
		dotnet.addEventHandler singleCheck "click" dispatchLevelTypeCheck
		
		versusCheck = RS_dotNetUI.checkBox "versusCheck" text:(toUpper "versus") \
								textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleLeft \
								dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler versusCheck "click" dispatchLevelTypeCheck
		
		coopCheck = RS_dotNetUI.checkBox "coopCheck" text:(toUpper "coop") \
								textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleLeft \
								dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler coopCheck "click" dispatchLevelTypeCheck
		
		deadCheck = RS_dotNetUI.checkBox "deadCheck" text:(toUpper "D.M.W") \
								textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleLeft \
								dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler deadCheck "click" dispatchLevelTypeCheck
		
		testCheck = RS_dotNetUI.checkBox "testCheck" text:(toUpper "test") \
								textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleLeft \
								dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler testCheck "click" dispatchLevelTypeCheck
		
		mapFilesLabel = RS_dotNetUI.Label "mapFilesLabel" text:(toUpper "  Map Files:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill 
		
-- 		mapFilesList = RS_dotNetUI.listView "mapFilesList" dockStyle:RS_dotNetPreset.DS_Fill
-- 		mapFilesList.multiSelect = true
		
		mapFilesTree = RS_dotNetUI.treeView "mapFilesTree" dockStyle:RS_dotNetPreset.DS_Fill
		mapFilesTree.CheckBoxes = true
		dotnet.addEventHandler mapFilesTree "AfterCheck" dispatchTreeAfterCheck
-- 		showProperties mapFilesTree
		datCheck = RS_dotNetUI.checkBox "datCheck" text:(toUpper "Dat Entries Only") \
								textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleLeft \
								dockStyle:RS_dotNetPreset.DS_Fill
		datCheck.checked = true
		dotnet.addEventHandler datCheck "click" dispatchDATCheckClick
		
		levelWireLabel = RS_dotNetUI.Label "levelWireLabel" text:(toUpper "  Level Wire Colour:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill 
		
		WireDialog = dotNetObject "ColorDialog"
		
		levelWireButton = RS_dotNetUI.Button "levelWireButton" text:(toUpper "") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		levelWireButton.backColor = RS_dotNetClass.colourClass.fromARGB 20 50 80
		dotnet.addEventHandler levelWireButton "click" dispatchWireButtonClick
		
		randomColourCheck = RS_dotNetUI.checkBox "randomColourCheck" text:(toUpper "Random Colours") \
								textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleLeft \
								dockStyle:RS_dotNetPreset.DS_Fill
		
		userNameCheck = RS_dotNetUI.checkBox "userNameCheck" text:(toUpper "User Name") \
								textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleLeft \
								dockStyle:RS_dotNetPreset.DS_Fill
		
		propsLabel = RS_dotNetUI.Label "propsLabel" text:(toUpper "  Props:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill 
		
		designCheck = RS_dotNetUI.checkBox "designCheck" text:(toUpper "Design") \
								textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleLeft \
								dockStyle:RS_dotNetPreset.DS_Fill
		designCheck.Checked = true
		
		designWireButton = RS_dotNetUI.Button "designWireButton" text:(toUpper "") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		designWireButton.backColor = RS_dotNetClass.colourClass.fromARGB 255 0 0
		dotnet.addEventHandler designWireButton "click" dispatchWireButtonClick
		
		standardCheck = RS_dotNetUI.checkBox "standardCheck" text:(toUpper "Standard") \
								textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleLeft \
								dockStyle:RS_dotNetPreset.DS_Fill
		
		standardWireButton = RS_dotNetUI.Button "standardWireButton" text:(toUpper "") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		standardWireButton.backColor = RS_dotNetClass.colourClass.fromARGB 40 100 160
		dotnet.addEventHandler standardWireButton "click" dispatchWireButtonClick
		
		dynamicCheck = RS_dotNetUI.checkBox "dynamicCheck" text:(toUpper "dynamic") \
								textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleLeft \
								dockStyle:RS_dotNetPreset.DS_Fill
		
		dynamicWireButton = RS_dotNetUI.Button "dynamicWireButton" text:(toUpper "") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		dynamicWireButton.backColor = RS_dotNetClass.colourClass.fromARGB 0 255 0
		dotnet.addEventHandler dynamicWireButton "click" dispatchWireButtonClick
		
		fragmentCheck = RS_dotNetUI.checkBox "fragmentCheck" text:(toUpper "fragment") \
								textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleLeft \
								dockStyle:RS_dotNetPreset.DS_Fill
		
		fragmentWireButton = RS_dotNetUI.Button "fragmentWireButton" text:(toUpper "") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		fragmentWireButton.backColor = RS_dotNetClass.colourClass.fromARGB 255 127.5 0
		dotnet.addEventHandler fragmentWireButton "click" dispatchWireButtonClick
		
		dontAddDontExportCheck = RS_dotNetUI.checkBox "dontAddCheck" text:(toUpper "Include Don't Add/Don't Export Props") \
								textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleLeft \
								dockStyle:RS_dotNetPreset.DS_Fill
		dontAddDontExportCheck.Checked = false
		
		minimumHeightLabel = RS_dotNetUI.Label "minimumHeightLabel" text:(toUpper "  minimum Height:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill 
		
		minimumHeightNumeric = RS_dotNetUI.Numeric "minimumHeightNumeric" value:0.0 range:#(100.0, 0.0, 0.01, 2) dockStyle:RS_dotNetPreset.DS_Fill
		minimumHeightNumeric.padding = (RS_dotNetObject.paddingObject 0)
		minimumHeightNumeric.margin = (RS_dotNetObject.paddingObject 0)
		
		createButton = RS_dotNetUI.Button "createButton" text:(toUpper "Create From Selected Files") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler createButton "click" dispatchCreateClick
		
		progressLabel = RS_dotNetUI.Label "progressLabel" text:(toUpper "  Progress:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill 
		
		progress1 = dotNetObject "progressBar"
		progress1.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		progress1.Style = (dotNetClass "System.Windows.Forms.ProgressBarStyle").Continuous
		progress1.BackColor = RS_dotNetClass.colourClass.DimGray
		progress1.ForeColor = RS_dotNetClass.colourClass.fromARGB 255 127.5 0
		
		mainTable = RS_dotNetUI.tableLayout "mainTable" text:"mainTable" collumns:#((dataPair type:"Percent" value:50), (dataPair type:"Percent" value:50)) \
															dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
		mainTable.BackColor = RS_dotNetPreset.controlColour_Medium
		
		mainTable.RowCount = 17
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "percent" 50)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "percent" 30)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 28)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		
		mainTable.Controls.Add levelListLabel 0 0
		mainTable.Controls.Add levelList 0 1
		mainTable.Controls.Add singleCheck 0 2
		mainTable.Controls.Add versusCheck 1 2
		mainTable.Controls.Add coopCheck 0 3
		mainTable.Controls.Add deadCheck 1 3
		mainTable.Controls.Add testCheck 0 4
		mainTable.Controls.Add mapFilesLabel 0 5
		mainTable.Controls.Add mapFilesTree 0 6 --mapFilesList
		mainTable.Controls.Add datCheck 0 7
		mainTable.Controls.Add levelWireLabel 0 8
		mainTable.Controls.Add levelWireButton 1 8
		mainTable.Controls.Add randomColourCheck 0 9
		mainTable.Controls.Add userNameCheck 0 10
		mainTable.Controls.Add propsLabel 0 11
		mainTable.Controls.Add designCheck 0 12
		mainTable.Controls.Add designWireButton 1 12
		mainTable.Controls.Add standardCheck 0 13
		mainTable.Controls.Add standardWireButton 1 13
		mainTable.Controls.Add dynamicCheck 0 14
		mainTable.Controls.Add dynamicWireButton 1 14
		mainTable.Controls.Add fragmentCheck 0 15
		mainTable.Controls.Add fragmentWireButton 1 15
		mainTable.Controls.Add dontAddDontExportCheck 0 16
		mainTable.Controls.Add minimumHeightLabel 0 17
		mainTable.Controls.Add minimumHeightNumeric 1 17
		mainTable.Controls.Add createButton 0 18
		mainTable.Controls.Add progressLabel 0 19
		mainTable.Controls.Add progress1 0 20
		
		mainTable.SetColumnSpan levelList 2
		mainTable.SetColumnSpan mapFilesTree 2 --mapFilesList
		mainTable.SetColumnSpan datCheck 2
		mainTable.SetColumnSpan randomColourCheck 2
		mainTable.SetColumnSpan dontAddDontExportCheck 2
		mainTable.SetColumnSpan createButton 2
		mainTable.SetColumnSpan progressLabel 2
		mainTable.SetColumnSpan progress1 2
		
		simpleLevelForm.Controls.Add mainTable
		
		local variableArray = #("RSL_SimpleLevelOps.levelWireButton.BackColor", "RSL_SimpleLevelOps.designWireButton.BackColor", \
										"RSL_SimpleLevelOps.standardWireButton.BackColor", "RSL_SimpleLevelOps.dynamicWireButton.BackColor", \
										"RSL_SimpleLevelOps.fragmentWireButton.BackColor")
		
		RSL_INIOps.readLocalConfigINIDotNetForm simpleLevelForm localConfigINI variableArray:variableArray
		
		getDesignMapFiles()
		gatherLevelNames()
		populateLevelList()
		
		simpleLevelForm.showModeless()
		
		simpleLevelForm
	)
)

if RSL_SimpleLevelOps != undefined then
(
	RSL_SimpleLevelOps.simpleLevelForm.close()
)

RSL_SimpleLevelOps = RSL_SimpleLevelCreator()
RSL_SimpleLevelOps.createForm()

