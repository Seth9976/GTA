global init_RSL_TextureTag

fileIn "pipeline/util/xml.ms"
filein (RsConfigGetWildWestDir() + "script/max/Rockstar_London/pipeline/RSL_LevelConfig.ms")
--filein (RsConfigGetWildWestDir() + "script/max/rockstar_london/pipeline/rsl_p4.ms")
filein "pipeline/util/p4.ms"
dotnet.loadAssembly (RsConfigGetWildWestDir() + "script/max/Rockstar_London/dll/RGLExportHelpers.dll")

struct RSL_TextureOutput
(
	name,
	alpha,
	composites,
	filename,
	size
)

struct RSL_TextureTag
(
	projectConfig = project.globalConfig,
	outputXml = RsConfig.toolsconfig + "/content/output.xml",
	helpLink = "https://mp.rockstargames.com/index.php/Texture_Tagger",
	localConfigINI = (RsConfigGetWildWestDir() + "script/max/Rockstar_London/helpers/TextureTag.ini"),
	bitmapArray = #(),
	usedCountArray = #(),
	
	filterArray = #("A","B","C","D"),
	sizes = #("100.0%","50.0%","25.0%","12.5%"),
	rootPath = project.independent + ("\\intermediate\\levels\\"),
	XMLFile,
	xmlStruct,
	foundElement = undefined,
	foundAttribute = undefined,
	
	scalePC = 1.0,
	scale360 = 1.0,
	scalePS3 = 1.0,
	
	memory1024 = 699192,
	memory1024Alpha = 1398256,
	
	textureNodes,
	workPath = systemTools.getEnvVariable "RSG_ROOTDIR",
	
	listViewColumns = #("Name","Composite","Alpha","Used","Input","PC","XBox360", "PS3", "Memory", "Scale", "Filter"),
	platforms = #("PC","XBox360","PS3"),
	types = #("Diffuse","Specular", "Normal", "Environment"),
	
	preIsolateArray = #(),
	bitmapDisplay,
	alphaDisplay,
	
	filterType = #("*_dm","*_d"),
	
	scaleModified = true,
	--=-=-=-=-=-=-=-=-=-=-=-=-= dotNet control variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	TextureTagForm,mainTableLayout,textureListView,isolateButton,scaleCombo,textureCount,memoryCount,toolStripMemoryCombo,
	
	processForm,progress1,
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= preset colours =-=-=-=-=-=-=-=-=-=-=-=-=--
	controlColour = (dotNetClass "System.Drawing.Color").Gainsboro,
	controlColour_dark2 = (dotNetClass"System.Drawing.SystemColors").ControlDarkDark,
	controlColour_dark1 = (dotNetClass"System.Drawing.Color").Silver,
	
	warningColour = (dotNetClass"System.Drawing.Color").fromARGB 226 167 98,
	errorColour = (dotNetClass"System.Drawing.Color").fromARGB 226 98 98,
	
	mouseOverColour = (dotNetClass"System.Drawing.Color").fromARGB 223 193 159,
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= dotNet UI presets =-=-=-=-=-=-=-=-=-=-=-=-=--
	dockStyle = dotNetClass "System.Windows.Forms.DockStyle",
	formBorderStyle = dotNetClass "System.Windows.Forms.FormBorderStyle",
	columnStyle = dotNetClass "System.Windows.Forms.ColumnStyle",
	FlatStyle = dotNetClass "System.Windows.Forms.FlatStyle",
	sizeType = dotNetClass "System.Windows.Forms.SizeType",
	FontLarge = dotNetObject "System.Drawing.Font" "Trebuchet MS" 12 (dotNetClass "System.Drawing.FontStyle").bold,
	FontMedium = dotNetObject "System.Drawing.Font" "Trebuchet MS" 8.0 (dotNetClass "System.Drawing.FontStyle").bold,
	FontStandard = dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 (dotNetClass "System.Drawing.FontStyle").Regular,
	FontSmall = dotNetObject "System.Drawing.Font" "Small Fonts" 6.0 (dotNetClass "System.Drawing.FontStyle").Regular,	--Regular --Italic
	listViewFont = dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 (dotNetClass "System.Drawing.FontStyle").bold,
	decimalConverterClass = dotNetClass "RGLExportHelpers.DecimalConverter",
	
	fn loadProgress location:(getMAXWindowSize() / 2) =
	(
		processForm = dotNetObject "MaxCustomControls.MaxForm"
		
		processForm.Size = dotNetObject "System.Drawing.Size" 256 48
		processForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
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
		
		processForm.location.x = location.x - (processForm.width / 2)
		processForm.location.y = location.y - (processForm.height / 2)
		
		progress1.Value = 0.0
	),
	
	fn readLocalConfigINI =
	(
		local INIFile = getFiles localConfigINI
		
		if INIFile.count > 0 then
		(
			local formPosition = readValue ((getINISetting localConfigINI "Main" "Position") as stringStream)
			
			TextureTagForm.location.x = formPosition.x
			TextureTagForm.location.y = formPosition.y
		)
	),
	
	fn writeLocalConfigINI =
	(
		local INIFile = getFiles localConfigINI
		
		if INIFile.count == 0 then
		(
			local newFile = createFile localConfigINI
			close newFile
		)
		
		setINISetting localConfigINI "Main" "Position" ([TextureTagForm.location.x,TextureTagForm.location.y] as string)
	),
	
	fn assignIcon control file =
	(
		if file != undefined then
		(
			control.Icon = (dotNetObject "System.Drawing.Icon" file)
			
		)
-- 		else print file
	),	
	
	fn recurseElementNameSearch element searchString =
	(
		for i = 0 to element.ChildNodes.Count - 1 do
		(
			local currentNode = element.ChildNodes.Item[i]
			
			if currentNode.name == searchString then
			(
				foundElement = currentNode
			)
			else
			(
				recurseElementNameSearch currentNode searchString
			)
		)
	),
	
	fn recurseElementAtributeSearch element searchString =
	(
		for i = 0 to element.ChildNodes.Count - 1 do
		(
			local currentNode = element.ChildNodes.Item[i]
			
			if currentNode.name == "in" then
			(
				for a = 0 to currentNode.Attributes.count - 1 do
				(
					local currentAttribute = currentNode.Attributes.Item[a]
					
					if currentAttribute.value == searchString then
					(
						try
						(
							foundAttribute = currentNode.Attributes.Item[3].value
						)
						catch(foundAttribute = undefined)
					)
				)
			)
			
			if foundAttribute == undefined then
			(
				recurseElementAtributeSearch currentNode searchString
			)
		)
	),
	
	fn readGlobalConfig =
	(
		local globalXmlStruct = XmlDocument()
		globalXmlStruct.init()		
		globalXmlStruct.load projectConfig
		
		foundElement = undefined
		recurseElementNameSearch globalXmlStruct.document.DocumentElement "ragebuilders"
		
		if foundElement != undefined then
		(
			for i = 0 to foundElement.ChildNodes.count - 1 do
			(
				local currentNode = foundElement.ChildNodes.Item[i]
				
				if currentNode.Attributes.Item[0].value == "xbox360" then
				(
					local optionLine = currentNode.Attributes.Item[2].value as stringStream
					skipToString optionLine "texScale!"
					scale360 = readValue ((readDelimitedString optionLine "#") as stringStream)
				)
				
				if currentNode.Attributes.Item[0].value == "ps3" then
				(
					local optionLine = currentNode.Attributes.Item[2].value as stringStream
					skipToString optionLine "texScale!"
					scalePS3 = readValue ((readDelimitedString optionLine "#") as stringStream)
				)
			)
		)
		else
		(
			messageBox "Failed to gather platform specific texture scales." title:"Error..."
		)
	),
	
	fn readOutputXml =
	(
		local outputXmlStruct = XmlDocument()
		outputXmlStruct.init()
		outputXmlStruct.load outputXml
		
		foundAttribute = undefined
		recurseElementAtributeSearch outputXmlStruct.document.DocumentElement (getFilenameFile maxFilename)
		
		if foundAttribute != undefined then
		(
			messageBox "This map has a texture size override in output.xml.\nFinal texture sizes may be much smaller than desired." title:"Warning..."
			
			local optionLine = foundAttribute as stringStream
			skipToString optionLine "texScale!"
			local scaleValue = readValue ((readDelimitedString optionLine "#") as stringStream)
			scalePC = scaleValue
			scale360 = scaleValue
			scalePS3 = scaleValue
		)
		else
		(
-- 			messageBox "Failed to find an entry for this map in output.xml" title:"Error..."
		)
	),
	
	fn loadXML =
	(
		local result = true
		local map = getFilenameFile maxFilename --levelConfig.level
		
		if levelConfig.level != undefined then
		(
			makeDir (rootPath + levelConfig.level)
			
			XMLFile = rootPath + levelConfig.level + "\\" + map + "_TextureTag.xml"
			
			if (getFiles XMLFile).count == 1 then
			(
				local readOnly = getFileAttribute XMLFile #readOnly
				local okToContinue = true
				
				if readOnly then
				(
					okToContinue = queryBox "About to sync and check out. Ok?" title:"Warning..."
					
					if okToContinue then
					(
						--p4.sync(pathConfig.appendPath workPath (pathConfig.removePathTopParent project.independent)+"/intermediate/levels/...")
						--p4.edit(pathConfig.appendPath workPath (pathConfig.removePathTopParent project.independent)+"/intermediate/levels/" + levelConfig.level + "/" + (filenameFromPath XMLFile))
					
						------------------------------------------
						-- Source Control
						------------------------------------------
						local fileList = (project.intermediate+"/levels/" + levelConfig.level + "/" + (filenameFromPath XMLFile))							
						local p4 = RsPerforce()
						local depotFiles = #()
						p4.connect (project.intermediate)		
						depotFiles = p4.local2depot fileList
						p4.sync depotFiles
						p4.edit depotFiles
						p4.disconnect()
							
						------------------------------------------
						-- Source Control
						------------------------------------------	
							
					)
				)
				
				if okToContinue then
				(
					xmlStruct = XmlDocument()
					xmlStruct.init()
					xmlStruct.load XMLFile
				)
			)
			else
			(
				local newXML = createFile XMLFile
				
				format "<?xml version=\"1.0\"?>\n<textures>\n</textures>" to:newXML
				
				flush newXML
				close newXML
				
				--p4.Add (pathConfig.appendPath workPath (pathConfig.removePathTopParent project.independent)+"/intermediate/levels/" + levelConfig.level + "/" + (filenameFromPath XMLFile))
				
				------------------------------------------
				-- Source Control
				------------------------------------------
				local fileList = (project.intermediate+"/levels/" + levelConfig.level + "/" + (filenameFromPath XMLFile))							
				local p4 = RsPerforce()
				local depotFiles = #()
				p4.connect (project.intermediate)		
				depotFiles = p4.local2depot fileList
				p4.add depotFiles
				p4.disconnect()
				------------------------------------------
				-- Source Control
				------------------------------------------
				
					
				xmlStruct = XmlDocument()
				xmlStruct.init()
				xmlStruct.load XMLFile
			)
		)
		else
		(
			result = false
			messageBox "This is not a level file" title:"Error..."
		)
		
		result
	),
	
	fn getScaleFromXML texture =
	(
		local result = "100.0%"
		
		for i = 0 to xmlStruct.document.DocumentElement.ChildNodes.Count - 1 do
		(
			local node = xmlStruct.document.DocumentElement.ChildNodes.Item[i]
			
			if texture == node.name then
			(
				result = (((readValue (node.Attributes.Item[0].value as stringStream)) * 100.0) as string) + "%"
			)
		)
		
		result
	),
	
	fn getFilterFromXML texture =
	(
		local result = filterArray[1]
		
		for i = 0 to xmlStruct.document.DocumentElement.ChildNodes.Count - 1 do
		(
			local node = xmlStruct.document.DocumentElement.ChildNodes.Item[i]
			
			if texture == node.name then
			(
				result = node.Attributes.Item[1].value
			)
		)
		
		result
	),
	
	fn calculateMemory size alpha =
	(
		if alpha != "None" then
		(
			ceil ((size.x * size.y) / (1024.0 * 1024.0) * memory1024Alpha) / 1024
		)
		else
		(
			ceil ((size.x * size.y) / (1024.0 * 1024.0) * memory1024) / 1024
		)
	),
	
	fn isUsedInScene bitmap =
	(
		local result = false
		local dependentNodes = refs.dependentNodes bitmap
		
		for entry in dependentNodes do
		(
			if (classOf entry) != XRefObject and (superClassOf entry) == GeometryClass then --and (superClassOf entry) == GeometryClass 
			(
				result = true
			)
		)
		
		result
	),
	
	fn gatherMaterials bitmap =
	(
		local result = #()
		local dependents = refs.dependents bitmap
		
		for entry in dependents do
		(
			if (classOf entry) == Rage_Shader then
			(
				append result entry
			)
		)
		
		result
	),

	fn getAlpha rageShader type =
	(
		local result = "none"
		
		if (RstGetIsAlphaShader rageShader) then
		(
			local count = (RstGetVariableCount rageShader)
			local textureCount = 0
			for i = 1 to count do
			(
				local variableType =  (RstGetVariableType rageShader i)
				
				if variableType != undefined then
				(
					if (matchPattern (RstGetVariableType rageShader i) pattern:"Texmap") do textureCount += 1
				)
			)
			local textureEntryCount = 0
			
			for i = 1 to count do
			(
				local variableType =  (RstGetVariableType rageShader i)
				
				if variableType != undefined then
				(
					if (matchPattern variableType pattern:"Texmap") then
					(
						textureEntryCount += 1
					)
				)
				
				if (RstGetVariableName rageShader i) == type then
				(
					local subTexture = (getSubTexmap rageShader (textureCount + textureEntryCount))
					
					if subTexture != undefined then
					(
						result = toLower subTexture.filename
					)
				)
			)
		)
		
		result
	),
	
	fn isType rageShader texture type =
	(
		local result = false
		
		for i = 1 to (RstGetVariableCount rageShader) do
		(
			if (RstGetVariableName rageShader i) == type then
			(
				local subTexture = getFilenameFile (toLower (RstGetVariable rageShader i)) --(getSubTexmap rageShader i)
				
				if subTexture != undefined then
				(
					if subTexture == texture then
					(
						result = true
					)
				)
			)
		)
		
		result
	),
	
	fn getCompositeName texture =
	(
		local result = getFilenameFile (toLower texture.filename)
		
		local compositeArray = getClassInstances CompositeTexturemap
		
		for comp in compositeArray do
		(
			if comp.mapList[1] == texture then
			(
				result = ""
				
				for map in comp.mapList do
				(
					result += getFilenameFile (toLower map.filename)
				)
			)
		)
		
		result
	),
	
	fn getCompositeMaps texture =
	(
		local result = #()
		
		local compositeArray = getClassInstances CompositeTexturemap
		
		for comp in compositeArray do
		(
			if comp.mapList[1] == texture then
			(
				for map in comp.mapList where map != texture do
				(
					append result (toLower map.filename)
				)
			)
		)
		
		result
	),
	
	fn whichType rageShader texture =
	(
		local result = "Alpha Texture"
		local count = 0
		local filename = getFilenameFile (toLower texture.filename)
		
		for i = 1 to (RstGetVariableCount rageShader) do
		(
			local variableType = (RstGetVariableType rageShader i)
			
			if variableType != undefined then
			(
				if (matchPattern (RstGetVariableType rageShader i) pattern:"Texmap") then
				(
					count += 1
					local map = getSubTexmap rageShader count
					
					if (classOf map) == CompositeTexturemap then
					(
						for entry in map.mapList do
						(
							if entry == texture then
							(
								result = (RstGetVariableName rageShader i)
							)
						)
					)
					else
					(
						if map == texture then
						(
							result = (RstGetVariableName rageShader i)
						)
					)
				)
			)
		)
		
		result
	),

	fn gatherTextures =
	(
		loadXML()
		
		loadProgress()
		processForm.Text = "Gathering Unique Textures..."
		progressStart "Gathering Unique Textures..."
		bitmapArray = #()
		
		local tempArray = getClassInstances bitmapTexture
		local count = 0
		local errorStream = "-=-=-=-= Failed To Load =-=-=-=-=-\n"
		
		for entry in tempArray do
		(
			count += 1
			if (mod count 10) == 0.0 then gc()
			
			local updateValue = ((count as float) / tempArray.count) * 100.0
			progressUpdate updateValue
			progress1.Value = updateValue
			processForm.Text = "Processing: " + (getFilenameFile (toLower entry.filename))
			
			try
			(
				if (isUsedInScene entry) then
				(
					local materialArray = (gatherMaterials entry)
					local nameArray = #()
					local finalNameArray = #()
					local alphaArray = #()
					local compositeArray = #()
					local filename = getFilenameFile (toLower entry.filename)
					
					for material in materialArray do
					(
						local type = whichType material entry--filename
						
-- 						format "Texture:% Type:%\n" filename type
						
						if type != "Alpha Texture" then
						(
							filename = getCompositeName entry
							
							local alphaTexture = (getAlpha material type)
							
							local alphaName = alphaTexture
							if alphaTexture == "none" then
							(
								alphaName = ""
							)
							local finalName = (filename + alphaName)
							
							if (findItem finalNameArray finalName) == 0 then
							(
								
								append nameArray filename
								append finalNameArray (filename + alphaName)
								append alphaArray alphaTexture
								append compositeArray (getCompositeMaps entry)
							)
						)
					)
					
					for s = 1 to nameArray.count do
					(
						local name = nameArray[s]
						local alpha = alphaArray[s]
						local composites = compositeArray[s]
						local isUnique = true
						local index = 0
						
						for i = 1 to bitmapArray.count do
						(
							local sameComps = true
							for t = 1 to bitmapArray[i].composites.count do
							(
								if bitmapArray[i].composites[t] != composites[t] then
								(
									sameComps = false
								)
							)
							
							if (matchPattern bitmapArray[i].name pattern:name) and (matchPattern bitmapArray[i].alpha pattern:alpha) and sameComps then
							(
								isUnique = false
								index = i
							)
						)
						
						if isUnique then
						(
							append bitmapArray (RSL_TextureOutput name:name alpha:alpha composites:composites filename:entry.filename size:[entry.bitmap.width, entry.bitmap.height])
							append usedCountArray 1
						)
						else
						(
							usedCountArray[index] += 1
						)
					)
				)
-- 				else
-- 				(
-- 					format "Texture:% not used in scene\n" (getFilenameFile (toLower entry.filename))
-- 				)
			)
			catch
			(
				errorStream += entry.filename + "\n"
			)
		)
		progressEnd()
		
		format "%\n" (errorStream as string)
		
		freeSceneBitmaps()
		gc()
	),
	
	fn populateTextureList =
	(
		textureListView.Items.Clear()
		textureListView.BeginUpdate()
		
		processForm.Text = "Creating Texture Entries..."
		progressStart "Creating Texture Entries..."
		progress1.Value = 0
		
		for i = 1 to bitmapArray.count do
		(
			try
			(
				local updateValue = ((i as float) / bitmapArray.count) * 100.0
				progressUpdate updateValue
				progress1.Value = updateValue
			)
			catch()
			
			local name = getFilenameFile bitmapArray[i].name
			local alpha = getFilenameFile bitmapArray[i].alpha
			local used = usedCountArray[i] as string
			local input = bitmapArray[i].size
			
			local alphaString = alpha
			
			if alpha == "none" then
			(
				alphaString = ""
			)
			
			local compString = "no"
			
			if bitmapArray[i].composites.count > 0 then
			(
				compString = "YES"
			)
			
			local scale = (getScaleFromXML (name + alphaString))
			local scaleValue = (readValue ((substituteString scale "%" "") as stringStream)) / 100.0
			local pcSize = (input * scalePC) * scaleValue
			local XboxSize = (input * scale360) * scaleValue
			local PS3Size = (input * scalePS3) * scaleValue
			local memory = calculateMemory pcSize bitmapArray[i].Alpha
			local filter = getFilterFromXML name
			
			local listItem = dotNetObject "System.Windows.Forms.ListViewItem" name
			listItem.UseItemStyleForSubItems = false
			listItem.Tag = dotNetMXSValue bitmapArray[i]
			listItem.SubItems.add compString
			listItem.SubItems.add alpha
			listItem.SubItems.add used
			listItem.SubItems.add (input as string)
			listItem.SubItems.add (pcSize as string)
			listItem.SubItems.add (XboxSize as string)
			listItem.SubItems.add (PS3Size as string)
			listItem.SubItems.add (memory as string + "K")
			listItem.SubItems.add scale
			listItem.SubItems.add filter
			
-- 			listItem.SubItems.Item[3].font = listViewFont
-- 			listItem.SubItems.Item[3].backcolor = (dotNetClass "System.Drawing.Color").Orange
			textureListView.Items.Add listItem
		)
		
		textureListView.EndUpdate()
		progressEnd()
		processForm.Close()
		
		bitmapArray = undefined
		usedCountArray = undefined
	),
	
	mapped fn isolateObjects object array =
	(
		local index = (findItem array object)
		if index == 0 then
		(
			object.isHidden = true
		)
		else
		(
			object.isHidden = false
		)
	),
	
	mapped fn appendSame texture match &array =
	(
		if (toLower texture.filename) == (toLower match) then
		(
			append array texture
		)
	),
	
	mapped fn appendDependentNodes map &array =
	(
		for entry in (refs.dependentNodes map) where (classOf entry) != XRefObject do
		(
			append array entry
		)
	),
	
	fn gatherObjectsByTexture texture =
	(
		local tempArray = getClassInstances bitmapTexture
		local mapArray = #()
		
		appendSame tempArray texture &mapArray
		
		objectArray = #()
		
		appendDependentNodes mapArray &objectArray
		
		objectArray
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
	
	fn compareInput v1 v2 =
	(
		local result = 0
		
		local input1 = readValue (v1.subItems.Item[(findItem listViewColumns "Input") - 1].Text as stringStream)
		local input2 = readValue (v2.subItems.Item[(findItem listViewColumns "Input") - 1].Text as stringStream)
		
		result = (input1.x * input1.y) - (input2.x * input2.y)
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:0
		)
	),
	
	fn comparePC v1 v2 =
	(
		local result = 0
		
		local input1 = readValue (v1.subItems.Item[(findItem listViewColumns "PC") - 1].Text as stringStream)
		local input2 = readValue (v2.subItems.Item[(findItem listViewColumns "PC") - 1].Text as stringStream)
		
		result = (input1.x * input1.y) - (input2.x * input2.y)
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:0
		)
	),
	
	fn compareXbox v1 v2 =
	(
		local result = 0
		
		local input1 = readValue (v1.subItems.Item[(findItem listViewColumns "XBox360") - 1].Text as stringStream)
		local input2 = readValue (v2.subItems.Item[(findItem listViewColumns "XBox360") - 1].Text as stringStream)
		
		result = (input1.x * input1.y) - (input2.x * input2.y)
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:0
		)
	),
	
	fn comparePS3 v1 v2 =
	(
		local result = 0
		
		local input1 = readValue (v1.subItems.Item[(findItem listViewColumns "PS3") - 1].Text as stringStream)
		local input2 = readValue (v2.subItems.Item[(findItem listViewColumns "PS3") - 1].Text as stringStream)
		
		result = (input1.x * input1.y) - (input2.x * input2.y)
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:0
		)
	),
	
	fn compareMemory v1 v2 =
	(
		local result = 0
		
		local input1 = readValue ((substituteString v1.subItems.Item[(findItem listViewColumns "Memory") - 1].Text "K" "") as stringStream)
		local input2 = readValue ((substituteString v2.subItems.Item[(findItem listViewColumns "Memory") - 1].Text "K" "") as stringStream)
		
		result = input1 - input2
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:0
		)
	),
	
	fn compareScale v1 v2 =
	(
		local result = 0
		
		local input1 = readValue ((substituteString v1.subItems.Item[(findItem listViewColumns "Scale") - 1].Text "%" "") as stringStream)
		local input2 = readValue ((substituteString v2.subItems.Item[(findItem listViewColumns "Scale") - 1].Text "%" "") as stringStream)
		
		result = input1 - input2
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:0
		)
	),
	
	fn compareUsed v1 v2 =
	(
		local result = 0
		
		local input1 = readValue (v1.subItems.Item[(findItem listViewColumns "Used") - 1].Text as stringStream)
		local input2 = readValue (v2.subItems.Item[(findItem listViewColumns "Used") - 1].Text as stringStream)
		
		result = input1 - input2
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:0
		)
	),
	
	fn compareFilter v1 v2 =
	(
		local input1 = v1.subItems.Item[(findItem listViewColumns "Filter") - 1].Text
		local input2 = v2.subItems.Item[(findItem listViewColumns "Filter") - 1].Text
		
		case of
		(
			(input1 < input2): -1
			(input1 > input2): 1
			default:0
		)
	),
	
	fn compareAlpha v1 v2 =
	(
		local input1 = v1.subItems.Item[(findItem listViewColumns "Alpha") - 1].Text
		local input2 = v2.subItems.Item[(findItem listViewColumns "Alpha") - 1].Text
		
		case of
		(
			(input1 < input2): -1
			(input1 > input2): 1
			default:0
		)
	),
	
	fn compareType v1 v2 =
	(
		local input1 = v1.subItems.Item[(findItem listViewColumns "Name") - 1].Text
		local input2 = v2.subItems.Item[(findItem listViewColumns "Name") - 1].Text
		
		local v1Match = false
		local v2Match = false
		
		for entry in filterType do
		(
			if (matchPattern input1 pattern:entry) then
			(
				v1Match = true
			)
			
			if (matchPattern input2 pattern:entry) then
			(
				v2Match = true
			)
		)
		
		case of
		(
			(v1Match and not v2Match): -1
			(v1Match and v2Match and input1 < input2): -1
			(v2Match and not v1Match): 1
			(v2Match and v1Match and input1 > input2): 1
			default:0
		)
	),
	
	fn compareComposite v1 v2 =
	(
		local input1 = v1.subItems.Item[(findItem listViewColumns "Composite") - 1].Text
		local input2 = v2.subItems.Item[(findItem listViewColumns "Composite") - 1].Text
		
		case of
		(
			(input1 == "YES" and input2 == "no"):-1
			(input2 == "YES" and input1 == "no"):1
			default:0
		)
	),
	
	fn updateXML texture scale filter =
	(
		local found = false
		
		if xmlStruct != undefined then
		(
			for i = 0 to xmlStruct.document.DocumentElement.ChildNodes.Count - 1 do
			(
				local node = xmlStruct.document.DocumentElement.ChildNodes.Item[i]
				if (toLower texture) == (toLower node.name) then
				(
					found = true
					
					xmlStruct.document.DocumentElement.ChildNodes.Item[i].Attributes.Item[0].value = scale as string
					xmlStruct.document.DocumentElement.ChildNodes.Item[i].Attributes.Item[1].value = filter as string
					xmlStruct.save XMLFile
				)
			)
			
			if not found then
			(
				local newItem = xmlStruct.createelement (toLower texture)
				local attr = xmlStruct.createattribute "size"
				attr.value = (scale as string)
				newItem.Attributes.Append (attr)
				
				attr = xmlStruct.createattribute "filter"
				attr.value = (filter as string)
				newItem.Attributes.Append (attr)
				
				xmlStruct.document.DocumentElement.AppendChild (newItem)
				
				xmlStruct.save XMLFile
			)
		)
	),
	
	
	
	
	
	
	
	
	
	
	
	fn dispatchOnFormClosing s e =
	(
		init_RSL_TextureTag.onFormClosing s e
	),
	
	fn onFormClosing s e =
	(
		try (unDisplay bitmapDisplay; bitmapDisplay = undefined) catch ()
		
		writeLocalConfigINI()
		
		gc()
	),
	
	fn dispatchTextureListViewIndexChanged s e =
	(
		init_RSL_TextureTag.TextureListViewIndexChanged s e
	),
	
	fn TextureListViewIndexChanged s e =
	(
		if s.SelectedIndices.count > 0 then
		(
			if isolateButton.checked then
			(
				local objectArray = #()
				for i = 0 to s.SelectedItems.count - 1 do
				(
					local texture = s.SelectedItems.Item[i].Tag.Value.filename
					
					objectArray += (gatherObjectsByTexture texture)
				)
				isolateObjects objects objectArray
			)
			
			local sizeArray = #()
			
			for i = 0 to s.SelectedItems.count - 1 do
			(
				appendIfUnique sizeArray s.SelectedItems.Item[i].SubItems.Item[(findItem listViewColumns "Scale") - 1].Text
			)
			
			if sizeArray.count > 1 then
			(
				scaleCombo.Text = "Multiple"
			)
			if sizeArray.count == 1 then
			(
				local index = findItem sizes sizeArray[1]
				
				scaleModified = false
				scaleCombo.SelectedIndex = (index - 1)
				scaleModified = true
			)
		)
	),
	
	fn dispatchOnTextureListViewDoubleClick s e =
	(
		init_RSL_TextureTag.TextureListViewDoubleClick s e
	),
	
	fn TextureListViewDoubleClick s e =
	(
		if s.SelectedItems.count == 1 then
		(
			local filename = s.SelectedItems.Item[0].Tag.Value.filename
			local alpha = s.SelectedItems.Item[0].Tag.Value.alpha
			
			try (unDisplay bitmapDisplay; bitmapDisplay = undefined; unDisplay alphaDisplay; alphaDisplay = undefined) catch ()
			
			bitmapDisplay = openBitmap filename
			display bitmapDisplay
			
			if alpha != "none" then
			(
				alphaDisplay = openBitmap alpha
				display alphaDisplay
			)
		)
	),
	
	fn dispatchOnIsolateButtonPressed s e =
	(
		init_RSL_TextureTag.IsolateButtonPressed s e
	),
	
	fn IsolateButtonPressed s e =
	(
		if s.Checked then
		(
			preIsolateArray = for object in objects where not object.isHidden collect object
			
			if textureListView.SelectedIndices.count > 0 and isolateButton.checked then
			(
				local objectArray = #()
				for i = 0 to textureListView.SelectedItems.count - 1 do
				(
					local texture = textureListView.SelectedItems.Item[i].Tag.Value.filename
					
					objectArray += (gatherObjectsByTexture texture)
				)
				
				isolateObjects objects objectArray
			)
		)
		else
		(
			isolateObjects objects preIsolateArray
		)
	),
	
	fn dispatchOntoolStripSortComboChanged s e =
	(
		init_RSL_TextureTag.toolStripSortComboChanged s e
	),
	
	fn toolStripSortComboChanged s e =
	(
		textureListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").None
		
		listItems = #()
		listItems.Count = textureListView.Items.Count
		
		for i = 0 to textureListView.Items.Count - 1 do
		(
			listItems[i + 1] = textureListView.Items.Item[i]
		)
		
		textureListView.Items.Clear()
		
		case s.Text of
		(
			default:print s.Text
			"Name":
			(
				textureListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
				
				textureListView.Items.AddRange listItems
			)
			"Used":
			(
				qSort listItems compareUsed
				
				textureListView.Items.AddRange listItems
			)
			"Input":
			(
				qSort listItems compareInput
				
				textureListView.Items.AddRange listItems
			)
			"Scale":
			(
				qSort listItems compareScale
				
				textureListView.Items.AddRange listItems
			)
			"PC":
			(
				qSort listItems comparePC
				
				textureListView.Items.AddRange listItems
			)
			"XBox360":
			(
				qSort listItems compareXbox
				
				textureListView.Items.AddRange listItems
			)
			"PS3":
			(
				qSort listItems comparePS3
				
				textureListView.Items.AddRange listItems
			)
			"Memory":
			(
				qSort listItems compareMemory
				
				textureListView.Items.AddRange listItems
			)
			"Filter":
			(
				qSort listItems compareFilter
				
				textureListView.Items.AddRange listItems
			)
			"Alpha":
			(
				qSort listItems compareAlpha
				
				textureListView.Items.AddRange listItems
			)
			"Composite":
			(
				qSort listItems compareComposite
				
				textureListView.Items.AddRange listItems
			)
			"Diffuse":
			(
				filterType = #("*_dm","*_d")
				qSort listItems compareType
				
				textureListView.Items.AddRange listItems
			)
			"Specular":
			(
				filterType = #("*_sm","*_s")
				qSort listItems compareType
				
				textureListView.Items.AddRange listItems
			)
			"Normal":
			(
				filterType = #("*_nm","*_n") 
				qSort listItems compareType
				
				textureListView.Items.AddRange listItems
			)
			"Environment":
			(
				filterType = #("*_em","*_e") 
				qSort listItems compareType
				
				textureListView.Items.AddRange listItems
			)
		)
	),
	
	fn setMemoryColumn platform =
	(
-- 		local index = 0
-- 		for i = 0 to textureListView.Columns.count - 1 do
-- 		(
-- 			if textureListView.Columns.Item[i].text == platform then
-- 			(
-- 				index = i
-- 			)
-- 		)
		
		for i = 0 to textureListView.Items.count - 1 do
		(
			local size = readValue (textureListView.Items.Item[i].subItems.Item[(findItem listViewColumns platform) - 1].text as stringStream)
			
			local memory = calculateMemory size textureListView.Items.Item[i].tag.value.alpha
			
			textureListView.Items.Item[i].subItems.Item[(findItem listViewColumns "Memory") - 1].text = (memory as string + "K")
		)			
	),
	
	fn dispatchOntoolStripMemoryComboChanged s e =
	(
		init_RSL_TextureTag.toolStripMemoryComboChanged s e
	),
	
	fn toolStripMemoryComboChanged s e =
	(
		setMemoryColumn s.text
		
		local mem = 0
		for i = 0 to textureListView.Items.Count - 1 do
		(
			mem += readValue ((substituteString textureListView.Items.Item[i].SubItems.Item[(findItem listViewColumns "Memory") - 1].text "K" "") as stringStream)
		)
		
		memoryCount.text = "Total Memory " + toolStripMemoryCombo.text + ":" + ((mem / 1024.0) as string) + " MB"
	),
	
	fn dispatchOnScaleComboChanged s e =
	(
		init_RSL_TextureTag.ScaleComboChanged s e
	),
	
	fn ScaleComboChanged s e =
	(
		if scaleModified then
		(
			if textureListView.SelectedItems.count > 0 then
			(
				loadProgress location:[TextureTagForm.location.x + (TextureTagForm.width / 2), TextureTagForm.location.y + (TextureTagForm.height / 2)]
				processForm.Text = "Changing Scale..."
				progressStart "Changing Scale..."
				for i = 0 to textureListView.SelectedItems.count - 1 do
				(
					try
					(
						local updateValue = (((i + 1) as float) / textureListView.SelectedItems.count) * 100.0
						progressUpdate updateValue
						progress1.Value = updateValue
					)
					catch()
					
					local alpha = (getFilenameFile textureListView.SelectedItems.Item[i].tag.value.alpha)
					if alpha == "none"then
					(
						alpha = ""
					)
					
					local texture = textureListView.SelectedItems.Item[i].tag.value.name + alpha
					local value = (readValue ((substituteString s.Text "%" "") as stringStream)) / 100.0
					local filter = textureListView.SelectedItems.Item[i].subItems.Item[(findItem listViewColumns "Filter") - 1].text
					
					updateXML texture value filter
					
					textureListView.SelectedItems.Item[i].SubItems.Item[(findItem listViewColumns "Scale") - 1].Text = s.Text
					
					local input = readValue (textureListView.SelectedItems.Item[i].SubItems.Item[(findItem listViewColumns "Input") - 1].Text as stringStream)
					local pcSize = (input * value) * scalePC
					local XboxSize = (input * value) * scale360
					local PS3Size = (input * value) * scalePS3
					local memory = calculateMemory pcSize textureListView.SelectedItems.Item[i].Tag.Value.alpha
					
					textureListView.SelectedItems.Item[i].SubItems.Item[(findItem listViewColumns "PC") - 1].Text = (pcSize as string)
					textureListView.SelectedItems.Item[i].SubItems.Item[(findItem listViewColumns "XBox360") - 1].Text = (XboxSize as string)
					textureListView.SelectedItems.Item[i].SubItems.Item[(findItem listViewColumns "PS3") - 1].Text = (PS3Size as string)
					textureListView.SelectedItems.Item[i].SubItems.Item[(findItem listViewColumns "Memory") - 1].Text = (memory as string + "K")
				)
				progressEnd()
				processForm.Close()
			)
			
			local mem = 0
			for i = 0 to textureListView.Items.Count - 1 do
			(
				mem += readValue ((substituteString textureListView.Items.Item[i].SubItems.Item[(findItem listViewColumns "Memory") - 1].text "K" "") as stringStream)
			)
			
			memoryCount.text = "Total Memory " + toolStripMemoryCombo.text + ":" + ((mem / 1024.0) as string) + " MB"
		)
	),
	
	fn dispatchOnhelpButtonPressed s e =
	(
		init_RSL_TextureTag.helpButtonPressed s e
	),
	
	fn helpButtonPressed s e =
	(
		ShellLaunch helpLink ""
	),
	
	fn dispatchOnScaleTypeChanged s e =
	(
		init_RSL_TextureTag.ScaleTypeChanged s e
	),
	
	fn ScaleTypeChanged s e =
	(
		if scaleModified then
		(
			loadProgress location:[TextureTagForm.location.x + (TextureTagForm.width / 2), TextureTagForm.location.y + (TextureTagForm.height / 2)]
			processForm.Text = "Changing Scale..."
			progressStart "Changing Scale..."
			for i = 0 to textureListView.Items.count - 1 do
			(
				try
				(
					local updateValue = (((i + 1) as float) / textureListView.Items.count) * 100.0
					progressUpdate updateValue
					progress1.Value = updateValue
				)
				catch()
				
				local currentItem = textureListView.Items.Item[i]
				local filename = getFilenameFile currentItem.tag.value.filename
				local isType = false
				
				for entry in s.tag.value do
				(
					if (matchPattern filename pattern:entry) then
					(
						isType = true
					)
				)
				
				if isType then
				(
					local alpha = (getFilenameFile currentItem.tag.value.alpha)
					if alpha == "none"then
					(
						alpha = ""
					)
					
					local texture = currentItem.tag.value.name + alpha
					local value = (readValue ((substituteString s.Text "%" "") as stringStream)) / 100.0
					local filter = currentItem.subItems.Item[(findItem listViewColumns "Filter") - 1].text
					
					updateXML texture value filter
					
					currentItem.SubItems.Item[(findItem listViewColumns "Scale") - 1].Text = s.Text
					
					local input = readValue (currentItem.SubItems.Item[(findItem listViewColumns "Input") - 1].Text as stringStream)
					local pcSize = (input * value) * scalePC
					local XboxSize = (input * value) * scale360
					local PS3Size = (input * value) * scalePS3
					local memory = calculateMemory pcSize currentItem.Tag.Value.alpha
					
					currentItem.SubItems.Item[(findItem listViewColumns "PC") - 1].Text = (pcSize as string)
					currentItem.SubItems.Item[(findItem listViewColumns "XBox360") - 1].Text = (XboxSize as string)
					currentItem.SubItems.Item[(findItem listViewColumns "PS3") - 1].Text = (PS3Size as string)
					currentItem.SubItems.Item[(findItem listViewColumns "Memory") - 1].Text = (memory as string + "K")
				)
			)
			progressEnd()
			processForm.Close()
			
			local mem = 0
			for i = 0 to textureListView.Items.Count - 1 do
			(
				mem += readValue ((substituteString textureListView.Items.Item[i].SubItems.Item[(findItem listViewColumns "Memory") - 1].text "K" "") as stringStream)
			)
			
			memoryCount.text = "Total Memory " + toolStripMemoryCombo.text + ":" + ((mem / 1024.0) as string) + " MB"
		)
	),
	
	fn dispatchFilterTypeChanged s e =
	(
		init_RSL_TextureTag.FilterTypeChanged s e
	),

	fn FilterTypeChanged s e =
	(
		loadProgress location:[TextureTagForm.location.x + (TextureTagForm.width / 2), TextureTagForm.location.y + (TextureTagForm.height / 2)]

		processForm.Text = "Changing Filter..."
		progressStart "Changing Filter..."
		if s.tag != undefined then
		(
			for i = 0 to textureListView.Items.count - 1 do
			(
				try
				(
					local updateValue = (((i + 1) as float) / textureListView.Items.count) * 100.0
					progressUpdate updateValue
					progress1.Value = updateValue
				)
				catch()
				
				local currentItem = textureListView.Items.Item[i]
				local filename = getFilenameFile currentItem.tag.value.filename
				local isType = false
				
				for entry in s.tag.value do
				(
					if (matchPattern filename pattern:entry) then
					(
						isType = true
					)
				)
				
				if isType then
				(
					local alpha = (getFilenameFile currentItem.tag.value.alpha)
					if alpha == "none"then
					(
						alpha = ""
					)
					
					local texture = currentItem.tag.value.name + alpha
					local value = (readValue ((substituteString currentItem.subItems.Item[(findItem listViewColumns "Scale") - 1].text "%" "") as stringStream)) / 100.0
					local filter = s.Text
					
					updateXML texture value filter
					
					currentItem.SubItems.Item[(findItem listViewColumns "Filter") - 1].Text = s.Text
				)
			)
		)
		else
		(
			if textureListView.SelectedItems.count > 0 then
			(
				for i = 0 to textureListView.SelectedItems.count - 1 do
				(
					try
					(
						local updateValue = (((i + 1) as float) / textureListView.SelectedItems.count) * 100.0
						progressUpdate updateValue
						progress1.Value = updateValue
					)
					catch()
					
					local alpha = (getFilenameFile textureListView.SelectedItems.Item[i].tag.value.alpha)
					if alpha == "none"then
					(
						alpha = ""
					)
					
					local texture = textureListView.SelectedItems.Item[i].tag.value.name + alpha
					local value = (readValue ((substituteString textureListView.SelectedItems.Item[i].SubItems.Item[(findItem listViewColumns "Scale") - 1].Text "%" "") as stringStream)) / 100.0
					local filter = s.Text
					
					updateXML texture value filter
					
					textureListView.SelectedItems.Item[i].SubItems.Item[(findItem listViewColumns "Filter") - 1].Text = s.Text
				)
			)
		)
		progressEnd()
		processForm.Close()
	),
	
	fn CreateDropDownFilterItems menu eventHandler tag:undefined =
	(
		local filterMenu = dotNetObject "ToolStripMenuItem"
		filterMenu.text = "Filters..."
		
		filterMenu.enabled = false --THIS NEEDS REMOVING ONCE WE HAVE THE PROPER FILTER NAMES
		
		menu.DropDownItems.addRange #(filterMenu, (dotNetObject "ToolStripSeparator"))
		
		for entry in filterArray do
		(
			local filterItem = dotNetObject "ToolStripMenuItem"
			filterItem.text = entry
			
			if tag != undefined then
			(
				filterItem.tag = dotNetMXSValue tag
			)
			
			dotnet.addEventHandler filterItem "Click" eventHandler
			
			filterMenu.DropDownItems.Add filterItem
		)
	),
	
	fn CreateDropDownSizeItems menu eventHandler tag:undefined =
	(
		for entry in sizes do
		(
			local sizeMenu = dotNetObject "ToolStripMenuItem"
			sizeMenu.text = entry
			
			if tag != undefined then
			(
				sizeMenu.tag = dotNetMXSValue tag
			)
			
			dotnet.addEventHandler sizeMenu "Click" eventHandler
			
			menu.DropDownItems.Add sizeMenu
		)
	),
	
	fn dispatchOnSelectAllPressed s e =
	(
		init_RSL_TextureTag.selectAllPressed s e
	),
	
	fn selectAllPressed s e =
	(
		for i = 0 to textureListView.Items.count - 1 do
		(
			textureListView.Items.Item[i].Selected = true
		)
	),
	
	fn dispatchOnResetPressed s e =
	(
		init_RSL_TextureTag.ResetPressed s e
	),
	
	fn ResetPressed s e =
	(
		loadProgress location:[TextureTagForm.location.x + (TextureTagForm.width / 2), TextureTagForm.location.y + (TextureTagForm.height / 2)]
		processForm.Text = "Reseting All Textures to default..."
		progressStart "Reseting All Textures to default..."
		for i = 0 to textureListView.Items.count - 1 do
		(
			try
			(
				local updateValue = (((i + 1) as float) / textureListView.Items.count) * 100.0
				progressUpdate updateValue
				progress1.Value = updateValue
			)
			catch()
			
			local currentItem = textureListView.Items.Item[i]
			
			local alpha = (getFilenameFile currentItem.tag.value.alpha)
			if alpha == "none"then
			(
				alpha = ""
			)
			
			local texture = currentItem.tag.value.name + alpha
			local value = (readValue ((substituteString sizes[1] "%" "") as stringStream)) / 100.0
			local filter = filterArray[1]
			
			updateXML texture value filter
			
			currentItem.SubItems.Item[(findItem listViewColumns "Scale") - 1].Text = sizes[1]
			currentItem.SubItems.Item[(findItem listViewColumns "Filter") - 1].Text = filterArray[1]
		)
		progressEnd()
		processForm.Close()
	),
	
	fn createForm = 
	(
		clearListener()
		
		gatherTextures()
		readGlobalConfig()
		readOutputXml()
		
		TextureTagForm = dotNetObject "MaxCustomControls.MaxForm"
		TextureTagForm.Size = dotNetObject "System.Drawing.Size" 768 768
		TextureTagForm.MinimumSize = dotNetObject "System.Drawing.Size" 212 64
		TextureTagForm.FormBorderStyle = formBorderStyle.Sizable
		TextureTagForm.Name = "TextureTagForm"
		TextureTagForm.Text = (" R* Texture Tagger")
		TextureTagForm.ShowInTaskbar = False
		TextureTagForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		assignIcon TextureTagForm (RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/TextureBrowseIconRS.ico")
		
		dotnet.addEventHandler TextureTagForm "FormClosing" dispatchOnFormClosing
		
		mainTableLayout = dotNetObject "TableLayoutPanel"
		mainTableLayout.ColumnCount = 1
		mainTableLayout.RowCount = 2
		mainTableLayout.Dock = dockStyle.Fill
		mainTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		mainTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").Single
		mainTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 100)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.percent 64)
		mainTableLayout.AutoSize = true
		
		toolStripSortLabel = dotNetObject "ToolStripLabel"
		toolStripSortLabel.name = "toolStripSortLabel"
		toolStripSortLabel.Text = toUpper "Sort By:"
		toolStripSortLabel.Font = FontSmall
		
		toolStripSortCombo = dotNetObject "ToolStripComboBox"
		toolStripSortCombo.name = "toolStripSortCombo"
		toolStripSortCombo.Text = listViewColumns[1]
		toolStripSortCombo.MaxDropDownItems = (listViewColumns.count + types.count)
		toolStripSortCombo.Items.AddRange (listViewColumns + types)
		
		dotnet.addEventHandler toolStripSortCombo "SelectedIndexChanged" dispatchOntoolStripSortComboChanged
		
		isolateButton = dotNetObject "ToolStripButton"
		isolateButton.Text = toUpper "Isolate Mode"
		isolateButton.ToolTipText = toUpper "Isolate Objects that use the selected texture"
		isolateButton.Font = FontSmall
		isolateButton.CheckOnClick = true
		isolateButton.Checked = false
		isolateButton.DisplayStyle = (dotNetClass "System.Windows.Forms.ToolStripItemDisplayStyle").Text
		
		dotnet.addEventHandler isolateButton "Click" dispatchOnIsolateButtonPressed
		
		toolStripMemoryLabel = dotNetObject "ToolStripLabel"
		toolStripMemoryLabel.name = "toolStripMemoryLabel"
		toolStripMemoryLabel.Text = toUpper "Memory:"
		toolStripMemoryLabel.Font = FontSmall
		
		toolStripMemoryCombo = dotNetObject "ToolStripComboBox"
		toolStripMemoryCombo.name = "toolStripMemoryCombo"
		toolStripMemoryCombo.Text = platforms[1]
		toolStripMemoryCombo.Items.AddRange platforms
		
		dotnet.addEventHandler toolStripMemoryCombo "SelectedIndexChanged" dispatchOntoolStripMemoryComboChanged
		
		helpButton = dotNetObject "ToolStripButton"
		helpButton.Text = toUpper "Help"
		helpButton.ToolTipText = toUpper "Opens the help page on the RockstarGames wiki"
		helpButton.Font = FontSmall
		helpButton.CheckOnClick = false
		helpButton.Checked = false
		helpButton.DisplayStyle = (dotNetClass "System.Windows.Forms.ToolStripItemDisplayStyle").Text
		
		dotnet.addEventHandler helpButton "Click" dispatchOnhelpButtonPressed
		
		mainToolStrip = dotNetObject "ToolStrip"
		mainToolStrip.name = "Main Tool Strip"
		mainToolStrip.text = "Main Tool Strip"
		mainToolStrip.BackColor = controlColour
		mainToolStrip.GripStyle = (dotNetClass "System.Windows.Forms.ToolStripGripStyle").Hidden
		mainToolStrip.Items.AddRange #(toolStripSortLabel,toolStripSortCombo,isolateButton,toolStripMemoryLabel,toolStripMemoryCombo,helpButton)
		
		selectedMenu = dotNetObject "ToolStripMenuItem"
		selectedMenu.text = "Selected Items"
		
		CreateDropDownFilterItems selectedMenu dispatchFilterTypeChanged
		CreateDropDownSizeItems selectedMenu dispatchOnScaleComboChanged
		
		diffuseMenu = dotNetObject "ToolStripMenuItem"
		diffuseMenu.text = "Diffuse Textures..."
		
		CreateDropDownFilterItems diffuseMenu dispatchFilterTypeChanged tag:#("*_dm","*_d") 
		CreateDropDownSizeItems diffuseMenu dispatchOnScaleTypeChanged tag:#("*_dm","*_d") 
		
		specularMenu = dotNetObject "ToolStripMenuItem"
		specularMenu.text = "Specular Textures..."
		
		CreateDropDownFilterItems specularMenu dispatchFilterTypeChanged tag:#("*_sm","*_s") 
		CreateDropDownSizeItems specularMenu dispatchOnScaleTypeChanged tag:#("*_sm","*_s")
		
		normalMenu = dotNetObject "ToolStripMenuItem"
		normalMenu.text = "Normal Textures..."
		
		CreateDropDownFilterItems normalMenu dispatchFilterTypeChanged tag:#("*_nm","*_n") 
		CreateDropDownSizeItems normalMenu dispatchOnScaleTypeChanged tag:#("*_nm","*_n")
		
		environmentMenu = dotNetObject "ToolStripMenuItem"
		environmentMenu.text = "Environment Textures..."
		
		CreateDropDownFilterItems environmentMenu dispatchFilterTypeChanged tag:#("*_em","*_e") 
		CreateDropDownSizeItems environmentMenu dispatchOnScaleTypeChanged tag:#("*_em","*_e")
		
		selectAllMenu = dotNetObject "ToolStripMenuItem"
		selectAllMenu.text = "Select All..."
		
		dotnet.addEventHandler selectAllMenu "Click" dispatchOnSelectAllPressed
		
		resetMenu = dotNetObject "ToolStripMenuItem"
		resetMenu.text = "Reset All..."
		
		dotnet.addEventHandler resetMenu "Click" dispatchOnResetPressed
		
		listViewMenu = dotNetObject "ContextMenuStrip"
		listViewMenu.RenderMode = (dotNetClass "System.Windows.Forms.ToolStripRenderMode").Professional
		listViewMenu.Items.AddRange #(selectedMenu, (dotNetObject "ToolStripSeparator"),diffuseMenu, specularMenu, normalMenu,environmentMenu, (dotNetObject "ToolStripSeparator"), selectAllMenu, resetMenu)
		
		textureListView = dotNetObject "ListView"
		textureListView.Dock = dockStyle.Fill
		textureListView.BackColor = controlColour_dark1
		textureListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
		textureListView.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		textureListView.view = (dotNetClass "System.Windows.Forms.View").Details
		textureListView.fullRowSelect = true
		textureListView.HideSelection = false
		textureListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Nonclickable
		textureListView.ContextMenuStrip = listViewMenu
		
		dotnet.addEventHandler textureListView "SelectedIndexChanged" dispatchTextureListViewIndexChanged
		dotnet.addEventHandler textureListView "DoubleClick" dispatchOnTextureListViewDoubleClick
		
		for column in listViewColumns do
		(
			textureListView.Columns.Add column -1
		)
		
		populateTextureList()
		
		toolStripScaleLabel = dotNetObject "ToolStripLabel"
		toolStripScaleLabel.name = "toolStripScaleLabel"
		toolStripScaleLabel.Text = toUpper "Scale:"
		toolStripScaleLabel.Font = FontSmall
		toolStripScaleLabel.Alignment = (dotNetClass "System.Windows.Forms.ToolStripItemAlignment").Right
		
		scaleCombo = dotNetObject "ToolStripComboBox"
		scaleCombo.name = "scaleCombo"
		scaleCombo.Text = sizes[1]
		scaleCombo.Items.AddRange sizes
		scaleCombo.Alignment = (dotNetClass "System.Windows.Forms.ToolStripItemAlignment").Right
		
		dotnet.addEventHandler scaleCombo "SelectedIndexChanged" dispatchOnScaleComboChanged
		
		scaleToolStrip = dotNetObject "ToolStrip"
		scaleToolStrip.name = "Main Tool Strip"
		scaleToolStrip.text = "Main Tool Strip"
		scaleToolStrip.BackColor = controlColour
		scaleToolStrip.GripStyle = (dotNetClass "System.Windows.Forms.ToolStripGripStyle").Hidden
		scaleToolStrip.Items.AddRange #(scaleCombo,toolStripScaleLabel)
		
		mainTableLayout.Controls.Add mainToolStrip 0 0
		mainTableLayout.Controls.Add textureListView 0 1
-- 		mainTableLayout.Controls.Add scaleToolStrip 0 2
		
		textureCount = dotNetObject "ToolStripStatusLabel"
		textureCount.text = "Textures: " + textureListView.Items.Count as string
		textureCount.BackColor = controlColour
		
		memoryCount = dotNetObject "ToolStripStatusLabel"
		memoryCount.BackColor = controlColour
		
		local mem = 0
		for i = 0 to textureListView.Items.Count - 1 do
		(
			mem += readValue ((substituteString textureListView.Items.Item[i].SubItems.Item[(findItem listViewColumns "Memory") - 1].text "K" "") as stringStream)
		)
		
		memoryCount.text = "Total Memory " + toolStripMemoryCombo.text + ":" + ((mem / 1024.0) as string) + " MB"
		
		statusStrip = dotNetObject "StatusStrip"
		statusStrip.Items.AddRange #(textureCount,memoryCount)
		statusStrip.BackColor = controlColour
		
		TextureTagForm.Controls.Add mainTableLayout
		TextureTagForm.Controls.Add statusStrip
		
		readLocalConfigINI()
		
		TextureTagForm.ShowModeless()
		
		TextureTagForm
	)
)

if TextureTag_Form != undefined then
(
	TextureTag_Form.Close()
	try (init_RSL_TextureTag.reportForm.Close()) catch()
)

init_RSL_TextureTag = RSL_TextureTag()

TextureTag_Form = init_RSL_TextureTag.createForm()	
	
	