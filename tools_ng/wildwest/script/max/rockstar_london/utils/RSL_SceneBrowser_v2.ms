
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_dotNetClasses.ms")
filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\utils\\RSL_dotNetUIOps.ms")
filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\utils\\RSL_INIOperations.ms")
filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\utils\\RSL_SceneBrowseStructs.ms")
filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\utils\\RSL_SceneBrowsePropertyOps.ms")

global RSL_SceneBrowse

struct RSL_SceneBrowser2
(
	localConfigINI = (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\utils\\RSL_SceneBrowser.ini"),
	
	propertyOps = RSL_SceneBrowsePropertyOps(),
	
	missingImage = RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\images\\TextureBrowseMissingImage.png",
	wrongBitDepth = RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\images\\TextureBrowseWrongBitDepth.png",
	
	idxTXD = getattrindex "Gta Object" "TXD",
	toolButtonType = (dotNet.getType "toolStripButton"),
	
	masterTextureArray = #(),
	bitmapArray = #(),
	objectArray = #(),
	thumbnailArray = #(),
	updateList = false,
	count = 0,
	sortType = "Name",
	replaceItem,
	thumbnailSize = 256,
	
	objectSortArray = #("Alphabetical","Texture Count","Material Count"),
	TXDSortArray = #("Alphabetical","Texture Count","Shared Count","Object Count"),
	textureSortArray = #("Alphabetical","Size","Material Count","TXD Count","Object Count"),
	TXDArray = #(),
	sizeArray = #("All"),
	
	sceneBrowseForm,
	mainToolStrip,
	objectToolStripButton,TXDToolStripButton,diffuseToolStripButton,normalToolStripButton,specularToolStripButton,alphaToolStripButton,envToolStripButton,
	toolStripSortCombo,refreshToolStripButton,
	smallToolStripButton,mediumToolStripButton,largeToolStripButton,
	mainListViewRickClick,displayList,displayThumbs,remove,removeAll,replaceMenu,fromBrowser,fromFile,
	mainListView,
-- 	propertiesTreeView,
	propertiesLabel,propertiesListView,
	propertyLabel,propertyListView,
	toolStripSeachTextBox,toolStripTXDCombo,toolStripSizeCombo,
	statusLabel,
	
	progressForm,
	mainLabel,
	mainProgress,
	
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createProgress() Creates a progress bar dialog used by the packing functions. The title variable is used to name the form.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createProgress title =
	(
		progressForm = RS_dotNetUI.maxForm "progressForm" text:title Size:[512,80] borderStyle:RS_dotNetPreset.FB_FixedToolWindow
		progressForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").CenterScreen
		
		mainLabel = RS_dotNetUI.Label "mainLabel" text:(toUpper "") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Left 
		mainLabel.width = 512
		mainLabel.font = RS_dotNetPreset.FontStandard
		
		mainProgress = dotNetObject "progressBar"
		mainProgress.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		mainProgress.Style = (dotNetClass "System.Windows.Forms.ProgressBarStyle").Continuous
		mainProgress.BackColor = RS_dotNetClass.colourClass.DimGray
		mainProgress.ForeColor = RS_dotNetClass.colourClass.fromARGB 255 127.5 0
		
		progressTable = RS_dotNetUI.tableLayout "progressTable" text:"progressTable" collumns:#((dataPair type:"Percent" value:50)) \
															dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
		progressTable.BackColor = RS_dotNetPreset.controlColour_Medium
		
		progressTable.RowCount = 2
		progressTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		progressTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		
		progressTable.controls.add mainLabel 0 0
		progressTable.controls.add mainProgress 0 1
		
		progressForm.controls.add progressTable
		
		progressForm.showModeless()
	),
	
	fn findMaterialByName name array =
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
	
	mapped fn findMaterialsInDependents entry &materialArray =
	(
		local class = (classOf entry)
		
		if class == standardMaterial or class == Rage_shader or class == DirectX_9_Shader then
		(
-- 			local index = findMaterialByName entry.name materialArray
			local index = findItem materialArray entry
			
			if index == 0 then
			(
				append materialArray entry
			)
		)
	),
	
	fn findInStandardMaterial material bitmap =
	(
		local result = 0
		local index = findItem material.maps bitmap
		
		case index of
		(
			default:format "Unknow Index in Standard : % - %\n" index (getFilenameFile bitmap.filename)
			0:
			(
				local normalTexture = material.bumpMap
				if (classOf normalTexture) == Normal_Bump then normalTexture = material.bumpMap.normal_map
				
				if normalTexture != undefined and normalTexture == bitmap then
				(
					/* BumpMap */
					result = 2
				)
				else
				(
					
				)
			)
			2:
			(
				/* DiffuseMap */
				result = 1
			)
			3:
			(
				result = 3
			)
			4:
			(
				result = 3
			)
			7:
			(
				result = 4
			)
			9:
			(
				result = 2
			)
			10:
			(
				result = 5
			)
		)
		
		result
	),
	
	fn findInRageShader rageShader map =
	(
		local result = 0
		local shader = RstGetShaderName rageShader
		
-- 		if shader != "micromovement.sps" then
-- 		(
			local count = RstGetVariableCount rageShader
			local isAlphaShader = RstGetIsAlphaShader rageShader
			local countArray = #()
			
			for i = 1 to count do
			(
				local variableType = (RstGetVariableType rageShader i)
				
				if variableType != undefined then
				(
					if (matchPattern variableType pattern:"texmap") then
					(
						append countArray i
					)
				)
			)
			
			local alphaIndex = 0
			
			for i = 1 to countArray.count do
			(
				local index = countArray[i]
				
				local name = (RstGetVariableName rageShader index)
				local variable = (RstGetVariable rageShader index)
				local currentMap = (getSubTexmap rageShader i)
				
				if (classOf currentMap) == compositeTextureMap then
				(
					local index = findItem currentMap.mapList map
					
					if index != 0 then currentMap = currentMap.mapList[index]
				)
				
				if name == "Diffuse Texture" then
				(
					alphaIndex = (countArray.count + i)
				)
				
				if currentMap == map then
				(
					case name of
					(
						default:format "Unknown Texture Type: %\n" name
						"Diffuse Texture":result = 1
						"Diffuse 1":result = 1
						"Diffuse 2":result = 1
						"Diffuse 3":result = 1
						"Diffuse 4":result = 1
						"Diffuse 5":result = 1
						"Diffuse 6":result = 1
						"Diffuse 7":result = 1
						"Diffuse 8":result = 1
						"Dirt Texture":result = 1
						"Bump Texture":result = 2
						"Bump [RGB] + Height [A] Texture":result = 2
						"Bump 1":result = 2
						"Bump 2":result = 2
						"Bump 3":result = 2
						"Bump 4":result = 2
						"Bump 5":result = 2
						"Bump 6":result = 2
						"Bump 7":result = 2
						"Bump 8":result = 2
						"Specular Texture":result = 3
						"Puddle Mask":result = 4
						"Environment Texture":result = 5
					)
				)
			)
			
			if result == 0 and isAlphaShader then
			(
				local alphaMap = (getSubTexmap rageShader alphaIndex)
				
				if alphaMap != undefined then
				(
					local sameFile = matchPattern alphaMap.filename pattern:map.filename
					
					if sameFile then result = 4
				)
			)
-- 		)
		
		result
	),
	
	fn animatedUVs map = 
	(
		local result = false
		
		local uAnim = map.coords.U_Offset.controller
		local vAnim = map.coords.V_Offset.controller
		
		if uAnim != undefined or vAnim != undefined then
		(
			result = true
		)
		
		result
	),
	
	fn instanceMap old new sceneBitmap =
	(
		local materialArray = #()
		
		findMaterialsInDependents (refs.dependents old) &materialArray
		
		for material in materialArray do
		(
			local count = getNumSubTexmaps material
			
			for i = 1 to count do
			(
				local map = getSubTexmap material i
				
				if map != undefined and map == old then
				(
					setSubTexmap material i new
					
					appendIfUnique sceneBitmap.materialArray material
				)
			)
		)
	),
	
	fn appendIfUniqueFilename array sceneBitmap =
	(
		local index = 0
		
		local unique = true
		local animated = animatedUVs sceneBitmap.map
		
		if not animated then
		(
			for i = 1 to array.count do 
			(
				if (toLower array[i].filename) == (toLower sceneBitmap.filename) then
				(
					index = i
					
					instanceMap sceneBitmap.map array[i].map sceneBitmap
				)
			)
		)
		
		if index == 0 then
		(
			sceneBitmap.getProperties()
			
			if sceneBitmap.objectArray.count > 0 then
			(
				if sceneBitmap.size != [0,0] then
				(
					appendIfUnique sizeArray ((sceneBitmap.size.x as integer) as string + " x " + (sceneBitmap.size.y as integer) as string)
				)
				
				append array sceneBitmap
				append masterTextureArray sceneBitmap
			)
		)
	),
	
	mapped fn assignBitmapToControl material sceneBitmap =
	(
		local index = 0
		
		case (classOf material) of
		(
			default:
			(
				format "Unknow Material Class: %\n" (classOf material)
			)
			standardMaterial:
			(
				index = findInStandardMaterial material sceneBitmap.map
			)
			Rage_shader:
			(
				index = findInRageShader material sceneBitmap.map
			)
			DirectX_9_Shader:
			(
				assignBitmapToControl material.renderMaterial sceneBitmap
			)
		)
		
		case index of
		(
			0:
			(
				
			)
			1:
			(
				appendIfUniqueFilename diffuseToolStripButton.tag.value.masterArray sceneBitmap
			)
			2:
			(
				appendIfUniqueFilename normalToolStripButton.tag.value.masterArray sceneBitmap
			)
			3:
			(
				appendIfUniqueFilename specularToolStripButton.tag.value.masterArray sceneBitmap
			)
			4:
			(
				appendIfUniqueFilename alphaToolStripButton.tag.value.masterArray sceneBitmap
			)
			5:
			(
				appendIfUniqueFilename envToolStripButton.tag.value.masterArray sceneBitmap
			)
		)
	),
	
	mapped fn assignBitmaps bitmap =
	(
		if bitmap.filename != undefined then
		(
			mainLabel.text = (filenameFromPath bitmap.filename)
			local materialArray = #()
			findMaterialsInDependents (refs.dependents bitmap) materialArray
			
			if materialArray.count > 0 then
			(
				local newSceneBitmap = RSL_SceneBrowseBitmap name:(filenameFromPath bitmap.filename) filename:bitmap.filename map:bitmap materialArray:materialArray
				assignBitmapToControl materialArray newSceneBitmap
			)
		)
		
		count += 1
		local step = (count as float / bitmapArray.count * 100.0)
		progressUpdate step
		mainProgress.value = step
	),
	
	fn appendIfTXDUnique TXD object =
	(
		local index = 0
		
		local TXDArray = TXDToolStripButton.tag.value.masterArray
		
		for i = 1 to TXDArray.count do 
		(
			if (toLower TXDArray[i].name) == (toLower TXD) then
			(
				index = i
			)
		)
		
		if index == 0 then
		(
			local newTXD = (RSL_SceneBrowseTXD name:TXD objectArray:#(object))
			newTXD.getProperties masterTextureArray
			
			append TXDArray newTXD
			
			toolStripTXDCombo.Items.Add TXD
		)
		else
		(
			append TXDArray[index].objectArray object
			TXDArray[index].getProperties masterTextureArray
		)
	),
	
	mapped fn assignSceneObjects object =
	(
		mainLabel.text = object.name
		
		if (getAttrClass object) == "Gta Object" and (classOf object) != XRefObject then
		(
			local TXD = getAttr object idxTXD
			
			appendIfTXDUnique TXD object
			
			local newObject = (RSL_SceneBrowseObject name:object.name node:object TXD:TXD)
			newObject.getProperties masterTextureArray
			
			append objectToolStripButton.tag.value.masterArray newObject
		)
		
		count += 1
		local step = (count as float / objects.count * 100.0)
		progressUpdate step
		mainProgress.value = step
	),
	
	fn indexOfThumbnail file =
	(
		local result
		
		for entry in thumbnailArray do 
		(
			if entry.file == file then
			(
				result = entry.index
				exit
			)
		)
		
		result
	),
	
	fn getAspectImage filename width height backColour =
	(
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
	
	fn newListViewItem data =
	(
		local index = indexOfThumbnail data.thumbnail
		
		if index == undefined then
		(
			mainListView.LargeImageList.images.Add (getAspectImage data.thumbnail 256 256 mainListView.backColor)
			
			append thumbnailArray (dataPair file:data.thumbnail index:(mainListView.LargeImageList.images.count - 1))
			
			index = mainListView.LargeImageList.images.count - 1
		)
		
		local listViewItem = dotNetObject "System.Windows.Forms.ListViewItem" data.name
		listViewItem.tag = dotNetMXSValue data
		
		case (classOf data) of
		(
			RSL_SceneBrowseObject:
			(
				local textureSubItem = listViewItem.subItems.add (data.textureArray.count as string)
				textureSubItem.tag = dotNetMXSValue data.textureArray
				
				local materialSubItem = listViewItem.subItems.add (data.materialArray.count as string)
				materialSubItem.tag = dotNetMXSValue data.materialArray
				
				local TXDSubItem = listViewItem.subItems.add data.TXD
			)
			RSL_SceneBrowseTXD:
			(
				local textureSubItem = listViewItem.subItems.add (data.textureArray.count as string)
				textureSubItem.tag = dotNetMXSValue data.textureArray
				
				local sharedSubItem = listViewItem.subItems.add (data.sharedArray.count as string)
				sharedSubItem.tag = dotNetMXSValue data.sharedArray
				
				local objectSubItem = listViewItem.subItems.add (data.objectArray.count as string)
				objectSubItem.tag = dotNetMXSValue data.objectArray
			)
			RSL_SceneBrowseBitmap:
			(
				local sizeSubItem = listViewItem.subItems.add (data.size.x as string + " x " + data.size.y as string)
				sizeSubItem.tag = dotNetMXSValue data.size
				
				local materialSubItem = listViewItem.subItems.add (data.materialArray.count as string)
				materialSubItem.tag = dotNetMXSValue data.materialArray
				
				local TXDSubItem = listViewItem.subItems.add (data.TXDArray.count as string)
				TXDSubItem.tag = dotNetMXSValue data.TXDArray
				
				local objectSubItem = listViewItem.subItems.add (data.objectArray.count as string)
				objectSubItem.tag = dotNetMXSValue data.objectArray
				
				local surfaceSubItem = listViewItem.subItems.add (data.surfaceType as string)
			)
		)
		
		listViewItem.ImageIndex = index
		
		listViewItem
	),
	
	fn createListViewColumns listView =
	(
		listView.columns.Clear()
		local data = listView.tag.value
		
		case data.type of
		(
			default:
			(
				if listView == mainListView then
				(
					listView.columns.add "Name" -1
				)
				
				listView.columns.add "Size" -1
				listView.columns.add "Materials" -1
				listView.columns.add "TXDs" -1
				listView.columns.add "Objects" -1
				listView.columns.add "Surface" -1
			)
			"Objects":
			(
				if listView == mainListView then
				(
					listView.columns.add "Name" -1
				)
				
				listView.columns.add "Textures" -1
				listView.columns.add "Materials" -1
				listView.columns.add "TXD" -1
			)
			"TXDs":
			(
				if listView == mainListView then
				(
					listView.columns.add "Name" -1
				)
				
				listView.columns.add "Textures" -1
				listView.columns.add "Shared" -1
				listView.columns.add "Objects" -1
-- 				listView.columns.add "Memory" -1
			)
		)
		
		listView.AutoResizeColumns (dotNetClass "ColumnHeaderAutoResizeStyle").HeaderSize
	),
	
	fn createPropertyColumns type listViewItem =
	(
		propertyListView.columns.Clear()
		
		case type of
		(
			default:
			(
				case listViewItem.text of
				(
					default:
					(
-- 						print listViewItem.text
					)
					"Materials":
					(
						propertyListView.columns.add "Name" -1
						propertyListView.columns.add "Type" -1
						propertyListView.columns.add "Shader" -1
					)
					"Objects":
					(
						propertyListView.columns.add "Name" -1
						propertyListView.columns.add "% Used" -1
						propertyListView.columns.add "TXD" -1
					)
					"TXDs":
					(
						propertyListView.columns.add "Name" -1
					)
				)
			)
			"TXDs":
			(
				case listViewItem.text of
				(
					"Textures":
					(
						propertyListView.columns.add "Name" -1
						propertyListView.columns.add "Size" -1
					)
					"Shared Textures":
					(
						propertyListView.columns.add "Name" -1
						propertyListView.columns.add "Size" -1
					)
					"Objects":
					(
						propertyListView.columns.add "Name" -1
						propertyListView.columns.add "% Used" -1
					)
				)
			)
			"Objects":
			(
				case listViewItem.text of
				(
					"Textures":
					(
						propertyListView.columns.add "Name" -1
						propertyListView.columns.add "% Used" -1
						propertyListView.columns.add "ID" -1
						propertyListView.columns.add "Faces" -1
					)
					"Materials":
					(
						propertyListView.columns.add "Name" -1
						propertyListView.columns.add "Type" -1
						propertyListView.columns.add "Shader" -1
					)
				)
			)
		)
		
		propertyListView.AutoResizeColumns (dotNetClass "ColumnHeaderAutoResizeStyle").HeaderSize
	),
	
	fn getSceneBrowseObject object array =
	(
		local result
		local array = objectToolStripButton.tag.value.masterArray
		
		for entry in array do 
		(
			if entry.node == object then
			(
				result = entry
			)
		)
		
		result
	),
	
	fn populatePropertyListView type data =
	(
		propertyListView.items.Clear()
		
		case type of
		(
			default:
			(
				if data.count > 0 then
				(
					case (superClassOf data[1]) of
					(
						default:
						(
							format "Unknow SuperClass: %\n" (superClassOf data[1])
						)
						material:
						(
							local itemArray = for entry in data collect 
							(
								local newItem = dotNetObject "ListViewItem" entry.name
								newItem.tag = dotNetMXSValue entry
								newItem.subItems.add ((classOf entry) as string)
								
								if (classOf entry) == Rage_Shader then
								(
									newItem.subItems.add ((RstGetShaderName entry) as string)
								)
								
								newItem
							)
							
							propertyListView.items.addRange itemArray
						)
						GeometryClass:
						(
							local itemArray = for entry in data collect 
							(
								local ID = propertyOps.getID entry propertiesListView.tag.value
								local faces = propertyOps.getFacesByID entry ID
								local percentUsed = "NA"
								
-- 								format "Texture:"
								
								local newItem = dotNetObject "ListViewItem" entry.name
								newItem.tag = dotNetMXSValue (DataPair node:entry faces:faces)
								newItem.subItems.add percentUsed -- Need percentage texture used over object here
								newItem.subItems.add ((getAttr entry idxTXD) as string)
								
								newItem
							)
							
							propertyListView.items.addRange itemArray
						)
						Value:
						(
							local itemArray = for entry in data collect 
							(
								local newItem = dotNetObject "ListViewItem" entry
								newItem.tag = dotNetMXSValue entry
								
								newItem
							)
							
							propertyListView.items.addRange itemArray
						)
					)
				)
			)
			"TXDs":
			(
				if data.count > 0 then
				(
					case (superClassOf data[1]) of
					(
						default:
						(
							format "Unknow SuperClass: %\n" (superClassOf data[1])
						)
						StructDef:
						(
							local itemArray = for entry in data collect 
							(
								local newItem = dotNetObject "ListViewItem" entry.name
								newItem.tag = dotNetMXSValue entry
								newItem.subItems.add ((entry.size.x as integer) as string + " x " + (entry.size.y as integer) as string)
								
								newItem
							)
							
							propertyListView.items.addRange itemArray
						)
						GeometryClass:
						(
							local itemArray = for entry in data collect 
							(
								local newItem = dotNetObject "ListViewItem" entry.name
								newItem.tag = dotNetMXSValue entry
								
								local percentString = formattedPrint (propertyOps.getTXDPercentUsed entry propertiesListView.tag.value objectToolStripButton.tag.value.masterArray) format:".2f"
								newItem.subItems.add (percentString + "%")
								
								newItem
							)
							
							propertyListView.items.addRange itemArray
						)
					)
				)
			)
			"Objects":
			(
				if data.count > 0 then
				(
					case (superClassOf data[1]) of
					(
						default:
						(
							format "Unknown SuperClass: %\n" (superClassOf data[1])
						)
						material:
						(
							local itemArray = for entry in data collect 
							(
								local newItem = dotNetObject "ListViewItem" entry.name
								newItem.tag = dotNetMXSValue entry
								newItem.subItems.add ((classOf entry) as string)
								
								if (classOf entry) == Rage_Shader then
								(
									newItem.subItems.add ((RstGetShaderName entry) as string)
								)
								
								newItem
							)
							
							propertyListView.items.addRange itemArray
						)
						StructDef:
						(
							local itemArray = for entry in data collect 
							(
								local ID = propertyOps.getID propertiesListView.tag.value.node entry
								local faces = propertyOps.getFacesByID propertiesListView.tag.value.node ID
								local percentUsed = "NA"
								
								local newItem = dotNetObject "ListViewItem" entry.name
								newItem.tag = dotNetMXSValue entry
								newItem.subItems.add percentUsed -- Need percentage texture used over object here
								newItem.subItems.add (ID as string)
								newItem.subItems.add (faces.count as string)
								
								newItem
							)
							
							propertyListView.items.addRange itemArray
						)
					)
				)
			)
		)
	),
	
	mapped fn prepareForSelection object =
	(
		if (isValidNode object) then
		(
			object.isHidden = false
		)
	),
	
	fn filterByTXD array TXD =
	(
		local result = #()
		
		for entry in array do 
		(
			case (classOf entry) of
			(
				RSL_SceneBrowseBitmap:
				(
					if (findItem entry.TXDArray TXD) > 0 then
					(
						append result entry
					)
				)
				RSL_SceneBrowseTXD:
				(
					if entry.name == TXD then
					(
						append result entry
					)
				)
				RSL_SceneBrowseObject:
				(
					if entry.TXD == TXD then
					(
						append result entry
					)
				)
			)
		)
		
		result
	),
	
	fn filterBySize array size =
	(
		local result = #()
		
		for entry in array do 
		(
			case (classOf entry) of
			(
				default:
				(
					append result entry
				)
				RSL_SceneBrowseBitmap:
				(
					if ((entry.size.x as integer) as string + " x " + (entry.size.y as integer) as string) == size then
					(
						append result entry
					)
				)
			)
		)
		
		result
	),
	
	fn updateCurrentArray data sortType =
	(
		data.sortBy sortType --toolStripSortCombo.Text
		
		data.currentArray = #()
		
		if toolStripSeachTextBox.text != "" then
		(
			for entry in data.masterArray do 
			(
				if (MatchPattern entry.name pattern:("*" + toolStripSeachTextBox.text + "*")) then
				(
					append data.currentArray entry
				)
			)
		)
		else
		(
			data.currentArray = data.masterArray
		)
		
		case toolStripTXDCombo.Text of
		(
			default:
			(
				data.currentArray = filterByTXD data.currentArray toolStripTXDCombo.Text
			)
			"All":()
		)
		
		case toolStripSizeCombo.Text of
		(
			default:
			(
				data.currentArray = filterBySize data.currentArray toolStripSizeCombo.Text
			)
			"All":()
		)
		
-- 		print data.currentArray
		
		if data.type == "Objects" or data.type == "TXDs" then
		(
			statusLabel.text = data.type + " : " + data.currentArray.count as string + " of " + data.masterArray.count as string
		)
		else
		(
			statusLabel.text = data.type + " Textures : " + data.currentArray.count as string + " of " + data.masterArray.count as string
		)
	),
	
	fn deleteTextureFromObjectAndTXD texture =
	(
		for i = 1 to objectToolStripButton.tag.value.masterArray.count do 
		(
			local item = objectToolStripButton.tag.value.masterArray[i]
			local index = 0
			
			for s = 1 to item.textureArray.count do 
			(
				local objectTexture = item.textureArray[s]
				
				if objectTexture.name == texture.name then
				(
					index = s
				)
			)
			
			if index > 0 then
			(
				deleteItem item.textureArray index
			)
		)
		
		for i = 1 to TXDToolStripButton.tag.value.masterArray.count do 
		(
			local item = TXDToolStripButton.tag.value.masterArray[i]
			local index = 0
			
			for s = 1 to item.textureArray.count do 
			(
				local TXDTexture = item.textureArray[s]
				
				if TXDTexture.name == texture.name then
				(
					index = s
				)
			)
			
			if index > 0 then
			(
				deleteItem item.textureArray index
			)
		)
	),
	
	mapped fn updateObjectsAndTXDs item =
	(
		item.getProperties masterTextureArray
	),
	
	fn refresh =
	(
		mainListView.virtualListSize = 0
		
		objectToolStripButton.tag.value.reset()
		TXDToolStripButton.tag.value.reset()
		diffuseToolStripButton.tag.value.reset()
		normalToolStripButton.tag.value.reset()
		specularToolStripButton.tag.value.reset()
		alphaToolStripButton.tag.value.reset()
		envToolStripButton.tag.value.reset()
		
		count = 0
		
		createProgress "Collecting Bitmaps..."
		bitmapArray = (getClassInstances bitmapTexture)
		assignBitmaps bitmapArray
		progressForm.close()
		bitmapArray = undefined
		
		count = 0
		
		createProgress "Collecting Scene Info..."
		assignSceneObjects objects --objectArray
		progressForm.close()
		
		objectToolStripButton.tag.value.initialise()
		TXDToolStripButton.tag.value.initialise()
		diffuseToolStripButton.tag.value.initialise()
		normalToolStripButton.tag.value.initialise()
		specularToolStripButton.tag.value.initialise()
		alphaToolStripButton.tag.value.initialise()
		envToolStripButton.tag.value.initialise()
		
-- 		mainListView.tag = dotNetMXSValue diffuseToolStripButton.tag.value
		
		updateCurrentArray mainListView.tag.value sortType
		
		mainListView.virtualListSize = mainListView.tag.value.currentArray.count
		
		mainListView.invalidate()
		updateList = true
	),
	
	
	
	
	
	
	
	
	fn dispatchToolStripChannelPressed s e =
	(
		RSL_SceneBrowse.toolStripChannelPressed s e
	),
	
	fn toolStripChannelPressed s e =
	(
		local indexArray = #(0,1,3,4,5,6,7)
		
		for i in indexArray do 
		(
			local control = mainToolStrip.items.item[i]
			
			if s.name != control.name then
			(
				control.tag.value.initialise()
				control.checked = false
			)
		)
		
		mainListView.LargeImageList.images.clear()
		propertiesLabel.text = ""
		propertiesListView.items.clear()
		
		propertyLabel.text = ""
		propertyListView.items.clear()
		
		toolStripSortCombo.Items.Clear()
		toolStripSortCombo.Items.AddRange s.tag.value.sortArray
		
		if (findItem s.tag.value.sortArray toolStripSortCombo.Text ) == 0 then
		(
			toolStripSortCombo.Text = toolStripSortCombo.items.item[0]
		)
		
		if s.name == "Objects" or s.name == "TXDs" then
		(
			mainListView.LargeImageList.imagesize = dotNetObject "System.Drawing.Size" 64 64
		)
		else
		(
			mainListView.LargeImageList.imagesize = dotNetObject "System.Drawing.Size" thumbnailSize thumbnailSize
		)
		
		mainListView.tag = dotNetMXSValue s.tag.value
		
		updateCurrentArray mainListView.tag.value sortType
		
		mainListView.virtualListSize = mainListView.tag.value.currentArray.count
		mainListView.invalidate()
		
		updateList = true
		
		createListViewColumns mainListView
	),
	
	fn dispatchSortComboChanged s e =
	(
		RSL_SceneBrowse.sortComboChanged s e
	),
	
	fn sortComboChanged s e =
	(
		case s.text of
		(
			"Alphabetical":(sortType = "Name")
			"Size":(sortType = "Size")
			"Material Count":(sortType = "Materials")
			"TXD Count":(sortType = "TXDs")
			"Object Count":(sortType = "Objects")
			"Texture Count":(sortType = "Textures")
			"Shared Count":(sortType = "Shared")
		)
		
		updateCurrentArray mainListView.tag.value sortType
		
		updateList = true
		mainListView.invalidate()
	),
	
	fn dispatchThumbnailSizePressed s e =
	(
		RSL_SceneBrowse.thumbnailSizePressed s e
	),
	
	fn thumbnailSizePressed s e =
	(
		local indexArray = #(9,10,11)
		
		for i in indexArray do 
		(
			local control = mainToolStrip.items.item[i]
			
			if s.name != control.name then
			(
				control.checked = false
			)
		)
		
		local type = mainListView.tag.value.type
		
		thumbnailSize = s.tag.value
		
		if type == "Objects" or type == "TXDs" then
		(
		)
		else
		(
			mainListView.LargeImageList.imagesize = dotNetObject "System.Drawing.Size" thumbnailSize thumbnailSize
			mainListView.invalidate()
			
			updateList = true
		)
	),
	
	fn dispatchRefreshPressed s e =
	(
		RSL_SceneBrowse.refreshPressed s e
	),
	
	fn refreshPressed s e =
	(
		refresh()
	),
	
	fn dispatchMainListViewMenuOpening s e =
	(
		RSL_SceneBrowse.mainListViewMenuOpening s e
	),
	
	fn mainListViewMenuOpening s e =
	(
		local type = mainListView.tag.value.type
		
		if type == "Objects" or type == "TXDs" or mainListView.selectedIndices.count == 0 then
		(
			remove.enabled = false
			removeAll.enabled = false
			replaceMenu.enabled = false
		)
		else
		(
			remove.enabled = true
			removeAll.enabled = true
			replaceMenu.enabled = true
		)
	),
	
	fn dispatchDisplayClick s e =
	(
		RSL_SceneBrowse.displayClick s e
	),
	
	fn displayClick s e =
	(
		s.checked = true
		
		case s.name of
		(
			"displayList":
			(
				displayThumbs.checked = false
				
				mainListView.LargeImageList.images.clear()
				mainListView.view = (dotNetClass "System.Windows.Forms.View").Details
				
				updateList = true
				mainListView.invalidate()
				
				createListViewColumns mainListView
			)
			"displayThumbs":
			(
				displayList.checked = false
				
				mainListView.view = (dotNetClass "System.Windows.Forms.View").LargeIcon
				
				updateList = true
				mainListView.invalidate()
			)
		)
	),
	
	fn dispatchRemoveClicked s e =
	(
		RSL_SceneBrowse.removeClicked s e
	),
	
	fn removeClicked s e =
	(
		local data = mainListView.tag.value
		local okToRemove = false
		
		case s.name of
		(
			"remove":
			(
				if mainListView.selectedIndices.count > 0 then
				(
					local index = mainListView.selectedIndices.item[0] + 1
					local item = data.currentArray[index]
					
					okToRemove = queryBox ("Are you sure you want to remove " + item.name + " from the scene?") title:"Warning..."
					
					if okToRemove then
					(
						local mIndex = data.indexOf item.name
						local mItem = data.masterArray[mIndex]
						
						mItem.removeFromMaterials()
						deleteTextureFromObjectAndTXD mItem
						
						deleteItem data.masterArray mIndex
					)
				)
			)
			"removeAll":
			(
				okToRemove = queryBox ("Are you REALLY sure you want to remove all " + data.masterArray.count as string + " " + data.type + " bitmaps from the scene?") title:"Warning..."
				
				if okToRemove then
				(
					for entry in data.masterArray do 
					(
						entry.removeFromMaterials()
						deleteTextureFromObjectAndTXD entry
					)
					
					data.masterArray = #()
				)
			)
		)
		
		if okToRemove then
		(
			updateCurrentArray mainListView.tag.value sortType
			mainListView.virtualListSize = mainListView.tag.value.currentArray.count
			
			updateList = true
			mainListView.invalidate()
		)
	),
	
	fn dispatchReplaceClicked s e =
	(
		RSL_SceneBrowse.replaceClicked s e
	),
	
	fn replaceClicked s e =
	(
		local data = mainListView.tag.value
		local index = mainListView.selectedIndices.item[0] + 1
		
		case s.name of
		(
			"fromBrowser":
			(
				mainListView.Cursor = (dotNetClass "System.Windows.Forms.Cursors").Cross
				
				replaceItem = data.currentArray[index]
			)
			"fromFile":
			(
				local mIndex = data.indexOf data.currentArray[index].name
				local tIndex = findItem masterTextureArray data.masterArray[mIndex]
				
				if (data.masterArray[mIndex].getNewBitmap()) then
				(
					masterTextureArray[tIndex] = data.masterArray[mIndex]
					
					updateObjectsAndTXDs objectToolStripButton.tag.value.masterArray
					updateObjectsAndTXDs TXDToolStripButton.tag.value.masterArray
					
					updateCurrentArray mainListView.tag.value sortType
					mainListView.virtualListSize = mainListView.tag.value.currentArray.count
					
					updateList = true
					mainListView.invalidate()
				)
			)
		)
	),
	
	fn dispatchCreateVirtualItem s e =
	(
		RSL_SceneBrowse.createVirtualItem s e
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
			local item = data.currentArray[(e.itemIndex + 1)]
			
			e.item = newListViewItem item
		)
	),
	
	fn dispatchCacheVirtualItems s e =
	(
		RSL_SceneBrowse.cacheVirtualItems s e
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
			if displayThumbs.checked then
			(
				thumbnailArray = #()
				s.LargeImageList.images.clear()
-- 				gc()
			)
			
			data.first = e.startIndex
			data.listViewCache = #()
			data.listViewCache.count = e.EndIndex - e.StartIndex + 1
			
			for i = 1 to data.listViewCache.count do 
			(
				local index = (i + data.first)
				local item = data.currentArray[index]
				
				data.listViewCache[i] = newListViewItem item
			)
			
			updateList = false
		)
	),
	
	fn dispatchmainListViewClick s e =
	(
		RSL_SceneBrowse.mainListViewClick s e
	),
	
	fn mainListViewClick s e =
	(
		local data = mainListView.tag.value
		
		if mainListView.selectedIndices.count > 0 then
		(
			local index = mainListView.selectedIndices.item[0] + 1
			local item = data.currentArray[index]
			
-- 			item.toString()
			
			if replaceItem != undefined then
			(
				local mrIndex = data.indexOf replaceItem.name
				
				local oldItem = data.masterArray[mrIndex]
				local newItem = data.masterArray[data.indexOf item.name]
				
				local okToReplace = queryBox ("Are you sure you want to replace " + oldItem.name + " with " + newItem.name + "?") title:"Warning..."
				
				if okToReplace then
				(
					oldItem.replaceWith newItem
					
					local tIndex = findItem masterTextureArray oldItem
					
					deleteItem data.masterArray mrIndex
					deleteItem masterTextureArray tIndex
					
					updateObjectsAndTXDs objectToolStripButton.tag.value.masterArray
					updateObjectsAndTXDs TXDToolStripButton.tag.value.masterArray
					
					updateCurrentArray data toolStripSortCombo.Text
					
					mainListView.virtualListSize = data.currentArray.count
					mainListView.invalidate()
					
					updateList = true
				)
				
				mainListView.Cursor = (dotNetClass "System.Windows.Forms.Cursors").Default
				replaceItem = undefined
			)
			else
			(
				local index = mainListView.selectedIndices.item[0] + 1
				local item = data.currentArray[index]
				
				propertiesLabel.text = item.name
				propertiesListView.items.clear()
				propertiesListView.tag = dotNetMXSValue item
				item.toListView propertiesListView
				
				propertyLabel.text = ""
				propertyListView.items.clear()
				propertyListView.columns.clear()
				
				propertiesListView.AutoResizeColumns (dotNetClass "ColumnHeaderAutoResizeStyle").HeaderSize
			)
		)
	),
	
	fn dispatchmainListViewDoubleClick s e =
	(
		RSL_SceneBrowse.mainListViewDoubleClick s e
	),
	
	fn mainListViewDoubleClick s e =
	(
		if mainListView.selectedIndices.count > 0 then
		(
			local index = mainListView.selectedIndices.item[0] + 1
			local data = mainListView.tag.value
			local item = data.currentArray[index]
			
			case (classOf item) of 
			(
				RSL_SceneBrowseObject:
				(
					prepareForSelection item.node
					
					select item.node
					
					max zoomext sel
				)
				RSL_SceneBrowseTXD:
				(
					prepareForSelection item.objectArray
					
					select item.objectArray
					
					max zoomext sel
				)
				RSL_SceneBrowseBitmap:
				(
					if (doesFileExist item.filename) then
					(
						display item.map.bitmap
					)
				)
			)
		)
	),
	
	fn dispatchmainListViewColumnClick s e =
	(
		RSL_SceneBrowse.mainListViewColumnClick s e
	),
	
	fn mainListViewColumnClick s e =
	(
		local index = e.column
		
		sortType = mainListView.columns.item[index].text
		
		updateCurrentArray mainListView.tag.value sortType
		
		updateList = true
		mainListView.invalidate()
	),
	
	fn dispatchPropertiesListViewClick s e =
	(
		RSL_SceneBrowse.propertiesListViewClick s e
	),
	
	fn propertiesListViewClick s e =
	(
		if s.selectedItems.count == 1 then
		(
			local listViewItem = s.selectedItems.item[0]
			
			if listViewItem.tag != undefined then
			(
				local type = mainListView.tag.value.type
				
				propertyLabel.text = listViewItem.text
				populatePropertyListView type listViewItem.tag.value
				
				createPropertyColumns type listViewItem
			)
			else
			(
				propertyLabel.text = ""
				propertyListView.items.clear()
				propertyListView.columns.clear()
			)
		)
	),
	
	fn dispatchPropertyListViewDoubleClick s e =
	(
		RSL_SceneBrowse.propertyListViewDoubleClick s e
	),
	
	fn propertyListViewDoubleClick s e =
	(
		if propertyListView.selectedItems.count == 1 then
		(
			local item = propertyListView.selectedItems.item[0]
			local data = item.tag.value
			
			case (classOf data) of
			(
				default:(format "Unknow Data Class: %\n" (classOf data))
				DataPair:
				(
					prepareForSelection data.node
					
					select data.node
					
					max zoomext sel
					
					try
					(
						data.node.selectedFaces = data.faces
						
						subObjectLevel = 4
					)
					catch()
				)
				Rage_Shader:
				(
					meditMaterials[activeMeditSlot] = data
				)
			)
		)
	),
	
	fn dispatchFilterChanged s e =
	(
		RSL_SceneBrowse.filterChanged s e
	),
	
	fn filterChanged s e =
	(
		updateCurrentArray mainListView.tag.value sortType
		mainListView.virtualListSize = mainListView.tag.value.currentArray.count
		
		updateList = true
		mainListView.invalidate()
	),
	
	fn dispatchOnFormClosing s e =
	(
		RSL_SceneBrowse.onFormClosing s e
	),
	
	fn onFormClosing s e =
	(
		RSL_INIOps.writeLocalConfigINIDotNetForm sceneBrowseForm localConfigINI
		
		gc()
	),
	
	fn createForm =
	(
		clearListener()
		
		(DotNetClass "System.Windows.Forms.Application").EnableVisualStyles()
		
		sceneBrowseForm = RS_dotNetUI.maxForm "sceneBrowseForm" text:"Scene Browser V2.0" size:[768,768] min:[256,256] borderStyle:RS_dotNetPreset.FB_Sizable --ToolWindow
		sceneBrowseForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		sceneBrowseForm.icon = RS_dotNetObject.iconObject (RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/TextureBrowseIconRS.ico")
		dotnet.addEventHandler sceneBrowseForm "FormClosing" dispatchOnFormClosing
		
		objectToolStripButton = RS_dotNetUI.toolStripButton "Objects" CheckOnClick:true
		objectToolStripButton.image = RS_dotNetObject.ImageObject (RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/texturebrowseiconobject.png")
		objectToolStripButton.ImageScaling = (dotNetClass "System.Windows.Forms.ToolStripItemImageScaling").None
		objectToolStripButton.ToolTipText = "Switch to Scene Objects"
		objectToolStripButton.tag = dotNetMXSValue (RSL_sceneBrowseData type:"Objects" masterArray:#()currentArray:#() sortArray:objectSortArray)
		dotnet.addEventHandler objectToolStripButton "Click" dispatchToolStripChannelPressed
		
		TXDToolStripButton = RS_dotNetUI.toolStripButton "TXDs" CheckOnClick:true
		TXDToolStripButton.image = RS_dotNetObject.ImageObject (RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/texturebrowseicontxd.png")
		TXDToolStripButton.ImageScaling = (dotNetClass "System.Windows.Forms.ToolStripItemImageScaling").None
		TXDToolStripButton.ToolTipText = "Switch to Scene TXDs"
		TXDToolStripButton.tag = dotNetMXSValue (RSL_sceneBrowseData type:"TXDs" masterArray:#() currentArray:#() sortArray:TXDSortArray)
		dotnet.addEventHandler TXDToolStripButton "Click" dispatchToolStripChannelPressed
		
		diffuseToolStripButton = RS_dotNetUI.toolStripButton "Diffuse" CheckOnClick:true
		diffuseToolStripButton.image = RS_dotNetObject.ImageObject (RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/texturebrowseicondiffuse.png")
		diffuseToolStripButton.ImageScaling = (dotNetClass "System.Windows.Forms.ToolStripItemImageScaling").None
		diffuseToolStripButton.ToolTipText = "Switch to Diffuse Textures"
		diffuseToolStripButton.checked = true
		diffuseToolStripButton.tag = dotNetMXSValue (RSL_sceneBrowseData type:"Diffuse" masterArray:#()currentArray:#() sortArray:textureSortArray)
		dotnet.addEventHandler diffuseToolStripButton "Click" dispatchToolStripChannelPressed
		
		normalToolStripButton = RS_dotNetUI.toolStripButton "Normal" CheckOnClick:true
		normalToolStripButton.image = RS_dotNetObject.ImageObject (RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/texturebrowseiconnormal.png")
		normalToolStripButton.ImageScaling = (dotNetClass "System.Windows.Forms.ToolStripItemImageScaling").None
		normalToolStripButton.ToolTipText = "Switch to Normal Textures"
		normalToolStripButton.tag = dotNetMXSValue (RSL_sceneBrowseData type:"Normal" masterArray:#()currentArray:#() sortArray:textureSortArray)
		dotnet.addEventHandler normalToolStripButton "Click" dispatchToolStripChannelPressed
		
		specularToolStripButton = RS_dotNetUI.toolStripButton "Specular" CheckOnClick:true
		specularToolStripButton.image = RS_dotNetObject.ImageObject (RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/texturebrowseiconspecular.png")
		specularToolStripButton.ImageScaling = (dotNetClass "System.Windows.Forms.ToolStripItemImageScaling").None
		specularToolStripButton.ToolTipText = "Switch to Specular Textures"
		specularToolStripButton.tag = dotNetMXSValue (RSL_sceneBrowseData type:"Specular" masterArray:#()currentArray:#() sortArray:textureSortArray)
		dotnet.addEventHandler specularToolStripButton "Click" dispatchToolStripChannelPressed
		
		alphaToolStripButton = RS_dotNetUI.toolStripButton "Alpha" CheckOnClick:true
		alphaToolStripButton.image = RS_dotNetObject.ImageObject (RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/texturebrowseiconalpha.png")
		alphaToolStripButton.ImageScaling = (dotNetClass "System.Windows.Forms.ToolStripItemImageScaling").None
		alphaToolStripButton.ToolTipText = "Switch to Alpha Textures"
		alphaToolStripButton.tag = dotNetMXSValue (RSL_sceneBrowseData type:"Alpha" masterArray:#()currentArray:#() sortArray:textureSortArray)
		dotnet.addEventHandler alphaToolStripButton "Click" dispatchToolStripChannelPressed
		
		envToolStripButton = RS_dotNetUI.toolStripButton "Environment" CheckOnClick:true
		envToolStripButton.image = RS_dotNetObject.ImageObject (RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/texturebrowseiconenv.png")
		envToolStripButton.ImageScaling = (dotNetClass "System.Windows.Forms.ToolStripItemImageScaling").None
		envToolStripButton.ToolTipText = "Switch to Environment Textures"
		envToolStripButton.tag = dotNetMXSValue (RSL_sceneBrowseData type:"Environment" masterArray:#()currentArray:#() sortArray:textureSortArray)
		dotnet.addEventHandler envToolStripButton "Click" dispatchToolStripChannelPressed
		
		toolStripSortLabel = dotNetObject "ToolStripLabel"
		toolStripSortLabel.Text = "Sort By:"
		toolStripSortLabel.backColor = RS_dotNetClass.systemColourClass.control
		
		toolStripSortCombo = RS_dotNetUI.ToolStripCombo "toolStripSortCombo" text:"Aphabetical"
		toolStripSortCombo.FlatStyle = RS_dotNetPreset.FS_System
		toolStripSortCombo.AutoSize = false
		toolStripSortCombo.width = 160
		toolStripSortCombo.Items.AddRange textureSortArray
		dotnet.addEventHandler toolStripSortCombo "SelectedIndexChanged" dispatchSortComboChanged
		
		smallToolStripButton = RS_dotNetUI.toolStripButton "smallToolStripButton" CheckOnClick:true
		smallToolStripButton.image = RS_dotNetObject.ImageObject (RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/texturebrowseiconsmall.png")
		smallToolStripButton.ImageScaling = (dotNetClass "System.Windows.Forms.ToolStripItemImageScaling").None
		smallToolStripButton.ToolTipText = "Switch to 64 x 64 thumbnails"
		smallToolStripButton.tag = dotNetMXSValue 64
		dotnet.addEventHandler smallToolStripButton "Click" dispatchThumbnailSizePressed
		
		mediumToolStripButton = RS_dotNetUI.toolStripButton "mediumToolStripButton" CheckOnClick:true
		mediumToolStripButton.image = RS_dotNetObject.ImageObject (RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/texturebrowseiconmedium.png")
		mediumToolStripButton.ImageScaling = (dotNetClass "System.Windows.Forms.ToolStripItemImageScaling").None
		mediumToolStripButton.ToolTipText = "Switch to 128 x 128 thumbnails"
		mediumToolStripButton.tag = dotNetMXSValue 128
		dotnet.addEventHandler mediumToolStripButton "Click" dispatchThumbnailSizePressed
		
		largeToolStripButton = RS_dotNetUI.toolStripButton "largeToolStripButton" CheckOnClick:true
		largeToolStripButton.image = RS_dotNetObject.ImageObject (RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/texturebrowseicondiffuse.png")
		largeToolStripButton.ImageScaling = (dotNetClass "System.Windows.Forms.ToolStripItemImageScaling").None
		largeToolStripButton.ToolTipText = "Switch to 256 x 256 thumbnails"
		largeToolStripButton.tag = dotNetMXSValue 256
		largeToolStripButton.checked = true
		dotnet.addEventHandler largeToolStripButton "Click" dispatchThumbnailSizePressed
		
		refreshToolStripButton = RS_dotNetUI.toolStripButton "refreshToolStripButton" text:"Refresh" CheckOnClick:false
		refreshToolStripButton.ToolTipText = "Refreshes all the lists"
		dotnet.addEventHandler refreshToolStripButton "Click" dispatchRefreshPressed
		
		mainToolStrip = RS_dotNetUI.ToolStrip "mainToolStrip" dockStyle:RS_dotNetPreset.DS_Fill
		mainToolStrip.GripStyle = (dotNetClass "System.Windows.Forms.ToolStripGripStyle").Hidden
		mainToolStrip.ImageScalingSize = dotNetObject "System.Drawing.Size" 32 32
		mainToolStrip.Items.AddRange #(objectToolStripButton, TXDToolStripButton, (RS_dotNetUI.separator()), diffuseToolStripButton, normalToolStripButton, specularToolStripButton, \
																												alphaToolStripButton, envToolStripButton, (RS_dotNetUI.separator()), smallToolStripButton, mediumToolStripButton, \
																												largeToolStripButton, (RS_dotNetUI.separator()), toolStripSortCombo, (RS_dotNetUI.separator()), refreshToolStripButton)
		
		displayList = RS_dotNetUI.ToolStripMenuItem "displayList" text:"List"
		dotnet.addEventHandler displayList "Click" dispatchDisplayClick
		
		displayThumbs = RS_dotNetUI.ToolStripMenuItem "displayThumbs" text:"Thumbnails"
		displayThumbs.checked = true
		dotnet.addEventHandler displayThumbs "Click" dispatchDisplayClick
		
		displayMenu = RS_dotNetUI.ToolStripMenuItem "displayMenu" text:"Display..."
		displayMenu.DropDownItems.AddRange #(displayList, displayThumbs)
		
		remove = RS_dotNetUI.ToolStripMenuItem "remove" text:"Remove"
		dotnet.addEventHandler remove "Click" dispatchRemoveClicked
		
		removeAll = RS_dotNetUI.ToolStripMenuItem "removeAll" text:"Remove All"
		dotnet.addEventHandler removeAll "Click" dispatchRemoveClicked
		
		fromBrowser = RS_dotNetUI.ToolStripMenuItem "fromBrowser" text:"From Browser..."
		dotnet.addEventHandler fromBrowser "Click" dispatchReplaceClicked
		
		fromFile = RS_dotNetUI.ToolStripMenuItem "fromFile" text:"From File..."
		dotnet.addEventHandler fromFile "Click" dispatchReplaceClicked
		
		replaceMenu = RS_dotNetUI.ToolStripMenuItem "replaceMenu" text:"Replace..."
		replaceMenu.DropDownItems.AddRange #(fromBrowser, fromFile)
		
		mainListViewRickClick = RS_dotNetUI.ContextMenuStrip "mainListViewRickClick" items:#(displayMenu, (RS_dotNetUI.separator()), remove, removeAll, (RS_dotNetUI.separator()), \
																															replaceMenu)
		dotNet.addEventHandler mainListViewRickClick "Opening" dispatchMainListViewMenuOpening
		
		mainListView = RS_dotNetUI.listView "mainListView" dockStyle:RS_dotNetPreset.DS_Fill
		mainListView.view = (dotNetClass "System.Windows.Forms.View").LargeIcon --List --Details
-- 		mainListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
		mainListView.HideSelection = false
		mainListView.scrollable = true
		mainListView.fullRowSelect = true
		mainListView.virtualMode = true
		mainListView.backColor = RS_dotNetPreset.controlColour_Medium
-- 		mainListView.smallImageList = RS_dotNetObject.imageListObject #(objectIcon, TXDIcon) imageSize:[64,64]
		mainListView.ContextMenuStrip = mainListViewRickClick
-- 		mainListView.columns.add "Library Materials" 128
-- 		mainListView.virtualListSize = libraryArray[i].library.count
		
		local cDepth = dotNetClass "ColorDepth"
		local imageList = dotNetObject "System.Windows.Forms.ImageList"
		local largeImageSize = dotNetObject "System.Drawing.Size" 256 256
		
		imageList.imagesize = largeImageSize
		imageList.ColorDepth = cDepth.Depth32Bit
		
		mainListView.LargeImageList = imageList
		
		dotNet.addEventHandler mainListView "RetrieveVirtualItem" dispatchCreateVirtualItem
		dotNet.addEventHandler mainListView "CacheVirtualItems" dispatchCacheVirtualItems
		dotnet.addEventHandler mainListView "click" dispatchmainListViewClick --SelectedIndexChanged
		dotnet.addEventHandler mainListView "DoubleClick" dispatchmainListViewDoubleClick
		dotnet.addEventHandler mainListView "ColumnClick" dispatchmainListViewColumnClick
		
		propertiesLabel = RS_dotNetUI.Label "propertiesLabel" text:(toUpper "") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill 
		propertiesLabel.font = dotNetObject "System.Drawing.Font" "Trebuchet MS" 10 RS_dotNetClass.fontStyleClass.Bold
		
		propertiesListView = RS_dotNetUI.listView "propertiesListView" dockStyle:RS_dotNetPreset.DS_Fill
		propertiesListView.view = (dotNetClass "System.Windows.Forms.View").Details --List --Details
		propertiesListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").None
		propertiesListView.HideSelection = false
		propertiesListView.scrollable = true
		propertiesListView.fullRowSelect = true
		propertiesListView.backColor = RS_dotNetPreset.controlColour_Medium
		propertiesListView.columns.add "Property" -1
		propertiesListView.columns.add "Value" -1
		propertiesListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None
		propertiesListView.font = dotNetObject "System.Drawing.Font" "Trebuchet MS" 8 RS_dotNetClass.fontStyleClass.Bold
		dotnet.addEventHandler propertiesListView "click" dispatchPropertiesListViewClick
		
		propertiesTable = RS_dotNetUI.tableLayout "propertiesTable" text:"mainTable" collumns:#((dataPair type:"Percent" value:50)) \
																	rows:#((dataPair type:"Absolute" value:24), (dataPair type:"Percent" value:50)) \
																	dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
		propertiesTable.BackColor = RS_dotNetPreset.controlColour_Light
		
		propertiesTable.controls.add propertiesLabel 0 0
		propertiesTable.controls.add propertiesListView 0 1
		
		propertyLabel = RS_dotNetUI.Label "propertyLabel" text:(toUpper "") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill 
		propertyLabel.font = dotNetObject "System.Drawing.Font" "Trebuchet MS" 10 RS_dotNetClass.fontStyleClass.Bold
		
		propertyListView = RS_dotNetUI.listView "propertyListView" dockStyle:RS_dotNetPreset.DS_Fill
		propertyListView.view = (dotNetClass "System.Windows.Forms.View").Details --List --Details
		propertyListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").None
		propertyListView.HideSelection = false
		propertyListView.scrollable = true
		propertyListView.fullRowSelect = true
		propertyListView.backColor = RS_dotNetPreset.controlColour_Medium
-- 		propertyListView.columns.add "Property" -1
-- 		propertyListView.columns.add "Value" -1
-- 		propertyListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None
		propertyListView.font = dotNetObject "System.Drawing.Font" "Trebuchet MS" 8 RS_dotNetClass.fontStyleClass.Bold
		dotnet.addEventHandler propertyListView "mouseDoubleClick" dispatchPropertyListViewDoubleClick
		
		propertyTable = RS_dotNetUI.tableLayout "propertyTable" text:"mainTable" collumns:#((dataPair type:"Percent" value:50)) \
																	rows:#((dataPair type:"Absolute" value:24), (dataPair type:"Percent" value:50)) \
																	dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
		propertyTable.BackColor = RS_dotNetPreset.controlColour_Light
		
		propertyTable.controls.add propertyLabel 0 0
		propertyTable.controls.add propertyListView 0 1
		
		propertiesSplitContainer = RS_dotNetUI.SplitContainer "mainSplitContainer" borderStyle:RS_dotNetPreset.BS_Fixed3D dockStyle:RS_dotNetPreset.DS_Fill 
		propertiesSplitContainer.Orientation = (dotNetClass "System.Windows.Forms.Orientation").Horizontal
		propertiesSplitContainer.SplitterWidth = 6
		
		propertiesSplitContainer.Panel1.Controls.Add propertiesTable
		propertiesSplitContainer.Panel2.Controls.Add propertyTable
		
		mainSplitContainer = RS_dotNetUI.SplitContainer "mainSplitContainer" borderStyle:RS_dotNetPreset.BS_Fixed3D dockStyle:RS_dotNetPreset.DS_Fill 
-- 		dotnet.addEventHandler mainSplitContainer "splitterMoved" dispatchSplitterMoved
		mainSplitContainer.SplitterWidth = 6
		
		mainSplitContainer.Panel1.Controls.Add mainListView
		mainSplitContainer.Panel2.Controls.Add propertiesSplitContainer
		
		toolStripSearchLabel = dotNetObject "ToolStripLabel"
		toolStripSearchLabel.Text = "Search For..."
		toolStripSearchLabel.backColor = RS_dotNetClass.systemColourClass.control
		
		toolStripSeachTextBox = dotNetObject "ToolStripTextBox"
		toolStripSeachTextBox.name = "toolStripSeachTextBox"
		toolStripSeachTextBox.AutoSize = false
		toolStripSeachTextBox.width = 160
		dotnet.addEventHandler toolStripSeachTextBox "TextChanged" dispatchFilterChanged
		
		toolStripTXDLabel = dotNetObject "ToolStripLabel"
		toolStripTXDLabel.Text = "TXD:"
		toolStripTXDLabel.backColor = RS_dotNetClass.systemColourClass.control
		
		toolStripTXDCombo = RS_dotNetUI.ToolStripCombo "toolStripTXDCombo" text:"All"
		toolStripTXDCombo.FlatStyle = RS_dotNetPreset.FS_System
		toolStripTXDCombo.AutoSize = false
		toolStripTXDCombo.width = 160
		toolStripTXDCombo.Items.Add "All"
		dotnet.addEventHandler toolStripTXDCombo "SelectedIndexChanged" dispatchFilterChanged
		
		toolStripSizeLabel = dotNetObject "ToolStripLabel"
		toolStripSizeLabel.Text = "Size:"
		toolStripSizeLabel.backColor = RS_dotNetClass.systemColourClass.control
		
		toolStripSizeCombo = RS_dotNetUI.ToolStripCombo "toolStripSizeCombo" text:"All"
		toolStripSizeCombo.FlatStyle = RS_dotNetPreset.FS_System
		toolStripSizeCombo.AutoSize = false
		toolStripSizeCombo.width = 160
		dotnet.addEventHandler toolStripSizeCombo "SelectedIndexChanged" dispatchFilterChanged
		
		filterToolStrip = RS_dotNetUI.ToolStrip "filterToolStrip" dockStyle:RS_dotNetPreset.DS_Fill
		filterToolStrip.GripStyle = (dotNetClass "System.Windows.Forms.ToolStripGripStyle").Hidden
		filterToolStrip.Items.AddRange #(toolStripSearchLabel, toolStripSeachTextBox, toolStripTXDLabel, toolStripTXDCombo, toolStripSizeLabel, toolStripSizeCombo)
		
		statusLabel = dotNetObject "ToolStripStatusLabel"
		statusLabel.Text = "Loading Unique Textures..."
		statusLabel.backColor = RS_dotNetClass.systemColourClass.control
		
		mainStatusStrip = dotNetObject "StatusStrip"
-- 		mainStatusStrip.Name = "mainStatusStrip"
-- 		mainStatusStrip.Text = ("R* Scene Texture Browser")
		mainStatusStrip.Items.AddRange #(statusLabel)
		
		mainTable = RS_dotNetUI.tableLayout "mainTable" text:"mainTable" collumns:#((dataPair type:"Percent" value:50)) \
															dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
		mainTable.BackColor = RS_dotNetPreset.controlColour_Medium
		
		mainTable.RowCount = 4
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute"38)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "percent" 50)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
-- 		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		
		mainTable.controls.add mainToolStrip 0 0
		mainTable.controls.add mainSplitContainer 0 1
		mainTable.controls.add filterToolStrip 0 2
		mainTable.controls.add mainStatusStrip 0 3
		
		sceneBrowseForm.controls.add mainTable
		
		createProgress "Collecting Bitmaps..."
		bitmapArray = (getClassInstances bitmapTexture)
		assignBitmaps bitmapArray
		progressForm.close()
		bitmapArray = undefined
		
		count = 0
		
		createProgress "Collecting Scene Info..."
		assignSceneObjects objects --objectArray
		progressForm.close()
		
		objectToolStripButton.tag.value.initialise()
		TXDToolStripButton.tag.value.initialise()
		diffuseToolStripButton.tag.value.initialise()
		normalToolStripButton.tag.value.initialise()
		specularToolStripButton.tag.value.initialise()
		alphaToolStripButton.tag.value.initialise()
		envToolStripButton.tag.value.initialise()
		
		sort sizeArray
		toolStripSizeCombo.Items.AddRange sizeArray
		
-- 		qSort diffuseToolStripButton.tag.value.currentArray sortAlphabetical
		
		mainListView.tag = dotNetMXSValue diffuseToolStripButton.tag.value
		
		updateCurrentArray mainListView.tag.value sortType
		
		mainListView.virtualListSize = mainListView.tag.value.currentArray.count
		
		mainListView.invalidate()
		updateList = true
		
-- 		statusLabel.text = "Diffuse Textures : " + diffuseToolStripButton.tag.value.currentArray.count as string + " of " + diffuseToolStripButton.tag.value.masterArray.count as string
		
		RSL_INIOps.readLocalConfigINIDotNetForm sceneBrowseForm localConfigINI
		mainSplitContainer.SplitterDistance = sceneBrowseForm.width - 240
		propertiesSplitContainer.SplitterDistance = 240
		
		sceneBrowseForm.showModeless()
	)
)

if RSL_SceneBrowse != undefined then
(
	RSL_SceneBrowse.sceneBrowseForm.Close()
	
)

RSL_SceneBrowse = RSL_SceneBrowser2()
RSL_SceneBrowse.createForm()