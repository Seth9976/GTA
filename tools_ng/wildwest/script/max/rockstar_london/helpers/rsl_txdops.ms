
fileIn (RsConfigGetWildWestDir() + "script/max/Rockstar_London/Utils/RSL_reporter.ms")
filein (RsConfigGetWildWestDir() + "script/max/Rockstar_London/pipeline/RSL_LevelConfig.ms")

global init_RSL_TXDOps

struct RSL_TXDOps
(
-- 	mouseDown = false,
-- 	offset,
	
	reporterOps = RSL_reporter(),
	
	TXDList = #(#(),#()),
	TXDStoreArray = #(#(),#()),
	
	viewerDefinition = #("Name","Obj","K"),
	restoreDefinition = #("Name","Obj"),
	
	mapRoot = project.root + "\\Payne_Art\\Maps\\",
	levels = #(#(),#()),
	
	tempITDDir = rsConfig.toolsbin + "\\tempITD\\",
	
	localConfigINI = (RsConfigGetWildWestDir() + "script/max/Rockstar_London/helpers/TXDOps.ini" ),
	
	iconArray = getFiles (RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/TXDOps*.png"),
	
	currentTool,
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= dotNet control variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	TXDOpsForm,mainTableLayout,
	
	viewCheckButton,findCheckButton,
-- 	mainToolStrip,toolStripViewButton,toolStripFindButton,toolStripRenameButton,
	
	viewerListView,viewerIsolateCheckBox,viewerCheckBox,viewerRestoreButton,
	
	createTXDForm,TXDNameTextBox,
	
	restoreTXDForm,restoreListView,
	
	finderListBox,finderTextBox,finderLevelFiles,finderPropFiles,finderInteriorFiles,
	
	processForm,progress1,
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
	FontSmall = dotNetObject "System.Drawing.Font" "Small Fonts" 6.0 (dotNetClass "System.Drawing.FontStyle").Regular,	--Regular --Italic
	
	fn loadProgress =
	(
		processForm = dotNetObject "MaxCustomControls.MaxForm"
		
		processForm.Size = dotNetObject "System.Drawing.Size" 256 60
		processForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").CenterScreen
		processForm.FormBorderStyle = (dotNetClass "System.Windows.Forms.FormBorderStyle").FixedToolWindow
		processForm.Name = "loadProgress"
		processForm.Text = "Collecting Textures"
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
	
	fn readLocalConfigINI =
	(
		local INIFile = getFiles localConfigINI
		
		if INIFile.count > 0 then
		(
			local formPosition = readValue ((getINISetting localConfigINI "Main" "Position") as stringStream)
			
			TXDOpsForm.location.x = formPosition.x
			TXDOpsForm.location.y = formPosition.y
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
		
		setINISetting localConfigINI "Main" "Position" ([TXDOpsForm.location.x,TXDOpsForm.location.y] as string)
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
	
	fn assignBackGroundImage control file =
	(
		if file != undefined then
		(
			local imageClass = dotNetClass "System.Drawing.Image"
			local temp = imageClass.FromFile file
			
			control.BackGroundImage = (dotNetObject "System.Drawing.Bitmap" temp)
			
			temp.Dispose()
			temp = undefined
		)
	),
	
	fn getIconByName name =
	(
		local result = undefined
		
		local index = findItem iconArray (scriptsPath + "Payne\\images\\TXDOps_" + name + "Icon.png")
		
		if index != 0 then
		(
			result = iconArray[index]
		)
		result
	),
	
	fn initListView lv layoutDefinition = -- initialises the dotNet list view and sets up the layout based on the items in the layoutDefinition array
	(
		lv.columns.Clear()
		lv.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Nonclickable
		lv.backColor = controlColour_dark1
		lv.view = (dotNetClass "System.Windows.Forms.View").Details
		lv.fullRowSelect = true
		lv.HideSelection = false
		
		for definition in layoutDefinition do
		(
			lv.columns.add definition ((GetTextExtent definition).x + 18)
		)
	),
	
	mapped fn assignTXD object TXD =
	(
		if (isValidNode object) then
		(
			if (getAttrClass object) == "Gta Object" then
			(
				local index = getattrindex "Gta Object" "TXD"
				
				setAttr object index TXD
			)
		)
	),
	
	fn unpackITD =
	(
		filein (RsConfigGetWildWestDir() + "script/max/Rockstar_London/pipeline/RSL_LevelConfig.ms")
		
		local IMGPath = ""
		local filename = getFilenameFile maxFileName
		
		if filename != "" then
		(
			case levelConfig.imagetype of
			(
				default:print levelConfig.imagetype
				"interiors":
				(
					IMGPath = project.independent + "\\levels\\" + levelConfig.level + "\\interiors\\" + filename + ".rpf"
				)
				"props":
				(
					IMGPath = project.independent + "\\levels\\" + levelConfig.level + "\\props\\" + filename + ".rpf"
				)
				"":
				(
					IMGPath = project.independent + "\\levels\\" + levelConfig.level + "\\" + filename + ".rpf"
				)
			)
			
			if (getFiles IMGPath).count == 1 then
			(
				local tempDir = getDirectories tempITDDir
				local okToContinue = true
				
				if tempDir.count ==  0 then
				(
					okToContinue = makeDir tempITDDir
				)
				
				print okToContinue
				
				if okToContinue then
				(
					for file in (getFiles (tempITDDir + "*.*")) do
					(
						try (deleteFile file) catch (print ("failed to delete " + file))
					)
					
					--print ((rsConfig.toolsbin + "\\bin\\ragebuilder_0327.exe " + rsConfig.toolsbin + "\\bin\\script\\ExtractTXDs.rbs -input " + IMGPath + " -output " + tempITDDir) startPath:(rsConfig.toolsbin + "\\bin\\"))
					
					hiddenDOSCommand (rsConfig.toolsbin + "\\bin\\ragebuilder_0327.exe " + rsConfig.toolsbin + "\\bin\\script\\ExtractTXDs.rbs -input " + IMGPath + " -output " + tempITDDir) startPath:(rsConfig.toolsbin + "\\bin\\")
				)
				else
				(
					messageBox ("Failed to create " + tempITDDir) title:"Error..."
				)
			)
			else
			(
				messageBox ("Failed to find...\n" + IMGPath) title:"Error..."
			)
		)
		else
		(
			messageBox "The scene has not been saved. Only scenes with a file name can be processed." title:"Error..."
		)
	),
	
	
	
	
	
	
	
	
	
	fn populateViewerList = -- populates the dotNet list view using itmes from the surfaceTypes array
	(
		viewerListView.Items.Clear()
		
		local listViewRange = #()
		local width = 0
		local width2 = 0
		
		unpackITD()
		
		for i = 1 to TXDList[1].count do
		(
			local name = TXDList[1][i]
			local count = TXDList[2][i].count
			local value = (getFileSize (tempITDDir + name + ".itd")) / 1024.0
			
			local match = matchPattern name pattern:"CHANGEME"
			
			local listItem = dotNetObject "System.Windows.Forms.ListViewItem" name
			
			if match then
			(
				listItem.backColor = errorColour
			)
			else
			(
				listItem.backColor = controlColour_dark1
			)
			
			local subItem = listItem.SubItems.add (count as string)
			local subItem = listItem.SubItems.add (value as string)
			
			append listViewRange listItem
			
			local nameWidth = (GetTextExtent name).x
			local valueWidth = (GetTextExtent (value as string)).x
			
			if nameWidth > width then width = nameWidth
			if valueWidth > width2 then width2 = valueWidth
		)
		
		viewerListView.columns.Item[0].width = width + ((width as float) * 0.24)
		viewerListView.columns.Item[2].width = width2 + ((width as float) * 0.18)
		
		viewerListView.Items.AddRange listViewRange
	),
	
	fn gatherTXDs selected =
	(
		TXDList = #(#(),#())
		local tmpArray = #(#(),#())
		local objectsToProcess
		
		if selected then
		(
			objectsToProcess = for object in (selection as array) where (classOf object) != XRefObject and (superClassOf object) == geometryClass \
																					  and (GetAttrClass object) == "Gta Object" and (getNodeByname (object.name + "_frag_")) == undefined collect object
		)
		else
		(
			objectsToProcess = for object in objects where (classOf object) != XRefObject and (superClassOf object) == geometryClass\
																	and (GetAttrClass object) == "Gta Object" and (getNodeByname (object.name + "_frag_")) == undefined collect object
		)
		
		for object in objectsToProcess do
		(
			local TXD = reporterOps.getTXD object
			local index = findItem tmpArray[1] TXD
			
			if index == 0 then
			(
				append tmpArray[1] TXD
				append tmpArray[2] #(object)
			)
			else
			(
				append tmpArray[2][index] object
			)
		)
		
		local txdArray = deepCopy tmpArray[1]
		sort txdArray
		
		for item in txdArray do
		(
			local index = findItem tmpArray[1] item
			
			append TXDList[1] item
			append TXDList[2] tmpArray[2][index]
		)
	),
	
	fn populateRestoreListView =
	(
		restoreListView.Items.Clear()
		
		local listViewRange = #()
		local width = 0
		
		for i = 1 to TXDStoreArray[1].count do
		(
			local name = TXDStoreArray[1][i]
			local count = TXDStoreArray[2][i].count
			
			local listItem = dotNetObject "System.Windows.Forms.ListViewItem" name
			local subItem = listItem.SubItems.add (count as string)
			
			append listViewRange listItem
			
			local nameWidth = (GetTextExtent name).x
			if nameWidth > width then width = nameWidth
		)
		
		restoreListView.columns.Item[0].width = width + ((width as float) * 0.24)
		restoreListView.Items.AddRange listViewRange
	),
	
	fn dispatchRestoreClick s e =
	(
		init_RSL_TXDOps.restoreClick s e
	),
	
	fn restoreClick s e =
	(
		if restoreListView.SelectedItems.Count == 1 then
		(
			local index = restoreListView.SelectedIndices.Item[0] + 1
			local objectArray = TXDStoreArray[2][index]
			local TXD = TXDStoreArray[1][index]
			
			assignTXD objectArray TXD
		)
	),
	
	fn dispatchRestoreFormClosing s e =
	(
		init_RSL_TXDOps.restoreFormClosing s e
	),
	
	fn restoreFormClosing s e =
	(
		init_RSL_TXDOps.TXDOpsForm.Enabled = true
		init_RSL_TXDOps.viewerCheckBox.Checked = false
		init_RSL_TXDOps.gatherTXDs init_RSL_TXDOps.viewerCheckBox.Checked
		init_RSL_TXDOps.populateViewerList()
	),
	
	fn dispatchFinishClick s e =
	(
		init_RSL_TXDOps.dispatchFinishClick s e
	),
	
	fn dispatchFinishClick s e =
	(
		init_RSL_TXDOps.restoreTXDForm.Close()
		init_RSL_TXDOps.restoreFormClosing init_RSL_TXDOps.restoreTXDForm ""
	),
	
	fn createRestoreTXDForm =
	(
		TXDOpsForm.Enabled = false
		
		restoreTXDForm = dotNetObject "MaxCustomControls.MaxForm"
		restoreTXDForm.Size = dotNetObject "System.Drawing.Size" 192 370
		restoreTXDForm.FormBorderStyle = formBorderStyle.SizableToolWindow --FixedToolWindow --None
		restoreTXDForm.Name = "restoreTXDForm"
		restoreTXDForm.Text = (" RS Restore TXDs")
		restoreTXDForm.ShowInTaskbar = False
		restoreTXDForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		
		dotnet.addEventHandler restoreTXDForm "FormClosing" dispatchRestoreFormClosing
		
		restoreTableLayout = dotNetObject "TableLayoutPanel"
		restoreTableLayout.ColumnCount = 1
		restoreTableLayout.RowCount = 3
		restoreTableLayout.Dock = dockStyle.Fill
		restoreTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		restoreTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.percent 50)
		restoreTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		restoreTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		restoreTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		restoreTableLayout.AutoSize = true
		
		restoreListView = dotNetObject "ListView"
		restoreListView.Dock = dockStyle.Fill
		restoreListView.BackColor = controlColour_dark1
		restoreListView.Font = FontMedium
		restoreListView.MultiSelect = false
		
		restoreButton = dotNetObject "Button"
		restoreButton.text = toUpper "Restore Selected"
		restoreButton.Font = FontSmall
		restoreButton.BackColor = controlColour
		restoreButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		restoreButton.FlatAppearance.CheckedBackColor = warningColour
		restoreButton.Dock = dockStyle.fill
		restoreButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		restoreButton.AutoSize = true
		restoreButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler restoreButton "click" dispatchRestoreClick
		
		restoreFinishButton = dotNetObject "Button"
		restoreFinishButton.text = toUpper "Finish"
		restoreFinishButton.Font = FontSmall
		restoreFinishButton.BackColor = controlColour
		restoreFinishButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		restoreFinishButton.FlatAppearance.CheckedBackColor = warningColour
		restoreFinishButton.Dock = dockStyle.fill
		restoreFinishButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		restoreFinishButton.AutoSize = true
		restoreFinishButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler restoreFinishButton "click" dispatchFinishClick
		
		restoreTableLayout.Controls.Add restoreListView 0 0
		restoreTableLayout.Controls.Add restoreButton 0 1
		restoreTableLayout.Controls.Add restoreFinishButton 0 2
		
		restoreTXDForm.Controls.Add restoreTableLayout
		
		initListView restoreListView restoreDefinition 
		populateRestoreListView()
		
		restoreTXDForm.ShowModeless()
		
		restoreTXDForm
	),
	
	fn dispatchCreateTXDFormClosing s e =
	(
		init_RSL_TXDOps.createTXDFormClosing s e
	),
	
	fn createTXDFormClosing s e =
	(
		init_RSL_TXDOps.TXDOpsForm.Enabled = true
		init_RSL_TXDOps.viewerCheckBox.Checked = false
		init_RSL_TXDOps.gatherTXDs init_RSL_TXDOps.viewerCheckBox.Checked
		init_RSL_TXDOps.populateViewerList()
	),
	
	fn dispatchCreateButtonClick s e =
	(
		init_RSL_TXDOps.createButtonClick s e
	),
	
	fn createButtonClick s e =
	(
		local objectArray = selection as array
		
		if objectArray.count > 0 and TXDNameTextBox.Text != "" then
		(
			assignTXD objectArray TXDNameTextBox.Text 
			
			init_RSL_TXDOps.createTXDForm.Close()
		)
	),
	
	fn dispatchCancelButtonClick s e =
	(
		init_RSL_TXDOps.cancelButtonClick s e
	),
	
	fn cancelButtonClick s e =
	(
		init_RSL_TXDOps.createTXDForm.Close()
	),
	
	fn createCreateTXDForm =
	(
		TXDOpsForm.Enabled = false
		
		createTXDForm = dotNetObject "MaxCustomControls.MaxForm"
		createTXDForm.Size = dotNetObject "System.Drawing.Size" 192 80
		createTXDForm.FormBorderStyle = formBorderStyle.SizableToolWindow --FixedToolWindow --None
		createTXDForm.Name = "createTXDForm"
		createTXDForm.Text = (" RS Create TXD")
		createTXDForm.ShowInTaskbar = False
		createTXDForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		
		local newLocation = dotNetObject "System.Drawing.Point" TXDOpsForm.location.x (TXDOpsForm.location.y + TXDOpsForm.height)
		
		createTXDForm.location = newLocation
		
		dotnet.addEventHandler createTXDForm "FormClosing" dispatchCreateTXDFormClosing
		
		createTableLayout = dotNetObject "TableLayoutPanel"
		createTableLayout.ColumnCount = 1
		createTableLayout.RowCount = 2
		createTableLayout.Dock = dockStyle.Fill
		createTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		createTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		createTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		createTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		createTableLayout.AutoSize = true
		
		TXDNameTextBox = dotNetObject "TextBox"
		TXDNameTextBox.Dock = dockStyle.Fill
		TXDNameTextBox.BackColor = controlColour
		
		okCancelTableLayout = dotNetObject "TableLayoutPanel"
		okCancelTableLayout.ColumnCount = 2
		okCancelTableLayout.RowCount = 1
		okCancelTableLayout.Dock = dockStyle.Fill
		okCancelTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		okCancelTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		okCancelTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		okCancelTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		okCancelTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		okCancelTableLayout.AutoSize = true
		
		createButton = dotNetObject "Button"
		createButton.text = toUpper "Create"
		createButton.Font = FontSmall
		createButton.BackColor = controlColour
		createButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		createButton.FlatAppearance.CheckedBackColor = warningColour
		createButton.Dock = dockStyle.fill
		createButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		createButton.AutoSize = true
		createButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler createButton "click" dispatchCreateButtonClick
		
		cancelButton = dotNetObject "Button"
		cancelButton.text = toUpper "Cancel"
		cancelButton.Font = FontSmall
		cancelButton.BackColor = controlColour
		cancelButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		cancelButton.FlatAppearance.CheckedBackColor = warningColour
		cancelButton.Dock = dockStyle.fill
		cancelButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		cancelButton.AutoSize = true
		cancelButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler cancelButton "click" dispatchCancelButtonClick
		
		okCancelTableLayout.Controls.Add createButton 0 0
		okCancelTableLayout.Controls.Add cancelButton 1 0
		
		createTableLayout.Controls.Add TXDNameTextBox 0 0
		createTableLayout.Controls.Add okCancelTableLayout 0 1
		
		createTXDForm.Controls.Add createTableLayout
		
		createTXDForm.ShowModeless()
		
		createTXDForm
	),
	
	fn dispatchViewerListViewClick s e =
	(
		init_RSL_TXDOps.viewerListViewClick s e
	),
	
	fn viewerListViewClick s e =
	(
		if s.SelectedItems.count > 0 then
		(
			
		)
	),
	
	fn dispatchviewerListViewDoubleClick s e =
	(
		init_RSL_TXDOps.viewerListViewDoubleClick s e
	),
	
	fn viewerListViewDoubleClick s e =
	(
		if s.SelectedItems.count > 0 then
		(
			local index = s.SelectedIndices.Item[0] + 1
			
			select TXDList[2][index]
			
			if viewerIsolateCheckBox.Checked then
			(
				for object in objects do
				(
					if object.isSelected then
					(
						object.isHidden = false
					)
					else
					(
						object.isHidden = true
					)
				)
			)
		)
	),
	
	fn dispatchViewerStoreClick s e =
	(
		init_RSL_TXDOps.viewerStoreClick s e
	),
	
	fn viewerStoreClick s e =
	(
		TXDStoreArray = deepCopy TXDList
		
		if TXDStoreArray[1].count > 0 then
		(
			viewerRestoreButton.enabled = true
		)
	),
	
	fn dispatchViewerRestoreClick s e =
	(
		init_RSL_TXDOps.viewerRestoreClick s e
	),
	
	fn viewerRestoreClick s e =
	(
		createRestoreTXDForm()
	),
	
	fn dispatchViewerCreateClick s e =
	(
		init_RSL_TXDOps.viewerCreateClick s e
	),
	
	fn viewerCreateClick s e =
	(
		local objectArray = selection as array
		
		if objectArray.count > 0 then
		(
			createCreateTXDForm()
		)
		else
		(
			messageBox "No objects selected." title:"Error..."
		)
	),
	
	fn dispatchViewerAssignClick s e =
	(
		init_RSL_TXDOps.viewerAssignClick s e
	),
	
	fn viewerAssignClick s e =
	(
		if viewerListView.SelectedItems.count == 1 then
		(
			local objectArray = selection as array
			if objectArray.count > 0 then
			(
				local TXD = viewerListView.SelectedItems.Item[0].Text
				
				assignTXD objectArray TXD
				
				gatherTXDs viewerCheckBox.Checked
				
				populateViewerList()
			)
			else
			(
				messageBox "No objects selected." title:"Error..."
			)
		)
	),
	
	fn dispatchViewerChanged s e =
	(
		init_RSL_TXDOps.viewerChanged s e
	),
	
	fn viewerChanged s e =
	(
		gatherTXDs viewerCheckBox.Checked
		
		populateViewerList()
	),
	
	fn viewerControls =
	(
		viewerTableLayout = dotNetObject "TableLayoutPanel"
		viewerTableLayout.ColumnCount = 1
		viewerTableLayout.RowCount = 7
		viewerTableLayout.Dock = dockStyle.Fill
		viewerTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		viewerTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.percent 50)
		viewerTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		viewerTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		viewerTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		viewerTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		viewerTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		viewerTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		viewerTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		viewerTableLayout.AutoSize = true
		
		viewerListView = dotNetObject "ListView"
		viewerListView.Dock = dockStyle.Fill
		viewerListView.BackColor = controlColour_dark1
		viewerListView.Font = FontMedium
		viewerListView.MultiSelect = false
		
		dotnet.addEventHandler viewerListView "click" dispatchViewerListViewClick
		dotnet.addEventHandler viewerListView "DoubleClick" dispatchviewerListViewDoubleClick
		
		viewerIsolateCheckBox = dotNetObject "CheckBox"
		viewerIsolateCheckBox.text = toUpper "Isolate On Select"
		viewerIsolateCheckBox.Font = FontSmall
		viewerIsolateCheckBox.Dock = dockStyle.Fill
-- 		viewerIsolateCheckBox.CheckAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleRight
		viewerIsolateCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
		viewerIsolateCheckBox.FlatAppearance.CheckedBackColor = warningColour
		viewerIsolateCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		viewerCheckBox = dotNetObject "CheckBox"
		viewerCheckBox.text = toUpper "Selected Objects"
		viewerCheckBox.Font = FontSmall
		viewerCheckBox.Dock = dockStyle.Fill
-- 		viewerCheckBox.CheckAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleRight
		viewerCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
		viewerCheckBox.FlatAppearance.CheckedBackColor = warningColour
		viewerCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler viewerCheckBox "CheckedChanged" dispatchViewerChanged
		
		viewerStoreTableLayout = dotNetObject "TableLayoutPanel"
		viewerStoreTableLayout.ColumnCount = 2
		viewerStoreTableLayout.RowCount = 1
		viewerStoreTableLayout.Dock = dockStyle.Fill
		viewerStoreTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		viewerStoreTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		viewerStoreTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		viewerStoreTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		viewerStoreTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		viewerStoreTableLayout.AutoSize = true
		
		viewerStoreButton = dotNetObject "Button"
		viewerStoreButton.text = toUpper "Store TXDs"
		viewerStoreButton.Font = FontSmall
		viewerStoreButton.BackColor = controlColour
		viewerStoreButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		viewerStoreButton.FlatAppearance.CheckedBackColor = warningColour
		viewerStoreButton.Dock = dockStyle.fill
		viewerStoreButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		viewerStoreButton.AutoSize = true
		viewerStoreButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler viewerStoreButton "click" dispatchViewerStoreClick
		
		viewerRestoreButton = dotNetObject "Button"
		viewerRestoreButton.text = toUpper "Restore TXDs"
		viewerRestoreButton.Font = FontSmall
		viewerRestoreButton.BackColor = controlColour
		viewerRestoreButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		viewerRestoreButton.FlatAppearance.CheckedBackColor = warningColour
		viewerRestoreButton.Dock = dockStyle.fill
		viewerRestoreButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		viewerRestoreButton.AutoSize = true
		viewerRestoreButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler viewerRestoreButton "click" dispatchViewerRestoreClick
		
		if TXDStoreArray[1].count == 0 then
		(
			viewerRestoreButton.enabled = false
		)
		
		viewerStoreTableLayout.Controls.Add viewerStoreButton 0 0
		viewerStoreTableLayout.Controls.Add viewerRestoreButton 1 0
		
		viewerCreateButton = dotNetObject "Button"
		viewerCreateButton.text = toUpper "Create New TXD"
		viewerCreateButton.Font = FontSmall
		viewerCreateButton.BackColor = controlColour
		viewerCreateButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		viewerCreateButton.FlatAppearance.CheckedBackColor = warningColour
		viewerCreateButton.Dock = dockStyle.fill
		viewerCreateButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		viewerCreateButton.AutoSize = true
		viewerCreateButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler viewerCreateButton "click" dispatchViewerCreateClick
		
		viewerAssignButton = dotNetObject "Button"
		viewerAssignButton.text = toUpper "Assign Selected Objects"
		viewerAssignButton.Font = FontSmall
		viewerAssignButton.BackColor = controlColour
		viewerAssignButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		viewerAssignButton.FlatAppearance.CheckedBackColor = warningColour
		viewerAssignButton.Dock = dockStyle.fill
		viewerAssignButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		viewerAssignButton.AutoSize = true
		viewerAssignButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler viewerAssignButton "click" dispatchViewerAssignClick
		
		viewerButton = dotNetObject "Button"
		viewerButton.text = toUpper "Update"
		viewerButton.Font = FontSmall
		viewerButton.BackColor = controlColour
		viewerButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		viewerButton.FlatAppearance.CheckedBackColor = warningColour
		viewerButton.Dock = dockStyle.fill
		viewerButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		viewerButton.AutoSize = true
		viewerButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler viewerButton "click" dispatchViewerChanged
		
		viewerTableLayout.Controls.Add viewerListView 0 0
		viewerTableLayout.Controls.Add viewerIsolateCheckBox 0 1
		viewerTableLayout.Controls.Add viewerCheckBox 0 2
		viewerTableLayout.Controls.Add viewerStoreTableLayout 0 3
		viewerTableLayout.Controls.Add viewerCreateButton 0 4
		viewerTableLayout.Controls.Add viewerAssignButton 0 5
		viewerTableLayout.Controls.Add viewerButton 0 6
		
		gatherTXDs viewerCheckBox.Checked
		
		initListView viewerListView viewerDefinition
		populateViewerList()
		
		viewerTableLayout
	),
	
	
	
	
	
	
	
	
	fn gatherLevelNames = 
	(
		local mapDirectories = getDirectories (mapRoot + "*")
		
		for directory in mapDirectories do
		(
			local dataStream = directory as stringStream
			skipToString dataStream "\\Maps\\"
			local mapName = readDelimitedString dataStream "\\"
			
			append levels[1] mapName
			append levels[2] directory
		)
	),
	
	fn findTXD TXD map level props interiors =
	(
		local levelFiles = #()
		local propFiles = #()
		local interiorFiles = #()
		
		local queryStream = stringStream ""
		format "About to search for % in %\n" TXD map to:queryStream
		
		if level then
		(
			levelFiles = getFiles (map + "*.max")
			format "Level Files:%\n" levelFiles.count to:queryStream
		)
		else
		(
			format "Level Files:Skipping...\n" to:queryStream
		)
		if props then
		(
			propFiles = getFiles (map + "props\\*.max")
			format "Prop Files:%\n" propFiles.count to:queryStream
		)
		else
		(
			format "Prop Files:Skipping...\n" to:queryStream
		)
		if interiors then
		(
			interiorFiles = getFiles (map + "interiors\\*.max")
			format "Interior Files:%\n" interiorFiles.count to:queryStream
		)
		else
		(
			format "Interior Files:Skipping...\n" to:queryStream
		)
		
		levelFiles += propFiles + interiorFiles
		
		local okToContinue = queryBox queryStream title:"Ok To Continue?"
		
		if okToContinue then
		(
			local foundTXD = false
			
			loadProgress()
			
			for file in levelFiles while not foundTXD do
			(
				local fileLoaded = loadMaxFile file quiet:true
				
				if fileLoaded then
				(
					processForm.Text = "Searching:" + (filenameFromPath file)
					progress1.Value = 0.0
					
					local objectsToProcess = for object in objects where (classOf object) != XRefObject and (superClassOf object) == geometryClass \
																							and (GetAttrClass object) == "Gta Object" collect object
					
					for i = 1 to objectsToProcess.count do
					(
						local object = objectsToProcess[i]
						local currentTXD = reporterOps.getTXD object
						
						local match = matchPattern currentTXD pattern:TXD
						
						if match then foundTXD = true
						
						progress1.Value = (100.0 * i/objectsToProcess.count)
					)
				)
				else
				(
					format "% could not be loaded\n" file
				)
			)
			
			processForm.Close()
			
			if foundTXD then
			(
				messageBox (TXD + " found in " + maxFileName + ".") title:"Success..."
			)
			else
			(
				messageBox (TXD + " could not be found. Make sure you have checked Include Props and Interiors.") title:"TXD Not Found..."
			)
		)
	),
	
	fn dispatchFinderPressed s e =
	(
		init_RSL_TXDOps.finderPressed s e
	),
	
	fn finderPressed s e =
	(
		if finderTextBox.Text != "" and finderTextBox.Text != undefined then
		(
-- 			print finderTextBox.Text
			local index = findItem levels[1] finderListBox.selectedItem
			
			local selectedLevel = levels[2][index]
			
			findTXD finderTextBox.Text selectedLevel finderLevelFiles.checked finderPropFiles.checked finderInteriorFiles.checked
		)
	),
	
	fn finderControls =
	(
		finderTableLayout = dotNetObject "TableLayoutPanel"
		finderTableLayout.ColumnCount = 1
		finderTableLayout.RowCount = 8
		
		finderTableLayout.Dock = dockStyle.Fill
		finderTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		finderTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		finderTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.percent 50)
		finderTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		finderTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		finderTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		finderTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		finderTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		finderTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		finderTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		finderTableLayout.AutoSize = true
		
		finderLevelLabel = dotNetObject "Label"
		finderLevelLabel.text = toUpper "Levels"
		finderLevelLabel.Font = FontSmall
		finderLevelLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		gatherLevelNames()
		
		finderListBox = dotNetObject "ListBox"
		finderListBox.Dock = dockStyle.Fill
		finderListBox.BackColor = controlColour_dark1
		finderListBox.Font = FontMedium
		finderListBox.Sorted = false
		finderListBox.Items.AddRange levels[1]
		
		local index = findItem levels[1] LevelConfig.level
		
		if index != undefined then
		(
			finderListBox.SelectedIndex = index - 1
		)
		
		finderNameLabel = dotNetObject "Label"
		finderNameLabel.text = toUpper "TXD Name"
		finderNameLabel.Font = FontSmall
		finderNameLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		finderTextBox = dotNetObject "TextBox"
		finderTextBox.Dock = dockStyle.Fill
		finderTextBox.BackColor = controlColour
		
		finderLevelFiles = dotNetObject "CheckBox"
		finderLevelFiles.text = toUpper "Include Level Files"
		finderLevelFiles.Font = FontSmall
		finderLevelFiles.Dock = dockStyle.Fill
-- 		finderLevelFiles.CheckAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleRight
		finderLevelFiles.FlatAppearance.MouseOverBackColor = mouseOverColour
		finderLevelFiles.FlatAppearance.CheckedBackColor = warningColour
		finderLevelFiles.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		finderPropFiles = dotNetObject "CheckBox"
		finderPropFiles.text = toUpper "Include Prop Files"
		finderPropFiles.Font = FontSmall
		finderPropFiles.Dock = dockStyle.Fill
-- 		finderPropFiles.CheckAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleRight
		finderPropFiles.FlatAppearance.MouseOverBackColor = mouseOverColour
		finderPropFiles.FlatAppearance.CheckedBackColor = warningColour
		finderPropFiles.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		finderInteriorFiles = dotNetObject "CheckBox"
		finderInteriorFiles.text = toUpper "Include Interior Files"
		finderInteriorFiles.Font = FontSmall
		finderInteriorFiles.Dock = dockStyle.Fill
-- 		finderInteriorFiles.CheckAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleRight
		finderInteriorFiles.FlatAppearance.MouseOverBackColor = mouseOverColour
		finderInteriorFiles.FlatAppearance.CheckedBackColor = warningColour
		finderInteriorFiles.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		finderButton = dotNetObject "Button"
		finderButton.text = toUpper "Find TXD"
		finderButton.Font = FontSmall
		finderButton.BackColor = controlColour
		finderButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		finderButton.FlatAppearance.CheckedBackColor = warningColour
		finderButton.Dock = dockStyle.fill
		finderButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		finderButton.AutoSize = true
		finderButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler finderButton "click" dispatchFinderPressed
		
		finderTableLayout.Controls.Add finderLevelLabel 0 0
		finderTableLayout.Controls.Add finderListBox 0 1
		finderTableLayout.Controls.Add finderNameLabel 0 2
		finderTableLayout.Controls.Add finderTextBox 0 3
		finderTableLayout.Controls.Add finderLevelFiles 0 4
		finderTableLayout.Controls.Add finderPropFiles 0 5
		finderTableLayout.Controls.Add finderInteriorFiles 0 6
		finderTableLayout.Controls.Add finderButton 0 7
		
		finderTableLayout
	),
	
	
	
	
	
	
	
	
	
	
	
	
	
	fn dispatchModeCheck s e =
	(
		init_RSL_TXDOps.modeCheck s e
	),
	
	fn modeCheck s e =
	(
		if s.Checked then
		(
			case s.name of
			(
				default:print s.name
				"viewCheckButton":
				(
					findCheckButton.checked = false
					
					if currentTool != undefined then currentTool.Dispose()
					currentTool = viewerControls()
					
					mainTableLayout.Controls.Add currentTool 0 1
					
					TXDOpsForm.Height = 394
				)
				"findCheckButton":
				(
					viewCheckButton.checked = false
					
					if currentTool != undefined then currentTool.Dispose()
					currentTool = finderControls()
					
					mainTableLayout.Controls.Add currentTool 0 1
					
					TXDOpsForm.Height = 400
				)
			)
		)
		else
		(
			if currentTool != undefined then currentTool.Dispose()
			TXDOpsForm.Height = 58
		)
	),
	
	fn dispatchOnFormClosing s e =
	(
		init_RSL_TXDOps.onFormClosing s e
	),
	
	fn onFormClosing s e =
	(
		try (init_RSL_TXDOps.restoreTXDForm.Close())	catch()
		try (init_RSL_TXDOps.createTXDForm.Close())	catch()	
		
		writeLocalConfigINI()
	),
	
	fn createForm = 
	(
		clearListener()
		
		TXDOpsForm = dotNetObject "MaxCustomControls.MaxForm"
		TXDOpsForm.Size = dotNetObject "System.Drawing.Size" 192 58
		TXDOpsForm.MinimumSize = dotNetObject "System.Drawing.Size" 192 58
		TXDOpsForm.FormBorderStyle = formBorderStyle.SizableToolWindow --FixedToolWindow --None
		TXDOpsForm.Name = "TXDOpsForm"
		TXDOpsForm.Text = (" RS TXD Operations")
		TXDOpsForm.ShowInTaskbar = False
		TXDOpsForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		
		dotnet.addEventHandler TXDOpsForm "FormClosing" dispatchOnFormClosing
		
		mainTableLayout = dotNetObject "TableLayoutPanel"
		mainTableLayout.ColumnCount = 1
		mainTableLayout.RowCount = 2
		mainTableLayout.Dock = dockStyle.Fill
		mainTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		mainTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 32)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 32)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.percent 75)
		mainTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		
		modeButtonsTableLayout = dotNetObject "TableLayoutPanel"
		modeButtonsTableLayout.ColumnCount = 2
		modeButtonsTableLayout.RowCount = 1
		modeButtonsTableLayout.Dock = dockStyle.Fill
		modeButtonsTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		modeButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		modeButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		modeButtonsTableLayout.AutoSize = true
		
		viewCheckButton = dotNetObject "CheckBox"
		viewCheckButton.name = "viewCheckButton"
		viewCheckButton.text = toUpper "View"
		viewCheckButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		viewCheckButton.BackColor = controlColour
		viewCheckButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		viewCheckButton.FlatAppearance.CheckedBackColor = warningColour
		viewCheckButton.Font = FontSmall
		viewCheckButton.Dock = dockStyle.Fill
		viewCheckButton.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		viewCheckButton.FlatAppearance.CheckedBackColor = warningColour
		viewCheckButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler viewCheckButton "click" dispatchModeCheck
		
		findCheckButton = dotNetObject "CheckBox"
		findCheckButton.name = "findCheckButton"
		findCheckButton.text = toUpper "Find"
		findCheckButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		findCheckButton.BackColor = controlColour
		findCheckButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		findCheckButton.FlatAppearance.CheckedBackColor = warningColour
		findCheckButton.Font = FontSmall
		findCheckButton.Dock = dockStyle.Fill
		findCheckButton.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		findCheckButton.FlatAppearance.CheckedBackColor = warningColour
		findCheckButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler findCheckButton "click" dispatchModeCheck
		
		modeButtonsTableLayout.Controls.Add viewCheckButton 0 0
		modeButtonsTableLayout.Controls.Add findCheckButton 1 0
		
		mainTableLayout.Controls.Add modeButtonsTableLayout 0 0
		
		TXDOpsForm.Controls.Add mainTableLayout
		
		readLocalConfigINI()
		
		TXDOpsForm.ShowModeless()
		
		TXDOpsForm
	)
)

if TXDOps_Form != undefined then
(
	TXDOps_Form.Close()
	
	try (init_RSL_TXDOps.restoreTXDForm.Close())	catch()
	try (init_RSL_TXDOps.createTXDForm.Close())	catch()	
)

init_RSL_TXDOps = RSL_TXDOps()

TXDOps_Form = init_RSL_TXDOps.createForm()
