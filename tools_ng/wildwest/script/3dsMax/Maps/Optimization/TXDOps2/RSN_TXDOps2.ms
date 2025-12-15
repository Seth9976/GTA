---------------------------------------------------------------------------------------------------------------------------------------
-- RSL_TXDOps v2.0
-- By Paul Truss
-- Senior Technical Artist
-- Rockstar Games London
-- 15/10/2010
--
-- TXD Tools
-- Create and edit optimised TXDs based on shared textures, TXD distance, meomry and LOD distance
-- Create and edit Parent TXDs based on shared textures between TXDs
-- Find TXDs in levels based on name

-- V2.1 
-- Paul Truss
-- Senior Technical Artist
-- Rockstar Games London
-- 04/01/2011
--
-- TXDList files updated with more info so that the textures can be exported before we export the global TXD rpf
-- Global TXD Export now a separate dialog.
---------------------------------------------------------------------------------------------------------------------------------------

fileIn "pipeline/export/maps/globals.ms"

-- dotNet class shortcuts script
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_dotNetClasses.ms")
-- dotNet UI functions script
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_dotNetUIOps.ms")
-- TXD Ops classes e.g. RSL_TextureObject
fileIn (RsConfigGetWildWestDir() + "script/max/Rockstar_London/helpers/RSL_TXDOpsStructs.ms")
-- TXD Ops functions for View/Edit mode
fileIn (RsConfigGetWildWestDir() + "script/max/Rockstar_London/helpers/RSL_TXDOpsFunctions.ms")
-- Export Dialog for global parent TXD export
-- fileIn (RsConfigGetWildWestDir() + "script/max/Rockstar_London/helpers/RSL_TXDOpsExportParent.ms")
-- CSV report dialog
fileIn (RsConfigGetWildWestDir() + "script/max/Rockstar_London/helpers/RSL_TXDOpsCSVReport.ms")

fileIn (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_BoundOps.ms")

global RSL_TXDOps -- struct instance

struct RSL_TXDOperations
(
	---------------------------------------------------------------------------------------------------------------------------------------
	-- Struct variables
	---------------------------------------------------------------------------------------------------------------------------------------
	idxTXD = getattrindex "Gta Object" "TXD", -- TXD attribute index
	idxDontExport = getAttrIndex "Gta Object" "Dont Export", -- dont export attribute index
	idxDontAdd = getAttrIndex "Gta Object" "Dont Add To IPL", -- dont add to IPL attribute index
	
	memoryLimit = 6000.0, -- default memory limit
	distanceLimit = 4000.0, -- default distance limit
	lastTotal = 0.0, -- used to calculate the memory difference  after optimisation

	TXDFuncs, -- struct instance, defined in view/edit mode only
	CSVFuncs, -- struct instance, defined in parentise mode only
	
	workPath = systemTools.getEnvVariable "RSG_ROOTDIR", -- work path, used for perforce
	rootPath =  RsConfigGetIndependentDir() + ("/intermediate/levels/"), -- intermediate root path
	parentiseGlobalFile = RsConfigGetContentDir() + "txdparents\\global.txt", -- global parents text file
	
	parentiseIcons = getFiles (rsConfigGetWildWestDir() + "/script/max/rockstar_london/images/parentiseIcon*.png"), -- parent TXD icons
	
	treeNodeType = (dotNetObject "TreeNode").getType(), -- class type used in drag & drop operations
	
	textureTagXML,
	TXDXMLFile,
	currentTool,
	SelectedNode,
	
	clickLocation,
	dragSize = (dotNetClass "SystemInformation").DragSize,
	
	bitmapArray = #(),
	textureObjectArray = #(),
	TXDArray = #(),
	TXDLinkArray = #(),
	cloudArray = #(),
	errorStringArray = #(),
	preIsolateArray = #(),
	parentTXDArray = #(),
	childTXDArray = #(),
	parentiseTXDLinkArray = #(),
	
	packType = #bestMatch,
	nearestNeighborDistance = 4,
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- UI variables
	---------------------------------------------------------------------------------------------------------------------------------------
	TXDOpsForm,mainTable,
	viewMode,parentiseMode,findMode,
	
	TXDTree,TXDTreeMenu,selectDisplayItem,
	
	textureLabel,
	
	isolateCheckBox,cloudCheckBox,
	
	memoryLimitNumeric,distanceLimitNumeric,LODThresholdNumeric,
	
	preFixTextBox,
	packOptionsButton,packOptionsForm,bestMatchMode,nearestNeighborMode,
	optimiseMapFileButton,optimiseTextureButton,optimiseTextureLODButton,optimiseMemoryButton,packUniqueButton,outputToFileButton,
	
	levelTXDLabel,
	parentiseParentTree,parentiseTXDTree,allParentsCheckBox,parentiseModeCheckButton,
	parentiseParentTreeMenu,deleteMenuItem,saveParentsButton,exportCVSButton,
	
	parentiseTXDTreeMenu,ignoreMenuItem,ignoreAllMenuItem,ignoreNoneMenuItem,
	
	findListView,findTextBox,
	
	errorForm,errorListView,
	
	
	logForm,logWindow,
	blackText = (dotNetClass "System.Drawing.Color").FromArgb 0 0 0,
	
	---------------------------------------------------------------------------------------------------------------------------------------
	--
	-- FUNCTIONS
	--
	---------------------------------------------------------------------------------------------------------------------------------------
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createLog() creates a log window that can be used to debug the packing functions and any other functions we choose
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createLog =
	(
		if logForm != undefined then
		(
			logForm.close()
		)
		
		logForm = RS_dotNetUI.maxForm "logForm" text:"Log" size:[512,256] min:[512,128] borderStyle:RS_dotNetPreset.FB_SizableToolWindow
		logForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").CenterScreen
		
		logWindow = dotNetObject "TextBox"
		logWindow.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		logWindow.Multiline = true
		logWindow.ScrollBars = (dotNetClass "System.Windows.Forms.ScrollBars").Vertical
		logWindow.AcceptsReturn = true
		logWindow.AcceptsTab = true
		
		logForm.controls.add logWindow
		
		logForm.showModeless()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- toLog() Adds the string variable to the log window if it's open
	---------------------------------------------------------------------------------------------------------------------------------------
	fn toLog string =
	(
		if logForm != undefined then
		(
			logWindow.appendText string
			
			logWindow.SelectionStart = logWindow.text.count
			logWindow.ScrollToCaret()
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- isExported() Checks the see if the parsed object is exported
	---------------------------------------------------------------------------------------------------------------------------------------
	fn isExported object =
	(
		not (getAttr object idxDontExport) and not (getAttr object idxDontAdd)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findTXD() Searches the struct variable TXDArray for the parsed TXD which is a name. Returns the index or 0 if not found
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findTXD TXD = 
	(
		local result = 0
		
		for i = 1 to TXDArray.count do
		(
			if TXDArray[i].name == TXD then
			(
				result = i
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findObject() Searches the parsed TXD objectArray for the parsed name. Returns the index or 0 if not found
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findObject TXD name =
	(
		local result = 0
		
		for i = 1 to TXD.objectArray.count do
		(
			if TXD.objectArray[i].name == name then
			(
				result = i
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createTXDs() Creates RSL_TXDs from RSL_TextureObjects in the textureObjectArray
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createTXDs =
	(
		if textureObjectArray.count > 0 then
		(
			TXDArray = #()
			
			progressStart "Collecting TXDs..."
			
			for i = 1 to textureObjectArray.count do
			(
				local textureObject = textureObjectArray[i]
				-- check to see if the TXD already exists in the TXDArray
				local TXDidx = findTXD textureObject.TXD
				
				if TXDidx > 0 then
				(
					local TXD = TXDArray[TXDidx]
					append TXD.objectArray textureObject
				)
				else
				(
					local newTXD = RSL_TXD name:textureObject.TXD objectArray:#(textureObject)
					append TXDArray newTXD
				)
				
				progressUpdate (i as float / textureObjectArray.count * 100.0)
			)
			
			progressEnd()
			
			for entry in TXDArray do
			(
				entry.initialise()
			)
		)
		else
		(
			messageBox "No texture objects in textureObjectArray. Run RSL_TXDOps.createTextureObjects() first." title:"Error..."
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findTXDLink() Searches the struct variable TXDLinkArray for a TXD link that contains both the parsed this and other TXDs.
	-- Returns the index or 0 if not found.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findTXDLink this other =
	(
		toLog ("\tfindTXDLink " + this.name + " " + other.name)
		
		local result = 0
		
		for i = 1 to TXDLinkArray.count do
		(
			local foundThis = false
			local foundOther = false
			
			for entry in TXDLinkArray[i].TXDArray do
			(
				if entry.name == this.name then
				(
					foundThis = true
				)
				
				if entry.name == other.name then
				(
					foundOther = true
				)
			)
			
			-- if both are found, we have a TXD link between the two
			if foundThis and foundOther then
			(
				result = i
				exit
			)
		)
		
		toLog (" : " + result as string + "\r\n")
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getTXDLinks() Checks the struct variable TXDArray for TXDs that share textures with the parsed thisTXD. Appends
	-- an RSL_TXDLink if it find shared textures.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getTXDLinks thisTXD =
	(
		toLog ("getTXDLinks " + thisTXD.name + "\r\n")
		
		-- gather all the textures in thisTXD
		local thisArray = thisTXD.textureArray
		
		for array in thisTXD.uniqueTextureArray do
		(
			thisArray += array
		)
		
		-- traverse the struct variable TXDArray checking for TXD links
		for otherTXD in TXDArray where thisTXD.name != otherTXD.name do
		(
			local textureArray = #()
			local memory = 0.0
			
			-- gather all the textures in otherTXD
			local otherArray = otherTXD.textureArray
			
			for array in otherTXD.uniqueTextureArray do
			(
				otherArray += array
			)
			
			-- check for shared textures between the two texture arrays and append them to textureArray if found
			for thisTexture in thisArray do
			(
				for otherTexture in otherArray do
				(
					if otherTexture.name == thisTexture.name then
					(
						append textureArray thisTexture
						
						memory += thisTexture.memory
					)
				)
			)
			
			-- if textureArray has entries, we have a link between TXDs
			if textureArray.count > 0 then
			(
				-- check that there isn't already a TXD link for these TXDs
				local index = findTXDLink thisTXD otherTXD
				
				-- if there is already one, append thisTXD TXD links variable with the found TXD link
				if index > 0 then
				(
					append thisTXD.TXDLinks TXDLinkArray[index]
				)
				else
				(
					-- If there isn't already one, create a new one and append it to the struct variable TXDLinkArray
					local newTXDLink = RSL_TXDLink name:(thisTXD.name + " <> " + otherTXD.name) TXDArray:#(thisTXD, otherTXD) textureArray:textureArray memory:memory
					
					append thisTXD.TXDLinks newTXDLink
					append TXDLinkArray newTXDLink
				)
			)
		)
		
		toLog "Finished\r\n\r\n"
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- gatherTXDLinks() Gathers all the TXD links for every TXD in the struct variable TXDArray.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn gatherTXDLinks =
	(
		if TXDArray.count > 0 then
		(
			progressStart "Gathering TXD Links..."
			
			toLog ("TXD Count:" + TXDArray.count as string + "\r\n")
			
			TXDLinkArray = #()
			
			for i = 1 to TXDArray.count do
			(
				getTXDLinks TXDArray[i]
				
				progressUpdate ((i as float) / TXDArray.count * 100.0)
			)
			
			progressEnd()
		)
		else
		(
			messageBox "No TXDs found in TXDArray. Run RSL_TXDOps.createTXDs() first." title:"Error..."
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- setTXD() Sets the TXD for the RSL_TXD and the objects in the objectArray to the parsed name
	---------------------------------------------------------------------------------------------------------------------------------------
	fn setTXD TXD name =
	(
		TXD.name = name
		
		for entry in TXD.objectArray do
		(
			entry.TXD = name
			setAttr entry.object idxTXD name
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- decimalToFloat() Converts a dotNet decimal to a max script float. dotNet decimals automatically get converted to
	-- integers in max script so we have to get the value this way to preseve it
	---------------------------------------------------------------------------------------------------------------------------------------
	fn decimalToFloat control =
	(
		local dValue = getProperty control #value asDotNetObject:true -- get as a dotNet object to avoid the max script value conversion
		local fValue = (dotNetClass "System.Decimal").ToSingle dValue -- use dotNet conversion to single as this will then get converted to a float in max script
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- isLODObject() Checks the parsed object for a LodAttributes custom attribute. If found, the object is a LOD object.
	-- Returns true or false.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn isLODObject object =
	(
		local result = false
		local dependents = refs.dependents object
		
		for entry in dependents where not (isdeleted entry) do
		(
			if (classOf entry) == LodAttributes then
			(
				result = true
				
				exit
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- setNameAndGrowTree() Generates a valid name for each TXD in the struct variable TXDArray and then sets it for the
	-- TXD and its objects before finally populating the treeview.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn setNameAndGrowTree =
	(
		TXDTree.Nodes.Clear()
		
		local TXDCount = 0
		local uniCount = 0
		local totalMemory = 0.0
		
		progressStart "Setting TXD Names..."
		
		for i = 1 to TXDArray.count do
		(
			local entry = TXDArray[i]
			
			-- check to see if the first object in objectArray is a LOD object and sets the isLOD variable accordingly
			local isLOD = "_"
			if (isLODObject entry.objectArray[1].object) then
			(
				isLOD = "_L"
			)
			
			if entry.textureArray.count == 0 then
			(
				uniCount += 1
				-- create a TXD name 
				local TXDName = (preFixTextBox.text + isLOD + "uni" + uniCount as string) --preFixTextBox.text
				
				-- if the character count of the name is higher than 18, we must make a reduced character name
				if TXDName.count > 18 then
				(
					-- first we takle out the _ character from the preFixTextBox.text UI item
					local subName = substituteString preFixTextBox.text "_" --preFixTextBox.text
					local shortName = (subName + isLOD + "uni" + uniCount as string)
					
					-- if the character count of the shortName is still over 18 characters long, we must shorten it more
					if shortName.count > 18 then
					(
						-- Get the amount of characters we are allowed to have
						local sCount = subName.count - (shortName.count - 18)
						shortName = ""
						
						-- build the shortName string with only the characters that the count allows us
						for i = 1 to sCount do 
						(
							shortName += subName[i]
						)
						
						shortName +=  isLOD + "uni" + uniCount as string
					)
					
					TXDName = shortName
				)
				
				-- set the new name on the TXD and its objects
				setTXD entry TXDName
			)
			else
			(
				TXDCount += 1
				
				-- create a TXD name 
				local TXDName = (preFixTextBox.text + isLOD + "TXD" + TXDCount as string)
				
				-- if the character count of the name is higher than 18, we must make a reduced character name
				if TXDName.count > 18 then
				(
					-- first we takle out the _ character from the preFixTextBox.text UI item
					local subName = (substituteString preFixTextBox.text "_" "")
					local shortName = subName + isLOD + "TXD" + count as string
					
					-- if the character count of the shortName is still over 18 characters long, we must shorten it more
					if shortName.count > 18 then
					(
						-- Get the amount of characters we are allowed to have
						local sCount = subName.count - (shortName.count - 18)
						shortName = ""
						
						-- build the shortName string with only the characters that the count allows us
						for i = 1 to sCount do 
						(
							shortName += subName[i]
						)
						
						shortName += isLOD + "TXD" + (TXDCount as string)
					)
					
					TXDName = shortName
				)
				
				-- set the new name on the TXD and its objects
				setTXD entry TXDName
			)
			
			totalMemory += entry.memory + entry.uniqueMemory
			
			progressUpdate (i as float / TXDArray.count * 100.0)
		)
		
		progressEnd()
		
		-- set the memory text
		textureLabel.Text = toUpper " Total Memory: " + totalMemory as string + "K" + " : " + (totalMemory - lastTotal) as string + "K"
		
		-- gather the TXD links for every TXD
		gatherTXDLinks()
		
		-- assign an entry for each TXD to the treeview
		for entry in TXDArray do
		(
			entry.toTreeView TXDTree entry
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getBitmapByFilename() Searches all the loaded bitmaps in the scene for a filename that matches the parsed filename.
	-- Returns the bitmap or undefined if not found
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getBitmapByFilename filename =
	(
		local result
		local bitmapArray = getClassInstances bitmapTexture
		
		for entry in bitmapArray do
		(
			if (toLower entry.filename) == (toLower filename) then
			(
				result = entry
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- isValidDragDropClass() Checks the the parsed treeNode tag.value has a class of either RSL_TXD or RSL_TextureObject.
	-- Returns true if one of the classes is found.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn isValidDragDropClass treeNode =
	(
		(classOf treeNode.tag.value) == RSL_TXD or (classOf treeNode.tag.value) == RSL_TextureObject
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- assignTXDsToTree() Assigns an entry for each TXD in the struct variable TXDArray to the treeview. Also gathers the
	-- TXD links before doing so.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn assignTXDsToTree =
	(
		gatherTXDLinks()
		
		TXDTree.Nodes.Clear()
		
		for entry in TXDArray do
		(
			entry.toTreeView TXDTree entry
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- preOptimisationSetup() Sets the struct variable lastTotal to the total memory for all the TXDs in the struct variable
	-- TXDArray. This is used to calculate the difference in memory after optimising the TXDs.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn preOptimisationSetup =
	(
		lastTotal = 0.0
		
		for entry in TXDArray do
		(
			lastTotal += entry.memory + entry.uniqueMemory
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findMapFileTXD() Searches throught the parsed array a TXD with the parsed TXD. TXD is a name.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findMapFileTXD array TXD =
	(
		local result = 0
		
		for i = 1 to array.count do
		(
			if array[i].name == TXD then
			(
				result = i
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- readTXDMapFile() Reads the parsed file and returns both RSL_ParentTXDs and RSL_ChildTXDs based on the contents
	-- of the file. These files are map file specific and contain information on which TXDs are parented. They also contain
	-- local parent TXD information. Local parent TXDs are parent TXDs that are local to that particular map file.
	-- Returns an array of TXD that are linked to a parent TXD or an empty array if none are found.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn readTXDMapFile file =
	(
		local result = #()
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
						skipToNextLine dataStream
						-- get the number of textures in the parent TXD
						local count = (filterString (readLine dataStream) "= ")[2] as integer
						
						local textureArray = #()
						
						if count > 0 then
						(
							-- collect the texture entries as RSL_TXDTextures
							textureArray.count = count
							for n = 1 to count do
							(
								textureArray[n] = (RSL_TXDTexture name:(filterString (readLine dataStream) "= ")[2])
							)
						)
						
						-- create a new RSL_ParentTXD from the name variable and the textureArray variable
						local newParent = RSL_ParentTXD name:name textureArray:textureArray
						-- set the type to the name of the map file because this is a local parent TXD
						newParent.type = (substituteString (getFilenameFile file) "_TXDList" "")
						
						append parentTXDArray newParent
					)
					else
					(
						-- we've found a TXD that is linked to a parent TXD
						local newChild = RSL_ChildTXD name:name parent:parent
						newChild.getMemory()
						
						append result newChild
					)
				)
			)
		)
		
		close dataStream
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findParent() Searches throught the struct variable parentTXDArray for a parent TXD with the same name as the parsed
	-- name. Returns the inde or 0 if not found.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findParent name =
	(
		local result = 0
		
		for i = 1 to parentTXDArray.count do
		(
			if parentTXDArray[i].name == name then
			(
				result = i
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- readTXDList() Reads the parsed file which is an xml file and creates RSL_ChildTXDs for each valid entry found.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn readTXDList file =
	(
		local mapFile = (substituteString (getFilenameFile file) "_TXDList" "")
		local TXDMapFileArray = #()
		local TXDmapFile = RsConfigGetContentDir() + "txdparents/" + mapFile + ".txt"
		
		-- if there is a TXD map file for this file, read that file. TXDMapFileArray will contain all the TXDs with parents in that file.
		if (doesFileExist TXDmapFile) then
		(
			TXDMapFileArray = readTXDMapFile TXDmapFile
		)
		
		local XMLFile = XmlDocument()
		XMLFile.init()
		XMLFile.load file
		
		local TXDSNode = XMLFile.document.DocumentElement
		
		for i = 0 to TXDSNode.ChildNodes.Count - 1 do
		(
			local TXDNode = TXDSNode.ChildNodes.Item[i]
-- 			local hasLOD = readValue (stringStream (TXDNode.Attributes.ItemOf "haslod").value)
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
				local typeAttr = (textureEntry.Attributes.ItemOf "type")
				
				if typeAttr != undefined then
				(
					type = typeAttr.value
				)
				
				local isLOD
				local isLODAttr = (textureEntry.Attributes.ItemOf "islod")
				
				if isLODAttr != undefined then
				(
					isLOD = readValue (stringStream isLODAttr.value)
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
				
				-- check to see if there's a map file entry that contains this TXD
				local index = findMapFileTXD TXDMapFileArray TXDNode.name
				
				-- if there is, check for the existance of the parent
				if index > 0 then
				(
					local parentIndex = findParent TXDMapFileArray[index].parent
					
					if parentIndex > 0 then
					(
						-- assing the found parent to the XTD
						newChild.parent = parentTXDArray[parentIndex]
					)
				)
				
				append childTXDArray newChild
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getChildren() Returns an array of all the child TXDs in the struct variable childTXDArray that are parented to the parsed parent. 
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getChildren parent =
	(
		local result = #()
		
		for entry in childTXDArray do
		(
			local parentName = entry.parent
			
			if (classOf entry.parent) == RSL_ParentTXD then
			(
				parentName = entry.parent.name
			)
			
			if parentName == parent then
			(
				append result entry
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- readParentiseGlobal() Reads the struct variable parentiseGlobalFile and creates parent TXD from the entries it finds.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn readParentiseGlobal =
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
								textureArray[n] = (RSL_TXDTexture name:(filterString (readLine dataStream) "= ")[2])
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
	-- readParentiseChildren() Reads all the files required for the parentise mode.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn readParentiseChildren =
	(
		local mapPath = (RsConfigGetIndependentDir() + "/levels/" + rsMapLevel)
		local mapfiles = RS_dotNetClass.directoryClass.GetFiles mapPath "*.rpf" (DotNetClass "System.IO.SearchOption").AllDirectories
		local mapNames = for entry in mapfiles collect toLower (getFilenameFile entry) -- get the map file names for the entire level
		local TXDListFiles = getFiles (rootPath + rsMapLevel +"/*_TXDList.xml") -- get the TXD lists for the entire level
		local missingFiles = #()
		
		-- if we don't have the same number of TXD list as the number of map file names, check for the ones missing
		if TXDListFiles.count != mapNames.count then
		(
			for entry in mapNames do
			(
				local index = 0
				
				for i = 1 to TXDListFiles.count do
				(
					if entry == (toLower (substituteString (getFilenameFile TXDListFiles[i]) "_TXDList" "")) then
					(
						index = i
					)
				)
				
				if index == 0 then
				(
					append missingFiles entry
				)
			)
		)
		
		-- if we have missing TXD lists, inform the user of the missing lists
		if missingFiles.count > 0 then
		(
			local errorStream = stringStream ""
			format "The TXD List file for one or more map files is missing. Load each file, enable View/Edit mode and press Output TXDs to File.\n\n" to:errorStream
			
			for entry in missingFiles do
			(
				format "%\n" entry to:errorStream
			)
			
			messageBox (errorStream as string) title:"Error..."
		)
		
		-- read all the TXD lists
		for entry in TXDListFiles do
		(
			readTXDList entry
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findParentiseTXDLink() Checks the struct variable parentiseTXDLinkArray for a TXD link between the parsed this and
	-- other TXDs. Returns the index or 0 if not found.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findParentiseTXDLink this other =
	(
		local result = 0
		
		for i = 1 to parentiseTXDLinkArray.count do
		(
			local foundThis = false
			local foundOther = false
			
			for entry in parentiseTXDLinkArray[i].TXDArray do
			(
				if entry.name == this.name then
				(
					foundThis = true
				)
				
				if entry.name == other.name then
				(
					foundOther = true
				)
			)
			
			if foundThis and foundOther then
			(
				result = i
				exit
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getTextureNamesFromParent() Searches the struct variable parentTXDArray for a parent that matches the parsed parent
	-- and returns an array of all the textures in the parent if found.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getTextureNamesFromParent parent =
	(
		local result = #()
		
		if parent != "None" then
		(
			for entry in parentTXDArray do
			(
				if entry.name == parent.name then
				(
					result = for texture in entry.textureArray collect texture.name
					exit
				)
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getParentiseTXDLinks() Searches the struct variable childTXDArray looking for TXD links to the parsed thisTXD. If
	-- it find a link it appends it to the struct variable parentiseTXDLinkArray.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getParentiseTXDLinks thisTXD =
	(
		local parentTextureNames = getTextureNamesFromParent thisTXD.parent
		local thisArray = thisTXD.textureArray
		
		for otherTXD in childTXDArray where thisTXD.name != otherTXD.name do
		(
			local textureArray = #()
			local memory = 0.0
			
			local otherArray = otherTXD.textureArray
			
			-- compare the two arrays for textures with the same name and append them to the textureArray if found
			for thisTexture in thisArray where (findItem parentTextureNames thisTexture.name) == 0 do
			(
				for otherTexture in otherArray do
				(
					if otherTexture.name == thisTexture.name then
					(
						append textureArray thisTexture
						
						memory += thisTexture.memory
					)
				)
			)
			
			-- if the textureArray has entries, we have a link
			if textureArray.count > 0 then
			(
				-- check to see if there's already a TXD link between the two
				local index = findParentiseTXDLink thisTXD otherTXD
				
				-- if there is, append the link to thisTXD.TXDLinks array
				if index > 0 then
				(
					append thisTXD.TXDLinks parentiseTXDLinkArray[index]
				)
				else
				(
					-- If there's not, create a new TXD link and append it to the struct variable parentiseTXDLinkArray
					local newTXDLink = RSL_TXDLink name:(thisTXD.name + " <> " + otherTXD.name) TXDArray:#(thisTXD, otherTXD) textureArray:textureArray memory:memory
					
					append thisTXD.TXDLinks newTXDLink
					append parentiseTXDLinkArray newTXDLink
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- gatherParentiseTXDLinks() Gathers all the TXD links between the child TXDs.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn gatherParentiseTXDLinks =
	(
		if childTXDArray.count > 0 then
		(
			progressStart "Gathering TXD Links..."
			
			parentiseTXDLinkArray = #()
			
			for i = 1 to childTXDArray.count do
			(
				getParentiseTXDLinks childTXDArray[i]
				
				progressUpdate ((i as float) / childTXDArray.count * 100.0)
			)
			
			progressEnd()
		)
		else
		(
			messageBox "No TXDs found in childTXDArray." title:"Error..."
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getParentTextures() Collects all the texture data from the child TXDs assigned to the parent.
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
				
-- 				print parent.textureArray[i].type
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- populateParentiseTrees() Collects all the data for the parentise mode and populates the treeviews
	---------------------------------------------------------------------------------------------------------------------------------------
	fn populateParentiseTrees =
	(
		parentTXDArray = #()
		childTXDArray = #()
		
		readParentiseGlobal()
		readParentiseChildren()
		
		for entry in parentTXDArray do
		(
			entry.childArray = getChildren entry.name
			entry.getMemory()
			getParentTextures entry
			entry.toTreeView parentiseParentTree entry
		)
		
		gatherParentiseTXDLinks()
		
		for entry in childTXDArray do
		(
			entry.toTreeView parentiseTXDTree entry
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findTexture() Searches the parsed entry textureArray for the parsed texture by name. Returns the index or 0 if not found
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findTexture entry texture =
	(
		local result = 0
		
		for i = 1 to entry.textureArray.count do
		(
			if entry.textureArray[i].name == texture.name then
			(
				result = i
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findChild() Searches the parsed entry childArray for the parsed name. Returns the index or 0 if not found
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findChild entry name =
	(
		local result = 0
		
		for i = 1 to entry.childArray.count do
		(
			if entry.childArray[i].name == name then
			(
				result = i
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findChild() Searches the struct variable childTXDArray for the parsed name. Returns the index or 0 if not found
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findChildInArray name =
	(
		local result = 0
		
		for i = 1 to childTXDArray.count do
		(
			if childTXDArray[i].name == name then
			(
				result = i
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findChild() Checks that the parsed treeNode tag.value has a class of either RSL_ChildTXD or RSL_TXDTexture.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn isValidParentiseDragDropClass treeNode =
	(
		(classOf treeNode.tag.value) == RSL_ChildTXD or (classOf treeNode.tag.value) == RSL_TXDTexture
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- updateParentTree() Re-assigns entries in the struct variable parentTXDArray to the parentiseParentTree UI item.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn updateParentTree =
	(
		parentiseParentTree.Nodes.Clear()
		
		for entry in parentTXDArray do
		(
			entry.childArray = getChildren entry.name
			entry.toTreeView parentiseParentTree entry
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- updateParentTXDTree() Re-assigns entries in the struct variable parentTXDArray to the parentiseTXDTree UI item.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn updateParentTXDTree =
	(
		parentiseTXDTree.Nodes.Clear()
		parentiseTXDLinkArray = #()
		
		for entry in childTXDArray do
		(
			entry.TXDLinks = #()
			getParentiseTXDLinks entry
			entry.toTreeView parentiseTXDTree entry
		)
		
		updateParentTree()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getParentChildSharedTextures() Returns an array of shared textres between the parsed parent and child TXDs.
	-- NOT CURRENTLY USED
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getParentChildSharedTextures parent child =
	(
		local result = #()
		
		for thisTexture in parent.textureArray do
		(
			for otherTexture in child.textureArray do
			(
				if thisTexture.name == otherTexture.name then
				(
					append result thisTexture
				)
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- uniqueParentName() Returns a unique parent TXD name based on the parsed type
	---------------------------------------------------------------------------------------------------------------------------------------
	fn uniqueParentName type =
	(
		-- if type is not "Global", it will be the name of the map file
		local result = type
		
		-- if type is "Global", we have a global parent TXD
		if type == "Global" then
		(
			result = rsMapLevel + "_parent"
		)
		
		local unique = false
		local count = 1
		
		while not unique do
		(
			unique = true
			
			local stringCount
			
			if count < 10 then
			(
				stringCount = "0" + (count as string)
			)
			else
			(
				stringCount = count as string
			)
			
			-- search the struct variable parentTXDArray for a name that matches (result + stringCount)
			for entry in parentTXDArray do
			(
				if (toLower entry.name) == (toLower (result + stringCount)) then
				(
					unique = false
				)
			)
			
			-- if the name is not unique, we need to run the while loop again
			if not unique then
			(
				count += 1
			)
			else
			(
				-- the name is unique, we can stop right here
				result += stringCount
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- sharedTXDs() Checks to see if the parsed this and other TXD links share TXDs
	---------------------------------------------------------------------------------------------------------------------------------------
	fn sharedTXDs this other =
	(
		local result = false
		
		for thisTXD in this.TXDArray do
		(
			for otherTXD in other.TXDArray do
			(
				if thisTXD.name == otherTXD.name then
				(
					result = true
				)
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- sortParentTXDLinks() Sorts the TXD links in the struct variable parentiseTXDLinkArray into new RSL_TXDLinks
	-- based on shared TXDs. This is done before we create new parent TXDs as parent TXDs are created from the TXD links
	-- so we make sure we have as few TXD links as possible to ensure we have as few new parent TXDs as possible.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn sortParentTXDLinks =
	(
		local finished = false
		local result = #()
		
		progressStart "Sorting TXD Links"
		
		while not finished do
		(
			-- set finished to true so that if we don't find any TXD links that can be combined, we exit the while loop
			finished = true
			
			for i = 1 to parentiseTXDLinkArray.count do
			(
				local thisTXDLink = parentiseTXDLinkArray[i]
				local linkArray = #()
				local indexArray = #()
				
				-- make sure thisTXDLink is not undefined and not ignored
				if thisTXDLink != undefined and not thisTXDLink.ignored then
				(
					for s = 1 to parentiseTXDLinkArray.count do
					(
						local otherTXDLink = parentiseTXDLinkArray[s]
						
						-- make sure otherTXDLink is not undefined and not ignored
						if otherTXDLink != undefined and not otherTXDLink.ignored then
						(
							-- if the indices are different i.e. we're not comparing the same TXD link and they share TXDs, 
							-- we have two TXD links that can be combined.
							if i != s and (sharedTXDs thisTXDLink otherTXDLink) then
							(
								append linkArray otherTXDLink
								append indexArray s
							)
						)
					)
				)
				
				-- if linkArray has entries, we have TXD links that can be combined
				if linkArray.count > 0 then
				(
					-- set finished to false so that we continue the while loop
					finished = false
					
					-- combine the TXD arrays
					local tempTXDArray = thisTXDLink.TXDArray
					for entry in linkArray do
					(
						tempTXDArray += entry.TXDArray
					)
					
					-- create a new TXD link
					local newTXDLink = RSL_TXDLink name:"Multiple" TXDArray:tempTXDArray
					newTXDLink.initialise()
					
					-- set the parentiseTXDLinkArray entries we're combining to undefined so that they no longer get considered
					parentiseTXDLinkArray[i] = undefined
					for index in indexArray do
					(
						parentiseTXDLinkArray[index] = undefined
					)
					
					-- append the new TXD link to the struct variable parentiseTXDLinkArray
					append parentiseTXDLinkArray newTXDLink
				)
				
				progressUpdate (i as float / parentiseTXDLinkArray.count * 100.0)
			)
		)
		
		progressEnd()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getLinkType() Returns a Link type based on the TXD in the TXDArray for the parsed TXDLink. The link type defines the
	-- type of parent TXD that gets created, either local or global. The result will either be the name of the map file for local parents
	-- or "Global" if it's a global parent TXD
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getLinkType TXDLink =
	(
		-- set result to be the mapfile variable of the first TXD in TXDLink.TXDArray
		local result = TXDLink.TXDArray[1].mapfile
		
		-- go through all the TXD in TXDLink.TXDArray checking to see if the mapFile is the same as result.
		-- If it isn't, we have a Global parent TXD
		for TXD in TXDLink.TXDArray do
		(
			if TXD.mapfile != result then
			(
				result = "Global"
				exit
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- makeUniqueTextureArray() Takes the parsed array and returns a unique texture array by checking the texture names.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn makeUniqueTextureArray array =
	(
		local result = #()
		
		for entry in array do
		(
			local found = false
			
			for texture in result do
			(
				if texture.name == entry.name then
				(
					found = true
				)
			)
			
			-- if found is false, we have a unique texture
			if not found then
			(
				append result entry
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getParentBySameTextures() Seaches the struct variable parentTXDArray for parent TXDs that share textures with the
	-- parsed textureArray. Only parent TXDs of the same parsed type are checked. Returns the index of the parent TXD or 0 if
	-- no matches are found.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getParentBySameTextures textureArray type =
	(
		local result = 0
		
		local bestMatch = 0
		local totalCount = 0
		
		for i = 1 to parentTXDArray.count where parentTXDArray[i].type == type do
		(
			local count = 0
			
			-- get the amount of shared textures
			for texture in parentTXDArray[i].textureArray do
			(
				if (findItem textureArray texture) > 0 then
				(
					count += 1
				)
			)
			
			-- if the count is better than the totalCount, set bestMatch to the index and totalCount to count
			if count > totalCount then
			(
				bestMatch = i
				totalCount = count
			)
		)
		
		result = bestMatch
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- makeUniqueChildArray() Takes the parsed array and returns a unique child TXD array by checking the child names.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn makeUniqueChildArray array =
	(
		local result = #()
		
		for child in array do
		(
			local found = false
			
			for entry in result do
			(
				if entry.name == child.name then
				(
					found = true
				)
			)
			
			-- if found is false, we have a unique child and can append it to result
			if not found then
			(
				append result child
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createParentsFromTXDLinks() Create new parent TXDs based on the TXD links between TXDs
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createParentsFromTXDLinks =
	(
		-- go through the struct variable parentiseTXDLinkArray only creating from entries that are not undefined and not ignored
		for entry in parentiseTXDLinkArray where entry != undefined and not entry.ignored do
		(
			-- get the type the parent TXD will be
			local type = getLinkType entry
			-- check to see if there's already a parent TXD that can be used rather than creating a new one.
			local index = getParentBySameTextures entry.textureArray type
			
			-- if we find one, assign the entry to the found parent TXD
			if index > 0 then
			(
				local childArray = parentTXDArray[index].childArray + entry.TXDArray
				local textureArray = parentTXDArray[index].textureArray + entry.textureArray
				
				-- make sure the arrays are unique
				parentTXDArray[index].childArray = makeUniqueChildArray childArray
				parentTXDArray[index].textureArray = makeUniqueTextureArray textureArray
				parentTXDArray[index].getMemory()
			)
			else
			(
				-- the entry cannot be matched with any existing parent TXDs so we much make a new one
				local newParent = RSL_ParentTXD name:(uniqueParentName type) type:type childArray:entry.TXDArray textureArray:entry.textureArray
				newParent.getMemory()
				
				append parentTXDArray newParent
				
				index = parentTXDArray.count
			)
			
			-- set the parent for the TXDs. index will either be the found parent or the count of the struct variable parentTXDArray if we made a new one
			for TXD in entry.TXDArray do
			(
				TXD.parent = parentTXDArray[index]
			)
			
			-- delete the TXD links in each TXD
			for entry in childTXDArray do
			(
				while entry.TXDLinks.count > 0 do
				(
					deleteItem entry.TXDLinks entry.TXDLinks.count
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- compareClass() Used to sort a localParents array so that local parent TXDs get written before TXD entries
	---------------------------------------------------------------------------------------------------------------------------------------
	fn compareClass v1 v2 =
	(
		case of
		(
			((classOf v1) == RSL_ChildTXD and (classOf v2) != RSL_ChildTXD):-1
			((classOf v2) == RSL_ChildTXD and (classOf v1) != RSL_ChildTXD):1
			default:0
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- writeGlobalFile() Writes the entries in the parsed globalArray to the struct variable parentiseGlobalFile
	---------------------------------------------------------------------------------------------------------------------------------------
	fn writeGlobalFile globalArray =
	(
		local okToContinue = true
		
		if (doesFileExist parentiseGlobalFile) then
		(
			if (gRsPerforce.connected()) then
			(
				gRsPerforce.connect (RsConfigGetIndependentDir())
				gRsPerforce.edit (gRsPerforce.local2depot parentiseGlobalFile)
				gRsPerforce.disconnect()
			)
			
			okToContinue = not (getFileAttribute parentiseGlobalFile #readOnly)
		)
		
		if okToContinue then
		(
			local dataStream = openFile parentiseGlobalFile mode:"w"
			
			format "txd\nname = root\nparent = none\ntype = 1\ntextures = 0\n" to:dataStream
			
			for entry in globalArray do
			(
				print entry.name
				format "%" (entry.toString()) to:dataStream
			)
			
			close dataStream
		)
		else
		(
			messageBox ("Unable to write to global.txt file.\nMake sure the file is not read only.") title:"Error..."
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findMapFile() Searches through the parsed array setting the currentMap to either the type if the entry is a RSL_ParentTXD
	-- or mapFile if the entry is a RSL_ChildTXD. Returns the index or 0 if not found
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findMapFile array mapFile =
	(
		local result = 0
		
		for i = 1 to array.count do
		(
			local currentMap
			
			case (classOf array[i][1]) of
			(
				RSL_ParentTXD:
				(
					currentMap = array[i][1].type
				)
				RSL_ChildTXD:
				(
					currentMap = array[i][1].mapFile
				)
			)
			
			if currentMap == mapFile then
			(
				result = i
				exit
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- writeLocalFiles() Writes entries from the parsed localArray to the correct map file.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn writeLocalFiles localArray =
	(
		local sortedLocal = #()
		
		-- sort the entries into map files so that we write the correct data to the right file
		for entry in localArray do
		(
			local currentMap
			
			case (classOf entry) of
			(
				RSL_ParentTXD:
				(
					currentMap = entry.type
				)
				RSL_ChildTXD:
				(
					currentMap = entry.mapFile
				)
			)
			
			local index = findMapFile sortedLocal currentMap
			
			if index > 0 then
			(
				append sortedLocal[index] entry
			)
			else
			(
				append sortedLocal #(entry)
			)
		)
		
		-- for each map file
		for array in sortedLocal do
		(
			local mapName
			-- get the map name
			case (classOf array[1]) of
			(
				RSL_ParentTXD:
				(
					mapName = array[1].type
				)
				RSL_ChildTXD:
				(
					mapName = array[1].mapFile
				)
			)
			
			local mapFile = RsConfigGetContentDir() + "txdparents/" + mapName + ".txt"
			
			local okToContinue = true
			
			if (gRsPerforce.connected()) then
			(
				
				gRsPerforce.connect (RsConfigGetIndependentDir())	
				
				if (doesFileExist mapFile) then
				(
					-- if the file already exists, check out the file from perforce
					local depotFiles = gRsPerforce.local2depot (RsConfigGetContentDir() + "txdparents/" + mapName + ".txt")
					gRsPerforce.edit depotFiles
				)
				else
				(
					-- if the file does not exist, we need to create it and add it to perforce
					createFile mapFile
					
					local depotFiles = gRsPerforce.local2depot (RsConfigGetContentDir() + "txdparents/" + mapName + ".txt")
					gRsPerforce.add depotFiles
				)
				
				gRsPerforce.disconnect()
				

			)
			else
			(
				messageBox "You are not currently connected to perforce.\nNo files will be synched or added." title:"Warning..."
			)
			
			-- if we're unable to get the file for some reason, the file will be read only and we do not want to continue
			okToContinue = not (getFileAttribute mapFile #readOnly)
			
			-- if we have the file and we can write to it, continue
			if okToContinue then
			(
				local dataStream = openFile mapFile mode:"w"
				
				format "txd\nname = root\nparent = none\ntype = 1\ntextures = 0\n" to:dataStream
				
				-- for each entry in the map file
				for entry in array do
				(
					-- write the entry to the file
					format "%" (entry.toString()) to:dataStream
				)
				
				close dataStream
			)
			else
			(
				messageBox ("Unable to write to local file.\n" + mapFile + "\nMake sure the file is not read only.") title:"Error..."
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getLevelNames() Returns all the level names for the game
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getLevelNames =
	(
		local levelDirectories = getDirectories (RsConfigGetArtDir() + "/models/_*")
		
		local result = for entry in levelDirectories collect (substituteString (pathConfig.stripPathToLeaf entry) "\\" "")
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findTXDInXml() Search through the parsed xmlFile for the parsed txd which is a name. Returns true or false if not found
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findTXDInXml xmlFile txd =
	(
		local result = false
		
-- 		xml = XmlDocument()
-- 		xml.init()
-- 		xml.load xmlFile
-- 		
-- 		local objectsElement = RSL_Xml.getXMLNodeByName xml.document.DocumentElement "objects"
-- 		
-- 		for i = 0 to objectsElement.ChildNodes.Count - 1 do
-- 		(
-- 			-- if we've found a hit, exit the loop.
-- 			if result then
-- 			(
-- 				exit
-- 			)
-- 			else
-- 			(
-- 				local object = objectsElement.ChildNodes.Item[i]
-- 				local attributesElement = RSL_Xml.getXMLNodeByName object "attributes"
-- 				local attributesClass = (attributesElement.Attributes.ItemOf "class").value
-- 				
-- 				-- Only check "Gta Object" entries in the xml file
-- 				if attributesClass == "Gta Object" then
-- 				(
-- 					-- loop through the attributes looking for the attribute named "TXD"
-- 					for a = 0 to attributesElement.ChildNodes.Count - 1 do
-- 					(
-- 						local attribute = attributesElement.ChildNodes.Item[a]
-- 						
-- 						local type = (attribute.Attributes.ItemOf "name").value
-- 						
-- 						if type == "TXD" then
-- 						(
-- 							local value = (attribute.Attributes.ItemOf "value").value
-- 							
-- 							if (toLower value) == (toLower txd) then
-- 							(
-- 								result = true
-- 							)
-- 						)
-- 					)
-- 				)
-- 			)
-- 		)
		
		local dataStream = openFile xmlFile
		
		result = (skipToString dataStream ("name=\"TXD\" type=\"string\" value=\"" + txd)) != undefined
		
		close dataStream
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- recurseGetRootParent() tranverse the parsed treeNode.parent to get the top most parent node
	---------------------------------------------------------------------------------------------------------------------------------------
	fn recurseGetRootParent treeNode &parent =
	(
		if treeNode.parent == undefined then
		(
			parent = treeNode
		)
		else
		(
			recurseGetRootParent treeNode.parent &parent
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- compareParentName() Qsort function used to sort the global parent array before saving.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn compareName v1 v2 =
	(
		case of
		(
			(v1.name > v2.name):1
			(v1.name < v2.name):-1
			default:0
		)
	),
	
	
	
	
	
	
	
	---------------------------------------------------------------------------------------------------------------------------------------
	--
	-- UI FUNCTIONS
	--
	---------------------------------------------------------------------------------------------------------------------------------------
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchFindClick() Dispatches findClick() Called when you press the findButton UI item
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchFindClick s e =
	(
		RSL_TXDOps.findClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findClick() Extracts and searches the chosen level xml file for the findTextBox.text
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findClick s e =
	(
		if findTextBox.text != "" then
		(
			if findListView.SelectedItems.count == 1 then
			(
				local levelName = findListView.SelectedItems.Item[0].text
				local mapPath = (RsConfigGetIndependentDir() + "/levels/" + levelName)
				local mapfiles = RS_dotNetClass.directoryClass.GetFiles mapPath "*.rpf" (DotNetClass "System.IO.SearchOption").AllDirectories
				
				-- extract the xml
				local xmlList = RSL_bndOps.extract levelName mapfiles "xml"
				
				local foundName
				
				for i = 1 to xmlList.count while foundName == undefined do
				(
					local entry = xmlList[i]
					
					if (findTXDInXml entry findTextBox.text) then
					(
						foundName = getFilenameFile entry
					)
					
					progressUpdate (i as float / xmlList.count * 100.0)
				)
				
				-- if we have found the TXD name, check to see if a max file exists and then ask the user if they want to load the file
				if foundName != undefined then
				(
					local maxFile = RS_dotNetClass.directoryClass.GetFiles (RsConfigGetArtDir() + "/maps/" + levelName) (foundName + ".max") (DotNetClass "System.IO.SearchOption").AllDirectories
					
					if maxFile.count == 1 then
					(
						local okToContinue = queryBox ("Found TXD: " + findTextBox.text + " in " + foundName + "\n Do you want to load the max file?") title:"TXD found..."
						
						if okToContinue then
						(
							loadMaxFile maxFile[1]
						)
					)
					else
					(
						messageBox ("Found TXD: " + findTextBox.text + " in " + foundName + "but there does not appear to be a maxfile.") title:"TXD found but..."
					)
				)
				else
				(
					messageBox ("TXD not found in " + levelName) title:"Search Failed..."
				)
			)
			else
			(
				messageBox "No level selected." title:"Error..."
			)
		)
		else
		(
			messageBox "The text box is empty." title:"Error..."
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createFind() Called when the user clicks the find mode check button. Returns a table layout UI item that get assigned
	-- to the main dialog
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createFind =
	(
		findListView = RS_dotNetUI.listView "findListView" dockStyle:RS_dotNetPreset.DS_Fill
		findListView.view = (dotNetClass "System.Windows.Forms.View").Details
		findListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Nonclickable
		findListView.fullRowSelect = true
		findListView.HideSelection = false
		
		findTextBox = RS_dotNetUI.textBox "findTextBox" text:"" dockStyle:RS_dotNetPreset.DS_Fill
		findTextBox.padding = (RS_dotNetObject.paddingObject 1)
		
		findButton = RS_dotNetUI.Button "findButton" text:(toUpper "Find XTD") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		findButton.forecolor = blackText
		dotnet.addEventHandler findButton "click" dispatchFindClick
		
		findTable = RS_dotNetUI.tableLayout "findTable" text:"findTable" collumns:#((dataPair type:"Percent" value:50)) \
															dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
		findTable.BackColor = RS_dotNetPreset.controlColour_Medium
		
		findTable.RowCount = 3
		findTable.RowStyles.add (RS_dotNetObject.RowStyleObject "percent" 50)
		findTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		findTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		
		findTable.Controls.Add findListView 0 0
		findTable.Controls.Add findTextBox 0 1
		findTable.Controls.Add findButton 0 2
		
		findListView.columns.add "Levels" (findListView.width - 22)
		
		-- get the level names and add then to the listView
		local LevelNames = getLevelNames()
		for entry in LevelNames do
		(
			findListView.Items.Add (dotNetObject "ListViewItem" entry)
		)
		
		findTable
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchDeleteMenuClick() Dispatches deleteMenuClick() Called when the user right clicks a parent TXD and selects 
	-- delete/remove
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchDeleteMenuClick s e =
	(
		RSL_TXDOps.deleteMenuClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- deleteMenuClick() Deletes the chosen data from the right clicked parent TXD. The data can be the parent TXD it's self,
	-- children or textures. You can delete a single child/textures or all of them depending on weather you right click the root
	-- node for the type or a single entry
	---------------------------------------------------------------------------------------------------------------------------------------
	fn deleteMenuClick s e =
	(
		if SelectedNode != undefined then
		(
			local data = SelectedNode.Tag.Value
			
			case (classOf data) of
			(
				default:
				(
-- 					print (classOf data)
				)
				RSL_ParentTXD:
				(
					-- delete the parent it's self
					local index = findParent data.name
					
					for entry in childTXDArray do
					(
						local parentName = entry.parent
						
						if (classOf parentName) == RSL_ParentTXD then
						(
							parentName = entry.parent.name
						)
						
						if parentName == data.name then
						(
							entry.parent = "None"
						)
					)
					
					deleteItem parentTXDArray index
					
					updateParentTXDTree()
				)
				RSL_ChildTXD:
				(
					-- delete the chosen child TXD
					local okToContinue = queryBox ("Ok to remove Child > Parent TXD Link: " + data.name + "?") title:"Warning..."
					
					if okToContinue then
					(
						local childParent = SelectedNode.parent
						local parentTXD = SelectedNode.parent.parent.tag.value
						local index = findChild parentTXD data.name
						
						deleteItem parentTXD.childArray index
						
						SelectedNode.remove()
						
						SelectedNode = undefined
						
						local filtered = filterString childParent.text ": "
						
						childParent.text = "Children: " + ((filtered[2] as integer) - 1) as string
					)
				)
				RSL_TXDTexture:
				(
					-- delete the chosen texture
					local okToContinue = queryBox ("Ok to remove Texture: " + data.name + "?") title:"Warning..."
					
					if okToContinue then
					(
						local textureParent = SelectedNode.parent
						local parentTXD = SelectedNode.parent.parent.tag.value
						local index = findTexture parentTXD data
						
						deleteItem parentTXD.textureArray index
						
						SelectedNode.remove()
						
						SelectedNode = undefined
						
						local filtered = filterString textureParent.text ": "
						
						textureParent.text = "Textures: " + ((filtered[2] as integer) - 1) as string
					)
				)
				Array:
				(
					-- if it's an array, we want to delete all the entries in the array
					case (classOf data[1]) of
					(
						default:
						(
-- 							print (classOf data[1])
						)
						RSL_ChildTXD:
						(
							-- delete all the children
							local parentTXD = SelectedNode.parent.tag.value
							
							local okToContinue = queryBox ("Ok to remove ALL Child > Parent TXD Links for " + parentTXD.name) title:"Warning..."
							
							if okToContinue then
							(
								while parentTXD.childArray.count > 0 do
								(
									deleteItem parentTXD.childArray parentTXD.childArray.count
								)
								
								SelectedNode.Nodes.Clear()
								SelectedNode.text = "Children: 0"
							)
						)
						RSL_TXDTexture:
						(
							-- delete all the textures
							local parentTXD = SelectedNode.parent.tag.value
							
							local okToContinue = queryBox ("Ok to remove ALL texture entries for " + parentTXD.name) title:"Warning..."
							
							if okToContinue then
							(
								while parentTXD.textureArray.count > 0 do
								(
									deleteItem parentTXD.textureArray parentTXD.textureArray.count
								)
								
								SelectedNode.Nodes.Clear()
								SelectedNode.text = "Textures: 0"
							)
						)
					)
				)
			)
		)
	),
	/* --DEPRECATED
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchParentiseParentTreeClick() Dispatches parentiseParentTreeClick() Called when the user clicks on an entry in the
	-- parent TXD treeview.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchParentiseParentTreeClick s e =
	(
		RSL_TXDOps.parentiseParentTreeClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- parentiseParentTreeClick() Makes sure the clicked item is set to be the selectedNode property of the treeview and also
	-- the struct variable SelectedNode. This is to ensure that right clicks also set the selection as well.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn parentiseParentTreeClick s e =
	(
		local hitNode = s.getNodeAt (RS_dotNetObject.pointObject [e.x, e.y])
		
		if hitNode != undefined then
		(
			s.SelectedNode = hitNode
			SelectedNode = hitNode
			
-- 			local data = s.SelectedNode.tag.value
-- 			
-- 			if data.ChildArray.count > 0 then
-- 			(
-- 				format "%" (data.toCVS())
-- 			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchParentiseParentTreeMenuOpening() Dispatches parentiseParentTreeMenuOpening() Called when the user right clicks
	-- in the treeview.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchParentiseParentTreeMenuOpening s e =
	(
		RSL_TXDOps.parentiseParentTreeMenuOpening s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- parentiseParentTreeMenuOpening() Sets up the right click menu items for the parent TXD treeview.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn parentiseParentTreeMenuOpening s e =
	(
		if SelectedNode != undefined then
		(
			local data = SelectedNode.Tag.Value
			
			case (classOf data) of
			(
				default:
				(
					-- if the data does not match any defined classes, we cancel the right click menu so that it does not appear.
					e.Cancel = true
				)
				RSL_ParentTXD:
				(
					deleteMenuItem.text = ToLower "Delete Parent TXD"
				)
				RSL_ChildTXD:
				(
					deleteMenuItem.text = ToLower "Remove Child > Parent TXD Link"
				)
				RSL_TXDTexture:
				(
					deleteMenuItem.text = ToLower "Remove Texture"
				)
				Array:
				(
					case (classOf data[1]) of
					(
						default:
						(
							-- if the data does not match any defined classes, we cancel the right click menu so that it does not appear.
							e.Cancel = true
						)
						RSL_ChildTXD:
						(
							deleteMenuItem.text = ToLower "Remove ALL Child > Parent TXD Links"
						)
						RSL_TXDTexture:
						(
							deleteMenuItem.text = ToLower "Remove All Textures"
						)
					)
				)
			)
		)
		else
		(
			-- if the struct variable SelectedNode has not been set, we cancel the right click menu so that it does not appear.
			e.Cancel = true
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchParentiseParentPreLabelEdit() Dispatches parentiseParentPreLabelEdit() Caloled when the user attempts to edit
	-- a treeNode label
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchParentiseParentPreLabelEdit s e =
	(
		RSL_TXDOps.parentiseParentPreLabelEdit s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- parentiseParentPreLabelEdit() Makes sure that the selected node contains the correct class. If not, we cancel the edit
	-- mode so that the user cannot modify the label.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn parentiseParentPreLabelEdit s e =
	(
		if s.SelectedNode != undefined then
		(
			if (classOf s.SelectedNode.Tag.Value) != RSL_ParentTXD then
			(
				e.CancelEdit = true
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchParentiseParentPostLabelEdit() Dispatches parentiseParentPostLabelEdit() Called after the user edits a treeNode
	-- label.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchParentiseParentPostLabelEdit s e =
	(
		RSL_TXDOps.parentiseParentPostLabelEdit s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- parentiseParentPostLabelEdit() Checks to make sure that the new label is unique and cancels the edit if it's not.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn parentiseParentPostLabelEdit s e =
	(
		if e.label != undefined then
		(
			local index = findParent e.label
			
			-- if the index is > 0, we've found a parent with that name
			if index > 0 then
			(
				-- Inform the user and cancel the edit
				messageBox (e.label + " is already used. Try another name.") title:"Error..."
				e.CancelEdit = true
			)
			else
			(
				-- the name is unique so we rename the parent TXD and reset the child TXD treeview
				e.Node.tag.value.name = e.label
				
				parentiseTXDTree.nodes.clear()
				
				for entry in childTXDArray do
				(
					entry.toTreeView parentiseTXDTree entry
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchParentiseParentTreeDragOver() Dispatches parentiseParentTreeDragOver() Called when the user drags a treeNode
	-- over the parent TXD treeview.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchParentiseParentTreeDragOver s e =
	(
		RSL_TXDOps.parentiseParentTreeDragOver s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- parentiseParentTreeDragOver() Checks to see if the treeNode being dragged over the parent TXD treeview contains the
	-- right data to be dragged onto the node underneath and sets the dragDropEffect accordingly.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn parentiseParentTreeDragOver s e =
	(
		if e.Data.GetDataPresent(treeNodeType) then
		(
			-- get the dragged node
			local dragNode = e.Data.GetData(treeNodeType)
			
			-- get the mouse position
			local mousePoint = s.PointToClient(RS_dotNetObject.pointObject [e.x, e.y])
			-- get the node under the mouse position
			local nodeUnder = s.GetNodeAt mousePoint
			
			-- check that the node under is the right class
			if nodeUnder != undefined and (classOf nodeUnder.tag.value) == RSL_ParentTXD then
			(
				-- set the dragDrop effect to a copy mouse icon
				e.Effect = RS_dotNetClass.dragDropEffect.Copy
				s.SelectedNode = nodeUnder
			)
			else
			(
				-- the node under is not a valid node so we set the dragDrop effect to none
				e.Effect = RS_dotNetClass.dragDropEffect.None
			)
		)
		else
		(
			-- debug, this should never appear
			print "data present is not a tree node"
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchParentiseParentTreeDragDrop() Dispatches parentiseParentTreeDragDrop() Called when the user drops a dragged
	-- node from the child TXD treeview onto a valid node in the parent TXD treeview.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchParentiseParentTreeDragDrop s e =
	(
		RSL_TXDOps.parentiseParentTreeDragDrop s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- parentiseParentTreeDragDrop() Checks to see what type of data has been dropped, makes sure if it can be dropped.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn parentiseParentTreeDragDrop s e =
	(
		-- get the tag.value data from the dragged node
		local dragNode = e.Data.GetData(treeNodeType)
		local dragData = dragNode.tag.value
		
		-- get the mouse position
		local mousePoint = s.PointToClient(RS_dotNetObject.pointObject [e.x, e.y])
		-- get the node under the mouse position
		local nodeUnder = s.GetNodeAt mousePoint
		
		-- if the node under is a parent TXD we can continue
		if (classOf nodeUnder.tag.value) == RSL_ParentTXD then
		(
			case (classOf dragData) of
			(
				RSL_TXDTexture:
				(
					-- if the dragged data is a RSL_TXDTexture we check to see it it already exists in the parent TXD
					local index = findTexture nodeUnder.tag.value dragData
					
					-- if the index is 0, the texture is unique to the parent TXD and we cann add it if the user really wants to.
					if index == 0 then
					(
						local okToAdd = queryBox ("Are you sure you want to add " + dragData.name + " to " + nodeUnder.tag.value.name + "?") title:"Warning..."
						
						if okToAdd then
						(
							append nodeUnder.tag.value.textureArray dragData
							
							updateParentTXDTree()
						)
					)
					else
					(
						-- the texture is already in the parent TXD
						messageBox (dragData.name + " is already in " + nodeUnder.tag.value.name) title:"Error..."
					)
				)
				RSL_ChildTXD:
				(
					-- CURRENTLY DISABLED
					-- the idea here is to allow the user to drag a child TXD over to a parent so that they can assign a child TXD straight to a parent TXD.
					-- We need to check for shared textures and perhaps give the option to add them if they do not share any textures -- THIS IS POTENTIALLY BAD!
					
-- 					local sharedTextures = getParentChildSharedTextures nodeUnder.tag.value dragData
-- 					
-- 					if sharedTextures > 0 then
-- 					(
-- 						
-- 					)
-- 					else
-- 					(
-- 						messageBox ("The TXD: " + childTXDArray[childIndex].name + " shares no textures with the parent TXD: " + parentTXDArray[index].name) title:"Error..."
-- 					)
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchParentiseTXDTreeClick() Dispatches parentiseTXDTreeClick() Called when the user clicks on a node in the child TXD 
	-- treeview.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchParentiseTXDTreeClick s e =
	(
		RSL_TXDOps.parentiseTXDTreeClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- parentiseTXDTreeClick() Makes sure the clicked item is set to be the selectedNode property of the treeview and also
	-- the struct variable SelectedNode. This is to ensure that right clicks also set the selection as well.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn parentiseTXDTreeClick s e =
	(
		local hitNode = s.getNodeAt (RS_dotNetObject.pointObject [e.x, e.y])
		
		if hitNode != undefined then
		(
			s.SelectedNode = hitNode
			SelectedNode = hitNode
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchParentiseTXDTreeMenuOpening() Dispatches parentiseTXDTreeMenuOpening() Called when the user right clicks
	-- in the treeview.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchParentiseTXDTreeMenuOpening s e =
	(
		RSL_TXDOps.parentiseTXDTreeMenuOpening s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- parentiseTXDTreeMenuOpening() Sets up the right click menu items for the child TXD treeview.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn parentiseTXDTreeMenuOpening s e =
	(
		if selectedNode != undefined then
		(
			local data = SelectedNode.Tag.Value
			
			case (classOf data) of
			(
				default:
				(
					-- if the data does not match any defined classes, we cancel the right click menu so that it does not appear.
					e.Cancel = true
				)
				RSL_TXDLink:
				(
					-- The data is a TXD link so we enable just the ignoreMenuItem UI item and set its checked property to the ignored property of the TXD link
					ignoreMenuItem.enabled = true
					ignoreMenuItem.checked = data.ignored
					
					ignoreAllMenuItem.enabled = false
					ignoreNoneMenuItem.enabled = false
				)
				Array:
				(
					-- The data is an array. So long as the first item in the array is a TXD link, we enable the ignoreAllMenuItem and ignoreNoneMenuItem UI items
					if data.count > 0 and (classOf data[1]) == RSL_TXDLink then
					(
						ignoreAllMenuItem.enabled = true
						ignoreNoneMenuItem.enabled = true
						ignoreMenuItem.enabled = false
					)
					else
					(
						-- if the data does not match any defined classes, we cancel the right click menu so that it does not appear.
						e.Cancel = true
					)
				)
			)
		)
		else
		(
			-- if the data does not match any defined classes, we cancel the right click menu so that it does not appear.
			e.Cancel = true
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchIgnoreMenuClick() Dispatches dispatchIgnoreMenuClick() Called when the user clicks the ignoreMenuItem, ignoreAllMenuItem,
	-- or the ignoreNoneMenuItem UI items.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchIgnoreMenuClick s e =
	(
		RSL_TXDOps.ignoreMenuClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- ignoreMenuClick() Sets the ignored state of TXD links depeneding on which control fired the function.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn ignoreMenuClick s e =
	(
		if selectedNode != undefined then
		(
			local data = SelectedNode.Tag.Value
			
			-- if the ignoreMenuItem UI items has been clicked, we set the ignored property to ignoreMenuItem.checked and change the colour of the treeNode
			-- depending on weather it's true or false
			if s.name == "ignoreMenuItem" then
			(
				data.ignored = ignoreMenuItem.checked
				
				if ignoreMenuItem.checked then
				(
					SelectedNode.forecolor = RS_dotNetClass.colourClass.fromARGB 160 160 160
				)
				else
				(
					SelectedNode.forecolor = RS_dotNetClass.colourClass.black
				)
			)
			else
			(
				-- Either the ignoreAllMenuItem or the ignoreNoneMenuItem UI item has been clicked.
				-- The tag.value of these UI items controls the ignored state so ignoreAllMenuItem will be true 
				-- and ignoreNoneMenuItem will be false.
				for i = 0 to selectedNode.nodes.count - 1 do 
				(
					local subNode = selectedNode.nodes.item[i]
					subNode.tag.value.ignored = s.tag.value
					
					if s.tag.value then
					(
						subNode.forecolor = RS_dotNetClass.colourClass.fromARGB 160 160 160
					)
					else
					(
						subNode.forecolor = RS_dotNetClass.colourClass.black
					)
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchParentiseTXDTreeMouseDown() Dispatches parentiseTXDTreeMouseDown() Called when the user clicks down on
	-- the mouse button inside the the child TXD treeview.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchParentiseTXDTreeMouseDown s e =
	(
		RSL_TXDOps.parentiseTXDTreeMouseDown s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- parentiseTXDTreeMouseDown() Sets the struct variable clickLocation to the mouse location. This is used in drag&drop
	-- functions so that drag&drop does not fire until the user moves the mouse a certain distance from the clickLocation.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn parentiseTXDTreeMouseDown s e =
	(
		local hitNode = s.getNodeAt (RS_dotNetObject.pointObject [e.x, e.y])
		
		if hitNode != undefined then
		(
			s.SelectedNode = hitNode
			
			if e.Button == (dotNetClass "MouseButtons").Left then
			(
				clickLocation = e.location
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchParentiseTXDTreeMouseMove() Dispatches parentiseTXDTreeMouseMove() Called when the user moves the mouse
	-- with the mouse button down.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchParentiseTXDTreeMouseMove s e =
	(
		RSL_TXDOps.parentiseTXDTreeMouseMove s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- parentiseTXDTreeMouseMove() Checks that the mouse has moved enough to start a drag&drop operation
	---------------------------------------------------------------------------------------------------------------------------------------
	fn parentiseTXDTreeMouseMove s e =
	(
		if s.SelectedNode != undefined then
		(
			if e.Button == (dotNetClass "MouseButtons").Left then
			(
				-- check to see if the mouse has moved more than the struct variable dragSize in either x or y. The dragSize is a point2 and is devided by 2 because its
				-- a box and we want to see if the mouse has move enough from the center for the operation to happen
				local doDrag = (abs (e.x - clickLocation.x)) > (dragSize.width / 2) or (abs (e.y - clickLocation.y)) > (dragSize.height / 2)
				
				-- if the class of the node tag.valule is correct and the mouse has moved enough, we can start the drag&drop operation
				if (isValidParentiseDragDropClass s.SelectedNode) and doDrag then
				(
					s.DoDragDrop s.SelectedNode RS_dotNetClass.dragDropEffect.Copy
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchAutoParentiseClick() Dispatches autoParentiseClick() Called when the user clicks the autoParentiseButton UI item
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchAutoParentiseClick s e =
	(
		RSL_TXDOps.autoParentiseClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchAutoParentiseClick() Starts the process of parentsing the child TXDs
	---------------------------------------------------------------------------------------------------------------------------------------
	fn autoParentiseClick s e =
	(
		local okToContinue = false
		
		-- check to make sure we have at least one TXD link that is not set to be ignored
		for entry in parentiseTXDLinkArray do 
		(
			if not entry.ignored then
			(
				okToContinue = true
			)
		)
		
		if okToContinue then
		(
			-- make sure we have some TXD links to process
			if parentiseTXDLinkArray.count > 0 then
			(
				-- check that the struct variable parentiseGlobalFile is writable, if not we check out the file from perforce
				if (getFileAttribute parentiseGlobalFile #readOnly) then
				(
					if (gRsPerforce.connected()) then
					(
						gRsPerforce.connect (RsConfigGetIndependentDir())		
						local depotFiles = gRsPerforce.local2depot (RsConfigGetContentDir() + "txdparents\\global.txt")
						gRsPerforce.edit depotFiles
						gRsPerforce.disconnect()
					)
					
					-- make sure that the file is writable after we check it out
					okToContinue = not (getFileAttribute parentiseGlobalFile #readOnly)
				)
				
				if okToContinue then
				(
					sortParentTXDLinks()
					
					createParentsFromTXDLinks()
					
					updateParentTXDTree()
				)
				else
				(
					messageBox "The Global.txt file is not writable. Check that it is checked out and writable." title:"Error..."
				)
			)
			else
			(
				messageBox "No TXD Links found. Make sure you have the latest data." title:"Error..."
			)
		)
		else
		(
			messageBox "All TXD Links have been marked as ignored and therefore no parent TXDs can be created." title:"Error..."
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchSaveParentsClick() Dispatches saveParentsClick() Called when the user clicks the saveParentsButton UI item
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchSaveParentsClick s e =
	(
		RSL_TXDOps.saveParentsClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- saveParentsClick() Saves the parent TXDs and the local files.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn saveParentsClick s e =
	(
		local globalParents = #()
		local localParents = #()
		
		-- sort the parent TXDs into local and global arrays
		for entry in parentTXDArray do
		(
			Qsort entry.TextureArray compareName
			if entry.type == "Global" then
			(
				append globalParents entry
				localParents += entry.ChildArray
			)
			else
			(
				append localParents entry
				localParents += entry.ChildArray
			)
		)
		
		-- wrtie the global parents
		if globalParents.count > 0 then
		(
			print "Exporting Global Parents"
			qSort globalParents compareName
			writeGlobalFile globalParents
		)
		
		qSort localParents compareClass
		
		-- write the local parents
		if localParents.count > 0 then
		(
			writeLocalFiles localParents
		)
		
		messageBox "Save Complete!\nMake sure you submit the changed/new files." title:"Success..."
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchExportCSVClick() Dispatches exportCSVClick() Called when the user clicks the exportCVSButton UI item
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchExportCSVClick s e =
	(
		RSL_TXDOps.exportCSVClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- exportCSVClick() Saves a CSV file for each parent TXD that has children in the current level
	---------------------------------------------------------------------------------------------------------------------------------------
	fn exportCSVClick s e =
	(
		local dataArray = #()
		local saved = false
		
		if (gRsPerforce.connected()) then
		(
			gRsPerforce.connect (RsConfigGetIndependentDir())		
			local depotFiles = gRsPerforce.local2depot (getFiles (RsConfigGetContentDir() + "txdparents/*.cvs"))
			gRsPerforce.sync depotFiles
			
			for entry in parentTXDArray do
			(
				if entry.ChildArray.count > 0 then
				(
					local file = RsConfigGetContentDir() + "txdparents/" + entry.name + "_" + rsMapLevel + ".csv"
					
					if (doesFileExist file) then
					(
						depotFiles = gRsPerforce.local2depot file
						gRsPerforce.edit depotFiles
						
						if not (getFileAttribute file #readOnly) then
						(
							local dataStream = openFile file mode:"w"
							
							format "%" (entry.toCSV()) to:dataStream
							
							close dataStream
							
							format "-=-=-=-=-=-=-=-=-=-=-=-=\nSave complete : %\n" file
							
							append dataArray (DataPair name:entry.name file:file)
							saved = true
						)
						else
						(
							format "This file cannot be written to. Make sure it is checked out and write enabled.\n%\n\n" file
						)
					)
					else
					(
						local dataStream = createFile file
						
						format "%" (entry.toCSV()) to:dataStream
						
						close dataStream
						
						format "-=-=-=-=-=-=-=-=-=-=-=-=\nSave complete\n%\n" file
						
						depotFiles = gRsPerforce.local2depot file
						gRsPerforce.add depotFiles
						
						append dataArray (DataPair name:entry.name file:file)
						saved = true
					)
				)
			)
			
			gRsPerforce.disconnect()
		)
		else
		(
			messageBox "You are not currently connected to perforce.\nNo files will be synched or saved." title:"Warning..."
		)
		
		if saved then
		(
			messageBox "CSV files saved." title:"Success!"
			CSVFuncs.CSVReport dataArray
		)
	),
	
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchExportParentsClick() Dispatches saveParentsClick() Called when the user clicks the exportButton UI item
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchExportParentsClick s e =
	(
		RSL_TXDOps.exportParentsClick s e
	),
	
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- exportParentsClick() Opens the export global parent TXDs dialog
	---------------------------------------------------------------------------------------------------------------------------------------
	fn exportParentsClick s e =
	(
		TXDOpsForm.enabled = false
		
		print parentTXDArray[parentTXDArray.count].textureArray[1].textures.count
		
		RSL_TXDOpsExport.parentTXDArray = for TXD in parentTXDArray where TXD.type == "Global" collect
		(
-- 			print TXD.textureArray[1].textures.count
			TXD
		)
		RSL_TXDOpsExport.createForm()
	),
	
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createParentise() Called when the user clicks the Parentise mode check button. Returns a table layout UI item that get assigned
	-- to the main dialog
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createParentise =
	(
		CSVFuncs = RSL_TXDOpsCSVReport()
		format "gRsPerforce connected: %\n" (gRsPerforce.connected()) as string
		
		if (gRsPerforce.connected()) then
		(
			--gRsPerforce.connect (RsConfigGetIndependentDir())		
			local depotFiles = gRsPerforce.local2depot (getFiles (RsConfigGetContentDir() + "txdparents/*.*"))
			gRsPerforce.sync depotFiles
			depotFiles = gRsPerforce.local2depot (getFiles (RsConfigGetIndependentDir() + "/intermediate/levels/*.*"))
			gRsPerforce.sync depotFiles
			--gRsPerforce.disconnect()
		)
		else
		(
			messageBox "You are not currently connected to perforce.\nNo files will be synched." title:"Warning..."
		)
		
		parentTXDLabel = RS_dotNetUI.Label "parentTXDLabel" text:(" Parent TXDs") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
		parentTXDLabel.forecolor = blackText
		
		levelTXDLabel = RS_dotNetUI.Label "levelTXDLabel" text:(" Level TXDs for: " + rsMapLevel) \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill 
		levelTXDLabel.forecolor = blackText
		
		deleteMenuItem = RS_dotNetUI.ToolStripMenuItem "deleteMenuItem" text:"Select/Display"
		dotnet.addEventHandler deleteMenuItem "Click" dispatchDeleteMenuClick
		
		parentiseParentTreeMenu = RS_dotNetUI.ContextMenuStrip "TXDTreeMenu" items:#(deleteMenuItem)
		dotNet.addEventHandler parentiseParentTreeMenu "Opening" dispatchParentiseParentTreeMenuOpening
			
		parentiseParentTree = RS_dotNetUI.treeView "parentiseParentTree" dockStyle:RS_dotNetPreset.DS_Fill
		parentiseParentTree.Sorted = false
		parentiseParentTree.FullRowSelect = true
		parentiseParentTree.ContextMenuStrip = parentiseParentTreeMenu
		parentiseParentTree.AllowDrop = true
		parentiseParentTree.LabelEdit = true
		parentiseParentTree.imageList = RS_dotNetObject.imageListObject parentiseIcons imageSize:[20,20]
		parentiseParentTree.BackColor = (DotNetClass "System.Drawing.SystemColors").InactiveBorder
		
		dotnet.addEventHandler parentiseParentTree "Click" dispatchparentiseParentTreeClick
		dotnet.addEventHandler parentiseParentTree "BeforeLabelEdit" dispatchParentiseParentPreLabelEdit
		dotnet.addEventHandler parentiseParentTree "AfterLabelEdit" dispatchParentiseParentPostLabelEdit
		dotNet.addEventHandler parentiseParentTree "DragOver" dispatchParentiseParentTreeDragOver
		dotNet.addEventHandler parentiseParentTree "DragDrop" dispatchParentiseParentTreeDragDrop
		
		ignoreMenuItem = RS_dotNetUI.ToolStripMenuItem "ignoreMenuItem" text:"Ignored"
		ignoreMenuItem.CheckOnClick = true
		dotnet.addEventHandler ignoreMenuItem "Click" dispatchIgnoreMenuClick
		
		ignoreAllMenuItem = RS_dotNetUI.ToolStripMenuItem "ignoreAllMenuItem" text:"Ignore All"
		ignoreAllMenuItem.tag = dotNetMXSValue true
		dotnet.addEventHandler ignoreAllMenuItem "Click" dispatchIgnoreMenuClick
		
		ignoreNoneMenuItem = RS_dotNetUI.ToolStripMenuItem "ignoreNoneMenuItem" text:"Ignore None"
		ignoreNoneMenuItem.tag = dotNetMXSValue false
		dotnet.addEventHandler ignoreNoneMenuItem "Click" dispatchIgnoreMenuClick
		
		parentiseTXDTreeMenu = RS_dotNetUI.ContextMenuStrip "parentiseTXDTreeMenu" items:#(ignoreMenuItem, ignoreAllMenuItem, ignoreNoneMenuItem)
		dotNet.addEventHandler parentiseTXDTreeMenu "Opening" dispatchParentiseTXDTreeMenuOpening
		
		parentiseTXDTree = RS_dotNetUI.treeView "parentiseTXDTree" dockStyle:RS_dotNetPreset.DS_Fill
		parentiseTXDTree.Sorted = false
		parentiseTXDTree.FullRowSelect = true
		parentiseTXDTree.ContextMenuStrip = parentiseTXDTreeMenu
		parentiseTXDTree.AllowDrop = true
		parentiseTXDTree.BackColor = (DotNetClass "System.Drawing.SystemColors").InactiveBorder
		
		dotnet.addEventHandler parentiseTXDTree "Click" dispatchParentiseTXDTreeClick
		dotnet.addEventHandler parentiseTXDTree "MouseDown" dispatchParentiseTXDTreeMouseDown
		dotnet.addEventHandler parentiseTXDTree "MouseMove" dispatchParentiseTXDTreeMouseMove
		
		autoParentiseButton = RS_dotNetUI.Button "autoParentiseButton" text:("Create Parent from TXD Links") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		autoParentiseButton.forecolor = blackText
		dotnet.addEventHandler autoParentiseButton "click" dispatchAutoParentiseClick
		
		saveParentsButton = RS_dotNetUI.Button "saveParentsButton" text:("Save") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		saveParentsButton.forecolor = blackText
		dotnet.addEventHandler saveParentsButton "click" dispatchSaveParentsClick
		
		exportCSVButton = RS_dotNetUI.Button "exportCSVButton" text:("Export CSV") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		exportCSVButton.forecolor = blackText
		dotnet.addEventHandler exportCSVButton "click" dispatchExportCSVClick
		
-- 		exportButton = RS_dotNetUI.Button "exportButton" text:("Parent Export Dialog") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
-- 		dotnet.addEventHandler exportButton "click" dispatchExportParentsClick
		
		parentiseTable = RS_dotNetUI.tableLayout "parentiseTable" text:"parentiseTable" collumns:#((dataPair type:"Percent" value:50),(dataPair type:"Percent" value:50)) \
															dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
		parentiseTable.BackColor = RS_dotNetPreset.controlColour_Medium
		
		parentiseTable.RowCount = 5
		parentiseTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		parentiseTable.RowStyles.add (RS_dotNetObject.RowStyleObject "percent" 50)
		parentiseTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		parentiseTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		parentiseTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
-- 		parentiseTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		
		parentiseTable.controls.add parentTXDLabel 0 0
		parentiseTable.controls.add levelTXDLabel 1 0
		parentiseTable.controls.add parentiseParentTree 0 1
		parentiseTable.controls.add parentiseTXDTree 1 1
		parentiseTable.controls.add autoParentiseButton 0 2
		parentiseTable.controls.add saveParentsButton 0 3
		parentiseTable.controls.add exportCSVButton 0 4
-- 		parentiseTable.controls.add exportButton 0 5
		
		parentiseTable.SetColumnSpan autoParentiseButton 2
		parentiseTable.SetColumnSpan saveParentsButton 2
		parentiseTable.SetColumnSpan exportCSVButton 2
-- 		parentiseTable.SetColumnSpan exportButton 2
		
		populateParentiseTrees()
		
		parentiseTable
	),
	
	*/ --DEPRECATED
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchPackModeChanged() Dispatches packModeChanged() Called when the user clicks one of the mode buttons in the
	-- pack options dialog.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchPackModeChanged s e =
	(
		RSL_TXDOps.packModeChanged s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- packModeChanged() Sets up the packing type based on which one is chosen.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn packModeChanged s e =
	(
		case s.name of
		(
			"bestMatchMode":
			(
				nearestNeighborMode.checked = not s.checked
				packType = #bestMatch
			)
			"nearestNeighborMode":
			(
				bestMatchMode.checked = not s.checked
				packType = #nearestNeighbor
			)
		)
	),
	
	fn createPackOptionsDialog =
	(
		packOptionsForm = RS_dotNetUI.maxForm "packOptionsForm" text:"Packing Options" size:[256,48] min:[256,48] borderStyle:RS_dotNetPreset.FB_FixedToolWindow
		packOptionsForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").CenterScreen
		
		bestMatchMode = RS_dotNetUI.checkBox "bestMatchMode" text:("Best Match") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill
		bestMatchMode.checked = packType == #bestMatch
		bestMatchMode.forecolor = blackText
		
		dotNet.addEventHandler bestMatchMode "CheckedChanged" dispatchPackModeChanged
		
		nearestNeighborMode = RS_dotNetUI.checkBox "nearestNeighborMode" text:("Nearest Neighbor") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill
		nearestNeighborMode.checked = not bestMatchMode.checked
		nearestNeighborMode.forecolor = blackText
		
		dotNet.addEventHandler nearestNeighborMode "CheckedChanged" dispatchPackModeChanged
		
		packOptionsTable = RS_dotNetUI.tableLayout "packOptionsTable" text:"packOptionsTable" collumns:#((dataPair type:"Percent" value:50),(dataPair type:"Percent" value:50)) \
															dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
		packOptionsTable.BackColor = RS_dotNetPreset.controlColour_Medium
		
		packOptionsTable.RowCount = 1
		packOptionsTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
-- 		packOptionsTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
-- 		packOptionsTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		
		packOptionsTable.controls.add bestMatchMode 0 0
		packOptionsTable.controls.add nearestNeighborMode 1 0
		
		packOptionsForm.controls.add packOptionsTable
		
		packOptionsForm.showDialog TXDOpsForm
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchSelectDisplayClick() Dispatches selectDisplayClick() Called when the user clicks the selectDisplayItem right
	-- click menu item.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchSelectDisplayClick s e =
	(
		RSL_TXDOps.selectDisplayClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- selectDisplayClick() Depending on the data, either displays bitmaps or selects objects from the treeview.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn selectDisplayClick s e =
	(
		if SelectedNode != undefined then
		(
			local data = SelectedNode.Tag.Value
			
			case (classOf data) of
			(
				default:
				(
-- 					print (classOf data)
				)
				RSL_TXD:
				(
					-- the data is a TXD so we select the objects assigned to the TXD
					local objectArray = for object in data.ObjectArray collect object.object
					
					if isolateCheckBox.checked then
					(
						for object in objects do
						(
							object.isHidden = ((findItem objectArray object) == 0)
						)
					)
					
					select objectArray
					
					max zoomext sel all
				)
				RSL_TextureObject:
				(
					-- the data is a single object so we select it
					if isolateCheckBox.checked then
					(
						for object in objects do
						(
							object.isHidden = (object != data.object)
						)
					)
					
					select data.object
					
					max zoomext sel all
				)
				RSL_TXDTexture:
				(
					-- the data is a TXDTexture so we display all the sub textures
					for entry in data.textures do
					(
						local image = getBitmapByFilename entry
						
						if image != undefined then
						(
							display image.bitmap
						)
					)
				)
				Array:
				(
					-- the data is an array so...
					if data.count > 0 then
					(
						case (classOf data[1]) of
						(
							default:
							(
-- 								print (classOf data[1])
							)
							RSL_TextureObject:
							(
								-- it's an array of objects so we select all the objects
								local objectArray = (for object in data collect object.object)
								
								if isolateCheckBox.checked then
								(
									for object in objects do
									(
										object.isHidden = ((findItem objectArray object) == 0)
									)
								)
								
								select objectArray
								
								max zoomext sel all
							)
							RSL_TXDTexture:
							(
								-- it's an array of TXDTextures so we warn the user first before displaying ALL the sub textures for all the TXDTextures in the array
								local okToContinue = queryBox "This will open every texture in the list. Are you sure?" title:"Warning..."
								
								if okToContinue then
								(
									for texture in data do
									(
										for entry in texture.textures do
										(
											local image = getBitmapByFilename entry
											
											if image != undefined then
											(
												display image.bitmap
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
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchCopyNameClick() Dispatches copyNameClick() Called when the user clicks the copyNameItem right
	-- click menu item.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchCopyNameClick s e =
	(
		RSL_TXDOps.copyNameClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- copyNameClick() Sets the clipboard text to the name of the selected node
	---------------------------------------------------------------------------------------------------------------------------------------
	fn copyNameClick s e =
	(
		if SelectedNode != undefined then
		(
			setclipboardText SelectedNode.text
		)
		else
		(
			print "SelectedNode is undefined"
		)
	),	
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchTreeClick() Dispatches treeClick() Called when the user clicks the an item in the TXDTree UI item
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchTreeClick s e =
	(
		RSL_TXDOps.treeClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- treeClick() Makes sure that the SelectedNode is set to the clicked node and sets up the right click menu items.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn treeClick s e =
	(
		TXDTree.ContextMenuStrip = TXDTreeMenu
		
		local hitNode = s.getNodeAt (RS_dotNetObject.pointObject [e.x, e.y])
		
		if hitNode != undefined then
		(
			s.SelectedNode = hitNode
			SelectedNode = hitNode
			
			local data = SelectedNode.Tag.Value
			
			case (classOf data) of
			(
				default:
				(
-- 					print (classOf data)
					TXDTree.ContextMenuStrip = undefined
				)
				RSL_TXD:
				(
					selectDisplayItem.text = "Select Objects"
				)
				RSL_TextureObject:
				(
					selectDisplayItem.text = "Select Object"
				)
				RSL_TXDTexture:
				(
					selectDisplayItem.text = "Display Texture"
				)
				Array:
				(
					if data.count > 0 then
					(
						case (classOf data[1]) of
						(
							default:
							(
-- 								print (classOf data[1])
								TXDTree.ContextMenuStrip = undefined
							)
							RSL_TextureObject:
							(
								selectDisplayItem.text = "Select Objects"
							)
							RSL_TXDTexture:
							(
								selectDisplayItem.text = "Display Textures"
							)
						)
					)
					else
					(
						TXDTree.ContextMenuStrip = undefined
					)
				)
			)
			
			-- isolate function that hides any objects not assigned to the TXD
			if isolateCheckBox.checked then
			(
				local selectedRoot
				if SelectedNode.parent == undefined then
				(
					selectedRoot = SelectedNode
				)
				else
				(
					recurseGetRootParent SelectedNode &selectedRoot
				)
				
				local rootData = selectedRoot.tag.value
				local objectArray = for entry in rootData.objectArray collect entry.object
				
				for object in objects do
				(
					object.isHidden = ((findItem objectArray object) == 0)
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchTreePreLabelEdit() Dispatches treePreLabelEdit() Called when the user attempts to edit the label of a treeNode.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchTreePreLabelEdit s e =
	(
		RSL_TXDOps.treePreLabelEdit s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- treePreLabelEdit() Makes sure that the SelectedNode tag.value is a valid class to have it's label edited. This is how the user 
	-- edits a TXD name.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn treePreLabelEdit s e =
	(
		if SelectedNode != undefined then
		(
			if (classOf SelectedNode.Tag.Value) != RSL_TXD then
			(
				e.CancelEdit = true
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchTreePostLabelEdit() Dispatches treePostLabelEdit() Called after the user has edited the label of a treeNode.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchTreePostLabelEdit s e =
	(
		RSL_TXDOps.treePostLabelEdit s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- treePostLabelEdit() Checks to see if the edited label is a unique TXD name and is not CHANGEME
	---------------------------------------------------------------------------------------------------------------------------------------
	fn treePostLabelEdit s e =
	(
		if e.label != undefined then
		(
			local data = e.Node.Tag.Value
			
			if e.label != "CHANGEME" then
			(
				if (findTXD e.label) == 0 then
				(
					setTXD data e.label
				)
				else
				(
					e.CancelEdit = true
					messageBox (e.label + " is already in the scene. Try another name.") title:"Error..."
				)
			)
			else
			(
				e.CancelEdit = true
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchTreeMouseDown() Dispatches treeMouseDown() Called when the user presses the mouse button down in the TXDTreeview
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchTreeMouseDown s e =
	(
		RSL_TXDOps.treeMouseDown s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- treeMouseDown() Sets the struct variable clickLocation to the position of the mouse. Used in drag&drop operations to 
	-- make sure that the mouse has moved enough to start the operation.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn treeMouseDown s e =
	(
		local hitNode = s.getNodeAt (RS_dotNetObject.pointObject [e.x, e.y])
		
		if hitNode != undefined then
		(
			s.SelectedNode = hitNode
			
			if e.Button == (dotNetClass "MouseButtons").Left then
			(
				clickLocation = e.location
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchTreeMouseMove() Dispatches treeMouseMove() Called when the user moves the mouse with a button down in the
	-- TXDTreeview
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchTreeMouseMove s e =
	(
		RSL_TXDOps.treeMouseMove s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- treeMouseMove() Checks that the mouse has moved enough to start a drag&drop operation.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn treeMouseMove s e =
	(
		if s.SelectedNode != undefined then
		(
			-- make sure it's the left mouse button that's down
			if e.Button == (dotNetClass "MouseButtons").Left then
			(
				-- check that the clickLocation is outside the struct variable dragSize which is a point2 box
				local doDrag = (abs (e.x - clickLocation.x)) > (dragSize.width / 2) or (abs (e.y - clickLocation.y)) > (dragSize.height / 2)
				
				-- if the data is a valid class and the mouse is outside the box, we can start the operation
				if (isValidDragDropClass s.SelectedNode) and doDrag then
				(
					s.DoDragDrop s.SelectedNode RS_dotNetClass.dragDropEffect.Move
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchTreeDragOver() Dispatches treeDragOver() Called when the user drags a node over the TXDTreeview
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchTreeDragOver s e =
	(
		RSL_TXDOps.treeDragOver s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- treeDragOver() Checks that the node under the mouse has the correct data to drop onto and sets the mouse cursor accordingly
	---------------------------------------------------------------------------------------------------------------------------------------
	fn treeDragOver s e =
	(
		if e.Data.GetDataPresent(treeNodeType) then
		(
			local dragNode = e.Data.GetData(treeNodeType)
			local dragTXDName
			
			-- get the TXD name from the dragged data. The data could be a TXD or an object
			if (classOf dragNode.tag.value) == RSL_TXD then
			(
				dragTXDName = dragNode.tag.value.name
			)
			else
			(
				dragTXDName = dragNode.tag.value.TXD
			)
			
			local mousePoint = s.PointToClient(RS_dotNetObject.pointObject [e.x, e.y])
			local nodeUnder = s.GetNodeAt mousePoint
			
			-- make sure that the node under has the right data to accept the dragged data
			if nodeUnder != undefined and (classOf nodeUnder.tag.value) == RSL_TXD then
			(
				-- make sure the TXD name for the node under is not the same as teh dragged data TXD name
				if dragTXDName != nodeUnder.tag.value.name then
				(
					-- set the mouse icon to move
					e.Effect = RS_dotNetClass.dragDropEffect.Move
					s.SelectedNode = nodeUnder
				)
				else
				(
					e.Effect = RS_dotNetClass.dragDropEffect.None
				)
			)
			else
			(
				e.Effect = RS_dotNetClass.dragDropEffect.None
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchTreeDragDrop() Dispatches treeDragDrop() Called when the user drops a node onto another node in the TXDTreeview
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchTreeDragDrop s e =
	(
		RSL_TXDOps.treeDragDrop s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- treeDragOver() Assigns the dragged data depending on what it is.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn treeDragDrop s e =
	(
		local dragNode = e.Data.GetData(treeNodeType)
		local dragTXD = dragNode.tag.value
		
		local mousePoint = s.PointToClient(RS_dotNetObject.pointObject [e.x, e.y])
		local nodeUnder = s.GetNodeAt mousePoint
		local dropTXD = nodeUnder.tag.value
		
		case (classOf dragNode.tag.value) of
		(
			RSL_TXD:
			(
				-- the dragged data is a TXD so we give the user the option to assign all the objects in the TXD to the node under, effectively deleting the dragged TXD
				local okToContinue = queryBox ("Re-assign all the objects in " + dragTXD.name + ", to " + dropTXD.name + "?\nThis will delete " + dragTXD.name) title:"Warning..."
				
				if okToContinue then
				(
					dropTXD.objectArray = dropTXD.objectArray + dragTXD.objectArray
					dropTXD.initialise()
					
					local index = findTXD dragTXD.name
					
					deleteItem TXDArray index
					
					setNameAndGrowTree()
				)
			)
			RSL_TextureObject:
			(
				-- the dragged data is an object so we give the user the option to assign the object to the node under TXD
				local okToContinue = queryBox ("Re-assign object: " + dragTXD.name + ", to TXD: " + dropTXD.name + "?") title:"Warning..."
				
				if okToContinue then
				(
					local index = findTXD dragTXD.TXD
					local objIndex = findObject TXDArray[index] dragTXD.name
					
					append dropTXD.objectArray dragTXD
					dropTXD.initialise()
					
					deleteItem TXDArray[index].objectArray objIndex
					
					if TXDArray[index].objectArray.count == 0 then
					(
						deleteItem TXDArray index
					)
					
					setNameAndGrowTree()
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchIsolateChecked() Dispatches isolateChecked() Called when the user clicks the isolateCheckBox UI item
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchIsolateChecked s e =
	(
		RSL_TXDOps.isolateChecked s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- treeDragOver() Sets up the struct variable preIsolateArray if checked or hides/unhides objects based on weather they're 
	-- in the preIsolateArray
	---------------------------------------------------------------------------------------------------------------------------------------
	fn isolateChecked s e =
	(
		if s.checked then
		(
			preIsolateArray = for object in objects where not object.isHidden collect object
		)
		else
		(
			for object in objects do
			(
				object.isHidden = ((findItem preIsolateArray object) == 0)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchOptimiseTextureButtonClick() Dispatches optimiseTextureButtonClick() Called when the user clicks the optimiseTextureButton UI item
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchOptimiseTextureButtonClick s e =
	(
		RSL_TXDOps.optimiseTextureButtonClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- optimiseTextureButtonClick() Runs the TXDFuncs.sortByTextureAndDistance function.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn optimiseTextureButtonClick s e =
	(
		if preFixTextBox.text.count > 0 then
		(
			local okToContinue = queryBox "This will change the TXDs for all objects. Are you sure you want to continue?" titke:"Warning..."
			
			if okToContinue then
			(
				preOptimisationSetup()
				
				TXDArray = TXDFuncs.sortByTextureAndDistance textureObjectArray (decimalToFloat distanceLimitNumeric) (decimalToFloat memoryLimitNumeric) packType
				
				-- once TXDArray is optimised, we set the name and re-populate the TXDTreeview
				setNameAndGrowTree()
			)
		)
		else
		(
			messageBox "No TXD name prefix has been setup." title:"Error..."
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchOptimiseTextureLODButtonClick() Dispatches optimiseTextureLODButtonClick() Called when the user clicks the optimiseTextureLODButton UI item
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchOptimiseTextureLODButtonClick s e =
	(
		RSL_TXDOps.optimiseTextureLODButtonClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- optimiseTextureLODButtonClick() Runs the TXDFuncs.sortByTextureAndLOD function. This is an
	-- experimental optimisation function for prop files.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn optimiseTextureLODButtonClick s e =
	(
		if preFixTextBox.text.count > 0 then
		(
			local okToContinue = queryBox "ARE YOU HB????\nThis will change the TXDs for all objects. Are you sure you want to continue?" titke:"Warning..."
			
			if okToContinue then
			(
				preOptimisationSetup()
				
				TXDArray = TXDFuncs.sortByTextureAndLOD textureObjectArray (decimalToFloat LODThresholdNumeric) (decimalToFloat memoryLimitNumeric)
				
				-- once TXDArray is optimised, we set the name and re-populate the TXDTreeview
				setNameAndGrowTree()
			)
		)
		else
		(
			messageBox "No TXD name prefix has been setup." title:"Error..."
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchOptimiseMemoryButtonClick() Dispatches optimiseMemoryButtonClick() Called when the user clicks the optimiseMemoryButtonClick UI item
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchOptimiseMemoryButtonClick s e =
	(
		RSL_TXDOps.optimiseMemoryButtonClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- optimiseMemoryButtonClick() Runs the TXDFuncs.sortMemoryAndDistance function.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn optimiseMemoryButtonClick s e =
	(
		if preFixTextBox.text.count > 0 then
		(
			local okToContinue = queryBox "This will potentially change the TXDs for all objects. Are you sure you want to continue?" title:"Warning..."
			
			if okToContinue then
			(
				preOptimisationSetup()
				
				TXDArray = TXDFuncs.sortMemoryAndDistance TXDArray (decimalToFloat distanceLimitNumeric) (decimalToFloat memoryLimitNumeric)
				
				-- once TXDArray is optimised, we set the name and re-populate the TXDTreeview
				setNameAndGrowTree()
			)
		)
		else
		(
			messageBox "No TXD name prefix has been setup." title:"Error..."
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchPackUniqueButtonClick() Dispatches packUniqueButtonClick() Called when the user clicks the packUniqueButton UI item
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchPackUniqueButtonClick s e =
	(
		RSL_TXDOps.packUniqueButtonClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- packUniqueButtonClick() Runs the TXDFuncs.packUnique function.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn packUniqueButtonClick s e =
	(
		if preFixTextBox.text.count > 0 then
		(
			TXDArray = TXDFuncs.packUnique TXDArray
			
			-- once TXDArray is optimised, we set the name and re-populate the TXDTreeview
			setNameAndGrowTree()
		)
		else
		(
			messageBox "No TXD name prefix has been setup." title:"Error..."
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchPackOptionsButtonClick() Dispatches packOptionsButtonClick() Called when the user clicks the packOptionsButton UI item
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchPackOptionsButtonClick s e =
	(
		RSL_TXDOps.packOptionsButtonClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- packOptionsButtonClick() Opens the pack options dialog
	---------------------------------------------------------------------------------------------------------------------------------------
	fn packOptionsButtonClick s e =
	(
		createPackOptionsDialog()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchOptimiseMapFileButtonClick() Dispatches optimiseMapFileButtonClick() Called when the user clicks the optimiseMapFileButton UI item
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchOptimiseMapFileButtonClick s e =
	(
		RSL_TXDOps.optimiseMapFileButtonClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- optimiseMapFileButtonClick() Runs a full pack, TXDFuncs.sortByTextureAndDistance, TXDFuncs.sortMemoryAndDistance
	-- and TXDFuncs.packUnique.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn optimiseMapFileButtonClick s e =
	(
		if preFixTextBox.text.count > 0 then
		(
			local okToContinue = queryBox "This will run a full pack, texture, memory and unique, and will change the TXDs for all objects. Are you sure you want to continue?" title:"Warning..."
			
			if okToContinue then
			(
				preOptimisationSetup()
				
				TXDArray = TXDFuncs.sortByTextureAndDistance textureObjectArray (decimalToFloat distanceLimitNumeric) (decimalToFloat memoryLimitNumeric) packType
				TXDArray = TXDFuncs.sortMemoryAndDistance TXDArray (decimalToFloat distanceLimitNumeric) (decimalToFloat memoryLimitNumeric)
				TXDArray = TXDFuncs.packUnique TXDArray
				
				-- once TXDArray is fully optimised, we set the name and re-populate the TXDTreeview
				setNameAndGrowTree()
				
				if (TXDFuncs.writeTXDList TXDArray) then
				(
					messageBox ("TXD List saved, make sure you check it in.\n" + rootPath + rsMapLevel + "\\" + (getFilenameFile maxFilename) + "_TXDList.xml") title:"Success!"
				)
			)
		)
		else
		(
			messageBox "No TXD name prefix has been setup." title:"Error..."
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchOutputToFileButtonClick() Dispatches outputToFileButtonClick() Called when the user clicks the outputToFileButton UI item
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchOutputToFileButtonClick s e =
	(
		RSL_TXDOps.outputToFileButtonClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- outputToFileButtonClick() Runs the TXDFuncs.writeTXDList function which writes a TXD list xml file for the scene
	---------------------------------------------------------------------------------------------------------------------------------------
	fn outputToFileButtonClick s e =
	(
		if (TXDFuncs.writeTXDList TXDArray) then
		(
			messageBox ("TXD List saved, make sure you check it in.\n" + rootPath + rsMapLevel + "\\" + (getFilenameFile maxFilename) + "_TXDList.xml") title:"Success!"
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createView() Called when the user clicks the View/Edit mode check button. Returns a table layout UI item that get assigned
	-- to the main dialog
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createView =
	(
		-- create an instance of RSL_TXDOpsFunctions()
		TXDFuncs = RSL_TXDOpsFunctions()
		
		textureObjectArray = #()
		errorStringArray = #()
		
		-- create a texture object for every valid object in the scene
		TXDFuncs.createTextureObjects textureObjectArray errorStringArray
		
		-- if we have errors, display the error dialog 
		if errorStringArray.count > 0 then
		(
			messageBox "There are errors in the scene which means the TXD data is likely to be VERY inaccurate." title:"Warning..."
-- 			TXDFuncs.errorReport errorStringArray
			RSL_TXDOpsErrorReport.errorReport errorStringArray
		)
		
		treeLabel = RS_dotNetUI.Label "treeLabel" text:(" Texture Dictionaries:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill 
		treeLabel.ForeColor = blackText
		selectDisplayItem = RS_dotNetUI.ToolStripMenuItem "selectDisplayItem" text:"Select/Display"
		dotnet.addEventHandler selectDisplayItem "Click" dispatchSelectDisplayClick
		
		copyNameItem = RS_dotNetUI.ToolStripMenuItem "selectDisplayItem" text:"Copy Name to Clipboard"
		dotnet.addEventHandler copyNameItem "Click" dispatchCopyNameClick
		
		TXDTreeMenu = RS_dotNetUI.ContextMenuStrip "TXDTreeMenu" items:#(selectDisplayItem, copyNameItem)
		
		TXDTree = RS_dotNetUI.treeView "TXDTree" dockStyle:RS_dotNetPreset.DS_Fill
		TXDTree.Sorted = false
		TXDTree.FullRowSelect = true
		TXDTree.LabelEdit = true
		TXDTree.ContextMenuStrip = TXDTreeMenu
		TXDTree.AllowDrop = true
		TXDTree.BackColor = (DotNetClass "System.Drawing.SystemColors").InactiveBorder
		
		
		
		
		dotnet.addEventHandler TXDTree "Click" dispatchTreeClick
		dotnet.addEventHandler TXDTree "BeforeLabelEdit" dispatchTreePreLabelEdit
		dotnet.addEventHandler TXDTree "AfterLabelEdit" dispatchTreePostLabelEdit
		dotnet.addEventHandler TXDTree "MouseDown" dispatchTreeMouseDown
		dotnet.addEventHandler TXDTree "MouseMove" dispatchTreeMouseMove
		dotNet.addEventHandler TXDTree "DragOver" dispatchTreeDragOver
		dotNet.addEventHandler TXDTree "DragDrop" dispatchTreeDragDrop
		
		textureLabel = RS_dotNetUI.Label "textureLabel" text:(toUpper " Total Memory:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
		textureLabel.forecolor = blackText
		isolateCheckBox = RS_dotNetUI.checkBox "isolateCheckBox" text:("Isolate on Select") \
								textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleLeft \
								dockStyle:RS_dotNetPreset.DS_Fill
		isolateCheckBox.forecolor = blackText
		
		dotnet.addEventHandler isolateCheckBox "click" dispatchIsolateChecked
		
		optimiseLabel = RS_dotNetUI.Label "optimiseLabel" text:(" Optimisation") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
		optimiseLabel.forecolor = blackText
		
		memoryLimitLabel = RS_dotNetUI.Label "memoryLimitLabel" text:(" Memory Limit (K):") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
		memoryLimitLabel.forecolor = blackText
		--memoryLimitLabel.enabled = false
		memoryLimitNumeric = RS_dotNetUI.Numeric "memoryLimitNumeric" value:6000 range:#(40000, 0, 1, 0) dockStyle:RS_dotNetPreset.DS_Fill
		memoryLimitNumeric.padding = (RS_dotNetObject.paddingObject 0)
		memoryLimitNumeric.margin = (RS_dotNetObject.paddingObject 0)
		
		distanceLimitLabel = RS_dotNetUI.Label "distanceLimitLabel" text:(" Distance Limit:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
												
		distanceLimitLabel.forecolor = blackText
		
		distanceLimitNumeric = RS_dotNetUI.Numeric "distanceLimitNumeric" value:1000.0 range:#(100000.0, 0.0, 0.1, 1) dockStyle:RS_dotNetPreset.DS_Fill
		distanceLimitNumeric.padding = (RS_dotNetObject.paddingObject 0)
		distanceLimitNumeric.margin = (RS_dotNetObject.paddingObject 0)
		
		LODThresholdLabel = RS_dotNetUI.Label "LODThresholdLabel" text:(" LOD Threshold:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill forecolor:blackText
		LODThresholdLabel.forecolor = blackText
		
		LODThresholdNumeric = RS_dotNetUI.Numeric "LODThresholdNumeric" value:20 range:#(1000.0, 0.0, 1, 0) dockStyle:RS_dotNetPreset.DS_Fill
		LODThresholdNumeric.padding = (RS_dotNetObject.paddingObject 0)
		LODThresholdNumeric.margin = (RS_dotNetObject.paddingObject 0)
		
		prefixLabel = RS_dotNetUI.Label "prefixLabel" text:("TXD Name Prefix:") textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
													dockStyle:RS_dotNetPreset.DS_Fill forecolor:blackText
		prefixLabel.forecolor = blackText
		
		preFixTextBox = RS_dotNetUI.textBox "preFixTextBox" borderStyle:RS_dotNetPreset.BS_Fixed3D dockStyle:RS_dotNetPreset.DS_Fill
		preFixTextBox.margin = (RS_dotNetObject.paddingObject 2)
		preFixTextBox.MaxLength = 14
		
		packOptionsButton = RS_dotNetUI.Button "packOptionsButton" text:("Pack Options") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		packOptionsButton.forecolor = blackText
		dotnet.addEventHandler packOptionsButton "click" dispatchPackOptionsButtonClick
		
		optimiseMapFileButton = RS_dotNetUI.Button "optimiseMapFileButton" text:("Run Full Pack") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		optimiseMapFileButton.forecolor = blackText
		dotnet.addEventHandler optimiseMapFileButton "click" dispatchOptimiseMapFileButtonClick
		
		optimiseTextureButton = RS_dotNetUI.Button "optimiseTextureButton" text:("Pack By Texture") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		optimiseTextureButton.forecolor = blackText
		dotnet.addEventHandler optimiseTextureButton "click" dispatchOptimiseTextureButtonClick
		
		optimiseTextureLODButton = RS_dotNetUI.Button "optimiseTextureLODButton" text:("Pack By Textures\LOD Dist") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		optimiseTextureLODButton.forecolor = blackText
		optimiseTextureLODButton.enabled = false
		dotnet.addEventHandler optimiseTextureLODButton "click" dispatchOptimiseTextureLODButtonClick
		
		optimiseMemoryButton = RS_dotNetUI.Button "optimiseMemoryButton" text:("Pack TXDs By Memory") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		optimiseMemoryButton.forecolor = blackText
		optimiseMemoryButton.enabled = false
		dotnet.addEventHandler optimiseMemoryButton "click" dispatchOptimiseMemoryButtonClick
		
		packUniqueButton = RS_dotNetUI.Button "packUniqueButton" text:("Pack Unique Object TXDs") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		packUniqueButton.forecolor = blackText
		dotnet.addEventHandler packUniqueButton "click" dispatchPackUniqueButtonClick
		
		outputToFileButton = RS_dotNetUI.Button "outputToFileButton" text:("Output TXDs to File") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		outputToFileButton.forecolor = blackText
		dotnet.addEventHandler outputToFileButton "click" dispatchOutputToFileButtonClick
		
		viewTable = RS_dotNetUI.tableLayout "viewTable" text:"viewTable" collumns:#((dataPair type:"Percent" value:50), (dataPair type:"Percent" value:50)) \
															dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
		viewTable.BackColor = RS_dotNetPreset.controlColour_Medium
		
		viewTable.RowCount = 14
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "percent" 50)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		viewTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
		
		viewTable.Controls.Add treeLabel 0 0
		viewTable.Controls.Add TXDTree 0 1
		viewTable.Controls.Add textureLabel 0 2
		viewTable.Controls.Add isolateCheckBox 0 3
		viewTable.Controls.Add optimiseLabel 0 4
		viewTable.Controls.Add memoryLimitLabel 0 5
		viewTable.Controls.Add memoryLimitNumeric 1 5
		viewTable.Controls.Add distanceLimitLabel 0 6
		viewTable.Controls.Add distanceLimitNumeric 1 6
		viewTable.Controls.Add LODThresholdLabel 0 7
		viewTable.Controls.Add LODThresholdNumeric 1 7
		viewTable.Controls.Add prefixLabel 0 8
		viewTable.Controls.Add preFixTextBox 1 8
		viewTable.Controls.Add packOptionsButton 0 9
		viewTable.Controls.Add optimiseMapFileButton 0 10
		viewTable.Controls.Add optimiseTextureButton 0 11
		viewTable.Controls.Add optimiseTextureLODButton 1 11
		viewTable.Controls.Add optimiseMemoryButton 0 12
		viewTable.Controls.Add packUniqueButton 1 12
		viewTable.Controls.Add outputToFileButton 0 13
		
		viewTable.SetColumnSpan treeLabel 2
		viewTable.SetColumnSpan TXDTree 2
		viewTable.SetColumnSpan optimiseLabel 2
		viewTable.SetColumnSpan packOptionsButton 2
		viewTable.SetColumnSpan optimiseMapFileButton 2
		viewTable.SetColumnSpan outputToFileButton 2
		
		preFixTextBox.text = (getFilenameFile maxFilename)
		
		createTXDs()
		gatherTXDLinks()
		
		progressStart "Creating Tree Entries..."
		
		local totalMemory = 0.0
		
		-- get the total memory for the TXDs in the scene
		for i = 1 to TXDArray.count do
		(
			TXDArray[i].toTreeView TXDTree TXDArray[i]
			
			totalMemory += TXDArray[i].memory + TXDArray[i].uniqueMemory
			
			progressUpdate (i as float / TXDArray.count * 100.0)
		)
		
		lastTotal = totalMemory
		
		textureLabel.Text = toUpper " Total Memory: " + totalMemory as string + "K"
		
		progressEnd()
		
		viewTable
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchOnFormClosing() Dispatches formClosing() Called when the user closes TXD Ops 2.0
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchOnFormClosing s e =
	(
		RSL_TXDOps.formClosing s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- formClosing() Closes any open dialogs and removes callbacks
	---------------------------------------------------------------------------------------------------------------------------------------
	fn formClosing s e =
	(
		try
		(
			RSL_TXDOps.errorForm.Close()
		)
		catch()
		try
		(
			RSL_TXDOps.exportParentOps.exportParentForm.Close()
		)
		catch()
		try
		(
			RSL_TXDOps.CSVFuncs.csvForm.close()
		)
		catch()
		try
		(
			RSL_TXDOps.logForm.Close()
		)
		catch()
		try
		(
			RSL_TXDOps.packOptionsForm.Close()
		)
		catch()
		
		delete (for object in rootNode.children where (classOf object) == TXDCloudManip collect object)
		callbacks.removeScripts id:#RSL_TXDOps_CallBacks
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchModeChanged() Dispatches modeChanged() Called when the user clicks any of the three mode check buttons
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchModeChanged s e =
	(
		RSL_TXDOps.modeChanged s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- modeChanged() Depending on which mode has been checked, un-checks the other buttons and creates the correct dialog
	---------------------------------------------------------------------------------------------------------------------------------------
	fn modeChanged s e =
	(
		-- dispose of the current tool if it exists
		if currentTool != undefined then currentTool.Dispose()
		
		if s.Checked then
		(
			case s.name of
			(
				default:print s.name
				"viewMode":
				(
					CSVFuncs = undefined
					
					findMode.checked = false
					
					currentTool = createView()
					
					mainTable.controls.add currentTool 0 1
					
					TXDOpsForm.height = 768
				)
				/*  --DEPRECATED
				"findMode":
				(
					CSVFuncs = undefined
					TXDFuncs = undefined
					
					viewMode.checked = false
					
					currentTool = createFind()
					
					mainTable.controls.add currentTool 0 1
					
					TXDOpsForm.height = 768
				)
				*/ --DEPRECATED
			)
		)
		else
		(
			TXDOpsForm.height = 58
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createForm() Creates teh main form when the script is run
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createForm =
	(
		rsMapLevel = ""
		local maps = RsMapGetMapContainers()
		if maps[1] != undefined do 
		(
			RsMapSetupGlobals maps[1]
		)
		
		if rsMapLevel != undefined then
		(
			gc()
			clearListener()
			
			delete (for object in rootNode.children where (classOf object) == TXDCloudManip collect object)
			
			-- Debug lod, un-comment this to get the log displayed
-- 			createLog()
			
-- 			--Get the max handle pointer.
-- 			local maxHandlePointer=(Windows.GetMAXHWND())

-- 			--Convert the HWND handle of Max to a dotNet system pointer
-- 			local sysPointer = DotNetObject "System.IntPtr" maxHandlePointer

-- 			--Create a dotNet wrapper containing the maxHWND
-- 			local maxHwnd = DotNetObject "MaxCustomControls.Win32HandleWrapper" sysPointer
			
			TXDOpsForm = RS_dotNetUI.maxForm "TXDOpsForm" text:"R* TXD Ops V2.1" size:[324,58] min:[128,58] borderStyle:RS_dotNetPreset.FB_SizableToolWindow
			TXDOpsForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
			TXDOpsForm.Location = dotnetobject "System.Drawing.Point" 200 200
			dotnet.addEventHandler TXDOpsForm "FormClosing" dispatchOnFormClosing
			
			viewMode = RS_dotNetUI.checkBox "viewMode" text:("View/Edit") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill
			viewMode.checked = false
			viewMode.ForeColor = blackText
-- 			viewMode.BackColor = RS_dotNetPreset.controlColour_Light
			dotNet.addEventHandler viewMode "CheckedChanged" dispatchModeChanged
			
			/*
			parentiseMode = RS_dotNetUI.checkBox "parentiseMode" text:("Parentise") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill
			parentiseMode.checked = false
			parentiseMode.ForeColor = blackText
-- 			parentiseMode.BackColor = RS_dotNetPreset.controlColour_Light
			dotNet.addEventHandler parentiseMode "CheckedChanged" dispatchModeChanged
			*/
			
			findMode = RS_dotNetUI.checkBox "findMode" text:("Find") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill
			findMode.checked = false
			findMode.ForeColor = blackText
-- 			findMode.BackColor = RS_dotNetPreset.controlColour_Light
			dotNet.addEventHandler findMode "CheckedChanged" dispatchModeChanged
			
			modeTable = RS_dotNetUI.tableLayout "modeTable" text:"modeTable" collumns:#((dataPair type:"Percent" value:50), (dataPair type:"Percent" value:50)) \
																dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
			modeTable.BackColor = RS_dotNetPreset.controlColour_dark
			
			modeTable.RowCount = 1
			modeTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
			
			modeTable.Controls.Add viewMode 0 0
			--modeTable.Controls.Add findMode 1 0
			
			mainTable = RS_dotNetUI.tableLayout "mainTable" text:"mainTable" collumns:#((dataPair type:"Percent" value:50)) \
																dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
			mainTable.BackColor = RS_dotNetPreset.controlColour_Medium
			
			mainTable.RowCount = 2
			mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 24)
			mainTable.RowStyles.add (RS_dotNetObject.RowStyleObject "percent" 50)
			
			mainTable.Controls.Add modeTable 0 0
			
			TXDOpsForm.controls.add mainTable
			
-- 			TXDOpsForm.show (maxHwnd)
			TXDOpsForm.showModeless()
			
			TXDOpsForm
			
			--check for perforce connection and prompt for password if we're not
			if gRsPerforce.connected != true then gRsPerforce.getPerforcePassword()
		)
		else
		(
			
			local errorString = ""
			
			if maxFilename == "" then
			(
				errorString = ". It is an unsaved max file.\n\nMake sure you save it in the correct directory structure and then run the tool again."
			)
			else
			(
				errorString = ". It is not saved in a valid map directory.\n\nIf you believe it is a valid level, make sure it's saved in the correct directory structure and then run the tool again."
			)
			
			messageBox ("This max file does not appear to be in a valid level" + errorString) title:"Error..."
			
		)
	)
)

-- close the opened version of TXD Ops and any sub dialogs
if RSL_TXDOps != undefined then
(
	try
	(
		RSL_TXDOps.TXDOpsForm.close()
	)
	catch()
	try
	(
		RSL_TXDOps.errorForm.Close()
	)
	catch()
	try
	(
		RSL_TXDOpsExport.exportParentForm.Close()
	)
	catch()
	try
	(
		RSL_TXDOps.CSVFuncs.csvForm.close()
	)
	catch()
	try
	(
		RSL_TXDOps.logForm.Close()
	)
	catch()
	try
	(
		RSL_TXDOps.packOptionsForm.Close()
	)
	catch()
)

RSL_TXDOps = RSL_TXDOperations()
RSL_TXDOps.createForm()

