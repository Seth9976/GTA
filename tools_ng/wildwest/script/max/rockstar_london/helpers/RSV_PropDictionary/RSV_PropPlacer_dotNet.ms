
--=-=-=-=-=-=-=-=-=-=-=-=-= fileIns =-=-=-=-=-=-=-=-=-=-=-=-=--
fileIn (RsConfigGetWildWestDir() + "script/max/Rockstar_London/helpers/RSV_PropDictionary/RSV_PropDictionaryOps.ms") -- load in RSLDN_propDictionaryOps stuct
fileIn (RsConfigGetWildWestDir() + "script/max/Rockstar_London/utils/RSL_reporter.ms")

--=-=-=-=-=-=-=-=-=-=-=-=-= Globals =-=-=-=-=-=-=-=-=-=-=-=-=--
global init_RSLDN_PropPlacer

struct RSLDN_PropPlacer
(
	--=-=-=-=-=-=-=-=-=-=-=-=-= struct instances =-=-=-=-=-=-=-=-=-=-=-=-=--
	dictionaryOps = RSLDN_propDictionaryOps(),
	reporterOps = RSL_reporter(),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= general variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	detailsOpen = false,
	currentSelection = undefined,
	currentIndex = undefined,
	currentListView = undefined,
	currentListItem = undefined,
	smallImageList,largeImageList,errorIconImageList,
	CurrentXref,HideHelpers,CurrentSnapMode,lastString,
	defaultFavourites,
	filterType = #("none","none"),
	currentPos = undefined,
	mousePressed = 0,
	newCopy = undefined,
	directionVector = undefined,
	newHeading = undefined, 
	custom = false,
	customLevel = undefined,
	fixCount = 0,
	FixObjectCount = 0,
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= path variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	thumbnailPath = project.root+"\\payne_Art\\localDB\\Thumbs_props\\",
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= array variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	dictionaries,namesAndMaxfiles,masterStateArray,listArray,
	favouritesArray = #(),
	filterArray = #(),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= dotNet control variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	propPlacerForm,navigatorGroupListView,favouritesListView,processForm,progress1,progress2,detailsLabel,
	detailsThumnailLabel,propertiesListView,hideCollisionCheckBox,seachTextBox,placeButton,
	listIconsItem,tileIconsItem,sceneCountLabel,TXDListView,addToFavourites,addAllToFavourites,
	removeFromFavourites,MaxFileCombo,
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= preset colours =-=-=-=-=-=-=-=-=-=-=-=-=--
	controlColour = (dotNetClass"System.Drawing.Color").fromARGB 197 197 197,
	controlColour_dark1 = (dotNetClass"System.Drawing.SystemColors").ControlDarkDark,
	controlColour_dark2 = (dotNetClass"System.Drawing.Color").fromARGB 177 177 177,
	
	warningColour = (dotNetClass"System.Drawing.Color").fromARGB 226 167 98,
	errorColor = (dotNetClass"System.Drawing.Color").fromARGB 226 98 98,
	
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
	
	----------------------------------------------------------------------------------------------------------------------------------------------
	-- New set of functions for name checking
	----------------------------------------------------------------------------------------------------------------------------------------------

	fn CollectUnUniqueNames XrefList =
	(
		local XrefListNamesUnique=#()
		local XrefListNamesUnUnique=#()
					
		for Item in XrefList do
		(
			if Item != undefined then
			(
				Unique = (appendIfUnique XrefListNamesUnique Item.name)
				if Unique == false do
				(
					append XrefListNamesUnUnique Item
				)
			)
		)
		XrefListNamesUnUnique
	),
		
	----------------------------------------------------------------------------------------
	-- Population Functions
	----------------------------------------------------------------------------------------
	
	fn AddObjects TreeRoot Items =
	(
		for I in Items do
		(
			newNode = TreeRoot.Nodes.add I.name 
			newNode.tag = dotNetMXSValue I
		)
	),
	
	fn fillInTreeView XrefList TreeView =
	(
		TreeRoot = TreeView.Nodes.add "NON UNEQUE OBJECTS" 
		List = (CollectUnUniqueNames XrefList)
		AddObjects TreeRoot List
	),

	----------------------------------------------------------------------------------------
	-- Controlls
	----------------------------------------------------------------------------------------
	
	fn SelectObject s e =
	(
		hitNode = s.GetNodeAt (dotNetObject "System.Drawing.Point" e.x e.y)
		if hitNode != undefined do 
		(
			try(select hitNode.tag.value)catch(max select none)
		)
	),
	
	fn LableUpdate s e =
	(
		if e.Label != undefined then
		(
			e.Node.tag.value.name = e.Label
		)
		print e.Node.tag.value.name
	),
	
	fn RenameAllButton s e = 
	(
		print "Rename All"
		TreeView = s.parent.Controls.item[0]
		print TreeView
		count = TreeView.TopNode.Nodes.count
		print count
		for i = 0 to count-1 do
		(
			OldName = (TreeView.TopNode.Nodes.item[i].tag.value.name)
			NewName = OldName + "_" + (i as string)
				
			TreeView.TopNode.Nodes.item[i].tag.value.name = NewName
		)
		s.parent.Close()
	),
		
	fn CreateUI objectsToProcess =
	(
		
		processForm = dotNetObject "MaxCustomControls.MaxForm"
		TreeView = dotNetObject "TreeView"
		AutoRenameSelection = dotNetObject "Button"
		
		processForm.text = "Non Unique Names List" 		
		
		TreeView.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		TreeView.LabelEdit = true
		processForm.Controls.Add TreeView
		
		dotnet.addEventHandler TreeView "Click" SelectObject 
		dotnet.addEventHandler TreeView "AfterLabelEdit" LableUpdate 
		
		AutoRenameSelection.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Bottom
		AutoRenameSelection.Text = "Auto Rename Selection"
		processForm.Controls.Add AutoRenameSelection
		
		dotnet.addEventHandler AutoRenameSelection "Click" RenameAllButton 
		
		-- Just here to test the size of list of bad names
		TestCount = CollectUnUniqueNames objectsToProcess
		
		local TestResult

		If TestCount.count != 0 then
		(
			processForm.ShowModeless()
			fillInTreeView  objectsToProcess TreeView
			TestResult = false
		)
		else
		(
			TestResult = true
		)
		
		TestResult
	),

	----------------------------------------------------------------------------------------------------------------------------------------------
	----------------------------------------------------------------------------------------------------------------------------------------------
	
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
	
	fn addToImageList imageList object =
	(
		local imageClass = dotNetClass "System.Drawing.Image"
		local level
		
		if custom then
		(
			level = customLevel
		)
		else
		(
			level = levelconfig.level
		)
		
		local image = getFiles (thumbnailPath + level + "\\" + object + ".bmp")
		local temp
		
		if image.count == 0 then
		(
			temp = imageClass.FromFile (thumbnailPath + "MissingDefult.bmp")
		)
		else
		(
			temp = imageClass.FromFile image[1]
		)
		
		ImageList.images.add (dotNetObject "System.Drawing.Bitmap" temp)
		
		temp.Dispose()
		temp = undefined
	),
	
	fn dictionaryProgress =
	(
		processForm = dotNetObject "MaxCustomControls.MaxForm"
		
		processForm.Size = dotNetObject "System.Drawing.Size" 256 64
		processForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").CenterScreen
		processForm.FormBorderStyle = (dotNetClass "System.Windows.Forms.FormBorderStyle").FixedToolWindow
		processForm.Name = "loadDictionaries"
		processForm.Text = ("Loading Dictionaries")
		processForm.ShowInTaskbar = False
		
		local tableLayout = dotNetObject "TableLayoutPanel"
		tableLayout.ColumnCount = 1
		tableLayout.RowCount = 2
		tableLayout.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		tableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" (dotNetClass "System.Windows.Forms.SizeType").Percent 50)
		tableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" (dotNetClass "System.Windows.Forms.SizeType").Percent 50)
		
		progress1 = dotNetObject "progressBar"
		progress1.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		progress1.Style = (dotNetClass "System.Windows.Forms.ProgressBarStyle").Continuous
		progress1.BackColor = controlColour_dark1
		progress1.ForeColor = (DotNetClass "System.Drawing.Color").YellowGreen
		progress1.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		
		progress2 = dotNetObject "progressBar"
		progress2.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		progress2.Style = (dotNetClass "System.Windows.Forms.ProgressBarStyle").Continuous
		progress2.BackColor = controlColour_dark1
		progress2.ForeColor = (DotNetClass "System.Drawing.Color").YellowGreen
		progress2.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		
		tableLayout.Controls.Add progress1 0 0
		tableLayout.Controls.Add progress2 0 1
		
		processForm.Controls.Add tableLayout
		
		processForm.ShowModeless()
		
		progress1.Value = 0.0
		
	),
	
	fn updateThumnail =
	(
		local imageClass = dotNetClass "System.Drawing.Image"
		local level
		
		if custom then
		(
			level = customLevel
		)
		else
		(
			level = levelconfig.level
		)
		
		local image = getFiles (thumbnailPath + level + "\\" + currentSelection + ".bmp")
		local temp
		
		if image.count == 0 then
		(
			temp = imageClass.FromFile (thumbnailPath + "MissingDefult.bmp")
		)
		else
		(
			temp = imageClass.FromFile image[1]
		)
		
		detailsThumnailLabel.Image = (dotNetObject "System.Drawing.Bitmap" temp)
		
		temp.Dispose()
		temp = undefined
	),
	
	fn findObjectInDictionary name =
	(
		local result = undefined
		for i = 1 to dictionaries.count do
		(
			local item = dictionaries[i]
			local index = findItem item.objectArray name
			if index != 0 then result = #(i, index)
		)
		result
	),
	
	fn texturesExist textures =
	(
		local result = true
		for texture in textures do
		(
			local explicit = subStituteString texture ".\\" "X:\\"
			local exists = getFiles explicit
			
			if exists.count == 0 then result = false
		)
		result
	),
	
	mapped fn matchName object name &filterList =
	(
		local match = matchPattern object.name pattern:("*" + name + "*")
		
		if match then append FilterList object
	),
	
	mapped fn appendIfSame object name &array =
	(
		local same = matchPattern object.objectname pattern:name
		
		if same then
		(
			append array object
		)
	),
	
	fn selectSimilar object =
	(
		local sameArray=#()
		local propArray = for object in objects where (classOf object) == XrefObject collect object
		
		appendIfSame propArray object &sameArray
		
		sameArray
	),
	
	fn initialisePropertiesListView object =
	(
		propertiesListView.Items.Clear()
		
		local indices = findObjectInDictionary object
		
		if indices != undefined then
		(
			local properties = dictionaries[indices[1]].propertyArray[indices[2]]
			local states = dictionaries[indices[1]].attributeArray[indices[2]]
			local listViewRange = #()
			
			for i = 1 to masterStateArray.count do
			(
				local item = masterStateArray[i]
				
				if states[i] == undefined then
				(
					append states "N/A"
				)
			)
			
			local listItem = dotNetObject "System.Windows.Forms.ListViewItem" "Scene Count"
			listItem.Font = FontMedium
			listItem.BackColor = controlColour
			
			local subItem = listItem.SubItems.add ((selectSimilar currentSelection).count as string)
			subItem.Font = FontStandard
			
			append listViewRange listItem
			
			for property in properties do
			(
				local filtered = filterString property "|"
				
				local name = substituteString filtered[1] "_" " "
				local value = substituteString filtered[2] "_" " "
				
				local valueArray 
				if filtered[3] != undefined then
				(
					valueArray = execute filtered[3]
				)
				else
				(
					valueArray = #()
				)
				
				local listItem = dotNetObject "System.Windows.Forms.ListViewItem" name
				listItem.Font = FontMedium
				listItem.BackColor = controlColour
				
				local subItem = listItem.SubItems.add value
				subItem.Font = FontStandard
				
				case name of
				(
-- 					default: print name
					"Object Memory":
					(
					)
					"Collision":
					(
						if value == "No" then
						(
							listItem.ImageIndex = 1
							listItem.BackColor = warningColour
						)
					)
					"Collision Type":
					(
						if value == "DEFAULT" or value == "undefined" then
						(
							listItem.ImageIndex = 1
							listItem.BackColor = warningColour
						)
					)
					"Material":
					(
						if value == "Illegal material" then 
						(
							listItem.ImageIndex = 0
							listItem.BackColor = errorColor
						)
					)
					"Textures":
					(
						if not (texturesExist valueArray) then
						(
							listItem.ImageIndex = 0
							listItem.BackColor = errorColor
						)
					)
					"TXD":
					(
						if value == "CHANGEME" then
						(
							listItem.ImageIndex = 0
							listItem.BackColor = errorColor
						)
					)
					"TXD Memory":
					(
					)
				)
				
				append listViewRange listItem
			)
			
			for i = 1 to states.count do
			(
				local name = masterStateArray[i].name
				local state = states[i]
				
				local listItem = dotNetObject "System.Windows.Forms.ListViewItem" name
				listItem.Font = FontMedium
				listItem.BackColor = controlColour
				
				local subItem = listItem.SubItems.add state
				subItem.Font = FontStandard
				
				append listViewRange listItem
			)
			
			propertiesListView.Items.AddRange listViewRange
		)
	),
	
	fn initialiseMaxFileCombo =
	(
		local maxFileArray = #("All")
		
		for i = 1 to namesAndMaxfiles[2].count do
		(
			local file = (filenameFromPath namesAndMaxfiles[2][i])
			
			if (findItem maxFileArray file) == 0 then append maxFileArray file
		)
		
		MaxFileCombo.items.AddRange maxFileArray
	),
	
	fn initialiseListView =
	(
		local level = levelconfig.level
		
		if level != undefined then
		(
-- 			if custom then
-- 			(
-- 				level = customLevel
-- 			)
-- 			else
-- 			(
-- 				dictionaries = dictionaryOps.getDictionaries level
-- 			)
-- 			namesAndMaxfiles = dictionaryOps.getObjectNames dictionaries
			
			local cDepth = dotNetClass "ColorDepth"
-- 			smallImageList = dotNetObject "System.Windows.Forms.ImageList"
-- 			local smallImageSize = dotNetObject "System.Drawing.Size" 64 32
			largeImageList = dotNetObject "System.Windows.Forms.ImageList"
			local largeImageSize = dotNetObject "System.Drawing.Size" 128 64
			
-- 			smallImageList.imagesize = smallImageSize
-- 			smallImageList.ColorDepth = cDepth.Depth32Bit
			
			largeImageList.imagesize = largeImageSize
			largeImageList.ColorDepth = cDepth.Depth32Bit
			
			if dictionaries.count > 0 then
			(
				dictionaryProgress()
				
				progress1.Step = 100 / dictionaries.count
				
				local objectCount = 0
				listArray = #()
				for item in dictionaries do
				(
					progress1.PerformStep()
					
					if item.objectArray.count > 0 then
					(
						progress2.Value = 0.0
						progress2.Step = 100 / item.objectArray.count
						
						for object in item.objectArray do
						(
							progress2.PerformStep()
							
-- 							addToImageList smallImageList object
							addToImageList largeImageList object
							
							local listItem = dotNetObject "System.Windows.Forms.ListViewItem" object
							listItem.Tag = dotNetMXSValue item.maxFile
							listItem.Font = FontMedium
							listItem.ToolTipText = item.maxFile
							listItem.ImageIndex = objectCount
							
							append listArray listItem
							
							objectCount += 1
						)
					)
				)
				
				navigatorGroupListView.SmallImageList = largeImageList
				navigatorGroupListView.LargeImageList = largeImageList
				navigatorGroupListView.Items.AddRange listArray
				
				favouritesListView.SmallImageList = largeImageList
				favouritesListView.LargeImageList = largeImageList
				
				processForm.Close()
				
				currentSelection = navigatorGroupListView.Items.Item[0].Text
				currentListItem = navigatorGroupListView.Items.Item[0]
				currentIndex = 0
				
				navigatorGroupListView.FocusedItem = navigatorGroupListView.Items.Item[0]
				
				initialiseMaxFileCombo()
				
				initialisePropertiesListView currentSelection
				detailsThumnailLabel.Text = currentSelection
				updateThumnail()
			)
			
		)
		else
		(
			messageBox "Cannot find a level for this max file" title:"Error..."
		)
	),
	
	fn isUniqueTXD array TXD =
	(
		local result = true
		for item in array do
		(
			if item.Text == TXD then result = false
		)
		result
	),
	
	mapped fn appendTXDArray object &array =
	(
		local TXD = (reporterOps.getTXD object)
		local unique = isUniqueTXD array TXD
		
		if unique then
		(
			local listItem = dotNetObject "System.Windows.Forms.ListViewItem" TXD
			listItem.Font = FontMedium
			local level
			
			if custom then
			(
				level = customLevel
			)
			else
			(
				level = levelconfig.level
			)
			
			local TXDmemory = reporterOps.getTXDmemory object (project.localdir+"\\convert\\dev\\levels\\" + level) TXD:TXD 
			if TXDmemory == 0 then TXDmemory = "itd not found"
			
			local subItem = listItem.SubItems.add (TXDmemory as string)
			subItem.Font = FontStandard
			
			append array listItem
		)
	),
	
	fn initialiseTXDListView =
	(
		TXDListView.Items.Clear()
		local objectsToProcess = for object in objects where (classOf object) == XRefObject collect object
		
		local TXDListItemArray = #()
		
		appendTXDArray objectsToProcess TXDListItemArray
		
		TXDListView.Items.AddRange TXDListItemArray
	),
	
	fn stripListByFilterType filterType =
	(
		case filterType[1] of
		(
			default:print filterType[1]
		)
	),
	
	mapped fn filterByMaxFile item array =
	(
		local index = findItem namesAndMaxfiles[1] Item.Text
		local file = (filenameFromPath namesAndMaxfiles[2][index])
		
		if file == MaxFileCombo.Text then
		(
			append array item
		)
	),
	
	fn updateListView lv listArray =
	(
		lv.Items.Clear()
		
		local searchString = seachTextBox.Text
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
		
		case MaxFileCombo.Text of
		(
			default:
			(
				local tempArray = #()
				
				filterByMaxFile filterArray tempArray
				
				filterArray = tempArray
			)
			"All":()
		)
		
		lv.Items.AddRange filterArray
	),
	
	fn convertPathTo path =
	(
		local result = undefined
		local project = matchPattern path pattern:".\\*"
		
		if project then
		(
			result = substituteString path ".\\" "X:\\"
		)
		else
		(
			result = substituteString path "X:\\" ".\\"
		)
		result
	),
	
	fn SnapModeOn = 
	(
		SnapSetting = snapMode.active
		if SnapSetting == false then
		(
			max snap toggle
		)
		
		if hideCollisionCheckBox.checked then
		(
			HideHelpers = hideByCategory.helpers
			hideByCategory.helpers = true
		)
		
		SnapSetting
	),
	
	fn ResetSnapMode SnapSetting = 
	(
		local CurrentSnapSetting = snapMode.active
		
		if SnapSetting != CurrentSnapSetting then
		(
			max snap toggle
		)
		
		if hideCollisionCheckBox.checked then
		(
			if HideHelpers != (hideByCategory.helpers) then
			(
				hideByCategory.helpers = false		
			)
		)
	),
	
	fn cb_PlacementCallback msg ir obj faceNum shift ctrl alt = 
	(
		case msg of 
		(
			#freeMove:
			(
				CurrentXref.pos = ir.pos
				#continue
			)
			#mousePoint: 
			(
				print mousePressed
				if mousePressed == 0 then
				(
					newHeading = transMatrix ir.pos
				)
				
				newCopy = copy CurrentXref
-- 				newCopy.name = currentSelection
				newCopy.transform = newHeading
				
				mousePressed = 0
				
				initialiseTXDListView()
				#continue
			)
			#mouseMove:
			(
				mousePressed += 1
				if mousePressed == 1 then
				(
					currentPos = ir.pos
					CurrentXref.pos = currentPos
				)
				
				directionVector = (currentPos - ir.pos)
				directionVector.z = 0.0
				directionVector = normalize directionVector
				
				newHeading = transMatrix currentPos
				
				newHeading.row2 = directionVector
				newHeading.row3 = [0,0,1]
				newHeading.row1 = cross newHeading.row2 newHeading.row3 
				
				CurrentXref.transform = newHeading
				#continue
			)
			#mouseAbort:
			(
				delete CurrentXref
				ResetSnapMode CurrentSnapMode
				CurrentXref = undefined
				
				placeButton.BackColor = controlColour
				placeButton.FlatStyle = FlatStyle.System
				
				propPlacerForm.Enabled = true
			)
		)
		
	),
	
	fn matchNamesInDictionary nameArray sourceName sceneName FilteredName =
	(
		local result = sourceName
		local source = undefined
		local scene = undefined
		local filtered = undefined
		
		for name in nameArray do
		(
			local matchSource = matchPattern name pattern:sourceName
			local matchScene = matchPattern name pattern:sceneName
			local matchFiltered = matchPattern name pattern:(FilteredName + "*")
			
			if matchSource then source = name
			if matchScene then scene = name
			if matchFiltered then filtered = name
		)
		
		if scene != undefined then
		(
			result = scene
		)
		else
		(
			if source != undefined then
			(
				result = source
			)
			else
			(
				if filtered != undefined then
				(
					result = filtered
				)
			)
		)
		
		result
	),
	
	fn matchNameInDictionary nameArray sceneName =
	(
		local result = undefined
		for name in nameArray do
		(
			local matchScene = matchPattern name pattern:sceneName
			
			if matchScene then result = name
		)
		result
	),
	
	mapped fn FixXrefNames object =
	(
		try (progress1.Value = ((fixCount as float) / FixObjectCount) *100.0) catch()
		
		local sourceIndex = findItem namesAndMaxfiles[1] object.objectname
		local sceneIndex = findItem namesAndMaxfiles[1] object.name
		
		local sourceName = substituteString object.objectname "_fragtemp_" ""
		local sourceName = substituteString sourceName "_frag_" ""
		
		local sceneName = substituteString object.name "_fragtemp_" ""
		local sceneName = substituteString sceneName "_frag_" ""
		
		if sourceIndex == 0 or sceneIndex == 0 then
		(
			local FilterList=#()
			local Filtered = filterstring object.name "_"
			local FilteredName =""
			local count = 1
			local FilteredCount = (Filtered.count)
			
			for I in Filtered do
			(
				if (count != FilteredCount) then
				(
					FilteredName = FilteredName + I 
					count += 1
					if (count != FilteredCount) then
					(
						FilteredName = FilteredName + "_" 
					)
				)
			)
			
			local NewName = matchNamesInDictionary namesAndMaxfiles[1] sourceName sceneName FilteredName
			
			format "Fixing %/% from best match : %\n" object.name object.objectName newName
-- 			object.objectname = newName
			-- This line needs to be replaced with the check for dupe names
			--object.name = newName
		)
		if sourceIndex != 0 and sceneIndex != 0 then
		(
			if sourceIndex != sceneIndex and sceneIndex != 0 then
			(
				format "Fixing %/% from scene : %\n" object.name object.objectName object.name
-- 				object.objectname = object.name
			)
			else
			(
				-- this if seems to be redundant?
				if sourceIndex != sceneIndex and sourceIndex != 0 then
				(
					format "Fixing Scene Name:%\n" object.objectName
-- 					object.name = object.objectname
				)
			)
		)
		fixCount += 1
	),
	
	fn returnMaxfileFromNamesArray object =
	(
		local result = undefined
		local index = findItem namesAndMaxfiles[1] object
		
		if index > 0 then
		(
			result = namesAndMaxfiles[2][index]
		)
		result
	),
	
	fn testScene =
	(
		local commandPanel = getCommandPanelTaskMode()
		setCommandPanelTaskMode #utility
		
		local objectsToProcess = 	for object in objects where (classOf object) == XRefObject and \
											not (matchPattern object.name pattern:"*_milo_") and \
											not (matchPattern object.name pattern:"AMB_*") collect object
		FixObjectCount = objectsToProcess.count
		
		dictionaryProgress()
		processForm.Text = "Fixing Xref Names..."
		progress1.Value = 0.0
		
		FixXrefNames objectsToProcess
		-- Added in test for non uneque names
		TestUneiqueNames = RSLDN_PropPlacer()
		local UneiqeTest = TestUneiqueNames.CreateUI objectsToProcess
		
		processForm.Text = "Fixing Xref Material Names..."
		progress1.Value = 0.0
		fixCount = 0
		
		local materialsToProcess = for material in sceneMaterials where (classOf material) == XrefMaterial collect material
		
		for material in materialsToProcess where (classOf material) == XrefMaterial do
		(
			try(progress1.Value = ((fixCount as float) / materialsToProcess.count) *100.0) catch()
			local name = substituteString (material.srcItemName) "_fragtemp_" ""
			name = substituteString name "_frag_" ""
			
			material.name = name
			material.srcItemName = name
		)
		
		local propsNotInDictionary = #()
		local NotInDictUniqueCount = 0
		local invalidPropFiles = #()
		local InvalidPropFileUniqueCount = 0
		
		processForm.Text = "Checking Props..."
		progress1.Value = 0.0
		fixCount = 0
		
		for object in objectsToProcess do
		(
			try(progress1.Value = ((fixCount as float) / objectsToProcess.count) *100.0) catch()
			
			local objectFilename = substituteString object.filename ".\\" "X:\\"
			local ObjectName = object.name
			
			arrayFilename = (returnMaxfileFromNamesArray ObjectName)
			
			if arrayFilename != undefined then
			(
				arrayFilename = substituteString arrayFilename ".\\" "X:\\"
				
				local match = matchPattern arrayFilename pattern:objectFilename
				
				if not match then
				(
					local invalidIndex = (findItem invalidPropFiles object)
					
					if invalidIndex == 0 then
					(
						InvalidPropFileUniqueCount += 1
					)
					
					append invalidPropFiles object
				)
				fixCount += 1
			)
			else
			(
				print ObjectName
				print objectFilename
			)
		)
		
		setCommandPanelTaskMode commandPanel
		
		progress1.Value = 0.0
		processForm.Close()
		
		local badObjectsInScene = false
		
		if propsNotInDictionary.count > 0 then
		(
			messageBox ("Found " + (NotInDictUniqueCount as string) + " unique objects not in the dictionary!\nPut in Selection Set: ObjectsNotInDictionary") title:"Warning..."
			selectionSets["ObjectsNotInDictionary"] = propsNotInDictionary
			badObjectsInScene = true
		)
		
		if invalidPropFiles.count > 0 then
		(
			messageBox ("Found " + ( InvalidPropFileUniqueCount as string) + " unique objects pointing to a bad props file!\nPut in Selection Set: InvalidPropFiles") title:"Warning..."
			selectionSets["InvalidPropFiles"] = invalidPropFiles
			badObjectsInScene = true
			select invalidPropFiles
		)
		
		if not badObjectsInScene then
		(
			if UneiqeTest != false then
			(
				messageBox "Props are Valid!"
			)
			else
			(
				messageBox "Props with Non Unique Names Found"
			)
		)
	),
	
	fn createProp position:undefined =
	(
		local result = false
		local index = findItem namesAndMaxfiles[1] currentSelection
		local maxFile = namesAndMaxfiles[2][index]
		local filePathArray = filterString maxFile "\\"
		propPlaced = false
		
		if filePathArray[filePathArray.count] != maxfilename then
		(
			local explicitPath = convertPathTo maxFile
			
			format "Explicit Path:% Object Names:% \n" explicitPath currentSelection
			
			
			
			if (getFiles explicitPath).count > 0 then
			(
				if (findItem (getMAXFileObjectNames explicitPath quiet:true) currentSelection) != 0 then
				(
					objXRefMgr.dupMtlNameAction = #useXRefed
					local xrefRec = objXRefMgr.AddXRefItemsFromFile explicitPath objNames:currentSelection
					
					print xrefRec
					
					local xrefItem = (xrefRec.GetItem 1 #XRefObjectType)
					local XrefArray
					xrefItem.GetNodes &XrefArray
					xref = XrefArray[1]
					
					if xref != undefined then
					(
						xref.updateMaterial = true
						xref.xrefrecord.autoUpdate = true
						unhide xref
						select xref
					)
					
					CurrentXref = xref
					currentSnapMode = SnapModeOn()
					
					result = true
				)
				else
				(
					messageBox ("The object:" + currentSelection + " cannot be found in " + (filenameFromPath explicitPath)) title:"Error..."
				)
			)
			else
			(
				messageBox (explicitPath + " cannot be found") title:"Error..."
			)
		)
		else
		(
			messageBox "Cannot X-Ref a prop into the max file it exists in." title:"Error..."
		)
		result
	),
	
	fn replace all =
	(
		local selectionArray = for object in (selection as array) where (classOf object) == XRefObject collect object
		
		if selectionArray.count > 0 then
		(
			local okToContinue = queryBox ("Are you sure you want to replace the selected prop with " + currentSelection + "?") title:"Warning..."
			
			if okToContinue then
			(
				local similarObjects = #()
				
				if all then
				(
					similarObjects = selectSimilar selectionArray[1].name
				)
				
				similarObjects += selectionArray
				
				local newObjects = #()
				
				for object in similarObjects do
				(
					local oldTransForm = object.transform
					
					CreateProp()
					
					local theNewXref = CurrentXref
					
					if theNewXref != undefined then
					(
						theNewXref.transform = oldTransForm
						theNewXref.name = uniqueName theNewXref.objectname
						updatexref theNewXref
						
						append newObjects theNewXref
					)
					
				)
				
				if newObjects.count > 0 then
				(
					select newObjects
				)

				for Items in similarObjects do
				(
					if isValidNode Items then
					(
						delete Items
					)
				)
				
				MessageBox "Finished Replacing Objects!" title:"Success..."
			)
		)
	),
	
	
	
	
	
	
	fn dispatchOnFormClosing s e =
	(
		init_RSLDN_PropPlacer.onFormClosing s e
	),
	
	fn onFormClosing s e =
	(
		
		try(lnavigatorGroupListView.largeImageList.dispose())catch("nothing to dispose") --first dispose of the imagelist
		-- Garbage collection frees up the resources after disposing them.
		local dgc = dotnetclass "system.gc"
		dgc.collect()
		gc()			
		
		print HEAPFREE

	),
	
	fn dispatchOnFormResize s e =
	(
		init_RSLDN_PropPlacer.onFormResize s e
	),
	
	fn onFormResize s e =
	(
		if navigatorGroupListView != undefined then
		(
			navigatorGroupListView.columns.Item[0].width = (propPlacerForm.width * 0.84)
			propertiesListView.columns.Item[1].width = (propPlacerForm.width - 166)
			TXDListView.columns.Item[1].width = (propPlacerForm.width - 166)
		)
	),
	
	fn dispatchOnDetailsLabelClicked s e =
	(
		init_RSLDN_PropPlacer.ondetailsLabelClicked s e
	),
	
	fn onDetailsLabelClicked s e =
	(
		if detailsOpen then
		(
			local newHeight = propPlacerForm.Height - 278
			
			propPlacerForm.MaximumSize = dotNetObject "System.Drawing.Size" 4096 newHeight
			propPlacerForm.MinimumSize = dotNetObject "System.Drawing.Size" 364 newHeight
			
			propPlacerForm.Height = newHeight
			detailsLabel.ImageIndex = 0
			detailsOpen = false
		)
		else
		(
			local newHeight = propPlacerForm.Height + 278
			
			propPlacerForm.MaximumSize = dotNetObject "System.Drawing.Size" 4096 newHeight
			propPlacerForm.MinimumSize = dotNetObject "System.Drawing.Size" 364 newHeight
			
			detailsThumnailLabel.Text = currentSelection
			updateThumnail()
			initialisePropertiesListView currentSelection
			
			propPlacerForm.Height = newHeight
			detailsLabel.ImageIndex = 1
			detailsOpen = true
		)
		
	),
	
	fn dispatchOnSeachTextBoxTextChanged s e =
	(
		init_RSLDN_PropPlacer.onSeachTextBoxTextChanged s e
	),
	
	fn onSeachTextBoxTextChanged s e =
	(
		updateListView navigatorGroupListView listArray
		updateListView favouritesListView favouritesArray
	),
	
	fn dispatchOnMaxFileComboChanged s e =
	(
		init_RSLDN_PropPlacer.onMaxFileComboChanged s e
	),
	
	fn onMaxFileComboChanged s e =
	(
		updateListView navigatorGroupListView listArray
		updateListView favouritesListView favouritesArray
	),
	
	fn dispatchOnNavigatorGroupListViewClicked s e =
	(
		init_RSLDN_PropPlacer.onNavigatorGroupListViewClicked s e
	),
	
	fn onNavigatorGroupListViewClicked s e =
	(
		currentSelection = s.SelectedItems.Item[0].Text --navigatorGroupListView
		currentIndex = s.SelectedIndices.Item[0]
		currentListItem = s.SelectedItems.Item[0]
		
		if detailsOpen then
		(
			detailsThumnailLabel.Text = currentSelection
			detailsThumnailLabel.Image.Dispose()
			updateThumnail()
			
			initialisePropertiesListView currentSelection
		)
		else
		(
			try (detailsThumnailLabel.Image.Dispose()) catch()
			detailsThumnailLabel.Image = undefined
		)
	),
	
	fn dispatchOnPlaceButtonClicked s e =
	(
		init_RSLDN_PropPlacer.onPlaceButtonClicked s e
	),
	
	fn onPlaceButtonClicked s e =
	(
		s.BackColor = warningColour
		s.FlatStyle = FlatStyle.Flat
		
		propPlacerForm.Enabled = false
		
		local okToContinue = createProp()
		
		if okToContinue then
		(
			mouseTrack snap:#3D trackCallBack:cb_PlacementCallback
		)
		else
		(
			placeButton.BackColor = controlColour
			placeButton.FlatStyle = FlatStyle.System
			
			propPlacerForm.Enabled = true
		)
	),
	
	fn dispatchOnDisplayMenuItemClicked s e =
	(
		init_RSLDN_PropPlacer.onDisplayMenuItemClicked s e
	),
	
	fn onDisplayMenuItemClicked s e =
	(
		local displayType = s.Text
		case displayType of
		(
			default:print displayType
			"List Entries":
			(
				navigatorGroupListView.view = (dotNetClass "System.Windows.Forms.View").Details
				favouritesListView.view = (dotNetClass "System.Windows.Forms.View").Details
				
				listIconsItem.Checked = true
				tileIconsItem.Checked = false
			)
			"Tile Entries":
			(
				navigatorGroupListView.view = (dotNetClass "System.Windows.Forms.View").LargeIcon
				favouritesListView.view = (dotNetClass "System.Windows.Forms.View").LargeIcon
				
				tileIconsItem.Checked = true
				listIconsItem.Checked = false
			)
		)
	),
	
	fn dispatchOnListViewRightClickMenuOpening s e =
	(
		init_RSLDN_PropPlacer.onListViewRightClickMenuOpening s e
	),
	
	fn onListViewRightClickMenuOpening s e =
	(
		case currentListView of
		(
			default:print currentListView
			"favourites":
			(
				addToFavourites.Enabled = false
				addAllToFavourites.Enabled = false
				removeFromFavourites.Enabled  = true
			)
			"dictionary":
			(
				addToFavourites.Enabled = true
				addAllToFavourites.Enabled = true
				removeFromFavourites.Enabled = false
			)
		)
	),
	
	fn dispatchOnAddRemoveClicked s e =
	(
		init_RSLDN_PropPlacer.onAddRemoveClicked s e
	),
	
	fn onAddRemoveClicked s e =
	(
		local menuItem = s.name
		
		case menuItem of
		(
			default:print menuItem
			"addToFavourites":
			(
				local unique = true
				
				for entry in favouritesArray do
				(
					if entry.Text == currentListItem.Text then unique = false
				)
				
				if unique then
				(
					append favouritesArray (copy currentListItem)
					
					dictionaryOps.saveDefaultFavourite defaultFavourites currentListItem 
				)
				
				updateListView favouritesListView favouritesArray
			)
			"addAllToFavourites":
			(
				local searchString = seachTextBox.Text
				
				if searchString != "" then
				(
					for item in filterArray do
					(
						local unique = true
						
						for entry in favouritesArray do
						(
							if item.text == entry.Text then unique = false
						)
						
						if unique then
						(
							append favouritesArray (copy item)
							
							dictionaryOps.saveDefaultFavourite defaultFavourites item
						)
					)
					
					updateListView favouritesListView favouritesArray
				)
				else
				(
					for item in listArray do
					(
						local unique = true
						
						for entry in favouritesArray do
						(
							if item.text == entry.Text then unique = false
						)
						
						if unique then
						(
							append favouritesArray (copy item)
							
							dictionaryOps.saveDefaultFavourite defaultFavourites item
						)
					)
					
					
					updateListView favouritesListView favouritesArray
				)
			)
			"removeFromFavourites":
			(
				local entry = favouritesListView.Items.Item[currentIndex]
				
				dictionaryOps.removeDefaultFavourite defaultFavourites entry
				
				favouritesListView.Items.Remove entry
			)
		)
	),
	
	fn dispatchOnTestSceneButtonClicked s e =
	(
		init_RSLDN_PropPlacer.onTestSceneButtonClicked s e
	),
	
	fn onTestSceneButtonClicked s e =
	(
		testScene()
	),
	
	fn dispatchOnReplaceClicked s e =
	(
		init_RSLDN_PropPlacer.onReplaceClicked s e
	),
	
	fn onReplaceClicked s e =
	(
		replace s.Tag.Value
	),
	
	fn dispatchOnSelectClicked s e =
	(
		init_RSLDN_PropPlacer.onSelectClicked s e
	),
	
	fn onSelectClicked s e =
	(
		local button = s.name
		
		print currentSelection
		
		case button of
		(
			default: print button
			"scene":
			(
				local sceneObject = selection[1]
				
				if sceneObject != undefined then
				(
					select (selectSimilar sceneObject.objectName)
				)
			)
			"list":
			(
				select (selectSimilar currentSelection)
			)
		)
	),
	
	fn dispatchOnWikiButtonClicked s e =
	(
		init_RSLDN_PropPlacer.onWikiButtonClicked s e
	),
		
	fn onWikiButtonClicked s e =
	(
		local result = ShellLaunch "firefox.exe" "https://maxpayne.rockstarlondon.com/index.php?title=Prop_Placer_Tool"
		
		if result == false then
		(
			ShellLaunch "iexplore.exe" "https://maxpayne.rockstarlondon.com/index.php?title=Prop_Placer_Tool"
		)
	),
	
	fn dispatchOnListViewTabControlChanged s e =
	(
		init_RSLDN_PropPlacer.onListViewTabControlChanged s e
	),
	
	fn onListViewTabControlChanged s e =
	(
		local index = s.SelectedIndex
		
		case index of
		(
			default:print index
			0:
			(
				currentListView = "dictionary"
			)
			1:
			(
				currentListView = "favourites"
			)
		)
	),
	
	fn createForm =
	(
		--clearListener()
		
		propPlacerForm = dotNetObject "MaxCustomControls.MaxForm"
		propPlacerForm.Size = dotNetObject "System.Drawing.Size" 364 756
		propPlacerForm.MaximumSize = dotNetObject "System.Drawing.Size" 4096 propPlacerForm.Height --(550 + 510)
		propPlacerForm.MinimumSize = dotNetObject "System.Drawing.Size" 364 propPlacerForm.Height
		propPlacerForm.FormBorderStyle = formBorderStyle.Sizable --SizableToolWindow --FixedToolWindow
		propPlacerForm.Name = "dictionary"
		propPlacerForm.Text = ("R* Prop Placer")
		propPlacerForm.ShowInTaskbar = False
		propPlacerForm.BackColor = (DotNetClass "System.Drawing.Color").Crimson
		
		dotnet.addEventHandler propPlacerForm "FormClosing" dispatchOnFormClosing
		dotnet.addEventHandler propPlacerForm "Resize" dispatchOnFormResize
		
		mainSplitContainer = dotNetObject "SplitContainer"
		mainSplitContainer.Dock = dockStyle.Fill
		mainSplitContainer.BorderStyle = (DotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		mainSplitContainer.Orientation = (DotNetClass "System.Windows.Forms.Orientation").Vertical --Horizontal
		mainSplitContainer.SplitterWidth = 4
		mainSplitContainer.SplitterDistance = 74
		
		mainTableLayout = dotNetObject "TableLayoutPanel"
		mainTableLayout.ColumnCount = 1
		mainTableLayout.RowCount = 3
		mainTableLayout.Dock = dockStyle.Fill
		mainTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 700)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		
		detailsLabel = dotNetObject "Label"
		detailsLabel.Dock = dockStyle.Fill
		detailsLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		detailsLabel.ImageList = (createImageList (getFiles "X:\\tools\\dcc\\current\\max2009\\scripts\\RSV\\RSV_PropDictionary\\arrow*") size:[96,16])
		detailsLabel.ImageIndex = 0
		
		dotnet.addEventHandler detailsLabel "Click" dispatchOndetailsLabelClicked
		
		leftTableLayout = dotNetObject "TableLayoutPanel"
		leftTableLayout.ColumnCount = 1
		leftTableLayout.RowCount = 3
		leftTableLayout.Dock = dockStyle.Fill
		leftTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		leftTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Percent 65)
		leftTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 48)
		leftTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 88)
		leftTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		
		navigatorGroupTableLayout = dotNetObject "TableLayoutPanel"
		navigatorGroupTableLayout.ColumnCount = 1
		navigatorGroupTableLayout.RowCount = 3
		navigatorGroupTableLayout.Dock = dockStyle.Fill
		navigatorGroupTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		navigatorGroupTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Percent 65)
		navigatorGroupTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		navigatorGroupTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		navigatorGroupTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		
		listIconsItem = dotNetObject "ToolStripMenuItem"
		listIconsItem.name = "listIcon"
		listIconsItem.Text = "List Entries"
		
		dotnet.addEventHandler listIconsItem "Click" dispatchOnDisplayMenuItemClicked
		
		tileIconsItem = dotNetObject "ToolStripMenuItem"
		tileIconsItem.name = "tileIcon"
		tileIconsItem.Text = "Tile Entries"
		tileIconsItem.Checked = true
		
		dotnet.addEventHandler tileIconsItem "Click" dispatchOnDisplayMenuItemClicked
		
		displayMenu = dotNetObject "ToolStripMenuItem"
		displayMenu.name = "displayMenu"
		displayMenu.Text = "Display..."
		displayMenu.DropDownItems.AddRange #(listIconsItem, tileIconsItem)
		
		listViewRightClickMenuSeparator1 = dotNetObject "ToolStripSeparator"
		
		addToFavourites = dotNetObject "ToolStripMenuItem"
		addToFavourites.name = "addToFavourites"
		addToFavourites.Text = "Add To Favourites"
		
		dotnet.addEventHandler addToFavourites "Click" dispatchOnAddRemoveClicked
		
		addAllToFavourites = dotNetObject "ToolStripMenuItem"
		addAllToFavourites.name = "addAllToFavourites"
		addAllToFavourites.Text = "Add All To Favourites"
		
		dotnet.addEventHandler addAllToFavourites "Click" dispatchOnAddRemoveClicked
		
		removeFromFavourites = dotNetObject "ToolStripMenuItem"
		removeFromFavourites.name = "removeFromFavourites"
		removeFromFavourites.Text = "Remove From Favourites"
		
		dotnet.addEventHandler removeFromFavourites "Click" dispatchOnAddRemoveClicked
		
		listViewRightClickMenu = dotNetObject "ContextMenuStrip"
		listViewRightClickMenu.Name = "listViewRightClickMenu"
		listViewRightClickMenu.Items.AddRange #(addToFavourites, addAllToFavourites, removeFromFavourites, listViewRightClickMenuSeparator1, displayMenu)
		
		dotnet.addEventHandler listViewRightClickMenu "Opening" dispatchOnListViewRightClickMenuOpening
		
		navigatorGroupListView = dotNetObject "ListView"
		navigatorGroupListView.name = "dictionary"
		navigatorGroupListView.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		navigatorGroupListView.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		navigatorGroupListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None
		navigatorGroupListView.Margin = dotNetObject "System.Windows.Forms.Padding" 2
		navigatorGroupListView.ShowItemToolTips = true
		navigatorGroupListView.MultiSelect = false
		navigatorGroupListView.view = (dotNetClass "System.Windows.Forms.View").LargeIcon
		navigatorGroupListView.fullRowSelect = true
		navigatorGroupListView.columns.add "Property" (propPlacerForm.width * 0.84)
		navigatorGroupListView.BackColor = controlColour
		navigatorGroupListView.ContextMenuStrip = listViewRightClickMenu
		navigatorGroupListView.TileSize = dotNetObject "System.Drawing.Size" 80 24
		navigatorGroupListView.HideSelection = false
		navigatorGroupListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
-- 		showProperties navigatorGroupListView
		
		dotnet.addEventHandler navigatorGroupListView "Click" dispatchOnNavigatorGroupListViewClicked
		
		favouritesListView = dotNetObject "ListView"
		favouritesListView.name = "favourites"
		favouritesListView.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		favouritesListView.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		favouritesListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None
		favouritesListView.Margin = dotNetObject "System.Windows.Forms.Padding" 2
		favouritesListView.ShowItemToolTips = true
		favouritesListView.MultiSelect = false
		favouritesListView.view = (dotNetClass "System.Windows.Forms.View").SmallIcon
		favouritesListView.fullRowSelect = true
		favouritesListView.columns.add "Property" (propPlacerForm.width * 0.84)
		favouritesListView.BackColor = controlColour
		favouritesListView.ContextMenuStrip = listViewRightClickMenu
		favouritesListView.TileSize = dotNetObject "System.Drawing.Size" 80 24
		favouritesListView.HideSelection = false
		
		dotnet.addEventHandler favouritesListView "Click" dispatchOnNavigatorGroupListViewClicked
		
		navigatorTabPage = dotNetObject "TabPage"
		navigatorTabPage.Name = "navigatorTab"
		navigatorTabPage.Text = "Dictionary"
		navigatorTabPage.BackColor = controlColour
		
		navigatorTabPage.Controls.Add navigatorGroupListView
		
		favouritesTabPage = dotNetObject "TabPage"
		favouritesTabPage.Name = "navigatorTab"
		favouritesTabPage.Text = "Favourites"
		favouritesTabPage.BackColor = controlColour
		
		favouritesTabPage.Controls.Add favouritesListView
		
		listViewTabControl = dotNetObject "TabControl"
		listViewTabControl.Dock = (DotNetClass "System.Windows.Forms.DockStyle").Fill
		listViewTabControl.BackColor = controlColour
		listViewTabControl.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		
		dotnet.addEventHandler listViewTabControl "SelectedIndexChanged" dispatchOnListViewTabControlChanged
		
		listViewTabControl.Controls.Add navigatorTabPage
		listViewTabControl.Controls.Add favouritesTabPage
		
		searchTableLayout = dotNetObject "TableLayoutPanel"
		searchTableLayout.ColumnCount = 2
		searchTableLayout.RowCount = 1
		searchTableLayout.Dock = dockStyle.Fill
		searchTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		searchTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		searchTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		searchTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		
		searchLabel = dotNetObject "label"
		searchLabel.text = "Search For..."
		searchLabel.Font = FontMedium
		searchLabel.Dock = dockStyle.Fill
		searchLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		searchLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 2
		
		seachTextBox = dotNetObject "textBox"
		seachTextBox.Dock = dockStyle.Fill
		seachTextBox.Margin = dotNetObject "System.Windows.Forms.Padding" 2
		
		dotnet.addEventHandler seachTextBox "TextChanged" dispatchOnSeachTextBoxTextChanged
		
		MaxFileTableLayout = dotNetObject "TableLayoutPanel"
		MaxFileTableLayout.ColumnCount = 2
		MaxFileTableLayout.RowCount = 1
		MaxFileTableLayout.Dock = dockStyle.Fill
		MaxFileTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		MaxFileTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		MaxFileTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		MaxFileTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		
		MaxFileLabel = dotNetObject "label"
		MaxFileLabel.text = "Max File..."
		MaxFileLabel.Font = FontMedium
		MaxFileLabel.Dock = dockStyle.Fill
		MaxFileLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		MaxFileLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 2
		
		MaxFileCombo = dotNetObject "ToolStripComboBox"
		MaxFileCombo.name = "MaxFileCombo"
		MaxFileCombo.Text = "All"
		MaxFileCombo.width = 256
		MaxFileCombo.MaxDropDownItems = 24
		
		dotnet.addEventHandler MaxFileCombo "SelectedIndexChanged" dispatchOnMaxFileComboChanged
		
		maxFileToolStrip = dotNetObject "ToolStrip"
		maxFileToolStrip.name = "Main Tool Strip"
		maxFileToolStrip.text = "Main Tool Strip"
		maxFileToolStrip.BackColor = controlColour
		maxFileToolStrip.GripStyle = (dotNetClass "System.Windows.Forms.ToolStripGripStyle").Hidden
		maxFileToolStrip.Items.AddRange #(MaxFileCombo)
		
		placementGroupBox = dotNetObject "GroupBox"
		placementGroupBox.Text = "Placement"
		placementGroupBox.Dock = dockStyle.Fill
		placementGroupBox.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		
		placementGroupTableLayout = dotNetObject "TableLayoutPanel"
		placementGroupTableLayout.ColumnCount = 2
		placementGroupTableLayout.RowCount = 1
		placementGroupTableLayout.Dock = dockStyle.Fill
		placementGroupTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		placementGroupTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		placementGroupTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		placementGroupTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		
		hideCollisionCheckBox = dotNetObject "CheckBox"
		hideCollisionCheckBox.Text = "Hide Collision"
		hideCollisionCheckBox.Font = FontMedium
		hideCollisionCheckBox.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		hideCollisionCheckBox.CheckAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleRight
		hideCollisionCheckBox.Dock = dockStyle.Fill
		hideCollisionCheckBox.Margin = dotNetObject "System.Windows.Forms.Padding" 2
		hideCollisionCheckBox.Checked = true
		
		placeButton = dotNetObject "Button"
		placeButton.Text = "Place Selected"
		placeButton.Dock = dockStyle.Fill
		placeButton.Margin = dotNetObject "System.Windows.Forms.Padding" 2
		placeButton.FlatStyle = FlatStyle.System
		
		dotnet.addEventHandler placeButton "Click" dispatchOnPlaceButtonClicked
		
		convertGroupBox = dotNetObject "GroupBox"
		convertGroupBox.Text = "Conversion Tools"
		convertGroupBox.Dock = dockStyle.Fill
		convertGroupBox.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		
		convertGroupMainTableLayout = dotNetObject "TableLayoutPanel"
		convertGroupMainTableLayout.ColumnCount = 1
		convertGroupMainTableLayout.RowCount = 2
		convertGroupMainTableLayout.Dock = dockStyle.Fill
		convertGroupMainTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		convertGroupMainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Percent 66)
		convertGroupMainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Percent 33)
		convertGroupMainTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		
		convertGroupSubTableLayout = dotNetObject "TableLayoutPanel"
		convertGroupSubTableLayout.ColumnCount = 2
		convertGroupSubTableLayout.RowCount = 2
		convertGroupSubTableLayout.Dock = dockStyle.Fill
		convertGroupSubTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		convertGroupSubTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		convertGroupSubTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		convertGroupSubTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Percent 50)
		convertGroupSubTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Percent 50)
		convertGroupSubTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		
		testSceneButton = dotNetObject "Button"
		testSceneButton.Text = "Test Scene"
		testSceneButton.Dock = dockStyle.Fill
		testSceneButton.FlatStyle = FlatStyle.System
		testSceneButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		
		dotnet.addEventHandler testSceneButton "Click" dispatchOnTestSceneButtonClicked
		
		replaceAllButton = dotNetObject "Button"
		replaceAllButton.Text = "Replace All"
		replaceAllButton.Tag = dotNetMXSValue true
		replaceAllButton.Dock = dockStyle.Fill
		replaceAllButton.FlatStyle = FlatStyle.System
		replaceAllButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		
		dotnet.addEventHandler replaceAllButton "Click" dispatchOnReplaceClicked

		replaceSelectedButton = dotNetObject "Button"
		replaceSelectedButton.Text = "Replace Selected"
		replaceSelectedButton.Tag = dotNetMXSValue false
		replaceSelectedButton.Dock = dockStyle.Fill
		replaceSelectedButton.FlatStyle = FlatStyle.System
		replaceSelectedButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		
		dotnet.addEventHandler replaceSelectedButton "Click" dispatchOnReplaceClicked

		selectSimilarButton = dotNetObject "Button"
		selectSimilarButton.Text = "Select Similar"
		selectSimilarButton.name = "scene"
		selectSimilarButton.Dock = dockStyle.Fill
		selectSimilarButton.FlatStyle = FlatStyle.System
		selectSimilarButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		
		dotnet.addEventHandler selectSimilarButton "Click" dispatchOnSelectClicked

		selectSimilarFromButton = dotNetObject "Button"
		selectSimilarFromButton.Text = "Select Similar From List"
		selectSimilarFromButton.name = "list"
		selectSimilarFromButton.Dock = dockStyle.Fill
		selectSimilarFromButton.FlatStyle = FlatStyle.System
		selectSimilarFromButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		
		dotnet.addEventHandler selectSimilarFromButton "Click" dispatchOnSelectClicked
		
		detailsTableLayout = dotNetObject "TableLayoutPanel"
		detailsTableLayout.ColumnCount = 1
		detailsTableLayout.RowCount = 2
		detailsTableLayout.Dock = dockStyle.Fill
		detailsTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		detailsTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 240)
		detailsTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 200)
		detailsTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		
		propertiesListView = dotNetObject "ListView"
		propertiesListView.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		propertiesListView.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		propertiesListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None
		propertiesListView.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		propertiesListView.ShowItemToolTips = true
		propertiesListView.MultiSelect = false
		propertiesListView.view = (dotNetClass "System.Windows.Forms.View").Details
		propertiesListView.fullRowSelect = true
		propertiesListView.columns.add "Property" 130 --(propPlacerForm.width * 0.84)
		propertiesListView.columns.add "Value" (propPlacerForm.width - 167)
		propertiesListView.BackColor = controlColour
		
		errorIconImageList =(createImageList (getFiles (RsConfigGetWildWestDir()+"\\script\\max\\rockstar_london\\helpers\\RSV_PropDictionary\\*Image*")) size:[16,16])
		
		propertiesListView.SmallImageList = errorIconImageList
		
		wikiButton = dotNetObject "Button"
		wikiButton.Text = "Wiki Help"
		wikiButton.Dock = dockStyle.Fill
		wikiButton.FlatStyle = FlatStyle.System
		wikiButton.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		
		dotnet.addEventHandler wikiButton "Click" dispatchOnWikiButtonClicked
		
		TXDListView = dotNetObject "ListView"
		TXDListView.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		TXDListView.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		TXDListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None
		TXDListView.Margin = dotNetObject "System.Windows.Forms.Padding" 2
		TXDListView.ShowItemToolTips = true
		TXDListView.MultiSelect = false
		TXDListView.view = (dotNetClass "System.Windows.Forms.View").Details
		TXDListView.fullRowSelect = true
		TXDListView.columns.add "Property" 130
		TXDListView.columns.add "Value" (propPlacerForm.width - 167)
		TXDListView.BackColor = controlColour
		TXDListView.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		TXDListView.SmallImageList = errorIconImageList
		
		detailsThumnailLabel = dotNetObject "label"
		detailsThumnailLabel.text = "Thumnail"
		detailsThumnailLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		detailsThumnailLabel.Font = FontMedium
		detailsThumnailLabel.Dock = dockStyle.Fill
		detailsThumnailLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").TopLeft
		detailsThumnailLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		
		propInfoGroupTableLayout = dotNetObject "TableLayoutPanel"
		propInfoGroupTableLayout.ColumnCount = 1
		propInfoGroupTableLayout.RowCount = 2
		propInfoGroupTableLayout.Dock = dockStyle.Fill
		propInfoGroupTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		propInfoGroupTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 220)
		propInfoGroupTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 30)
		propInfoGroupTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		propInfoGroupTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		
		propertiesTabPage = dotNetObject "TabPage"
		propertiesTabPage.Name = "propertiesTab"
		propertiesTabPage.Text = "Properties & States"
		propertiesTabPage.BackColor = controlColour
		
		thumbnailTabPage = dotNetObject "TabPage"
		thumbnailTabPage.Name = "thumbnailTab"
		thumbnailTabPage.Text = "Thumbnail"
		thumbnailTabPage.BackColor = controlColour
		
		TXDListTabPage = dotNetObject "TabPage"
		TXDListTabPage.Name = "TXDTab"
		TXDListTabPage.Text = "TXD List"
		TXDListTabPage.BackColor = controlColour
		
		detailsTabControl = dotNetObject "TabControl"
		detailsTabControl.Dock = (DotNetClass "System.Windows.Forms.DockStyle").Fill
		detailsTabControl.BackColor = controlColour
		detailsTabControl.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		
		detailsTabControl.Controls.Add propertiesTabPage
		detailsTabControl.Controls.Add TXDListTabPage
		detailsTabControl.Controls.Add thumbnailTabPage
		
		propInfoGroupTableLayout.Controls.Add propertiesListView 0 0
		propInfoGroupTableLayout.Controls.Add wikiButton 0 1
		
		propertiesTabPage.Controls.Add propInfoGroupTableLayout
		thumbnailTabPage.Controls.Add detailsThumnailLabel
		TXDListTabPage.Controls.Add TXDListView
		
		convertGroupSubTableLayout.Controls.Add replaceAllButton 0 0
		convertGroupSubTableLayout.Controls.Add replaceSelectedButton 1 0
		convertGroupSubTableLayout.Controls.Add selectSimilarButton 0 1
		convertGroupSubTableLayout.Controls.Add selectSimilarFromButton 1 1
		
		convertGroupMainTableLayout.Controls.Add convertGroupSubTableLayout 0 0
		convertGroupMainTableLayout.Controls.Add testSceneButton 0 1
		
		convertGroupBox.Controls.Add convertGroupMainTableLayout
		
		placementGroupTableLayout.Controls.Add hideCollisionCheckBox 0 0
		placementGroupTableLayout.Controls.Add placeButton 1 0
		
		placementGroupBox.Controls.Add placementGroupTableLayout
		
		searchTableLayout.Controls.Add searchLabel 0 0
		searchTableLayout.Controls.Add seachTextBox 1 0
		
		MaxFileTableLayout.Controls.Add MaxFileLabel 0 0
		MaxFileTableLayout.Controls.Add maxFileToolStrip 1 0
		
		navigatorGroupTableLayout.Controls.Add listViewTabControl 0 0
		navigatorGroupTableLayout.Controls.Add searchTableLayout 0 1
		navigatorGroupTableLayout.Controls.Add MaxFileTableLayout 0 2
		
		leftTableLayout.Controls.Add navigatorGroupTableLayout 0 0
		leftTableLayout.Controls.Add placementGroupBox 0 1
		leftTableLayout.Controls.Add convertGroupBox 0 2
		
		mainTableLayout.Controls.Add leftTableLayout 0 0
		mainTableLayout.Controls.Add detailsLabel 0 1
		mainTableLayout.Controls.Add detailsTabControl 0 2
		
		propPlacerForm.controls.add mainTableLayout
		
		masterStateArray = dictionaryOps.readMasterStateFile dictionaryOps.masterStateFile
		
		local level = levelconfig.level
		
		if level != undefined then
		(
			
			
			dictionaries = dictionaryOps.getDictionaries level
			namesAndMaxfiles = dictionaryOps.getObjectNames dictionaries
			
			initialiseListView() 
			initialiseTXDListView()
			
			defaultFavourites = dictionaryOps.loadDefaultFavourites listArray favouritesArray
			
			updateListView favouritesListView favouritesArray
		)
		
		currentListView = "dictionary"
		
		propPlacerForm.ShowModeless()
		propPlacerForm
	)
)

if init_propPlacer_form != undefined then
(
	init_propPlacer_form.Close()

)

init_RSLDN_PropPlacer = RSLDN_PropPlacer()

init_propPlacer_form = init_RSLDN_PropPlacer.createForm()
