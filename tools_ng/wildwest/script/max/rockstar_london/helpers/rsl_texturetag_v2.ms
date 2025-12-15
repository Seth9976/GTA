-------------------------------------------------------------------------------------------------------------------------------------------
-- RSL_TextureTag_v2
-- By Paul Truss
-- Senior Technical Artist
-- Rockstar Games London
-- 1/12/2010
--
-- Re-written version of RSL_TextureTag
-- Now supports setting texture tagging on textures in parent TXDs
-- Parent TXD textures are colour coded red
-- Uses a virtual listView
-- Now uses RSL_TXDOpsFunctions to gather textures
-------------------------------------------------------------------------------------------------------------------------------------------

-- xml read/write funstions
fileIn "pipeline/util/xml.ms"
-- levelConfig script
-- filein (RsConfigGetWildWestDir() + "script/max/Rockstar_London/pipeline/RSL_LevelConfig.ms")
-- perforce integration script
filein "pipeline/util/p4.ms"
-- dotnet.loadAssembly (RsConfigGetWildWestDir() + "script/max/Rockstar_London/dll/RGLExportHelpers.dll")
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_dotNetClasses.ms")
filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\utils\\RSL_dotNetUIOps.ms")
-- TXD Ops functions for gathering textures
fileIn (RsConfigGetWildWestDir() + "script/max/Rockstar_London/helpers/RSL_TXDOpsFunctions.ms")

if RsMapSetupGlobals == undefined then
(
	fileIn "pipeline/export/maps/globals.ms"
)

global RSL_TextureTagger

-- Only used because dataPairs can crash the script.
struct RSL_VirtualListViewData
(
	listViewCache = #(),
	first = 0
)

struct RSL_TextureTag
(
	---------------------------------------------------------------------------------------------------------------------------------------
	-- Struct variables
	---------------------------------------------------------------------------------------------------------------------------------------
	projectConfig = project.globalConfig,
	parentiseGlobalFile = RsConfigGetContentDir() + "txdparents\\global.txt", -- global parents text file
	helpLink = "https://mp.rockstargames.com/index.php/Texture_Tagger",
	
	TXDOps = RSL_TXDOpsFunctions(), -- struct instance
	p4 = RsPerforce(), -- struct instance
	
	listViewColumns = #("Name","TXD","Composite","Alpha","Used","Input","PC","XBox360", "PS3", "Memory", "Scale", "Filter"),
	platforms = #("PC","XBox360","PS3"),
	types = #("Diffuse","Specular", "Bump", "Environment", "Global"),
	filterArray = #("A","B","C","D"),
	sizeArray = #("100.0%","50.0%","25.0%","12.5%"),
	textureArray = #(),
	globalParentArray = #(),
	localTXDArray = #(),
	preIsolateArray = #(),
	
	sizeControlArray = #(),
	
	iconArray = #((RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/texturebrowseicondiffuse.png"),
						(RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/texturebrowseiconnormal.png"),
						(RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/texturebrowseiconspecular.png"),
						(RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/texturebrowseiconenv.png")),
	
	updateList = false,
	scalePC = 1.0,
	scale360 = 1.0,
	scalePS3 = 1.0,
	mapFile,
	mapFileXML,
	levelFile,
	levelFileXML,
	memory1024 = 699192,
	memory1024Alpha = 1398256,
	textureType = "diffuse",
	
	globalTextureColour = RS_dotNetClass.colourClass.fromARGB 176 208 176,
	tagDuplicateColour = RS_dotNetClass.colourClass.fromARGB 208 196 173,
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- UI variables
	---------------------------------------------------------------------------------------------------------------------------------------
	taggerForm,
	mainToolStrip,toolStripSortCombo,isolateButton,toolStripMemoryCombo,helpButton,
	mainListViewRickClick,selectedMenu,diffuseMenu,specularMenu,normalMenu,environmentMenu,selectAllMenu,resetMenu,
	mainListView,
	statusStrip,textureCount,memoryCount,platformScales,
	
	---------------------------------------------------------------------------------------------------------------------------------------
	--
	-- FUNCTIONS
	--
	---------------------------------------------------------------------------------------------------------------------------------------
	
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- recurseElementNameSearch() Recursively searches an xml file starting at the parsed element for the parsed searchString.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn recurseElementNameSearch element searchString &result =
	(
		for i = 0 to element.ChildNodes.Count - 1 do
		(
			local currentNode = element.ChildNodes.Item[i]
			
			if currentNode.name == searchString then
			(
				result = currentNode
			)
			else
			(
				recurseElementNameSearch currentNode searchString &result 
			)
		)
	),
	
	fn recurseElementAtributeSearch element searchString &result =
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
							result = currentNode.Attributes.Item[3].value
						)
						catch(result = undefined)
					)
				)
			)
			
			if result == undefined then
			(
				recurseElementAtributeSearch currentNode searchString
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- perforceSynch() Synchs and gets all the relevant file from perforce. Leaves the connection open because we might need
	-- to p4.edit when we load the xml files.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn perforceSynch =
	(
		if (p4.connected()) then
		(
			p4.connect (project.intermediate)		
			local depotFiles = p4.local2depot ((getFiles (RsConfigGetContentDir() + "txdparents/*.*")) + (getFiles (project.independent + "/intermediate/levels/" + rsMapLevel + "/*.*")))
			p4.sync depotFiles
		)
		else
		(
			messageBox "You are not currently connected to perforce.\nNo files will be synched." title:"Warning..."
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- readGlobalParents() Reads the global.txt file and creates a dataPair for each global parent TXD found.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn readGlobalParents =
	(
		if (doesFileExist parentiseGlobalFile) then
		(
			local dataStream = openFile parentiseGlobalFile
			
			while not (eof dataStream) do
			(
				local line = readLine dataStream
				
				if line == "txd" then
				(
					local name = (filterString (readLine dataStream) "= ")[2]
					
					-- if name is not "root", we've found a parent TXD
					if name != "root" then
					(
						skipToNextLine dataStream
						skipToNextLine dataStream
						
						-- get the texture count
						local count = (filterString (readLine dataStream) "= ")[2] as integer
						
						local textureArray = #()
						
						-- if there are textures, collect them as RSL_TXDTextures
						if count > 0 then
						(
							textureArray.count = count
							for n = 1 to count do
							(
								textureArray[n] = toLower (filterString (readLine dataStream) "= ")[2]
							)
						)
						
						local newParent = dataPair name:name textureArray:textureArray
						
						append globalParentArray newParent
					)
				)
			)
			
			close dataStream
			
			true
		)
		else
		(
			false
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- setPlatformScales() Sets the platform scales based on the project targets set by the tools branch.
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
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- makeXml() Creates an empty new xml file from the parsed xmlFile which is a filename and path string.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn makeXml xmlFile =
	(
		local newXML = createFile xmlFile
		
		format "<?xml version=\"1.0\"?>\n<textures>\n</textures>" to:newXML
		
		flush newXML
		close newXML
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- loadXMLFiles() Loads the xml files for the map file and level if they exist. If not, it creates them and adds them to perforce
	---------------------------------------------------------------------------------------------------------------------------------------
	fn loadXMLFiles =
	(
		local map = getFilenameFile maxFilename
		local rootDirectory = project.intermediate + "/levels/" + rsMapLevel
		-- make the directory if it doesn't already exist
		makeDir rootDirectory
		
		-- map file xml containing scales for textures only in the map file
		mapFile = rootDirectory + "\\" + map + "_TextureTag.xml"
		-- level file xml containing scales for textures in a global parent assinged to the map file via one of it's TXDs
		levelFile = rootDirectory + "\\" + rsMapLevel + "_TextureTag.xml"
		
		-- if the mapFile xml exists, we check it out of perforce, otherwise we create the file and add it to perforce
		if (doesFileExist mapFile) then
		(
			if (getFileAttribute mapFile #readOnly) and (p4.connected()) then
			(
				p4.edit (p4.local2depot mapFile)
			)
		)
		else
		(
			makeXml mapFile
			
			if (p4.connected()) then
			(
				p4.add (p4.local2depot mapFile)
			)
			else
			(
				messageBox ("You are not currently connected to perforce.\nThe file will not be added.\n" + mapFile) title:"Warning..."
			)
		)
		
		-- load the xml doccument and assign it to the struct variable mapFileXML
		mapFileXML = XmlDocument()
		mapFileXML.init()
		mapFileXML.load mapFile
		
		-- if the levelFile xml exists, we check it out of perforce, otherwise we create the file and add it to perforce
		if (doesFileExist levelFile) then
		(
			if (getFileAttribute levelFile #readOnly) and (p4.connected()) then
			(
				p4.edit (p4.local2depot levelFile)
			)
		)
		else
		(
			makeXml levelFile
			
			if (p4.connected()) then
			(
				p4.add (p4.local2depot levelFile)
			)
			else
			(
				messageBox ("You are not currently connected to perforce.\nThe file will not be added.\n" + levelFile) title:"Warning..."
			)
		)
		
		-- load the xml doccument and assign it to the struct variable levelFileXML
		levelFileXML = XmlDocument()
		levelFileXML.init()
		levelFileXML.load levelFile
		
		p4.disconnect()
	),

	---------------------------------------------------------------------------------------------------------------------------------------
	-- readLocal() Reads the TXD file for the map file if it exists and appends each TXD entry it finds to the struct variable
	-- localTXDArray.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn readLocal =
	(
		local localFile = RsConfigGetContentDir() + "txdparents/" + (getFilenameFile maxFilename) + ".txt"
		
		if (doesFileExist localFile) then
		(
			local dataStream = openFile localFile
			
			while not (eof dataStream) do
			(
				local line = readLine dataStream
				
				if line == "txd" then
				(
					local name = toLower (filterString (readLine dataStream) "= ")[2]
					
					if name != "root" then
					(
						local parent = toLower (filterString (readLine dataStream) "= ")[2]
						
						-- if parent is "root", we've found a local parent TXD
						if parent != "root" then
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
	-- getScaleFromXML() Gets the scale for the texture if it is set in the xml. If the texture is a global, it checks the global
	-- xml for the level rather than the map file xml.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getScaleFromXML texture =
	(
		local result = "100.0%"
		local xmlStruct
		
		if texture.isGlobal then
		(
			xmlStruct = levelFileXML
		)
		else
		(
			xmlStruct = mapFileXML
		)
		
		for i = 0 to xmlStruct.document.DocumentElement.ChildNodes.Count - 1 do
		(
			local node = xmlStruct.document.DocumentElement.ChildNodes.Item[i]
			
			if texture.name == node.name then
			(
				result = (((readValue (node.Attributes.Item[0].value as stringStream)) * 100.0) as string) + "%"
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- calculateMemory() Calculates estimated memory based on the parsed size and alpha variables.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn calculateMemory size alpha =
	(
		if alpha then
		(
			ceil ((size.x * size.y) / (1024.0 * 1024.0) * memory1024Alpha) / 1024
		)
		else
		(
			ceil ((size.x * size.y) / (1024.0 * 1024.0) * memory1024) / 1024
		)
	),
	
	
	mapped fn setTagScaleAndMemory texture memoryOnly:false =
	(
		if not memoryOnly then
		(
			local scaleValue = (readValue ((substituteString (getScaleFromXML texture) "%" "") as stringStream)) / 100.0
			
			texture.tagScale = scaleValue
		)
		
		local pcSize = (texture.size * scalePC) * texture.tagScale
		local XboxSize = (texture.size * scale360) * texture.tagScale
		local PS3Size = (texture.size * scalePS3) * texture.tagScale
		
		case toolStripMemoryCombo.text of
		(
			"PC":texture.memory = calculateMemory pcSize texture.alpha
			"XBox360":texture.memory = calculateMemory XboxSize texture.alpha
			"PS3":texture.memory = calculateMemory PS3Size texture.alpha
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- newListViewItem() Creates a listViewItem based on the parsed texture variable.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn newListViewItem texture =
	(
		local listViewItem = dotNetObject "System.Windows.Forms.ListViewItem" texture.name
		listViewItem.tag = dotNetMXSValue texture
		
		case of
		(
			(matchPattern texture.type pattern:"diffuse*"): listViewItem.ImageIndex = 0
			(matchPattern texture.type pattern:"bump*"): listViewItem.ImageIndex = 1
			(matchPattern texture.type pattern:"specular*"): listViewItem.ImageIndex = 2
			(matchPattern texture.type pattern:"environment*"): listViewItem.ImageIndex = 3
		)
		
		if texture.isGlobal then
		(
			listViewItem.font = dotNetObject "System.Drawing.Font" "Trebuchet MS" 8.0 RS_dotNetPreset.f_Italic
-- 			listViewItem.foreColor = RS_dotNetClass.colourClass.fromARGB 190 0 0--RS_dotNetPreset.errorColour 190 0 0
			listViewItem.backColor = globalTextureColour --200 200 200
		)
		
		if texture.tagDuplicate then
		(
			listViewItem.backColor = tagDuplicateColour
		)
		
		local scaleString = (texture.tagScale * 100.0) as string + "%"
		local pcSize = (texture.size * scalePC) * texture.tagScale
		local XboxSize = (texture.size * scale360) * texture.tagScale
		local PS3Size = (texture.size * scalePS3) * texture.tagScale
		
		listViewItem.SubItems.add texture.realTXD
		listViewItem.SubItems.add (texture.composite as string)
		listViewItem.SubItems.add (texture.alpha as string)
		listViewItem.SubItems.add (texture.objectArray.count as string)
		listViewItem.SubItems.add (texture.size as string)
		listViewItem.SubItems.add (pcSize as string)
		listViewItem.SubItems.add (XboxSize as string)
		listViewItem.SubItems.add (PS3Size as string)
		listViewItem.SubItems.add (texture.memory as string + "K")
		listViewItem.SubItems.add scaleString
-- 		listViewItem.SubItems.add filter
		
		listViewItem
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- isolateObjects() Mapped, hides the parsed object if it's not in the parsed array.
	---------------------------------------------------------------------------------------------------------------------------------------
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
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- compareName() Qsort function to sort textures based on their name.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn compareName v1 v2 =
	(
		case of
		(
			(v1.name > v2.name): 1
			(v1.name < v2.name): -1
			default:0
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- compareTXD() Qsort function to sort textures based on their TXD.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn compareTXD v1 v2 =
	(
		case of
		(
			(v1.realTXD > v2.realTXD): 1
			(v1.realTXD < v2.realTXD): -1
			default:0
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- compareUsed() Qsort function to sort textures based on the number of objects they're used on.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn compareUsed v1 v2 =
	(
		case of
		(
			(v1.objectArray.count < v2.objectArray.count): 1
			(v1.objectArray.count > v2.objectArray.count): -1
			default:compareName v1 v2
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- compareComposite() Qsort function to sort textures based on weather they are composite textures or not.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn compareComposite v1 v2 =
	(
		case of
		(
			(v1.composite and not v2.composite): -1
			(v2.composite and not v1.composite): 1
			default:compareName v1 v2
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- compareAlpha() Qsort function to sort textures based on weather they have alpha or not.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn compareAlpha v1 v2 =
	(
		case of
		(
			(v1.alpha and not v2.alpha): -1
			(v2.alpha and not v1.alpha): 1
			default:compareName v1 v2
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- compareInput() Qsort function to sort textures based on the input size of the textures.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn compareInput v1 v2 =
	(
		local result = (v1.size.x * v1.size.y) - (v2.size.x * v2.size.y)
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:compareName v1 v2
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- comparePC() Qsort function to sort textures based on the PC size of the textures.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn comparePC v1 v2 =
	(
		local size1 = (v1.size * scalePC) * v1.tagScale
		local size2 = (v2.size * scalePC) * v2.tagScale
		
		local result = (size1.x * size1.y) - (size2.x * size2.y)
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:compareName v1 v2
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- compare360() Qsort function to sort textures based on the 360 size of the textures.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn compare360 v1 v2 =
	(
		local size1 = (v1.size * scale360) * v1.tagScale
		local size2 = (v2.size * scale360) * v2.tagScale
		
		local result = (size1.x * size1.y) - (size2.x * size2.y)
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:compareName v1 v2
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- comparePS3() Qsort function to sort textures based on the PS3 size of the textures.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn comparePS3 v1 v2 =
	(
		local size1 = (v1.size * scalePS3) * v1.tagScale
		local size2 = (v2.size * scalePS3) * v2.tagScale
		
		local result = (size1.x * size1.y) - (size2.x * size2.y)
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:compareName v1 v2
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- compareMemory() Qsort function to sort textures based on the memory.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn compareMemory v1 v2 =
	(
		local result = v1.memory - v2.memory
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:compareName v1 v2
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- compareScale() Qsort function to sort textures based on the scale.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn compareScale v1 v2 =
	(
		local result = v1.tagScale - v2.tagScale
		
		case of
		(
			(result < 0.0): 1
			(result > 0.0): -1
			default:compareName v1 v2
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- compareType() Qsort function to sort textures based on the texture type.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn compareType v1 v2 =
	(
		local v1Match = (matchPattern v1.type pattern:(textureType + "*"))
		local v2Match = (matchPattern v2.type pattern:(textureType + "*"))
		
		case of
		(
			(v1Match and not v2Match): -1
			(v2Match and not v1Match): 1
			default:compareName v1 v2
		)
	),
	
	fn compareGlobal v1 v2 =
	(
		case of
		(
			(v1.isGlobal and not v2.isGlobal): -1
			(v2.isGlobal and not v1.isGlobal): 1
			default:compareName v1 v2
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- updateXML() Updates the scale for the parsed texture. Checks to see if the texture is a global texture e.g. in a parent TXD
	-- That one of the map file TXDs is assigned to so that it writes to the correct xml file. FILTERS ARE DISSABLED
	---------------------------------------------------------------------------------------------------------------------------------------
	fn updateXML texture scale = -- filter
	(
		local found = false
		local xmlStruct
		local XMLFile
		
		if texture.isGlobal then
		(
			xmlStruct = levelFileXML
			XMLFile = levelFile
		)
		else
		(
			xmlStruct = mapFileXML
			XMLFile = mapFile
		)
		
		for i = 0 to xmlStruct.document.DocumentElement.ChildNodes.Count - 1 do
		(
			local node = xmlStruct.document.DocumentElement.ChildNodes.Item[i]
			if (toLower texture.name) == (toLower node.name) then
			(
				found = true
				
				xmlStruct.document.DocumentElement.ChildNodes.Item[i].Attributes.Item[0].value = scale as string
-- 				xmlStruct.document.DocumentElement.ChildNodes.Item[i].Attributes.Item[1].value = filter as string
				xmlStruct.save XMLFile
			)
		)
		
		if not found then
		(
			local newItem = xmlStruct.createelement (toLower texture.name)
			local attr = xmlStruct.createattribute "size"
			attr.value = (scale as string)
			newItem.Attributes.Append (attr)
			
			attr = xmlStruct.createattribute "filter"
			attr.value = "A"
			newItem.Attributes.Append (attr)
			
			xmlStruct.document.DocumentElement.AppendChild (newItem)
			
			xmlStruct.save XMLFile
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- setScale() Mapped function that sets the scale of the parsed texture to the parsed scale. If type is not undefined, it 
	-- checks to see if the texture.type matches the parsed type before assigning the scale. This is used when setting scale format
	-- all textures matching a particular type e.g. diffuse textures.
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn setScale texture scale type:undefined =
	(
		local okToChange = (type != undefined and (matchPattern texture.type pattern:(type + "*"))) or type == undefined
		
		if okToChange then
		(
			texture.tagScale = scale
			updateXML texture scale
		)
	),
	
	
	
	
	
	
	---------------------------------------------------------------------------------------------------------------------------------------
	--
	-- UI EVENTS
	--
	---------------------------------------------------------------------------------------------------------------------------------------
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchFilterTypeChanged() Dispatches FilterTypeChanged(). Called when the user changes the filter type on one or more
	-- items via the right click menu.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchFilterTypeChanged s e =
	(
		RSL_TextureTagger.FilterTypeChanged s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- formClosing() Changes the filter setting for the chosen textures to the selected filter.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn FilterTypeChanged s e =
	(
		
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchOnScaleTypeChanged() Dispatches ScaleTypeChanged(). Called when the user changes the scale on one or more
	-- items via the right click menu.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchOnScaleTypeChanged s e =
	(
		RSL_TextureTagger.ScaleTypeChanged s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- formClosing() Changes the scale setting for the chosen textures to the selected scale.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn ScaleTypeChanged s e =
	(
		local value = (readValue ((substituteString s.Text "%" "") as stringStream)) / 100.0
		local tag = s.tag
		local type = undefined
		local array = textureArray
		
		if tag != undefined then
		(
			type = s.tag.value
		)
		
		if type == undefined then
		(
			array = #()
			
			for i = 0 to mainListView.selectedIndices.count - 1 do
			(
				local index = mainListView.selectedIndices.item[i] + 1
				
				append array textureArray[index]
			)
		)
		
		setScale array value type:type 
		
		array = undefined
		
		updateList = true
		mainListView.invalidate()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- CreateDropDownFilterItems() Creates a menu item for each variable in filterArray, assigns the parsed eventHandler to them
	-- and assigns them to the parsed menu variable.
	-- The optional tag variable is used when differentiating between particular texture types e.g. diffuse, normal textures.
	-- FILTERS ARE CURRENTLY DISSABLED
	---------------------------------------------------------------------------------------------------------------------------------------
	fn CreateDropDownFilterItems menu eventHandler tag:undefined =
	(
		-- create a sub menu for filters to be assigned to the parsed menu
		local filterMenu = dotNetObject "ToolStripMenuItem"
		filterMenu.text = "Filters..."
		
		filterMenu.enabled = false --THIS NEEDS REMOVING ONCE WE HAVE THE PROPER FILTER NAMES
		
		-- add the filter menu and a separator to the parsed menu
		menu.DropDownItems.addRange #(filterMenu, (dotNetObject "ToolStripSeparator"))
		
		-- for each filter , create a menu item, assign the tag if not undefined and assign the parsed evenHandler.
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
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- CreateDropDownSizeItems() Creates a menu item for each variable in sizeArray, assigns the parsed eventHandler to them
	-- and assigns them to the parsed menu variable.
	-- The optional tag variable is used when differentiating between particular texture types e.g. diffuse, normal textures.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn CreateDropDownSizeItems menu eventHandler tag:undefined =
	(
		-- for each size, create a menu item, assign the tag if not undefined and assign the parsed evenHandler.
		for entry in sizeArray do
		(
			local sizeMenu = dotNetObject "ToolStripMenuItem"
			sizeMenu.text = entry
			
			if tag != undefined then
			(
				sizeMenu.tag = dotNetMXSValue tag
			)
			
			dotnet.addEventHandler sizeMenu "Click" eventHandler
			
			append sizeControlArray sizeMenu
			
			menu.DropDownItems.Add sizeMenu
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchOnFormClosing() Dispatches formClosing(). Called when the user closes the main form/dialog.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchOnFormClosing s e =
	(
		RSL_TextureTagger.formClosing s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- formClosing() Saves info to the ini file when the form/dialog closes.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn formClosing s e =
	(
		
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchSortChanged() Dispatches sortChanged(). Called when the user changes the selection in the sort combo.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchSortChanged s e =
	(
		RSL_TextureTagger.sortChanged s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- sortChanged() Sorts the listview depending on the selection in the sort combo.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn sortChanged s e =
	(
-- 		mainListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").None
		
		case s.Text of
		(
			default:
			(
				textureType = s.Text
				qSort textureArray compareType
			)
			"Name":
			(
				qSort textureArray compareName
			)
			"TXD":
			(
				qSort textureArray compareTXD
			)
			"Used":
			(
				qSort textureArray compareUsed
			)
			"Composite":
			(
				qSort textureArray compareComposite
			)
			"Alpha":
			(
				qSort textureArray compareAlpha
			)
			"Input":
			(
				qSort textureArray compareInput
			)
			"PC":
			(
				qSort textureArray comparePC
			)
			"XBox360":
			(
				qSort textureArray compare360
			)
			"PS3":
			(
				qSort textureArray comparePS3
			)
			"Memory":
			(
				qSort textureArray compareMemory
			)
			"Scale":
			(
				print "Scale!"
				qSort textureArray compareScale
			)
			"Filter":
			(
				-- THIS NEEDS TO BE CHANGED WHEN WE START SUPPORTING TEXTURE FILTER AND COMPRESSION
				qSort textureArray compareName
			)
			"Global":
			(
				qSort textureArray compareGlobal
			)
		)
		
		updateList = true
		mainListView.invalidate()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchIsolatePressed() Dispatches IsolatePressed(). Called when the user presses the isolate button.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchIsolatePressed s e =
	(
		RSL_TextureTagger.IsolatePressed s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- IsolatePressed() Hides objects that do not have the selected texture in the listview assigned to them.
	-- If the isolate button is un-checked, it resets the hide state of all objects to what it was before it was checked.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn IsolatePressed s e =
	(
		if s.Checked then
		(
			preIsolateArray = for object in objects where not object.isHidden collect object
			
			if mainListView.SelectedIndices.count > 0 and isolateButton.checked then
			(
				local objectArray = #()
				
				for i = 0 to mainListView.SelectedIndices.count - 1 do
				(
					local index = mainListView.SelectedIndices.item[i]
					local texture = textureArray[index + 1]
					
					objectArray += texture.objectArray
				)
				
				isolateObjects objects objectArray
			)
		)
		else
		(
			isolateObjects objects preIsolateArray
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchMemoryChanged() Dispatches memoryChanged(). Called when the user changes the selection in the memory combo.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchMemoryChanged s e =
	(
		RSL_TextureTagger.memoryChanged s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- memoryChanged() Modifys entries in the memory column of the listview to show memory for the selected platform in the memory combo.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn memoryChanged s e =
	(
		setTagScaleAndMemory textureArray memoryOnly:true
		
		local mem = 0
		for texture in textureArray do 
		(
			mem += texture.memory
		)
		
		memoryCount.text = "Total Memory " + s.text + ": " + ((mem / 1024.0) as string) + " MB"
		
		updateList = true
		mainListView.invalidate()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchHelpPressed() Dispatches helpPressed(). Called when the user presses the help button.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchHelpPressed s e =
	(
		RSL_TextureTagger.helpPressed s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- helpPressed() Shows the help page in the browser.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn helpPressed s e =
	(
		ShellLaunch helpLink ""
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchOnSelectAllPressed() Dispatches selectAllPressed(). Called when the user selects all from the right click menu.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchOnSelectAllPressed s e =
	(
		RSL_TextureTagger.selectAllPressed s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- selectAllPressed() Selects all textures in the listview.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn selectAllPressed s e =
	(
-- 		print mainListView.selectedIndices.count
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchOnResetPressed() Dispatches resetPressed(). Called when the user resets from the right click menu.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchOnResetPressed s e =
	(
		RSL_TextureTagger.resetPressed s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- resetPressed() Resets the scale for all textures in the listview
	---------------------------------------------------------------------------------------------------------------------------------------
	fn resetPressed s e =
	(
		setScale textureArray 1.0
		
		updateList = true
		mainListView.invalidate()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchListViewIndexChanged() Dispatches listViewIndexChanged(). Called when the user selects a different texture
	-- in the listview.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchListViewIndexChanged s e =
	(
		RSL_TextureTagger.listViewIndexChanged s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- listViewIndexChanged() Hide/un-hides objects if Isolate Mode is checked.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn listViewIndexChanged s e =
	(
		if s.SelectedIndices.count > 0 and isolateButton.checked then
		(
			local objectArray = #()
			
			for i = 0 to mainListView.SelectedIndices.count - 1 do
			(
				local index = mainListView.SelectedIndices.item[i]
				local texture = textureArray[index + 1]
				
				objectArray += texture.objectArray
			)
			
			isolateObjects objects objectArray
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchListViewDoubleClick() Dispatches listViewDoubleClick(). Called when the user double clicks a texture in the listview.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchListViewDoubleClick s e =
	(
		RSL_TextureTagger.listViewDoubleClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- listViewDoubleClick() Displays all the sub textures that make up the selected texture  in the listview.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn listViewDoubleClick s e =
	(
		local index = s.selectedIndices.item[0]
		local texture = textureArray[index + 1]
		
		for entry in texture.textures do 
		(
			try (display (openBitmap entry)) catch()
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchListViewColumnClick() Dispatches ListViewColumnClick(). Called when the user clicks a column in the listview.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchListViewColumnClick s e =
	(
		RSL_TextureTagger.ListViewColumnClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- ListViewColumnClick() Sorts the items in the listView based on the column clicked
	---------------------------------------------------------------------------------------------------------------------------------------
	fn ListViewColumnClick s e =
	(
		local index = e.column
		local column = mainListView.columns.item[index]
		
		sortChanged column e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchCreateVirtualItem() Dispatches createVirtualItem(). Called when the listview gets updated.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchCreateVirtualItem s e =
	(
		RSL_TextureTagger.createVirtualItem s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createVirtualItem() Creates listview items when the listview gets updated.
	-- Checks to see if the required item is already in the cache before creating it.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createVirtualItem s e =
	(
		local data = s.tag.value
		-- If the listView item we want is already in the cache, we retrieve from the cache rather than making a new iten
		if data.listViewCache.count != 0 and e.ItemIndex >= data.first and e.itemIndex < (data.first + data.listViewCache.count) and not updateList then
		(
			local index = e.ItemIndex - data.first + 1 -- + 1 because dotNet indices start at zero
			
			e.Item = data.listViewCache[index]
		)
		else
		(
			-- the item is not in the cache so we must make a new item
			local index = (e.itemIndex + 1) -- + 1 because dotNet indices start at zero
			local texture = textureArray[index]
			
			e.item = newListViewItem texture
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchCacheVirtualItems() Dispatches cacheVirtualItems(). Called when the listview needs to cache items.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchCacheVirtualItems s e =
	(
		RSL_TextureTagger.cacheVirtualItems s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- cacheVirtualItems() Caches all the visible items to an array so that it only creates new items when the cache is invalid.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn cacheVirtualItems s e =
	(
		local data = s.tag.value
		-- if the cache still contains all the items we need, we don't need to rebuild the cache
		if data.listViewCache.count != 0 and e.startIndex >= data.first and e.endIndex <= (data.first + data.listViewCache.count) and not updateList then
		(
			-- do nothing, the cache is still valid!
		)
		else
		(
			-- the cache does not contain all the items we need so we rebuild the cache
			data.first = e.startIndex
			data.listViewCache = #()
			data.listViewCache.count = e.EndIndex - e.StartIndex + 1 -- + 1 because dotNet indices start at zero
			
			for i = 1 to data.listViewCache.count do 
			(
				local index = (i + data.first) -- + 1 because dotNet indices start at zero
				local texture = textureArray[index]
				
				data.listViewCache[i] = newListViewItem texture
			)
			
			updateList = false
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createForm() Creates the main texture tagger dialog
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createForm = 
	(
		clearListener()
		RsMapSetupGlobals()
		
		if (readGlobalParents()) then
		(
			if rsMapLevel != "" then
			(
				perforceSynch()
				setPlatformScales()
				loadXMLFiles()
				readLocal()
				
				taggerForm = RS_dotNetUI.maxForm "taggerForm" text:"R* Texture Tagger v2.0" size:[768,768] min:[212,64] borderStyle:RS_dotNetPreset.FB_SizableToolWindow
				taggerForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
				dotnet.addEventHandler taggerForm "FormClosing" dispatchOnFormClosing
				
				toolStripSortLabel = dotNetObject "ToolStripLabel"
				toolStripSortLabel.Text = "Sort By:"
				toolStripSortLabel.backColor = RS_dotNetClass.systemColourClass.control
				
				toolStripSortCombo = RS_dotNetUI.ToolStripCombo "toolStripSortCombo" text:listViewColumns[1]
				toolStripSortCombo.FlatStyle = RS_dotNetPreset.FS_System
				toolStripSortCombo.AutoSize = false
				toolStripSortCombo.width = 120
				toolStripSortCombo.Items.AddRange (listViewColumns + types)
				dotnet.addEventHandler toolStripSortCombo "SelectedIndexChanged" dispatchSortChanged
				
				isolateButton = RS_dotNetUI.toolStripButton "isolateButton" text:"Isolate Mode" CheckOnClick:true
				isolateButton.AutoSize = false
				isolateButton.width = 120
				dotnet.addEventHandler isolateButton "Click" dispatchIsolatePressed
				
				toolStripMemoryLabel = dotNetObject "ToolStripLabel"
				toolStripMemoryLabel.Text = "Memory:"
				toolStripMemoryLabel.backColor = RS_dotNetClass.systemColourClass.control
				
				toolStripMemoryCombo = RS_dotNetUI.ToolStripCombo "toolStripMemoryCombo" text:platforms[1]
				toolStripMemoryCombo.FlatStyle = RS_dotNetPreset.FS_System
				toolStripMemoryCombo.AutoSize = false
				toolStripMemoryCombo.width = 120
				toolStripMemoryCombo.Items.AddRange platforms
				dotnet.addEventHandler toolStripMemoryCombo "SelectedIndexChanged" dispatchMemoryChanged
				
				helpButton = RS_dotNetUI.toolStripButton "helpButton" text:"Help" CheckOnClick:false
				helpButton.AutoSize = false
				helpButton.width = 120
				dotnet.addEventHandler helpButton "Click" dispatchHelpPressed
				
				mainToolStrip = RS_dotNetUI.ToolStrip "filterToolStrip" dockStyle:RS_dotNetPreset.DS_Fill
				mainToolStrip.GripStyle = (dotNetClass "System.Windows.Forms.ToolStripGripStyle").Hidden
				mainToolStrip.Items.AddRange #(toolStripSortLabel, toolStripSortCombo, isolateButton, toolStripMemoryLabel, toolStripMemoryCombo, helpButton)
				
				selectedMenu = dotNetObject "ToolStripMenuItem"
				selectedMenu.text = "Selected Items"
				
				CreateDropDownFilterItems selectedMenu dispatchFilterTypeChanged tag:undefined
				CreateDropDownSizeItems selectedMenu dispatchOnScaleTypeChanged tag:undefined
				
				diffuseMenu = dotNetObject "ToolStripMenuItem"
				diffuseMenu.text = "Diffuse Textures..."
				
				CreateDropDownFilterItems diffuseMenu dispatchFilterTypeChanged tag:"diffuse" 
				CreateDropDownSizeItems diffuseMenu dispatchOnScaleTypeChanged tag:"diffuse" 
				
				specularMenu = dotNetObject "ToolStripMenuItem"
				specularMenu.text = "Specular Textures..."
				
				CreateDropDownFilterItems specularMenu dispatchFilterTypeChanged tag:"specular" 
				CreateDropDownSizeItems specularMenu dispatchOnScaleTypeChanged tag:"specular"
				
				normalMenu = dotNetObject "ToolStripMenuItem"
				normalMenu.text = "Normal Textures..."
				
				CreateDropDownFilterItems normalMenu dispatchFilterTypeChanged tag:"bump"
				CreateDropDownSizeItems normalMenu dispatchOnScaleTypeChanged tag:"bump"
				
				environmentMenu = dotNetObject "ToolStripMenuItem"
				environmentMenu.text = "Environment Textures..."
				
				CreateDropDownFilterItems environmentMenu dispatchFilterTypeChanged tag:"environment"
				CreateDropDownSizeItems environmentMenu dispatchOnScaleTypeChanged tag:"environment"
				
				selectAllMenu = dotNetObject "ToolStripMenuItem"
				selectAllMenu.text = "Select All..."
				dotnet.addEventHandler selectAllMenu "Click" dispatchOnSelectAllPressed
				
				resetMenu = dotNetObject "ToolStripMenuItem"
				resetMenu.text = "Reset All..."
				dotnet.addEventHandler resetMenu "Click" dispatchOnResetPressed
				
				mainListViewRickClick = dotNetObject "ContextMenuStrip"
				mainListViewRickClick.RenderMode = (dotNetClass "System.Windows.Forms.ToolStripRenderMode").Professional
				mainListViewRickClick.Items.AddRange #(selectedMenu, (dotNetObject "ToolStripSeparator"),diffuseMenu, specularMenu, normalMenu,environmentMenu, (dotNetObject "ToolStripSeparator"), resetMenu)
				
				mainListView = RS_dotNetUI.listView "mainListView" dockStyle:RS_dotNetPreset.DS_Fill
				mainListView.view = (dotNetClass "System.Windows.Forms.View").Details
				mainListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").None
				mainListView.HideSelection = false
				mainListView.scrollable = true
				mainListView.fullRowSelect = true
				mainListView.multiSelect = true
				mainListView.virtualMode = true
				mainListView.backColor = RS_dotNetPreset.controlColour_Medium
				mainListView.ContextMenuStrip = mainListViewRickClick
				mainListView.tag = dotNetMXSValue (RSL_VirtualListViewData listViewCache:#() first:0)
				dotnet.addEventHandler mainListView "SelectedIndexChanged" dispatchListViewIndexChanged
				dotnet.addEventHandler mainListView "DoubleClick" dispatchListViewDoubleClick
				dotnet.addEventHandler mainListView "ColumnClick" dispatchListViewColumnClick
				dotNet.addEventHandler mainListView "RetrieveVirtualItem" dispatchCreateVirtualItem
				dotNet.addEventHandler mainListView "CacheVirtualItems" dispatchCacheVirtualItems
				
				local cDepth = dotNetClass "ColorDepth"
				local imageList = dotNetObject "System.Windows.Forms.ImageList"
				local largeImageSize = dotNetObject "System.Drawing.Size" 16 16
				
				imageList.imagesize = largeImageSize
				imageList.ColorDepth = cDepth.Depth32Bit
				
				for entry in iconArray do
				(
					imageList.images.Add (RS_dotNetObject.imageObject entry)
				)
				
				mainListView.smallImageList = imageList
				
				
				mainTable = RS_dotNetUI.tableLayout "mainTable" text:"mainTable" collumns:#((dataPair type:"Percent" value:50)) \
																	dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
				mainTable.BackColor = RS_dotNetPreset.controlColour_Medium
				
				mainTable.RowCount = 2
				mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute"24)
				mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "percent" 50)
				
				mainTable.controls.add mainToolStrip 0 0
				mainTable.controls.add mainListView 0 1
				
				textureCount = dotNetObject "ToolStripStatusLabel"
				textureCount.text = "Textures: "
				textureCount.BackColor = RS_dotNetClass.systemColourClass.control
				
				memoryCount = dotNetObject "ToolStripStatusLabel"
				memoryCount.text = "Total Memory "
				memoryCount.BackColor = RS_dotNetClass.systemColourClass.control
				
				platformScales = dotNetObject "ToolStripStatusLabel"
				platformScales.text = "Platform Scales - PC: " + (scalePC * 100.0) as string + "% 360: " + (scale360 * 100.0) as string + "% PS3: " + (scalePS3 * 100.0) as string + "%"
				platformScales.BackColor = RS_dotNetClass.systemColourClass.control
				
				statusStrip = dotNetObject "StatusStrip"
				statusStrip.Items.AddRange #(textureCount,memoryCount,platformScales)
				
				taggerForm.controls.add mainTable
				taggerForm.controls.add statusStrip
				
				textureArray = TXDOps.getTexturesFromScene localTXDArray globalParentArray TXDOps
				
				textureCount.text = "Textures: " + textureArray.count as string
				
				local mem = 0
				for texture in textureArray do 
				(
					setTagScaleAndMemory texture
					
					mem += texture.memory
				)
				
				qSort textureArray compareName
				
				memoryCount.text = "Total Memory " + toolStripMemoryCombo.text + ":" + ((mem / 1024.0) as string) + " MB"
				
				mainListView.virtualListSize = textureArray.count
				mainListView.invalidate()
				
				for column in listViewColumns do
				(
					mainListView.Columns.Add column -1
				)
				
				mainListView.AutoResizeColumns (dotNetClass "ColumnHeaderAutoResizeStyle").HeaderSize
				
				taggerForm.showModeless()
			)
			else
			(
				local errorString = ""
				
				if maxFilename == "" then
				(
					errorString = "It is an unsaved max file.\n\nMake sure you save it in the correct directory structure and then run the tool again."
				)
				else
				(
					errorString = "It is not saved in a valid map directory.\n\nIf you believe it is a valid level, make sure it's saved in the correct directory structure and that there is a valid entry for it in maps/output.xml."
				)
				
				messageBox ("This max file does not appear to be in a valid level.\n" + errorString) title:"Error..."
			)
		)
		else
		(
			messageBox ("Global.txt is missing. Make sure you do a get of //projects/payne/tools/.\n" + parentiseGlobalFile) title:"Error..."
		)
	)
)

-- if the global variable RSL_TextureTagger is not undefined, the texture tagger is probably open so we try to close it before assigning and opening.
if RSL_TextureTagger != undefined then
(
	try
	(
		RSL_TextureTagger.taggerForm.Close()
	)
	catch()
)

-- create an instance of the RSL_TextureTag struct
RSL_TextureTagger = RSL_TextureTag()
-- create the main form/dialog
RSL_TextureTagger.createForm()	
