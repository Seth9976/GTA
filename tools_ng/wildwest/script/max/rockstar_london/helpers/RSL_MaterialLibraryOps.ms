
global RSL_MaterialLibrary

filein "pipeline/util/p4.ms"
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_dotNetClasses.ms")
filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\utils\\RSL_dotNetUIOps.ms")
filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\utils\\RSL_INIOperations.ms")
fileIn (RsConfigGetWildWestDir() + "script/max/Rockstar_London/helpers/RSL_MaterialLibraryStructs.ms")
fileIn (RsConfigGetWildWestDir() + "script/max/Rockstar_London/helpers/RSL_MaterialLibraryAddSceneOps.ms")

struct RSL_MaterialLibraryOps
(
	p4 = RsPerforce(),
	addSceneOps = RSL_MaterialLibraryAddSceneOps(),
	
	workPath = systemTools.getEnvVariable "RSG_ROOTDIR",
	wildWestDir = (rsConfigGetWildWestDir()),
	localConfigINI = (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\helpers\\RSL_MaterialLibraryOps.ini"),
	materialLibraryIcons = getFiles (wildWestDir + "/script/max/rockstar_london/images/matLib*.png"),
	missingImage = (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\images\\texturebrowsemissingimage.png"),
	
	openLibraryFiles = #(),
	selectedMaterials = #(),
	thumbnailArray = #(),
	cutCopyArray = #(),
	
	clickLocation,
	dragSize = (dotNetClass "SystemInformation").DragSize,
	updateList = false,
	cut = false,
	postCut = false,
	cutList,
	
	scalePC,
	scale360,
	scalePS3,
	
	materialListRickClick,
	cutSelected,copySelected,pasteSelected,deleteSelected,
	addToLibrary,addFromScene,addFromMatEd,
	
	libraryOpsForm,
	libraryStatsLabel,
	fileMenu,newMenuItem,loadMenuItem,saveMenuItem,saveAsMenuItem,synchOnLoad,PerforceMenuItem,
	closeCurrentMenuItem,closeOtherMenuItem,
	putToBrowserMenuItem,refreshLibraryMenuItem,updateSceneMenuItem,convertSimilarMenuItem,createSceneItem,
	displayMenu,displayList,displayThumbs,
	
	viewTable,
	listLabel,
	mainTabControl,
	previewPicture,
	propertiesTreeView,
	updateStatusButton,
	loadLibraryButton,
	closeCurrentLibrary,
	closeOtherLibraries,
	updateFromLibraryButton,
	updateFromLibraryButton,
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- setPlatformScales()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn setPlatformScales =
	(
		for target in project.targets do 
		(
			local stream = target.rboptions as stringStream
			skipToString stream "texScale!"
			
			case of
			(
				(target.platform == "win32"):scalePC = readValue ((readDelimitedString stream "#") as stringStream)
				(target.platform == "xbox360"):scale360 = readValue ((readDelimitedString stream "#") as stringStream)
				(target.platform == "ps3"):scalePS3 = readValue ((readDelimitedString stream "#") as stringStream)
			)
		)
	),
	
	
	
	fn collectShaderAttributes rageShader =
	(
		local result = RSL_RageShader name:rageShader.name
		
		if (classOf rageShader) == Rage_Shader then
		(
			result.node = rageShader
			result.shader = RstGetShaderName rageShader
			result.alpha = RstGetIsAlphaShader rageShader
			
			local count = RstGetVariableCount rageShader
			local totalTextureCount = getNumSubTexmaps rageShader
			local textureCount = 0
			
			if result.alpha then
			(
				totalTextureCount /= 2
			)
			
			for i = 1 to count do
			(
				local name = (RstGetVariableName rageShader i)
				local variableType = (RstGetVariableType rageShader i)
				local variable = (RstGetVariable rageShader i)
				
				local attribute = RSL_ShaderAttribute name variableType variable
				
				append result.properties attribute
				
				if variableType == "texmap" then
				(
					textureCount += 1
					
					local texMap = getSubTexmap rageShader textureCount
					
					if texMap != undefined and (doesFileExist texMap.filename) then
					(
						attribute.size = [texMap.bitmap.width, texMap.bitmap.height]
					)
					
					if result.alpha then
					(
						totalTextureCount += 1
						
						local alphaTexture
						local subTexture = (getSubTexmap rageShader totalTextureCount)
						
						if subTexture != undefined then
						(
							alphaTexture = subTexture.filename
							
							attribute.alpha = alphaTexture
						)
					)
				)
			)
		)
		else
		(
			format "Non Rage Shader:\n%\n" rageShader
		)
		
		result
	),
	
	fn findInLibrary name library =
	(
		local result
		
		for material in library do
		(
			if (material.name as string) == name then
			(
				result = material
			)
		)
		
		result
	),
	
	fn updateFromLibrary library =
	(
		local result = #()
		
		for material in sceneMaterials do 
		(
			case (classOf material) of
			(
				Rage_Shader:
				(
					local libraryMaterial = library[material.name] --findInLibrary material.name library
					
					if libraryMaterial != undefined then
					(
						local nodeArray = refs.dependentNodes material
						
						for object in nodeArray do 
						(
							if object.material == material then
							(
								object.material = libraryMaterial
								
								append result libraryMaterial.name
							)
						)
					)
					else
					(
						format "Material % is not in the library\n" material.name
					)
				)
				Multimaterial:
				(
					for i = 1 to material.materialList.count do 
					(
						local subMaterial = material.materialList[i]
						
						if subMaterial != undefined and (classOf subMaterial) == Rage_Shader then
						(
							local libraryMaterial = library[subMaterial.name] --findInLibrary subMaterial.name library
							
							if libraryMaterial != undefined then
							(
								material.materialList[i] = libraryMaterial
								
								append result libraryMaterial.name
							)
							else
							(
								format "Sub-material % is not in the library\n" subMaterial.name
							)
						)
					)
				)
			)
		)
		
		result
	),
	
	fn replaceMaterialByName newMaterial name =
	(
		local result = #()
		
		for material in sceneMaterials do 
		(
			case (classOf material) of
			(
				Rage_Shader:
				(
					if material.name == name then
					(
						local nodeArray = refs.dependentNodes material
						
						for object in nodeArray do 
						(
							if object.material == material then
							(
								object.material = newMaterial
								
								append result material.name
							)
						)
					)
					else
					(
-- 						format "Material % is not in the library\n" material.name
					)
				)
				Multimaterial:
				(
					for i = 1 to material.materialList.count do 
					(
						local subMaterial = material.materialList[i]
						
						if subMaterial != undefined (classOf subMaterial) == Rage_Shader then
						(
							if subMaterial.name == name then
							(
								material.materialList[i] = newMaterial
								
								append result subMaterial.name
							)
							else
							(
-- 								format "Sub-material % is not in the library\n" subMaterial.name
							)
						)
					)
				)
			)
		)
		
		result
	),
	
	fn compareInLibrary library material =
	(
		local result
		
		if (classOf material) == Rage_Shader then
		(
			local scnAttributes = collectShaderAttributes material
			
			for libMat in library do 
			(
				if (libMat.compare scnAttributes) then
				(
					result = libMat.node
					exit
				)
			)
		)
		
		result
	),
	
	fn convertSimilar library =
	(
		local result = #()
		
		for material in sceneMaterials do 
		(
			case (classOf material) of
			(
				Rage_Shader:
				(
					local libraryMaterial = compareInLibrary library material --findInLibrary material.name library
					
					if libraryMaterial != undefined then
					(
						local nodeArray = refs.dependentNodes material
						
						for object in nodeArray do 
						(
							if object.material == material then
							(
								object.material = libraryMaterial
								
								append result libraryMaterial.name
							)
						)
					)
					else
					(
						format "Material % does not match any material in the library\n" material.name
					)
				)
				Multimaterial:
				(
					for i = 1 to material.materialList.count do 
					(
						local subMaterial = material.materialList[i]
						
						if subMaterial != undefined and (classOf subMaterial) == Rage_Shader then
						(
							local libraryMaterial = compareInLibrary library subMaterial --findInLibrary subMaterial.name library
							
							if libraryMaterial != undefined then
							(
								material.materialList[i] = libraryMaterial
								
								append result libraryMaterial.name
							)
							else
							(
								format "Sub-material % does not match any material in the library\n" subMaterial.name
							)
						)
					)
				)
			)
		)
		
		result
	),
	
	fn findInScene name =
	(
		local result
		local rageShaders = getClassInstances Rage_Shader
		
		for material in rageShaders do 
		(
			if (stricmp material.name name) == 0 then
			(
				result = material
			)
		)
		
		result
	),
	
	fn getMaterialStatus material =
	(
		local result = 0
		local sceneMaterial = findInScene material.name
		
		if sceneMaterial != undefined then
		(
			local scnMat = collectShaderAttributes sceneMaterial
			
			if (material.compare scnMat) then
			(
				result = 2
			)
			else
			(
				result = 1
			)
		)
		
		result
	),
	
	mapped fn populateMaterialList material listView =
	(
		local libraryMaterial = dotNetObject "System.Windows.Forms.ListViewItem" material.name
		libraryMaterial.tag = dotNetMXSValue material
		libraryMaterial.ImageIndex = material.state --getMaterialStatus material
		
		listView.Items.Add libraryMaterial
	),
	
	fn indexOfThumbnail file =
	(
		local result = -1
		
		for entry in thumbnailArray while result == -1 do 
		(
			if (stricmp entry.file file) == 0 then
			(
				result = entry.index
			)
		)
		
		result
	),
	
	fn getAspectImage filename width height backColour =
	(
		if not (doesFileExist filename) then
		(
			filename = missingImage
		)
		
		local originalImage = RS_dotNetObject.imageObject filename
		
		local pos = [0, 0]
		local size = [width, height]
		
		if originalImage.width > originalImage.height then
		(
			local ratio = width / (originalImage.width as float)
			
			size.y = ceil (originalImage.height * ratio)
			pos.y = ceil ((height - size.y) * 0.5)
		)
		else
		(
			local ratio = height / (originalImage.height as float)
			
			size.x = ceil (originalImage.width * ratio)
			pos.x = ceil ((width - size.x) * 0.5)
		)
		
		local bitmapImage = dotNetObject RS_dotNetClass.bitmapClass width height
		local graphics = (dotNetClass "System.Drawing.Graphics").FromImage bitmapImage
		
		local brush = dotNetObject RS_dotNetClass.solidBushClass backColour
		local imageRect = dotNetObject RS_dotNetClass.rectangleClass pos.x pos.y size.x size.y
		
		graphics.FillRectangle brush (dotNetObject RS_dotNetClass.rectangleClass 0 0 width height)
		graphics.drawImage originalImage imageRect
		
		originalImage.dispose()
		originalImage = undefined
		
		bitmapImage
	),
	
	fn newListViewItem material listView =
	(
		local listViewItem = dotNetObject "System.Windows.Forms.ListViewItem" material.name
		listViewItem.tag = dotNetMXSValue material
		
		local index
		
		if displayList.checked then
		(
			index = material.state --getMaterialStatus material
		)
		else
		(
			local diffuseTexture = material.getDiffuse()--(getSubTexmap material 1)
			local thumbnail
			
			if diffuseTexture != undefined and (doesFileExist diffuseTexture) then
			(
				thumbnail = diffuseTexture
			)
			else
			(
				thumbnail = RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\images\\TextureBrowseMissingImage.png"
			)
			
			index = indexOfThumbnail thumbnail
			
			if index < 0 then
			(
				listView.LargeImageList.images.Add (getAspectImage thumbnail 256 256 listView.backColor)
				
				append thumbnailArray (dataPair file:thumbnail index:(listView.LargeImageList.images.count - 1))
				
				index = listView.LargeImageList.images.count - 1
			)
		)
		
		listViewItem.ImageIndex = index
		
		listViewItem
	),
	
	fn findLibraryInTabs filename =
	(
		local result
		
		for i = 0 to mainTabControl.tabPages.count - 1 do 
		(
			if mainTabControl.tabPages.Item[i].tag != undefined then
			(
				local materialList = mainTabControl.tabPages.Item[i].tag.value
				local libraryData = materialList.tag.value
				
				if (toLower libraryData.filename) == (toLower filename) then
				(
					result = mainTabControl.tabPages.Item[i]
				)
			)
		)
		
		result
	),
	
	mapped fn addMaterials material list =
	(
		local currentLibrary = list.tag.value.library
		
		local shaderStruct = collectShaderAttributes material
		shaderStruct.getMemory()
		shaderStruct.state = getMaterialStatus shaderStruct
		
		append currentLibrary shaderStruct
	),
	
	fn findMaterial array name =
	(
		local result = 0
		
		for i = 1 to array.count do 
		(
			if (stricmp array[i].name name) == 0 then
			(
				result = i
			)
		)
		
		result
	),
	
	mapped fn pasteMaterials material matLib list =
	(
		local index = findMaterial matLib material.name
		
		if index == 0 then
		(
			append matlib material
			
			list.virtualListSize += 1
		)
		else
		(
			matLib[index] = material
		)
	),
	
	mapped fn deleteMaterialsFromLibrary name matLib =
	(
		local index = findMaterial matLib name
		
		deleteItem matLib index
	),
	
	mapped fn createShaderLibrary material &library =
	(
		local shaderStruct = collectShaderAttributes material
		shaderStruct.getMemory()
		shaderStruct.state = getMaterialStatus shaderStruct
		
		append library shaderStruct
	),
	
	fn makeScene library =
	(
		resetMaxFile #noPrompt
		
		local row = int (sqrt library.count)
		local count = 1
		local space = 3
		
		local x = -((row * space) / 2)
		local y = -((row * space) / 2)
		
		local dim = (row * space) * 1.5
		
		local floorPlane = plane width:dim length:dim name:"FloorPlane" wirecolor:blue
		
		convertToPoly floorPlane
		
		for i = 1 to library.count do
		(
			if i > 1 then
			(
				x += space
			)
			
			if count > row then
			(
				x = -((row * space) / 2)
				y += space
				count = 1
			)
			
-- 			local materialBall = Sphere radius:0.5 pos:[x, y, 0.5] mapcoords:true name:library[i].name wirecolor:red
			
			local materialBall = box width:1.0 length:1.0 height:1.0 pos:[x, y, 0] mapcoords:true name:library[i].name wirecolor:red
			
			materialBall.material = library[i].node
			
			convertToPoly materialBall
			
			count += 1
		)
	),
	
	
	
	
	
	
	
	
	
	
	
	fn dispatchMaterialListClick s e =
	(
		RSL_MaterialLibrary.materialListClick s e
	),
	
	fn materialListClick s e =
	(
		if s.selectedIndices.count == 1 then
		(
			local index = s.selectedIndices.item[0]
			local material = s.tag.value.library[index + 1]
			
			propertiesTreeView.nodes.clear()
			
			local materialNode = propertiesTreeView.nodes.add material.name
			
			material.toTreeView propertiesTreeView --materialNode
			
			previewPicture.image = getAspectImage (material.itemOfName "Diffuse Texture").value previewPicture.width previewPicture.height previewPicture.backColor
		)
		else
		(
			if previewPicture.image != undefined then
			(
				previewPicture.image.dispose()
				previewPicture.image = undefined
			)
			
			propertiesTreeView.nodes.clear()
		)
	),
	
	fn dispatchMaterialListDoubleClick s e =
	(
		RSL_MaterialLibrary.materialListDoubleClick s e
	),
	
	fn materialListDoubleClick s e =
	(
		local index = s.selectedIndices.item[0]
		local selectedMaterial = s.tag.value.library[index + 1]
		
		meditMaterials[activeMeditSlot] = selectedMaterial.node
	),
	
	fn dispatchCreateVirtualItem s e =
	(
		RSL_MaterialLibrary.createVirtualItem s e
	),
	
	fn createVirtualItem s e =
	(
		local data = s.tag.value
		if data.listViewCache.count != 0 and e.ItemIndex >= data.first and e.itemIndex < (data.first + data.listViewCache.count) and not updateList then
		(
			local index = e.ItemIndex - data.first + 1
			
			e.Item = data.listViewCache[index]
		)
		else
		(
			local material = data.library[(e.itemIndex + 1)]
			
			e.item = newListViewItem material s
		)
	),
	
	fn dispatchCacheVirtualItems s e =
	(
		RSL_MaterialLibrary.cacheVirtualItems s e
	),
	
	fn cacheVirtualItems s e =
	(
		local data = s.tag.value
		if data.listViewCache.count != 0 and e.startIndex >= data.first and e.endIndex <= (data.first + data.listViewCache.count) and not updateList then
		(
			-- do nothing, the cache is still valid!
		)
		else
		(
			thumbnailArray = #()
			s.LargeImageList.images.clear()
			gc()
			
			data.first = e.startIndex
			data.listViewCache = #()
			data.listViewCache.count = e.EndIndex - e.StartIndex + 1
			
			for i = 1 to data.listViewCache.count do 
			(
				local index = (i + data.first)
				local material = data.library[index]
				
				data.listViewCache[i] = newListViewItem material s
			)
			
			updateList = false
		)
	),
	
	fn dispatchMaterialListPreLabelEdit s e =
	(
		RSL_MaterialLibrary.materialListPreLabelEdit s e
	),
	
	fn materialListPreLabelEdit s e =
	(
		
	),
	
	fn dispatchMaterialListPostLabelEdit s e =
	(
		RSL_MaterialLibrary.materialListPostLabelEdit s e
	),
	
	fn materialListPostLabelEdit s e =
	(
		if e.label != undefined and e.label != "" then
		(
			local currentList = mainTabControl.SelectedTab.tag.value
			local currentItem = currentList.items.item[e.item]
			
			local currentLibrary = currentList.tag.value.library
			local currentMaterial = currentItem.tag.value
			local oldName = currentMaterial.name
			
			local index = findMaterial currentLibrary e.label
			
			if index == 0 then
			(
				currentMaterial.name = e.label
				currentMaterial.node.name = e.label
				
				replaceMaterialByName currentMaterial oldName
			)
			else
			(
				e.CancelEdit = true
				
				messageBox "A material with that name already exists." title:"Error..."
			)
		)
		else
		(
			e.CancelEdit = true
		)
	),
	
	fn createTabs libraryArray new:false =
	(
		if not (p4.connected()) then
		(
			messageBox "You are not currently connected to perforce.\nNo files will be synched or added" title:"Warning..."
		)
		
		if synchOnLoad.checked and not new then
		(
			p4.connect (project.intermediate)
		)
		
		local tabCount = mainTabControl.tabPages.count
		
		for i = 1 to libraryArray.count do
		(
			if synchOnLoad.checked and not new then
			(
				if (p4.connected()) then
				(
					local depotFiles = p4.local2depot #(libraryArray[i].filename)
					p4.sync depotFiles
				)
			)
			
			local library = #()
			createShaderLibrary (for m in libraryArray[i].library collect m) &library
			
			tabCount += 1
			
			local materialList = RS_dotNetUI.listView (getFilenameFile libraryArray[i].filename) dockStyle:RS_dotNetPreset.DS_Fill
			materialList.view = (dotNetClass "System.Windows.Forms.View").List --List --Details
			materialList.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
			materialList.Multiselect = true --false
			materialList.HideSelection = false
			materialList.scrollable = true
			materialList.virtualMode = true
			materialList.LabelEdit = true
			materialList.ContextMenuStrip = materialListRickClick
			materialList.smallImageList = RS_dotNetObject.imageListObject materialLibraryIcons imageSize:[24,24]
			materialList.tag = dotNetMXSValue (RSL_MaterialLibraryData library:library filename:libraryArray[i].filename)
			materialList.virtualListSize = libraryArray[i].library.count
			
			local cDepth = dotNetClass "ColorDepth"
			local imageList = dotNetObject "System.Windows.Forms.ImageList"
			local largeImageSize = dotNetObject "System.Drawing.Size" 256 256
			
			imageList.imagesize = largeImageSize
			imageList.ColorDepth = cDepth.Depth32Bit
			
			materialList.LargeImageList = imageList
			
			dotNet.addEventHandler materialList "RetrieveVirtualItem" dispatchCreateVirtualItem
			dotNet.addEventHandler materialList "CacheVirtualItems" dispatchCacheVirtualItems
			dotnet.addEventHandler materialList "SelectedIndexChanged" dispatchMaterialListClick --SelectedIndexChanged
			dotnet.addEventHandler materialList "DoubleClick" dispatchMaterialListDoubleClick
			dotnet.addEventHandler materialList "BeforeLabelEdit" dispatchMaterialListPreLabelEdit
			dotnet.addEventHandler materialList "AfterLabelEdit" dispatchMaterialListPostLabelEdit
			
			local tabPage = RS_dotNetUI.tabPage ("tabPage" + tabCount as string) text:(getFilenameFile libraryArray[i].filename) control:materialList
			tabPage.tag = dotNetMXSValue materialList
			
			mainTabControl.Controls.Add tabPage
		)
		
		if synchOnLoad.checked and not new then
		(
			p4.disconnect()
		)
	),
	
	fn updateStats =
	(
		local currentList = mainTabControl.SelectedTab.tag.value
		local currentName = (getFilenameFile currentList.tag.value.filename)
		local count = currentList.tag.value.library.count
		local stream = stringStream ""
		local memory = 0
		
		for mat in currentList.tag.value.library do 
		(
			memory += mat.memory
		)
		
		local PCmemoryString = (formattedPrint ((memory / 1024.0) * scalePC) format:".2f")
		local XboxMemoryString = (formattedPrint ((memory / 1024.0) * scale360) format:".2f")
		local PS3memoryString = (formattedPrint ((memory / 1024.0) * scalePS3) format:".2f")
		
		format "Library: %\nMaterials: %\nPC Memory: % MB\n360 Memory: % MB\nPS3 Memory: % MB" currentName count PCmemoryString XboxMemoryString PS3memoryString to:stream
		
		libraryStatsLabel.text = stream
	),
	
	fn initialiseTabs =
	(
		if openLibraryFiles.count > 0 then
		(
			local libraryArray = #()
			
			for entry in openLibraryFiles do 
			(
				if (doesFileExist entry) then
				(
					append libraryArray (DataPair library:(loadTempMaterialLibrary entry)  filename:entry)
				)
			)
			
			mainTabControl.Controls.Clear()
			createTabs libraryArray
		)
		else
		(
			createTabs #(DataPair library:#() filename:"New Library")
		)
		
		if mainTabControl.SelectedTab != undefined then
		(
			updateStats()
		)
	),
	
	fn refreshStatus =
	(
		if mainTabControl.SelectedTab != undefined then
		(
			local currentList = mainTabControl.SelectedTab.tag.value
			
			for material in currentList.tag.value.library do 
			(
				material.state = getMaterialStatus material
			)
		)
	),
	
	






	
	
	
	
	
	
	fn dispatchSplitterMoved s e =
	(
		RSL_MaterialLibrary.splitterMoved s e
	),
	
	fn splitterMoved s e =
	(
		if mainTabControl.SelectedTab != undefined then
		(
			local currentList = mainTabControl.SelectedTab.tag.value
			
			if currentList.selectedIndices.count > 0 then
			(
				local index = currentList.selectedIndices.item[0]
				local material = currentList.tag.value.library[index + 1]
				local diffuseTexture = material.getDiffuse()
				
				if diffuseTexture != undefined and (doesFileExist diffuseTexture) then
				(
					previewPicture.image = getAspectImage diffuseTexture previewPicture.width previewPicture.height previewPicture.backColor
				)
			)
		)
	),
	
	fn dispatchMaterialListMenuOpening s e =
	(
		RSL_MaterialLibrary.materialListMenuOpening s e
	),
	
	fn materialListMenuOpening s e =
	(
		local currentList = mainTabControl.SelectedTab.tag.value
		local currentLibrary = currentList.tag.value.library
		
		if currentList.selectedIndices.count > 0 then
		(
			cutSelected.enabled = true
			copySelected.enabled = true
			deleteSelected.enabled = true
		)
		else
		(
			cutSelected.enabled = false
			copySelected.enabled = false
			deleteSelected.enabled = false
		)
		
		if cutCopyArray.count > 0 then
		(
			pasteSelected.enabled = true
		)
		else
		(
			pasteSelected.enabled = false
		)
	),
	
	fn dispatchOnTabSelected s e =
	(
		RSL_MaterialLibrary.tabSelected s e
	),
	
	fn tabSelected s e =
	(
		if mainTabControl.SelectedTab != undefined then
		(
			local currentList = mainTabControl.SelectedTab.tag.value
			
			if currentList.tag.value.display == "displayList" then
			(
				displayList.checked = true
				displayThumbs.checked = false
			)
			else
			(
				displayList.checked = false
				displayThumbs.checked = true
			)
			
			if postCut then
			(
				updateList = true
				currentList.invalidate()
				
				postCut = false
			)
			
			updateStats()
		)
	),
	
	fn dispatchCutCopyClick s e =
	(
		RSL_MaterialLibrary.cutCopyClick s e
	),
	
	fn cutCopyClick s e =
	(
		local currentList = mainTabControl.SelectedTab.tag.value
		local currentLibrary = currentList.tag.value.library
		
		cut = s.name == "cutSelected"
		
-- 		case s.name of
-- 		(
-- 			default:print s.name
-- 			"cutSelected":
-- 			(
-- 				cut = true
-- 			)
-- 			"copySelected":
-- 			(
-- 				cut = false
-- 			)
-- 		)
		
		cutCopyArray = #()
		cutCopyArray.count = currentList.selectedIndices.count
		
		for i = 0 to currentList.selectedIndices.count - 1 do 
		(
			local index = currentList.selectedIndices.item[i] + 1
			cutCopyArray[i + 1] = currentLibrary[index]
		)
		
		cutList = currentList
	),
	
	fn dispatchPasteClick s e =
	(
		RSL_MaterialLibrary.pasteClick s e
	),
	
	fn pasteClick s e =
	(
		local okToPaste = queryBox ("Are you sure you want to paste " + cutCopyArray.count as string + " to " + \
												mainTabControl.SelectedTab.text + "?\n Any duplcate materials will be overwritten.") title:"Warning..."
		
		if okToPaste then
		(
			if cut then
			(
				local cutLibrary = cutList.tag.value.library
				local deleteArray = for entry in cutCopyArray collect entry.name
				
				deleteMaterialsFromLibrary deleteArray cutLibrary
				
				cutList.virtualListSize -= deleteArray.count
				
				updateList = true
				cutList.invalidate()
				
				cut = false
				postCut = true
			)
			
			local currentList = mainTabControl.SelectedTab.tag.value
			local currentLibrary = currentList.tag.value.library
			
			pasteMaterials cutCopyArray currentLibrary currentList
			
			updateList = true
			currentList.invalidate()
			
			updateStats()
		)
	),
	
	fn dispatchDeleteClick s e =
	(
		RSL_MaterialLibrary.deleteClick s e
	),
	
	fn deleteClick s e =
	(
		local currentList = mainTabControl.SelectedTab.tag.value
		local currentLibrary = currentList.tag.value.library
		
		local deleteArray = #()
		deleteArray.count = currentList.selectedIndices.count
		
		for i = 0 to currentList.selectedIndices.count - 1 do 
		(
			local index = currentList.selectedIndices.Item[i] + 1
			
			deleteArray[i + 1] = currentLibrary[index].name
		)
		
		deleteMaterialsFromLibrary deleteArray currentLibrary
		
		currentList.virtualListSize -= deleteArray.count
		
		updateList = true
		currentList.invalidate()
		
		updateStats()
	),
	
	fn dispatchAddClick s e =
	(
		RSL_MaterialLibrary.addClick s e
	),
	
	fn addClick s e =
	(
		local currentList = mainTabControl.SelectedTab.tag.value
		local currentLibrary = currentList.tag.value.library
		
		case s.name of
		(
			default:
			(
				print s.name
			)
			"addFromScene":
			(
				local objectArray = selection as Array
				
				if objectArray.count > 0 then
				(
					libraryOpsForm.enabled = false
					
					addSceneOps.currentLibrary = currentLibrary
					
					addSceneOps.createForm()
				)
				else
				(
					messageBox "No objects selected in the scene." title:"Error..."
				)
			)
			"addFromMatEd":
			(
				local material = medit.GetCurMtl()
				
				if (classOf material) == Rage_Shader then
				(
					local index = findMaterial currentLibrary material.name
					
					if index == 0 then
					(
						local okToContinue = queryBox ("Are you sure you want to add " + material.name + " to the library?") title:"Warning..."
						
						if okToContinue then
						(
							addMaterials material currentList
							
							currentList.virtualListSize += 1
							updateList = true
							currentList.invalidate()
							
							updateStats()
						)
					)
					else
					(
						messageBox ("The selected material in the material editor is already in the library.\n" + material.name) title:"Error..."
					)
				)
				else
				(
					messageBox "The selected material in the material editor is not a Rage_Shader." title:"Error..."
				)
			)
		)
	),
	
	fn dispatchDisplayClick s e =
	(
		RSL_MaterialLibrary.displayClick s e
	),
	
	fn displayClick s e =
	(
		s.checked = true
		local currentList = mainTabControl.SelectedTab.tag.value
		
		case s.name of
		(
			"displayList":
			(
				displayThumbs.checked = false
				
				currentList.LargeImageList.images.clear()
				currentList.tag.value.display = "displayList"
				currentList.view = (dotNetClass "System.Windows.Forms.View").List
				
				updateList = true
				currentList.invalidate()
			)
			"displayThumbs":
			(
				displayList.checked = false
				
				currentList.tag.value.display = "displayThumbs"
				currentList.view = (dotNetClass "System.Windows.Forms.View").LargeIcon
				
				updateList = true
				currentList.invalidate()
			)
		)
	),
	
	fn dispatchNewLibraryClick s e =
	(
		RSL_MaterialLibrary.newLibraryClick s e
	),

	fn newLibraryClick s e =
	(
		createTabs #(DataPair library:#() filename:"New Library") new:true
		
		mainTabControl.SelectedTab = mainTabControl.tabPages.item[mainTabControl.tabPages.count - 1]
	),
	
	fn dispatchLoadLibraryClick s e =
	(
		RSL_MaterialLibrary.loadLibraryClick s e
	),
	
	fn loadLibraryClick s e =
	(
		if not (p4.connected()) then
		(
			messageBox "You are not currently connected to perforce.\nNo files will be synched." title:"Warning..."
		)
		
		local matLib = getOpenFileName caption:"Pick Material Library File..." types:"Material Library(*.mat)|*.mat"
		
		if matLib != undefined then
		(
			if synchOnLoad.checked then
			(
				if (p4.connected()) then
				(
					p4.connect (project.intermediate)
					
					local depotFiles = p4.local2depot matLib
					local inDepot = p4.sync depotFiles
					
					p4.disconnect()
				)
			)
			
			local tabPage = findLibraryInTabs matLib
			
			local matEdOpen = MatEditor.isOpen()
			
			if matEdOpen then
			(
				MatEditor.Close()
			)
			
			if tabPage != undefined then
			(
				mainTabControl.SelectedTab = tabPage
				
				local materialList = tabPage.tag.value
				
				updateList = true
				materialList.invalidate()
				
				updateStats()
			)
			else
			(
				local newLibrary = loadTempMaterialLibrary matLib
				
				createTabs #(DataPair library:newLibrary filename:(getMatLibFileName()))
			)
			
			if matEdOpen then
			(
				MatEditor.Open()
			)
		)
	),
	
	fn dispatchSaveLibraryClick s e =
	(
		RSL_MaterialLibrary.saveLibraryClick s e
	),
	
	fn saveLibraryClick s e =
	(
		local currentList = mainTabControl.SelectedTab.tag.value
		local currentFilename = currentList.tag.value.filename
		local currentLibrary = currentList.tag.value.library
		
		local okToSave = true
		local saveFilename
		
		case s.name of
		(
			default:
			(
				print s.name
			)
			"saveMenuItem":
			(
				if not (doesFileExist currentFilename) then
				(
					saveFilename = getSaveFileName caption:"Save File" types:"MatLib(*,mat)|*.mat"
				)
				else
				(
					saveFilename = currentFilename
				)
			)
			"saveAsMenuItem":
			(
				saveFilename = getSaveFileName caption:"Save File" filename:currentFilename types:"MatLib(*,mat)|*.mat"
			)
		)
		
		if saveFilename != undefined then
		(
			if (doesFileExist saveFilename) then
			(
				if not (getFileAttribute saveFilename #readOnly) then
				(
					local matLib = materialLibrary()
					for m in currentLibrary do append matLib m.node
					
					saveTempMaterialLibrary matLib saveFilename
					
					setFileAttribute saveFilename #readOnly false
					mainTabControl.SelectedTab.text = (getFilenameFile saveFilename)
					currentList.tag.value.filename = saveFilename
					
					messageBox "File saved!" title:"Success!"
				)
				else
				(
					messageBox "The file is read only." title:"Error..."
				)
			)
			else
			(
				local matLib = materialLibrary()
				for m in currentLibrary do append matLib m.node
				
				saveTempMaterialLibrary matLib saveFilename
				
				setFileAttribute saveFilename #readOnly false
				mainTabControl.SelectedTab.text = (getFilenameFile saveFilename)
				currentList.tag.value.filename = saveFilename
				
				messageBox "File saved!" title:"Success!"
			)
		)
	),
	
	fn dispatchPutToBrowserClick s e =
	(
		RSL_MaterialLibrary.putToBrowserClick s e
	),
	
	fn putToBrowserClick s e =
	(
		local currentTabPage = mainTabControl.SelectedTab
		local materialList = currentTabPage.tag.value
		local libraryData = materialList.tag.value
		
		while currentMaterialLibrary.count > 0 do
		(
			deleteItem currentMaterialLibrary currentMaterialLibrary.count
		)
		
		for entry in libraryData.library do 
		(
			append currentMaterialLibrary entry.node
		)
		
		mtlBrowser.browseFrom #mtlLibrary
	),
	
	fn dispatchCloseCurrentClick s e =
	(
		RSL_MaterialLibrary.closeCurrentClick s e
	),
	
	fn closeCurrentClick s e =
	(
		mainTabControl.SelectedTab.dispose()
		
		if mainTabControl.tabPages.count == 0 then
		(
			createTabs #(DataPair library:(materialLibrary()) filename:"New Library") new:true
		)
	),
	
	fn dispatchCloseOtherClick s e =
	(
		RSL_MaterialLibrary.closeOtherClick s e
	),
	
	fn closeOtherClick s e =
	(
		for i = (mainTabControl.tabPages.count - 1) to 0 by -1 do
		(
			if mainTabControl.tabPages.Item[i] != mainTabControl.SelectedTab then
			(
				mainTabControl.tabPages.Item[i].dispose()
			)
		)
	),
	
	fn dispatchUpdateFromLibraryClick s e =
	(
		RSL_MaterialLibrary.updateFromLibraryClick s e
	),
	
	fn updateFromLibraryClick s e =
	(
		local matEdOpen = MatEditor.isOpen()
		
		if matEdOpen then
		(
			MatEditor.Close()
		)
		
		local currentTabPage = mainTabControl.SelectedTab
		local materialList = currentTabPage.tag.value
		local libraryData = materialList.tag.value
		
		local updatedMaterials = updateFromLibrary libraryData.library
		
		refreshStatus()
		
		updateList = true
		materialList.invalidate()
		
		updateStats()
		
		messageBox (updatedMaterials.count as string + " materials updated") title:"Update Complete!"
		
		if matEdOpen then
		(
			MatEditor.Open()
		)
	),
	
	fn dispatchConvertToLibraryClick s e =
	(
		RSL_MaterialLibrary.convertToLibraryClick s e
	),
	
	fn convertToLibraryClick s e =
	(
		local matEdOpen = MatEditor.isOpen()
		
		if matEdOpen then
		(
			MatEditor.Close()
		)
		
		local currentTabPage = mainTabControl.SelectedTab
		local materialList = currentTabPage.tag.value
		local libraryData = materialList.tag.value
		
		local convertedMaterials = convertSimilar libraryData.library
		
		refreshStatus()
		
		updateList = true
		materialList.invalidate()
		
		updateStats()
		
		messageBox (convertedMaterials.count as string + " materials converted") title:"Conversion Complete!"
		
		if matEdOpen then
		(
			MatEditor.Open()
		)
	),
	
	fn dispatchCreateSceneClick s e =
	(
		RSL_MaterialLibrary.createSceneClick s e
	),
	
	fn createSceneClick s e =
	(
		if (queryBox "Are you sure you want to create a material scene?\nThis will reset max." title:"Warning") then
		(
			local currentTabPage = mainTabControl.SelectedTab
			local materialList = currentTabPage.tag.value
			local libraryData = materialList.tag.value
			
			makeScene libraryData.library
		)
	),
	
	fn dispatchUpdateStatusClick s e =
	(
		RSL_MaterialLibrary.updateStatusClick s e
	),
	
	fn updateStatusClick s e =
	(
		local matEdOpen = MatEditor.isOpen()
		
		if matEdOpen then
		(
			MatEditor.Close()
		)
		
		local currentTabPage = mainTabControl.SelectedTab
		local materialList = currentTabPage.tag.value
		local libraryData = materialList.tag.value
		
		refreshStatus()
		
		updateList = true
		materialList.invalidate()
		
		updateStats()
		
		if matEdOpen then
		(
			MatEditor.Open()
		)
	),
	
	fn dispatchOnFormClosing s e =
	(
		RSL_MaterialLibrary.onFormClosing s e
	),
	
	fn onFormClosing s e =
	(
		if RSL_MaterialLibrary.addSceneOps.sceneMaterialsForm != undefined then
		(
			RSL_MaterialLibrary.addSceneOps.sceneMaterialsForm.close()
		)
		
		local fileArray = #()
		
		for i = 0 to mainTabControl.tabPages.count - 1 do
		(
			local materialList = mainTabControl.tabPages.Item[i].tag.value
			local libraryData = materialList.tag.value
			
			append fileArray libraryData.filename
		)
		
		RSL_INIOps.writeLocalConfigINIDotNetForm libraryOpsForm localConfigINI fileArray:fileArray
		
		gc()
	),
	
	fn createForm =
	(
		clearListener()
		
		local matEdOpen = MatEditor.isOpen()
		
		if matEdOpen then
		(
			MatEditor.Close()
		)
		
		cutSelected = RS_dotNetUI.ToolStripMenuItem "cutSelected" text:"Cut"
		dotnet.addEventHandler cutSelected "Click" dispatchCutCopyClick
		
		copySelected = RS_dotNetUI.ToolStripMenuItem "copySelected" text:"Copy"
		dotnet.addEventHandler copySelected "Click" dispatchCutCopyClick
		
		pasteSelected = RS_dotNetUI.ToolStripMenuItem "pasteSelected" text:"Paste"
		dotnet.addEventHandler pasteSelected "Click" dispatchPasteClick
		
		deleteSelected = RS_dotNetUI.ToolStripMenuItem "deleteSelected" text:"Delete"
		dotnet.addEventHandler deleteSelected "Click" dispatchDeleteClick
		
		addFromScene = RS_dotNetUI.ToolStripMenuItem "addFromScene" text:"From Scene Selection"
		dotnet.addEventHandler addFromScene "Click" dispatchAddClick
		
		addFromMatEd = RS_dotNetUI.ToolStripMenuItem "addFromMatEd" text:"From Material Editor"
		dotnet.addEventHandler addFromMatEd "Click" dispatchAddClick
		
		addToLibrary = RS_dotNetUI.ToolStripMenuItem "addToLibrary" text:"Add..."
		addToLibrary.DropDownItems.AddRange #(addFromScene, addFromMatEd)
		
		displayList = RS_dotNetUI.ToolStripMenuItem "displayList" text:"List"
		displayList.checked = true
		dotnet.addEventHandler displayList "Click" dispatchDisplayClick
		
		displayThumbs = RS_dotNetUI.ToolStripMenuItem "displayThumbs" text:"Thumbnails"
		dotnet.addEventHandler displayThumbs "Click" dispatchDisplayClick
		
		displayMenu = RS_dotNetUI.ToolStripMenuItem "displayMenu" text:"Display..."
		displayMenu.DropDownItems.AddRange #(displayList, displayThumbs)
		
		materialListRickClick = RS_dotNetUI.ContextMenuStrip "listViewRightClick" items:#(cutSelected, copySelected, pasteSelected, deleteSelected \
																													, (RS_dotNetUI.Separator()), addToLibrary, (RS_dotNetUI.Separator()), displayMenu)
		dotNet.addEventHandler materialListRickClick "Opening" dispatchMaterialListMenuOpening
		
																														
																														
		(DotNetClass "System.Windows.Forms.Application").EnableVisualStyles()
		
		libraryOpsForm = RS_dotNetUI.maxForm "libraryOpsForm" text:"Material Library Ops V1.0" size:[256,460] min:[256,460] borderStyle:RS_dotNetPreset.FB_Sizable --ToolWindow
		libraryOpsForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		libraryOpsForm.icon = RS_dotNetObject.iconObject (RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/TextureBrowseIconRS.ico")
		dotnet.addEventHandler libraryOpsForm "FormClosing" dispatchOnFormClosing
		
		newMenuItem = RS_dotNetUI.ToolStripMenuItem "newMenuItem" text:"New" 
		dotnet.addEventHandler newMenuItem "Click" dispatchNewLibraryClick
		
		loadMenuItem = RS_dotNetUI.ToolStripMenuItem "loadMenuItem" text:"Open..." 
		dotnet.addEventHandler loadMenuItem "Click" dispatchLoadLibraryClick
		
		saveMenuItem = RS_dotNetUI.ToolStripMenuItem "saveMenuItem" text:"Save" 
		dotnet.addEventHandler saveMenuItem "Click" dispatchSaveLibraryClick
		
		saveAsMenuItem = RS_dotNetUI.ToolStripMenuItem "saveAsMenuItem" text:"Save As..." 
		dotnet.addEventHandler saveAsMenuItem "Click" dispatchSaveLibraryClick
		
		synchOnLoad = RS_dotNetUI.ToolStripMenuItem "synchOnLoad" text:"Synch on Load..." 
		synchOnLoad.CheckOnClick = true
		synchOnLoad.Checked = true
		
		PerforceMenuItem = RS_dotNetUI.ToolStripMenuItem "PerforceMenuItem" text:"Perforce..." menuItems:#(synchOnLoad) 
		
		fileMenu = RS_dotNetUI.ToolStripMenuItem "fileMenu" text:"File" menuItems:#(newMenuItem,loadMenuItem, RS_dotNetUI.separator(), saveMenuItem, saveAsMenuItem, RS_dotNetUI.separator(), PerforceMenuItem) 
		
		closeCurrentMenuItem = RS_dotNetUI.ToolStripMenuItem "closeCurrentMenuItem" text:"Close Current Library" 
		dotnet.addEventHandler closeCurrentMenuItem "Click" dispatchCloseCurrentClick
		
		closeOtherMenuItem = RS_dotNetUI.ToolStripMenuItem "closeOtherMenuItem" text:"Close Other Libraries" 
		dotnet.addEventHandler closeOtherMenuItem "Click" dispatchCloseOtherClick
		
		viewMenu = RS_dotNetUI.ToolStripMenuItem "viewMenu" text:"View" menuItems:#(closeCurrentMenuItem, closeOtherMenuItem) 
		
		putToBrowserMenuItem = RS_dotNetUI.ToolStripMenuItem "putToBrowserMenuItem" text:"Put Library to Browser" 
		dotnet.addEventHandler putToBrowserMenuItem "Click" dispatchPutToBrowserClick
		
		refreshLibraryMenuItem = RS_dotNetUI.ToolStripMenuItem "refreshLibraryMenuItem" text:"Refresh Library" 
		dotnet.addEventHandler refreshLibraryMenuItem "Click" dispatchUpdateStatusClick
		
		updateSceneMenuItem = RS_dotNetUI.ToolStripMenuItem "updateSceneMenuItem" text:"Update Scene from Library" 
		dotnet.addEventHandler updateSceneMenuItem "Click" dispatchUpdateFromLibraryClick
		
		convertSimilarMenuItem = RS_dotNetUI.ToolStripMenuItem "convertSimilarMenuItem" text:"Convert Similar to Library" 
		dotnet.addEventHandler convertSimilarMenuItem "Click" dispatchConvertToLibraryClick
		
		createSceneItem = RS_dotNetUI.ToolStripMenuItem "createSceneItem" text:"Create Material Scene" 
		dotnet.addEventHandler createSceneItem "Click" dispatchCreateSceneClick
		
		toolsMenu = RS_dotNetUI.ToolStripMenuItem "toolsMenu" text:"Tools" menuItems:#(putToBrowserMenuItem, RS_dotNetUI.separator(), refreshLibraryMenuItem, \
																														updateSceneMenuItem, convertSimilarMenuItem, RS_dotNetUI.separator(), createSceneItem) 
		
		mainMenu = RS_dotNetUI.menuStrip "mainMenu" text:"mainMenu" menuItems:#(fileMenu, viewMenu, toolsMenu)
		mainMenu.RenderMode = (dotNetClass "System.Windows.Forms.ToolStripRenderMode").Professional
		
		mainTabControl = RS_dotNetUI.tabControl "mainTabControl" dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler mainTabControl "Selected" dispatchOnTabSelected
		
		loadLibraryButton = RS_dotNetUI.Button "loadLibraryButton" text:(toUpper "Load Library") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler loadLibraryButton "click" dispatchLoadLibraryClick
		
		putToBrowser = RS_dotNetUI.Button "putToBrowser" text:(toUpper "Put Library to Browser") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler putToBrowser "click" dispatchPutToBrowserClick
		
		closeCurrentLibrary = RS_dotNetUI.Button "closeCurrentLibrary" text:(toUpper "Close Current Library") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler closeCurrentLibrary "click" dispatchCloseCurrentClick
		
		closeOtherLibraries = RS_dotNetUI.Button "closeOtherLibraries" text:(toUpper "Close Other Libraries") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler closeOtherLibraries "click" dispatchCloseOtherClick
		
		updateStatusButton = RS_dotNetUI.Button "updateStatusButton" text:(toUpper "Refresh Library") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler updateStatusButton "click" dispatchUpdateStatusClick
		
		updateFromLibraryButton = RS_dotNetUI.Button "updateFromLibraryButton" text:(toUpper "Update Scene from Library") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler updateFromLibraryButton "click" dispatchUpdateFromLibraryClick
		
		convertToLibraryButton = RS_dotNetUI.Button "convertToLibraryButton" text:(toUpper "Convert Similar to Library") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler convertToLibraryButton "click" dispatchConvertToLibraryClick
		
		viewTable = RS_dotNetUI.tableLayout "viewTable" text:"viewTable" collumns:#((dataPair type:"Percent" value:50), (dataPair type:"Percent" value:50)) \
															dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
		viewTable.BackColor = RS_dotNetPreset.controlColour_Medium
		
		viewTable.RowCount = 7
-- 		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 200)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "percent" 50)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		
		viewTable.Controls.Add mainTabControl 0 0
		viewTable.Controls.Add loadLibraryButton 0 2
		viewTable.Controls.Add putToBrowser 0 3
		viewTable.Controls.Add closeCurrentLibrary 1 2
		viewTable.Controls.Add closeOtherLibraries 1 3
		viewTable.Controls.Add updateStatusButton 0 4
		viewTable.Controls.Add updateFromLibraryButton 0 5
		viewTable.Controls.Add convertToLibraryButton 0 6
		
		viewTable.SetColumnSpan mainTabControl 2
		viewTable.SetColumnSpan updateStatusButton 2
		viewTable.SetColumnSpan updateFromLibraryButton 2
		viewTable.SetColumnSpan convertToLibraryButton 2
		
		viewTable.SetRowSpan mainTabControl 3
		
		previewPicture = RS_dotNetUI.pictureBox "previewPicture" borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill 
		previewPicture.SizeMode = (dotNetClass "System.Windows.Forms.PictureBoxSizeMode").StretchImage --FixedSingle
		
		propertiesTreeView = RS_dotNetUI.TreeView "dictionaryTreeView" dockStyle:RS_dotNetPreset.DS_Fill
		propertiesTreeView.borderStyle = RS_dotNetPreset.BS_None
		propertiesTreeView.BackColor = RS_dotNetPreset.controlColour_Medium
		propertiesTreeView.Sorted = false
		propertiesTreeView.HideSelection = false
		propertiesTreeView.Font = RS_dotNetPreset.FontMedium
-- 		dotnet.addEventHandler propertiesTreeView "MouseDoubleClick" dispatchOnPropertiesTreeViewDoubleClicked
		
		libraryStatsLabel = RS_dotNetUI.Label "libraryStatsLabel" text:"Library:Materials:\r\nMemory:" \
												textAlign:RS_dotNetPreset.CA_TopLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
		
		propertiesTable = RS_dotNetUI.tableLayout "propertiesTable" text:"propertiesTable" collumns:#((dataPair type:"Percent" value:50)) \
															dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
		propertiesTable.BackColor = RS_dotNetPreset.controlColour_Medium
		
		propertiesTable.RowCount = 3
-- 		propertiesTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		propertiesTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 23)
		propertiesTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 200)
		propertiesTable.RowStyles.add (RS_dotNetObject.RowStyleObject "percent" 50)
		propertiesTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 127)
-- 		propertiesTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
-- 		propertiesTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
-- 		propertiesTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
-- 		propertiesTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
-- 		propertiesTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		
		propertiesTable.Controls.Add previewPicture 0 1
		propertiesTable.Controls.Add propertiesTreeView 0 2
		propertiesTable.Controls.Add libraryStatsLabel 0 3
		
		mainSplitContainer = RS_dotNetUI.SplitContainer "mainSplitContainer" borderStyle:RS_dotNetPreset.BS_FixedSingle dockStyle:RS_dotNetPreset.DS_Fill 
		dotnet.addEventHandler mainSplitContainer "splitterMoved" dispatchSplitterMoved
		
		mainSplitContainer.Panel1.Controls.Add viewTable
		mainSplitContainer.Panel2.Controls.Add propertiesTable
		
		mainTable = RS_dotNetUI.tableLayout "viewTable" text:"mainTable" collumns:#((dataPair type:"Percent" value:50)) rows:#((dataPair type:"Absolute" value:24), (dataPair type:"Percent" value:50)) \
															dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
		mainTable.BackColor = RS_dotNetPreset.controlColour_Medium
		
		mainTable.Controls.Add mainSplitContainer 0 1
		
		libraryOpsForm.Controls.Add mainMenu
		libraryOpsForm.Controls.Add mainTable --viewTable
		
		openLibraryFiles = RSL_INIOps.readLocalConfigINIDotNetForm libraryOpsForm localConfigINI fileArray:#()
		mainSplitContainer.SplitterDistance = libraryOpsForm.width - 240
		
		setPlatformScales()
		initialiseTabs()
		
		libraryOpsForm.showModeless()
		
		if matEdOpen then
		(
			MatEditor.Open()
		)
		
		libraryOpsForm
	)
)

if RSL_MaterialLibrary != undefined then
(
	RSL_MaterialLibrary.libraryOpsForm.close()
	
	if RSL_MaterialLibrary.addSceneOps.sceneMaterialsForm != undefined then
	(
		RSL_MaterialLibrary.addSceneOps.sceneMaterialsForm.close()
	)
)

RSL_MaterialLibrary = RSL_MaterialLibraryOps()
RSL_MaterialLibrary.createForm()
