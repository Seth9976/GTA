-------------------------------------------------------------------------------------------------------------------------------------------
-- RSL_TXDOpsExportParent
-- By Paul Truss
-- Senior Technical Artist
-- Rockstar Games London
-- 15/10/2010
--
-- Tool for exporting parent TXDs.
-------------------------------------------------------------------------------------------------------------------------------------------
-- perforce integration script
filein "pipeline/util/p4.ms"

-- TXD Ops classes e.g. RSL_TextureObject
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_dotNetClasses.ms")
filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\utils\\RSL_dotNetUIOps.ms")
fileIn (RsConfigGetWildWestDir() + "script/max/Rockstar_London/helpers/RSL_TXDOpsStructs.ms")
fileIn (RsConfigGetWildWestDir() + "script/max/Rockstar_London/pipeline/RSL_textureShiftOps.ms")

fileIn (scriptsPath + "pipeline/util/file.ms")
filein (scriptsPath + "pipeline/util/rb_script_generator.ms")
filein (scriptsPath + "pipeline/export/maps/maptxd.ms")


global RSL_TXDOpsExport -- struct instance

struct RSL_mapFileTXDData
(
	name,
	TXDArray = #()
)

struct RSL_LevelMapFileData
(
	name,
	mapFileArray = #()
)

struct RSL_TXDOpsExportParent
(
	---------------------------------------------------------------------------------------------------------------------------------------
	-- Struct variables
	---------------------------------------------------------------------------------------------------------------------------------------
	-- struct instance of RsMapParentTXD() defined when the form opens
	mapParentTXD, -- = RsMapParentTXD(),
	tShift, -- = RSL_textureShiftOps(),
	p4 = RsPerforce(), -- struct instance
	
	parentiseGlobalFile = substituteString (RsConfigGetContentDir() + "txdparents\\global.txt") "/" "\\", -- global parents text file
	intermediatePath = project.independent + ("/intermediate/levels/"),
	rootDirectory = project.intermediate + "/globaltexturetag",
	
	LODDirectory = RsConfigGetLodTexDir(), -- LOD texture directory
	textureDirectory = project.nettexture + "/", -- textures cache directory
-- 	textureArray = getFiles (textureDirectory + "*.dds"), -- array of textures in the cache
-- 	textureNames = for entry in textureArray collect (getFilenameFile (toLower entry)), -- array of texture names from the cache
	
	parentTXDArray = #(),
	localTXDArray = #(),
	childTXDArray = #(),
	LevelMapFileDataArray = #(),
	
-- 	TXDListTrue = RS_dotNetClass.colourClass.fromARGB 195 249 202,
-- 	TXDListFalse = RS_dotNetClass.colourClass.fromARGB 246 198 202,
	
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- UI variables
	---------------------------------------------------------------------------------------------------------------------------------------
	exportParentForm,
	parentListView,
	texturesTreeView,
	missingTexturesListView,
	parentTreeView,
	exportSelectedButton,
	exportAllButton,
	
	progressForm,mainLabel,mainProgress,secondaryLabel,secondaryProgress,
	
	---------------------------------------------------------------------------------------------------------------------------------------
	--
	-- FUNCTIONS
	--
	---------------------------------------------------------------------------------------------------------------------------------------
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createProgress() Creates a progress dialog with the parsed title variable. If single is true, only creates a dialog with
	-- one progress bar
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createProgress title single:false =
	(
		local size = [512,64]
		
		if not single then
		(
			size = [512,104]
		)
		
		progressForm = RS_dotNetUI.maxForm "progressForm" text:title Size:size min:size borderStyle:RS_dotNetPreset.FB_FixedToolWindow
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
		
		secondaryLabel = RS_dotNetUI.Label "secondaryLabel" text:(toUpper "") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Left 
		secondaryLabel.width = 512
		secondaryLabel.font = RS_dotNetPreset.FontStandard
		
		secondaryProgress = dotNetObject "progressBar"
		secondaryProgress.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		secondaryProgress.Style = (dotNetClass "System.Windows.Forms.ProgressBarStyle").Continuous
		secondaryProgress.BackColor = RS_dotNetClass.colourClass.DimGray
		secondaryProgress.ForeColor = RS_dotNetClass.colourClass.fromARGB 255 127.5 0
		
		progressTable = RS_dotNetUI.tableLayout "progressTable" text:"progressTable" collumns:#((dataPair type:"Percent" value:50)) \
															dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
		progressTable.BackColor = RS_dotNetPreset.controlColour_Medium
		
		progressTable.RowCount = 4
		progressTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		progressTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		
		if not single then
		(
			progressTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
			progressTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		)
		
		progressTable.controls.add mainLabel 0 0
		progressTable.controls.add mainProgress 0 1
		
		if not single then
		(
			progressTable.controls.add secondaryLabel 0 2
			progressTable.controls.add secondaryProgress 0 3
		)
		
		progressForm.controls.add progressTable
		
		progressForm.showModeless()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getLevels() Returns the result array variable containg a dataPair for each level found in the independent directory.
	-- Each dataPair consists of a name and a directory
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getLevels =
	(
		local result = #()
		local levelDirectories = getDirectories (project.independent + "/levels/*")
		
		levels = #(#(),#())
		
		for directory in levelDirectories do
		(
			local dataStream = directory as stringStream
			skipToString dataStream "\\levels\\"
			local mapName = readDelimitedString dataStream "\\"
			
			append result (DataPair name:mapName directory:directory)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getLevelMapFileData() Creates a RSL_LevelMapFileData entry for each level containing names for each map file in the level.
	-- appends them to the LevelMapFileDataArray struct variable.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getLevelMapFileData =
	(
		LevelMapFileDataArray = #()
		local levels = getLevels()
		
		for entry in levels do
		(
			local Level = RSL_LevelMapFileData name:entry.name
			local mapFiles = RS_dotNetClass.directoryClass.GetFiles entry.directory "*.rpf" (DotNetClass "System.IO.SearchOption").AllDirectories
			
			Level.mapFileArray = for entry in mapFiles collect (getFilenameFile entry)
			
			append LevelMapFileDataArray Level
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- readGlobalParents() Reads the struct variable parentiseGlobalFile and creates parent TXD from the entries it finds.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn readGlobalParents =
	(
		local result = true
		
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
								textureArray[n] = (RSL_TXDTexture name:(filterString (readLine dataStream) "= ")[2] type:"unused")
							)
						)
						
						local newParent = RSL_ParentTXD name:name textureArray:textureArray
						
						append parentTXDArray newParent
					)
				)
			)
			
			close dataStream
		)
		else
		(
			result = false
			messageBox ("Failed to find global.txt\n" + parentiseGlobalFile) title:"Error..."
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findMapFileTXDData() Searches the localTXDArray struct variable for a RSL_LevelMapFileData struct that has the same
	-- name property as the parsed name variable. Returns the index in localTXDArray if found.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findMapFileTXDData name =
	(
		local result = 0
		
		for i = 1 to localTXDArray.count do 
		(
			if localTXDArray[i].name == name then
			(
				result = i
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findMapFileTXDData() Mapped function that reads the parsed file and appends a RSL_mapFileTXDData to the localTXDArray
	-- struct variable. If the newChild is in a level already added to the localTXDArray struct variable, it appends the child to 
	-- the RSL_mapFileTXDData.TXDArray.
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn readLocalFile file =
	(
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
						
					)
					else
					(
						-- we've found a TXD that is linked to a parent TXD
						local newChild = dataPair name:name parent:parent
						local index = findMapFileTXDData (getFilenameFile file)
						
						if index > 0 then
						(
							append localTXDArray[index].TXDArray newChild
						)
						else
						(
							append localTXDArray (RSL_mapFileTXDData name:(getFilenameFile file) TXDArray:#(newChild))
						)
					)
				)
			)
		)
		
		close dataStream
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getLocalTXDs() Collects all the local text files in the txdparents directory and reads them.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getLocalTXDs =
	(
		localTXDArray = #()
		
		local localFiles = getFiles (RsConfigGetContentDir() + "txdparents\\*.txt")
		local globalFile = substituteString (RsConfigGetContentDir() + "txdparents\\global.txt") "/" "\\"
		local index = findItem localFiles globalFile
		
		if index > 0 then
		(
			deleteItem localFiles index
		)
		
		readLocalFile localFiles
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getParentFromLocal() Searches through the parsed array variable for a RSL_mapFileTXDData with the same name as the
	-- parsed name variable and returns the parent variable. Returns undefined if not found.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getParentFromLocal name array =
	(
		local result
		
		for entry in array do 
		(
			if entry.name == name then
			(
				result = entry.parent
				exit
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- readXML() Reads the parsed xmlFile and creates a RSL_ChildTXD for each TXD found. Appends the RSL_ChildTXD to the
	-- parsed result array.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn readXML xmlFile &result =
	(
		local mapFile = substituteString (getFilenameFile xmlFile) "_TXDList" ""
		local XMLstruct = XmlDocument()
		XMLstruct.init()
		XMLstruct.load xmlFile
		
		mainLabel.text = "Reading: " + mapFile
		
		local TXDSNode = XMLstruct.document.DocumentElement
		
		for i = 0 to TXDSNode.ChildNodes.Count - 1 do
		(
			local TXDNode = TXDSNode.ChildNodes.Item[i]
			local textureArray = #()
			
			-- the childNodes of TXDNode are all texture entries
			for t = 0 to TXDNode.ChildNodes.Count - 1 do
			(
				local textureEntry = TXDNode.ChildNodes.Item[t]
				local size = readValue (stringStream (textureEntry.Attributes.ItemOf "size").value)
				local memory = 0.0
				local memAttr = (textureEntry.Attributes.ItemOf "memory")
				
				if memAttr != undefined then
				(
					memory = memAttr.value as float
				)
				
				local type 
				if (textureEntry.Attributes.ItemOf "type") != undefined then
				(
					type = (textureEntry.Attributes.ItemOf "type").value
				)
				
 				local isLOD
				if (textureEntry.Attributes.ItemOf "islod") != undefined then
				(
					isLOD = readValue (stringStream (textureEntry.Attributes.ItemOf "islod").value)
				)
				
				local subTextureArray = #()
				subTextureArray.count = textureEntry.ChildNodes.Count
				
				for s = 0 to textureEntry.ChildNodes.Count - 1 do
				(
					local subTextureEntry = textureEntry.ChildNodes.Item[s]
					subTextureArray[s + 1] = (subTextureEntry.Attributes.ItemOf "file").value
				)
				
				append textureArray (RSL_TXDTexture name:(textureEntry.Attributes.ItemOf "name").value size:size memory:memory type:type TXD:TXDNode.name isLOD:isLOD textures:subTextureArray)
			)
			
			if textureArray.count > 0 then
			(
				local newChild = RSL_ChildTXD name:TXDNode.name mapFile:mapFile textureArray:textureArray
				newChild.getMemory()
				
				local index = findMapFileTXDData mapFile
				
				if index > 0 then
				(
					newChild.parent = getParentFromLocal newChild.name localTXDArray[index].TXDArray
				)
				
				append result newChild
			)
		)
		
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getXMLData() Collects all the TXDList files for all the levels and reads the data for each one.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getXMLData =
	(
		childTXDArray = #()
		
		local TXDListFiles = RS_dotNetClass.directoryClass.GetFiles intermediatePath "*_TXDList.xml" (DotNetClass "System.IO.SearchOption").AllDirectories
		local count = 0.0
		
		createProgress "Loading Xml Files..." single:true
		
		for file in TXDListFiles do 
		(
			readXML file &childTXDArray
			count += 1
			progressUpdate (count as float / TXDListFiles.count * 100.0)
			mainProgress.value = (count as float / TXDListFiles.count * 100.0)
		)
		
		progressForm.close()
		
		print localChildren
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getParentTextures() Searches through the children for textures in the parsed parent and updates the parent textureArray.
	-- Children are read from the TXDList files which contains much more information about the textures than the global.txt file.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getParentTextures parent =
	(
		for i = 1 to parent.textureArray.count do
		(
			local texture = parent.textureArray[i]
			local newTexture
			
			for child in parent.childArray do
			(
				for entry in child.TextureArray do
				(
					if entry.name == texture.name then
					(
						newTexture = entry
						exit
					)
				)
			)
			
			if newTexture != undefined then
			(
				parent.textureArray[i] = newTexture
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- assignChildrenToParents() Assigns children from the struct variable childTXDArray to the correct parent TXD in the
	-- struct variable parentTXDArray.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn assignChildrenToParents =
	(
		for parent in parentTXDArray do 
		(
			for i = childTXDArray.count to 1 by -1 do 
			(
				local child = childTXDArray[i]
				
				if child != undefined then
				(
					if child.parent == parent.name then
					(
						append parent.ChildArray child
						deleteItem childTXDArray i
					)
				)
			)
			
			getParentTextures parent
		)
		
		childTXDArray = undefined
		localTXDArray = undefined
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- checkTextures() checks that all the textures assigned to the parent TXD are available in the cache to export
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn checkTextures texture TXD &result =
	(
		local found = true
		
		for entry in texture.textures do
		(
			if not (doesFileExist entry) then
			(
				found = false
			)
		)
		
		if (not found or texture.textures.count == 0 or texture.isLOD == undefined) and texture.type != "unused" then --or texture.type == "unused" 
		(
-- 			format "TXD:%\n\tTexture:% Found:% Count:% LOD:%\n" TXD.name texture.name found texture.textures.count texture.isLOD
			result = false
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- addItem() Adds an item to the parentListView based on the parsed TXD
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn addItem TXD =
	(
		local texturesFound = true
		checkTextures TXD.TextureArray TXD &texturesFound
		
		local newItem = dotNetObject "System.Windows.Forms.ListViewItem" TXD.name
		newItem.tag = dotNetMXSValue TXD
		
		-- if all the textures are in the cahce we set the export property to true and set the foreColor to green
		if texturesFound then
		(
			TXD.export = true
			newItem.forecolor = (DotNetClass "System.Drawing.Color").LimeGreen
		)
		else
		(
			-- at least one texture is missing so we set the export property to false and set the foreColor to red
			TXD.export = false
			newItem.foreColor = (DotNetClass "System.Drawing.Color").Crimson
		)
		
		newItem.tag = dotNetMXSValue TXD--dotNetMXSValue (dataPair TXD:TXD missing:texturesFound[2])
		
		parentListView.items.add newItem
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- addTextureItem() Adds a texure item to the missingTexturesListView based on the parsed texture
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn addTextureItem texture =
	(
		local newItem = dotNetObject "System.Windows.Forms.ListViewItem" texture.name
		newItem.tag = dotNetMXSValue texture
		
		missingTexturesListView.items.add newItem
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- intialiseListView() Resets the listview and adds the parent TXDs from the struct variable parentTXDArray to the list view
	---------------------------------------------------------------------------------------------------------------------------------------
	fn intialiseListView =
	(
		parentListView.items.clear()
		
		addItem parentTXDArray
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- addTextureNode() Adds a texture node to the parsed rootNode if it doesn't exist in the cache.
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn addTextureNode texture rootNode =
	(
		local textureNode = rootNode.Nodes.Add texture.name
		textureNode.tag = dotNetMXSValue texture
		
		
		
		
-- 		textureNode.foreColor = colour
	),
	
	fn sourceExists texture =
	(
		local result = true
		
		for entry in texture.textures do
		(
			if not (doesFileExist entry) then
			(
				result = false
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- addTexturesTreeNode() Adds a node to the treeview based on the parsed TXD
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn addTexturesTreeNode texture =
	(
		local textureRoot = texturesTreeView.Nodes.Add texture.name --(texture.name + " - " + (texture.type as string))
		
		if texture.type == undefined or texture.isLOD == undefined then
		(
			textureRoot.foreColor = (DotNetClass "System.Drawing.Color").Magenta
			textureRoot.Nodes.Add "Missing texture data. TXDLists need re-creating."
		)
		else
		(
			if texture.type == "unused" then
			(
				textureRoot.foreColor = (DotNetClass "System.Drawing.Color").Silver
				textureRoot.Nodes.Add "Un-used texture, ignored."
			)
			else
			(
				if (sourceExists texture) then
				(
					textureRoot.forecolor = (DotNetClass "System.Drawing.Color").LimeGreen
				)
				else
				(
					textureRoot.foreColor = (DotNetClass "System.Drawing.Color").Crimson
					textureRoot.Nodes.Add "Missing source files."
				)
			)
		)
		
		if textureRoot.Nodes.count > 0 then
		(
			textureRoot.expand()
		)
		
-- 		parentRoot.tag = dotNetMXSValue (dataPair TXD:TXD missing:texturesFound[2])
	),
	---------------------------------------------------------------------------------------------------------------------------------------
	-- makeXml() Generates the xml file used by rageBuilder to create the parent TXD
	---------------------------------------------------------------------------------------------------------------------------------------
	fn makeXml TXDArray =
	(
		local fileName = RsConfigGetScriptDir() + "gtxd.xml"
		
		local gtxdXml = XmlDocument()
		gtxdXml.init()
		
		local gtxdXmlRoot = gtxdXml.createelement("gtxds")
		gtxdXml.document.AppendChild gtxdXmlRoot
		
		for TXD in TXDArray do
		(
			local txdElement = gtxdXml.createelement(TXD.name)
			gtxdXmlRoot.AppendChild(txdElement)
			
			-- textures are added twice, not sure why but the difference is that the second time they are added, a "path" attribute is assigned
			-- with the value set to the struct variable LODDirectory
			for texture in TXD.TextureArray do
			(
				if texture.type != "unused" then
				(
					textureElement = gtxdXml.createelement(texture.name + ".dds")
					
					txdElement.AppendChild(textureElement)
				)
			)
			
			for texture in TXD.TextureArray do
			(
				if texture.type != "unused" then
				(
					textureElement = gtxdXml.createelement(texture.name + ".dds")
					attr = gtxdXml.createattribute "path"
					attr.value = LODDirectory
					textureElement.Attributes.append(attr)
					
					txdElement.AppendChild(textureElement)
				)
			)
		)
		
		gtxdXml.save fileName
		
		fileName
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createRubyFile() Generates the ruby file that builds the itd
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createRubyFile filename =
	(
		local rubyString = "gtxd_content = Pipeline::Content::MapTxd.new(\"" + filename + "\", project, map_name, false )\n"
		rubyString += "component_group.add_child(gtxd_content)\n\n"
		
		local rubyfileName = (RsConfigGetScriptDir()  + "gtxd_resourcing.rb")
		local rubyMapResourceFile = createfile rubyFileName
		
		RBGenGtxdResourcingScriptPre rubyMapResourceFile
		format rubyString to:rubyMapResourceFile
		RBGenResourcingScriptPost rubyMapResourceFile
		
		close rubyMapResourceFile
		
		rubyfileName
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- buildTXDs() Builds the itds from the parsed file which is a ruby file
	---------------------------------------------------------------------------------------------------------------------------------------
	fn buildTXDs filename =
	(
		local cmdline = "ruby " + filename
		
		if doscommand cmdline != 0 then
		(
			messagebox "Failed to build gtxd resource"
			return false
		)
		else
		(
			return true
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- updateIDE() Writes out the ide file for the rpf
	---------------------------------------------------------------------------------------------------------------------------------------
	fn updateIDE TXDArray =
	(
		local idefilename = RsConfigGetProjRootDir() + "build/dev/common/data/gtxd.ide"
		local writefile = openfile idefilename mode:"w"

		if writefile != undefined then
		(
			format "txdp\n" to:writefile
			
-- 			for TXD in TXDArray do
-- 			(
-- 				if item.type == 4 and item.parentname != "root" then
-- 				(
-- 					
-- 					format "%,%\n" item.name item.parentname to:writefile
-- 				)
-- 			)
			
			format "end\n" to:writefile
			
			close writefile
		)
		else
		(
			messagebox (idefilename + " is read only, please check it out of source control")
		)
	),
	
	fn deleteUnsuedITDs =
	(
		local itdFiles = getFiles (project.netstream + "/maps/gtxd/*.itd")
		
		for file in itdFiles do 
		(
			local name = toLower (getFilenameFile file)
			local found = false
			
			for TXD in parentTXDArray do 
			(
				if (toLower TXD.name) == name then
				(
					found = true
				)
			)
			
			if not found then
			(
				deleteFile file
			)
		)
	),
	
	
	fn isLODTexture texture TXDArray =
	(
		local result = false
		
		for entry in TXDArray do
		(
-- 			format "% %\n" entry.name entry.hasLOD
			if (toLower entry.name) == (toLower texture.TXD) and entry.hasLOD then
			(
-- 				format "\t% % %\n" texture.name entry.name true
				result = true
				exit
			)
		)
		
		result
	),
	
	fn levelFromMapFile mapFile =
	(
		local result
		
		for level in LevelMapFileDataArray do
		(
			for entry in level.mapFileArray do
			(
				if toLower entry == toLower mapFile then
				(
					result = level.name
					exit
				)
			)
		)
		
		
		result
	),
	
	fn LevelXmlFromChildren TXD =
	(
		local result
		
		local levelArray = #()
		
		for child in TXD.ChildArray do
		(
			local level = levelFromMapFile child.mapFile
			
			if level != undefined then
			(
				local index = 0
				
				for i = 1 to levelArray.count do
				(
					if toLower levelArray[i][1] == toLower level then
					(
						index = i
					)
				)
				
				if index > 0 then
				(
					levelArray[index][2] += 1
				)
				else
				(
					append levelArray #(level, 1)
				)
			)
		)
		
		if levelArray.count == 1 then
		(
			result = levelArray[1][1]
		)
		else
		(
			if levelArray.count > 1 then
			(
				local count = 0
				
				for entry in levelArray do
				(
					if entry.count > count then
					(
						count = entry[2]
						result = entry[1]
					)
				)
			)
		)
		
		result
	),
	
	fn exportTextures TXDArray =
	(
-- 		progressStart "Exporting Textures"
		createProgress "Exporting Textures"
		
		for t = 1 to TXDArray.count do
		(
			local TXD = TXDArray[t]
			local xmlFile = rootDirectory + "/" + TXD.name + "_TextureTag.xml"
			
			if (doesFileExist xmlFile) then
			(
				format "% Exists! Reading from parent TextureTag xml.\n" (getFilenameFile xmlFile)
				tShift.loadSpecificXml xmlFile
			)
			else
			(
				local level = LevelXmlFromChildren TXD
				
				if level != undefined then
				(
					xmlFile = intermediatePath + level + "/" + level + "_TextureTag.xml"
					
					if doesFileExist xmlFile then
					(
						format "% LOADED\n" xmlFile
						tShift.loadSpecificXml xmlFile
					)
					else
					(
						xmlFile = undefined
					)
				)
				else
				(
					xmlFile = undefined
				)
			)
			
			mainLabel.text = TXD.name
			
			makeDir (RsConfigGetLodTexDir())
			makeDir (RsConfigGetTexDir())
			
			for i = 1 to TXD.textureArray.count do
			(
				local texture = TXD.textureArray[i]
				secondaryLabel.text = texture.name
				
				if texture.type != "unused" then
				(
					local isBump = texture.type == "bump texture"
					local inputFile = ""
					
					for i = 1 to texture.textures.count do
					(
						inputFile += texture.textures[i]
						
						if i < texture.textures.count then
						(
							inputFile += "+"
						)
					)
					
					local outputFile
					
					if texture.isLOD then --(isLODTexture texture TXD.childArray)
					(
						outputFile = RsConfigGetLodTexDir() + (substituteString texture.name " " "") + ".dds"
					)
					else
					(
						outputFile = RsConfigGetTexDir() + (substituteString texture.name " " "") + ".dds"
					)
					
					if xmlFile != undefined then
					(
-- 						format "Texture:% Shift:%\n" texture.name (tShift.getTextureShift (toLower texture.name))
						
						rexSetTextureShift (tShift.getTextureShift (toLower texture.name))
					)
					else
					(
						rexSetTextureShift 0
					)
					
					if isBump then
					(
						rexExportBumpTexture inputFile outputFile 1024
					)
					else
					(
						rexExportTexture inputFile outputFile 1024
					)
					
					progressUpdate (i as float / TXD.textureArray.count * 100.0)
					secondaryProgress.value = (i as float / TXD.textureArray.count * 100.0)
				)
			)
			
-- 			progressUpdate (t as float / TXD.textureArray.count * 100.0)
			mainProgress.value = (t as float / TXDArray.count * 100.0)
-- 			mainLabel mainProgress secondaryLabel secondaryProgress
		)
		
-- 		progressEnd()
		progressForm.close()
		
		rexSetTextureShift 0
	),
	
	
	
	
	
	
	
	
	
	---------------------------------------------------------------------------------------------------------------------------------------
	--
	-- UI FUNCTIONS
	--
	---------------------------------------------------------------------------------------------------------------------------------------
	
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchExportClick() Dispatches parenListViewClick() Called when the user selects an item in the parentListView
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchParenListViewClick s e =
	(
		RSL_TXDOpsExport.parenListViewClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- parenListViewClick() Populates the missingTexturesListView based on the selected item in the parentListView
	---------------------------------------------------------------------------------------------------------------------------------------
	fn parenListViewClick s e =
	(
		if s.selectedItems.count == 1 then
		(
			texturesTreeView.nodes.clear()
			addTexturesTreeNode s.selectedItems.item[0].tag.value.textureArray
-- 			missingTexturesListView.items.clear()
			
-- 			addTextureItem s.selectedItems.item[0].tag.value.missing
		)
	),
	
	
-- 	fn dispatchTexturesListViewClick s e =
-- 	(
-- 		RSL_TXDOpsExport.texturesListViewClick s e
-- 	),
-- 	
-- 	
-- 	fn texturesListViewClick s e =
-- 	(
-- 		if s.selectedItems.count == 1 then
-- 		(
-- 			local texture = s.selectedItems.item[0].tag.value
-- 			
-- 			format "%:\n" texture.name
-- 			
-- 			for entry in texture.textures do 
-- 			(
-- 				format "\t%\n" entry
-- 			)
-- 		)
-- 	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchExportClick() Dispatches exportClick() Called when the user presses either the exportSelectedButton or the
	-- exportAllButton UI item.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchExportClick s e =
	(
		RSL_TXDOpsExport.exportClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- exportClick() Exports the parent TXDs
	---------------------------------------------------------------------------------------------------------------------------------------
	fn exportClick s e =
	(
		-- make sure we have the most up-to-date versions of the files and check them out.
		p4.connect (project.intermediate)		
		local globalFiles = #(project.common + "/data/gtxd.ide", project.independent + "/data/cdimages/gtxd.rpf")
		local depotFiles = p4.local2depot globalFiles
		p4.sync depotFiles
		p4.edit depotFiles
		p4.disconnect()
		
		-- so long as both files are writable, we can export
		if not (getFileAttribute globalFiles[1] #readOnly) and not (getFileAttribute globalFiles[1] #readOnly) then
		(
			local TXDArray = #()
			
			case s.name of
			(
				"exportSelectedButton":
				(
					-- if we want to export selected, we build TXDArray from the selected items making sure they can be exported
					if parentListView.selectedItems.count > 0 then
					(
						for i = 0 to parentListView.selectedItems.count - 1 do 
						(
							local TXD = parentListView.selectedItems.Item[i].tag.value
							
							if TXD.export then
							(
								append TXDArray TXD
							)
							else
							(
								messageBox ("Unable to export " + TXD.name + " because there are textures missing from the cache.") title:"Error.."
							)
						)
					)
					else
					(
						messageBox "You must select at least one Parent TXD from the list." title:"Error..."
					)
				)
				"exportAllButton":
				(
					-- if we want to export all, we build TXDArray from all the items making sure they can be exported
					for TXD in parentTXDArray do
					(
						if TXD.export then
						(
							append TXDArray TXD
						)
						else
						(
							messageBox ("Unable to export " + TXD.name + " because there are textures missing from the cache.") title:"Error.."
						)
					)
				)
			)
			
			if TXDArray.count > 0 then
			(
				-- if we have some entries in TXDArray, we can export
				
				exportTextures TXDArray
				
				RsMakeSurePathExists(RsConfigGetStreamDir() + "gtxd")
				RsMakeSurePathExists(RsConfigGetStreamDir() + "maps/gtxd")
				
				-- extract the data currently in gtxd.rpf so that we create a new rpf with the very latest data. This way we can export just one parent and not break the others
				if (mapParentTXD.ExtractGlobalTxd()) then
				(
					-- delete itd files, no longer in global.txt
					deleteUnsuedITDs()
					
					-- only the TXDs we've chosen to export will be put into the xml file so that we don't overwrite any other by mistake
					local xmlFile = makeXml TXDArray
					local rubyFile = createRubyFile xmlFile
					
					-- if the itds get built, we can continue
					if (buildTXDs rubyFile) then
					(
						updateIDE TXDArray
						
						-- build the final rpf
						local built = mapParentTXD.BuildGtxdImage()
						
						if built then
						(
							local cmdline = "ruby " + rsConfig.toolslib + "/util/data_convert_file.rb " + (project.independent + "/data/cdimages/gtxd.rpf")
							if (doscommand cmdline) != 0 then
							(
								messageBox "Failed to convert to platform.\nMake sure the game is not running, the platform version is not read only and that you have all the latest tools..." title:"Error..."
							)
							else
							(
								messageBox "Export complete!" title:"Success..."
							)
						)
					)
				)
				else
				(
					messageBox "Export failed." title:"Error..."
				)
			)
			else
			(
				messageBox "Nothing to export. There are textures missing for every TXD." title:"Error..."
			)
		)
		else
		(
			messageBox ("One or both of the global txd files is read only." title:"Error..." )
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchFormOpen() Dispatches formOpen() Called when the form opens
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchFormOpen s e =
	(
		RSL_TXDOpsExport.formOpen s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- formOpen() Checks to see if some globals/structs are undefined and fileIns if needed.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn formOpen s e =
	(
		RsMapSetupGlobals()
		mapParentTXD = RsMapParentTXD()
		tShift = RSL_textureShiftOps()
-- 		tShift.levelXml = project.independent + "/intermediate/levels/" + RsMapLevel + "/" + RsMapLevel + "_TextureTag.xml"
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchFormClosing() Dispatches formClosing() Called when the form closes
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchFormClosing s e =
	(
		RSL_TXDOpsExport.formClosing s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- formClosing() enables the main TXD Ops form.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn formClosing s e =
	(
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createForm() Creates the export form
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createForm =
	(
		exportParentForm = RS_dotNetUI.maxForm "exportParentForm" text:"Export Global Parent TXDs" size:[256,512] min:[128,128] borderStyle:RS_dotNetPreset.FB_SizableToolWindow
		exportParentForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").CenterScreen
		dotnet.addEventHandler exportParentForm "Shown" dispatchFormOpen
-- 		dotnet.addEventHandler exportParentForm "FormClosing" dispatchFormClosing
		
		parentListView = RS_dotNetUI.listView "parentListView" dockStyle:RS_dotNetPreset.DS_Fill
		parentListView.view = (dotNetClass "System.Windows.Forms.View").List
		parentListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Nonclickable
		parentListView.multiSelect = true
		parentListView.fullRowSelect = true
		parentListView.HideSelection = false
		parentListView.Font = RS_dotNetPreset.FontMedium
		parentListView.BackColor = (DotNetClass "System.Drawing.SystemColors").InactiveBorder
		dotnet.addEventHandler parentListView "click" dispatchParenListViewClick
		
-- 		parentTreeView = RS_dotNetUI.treeView "TXDTree" dockStyle:RS_dotNetPreset.DS_Fill
-- 		parentTreeView.Sorted = false
-- 		parentTreeView.FullRowSelect = true
-- 		parentTreeView.CheckBoxes = true
-- 		parentTreeView.BackColor = (DotNetClass "System.Drawing.SystemColors").InactiveBorder
		
-- 		intialiseListView()
		
		texturesTreeView = RS_dotNetUI.treeView "texturesTreeView" dockStyle:RS_dotNetPreset.DS_Fill
		texturesTreeView.Sorted = false
		texturesTreeView.FullRowSelect = true
		texturesTreeView.BackColor = (DotNetClass "System.Drawing.SystemColors").InactiveBorder
		
		mainSplitContainer = RS_dotNetUI.SplitContainer "mainSplitContainer" borderStyle:RS_dotNetPreset.BS_Fixed3D dockStyle:RS_dotNetPreset.DS_Fill 
-- 		dotnet.addEventHandler mainSplitContainer "splitterMoved" dispatchSplitterMoved
		mainSplitContainer.Orientation = (dotNetClass "System.Windows.Forms.Orientation").Horizontal
		mainSplitContainer.SplitterWidth = 4
		
		mainSplitContainer.Panel1.Controls.Add parentListView
		mainSplitContainer.Panel2.Controls.Add texturesTreeView
		
-- 		missingTexturesListView = RS_dotNetUI.listView "parentListView" dockStyle:RS_dotNetPreset.DS_Fill
-- 		missingTexturesListView.view = (dotNetClass "System.Windows.Forms.View").List
-- 		missingTexturesListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Nonclickable
-- 		missingTexturesListView.multiSelect = false
-- 		missingTexturesListView.fullRowSelect = true
-- 		missingTexturesListView.HideSelection = false
-- 		missingTexturesListView.Font = RS_dotNetPreset.FontMedium
-- 		missingTexturesListView.BackColor = (DotNetClass "System.Drawing.SystemColors").InactiveBorder
-- 		dotnet.addEventHandler missingTexturesListView "click" dispatchTexturesListViewClick
		
		exportSelectedButton = RS_dotNetUI.Button "exportSelectedButton" text:(toUpper "Export Selected") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler exportSelectedButton "click" dispatchExportClick
		
		exportAllButton = RS_dotNetUI.Button "exportAllButton" text:(toUpper "Export All") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler exportAllButton "click" dispatchExportClick
		
		mainTable = RS_dotNetUI.tableLayout "mainTable" text:"findTable" collumns:#((dataPair type:"Percent" value:50)) \
															dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
		mainTable.BackColor = RS_dotNetPreset.controlColour_Medium
		
		mainTable.RowCount = 3
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "percent" 50)
-- 		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "percent" 50)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		
		mainTable.controls.Add mainSplitContainer 0 0
-- 		mainTable.controls.Add parentListView 0 0 --parentListView
-- 		mainTable.controls.Add texturesTreeView 0 1 --missingTexturesListView
-- 		mainTable.controls.Add parentTreeView 0 0
		mainTable.controls.Add exportSelectedButton 0 1
		mainTable.controls.Add exportAllButton 0 2
		
		exportParentForm.controls.add mainTable
		
		getLevelMapFileData()
		readGlobalParents()
		getLocalTXDs()
		getXMLData()
		assignChildrenToParents()
		intialiseListView()
		
		exportParentForm.showModeless()
	)
)

-- Closes any open dialogs
if RSL_TXDOpsExport != undefined then
(
	try
	(
		RSL_TXDOpsExport.exportParentForm.close()
	)
	catch()
)

RSL_TXDOpsExport = RSL_TXDOpsExportParent()
RSL_TXDOpsExport.createForm()