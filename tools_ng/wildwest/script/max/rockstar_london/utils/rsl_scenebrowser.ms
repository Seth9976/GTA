--=-=-=-=-=-=-=-=-=-=-=-=-= fileIns =-=-=-=-=-=-=-=-=-=-=-=-=--
-- fileIn (scriptsPath + "RSV\\RSV_PropDictionary\\RSV_PropDictionaryOps.ms") -- load in RSLDN_propDictionaryOps stuct
fileIn (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\Utils\\RSL_reporter.ms")

--=-=-=-=-=-=-=-=-=-=-=-=-= Globals =-=-=-=-=-=-=-=-=-=-=-=-=--
global init_RSL_sceneBrowser

--=-=-=-=-=-=-=-=-=-=-=-=-= Structs =-=-=-=-=-=-=-=-=-=-=-=-=--
struct RSL_textureEntry
(
	texture,
	oldTexture,
	TXDArray,
	materialArray,
	objectArray
)

struct RSL_sceneBrowser
(
	--=-=-=-=-=-=-=-=-=-=-=-=-= struct instances =-=-=-=-=-=-=-=-=-=-=-=-=--
-- 	dictionaryOps = RSLDN_propDictionaryOps(),
	reporterOps = RSL_reporter(),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= general variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	illegalMaterials = false,
	bitmapArray,
	ObjectImageList = dotNetObject "System.Windows.Forms.ImageList",
	TXDImageList = dotNetObject "System.Windows.Forms.ImageList",
	DiffuseImageList = dotNetObject "System.Windows.Forms.ImageList",
	NormalImageList = dotNetObject "System.Windows.Forms.ImageList",
	SpecularImageList = dotNetObject "System.Windows.Forms.ImageList",
	AlphaImageList = dotNetObject "System.Windows.Forms.ImageList",
	ENVImageList = dotNetObject "System.Windows.Forms.ImageList",
	currentListItem,replaced,currentProperty,currentSubProperty,
	mode = "diffuse",
	lastString,
	mouseDown = false,
	newPanelPos,mousePos,oldPos,
	debugCount = 0,
	progressCount = 0,
	arrayCount = 0,
	mapDisplay = undefined,
	missingImage = RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\images\\TextureBrowseMissingImage.png",
	wrongBitDepth = RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\images\\TextureBrowseWrongBitDepth.png",
	totalTextureMemory = 0,
	dock = "none",
	noneAtAll = false,
	--=-=-=-=-=-=-=-=-=-=-=-=-= array variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	textureArray = #(#(),#(),#(),#(),#()),
	textureMaterials = #(),
	materialsToProcess = #(),
	DiffuseListArray = #(),
	NormalListArray = #(),
	SpecularListArray = #(),
	AlphaListArray = #(),
	ENVListArray = #(),
	objectListArray = #(),
	TXDListArray = #(),
	filterArray = #(),
	TXDArray = #(),
	SizeArray = #(),
	iconArray = getFiles (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\images\\TextureBrowseIcon*"),
	shaderList = for shader in (getFiles (project.shaders +"\\db\\*.sps")) collect (filenameFromPath shader),
	
	objectSortArray = #("Aphabetical","Texture Count","Material Count"),
	TXDSortArray = #("Aphabetical","Texture Count","Shared Count","Object Count","Memory"),
	textureSortArray = #("Aphabetical","Size","Material Count","TXD Count","Object Count"),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= path variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	thumbnailPath =  rsConfig.toolsroot + "\\"+ project.name +"_Art\\localDB\\Thumbs_props\\",
	globalINIfile =  rsConfig.toolsroot + "\\tools\\dcc\\current\\max2009\\tex2col\\global.ini",
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= dotNet control variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	sceneBrowser,textureListView,processForm,progress1,statusLabel,
	toolStripObjectButton,toolStripTXDButton,
	toolStripDiffuseButton,toolStripNormalButton,toolStripSpecularButton,toolStripAlphaButton,toolStripENVButton,
	toolStripSeachTextBox,toolStripTXDDisplay,toolStripSizeDisplay,toolStripSortDisplay,
	textureMenuItem,imagesMenuItem,
	propertiesPanel,propertiesTableLayout,propertiesLabel,propertiesListView,
	propertyListView,propertyItemLabel,
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= preset colours =-=-=-=-=-=-=-=-=-=-=-=-=--
	controlColour = (dotNetClass "System.Drawing.Color").Gainsboro,
	controlColour_dark2 = (dotNetClass"System.Drawing.SystemColors").ControlDarkDark,
	controlColour_dark1 = (dotNetClass"System.Drawing.Color").Silver,
	
	warningColour = (dotNetClass"System.Drawing.Color").fromARGB 226 167 98,
	errorColour = (dotNetClass"System.Drawing.Color").fromARGB 226 98 98,
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= dotNet UI presets =-=-=-=-=-=-=-=-=-=-=-=-=--
	dockStyle = dotNetClass "System.Windows.Forms.DockStyle",
	formBorderStyle = dotNetClass "System.Windows.Forms.FormBorderStyle",
	columnStyle = dotNetClass "System.Windows.Forms.ColumnStyle",
	FlatStyle = dotNetClass "System.Windows.Forms.FlatStyle",
	sizeType = dotNetClass "System.Windows.Forms.SizeType",
	FontLarge = dotNetObject "System.Drawing.Font" "Trebuchet MS" 12 (dotNetClass "System.Drawing.FontStyle").bold,
	FontMedium = dotNetObject "System.Drawing.Font" "Trebuchet MS" 8.0 (dotNetClass "System.Drawing.FontStyle").bold,
	FontStandard = dotNetObject "System.Drawing.Font" "Trebuchet MS" 8.0 (dotNetClass "System.Drawing.FontStyle").Regular,
	FontSmall = dotNetObject "System.Drawing.Font" "Trebuchet MS" 6.5 (dotNetClass "System.Drawing.FontStyle").Regular,	
	
	fn loadProgress =
	(
		processForm = dotNetObject "MaxCustomControls.MaxForm"
		
		processForm.Size = dotNetObject "System.Drawing.Size" 256 64
		processForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").CenterScreen
		processForm.FormBorderStyle = (dotNetClass "System.Windows.Forms.FormBorderStyle").FixedToolWindow
		processForm.Name = "loadDictionaries"
		processForm.Text = ("Loading Dictionaries")
		processForm.ShowInTaskbar = False
		processForm.UseWaitCursor = true
		
		progress1 = dotNetObject "progressBar"
		progress1.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		progress1.Style = (dotNetClass "System.Windows.Forms.ProgressBarStyle").Continuous
		progress1.BackColor = controlColour_dark2
		progress1.ForeColor = (DotNetClass "System.Drawing.Color").YellowGreen
		progress1.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		
		processForm.Controls.Add progress1
		
		processForm.ShowModeless()
		
		progress1.Value = 0.0
		
	),
	
	fn createImageList imageArray size:[64,32]=
	(
		local tColour = dotNetClass "System.Drawing.Color"
		local cDepth = dotNetClass "ColorDepth"
		local ImageList = dotNetObject "System.Windows.Forms.ImageList"
		local ImageSize = dotNetObject "System.Drawing.Size" size.x size.y
		local col = color 197 197 197
		
		ImageList.imagesize = ImageSize
		ImageList.ColorDepth = cDepth.Depth32Bit
		ImageList.transparentColor = tColour.fromARGB col.r col.g col.b
		
		for texture in imageArray do
		(
			local imageClass = dotNetClass "System.Drawing.Image"
			local temp = imageClass.FromFile texture
			
			ImageList.images.add (dotNetObject "System.Drawing.Bitmap" temp)
			
			temp.Dispose()
			temp = undefined
		)
		ImageList
	),
	
	fn capitaliseFirst string =
	(
		local result = toUpper string[1]
		
		result += subString string 2 string.count
		result
	),
	
	fn convertPathTo path type:undefined =
	(
		local result = undefined
		local project = matchPattern path pattern:".\\*"
		
		if project then
		(
			result = substituteString path ".\\" ( rsConfig.toolsroot + "\\")
		)
		else
		(
			result = substituteString path ( rsConfig.toolsroot + "\\") ".\\"
		)
		result
	),
	
	fn getBitDepth bitmap =
	(
		local info = getBitmapInfo bitmap
		local RGBbits = info[5]
		local Alphabits = info[6]
		
		local result = (RGBbits * 3) + Alphabits
	),
	
	fn findMapByFile rageShader file =
	(
		local result = undefined
		local count = getNumSubTexmaps rageShader
		
		if (classOf file) == string then
		(
			for i = 1 to count do
			(
				local map = (getSubTexmap rageShader i)
				--print map.filename
				if (classOf map) == bitmapTexture then
				(
					if map != undefined and map.filename != undefined then
					(
						
						map.filename = substituteString map.filename rsConfig.toolsroot "."
						
						if map.filename == (substituteString file rsConfig.toolsroot ".") then result = map
					)
				)
			)
		)
		result
	),
	
-- 	fn collectRageShaderTextures rageShader =
-- 	(
-- 		local outArray = #(#(),#(),#(),#(),#())
-- 		if (classOf rageShader) == Rage_Shader then
-- 		(
-- 			local count = RstGetVariableCount rageShader
-- 			local isAlphaShader = RstGetIsAlphaShader rageShader
-- 			
-- 			local textureCount = 0
-- 			for i = 1 to count where (matchPattern (RstGetVariableType rageShader i) pattern:"texmap") do textureCount += 1
-- 			
-- 			for i = 1 to count do
-- 			(
-- 				local name = (RstGetVariableName rageShader i)
-- 				local variable = (RstGetVariable rageShader i)
-- 				local map = (findMapByFile rageShader variable)
-- 				
-- 				if map != undefined then
-- 				(
-- 					case name of
-- 					(
-- 						default:()--print name
-- 						"Diffuse Texture":
-- 						(
-- 							append outArray[1] map
-- 							
-- 							if isAlphaShader then
-- 							(
-- 								local alphaMap = (getSubTexmap rageShader (textureCount + i))
-- 								
-- 								if alphaMap != undefined then append outArray[4] alphaMap
-- 							)
-- 						)
-- 						"Diffuse 1":append outArray[1] map
-- 						"Diffuse 2":append outArray[1] map
-- 						"Diffuse 3":append outArray[1] map
-- 						"Diffuse 4":append outArray[1] map
-- 						"Diffuse 5":append outArray[1] map
-- 						"Diffuse 6":append outArray[1] map
-- 						"Diffuse 7":append outArray[1] map
-- 						"Diffuse 8":append outArray[1] map
-- 						"Bump Texture":append outArray[2] map
-- 						"Bump 1":append outArray[2] map
-- 						"Bump 2":append outArray[2] map
-- 						"Bump 3":append outArray[2] map
-- 						"Bump 4":append outArray[2] map
-- 						"Bump 5":append outArray[2] map
-- 						"Bump 6":append outArray[2] map
-- 						"Bump 7":append outArray[2] map
-- 						"Bump 8":append outArray[2] map
-- 						"Specular Texture":
-- 						(
-- 							append outArray[3] map
-- 						)
-- 						"Environment Texture":
-- 						(
-- 							append outArray[5] map
-- 						)
-- 					)
-- 				)
-- 			)
-- 		)
-- 		outArray
-- 	),
	
-- 	fn collectStandardTextures material =
-- 	(
-- 		local outArray = #(#(),#(),#(),#(),#())
-- 		
-- 		local diffuseTexture = material.diffuseMap
-- 			
-- 		if diffuseTexture != undefined and (classOf diffuseTexture) == Bitmaptexture then
-- 		(		
-- 			append outArray[1] diffuseTexture
-- 		)
-- 		
-- 		local normalTexture = material.bumpMap
-- 		if (classOf normalTexture) == Normal_Bump then normalTexture = material.bumpMap.normal_map
-- 		
-- 		if normalTexture != undefined and (classOf normalTexture) == Bitmaptexture then
-- 		(
-- 			append outArray[2] normalTexture
-- 		)
-- 		
-- 		local specularTexture = material.specularLevelMap
-- 			
-- 		if specularTexture != undefined and (classOf specularTexture) == Bitmaptexture then
-- 		(
-- 			append outArray[3] specularTexture
-- 		)
-- 		
-- 		local opacityMap = material.opacityMap
-- 		
-- 		if opacityMap != undefined and (classOf opacityMap) == Bitmaptexture then
-- 		(
-- 			append outArray[4] opacityMap
-- 		)
-- 		
-- 		local reflectionMap = material.reflectionMap
-- 		
-- 		if reflectionMap != undefined and (classOf reflectionMap) == Bitmaptexture then
-- 		(
-- 			append outArray[5] reflectionMap
-- 		)
-- 		
-- 		outArray
-- 	),
	
--  	fn collectDirectXTextures DX9Shader =
-- 	(
-- 		local result = #()
-- 		local shader = (getFilenameFile DX9Shader.effectFilename)
-- 		local count = DX9Shader.numberofbitmaps()
-- 		
-- 		case shader of
-- 		(
-- 			default:
-- 			(
-- 				format "UNSUPPORTED DIRECTX_9 SHADER: % in: %\n" shader DX9Shader.name
-- 				illegalMaterials = true
-- 			)
-- 			"terrain_cb_4lyr":result = collectRageShaderTextures DX9Shader.renderMaterial 
-- 			"terrain_cb_8lyr":result = collectRageShaderTextures DX9Shader.renderMaterial 
-- 		)
-- 		result
-- 	),
	
 	fn findInMaterial material texture =
	(
		local result = 0
		local count = getNumSubTexmaps material
		
		for i = 1 to count do
		(
			local currentTexture = getSubTexmap material i
			
			if currentTexture != undefined then
			(
				case (classOf currentTexture) of
				(
					default:print (classOf currentTexture)
					Normal_Bump:
					(
						if currentTexture.normal_map == texture then result = i
					)
					bitmapTexture:
					(
						if currentTexture == texture then result = i
					)
					compositeTextureMap:
					(
						for subTexture in currentTexture.mapList do
						(
							if subTexture == texture then result = i
						)
					)
				)
			)
			
		)
		result
	),
 
--  	fn collectMaterialsFromDependents map =
-- 	(
-- 		local result = #()
-- 		
-- 		local dependents = refs.dependents map
-- 		
-- 		for item in dependents do
-- 		(
-- 			case (classOf item) of
-- 			(
-- 				rage_shader:append result item
-- 				DirectX_9_Shader:append result item
-- 				StandardMaterial:append result item
-- 			)
-- 		)
-- 		result
-- 	),
 	
-- 	fn appendIfTexturesUnique textures =
-- 	(
-- 		local tempCount = 0
-- 		
-- 		for i = 1 to 5 do
-- 		(
-- 			if textures[i] != undefined then
-- 			(
-- 				for texture in textures[i] do
-- 				(
-- 					texture.filename = (substituteString texture.filename ".\\" ( rsConfig.toolsroot + "\\"))
-- 					local isUnique = true
-- 					
-- 					for item in textureArray[i] do
-- 					(
-- 						if item != undefined and texture != undefined then
-- 						(
-- 							local match = matchPattern item.filename pattern:texture.filename
-- 							
-- 							if match then
-- 							(
-- 								local materials = collectMaterialsFromDependents texture
-- 								
-- 								for material in materials do
-- 								(
-- 									local index = findInMaterial material texture
-- 									
-- 									try
-- 									(
-- 										setSubTexmap material index item
-- 									)
-- 									catch
-- 									(
-- 										format "INSTANCING ERROR: Cannot find % in: % \n" texture material.name
-- 									)
-- 									
-- 									for object in (refs.dependentNodes material) where (classOf object) != XrefObject and (superClassOf object) != helper do update object
-- 								)
-- 								
-- 								isUnique = false
-- 							)
-- 						)
-- 						else
-- 						(
-- 							isUnique = false
-- 						)
-- 					)
-- 					
-- 					if isUnique then
-- 					(
-- 						totalTextureMemory += getFileSize (substituteString texture.filename ".\\" ( rsConfig.toolsroot + "\\"))
-- 						append textureArray[i] texture
-- 					)
-- 				)
-- 			)
-- 		)
-- 	),
	
-- 	mapped fn recurseMaterial material update:true =
-- 	(
-- 		if update then
-- 		(
-- 			debugCount += 1
-- 			try(progress1.Value = ((progressCount as float) / materialsToProcess.count) * 100.0) catch()
-- 		)
-- 		
-- 		local class = (classOf material)
-- 		case class of
-- 		(
-- 			default:
-- 			(
-- 				format "MATERIAL ERROR: % is a %. Not supported\n" material.name class
-- 				illegalMaterials = true
-- 			)
-- 			RexBoundMtl:()
-- 			Rage_Shader:appendIfTexturesUnique (collectRageShaderTextures material)
-- 			Standardmaterial:appendIfTexturesUnique (collectStandardTextures material)
-- 			DirectX_9_Shader:appendIfTexturesUnique (collectDirectXTextures material)
-- 			Multimaterial:
-- 			(
-- 				for i = 1 to material.materialList.count do
-- 				(
-- 					local subMaterial = material.materialList[i]
-- 					
-- 					recurseMaterial subMaterial update:false
-- 				)
-- 			)
-- 		)
-- 		if update then progressCount += 1
-- 	),
	
-- 	mapped fn printClass item =
-- 	(
-- 		print (classOf item)
-- 	),
	
-- 	fn createTextureArray =
-- 	(
-- 		materialsToProcess = for material in sceneMaterials where (refs.dependentNodes material).count > 0 and \
-- 																						(classOf material) != XRef_Material and \
-- 																						(classOf material) != Bitmaptexture collect material
-- 		
-- 		illegalMaterials = false
-- 		
-- 		if materialsToProcess.count > 0 then
-- 		(
-- 			recurseMaterial materialsToProcess
-- 			
-- 			if illegalMaterials then messageBox "Illegal materials where found and printed to the listener. Any textures in these materials will not be listed." title:"Warning..."
-- 		)
-- 	),

	mapped fn findMaterialsInDependents entry &materialArray =
	(
		local class = (classOf entry)
		if class == standardMaterial or class == Rage_shader or class == DirectX_9_Shader then
		(
			append materialArray entry
		)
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

	fn instanceMap old new =
	(
		local materialArray = #()
		
		findMaterialsInDependents (refs.dependents old) &materialArray
		
		for material in materialArray do
		(
			local count = getNumSubTexmaps material
			
			for i = 1 to count do
			(
				local map = getSubTexmap material i
				
				if map != undefined then
				(
					if map == old then
					(
						setSubTexmap material i new
					)
				)
			)
		)
	),

	fn findInStandardMaterial material map =
	(
		local result = 0
		local index = findItem material.maps map
		
		case index of
		(
			default:print index
			0:
			(
				local normalTexture = material.bumpMap
				if (classOf normalTexture) == Normal_Bump then normalTexture = material.bumpMap.normal_map
				
				if normalTexture != undefined and normalTexture == map then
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
					default:print name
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
					"Bump 1":result = 2
					"Bump 2":result = 2
					"Bump 3":result = 2
					"Bump 4":result = 2
					"Bump 5":result = 2
					"Bump 6":result = 2
					"Bump 7":result = 2
					"Bump 8":result = 2
					"Specular Texture":result = 3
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
		result
	),

	fn findInDX9Material DX9Shader map =
	(
		local result = 0
		local shader = (getFilenameFile DX9Shader.effectFilename)
	-- 	local count = DX9Shader.numberofbitmaps()
		
		case shader of
		(
			default:
			(
				format "UNSUPPORTED DIRECTX_9 SHADER: % in: %\n" shader DX9Shader.name
				illegalMaterials = true
			)
			"terrain_cb_4lyr":result = findInRageShader DX9Shader.renderMaterial map
			"terrain_cb_8lyr":result = findInRageShader DX9Shader.renderMaterial map
		)
		result
	),

	fn appendMapIfUnique map index =
	(
		if map.filename != undefined then
		(
			local unique = true
			local animated = animatedUVs map
			
			if not animated then
			(
				for i = 1 to textureArray[index].count do
				(
					local entry = textureArray[index][i]
					local match = matchPattern entry.filename pattern:map.filename
					
					if match then
					(
						unique = false
						
						instanceMap map entry
					)
				)
			)
			
			if unique then
			(
				totalTextureMemory += getFileSize (substituteString map.filename ".\\" ( rsConfig.toolsroot + "\\"))
				
				append textureArray[index] map
			)
		)
	),

	mapped fn assignToArray material map =
	(
		case (classOf material) of
		(
			default:
			(
	-- 			print material
				print (classOf material)
			)
			standardMaterial:
			(
				local index = findInStandardMaterial material map
				
				if index == 0 then
				(
					format "-=-=-=-= Map not found in Standard Material =-=-=-=-\n" 
					format "Map:%\n" map.filename
					format "Standard Material:%\n\n" material
				)
				else
				(
					appendMapIfUnique map index
				)
			)
			Rage_shader:
			(
				local index = findInRageShader material map
				
				if index == 0 then
				(
					format "-=-=-=-= Map not found in Rage shader =-=-=-=-\n" 
					format "Map:%\n" map.filename
					format "Rage Shader:%\n\n" material
				)
				else
				(
					appendMapIfUnique map index
				)
			)
			DirectX_9_Shader:
			(
				local index = findInDX9Material material map
				
				if index == 0 then
				(
					format "-=-=-=-= Map not found in DirectX_9 shader =-=-=-=-\n" 
					format "Map:%\n" map.filename
					format "Rage Shader:%\n\n" material
				)
				else
				(
					appendMapIfUnique map index
				)
			)
		)
	),

	mapped fn createTextureArray map =
	(
		progressCount += 1
		
		if map.filename != undefined then
		(
			map.filename = toLower (substituteString map.filename ".\\" (rsConfig.toolsroot + "\\"))
			
			local materialArray = #()
			
			findMaterialsInDependents (refs.dependents map) &materialArray
			
			if materialArray.count > 0 then
			(
				assignToArray materialArray map
			)
		)
		
		try
		(
			local updateValue = ((progressCount as float) / bitmapArray.count) * 100.0
			if not (getProgressCancel()) do progressUpdate updateValue
			progress1.Value = updateValue
		) 
		catch()
	),

	fn getIconByName name =
	(
		local result = undefined
		
		local index = findItem iconArray (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\images\\TextureBrowseIcon" + name + ".png")
		
-- 		format "Name:% Index:% path:%\n" name index (scriptsPath + "Payne\\images\\TextureBrowseIcon" + name + ".png")
		
		if index != 0 then
		(
			result = iconArray[index]
		)
		result
	),
	
	fn assignImage control file =
	(
		if file != undefined then
		(
			local imageClass = dotNetClass "System.Drawing.Image"
			local temp = imageClass.FromFile file
			
			control.image = (dotNetObject "System.Drawing.Bitmap" temp)
			
			temp.Dispose()
			temp = undefined
		)
	),
	
	fn assignIcon control file =
	(
		if file != undefined then
		(
			control.Icon = (dotNetObject "System.Drawing.Icon" file)
			
		)
-- 		else print file
	),
	
	mapped fn switchHideState object =
	(
		object.isHidden = not object.isHidden
	),
	
	mapped fn addToImageList texture imageList =
	(
		local item = texture
		if (classOf texture) == string then
		(
			item = bitmaptexture filename:texture 
		)
		
		try
		(
			local updateValue = ((progressCount as float) / arrayCount) * 100.0
			if not (getProgressCancel()) do progressUpdate updateValue
			progress1.Value = updateValue
		)
		catch()
		
		local imageClass = dotNetClass "System.Drawing.Image"
		local filename = (substituteString item.filename ".\\" (rsConfig.toolsroot + "\\"))
		local image = getFiles filename
		local temp
		
		try
		(
			local bitDepth = getBitDepth filename
			
			if bitDepth < 24 or bitDepth > 32 then
			(
				temp = imageClass.FromFile wrongBitDepth
				
				format "BIT DEPTH ERROR: % is a % bit texture\n" (filenameFromPath filename) bitDepth
			)
			else
			(
				temp = imageClass.FromFile image[1]
			)
		)
		catch
		(
			temp = imageClass.FromFile missingImage
			
			format "MISSING IMAGE ERROR: % is missing from %\n" (filenameFromPath filename) (getFilenamePath filename) 
		)
		
		ImageList.images.add (dotNetObject "System.Drawing.bitmap" temp)
		
		temp.Dispose()
		temp = undefined
		
		progressCount += 1
	),
	
	fn isUniqueTXD array TXD =
	(
		local result = true
		for item in array do
		(
			if item == TXD then result = false
		)
		result
	),
	
	mapped fn collectTXDs object array =
	(
		local fragProxy = (getNodeByName (object.name + "_frag_")) != undefined
		
		if not fragProxy then
		(
			local TXD = reporterOps.getTXD object
			local isUnique = isUniqueTXD array TXD 
			
			if isUnique then
			(
				append array TXD 
			)
		)
	),
	
	fn initialiseTXDControl control =
	(
		control.Items.Clear()
		
		local objectsToProcess = for object in objects where (classOf object) != XRefObject and (GetAttrClass object) == "Gta Object" collect object
		
		append TXDArray "All"
		collectTXDs objectsToProcess TXDArray
		
		control.Items.AddRange TXDArray
	),
	
	fn isUniqueSize array Size =
	(
		local result = true
		for item in array do
		(
			if item == Size then result = false
		)
		result
	),
	
	mapped fn collectSizes texture array =
	(
		local size
		
-- 		local found = (getFiles texture.Tag.Value.bitmap.filename)
-- 		
-- 		if found != 0 then
-- 		(
-- 			size = [texture.Tag.Value.bitmap.width,texture.Tag.Value.bitmap.Height]
-- 		)
		
		try (size = [texture.Tag.Value.bitmap.width,texture.Tag.Value.bitmap.Height]) catch()
		
		
		if size != undefined then
		(
			local isUnique = isUniqueSize array size
			
			if isUnique then
			(
				append array size
			)
		)
-- 		else print "bugger"
	),
	
	fn calculateUsage faceArray object =
	(
		local result = [0,0]
		local maximum = -99999999999999999999999
		local minimum = 99999999999999999999999
		
		local boundsMax = undefined
		local boundsMin = undefined
		
		local indexes = for face in faceArray collect face.index
		local mapVerts = (meshop.getMapVertsUsingMapFace object 1 indexes) as array
		
		for vert in mapVerts do
		(
			local currentUVW = (meshop.getMapVert object 1 vert)
			local UV = [currentUVW.x,currentUVW.y]
			local size = length UV
			
			if size > maximum then
			(
				maximum = size
				boundsMax = UV
			)
			if size < minimum then
			(
				minimum = size
				boundsMin = UV
			)
		)
		
		local bound = (boundsMax - boundsMin)
		
-- 		format "Min:% Max:% Bound:%\n" boundsMin boundsMax bound
		
		result = (((abs bound.x) * (abs bound.y) / 1.0) * 100) as integer
	),
	
	fn checkIDs ID object =
	(
		local result = false
		
		case (classOf object) of
		(
			triMesh:
			(
				for face in object.faces do
				(
					local currentID = (getFaceMatID object face.index)
					if currentID == ID then
					(
						result = true
					)
				)
			)
			Editable_mesh:
			(
				for face in object.faces do
				(
					local currentID = (getFaceMatID object face.index)
					if currentID == ID then
					(
						result = true
					)
				)
			)
			Editable_poly:
			(
				for face in object.faces do
				(
					local currentID = (polyop.getFaceMatID object face.index)
					if currentID == ID then result = true
				)
			)
		)
		result
	),
	
	mapped fn appendMatchingID face ID object array =
	(
		case (classOf object) of
		(
			triMesh:
			(
				local currentID = (getFaceMatID object face.index)
				if currentID == ID then append array face
			)
			Editable_mesh:
			(
				local currentID = (getFaceMatID object face.index)
				if currentID == ID then append array face
			)
			Editable_Poly:
			(
				local currentID = (polyop.getFaceMatID object face.index)
				if currentID == ID then append array face
			)
		)
	),
	
	fn gatherFacesByID ID object =
	(
		local result = #()
		local faceArray = for face in object.faces collect face
		
		appendMatchingID faceArray ID object result
		
		result
	),
	
	mapped fn findMaterialAndAppendObject material multiSub object array =
	(
		local result = false
		local index = findItem multiSub.MaterialList material
		
		if index > 0 then
		(
			local ID = multiSub.materialIDList[index]
			local found = checkIDs ID object
			
			if found then append array object
		)
		else
		(
			result = false
		)
		result
	),
	
	mapped fn findMaterialAndAppend material multiSub object array =
	(
		local index = findItem multiSub.MaterialList material
		
		if index > 0 then
		(
			local ID = multiSub.materialIDList[index]
			local found = checkIDs ID object
			
			if found then
			(
				append array[1] material
				append array[2] ID
			)
		)
	),
	
	fn getTextureUsageOnObject object materials =
	(
		local result = undefined
		local objectMaterial = object.Material
		
		local meshObject = snapshotAsMesh object
		
		case (classOf objectMaterial) of
		(
			Multimaterial:
			(
				local ID
				
				for material in materials do
				(
					local index = findItem objectMaterial.MaterialList material
					
					if index > 0 then
					(
						local currentID = objectMaterial.materialIDList[index]
						local isUsed = checkIDs currentID meshObject
						
						if isUsed then ID = currentID
					)
				)
				
				if ID != undefined then
				(
					local faces = gatherFacesByID ID meshObject
					
					result = (calculateUsage faces meshObject)
				)
			)
			default:
			(
				local faces = for face in meshObject.faces collect face
				
				result = (calculateUsage faces meshObject)
			)
		)
		delete meshObject
		
		result
	),
	
	mapped fn testObjectsForMaterialID object materials array =
	(
		local material = object.Material
		
		case (classOf material) of
		(
			Multimaterial:
			(
				findMaterialAndAppendObject materials material object array
			)
			default:
			(
				local found = findItem materials material
				
				if found > 0 then append array object
			)
		)
		
	),
	
	mapped fn collectTextures item objectName array =
	(
		local foundObject = findItem item.SubItems.Item[4].Tag.Value (getNodeByName objectName)
		local foundTexture = findItem array item.Tag.Value
		
		if foundObject != 0 and foundTexture == 0 then append array item.Tag.Value
	),
	
	fn processObjectTextureArray textureArray objectName array =
	(
		for items in textureArray do
		(
			collectTextures items objectName array
		)
	),
	
	mapped fn findAndAppendMaterial material array =
	(
		local found = findItem array material
		
		if found == 0 then append array material
	),
	
	mapped fn processMaterialArray map array =
	(
		local materials = #()
		
		findMaterialsInDependents (refs.dependents map) &materials
		
		findAndAppendMaterial materials array
	),
	
	mapped fn collectTXDTextures item TXDName array array2 =
	(
		local foundTXD = findItem item.SubItems.Item[3].Tag.Value TXDName
		local foundTexture = findItem array item.Tag.Value
		
		if foundTXD != 0 and foundTexture == 0 then
		(
			append array item.Tag.Value
			
			if item.SubItems.Item[3].Tag.Value.count > 1 then append array2 item.Tag.Value
		)
	),
	
	fn processTXDTextureArray textureArray TXDName array array2 =
	(
		for items in textureArray do
		(
			collectTXDTextures items TXDName array array2
		)
	),
	
	fn findInTextureArrays map =
	(
		local result
		
		for array in textureArray do
		(
			for entry in array do
			(
				if map == entry then result = entry
			)
		)
		
		result
	),
	
	fn collectProperties listItem =
	(
		local result = #(#(),#(),#())
		
		case mode of
		(
			default:
			(
				local map = listItem.Tag.Value
				
				local materialArray = #()
				
				findMaterialsInDependents (refs.dependents map) &materialArray
				
				textureMaterials = materialArray
				
				local objectArray = #()
				testObjectsForMaterialID (refs.dependentNodes map) materialArray objectArray
				
				local currentTXDArray = #()
				collectTXDs objectArray currentTXDArray
				
				local surfaceType = getINISetting globalINIfile "match" (getFilenameFile listItem.Name)
				if surfaceType == "" then surfaceType = undefined
				
				local size
				
				try (size = (map.bitmap.width as string + " x " + map.bitmap.height as string))
				catch(size = "Bitmap Missing")
				
				append result[1] "Size"
				append result[2] size
				append result[3] #()
				
				append result[1] "Materials"
				append result[2] (materialArray.count as string)
				append result[3] materialArray
				
				append result[1] "TXDs"
				append result[2] (currentTXDArray.count as string)
				append result[3] currentTXDArray
				
				append result[1] "Objects"
				append result[2] (objectArray.count as string)
				append result[3] objectArray
				
				append result[1] "Surface"
				append result[2] (surfaceType as string)
				append result[3] #()
				
			)
			"object":
			(
				
				local objectTextureArray = #()
				processObjectTextureArray #(DiffuseListArray,NormalListArray,SpecularListArray,AlphaListArray,ENVListArray) listItem.Text objectTextureArray
				
				local objectMaterials = #()
				processMaterialArray objectTextureArray objectMaterials
				
				append result[1] "Textures"
				append result[2] (objectTextureArray.count as string)
				append result[3] objectTextureArray
				
				append result[1] "Materials"
				append result[2] (objectMaterials.count as string)
				append result[3] objectMaterials
				
				append result[1] "TXD"
				append result[2] (reporterOps.getTXD listItem.Tag.Value)
				append result[3] #()
			)
			"txd":
			(
				local TXDTextureArray = #()
				local sharedArray = #()
				
				processTXDTextureArray #(DiffuseListArray,NormalListArray,SpecularListArray,AlphaListArray,ENVListArray) listItem.Text TXDTextureArray sharedArray
				
				local TXDObjectArray = for object in objects where (reporterOps.getTXD object) == listItem.Text collect object
				
				append result[1] "Textures"
				append result[2] (TXDTextureArray.count as string)
				append result[3] TXDTextureArray
				
				append result[1] "Shared"
				append result[2] (sharedArray.count as string)
				append result[3] sharedArray
				
				append result[1] "Objects"
				append result[2] (TXDObjectArray.count as string)
				append result[3] TXDObjectArray
				
				append result[1] "Memory"
				append result[2] "0k"
				append result[3] #()
			)
		)
		result
	),
	
	mapped fn createListItems item listArray =
	(
		try
		(
			local updateValue = ((progressCount as float) / arrayCount) * 100.0
			if not (getProgressCancel()) do progressUpdate updateValue
			progress1.Value = updateValue
		)
		catch()
		
		case mode of
		(
			default:
			(
				local name
				
				try
				(
					name = (filenameFromPath item.filename) --+ " - " + (item.bitmap.width as string + " x " + item.bitmap.height as string)
				)
				catch
				(
					name = (filenameFromPath item.filename) + " - File Missing"
				)
				
				local value = item
				
				local colour = controlColour_dark1
				
				local listItem = dotNetObject "System.Windows.Forms.ListViewItem" name
				listItem.Name = (filenameFromPath item.filename)
				listItem.Tag = dotNetMXSValue value
				listItem.Font = FontMedium
				listItem.ToolTipText = item.filename
				
				local propertyArray = collectProperties listItem
				
				for i = 1 to propertyArray[2].count do
				(
					local name = propertyArray[1][i]
					local property = propertyArray[2][i]
					local value = propertyArray[3][i]
					
					local subItem = listItem.SubItems.add property
					subItem.name = name
					subItem.Tag = dotNetMXSValue value
				)
				
				if (propertyArray[2][3] as number) > 1 then colour = warningColour
				if (propertyArray[2][3] as number) > 2 then colour = errorColour
				
				listItem.BackColor = colour
				
				append listArray listItem
			)
			"object":
			(
				local name = item.name
				local value = item
				
				local colour = controlColour_dark1
				
				local listItem = dotNetObject "System.Windows.Forms.ListViewItem" name
				listItem.Name = name
				listItem.Tag = dotNetMXSValue value
				listItem.Font = FontMedium
				listItem.ToolTipText = name
				
				local propertyArray = collectProperties listItem
				
				for i = 1 to propertyArray[2].count do
				(
					local name = propertyArray[1][i]
					local property = propertyArray[2][i]
					local value = propertyArray[3][i]
					
					local subItem = listItem.SubItems.add property
					subItem.name = name
					subItem.Tag = dotNetMXSValue value
				)
				
				append listArray listItem
			)
			"txd":
			(
				if item != "All" then
				(
					local name = item
					local value = item
					
					local colour = controlColour_dark1
					
					local listItem = dotNetObject "System.Windows.Forms.ListViewItem" name
					listItem.Name = name
					listItem.Tag = dotNetMXSValue value
					listItem.Font = FontMedium
					listItem.ToolTipText = name
					
					local propertyArray = collectProperties listItem
					
					for i = 1 to propertyArray[2].count do
					(
						local name = propertyArray[1][i]
						local property = propertyArray[2][i]
						local value = propertyArray[3][i]
						
						local subItem = listItem.SubItems.add property
						subItem.name = name
						subItem.Tag = dotNetMXSValue value
					)
					
					append listArray listItem
				)
			)
		)
		progressCount += 1
	),
	
	fn comparePoint2 v1 v2 = 
	(
		local result = (v1.x * v1.y) - (v2.x * v2.y)
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:0
		)
	),
	
	fn initialiseSizeControl control =
	(
		control.Items.Clear()
		
		collectSizes DiffuseListArray SizeArray
		collectSizes NormalListArray SizeArray
		collectSizes SpecularListArray SizeArray
		
		qsort SizeArray comparePoint2
		
		local tempArray = SizeArray
		SizeArray = #()
		
		for item in tempArray do
		(
			append SizeArray ((item.x as integer) as string + " x " + (item.y as integer) as string)
		)
		
		insertItem "All" SizeArray 1
		
		control.Items.AddRange SizeArray
	),
	
	fn createListViewColumns lv =
	(
		lv.columns.Clear()
		
		case mode of
		(
			default:
			(
				lv.columns.add "Name" 256
				lv.columns.add "Size" 80
				lv.columns.add "Materials" 64
				lv.columns.add "TXDs" 64
				lv.columns.add "Objects" 64
				lv.columns.add "Surface" 128
			)
			"object":
			(
				lv.columns.add "Name" 256
				lv.columns.add "Textures" 64
				lv.columns.add "Materials" 64
				lv.columns.add "TXD" 80
			)
			"txd":
			(
				lv.columns.add "Name" 256
				lv.columns.add "Textures" 64
				lv.columns.add "Shared" 64
				lv.columns.add "Objects" 64
				lv.columns.add "Memory" 64
			)
		)
	),
	
	fn initialiseListView =
	(
		loadProgress()
		progressCount = 0
		progress1.Value = 0.0
		processForm.Text = "Collecting Unique Textures..."
		progressStart "Collecting Unique Textures..."
		format "-=-=-=-=-=-=-=-= Illegal Materials         =-=-=-=-=-=-=-=-\n"
		
		bitmapArray = (getClassInstances bitmapTexture)
		
		createTextureArray bitmapArray
		progressEnd()
		local totalCount = textureArray[1].count + textureArray[2].count + textureArray[3].count + textureArray[4].count + textureArray[5].count
		
		format "\n-=-=-=-=-=-=-=-= Texture Collection Report =-=-=-=-=-=-=-=-\n"
		
		format "Diffuse: % | Normal: % | Specular: % | Alpha: % | ENV: % | Total: %\n" textureArray[1].count textureArray[2].count \
																													  textureArray[3].count textureArray[4].count \
																													  textureArray[5].count totalCount
		format "Total memory for all textures: % MB\n" (totalTextureMemory / 1024.0 / 1024.0)
		
		format "\n-=-=-=-=-=-=-=-= Bit Depth Errors          =-=-=-=-=-=-=-=-\n"
		
		local count = textureArray[1].count
		if count < textureArray[2].count then count = textureArray[2].count
		if count < textureArray[3].count then count = textureArray[3].count
		if count < textureArray[4].count then count = textureArray[4].count
		if count < textureArray[5].count then count = textureArray[5].count
		
		if count > 0 then
		(
			local cDepth = dotNetClass "ColorDepth"
			local ImageSize = dotNetObject "System.Drawing.Size" 256 256
			local reduceHalf = false
			local reduceQuarter = false
			
			local MB = (totalTextureMemory / 1024.0 / 1024.0)
			
			noneAtAll = not (queryBox "Do you want to attempt to load textures?" title:"Query...")
			
			if not noneAtAll then
			(
				if MB > 300.0 then
				(
					noneAtAll = queryBox "The total memory for every texture exceeds 300.0 MB therefore the textures will not be loaded. You can still double click an entry to see the texture.\n Press \"Yes\" to continue or \"No\" to attemp to load at standard size." title:"Warning..."
				)
				else
				(
					if MB > 230.0 then
					(
						reduceQuarter = queryBox "The total memory for every texture exceeds 230.0 MB therefore the textures will be loaded at quarter size.\n Press \"Yes\" to continue or \"No\" to attemp to load at standard size." title:"Warning..."
					)
					else
					(
						if MB > 180.0 then
						(
							reduceHalf = queryBox "The total memory for every texture exceeds 180.0 MB therefore the textures will be loaded at half size.\n Press \"Yes\" to continue or \"No\" to attemp to load at standard size." title:"Warning..."
						)
					)
				)
			)
			
			if noneAtAll then
			(
				imagesMenuItem.Enabled = false
				textureListView.View = (dotNetClass "System.Windows.Forms.View").Details
			)
			if reduceHalf then
			(
				ImageSize = dotNetObject "System.Drawing.Size" 128 128
			)
			if reduceQuarter then
			(
				ImageSize = dotNetObject "System.Drawing.Size" 64 64
			)
			
			ObjectImageList.imagesize = dotNetObject "System.Drawing.Size" 64 64
			ObjectImageList.ColorDepth = cDepth.Depth32Bit
			
			TXDImageList.imagesize = dotNetObject "System.Drawing.Size" 64 64
			TXDImageList.ColorDepth = cDepth.Depth32Bit
			
			DiffuseImageList.imagesize = ImageSize
			DiffuseImageList.ColorDepth = cDepth.Depth32Bit
			
			NormalImageList.imagesize = ImageSize
			NormalImageList.ColorDepth = cDepth.Depth32Bit
			
			SpecularImageList.imagesize = ImageSize
			SpecularImageList.ColorDepth = cDepth.Depth32Bit
			
			AlphaImageList.imagesize = ImageSize
			AlphaImageList.ColorDepth = cDepth.Depth32Bit
			
			ENVImageList.imagesize = ImageSize
			ENVImageList.ColorDepth = cDepth.Depth32Bit
			
			progressCount = 0
			progress1.Value = 0.0
			processForm.Text = "Creating Diffuse List..."
			progressStart "Creating Diffuse List..."
			arrayCount = textureArray[1].count
			
			createListItems textureArray[1] DiffuseListArray
			progressEnd()
			
			progressCount = 0
			progress1.Value = 0.0
			processForm.Text = "Populating Diffuse Image List..."
			progressStart "Populating Diffuse Image List..."
			
			if not noneAtAll then
			(
				addToImageList textureArray[1] DiffuseImageList 
			)
			progressEnd()
			
			progressCount = 0
			progress1.Value = 0.0
			processForm.Text = "Creating Normal List..."
			progressStart "Creating Normal List..."
			arrayCount = textureArray[2].count
			
			createListItems textureArray[2] NormalListArray
			progressEnd()
			
			progressCount = 0
			progress1.Value = 0.0
			processForm.Text = "Populating Normal Image List..."
			progressStart "Populating Normal Image List..."
			
			if not noneAtAll then
			(
				addToImageList textureArray[2] NormalImageList
			)
			progressEnd()
			
			progressCount = 0
			progress1.Value = 0.0
			processForm.Text = "Creating Specular List..."
			progressStart "Creating Specular List..."
			arrayCount = textureArray[3].count
			
			createListItems textureArray[3] SpecularListArray
			progressEnd()
			
			progressCount = 0
			progress1.Value = 0.0
			processForm.Text = "Populating Specular Image List..."
			progressStart "Populating Specular Image List..."
			
			if not noneAtAll then
			(
				addToImageList textureArray[3] SpecularImageList
			)
			progressEnd()
			
			progressCount = 0
			progress1.Value = 0.0
			processForm.Text = "Creating Alpha List..."
			progressStart "Creating Alpha List..."
			arrayCount = textureArray[4].count
			
			createListItems textureArray[4] AlphaListArray
			progressEnd()
			
			progressCount = 0
			progress1.Value = 0.0
			processForm.Text = "Populating Alpha Image List..."
			progressStart "Populating Alpha Image List..."
			
			if not noneAtAll then
			(
				addToImageList textureArray[4] AlphaImageList
			)
			progressEnd()
			
			progressCount = 0
			progress1.Value = 0.0
			processForm.Text = "Creating Environment List..."
			progressStart "Creating Environment List..."
			arrayCount = textureArray[5].count
			
			createListItems textureArray[5] ENVListArray
			progressEnd()
			
			progressCount = 0
			progress1.Value = 0.0
			processForm.Text = "Populating Environment Image List..."
			progressStart "Populating Environment Image List..."
			
			if not noneAtAll then
			(
				addToImageList textureArray[5] ENVImageList
			)
			progressEnd()
			
			progressCount = 0
			progress1.Value = 0.0
			processForm.Text = "Creating Scene Object List..."
			progressStart "Creating Scene Object List..."
			
			mode = "object"
			local objectsToAdd = for object in objects where (classOf object) != XRefObject and \
											(superClassOf object) != helper and (GetAttrClass object) == "Gta Object" \
											collect object
			arrayCount = objectsToAdd.count
			
			createListItems objectsToAdd objectListArray
			
			addToImageList (getFiles (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\images\\TextureBrowseIconObject_*")) objectImageList
			for i = 1 to objectListArray.count do objectListArray[i].ImageIndex = 0
			progressEnd()
			
			progressCount = 0
			progress1.Value = 0.0
			processForm.Text = "Creating Scene TXD List..."
			progressStart "Creating Scene TXD List..."
			
			arrayCount = (TXDArray.count - 1)
			
			mode = "txd"
			createListItems TXDArray TXDListArray
			
			addToImageList (getFiles (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\images\\TextureBrowseIconTXD_*")) TXDImageList
			for i = 1 to TXDListArray.count do TXDListArray[i].ImageIndex = 0
			progressEnd()
			
			for i = 1 to count do
			(
				local diffuseItem = DiffuseListArray[i]
				local normalItem = NormalListArray[i]
				local specularItem = SpecularListArray[i]
				local alphaItem = AlphaListArray[i]
				local ENVItem = ENVListArray[i]
				
				try(diffuseItem.ImageIndex = i - 1)catch()
				try(normalItem.ImageIndex = i - 1)catch()
				try(specularItem.ImageIndex = i - 1)catch()
				try(alphaItem.ImageIndex = i - 1)catch()
				try(ENVItem.ImageIndex = i - 1)catch()
			)
			
			if DiffuseListArray.count != 0 then
			(
				mode = "diffuse"
				toolStripDiffuseButton.Checked = true
				toolStripNormalButton.Checked = false
				toolStripSpecularButton.Checked = false
				toolStripAlphaButton.Checked = false
				toolStripENVButton.Checked = false
				
				textureListView.Items.AddRange DiffuseListArray
				textureListView.LargeImageList = DiffuseImageList
			)
			else
			(
				if NormalListArray.count != 0 then
				(
					mode = "normal"
					toolStripDiffuseButton.Checked = false
					toolStripNormalButton.Checked = true
					toolStripSpecularButton.Checked = false
					toolStripAlphaButton.Checked = false
					toolStripENVButton.Checked = false
					
					textureListView.Items.AddRange NormalListArray
					textureListView.LargeImageList = NormalImageList
				)
				else
				(
					if SpecularListArray.count != 0 then
					(
						mode = "specular"
						toolStripDiffuseButton.Checked = false
						toolStripNormalButton.Checked = false
						toolStripSpecularButton.Checked = true
						toolStripAlphaButton.Checked = false
						toolStripENVButton.Checked = false
						
						textureListView.Items.AddRange SpecularListArray
						textureListView.LargeImageList = SpecularImageList
					)
					else
					(
						if AlphaListArray.count != 0 then
						(
							mode = "alpha"
							toolStripDiffuseButton.Checked = false
							toolStripNormalButton.Checked = false
							toolStripSpecularButton.Checked = false
							toolStripAlphaButton.Checked = true
							toolStripENVButton.Checked = false
							
							textureListView.Items.AddRange AlphaListArray
							textureListView.LargeImageList = AlphaImageList
						)
						else
						(
							mode = "specular"
							toolStripDiffuseButton.Checked = false
							toolStripNormalButton.Checked = false
							toolStripSpecularButton.Checked = false
							toolStripAlphaButton.Checked = false
							toolStripENVButton.Checked = true
							
							textureListView.Items.AddRange ENVListArray
							textureListView.LargeImageList = ENVImageList
						)
					)
				)
			)
			
			createListViewColumns textureListView
			
			initialiseSizeControl toolStripSizeDisplay
			
			textureListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
			textureListView.ResumeLayout()
			
			statusLabel.Text = (capitaliseFirst mode) + " textures:" + (count as string)
		)
		else
		(
			statusLabel.Text = "No Textures found"
		)
		
		textureArray = #(#(),#(),#(),#(),#())
		
		processForm.Close()
		
		sceneBrowser.UseWaitCursor = false
	),
	
	mapped fn filterByTXD item array =
	(
		local currentTXDs = #()
		
		case mode of
		(
			default:collectTXDs (refs.dependentNodes item.Tag.Value) currentTXDs
			"object":
			(
				append currentTXDs (reporterOps.getTXD item.Tag.Value)
			)
		)
		
		local found = findItem currentTXDs toolStripTXDDisplay.Text
		
		if found > 0 then
		(
			append array item
		)
	),
	
	mapped fn filterBySize item array =
	(
		local size 
		try (size = item.Tag.Value.bitmap.width as string + " x " + item.Tag.Value.bitmap.height as string) catch()
		
		if size == toolStripSizeDisplay.Text then
		(
			append array item
		)
	),
	
	fn compareSize v1 v2 =
	(
		local result = 0
		
		try
		(
			local map1 = v1.Tag.Value.bitmap
			local map2 = v2.Tag.Value.bitmap
			
			result = (map1.width * map1.height) - (map2.width * map2.height)
		)
		catch()
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:0
		)
	),
	
	fn compareItem1Count v1 v2 =
	(
		local count1 = v1.SubItems.item[1].tag.value.count
		local count2 = v2.SubItems.item[1].tag.value.count
		
		local result = count1 - count2
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:0
		)
	),
	
	fn compareItem2Count v1 v2 =
	(
		local count1 = v1.SubItems.item[2].tag.value.count
		local count2 = v2.SubItems.item[2].tag.value.count
		
		local result = count1 - count2
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:0
		)
	),
	
	fn compareItem3Count v1 v2 =
	(
		local count1 = v1.SubItems.item[3].tag.value.count
		local count2 = v2.SubItems.item[3].tag.value.count
		
		local result = count1 - count2
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:0
		)
	),
	
	fn compareItem4Count v1 v2 =
	(
		local count1 = v1.SubItems.item[4].tag.value.count
		local count2 = v2.SubItems.item[4].tag.value.count
		
		local result = count1 - count2
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:0
		)
	),
	
	fn updateListView lv listArray =
	(
		lv.Items.Clear()
		
		local searchString = toolStripSeachTextBox.Text
		filterArray = #()
		
		if searchString != "" then
		(
			for item in listArray do
			(
				local matchPartial = matchPattern Item.Text pattern:("*" + searchString + "*")
				local matchWhole = matchPattern Item.Text pattern:(searchString)
				
				if matchPartial or matchWhole then append filterArray Item
			)
		)
		else
		(
			filterArray = for item in listArray collect item
		)
		
		case toolStripTXDDisplay.Text of
		(
			default:
			(
				local tempArray = #()
				
				filterByTXD filterArray tempArray
				
				filterArray = tempArray
			)
			"All":()
		)
		
		if toolStripSizeDisplay.Enabled == true then
		(
			case toolStripSizeDisplay.Text of
			(
				default:
				(
					local tempArray = #()
					
					filterBySize filterArray tempArray 
					
					filterArray = tempArray
				)
				"All":()
			)
		)
		
		case toolStripSortDisplay.Text of
		(
			"Aphabetical":
			(
				textureListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
			)
			"Texture Count":
			(
				textureListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").None
				textureListView.ListViewItemSorter = undefined
				
				qsort filterArray compareItem1Count
			)
			"Material Count":
			(
				textureListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").None
				textureListView.ListViewItemSorter = undefined
				
				qsort filterArray compareItem2Count
			)
			"Object Count":
			(
				textureListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").None
				textureListView.ListViewItemSorter = undefined
				
				case mode of
				(
					"txd":	qsort filterArray compareItem2Count
					default:qsort filterArray compareItem4Count
				)--#("Aphabetical","Texture Count","Shared Count","Object Count","Memory"),
			)
			"Shared Count":
			(
				textureListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").None
				textureListView.ListViewItemSorter = undefined
				
				qsort filterArray compareItem3Count
			)
			"Memory":
			(
-- 				textureListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").None
-- 				textureListView.ListViewItemSorter = undefined
-- 				
-- 				qsort filterArray compareSize
			)
			"TXD Count":
			(
				textureListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").None
				textureListView.ListViewItemSorter = undefined
				
				qsort filterArray compareItem3Count
			)
			"Size":
			(
				textureListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").None
				textureListView.ListViewItemSorter = undefined
				
				qsort filterArray compareSize
			)
		)
		
		lv.Items.AddRange filterArray
		
		statusLabel.Text = mode + " textures:" + (filterArray.count as string)
	),
	
-- 	fn removeInDX9Shader shader map =
-- 	(
-- 		local count = shader.numberofbitmaps()
-- 		
-- 		for i = 1 to count do
-- 		(
-- 			local currentMap = shader.geteffectbitmap i
-- 			local match = matchPattern currentMap.filename pattern:map.filename
-- 			
-- 			if match then
-- 			(
-- 				shader.seteffectbitmap i (bitmap 1 1)
-- 			)
-- 		)
-- 	),
	
	fn changeShader rageShader type =
	(
		if type != "Diffuse" then
		(
			if type == "specular" then type = "spec"
			if type == "env" then type = "reflect"
			
			if (classOf rageShader) == rage_shader then
			(
				local currentShaderName = (RstGetShaderName rageShader)
				local newShaderName = substituteString currentShaderName ("_" + type) ""
				newShaderName = substituteString newShaderName ("_" + type + "_" ) ""
				newShaderName = substituteString newShaderName (type + "_" ) ""
				newShaderName = substituteString newShaderName type ""
				
				if newShaderName == ".sps" then newShaderName = "default.sps"
				
				print newShaderName
				
				local index = findItem shaderList newShaderName
				
				if index > 0 then
				(
					RstSetShaderName rageShader newShaderName
				)
				else
				(
					format "% not found. Index is: 0\n" newShaderName
				)
			)
		)
	),
	
	fn removeByType material index map =
	(
		local currentMap = getSubTexmap material index
		
		case (classOf currentMap) of
		(
			default:print (classOf currentMap)
			bitmapTexture:
			(
				setSubTexmap material index undefined
				
				changeShader material mode
			)
			Normal_Bump:
			(
				setSubTexmap material index undefined
			)
			compositeTextureMap:
			(
				local layerIndex = findItem currentMap.mapList map
				
				if currentMap.mapList.count > 1 then
				(
					currentMap.layers.delete layerIndex
				)
				else
				(
					setSubTexmap material index undefined
					
					changeShader material mode
				)
			)
		)
	),
	
	mapped fn removeTexture material map =
	(
		local index = 0
		
		case (classOf material) of
		(
			Rage_shader:
			(
				index = findInMaterial material map
			)
			DirectX_9_Shader:
			(
				index = findInMaterial material.renderMaterial map
			)
			StandardMaterial:
			(
				index = findInMaterial material map
			)
		)
		
		if index > 0 then
		(
			removeByType material index map
		)
	),
	
	fn removeFromObjectAndTXDLists map =
	(
		for item in ObjectListArray do
		(
			local index = findItem item.SubItems.Item[1].Tag.Value map
			
			if index > 0 then
			(
				deleteItem item.SubItems.Item[1].Tag.Value index
				
				local count = item.SubItems.Item[1].text as number
				
				item.SubItems.Item[1].text = (count - 1) as string
			)
		)
		
		
		for item in TXDListArray do
		(
			local index = findItem item.SubItems.Item[1].Tag.Value map
			
			if index > 0 then
			(
				deleteItem item.SubItems.Item[1].Tag.Value index
				
				local count = item.SubItems.Item[1].text as number
				
				item.SubItems.Item[1].text = (count - 1) as string
			)
		)
	),
	
	fn replaceInObjectAndTXDLists old new =
	(
		for item in ObjectListArray do
		(
			local index = findItem item.SubItems.Item[1].Tag.Value old
			
			if index > 0 then
			(
				deleteItem item.SubItems.Item[1].Tag.Value index
				insertItem new item.SubItems.Item[1].Tag.Value index
				
				local count = item.SubItems.Item[1].text as number
				
				item.SubItems.Item[1].text = (count - 1) as string
			)
		)
		
		
		for item in TXDListArray do
		(
			local index = findItem item.SubItems.Item[1].Tag.Value old
			
			if index > 0 then
			(
				deleteItem item.SubItems.Item[1].Tag.Value index
				insertItem new item.SubItems.Item[1].Tag.Value index
				
				local count = item.SubItems.Item[1].text as number
				
				item.SubItems.Item[1].text = (count - 1) as string
			)
		)
	),
	
	fn replaceInDX9Shader shader old new =
	(
		local count = shader.numberofbitmaps()
		
		for i = 1 to count do
		(
			local currentMap = shader.geteffectbitmap i
			local match = matchPattern currentMap.filename pattern:old.filename
			
			if match then
			(
				shader.seteffectbitmap i new.bitmap
			)
		)
	),
	
	fn replaceInStandardShader material index old new =
	(
		local map = getSubTexMap material index
		
		case (classOf map) of
		(
			default:print (classOf map)
			bitmapTexture:
			(
				setSubTexmap material index new
			)
			Normal_Bump:
			(
				map.normal_map = new
			)
			compositeTextureMap:
			(
				local layerIndex = findItem map.mapList old
				
				map.mapList[layerIndex] = new
			)
		)
	),
	
	fn replaceTextureFromBrowser old new =
	(
		local materials = #()
		
		findMaterialsInDependents (refs.dependents  old) &materials
		
		for material in materials do
		(
			case (classOf material) of
			(
				Rage_shader:
				(
					local index = findInMaterial material old
					
					if index > 0 then
					(
						setSubTexmap material index new
					)
				)
				DirectX_9_Shader:
				(
					local index = findInMaterial material.renderMaterial old
					
					if index > 0 then
					(
						setSubTexmap material.renderMaterial index new
						replaceInDX9Shader material old new
					)
				)
				StandardMaterial:
				(
					local index = findInMaterial material old
					
					if index > 0 then
					(
						replaceInStandardShader material index new
					)
				)
			)
		)
	),
	
	fn replaceByType material index oldMap newMap =
	(
		local map = getSubTexMap material index
		
		case (classOf map) of
		(
			default:print (classOf map)
			bitmapTexture:
			(
				setSubTexmap material index newMap
			)
			Normal_Bump:
			(
				map.normal_map = newMap
			)
			compositeTextureMap:
			(
				local layerIndex = findItem map.mapList oldMap
				
				map.mapList[layerIndex] = newMap
			)
		)
	),
	
	fn replaceTextureFromFile oldMap newFile =
	(
		local materials = #()
		
		findMaterialsInDependents (refs.dependents oldMap) &materials
		
		local newMap = bitmapTexture filename:newFile
		
		for material in materials do
		(
			local index = findInMaterial material oldMap
			
			if index > 0 then
			(
				replaceByType material index oldMap newMap
			)
		)
		newMap
	),
	
	fn resetImageIndex listArray =
	(
		for i = 1 to listArray.Count do
		(
			local listArrayItem = listArray[i]
			
			listArrayItem.ImageIndex = (i - 1)
		)
	),
	
	fn replaceArraysFromFile listArray imageList newMap =
	(
		textureListView.Items.Clear()
		
		local arrayIndex = findItem listArray currentListItem
		
		deleteItem listArray arrayIndex
		
		if not noneAtAll then
		(
			imageList.images.RemoveAt (arrayIndex - 1)
		)
		
		addToImageList #(newMap) imageList
		createListItems #(newMap) listArray
		
		resetImageIndex listArray 
		
		textureListView.Items.AddRange listArray
		textureListView.LargeImageList = imageList
	),
	
	fn populatePropertiesListView item =
	(
		propertyListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None
		propertiesListView.Items.Clear()
		
		local listViewRange = #()
		local propertiesArray
		
		for i = 1 to (item.SubItems.Count - 1) do
		(
			local subItem = item.SubItems.Item[i]
			
			local name = subItem.Name
			local value = subItem.Text
			local subValue = subItem.Tag.Value
			
			local colour = controlColour_dark1
			local index = undefined
			
			case name of
			(
				default:()--print name
				"Size":
				(
					if value == "1024 x 1024" then
					(
						colour = errorColour
						index = 0
					)
				)
				"Materials":
				(
					if (value as number) > 1 then
					(
						colour = warningColour
						index = 1
					)
				)
				"TXDs":
				(
					if (value as number) > 1 then
					(
						colour = warningColour
						index = 1
					)
					if (value as number) > 2 then
					(
						colour = errorColour
						index = 0
					)
				)
				"Surface":
				(
					if value == "undefined" then
					(
						colour = warningColour
						index = 1
					)
				)
				"Memory":
				(
					
				)
			)
			
			local listItem = dotNetObject "System.Windows.Forms.ListViewItem" name
			listItem.Tag = dotNetMXSValue subValue
			listItem.Font = FontMedium
			listItem.BackColor = colour
			
			if index != undefined then listItem.ImageIndex = index
			
			local subItem = listItem.SubItems.add (value as string)
			subItem.Font = FontStandard
			
			append listViewRange listItem
		)
		
		propertiesListView.Items.AddRange listViewRange
	),
	
	fn getMaterialByName name =
	(
		local result = undefined
		
		for material in sceneMaterials do
		(
			case (classOf material) of
			(
				default:
				(
					if material.name == name then result = material
				)
				Multimaterial:
				(
					for i = 1 to material.materialList.count do
					(
						local subMaterial = material.materialList[i]
						if subMaterial != undefined and subMaterial.name == name then result = subMaterial
					)
				)
			)
		)
		result
	),
	
	fn getIDfromObject object materialArray =
	(
		local result = 0
		local objectMaterial = object.material
		
		for material in materialArray do
		(
			case (classOf objectMaterial) of
			(
				rage_shader:
				(
					if material == objectMaterial then
					(
						result = 1
					)
				)
				Multimaterial:
				(
					local found = findItem objectMaterial.MaterialList material
					
					if found > 0 then result = objectMaterial.MaterialIDList[found]
				)
			)
		)
		result
	),
	
	fn getTXDUsageOnObject object TXD =
	(
		local result = 0
		local currentTextureArray = #()
		
		for i = 1 to objectListArray.count do
		(
			local item = objectListArray[i]
			
			if item.Tag.Value == object then
			(
				currentTextureArray = item.SubItems.Item[1].tag.value
			)
		)
		
		local count = 0
		
		for texture in currentTextureArray do
		(
			local found  = findItem TXD.SubItems.Item[1].tag.value texture
			
			if found > 0 then count +=1
		)
		
		result = ((((count as float) / TXD.SubItems.Item[1].tag.value.count * 100.0) as integer) as string) + "%"
	),
	
	fn populatePropertyListView item =
	(
		propertyListView.Items.Clear()
		propertyListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None
		
		local listViewRange = #()
		local property = Item.Text
		local propertyArray = Item.Tag.Value
		
		local name = ""
		local value = ""
		local subValue = ""
		local subValue2 = ""
		local subValue3 = ""
		
		propertyListView.columns.Clear()
		
		propertyListView.columns.add "Name" 96
		propertyListView.columns.add "Type" 110
		propertyListView.columns.add "Type" 0
		propertyListView.columns.add "Type" 0
		
		propertyItemLabel.Text = property
		
		local height = 40
		local columnWidth0 = 0
		local columnWidth1 = 30
		local columnWidth2 = 30
		
		for item in propertyArray do
		(
			local colour = controlColour_dark1
			local index = undefined
			height += 20
			
			
			case property of
			(
				default:
				(
-- 					print property
					propertyItemLabel.Text = "Property Items"
				)
				"Materials":
				(
					propertyListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Nonclickable
					propertyListView.columns.Item[2].Text = "Shader"
					propertyListView.columns.Item[3].Text = ""
					
					value = item
					name = item.name
					
					subValue = (classof value as string)
					
					local shaderName = RstGetShaderName value
					
					if (classOf shaderName) == string then
					(
						subValue2 = shaderName
					)
					
					subValue3 = ""
				)
				"TXDs":
				(
					propertyListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Nonclickable
					propertyListView.columns.Item[1].Text = "Memory"
					propertyListView.columns.Item[2].Text = ""
					propertyListView.columns.Item[3].Text = ""
					
					value = item
					name = item
					
					subValue = "0K"
					subValue2 = ""
					subValue3 = ""
					
					columnWidth1 = 50
					columnWidth2 = 0
				)
				"Objects":
				(
					propertyListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Nonclickable
					propertyListView.columns.Item[1].Text = "% Used"
					propertyListView.columns.Item[2].Text = "TXD"
					propertyListView.columns.Item[3].Text = ""
					
					value = item
					name = item.Name
					
					case mode of
					(
						default:
						(
							local materialArray
							
							if (classOf currentListItem.SubItems.Item[2].Tag.Value) != array then
							(
								materialArray = #(currentListItem.SubItems.Item[2].Tag.Value)
							)
							else
							(
								materialArray = currentListItem.SubItems.Item[2].Tag.Value
							)
							
							subValue = getTextureUsageOnObject value materialArray
							
							if subValue < 20 then
							(
								index = 1
								colour = warningColour
							)
							
							if subValue < 10 then
							(
								index = 0
								colour = errorColour
							)
							
							subValue = (subValue as string + "%")
							
							subValue2 = reporterOps.getTXD item
						)
						"txd":
						(
							propertyListView.columns.Item[1].Text = "% Used"
							propertyListView.columns.Item[2].Text = ""
							propertyListView.columns.Item[3].Text = ""
							
							subValue = getTXDUsageOnObject item currentListItem
						)
					)
					
					columnWidth1 = 50
				)
				"Textures":
				(
					propertyListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Nonclickable
					
					value = item
					name = (filenameFromPath item.filename)
					
					case mode of
					(
						default:
						(
							propertyListView.columns.Item[1].Text = "% Used"
							propertyListView.columns.Item[2].Text = "ID"
							propertyListView.columns.Item[3].Text = "Faces"
							
							local materialArray = #()
							
							findMaterialsInDependents (refs.dependents value) &materialArray
							
							subValue = getTextureUsageOnObject currentListItem.Tag.Value materialArray
							
							if subValue < 20 then
							(
								index = 1
								colour = warningColour
							)
							
							if subValue < 10 then
							(
								index = 0
								colour = errorColour
							)
							
							subValue = (subValue as string + "%")
							
							subValue2 = getIDfromObject currentListItem.Tag.Value materialArray
							
							subValue3 = gatherFacesByID subValue2 currentListItem.Tag.Value
							
							subValue3 = for face in subValue3 collect face.index
							
							if subValue2 == 0 then subValue3 = for face in currentListItem.Tag.Value.faces collect face.index
							
							columnWidth1 = 50
							columnWidth2 = 30
						)
						"txd":
						(
							propertyListView.columns.Item[1].Text = "Size"
							propertyListView.columns.Item[2].Text = "Memory"
							propertyListView.columns.Item[3].Text = ""
							
							subValue = (value.bitmap.width as string + " x " + value.bitmap.height as string)
							
							subValue2 = "0K"
							
							columnWidth2 = 50
						)
					)
				)
				"Shared":
				(
					propertyListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Nonclickable
					
					value = item
					name = (filenameFromPath item.filename)
					
					propertyListView.columns.Item[1].Text = "Size"
					propertyListView.columns.Item[2].Text = "Memory"
					propertyListView.columns.Item[3].Text = ""
					
					subValue = (value.bitmap.width as string + " x " + value.bitmap.height as string)
					
					subValue2 = "0K"
					
					columnWidth2 = 50
				)
			)
			
			local w0 = (getTextExtent name).x + 16
			w0 = ((w0 / 100) * 130)
			w0 = w0 as integer
			
			local w1 = (getTextExtent (subValue as string)).x
			w1 = ((w1 / 100) * 130)
			w1 = w1 as integer
			
			local w2 = (getTextExtent (subValue2 as string)).x
			w2 = ((w2 / 100) * 140)
			w2 = w2 as integer
			
			if columnWidth0 < w0 then columnWidth0 = w0
			if columnWidth1 < w1 then columnWidth1 = w1
			if columnWidth2 < w2 then columnWidth2 = w2
			
			if subValue == "" then columnWidth1 = 0
			if subValue2 == "" then columnWidth2 = 0
			
			local listItem = dotNetObject "System.Windows.Forms.ListViewItem" name
			listItem.Tag = dotNetMXSValue value
			listItem.Font = FontMedium
			listItem.ToolTipText = "Select to display property items"
			listItem.BackColor = colour
			
			if index != undefined then listItem.ImageIndex = index
			
			local subItem = listItem.SubItems.add (subValue as string)
			subItem.tag = dotNetMXSValue subValue
			subItem.Font = FontStandard
			
			local subItem2 = listItem.SubItems.add (subValue2 as string)
			subItem.tag = dotNetMXSValue subValue2
			subItem2.Font = FontStandard
			
			if subValue3 != "" then
			(
				local subItem3 = listItem.SubItems.add (subValue3.count as string)
				subItem3.Tag = dotNetMXSValue subValue3
				subItem3.Font = FontStandard
			)
			append listViewRange listItem
		)
		
		local width3
		
		if subValue3 != "" then
		(
			width3 = propertyListView.width - (columnWidth0 + columnWidth1 + columnWidth2)
		)
		else
		(
			width3 = 0
		)
		
		propertyListView.columns.Item[0].width = columnWidth0
		propertyListView.columns.Item[1].width = columnWidth1
		propertyListView.columns.Item[2].width = columnWidth2
		propertyListView.columns.Item[3].width = width3
		
		propertyListView.Items.AddRange listViewRange
		
		case dock of
		(
			"none":
			(
				height = (height / 100.0 * 85) as integer
				
				if height > (sceneBrowser.Height - 250) then height = (sceneBrowser.Height - 250)
				
				propertiesPanel.height = 158 + height + 4
				propertiesTableLayout.RowStyles.Item[4].Height = height
			)
			"left":
			(
				propertiesPanel.height = sceneBrowser.Height - 121
			)
			"right":
			(
				propertiesPanel.height = sceneBrowser.Height - 121
			)
		)
	),
	
	fn recurseSuspend control =
	(
		for i = 1 to control.Controls.Count do
		(
			local subControl = control.Controls.Item[i - 1]
			subControl.SuspendLayout()
			
			local hasControls = subControl.Controls.Count
			
			if hasControls != undefined and hasControls > 0 then
			(
				recurseSuspend subControl
			)
		)
	),
	
	fn recurseResume control =
	(
		for i = 1 to control.Controls.Count do
		(
			local subControl = control.Controls.Item[i - 1]
			subControl.ResumeLayout()
			
			local hasControls = subControl.Controls.Count
			
			if hasControls != undefined and hasControls > 0 then
			(
				recurseSuspend subControl
			)
		)
	),
	
	fn findImageByName imageArray name =
	(
		local result = 0
		
		for i = 1 to imageArray.Images.count do
		(
-- 			print imageArray.Images.Item[i - 1].tag
			local currentName = imageArray.Images.Item[i - 1].tag.Value
			local match = matchPattern currentName pattern:name
			
			if match then result = i - 1
		)
		result
	),
	
	fn getFacesUsedByTexture map object =
	(
		local result
		local material = object.material
		local id = 0
		
		case (classOf material) of
		(
			default:print (classOf material)
			multimaterial:
			(
				for i = 1 to material.materialList.count do
				(
					local subMaterial = material.materialList[i]
					
					if subMaterial != undefined then
					(
						local count = getNumSubTexmaps subMaterial
						
						for t = 1 to count do
						(
							local mapSlot = getSubTexMap subMaterial t
							
							if map == mapSlot then
							(
								id = material.materialIDList[i]
							)
						)
					)
				)
			)
		)
		
		if id > 0 then
		(
			result = gatherFacesByID id object
		)
		
		result
	),

	fn getObjectsByTXD txd =
	(
		local result = #()
		
		for object in objects do
		(
			local fragProxy = (getNodeByName (object.name + "_frag_")) != undefined
			
			if not fragProxy then
			(
				if (reporterOps.getTXD object) == txd then
				(
					append result object
				)
			)
		)
		
		result
	),

	
	
	
	
	
	
	
	
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= Event Handlers  =-=-=-=-=-=-=-=-=-=-=-=-=-
	--=-=-=-=-=-=-=-=-=-=-=-=-= Event Handlers =-=-=-=-=-=-=-=-=-=-=-=-=-
	--=-=-=-=-=-=-=-=-=-=-=-=-= Event Handlers =-=-=-=-=-=-=-=-=-=-=-=-=-
	
	
	fn dispatchOnFormClosing s e =
	(
		init_RSL_sceneBrowser.onFormClosing s e
	),
	
	fn onFormClosing s e =
	(
		try
		(
			NormalImageList.Dispose()
			DiffuseImageList.Dispose()
			SpecularImageList.Dispose()
			AlphaImageList.Dispose()
			ENVImageList.Dispose()
			errorIconImageList.Dispose()
		)
		catch()
		
		DiffuseListArray = undefined
		NormalListArray = undefined
		SpecularListArray = undefined
		AlphaListArray = undefined
		ENVListArray = undefined
		
	),
	
	fn dispatchOnFormResizeBegin s e =
	(
		init_RSL_sceneBrowser.onFormResizeBegin s e
	),
	
	fn onFormResizeBegin s e =
	(
		textureListView.SuspendLayout()
		propertiesListView.SuspendLayout()
	),
	
	fn dispatchOnFormResize s e =
	(
		init_RSL_sceneBrowser.onFormResize s e
	),
	
	fn onFormResize s e =
	(
		if currentListItem != undefined then
		(
			case dock of
			(
-- 				default:print dock
				"left":
				(
					propertiesPanel.height = sceneBrowser.Height - 121
				)
				"right":
				(
					propertiesPanel.height = sceneBrowser.Height - 121
				)
			)
		)
		case dock of
		(
			"right":
			(
				local dockRightLocation = dotNetObject "System.Drawing.Point" (sceneBrowser.width - 342) 42
				
				propertiesPanel.Location = dockRightLocation
			)
		)
	),
	
	fn dispatchOnFormResizeEnd s e =
	(
		init_RSL_sceneBrowser.onFormResizeEnd s e
	),
	
	fn onFormResizeEnd s e =
	(
		textureListView.ResumeLayout()
		propertiesListView.ResumeLayout()
	),
	
	fn dispatchOnToolStripChannelPressed s e =
	(
		init_RSL_sceneBrowser.onToolStripChannelPressed s e
	),
	
	fn onToolStripChannelPressed s e =
	(
		toolStripSortDisplay.SelectedIndex = 0
		textureListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
		
		case s.Name of
		(
			"object":
			(
				textureMenuItem.Enabled = false
				toolStripObjectButton.Checked = true
				toolStripSizeDisplay.Enabled = false
				toolStripTXDDisplay.Enabled = true
				
				updateListView textureListView ObjectListArray
				textureListView.LargeImageList = ObjectImageList
				
				toolStripTXDButton.Checked = false
				toolStripDiffuseButton.Checked = false
				toolStripNormalButton.Checked = false
				toolStripSpecularButton.Checked = false
				toolStripAlphaButton.Checked = false
				toolStripENVButton.Checked = false
				
				toolStripSortDisplay.Items.Clear()
				toolStripSortDisplay.Items.AddRange objectSortArray
				
				mode = "object"
			)
			"txd":
			(
				textureMenuItem.Enabled = false
				toolStripTXDButton.Checked = true
				toolStripSizeDisplay.Enabled = false
				toolStripTXDDisplay.Enabled = false
				
				updateListView textureListView TXDListArray
				textureListView.LargeImageList = TXDImageList
				
				toolStripObjectButton.Checked = false
				toolStripDiffuseButton.Checked = false
				toolStripNormalButton.Checked = false
				toolStripSpecularButton.Checked = false
				toolStripAlphaButton.Checked = false
				toolStripENVButton.Checked = false
				
				toolStripSortDisplay.Items.Clear()
				toolStripSortDisplay.Items.AddRange TXDSortArray
				
				mode = "txd"
			)
			"diffuse":
			(
				textureMenuItem.Enabled = true
				toolStripDiffuseButton.Checked = true
				toolStripSizeDisplay.Enabled = true
				toolStripTXDDisplay.Enabled = true
				
				updateListView textureListView DiffuseListArray
				textureListView.LargeImageList = DiffuseImageList
				
				toolStripObjectButton.Checked = false
				toolStripTXDButton.Checked = false
				toolStripNormalButton.Checked = false
				toolStripSpecularButton.Checked = false
				toolStripAlphaButton.Checked = false
				toolStripENVButton.Checked = false
				
				toolStripSortDisplay.Items.Clear()
				toolStripSortDisplay.Items.AddRange textureSortArray
				
				mode = "diffuse"
			)
			"normal":
			(
				textureMenuItem.Enabled = true
				toolStripNormalButton.Checked = true
				toolStripSizeDisplay.Enabled = true
				toolStripTXDDisplay.Enabled = true
				
				updateListView textureListView NormalListArray
				textureListView.LargeImageList = NormalImageList
				
				toolStripObjectButton.Checked = false
				toolStripTXDButton.Checked = false
				toolStripDiffuseButton.Checked = false
				toolStripSpecularButton.Checked = false
				toolStripAlphaButton.Checked = false
				toolStripENVButton.Checked = false
				
				toolStripSortDisplay.Items.Clear()
				toolStripSortDisplay.Items.AddRange textureSortArray
				
				mode = "normal"
			)
			"specular":
			(
				textureMenuItem.Enabled = true
				toolStripSpecularButton.Checked = true
				toolStripSizeDisplay.Enabled = true
				toolStripTXDDisplay.Enabled = true
				
				updateListView textureListView SpecularListArray
				textureListView.LargeImageList = SpecularImageList
				
				toolStripObjectButton.Checked = false
				toolStripTXDButton.Checked = false
				toolStripDiffuseButton.Checked = false
				toolStripNormalButton.Checked = false
				toolStripAlphaButton.Checked = false
				toolStripENVButton.Checked = false
				
				toolStripSortDisplay.Items.Clear()
				toolStripSortDisplay.Items.AddRange textureSortArray
				
				mode = "specular"
			)
			"alpha":
			(
				textureMenuItem.Enabled = true
				toolStripAlphaButton.Checked = true
				toolStripSizeDisplay.Enabled = true
				toolStripTXDDisplay.Enabled = true
				
				updateListView textureListView AlphaListArray
				textureListView.LargeImageList = AlphaImageList
				
				toolStripObjectButton.Checked = false
				toolStripTXDButton.Checked = false
				toolStripDiffuseButton.Checked = false
				toolStripNormalButton.Checked = false
				toolStripSpecularButton.Checked = false
				toolStripENVButton.Checked = false
				
				toolStripSortDisplay.Items.Clear()
				toolStripSortDisplay.Items.AddRange textureSortArray
				
				mode = "alpha"
			)
			"env":
			(
				textureMenuItem.Enabled = true
				toolStripENVButton.Checked = true
				toolStripSizeDisplay.Enabled = true
				toolStripTXDDisplay.Enabled = true
				
				updateListView textureListView ENVListArray
				textureListView.LargeImageList = ENVImageList
				
				toolStripObjectButton.Checked = false
				toolStripTXDButton.Checked = false
				toolStripDiffuseButton.Checked = false
				toolStripNormalButton.Checked = false
				toolStripSpecularButton.Checked = false
				toolStripAlphaButton.Checked = false
				
				toolStripSortDisplay.Items.Clear()
				toolStripSortDisplay.Items.AddRange textureSortArray
				
				mode = "env"
			)
		)
		createListViewColumns textureListView
		
		case mode of
		(
			default:statusLabel.Text = (capitaliseFirst mode) + " textures:" + (textureListView.Items.Count as string)
			"object":statusLabel.Text = "Objects:" + (textureListView.Items.Count as string)
			"txd":statusLabel.Text = "TXDs:" + (textureListView.Items.Count as string)
		)
		
		textureListView.Cursor = (dotNetClass "System.Windows.Forms.Cursors").Default
		
		replaced = undefined
		
		propertiesPanel.Size = dotNetObject "System.Drawing.Size" 330 18
	),
	
	fn dispatchOnDisplayClicked s e =
	(
		init_RSL_sceneBrowser.onDisplayClicked s e
	),
	
	fn onDisplayClicked s e =
	(
		case s.name of
		(
			default:()--print s.name
			"details":
			(
				textureListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Clickable
				textureListView.view = (dotNetClass "System.Windows.Forms.View").Details
			)
			"images":
			(
				textureListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None
				textureListView.view = (dotNetClass "System.Windows.Forms.View").LargeIcon
			)
		)
	),
	
	fn dispatchOnRemoveClicked s e =
	(
		init_RSL_sceneBrowser.onRemoveClicked s e
	),
	
	fn onRemoveClicked s e =
	(
		if currentListItem != undefined then
		(
			local currentMap = currentListItem.Tag.Value
			local index = textureListView.SelectedItems.Item[0].Index
			local materials = #()
			
			findMaterialsInDependents (refs.dependents currentMap) &materials
			
			local dependentObjects = refs.dependentNodes currentMap
			
			removeTexture materials currentMap
			
			removeFromObjectAndTXDLists currentMap
			
			case mode of
			(
				"diffuse":
				(
					local arrayIndex = findItem DiffuseListArray currentListItem
					
					textureListView.Items.RemoveAt index
					deleteItem DiffuseListArray arrayIndex
					
					if not noneAtAll then
					(
						DiffuseImageList.images.RemoveAt (arrayIndex - 1)
					)
					
					resetImageIndex DiffuseListArray
					
					textureListView.LargeImageList = DiffuseImageList
				)
				"normal":
				(
					local arrayIndex = findItem NormalListArray currentListItem
					
					textureListView.Items.RemoveAt index
					deleteItem NormalListArray arrayIndex
					
					if not noneAtAll then
					(
						NormalImageList.images.RemoveAt (arrayIndex - 1)
					)
					
					resetImageIndex NormalListArray
					
					textureListView.LargeImageList = NormalImageList
				)
				"specular":
				(
					local arrayIndex = findItem SpecularListArray currentListItem
					
					textureListView.Items.RemoveAt index
					deleteItem SpecularListArray arrayIndex
					
					if not noneAtAll then
					(
						SpecularImageList.images.RemoveAt (arrayIndex - 1)
					)
					
					resetImageIndex SpecularListArray
					
					textureListView.LargeImageList = SpecularImageList
				)
				"alpha":
				(
					local arrayIndex = findItem AlphaListArray currentListItem
					
					textureListView.Items.RemoveAt index
					deleteItem AlphaListArray arrayIndex
					
					if not noneAtAll then
					(
						AlphaImageList.images.RemoveAt (arrayIndex - 1)
					)
					
					resetImageIndex AlphaListArray
					
					textureListView.LargeImageList = AlphaImageList
				)
				"env":
				(
					local arrayIndex = findItem ENVListArray currentListItem
					
					textureListView.Items.RemoveAt index
					deleteItem ENVListArray arrayIndex
					
					if not noneAtAll then
					(
						ENVImageList.images.RemoveAt (arrayIndex - 1)
					)
					
					resetImageIndex ENVListArray
					
					textureListView.LargeImageList = ENVImageList
				)
			)
			statusLabel.Text = (capitaliseFirst mode) + " textures:" + (textureListView.Items.Count as string)
			
			for object in dependentObjects where (classOf object) != XrefObject and (superClassOf object) != helper do update object
		)
	),
	
	fn dispatchOnRemoveAllClicked s e =
	(
		init_RSL_sceneBrowser.onRemoveAllClicked s e
	),
	
	fn onRemoveAllClicked s e =
	(
		local okToContinue = queryBox ("\tAre you REALLY sure you want to remove all the " + (capitaliseFirst mode) + " textures?\t") title:"Warning..."
		
		if okToContinue then
		(
			for i = 1 to textureListView.Items.Count do
			(
				local currentMap = textureListView.Items.Item[i - 1].Tag.Value
				local materials = #()
				
				findMaterialsInDependents (refs.dependents currentMap) &materials
				
				local dependentObjects = refs.dependentNodes currentMap
				
				removeTexture materials currentMap
				
-- 				case mode of
-- 				(
-- 					"normal":changeShader materials "normal"
-- 					"specular":changeShader materials "spec"
-- 					"alpha":changeShader materials "alpha"
-- 					"env":changeShader materials "reflect"
-- 				)
				
				for object in dependentObjects where (classOf object) != XrefObject and (superClassOf object) != helper do update object
			)
			case mode of
			(
				"diffuse":
				(
					DiffuseImageList.images.Clear()
					DiffuseListArray = #()
				)
				"normal":
				(
					NormalImageList.images.Clear()
					NormalListArray = #()
				)
				"specular":
				(
					SpecularImageList.images.Clear()
					SpecularListArray = #()
				)
				"alpha":
				(
					AlphaImageList.images.Clear()
					AlphaListArray = #()
				)
				"env":
				(
					ENVImageList.images.Clear()
					ENVListArray = #()
				)
			)
			textureListView.LargeImageList.Dispose()
			textureListView.Items.Clear()
		)
	),
	
	fn dispatchOnReplaceClicked s e =
	(
		init_RSL_sceneBrowser.onReplaceClicked s e
	),
	
	fn onReplaceClicked s e =
	(
		local type = s.Name
		
		case type of
		(
			default:()--print type
			"fromBrowser":
			(
				textureListView.Cursor = (dotNetClass "System.Windows.Forms.Cursors").Cross
				replaced = currentListItem
			)
			"fromFile":
			(
				local newFile = getOpenFileName caption:"Pick New Bitmap" types:"TIF(*.tif)|*.tif|BMP(*.bmp)|*.bmp|All|*.*|"
				
				if newFile != undefined then
				(
					local newMap = replaceTextureFromFile currentListItem.Tag.Value newFile
					replaceInObjectAndTXDLists currentListItem.Tag.Value newMap
					
					local index = currentListItem.index
					
					case mode of
					(
						"diffuse":replaceArraysFromFile DiffuseListArray DiffuseImageList newMap 
						"normal":replaceArraysFromFile NormalListArray NormalImageList newMap 
						"specular":replaceArraysFromFile SpecularListArray SpecularImageList newMap 
						"alpha":replaceArraysFromFile AlphaListArray AlphaImageList newMap 
						"env":replaceArraysFromFile ENVListArray ENVImageList newMap 
					)
					
					for object in (refs.DependentNodes newMap) where (classOf object) != XrefObject and (superClassOf object) != helper  do update object
				)
			)
		)
	),
	
	fn dispatchOnDockChanged s e =
	(
		init_RSL_sceneBrowser.onDockChanged s e
	),
	
	fn onDockChanged s e =
	(
		case s.name of
		(
			"none":
			(
				dock = "none"
				propertiesPanel.Location = dotNetObject "System.Drawing.Point" 8 45
			)
			"left":
			(
				dock = "left"
				propertiesPanel.Location = dotNetObject "System.Drawing.Point" 4 42
			)
			"right":
			(
				dock = "right"
				
				local dockRightLocation = dotNetObject "System.Drawing.Point" (sceneBrowser.width - 342) 42
				propertiesPanel.Location = dockRightLocation
			)
		)
	),
	
	fn dispatchOnResetPanelClicked s e =
	(
		init_RSL_sceneBrowser.onResetPanelClicked s e
	),
	
	fn onResetPanelClicked s e =
	(
		propertiesPanel.Location = dotNetObject "System.Drawing.Point" 8 45
	),
	
	fn dispatchOnTextureListViewClicked s e =
	(
		init_RSL_sceneBrowser.onTextureListViewClicked s e
	),
	
	fn onTextureListViewClicked s e =
	(
		if textureListView.SelectedItems.count > 0 then
		(
			currentListItem = textureListView.SelectedItems.Item[0]
			
			case mode of
			(
				default:
				(
				)
				"object":
				(
					local node = getNodeByName currentListItem.Text
					
					if node != undefined then
					(
						node.isHidden = false
						select node
						max zoomext sel
					)
				)
			)
			
			if replaced != undefined then
			(
				if replaced != currentListItem then
				(
					local okToContinue = queryBox ("You are about to replace " + replaced.Name + " with " + currentListItem.Name + ". Are you sure?") title:"Warning..."
					
					if okToContinue then
					(
						local index = replaced.Index
						
						replaceTextureFromBrowser replaced.Tag.Value currentListItem.Tag.Value
						
						removeFromObjectAndTXDLists replaced.Tag.Value
						
						case mode of
						(
							"diffuse":
							(
								local arrayIndex = findItem DiffuseListArray replaced
								
								textureListView.Items.RemoveAt index
								deleteItem DiffuseListArray arrayIndex
								
								if not noneAtAll then
								(
									DiffuseImageList.images.RemoveAt (arrayIndex - 1)
								)
								
								resetImageIndex DiffuseListArray
								
								textureListView.LargeImageList = DiffuseImageList
							)
							"normal":
							(
-- 								changeShader materials "normal"
								
								local arrayIndex = findItem NormalListArray replaced
								
								textureListView.Items.RemoveAt index
								deleteItem NormalListArray arrayIndex
								
								if not noneAtAll then
								(
									NormalImageList.images.RemoveAt (arrayIndex - 1)
								)
								
								resetImageIndex NormalListArray
								
								textureListView.LargeImageList = NormalImageList
							)
							"specular":
							(
-- 								changeShader materials "spec"
								
								local arrayIndex = findItem SpecularListArray replaced
								
								textureListView.Items.RemoveAt index
								deleteItem SpecularListArray arrayIndex
								
								if not noneAtAll then
								(
									SpecularImageList.images.RemoveAt (arrayIndex - 1)
								)
								
								resetImageIndex SpecularListArray
								
								textureListView.LargeImageList = SpecularImageList
							)
							"alpha":
							(
-- 								changeShader materials "alpha"
								
								local arrayIndex = findItem AlphaListArray replaced
								
								textureListView.Items.RemoveAt index
								deleteItem AlphaListArray arrayIndex
								
								if not noneAtAll then
								(
									AlphaImageList.images.RemoveAt (arrayIndex - 1)
								)
								
								resetImageIndex AlphaListArray
								
								textureListView.LargeImageList = AlphaImageList
							)
							"env":
							(
-- 								changeShader materials "reflect"
								
								local arrayIndex = findItem ENVListArray replaced
								
								textureListView.Items.RemoveAt index
								deleteItem ENVListArray arrayIndex
								
								if not noneAtAll then
								(
									ENVImageList.images.RemoveAt (arrayIndex - 1)
								)
								
								resetImageIndex ENVListArray
								
								textureListView.LargeImageList = ENVImageList
							)
						)
						
						for object in (refs.DependentNodes currentListItem.Tag.Value) where (classOf object) != XrefObject and (superClassOf object) != helper do update object
						
						statusLabel.Text = (capitaliseFirst mode) + " textures:" + (textureListView.Items.Count as string)
					)
				)
				textureListView.Cursor = (dotNetClass "System.Windows.Forms.Cursors").Default
				
				replaced = undefined
			)
		)
		else
		(
			currentListItem = undefined
		)
	),
	
	fn dispatchOnTextureListViewSelectionChanged s e =
	(
		init_RSL_sceneBrowser.onTextureListViewSelectionChanged s e
	),
	
	fn onTextureListViewSelectionChanged s e =
	(
		propertyListView.Items.Clear()
		propertyItemLabel.Text = "Property Items"
		
		propertiesTableLayout.RowStyles.Item[4].Height = 24
		
		if textureListView.SelectedItems.Count != 0 then
		(
			currentListItem = textureListView.SelectedItems.Item[0]
			
			currentProperty = undefined
			currentSubProperty = undefined
			
			local index = currentListItem.ImageIndex
			
			propertiesPanel.SuspendLayout()
			
			propertiesLabel.Text = currentListItem.Name
			
			populatePropertiesListView s.SelectedItems.Item[0]
			
			case dock of
			(
				"none":
				(
					propertiesPanel.Size = dotNetObject "System.Drawing.Size" 330 (158 + 28)
				)
				"left":
				(
					propertiesPanel.height = sceneBrowser.Height - 121
				)
				"right":
				(
					propertiesPanel.height = sceneBrowser.Height - 121
				)
			)
			propertiesPanel.ResumeLayout()
		)
		else
		(
			currentListItem = undefined
			propertiesPanel.Size = dotNetObject "System.Drawing.Size" 330 18
		)
	),
	
	fn dispatchOnListViewMouseDoubleClick s e =
	(
		init_RSL_sceneBrowser.onListViewMouseDoubleClick s e
	),
	
	fn onListViewMouseDoubleClick s e =
	(
		if textureListView.SelectedItems.Count != 0 then
		(
			currentListItem = textureListView.SelectedItems.Item[0]
			
			case s.name of
			(
				default:()--print s.name
				"textureListView":
				(
					if currentListItem.tag != undefined then
					(
						case (classOf currentListItem.tag.value) of
						(
							default:()--format "Item Class:% Name:% Value:% Mode:%\n" (classOf currentListItem.tag.value) currentListItem.Text currentListItem.tag.value mode
							Bitmaptexture:
							(
								try
								(
									local map = currentListItem.tag.value.bitmap
									
									print "double click"
									print (refs.Dependents currentListItem.tag.value)
									
									try (unDisplay mapDisplay) catch()
									
									mapDisplay = map
									
									display mapDisplay
								)
								catch()
							)
						)
						case mode of
						(
							"txd":
							(
								local nodeArray = currentListItem.subItems.Item[3].tag.value
								for node in nodeArray do node.isHidden = false
								
								select nodeArray
								max zoomext sel
							)
						)
					)
				)
				"propertyListView":
				(
					if currentSubProperty.tag != undefined then
					(
						case (classOf currentSubProperty.tag.value) of
						(
							default:()--format "Sub Class:% Name:% value:% Mode:%\n" (classOf currentSubProperty.tag.value) currentSubProperty.Text currentSubProperty.tag.value mode
							Bitmaptexture:
							(
								local map = currentSubProperty.tag.value.bitmap
								try
								(
									try (unDisplay mapDisplay) catch()
									
									mapDisplay = map
									
									display mapDisplay
								)
								catch()
							)
						)
					)
				)
			)
			
		)
	),
	
	fn dispatchOnPropertiesListViewClicked s e =
	(
		init_RSL_sceneBrowser.onPropertiesListViewClicked s e
	),
	
	fn onPropertiesListViewClicked s e =
	(
		currentProperty = s.SelectedItems.Item[0]
		
		if currentProperty != undefined then
		(
			populatePropertyListView currentProperty
		)
	),
	
	fn dispatchOnPropertyListViewClicked s e =
	(
		init_RSL_sceneBrowser.onPropertyListViewClicked s e
	),
	
	fn onPropertyListViewClicked s e =
	(
		currentSubProperty = s.SelectedItems.Item[0]
		
		if currentSubProperty != undefined then
		(
			local node = currentSubProperty.Tag.Value
			local type = (superClassOf node)
			
			print node
			
			case type of
			(
				default:()--format "Sub SuperClass:% Name:% Value:% Mode:%\n" type currentSubProperty.text node mode
				GeometryClass:
				(
					node.isHidden = false
					select node
					max zoomext sel
					
					try
					(
						local faceArray = for face in (getFacesUsedByTexture currentListItem.Tag.Value node) collect face.index
						
						node.SelectedFaces = faceArray
						
						setSelectionLevel node #face
					)
					catch()
				)
				material:
				(
					meditMaterials[activeMeditSlot] = node
				)
				textureMap:
				(
					case mode of
					(
						"object":
						(
							local faceArray = currentSubProperty.subItems.Item[3].Tag.Value
							
							local node = currentListItem.tag.value
							
							node.SelectedFaces = faceArray
							
							setSelectionLevel node #face
						)
						"txd":
						(
							
						)
					)
				)
				Value:
				(
					if classOf node == string then
					(
						local objectArray = getObjectsByTXD node
						
						select objectArray
					)
				)
			)
		)
	),
	
	fn dispatchOnSeachTextBoxTextChanged s e =
	(
		init_RSL_sceneBrowser.onSeachTextBoxTextChanged s e
	),
	
	fn onSeachTextBoxTextChanged s e =
	(
		case mode of
		(
			"object":updateListView textureListView ObjectListArray
			"txd":updateListView textureListView TXDListArray
			"diffuse":updateListView textureListView DiffuseListArray
			"normal":updateListView textureListView NormalListArray
			"specular":updateListView textureListView SpecularListArray
			"alpha":updateListView textureListView AlphaListArray
			"env":updateListView textureListView ENVListArray
		)
	),
	
	fn dispatchOnToolStripTXDDisplayChanged s e =
	(
		init_RSL_sceneBrowser.onToolStripTXDDisplayChanged s e
	),
	
	fn onToolStripTXDDisplayChanged s e =
	(
		case mode of
		(
			"object":updateListView textureListView ObjectListArray
			"txd":updateListView textureListView TXDListArray
			"diffuse":updateListView textureListView DiffuseListArray
			"normal":updateListView textureListView NormalListArray
			"specular":updateListView textureListView SpecularListArray
			"alpha":updateListView textureListView AlphaListArray
			"env":updateListView textureListView ENVListArray
		)
	),
	
	fn dispatchOnToolStripSizeDisplayChanged s e =
	(
		init_RSL_sceneBrowser.onToolStripSizeDisplayChanged s e
	),
	
	fn onToolStripSizeDisplayChanged s e =
	(
		case mode of
		(
			"diffuse":updateListView textureListView DiffuseListArray
			"normal":updateListView textureListView NormalListArray
			"specular":updateListView textureListView SpecularListArray
			"alpha":updateListView textureListView AlphaListArray
			"env":updateListView textureListView ENVListArray
		)
	),
	
	fn dispatchOnToolStripSortDisplayChanged s e =
	(
		init_RSL_sceneBrowser.onToolStripSortDisplayChanged s e
	),
	
	fn onToolStripSortDisplayChanged s e =
	(
		case mode of
		(
			"object":updateListView textureListView ObjectListArray
			"txd":updateListView textureListView TXDListArray
			"diffuse":updateListView textureListView DiffuseListArray
			"normal":updateListView textureListView NormalListArray
			"specular":updateListView textureListView SpecularListArray
			"alpha":updateListView textureListView AlphaListArray
			"env":updateListView textureListView ENVListArray
		)
	),
	
	fn dispatchOnPropertiesMoveMouseDown s e =
	(
		init_RSL_sceneBrowser.onPropertiesMoveMouseDown s e
	),
	
	fn onPropertiesMoveMouseDown s e =
	(
		local offset = (dotNetObject "System.Drawing.Point" e.x e.y)
		oldPos = [propertiesPanel.Location.x,propertiesPanel.Location.y]
		mousePos = [sceneBrowser.Location.x,sceneBrowser.Location.y] + oldPos + [offset.x,offset.y]
		mouseDown = true
	),
	
	fn dispatchOnPropertiesMoveMouseMove s e =
	(
		init_RSL_sceneBrowser.onPropertiesMoveMouseMove s e
	),
	
	fn onPropertiesMoveMouseMove s e =
	(
		if mouseDown do
		(
			local curentMousePos = (dotNetObject "System.Drawing.Point" e.x e.y)
			newPanelPos = ([sceneBrowser.Location.x,sceneBrowser.Location.y] + oldPos + [curentMousePos.x,curentMousePos.y]) - mousePos
			
			propertiesPanel.Location.x += newPanelPos.x
			propertiesPanel.Location.y += newPanelPos.y
		)
	),
	
	fn dispatchOnPropertiesMoveMouseUp s e =
	(
		init_RSL_sceneBrowser.onPropertiesMoveMouseUp s e
	),
	
	fn onPropertiesMoveMouseUp s e =
	(
		mouseDown = false
	),
	
	fn createForm =
	(
		clearListener()
		
		sceneBrowser = dotNetObject "MaxCustomControls.MaxForm"
		sceneBrowser.Size = dotNetObject "System.Drawing.Size" 1024 768
		sceneBrowser.FormBorderStyle = formBorderStyle.Sizable --SizableToolWindow --FixedToolWindow
		sceneBrowser.Name = "sceneBrowser"
		sceneBrowser.Text = (" Scene Browser")
		sceneBrowser.ShowInTaskbar = False
		sceneBrowser.UseWaitCursor = true
		assignIcon sceneBrowser (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\images\\TextureBrowseIconRS.ico")
		
		dotnet.addEventHandler sceneBrowser "FormClosing" dispatchOnFormClosing
		dotnet.addEventHandler sceneBrowser "ResizeBegin" dispatchOnFormResizeBegin
		dotnet.addEventHandler sceneBrowser "ResizeEnd" dispatchOnFormResizeEnd
		dotnet.addEventHandler sceneBrowser "Resize" dispatchOnFormResize
		
		
		statusLabel = dotNetObject "ToolStripStatusLabel"
		statusLabel.Text = "Loading Unique Textures..."
		
		mainStatusStrip = dotNetObject "StatusStrip"
		mainStatusStrip.Name = "mainStatusStrip"
		mainStatusStrip.Text = ("R* Scene Texture Browser")
		mainStatusStrip.BackColor = controlColour
		mainStatusStrip.Items.AddRange #(statusLabel)
		
		propertiesPanel = dotNetObject "Panel"
		propertiesPanel.Name = "propertiesPanel"
		propertiesPanel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").FixedSingle--FixedSingle--Fixed3D
		propertiesPanel.Size = dotNetObject "System.Drawing.Size" 330 18
		propertiesPanel.BackColor = controlColour
		propertiesPanel.AutoScroll = true
		
		propertiesPanel.Location = dotNetObject "System.Drawing.Point" 8 45
		
		propertiesMove = dotNetObject "Label"
		propertiesMove.name = "propertiesLabel"
		propertiesMove.text = " Properties Panel"
		propertiesMove.Dock = dockStyle.Fill
		propertiesMove.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		propertiesMove.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		propertiesMove.Font = FontMedium
		propertiesMove.ForeColor = (dotNetClass "System.Drawing.SystemColors").ButtonHighlight
		propertiesMove.ImageAlign = (dotNetClass "System.Drawing.ContentAlignment").MIddleCenter
		propertiesMove.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").TopLeft
		propertiesMove.Cursor = (dotNetClass "System.Windows.Forms.Cursors").SizeAll
		assignImage propertiesMove (getIconByName "Panel")
		
		dotnet.addEventHandler propertiesMove "MouseDown" dispatchOnPropertiesMoveMouseDown
		dotnet.addEventHandler propertiesMove "MouseMove" dispatchOnPropertiesMoveMouseMove
		dotnet.addEventHandler propertiesMove "MouseUp" dispatchOnPropertiesMoveMouseUp
		
		propertiesLabel = dotNetObject "Label"
		propertiesLabel.name = "propertiesLabel"
		propertiesLabel.text = "Texture"
		propertiesLabel.Dock = dockStyle.Fill
		propertiesLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		propertiesLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		propertiesLabel.Font = FontMedium
		propertiesLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		propertiesListView = dotNetObject "ListView"
		propertiesListView.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		propertiesListView.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		propertiesListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None
		propertiesListView.Margin = dotNetObject "System.Windows.Forms.Padding" 2
		propertiesListView.ShowItemToolTips = true
		propertiesListView.MultiSelect = false
		propertiesListView.view = (dotNetClass "System.Windows.Forms.View").Details
		propertiesListView.fullRowSelect = true
		propertiesListView.columns.add "Property" 96
		propertiesListView.columns.add "Value" 225
		propertiesListView.BackColor = controlColour_dark1
		
		errorIconImageList =(createImageList (getFiles (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\images\\*Image.bmp")) size:[16,16])
		
		propertiesListView.SmallImageList = errorIconImageList
		
		dotnet.addEventHandler propertiesListView "Click" dispatchOnPropertiesListViewClicked
		
		propertyItemLabel = dotNetObject "Label"
		propertyItemLabel.name = "propertiesLabel"
		propertyItemLabel.text = "Property Items"
		propertyItemLabel.Dock = dockStyle.Fill
		propertyItemLabel.BackColor = controlColour
		propertyItemLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		propertyItemLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		propertyItemLabel.Font = FontMedium
		propertyItemLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		propertyListView = dotNetObject "ListView"
		propertyListView.name = "propertyListView"
		propertyListView.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		propertyListView.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		propertyListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None
		propertyListView.Margin = dotNetObject "System.Windows.Forms.Padding" 2
		propertyListView.ShowItemToolTips = true
		propertyListView.MultiSelect = false
		propertyListView.view = (dotNetClass "System.Windows.Forms.View").Details
		propertyListView.fullRowSelect = true
		propertyListView.BackColor = controlColour_dark1
		
		propertyListView.SmallImageList = errorIconImageList
		
		dotnet.addEventHandler propertyListView "Click" dispatchOnPropertyListViewClicked
		dotnet.addEventHandler propertyListView "MouseDoubleClick" dispatchOnListViewMouseDoubleClick
		
		propertiesTableLayout = dotNetObject "TableLayoutPanel"
		propertiesTableLayout.ColumnCount = 1
		propertiesTableLayout.RowCount = 5
		propertiesTableLayout.Dock = dockStyle.Fill
		propertiesTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		propertiesTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 16)
		propertiesTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		propertiesTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 94)
		propertiesTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		propertiesTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 128)
		propertiesTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		
		propertiesTableLayout.Controls.Add propertiesMove 0 0
		propertiesTableLayout.Controls.Add propertiesLabel 0 1
		propertiesTableLayout.Controls.Add propertiesListView 0 2
		propertiesTableLayout.Controls.Add propertyItemLabel 0 3
		propertiesTableLayout.Controls.Add propertyListView 0 4
		
		propertiesPanel.Controls.Add propertiesTableLayout
		
		mainTableLayout = dotNetObject "TableLayoutPanel"
		mainTableLayout.ColumnCount = 1
		mainTableLayout.RowCount = 3
		mainTableLayout.Dock = dockStyle.Fill
		mainTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 36)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.percent 10)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").Inset
		
		toolStripObjectButton = dotNetObject "ToolStripButton"
		toolStripObjectButton.name = "object"
		toolStripObjectButton.ToolTipText = "Switch to Scene Objects"
		toolStripObjectButton.CheckOnClick = true
		toolStripObjectButton.Checked = false
		assignImage toolStripObjectButton (getIconByName "Object")
		
		dotnet.addEventHandler toolStripObjectButton "Click" dispatchOnToolStripChannelPressed
		
		toolStripTXDButton = dotNetObject "ToolStripButton"
		toolStripTXDButton.name = "txd"
		toolStripTXDButton.ToolTipText = "Switch to Scene TXDs"
		toolStripTXDButton.CheckOnClick = true
		toolStripTXDButton.Checked = false
		assignImage toolStripTXDButton (getIconByName "TXD")
		
		dotnet.addEventHandler toolStripTXDButton "Click" dispatchOnToolStripChannelPressed
		
		toolStripSeparator1 = dotNetObject "ToolStripSeparator"
		toolStripSeparator1.name = "toolStripSeparator1"
		
		toolStripDiffuseButton = dotNetObject "ToolStripButton"
		toolStripDiffuseButton.name = "diffuse"
		toolStripDiffuseButton.ToolTipText = "Switch to Diffuse Textures"
		toolStripDiffuseButton.CheckOnClick = true
		toolStripDiffuseButton.Checked = true
		assignImage toolStripDiffuseButton (getIconByName "Diffuse")
		
		dotnet.addEventHandler toolStripDiffuseButton "Click" dispatchOnToolStripChannelPressed
		
		toolStripNormalButton = dotNetObject "ToolStripButton"
		toolStripNormalButton.name = "normal"
		toolStripNormalButton.ToolTipText = "Switch to Normal Textures"
		toolStripNormalButton.CheckOnClick = true
		toolStripNormalButton.Checked = false
		assignImage toolStripNormalButton (getIconByName "Normal")
		
		dotnet.addEventHandler toolStripNormalButton "Click" dispatchOnToolStripChannelPressed
		
		toolStripSpecularButton = dotNetObject "ToolStripButton"
		toolStripSpecularButton.name = "specular"
		toolStripSpecularButton.ToolTipText = "Switch to Specular Textures"
		toolStripSpecularButton.CheckOnClick = true
		toolStripSpecularButton.Checked = false
		assignImage toolStripSpecularButton (getIconByName "Specular")
		
		dotnet.addEventHandler toolStripSpecularButton "Click" dispatchOnToolStripChannelPressed
		
		toolStripAlphaButton = dotNetObject "ToolStripButton"
		toolStripAlphaButton.name = "alpha"
		toolStripAlphaButton.ToolTipText = "Switch to Alpha Textures"
		toolStripAlphaButton.CheckOnClick = true
		toolStripAlphaButton.Checked = false
		assignImage toolStripAlphaButton (getIconByName "Alpha")
		
		dotnet.addEventHandler toolStripAlphaButton "Click" dispatchOnToolStripChannelPressed
		
		toolStripENVButton = dotNetObject "ToolStripButton"
		toolStripENVButton.name = "env"
		toolStripENVButton.ToolTipText = "Switch to Environment Textures"
		toolStripENVButton.CheckOnClick = true
		toolStripENVButton.Checked = false
		assignImage toolStripENVButton (getIconByName "ENV")
		
		dotnet.addEventHandler toolStripENVButton "Click" dispatchOnToolStripChannelPressed
		
		toolStripSeparator2 = dotNetObject "ToolStripSeparator"
		toolStripSeparator2.name = "toolStripSeparator2"
		
		toolStripSearchLabel = dotNetObject "ToolStripLabel"
		toolStripSearchLabel.name = "toolStripSearchLabel"
		toolStripSearchLabel.text = "Search For..."
		toolStripSearchLabel.Font = FontMedium
		toolStripSearchLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		
		toolStripSeachTextBox = dotNetObject "ToolStripTextBox"
		toolStripSeachTextBox.name = "toolStripSeachTextBox"
		
		dotnet.addEventHandler toolStripSeachTextBox "TextChanged" dispatchOnSeachTextBoxTextChanged
		
		toolStripTXDLabel = dotNetObject "ToolStripLabel"
		toolStripTXDLabel.name = "toolStripTXDLabel"
		toolStripTXDLabel.Text = "TXD:"
		toolStripTXDLabel.Font = FontMedium
		
		toolStripTXDDisplay = dotNetObject "ToolStripComboBox"
		toolStripTXDDisplay.name = "toolStripTXDDisplay"
		toolStripTXDDisplay.Text = "All"
		toolStripTXDDisplay.MaxDropDownItems = 24
		
		dotnet.addEventHandler toolStripTXDDisplay "SelectedIndexChanged" dispatchOnToolStripTXDDisplayChanged
		
		initialiseTXDControl toolStripTXDDisplay
		
		toolStripSizeLabel = dotNetObject "ToolStripLabel"
		toolStripSizeLabel.name = "toolStripSizeLabel"
		toolStripSizeLabel.Text = "Size:"
		toolStripSizeLabel.Font = FontMedium
		
		toolStripSizeDisplay = dotNetObject "ToolStripComboBox"
		toolStripSizeDisplay.name = "toolStripSizeDisplay"
		toolStripSizeDisplay.Text = "All"
		
		dotnet.addEventHandler toolStripSizeDisplay "SelectedIndexChanged" dispatchOnToolStripSizeDisplayChanged
		
		toolStripSeparator3 = dotNetObject "ToolStripSeparator"
		toolStripSeparator3.name = "toolStripSeparator3"
		
		toolStripSortLabel = dotNetObject "ToolStripLabel"
		toolStripSortLabel.name = "toolStripSortLabel"
		toolStripSortLabel.Text = "Sort By:"
		toolStripSortLabel.Font = FontMedium
		
		toolStripSortDisplay = dotNetObject "ToolStripComboBox"
		toolStripSortDisplay.name = "toolStripSortDisplay"
		toolStripSortDisplay.Text = "Aphabetical"
		
		toolStripSortDisplay.Items.AddRange textureSortArray
		
		dotnet.addEventHandler toolStripSortDisplay "SelectedIndexChanged" dispatchOnToolStripSortDisplayChanged
		
		toolStripSeparator4 = dotNetObject "ToolStripSeparator"
		toolStripSeparator4.name = "toolStripSeparator4"
		
		searAndFilterToolStrip = dotNetObject "ToolStrip"
		searAndFilterToolStrip.name = "Main Tool Strip"
		searAndFilterToolStrip.text = "Main Tool Strip"
		searAndFilterToolStrip.BackColor = controlColour
		searAndFilterToolStrip.GripStyle = (dotNetClass "System.Windows.Forms.ToolStripGripStyle").Hidden
		searAndFilterToolStrip.Items.AddRange #(toolStripSearchLabel,toolStripSeachTextBox,toolStripTXDLabel, \
																toolStripTXDDisplay,toolStripSizeLabel,toolStripSizeDisplay,toolStripSeparator3)
		
		mainToolStrip = dotNetObject "ToolStrip"
		mainToolStrip.name = "Main Tool Strip"
		mainToolStrip.text = "Main Tool Strip"
		mainToolStrip.BackColor = controlColour
		mainToolStrip.GripStyle = (dotNetClass "System.Windows.Forms.ToolStripGripStyle").Hidden
		mainToolStrip.Items.AddRange #(toolStripObjectButton,toolStripTXDButton,toolStripSeparator1,toolStripDiffuseButton,toolStripNormalButton,toolStripSpecularButton,toolStripAlphaButton, \
													toolStripENVButton,toolStripSeparator2,toolStripSortLabel,toolStripSortDisplay,toolStripSeparator4)
		
		mainToolStrip.ImageScalingSize = dotNetObject "System.Drawing.Size" 32 32
		
		detailsMenuItem = dotNetObject "ToolStripMenuItem"
		detailsMenuItem.name = "details"
		detailsMenuItem.Text = "Details"
		
		dotnet.addEventHandler detailsMenuItem "Click" dispatchOnDisplayClicked
		
		imagesMenuItem = dotNetObject "ToolStripMenuItem"
		imagesMenuItem.name = "images"
		imagesMenuItem.Text = "Images"
		
		dotnet.addEventHandler imagesMenuItem "Click" dispatchOnDisplayClicked
		
		displayMenuItem = dotNetObject "ToolStripMenuItem"
		displayMenuItem.name = "display"
		displayMenuItem.Text = "Display..."
		displayMenuItem.DropDownItems.AddRange #(detailsMenuItem,imagesMenuItem)
		
		rightClickSeparator1 = dotNetObject "ToolStripSeparator"
		rightClickSeparator1.name = "rightClickSeparator1"
		
		removeMenuItem = dotNetObject "ToolStripMenuItem"
		removeMenuItem.name = "remove"
		removeMenuItem.Text = "Remove"
		
		dotnet.addEventHandler removeMenuItem "Click" dispatchOnRemoveClicked
		
		removeAllMenuItem = dotNetObject "ToolStripMenuItem"
		removeAllMenuItem.name = "removeAll"
		removeAllMenuItem.Text = "Remove All"
		
		dotnet.addEventHandler removeAllMenuItem "Click" dispatchOnRemoveAllClicked
		
		fromFileMenuItem = dotNetObject "ToolStripMenuItem"
		fromFileMenuItem.name = "fromFile"
		fromFileMenuItem.Text = "From File..."
		
		dotnet.addEventHandler fromFileMenuItem "Click" dispatchOnReplaceClicked
		
		fromBrowserMenuItem = dotNetObject "ToolStripMenuItem"
		fromBrowserMenuItem.name = "fromBrowser"
		fromBrowserMenuItem.Text = "From Browser..."
		
		dotnet.addEventHandler fromBrowserMenuItem "Click" dispatchOnReplaceClicked
		
		rightClickSeparator2 = dotNetObject "ToolStripSeparator"
		rightClickSeparator2.name = "rightClickSeparator2"
		
		replaceMenuItem = dotNetObject "ToolStripMenuItem"
		replaceMenuItem.name = "replace"
		replaceMenuItem.Text = "Replace..."
		replaceMenuItem.DropDownItems.AddRange #(fromBrowserMenuItem,fromFileMenuItem)
		
		textureMenuItem = dotNetObject "ToolStripMenuItem"
		textureMenuItem.name = "texture"
		textureMenuItem.Text = "Texture..."
		textureMenuItem.DropDownItems.AddRange  #(removeMenuItem,removeAllMenuItem,rightClickSeparator2,replaceMenuItem)
		
		rightClickSeparator3 = dotNetObject "ToolStripSeparator"
		rightClickSeparator3.name = "rightClickSeparator3"
		
		dockNoneMenuItem = dotNetObject "ToolStripMenuItem"
		dockNoneMenuItem.name = "none"
		dockNoneMenuItem.Text = "None"
		
		dotnet.addEventHandler dockNoneMenuItem "Click" dispatchOnDockChanged
		
		dockLeftMenuItem = dotNetObject "ToolStripMenuItem"
		dockLeftMenuItem.name = "left"
		dockLeftMenuItem.Text = "Left"
		
		dotnet.addEventHandler dockLeftMenuItem "Click" dispatchOnDockChanged
		
		dockRightMenuItem = dotNetObject "ToolStripMenuItem"
		dockRightMenuItem.name = "right"
		dockRightMenuItem.Text = "Right"
		
		dotnet.addEventHandler dockRightMenuItem "Click" dispatchOnDockChanged
		
		dockMenuItem = dotNetObject "ToolStripMenuItem"
		dockMenuItem.name = "dock"
		dockMenuItem.Text = "Dock..."
		dockMenuItem.DropDownItems.AddRange #(dockNoneMenuItem,dockLeftMenuItem,dockRightMenuItem)
		
		resetPanelPos = dotNetObject "ToolStripMenuItem"
		resetPanelPos.name = "resetPanelPos"
		resetPanelPos.Text = "Reset Position"
		
		dotnet.addEventHandler resetPanelPos "Click" dispatchOnresetPanelClicked
		
		propertyPanel = dotNetObject "ToolStripMenuItem"
		propertyPanel.name = "propertyPanel"
		propertyPanel.Text = "Propery Panel..."
		propertyPanel.DropDownItems.AddRange #(dockMenuItem,resetPanelPos)
		
		listViewRightClickMenu = dotNetObject "ContextMenuStrip"
		listViewRightClickMenu.Name = "listViewRightClickMenu"
		listViewRightClickMenu.Items.AddRange #(displayMenuItem,rightClickSeparator1,textureMenuItem,rightClickSeparator3,propertyPanel)
		
		textureListView = dotNetObject "ListView"
		textureListView.SuspendLayout()
		textureListView.name = "textureListView"
		textureListView.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").Fixed3D
		textureListView.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		textureListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None
		textureListView.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		textureListView.ShowItemToolTips = true
		textureListView.MultiSelect = false
		textureListView.view = (dotNetClass "System.Windows.Forms.View").LargeIcon
		textureListView.fullRowSelect = true
		textureListView.BackColor = controlColour_dark1
		textureListView.ContextMenuStrip = listViewRightClickMenu
		textureListView.HideSelection = false
		
		dotnet.addEventHandler textureListView "Click" dispatchOnTextureListViewClicked
		dotnet.addEventHandler textureListView "ItemSelectionChanged" dispatchOnTextureListViewSelectionChanged
		dotnet.addEventHandler textureListView "MouseDoubleClick" dispatchOnListViewMouseDoubleClick
		
		mainTableLayout.Controls.Add mainToolStrip 0 0
		mainTableLayout.Controls.Add textureListView 0 1
		mainTableLayout.Controls.Add searAndFilterToolStrip 0 2
		
		sceneBrowser.Controls.Add propertiesPanel
		sceneBrowser.Controls.Add mainTableLayout
		sceneBrowser.Controls.Add mainStatusStrip
		
		sceneBrowser.ShowModeless()
		
		initialiseListView()
		
		sceneBrowser
	)
)

if init_sceneBrowser_form != undefined then
(
	init_sceneBrowser_form.Close()
)

init_RSL_sceneBrowser = RSL_sceneBrowser()

init_sceneBrowser_form = init_RSL_sceneBrowser.createForm()