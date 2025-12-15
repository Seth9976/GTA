--Shader Editor
--Kevin Weinberg ©2011 Rockstar San Diego
-- 3D Studio Max utility that will send material data to the game as materials are edited.

filein "rockstar/export/settings.ms"
filein "pipeline/export/AP3Asset.ms"
filein "pipeline/export/AP3Content.ms"
filein "pipeline/util/texturemetatag_utils.ms"
filein "pipeline/util/RsUniversalLog.ms"

global shaderEditorInstance
global shaderEditorChooser


global RsShaderEditorModifiedFileList = #()

global ShaderEditorMaxScriptCallback = "::ShaderEditorNotifyChange()"
fn ShaderEditorNotifyChange =
(
	if shaderEditorInstance != undefined and shaderEditorInstance.IsConnected == true then
	(
		shaderEditorInstance.UpdateSelectedMaterial false
	)
)

fn GetRageShaderTextureIndex mat textype = (

	local varCount = RstGetVariableCount mat
	local result = 0
	
	local index = 1
	while (result == 0 and index < varCount) do
	(
		local varName = ( RstGetVariableName mat index )
		if ( varName == textype ) then
		(
			result = index
		)
		index = index + 1
	)
	
	if ( result > 0 ) then return result
			
	return undefined
)

struct RageShaderVariable
(
	VariableName = undefined,
	VariableValue = undefined
)

--This is a generalized object to cache the previous state of the RageShader object.  Used to trigger
-- the normal change events in the Shader Editor.
struct RageShaderState
(
	VariableValues = #(),
	AlphaTextureNames = #(),  -- Because of the way the RageShader object is set up, the alpha texture is stashed in tandem with the rest of the variables.
	
	fn Reset = 
	(
		VariableValues = #()
		AlphaTextureNames = #()
	),
	
	fn Update obj =
	(
		local variableCount = RstGetVariableCount obj
	
		VariableValues = #()
		AlphaTextureNames = #()
		
		for i = 1 to variableCount do
		(
			local varName = ( RstGetVariableName obj i )
			local varType = ( RstGetVariableType obj i )
			local varValue = ( RstGetVariable obj i )
			local alphaTextureName = ( RstGetAlphaTextureName obj i )
			
			newVar = RageShaderVariable()
			newVar.VariableName = varName
			newVar.VariableValue = varValue
			
			append VariableValues newVar
			append AlphaTextureNames alphaTextureName
		)
	),
	
	fn GetVariable index = 
	(
		if index < 1 or index > VariableValues.count then
		(
			return undefined
		)
			
		return VariableValues[index]
	),
	
	fn SetVariable index value =
	(
		if index < 1 or index > VariableValues.count then
		(
			return undefined
		)
		
		VariableValues[index].VariableValue = value
	),
	
	fn GetAlphaTextureName index =
	(
		if index < 1 or index > AlphaTextureNames.count then
		(
			return undefined
		)
		
		return AlphaTextureNames[index]
	)
)


struct ShaderEditorChooser
(
	startingPosition_Manual =  (dotNetClass "System.Windows.Forms.FormStartPosition").Manual,
	dockStyle_Fill = (dotNetClass "System.Windows.Forms.DockStyle").Fill,
	formBorderStyle_FixedToolWindow = (dotNetClass "System.Windows.Forms.FormBorderStyle").FixedToolWindow,
	Font_Calibri = dotNetObject "System.Drawing.Font" "Calibri" 12,
	DropDownList = (dotNetClass "System.Windows.Forms.ComboBoxStyle").DropDownList,
	
	list = undefined,
	prompt = "Please choose which material you wish to edit:",
	MainForm = undefined,
	ShaderListBox = undefined,
	OKButton = undefined,
	CancelButton = undefined,
	SelectedItem = undefined,
	
	ShaderName = undefined,
	MaterialChannel = undefined,
	MaterialFile = undefined,
	
	-- User Interface Settings
	formDefaultWidth = 600,
	formDefaultHeight = 330,
	interControlPadSize = 3,
	
	maxWidth = formDefaultWidth,
	maxHeight = formDefaultHeight,
	
	minWidth = formDefaultWidth,
	minHeight = formDefaultHeight,
	
	defaultClientControlWidth = formDefaultWidth - interControlPadSize - interControlPadSize,
	
	defaultButtonWidth = 144,
	defaultButtonHeight = 25,
	
	fn OnSelectionChanged s e = 
	(
		--Set a game-side selection to flash the material.
		command = ("se_select " + shaderEditorChooser.ShaderName + " " + shaderEditorChooser.MaterialChannel + " " + shaderEditorChooser.MaterialFile + " " + (shaderEditorChooser.ShaderListBox.SelectedIndex as string)) 
		RemoteConnection.SendCommand(command)
	),
	
	fn OnOKButtonClick s e = 
	(
		--Reset the game-side selection.
		command = ("se_select " + shaderEditorChooser.ShaderName + " " + shaderEditorChooser.MaterialChannel + " " + shaderEditorChooser.MaterialFile + " -1")
		RemoteConnection.SendCommand(command)
					
		shaderEditorChooser.SelectedItem = shaderEditorChooser.ShaderListBox.SelectedItem
		shaderEditorChooser.MainForm.Close()
	),
	
	fn OnAllButtonClick s e =
	(
		--Reset the game-side selection.
		command = ("se_select " + shaderEditorChooser.ShaderName + " " + shaderEditorChooser.MaterialChannel + " " + shaderEditorChooser.MaterialFile + " -1")
		RemoteConnection.SendCommand(command)
		
		shaderEditorChooser.SelectedItem = "All"
		shaderEditorChooser.MainForm.Close()
	),
	
	fn OnCancelButtonClick s e =
	(
		--Reset the game-side selection.
		command = ("se_select " + shaderEditorChooser.ShaderName + " " + shaderEditorChooser.MaterialChannel + " " + shaderEditorChooser.MaterialFile + " -1")
		RemoteConnection.SendCommand(command)
		
		shaderEditorChooser.SelectedItem = undefined
		shaderEditorChooser.MainForm.Close()
	),

	fn Create shaderName materialChannel materialFile textureList = 
	(
		if textureList == undefined or textureList.count == 0 then
		(
			exit
		)
		
		shaderEditorChooser.ShaderName = shaderName
		shaderEditorChooser.MaterialChannel = materialChannel
		shaderEditorChooser.MaterialFile = materialFile
		
		MainForm = dotNetObject "maxCustomControls.maxForm"
		MainForm.Size = dotNetObject "System.Drawing.Size" formDefaultWidth formDefaultHeight
		MainForm.Text = "Shader Editor Chooser"
		MainForm.startPosition = startingPosition_Manual
		MainForm.Location = dotNetObject "System.Drawing.Point" 150 150
		MainForm.FormBorderStyle = formBorderStyle_FixedToolWindow		--Is there a better alternative?
		MainForm.MaximumSize = dotNetObject "System.Drawing.Size" maxWidth maxHeight
		MainForm.MinimumSize = dotNetObject "System.Drawing.Size" minWidth minHeight
				
		-- Create elements of the base form.
		--Main Panel
		mainPanel = dotNetObject "System.Windows.Forms.Panel"
		mainPanel.Dock = dockStyle_Fill
		
		PromptLabel = dotNetObject "System.Windows.Forms.Label"
		PromptLabel.Text = prompt
		PromptLabel.Size = dotNetObject "System.Drawing.Size" defaultClientControlWidth 15
		PromptLabel.Location = dotNetObject "System.Drawing.Point" 5 0
		mainPanel.Controls.Add PromptLabel

		ShaderListBox = dotNetObject "System.Windows.Forms.ListBox"
		ShaderListBox.Width = defaultClientControlWidth
		ShaderListBox.Height = 250
		ShaderListBox.Location = dotNetObject "System.Drawing.Point" interControlPadSize (interControlPadSize+PromptLabel.Location.Y+PromptLabel.Size.Height)
		ShaderListBox.HorizontalScrollBar = true
		dotNet.AddEventHandler ShaderListBox "DoubleClick" OnOKButtonClick
		dotNet.AddEventHandler ShaderListBox "SelectedIndexChanged" OnSelectionChanged
		
		--Add the textures to the list.
		SelectedItem = undefined
		for textureIndex = 1 to textureList.count do
		(
			ShaderListBox.Items.Add textureList[textureIndex]
		)
		ShaderListBox.SelectedIndex = 0
		
		mainPanel.Controls.Add ShaderListBox
		
		OKButton = dotNetObject "Button"
		OKButton.Width = defaultButtonWidth
		OKButton.Height = defaultButtonHeight
		OKButton.Text = "OK"
		OKButton.Font = Font_Calibri
		OKButton.Location = dotNetObject "System.Drawing.Point" interControlPadSize (interControlPadSize+ShaderListBox.Location.Y+ShaderListBox.Size.Height)
		OKButton.FlatStyle =  (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		dotNet.AddEventHandler OKButton "Click" OnOKButtonClick
		
		AllButton = dotNetObject "Button"
		AllButton.Width = defaultButtonWidth
		AllButton.Height = defaultButtonHeight
		AllButton.Text = "All"
		AllButton.Font = Font_Calibri
		AllButton.Location = dotNetObject "System.Drawing.Point" (interControlPadSize+defaultButtonWidth + 12) (interControlPadSize+ShaderListBox.Location.Y+ShaderListBox.Size.Height)
		AllButton.FlatStyle =  (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		dotNet.AddEventHandler AllButton "Click" OnAllButtonClick
		
		CancelButton = dotNetObject "Button"
		CancelButton.Width = defaultButtonWidth
		CancelButton.Height = defaultButtonHeight
		CancelButton.Text = "Cancel"
		CancelButton.Font = Font_Calibri
		CancelButton.Location = dotNetObject "System.Drawing.Point" (interControlPadSize+defaultButtonWidth*2 + 24) (interControlPadSize+ShaderListBox.Location.Y+ShaderListBox.Size.Height)
		CancelButton.FlatStyle =  (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		dotNet.AddEventHandler CancelButton "Click" OnCancelButtonClick
		
		mainPanel.Controls.Add OKButton
		mainPanel.Controls.Add AllButton
		mainPanel.Controls.Add CancelButton
		
		MainForm.Controls.Add mainPanel
		thePtr = DotNetObject "System.IntPtr" (windows.getMAXHWND())
		theHwnd = DotNetObject "MaxCustomControls.Win32HandleWrapper" thePtr
		MainForm.ShowDialog(theHwnd)
	)
)

struct ShaderEditorStruct
(
	-- .NET Constants and Classes
	startingPosition_Manual =  (dotNetClass "System.Windows.Forms.FormStartPosition").Manual,
	dockStyle_Fill = (dotNetClass "System.Windows.Forms.DockStyle").Fill,
	formBorderStyle_FixedToolWindow = (dotNetClass "System.Windows.Forms.FormBorderStyle").FixedToolWindow,
	Font_Calibri = dotNetObject "System.Drawing.Font" "Calibri" 12,
	DropDownList = (dotNetClass "System.Windows.Forms.ComboBoxStyle").DropDownList,
	
	-- Shader Edit Widget Names
	ShaderEditBank = "_LiveEdit_/Shader Edit",
	ShaderLiveEditEnableWidgetName = "_LiveEdit_/Shader Edit/Enabled Live Editing",
	ShaderScenePickerWidgetName = "_LiveEdit_/Shader Edit/Enable picking",
	BoundingBoxOpacityWidgetName  = "_LiveEdit_/Shader Edit/Bounding Box Opacity",
	ShaderEditDebugDrawWidgetName = "_LiveEdit_/Shader Edit/Debug Draw", 
	
	ShaderEditorBaseWidgetPath = "_LiveEdit_/Shader Edit/Shaders/",
	MaterialVariablesSubPath = "/Material Variables/",
	
	DisplayOptions = #( "On", "Fade", "Off"), 
	ExportOptions = #( "TCS / TXD", "Raw DDS"),
	HelpLinkURL = "https://devstar.rockstargames.com/wiki/index.php/Shader_Editor",
	
	--User Interface Controls
	mainForm,
	mainPanel,
	connectButton,
	displayComboBox,
	exportComboBox,
	
	-- User Interface Settings
	formDefaultWidth = 250,
	formDefaultHeight = 180,
	
	maxWidth = formDefaultWidth,
	maxHeight = formDefaultHeight,
	
	minWidth = formDefaultWidth,
	minHeight = formDefaultHeight,
	
	defaultButtonWidth = 238,
	defaultButtonHeight = 25,
	
	defaultLinkLabelWidth = 30,
	defaultLinkLabelHeight = 15,
	
	--Internal variables
	isConnected = false,
	connectionTimer = undefined, 	--Timer used to periodically verify that a connection has occurred.
	timerInterval = 5000, 				--Tick every 5,000 milliseconds 

	fadeEnabled = false,
	fadeValue = undefined,
	fadeTimer = undefined,
	fadeInterval = 1, 				-- Tick every frame
	
	forceUpdate = false, 			--Circumvent any dependencies and forcefully update the shader's material.
	
	optionsPanel = undefined,
	displayComboBox = undefined,
	exportComboBox = undefined,
	currentSelection = undefined,	--Tracks the current valid selection.
	currentMaterial = undefined,	--Tracks the current material node
	currentExportOption  = "txd", -- Default to the texture dictionary pipeline
	lastMaterialState = undefined,
	
	--Rage_Shader specific.
	lastRageShaderState = RageShaderState(),  --Based on what type of material is used, this can be a single instance or an array.
	
	tempFolder = (RsConfigGetToolsDir core:true) + "tmp/shadereditor/",
	
	fn OnFadeTick s e =
	(
		if shaderEditorInstance.fadeTimer != undefined then 
		(
			if shaderEditorInstance.isConnected == true then
			(
				RemoteConnection.WriteIntWidget shaderEditorInstance.BoundingBoxOpacityWidgetName shaderEditorInstance.fadeValue 
				shaderEditorInstance.fadeValue = shaderEditorInstance.fadeValue - 1
				if shaderEditorInstance.fadeValue == 0 then
				(
					shaderEditorInstance.fadeTimer.Stop()
				)
			)
			else
			(
				shaderEditorInstance.fadeTimer.Stop()
			)
		)
	),
	
	fn OnFadeStart =
	(
		if fadeEnabled == true then
		(
			fadeValue = 255
			
			if fadeTimer == undefined or fadeTimer.Enabled == false then
			(
				fadeTimer = dotNetObject "System.Windows.Forms.Timer"
				dotnet.addEventHandler fadeTimer "tick" OnFadeTick
				fadeTimer.Interval = fadeInterval 
				fadeTimer.Start()
			)
		)
	),

	fn BuildTextureDictionary  texturePath tclPath = (
			
		RsToolsRoot = RsConfigGetToolsDir core:true
		RsProjectName = RsConfigGetProjectName core:true
				
		
		textureName = getFilenameFile texturePath
		txdDirectory = RsConfigGetIndependentDir() + "/"
		txdPath = txdDirectory + "temp/shadereditor/" + textureName + ".itd.zip"

		RsMakeSurePathExists txdPath
		
		txdAssetPackFile = AP3AssetFile()
		outputFileName = (txdDirectory + "temp/shadereditor/" + txdAssetPackFile.Initialize() + ".xml")

		zipFile = txdPath

		zipNode = txdAssetPackFile.AddZipArchive zipFile
		txdAssetPackFile.AddFile zipNode texturePath
		txdAssetPackFile.AddFile zipNode tclPath
		
		txdAssetPackFile.ValidateXML()

		txdAssetPackFile.WriteXmlFile outputFileName
		
		local result = AP3Invoke.Pack #(outputFileName) args:#() debug:true
		if (result != 0 ) then(
			gRsUlog.LogError "Something went wrong packing texture data to zip. See errors above."
			return undefined
		)

		local platform = RemoteConnection.GetPlatform() as name
		local platformDirectory = undefined
		local platformExtension = undefined

		if ( platform == "Win32" as name ) then
		(
			platformDirectory = ( RsProjectGetTargetDir "win32" ) -- PC (w)
			platformExtension = ".wtd"
			platform = "win32"
		)
		else if ( platform == "Win64" as name ) then
		(
			platformDirectory = ( RsProjectGetTargetDir "win64" ) -- x64 (y)
			platformExtension = ".ytd"
			platform = "x64"
		)
		else if ( platform == "Xbox360" as name ) then
		(
			platformDirectory = ( RsProjectGetTargetDir "xbox360" ) -- Xenon (x)
			platformExtension = ".xtd"
			platform = "xbox360"
		)
		else if ( platform == "PlayStation3" as name ) then
		(
			platformDirectory = ( RsProjectGetTargetDir "ps3" ) -- Ps3 (c)
			platformExtension = ".ctd"
			platform = "ps3"
		)
		else if ( platform == "XboxOne" as name ) then
		(
			platformDirectory = ( RsProjectGetTargetDir "xboxone" ) -- Durango (d)
			platformExtension = ".dtd"
			platform = "xboxone"
		)
		else if ( platform == "PS4" as name ) then
		(
			platformDirectory = ( RsProjectGetTargetDir "ps4" ) -- Ps4 (o)
			platformExtension = ".otd"
			platform = "ps4"
		)
		else
		(
			gRsUlog.LogError ("Unknown platform (" + platform as string + ") recieved from RemoteConnection!  Unable to build texture dictionaries.")
			return undefined
		)

		local texDictFile = (RsConfigGetPatchDir core:true) + textureName + platformExtension
		result = AP3Invoke.Convert #(zipFile) args:#(" --preview") debug:true

		if (result != 0 ) then(
			gRsUlog.LogError "Something went wrong converting zip to " + (platformExtension as string) + ". See errors above."
			return undefined
		)else(
			append RsShaderEditorModifiedFileList texDictFile
		)

		texDictFile
	),

	-- ExportDDSTexture newMaterialFile ddsFilename tcsPathname
	fn ExportDDSTexture inputFilename ddsFilename tcsPathname = 
	(
		local result = makedir tempFolder all:true
		if result == false then
		(
			print ("Unable to create directory " + tempFolder)
			continue
		)
		
		--	Convert bitmap to a texture.
		print ("Converting " + inputFilename as string + " to " + ddsFilename + "...")
		gRsULog.ClearLogDirectory()
		result = RsRexExportTexture inputFilename ddsFilename uniLogFile:(gRsUlog.Filename())

		if result == false then
		(
			gRsUlog.Validate()
			print ("Unable to create texture " + ddsFilename + " from file " + inputFilename + ".")
			return undefined
		)
		
		-- At the time of writing, only maps were supported for shader editing.  If peds and vehicles get added, the shader editor
		-- will need to be aware what type of asset it is dealing with so the root TCS folder is correct.
		tclFile = tempFolder + ((dotNetClass "System.IO.Path").GetFileNameWithoutExtension ddsFilename) + ".tcl"
		print ("Generating reference file " + tclFile)
		RsGenerateTemplateReferenceFile tclFile tcsPathname
		
		if ( currentExportOption == "txd" ) then
		(
			platformTextureDictionary = BuildTextureDictionary ddsFilename tclFile
			return platformTextureDictionary
		)
		else if ( currentExportOption == "dds" ) then
		(
			return ddsFilename
		)
		else
		(
			print ("Unknown texture option: " + currentExportOption as string + ".  Unable to continue.")
			return undefined 
		)
	),
	
	fn DeleteTempDirectory = 
	(
		if (tempFolder == undefined) or (tempFolder != "") then return false

		local targetedFiles = (tempFolder + "*.*")
		local files = getFiles targetedFiles
		for file in files do
		(
			try (
				deleteFile file
			)catch(
				gRsUlog.LogWarning "Unable to delete temporary file : " + file
			)
		)


		if((RsShaderEditorModifiedFileList != undefined) and (RsShaderEditorModifiedFileList.count > 0)) then (

			for file in RsShaderEditorModifiedFileList do(
				if(file != undefined and (RsFileExists file)) then (
					try (
						deleteFile file
					)catch(
						gRsUlog.LogWarning "Unable to delete temporary file : " + file
					)
				)
					
			)

		)


	),
	
	fn CreateTCSFile materialPathname mat matIndex ddsFilename =
	(
		local materialFilename = filenameFromPath materialPathname
		
		local tcsPathname = RsConfigGetTCSMapsRoot() + (RsRemoveExtension materialFilename) + ".tcs"
		
		local tcsTemplateName = RstGetTextureTemplate mat matIndex
		local tcsTemplatePathname = RsConfigGetTCPMapsRoot() + tcsTemplateName + ".tcp"
		
		if( not RsFileExist tcsPathname ) then
		(
			RsGenerateTemplateReferenceFile tcsPathname tcsTemplatePathname sourceTextures:#(materialPathname) exportTexture:(ddsFilename)
		)
		
		tcsPathname
	),
	
	fn LoadNewTexture shaderName materialChannel oldMaterialFilePath newMaterialFile mat matIndex =
	(
		local files = (filterstring newMaterialFile "+")
		if(files == undefined or files.count == 0)then (
			return false
		)
		local filename = getFilenameFile files[1]
		if files.count > 1 then
		(
			for i = 2 to files.count do
			(
					filename = filename + getFilenameFile files[2]
			)
		)
		
		local ddsFilename = RsConfigGetMapsTexDir() + filenameFromPath filename + ".dds"		
		local tcsPathname = CreateTCSFile newMaterialFile mat matIndex ddsFilename
		local txdFilename = ExportDDSTexture newMaterialFile ddsFilename tcsPathname
		if txdFilename == undefined then
		(
			print "An error occurred exporting the texture.  Please refer to the Build Monitor for more information."
			return false
		)
		
		local oldMaterialFile = getFilenameFile oldMaterialFilePath
		local oldMaterialFileLower = ToLower oldMaterialFile
		local loadTextureOutput = RemoteConnection.SendCommand("se_loadtexture " + shaderName + " " + materialChannel + " " + oldMaterialFileLower + " " + txdFilename)

		-- NOTE: The output that comes from the se_loadtexture can potentially be a list of textures that must be chosen by the user.
		-- In the case that multiple variables use the same texture, this disambiguation will be necessary. 
		--When this occurs, the command will send out textures in the following format:
		--			<shader variable> - <filename>
		--We rely on this command to parse the text below and determine what to do next.
		
		if loadTextureOutput != undefined and loadTextureOutput != "" then
		(
			textureArray = filterString loadTextureOutput ","

			if textureArray.count == 1 then
			(
				--If there is only one texture to choose from, then assume this is the one the user desires to change.
				--No need to prompt.
				textureInfo = filterstring textureArray[1] "-"
				
				if textureInfo.count == 2 then
				(
					textureInfo[2] = getFilenameFile textureInfo[2]
					RemoteConnection.SendCommand("se_loadtexture " + shaderName + " " + materialChannel + " " + textureInfo[2] + " " + txdFilename)
				)
			)
			else if textureArray.count > 1 then
			(
				for textureIndex = 1 to textureArray.Count do
				(
					textureInfo = filterstring textureArray[textureIndex] "-"
					if textureInfo.count == 2 then
					(
						textureArray[textureIndex] = textureInfo[1] + " - " + getFilenameFile textureInfo[2]
					)
				)
				
				shaderEditorChooser.Create shaderName materialChannel oldMaterialFile textureArray	
				
				local selectedTextureName = shaderEditorChooser.SelectedItem
				if selectedTextureName != undefined and selectedTextureName != "All" then
				(
					RemoteConnection.SendCommand("se_loadtexture " + shaderName + " " + materialChannel + " " + oldMaterialFile + " " + txdFilename + " " + (shaderEditorChooser.ShaderListBox.SelectedIndex as string) )
				)
				else if (selectedTextureName == "All") then
				(
					-- Loop through and update all the textures in the list.
					for textureIndex = 1 to textureArray.Count do
					(
						--Note: Always update the 0th index.
						RemoteConnection.SendCommand("se_loadtexture " + shaderName + " " + materialChannel + " " + oldMaterialFile + " " + txdFilename + " 0")
					)
				)
			)
		)
		
		return true
	),
	
	fn UpdateVariable shaderName diffuseTexture variableName variableType variableValue =
	(
		-- Assemble a path for the RAG widget to edit.
		-- Example: Shader Edit/Shaders/normal_spec_wrinkle - sofa_diffuse/Material Variables/Bumpiness
		if variableType == undefined then
		(
			return undefined
		)
				
		local WidgetPath  = undefined
		if diffuseTexture != undefined then
		(
			WidgetPath = ShaderEditorBaseWidgetPath + shaderName + " - " + diffuseTexture + MaterialVariablesSubPath + variableName
		)
		else
		(
			WidgetPath = ShaderEditorBaseWidgetPath + shaderName + MaterialVariablesSubPath + variableName
		)
		
		if variableType == "float" then
		(
			RemoteConnection.WriteFloatWidget WidgetPath variableValue
			RemoteConnection.SendSyncCommand()
		)
		else if variableType == "vector3" then
		(
			variableValue = point3 (variableValue.x) (variableValue.y) (variableValue.z)
			RemoteConnection.WriteVector3Widget WidgetPath variableValue
		)
		else if variableType == "vector4" then
		(
			variableValue = point4 (variableValue.x) (variableValue.y) (variableValue.z) (variableValue.w)
			RemoteConnection.WriteVector4Widget WidgetPath variableValue

			widgetPathX = WidgetPath + " X"
			widgetPathY = WidgetPath + " Y"
			widgetPathZ = WidgetPath + " Z"
			widgetPathW = WidgetPath + " W"
			RemoteConnection.WriteFloatWidget widgetPathX variableValue.x
			RemoteConnection.WriteFloatWidget widgetPathY variableValue.y
			RemoteConnection.WriteFloatWidget widgetPathZ variableValue.z
			RemoteConnection.WriteFloatWidget widgetPathW variableValue.w
		)
	),
	
	fn ProcessStandardMaterial obj lastMaterialState =
	(
		--Export all of the maps of the material.
		for materialIndex = 1 to obj.mapEnables.count do
		(
			--Update a material's map name.
			local mapObject = obj.maps[materialIndex]
			if mapObject != undefined then
			(
				local mapType = classof mapObject
				if mapType == BitmapTexture then
				(
					if lastMaterialState.maps[materialIndex].filename != mapObject.filename then
					(
						local oldMaterialFileName = getFilenameFile lastMaterialState.maps[materialIndex].filename						
						local shaderName = "default"  -- TODO:  Is this going to be the case for all bitmaps?
						local materialChannel = "null"  --Convention for the runtime to understand that channel-filtering is off.
						
						if obj.shaderType == 1 then  --Blinn
						(
							case materialIndex of 
							(
								2: materialChannel = "DiffuseSampler"
								3: materialChannel = "SpecSampler"
								9: materialChannel = "BumpSampler"
							)
						)

						if materialChannel != undefined then 
						(
							LoadNewTexture shaderName materialChannel oldMaterialFileName mapObject.filename obj materialIndex
						)
					)
				)
			)
		)
	),
	
	fn ProcessRageShader obj lastRageShaderState =
	(
		local shaderName = RstGetShaderName obj
		shaderName = getFilenameFile shaderName
		
		local variableCount = RstGetVariableCount obj	
		for i = 1 to variableCount do
		(
			local varName = ( RstGetVariableName obj i )
			local varType = ( RstGetVariableType obj i )
			local varValue = ( RstGetVariable obj i )

			if (varType as string) == "texmap" then 
			(
				local safeVarName = "null"
				local variable = lastRageShaderState.GetVariable i
				local oldMaterialFile = variable.VariableValue
				local targetMaterialName = getFilenameFile variable.VariableValue
				local useAlphaFromDiffuse = RstGetUseDiffuseAlpha obj
				
				-- NOTE:  matchPattern is used here because some shader use "1; Diffuse Texture" 
				-- and "1: Specular Texture" for their texture slot variables.
				if matchPattern varName pattern:"Diffuse Texture" == true then
				(
					local isAlphaShader = RstGetIsAlphaShader obj
					if isAlphaShader then
					(
						local alphaTextureName = RstGetAlphaTextureName obj i
						local oldAlphaTextureName = lastRageShaderState.GetAlphaTextureName i
						
						local diffuseMapFileName = getFilenameFile oldMaterialFile
						local diffuseAlphaMapFileName = getFilenameFile oldAlphaTextureName
						
						oldMaterialFile = oldMaterialFile + "+" + oldAlphaTextureName
						varValue = varValue + "+" + alphaTextureName
						
						targetMaterialName = diffuseMapFileName + diffuseAlphaMapFileName
					)
					
					safeVarName = "DiffuseSampler"
				)
				else if matchPattern varName pattern:"Bump Texture" == true then
				(
					safeVarName = "BumpSampler"
				)
				else if matchPattern varName pattern:"Specular Texture" == true then
				(
					safeVarName = "SpecSampler"
				)
				
				if oldMaterialFile != varValue or forceUpdate == true then
				(
					LoadNewTexture shaderName safeVarName oldMaterialFile varValue obj i
					lastRageShaderState.SetVariable i varValue
					if currentSelection != undefined then select currentSelection
				)
			)
			else
			(
				--Find the name of the diffuse texture because all of the RAG widgets are based on it for a name.
				local diffMap = undefined
				local idxDiffMap = ( GetRageShaderTextureIndex obj  "Diffuse Texture" )
				
				if idxDiffMap != undefined then 
				(
					diffMap = ( RstGetVariable obj idxDiffMap )
					diffMap = getFilenameFile diffMap
					
					local isAlphaShader = RstGetIsAlphaShader obj
					if isAlphaShader then
					(
						local alphaTextureName = RstGetAlphaTextureName obj idxDiffMap			
						alphaTextureName = getFilenameFile alphaTextureName						
						diffMap = diffMap + alphaTextureName
					)
				)

				UpdateVariable shaderName diffMap varName varType varValue
				lastRageShaderState.SetVariable i varValue	
			)
		)
	),
	
	fn UpdateLastMaterial obj = 
	(
		local className = classof obj
		if className == Rage_Shader then
		(
			lastMaterialState = undefined 
			lastRageShaderState = RageShaderState()
			lastRageShaderState.Update obj
		)
		else if className == StandardMaterial then
		(
			lastMaterialState = copy obj
			lastRageShaderState = RageShaderState()
			lastRageShaderState.Reset()	
		)
		else if className == MultiMaterial then
		(
			lastMaterialState = copy obj
			lastRageShaderState = #()
			for materialIndex = 1 to obj.numsubs do
			(
				lastMaterialState.materialList[materialIndex] = copy obj.materialList[materialIndex]
				newRageShaderState = undefined 
				
				local subClass = classof lastMaterialState.materialList[materialIndex] 
				if subClass == Rage_Shader then
				(
					newRageShaderState = RageShaderState()
					newRageShaderState.Update lastMaterialState.materialList[materialIndex]
				)
				
				append lastRageShaderState newRageShaderState					
			)
		)
	),
	
	fn OnMaterialChanged obj = 
	(
		if ( RemoteConnection.IsConnected() == false ) then
		(
			return undefined
		)
		
		print ("Updating material: " + currentMaterial as string)
		local className = classof currentMaterial
		if className == StandardMaterial then
		(
			if obj != currentMaterial then
			(
				print ("Current selection in the Material Editor is not associated with the object selected.  No change will be made.")
				return undefined
			)
			
			ProcessStandardMaterial currentMaterial lastMaterialState
		)
		else if className == Rage_Shader then
		(
			if obj != currentMaterial then
			(
				print ("Current selection in the Material Editor is not associated with the object selected.  No change will be made.")
				return undefined
			)
			
			ProcessRageShader currentMaterial lastRageShaderState
		)
		else if className == MultiMaterial then
		(
			local processAll = true
			if obj != currentMaterial then
			(
				processAll = false
			)
			
			for materialIndex = 1 to currentMaterial.numsubs do
			(
				local subMaterial = currentMaterial.materialList[materialIndex]
				local lastSubMaterial = lastMaterialState.materialList[materialIndex]
				local subMaterialClass = classof subMaterial

				if (processAll == false and obj == subMaterial) or (processAll == true) then
				(
					print ("Processing material slot " + materialIndex as string + "...")
					if subMaterialClass == StandardMaterial then
					(
						ProcessStandardMaterial subMaterial lastSubMaterial
					)
					else if subMaterialClass == Rage_Shader then
					(
						ProcessRageShader subMaterial lastRageShaderState[materialIndex]
					)
					
					if ( processAll == false ) then
					(
						exit
					)
				)
			)
		)
		
		--Update the currentMaterial here to be able to determine diffs.
		UpdateLastMaterial currentMaterial
	),
	
	fn UpdateSelectedMaterial forceUpdate = 
	(
		if shaderEditorInstance.currentMaterial == undefined then
		(
			return undefined
		)

		shaderEditorInstance.forceUpdate = forceUpdate

		currentSelectedMaterial = medit.GetCurMtl()
		shaderEditorInstance.OnMaterialChanged currentSelectedMaterial
		
		shaderEditorInstance.forceUpdate = false
	),
	
	fn UpdateAllMaterials =
	(
		shaderEditorInstance.forceUpdate = true
		
		if currentMaterial != undefined then
		(
			shaderEditorInstance.OnMaterialChanged currentMaterial
		)
		
		shaderEditorInstance.forceUpdate = false
	),
	
	fn UpdateDisplayOptions = 
	(
		if isConnected == true then
		(
			if fadeTimer != undefined and fadeTimer.Enabled == true then
			(
				fadeTimer.Stop()
			)
		
			--All of these indices map to the Display Options array.
			if displayComboBox.SelectedIndex == 0 then
			(
				--On.
				RemoteConnection.WriteBoolWidget ShaderEditDebugDrawWidgetName true
				RemoteConnection.WriteIntWidget BoundingBoxOpacityWidgetName 255 
				fadeEnabled = false
			)
			else if displayComboBox.SelectedIndex == 1 then
			(
				--Fade.
				RemoteConnection.WriteBoolWidget ShaderEditDebugDrawWidgetName true
				fadeEnabled = true
				OnFadeStart()
			)
			else if displayComboBox.SelectedIndex == 2 then
			(
				--Off.
				RemoteConnection.WriteBoolWidget ShaderEditDebugDrawWidgetName false
				RemoteConnection.WriteIntWidget BoundingBoxOpacityWidgetName 0
				fadeEnabled = false
			)
		)
	),
	
	fn UpdateExportOptions = 
	(
		if isConnected == true then
		(
			--All of these indices map to the Export Options array.
			if exportComboBox.SelectedIndex == 0 then
			(
				--Use texture dictionaries.
				currentExportOption = "txd"
			)
			else if exportComboBox.SelectedIndex == 1 then
			(
				--Use raw DDS files.
				currentExportOption = "dds"
			)
		)
	),
	
	fn CreateHandlers materialObj = 
	(
		if undefined==materialObj then
			return false
		
		local materialClass = classof materialObj
		if materialClass == MultiMaterial then
		(
			-- Do not put a change handler on the root MultiMaterial.
			-- TODO: Will this cause bugs with adding and removing new materials to that list?
			
			for materialIndex = 1 to currentMaterial.materialList.count do 
			(
				local subMaterial = currentMaterial.materialList[materialIndex]
				if subMaterial != undefined then
				(
					when parameters subMaterial change id:#shaderEditorHandlers handleAt:#redrawViews currentMaterial do shaderEditorInstance.OnMaterialChanged currentMaterial
				)
			)
		)
		else 
		(
			when parameters materialObj change id:#shaderEditorHandlers handleAt:#redrawViews obj do 
				shaderEditorInstance.OnMaterialChanged obj
		)
	),
	
	fn DeleteHandlers = 
	(
		deleteAllChangeHandlers id:#shaderEditorHandlers
	),
	
	fn ResetSelection =
	(
		currentSelection = undefined
		currentMaterial = undefined
		lastMaterialState = undefined
		DeleteHandlers()
		
		--Notify the game that no shader has been selected.
		if isConnected == true then
		(
			RemoteConnection.SendCommand("se_edit null")
		)
	),
	
	fn OnSelectionChange = 
	(
		if $selection.count == 0 then
		(
			ResetSelection()
			return false			
		)
		else if $selection.count > 1 then
		(
			ResetSelection()
			return false
		)
		else if $selection[1] == currentSelection then
		(
			--Nothing to be done.
			return false
		)
		
		DeleteHandlers()		
		currentSelection = $selection[1]
		currentMaterial = currentSelection.material
		
		if currentSelection == undefined or currentSelection.material == undefined then
		(
			print "Current Selection is not valid."
			ResetSelection()
			return false
		)
		
		if isConnected == true then
		(				
			local found = false
			while ( currentSelection != undefined and found == false ) do
			(
				local nodeName = currentSelection.name
				local contentNode = undefined
				
				if (isRSref currentSelection) == true or
					(classof currentSelection) == XRefObject then
				(
					contentNode = RsContentTree.GetContentNode currentSelection.filename
				)
				else
				(
					sceneName = maxFilePath + maxFileName
					contentNode = RsContentTree.GetContentNode sceneName
				)
				
				nodeName = currentSelection.name
				if contentNode != undefined then
				(
					nodeName = contentNode.Owner.Branch.Project.AssetPrefix.MapPrefix + nodeName
				)
				
				local foundObject = RemoteConnection.SendCommand("se_edit " + nodeName)
				if foundObject != undefined then
					foundObject = foundObject as integer --A string is returned from the SendCommand function, turn it into as integer.
				else
					foundObject = 0  --No object found.				
				
				if  foundObject != 0 then
				(
					--We have found a valid object in-game.
					found = true
					print ("Editing node: " + currentSelection.name + ".")		
				)
				else
				(
					if undefined!=currentSelection.parent then
					(
						currentSelection = currentSelection.parent
						currentMaterial = currentSelection.material
					)
					else
					(
						exit
					)
				)
			)
			
			UpdateLastMaterial currentSelection.material
			CreateHandlers currentMaterial
		
			if found == false then
			(
				print ("No selection in-game has been found.")
				RemoteConnection.SendCommand("se_edit null")
			)
			else
			(
				OnFadeStart()
			)
		)
		
		return true
	),	
	
	fn OnTick s e =
	(
		if RemoteConnection.IsConnected() == false then
		(
			--If connection has faltered, then notify the UI.
			shaderEditorInstance.OnDisconnect()
		)
	),
	
	fn OnConnect = 
	(
		-- Call into DLL to establish connection.	
		connectionResult = RemoteConnection.Connect()
				
		if connectionResult == false then
		(
			print ("Unable to establish connection to the game!")
		)
		else
		(			
			RemoteConnection.SendCommand("getupdates \"" + ShaderEditBank + "\" on");
			
			RemoteConnection.WriteBoolWidget ShaderLiveEditEnableWidgetName true
			RemoteConnection.WriteBoolWidget ShaderScenePickerWidgetName false
			
			--Create a periodic timer to ping the connection status in the assembly.
			connectionTimer = dotNetObject "System.Windows.Forms.Timer"
			dotnet.addEventHandler connectionTimer "tick" OnTick
			connectionTimer.Interval = timerInterval
			connectionTimer.Start()
			
			optionsPanel.Enabled = true
			connectButton.Text = "Disconnect"	
			
			currentSelection = undefined
			
			OnSelectionChange()
		
			UpdateDisplayOptions()
		)
	),

	fn OnDisconnect = 
	(
		if connectionTimer != undefined then
		(
			--Stop the ongoing timer.
			connectionTimer.Stop()
		)
		
		if fadeTimer != undefined then
		(
			fadeTimer.Stop()
		)
		
		if RemoteConnection.IsConnected() then
		(
			RemoteConnection.WriteBoolWidget ShaderLiveEditEnableWidgetName false
			RemoteConnection.WriteBoolWidget ShaderScenePickerWidgetName false
			
			RemoteConnection.SendCommand("getupdates \"" + ShaderEditBank + "\" off");
			
			RemoteConnection.Disconnect()			
		)
		isConnected = false
		connectButton.Text = "Connect" 
	),
	
	-- .NET Events
	fn OnConnectButtonClick s e =
	(
		if shaderEditorInstance.isConnected == false then
		(
			shaderEditorInstance.isConnected = true
			shaderEditorInstance.OnConnect()
		)
		else
		(
			shaderEditorInstance.isConnected = false
			shaderEditorInstance.OnDisconnect()
		)
	),
	
	fn OnUpdateSelectedMaterialButtonClick s e =
	(
		shaderEditorInstance.UpdateSelectedMaterial true
	),
	
	fn OnUpdateAllMaterialsButtonClick s e = 
	(
		shaderEditorInstance.UpdateAllMaterials()
	),
	
	fn OnDisplayOptionsSelectedIndexChanged s e = 
	(
		shaderEditorInstance.UpdateDisplayOptions()
	),
	
	fn OnExportOptionsSelectedIndexChanged s e = 
	(
		shaderEditorInstance.UpdateExportOptions()
	),
	
	fn OnHelpLinkClicked = 
	(
		shellLaunch "explorer.exe" shaderEditorInstance.HelpLinkURL 
	),
	
	fn OnFileOpened = 
	(
		shaderEditorInstance.ResetSelection()
	),
	
	fn OnFormClosing = 
	(
		--Remove callback in rstMaxMtl plug-in.
		RstRemoveValueChangedCallback ShaderEditorMaxScriptCallback
		
		if( shaderEditorInstance.IsConnected ) then
		(
			shaderEditorInstance.OnDisconnect()
		)
		shaderEditorInstance.ResetSelection()
		
		shaderEditorInstance.DeleteTempDirectory()
		
		shaderEditorInstance.DestroyUI()
		
		callbacks.removeScripts id:#shaderEditorSelectionChanged
		callbacks.removeScripts id:#shaderEditorFilePreOpen
	),
	
	fn Create = 
	(
		OnSelectionChange()
		return true
	),

	fn CreateUI = 
	(
		--Register a callback in the rstMaxMtl plug-in for when a Rage Shader object has been changed.
		RstRegisterValueChangedCallback ShaderEditorMaxScriptCallback
		
		mainForm = dotNetObject "maxCustomControls.maxForm"
		mainForm.Size = dotNetObject "System.Drawing.Size" formDefaultWidth formDefaultHeight
		mainForm.Text = "Shader Editor"
		mainForm.startPosition = startingPosition_Manual
		mainForm.Location = dotNetObject "System.Drawing.Point" 0 120
		mainForm.FormBorderStyle = formBorderStyle_FixedToolWindow		--Is there a better alternative?
		mainForm.MaximumSize = dotNetObject "System.Drawing.Size" maxWidth maxHeight
		mainForm.MinimumSize = dotNetObject "System.Drawing.Size" minWidth minHeight
		dotNet.AddEventHandler mainForm "Closing" OnFormClosing
				
		-- Create elements of the base form.
		--Main Panel
		mainPanel = dotNetObject "System.Windows.Forms.Panel"
		mainPanel.Dock = dockStyle_Fill

		connectButton = dotNetObject "Button"
		connectButton.Width = defaultButtonWidth
		connectButton.Height = defaultButtonHeight
		connectButton.Text = "Connect"
		connectButton.Font = Font_Calibri
		connectButton.Location = dotNetObject "System.Drawing.Point" 3 3
		connectButton.FlatStyle =  (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		dotNet.AddEventHandler connectButton "Click" OnConnectButtonClick
		mainPanel.Controls.Add connectButton
		
		helpLinkLabel = dotNetObject "System.Windows.Forms.LinkLabel"
		helpLinkLabel.Text = "Help"
		helpLinkLabel.Width = defaultLinkLabelWidth
		helpLinkLabel.Height = defaultLinkLabelHeight
		helpLinkLabel.Location = dotNetObject "System.Drawing.Point" 110 (connectButton.Size.Height+5)
		dotNet.AddEventHandler helpLinkLabel "LinkClicked" OnHelpLinkClicked
		mainPanel.Controls.Add helpLinkLabel		
		
		optionsPanel = dotNetObject "System.Windows.Forms.Panel"
		optionsPanel.Location = dotNetObject "System.Drawing.Point" 3 (helpLinkLabel.Location.Y+helpLinkLabel.Size.Height+5)
		optionsPanel.Size = dotNetObject "System.Drawing.Size" formDefaultWidth formDefaultHeight
		optionsPanel.SuspendLayout()

		updateSelectedMaterialButton = dotNetObject "System.Windows.Forms.Button"
		updateSelectedMaterialButton.Width = defaultButtonWidth
		updateSelectedMaterialButton.Height = defaultButtonHeight
		updateSelectedMaterialButton.Text = "Update Selected Material"
		updateSelectedMaterialButton.Location = dotNetObject "System.Drawing.Point" 0 0 
		dotNet.AddEventHandler updateSelectedMaterialButton "Click" OnUpdateSelectedMaterialButtonClick
		
		updateAllMaterialsButton = dotNetObject "System.Windows.Forms.Button"
		updateAllMaterialsButton.Width = defaultButtonWidth
		updateAllMaterialsButton.Height = defaultButtonHeight
		updateAllMaterialsButton.Text = "Update All Materials For Selected Object"
		updateAllMaterialsButton.Location = dotNetObject "System.Drawing.Point" 0 (updateSelectedMaterialButton.Location.Y+updateSelectedMaterialButton.Height)
		dotNet.AddEventHandler updateAllMaterialsButton "Click" OnUpdateAllMaterialsButtonClick

		displayOptionsLabel = dotNetObject "System.Windows.Forms.Label"
		displayOptionsLabel.Text = "Display:" 
		displayOptionsLabel.Size = dotNetObject "System.Drawing.Size" 47 20
		displayOptionsLabel.Location = dotNetObject "System.Drawing.Point" 3 (updateAllMaterialsButton.Location.Y+updateAllMaterialsButton.Height+5)
		
		displayComboBox = dotNetObject "System.Windows.Forms.ComboBox"
		displayComboBox.Width = defaultButtonWidth - displayOptionsLabel.Width - 2
		displayComboBox.Height = defaultButtonHeight
		displayComboBox.DropDownStyle = DropDownList;
		displayComboBox.Location = dotNetObject "System.Drawing.Point" (displayOptionsLabel.Location.X+displayOptionsLabel.Size.Width) (updateAllMaterialsButton.Location.Y+updateAllMaterialsButton.Size.Height+5)
 		
		for displayIndex=1 to DisplayOptions.count do
		(
			displayComboBox.Items.Add(DisplayOptions[displayIndex])
		)
		
		displayComboBox.SelectedIndex = 0
		dotNet.AddEventHandler displayComboBox "SelectedIndexChanged" OnDisplayOptionsSelectedIndexChanged
		
		exportOptionsLabel = dotNetObject "System.Windows.Forms.Label"
		exportOptionsLabel.Text = "Export:" 
		exportOptionsLabel.Size = dotNetObject "System.Drawing.Size" 47 20
		exportOptionsLabel.Location = dotNetObject "System.Drawing.Point" 3 (displayOptionsLabel.Location.Y+displayOptionsLabel.Height+5)
		
		exportComboBox = dotNetObject "System.Windows.Forms.ComboBox"
		exportComboBox.Width = defaultButtonWidth - displayOptionsLabel.Width - 2
		exportComboBox.Height = defaultButtonHeight
		exportComboBox.DropDownStyle = DropDownList;
		exportComboBox.Location = dotNetObject "System.Drawing.Point" (exportOptionsLabel.Location.X+exportOptionsLabel.Size.Width) (displayOptionsLabel.Location.Y+displayOptionsLabel.Size.Height+5)
		
		for exportIndex=1 to ExportOptions.count do
		(
			exportComboBox.Items.Add(ExportOptions[exportIndex])
		)
		
		exportComboBox.SelectedIndex = 0
		dotNet.AddEventHandler exportComboBox "SelectedIndexChanged" OnExportOptionsSelectedIndexChanged

		optionsPanel.Controls.Add updateSelectedMaterialButton
		optionsPanel.Controls.Add updateAllMaterialsButton		
		optionsPanel.Controls.Add displayOptionsLabel
		optionsPanel.Controls.Add displayComboBox
		optionsPanel.Controls.Add exportOptionsLabel
		optionsPanel.Controls.Add exportComboBox
		optionsPanel.Enabled = false --Disabled until connected
		
		mainPanel.Controls.Add optionsPanel 
		
		optionsPanel.ResumeLayout(false)
		optionsPanel.PerformLayout()
		
		mainForm.Controls.Add mainPanel
		
		--Display the user interface.
		mainForm.showModeless()
		mainForm
	),
	
	fn DestroyUI = 
	(
		--combo boxes must be disposed in a deterministic fashion due to a hideous bug in Max/.NET Interop.
		displayComboBox.Dispose()
		exportComboBox.Dispose()
	)
)

if shaderEditorInstance != undefined and shaderEditorInstance.mainForm != undefined then
(
	shaderEditorInstance.mainForm.Close()
)

shaderEditorInstance = ShaderEditorStruct()		
shaderEditorChooser = ShaderEditorChooser()

result = shaderEditorInstance.Create()
if result == true then
(
	shaderEditorInstance.CreateUI()
	
	callbacks.addScript #selectionSetChanged "shaderEditorInstance.OnSelectionChange()" id:#shaderEditorSelectionChanged
	callbacks.addScript #filePreOpen "shaderEditorInstance.OnFileOpened()" id:#shaderEditorFilePreOpen
)
else
(
	print "An error has occurred instantiating the Shader Editor!"
)