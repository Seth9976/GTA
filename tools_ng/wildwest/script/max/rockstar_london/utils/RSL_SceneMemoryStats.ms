
-- perforce integration script
filein "pipeline/util/p4.ms"

if RsMapSetupGlobals == undefined then
(
	fileIn "pipeline/export/maps/globals.ms"
)

-- dotNet class shortcuts script
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_dotNetClasses.ms")
-- dotNet UI functions script
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_dotNetUIOps.ms")

filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_SceneMemoryStructs.ms")

global RSL_SceneMemory
global RSL_SceneMemoryMaterialCallback

struct RSL_SceneMemoryStats
(
	---------------------------------------------------------------------------------------------------------------------------------------
	-- Struct variables
	---------------------------------------------------------------------------------------------------------------------------------------
	p4 = RsPerforce(),
	memoryLimitXml = rsConfig.toolsroot + "/etc/content/memorylimits.xml",
	ExpClass = dotNetClass "System.Xml.XPath.XPathExpression",
	
	localTXDArray = #(),
	parentTXDArray = #(),
	
	materialDataArray = #(),
	materialArray = #(),
	
	textureDataArray = #(),
-- 	textureNameArray = #(),
	
	objectDataArray = #(),
-- 	objectArray = #(),
	
	idxDontExport = getAttrIndex "Gta Object" "Dont Export",
	idxTXD = getattrindex "Gta Object" "TXD",
	idxFragProxy = getattrindex "Gta Object" "Is FragProxy",
	
	scale = 1.0,
	scalePC = 1.0,
	scale360 = 1.0,
	scalePS3 = 1.0,
	
	PCTextureLimit = 60.0,
	XboxTextureLimit = 20.0,
	PS3TextureLimit = 20.0,
	objectMemoryLimit = 20.0,
	
	mapFileTag,
	levelTag,
	
	updateType = #fullScene,
	preLoadSave = false,
	
	rotateAmount = 22.5,
	tick = 1,
	
	mousePos,
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- UI variables
	---------------------------------------------------------------------------------------------------------------------------------------
	MemoryForm,
	fullUpdateButton,
	platformCombo,
	
	mainTreeMenu,selectDisplayItem,
	mainTree,
	textureMemoryLabel,
	textureProgressLabel,
	objectMemoryLabel,
	objectProgressLabel,
	openMemoryXmlButton,
	
	threadTimer,
	updateThread = dotNetObject "CSharpUtilities.SynchronizingBackgroundWorker",
	lookupGradient,
	processImage = RS_dotNetObject.imageObject (RsConfigGetWildWestDir()+"/script/max/rockstar_london/images/processImage.png"),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	--
	-- FUNCTIONS
	--
	---------------------------------------------------------------------------------------------------------------------------------------
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- disableAccelerators() Called when the user enters any control that needs keyboard input e.g. a textBox
	---------------------------------------------------------------------------------------------------------------------------------------
	fn disableAccelerators s e =
	(
		enableAccelerators = false
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- perforceSynch()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn perforceSynch =
	(
		if (p4.connected()) then
		(
			p4.connect (project.intermediate)		
			local depotFiles = p4.local2depot (getFiles (project.independent + "/intermediate/levels/" + rsMapLevel + "/*.*"))
			p4.sync depotFiles
		)
		else
		(
			messageBox "You are not currently connected to perforce.\nNo files will be synched." title:"Warning..."
		)
	),
	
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
		
		case platformCombo.text of
		(
			"PC":(scale = scalePC)
			"360":(scale = scale360)
			"PS3":(scale = scalePS3)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getLimits()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getLimits navigator =
	(
		local objMemItter = navigator.Select(ExpClass.Compile("@objectmemorylimit"))
		objMemItter.MoveNext()
		
		objectMemoryLimit = readValue (objMemItter.current.value as stringStream)
		
		local textureMemItter = navigator.Select(ExpClass.Compile("platformtexturelimits/*"))
		
		while (textureMemItter.MoveNext()) do 
		(
			local memoryLimitItter = textureMemItter.Current.Select(ExpClass.Compile("@memorylimit"))
			memoryLimitItter.MoveNext()
			
			case textureMemItter.Current.name of
			(
				"pc":
				(
					PCTextureLimit = readValue (memoryLimitItter.current.value as stringStream)
				)
				"xbox":
				(
					XboxTextureLimit = readValue (memoryLimitItter.current.value as stringStream)
				)
				"ps3":
				(
					PS3TextureLimit = readValue (memoryLimitItter.current.value as stringStream)
				)
			)
		)
		
		format "Object:%\nTexture - PC:% 360:% PS3:%\n" objectMemoryLimit PCTextureLimit XboxTextureLimit PS3TextureLimit
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getMemoryLimits()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getMemoryLimits =
	(
		if (doesFileExist memoryLimitXml) then
		(
			local dataStream = dotNetObject "System.IO.StreamReader" memoryLimitXml
			
			local memoryXML = dotNetObject "System.Xml.XmlDocument"
			memoryXML.load dataStream
			
			local navigator = memoryXML.CreateNavigator()
			
			local levelItter = navigator.Select(ExpClass.Compile("memorylimits/levels/" + rsMapLevel))
			
			if levelItter.count == 1 then
			(
				levelItter.MoveNext()
				local mapFileItter = levelItter.current.select(ExpClass.Compile("mapfiles/" + RsMapName))
				
				if mapFileItter.count == 1 then
				(
					mapFileItter.moveNext()
					
					getLimits mapFileItter.current
				)
				else
				(
					getLimits levelItter.current
				)
			)
			else
			(
				local root = (navigator.select(ExpClass.Compile("memorylimits")))
				root.MoveNext()
				
				getLimits root.current
			)
			
			memoryXML = undefined
			dataStream.Dispose()
			
			local dgc = dotnetclass "system.gc"
			dgc.collect()
		)
		else
		(
			messageBox ("Unable to find memorylimit.xml. Make sure you do a get from perforce.\n" + memoryLimitXml) title:"Warning..."
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- loadTextureTagData()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn loadTextureTagData =
	(
		local mapFileXml = project.independent + "/intermediate/levels/" + rsMapLevel + "/" + (getFilenameFile maxFilename) + "_TextureTag.xml"
		local levelXml = project.independent + "/intermediate/levels/" + rsMapLevel + "/" + rsMapLevel + "_TextureTag.xml"
		
		if (doesFileExist mapFileXml) then
		(
			mapFileTag = dotNetObject "RSL.TextureTag.TagData" mapFileXml
		)
		
		if (doesFileExist levelXml) then
		(
			levelTag = dotNetObject "RSL.TextureTag.TagData" levelXml
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- readTXDData()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn readTXDData file =
	(
		if (doesFileExist file) then
		(
			local isGlobal = matchPattern file pattern:"global.txt"
			local dataStream = openFile file
			
			while not (eof dataStream) do 
			(
				local line = readLine dataStream
				
				if line == "txd" then
				(
					local name = (filterString (readLine dataStream) "= ")[2]
					
					if name != "root" then
					(
						local parent = (filterString (readLine dataStream) "= ")[2]
						
						-- if parent is "root", we've found a local parent TXD
						if parent == "root" then
						(
							skipToString dataStream "textures = "
							local count = readValue dataStream
							local textureArray = #()
							textureArray.count = count
							
							skipToNextLine dataStream
							
							for i = 1 to count do 
							(
								textureArray[i] = (filterString (readLine dataStream) "= ")[2]
							)
							
							local type = #local
							if isGlobal then type = #global
							
							local newParent = RSL_ParentTXDData name:name type:type textureArray:textureArray
							
							append parentTXDArray newParent
						)
						else
						(
							-- we've found a TXD that is linked to a parent TXD
							local newChild = dataPair name:name parent:parent
							
							append localTXDArray newChild
						)
					)
				)
			)
			
			close dataStream
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- generateLookupGradient()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn generateLookupGradient width =
	(
		lookupGradient = dotNetObject RS_dotNetClass.bitmapClass width 16
		local graphics = (dotNetClass "System.Drawing.Graphics").FromImage lookupGradient
		
		local startColour = RS_dotNetClass.colourClass.fromARGB 0 255 0
		local midColour = RS_dotNetClass.colourClass.fromARGB 255 200 0
		local endColour = RS_dotNetClass.colourClass.fromARGB 255 0 0
		local startPoint = RS_dotNetObject.pointObject [0,0]
		local endPoint = RS_dotNetObject.pointObject [width,0]
		
		local gradientBrush = dotNetObject "System.Drawing.Drawing2D.LinearGradientBrush" startPoint endPoint startColour endColour
		local colourBlend = dotNetObject "System.Drawing.Drawing2D.ColorBlend"
		colourBlend.Colors = #(startColour, midColour, endColour)
		colourBlend.Positions = #(0.0, 0.8, 1.0)
		gradientBrush.InterpolationColors = colourBlend
		
		graphics.FillRectangle gradientBrush (dotNetObject RS_dotNetClass.rectangleClass 0 0 width 16)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- generateGradientImage()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn generateGradientImage value limit control =
	(
		local result = dotNetObject RS_dotNetClass.bitmapClass control.width 16
		local graphics = (dotNetClass "System.Drawing.Graphics").FromImage result
-- 		graphics.InterpolationMode = (dotNetClass "System.Drawing.Drawing2D.InterpolationMode").NearestNeighbor
		
		local solidWhite = dotNetObject RS_dotNetClass.solidBushClass (RS_dotNetClass.colourClass.fromARGB 255 255 255)
		local solidBlack = dotNetObject RS_dotNetClass.solidBushClass (RS_dotNetClass.colourClass.fromARGB 64 0 0 0)
		local solidRed = dotNetObject RS_dotNetClass.solidBushClass (RS_dotNetClass.colourClass.fromARGB 255 0 0)
		
		local limitMark = control.width as float / 100 * 75.0
		generateLookupGradient (int limitMark)
		
		local xDimLimit = (limitMark / 100.0 * value)
		local overFlow = value - 100.0
		if xDimLimit > limitMark then xDimLimit == limitMark
		
		graphics.DrawImage lookupGradient (dotNetObject RS_dotNetClass.rectangleClass 0 0 xDimLimit 16) (dotNetObject RS_dotNetClass.rectangleClass 0 0 xDimLimit 16) (dotNetClass "System.Drawing.GraphicsUnit").Pixel
		
		if overFlow > 0 then
		(
			local xDimOver = (limitMark / 100.0 * overFlow)
			
			graphics.FillRectangle solidRed (dotNetObject RS_dotNetClass.rectangleClass (limitMark + 1) 0 xDimOver 16)
		)
		
		graphics.FillRectangle solidBlack (dotNetObject RS_dotNetClass.rectangleClass (limitMark - 1) 0 1 16)
		graphics.FillRectangle solidWhite (dotNetObject RS_dotNetClass.rectangleClass limitMark 0 1 16)
		graphics.FillRectangle solidBlack (dotNetObject RS_dotNetClass.rectangleClass (limitMark + 1) 0 1 16)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getTextureScale()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getTextureScale name parent =
	(
		local result = 1.0
		local textureDefLocal
		local textureDefLevel
		local textureDefGlobal
		
		if mapFileTag != undefined then	textureDefLocal = mapFileTag.findTexture name
		if levelTag != undefined then textureDefLevel = levelTag.findTexture name
		
		if parent != undefined and parent.type == #global then
		(
			if parent.tagData == undefined then
			(
				local parentFileXml = project.independent + "/intermediate/globaltexturetag/" + parent.name + "_texturetag.xml"
				
				if (doesFileExist parentFileXml) then
				(
					parent.tagData = dotNetObject "RSL.TextureTag.TagData" parentFileXml
					
					textureDefGlobal = parent.tagData.findTexture name
				)
			)
			else
			(
				textureDefGlobal = parent.tagData.findTexture name
			)
		)
		
		if textureDefGlobal == undefined then
		(
			if textureDefLevel == undefined then
			(
				if textureDefLocal != undefined then
				(
					result = textureDefLocal.Scale
				)
			)
			else
			(
				result = textureDefLevel.Scale
			)
		)
		else
		(
			result = textureDefGlobal.Scale
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getType()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getType material index =
	(
		local result
		local count = RstGetVariableCount material
		local tCount = 0
		
		if count != undefined and count > 0 then
		(
			for i = 1 to count do
			(
				if RstGetVariableType material i == "texmap" then
				(
					tCount += 1
					
					if tCount == index then
					(
						result = (RstGetVariableName material i)
					)
				)
			)
		)
		
		result
	),
	
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- compareName()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn compareName v1 v2 =
	(
		if toLower v1.name > toLower v2.name then 1
			else if toLower v1.name < toLower v2.name then -1
				else 0
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- compareHandle()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn compareHandle v1 v2 =
	(
		case of
		(
			(v1.handle > v2.handle): 1
			(v1.handle < v2.handle): -1
			default:0
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getParentTXD()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getParentTXD TXD =
	(
		local result
		
		for entry in parentTXDArray do 
		(
			if (stricmp entry.name TXD) == 0 then
			(
				result = entry
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- appendTextureIfUnique()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn appendTextureIfUnique textureData =
	(
		local found = false
		
		for entry in textureDataArray do 
		(
			if (stricmp entry.name textureData.name) == 0 and (stricmp entry.TXD textureData.TXD) == 0 then
			(
				found = true
			)
		)
		
		if not found then
		(
			append textureDataArray textureData
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getTextureData()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getTextureData material TXD realTXD =
	(
		local result = #()
		local parentTXD = getParentTXD realTXD
		
		case (classOf material) of
		(
			StandardMaterial:
			(
				local subTextureMap = getSubTexmap material 1
				local isAlpha = false
				
				if subTextureMap == undefined then
				(
					isAlpha = true
					subTextureMap = getSubTexmap material 2
				)
				
				local textureData = RSL_TextureMemoryData()
				
				if (classOf subTextureMap) == Bitmaptexture then
				(
					try
					(
						if subTextureMap.filename != "" then
						(
							textureData.name = toLower (getFilenameFile subTextureMap.filename)
							
							append textureData.filenameArray subTextureMap.filename
							
							if isAlpha then
							(
								local alphaTextureMap = getSubTexmap material 7
								
								if (classof alphaTextureMap) == Bitmaptexture and alphaTextureMap.filename != "" then
								(
									textureData.name += (toLower (getFilenameFile alphaTextureMap.filename))
									
									append textureData.filenameArray alphaTextureMap.filename
									
									textureData.alpha = isAlpha
								)
							)
							
							textureData.size = [subTextureMap.bitmap.width, subTextureMap.bitmap.height]
						)
					)
					catch(format "Failed to get stdMat bitmap texture data %\n" (getCurrentException());textureData = undefined)
				)
				else
				(
					textureData = undefined
				)
				
				if textureData != undefined then
				(
					textureData.type = "Diffuse Texture"
					textureData.materialArray = #(material)
					
					if (stricmp TXD realTXD) != 0 and parentTXD != undefined then
					(
						if findItem parentTXD.textureArray (toLower textureData.name) > 0 then
						(
							textureData.TXD = realTXD
						)
						else
						(
							textureData.TXD = TXD
						)
					)
					else
					(
						textureData.TXD = TXD
					)
					
					textureData.size *= getTextureScale textureData.name parentTXD
					
					append result textureData
					
					appendTextureIfUnique textureData
				)
				
				local textureCount = getNumSubTexmaps material
				
				for i = 1 to textureCount where i != 2 and i != 7 do
				(
					local subTextureMap = getSubTexmap material i
					local textureData = RSL_TextureMemoryData()
					
					if (classOf subTextureMap) == Bitmaptexture then
					(
						try
						(
							if subTextureMap.filename != "" then
							(
								textureData.name = toLower (getFilenameFile subTextureMap.filename)
								textureData.size = [subTextureMap.bitmap.width, subTextureMap.bitmap.height]
								
								append textureData.filenameArray subTextureMap.filename
							)
						)
						catch(format "Failed to get stdMat bitmap texture data %\n" (getCurrentException());textureData = undefined)
					)
					else
					(
						textureData = undefined
					)
					
					if textureData != undefined then
					(
						textureData.type = "Specular Texture"
						
						if i == 9 then
						(
							texture.type = "Bump Texture"
						)
						
						textureData.materialArray = #(material)
						
						if (stricmp TXD realTXD) != 0 and parentTXD != undefined then
						(
							if findItem parentTXD.textureArray (toLower textureData.name) > 0 then
							(
								textureData.TXD = realTXD
							)
							else
							(
								textureData.TXD = TXD
							)
						)
						else
						(
							textureData.TXD = TXD
						)
						
						textureData.size *= getTextureScale textureData.name parentTXD
						
						append result textureData
						
						appendTextureIfUnique textureData
					)
				)
			)
			Rage_Shader:
			(
				local isAlpha = RstGetIsAlphaShader material
				local textureCount = getNumSubTexmaps material
				if isAlpha then textureCount /= 2
				
				for i = 1 to textureCount do 
				(
					local texture = getSubTexmap material i
					
					if texture != undefined then
					(
						local textureData = RSL_TextureMemoryData()
						
						case (classof texture) of
						(
							Bitmaptexture:
							(
								try
								(
									textureData.name = toLower (getFilenameFile texture.filename)
									textureData.filenameArray = #(texture.filename)
									
									if isAlpha then
									(
										local alphaTextureMap = getSubTexmap material (i + textureCount)
										
										if (classof alphaTextureMap) == Bitmaptexture and alphaTextureMap.filename != "" and (doesFileExist alphaTextureMap.filename) then
										(
											textureData.name += (toLower (getFilenameFile alphaTextureMap.filename))
											textureData.hasAlpha = true
											textureData.filenameArray[2] = alphaTextureMap.filename
										)
									)
									
									textureData.size = [texture.bitmap.width, texture.bitmap.height]
								)
								
								catch(format "Failed to get rage shader bitmap texture data %\n" (getCurrentException());textureData = undefined)
							)
							CompositeTexturemap:
							(
								local compositeCount = getNumSubTexmaps texture
								local failed = false
								
								for c = 1 to compositeCount while not failed do
								(
									local compTextureMap = getSubTexmap texture c
									
									try
									(
										if (classof compTextureMap) == Bitmaptexture and compTextureMap.filename != "" then
										(
											textureData.name += toLower (getFilenameFile compTextureMap.filename)
											
											append textureData.filenameArray compTextureMap.filename
											
											local compSize = [compTextureMap.bitmap.width, compTextureMap.bitmap.height]
											if (length textureData.size) < (length compSize) then
											(
												textureData.size = compSize
											)
										)
									)
									catch(format "Failed to get rage shader composite texture data %\n" (getCurrentException());failed = true)
								)
								
								if failed then
								(
									textureData = undefined
								)
							)
						)
						
						if textureData != undefined then
						(
							textureData.type = getType material i
							textureData.materialArray = #(material)
							
							if (stricmp TXD realTXD) != 0 and parentTXD != undefined then
							(
								if findItem parentTXD.textureArray (toLower textureData.name) > 0 then
								(
									textureData.TXD = realTXD
								)
								else
								(
									textureData.TXD = TXD
								)
							)
							else
							(
								textureData.TXD = TXD
							)
							
							textureData.size *= getTextureScale textureData.name parentTXD
							
							append result textureData
							
							appendTextureIfUnique textureData
						)
					)
				)
			)
			DirectX_9_Shader:
			(
				if material.renderMaterial != undefined and (classOf material.renderMaterial) == Rage_Shader then
				(
					getTextureData material.renderMaterial TXDArray
				)
				else
				(
					local textureCount = (getNumSubTexmaps material)
					
					for i = 1 to textureCount do 
					(
						local texture = getSubTexmap material i
						
						if texture != undefined then
						(
							local textureData = RSL_TextureMemoryData()
							
							if (classOf texture) == Bitmaptexture then
							(
								try
								(
									if texture.filename != "" then
									(
										textureData.name = toLower (getFilenameFile texture.filename)
										textureData.size = [texture.bitmap.width, texture.bitmap.height]
										
										append textureData.filenameArray texture.filename
									)
								)
								catch(format "Failed to get DX9 bitmap texture data %\n" (getCurrentException());textureData = undefined)
							)
							else
							(
								textureData = undefined
							)
							
							if textureData != undefined then
							(
								texture.type = if (mod i 2) == 0 then "Diffuse Texture" else "Bump Texture"
								textureData.materialArray = #(material)
								
								if (stricmp TXD realTXD) != 0 and parentTXD != undefined then
								(
									if findItem parentTXD.textureArray (toLower textureData.name) > 0 then
									(
										textureData.TXD = realTXD
									)
									else
									(
										textureData.TXD = TXD
									)
								)
								else
								(
									textureData.TXD = TXD
								)
								
								textureData.size *= getTextureScale textureData.name parentTXD
								
								append result textureData
								
								appendTextureIfUnique textureData
							)
						)
					)
				)
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getValidChildrenRec()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getValidChildrenRec object &result =
	(
		for child in object.children do
		(
			if (GetAttrClass child) == "Gta Object" and (classOf child) != XRefObject and not (getAttr child idxDontExport) and not (getAttr object idxFragProxy) then
			(
				append result child
				
				getValidChildrenRec child &result 
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- hasMatID()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn hasMatID object ID =
	(
		local result = false
		local testMesh = snapshotAsMesh object
		
		for f in testMesh.faces while not result do 
		(
			if (getFaceMatID testMesh f.index) == ID then
			(
				result = true
			)
		)
		
		delete testMesh
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getMatIDs()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getMatIDs object =
	(
		local result = #()
		
		local testMesh = snapshotAsMesh object
		
		for f in testMesh.faces do 
		(
			appendIfUnique result (getFaceMatID testMesh f.index)
		)
		
		delete testMesh
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getRealTXD()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getRealTXD TXD =
	(
		local result = TXD
		
		for entry in localTXDArray do 
		(
			if stricmp entry.name TXD == 0 then
			(
				result = entry.parent
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- collectMaterialData()
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn collectMaterialData material object =
	(
		if material != undefined then
		(
			local TXD = toLower (getAttr object.node idxTXD)
			local realTXD = getRealTXD TXD
			local index = findItem materialArray material
			
			if index > 0 then
			(
				local materialData = materialDataArray[index]
				
				appendIfUnique materialData.objectArray object.node
				materialData.appendTXD realTXD
				
				object.appendMaterial materialData
			)
			else
			(
				case (classOf material) of
				(
					Standardmaterial:
					(
						local materialData = RSL_RageShaderMemoryData name:material.name material:material objectArray:#(object.node) TXDArray:#(realTXD)
						materialData.textureDataArray = getTextureData material TXD realTXD
						
						object.appendMaterial materialData
						
						append materialDataArray materialData
						append materialArray material
					)
					Rage_Shader:
					(
						local materialData = RSL_RageShaderMemoryData name:material.name material:material objectArray:#(object.node) TXDArray:#(realTXD)
						materialData.textureDataArray = getTextureData material TXD realTXD
						
						object.appendMaterial materialData
						
						append materialDataArray materialData
						append materialArray material
					)
					DirectX_9_Shader:
					(
						local materialData = RSL_RageShaderMemoryData name:material.name material:material objectArray:#(object.node) TXDArray:#(realTXD)
						materialData.textureDataArray = getTextureData material TXD realTXD
						
						object.appendMaterial materialData
						
						append materialDataArray materialData
						append materialArray material
					)
					Multimaterial:
					(
						local matIDs = getMatIDs object.node
						local matArray = #()
						
						for i = 1 to material.materialList.count do 
						(
							if (findItem matIDs material.materialIDList[i]) > 0 then
							(
								append matArray material.materialList[i]
							)
						)
						
						collectMaterialData matArray object
					)
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- collectSceneData()
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn collectSceneData object parent:undefined =
	(
		if updateThread.CancellationPending then
		(
			e.cancel = true
		)
		else
		(
			if (GetAttrClass object) == "Gta Object" and (classOf object) != XRefObject and not (getAttr object idxDontExport) then
			(
				local children = #()
				
				if parent == undefined then
				(
					getValidChildrenRec object &children
				)
				
				local objectData = RSL_ObjectMemoryData name:object.name node:object handle:object.handle
				collectMaterialData object.material objectData
				
				if children.count > 0 then
				(
					collectSceneData children parent:objectData
				)
				
				if parent != undefined then
				(
					objectData.parent = parent.name
					append parent.childArray objectData
				)
				else
				(
					objectData.getObjectColour lookupGradient
					append objectDataArray objectData
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- fullSceneUpdate()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn fullSceneUpdate e =
	(
		materialDataArray = #()
		materialArray = #()
		textureDataArray = #()
-- 		textureNameArray = #()
		objectDataArray = #()
-- 		objectArray = #()
		
		local materials = (getClassInstances Rage_Shader) + (getClassInstances Standardmaterial) + (getClassInstances DirectX_9_Shader)
		
		start = timeStamp()
		
		collectSceneData rootNode.Children
		
		qSort materialDataArray compareName
		qSort textureDataArray compareName
		qSort objectDataArray compareName
		
		end = timeStamp()
		format "Processing took % seconds\n" ((end - start) / 1000.0)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- materialUpdate()
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn materialUpdate material =
	(
		
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- objectUpdate()
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn objectUpdate object =
	(
		
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getLookupColour()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getLookupColour value=
	(
		local xPos = int (256.0 / 100.0 * value) - 1
		
		lookupGradient.getPixel xPos 0
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- setTextureMemoryColour()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn setTextureMemoryLimitInfo memory =
	(
		if textureProgressLabel.backgroundImage != undefined then
		(
			textureProgressLabel.backgroundImage.Dispose()
		)
		
		case platformCombo.text of
		(
			"PC":
			(
				local value = memory / PCTextureLimit * 100.0
				
				textureProgressLabel.backGroundImage = generateGradientImage value PCTextureLimit textureProgressLabel
			)
			"360":
			(
				local value = memory / XboxTextureLimit * 100.0
				
				textureProgressLabel.backGroundImage = generateGradientImage value XboxTextureLimit textureProgressLabel
			)
			"PS3":
			(
				local value = memory / PS3TextureLimit * 100.0
				
				textureProgressLabel.backGroundImage = generateGradientImage value PS3TextureLimit textureProgressLabel
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getMemory()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getMemory texturesOnly:false =
	(
		local textureMemory = 0
		local objectMemory = 0
		
		case platformCombo.text of
		(
			"PC":(scale = scalePC)
			"360":(scale = scale360)
			"PS3":(scale = scalePS3)
		)
		
		for mat in materialDataArray do 
		(
			mat.getMemory scale
		)
		
		for tex in textureDataArray do 
		(
			textureMemory += tex.memory
		)
		
		textureMemory /= 1024.0
		textureMemoryLabel.text = " Texture Memory: " + (formattedPrint textureMemory format:".2f") + " MB"
		setTextureMemoryLimitInfo textureMemory
		
		if not texturesOnly then
		(
			for obj in objectDataArray do 
			(
				obj.getMemory()
				objectMemory += obj.memory
			)
			
			objectMemory /= 1024.0
			objectMemoryLabel.text = " Object Memory: " + (formattedPrint objectMemory format:".2f") + " MB"
			
			local value = objectMemory / objectMemoryLimit * 100.0
			
			objectProgressLabel.backGroundImage = generateGradientImage value objectMemoryLimit objectProgressLabel
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- updateMemoryBars()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn updateMemoryBars =
	(
		local textureMemory = 0
		local objectMemory = 0
		
		for tex in textureDataArray do 
		(
			textureMemory += tex.memory
		)
		
		textureMemory /= 1024.0
		textureMemoryLabel.text = " Texture Memory: " + (formattedPrint textureMemory format:".2f") + " MB"
		setTextureMemoryLimitInfo textureMemory
		
		for obj in objectDataArray do 
		(
			objectMemory += obj.memory
		)
		
		objectMemory /= 1024.0
		objectMemoryLabel.text = " Object Memory: " + (formattedPrint objectMemory format:".2f") + " MB"
		
		local value = objectMemory / objectMemoryLimit * 100.0
		
		objectProgressLabel.backGroundImage = generateGradientImage value objectMemoryLimit objectProgressLabel
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- AddToTree()
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn AddToTree data treeview =
	(
		data.toTreeView treeview data lookupGradient
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getMemory()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn postUpdate =
	(
		mainTree.nodes.clear()
		
		local materialNode = mainTree.nodes.add ("Materials: " + materialDataArray.count as String)
		local textureNode = mainTree.nodes.add ("Textures: " + textureDataArray.count as String)
		local objectNode = mainTree.nodes.add ("Objects: " + objectDataArray.count as String)
		
		AddToTree materialDataArray materialNode
		AddToTree textureDataArray textureNode
		AddToTree objectDataArray objectNode
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- materialChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn materialChanged event nodes =
	(
		if not updateThread.IsBusy and not preLoadSave then
		(
			fullUpdateButton.text = "Processing"
			fullUpdateButton.image = processImage
			threadTimer.enabled = true
			updateThread.RunWorkerAsync()
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- cb_filepreLoadSave()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn cb_filePreLoadSave =
	(
		preLoadSave = true
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getRotatedImage()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getRotatedImage =
	(
		local result = dotNetObject RS_dotNetClass.bitmapClass processImage.width processImage.height
		local graphics = (dotNetClass "System.Drawing.Graphics").FromImage result
		graphics.InterpolationMode = (dotNetClass "System.Drawing.Drawing2D.InterpolationMode").HighQualityBicubic
		
		graphics.TranslateTransform (result.Width / 2.0) (result.Height / 2.0)
		graphics.RotateTransform (tick * rotateAmount)
		graphics.TranslateTransform -(result.Width / 2.0) -(result.Height / 2.0)
		
		graphics.drawImage processImage (RS_dotNetObject.pointObject [0,0])
		
		result
	),
	
	
	
	---------------------------------------------------------------------------------------------------------------------------------------
	--
	-- UI FUNCTIONS
	--
	---------------------------------------------------------------------------------------------------------------------------------------
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchOnFormClosing() Dispatches onFormClosing() Called when the user closes collision ops
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchOnFormClosing s e =
	(
		RSL_SceneMemory.onFormClosing s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- onFormClosing() Called when collision ops is closed
	---------------------------------------------------------------------------------------------------------------------------------------
	fn onFormClosing s e =
	(
		if updateThread.IsBusy then
		(
			threadTimer.enabled = false
			fullUpdateButton.image.Dispose()
			updateThread.CancelAsync()
		)
		
-- 		RSL_SceneMemoryMaterialCallback = undefined 
-- 		callbacks.removeScripts id:#RSL_SceneMemory_CB
		gc()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchOnFormResize() Dispatches formResize() Called when the user resizes the form
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchOnFormResize s e =
	(
		RSL_SceneMemory.formResize s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- formResize() Does nothing, only used for debug
	---------------------------------------------------------------------------------------------------------------------------------------
	fn formResize s e =
	(
-- 		format "w:% h:%\n" s.size.width s.size.height
		if lookupGradient != undefined then
		(
			updateMemoryBars()
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchFullUpdateClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchFullUpdateClick s e =
	(
		RSL_SceneMemory.fullUpdateClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- fullUpdateClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn fullUpdateClick s e =
	(
		if not updateThread.IsBusy then
		(
			tick = 1
			loadTextureTagData()
			fullUpdateButton.text = "Processing"
			fullUpdateButton.image = processImage
			threadTimer.enabled = true
			updateThread.RunWorkerAsync()
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchPlatformChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchPlatformChanged s e =
	(
		RSL_SceneMemory.platformChanged s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- platformChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn platformChanged s e =
	(
		getMemory texturesOnly:true
		postUpdate()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchSelectDisplayClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchSelectDisplayClick s e =
	(
		RSL_SceneMemory.selectDisplayClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- selectDisplayClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn selectDisplayClick s e =
	(
		if mainTree.selectedNode != undefined then
		(
			local data = mainTree.selectedNode.tag.value
			case (classOf data) of
			(
				RSL_TextureMemoryData:
				(
					for entry in data.filenameArray do
					(
						try
						(
							display (openBitmap entry)
						)
						catch()
					)
				)
				RSL_RageShaderMemoryData:
				(
					meditMaterials[activeMeditSlot] = data.material
					
					if not (MatEditor.isOpen()) then
					(
						MatEditor.Open()
					)
				)
			)
		)
	),
	
	
	fn dispatchMainTreeMenuOpening s e =
	(
		RSL_SceneMemory.mainTreeMenuOpening s e
	),
	
	
	fn mainTreeMenuOpening s e =
	(
		local mousePoint = mainTree.PointToClient mainTree.Cursor.Position
		local hitNode = mainTree.getNodeAt mousePoint
		
		if hitNode != undefined then
		(
			if mainTree.selectedNode != hitNode then
			(
				mainTree.selectedNode = hitNode
			)
			
			if hitNode.tag != undefined then
			(
				case (classOf hitNode.tag.value) of
				(
					default:(e.Cancel = true)
					RSL_TextureMemoryData:
					(
						selectDisplayItem.text = "Display Source Textures"
					)
					RSL_RageShaderMemoryData:
					(
						selectDisplayItem.text = "Put To Material Editor"
					)
				)
			)
			else
			(
				e.Cancel = true
			)
		)
		else
		(
			e.Cancel = true
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchMainTreeSelect()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchMainTreeSelect s e =
	(
		RSL_SceneMemory.mainTreeSelect s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- mainTreeSelect()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn mainTreeSelect s e =
	(
		if s.selectedNode != undefined and s.selectedNode.Tag != undefined then
		(
			local data = s.selectedNode.Tag.Value
			
			case (classOf data) of
			(
				RSL_ObjectMemoryData:
				(
					select data.node
					max zoomext sel
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchExpandClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchExpandClick s e =
	(
		RSL_SceneMemory.expandClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- expandClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn expandClick s e =
	(
		case s.name of
		(
			"materialsExpandButton":
			(
				if s.tag.value then
				(
					listsTableLayout.RowStyles.Item[0].height = 22
					s.tag = dotNetMXSValue false
				)
				else
				(
					listsTableLayout.RowStyles.Item[0].height = 128
					s.tag = dotNetMXSValue true
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchOpenMemoryClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchOpenMemoryClick s e =
	(
		RSL_SceneMemory.openMemoryClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- openMemoryClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn openMemoryClick s e =
	(
		ShellLaunch "notepad++.exe" memoryLimitXml
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchThreadTimerTick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchThreadTimerTick s e =
	(
		RSL_SceneMemory.threadTimerTick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- threadTimerTick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn threadTimerTick s e =
	(
		tick += 1
		
		if not updateThread.IsBusy then
		(
			threadTimer.enabled = false
			getMemory()
			
			postUpdate()
			
			fullUpdateButton.text = "Update"
			fullUpdateButton.image = undefined
			
			preLoadSave = false
		)
		else
		(
			fullUpdateButton.image = (getRotatedImage())
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchRunUpdateThread()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchRunUpdateThread s e =
	(
		RSL_SceneMemory.runUpdateThread s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- runUpdateThread()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn runUpdateThread s e =
	(
		case updateType of
		(
			#fullScene:
			(
				fullSceneUpdate e
			)
			#material:
			(
				
			)
			#object:
			(
				
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createForm() Creates the main form
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createForm =
	(
		clearListener()
		
		RsMapSetupGlobals()
		
		if rsMapLevel != "" then
		(
			--In this case, we're going to use a standard form rather than the custom maxForm written for max. this is because I want to change the 
			-- form back colour which you can't do if you use the custom maxForm. For this to work, we need to set the parent of the form to be Max. 
			-- USING THIS TYPE OF FORM MEANS WE NEED TO DISSABLE ACCELERATORS WHEN WE FOCUS ON A CONTROL THAT TAKES
			-- KEY PRESSES SUCH AS SPINNERS AND TEXT BOXES
			
			--Get the max handle pointer.
			local maxHandlePointer=(Windows.GetMAXHWND())
			
			--Convert the HWND handle of Max to a dotNet system pointer
			local sysPointer = DotNetObject "System.IntPtr" maxHandlePointer
			
			--Create a dotNet wrapper containing the maxHWND
			local maxHwnd = DotNetObject "MaxCustomControls.Win32HandleWrapper" sysPointer
			
			MemoryForm = RS_dotNetUI.form "MemoryForm" text:" R* Memory Stats" size:[164, 244] max:[2048, 2048] min:[164, 244] borderStyle:RS_dotNetPreset.FB_SizableToolWindow
			MemoryForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
			dotnet.addEventHandler MemoryForm "FormClosing" dispatchOnFormClosing
			dotnet.addEventHandler MemoryForm "Enter" disableAccelerators
			dotnet.addEventHandler MemoryForm "Resize" dispatchOnFormResize
			
			fullUpdateButton = RS_dotNetUI.Button "fullUpdateButton" text:"Update" dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 0)
			fullUpdateButton.ImageAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleRight
			dotnet.addEventHandler fullUpdateButton "click" dispatchFullUpdateClick
			
			platformCombo = RS_dotNetUI.ToolStripCombo "platformCombo" text:"360"
			platformCombo.FlatStyle = RS_dotNetPreset.FS_System
			platformCombo.AutoSize = false
			platformCombo.width = 144
			platformCombo.Items.AddRange #("PC", "360", "PS3")
			dotnet.addEventHandler platformCombo "SelectedIndexChanged" dispatchPlatformChanged
			
			platformToolStrip = RS_dotNetUI.ToolStrip "platformToolStrip" dockStyle:RS_dotNetPreset.DS_Fill
			platformToolStrip.GripStyle = (dotNetClass "System.Windows.Forms.ToolStripGripStyle").Hidden
			platformToolStrip.items.addRange #(platformCombo)
			
			selectDisplayItem = RS_dotNetUI.ToolStripMenuItem "selectDisplayItem" text:"Show/Display"
			dotnet.addEventHandler selectDisplayItem "Click" dispatchSelectDisplayClick
			
			mainTreeMenu = RS_dotNetUI.ContextMenuStrip "TXDTreeMenu" items:#(selectDisplayItem)
			dotNet.addEventHandler mainTreeMenu "Opening" dispatchMainTreeMenuOpening
			
			mainTree = RS_dotNetUI.treeView "mainTree" dockStyle:RS_dotNetPreset.DS_Fill
			mainTree.Sorted = false
			mainTree.FullRowSelect = true
			mainTree.LabelEdit = false
			mainTree.AllowDrop = false
			mainTree.ContextMenuStrip = mainTreeMenu
			mainTree.BackColor = (DotNetClass "System.Drawing.SystemColors").Control --InactiveBorder			
			dotnet.addEventHandler mainTree "AfterSelect" dispatchMainTreeSelect
			
			textureMemoryLabel = RS_dotNetUI.Label "textureMemoryLabel" text:(" Texture Memory:") \
													textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
													dockStyle:RS_dotNetPreset.DS_Fill 
			
			textureProgressLabel = RS_dotNetUI.Label "textureProgressLabel" text:"" \
													textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_FixedSingle \
													dockStyle:RS_dotNetPreset.DS_Fill \
													margin:(RS_dotNetObject.paddingObject 4)
-- 			textureProgressLabel.BackgroundImageLayout = (dotNetClass "System.Windows.Forms.ImageLayout").Stretch
			
			objectMemoryLabel = RS_dotNetUI.Label "objectMemoryLabel" text:(" Object Memory:") \
													textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
													dockStyle:RS_dotNetPreset.DS_Fill 
			
			objectProgressLabel = RS_dotNetUI.Label "objectProgressLabel" text:"" \
													textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_FixedSingle \
													dockStyle:RS_dotNetPreset.DS_Fill \
													margin:(RS_dotNetObject.paddingObject 4)
-- 			objectProgressLabel.BackgroundImageLayout = (dotNetClass "System.Windows.Forms.ImageLayout").Stretch
			
			openMemoryXmlButton = RS_dotNetUI.Button "openMemoryXmlButton" text:"Memory Limit Xml" dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 0)
			dotnet.addEventHandler openMemoryXmlButton "click" dispatchOpenMemoryClick
			
			threadTimer = dotNetObject "Timer"
			threadTimer.interval = 33.33
			threadTimer.enabled = false
			dotNet.addEventHandler threadTimer "Tick" dispatchThreadTimerTick
			
			updateThread.WorkerSupportsCancellation = true
			dotNet.addEventHandler updateThread "DoWork" dispatchRunUpdateThread
			
			mainTableLayout = RS_dotNetUI.tableLayout "mainTableLayout" text:"mainTableLayout" collumns:#((dataPair type:"Percent" value:50)) \
										rows:#((dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24) \
										,(dataPair type:"percent" value:50),(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:16) \
										,(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:16)) dockStyle:RS_dotNetPreset.DS_Fill
			
			mainTableLayout.controls.add openMemoryXmlButton 0 0
			mainTableLayout.controls.add fullUpdateButton 0 1
			mainTableLayout.controls.add platformToolStrip 0 2
			mainTableLayout.controls.add mainTree 0 3
			mainTableLayout.controls.add textureMemoryLabel 0 4
			mainTableLayout.controls.add textureProgressLabel 0 5
			mainTableLayout.controls.add objectMemoryLabel 0 6
			mainTableLayout.controls.add objectProgressLabel 0 7
			
			MemoryForm.controls.add mainTableLayout
			
			MemoryForm.show maxHwnd
			
			dotNet.loadAssembly (RsConfigGetWildWestDir()+"script/max/rockstar_london/dll/RSL.TextureTag.dll")
			
			setPlatformScales()
			getMemoryLimits()
			perforceSynch()
			loadTextureTagData()
			readTXDData (RsConfigGetContentDir() + "txdparents/" + RsMapName + ".txt")
			readTXDData (RsConfigGetContentDir() + "txdparents/global.txt")
			
			generateLookupGradient 256
			
			tick = 1
			fullUpdateButton.text = "Processing"
			fullUpdateButton.image = processImage
			threadTimer.enabled = true
			updateThread.RunWorkerAsync()
			
-- 			callbacks.addScript #filePreOpenProcess "RSL_SceneMemory.cb_filePreLoadSave()" id:#RSL_SceneMemory_CB
-- 			callbacks.addScript #filepreLoadSaveProcess "RSL_SceneMemory.cb_filePreLoadSave()" id:#RSL_SceneMemory_CB
			
-- 			RSL_SceneMemoryMaterialCallback = NodeEventCallback \ --mouseUp:true delay:1000
-- 			materialStructured:RSL_SceneMemory.materialChanged \
-- 			materialOtherEvent:RSL_SceneMemory.materialChanged
		)
	)
)

-- if the global struct instance is not undefined the form is probably open so we close it
if RSL_SceneMemory != undefined then
(
	try
	(
		RSL_SceneMemory.MemoryForm.close()
	)
	catch()
)

RSL_SceneMemory = RSL_SceneMemoryStats()
RSL_SceneMemory.createForm()
