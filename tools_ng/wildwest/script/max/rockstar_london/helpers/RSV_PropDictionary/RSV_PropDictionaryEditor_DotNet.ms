--=-=-=-=-=-=-=-=-=-=-=-=-= RSLDN_PropDictionaryEditor_DotNet =-=-=-=-=-=-=-=-=-=-=-=-=--
/*
	File:
		RSLDN_DdotNetStruct.ms
	Description:
		Prop dictionary editor. Allows you to create and edit prop dictionaries used by the prop placer to place props in the levels.
		Displays various object properties and custom states to help with bug fixing and tracking the current state of a prop.
	Created by:
		Paul Truss
		Senior Technical Artist
		Rockstar London
	History:
		Created March 24 2009
*/
--=-=-=-=-=-=-=-=-=-=-=-=-= RSLDN_PropDictionaryEditor_DotNet =-=-=-=-=-=-=-=-=-=-=-=-=--

--=-=-=-=-=-=-=-=-=-=-=-=-= dotNet assemblies =-=-=-=-=-=-=-=-=-=-=-=-=--
dotnet.loadAssembly (RsConfigGetWildWestDir() + "script/max/Rockstar_London/dll/RGLExportHelpers.dll")
--=-=-=-=-=-=-=-=-=-=-=-=-= fileIns =-=-=-=-=-=-=-=-=-=-=-=-=--
fileIn (RsConfigGetWildWestDir() + "script/max/Rockstar_London/helpers/RSV_PropDictionary/RSV_PropDictionaryOps.ms") -- load in RSLDN_propDictionaryOps stuct
--filein (RsConfigGetWildWestDir() + "script/max/Rockstar_London/pipeline/RSL_p4.ms")		-- load in p4class/struct
filein "pipeline/util/p4.ms"

--=-=-=-=-=-=-=-=-=-=-=-=-= Globals =-=-=-=-=-=-=-=-=-=-=-=-=--
global init_RSLDN_PropDictionaryEditor

--=-=-=-=-=-=-=-=-=-=-=-=-= RSLDN_PropDictionaryEditor struct =-=-=-=-=-=-=-=-=-=-=-=-=--
struct RSLDN_PropDictionaryEditor
(
	--=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-= VARIABLES =-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=--
	--=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-= VARIABLES =-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=--
	--=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-= VARIABLES =-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=--
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= RSLDN_propDictionaryOps struct instance =-=-=-=-=-=-=-=-=-=-=-=-=--
	dictionaryOps = RSLDN_propDictionaryOps(),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= path variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	thumbnailPath = "X:\\payne\\payne_art\\\localDB\\Thumbs_props\\",
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= array variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	masterStateArray = #(),
	TXDArray = #(),
	layoutDefinition = #("Name", "Control Type", "States"),
	blinnMapArray = #("AmbientMap","DiffuseMap","SpecularMap","SpecularLevelMap","GlossinessMap","SelfIllumMap","OpacityMap","FilterMap","BumpMap","ReflectionMap","RefractionMap","DisplacementMap"),
	dictionary,namesFromDictionary,
	
	imageArray = getFiles (RsConfigGetWildWestDir() + "script/max/Rockstar_London/helpers/RSV_PropDictionary/*.bmp"),
	dictionaryFile,
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= general variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	justOpened = true,
	masterStatesChanged = false,
	masterStatesUpdated = false,
	dictionaryChanged = false,
	structIndex = 0,
	nameIndex = 0,
	isReadOnly,objectFound,dictionarySelection,sceneSelection,editControl,
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= filter variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	objectTypePropertyArray = #(#("Dynamic", "Static", "Fragment_Object"),#(true, true, true)),
	collisionPropertyArray = #(#("No", "Yes", "Multiple"),#(true, true, true)),
	materialPropertyArray = #(#("Rage_Shader", "MultiMaterial",  "Illegal_material"),#(true, true, true)),
	TXDPropertyArray = #(#("CHANGEME"),#(true)),
	effectsPropertyArray = #(#("No", "Yes", "Multiple"),#(true, true, true)),
	lightsPropertyArray = #(#("No", "Yes", "Multiple"),#(true, true, true)),
	
	filterArray = #(#("Type", "Collision", "Material", "TXD", "Effects", "Lights"),#(objectTypePropertyArray, collisionPropertyArray, materialPropertyArray, TXDPropertyArray, effectsPropertyArray, lightsPropertyArray)),
	filterControls = #(),
	trueArray = #(),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= dotNet control variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	dictionaryForm,dictionaryTreeView,sceneTreeView,centerTableLayoutInset,bottomTableLayout,propertiesTabPagePanel1,
	stateEditorForm,stateListView,propertyTableLayout,thumbNailView,controlForm,controlFormNameTextBox,controlFormStatesTextBox,
	propertiesListView,PropertyItemLabel,propertyItemListView,objectPropertiesLabel,enableFilters,editFiltersForm,dictionaryTVRClickChangeTXD,
	dictionaryTVRClickRemove,
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= preset colours =-=-=-=-=-=-=-=-=-=-=-=-=--
	controlColour = (dotNetClass"System.Drawing.Color").fromARGB 197 197 197,
	controlColour_dark1 = (dotNetClass"System.Drawing.Color").fromARGB 190 190 190,
	controlColour_dark2 = (dotNetClass"System.Drawing.Color").fromARGB 177 177 177,
	
	warningColour = (dotNetClass"System.Drawing.Color").fromARGB 226 167 98,
	errorColor = (dotNetClass"System.Drawing.Color").fromARGB 226 98 98,
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= dotNet UI presets =-=-=-=-=-=-=-=-=-=-=-=-=--
	dockStyle = dotNetClass "System.Windows.Forms.DockStyle",
	formBorderStyle = dotNetClass "System.Windows.Forms.FormBorderStyle",
	columnStyle = dotNetClass "System.Windows.Forms.ColumnStyle",
	sizeType = dotNetClass "System.Windows.Forms.SizeType",
	FontLarge = dotNetObject "System.Drawing.Font" "Trebuchet MS" 12 (dotNetClass "System.Drawing.FontStyle").bold,
	FontMedium = dotNetObject "System.Drawing.Font" "Trebuchet MS" 8.0 (dotNetClass "System.Drawing.FontStyle").bold,
	FontStandard = dotNetObject "System.Drawing.Font" "Trebuchet MS" 8.0 (dotNetClass "System.Drawing.FontStyle").Regular,
	FontSmall = dotNetObject "System.Drawing.Font" "Trebuchet MS" 6.5 (dotNetClass "System.Drawing.FontStyle").Regular,
	
	--=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-= functions =-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=--
	--=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-= functions =-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=--
	--=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-= functions =-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=--
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn validPropFile =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Checks the path of the max file to see if it is a prop file by looking for
			"*\\props\\*" in the path. returns true or false
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn validPropFile =-=-=-=-=-=-=-=-=-=-=-=-=--
	fn validPropFile = 
	(
		local filePath = maxFilePath
		local result = matchPattern filePath pattern:"*\\props\\*"
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn traverseTreeViewNodes =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Recursively traverses the "nodes" variable looking for a match to the "searchString"
			variable in "nodes.Item[i].text". If the match is true, it assigns the node to the
			"objectFound" struct variable.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn traverseTreeViewNodes =-=-=-=-=-=-=-=-=-=-=-=-=--
	fn traverseTreeViewNodes searchString nodes =
	(
		if nodes.count > 0 then
		(
			for i = 0 to nodes.count - 1 do
			(
				local found = matchPattern nodes.Item[i].text pattern:searchString
				if found then
				(
					objectFound = nodes.Item[i]
				)
				else
				(
					traverseTreeViewNodes searchString nodes.Item[i].Nodes
				)
			)
		)
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn returnStructArrayIndex =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Searches through the "dictionary" struct variable to find the "maxfile" string
			variable in the "dictionary[i]" struct, "maxFile" property. returns the index of the
			dictionary if true or undefined if false.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn returnStructArrayIndex =-=-=-=-=-=-=-=-=-=-=-=-=--
	fn returnStructArrayIndex maxFile =
	(
		local result = undefined
		for i = 1 to dictionary.count do
		(
			if dictionary[i].maxFile == maxFile or (matchPattern dictionary[i].maxFile pattern:("*" + maxFile)) then result = i
		)
		result
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn findObjectInDictionary =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Searches through the "dictionary" struct variable to find the "name" string
			variable in the "dictionary[i] struct, "objectArray" property. returns the index
			of the dictionary and the index of objectArray in an array if found or undefined
			if not found.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn findObjectInDictionary =-=-=-=-=-=-=-=-=-=-=-=-=--
	fn findObjectInDictionary name =
	(
		local result = undefined
		for i = 1 to dictionary.count do
		(
			local item = dictionary[i]
			local index = findItem item.objectArray name
			if index != 0 then result = #(i, index)
		)
		result
	),

	--=-=-=-=-=-=-=-=-=-=-=-=-= fn checkPropertiesExists =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Checks to see that all the property names in "filterArray"[1] struct array variable
			are present in the "propertyArray" variable. Returns true if all are present or
			false if any are missing.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn checkPropertiesExists =-=-=-=-=-=-=-=-=-=-=-=-=--
	fn checkPropertiesExists propertyArray =
	(
		local result = true
		local names = for item in propertyArray collect (filterString item "|")[1]
		
		for item in filterArray[1] do
		(
			if (findItem names item) == 0 then
			(
				result = false
			)
		)
		result
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn returnTrueItems =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Returns a 2d array containing the property names from the "filterArray"
			struct variable and their property items if any of the property items are
			set to true. This is used in the filter process.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn returnTrueItems =-=-=-=-=-=-=-=-=-=-=-=-=--
	fn returnTrueItems =
	(
		local result = #(#(),#())
		
		for i = 1 to filterArray[2].count do
		(
			local property = filterArray[1][i]
			local array = filterArray[2][i]
			
			for i = 1 to array[1].count do
			(
				local item = array[1][i]
				local checked = array[2][i]
				
				if checked then
				(
					local index = findItem result[1] property
					
					if index > 0 then
					(
						append result[2][index] item
					)
					else
					(
						append result[1] property
						append result[2] #(item)
					)
				)
			)
		)
		result
	),

	--=-=-=-=-=-=-=-=-=-=-=-=-= fn filter =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Checks the "properties" struct variable for items in the
			"trueArray" variable. Returns true if at least one item is
			present or false if none are found.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn filter =-=-=-=-=-=-=-=-=-=-=-=-=--
	fn filter trueArray properties =
	(
		local result = false
		local filtered = for item in properties collect (filterString item "|")[1]
		
		for i = 1 to trueArray[1].count do
		(
			local filterName = trueArray[1][i]
			local index = findItem filtered filterName
			
			local property = (filterString properties[index] "|")[2]
			
			local found = findItem trueArray[2][i] property
			
			if found != 0 then result = true
		)
		
		if trueArray[1].count == 0 then
		(
			result = false
		)
		
		result
	),

	--=-=-=-=-=-=-=-=-=-=-=-=-= fn checkFilters =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			This is the main function that checks the current filters to see if an object
			should be filtered or not. It executes the "checkPropertiesExists()" struct function
			and then the "filter()" struct function. Returns true if the object passes the checks
			or false if not.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn checkFilters =-=-=-=-=-=-=-=-=-=-=-=-=--
	fn checkFilters object =
	(
		local result = false
		
		local indexes = findObjectInDictionary object
		
		local properties = dictionary[indexes[1]].propertyArray[indexes[2]]
		
		local okToContinue = checkPropertiesExists properties
		if okToContinue then
		(
			result = filter trueArray properties
		)
		
		result
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchOnCheckedListBoxChanged =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Exectues the "onCheckedListBoxChanged()" struct function. This is called when the user
			changes the setting of a custom state.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchOnCheckedListBoxChanged =-=-=-=-=-=-=-=-=-=-=-=-=--
	fn dispatchOnCheckedListBoxChanged s e =
	(
		init_RSLDN_PropDictionaryEditor.onCheckedListBoxChanged s e
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn onCheckedListBoxChanged =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Changes the state of the currently selected dictionary entry.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn onCheckedListBoxChanged =-=-=-=-=-=-=-=-=-=-=-=-=--
	fn onCheckedListBoxChanged s e =
	(
		local index = s.SelectedIndex
		local count = s.Items.Count - 1
		
		for i = 0 to count do
		(
			if i != index then
			(
				s.SetItemChecked i false
			)
			else
			(
				s.SetItemChecked i true
			)
		)
		
		if s.Name == "state of play" then
		(
			local completion = findItem masterStateArray[1].Items s.SelectedItem
			
			dictionarySelection.Completion = completion
			
			dictionaryTreeView.invalidate()
		)
		
		dictionary[structIndex].attributeArray[nameIndex][s.Tag.Value] = s.SelectedItem
		dictionaryChanged = true
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn setupTableLayout =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Sets up a dotNet "TableLayoutPanel" object based on the columnCount, rowCount
			and borderStyle variables. Returns a dotNetObject "TableLayoutPanel".
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn setupTableLayout =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn setupTableLayout columnCount rowCount borderStyle =
	(
		local propertyPanel = dotNetObject "TableLayoutPanel"
		propertyPanel.SuspendLayout()
		propertyPanel.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		propertyPanel.CellBorderStyle = borderStyle
		propertyPanel.AutoScroll = true
		propertyPanel.AutoSize = true
		propertyPanel.ColumnCount = columnCount
		propertyPanel.RowCount = rowCount
		
		propertyPanel.BackColor = controlColour
		
		propertyPanel
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn getMaterialByName =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Searches through the scene materials for a material who's name matches the
			"name" variable. Returns the material that matched or undefined if no material name
			matches.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn getMaterialByName =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn getMaterialByName name =
	(
		local result = undefined
		
		for material in sceneMaterials do
		(
			case (classOf material) of
			(
				default:
				(
					if material.name == name then result = material
				)
				Multimaterial:
				(
					for i = 1 to material.materialList.count do
					(
						local subMaterial = material.materialList[i]
						if subMaterial != undefined and subMaterial.name == name then result = subMaterial
					)
				)
			)
		)
		result
	),

	--=-=-=-=-=-=-=-=-=-=-=-=-= fn createImageList =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Creates a dotNet "ImageList" object from the "imageArray" struct variable. Contains "point2"
			and transparentColor optional variables. Returns a dotNetObject "ImageList".
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn createImageList =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn createImageList imageArray point2:[16, 16] transparentColor:(color 125 125 125) =
	(
		local tColour = dotNetClass "System.Drawing.Color"
		local cDepth = dotNetClass "ColorDepth"
		
		local col = transparentColor
		local result = dotNetObject "System.Windows.Forms.ImageList"
		
		result.ColorDepth = cDepth.Depth32Bit
		result.imagesize = dotNetObject "System.Drawing.Size" point2.x point2.y
		result.transparentColor = tColour.fromARGB col.r col.g col.b
		
		for item in imageArray do
		(
			local fileName = symbolicPaths.expandFileName item
			
			imageClass = dotNetClass "System.Drawing.Image"
			temp = imageClass.FromFile filename
			
			result.images.add (dotNetObject "System.Drawing.Bitmap" temp)
			
			temp.Dispose()
			temp = undefined
		)
		result
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn findTextureInRageShader =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Searches through the "material" variable which must be a rage shader for texture filenames that match
			the "texture" string variable. Returns "unknown" if not found or the variable name of the variable that
			matched the "texture" string variable.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn findTextureInRageShader =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn findTextureInRageShader material texture =
	(
		local result = "unknown" 
		local count = RstGetVariableCount material
		local isAlphaShader = RstGetIsAlphaShader material
		local textureCount = 0
		
		for i = 1 to count where (matchPattern (RstGetVariableType material i) pattern:"texmap") do textureCount += 1
		
		local found = false
		
		for i = 1 to count while not found do
		(
			local name = RstGetVariableName material i
			local value = RstGetVariable material i
			
			if value == texture then
			(
				result = name
				found = true
			)
		)
		
		if result == "unknown" and isAlphaShader then
		(
			for i = 1 to count do
			(
				if (RstGetVariableName material i) == "Diffuse Texture" then
				(
					local subTexmap = getSubTexmap material (textureCount + i)
					
					if subTexmap != undefined then
					(
						local alphaTexture = subTexmap.filename
						
						if alphaTexture != undefined and texture == alphaTexture then
						(
							result = "Alpha Texture"
						)
					)
				)
			)
		)
		result
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn findTextureInRageShader =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Searches through the "material" variable which must be a standard max material for texture filenames that match
			the "texture" string variable. Returns "unknown" if not found or the map slot name from the "blinnMapArray"
			struct variable using the index of the variable that matched the "texture" string variable.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn findTextureInRageShader =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn findTextureInStandardMaterial material texture =
	(
		local result ="unknown"
		local count = material.maps.count
		
		for i = 1 to count do
		(
			local currentMap = material.maps[i]
			
			if currentMap != undefined then
			(
				local filename = currentMap.filename
				
				if filename == texture then
				(
					result = blinnMapArray[i]
				)
				if (classOf currentMap) == Normal_Bump then
				(
					filename = currentMap.normal_map.filename
					
					if filename == texture then
					(
						result = blinnMapArray[i]
					)
				)
			)
		)
		result
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn findTextureInMaterial =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Attemps to find the "texture" string variable in the material.
			The material in collected using the "dictionarySelection".Text struct variable. Depending on
			the class of the material, it executes the "findTextureInStandardMaterial()" struct function
			or the "findTextureInRageShader()" struct function. Returns "unknown" if the texture is not found or
			the map slot name if it is found.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn findTextureInMaterial =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn findTextureInMaterial texture =
	(
		local result = "unknown"
		local nodeExists = getNodeByName dictionarySelection.Text
		
		if nodeExists != undefined then
		(
			local material = nodeExists.material
			
			case (classOf material) of
			(
				StandardMaterial: result = findTextureInStandardMaterial subMaterial texture
				Rage_Shader: result = findTextureInRageShader material texture
				Multimaterial:
				(
					for i = 1 to material.MaterialList.count while result == "unknown" do
					(
						local subMaterial = material.materialList[i]
						
						case (classOf subMaterial) of
						(
							Rage_Shader:result = findTextureInRageShader subMaterial texture
							StandardMaterial:result = findTextureInStandardMaterial subMaterial texture
						)
					)
				)
			)
		)
		result
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn returnTextureType =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Attemps to return the texture type of the "file" variable based the postfix or
			if no standard postfix is found, on what map slot it is assigned to by executing the
			"findTextureInMaterial()" struct function. Returns "unknown" if the texture is not found
			or the map slot name if it is found.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn returnTextureType =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn returnTextureType file =
	(
		local result = "Unknown"
		local filename = getFilenameFile file
		local postFix = subString filename (filename.count - 2) filename.count
		
		case postFix of
		(
			default:
			(
				result = findTextureInMaterial file
			)
			"_DM": result = "Diffuse Texture"
			"_SM": result = "Specular Texture"
			"_NM": result = "Bump Texture"
			"_TM": result = "Alpha Texture"
		)
		result
	),

	--=-=-=-=-=-=-=-=-=-=-=-=-= fn texturesExist =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Checkes to see if the "textures" string variable exists. Returns true if found
			or false if not found.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn texturesExist =-=-=-=-=-=-=-=-=-=-=-=-=-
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
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchOnPropertiesListViewClick =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Exectues the "onPropertiesListViewClick()" struct function. This is called when the user
			selects an entry in the "propertiesListView" dotNet control.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchOnPropertiesListViewClick =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn dispatchOnPropertiesListViewClick s e =
	(
		init_RSLDN_PropDictionaryEditor.onPropertiesListViewClick s e
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn onPropertiesListViewClick =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Populates the "propertyItemListView" dotNet control based on the selection in the
			"propertiesListView" dotNet control.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn onPropertiesListViewClick =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn onPropertiesListViewClick s e =
	(
		propertyItemListView.Items.Clear()
		
		local property = s.SelectedItems.Item[0].Text
		local items = s.SelectedItems.Item[0].Tag.Value
		
		local listViewRange = #()
		local labelText = property
		
		if labelText[labelText.count] != "s" and items.count > 1 then labelText += "s"
		PropertyItemLabel.Text = labelText
		
		local height = items.count * 16 + 24
		if height == 0 then height = 24
		local columnWidth = 166
		
		for item in items do
		(
			local name = ""
			local value = ""
			local subValue = ""
			local colour = controlColour
			local index = undefined
			
			case property of
			(
				default:
				(
					value = item
					name = item
				)
				"Material":
				(
					value = (getMaterialByName item) 
					name = (classof value as string)
					
					local shaderName
					
					if name != "UndefinedClass" then
					(
						local shaderName = RstGetShaderName value
					)
					else
					(
						local shaderName = "Unknown"
					)
					
					if (classOf shaderName) == string then
					(
						subValue = shaderName
					)
					
					if (classof value) != Rage_Shader or (matchPattern shaderName pattern:"GTA_*") then
					(
						index = 0
						colour = errorColor
					)
				)
				"Textures":
				(
					value = item
					name = returnTextureType item
					
					subValue = filenameFromPath item
					local explicitPath = subStituteString item ".\\" "X:\\"
					
					if (getFiles explicitPath).count == 0 then
					(
						index = 0
						colour = errorColor
					)
					
					if (getTextExtent subValue).x > columnWidth then columnWidth == (getTextExtent subValue).x
				)
				"TXD":
				(
					value = item
					name = item
					if item == "CHANGEME" then
					(
						index = 0
						colour = errorColor
					)
				)
				"Collision":
				(
					value = getNodeByName item
					name = (classOf value as string)
					subValue = item
				)
				"Collision Type":
				(
					value = item
					name = ""
					subValue = item
					if item == "DEFAULT" then
					(
						index = 1
						colour = warningColour
					)
				)
				"Effects":
				(
					value = getNodeByName item
					name = item
				)
				"Lights":
				(
					value = getNodeByName item
					name = (classof value as string)
					subValue = item
				)
			)
			
			local listItem = dotNetObject "System.Windows.Forms.ListViewItem" name
			listItem.Tag = dotNetMXSValue value
			listItem.Font = FontMedium
			listItem.ToolTipText = "Select to display property items"
			listItem.BackColor = colour
			
			local subItem = listItem.SubItems.add subValue
			subItem.Font = FontStandard
			
			if index != undefined then listItem.ImageIndex = index
			
			append listViewRange listItem
		)
		
		propertyItemListView.columns.Item[1].width = columnWidth
		
		propertyTableLayout.RowStyles.Item[3].Height = height
		
		propertyItemListView.Items.AddRange listViewRange
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn populateAttributePanel =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			This is called when the user selects an entry in the "dictionaryTreeView" dotNet control. It populates the
			"Object Properties & States" tab panel.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn populateAttributePanel =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn populateAttributePanel panel structIndex nameIndex =
	(
		local count = masterStateArray.count
		local propertyCount = dictionary[structIndex].propertyArray[nameIndex].count
		
		panel.Controls.Clear()
		panel.SuspendLayout()
		
		propertyTableLayout = setupTableLayout 1 5 (dotNetClass "TableLayoutPanelCellBorderStyle").None
		propertyTableLayout.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		propertyTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		propertyTableLayout.AutoScroll = true
		propertyTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		propertyTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute (propertyCount * 18))
		propertyTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		propertyTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		
		local propertyImageList = createImageList imageArray point2:[16, 16] transparentColor:(color 197 197 197) 
		
		local selectedProperties = dictionary[structIndex].propertyArray[nameIndex]
		
		local propertyLabel = dotNetObject "Label"
		propertyLabel.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		propertyLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		propertyLabel.Font = FontLarge
		propertyLabel.Text = ("Properties: " + dictionarySelection.Text)
		propertyLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		propertyTableLayout.Controls.Add propertyLabel 0 0
		
		propertiesListView = dotNetObject "ListView"
		propertiesListView.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None --FixedSingle
		propertiesListView.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		propertiesListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None
		propertiesListView.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		propertiesListView.BackColor = controlColour
		propertiesListView.ShowItemToolTips = true
		
		propertiesListView.SmallImageList = propertyImageList
		
		propertiesListView.MultiSelect = false
		propertiesListView.view = (dotNetClass "System.Windows.Forms.View").Details
		propertiesListView.fullRowSelect = true
		
		propertiesListView.columns.add "Properties" 117
		propertiesListView.columns.add "Value" (propertiesTabPagePanel1.width - 117) --166
		
		dotnet.addEventHandler propertiesListView "Click" dispatchOnPropertiesListViewClick
		
		propertyTableLayout.Controls.Add propertiesListView 0 1
		
		PropertyItemLabel = dotNetObject "Label"
		PropertyItemLabel.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		PropertyItemLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		PropertyItemLabel.Font = FontLarge
		PropertyItemLabel.Text = "Property Items"
		PropertyItemLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		propertyTableLayout.Controls.Add PropertyItemLabel 0 2
		
		propertyItemListView = dotNetObject "ListView"
		propertyItemListView.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		propertyItemListView.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		propertyItemListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None
		propertyItemListView.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		propertyItemListView.BackColor = controlColour
		propertiesListView.ShowItemToolTips = true
		
		propertyItemListView.SmallImageList = propertyImageList
		
		propertyItemListView.MultiSelect = false
		propertyItemListView.view = (dotNetClass "System.Windows.Forms.View").Details
		propertyItemListView.fullRowSelect = true
		
		propertyItemListView.columns.add "Property" 117
		propertyItemListView.columns.add "Value" 166
		
		propertyTableLayout.Controls.Add propertyItemListView 0 3
		
		local listViewRange = #()
		local switch = false
		
		for i = 1 to propertyCount do
		(
			local filtered = filterString selectedProperties[i] "|"
			
			local name = substituteString filtered[1] "_" " "
			local value = substituteString filtered[2] "_" " "
			
			local tempSteam = selectedProperties[i] as stringStream
			
			skipToString tempSteam "#"
			
			seek tempSteam ((filePos tempSteam) - 1)
			
			local valueArray = execute (readline tempSteam)
			
-- 			if filtered[3] != undefined then
-- 			(
-- 				valueArray = execute filtered[3]
-- 			)
-- 			else
-- 			(
-- 				valueArray = #()
-- 			)
			
			local listItem = dotNetObject "System.Windows.Forms.ListViewItem" name
			listItem.Tag = dotNetMXSValue valueArray
			listItem.Font = FontMedium
			listItem.BackColor = controlColour
			listItem.ToolTipText = "Select to display property items"
			
			local subItem = listItem.SubItems.add value
			subItem.Font = FontStandard
			
			case name of
			(
-- 				default: print name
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
		
		propertiesListView.Items.AddRange listViewRange
		
		local stateTableLayout = setupTableLayout 2 (count + 1) (dotNetClass "TableLayoutPanelCellBorderStyle").None --Inset --Single
		stateTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		stateTableLayout.AutoScroll = true
		
		local label = dotNetObject "Label"
		label.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		label.Font = FontLarge
		label.Text = "States"
		label.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").TopLeft
		
		stateTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		stateTableLayout.Controls.Add label 0 0
		
		controlItemCount = for i = 1 to count collect i
		
		local totalHeight = 0
		
		for i = 1 to count do
		(
			local state = masterStateArray[i]
			local stateItemIndex = 0
			
			setting = dictionary[structIndex].attributeArray[nameIndex][i]
			stateItemIndex = (findItem state.Items setting) - 1
			
			if stateItemIndex < 1 then stateItemIndex = 0
			
			local height = (state.Items.count * 18)
			totalHeight += height
			
			local label = dotNetObject "Label"
			label.Height = height
			label.Text = state.Name
			label.Margin = dotNetObject "System.Windows.Forms.Padding" 0
			label.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").TopLeft
			label.Font = FontMedium
			
			local controlItem = dotNetObject state.Type
			controlItem.name = state.Name
			controlItem.Margin = dotNetObject "System.Windows.Forms.Padding" 0
			controlItem.BackColor = controlColour
			controlItem.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
			controlItem.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
			controlItem.CheckOnClick = true
			
			controlItem.Tag = dotNetMXSValue controlItemCount[i]
			
			controlItem.Items.AddRange state.Items
			controlItem.SelectedIndex = stateItemIndex
			controlItem.SetItemChecked stateItemIndex true
			
			dotnet.addEventHandler controlItem "SelectedIndexChanged" dispatchOnCheckedListBoxChanged
			
			stateTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute height)
			
			stateTableLayout.Controls.Add label 0 i
			stateTableLayout.Controls.Add controlItem 1 i
		)
		
		propertyTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute totalHeight)
		
		propertyTableLayout.Controls.Add stateTableLayout 0 4
		panel.Controls.Add propertyTableLayout
		
		stateTableLayout.ResumeLayout ()
		propertyTableLayout.ResumeLayout ()
		panel.ResumeLayout ()
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchChangeTXD =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Exectues the "changeTXD()" struct function. This is called when the user
			right clicks an entry in the "propertiesListView" dotNet control, highlights the
			"Change TDX To.." menu item and selects a TXD.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchChangeTXD =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn dispatchChangeTXD s e =
	(
		init_RSLDN_PropDictionaryEditor.changeTXD s e
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn changeTXD =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Changes the TXD property of the selected dictionary entry to the selected TXD
			from the "Change TDX To.." menu item.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn changeTXD =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn changeTXD s e =
	(
		local node = getNodeByName dictionarySelection.Text
		
		if node != undefined then
		(
			local index = getattrindex "Gta Object" "TXD"

			setattr node index s.Text
			
			local parent = dictionarySelection.Parent
			structIndex = returnStructArrayIndex parent.Tag.Value
			
			if structIndex != undefined then
			(
				nameIndex = findItem dictionary[structIndex].objectArray dictionarySelection.Text
				
				if nameIndex > 0 then
				(
					dictionary[structIndex].propertyArray[nameIndex] = dictionaryOps.getObjectProperties node
					
					populateAttributePanel propertiesTabPagePanel1 structIndex nameIndex
				)
				else
				(
					propertiesTabPagePanel1.Controls.Clear()
				)
			)
		)
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn populateSceneTreeView =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Populates the "sceneTreeView" dotNet control with valid prop objects in the scene.
			Object names not found in the "names" array variable are colour coded red. Object names
			which are found are colour coded green. This also sets up the "TXDArray" struct variable and
			TXD menu items found in the "dictionaryTreeView" dotNet control, right click menu.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn populateSceneTreeView =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn populateSceneTreeView tv names =
	(
		tv.nodes.Clear()
		
		local isValidPropFile = validPropFile ()
		local mapName = levelconfig.level
		
		if isValidPropFile and mapName != undefined then
		(
			local sceneRoot = tv.Nodes.add maxFileName
			sceneRoot.Name = dictionaryOps.convertPathToProject (maxFilePath + maxFileName)
			sceneRoot.tag = dotNetMXSValue "null"
			
			local sceneRootNodes = for object in objects where object.parent == undefined \
											and (matchPattern object.name pattern:"*_frag_") == false \
											and (matchPattern object.name pattern:"*_fragtemp_") == false \
											and (matchPattern object.name pattern:"*_L") == false collect object
			
			TXDArray = dictionaryOps.gatherTXDs sceneRootNodes
			dictionaryTVRClickChangeTXD.DropDownItems.Clear()
			
			local menuItemArray = #()
			
			for item in TXDArray do
			(
				local menuItem = dotNetObject "ToolStripMenuItem"
				menuItem.name = item as string
				menuItem.Text = item as string
				
				dotnet.addEventHandler menuItem "Click" dispatchChangeTXD
				
				append menuItemArray menuItem
			)
			
			dictionaryTVRClickChangeTXD.DropDownItems.AddRange menuItemArray
			
			for object in sceneRootNodes do
			(
				local newNode = sceneRoot.Nodes.add object.name --+ " - " + (getattrclass child))
				newNode.tag = dotNetMXSValue object
				
				local inDictionary = findItem names object.name
				if inDictionary != 0 then
				(
					newNode.forecolor = (DotNetClass "System.Drawing.Color").LimeGreen
					newNode.NodeFont = FontMedium
				)
				else
				(
					newNode.forecolor = (DotNetClass "System.Drawing.Color").Crimson
					newNode.NodeFont = FontMedium
				)
			)
		)
		tv.ExpandAll()	
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn changeStates =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Changes every item in the "attributeArray" property of every struct item found
			in the "dictionary" struct variable so that they match the states found in the "masterStateArray"
			struct variable. This is called by the "populateDictionaryTreeView()" struct function only if
			the states have changed since the last time the dictionary was loaded.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn changeStates =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn changeStates dictionary masterStateArray stv dtv instance =
	(
		messageBox "The state count have been changed. About to fix states..." title:"Warning..."
		
		for item in dictionary do
		(
			local tempArray = item.attributeArray
			
			item.attributeArray = #()
			
			for i = 1 to tempArray.count do
			(
				local newArray = #()
				
				for s = 1 to masterStateArray.count do
				(
					local itemExists = findItem masterStateArray[s].Items tempArray[i][s]
					
					if s <= tempArray[i].count and itemExists > 0 then
					(						
						append newArray tempArray[i][s]
					)
					else
					(
						append newArray masterStateArray[s].Items[1]
					)
				)
				append item.attributeArray newArray
			)
		)
		
		local saved = dictionaryOps.writeDCTfile dictionaryFile dictionary false
		if saved then
		(
			messageBox "\t\t\tStates updated, file saved\t\t\t" title:"Success..."
			masterStatesUpdated = false
		)
		
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn populateDictionaryTreeView =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Populates the "dictionaryTreeView" dotNet control with items from the "dictionary" struct variable
			which is setup in the function. If filters are on, entries are filtered using the "checkFilters()" struct function.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn populateDictionaryTreeView =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn populateDictionaryTreeView stv dtv instance =
	(
		local isValidPropFile = validPropFile ()
		local mapName = levelconfig.level
		masterStateArray = dictionaryOps.readMasterStateFile dictionaryOps.masterStateFile
		namesFromDictionary = #()
		
		if isValidPropFile and mapName != undefined then
		(
			local dictRoot = dtv.Nodes.add ("Dictionary for: " + mapName)
			dictRoot.tag = dotNetMXSValue "null"
			
-- 			print dictRoot.Text
-- 			print dictRoot.Name
-- 			print (dictRoot.ForeColor.ToArgb())
			
-- 			showProperties dictRoot
			
			dictionary = dictionaryOps.getLevelDictionary mapName
			
			if dictionary != undefined then
			(
				if justOpened then 
				(
					dictionaryOps.assignObjectProperties dictionary
					justOpened = false
				)
				
				dictionaryFile = (dictionaryOps.dictionaryPath + mapName + "\\" + (getFilenameFile maxFileName) + ".dct")
				
				local otherDictionaryFiles = getFiles (dictionaryOps.dictionaryPath + mapName + "\\*.dct")
				local index = findItem otherDictionaryFiles dictionaryFile
				
				if index != 0 then deleteItem otherDictionaryFiles index
				
				local otherDictionaries = #()
				for file in otherDictionaryFiles do otherDictionaries += (dictionaryOps.getLevelDictionary mapName file:file)
				
				isReadOnly = getFileAttribute dictionaryFile #readOnly
				
				if masterStateArray.count != dictionary[1].attributeArray[1].count or masterStatesUpdated == true then
				(
					if isReadOnly == false then
					(
						changeStates dictionary masterStateArray stv dtv instance
						
						dtv.nodes.Clear()
						populateDictionaryTreeView stv dtv instance 
					)
				)
				
-- 				print masterStateArray #noMap
				
				trueArray = returnTrueItems()
				
				for item in dictionary do
				(
					print item.maxFile
					local maxFileRoot = dictRoot.Nodes.add (filenameFromPath item.maxFile)
					maxFileRoot.Name = "null"
					maxFileRoot.tag = (dotNetMXSValue item.maxFile)
					
					for object in item.objectArray do
					(
						local okToAdd = true
						if enableFilters.Checked then okToAdd = checkFilters object
						
						if okToAdd then
						(
							local index = findItem item.objectArray object
							local state = item.attributeArray[index][1]
							
							local completion = findItem masterStateArray[1].Items state
							
							local objectRoot = dotNetObject "RGLExportHelpers.PropTaskTreeNode"
							objectRoot.Text = object
							objectRoot.Completion = completion
							objectRoot.tag = (dotNetMXSValue object)
							
							if (getNodeByName object) == undefined then
							(
								objectRoot.forecolor = (DotNetClass "System.Drawing.Color").Crimson
								objectRoot.NodeFont = FontMedium
							)
							else
							(
								objectRoot.forecolor = (DotNetClass "System.Drawing.Color").LimeGreen
								objectRoot.NodeFont = FontMedium
							)
							
							maxFileRoot.Nodes.add objectRoot
							
							append namesFromDictionary object
						)
					)
				)
				
				for item in otherDictionaries do
				(
					local maxFileRoot = dictRoot.Nodes.add (filenameFromPath item.maxFile)
					maxFileRoot.Name = "null"
					maxFileRoot.tag = (dotNetMXSValue item.maxFile)
					
					for object in item.objectArray do
					(
						local index = findItem item.objectArray object
						local state = item.attributeArray[index][1]
						
						local completion = findItem masterStateArray[1].Items state
						
						local objectRoot = dotNetObject "RGLExportHelpers.PropTaskTreeNode"
						objectRoot.Text = object
						objectRoot.Completion = completion
						objectRoot.tag = (dotNetMXSValue object)
						
						objectRoot.forecolor = (DotNetClass "System.Drawing.Color").Crimson
						objectRoot.NodeFont = FontMedium
						
						maxFileRoot.Nodes.add objectRoot
					)
				)
				
				if isReadOnly then
				(
					messageBox ("The dictionary \"" + mapName +"\\"+ (getFilenameFile maxFileName) + ".dct\" will be checked out on your computer!")					
					--print (dictionaryOps.p4workingPath+"Dictionaries\\"+mapName+"\\"+(getFilenameFile maxFileName)+".dct")
					--result = p4.edit(dictionaryOps.p4workingPath+"Dictionaries\\"+mapName+"\\"+(getFilenameFile maxFileName)+".dct")
					------------------------------------------
					-- Source Control
					------------------------------------------
					
					local p4 = RsPerforce()
					local depotFiles = #()
					p4.connect (project.art)	
					local fileList = (project.art+"\\localDB\\Dictionaries\\"+mapName+"\\"+(getFilenameFile maxFileName)+".dct")	
					depotFiles = p4.local2depot fileList
					p4.edit depotFiles
					p4.disconnect()	
					------------------------------------------
					-- Source Control
					------------------------------------------
					
					if result == 1 then (messagebox "Unable to check out file, please check out manually")
				)
				populateSceneTreeView stv namesFromDictionary
			)
			else
			(
				local createNew = queryBox "No dictionary found. Do you want to create a new dictionary?" title:"Warning..."
				
				if createNew then
				(
					dictionaryOps.createDictionary mapName masterStateArray
					dtv.nodes.Clear()
					populateDictionaryTreeView stv dtv instance 
				)
				
				populateSceneTreeView stv namesFromDictionary
				
				------------------------------------------
				-- Source Control
				------------------------------------------
				-- Add the new created dictioanry to perforce
					
					local p4 = RsPerforce()
					local depotFiles = #()
					p4.connect (project.art)	
					local fileList = (project.art+"\\localDB\\Dictionaries\\"+mapName+"\\"+(getFilenameFile maxFileName)+".dct")	
					depotFiles = p4.local2depot fileList
					p4.add depotFiles
					p4.disconnect()					
				------------------------------------------
				-- Source Control
				------------------------------------------
				messagebox ("Added Dictionary "+(getFilenameFile maxFileName)+".dct to your default Changelist in perforce")
				
				
			)
			
		)
		else
		(
			messageBox "This is not a valid prop file, it is not in a props directory" title:"Error..."
		)
		dtv.ExpandAll()	
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchOnTreeViewClicked =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Executes the "onTreeViewClicked()" struct function. This is called when the user selects an entry
			from either the "dictionaryTreeView" dotNet control or the "sceneTreeView" dotNet control.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchOnTreeViewClicked =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn dispatchOnTreeViewClicked s e =
	(
		init_RSLDN_PropDictionaryEditor.onTreeViewClicked s e
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn onTreeViewClicked =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Displays the object properties and thumbnail for the selected entry as well as
			selecting and zooming in on the object if it exists in the scene.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn onTreeViewClicked =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn onTreeViewClicked s e =
	(
		objectFound = undefined
		
		local hitNode = s.getNodeAt (dotNetObject "System.Drawing.Point" e.x e.y)
		if hitNode != undefined then
		(
			s.SelectedNode = hitNode
			dictionarySelection = hitNode
			
			if hitNode.LastNode == undefined and hitNode.parent != undefined then
			(
				local parent = hitNode.Parent
				local index = hitNode.Index + 1
				
				local imageClass = dotNetClass "System.Drawing.Image"
				local image = getFiles (thumbnailPath + levelconfig.level + "\\" + hitNode.Text + ".bmp")
				local temp
				
				if image.count == 0 then
				(
					temp = imageClass.FromFile (thumbnailPath + "MissingDefult.bmp")
				)
				else
				(
					temp = imageClass.FromFile image[1]
				)
				
				image = dotNetObject "System.Drawing.Bitmap" temp
				thumbNailView.Image = image
				
				temp.Dispose()
				temp = undefined
				
				case s.name of
				(
					"Dictionary":
					(
						traverseTreeViewNodes hitNode.Text sceneTreeView.Nodes.Item[0].Nodes
						
						structIndex = returnStructArrayIndex parent.Tag.Value
						
						if objectFound != undefined then
						(
							objectFound.tag.value.isHidden = false
							select objectFound.tag.value
							max zoomext sel
							
							sceneTreeView.SelectedNode = objectFound
						)
						dictionarySelection = hitNode
					)
					"Scene":
					(
						hitNode.tag.value.isHidden = false
						select hitNode.tag.value
						max zoomext sel
						
						traverseTreeViewNodes hitNode.Text dictionaryTreeView.Nodes.Item[0].Nodes
						
						structIndex = returnStructArrayIndex parent.Name
						
						if objectFound != undefined then
						(
							dictionaryTreeView.SelectedNode = objectFound
							dictionarySelection = objectFound
						)
						sceneSelection = hitNode
					)
				)
				
				if structIndex != undefined then
				(
					nameIndex = findItem dictionary[structIndex].objectArray hitNode.Text
					
					if nameIndex > 0 then
					(
						populateAttributePanel propertiesTabPagePanel1 structIndex nameIndex
					)
					else
					(
						propertiesTabPagePanel1.Controls.Clear()
					)
				)
			)
		)
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchOnRemoveClicked =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Executes the "onRemoveClicked()" struct function. This is called when the user presses the
			"removeFromDictionaryButton" dotNet control or the "dictionaryTreeView" dotNet control,
			right click menu, "remove" menu item.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchOnRemoveClicked =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn dispatchOnRemoveClicked s e=
	(
		init_RSLDN_PropDictionaryEditor.onRemoveClicked s e
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn onRemoveClicked =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Removes the currently selected item in the  "dictionaryTreeView" dotNet control from the
			"dictionary" struct array. It will not allow the user to remove every single entry.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn onRemoveClicked =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn onRemoveClicked s e =
	(
		if dictionarySelection != undefined and dictionarySelection.Parent != undefined then
		(
			local parent = dictionarySelection.Parent
			
			local dictionaryNodeCount = dictionaryTreeView.Nodes.Item[0].Nodes.Count
			local parentNodeCount = parent.Nodes.Count
			
			local maxFile = matchPattern dictionarySelection.Text pattern:"*.max"
			
			if dictionaryNodeCount > 1 or dictionaryNodeCount == 1 and parentNodeCount > 1 then
			(
				if not maxFile then
				(
					structIndex = returnStructArrayIndex parent.Tag.Value
					local index = findItem dictionary[structIndex].objectArray dictionarySelection.Tag.Value
					nameIndex = findItem namesFromDictionary dictionarySelection.Tag.Value
					
					if nameIndex != 0 then
					(
						deleteItem namesFromDictionary nameIndex
						
						deleteItem dictionary[structIndex].objectArray index
						deleteItem dictionary[structIndex].attributeArray index
						deleteItem dictionary[structIndex].propertyArray index
						
						if dictionary[structIndex].objectArray.count == 0 then
						(
							deleteItem dictionary structIndex
						)
						
						parent.Nodes.Remove dictionarySelection
						
						if parent.Nodes.Count == 0 then
						(
							dictionaryTreeView.Nodes.Item[0].Nodes.Remove parent
						)
						
						populateSceneTreeView sceneTreeView namesFromDictionary
						
						dictionaryChanged = true
					)
					dictionarySelection = dictionaryTreeView.SelectedNode
				)
				else
				(
					local okToRemove = queryBox "You are about to remove an entire maxfile from the dictionary. Are you sure you want to do this?" title:"Warning..."
					
					if okToRemove then
					(
						structIndex = returnStructArrayIndex dictionarySelection.Text
						
						for object in dictionary[structIndex].objectArray do
						(
							local nameIndex = findItem namesFromDictionary object
							deleteItem namesFromDictionary nameIndex
						)
						
						deleteItem dictionary structIndex
						parent.Nodes.Remove dictionarySelection
						
						populateSceneTreeView sceneTreeView namesFromDictionary
						
						dictionaryChanged = true
						
						dictionarySelection = dictionaryTreeView.SelectedNode
					)
				)
			)
			else
			(
				messageBox "You cannot delete all entries in the dictionary. If you want to re-create the dictionary,\ndelete the dictionary file and re-load the dictionary editor." title:"Error..."
			)
		)
	),
	
	fn dispatchOnRemoveAllClicked s e =
	(
		init_RSLDN_PropDictionaryEditor.removeAllClicked s e
	),
	
	fn removeAllClicked s e =
	(
		local dictionaryNodeCount = dictionaryTreeView.Nodes.Item[0].Nodes.Count
		local currentDictionary
		
		for i = 0 to dictionaryTreeView.Nodes.Item[0].Nodes.Count - 1 do 
		(
			local dictionaryNode = dictionaryTreeView.Nodes.Item[0].Nodes.Item[i]
			
			if dictionaryNode.text == maxFilename then
			(
				currentDictionary = dictionaryNode
			)
		)
		
		if currentDictionary != undefined then
		(
			local nodeArray = #()
			local structIndex = returnStructArrayIndex currentDictionary.Tag.Value
			
			for i = 0 to currentDictionary.nodes.count - 1 do 
			(
				local currentEntry = currentDictionary.nodes.Item[i]
				local propName = currentEntry.tag.value
				local object = getNodeByName propName extact:true
				
				if object == undefined then
				(
					local index = findItem dictionary[structIndex].objectArray propName
					local nameIndex = findItem namesFromDictionary propName
					
					if nameIndex != 0 then
					(
						deleteItem namesFromDictionary nameIndex
						
						deleteItem dictionary[structIndex].objectArray index
						deleteItem dictionary[structIndex].attributeArray index
						deleteItem dictionary[structIndex].propertyArray index
						
						append nodeArray currentDictionary.nodes.Item[i]
					)
				)
			)
			
			for i = nodeArray.count to 1 by -1 do 
			(
				currentDictionary.Nodes.Remove nodeArray[i]
			)
			
			if currentDictionary.Nodes.Count == 0 then
			(
				dictionaryTreeView.Nodes.Item[0].Nodes.Remove currentDictionary
			)
			
			if dictionary[structIndex].objectArray.count == 0 then
			(
				deleteItem dictionary structIndex
			)
			
			populateSceneTreeView sceneTreeView namesFromDictionary
			
			dictionaryChanged = true
		)
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchOnAddClicked =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Executes the "onAddClicked" struct function. This is called when the user presses the
			"addToDictionaryButton" dotNet control.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchOnAddClicked =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn dispatchOnAddClicked s e=
	(
		init_RSLDN_PropDictionaryEditor.onAddClicked s e
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn onAddClicked =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Adds the currently selected entry in the "sceneTreeView" dotNet control to the
			"dictionary" struct variable and updates the "dictinaryTreeView" dotNet control only if the
			entry does not already exist.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn onAddClicked =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn onAddClicked s e =
	(
		local isReadOnly = getFileAttribute dictionaryFile #readOnly
		
		dictionaryTreeView.SuspendLayout()
		
		if sceneSelection != undefined then
		(
			traverseTreeViewNodes sceneSelection.Parent.Text dictionaryTreeView.Nodes.Item[0].Nodes
			
			if objectFound != undefined then
			(
				structIndex = returnStructArrayIndex objectFound.Tag.Value
				
				local parent = objectFound
				
				objectFound = undefined
				
				traverseTreeViewNodes sceneSelection.Text dictionaryTreeView.Nodes.Item[0].Nodes
				
				if objectFound == undefined then
				(
					append dictionary[structIndex].objectArray sceneSelection.Text
					
					local attrArray = #(#(),#())
					
					for item in masterStateArray do
					(
						append attrArray[1] item.Name
						append attrArray[2] item.Items[1]
					)
					append dictionary[structIndex].attributeArray attrArray
					
					append dictionary[structIndex].propertyArray (dictionaryOps.getObjectProperties (getNodeByName sceneSelection.Text))
					
					append namesFromDictionary sceneSelection.Text
					
					local objectRoot = parent.Nodes.add sceneSelection.Text
					objectRoot.Tag = dotNetMXSValue sceneSelection.Text
					objectRoot.forecolor = (DotNetClass "System.Drawing.Color").LimeGreen
					objectRoot.NodeFont = FontMedium
					
					populateSceneTreeView sceneTreeView namesFromDictionary
					
					dictionaryChanged = true
				)
				else
				(
					local dictionaryFound = (getFilenamefile objectFound.parent.Text) + ".dct"
					messageBox ("\tProp is already in " + dictionaryFound + "\t") title:"Error..."
				)
			)
			else
			(
				local maxFileRoot = dictionaryTreeView.Nodes.Item[0].Nodes.add maxFileName
				maxFileRoot.Name = "null"
				maxFileRoot.tag = dotNetMXSValue (dictionaryOps.convertPathToProject (maxFilePath + maxFileName))
				
				traverseTreeViewNodes sceneSelection.Parent.Text dictionaryTreeView.Nodes.Item[0].Nodes
				
				local parent = objectFound
				
				local newStruct = RSLDN_maxFileAndObjects maxFile:(dictionaryOps.convertPathToProject (maxFilePath + maxFileName))
				newStruct.objectArray = #(sceneSelection.Text)
				
				local attrArray = #(#(),#())
				for item in masterStateArray[1] do
				(
					append attrArray[1] item.Name
					append attrArray[2] item.Items[1]
				)
				for item in masterStateArray[2] do
				(
					append attrArray[1] item.Name
					append attrArray[2] item.Items[1]
				)
				append newStruct.attributeArray attrArray
				
				append dictionary newStruct
				
				append namesFromDictionary sceneSelection.Text
				
				local objectRoot = parent.Nodes.add sceneSelection.Text
				objectRoot.Tag = dotNetMXSValue sceneSelection.Text
				objectRoot.forecolor = (DotNetClass "System.Drawing.Color").LimeGreen
				objectRoot.NodeFont = FontMedium
				
				populateSceneTreeView sceneTreeView namesFromDictionary
				
				dictionaryChanged = true
			)
			local index = sceneSelection.Index
			sceneSelection = sceneTreeView.Nodes.Item[0].Nodes.Item[index + 1]
			sceneTreeView.SelectedNode = sceneTreeView.Nodes.Item[0].Nodes.Item[index + 1]
		)
		dictionaryTreeView.ResumeLayout ()
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchOnFormClosing =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Executes the "onFormClosing" struct function. This is called when the user closes the
			prop dictionary editor.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchOnFormClosing =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn dispatchOnFormClosing s e=
	(
		init_RSLDN_PropDictionaryEditor.onFormClosing s e
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn onFormClosing =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Final sanity check before closing the editor if the dictionary has changed but has not been saved.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn onFormClosing =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn onFormClosing s e =
	(
		if dictionaryChanged then
		(
			local okToQuit = queryBox "The dictionary has been changed, are you sure you want to quit?" title:"Warning..."
			if not okToQuit then
			(
				e.Cancel = true
			)
		)
		if stateEditorForm != undefined then stateEditorForm.Close()
		if editFiltersForm != undefined then editFiltersForm.Close()
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchOnSaveClicked =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Executes the "onSaveClicked()" struct function. This is called when the user
			presses the "saveDictionaryButton" dotNet control.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchOnSaveClicked =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn dispatchOnSaveClicked s e =
	(
		init_RSLDN_PropDictionaryEditor.onSaveClicked s e
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn onSaveClicked =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Saves the dictionary.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn onSaveClicked =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn onSaveClicked s e =
	(
		if dictionaryFile != undefined then
		(
			local exists = (getFiles dictionaryFile).count
			if exists > 0 then
			(
				local saved = dictionaryOps.writeDCTfile dictionaryFile dictionary false
				if saved then
				(
					messageBox "\tFile saved\t" title:"Success..."
					dictionaryChanged = false
				)
			)
		)
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn disableControls =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Dissables all controls found in the "form" variable which must be a dotNet object
			capable of containing dotNet controls.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn disableControls =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn disableControls form =
	(
		for i = 0 to (form.Controls.Count - 1) do
		(
			form.Controls.Item[i].Enabled = false
		)
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn enableControls =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Enables all controls found in the "form" variable which must be a dotNet object
			capable of containing dotNet controls.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn enableControls =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn enableControls form =
	(
		for i = 0 to (form.Controls.Count - 1) do
		(
			form.Controls.Item[i].Enabled = true
		)
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchStateEditorClosing =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Executes the "stateEditorClosing()" struct function. This is called when the user closes
			the "stateEditorForm" dotNet control.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchStateEditorClosing =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn dispatchStateEditorClosing s e =
	(
		init_RSLDN_PropDictionaryEditor.stateEditorClosing s e
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn stateEditorClosing =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Final sanity check before closing the "stateEditorForm" dotNet control if the
			states have been changed but the masterState file has not been saved.
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn stateEditorClosing =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn stateEditorClosing s e =
	(
		if masterStatesChanged then
		(
			local okToQuit = queryBox "The States have been changed, are you sure you want to quit?" title:"Warning..."
			if not okToQuit then
			(
				e.Cancel = true
			)
			else
			(
				stateEditorForm = undefined
				enableControls dictionaryForm
				
				dictionaryTreeView.Nodes.Clear()
				propertiesTabPagePanel1.Controls.Clear()
				
				populateDictionaryTreeView sceneTreeView dictionaryTreeView init_RSLDN_PropDictionaryEditor
			)
		)
		else
		(
			stateEditorForm = undefined
			enableControls dictionaryForm
			
			populateDictionaryTreeView sceneTreeView dictionaryTreeView init_RSLDN_PropDictionaryEditor
		)
	),
	
	fn initListView lv layoutDefinition = -- initialises the dotNet list view and sets up the layout based on the items in the layoutDefinition array
	(
		lv.view = (dotNetClass "System.Windows.Forms.View").Details
		lv.fullRowSelect = true
		lv.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		
		for definition in layoutDefinition do
		(
			lv.columns.add definition ((GetTextExtent definition).x + 16)
		)
	),
	
	fn populateListView lv = -- populates the dotNet list view using itmes from the surfaceTypes array
	(
		local listViewRange = #()
		for state in masterStateArray do
		(
			local listItem = dotNetObject "System.Windows.Forms.ListViewItem" state.Name
			local subItem = listItem.SubItems.add state.Type
			
			local itemString = (state.Items as string)
			itemString = subString itemString 3 itemString.count
			itemString = subString itemString 1 (itemString.count - 1)
			
			subItem = listItem.SubItems.add itemString
			
			append listViewRange listItem
		)
		lv.Items.AddRange listViewRange
		lv.AutoResizeColumns (dotNetClass "System.Windows.Forms.ColumnHeaderAutoResizeStyle").HeaderSize
	),
	
	fn dispatchOnRemoveControlClick s e =
	(
		init_RSLDN_PropDictionaryEditor.onRemoveControlClick s e
	),
	
	fn onRemoveControlClick s e =
	(
		if stateListView.SelectedIndices.Count > 0 then
		(
			local index = stateListView.SelectedIndices.Item[0]
			local selectedItem = stateListView.Items.Item[index]
			
			stateListView.Items.Remove selectedItem
			
			deleteItem masterStateArray (index + 1)
			
			masterStatesChanged = true
		)
	),
	
	fn dispatchOnAddControlClick s e =
	(
		init_RSLDN_PropDictionaryEditor.onAddControlClick s e
	),
	
	fn dispatchControlFormClosing s e =
	(
		init_RSLDN_PropDictionaryEditor.controlFormClosing s e
	),
	
	fn controlFormClosing s e =
	(
		enableControls stateEditorForm
		stateListView.Clear()
		initListView stateListView layoutDefinition
		populateListView stateListView
	),
	
	fn dispatchOnControlFormCancelClick s e =
	(
		init_RSLDN_PropDictionaryEditor.onControlFormCancelClick s e
	),
	
	fn onControlFormCancelClick s e =
	(
		masterStatesChanged = false
		controlForm.Close()
	),
	
	fn dispatchOnControlFormOkClick s e =
	(
		init_RSLDN_PropDictionaryEditor.onControlFormOkClick s e
	),
	
	fn onControlFormOkClick s e =
	(
		local newState = stateControl Name:controlFormNameTextBox.Text Type:"CheckedListBox"
		
		local ItemString = controlFormStatesTextBox.Text as stringStream
		
		while not (eof ItemString) do
		(
			local line = (readLine ItemString)
			if line != "" then
			(
				append newState.Items line
			)
		)
		
		if editControl then
		(
			local index = stateListView.SelectedIndices.Item[0]
			
			masterStateArray[index + 1] = newState
		)
		else
		(
			append masterStateArray newState
		)
		masterStatesChanged = true
		controlForm.Close()
	),
	
	fn addControlForm =
	(
		disableControls stateEditorForm
		
		controlForm = dotNetObject "MaxCustomControls.MaxForm"
		controlForm.Size = dotNetObject "System.Drawing.Size" 393 256
		controlForm.FormBorderStyle = formBorderStyle.SizableToolWindow
		controlForm.Name = "addControl"
		controlForm.Text = ("Add State Control")
		controlForm.ShowInTaskbar = False
		
		dotnet.addEventHandler controlForm "FormClosing" dispatchControlFormClosing
		
		controlFormTableLayout = dotNetObject "TableLayoutPanel"
		controlFormTableLayout.ColumnCount = 1
		controlFormTableLayout.RowCount = 5
		controlFormTableLayout.Dock = dockStyle.Fill
		controlFormTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		controlFormTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		controlFormTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		controlFormTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Percent 75)
		controlFormTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 34)
		controlFormTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		
		controlFormNameLabel = dotNetObject "Label"
		controlFormNameLabel.Dock = dockStyle.Fill
		controlFormNameLabel.Text = "State Name"
		controlFormNameLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		controlFormNameLabel.Font = FontMedium
		
		controlFormNameTextBox = dotNetObject "TextBox"
		controlFormNameTextBox.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		
		controlFormStatesLabel = dotNetObject "Label"
		controlFormStatesLabel.Text = "States: Enter the strings in the collection (one per line)"
		controlFormStatesLabel.Dock = dockStyle.Fill
		controlFormStatesLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		controlFormStatesLabel.Font = FontMedium
		
		controlFormStatesTextBox = dotNetObject "TextBox"
		controlFormStatesTextBox.AcceptsReturn = true
		controlFormStatesTextBox.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		controlFormStatesTextBox.MultiLine = true
		
		controlFormTableLayoutInset = dotNetObject "TableLayoutPanel"
		controlFormTableLayoutInset.AutoSize = true
		controlFormTableLayoutInset.ColumnCount = 2
		controlFormTableLayoutInset.RowCount = 1
		controlFormTableLayoutInset.Dock = dockStyle.Fill
		controlFormTableLayoutInset.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		controlFormTableLayoutInset.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		controlFormTableLayoutInset.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		
		controlFormCancelButton = dotNetObject "Button"
		controlFormCancelButton.Font = FontMedium
		controlFormCancelButton.Text = "Cancel"
		controlFormCancelButton.BackColor = (DotNetClass "System.Drawing.Color").IndianRed	
		controlFormCancelButton.Dock = dockStyle.fill
		
		dotnet.addEventHandler controlFormCancelButton "Click" dispatchOnControlFormCancelClick
		
		controlFormOkButton = dotNetObject "Button"
		controlFormOkButton.Font = FontMedium
		controlFormOkButton.Text = "Ok"
		controlFormOkButton.BackColor = (DotNetClass "System.Drawing.Color").DarkSeaGreen	
		controlFormOkButton.Dock = dockStyle.fill
		
		dotnet.addEventHandler controlFormOkButton "Click" dispatchOnControlFormOkClick
		
		controlFormTableLayoutInset.Controls.Add controlFormCancelButton 0 0
		controlFormTableLayoutInset.Controls.Add controlFormOkButton 1 0 
		
		controlFormTableLayout.Controls.Add controlFormNameLabel 0 0
		controlFormTableLayout.Controls.Add controlFormNameTextBox 0 1
		controlFormTableLayout.Controls.Add controlFormStatesLabel 0 2
		controlFormTableLayout.Controls.Add controlFormStatesTextBox 0 3
		controlFormTableLayout.Controls.Add controlFormTableLayoutInset 0 4
		
		controlForm.Controls.Add controlFormTableLayout
		
		controlForm.ShowModeless()
		controlForm
	),
	
	fn dispatchOnEditControlClick s e =
	(
		init_RSLDN_PropDictionaryEditor.onEditControlClick s e
	),
	
	fn onEditControlClick s e =
	(
		if stateListView.SelectedIndices.Count > 0 then
		(
			editControl = true
			local index = stateListView.SelectedIndices.Item[0]
			local selectedItem = stateListView.Items.Item[index]
			
			local filtered = filterString (substituteString selectedItem.SubItems.Item[2].Text ", " "") "\""
			
			addControlForm()
			controlFormNameTextBox.Text = selectedItem.SubItems.Item[0].Text
			controlFormStatesTextBox.Lines = filtered
		)		
	),
	
	fn onAddControlClick s e =
	(
		editControl = false
		addControlForm()
	),
	
	fn dispatchsaveMasterStatesFileClick s e =
	(
		init_RSLDN_PropDictionaryEditor.SaveMasterStatesFileClick s e
	),
	
	fn SaveMasterStatesFileClick s e =
	(
		local saved = dictionaryOps.writeMasterStateFile masterStateArray dictionaryOps.masterStateFile
		if saved then
		(
			messageBox "\tMaster States file saved\t" title:"Success..."
			masterStatesChanged = false
			masterStatesUpdated = true
		)
	),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchCreateStateEditorForm =-=-=-=-=-=-=-=-=-=-=-=-=--
	/*
		Description:
			Executes the "createStateEditorForm()" 
	*/
	--=-=-=-=-=-=-=-=-=-=-=-=-= fn dispatchCreateStateEditorForm =-=-=-=-=-=-=-=-=-=-=-=-=-
	fn dispatchCreateStateEditorForm s e =
	(
		init_RSLDN_PropDictionaryEditor.createStateEditorForm ()
	),
		
	fn createStateEditorForm =
	(
		local isReadOnly  = getFileAttribute dictionaryOps.masterStateFile #readOnly
		
		if not isReadOnly then
		(
			disableControls dictionaryForm
			
			stateEditorForm = dotNetObject "MaxCustomControls.MaxForm"
			stateEditorForm.Size = dotNetObject "System.Drawing.Size" 390 270
			stateEditorForm.FormBorderStyle = formBorderStyle.SizableToolWindow
			stateEditorForm.Name = "state"
			stateEditorForm.Text = ("State Editor")
			stateEditorForm.ShowInTaskbar = False
			
			dotnet.addEventHandler stateEditorForm "FormClosing" dispatchStateEditorClosing
			
			stateEditorTableLayout = dotNetObject "TableLayoutPanel"
			stateEditorTableLayout.ColumnCount = 1
			stateEditorTableLayout.RowCount = 4
			stateEditorTableLayout.Dock = dockStyle.Fill
			stateEditorTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Percent 75)
			stateEditorTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 34)
			stateEditorTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 28)
			stateEditorTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 28)
			stateEditorTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
			
			stateListView = dotNetObject "ListView"
			stateListView.Dock = dockStyle.Fill
			stateListView.MultiSelect = false
			
			initListView stateListView layoutDefinition 
			populateListView stateListView
			
			addControlButton = dotNetObject "Button"
			addControlButton.Font = FontMedium
			addControlButton.Text = "Add State Control"
			addControlButton.BackColor = (DotNetClass "System.Drawing.Color").DarkSeaGreen	
			addControlButton.Dock = dockStyle.fill
			
			dotnet.addEventHandler addControlButton "Click" dispatchOnAddControlClick
			
			removeControlButton = dotNetObject "Button"
			removeControlButton.Font = FontMedium
			removeControlButton.Text = "Remove State Control"
			removeControlButton.BackColor = (DotNetClass "System.Drawing.Color").IndianRed	
			removeControlButton.Dock = dockStyle.fill
			
			dotnet.addEventHandler removeControlButton "Click" dispatchOnRemoveControlClick
			
			stateEditorTableLayoutInset = dotNetObject "TableLayoutPanel"
			stateEditorTableLayoutInset.AutoSize = true
			stateEditorTableLayoutInset.ColumnCount = 2
			stateEditorTableLayoutInset.RowCount = 1
			stateEditorTableLayoutInset.Dock = dockStyle.Fill
			stateEditorTableLayoutInset.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
			stateEditorTableLayoutInset.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
			stateEditorTableLayoutInset.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
			
			stateEditorTableLayoutInset.Controls.Add addControlButton 1 0
			stateEditorTableLayoutInset.Controls.Add removeControlButton 0 0
			
			editControlButton = dotNetObject "Button"
			editControlButton.Font = FontMedium
			editControlButton.Text = "Edit State Control"
			editControlButton.Dock = dockStyle.fill
			
			dotnet.addEventHandler editControlButton "Click" dispatchOnEditControlClick
			
			saveMasterStatesFile = dotNetObject "Button"
			saveMasterStatesFile.Font = FontMedium
			saveMasterStatesFile.Text = "Save Master States file"
			saveMasterStatesFile.Dock = dockStyle.fill
			
			dotnet.addEventHandler saveMasterStatesFile "Click" dispatchsaveMasterStatesFileClick
			
			stateEditorTableLayout.Controls.Add stateListView 0 0
			stateEditorTableLayout.Controls.Add stateEditorTableLayoutInset 0 1
			stateEditorTableLayout.Controls.Add editControlButton 0 2
			stateEditorTableLayout.Controls.Add saveMasterStatesFile 0 3
			
			stateEditorForm.Controls.Add stateEditorTableLayout
			
			stateEditorForm.ShowModeless()
			stateEditorForm
		)
		else
		(
			
			messageBox "The master state file \"masterStates.sta\" is read only so now will be checked out! ." title:"Error..."
	
			--p4.edit(dictionaryOps.p4workingPath+"masterStates.sta")
			------------------------------------------
			-- Source Control
			------------------------------------------			
			local p4 = RsPerforce()
			local depotFiles = #()
			p4.connect (project.art)	
			local fileList = (dictionaryOps.p4workingPath+"masterStates.sta")
			depotFiles = p4.local2depot fileList
			p4.edit depotFiles
			p4.disconnect()	
			------------------------------------------
			-- Source Control
			------------------------------------------
		)
	),
	
	fn dispatchEnableFiltersPressed s e =
	(
		init_RSLDN_PropDictionaryEditor.enableFiltersPressed s e
	),
	
	fn enableFiltersPressed s e =
	(
		if s.Checked then
		(
			s.Checked = false
			s.Text = "Off"
			
			dictionaryTreeView.Nodes.Clear()
			populateDictionaryTreeView sceneTreeView dictionaryTreeView init_RSLDN_PropDictionaryEditor
		)
		else
		(
			s.Checked = true
			s.Text = "On"
			
			dictionaryTreeView.Nodes.Clear()
			populateDictionaryTreeView sceneTreeView dictionaryTreeView init_RSLDN_PropDictionaryEditor
		)
	),
	
	fn dispatchEditFiltersForm s e =
	(
		init_RSLDN_PropDictionaryEditor.createEditFiltersForm()
	),
	
	fn dispatchOnEditFiltersFormClosing s e =
	(
		init_RSLDN_PropDictionaryEditor.OnEditFiltersFormClosing s e
	),
	
	fn OnEditFiltersFormClosing s e =
	(
		
	),
	
	fn setFilters controlArray =
	(
		for control in controlArray do
		(
			local nameIndex = findItem filterArray[1] control.name
			
			for i = 0 to (control.Items.Count - 1) do
			(
				local item = control.Items.Item[i]
				itemIndex = findItem filterArray[2][nameIndex][1] item
				if itemIndex != 0 then
				(
					filterArray[2][nameIndex][2][itemIndex] = control.GetItemChecked i
				)
			)
		)
	),
	
	fn dispatchEditFiltersAllNonePressed s e =
	(
		init_RSLDN_PropDictionaryEditor.editFiltersAllNonePressed s e
	),
	
	fn editFiltersAllNonePressed s e =
	(
		for control in filterControls do
		(
			for i = 0 to (control.Items.count - 1) do
			(
				control.SetItemChecked i (execute s.name)
			)
		)
	),
	
	fn dispatchEditFiltersInvertPressed s e =
	(
		init_RSLDN_PropDictionaryEditor.editFiltersInvertPressed()
	),
	
	fn editFiltersInvertPressed =
	(
		for control in filterControls do
		(
			for i = 0 to (control.Items.count - 1) do
			(
				local val = control.GetItemChecked i
				control.SetItemChecked i (not val)
			)
		)
	),
	
	fn dispatchEditFiltersUpdatePressed s e =
	(
		init_RSLDN_PropDictionaryEditor.editFiltersUpdatePressed()
	),
	
	fn editFiltersUpdatePressed =
	(
		setFilters filterControls
		
		if not enableFilters.Checked then
		(
			enableFilters.Checked = true
			enableFilters.Text = "On"
		)
		
		dictionaryTreeView.Nodes.Clear()
		
		populateDictionaryTreeView sceneTreeView dictionaryTreeView init_RSLDN_PropDictionaryEditor
	),
	
	fn dispatchControlItemPressed s e =
	(
		init_RSLDN_PropDictionaryEditor.controlItemPressed s e
	),
	
	fn controlItemPressed s e =
	(
		
	),
	
	fn createEditFiltersForm =
	(
-- 		disableControls dictionaryForm
		
		editFiltersForm = dotNetObject "MaxCustomControls.MaxForm"
		
		editFiltersForm.Size = dotNetObject "System.Drawing.Size" 128 256
		editFiltersForm.FormBorderStyle = formBorderStyle.FixedToolWindow
		editFiltersForm.Name = "editFilters"
		editFiltersForm.Text = ("Filters")
		editFiltersForm.ShowInTaskbar = False
		
		dotnet.addEventHandler editFiltersForm "FormClosing" dispatchOnEditFiltersFormClosing
		
		local labels = filterArray[1]
		local itemsAndSettings = filterArray[2]
		
		editFiltersMainTableLayout = dotNetObject "TableLayoutPanel"
		editFiltersMainTableLayout.ColumnCount = 1
		editFiltersMainTableLayout.RowCount = 3
		editFiltersMainTableLayout.Dock = dockStyle.Fill
		editFiltersMainTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		editFiltersMainTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		editFiltersMainTableLayout.BackColor = (DotNetClass "System.Drawing.SystemColors").InactiveBorder
		
		editFiltersFilterTableLayout = dotNetObject "TableLayoutPanel"
		editFiltersFilterTableLayout.ColumnCount = 2
		editFiltersFilterTableLayout.RowCount = labels.count
		editFiltersFilterTableLayout.Dock = dockStyle.Fill
		editFiltersFilterTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		editFiltersFilterTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		editFiltersFilterTableLayout.BackColor = (DotNetClass "System.Drawing.SystemColors").InactiveBorder
		editFiltersFilterTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 33.0)
		editFiltersFilterTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 66.0)
		
		local totalHeight = 0
		
		for i = 1 to labels.count do
		(
			local height = (itemsAndSettings[i][1].count * 15) + 4
			
			totalHeight += height
			
			local name = labels[i]
			local label = dotNetObject "Label"
			label.height = height
			label.Text = name
			label.Margin = dotNetObject "System.Windows.Forms.Padding" 0
			label.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").TopRight
			label.Font = FontMedium
			
			local controlItem = dotNetObject "CheckedListBox"
			controlItem.height = height
			controlItem.name = name
			controlItem.Margin = dotNetObject "System.Windows.Forms.Padding" 2
			controlItem.BackColor = (DotNetClass "System.Drawing.SystemColors").InactiveBorder
			controlItem.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
			controlItem.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
			controlItem.CheckOnClick = true
			
			controlItem.Tag = dotNetMXSValue itemsAndSettings[i]
			
			controlItem.Items.AddRange itemsAndSettings[i][1]
			
			dotnet.addEventHandler controlItem "Click" dispatchControlItemPressed
			
			for s = 0 to (controlItem.Items.count - 1) do
			(
				controlItem.SetItemChecked s (itemsAndSettings[i][2][s+1])
			)
			editFiltersFilterTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute height)
			
			editFiltersFilterTableLayout.Controls.Add label 0 (i - 1)
			editFiltersFilterTableLayout.Controls.Add controlItem 1 (i - 1)
			
			append filterControls controlItem
		)
		
		editFiltersMainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute totalHeight)
		editFiltersMainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		
		editFiltersButtonsTableLayout = dotNetObject "TableLayoutPanel"
		editFiltersButtonsTableLayout.ColumnCount = 3
		editFiltersButtonsTableLayout.RowCount = 2
		editFiltersButtonsTableLayout.Dock = dockStyle.Fill
		editFiltersButtonsTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		editFiltersButtonsTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		editFiltersButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		editFiltersButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		editFiltersButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		editFiltersButtonsTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		editFiltersButtonsTableLayout.BackColor = (DotNetClass "System.Drawing.SystemColors").InactiveBorder
		
		editFiltersAllButton = dotNetObject "Button"
		editFiltersAllButton.name = "true"
		editFiltersAllButton.Text = "All"
		editFiltersAllButton.Dock = dockStyle.fill
		editFiltersAllButton.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		
		dotnet.addEventHandler editFiltersAllButton "Click" dispatchEditFiltersAllNonePressed
		
		editFiltersNoneButton = dotNetObject "Button"
		editFiltersNoneButton.name = "false"
		editFiltersNoneButton.Text = "None"
		editFiltersNoneButton.Dock = dockStyle.fill
		editFiltersNoneButton.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		
		dotnet.addEventHandler editFiltersNoneButton "Click" dispatchEditFiltersAllNonePressed
		
		editFiltersInvertButton = dotNetObject "Button"
		editFiltersInvertButton.Text = "Invert"
		editFiltersInvertButton.Dock = dockStyle.fill
		editFiltersInvertButton.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		
		dotnet.addEventHandler editFiltersInvertButton "Click" dispatchEditFiltersInvertPressed
		
		editFiltersButtonsTableLayout.Controls.Add editFiltersAllButton 0 0
		editFiltersButtonsTableLayout.Controls.Add editFiltersNoneButton 1 0
		editFiltersButtonsTableLayout.Controls.Add editFiltersInvertButton 2 0
		
		editFiltersUpdateButton = dotNetObject "Button"
		editFiltersUpdateButton.Text = "Update"
		editFiltersUpdateButton.Dock = dockStyle.fill
		editFiltersUpdateButton.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		
		dotnet.addEventHandler editFiltersUpdateButton "Click" dispatchEditFiltersUpdatePressed
		
		editFiltersMainTableLayout.Controls.Add editFiltersFilterTableLayout 0 0
		editFiltersMainTableLayout.Controls.Add editFiltersButtonsTableLayout 0 1
		editFiltersMainTableLayout.Controls.Add editFiltersUpdateButton 0 2
		
		editFiltersForm.Size = dotNetObject "System.Drawing.Size" 256 (totalHeight + 72)
		
		editFiltersForm.Controls.Add editFiltersMainTableLayout
		editFiltersForm.ShowModeless()
	),
	
	fn dispatchDictionaryTVRClickOpening s e =
	(
		init_RSLDN_PropDictionaryEditor.dictionaryTVRClickOpening s e
	),
	
	fn dictionaryTVRClickOpening s e =
	(
		if (getNodeByName dictionarySelection.Text) == undefined then
		(
			dictionaryTVRClickChangeTXD.Enabled = false
			dictionaryTVRClickRemove.Enabled = false
		)
		else
		(
			dictionaryTVRClickChangeTXD.Enabled = true
			dictionaryTVRClickRemove.Enabled = true
		)
	),
	
	fn dispatchOnFormResize s e =
	(
		init_RSLDN_PropDictionaryEditor.onFormResize s e
	),
	
	fn onFormResize s e =
	(
		if propertiesListView != undefined then
		(
			propertiesListView.columns.Item[1].width = (propertiesTabPagePanel1.width - 117)
		)
		
		if propertyItemListView != undefined then
		(
			propertyItemListView.columns.Item[1].width = (propertiesTabPagePanel1.width - 117)
		)
	),
	
	fn createForm =
	(
		dictionaryForm = dotNetObject "MaxCustomControls.MaxForm"
		
		dictionaryForm.Size = dotNetObject "System.Drawing.Size" 620 1024
		dictionaryForm.FormBorderStyle = formBorderStyle.Sizable --SizableToolWindow --FixedToolWindow
		dictionaryForm.Name = "dictionary"
		dictionaryForm.Text = ("Prop Dictionary Editor")
		dictionaryForm.ShowInTaskbar = False
		dictionaryForm.BackColor = (DotNetClass "System.Drawing.Color").Crimson
		
		dotnet.addEventHandler dictionaryForm "FormClosing" dispatchOnFormClosing
		dotnet.addEventHandler dictionaryForm "Resize" dispatchOnFormResize
		
		editStateItems = dotNetObject "ToolStripMenuItem"
		editStateItems.name = "Edit States"
		editStateItems.Text = "Edit State Controls"
		
		dotnet.addEventHandler editStateItems "Click" dispatchCreateStateEditorForm
		
		enableFilters = dotNetObject "ToolStripMenuItem"
		enableFilters.name = "enableFilters"
		enableFilters.Text = "Off"
		
		dotnet.addEventHandler enableFilters "Click" dispatchEnableFiltersPressed
		
		editFilters = dotNetObject "ToolStripMenuItem"
		editFilters.name = "Edit Filters"
		editFilters.Text = "Edit Filters"
		
		dotnet.addEventHandler editFilters "Click" dispatchEditFiltersForm
		
		stateMenu = dotNetObject "ToolStripMenuItem"
		stateMenu.DropDownItems.AddRange #(editStateItems)
		stateMenu.name = "State"
		stateMenu.Text = "States"
		
		filterMenu = dotNetObject "ToolStripMenuItem"
		filterMenu.DropDownItems.AddRange #(enableFilters,editFilters)
		filterMenu.name = "Filter"
		filterMenu.Text = "Filters"
		
		menuStrip = dotNetObject "MenuStrip"
		menuStrip.Items.AddRange #(stateMenu, filterMenu)
		
		mainTableLayout = dotNetObject "TableLayoutPanel"
		mainTableLayout.ColumnCount = 1
		mainTableLayout.RowCount = 3
		mainTableLayout.Dock = dockStyle.Fill
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Percent 75)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 77)
		mainTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		mainTableLayout.BackColor = controlColour --(DotNetClass "System.Drawing.SystemColors").InactiveBorder
		
		mainTableLayout.Controls.Add menuStrip 0 0
		
		mainSplitContainer = dotNetObject "SplitContainer"
		mainSplitContainer.Dock = dockStyle.Fill
		mainSplitContainer.BorderStyle = (DotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		mainSplitContainer.Orientation = (DotNetClass "System.Windows.Forms.Orientation").Vertical --Horizontal
		mainSplitContainer.BackColor = controlColour
		mainSplitContainer.SplitterWidth = 4
		mainSplitContainer.SplitterDistance = 74
		
		thumbNailView = dotNetObject "PictureBox"
		thumbNailView.SizeMode = (dotNetClass "System.Windows.Forms.PictureBoxSizeMode").StretchImage
		thumbNailView.Dock = dockStyle.Fill
		thumbNailView.BorderStyle = (DotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		
		dictionaryTVRClickSeparator1 = dotNetObject "ToolStripSeparator"
		
		dictionaryTVRClickChangeTXD = dotNetObject "ToolStripMenuItem"
		dictionaryTVRClickChangeTXD.name = "dictionaryTVRClickMove"
		dictionaryTVRClickChangeTXD.Text = "Change TXD To..."
		
		dictionaryTVRClickRemove = dotNetObject "ToolStripMenuItem"
		dictionaryTVRClickRemove.name = "dictionaryTVRClickMove"
		dictionaryTVRClickRemove.Text = "Remove"
		
		dotnet.addEventHandler dictionaryTVRClickRemove "Click" dispatchOnRemoveClicked
		
		dictionaryTVRClick = dotNetObject "ContextMenuStrip"
		dictionaryTVRClick.Name = "dictionaryTreeViewRightClick"
		dictionaryTVRClick.Items.AddRange #(dictionaryTVRClickRemove, dictionaryTVRClickSeparator1, dictionaryTVRClickChangeTXD)
		
		dotnet.addEventHandler dictionaryTVRClick "Opening" dispatchDictionaryTVRClickOpening
		
		dictionaryTreeView = dotNetObject "RGLExportHelpers.TaskTreeView"
		dictionaryTreeView.name = "Dictionary"
		dictionaryTreeView.TaskRectWidth = 85
		dictionaryTreeView.indent = 16
		dictionaryTreeView.Dock = (DotNetClass "System.Windows.Forms.DockStyle").Fill
		dictionaryTreeView.BackColor = (DotNetClass "System.Drawing.SystemColors").InactiveBorder
		dictionaryTreeView.lineColor = (DotNetClass "System.Drawing.Color").Firebrick
		dictionaryTreeView.Sorted = true
		dictionaryTreeView.FullRowSelect = true
		dictionaryTreeView.HideSelection = false
		dictionaryTreeView.ContextMenuStrip = dictionaryTVRClick
		
		dictionaryTreeView.TaskGroupBorderColor = (dotNetClass"System.Drawing.SystemColors").ControlDarkDark
		dictionaryTreeView.JobFillIncompleteColor = (dotNetClass"System.Drawing.SystemColors").ControlDarkDark
		dictionaryTreeView.TaskGroupFillColor = (DotNetClass "System.Drawing.Color").Lime--YellowGreen
		dictionaryTreeView.JobFillCompleteColor = (DotNetClass "System.Drawing.Color").LimeGreen
		
		dotnet.addEventHandler dictionaryTreeView "Click" dispatchOnTreeViewClicked
		
		sceneTreeView = dotNetObject "TreeView"
		sceneTreeView.name = "Scene"
		sceneTreeView.indent = 16
		sceneTreeView.Dock = (DotNetClass "System.Windows.Forms.DockStyle").Fill
		sceneTreeView.BackColor = (DotNetClass "System.Drawing.SystemColors").InactiveBorder
		sceneTreeView.lineColor = (DotNetClass "System.Drawing.Color").Firebrick
		sceneTreeView.Sorted = true
		sceneTreeView.FullRowSelect = true
		sceneTreeView.HideSelection = false
		
		dotnet.addEventHandler sceneTreeView "Click" dispatchOnTreeViewClicked
		
		propertiesTabPageTableLayout = dotNetObject "TableLayoutPanel"
		propertiesTabPageTableLayout.ColumnCount = 1
		propertiesTabPageTableLayout.RowCount = 2
		propertiesTabPageTableLayout.Dock = dockStyle.Fill
		propertiesTabPageTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		propertiesTabPageTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Percent 77)
		propertiesTabPageTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Percent 23)
		
		propertiesTabPagePanel1 = dotNetObject "Panel"
		propertiesTabPagePanel1.AutoScroll = true
		propertiesTabPagePanel1.Dock = dockStyle.Fill
		propertiesTabPagePanel1.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		propertiesTabPagePanel1.BackColor = controlColour
		
		propertiesTabPagePanel2 = dotNetObject "Panel"
		propertiesTabPagePanel2.AutoScroll = true
		propertiesTabPagePanel2.Dock = dockStyle.Fill
		propertiesTabPagePanel2.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		propertiesTabPagePanel2.BackColor = controlColour
		propertiesTabPagePanel2.Controls.Add thumbNailView
		
		propertiesTabPageTableLayout.Controls.Add propertiesTabPagePanel1 0 0
		propertiesTabPageTableLayout.Controls.Add propertiesTabPagePanel2 0 1
		
		propertiesTabPage = dotNetObject "TabPage"
		propertiesTabPage.Name = "propertiesTab"
		propertiesTabPage.Text = "Properties & States"
		propertiesTabPage.BackColor = controlColour
		propertiesTabPage.Controls.Add propertiesTabPageTableLayout
		
		sceneTreeViewTabPage = dotNetObject "TabPage"
		sceneTreeViewTabPage.Name = "sceneTab"
		sceneTreeViewTabPage.Text = "Scene Tree-view"
		sceneTreeViewTabPage.BackColor = controlColour
		sceneTreeViewTabPage.Controls.Add sceneTreeView
		
		mainTabControl = dotNetObject "TabControl"
		mainTabControl.Dock = (DotNetClass "System.Windows.Forms.DockStyle").Fill
		mainTabControl.BackColor = controlColour
		mainTabControl.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		
		mainTabControl.Controls.Add propertiesTabPage
		mainTabControl.Controls.Add sceneTreeViewTabPage
		
		centerTableLayout = dotNetObject "TableLayoutPanel"
		centerTableLayout.ColumnCount = 1
		centerTableLayout.RowCount = 2
		centerTableLayout.Dock = dockStyle.Fill
		centerTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 2
		centerTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		centerTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 48)
		centerTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		
		centerTableLayoutInset = dotNetObject "TableLayoutPanel"
		centerTableLayoutInset.AutoSize = true
		centerTableLayoutInset.ColumnCount = 2
		centerTableLayoutInset.RowCount = 2
		centerTableLayoutInset.Dock = dockStyle.Fill
		centerTableLayoutInset.Margin = dotNetObject "System.Windows.Forms.Padding" 2
		centerTableLayoutInset.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		centerTableLayoutInset.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		centerTableLayoutInset.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		centerTableLayoutInset.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		centerTableLayoutInset.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		centerTableLayoutInset.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		
		removeFromDictionaryButton = dotNetObject "Button"
		removeFromDictionaryButton.Text = "Remove From Dictionary"
		removeFromDictionaryButton.BackColor = (DotNetClass "System.Drawing.Color").IndianRed	
		removeFromDictionaryButton.Dock = dockStyle.fill
		removeFromDictionaryButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		
		dotnet.addEventHandler removeFromDictionaryButton "Click" dispatchOnRemoveClicked
		
		removeAllFromDictionaryButton = dotNetObject "Button"
		removeAllFromDictionaryButton.Text = "Remove Invalid From Dictionary"
		removeAllFromDictionaryButton.BackColor = (DotNetClass "System.Drawing.Color").IndianRed	
		removeAllFromDictionaryButton.Dock = dockStyle.fill
		removeAllFromDictionaryButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		
		dotnet.addEventHandler removeAllFromDictionaryButton "Click" dispatchOnRemoveAllClicked
		
		addToDictionaryButton = dotNetObject "Button"
		addToDictionaryButton.Text = "Add To Dictionary"
		addToDictionaryButton.BackColor = (DotNetClass "System.Drawing.Color").DarkSeaGreen	
		addToDictionaryButton.Dock = dockStyle.fill
		addToDictionaryButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		
		dotnet.addEventHandler addToDictionaryButton "Click" dispatchOnAddClicked
		
		addAllToDictionaryButton = dotNetObject "Button"
		addAllToDictionaryButton.Text = "Add All To Dictionary"
		addAllToDictionaryButton.BackColor = (DotNetClass "System.Drawing.Color").DarkSeaGreen	
		addAllToDictionaryButton.Dock = dockStyle.fill
		addAllToDictionaryButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		
-- 		dotnet.addEventHandler addAllToDictionaryButton "Click" dispatchOnAddAllClicked
		
		centerTableLayoutInset.Controls.Add removeFromDictionaryButton 0 0
		centerTableLayoutInset.Controls.Add addToDictionaryButton 1 0
		centerTableLayoutInset.Controls.Add removeAllFromDictionaryButton 0 1
		centerTableLayoutInset.Controls.Add addAllToDictionaryButton 1 1
		
		centerTableLayout.Controls.Add centerTableLayoutInset 0 0
		
		bottomTableLayout = dotNetObject "TableLayoutPanel"
		bottomTableLayout.ColumnCount = 1
		bottomTableLayout.RowCount = 1
		bottomTableLayout.Dock = dockStyle.Fill
		bottomTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		bottomTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		
		saveDictionaryButton = dotNetObject "Button"
		saveDictionaryButton.Text = "Save Dictionary"
		saveDictionaryButton.Dock = dockStyle.Top
		saveDictionaryButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		saveDictionaryButton.BackColor = (DotNetClass "System.Drawing.SystemColors").InactiveBorder
		
		dotnet.addEventHandler saveDictionaryButton "Click" dispatchOnSaveClicked
		
		bottomTableLayout.Controls.Add saveDictionaryButton 0 0
		
		centerTableLayout.Controls.Add bottomTableLayout 0 1
		
		mainSplitContainer.Panel1.Controls.Add dictionaryTreeView
		mainSplitContainer.Panel2.Controls.Add mainTabControl
		
		mainTableLayout.Controls.Add mainSplitContainer 0 1
		mainTableLayout.Controls.Add centerTableLayout 0 2
		
		dictionaryForm.Controls.Add mainTableLayout
		
		populateDictionaryTreeView sceneTreeView dictionaryTreeView init_RSLDN_PropDictionaryEditor
		
		dictionaryForm.ShowModeless()
		dictionaryForm
	)
)

init_RSLDN_PropDictionaryEditor = RSLDN_PropDictionaryEditor ()

if init_PropDictionaryEditor_Form != undefined then
(
	init_PropDictionaryEditor_Form.Close()
)

clearListener()

init_PropDictionaryEditor_Form = init_RSLDN_PropDictionaryEditor.createForm ()
