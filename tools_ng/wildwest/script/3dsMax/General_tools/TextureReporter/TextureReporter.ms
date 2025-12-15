
/*
	upstream texture locator



*/

filein (RsConfigGetWildWestDir() + "script/3dsMax/_config_files/Wildwest_header.ms")
filein (RsConfigGetWildWestDir() + "script/3dsMax/general_tools/TextureReporter/TextureData.ms")
filein (RsConfigGetWildWestDir() + "script/3dsMax/general_tools/TextureReporter/TextureCSVParser.ms")
filein (RsConfigGetWildWestDir() + "script/3dsMax/general_tools/TextureReporter/TextureReporterOps.ms")
filein "pipeline/util/texturemetatag_utils.ms"	


--///////////////////////////////////////////////////////////////////
--				UI
--///////////////////////////////////////////////////////////////////
--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- ActionList
--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
rollout querySceneUI "Opening Scene"
(
	label lblProcess "Hold on, we're just trying to take you to that objects material now.." offset:[0,10]
)

--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- Scene Diagnosis UI
--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
rollout SceneDiagnosisUI "Scene Diagnosis"
(
	--textureIssueHeaders = #()
	local textureHeaders = #("Texture", "Problem")
	local shaderHeaders = #("Shader", "Problem")
	local dataGridProperties = 
	#( 	(DataPair key:#SelectionMode value:(dotnetclass "System.Windows.Forms.DataGridViewSelectionMode").FullRowSelect),
		(DataPair key:#AllowUserToAddRows value:false),
		(DataPair key:#AllowUserToDeleteRows value:false),
		(DataPair key:#AllowUserToOrderColumns value:false),
		(DataPair key:#AllowUserToResizeRows value:false),
		(DataPair key:#AllowUserToResizeColumns value:true),
		(DataPair key:#AllowDrop value:false),
		(DataPair key:#MultiSelect value:false),
		(DataPair key:#ReadOnly value:true),
		(DataPair key:#EnableHeadersVisualStyles value:false),
		(DataPair key:#ColumnHeadersHeight value:34),
		(DataPair key:#RowHeadersVisible value:false),
		(DataPair key:#autoSizeColumnsMode value:(dotNetClass "System.Windows.Forms.DataGridViewAutoSizeColumnsMode").Fill)
	)
	
	button btnReportDocs "Report types?" align:#right
	group "TextureIssues"
	(
		dotNetControl textureList "System.Windows.Forms.DataGridView" height:200 align:#left
	)
	
	group "Shader Issues"
	(
		dotNetControl shaderList "System.Windows.Forms.DataGridView" height:200 align:#right
	)
	
	local DNknownColour = dotNetClass "system.Drawing.KnownColor"
	local DNcolour = dotNetClass "System.Drawing.Color"
	
	local selColour = DNcolour.fromKnownColor DNknownColour.MenuHighlight
	
	local textCol = (colorMan.getColor #windowText) * 255
	local windowCol = (colorMan.getColor #window) * 255
	local notLoadedCol = if (windowCol[1] < 128) then (windowCol * 1.5) else (windowCol * 0.85)
	
	local textColour = DNcolour.FromArgb textCol[1] textCol[2] textCol[3]
	local backColour = DNcolour.FromArgb windowCol[1] windowCol[2] windowCol[3]
	local altBackColour = DNcolour.FromArgb (windowCol[1]-10) (windowCol[2]-10) (windowCol[3]-10)
	local inSceneBackColour = DNcolour.FromArgb windowCol[1] windowCol[2] (windowCol[3])
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	--FUNCTIONS
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	fn updateSceneDiagnosisTable = 
	(
		textureList.Rows.Clear()
		textureList.ClearSelection()
		
		shaderList.Rows.Clear()
		shaderList.ClearSelection()
		
		local counter = 1
		for item in TROps.sceneDiagnosis.textureIssues do
		(
			rowData = #(tolower(getFileNameFile item.asset.filename), item.reportType)
			local newRowIdx = textureList.Rows.add rowData
			textureList.rows.item[newRowIdx].tag = counter
			counter += 1
		)
		
		local counter = 1
		for item in TROps.sceneDiagnosis.shaderIssues do
		(
			rowData = #(item.asset.name, item.reportType)
			local newRowIdx = shaderList.Rows.add rowData
			shaderList.rows.item[newRowIdx].tag = counter
			counter += 1
		)
		
	)
	
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	--EVENTS dear boy
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	
	--////////////////////////////////////////////
	-- 
	--///////////////////////////////////////////
	on btnReportDocs pressed do
	(
		ShellLaunch "https://devstar.rockstargames.com/wiki/index.php/Texture_Analysis#Error_Reports" ""
	)
	
	--////////////////////////////////////////////
	-- 
	--///////////////////////////////////////////
	on SceneDiagnosisUI open do
	(
		for item in textureHeaders do
		(
			local colNum = textureList.Columns.add item item
			textureList.Columns.item[colNum].minimumWidth = 75
		)
		
		for item in shaderHeaders do
		(
			local colNum = shaderList.Columns.add item item
			shaderList.Columns.item[colNum].minimumWidth = 75
		)
		
		for prop in dataGridProperties do
		(
			setProperty textureList prop.key prop.value
			setProperty shaderList prop.key prop.value
		)
		
		textureList.DefaultCellStyle.backColor = backColour
		textureList.DefaultCellStyle.foreColor = textColour
		
		shaderList.DefaultCellStyle.backColor = backColour
		shaderList.DefaultCellStyle.foreColor = textColour
		
		
		--fill the list
		updateSceneDiagnosisTable()
	)
	
	--////////////////////////////////////////////
	-- 
	--///////////////////////////////////////////
	on textureList CellMouseDoubleClick arg do
	(
		--print "texture issue"
		--get the tag for the index into the textureIssues array
		local idx = textureList.rows.item[arg.rowIndex].tag
		local record = TROps.sceneDiagnosis.textureIssues[idx]
		
		--slot1 for the bitmap
		meditMaterials[1] = record.asset
		--slot2 for the material that uses it
		meditMaterials[2] = (getMaterialsfromBitmap record.asset)[1]
		
		MatEditor.Open()
		medit.SetActiveMtlSlot 1 true
	
	)
	
	--////////////////////////////////////////////
	-- 
	--///////////////////////////////////////////
	on shaderList CellMouseDoubleClick arg do
	(
		--print "shader issue"
		--get the tag for the index into the shaderIssues array
		local idx = shaderList.rows.item[arg.rowIndex].tag
		local record = TROps.sceneDiagnosis.shaderIssues[idx]
		
		meditMaterials[2] = record.asset
		MatEditor.Open()
		medit.SetActiveMtlSlot 2 true
	)
	
)

--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- Action List UI
--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
rollout actionListUI "Action List"
(
	local headers = #("DDS Name", "Asset File", "Mesh", "Shaders", "Last User")
	local artRoot = RsConfigGetArtDir()
					
	dotNetControl actionList "System.Windows.Forms.DataGridView" height:400 align:#center
	
	local textFont, dingFont, textFontBold
	
	local DNknownColour = dotNetClass "system.Drawing.KnownColor"
	local DNcolour = dotNetClass "System.Drawing.Color"
	
	local selColour = DNcolour.fromKnownColor DNknownColour.MenuHighlight
	
	local textCol = (colorMan.getColor #windowText) * 255
	local windowCol = (colorMan.getColor #window) * 255
	local notLoadedCol = if (windowCol[1] < 128) then (windowCol * 1.5) else (windowCol * 0.85)
	
	local textColour = DNcolour.FromArgb textCol[1] textCol[2] textCol[3]
	local backColour = DNcolour.FromArgb windowCol[1] windowCol[2] windowCol[3]
	local altBackColour = DNcolour.FromArgb (windowCol[1]-10) (windowCol[2]-10) (windowCol[3]-10)
	local inSceneBackColour = DNcolour.FromArgb windowCol[1] windowCol[2] windowCol[3]
	
	on actionListUI open do
	(
		--set columns
		for item in headers do 
		(
			colNum = actionList.Columns.add item item
			actionList.Columns.item[colNum].minimumWidth = 75
			--lstTexList.Columns.item[colNum].autoSizeMode = (dotNetClass "System.Windows.Forms.DataGridViewAutoSizeColumnMode").DisplayedCells
		)
		
		actionList.SelectionMode = actionList.SelectionMode.FullRowSelect
		actionList.AllowUserToAddRows = false
		actionList.AllowUserToDeleteRows = false
		actionList.AllowUserToOrderColumns = false
		actionList.AllowUserToResizeRows = false
		actionList.AllowUserToResizeColumns = true
		actionList.AllowDrop = false
		actionList.MultiSelect = true
		actionList.ReadOnly = true

		actionList.dock = actionList.dock.fill
		actionList.DefaultCellStyle.backColor = backColour
		actionList.DefaultCellStyle.foreColor = textColour
		actionList.AlternatingRowsDefaultCellStyle.BackColor = altBackColour
		
		textFont = actionList.font
		dingFont = dotNetObject "System.Drawing.Font" "Webdings" textFont.size
		textFontBold = dotnetobject "system.drawing.font" textFont (dotnetclass "system.drawing.fontstyle").bold

		actionList.EnableHeadersVisualStyles = false
		actionList.ColumnHeadersDefaultCellStyle.backColor = backColour
		actionList.ColumnHeadersDefaultCellStyle.foreColor = textColour
		actionList.ColumnHeadersDefaultCellStyle.font = textFontBold
		actionList.ColumnHeadersHeight = 34
		actionList.RowHeadersVisible = false
		actionList.autoSizeColumnsMode = (dotNetClass "System.Windows.Forms.DataGridViewAutoSizeColumnsMode").AllCells
		
	)
	
	--////////////////////////////////////////////
	-- EVENTS Dear Boy
	--///////////////////////////////////////////
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	-- row double click
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	on actionList CellMouseDoubleClick arg do
	(
		--get row tag to lookup entry in reportCSVParser
		--rowTag = lstTexList.rows.item[arg.RowIndex].tag
		
		--get column name to find what cell we're in
		headerName = actionList.columns.item[arg.columnIndex].headerText
		
		--get the textureData object
		tag = actionList.rows.item[arg.rowIndex].tag
		textureData = (for item in reportCSVParser.reportDataList where item.uid == tag collect item)[1]
		
		assetPath = actionList.rows.item[arg.rowIndex].cells.item[1].value
		assetName = pathConfig.stripPathToLeaf assetPath
		format "Asset path: % \n" assetPath
		maxObjectName = actionList.rows.item[arg.rowIndex].cells.item[2].value
		--textureDataObj = (for td in reportCSVParser.reportDataList where td.uid == rowtag collect td)[1]
		
		theTexture = getFileNameFile (pathConfig.stripPathToLeaf textureData.dds_uri)
		shaderUsage = TROps.getShaderUsage textureData
		
		--Ask before replacing or loading anything into max
		doIt = queryBox "This will merge/replace what is currently in max, OK?" title:"Load Asset"
		if doIt != true then return false	--fo'git dat
			
		MatEditor.Close() 
		
		
		--get p4 files at this path
		depotFiles = getDepotFiles (pathConfig.removePathLeaf assetPath)
		
		--get the records and match against our maxAssetName
		depotMatches = for f in depotFiles where findString f.depotFile assetName != undefined collect f
		format "depotMatches: % \n" depotMatches
		
		--if we have more than 1 matches theres something weird going on
		if depotMatches.count > 1 then print "weird filematch count"
		
		--is it a max or container file
		fileExt = getFilenameType depotMatches[1].depotFile
		
		--update the user on whats happening in case theres some delay
		createDialog querySceneUI width:400 height:40
		
		if fileExt == ".max" then	--get latest if doesnt exist locally and load
		(
			--get local from depot path
			depot2local  = substituteString depotMatches[1].depotFile "//depot/gta5/art/" artRoot
			if doesFileExist depot2local != true then gRsPerforce.sync depot2local force:true--sync it
				
			--load it
			try (loadMaxFile depot2local)catch(messageBox "load failed..try again")
			
			--select the object
			theNode = getNodeByName maxObjectName
			if theNode == undefined then
			(
				messageBox "Can't find the mesh in this scene\nHas it been removed since the report was generated?" title:"Unknow Mesh"
				return false
			)
			select theNode
			theNode.isHidden = false
			macros.run "Tools" "Isolate_Selection"
			
			--find the texture
			TROps.showNodeShadersUsingTexture theNode theTexture shaderUsage
			
			--destroy the dialog for user update
			destroyDialog querySceneUI
		)
		else if fileExt == ".maxc" then--container
		(
			--get local from depot path
			depot2local  = substituteString depotMatches[1].depotFile "//depot/gta5/art/" artRoot
			if doesFileExist depot2local != true then gRsPerforce.sync depot2local force:true--sync it
			
			theContainer = Containers.CreateInheritedContainer depot2local
			
			--open it
			theContainer.MakeUnique()
			
			--select the object
			theNode = getNodeByName maxObjectName
			if theNode == undefined then
			(
				messageBox "Can't find the mesh in this scene\nHas it been removed since the report was generated?" title:"Unknow Mesh"
				return false
			)
			select theNode
			theNode.isHidden = false
			macros.run "Tools" "Isolate_Selection"
			
			--find the texture
			TROps.showNodeShadersUsingTexture theNode theTexture shaderUsage
			
			--destroy the dialog for user update
			destroyDialog querySceneUI
		)
	)
)
	
--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- Main UI
--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
try(DestroyDialog textureReporterUI) catch()
rollout textureReporterUI "Texture Reporter" 
(		
	--local headers = #("DDS Name", "DDS Path", "RPF Name", "Format", "Alpha", "TCS", "TCP", \
	--				"Shader Usage", "Shaders", "UsedBy", "Bumpiness", "Specular", \
	--				"Source Path", "Missing", "Flat", "Asset Mismatch", "Check-in", "User")
					
	local headers = for h in textureReporterHeaders.TextureData_columnRemap where h.header != "null" collect h.header
	
	local reportRoot = "analysis"
	
	local spsNames = #()
							
	local activeReport = undefined
	local artRoot = RsConfigGetArtDir()
							
	local csvParser = CSVReader()
	----------------------------------------------------------------------------------
	--		CONTROLS
	----------------------------------------------------------------------------------
	dotNetControl rsBannerPanel "Panel" pos:[0,0] height:32 width:textureReporterUI.width
	local banner = makeRsBanner dn_Panel:rsBannerPanel wiki:"Texture Reporter" filename:(getThisScriptFilename())
					
	--button btnParse "Parse CSV" width:100
	--dotNetControl lstTexList "RsCustomDataGridView" height:500 align:#center
	group ""
	(
		dropdownlist ddlAssetType "Asset Type:" width:300 align:#left across:4
		dropdownlist ddlReportType "Report Type:" width:300
		button btnShowReport "Show Report" align:#left offset:[0, 17]
		button btn_ToExcel "Show in Excel" align:#left offset:[-230, 17]
		--dropdownlist ddlErrorType "Error Type:" width:300
		--button btnSelect "Select"
	)
	
	group ""
	(
		dotNetControl lstTexList "System.Windows.Forms.DataGridView" height:400 align:#center
		--
	)
	dotNetControl prgProgress "System.Windows.Forms.ProgressBar" width:1270 align:#center offset:[0, 0]
	
	group "Operations"
	(
		button btn_FixDefaultTcs "Fix Default Tcs" align:#left across:6 tooltip:"Fix default or incorrect tcs for shader usage"
		button btn_FixTcpPaths "Fix Tcp Paths" align:#left
		button btn_FixSkipProc "Fix SkipProcessing" align:#left tooltip:"Set precompressed textures to use a skipprocessing template"
		button btn_FixUnusedAlpha "Fix Unused Alpha" align:#left tooltip:"Provide a list of materials if possible applied to models in max scenes/contianers that need to have alpha taken out"
		button btn_FixPackTextures "Fix Pack Pack Textures" align:#left tooltip:"Provide a list of meshes that have packed textures set that should not"
		button btn_AnalyseMyScene "Analyse Scene" align:#left tooltip:"Scour the reports for issues relating to the current scene"
	)
	
	------------------------------------------------------------------------------------
	-- DotNet values: 
	------------------------------------------------------------------------------------
	local textFont, dingFont, textFontBold
	
	local DNknownColour = dotNetClass "system.Drawing.KnownColor"
	local DNcolour = dotNetClass "System.Drawing.Color"
	
	local selColour = DNcolour.fromKnownColor DNknownColour.MenuHighlight
	
	local textCol = (colorMan.getColor #windowText) * 255
	local windowCol = (colorMan.getColor #window) * 255
	local notLoadedCol = if (windowCol[1] < 128) then (windowCol * 1.5) else (windowCol * 0.85)
	
	local textColour = DNcolour.FromArgb textCol[1] textCol[2] textCol[3]
	local backColour = DNcolour.FromArgb windowCol[1] windowCol[2] windowCol[3]
	local altBackColour = DNcolour.FromArgb (windowCol[1]-10) (windowCol[2]-10) (windowCol[3]-10)
	local inSceneBackColour = DNcolour.FromArgb windowCol[1] windowCol[2] windowCol[3]
	
	--local sectionRowDict = dotNetObject "RSG.MaxUtils.MaxDictionary"
	
	--local shaderToTcsDict = dotNetObject "RSG.MaxUtils.MaxDictionary"
	
	local regex = dotnetclass "System.Text.RegularExpressions.Regex"

	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	-- 
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	fn arrangeCtrls size:[textureReporterUI.width, textureReporterUI.height] = 
	(
		lstTexList.width = size.x - 25
		lstTexList.height = size.y - 44
		
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	-- 
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	fn setDoubleBuffer control value:on = 
	(
		type = control.GetType()
		bf = dotnetclass "System.Reflection.BindingFlags"
		flags = dotnet.combineEnums bf.NonPublic bf.Instance bf.InvokeMethod
		cs = dotnetclass "ControlStyles"
		styles = dotnet.combineEnums cs.DoubleBuffer cs.AllPaintingInWmPaint
	 --	styles = dotnet.combineEnums cs.DoubleBuffer cs.UserPaint cs.AllPaintingInWmPaint cs.Opaque
		type.InvokeMember "SetStyle" flags type.DefaultBinder control #(styles, value)
		value
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	--
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	fn init =
	(
		setDoubleBuffer lstTexList
		
		lstTexList.SelectionMode = lstTexList.SelectionMode.FullRowSelect
		lstTexList.AllowUserToAddRows = false
		lstTexList.AllowUserToDeleteRows = false
		lstTexList.AllowUserToOrderColumns = false
		lstTexList.AllowUserToResizeRows = false
		lstTexList.AllowUserToResizeColumns = true
		lstTexList.AllowDrop = false
		lstTexList.MultiSelect = true
		lstTexList.ReadOnly = true

		lstTexList.dock = lstTexList.dock.fill
		lstTexList.DefaultCellStyle.backColor = backColour
		lstTexList.DefaultCellStyle.foreColor = textColour
		lstTexList.AlternatingRowsDefaultCellStyle.BackColor = altBackColour
		
		textFont = lstTexList.font
		dingFont = dotNetObject "System.Drawing.Font" "Webdings" textFont.size
		textFontBold = dotnetobject "system.drawing.font" textFont (dotnetclass "system.drawing.fontstyle").bold

		lstTexList.EnableHeadersVisualStyles = false
		lstTexList.ColumnHeadersDefaultCellStyle.backColor = backColour
		lstTexList.ColumnHeadersDefaultCellStyle.foreColor = textColour
		lstTexList.ColumnHeadersDefaultCellStyle.font = textFontBold
		lstTexList.ColumnHeadersHeight = 34
		lstTexList.RowHeadersVisible = true
		--lstTexList.AutoSizeColumnsMode = (dotNetClass "System.Windows.Forms.DataGridViewAutoSizeColumnsMode").AllCellsExceptHeader
		
		startSize = [1290, 500]
		
		--arrangeCtrls size:startSize
		
		local colNum
		--append headers ""
		lstTexList.autoSizeColumnsMode = (dotNetClass "System.Windows.Forms.DataGridViewAutoSizeColumnsMode").AllCells
		
		--set initial headers
		for item in headers do 
		(
			colNum = lstTexList.Columns.add item item
			lstTexList.Columns.item[colNum].minimumWidth = 75
			--lstTexList.Columns.item[colNum].autoSizeMode = (dotNetClass "System.Windows.Forms.DataGridViewAutoSizeColumnMode").DisplayedCells
		)
		
		local firstCol = lstTexList.Columns.item[0]
		--local lastCol = lstTexList.Columns.item[colNum]
		
		firstCol.width = 160
		--lastCol.AutoSizeMode = lastCol.AutoSizeMode.AllCellsExceptHeader
		
		--get spsNames
		spsFiles = getFiles (RsConfigGetBuildDir() + "common/shaders/db/*.sps")
		spsNames = for s in spsFiles collect ( (filterString (pathConfig.stripPathToLeaf s) ".")[1] )
		
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	--
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	fn update = 
	(
		--populate the dropdowns
		ddlAssetType.items 	= for rep in reportCSVParser.reportDict collect rep[1]
		ddlReportType.items = reportCSVParser.reportDict[1][2]
		--ddlErrorType.selection 	=
		
		lstTexList.Rows.Clear()
		lstTexList.ClearSelection()
		
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	-- 
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	fn buildDrawablesLookup =
	(
		--print "Building Drawables.."
		reportCSVParser.drawablesProcessor()
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	-- 
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	fn createColumns &headers =
	(
		lstTexList.Columns.Clear()
		
		for item in headers do 
		(
			colNum = lstTexList.Columns.add item item
			lstTexList.Columns.item[colNum].minimumWidth = 75
		)
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	-- 
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	fn textures_ReportItemClickAction =
	(
		--get row tag to lookup entry in reportCSVParser
		--format "rowindex: % \n" arg.RowIndex
		if arg.RowIndex == -1 then return false
			
		rowTag = lstTexList.rows.item[arg.RowIndex].tag
		
		--get column name to find what cell we're in
		headerName = lstTexList.columns.item[arg.columnIndex].headerText
		
		textureDataObj = (for td in reportCSVParser.reportDataList where td.uid == rowtag collect td)[1]
		
		case headerName of
		(
			"Source Path":		--Show the source texture
			(
				--format "rowTag: % \n" rowTag
				--find the texture source from the textureData Object
				regexExtract = regex.matches textureDataObj.source_uri "(?<=(<sourceTexture>)).+(?=(</sourceTexture>))"
				srcTexturePath = undefined
				if regexExtract.count != 0 then srcTexturePath = regexExtract.item[0].value
				--format
				
				if srcTexturePath == undefined or srcTexturePath == " " then
				(
					messageBox "No source texture path found for this texture" title:"Unknown Source Texture"
				)
				else
				(
					--if it doesnt exist grab it from p4
					exists = doesFileExist srcTexturePath
					
					if exists != true then
					(
						gRsPerforce.connect()
						gRsPerforce.p4.run "sync" #(srcTexturePath)
					)				
					
					--display it
					if (doesFileExist srcTexturePath) == true then
					(
						bm = openBitmap srcTexturePath
						display bm
					)
				)
			)
			
			"TCS":		--Show the TCS file
			(
				--print "show TCS"
				--print textureDataObj.tcsPath
				ShellLaunch textureDataObj.tcsPath ""
			)
			
			"TCP":		--Show the tcp file
			(
				--print "show TCP"
				--print textureDataObj.tcpPath
				ShellLaunch textureDataObj.tcpPath ""
			)
			
			default:	--any other row then try to load the aseet in max and highlight it.
			(
				--Ask before replacing or loading anything into max
				doIt = queryBox "This will merge/replace what is currently in max, OK?" title:"Load Asset"
				if doIt != true then return false	--fo'git dat
					
				MatEditor.Close() 
				
				--try to select the object if its in the current scene
				objectName = undefined
				theObj = undefined
				ddsUri = textureDataObj.dds_uri
				theTexture = getFileNameFile (pathConfig.stripPathToLeaf ddsUri)
				shaderUsage = TROps.getShaderUsage textureDataObj
				
				--is it an idr?
				--print textureDataObj.dds_uri
				arcType = TROps.getArchiveType ddsUri
				format "arcType: %\n" arcType
				
				artRootArcPath = TROps.getArtRootArcPath ddsUri
				--localArcPath = RsMakeSafeSlashes (artRoot + "models/" + 
				--print localArcPath
				
				--we need to find what type of asset this is from the path
				--so lets match the first part of localArcPath and use that as the case
				--type = pathConfig.stripPathToTopParent localArcPath
				
				case arcType of
				(
--IDR
					".idr":
					(
						
						case type of
						(
							"vehicles":
							(
								print "vehicles asset type"
								assetPath = artRootArcPath
							)
							
							"peds":
							(
								print "peds asset type"
								assetPath = artRootArcPath
							)
							
							"UI":
							(
								print "UI asset type"
								assetPath = artRootArcPath
							)
							
							"vfx":
							(
								print "vfx asset type"
								assetpath = artRootArcPath
							)
							
							--maps
							default:
							(
								--local assetPath = RsMakeSafeSlashes (artRoot + "models/" + artRootArcPath)
								local assetPath = RsMakeSafeSlashes artRootArcPath
								format "maps asset path: % \n" assetPath
								assetFolder = RsMakeSafeSlashes (pathConfig.removePathLeaf (pathConfig.removePathLeaf assetPath))
								format "assetFolder: % \n" assetFolder
								
								maxObjectName = (filterString (pathConfig.stripPathToLeaf assetPath) ".")[1]
								maxAssetName = pathConfig.stripPathToLeaf (pathConfig.removePathLeaf assetPath)
								--maxAssetName = pathConfig.stripPathToLeaf maxAssetName
								format "maxAssetName: % \n" maxAssetName
								
								--is it a max scene or container?
								--get p4 files at this path
								depotFiles = getDepotFiles assetFolder
								
								--get the records and match against our maxAssetName
								depotMatches = for f in depotFiles where findString f.depotFile maxAssetName != undefined collect f
								format "depotMatches: % \n" depotMatches
								
								--if we have more than 1 matches theres something weird going on
								if depotMatches.count > 1 then print "weird filematch count"
								
								--is it a max or container file
								fileExt = getFilenameType depotMatches[1].depotFile
								
								--update the user as to whats happeneing in case of delay
								createDialog querySceneUI width:400 height:40
								
								if fileExt == ".max" then	--get latest if doesnt exist locally and load
								(
									--get local from depot path
									depot2local  = substituteString depotMatches[1].depotFile "//depot/gta5/art/" artRoot
									if doesFileExist depot2local != true then gRsPerforce.sync depot2local force:true--sync it
										
									--load it
									try (loadMaxFile depot2local)catch(messageBox "load failed..try again")
									
									--select the object
									theNode = getNodeByName maxObjectName
									select theNode
									theNode.isHidden = false
									
									--find the texture
									TROps.showNodeShadersUsingTexture theNode theTexture shaderUsage
									
									--destroy the user notification
									destroyDialog querySceneUI
								)
								else if fileExt == ".maxc" then--container
								(
									--get local from depot path
									depot2local  = substituteString depotMatches[1].depotFile "//depot/gta5/art/" artRoot
									if doesFileExist depot2local != true then gRsPerforce.sync depot2local force:true--sync it
									
									theContainer = Containers.CreateInheritedContainer depot2local
									
									--open it
									theContainer.MakeUnique()
									
									--select the object
									theNode = getNodeByName maxObjectName
									if theNode == undefined then
									(
										messageBox "Can't find the mesh in this scene\nHas it been removed since the report was generated?" title:"Unknow Mesh"
										return false
									)
									select theNode
									theNode.isHidden = false
									macros.run "Tools" "Isolate_Selection"
									
									--find the texture
									TROps.showNodeShadersUsingTexture theNode theTexture shaderUsage
									
									--destroy the user notification
									destroyDialog querySceneUI
								)

							)
						)
					)
					
--ITD
					".itd":
					(
						--parse the drawables csv for the drawbales used by this itd
						messageBox "Jumping to max container/scene fomr .itd not yet supported sorry" title:"Unsupported"
						
					)
				)
				/*
				if findString ddsUri ".idr" != 0 then
				(
					--strip the name from the path
					pathBits = filterString ddsUri "\\"
					print pathBits
					objectName = (for part in pathBits where findString part ".idr" != 0 collect part )
					print objectName
					theObj = if objectName != undefined then getNodeByName objectName
				)
				*/
				if theObj != undefined then	select theObj
				
				--nameCell = lstTexList.rows.item[e.RowIndex].cells.item[0].value
				--print nameCell
				
			)
		)--end case
	)
	
	-----------------------------------------------
	--Events dear boy
	-----------------------------------------------
	--on rsBannerPanel open do banner.setup() -- SET UP THE BANNER
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	--Resize the datagrid when clicked
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	on lstTexList SelectionChanged arg do
	(
		lstTexList.AutoResizeColumns()
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	--
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	on lstTexList CellMouseDoubleClick arg do
	(
		case reportCSVParser.reportClass of
		(
			"texture":textures_ReportItemClickAction()
			default:return false
		)
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	--
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	on btn_ToExcel pressed do
	(
		assetType = ddlAssetType.selected
		reportType = ddlReportType.selected
		extractReport = (for item in reportCSVParser.reportDict where (matchpattern item[1] pattern:assetType) != false collect
						(
							(for csv in item[2] where (findString csv reportType) != undefined collect csv)[1]
						))[1]
						
		theReport = reportCSVParser.extractPath + "/" + reportRoot + "/" + assetType + "/" + extractReport
						
		ShellLaunch theReport ""
		
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	--
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	on btnShowReport pressed do
	(
		--clear the list
		lstTexList.Rows.Clear()
		lstTexList.ClearSelection()
		
		--get the current dropdown choice
		assetType = ddlAssetType.selected
		reportType = ddlReportType.selected
		
		--pull the type from the filename
		reportClass = (filterString reportType ".")[2]
		
		--set active report for operation validation
		activeReport = reportType
		
		--setup columns relevant for the report class
		case reportClass of
		(
			"textures":
			(
				reportCSVParser.columnRemap = textureReporterHeaders.TextureData_columnRemap
				reportCSVParser.rawColumnIndex = textureReporterHeaders.TextureData_rawColumnIndex
				
				headers = for h in textureReporterHeaders.TextureData_columnRemap where h.header != "null" collect h.header
				createColumns &headers
			)
			
			"textureusage":
			(
				reportCSVParser.columnRemap = textureReporterHeaders.DrawableData_columnRemap
				reportCSVParser.rawColumnIndex = textureReporterHeaders.DrawableData_rawColumnIndex
				
				headers = for h in textureReporterHeaders.DrawableData_columnRemap where h.header != "null" collect h.header
				createColumns &headers
			)
			
			"shaders":
			(
				reportCSVParser.columnRemap = textureReporterHeaders.ShaderData_columnRemap
				reportCSVParser.rawColumnIndex = textureReporterHeaders.ShaderData_rawColumnIndex
				
				headers = for h in textureReporterHeaders.ShaderData_columnRemap where h.header != "null" collect h.header
				createColumns &headers
			)
			
			"game":
			(
				reportCSVParser.columnRemap = textureReporterHeaders.GameData_columnRemap
				reportCSVParser.rawColumnIndex = textureReporterHeaders.GameData_rawColumnIndex
				
				headers = for h in textureReporterHeaders.GameData_columnRemap where h.header != "null" collect h.header
				createColumns &headers
			)
			
			"scene":
			(
				reportCSVParser.columnRemap = textureReporterHeaders.SceneData_columnRemap
				reportCSVParser.rawColumnIndex = textureReporterHeaders.SceneData_rawColumnIndex
				
				headers = for h in textureReporterHeaders.SceneData_columnRemap where h.header != "null" collect h.header
				createColumns &headers
			)
			
			"hierarchy":
			(
				reportCSVParser.columnRemap = textureReporterHeaders.HierarchyData_columnRemap
				reportCSVParser.rawColumnIndex = textureReporterHeaders.HierarchyData_rawColumnIndex
				
				headers = for h in textureReporterHeaders.HierarchyData_columnRemap where h.header != "null" collect h.header
				createColumns &headers
			)
		)
			
		extractReport = (for item in reportCSVParser.reportDict where (matchpattern item[1] pattern:assetType) != false collect
						(
							(for csv in item[2] where (findString csv reportType) != undefined collect csv)[1]
						))[1]
						
		--print extractReport
		
		theReport = reportCSVParser.extractPath + "/" + reportRoot + "/" + assetType + "/" + extractReport
		--print theReport
		
		--extract the one we're looking for
		--reportCSVParser.extractReport theReport
	
		--parse it
		--reportCSVParser.parse theReport
		--reportCSVParser.csvReader.close()
						--reset the reportDataList
		reportCSVParser.reportDataList = #()
		--set report type in reportCSVParser
		reportCSVParser.reportClass = reportClass
		
		--setup parsing
		csvParser.csvFile = theReport
		csvParser.processingFn = reportCSVParser.csvRowProcessor
		csvParser.open()
		csvParser.close()
		--csvParser = undefined
		
		--build the table rows
		prgProgress.value = 0
		progressMax = reportCSVParser.reportDataList.count as float
		counter = 0.0
		for item in reportCSVParser.reportDataList do
		(
			--create row
			rowData = #()
			for headName in headers do
			(
				prop = (for map in reportCSVParser.columnRemap where headName == map.header collect map.field)[1]
				--if prop != undefined then append rowData (getProperty item prop)
				append rowData (getProperty item prop)
			)
			
			--Add the new row to the table			
			newRow = lstTexList.rows.add rowData
			lstTexList.rows.item[newRow].tag = item.uid
			lstTexList.rows.item[newRow].headerCell.value = newRow as String
			
			prgProgress.value = ( 100.0 * (counter / progressMax))
			counter += 1.0
		)
		prgProgress.value = 0
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	--
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	on btnSelect pressed do
	(
		clearSelection
		--get selected rows
		selectedItems = lstTexList.selectedRows
		selectedItemsIt = selectedItems.getenumerator()
		while selectedItemsIt.movenext() != false do --select the ones that match in the scene
		(
			theNode = getNodeByName selectedItemsIt.current.cells.item[0].value
			if isValidNode theNode == true then
			(
				selectMore theNode
			)
		)
		
		max zoomext sel all
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	--
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	fn AssetTypeSelector arg =
	(
		--format "arg: % \n" arg
		key = ddlAssetType.items[arg]
		
		--update report list
		ddlReportType.items = (for rep in reportCSVParser.reportDict where matchPattern rep[1] pattern:key != false collect rep[2])[1]
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	--
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	on ddlAssetType selected arg do AssetTypeSelector arg
	
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	--desc: url:bugstar:384369 Fix default or incorrect tcs
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	on btn_fixDefaultTcs pressed do
	(
		--shaders
		--decal = diffuse
		--normal = normal
		--terrain = diffuse
		--trees = ?
		--water_river =
		
		--check report type is correct
		if findString activeReport "_TemplateDefault" == undefined then
		(
			messageBox "Not a valid operation on this type of report" title:"Report action mismatch"
			return false
		)
		
		--local regex = dotnetclass "System.Text.RegularExpressions.Regex"
		
		--get the selection and iterate updating tcs as needed as we go
		selItems = lstTexList.selectedRows
		selItemsIt = selItems.getEnumerator()
		while selItemsIt.moveNext() != false do
		(
			--get teh tag
			tag = selItemsIt.current.tag
			textureData = (for item in reportCSVParser.reportDataList where item.uid == tag collect item)[1]
			
			tcsFilePath = textureData.tcsPath
			if findString textureData.shaderUsage "!WARNING:" != 0 then
			(
				shaderUsage = (regex.matches textureData.shaderUsage "\w+(?=\WDDS)").item[0].value
				
				case shaderUsage of
				(
					"diffuse": TROps.updateTCS tcsFilePath "Diffuse"
					"normal": TROps.updateTCS tcsFilePath "NormalMap"
					"spec":	TROps.updateTCS tcsFilePath "Specular"
					"flow": TROps.updateTCS tcsFilePath "WaterFlowMap"
					"water": TROps.updateTCS tcsFilePath "WaterFogFoamMap"
					"lookup": TROps.updateTCS tcsFilePath "TintPalette"
				)
			)
		)
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	--Set precompressed textures to use a skipprocessing template
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	on btn_FixSkipProc pressed do
	(
		--check report type is correct
		if findString activeReport "_TextureCompressedNotProcessed" == undefined then
		(
			messageBox "Not a valid operation on this type of report" title:"Report action mismatch"
			return false
		)
		
		--get selected rows
		selectedItems = lstTexList.selectedRows
		selectedItemsIt = selectedItems.getEnumerator()
		while selectedItemsIt.moveNext() != false do
		(
			--get the textureData object
			tag = selItemsIt.current.tag
			textureData = (for item in reportCSVParser.reportDataList where item.uid == tag collect item)[1]
			
			--check the template
			tcp = regex.matches textureData.tcp "\w+(?=\.)"
			if tcp.count > 0 and tcp.item[0].value != "skipprocessing" then
			(
				TROps.updateTCS textureData.tcsPath "skipProcessing"
			)
		)
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	-- Fix unused alpha
	--
	-- Provide a list of materials if possible applied to models in max scenes/contianers that need to have alpha taken out
	-- 
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	on btn_FixUnusedAlpha pressed do
	(
		--check report type is correct
		if findString activeReport "_HasUnusedAlpha" == undefined then
		(
			messageBox "Not a valid operation on this type of report" title:"Report action mismatch"
			return false
		)
		
		actionItems = #()
		
		--get selected rows
		selectedItems = lstTexList.selectedRows
		selectedItemsIt = selectedItems.getEnumerator()
		while selectedItemsIt.moveNext() != false do
		(
			--get the textureData object
			tag = selectedItemsIt.current.tag
			textureData = (for item in reportCSVParser.reportDataList where item.uid == tag collect item)[1]
			
			ddsUri = textureData.dds_Uri
			ddsName = trimLeft textureData.dds_name
			
			--is it an idr?
			arcType = TROps.getArchiveType ddsUri
			drawables = #()
			objectName = undefined
			assetFile = undefined
			if arcType == ".idr" then
			(
				--process  the path
				objectName = getFileNameFile (pathConfig.stripPathToLeaf (pathConfig.removePathLeaf ddsUri))
				assetFile = pathConfig.stripPathToLeaf (pathConfig.removePathLeaf (pathConfig.removePathLeaf ddsUri))
				assetFile = RSMakeSafeSlashes ddsUri
				assetFile = substring assetFile 26 -1
				assetFile = pathConfig.removePathLeaf assetFile
				assetFile = (RsConfigGetArtDir() + "models/") + (getFilenamePath assetFile)
				assetFile = trimRight (RsMakeSafeSlashes assetFile) "/"
				--print assetFile
				-- ..\..\export\levels\gta5 -> x:\gta5\art\Models\
				--assetFile = pathConfig.removePathLeaf ddsUri	--remove dds
				--assetFile = --change root
				--remove .idr ext
			)
			else if arcType == ".itd" then --lookup drawbles in the drawables report
			(
				--format "Texture name: % \n" ddsName
				reportCSVParser.ddsLookupDrawables.TryGetValue ddsName &theDrawables
				aDrawables = theDrawables.ToArray()
				--format "drawables item: % \n" aDrawables
				
				for item in aDrawables do
				(
					idr_PathBits = filterString item[4] "/"
					objectName = if idr_PathBits[10] != undefined then (filterString idr_PathBits[10] ".")[1]
					--assetFile = idr_PathBits[9]
					
					assetFile = pathConfig.removePathLeaf item[4]
					--assetFile = substring assetFile 38 -1
					assetFile = (regex.matches assetFile "(?<=.+gta5*.+gta5\W).+").item[0].value
					assetFile = (RsConfigGetArtDir() + "models/") + (getFilenamePath assetFile)
					assetFile = trimRight (RsMakeSafeSlashes assetFile) "/"
					--format "assetFile: % \n" assetFile
				)
				
			)
			
			--Add to fix list
			--assetFile		object	shaders 	lastuser
			append actionItems #(tag, #(ddsName, assetFile, objectName, textureData.shaders, textureData.lastuser))
			--format "dds: % | assetFile: % | object: % | shaders: % | lastuser: % \n" ddsName assetFile objectName textureData.shaders textureData.lastuser
		)
		
		--create action window
		try(DestroyDialog actionListUI) catch()
		createDialog actionListUI width:1000 height:450 style:#(#style_titlebar, #style_border, #style_sysmenu, #style_minimizebox)
		
		--populate
		actionListUI.actionList.rows.clear()
		for item in actionItems do
		(
			rowInd = actionListUI.actionList.rows.add item[2]
			actionListUI.actionList.rows.item[rowInd].tag = item[1]
		)
		
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	-- Fix Packed Textures
	--
	-- Provide a list of meshes that have packed textures set that should not
	-- 
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	on btn_FixPackTextures pressed do
	(
		--check report type is correct
		if findString activeReport "_TextureHasUnusedAlpha" == undefined then
		(
			messageBox "Not a valid operation on this type of report" title:"Report action mismatch"
			return false
		)
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	-- Analyse Scene
	--
	-- Trigger the scene analysis relating to texture reports and open a window showing the results 
	-- 
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	on btn_AnalyseMyScene pressed do
	(
		TROps.diagnoseScene()
		
		try(DestroyDialog SceneDiagnosisUI)catch()
		createDialog SceneDiagnosisUI width:400
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	-- STARTUP
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	on textureReporterUI open do
	(
		--banner setup
		banner.setup()
		init()
		buildDrawablesLookup()
		update()
	)
	
)


--createDialog
createDialog textureReporterUI width:1290 height:625 style:#(#style_titlebar, #style_border, #style_sysmenu, #style_minimizebox)


