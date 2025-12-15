

if RsMapSetupGlobals == undefined then
(
	fileIn "pipeline/export/maps/globals.ms"
)

-- dotNet class shortcuts script
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_dotNetClasses.ms")
-- dotNet UI functions script
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_dotNetUIOps.ms")

filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/helpers/RSL_GameModeFileCreatorStructs.ms")

global RSL_GameModeFileOps

struct RSL_GameModeFileCreator
(
	---------------------------------------------------------------------------------------------------------------------------------------
	-- Struct variables
	---------------------------------------------------------------------------------------------------------------------------------------
	
	dictionariesPath = project.art + "//localDB//Dictionaries//",
	thumbsPath = project.art + "//localDB//Thumbs_props//",
	missingImage = thumbsPath + "MissingDefult.bmp",
	
	
	ixdDontExport = getAttrIndex "Gta Object" "Dont Export",
	
	xRefIcon = RsConfigGetWildWestDir()+"/script/max/rockstar_london/images/gmXrefIcon.png",
	xRefIconDontExport = RsConfigGetWildWestDir()+"/script/max/rockstar_london/images/gmXrefIconDontExport.png",
	xRefIconSwap = RsConfigGetWildWestDir()+"/script/max/rockstar_london/images/gmXrefIconSwap.png",
	
	geomIcon = RsConfigGetWildWestDir()+"/script/max/rockstar_london/images/gmGeomIcon.png",
	geomIconDontExport = RsConfigGetWildWestDir()+"/script/max/rockstar_london/images/gmGeomIconDontExport.png",
	
	gameModeArray = #("Turf", "Bomb", "Siege", "Pick up"),
	postFixArray = #("tf", "bm", "sg", "pu"),
	
	currentMode = RSL_GameMode mode:"tf",
	
	lastMode = 0,
	lastFilter = "None",
	lastSelect = "None",
	
	swappedListView,
	
	dictionaryArray = #(),
	propNameArray = #(),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- UI variables
	---------------------------------------------------------------------------------------------------------------------------------------
	gameModeForm,
	sceneListView,
	sceneListRickClick,sceneAddMenu,sceneDeathMatch,sceneObjective,sceneDestroyed,sceneBoth,
	toolStripFilterCombo,
	toolStripSelectCombo,
	
	toolStripModeCombo,
	mapNameTextBox,
	objDestSplitContainer,
	deathmatchListView,
	objectiveListView,
	destroyedListView,
	modeListRickClick,swapSelected,revertSelected,removeSelected,
	saveObjectiveButton,saveDestroyedButton,saveAllButton,
	
	swapForm,
	swapListView,
	swapThumb,
	okButton,cancelButton,
	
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
	-- addSceneItem()
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn addSceneItem object =
	(
		if (getAttrClass object) == "Gta Object" then
		(
			local imageIndex = 0
			
			if (classOf object) == XRefObject then
			(
				if object.name == object.objectName then
				(
					object.name = uniqueName object.objectName
				)
				
				if not (getAttr object ixdDontExport) then
				(
					imageIndex = 2
				)
				else
				(
					imageIndex = 3
				)
			)
			
			local newItem = dotNetObject "ListViewItem" object.name
			newItem.tag = dotNetMXSValue object
			newItem.ImageIndex = imageIndex
			
			sceneListView.items.add newItem
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- addModeItem()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn addModeItem listView modeObject =
	(
		local newItem = dotNetObject "ListViewItem" modeObject.name
		newItem.tag = dotNetMXSValue modeObject
		
		if not (getAttr modeObject.node ixdDontExport) then
		(
			newItem.ImageIndex = 2
		)
		else
		(
			newItem.ImageIndex = 3
		)
		
		listView.items.add newItem
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- SelectionChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn SelectionChanged =
	(
		local objectArray = selection as Array
		
		for i = 0 to sceneListView.items.count - 1 do 
		(
			local item = sceneListView.items.item[i]
			item.selected = (findItem objectArray item.tag.value) > 0
			
			if item.selected then item.EnsureVisible()
		)
		
		for i = 0 to deathmatchListView.items.count - 1 do 
		(
			local item = deathmatchListView.items.item[i]
			item.selected = (findItem objectArray item.tag.value.node) > 0 or (findItem objectArray item.tag.value.oldNode) > 0
			
			if item.selected then item.EnsureVisible()
		)
		
		for i = 0 to objectiveListView.items.count - 1 do 
		(
			local item = objectiveListView.items.item[i]
			item.selected = (findItem objectArray item.tag.value.node) > 0 or (findItem objectArray item.tag.value.oldNode) > 0
			
			if item.selected then item.EnsureVisible()
		)
		
		for i = 0 to destroyedListView.items.count - 1 do 
		(
			local item = destroyedListView.items.item[i]
			item.selected = (findItem objectArray item.tag.value.node) > 0 or (findItem objectArray item.tag.value.oldNode) > 0
			
			if item.selected then item.EnsureVisible()
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- setupMode()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn setupMode =
	(
		deathmatchListView.items.clear()
		objectiveListView.items.clear()
		destroyedListView.items.clear()
		
		objDestSplitContainer.Panel2Collapsed = not currentMode.hasDestroyed
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findItemByObject()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findItemByObject listView object =
	(
		local result = -1
		
		for i = 0 to listView.items.count - 1 do 
		(
			local item = listView.items.item[i]
			
			if item.tag.value.contains object then
			(
				result = i
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getDictionaries()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getDictionaries =
	(
		dictionaryArray = #()
		
		local xmlFiles = getFiles (dictionariesPath + rsMapLevel + "//*.xml")
		
		for entry in xmlFiles do 
		(
			append dictionaryArray (DataPair name:(getFilenameFile entry) file:entry)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getDictionaries()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getPropsFromXml xml =
	(
		local result = #()
		
		local xmlStruct = XmlDocument()
		xmlStruct.init()
		xmlStruct.load xml
		
		local maxFile = xmlStruct.document.DocumentElement.Attributes.Item[0].value
		
		propNameArray = (getMAXFileObjectNames maxFile quiet:true)
		
		for i = 0 to xmlStruct.document.DocumentElement.ChildNodes.Count - 1 do
		(
			local currentNode = xmlStruct.document.DocumentElement.ChildNodes.Item[i]
			
			append result (DataPair name:currentNode.Attributes.Item[0].value maxFile:maxFile)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getDictionaries()
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn addDictItem data =
	(
		local newItem = dotNetObject "ListViewItem" data.name
		newItem.tag = dotNetMXSValue data
		
		if (findItem propNameArray data.name) > 0 then
		(
			newItem.ImageIndex = 0
		)
		else
		(
			newItem.ImageIndex = 1
		)
		
		swapListView.items.add newItem
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- loadThumbnail()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn loadThumbnail item =
	(
		local file = thumbsPath + rsMapLevel + "//" + item.name + ".bmp"
		
		if (doesFileExist file) then
		(
			swapThumb.load file
		)
		else
		(
			swapThumb.load missingImage
		)
	),
	
	
	
	
	
	
	---------------------------------------------------------------------------------------------------------------------------------------
	--
	-- UI FUNCTIONS
	--
	---------------------------------------------------------------------------------------------------------------------------------------
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchSwapClosing()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchSwapClosing s e =
	(
		RSL_GameModeFileOps.swapClosing s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- swapClosing()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn swapClosing s e =
	(
		gameModeForm.enabled = true
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchDictChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchDictChanged s e =
	(
		RSL_GameModeFileOps.dictChanged s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dictChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dictChanged s e =
	(
		swapListView.items.clear()
		
		addDictItem (getPropsFromXml dictionaryArray[s.selectedIndex + 1].file)
		swapListView.AutoResizeColumns (dotNetClass "ColumnHeaderAutoResizeStyle").HeaderSize
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchSwapListViewClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchSwapListViewClick s e =
	(
		RSL_GameModeFileOps.swapListViewClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- swapListViewClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn swapListViewClick s e =
	(
		if s.selectedItems.count == 1 then
		(
			loadThumbnail s.selectedItems.item[0].tag.value
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- swapListViewClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchOkClick s e =
	(
		RSL_GameModeFileOps.okClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- swapListViewClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn okClick s e =
	(
		if swapListView.selectedItems.count == 1 then
		(
			local swapItem = swapListView.selectedItems.item[0]
			local data = swapItem.tag.value
			
			if swapItem.ImageIndex == 0 then
			(
				for i = 0 to swappedListView.selectedItems.count - 1 do 
				(
					local item = swappedListView.selectedItems.item[i]
					item.ImageIndex = 4
					
					local newNode = RSL_gameModeObject name:data.name objectName:data.name file:data.maxFile
					
					item.tag.value.swap newNode
-- 					item.tag.value.toString()
					item.text = item.tag.value.name + " <> " + item.tag.value.oldName
					
					swapForm.close()
				)
			)
			else
			(
				messageBox "The selected prop cannot be found in the max file." title:"Error..."
			)
		)
		else
		(
			messageBox "You must select a prop from the list." title:"Error..."
		)	
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- swapListViewClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchCancelClick s e =
	(
		RSL_GameModeFileOps.cancelClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- swapListViewClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn cancelClick s e =
	(
		swapForm.close()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createSwapForm()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createSwapForm =
	(
		gameModeForm.enabled = false
		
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
		
		swapForm = RS_dotNetUI.form "swapForm" text:"Prop Swapper" size:[320,768] min:[320,64] max:[320, 2048] borderStyle:RS_dotNetPreset.FB_SizableToolWindow
		swapForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		dotnet.addEventHandler swapForm "FormClosing" dispatchSwapClosing
		dotnet.addEventHandler swapForm "Enter" disableAccelerators
		
		toolStripDictLabel = dotNetObject "ToolStripLabel"
		toolStripDictLabel.Text = "Filter:"
		toolStripDictLabel.backColor = RS_dotNetClass.systemColourClass.control
		
		toolStripDictCombo = RS_dotNetUI.ToolStripCombo "toolStripDictCombo" text:dictionaryArray[1].name
		toolStripDictCombo.FlatStyle = RS_dotNetPreset.FS_System
		toolStripDictCombo.AutoSize = false
		toolStripDictCombo.width = 128
		toolStripDictCombo.Items.AddRange (for d in dictionaryArray collect d.name)
		toolStripDictCombo.Alignment = (dotNetClass "System.Windows.Forms.ToolStripItemAlignment").Right
		dotnet.addEventHandler toolStripDictCombo "SelectedIndexChanged" dispatchDictChanged
		
		dictToolStrip = RS_dotNetUI.ToolStrip "filterToolStrip" dockStyle:RS_dotNetPreset.DS_Fill
		dictToolStrip.GripStyle = (dotNetClass "System.Windows.Forms.ToolStripGripStyle").Hidden
		dictToolStrip.RenderMode = (dotNetClass "System.Windows.Forms.ToolStripRenderMode").Professional
		dictToolStrip.Items.AddRange #(toolStripDictLabel, toolStripDictCombo)
		
		swapListView = RS_dotNetUI.listView "sceneListView" dockStyle:RS_dotNetPreset.DS_Fill
		swapListView.view = (dotNetClass "System.Windows.Forms.View").Details
		swapListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
		swapListView.HideSelection = false
		swapListView.scrollable = true
		swapListView.fullRowSelect = true
		swapListView.multiSelect = false
		swapListView.backColor = RS_dotNetPreset.controlColour_Medium
		dotnet.addEventHandler swapListView "SelectedIndexChanged" dispatchSwapListViewClick
		
		local cDepth = dotNetClass "ColorDepth"
		local imageList = dotNetObject "System.Windows.Forms.ImageList"
		local largeImageSize = dotNetObject "System.Drawing.Size" 24 24
		
		imageList.imagesize = largeImageSize
		imageList.ColorDepth = cDepth.Depth32Bit
		
		imageList.images.Add (RS_dotNetObject.imageObject xRefIcon)
		imageList.images.Add (RS_dotNetObject.imageObject xRefIconDontExport)
		swapListView.smallImageList = imageList
		
		swapListView.Columns.Add "Name" -1
		
		swapThumb = RS_dotNetUI.pictureBox "swapThumb" dockStyle:RS_dotNetPreset.DS_Fill
		swapThumb.BackgroundImageLayout = (dotNetClass "System.Windows.Forms.ImageLayout").Stretch
		
		okButton = RS_dotNetUI.Button "okButton" text:("Ok") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler okButton "click" dispatchOkClick
		
		cancelButton = RS_dotNetUI.Button "cancelButton" text:("Cancel") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler cancelButton "click" dispatchCancelClick
		
		swapTable = RS_dotNetUI.tableLayout "viewTable" text:"swapTable" collumns:#((dataPair type:"Percent" value:50),(dataPair type:"Percent" value:50)) \
															rows:#((dataPair type:"Absolute" value:24),(dataPair type:"Percent" value:50),(dataPair type:"Absolute" value:200),(dataPair type:"Absolute" value:24)) \
															dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
-- 		swapTable.BackColor = RS_dotNetPreset.controlColour_Medium
		
		swapTable.Controls.Add dictToolStrip 0 0
		swapTable.Controls.Add swapListView 0 1
		swapTable.Controls.Add swapThumb 0 2
		swapTable.Controls.Add okButton 0 3
		swapTable.Controls.Add cancelButton 1 3
		
		swapTable.setColumnSpan dictToolStrip 2
		swapTable.setColumnSpan swapListView 2
		swapTable.setColumnSpan swapThumb 2
		
		swapForm.controls.add swapTable
		
		addDictItem (getPropsFromXml dictionaryArray[1].file)
		swapListView.AutoResizeColumns (dotNetClass "ColumnHeaderAutoResizeStyle").HeaderSize
		
		swapForm.show maxHwnd
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchOnFormClosing() Dispatches onFormClosing() Called when the user closes collision ops
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchOnFormClosing s e =
	(
		RSL_GameModeFileOps.onFormClosing s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- onFormClosing() Called when the form is closed
	---------------------------------------------------------------------------------------------------------------------------------------
	fn onFormClosing s e =
	(
		try (RSL_GameModeFileOps.swapForm.close()) catch()
		
		callbacks.removeScripts id:#RSL_GameModeFileOps_CallBacks
		
		local dgc = dotNetClass "system.gc"
		dgc.collect()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchSceneListMenuOpening()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchSceneListMenuOpening s e =
	(
		RSL_GameModeFileOps.sceneListMenuOpening s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- sceneListMenuOpening()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn sceneListMenuOpening s e =
	(
		sceneDestroyed.enabled = not objDestSplitContainer.Panel2Collapsed
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchAddToListClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchAddToListClick s e =
	(
		RSL_GameModeFileOps.addToListClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- addToListClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn addToListClick s e =
	(
		local okToContinue = true
		
		for i = 0 to sceneListView.selectedItems.count - 1 do
		(
			local item = sceneListView.selectedItems.item[i]
			
			if item.ImageIndex == 3 then
			(
				okToContinue = false
			)
		)
		
		if not okToContinue then
		(
			okToContinue = queryBox "One of the selected items is currently set to Don't Export.\nAre you sure you want to add these?" title:"Warning..."
		)
		
		if okToContinue then
		(
			for i = 0 to sceneListView.selectedItems.count - 1 do
			(
				local item = sceneListView.selectedItems.item[i]
				
				if (classOf item.tag.value) == XrefObject then
				(
					
					if s.name == "sceneDeathMatch" or s.name == "sceneBoth" then
					(
						if (findItemByObject deathmatchListView item.tag.value) == -1 then
						(
							local newModeObject = RSL_gameModeObject node:item.tag.value
							newModeObject.initialise()
							
							addModeItem deathmatchListView newModeObject
							
							append currentMode.deathMatchArray newModeObject
							currentMode.modified = true
						)
					)
					
					if s.name == "sceneObjective" or s.name == "sceneBoth" then
					(
						if (findItemByObject objectiveListView item.tag.value) == -1 then
						(
							local newModeObject = RSL_gameModeObject node:item.tag.value
							newModeObject.initialise()
							
							addModeItem objectiveListView newModeObject
							
							append currentMode.objectiveArray newModeObject
							currentMode.modified = true
						)
					)
					
					if not objDestSplitContainer.Panel2Collapsed then
					(
						if s.name == "sceneDestroyed" or s.name == "sceneBoth" then
						(
							if (findItemByObject destroyedListView item.tag.value) == -1 then
							(
								local newModeObject = RSL_gameModeObject node:item.tag.value
								newModeObject.initialise()
								
								addModeItem destroyedListView newModeObject
								
								append currentMode.destroyedArray newModeObject
								currentMode.modified = true
							)
						)
					)
				)
			)
			
			deathmatchListView.AutoResizeColumns (dotNetClass "ColumnHeaderAutoResizeStyle").HeaderSize
			objectiveListView.AutoResizeColumns (dotNetClass "ColumnHeaderAutoResizeStyle").HeaderSize
			destroyedListView.AutoResizeColumns (dotNetClass "ColumnHeaderAutoResizeStyle").HeaderSize
			
			saveObjectiveButton.enabled = objectiveListView.Items.count > 0
			saveDestroyedButton.enabled = destroyedListView.Items.count > 0
			
			currentMode.modified = objectiveListView.Items.count > 0 or destroyedListView.Items.count > 0
			saveAllButton.enabled = currentMode.modified and mapNameTextBox.text != "CHANGEME" and mapNameTextBox.text != (getFilenameFile maxFilename)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchSceneListViewClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchListViewClick s e =
	(
		RSL_GameModeFileOps.ListViewClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- ListViewClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn ListViewClick s e =
	(
		if toolStripSelectCombo.text == "Scene to ListView" then
		(
			local objectArray = #()
			
			case s.name of
			(
				default:
				(
					for i = 0 to s.selectedItems.count - 1 do 
					(
						local item = s.selectedItems.item[i]
						local modeObject = item.tag.value
						
						if (isValidNode modeObject.oldNode) then
						(
							append objectArray modeObject.oldNode
						)
						else
						(
							if (isValidNode modeObject.node) then
							(
								append objectArray modeObject.node
							)
						)
					)
				)
				"sceneListView":
				(
					objectArray = for i = 0 to s.selectedItems.count - 1 collect s.selectedItems.item[i].tag.value
				)
			)
			
			select objectArray
			max zoomext sel
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchSceneFilterChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchSceneFilterChanged s e =
	(
		RSL_GameModeFileOps.sceneFilterChanged s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- sceneFilterChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn sceneFilterChanged s e =
	(
		if s.text != lastFilter then
		(
			sceneListView.items.clear()
			
			case s.text of
			(
				"None":
				(
					addSceneItem geometry
				)
				"Geometry":
				(
					addSceneItem (for object in geometry where (classOf object) != XRefObject collect object)
				)
				"Xrefs":
				(
					addSceneItem (for object in geometry where (classOf object) == XRefObject collect object)
				)
			)
			
			lastFilter = s.text
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchSceneSelectChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchSceneSelectChanged s e =
	(
		RSL_GameModeFileOps.sceneSelectChanged s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- sceneSelectChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn sceneSelectChanged s e =
	(
		if s.text != lastSelect then
		(
			case s.text of
			(
				"None":
				(
					callbacks.removeScripts id:#RSL_GameModeFileOps_CallBacks
				)
				"ListView to Scene":
				(
					local objectArray = selection as Array
					
					for i = 0 to sceneListView.items.count - 1 do 
					(
						local item = sceneListView.items.item[i]
						item.selected = (findItem objectArray item.tag.value) > 0
						
						if item.selected then item.EnsureVisible()
					)
					
					callbacks.addScript #selectionSetChanged "RSL_GameModeFileOps.SelectionChanged()" id:#RSL_GameModeFileOps_CallBacks
				)
				"Scene to ListView":
				(
					callbacks.removeScripts id:#RSL_GameModeFileOps_CallBacks
					
					local objectArray = #()
					
					for i = 0 to sceneListView.items.count - 1 do 
					(
						local item = sceneListView.items.item[i]
						
						if item.selected then
						(
							append objectArray item.tag.value
						)
					)
					
					select objectArray
					
					max zoomext sel
				)
			)
			
			lastSelect = s.text
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchGameModeChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchGameModeChanged s e =
	(
		RSL_GameModeFileOps.gameModeChanged s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- gameModeChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn gameModeChanged s e =
	(
		if lastMode != s.selectedIndex then
		(
			local okToContinue = true
			
			if currentMode != undefined and currentMode.modified then
			(
				if not currentMode.saved then
				(
					okToContinue = queryBox "You are about to change modes and you haven't saved.\nAre you sure?" title:"Warning..."
				)
			)
			
			if okToContinue then
			(
				currentMode = RSL_GameMode mode:postFixArray[findItem gameModeArray s.text]
				currentMode.initialise mapNameTextBox.text 
				
				setupMode()
				
				lastMode = s.selectedIndex
			)
			else
			(
				s.selectedIndex = lastMode
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchMapNameChangedClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchMapNameChangedClick s e =
	(
		RSL_GameModeFileOps.mapNameChangedClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- mapNameChangedClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn mapNameChangedClick s e =
	(
		currentMode.setFiles s.text
		
		saveAllButton.enabled = currentMode.modified and mapNameTextBox.text != "CHANGEME" and mapNameTextBox.text != (getFilenameFile maxFilename)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchSwapClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchSwapClick s e =
	(
		RSL_GameModeFileOps.swapClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- swapClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn swapClick s e =
	(
		getDictionaries()
		
		if dictionaryArray.count > 0 then
		(
			swappedListView = s.Owner.SourceControl
			createSwapForm()
		)
		else
		(
			messageBox "There are no dictionaries for this level." title:"Error..."
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchRevertClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchRevertClick s e =
	(
		RSL_GameModeFileOps.revertClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- revertClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn revertClick s e =
	(
		local listView = s.Owner.SourceControl
		
		if listView.selectedItems.count > 0 then
		(
			for i = 0 to listView.selectedItems.count - 1 do 
			(
				local item = listView.selectedItems.item[i]
				
				if item.tag.value.oldName != undefined then
				(
					item.tag.value.revert()
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchRemoveClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchRemoveClick s e =
	(
		RSL_GameModeFileOps.removeClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- removeClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn removeClick s e =
	(
		local listView = s.Owner.SourceControl
		
		if listView.selectedItems.count > 0 then
		(
			while listView.selectedItems.count > 0 do 
			(
				local index = listView.selectedItems.count - 1
				local modeObject = listView.selectedItems.item[index].tag.value
				
				currentMode.remove modeObject
				listView.items.remove listView.selectedItems.item[index]
			)
		)
		
		saveObjectiveButton.enabled = objectiveListView.Items.count > 0
		saveDestroyedButton.enabled = destroyedListView.Items.count > 0
		
		currentMode.modified = objectiveListView.Items.count > 0 or destroyedListView.Items.count > 0
		saveAllButton.enabled = currentMode.modified and mapNameTextBox.text != "CHANGEME" and mapNameTextBox.text != (getFilenameFile maxFilename)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchModeListMenuOpening()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchModeListMenuOpening s e =
	(
		RSL_GameModeFileOps.modeListMenuOpening s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- modeListMenuOpening()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn modeListMenuOpening s e =
	(
		local listView = s.SourceControl
		local revertEnabled = false
		
		for i = 0 to listView.selectedItems.count - 1 do 
		(
			local item = listView.selectedItems.item[i]
			
			if item.tag.value.oldNode != undefined then
			(
				revertEnabled = true
			)
		)
		
		swapSelected.enabled = (removeSelected.enabled = listView.selectedItems.count > 0) and not listView.name == "deathmatchListView"
		revertSelected.enabled = revertEnabled
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchSaveClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchDoubleClick s e =
	(
		RSL_GameModeFileOps.doubleClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- doubleClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn doubleClick s e =
	(
		if s.selectedItems.count == 1 then
		(
			local item = s.selectedItems.item[0]
			local modeObject = item.tag.value
			
			if (isValidNode modeObject.oldNode) then
			(
				select modeObject.oldNode
				
				max zoomext sel
			)
			else
			(
				if (isValidNode modeObject.node) then
				(
					select modeObject.node
					
					max zoomext sel
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchSaveClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchSaveClick s e =
	(
		RSL_GameModeFileOps.saveClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- saveClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn saveClick s e =
	(
		local okToContinue = queryBox "Objects in the deatchmatch list will be deleted from the scene.\nAre you sure you want to save?" title:"Warning..."
		
		if okToContinue then
		(
			currentMode.save()
			
			currentMode = RSL_GameMode mode:postFixArray[findItem gameModeArray toolStripModeCombo.text]
			currentMode.initialise mapNameTextBox.text
			setupMode()
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createForm() Creates the main form
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createForm =
	(
		RsMapSetupGlobals()
		
		if rsMapLevel != undefined then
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
			
			gameModeForm = RS_dotNetUI.form "gameModeForm" text:"R* MP Game Mode File Creator" size:[512,768] min:[212,64] borderStyle:RS_dotNetPreset.FB_SizableToolWindow
			gameModeForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
			dotnet.addEventHandler gameModeForm "FormClosing" dispatchOnFormClosing
			dotnet.addEventHandler gameModeForm "Enter" disableAccelerators 
			
			sceneLabel = RS_dotNetUI.Label "sceneLabel" text:" Scene Objects" textAlign:RS_dotNetPreset.CA_MiddleLeft \
								borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill 
			
			sceneDeathMatch = RS_dotNetUI.ToolStripMenuItem "sceneDeathMatch" text:"Deathmatch List"
			dotnet.addEventHandler sceneDeathMatch "Click" dispatchAddToListClick
			
			sceneObjective = RS_dotNetUI.ToolStripMenuItem "sceneObjective" text:"Objective List"
			dotnet.addEventHandler sceneObjective "Click" dispatchAddToListClick
			
			sceneDestroyed = RS_dotNetUI.ToolStripMenuItem "sceneDestroyed" text:"Destroyed List"
			dotnet.addEventHandler sceneDestroyed "Click" dispatchAddToListClick
			
			sceneBoth = RS_dotNetUI.ToolStripMenuItem "sceneBoth" text:"All"
			dotnet.addEventHandler sceneBoth "Click" dispatchAddToListClick
			
			sceneAddMenu = RS_dotNetUI.ToolStripMenuItem "sceneAddMenu" text:"Add to..."
			sceneAddMenu.DropDownItems.AddRange #(sceneDeathMatch, sceneObjective, sceneDestroyed, sceneBoth)
			
			sceneListRickClick = RS_dotNetUI.ContextMenuStrip "sceneListRickClick" items:#(sceneAddMenu)
			dotNet.addEventHandler sceneListRickClick "Opening" dispatchSceneListMenuOpening
			
			sceneListView = RS_dotNetUI.listView "sceneListView" dockStyle:RS_dotNetPreset.DS_Fill
			sceneListView.view = (dotNetClass "System.Windows.Forms.View").Details
			sceneListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
			sceneListView.HideSelection = false
			sceneListView.scrollable = true
			sceneListView.fullRowSelect = true
			sceneListView.multiSelect = true
			sceneListView.backColor = RS_dotNetPreset.controlColour_Medium
			sceneListView.ContextMenuStrip = sceneListRickClick
			dotnet.addEventHandler sceneListView "Click" dispatchListViewClick
			dotnet.addEventHandler sceneListView "Enter" disableAccelerators 
			
			local cDepth = dotNetClass "ColorDepth"
			local imageList = dotNetObject "System.Windows.Forms.ImageList"
			local largeImageSize = dotNetObject "System.Drawing.Size" 24 24
			
			imageList.imagesize = largeImageSize
			imageList.ColorDepth = cDepth.Depth32Bit
			
			imageList.images.Add (RS_dotNetObject.imageObject geomIcon)
			imageList.images.Add (RS_dotNetObject.imageObject geomIconDontExport)
			imageList.images.Add (RS_dotNetObject.imageObject xRefIcon)
			imageList.images.Add (RS_dotNetObject.imageObject xRefIconDontExport)
			imageList.images.Add (RS_dotNetObject.imageObject xRefIconSwap)
			
			sceneListView.smallImageList = imageList
			
			sceneListView.Columns.Add "Name" -1
			addSceneItem geometry
			
			sceneListView.AutoResizeColumns (dotNetClass "ColumnHeaderAutoResizeStyle").HeaderSize
			
			toolStripFilterLabel = dotNetObject "ToolStripLabel"
			toolStripFilterLabel.Text = "Filter:"
			toolStripFilterLabel.backColor = RS_dotNetClass.systemColourClass.control
			
			toolStripFilterCombo = RS_dotNetUI.ToolStripCombo "toolStripFilterCombo" text:"None"
			toolStripFilterCombo.FlatStyle = RS_dotNetPreset.FS_System
			toolStripFilterCombo.AutoSize = false
			toolStripFilterCombo.width = 120
			toolStripFilterCombo.Items.AddRange #("None", "Geometry", "Xrefs")
			toolStripFilterCombo.Alignment = (dotNetClass "System.Windows.Forms.ToolStripItemAlignment").Right
			dotnet.addEventHandler toolStripFilterCombo "SelectedIndexChanged" dispatchSceneFilterChanged
			dotnet.addEventHandler toolStripFilterCombo "Enter" disableAccelerators
			
			filterToolStrip = RS_dotNetUI.ToolStrip "filterToolStrip" dockStyle:RS_dotNetPreset.DS_Fill
			filterToolStrip.GripStyle = (dotNetClass "System.Windows.Forms.ToolStripGripStyle").Hidden
			filterToolStrip.RenderMode = (dotNetClass "System.Windows.Forms.ToolStripRenderMode").Professional
			filterToolStrip.Items.AddRange #(toolStripFilterLabel, toolStripFilterCombo)
			
			toolStripSelectLabel = dotNetObject "ToolStripLabel"
			toolStripSelectLabel.Text = "Selection Synch:"
			toolStripSelectLabel.backColor = RS_dotNetClass.systemColourClass.control
			
			toolStripSelectCombo = RS_dotNetUI.ToolStripCombo "toolStripSelectCombo" text:"None"
			toolStripSelectCombo.FlatStyle = RS_dotNetPreset.FS_System
			toolStripSelectCombo.AutoSize = false
			toolStripSelectCombo.width = 120
			toolStripSelectCombo.Items.AddRange #("None", "ListView to Scene", "Scene to ListView")
			toolStripSelectCombo.Alignment = (dotNetClass "System.Windows.Forms.ToolStripItemAlignment").Right
			dotnet.addEventHandler toolStripSelectCombo "SelectedIndexChanged" dispatchSceneSelectChanged
			dotnet.addEventHandler toolStripSelectCombo "Enter" disableAccelerators
			
			selectToolStrip = RS_dotNetUI.ToolStrip "selectToolStrip" dockStyle:RS_dotNetPreset.DS_Fill
			selectToolStrip.GripStyle = (dotNetClass "System.Windows.Forms.ToolStripGripStyle").Hidden
			selectToolStrip.RenderMode = (dotNetClass "System.Windows.Forms.ToolStripRenderMode").Professional
			selectToolStrip.Items.AddRange #(toolStripSelectLabel, toolStripSelectCombo)
			
			sceneTableLayout = RS_dotNetUI.tableLayout "sceneTableLayout" collumns:#((dataPair type:"Percent" value:50)) \
										rows:#((dataPair type:"Absolute" value:24),(dataPair type:"Percent" value:50),(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24)) dockStyle:RS_dotNetPreset.DS_Fill
			
			sceneTableLayout.controls.add sceneLabel 0 0
			sceneTableLayout.controls.add sceneListView 0 1
			sceneTableLayout.controls.add filterToolStrip 0 2
			sceneTableLayout.controls.add selectToolStrip 0 3
			
			toolStripModeLabel = dotNetObject "ToolStripLabel"
			toolStripModeLabel.Text = "Game Mode:"
			toolStripModeLabel.backColor = RS_dotNetClass.systemColourClass.control
			
			toolStripModeCombo = RS_dotNetUI.ToolStripCombo "toolStripModeCombo" text:gameModeArray[1]
			toolStripModeCombo.FlatStyle = RS_dotNetPreset.FS_System
			toolStripModeCombo.AutoSize = false
			toolStripModeCombo.width = 120
			toolStripModeCombo.Alignment = (dotNetClass "System.Windows.Forms.ToolStripItemAlignment").Right
			toolStripModeCombo.Items.AddRange gameModeArray
			dotnet.addEventHandler toolStripModeCombo "SelectedIndexChanged" dispatchGameModeChanged
			dotnet.addEventHandler toolStripModeCombo "Enter" disableAccelerators
			
			modeToolStrip = RS_dotNetUI.ToolStrip "filterToolStrip" dockStyle:RS_dotNetPreset.DS_Fill
			modeToolStrip.GripStyle = (dotNetClass "System.Windows.Forms.ToolStripGripStyle").Hidden
			modeToolStrip.RenderMode = (dotNetClass "System.Windows.Forms.ToolStripRenderMode").Professional
			modeToolStrip.Items.AddRange #(toolStripModeLabel, toolStripModeCombo)
			
			mapNameLabel = RS_dotNetUI.Label "mapNameLabel" text:" Map Name:" textAlign:RS_dotNetPreset.CA_MiddleLeft \
								borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill 
			
			mapNameTextBox = RS_dotNetUI.textBox "mapNameTextBox" borderStyle:RS_dotNetPreset.BS_Fixed3D dockStyle:RS_dotNetPreset.DS_Fill
			mapNameTextBox.margin = (RS_dotNetObject.paddingObject 0)
			mapNameTextBox.MaxLength = 14
			mapNameTextBox.text = "CHANGEME" --(getFilenameFile maxFilename)
			dotnet.addEventHandler mapNameTextBox "TextChanged" dispatchMapNameChangedClick
			dotnet.addEventHandler mapNameTextBox "Enter" disableAccelerators
			
			swapSelected = RS_dotNetUI.ToolStripMenuItem "swapSelected" text:"Swap"
			dotnet.addEventHandler swapSelected "Click" dispatchSwapClick
			
			revertSelected = RS_dotNetUI.ToolStripMenuItem "revertSelected" text:"Revert"
			dotnet.addEventHandler revertSelected "Click" dispatchRevertClick
			
			removeSelected = RS_dotNetUI.ToolStripMenuItem "removeSelected" text:"Remove"
			dotnet.addEventHandler removeSelected "Click" dispatchRemoveClick
			
			modeListRickClick = RS_dotNetUI.ContextMenuStrip "modeListRickClick" items:#(swapSelected, revertSelected, (RS_dotNetUI.Separator()), removeSelected)
			dotNet.addEventHandler modeListRickClick "Opening" dispatchModeListMenuOpening
			
			deathMatchLabel = RS_dotNetUI.Label "deathMatchLabel" text:" Deathmatch Objects" textAlign:RS_dotNetPreset.CA_MiddleLeft \
								borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill 
			
			deathmatchListView = RS_dotNetUI.listView "deathmatchListView" dockStyle:RS_dotNetPreset.DS_Fill
			deathmatchListView.view = (dotNetClass "System.Windows.Forms.View").Details
			deathmatchListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
			deathmatchListView.HideSelection = false
			deathmatchListView.scrollable = true
			deathmatchListView.fullRowSelect = true
			deathmatchListView.multiSelect = true
			deathmatchListView.backColor = RS_dotNetPreset.controlColour_Medium
			deathmatchListView.ContextMenuStrip = modeListRickClick
			dotnet.addEventHandler deathmatchListView "Click" dispatchListViewClick
			dotnet.addEventHandler deathmatchListView "MouseDoubleClick" dispatchDoubleClick
			dotnet.addEventHandler deathmatchListView "Enter" disableAccelerators
			
			deathmatchListView.smallImageList = imageList
			deathmatchListView.Columns.Add "Name" -1
			deathmatchListView.AutoResizeColumns (dotNetClass "ColumnHeaderAutoResizeStyle").HeaderSize
			
			dmTableLayout = RS_dotNetUI.tableLayout "dmTableLayout" collumns:#((dataPair type:"Percent" value:50)) \
										rows:#((dataPair type:"Absolute" value:24),(dataPair type:"Percent" value:50)) dockStyle:RS_dotNetPreset.DS_Fill
			
			dmTableLayout.controls.add deathmatchLabel 0 0
			dmTableLayout.controls.add deathmatchListView 0 1
			
			objectiveLabel = RS_dotNetUI.Label "objectiveLabel" text:" Objective Objects" textAlign:RS_dotNetPreset.CA_MiddleLeft \
								borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill 
			
			objectiveListView = RS_dotNetUI.listView "objectiveListView" dockStyle:RS_dotNetPreset.DS_Fill
			objectiveListView.view = (dotNetClass "System.Windows.Forms.View").Details
			objectiveListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
			objectiveListView.HideSelection = false
			objectiveListView.scrollable = true
			objectiveListView.fullRowSelect = true
			objectiveListView.multiSelect = true
			objectiveListView.backColor = RS_dotNetPreset.controlColour_Medium
			objectiveListView.ContextMenuStrip = modeListRickClick
			dotnet.addEventHandler objectiveListView "Click" dispatchListViewClick
			dotnet.addEventHandler objectiveListView "MouseDoubleClick" dispatchDoubleClick
			dotnet.addEventHandler objectiveListView "Enter" disableAccelerators
			
			objectiveListView.smallImageList = imageList
			objectiveListView.Columns.Add "Name" -1
			objectiveListView.AutoResizeColumns (dotNetClass "ColumnHeaderAutoResizeStyle").HeaderSize
			
			objTableLayout = RS_dotNetUI.tableLayout "objTableLayout" collumns:#((dataPair type:"Percent" value:50)) \
										rows:#((dataPair type:"Absolute" value:24),(dataPair type:"Percent" value:50)) dockStyle:RS_dotNetPreset.DS_Fill
			
			objTableLayout.controls.add objectiveLabel 0 0
			objTableLayout.controls.add objectiveListView 0 1
			
			destroyedLabel = RS_dotNetUI.Label "destroyedLabel" text:" Destroyed Objects" textAlign:RS_dotNetPreset.CA_MiddleLeft \
								borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill 
			
			destroyedListView = RS_dotNetUI.listView "destroyedListView" dockStyle:RS_dotNetPreset.DS_Fill
			destroyedListView.view = (dotNetClass "System.Windows.Forms.View").Details
			destroyedListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
			destroyedListView.HideSelection = false
			destroyedListView.scrollable = true
			destroyedListView.fullRowSelect = true
			destroyedListView.multiSelect = true
			destroyedListView.backColor = RS_dotNetPreset.controlColour_Medium
			destroyedListView.ContextMenuStrip = modeListRickClick
			dotnet.addEventHandler destroyedListView "Click" dispatchListViewClick
			dotnet.addEventHandler objectiveListView "MouseDoubleClick" dispatchDoubleClick
			dotnet.addEventHandler objectiveListView "Enter" disableAccelerators
			
			destroyedListView.smallImageList = imageList
			destroyedListView.Columns.Add "Name" -1
			destroyedListView.AutoResizeColumns (dotNetClass "ColumnHeaderAutoResizeStyle").HeaderSize
			
			destTableLayout = RS_dotNetUI.tableLayout "destTableLayout" collumns:#((dataPair type:"Percent" value:50)) \
										rows:#((dataPair type:"Absolute" value:24),(dataPair type:"Percent" value:50)) dockStyle:RS_dotNetPreset.DS_Fill
			
			destTableLayout.controls.add destroyedLabel 0 0
			destTableLayout.controls.add destroyedListView 0 1
			
			objDestSplitContainer = RS_dotNetUI.SplitContainer "objDestSplitContainer" borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill 
			
			objDestSplitContainer.Panel1.Controls.Add objTableLayout
			objDestSplitContainer.Panel2.Controls.Add destTableLayout
			
			modeSplitContainer = RS_dotNetUI.SplitContainer "modeSplitContainer" borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill 
			
			modeSplitContainer.Panel1.Controls.Add dmTableLayout
			modeSplitContainer.Panel2.Controls.Add objDestSplitContainer
			
			saveObjectiveButton = RS_dotNetUI.Button "saveObjective" text:("Save Objective") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 0)
			saveObjectiveButton.enabled = false
			dotnet.addEventHandler saveObjectiveButton "click" dispatchSaveClick
			
			saveDestroyedButton = RS_dotNetUI.Button "saveDestroyed" text:("Save Destroyed") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 0)
			saveDestroyedButton.enabled = false
			dotnet.addEventHandler saveDestroyedButton "click" dispatchSaveClick
			
			saveAllButton = RS_dotNetUI.Button "saveAll" text:("Save All") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 0)
			saveAllButton.enabled = false
			dotnet.addEventHandler saveAllButton "click" dispatchSaveClick
			
			modeTableLayout = RS_dotNetUI.tableLayout "modeTableLayout" collumns:#((dataPair type:"Percent" value:50),(dataPair type:"Percent" value:50)) \
										rows:#((dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24),(dataPair type:"Percent" value:50),(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24)) dockStyle:RS_dotNetPreset.DS_Fill
			
			modeTableLayout.controls.add modeToolStrip 0 0
			modeTableLayout.controls.add mapNameLabel 0 1
			modeTableLayout.controls.add mapNameTextBox 1 1
			modeTableLayout.controls.add modeSplitContainer 0 2
-- 			modeTableLayout.controls.add saveObjectiveButton 0 3
-- 			modeTableLayout.controls.add saveDestroyedButton 1 3
			modeTableLayout.controls.add saveAllButton 0 4
			
			modeTableLayout.setColumnSpan modeToolStrip 2
			modeTableLayout.setColumnSpan modeSplitContainer 2
			modeTableLayout.setColumnSpan saveAllButton 2
			
			mainSplitContainer = RS_dotNetUI.SplitContainer "mainSplitContainer" borderStyle:RS_dotNetPreset.BS_FixedSingle dockStyle:RS_dotNetPreset.DS_Fill 
			mainSplitContainer.FixedPanel = (dotNetClass "System.Windows.Forms.FixedPanel").Panel1
			
			mainSplitContainer.Panel1.Controls.Add sceneTableLayout
			mainSplitContainer.Panel2.Controls.Add modeTableLayout
			
			gameModeForm.controls.add mainSplitContainer
			
			currentMode.initialise mapNameTextBox.text
			setupMode()
			mainSplitContainer.splitterDistance = 220
			
			gameModeForm.show maxHwnd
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


if RSL_GameModeFileOps != undefined then
(
	try (RSL_GameModeFileOps.gameModeForm.close()) catch()
)

RSL_GameModeFileOps = RSL_GameModeFileCreator()
RSL_GameModeFileOps.createForm()