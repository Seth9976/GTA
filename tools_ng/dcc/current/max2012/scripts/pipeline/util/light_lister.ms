--Light Lister 1.4
--Andy Davis ©2010 Rockstar London
--Tool provides information about lights in the scene and allows attributes to be edited
------------------------------------------------------------------------------------------------------------------------------------------
--REVISIONS
------------------------------------------------------------------------------------------------------------------------------------------
--1.1: basic functionality for displaying lights
--1.2: implementation of XtraTreeList for a faster control
--1.3: addition of the attribute editor so that a user can choose the listed attributes
--1.4: added a column to show the light type, changed the ui colour, changed the way the popup menus work by adding right click menus, ported the load/save code to the RsSettings system (Dave.Evans@RostarNorth.com)

filein "rockstar/export/settings.ms"
filein "pipeline/util/lighteditor.ms"

global lightListerInstance
global currentLightListAttributeIDs = #()		--has to be global because we assign the attributes from the ini file using execute hence the studid name
	
struct LightListerStruct
(
	------------------------------------------------------------------------------------------------------------------------------------------
	--VARIABLES & PRESETS
	------------------------------------------------------------------------------------------------------------------------------------------
	--preset definitions
	CBS_None = (dotNetClass "System.Windows.Forms.TableLayoutPanelCellBorderStyle").None,
	DS_Fill = (dotNetClass "System.Windows.Forms.DockStyle").Fill,
	FBS_FixedToolWindow = (dotNetClass "System.Windows.Forms.FormBorderStyle").FixedToolWindow,
	Font_Calibri = dotNetObject "System.Drawing.Font" "Calibri" 8,
	FS_Flat = (dotNetClass "System.Windows.Forms.FlatStyle").Flat,
	SP_Manual =  (dotNetClass "System.Windows.Forms.FormStartPosition").Manual,
	TA_Center =  (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter,
	TA_Left =  (dotNetClass "System.Drawing.ContentAlignment").MiddleLeft,
	XTL_Checkbox = dotnetobject "DevExpress.XtraEditors.Repository.RepositoryItemCheckEdit",
	XTL_Num = dotnetobject "DevExpress.XtraEditors.Repository.RepositoryItemSpinEdit",
	XTL_Textbox = dotnetobject "DevExpress.XtraEditors.Repository.RepositoryItemTextEdit",
	
	rsTheSettingGroup = "light_lister",
	rsTheActiveListVaraible = "checkActiveLights",
	rsTheAttributesListVariable = "activeAttributeArray",
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--colours
	RGB_OffWhite = (dotNetClass "System.Drawing.Color").fromARGB 241 241 241,
	RGB_BackroundGrey = (dotNetClass "System.Drawing.Color").fromARGB 64 64 64,
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--attribute variables	
	attrList,	--array to store all the current attribute names
	allAttrs,	--array to store all light attributes
	
	-- DHM 18/5/2010
	-- Ensure the default attribute list only contains attributes that are in the framework attributes file.
	defaultAttrIDs = #(
		( GetAttrIndex "Gta LightPhoto" "Day" ),
		( GetAttrIndex "Gta LightPhoto" "Night" ),
		( GetAttrIndex "Gta LightPhoto" "Cast Static Object Shadow" ),
		( GetAttrIndex "Gta LightPhoto" "Cast Dynamic Object Shadow" ),
		( GetAttrIndex "Gta LightPhoto" "Light Fade Distance" ),
		( GetAttrIndex "Gta LightPhoto" "Volume Fade Distance" )
		-- DHM 18/5/2010
		-- Removed the following because they are not in the framework attributes file.
		--( GetAttrIndex "Gta Light" "Ambient Light" ), -- attribute added by MP3
		--( GetAttrIndex "Gta Light" "Soft Light" ), -- attribute added by MP3
		--( GetAttrIndex "Gta Light" "Blinding Light" ), -- attribute added by MP3
	),
	-- List of properties to display, these are RageLight properties
	properties = #(
		#("Intensity", "lightIntensity", "float"),
		#("Hotspot", "lightHotspot", "float"),
		#("Exp.Falloff", "lightExpFalloff", "float"),
		#("Falloff", "lightFalloff", "float"),
		#("Colour (Red)", "lightColour.r", "float"),
		#("Colour (Green)", "lightColour.g", "float"),
		#("Colour (Blue)", "lightColour.b", "float")
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------	
	--UI variables/preset	
	lightListerForm,
	lightListerTable,
	buttonRowHeight = 34,
	formHeight = 400, --initial value: changed when the XtraTreeList is updated
	rowHeight = 19,
	treeListBorderHeight = 29,
	borderHeight = 28,
	buttonWidth = 58,
	treeListPanel,
	attrColumnWidth = 100,
	nameColumnWidth = 100,
	typeColumnWidth = 100,
	propertyColumnWidth = 80,
	borderSides = 20,
	formWidth = 640, --init value only
	showActiveLightsOnly = false,	--default value only
	showSelectedLightsOnly = false,
	infoPanel,
	checkbox1,	--show active lights only checkbox
	checkbox2,	-- show selected lights only checkbox
	nodeList,		--stores array of all the nodes in the XtraTreeList
	activeColumn,
	lightList,		--array to store all the scene lights currently in the list
	valueField,
	stringField,
	cancelButton,
	applyButton,
	selectedLights,
	attrEditorForm,
	attrEditorList,
	dataType,
	setNumberValueForm,
	setNumberValueTable,
	setStringValueForm,
	setStringValueTable,
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--LIST FUNCTIONS
	------------------------------------------------------------------------------------------------------------------------------------------
	
	fn GetSelectedLights lightList =
	(
		newLightList = #()
		for this in lights do
		(
			for selected in selection do
			(
				if this == selected then
				(
					append newLightList this
				)
			)
		)
		newLightList
	),

	fn UpdateSelectedLights =
	(
		if nodeList != undefined then (
			selectedLights = for this in nodeList where (this.Selected == true) and (IsValidNode this.Tag.Value == true) collect this.Tag.Value
		)
	),
	
	fn CheckLightsSelected =
	(
		if lightlist.Count > 0 Then
		(
			true
		)
		else
		(
			false
		)
	),
	
	fn DecimalToFloat control =
	(
		local dValue = getProperty control #value asDotNetObject:true
		local fValue = (dotNetClass "System.Decimal").ToSingle dValue
	),

	fn IsPropertyColumn colID = 
	(
		if (colid <= (properties.Count + 1)) then (
			return true
		)

		return false
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--LOAD/SAVE FUNCTIONS AND HANDLERS
	------------------------------------------------------------------------------------------------------------------------------------------
	
	fn SaveSettingsToConfigFile =
	(
		RsSettingWrite rsTheSettingGroup rsTheActiveListVaraible lightListerInstance.checkbox1.checked
		RsSettingWrite rsTheSettingGroup rsTheAttributesListVariable (currentLightListAttributeIDs as array)
	),
	
	fn DispatchSaveIniFile s e =
	(
		lightListerInstance.SaveIniFile s e
	),
	
	fn SaveIniFile s e =
	(
		SaveSettingsToConfigFile()
	),	
	
	fn LoadSettingsFromConfigFile =
	(
		
		numAttr = GetNumAttr "Gta LightPhoto"
		allAttrs = #()
		for i = 1 to numAttr do
		(
			append allAttrs (GetAttrName "Gta LightPhoto" i)
		)
		
		attributeString = RsSettingRead rsTheSettingGroup rsTheAttributesListVariable (defaultAttrIDs as string)
		execute ("currentLightListAttributeIDs = " + attributeString)
		
		print ("Current attribute IDs = " + currentLightListAttributeIDs as string)
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--UPDATE TABLE
	------------------------------------------------------------------------------------------------------------------------------------------
	
	fn UpdateTable =
	(
		if selectedLights != undefined then
		(
			UpdateSelectedLights()
		)
		if (showActiveLightsOnly == true) then
		(
			lightList = for this in lights where (this.parent != undefined) collect this
		)
		else --showActiveLightsOnly == false
		(
			lightList = lights
		)
		if (showSelectedLightsOnly == true) then
		(
			if (showActiveLightsOnly == true) then
			(
				lightList = GetSelectedLights lightList
			)
			else
			(
				lightList = GetSelectedLights lights
			)
		)
		if (lightList.Count > 0) then
		(
			activeLights = for this in lights where (this.parent !=undefined) collect this
			infoPanel.Text = "Scene contains " + lights.Count as string + " lights, "
			infoPanel.Text += activeLights.Count as string + " of which are active, "
			selectedLights = GetSelectedLights lights
			infoPanel.Text += selectedLights.Count as string + " selected"
			nodeList = #()	--clear node array for updated nodes
			treeListPanel.ClearNodes()	--clear the nodes from the tree list, should they exist

			treeListPanel.BeginUnboundLoad()
			for this in lightList do
			(
				local nodeAttrValues = #(classof this as string, this.name)

				-- iterate properties and set the values
				for i = 1 to properties.Count do (
					if classof this == RageLight then (
						command = "$" + this.name + "." + properties[i][2]
						propertyValue = execute command
						append nodeAttrValues propertyValue
					)
					else (
						append nodeAttrValues "n/a"
					)
				)

				--[RG] Check that the light we are about to operate on is a 'Gta LightPhoto' otherwise
				--under certain conditions we get an exception.
 				if( GetAttrClass this == "Gta LightPhoto" ) then
 				(
					for thisAttr in attrList do
					(
						local attrIndex = ( GetAttrIndex "Gta LightPhoto" thisAttr )
						
						if ( undefined == attrIndex ) then
							append nodeAttrValues "AttrIndex Undefined"
						else
							append nodeAttrValues (getattr this attrIndex)
					)
				)
				
				newNode = treeListPanel.AppendNode nodeAttrValues -1 -- value of -1 puts newNode at the root
				newNode.Tag = dotNetMXSValue this	-- need to tag the new node with the max light
				append nodeList newNode
			)
			treeListPanel.EndUnboundLoad()
		)
		else
		(
			if (showActiveLightsOnly == false and showSelectedLightsOnly == false) then
			(
				infoPanel.Text = "scene contains no lights"
			)
			else
			(
				if (lights.Count > 0) then 
				(
					infoPanel.Text = "scene contains no active lights"
					
					if( showSelectedLightsOnly == true ) then
					(
						infoPanel.Text = "scene contains no selected lights"
					)
				)
				else
				(
					infoPanel.Text = "scene contains no lights"
				)
			)
		)
		
		--select current nodes in the list
		if (selectedLights != undefined) do
		(
			for thisLight in selectedLights do
			(
				for thisNode in nodeList do
				(
					if (thisNode.Tag.Value == thisLight) then
					(
						thisNode.Selected = true
					)
				)
			)
		)
		
		--resize form
		formWidth = nameColumnWidth + typeColumnWidth + borderSides + (attrColumnWidth * currentLightListAttributeIDs.count) + (propertyColumnWidth * properties.Count)
		formHeight = borderHeight + buttonRowHeight + treeListBorderHeight + (rowHeight * lightList.Count)
		lightListerForm.Size = dotNetObject "System.Drawing.Size" formWidth formHeight
		infoPanel.Width = lightListerForm.Width - checkbox1.Width - (buttonWidth * 3) - 45
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--SETUP TREELIST FUNCTION
	------------------------------------------------------------------------------------------------------------------------------------------
	
	fn SetupTreeList =
	(
		--setup attribute list
		attrList = #()
		for id in currentLightListAttributeIDs do
		(
			if ( undefined == id ) then
			(
				append attrList "ID Undefined"
			
			)
			else
			(
				append attrList allAttrs[id]
			)
		)

		currentLightListAttributeIDs = makeUniqueArray currentLightListAttributeIDs

		treeListPanel.Columns.Clear()
		treeListPanel.BeginUpdate()
		
		--manually set up first column for light names
		treeListPanel.Columns.Add()
		treeListPanel.Columns.Item[0].Caption = "Light Type"
		treeListPanel.Columns.Item[0].VisibleIndex = 0
		treeListPanel.Columns.Item[0].Width = typeColumnWidth
		treeListPanel.columns.item[0].Sortorder = (dotNetClass "SortOrder").ascending
		treeListPanel.columns.item[0].OptionsColumn.AllowEdit = false
		treeListPanel.columns.item[0].OptionsColumn.AllowSize = false
		treeListPanel.columns.item[0].OptionsColumn.AllowMove = false
		
		--manually set up second column for light type
 		treeListPanel.Columns.Add()
 		treeListPanel.Columns.Item[1].Caption = "Light Name"
 		treeListPanel.Columns.Item[1].VisibleIndex = 1
 		treeListPanel.Columns.Item[1].Width = nameColumnWidth
 		treeListPanel.columns.item[1].Sortorder = (dotNetClass "SortOrder").ascending
 		treeListPanel.columns.item[1].OptionsColumn.AllowEdit = false
 		treeListPanel.columns.item[1].OptionsColumn.AllowSize = false
 		treeListPanel.columns.item[1].OptionsColumn.AllowMove = false

		for i = 1 to properties.Count do (
		
		 	treeListPanel.Columns.Add()
			treeListPanel.Columns.Item[i + 1].Caption = properties[i][1]
			treeListPanel.Columns.Item[i + 1].VisibleIndex = i + 1
			treeListPanel.Columns.Item[i + 1].Width = propertyColumnWidth
			treeListPanel.columns.item[i + 1].OptionsColumn.AllowSize = false
			treeListPanel.columns.item[i + 1].OptionsColumn.AllowMove = false

			case (properties[i][3]) of
				(
					--"bool":	treeListPanel.Columns.Item[i + offset].ColumnEdit = XTL_Checkbox
					"float":
					(
						treeListPanel.Columns.Item[i + 1].ColumnEdit = XTL_Num
						treeListPanel.Columns.Item[i + 1].ColumnEdit.IsFloatValue = true
						treeListPanel.Columns.Item[i + 1].ColumnEdit.MinValue = -1
						treeListPanel.Columns.Item[i + 1].ColumnEdit.MaxValue = 9999
					)
				)
		)

		offset = 1 + properties.Count

		--run through the attribute list setting up the appropriate type of control
		for i = 1 to attrList.Count do
		(
			treeListPanel.Columns.Add()
			if (attrList[i] != undefined) then
			(
				treeListPanel.Columns.Item[i + offset].Caption = attrList[i]
			)
			else
			(
				treeListPanel.Columns.Item[i + offset].Caption = "Undefined"
			)
			treeListPanel.Columns.Item[i + offset].VisibleIndex = i + offset
			treeListPanel.Columns.Item[i + offset].Width = attrColumnWidth
			treeListPanel.Columns.Item[i + offset].OptionsColumn.AllowSort = false
			treeListPanel.columns.item[i + offset].OptionsColumn.AllowSize = false
			treeListPanel.columns.item[i + offset].OptionsColumn.AllowMove = false
			
			--need to find out what kind of data the current attribute is
			if ( undefined == currentLightListAttributeIDs[i] ) then
			(
				treeListPanel.Columns.Item[i + offset].ColumnEdit = XTL_Textbox
			)
			else
			(
				dataType = GetAttrType "Gta LightPhoto" currentLightListAttributeIDs[i]
				case (dataType) of
				(
					"bool":	treeListPanel.Columns.Item[i + offset].ColumnEdit = XTL_Checkbox
					"float":
					(
						treeListPanel.Columns.Item[i + offset].ColumnEdit = XTL_Num
						treeListPanel.Columns.Item[i + offset].ColumnEdit.IsFloatValue = true
						treeListPanel.Columns.Item[i + offset].ColumnEdit.MinValue = -1
						treeListPanel.Columns.Item[i + offset].ColumnEdit.MaxValue = 9999
					)
					"int":
					(
						treeListPanel.Columns.Item[i + offset].ColumnEdit = XTL_Num
						treeListPanel.Columns.Item[i + offset].ColumnEdit.IsFloatValue = false
						treeListPanel.Columns.Item[i + offset].ColumnEdit.MinValue = -1
						treeListPanel.Columns.Item[i + offset].ColumnEdit.MaxValue = 9999
					)
					"string":
					(
						treeListPanel.Columns.Item[i + offset].ColumnEdit = XTL_Textbox
					)
				)
			)
		)		
		treeListPanel.EndUpdate()
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--EVENT HANDLERS
	------------------------------------------------------------------------------------------------------------------------------------------
	
	fn DispatchRefresh s e =
	(
		lightListerInstance.Refresh s e
	),
	
	fn Refresh s e =
	(
		if lightList.count > 0 do
		(
			UpdateSelectedLights()
			lightListerInstance.UpdateTable()
		)
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------
	
	fn DispatchToggleActiveLights s e =
	(
		lightListerInstance.ToggleActiveLights s e
	),
	
	fn ToggleActiveLights s e =
	(
		showActiveLightsOnly = checkbox1.Checked
		lightListerInstance.UpdateTable()
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------
	
	fn DispatchToggleSelectedLights s e =
	(
		lightListerInstance.ToggleSelectedLights s e
	),
	
	fn ToggleSelectedLights s e =
	(
		showSelectedLightsOnly = checkbox2.Checked
		lightListerInstance.UpdateTable()
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------

	fn DispatchClosePopup s e =
	(
		lightListerInstance.ClosePopup s e
	),
	
	fn ClosePopup s e =
	(
		if s.Parent != undefined Then
  		(
 			s.Parent.Parent.Close()
  		)
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--EDIT SINGLE ATTRIBUTE
	------------------------------------------------------------------------------------------------------------------------------------------	
	
	fn DispatchEditLightAttr s e =
	(
		lightListerInstance.EditLightAttr s e
	),
	
	fn EditLightAttr s e =
	(
		objectToEdit = e.Node.Tag.Value															--scene light
		colID = e.Column.AbsoluteIndex																--column

		if ( IsPropertyColumn( colID ) ) then
		(
			if classof objectToEdit == RageLight then (
				command = "$" + objectToEdit.name + "." + properties[colID-1][2] + "=" + (e.Value as string)
				execute command
			)
		)
		else
		(
			attrName = attrList[colID - (1 + properties.Count)]																--attribute being edited
			if (IsValidNode objectToEdit) then 															--if object exists
			(
				className = GetAttrClass objectToEdit
				attributeIndex = (getAttrIndex className attrName)

				dataType = GetAttrType className attributeIndex									--data type of the attribute
				
				if (dataType == "float") then newValue = DecimalToFloat e					--float values have to be cast
				else newValue = e.Value			
				
				--other data types are ok
				setattr objectToEdit attributeIndex newValue
				
				--Parameter Change Events only occur when the user has directly changed a value,
				--not when it is triggered through a MaxScript.  
				--Notify directly the Light Editor system, that this attribute has been changed.
				if ( lightEditorInstance.isConnected == true) then
				(
					lightEditorInstance.WriteAttribute attrName newValue
				)
			)
			else -- refresh table
			(
				UpdateTable()
			)
		)
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--SELECT LIGHT
	------------------------------------------------------------------------------------------------------------------------------------------	
	
	fn DispatchSelectLight s e =
	(
		lightListerInstance.SelectLight s e
	),
	
	fn SelectLight s e =
	(
		if lightList.Count > 0 do
		(
			for this in nodeList do
			(
				if (this.Selected == true) then
				(
					if isProperty this.Tag.Value #name then
					(
						select this.Tag.Value
						infoPanel.Text = (this.Tag.Value.Name as string + " selected")
					)
					else
					(
						infoPanel.Text = ("Scene object seems to have been deleted")
						if lightList.count > 0 do
						(
							UpdateSelectedLights()
							lightListerInstance.UpdateTable()
						)
					)
				)
			)
		)
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--HELP WIKI
	------------------------------------------------------------------------------------------------------------------------------------------	
	
	fn DispatchHelpWiki s e =
	(
		lightListerInstance.HelpWiki s e
	),
	
	fn HelpWiki s e =
	(
		shellLaunch "https://mp.rockstargames.com/index.php/Light_Lister" ""
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--ATTRIBUTE EDITOR
	------------------------------------------------------------------------------------------------------------------------------------------	
	
	fn DispatchShowAttrEditor s e =
	(
		lightListerInstance.ShowAttrEditor s e
	),
	
	fn ShowAttrEditor s e =
	(
		attrEditorList.Items.Clear()
		for this in allAttrs do
		(
			attrEditorList.Items.Add this
		)
		for this in currentLightListAttributeIDs do
		(
			attrEditorList.SetItemChecked (this - 1) true
		)

 		mouseScreenPosition = mouse.screenpos
		attrEditorForm.Location = dotNetObject "System.Drawing.Point" mouseScreenPosition.x 32

		attrEditorForm.ShowModal()
	),
	
	fn DispatchRebuildAttrList s e =
	(
		lightListerInstance.RebuildAttrList s e
	),
	
	fn RebuildAttrList s e =
	(
		checkedAttrs = attrEditorList.CheckedIndices
		currentLightListAttributeIDs = #()
		for i = 0 to (checkedAttrs.Count - 1) do
		(
			append currentLightListAttributeIDs (checkedAttrs.Item[i] + 1)
		)
		
		SetupTreeList()
		UpdateTable()
	),
	
	fn DispatchResetAttributes s e =
	(
		lightListerInstance.ResetAttributes s e
	),
	
	fn ResetAttributes s e =
	(
		for i = 0 to (attrEditorList.Items.Count - 1) do
		(
			attrEditorList.SetItemChecked i false
		)
		currentLightListAttributeIDs = defaultAttrIDs
		for this in currentLightListAttributeIDs do
		(
			attrEditorList.SetItemChecked (this - 1) true
		)
	),
	
	fn DispatchApplyAttributes s e =
	(
		lightListerInstance.RebuildAttrList s e
		lightListerInstance.CloseAttrEditor s e
	),
	
	fn DispatchCloseAttrEditor s e = 
	(
		lightListerInstance.CloseAttrEditor s e
	),
	
	fn CloseAttrEditor s e =
	(
		s.Parent.Parent.close()
	),	
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--SET COLUMN VALUES
	------------------------------------------------------------------------------------------------------------------------------------------	
	
	fn GetColumnIDFromX Xval =
	(
		local lastColumn = treeListPanel.Columns.Count - 1
		local columnID = 0
		local nextColumnDist = treeListPanel.Columns.Item[0].VisibleWidth
		while (Xval > nextColumnDist) do
		(
			if columnID == lastColumn then exit
			columnID += 1
			nextColumnDist += treeListPanel.Columns.Item[columnID].VisibleWidth
		)
		return columnID
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--SET BOOL COLUMN VALUES
	------------------------------------------------------------------------------------------------------------------------------------------	
	
	fn CheckAll s e = 
	(
		for this in lightListerInstance.lightList do
		(
			if (isValidNode this) then
			(
				if ( lightListerInstance.IsPropertyColumn( lightListerInstance.activeColumn ) ) then (
				)
				else (
					setattr this (getattrindex "Gta LightPhoto" lightListerInstance.attrList[lightListerInstance.activeColumn - (1 + lightListerInstance.Properties.count)]) true
				)
			)
		)
		lightListerInstance.UpdateTable()
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------		
	
	fn UnCheckAll s e = 
	(
		for this in lightListerInstance.lightList do
		(
			if (isValidNode this) then
			(
				if ( lightListerInstance.IsPropertyColumn( lightListerInstance.activeColumn ) ) then (
				)
				else (
					setattr this (getattrindex "Gta LightPhoto" lightListerInstance.attrList[lightListerInstance.activeColumn - (1 + lightListerInstance.Properties.count)]) false
				)
			)
		)
		lightListerInstance.UpdateTable()
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------		
	
	fn CheckSelected s e =
	(
		if lightListerInstance.lightList.Count > 0 Then
		(
			lightListerInstance.UpdateSelectedLights()
			for this in lightListerInstance.selectedLights do
			(
				if (isValidNode this) then
				(
					if ( lightListerInstance.IsPropertyColumn( lightListerInstance.activeColumn ) ) then (
					)
					else (
						setattr this (getattrindex "Gta LightPhoto" lightListerInstance.attrList[lightListerInstance.activeColumn - (1 + lightListerInstance.Properties.count)]) true
					)
				)
			)
			lightListerInstance.UpdateTable()
		)
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------		

	fn UnCheckSelected s e =
	(
		if lightListerInstance.lightList.Count > 0 Then
		(
			lightListerInstance.UpdateSelectedLights()
			for this in lightListerInstance.selectedLights do
			(
				if (isValidNode this) then
				(
					if ( lightListerInstance.IsPropertyColumn( lightListerInstance.activeColumn ) ) then (
					)
					else (
						setattr this (getattrindex "Gta LightPhoto" lightListerInstance.attrList[lightListerInstance.activeColumn - (1 + lightListerInstance.Properties.count)]) false
					)
				)
			)
			lightListerInstance.UpdateTable()
		)
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--SET ARBITRARY VALUE COLUMN VALUES
	------------------------------------------------------------------------------------------------------------------------------------------	
	
	fn DispatchApplyValue s e =
	(
		lightListerInstance.ApplyValue s e
	),
	
	fn ApplyValue s e =
	(
		case (dataType) of
		(
			"bool":		newValue = ::lightListerInstance.valueField.Checked
			"float":		newValue = ::lightListerInstance.DecimalToFloat ::lightListerInstance.valueField
			"int":			newValue = ::lightListerInstance.valueField.Value
			"string":		newValue = ::lightListerInstance.stringField.Text
		)

		infoPanel.Text = "Apply value of " + newValue as string + " to " + treeListPanel.Columns.Item[activeColumn].Caption
		for this in lightListerInstance.lightList do
		(
			if (isValidNode this) then
			(
				if ( IsPropertyColumn( lightListerInstance.activeColumn ) ) then (
					command = "$" + this.name + "." + properties[lightListerInstance.activeColumn - 1][2] + "=" + (newValue as string)
					execute command
				)
				else (
					setattr this (getattrindex "Gta LightPhoto" lightListerInstance.attrList[lightListerInstance.activeColumn - (properties.Count + 1)]) newValue
				)
			)
		)
		lightListerInstance.UpdateTable()
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------	
	
	fn DispatchApplyToSelectedValue s e =
	(
		lightListerInstance.ApplyToSelectedValue s e
	),
	
	fn ApplyToSelectedValue s e =
	(
		case (dataType) of
		(
			"bool":		newValue = ::lightListerInstance.valueField.Checked
			"float":		newValue = ::lightListerInstance.DecimalToFloat ::lightListerInstance.valueField
			"int":			newValue = ::lightListerInstance.valueField.Value
			"string":		newValue = ::lightListerInstance.stringField.Text
		)
		infoPanel.Text = "Apply value of " + newValue as string + " to " + treeListPanel.Columns.Item[activeColumn].Caption
		UpdateSelectedLights()
		for this in selectedLights do
		(
			if (isValidNode this) then
			(
				if ( IsPropertyColumn( lightListerInstance.activeColumn ) ) then (
					command = "$" + this.name + "." + properties[lightListerInstance.activeColumn - 1][2] + "=" + (newValue as string)
					execute command
				)
				else (
					setattr this (getattrindex "Gta LightPhoto" attrList[activeColumn - (properties.Count + 1)]) newValue
				)
			)
		)
		lightListerInstance.UpdateTable()
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------	

	fn SetAllNumbers e =
	(
		if ::lightListerInstance.setNumberValueForm != undefined do
		(
				::lightListerInstance.setNumberValueForm.close()
		)
		if ::lightListerInstance.setStringValueForm != undefined do
		(
				::lightListerInstance.setStringValueForm.close()
		)
		::lightListerInstance.CreateSetNumberValueAllPopup()

 		columnName = ::lightListerInstance.treeListPanel.Columns.Item[::lightListerInstance.activeColumn].Caption
  		::lightListerInstance.setNumberValueForm.Text = "Set " + columnName

		if ( ::lightListerInstance.IsPropertyColumn( ::lightListerInstance.activeColumn ) ) then (
			command = "$" + ::lightListerInstance.lightList[1].name + "." + ::lightListerInstance.properties[::lightListerInstance.activeColumn - 1][2]
			propertyValue = execute command
			::lightListerInstance.valueField.Value = propertyValue
		)	
		else (
  			::lightListerInstance.valueField.Value = getattr ::lightListerInstance.lightList[1] (getattrindex "Gta LightPhoto" ::lightListerInstance.attrList[::lightListerInstance.activeColumn - (::lightListerInstance.properties.Count + 1)])
		)
 	
  		-- Set location to mouse position
 		mouseScreenPosition = mouse.screenpos
  		::lightListerInstance.setNumberValueForm.Location = dotNetObject "System.Drawing.Point" mouseScreenPosition.x mouseScreenPosition.y

		::lightListerInstance.setNumberValueForm.ShowModeless()
	),
	
	fn SetSelectedNumbers e =
	(
		if ::lightListerInstance.setNumberValueForm != undefined do
		(
				::lightListerInstance.setNumberValueForm.close()
		)
		if ::lightListerInstance.setStringValueForm != undefined do
		(
				::lightListerInstance.setStringValueForm.close()
		)
		::lightListerInstance.CreateSetNumberValueSelectedPopup()
		
 		columnName = ::lightListerInstance.treeListPanel.Columns.Item[::lightListerInstance.activeColumn].Caption
  		::lightListerInstance.setNumberValueForm.Text = "Set " + columnName
		
		if ( ::lightListerInstance.IsPropertyColumn( ::lightListerInstance.activeColumn ) ) then (
			command = "propertyValue = $" + ::lightListerInstance.lightList[1].name + "." + ::lightListerInstance.properties[::lightListerInstance.activeColumn - 1][2]
			propertyValue = execute command
			::lightListerInstance.valueField.Value = propertyValue
		)
		else (
			print ::lightListerInstance.attrList[::lightListerInstance.activeColumn - (::lightListerInstance.properties.Count + 1)]
			::lightListerInstance.valueField.Value = getattr ::lightListerInstance.lightList[1] (getattrindex "Gta LightPhoto" ::lightListerInstance.attrList[::lightListerInstance.activeColumn - (::lightListerInstance.properties.Count + 1)])
		)
  		
  		-- Set location to mouse position
 		mouseScreenPosition = mouse.screenpos
  		::lightListerInstance.setNumberValueForm.Location = dotNetObject "System.Drawing.Point" mouseScreenPosition.x mouseScreenPosition.y

		::lightListerInstance.setNumberValueForm.ShowModeless()		
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------	
	
	fn SetAllStrings e =
	(
		if ::lightListerInstance.setStringValueForm != undefined do
		(
				::lightListerInstance.setStringValueForm.close()
		)
		if ::lightListerInstance.setNumberValueForm != undefined do
		(
				::lightListerInstance.setNumberValueForm.close()
		)
		::lightListerInstance.CreateSetStringValueAllPopup()
		
 		columnName = ::lightListerInstance.treeListPanel.Columns.Item[::lightListerInstance.activeColumn].Caption
  		::lightListerInstance.setStringValueForm.Text = "Set " + columnName

		if ( ::lightListerInstance.IsPropertyColumn( ::lightListerInstance.activeColumn ) ) then (
			command = "$" + ::lightListerInstance.lightList[1].name + "." + ::lightListerInstance.properties[::lightListerInstance.activeColumn - 1][2]
			propertyValue = execute command
			::lightListerInstance.stringField.Text = propertyValue
		)
		else (
  			::lightListerInstance.stringField.Text = getattr ::lightListerInstance.lightList[1] (getattrindex "Gta LightPhoto" ::lightListerInstance.attrList[::lightListerInstance.activeColumn - (::lightListerInstance.properties.Count + 1)])
 		)

  		-- Set location to mouse position
 		mouseScreenPosition = mouse.screenpos
  		::lightListerInstance.setStringValueForm.Location = dotNetObject "System.Drawing.Point" mouseScreenPosition.x mouseScreenPosition.y

		::lightListerInstance.setStringValueForm.ShowModeless()
	),
	
	fn SetSelectedStrings e =
	(
		if ::lightListerInstance.setStringValueForm != undefined do
		(
				::lightListerInstance.setStringValueForm.close()
		)
		if ::lightListerInstance.setNumberValueForm != undefined do
		(
				::lightListerInstance.setNumberValueForm.close()
		)
		::lightListerInstance.CreateSetStringValueSelectedPopup()
		
 		columnName = ::lightListerInstance.treeListPanel.Columns.Item[::lightListerInstance.activeColumn].Caption
  		::lightListerInstance.setStringValueForm.Text = "Set " + columnName

		if ( ::lightListerInstance.IsPropertyColumn( ::lightListerInstance.activeColumn ) ) then (
			command = "$" + ::lightListerInstance.lightList[1].name + "." + ::lightListerInstance.properties[::lightListerInstance.activeColumn - 1][2]
			propertyValue = execute command
			::lightListerInstance.stringField.Text = propertyValue
		)
		else (
  			::lightListerInstance.stringField.Text = getattr ::lightListerInstance.lightList[1] (getattrindex "Gta LightPhoto" ::lightListerInstance.attrList[::lightListerInstance.activeColumn - (::lightListerInstance.properties.Count + 1)])
 		)

  		-- Set location to mouse position
 		mouseScreenPosition = mouse.screenpos
  		::lightListerInstance.setStringValueForm.Location = dotNetObject "System.Drawing.Point" mouseScreenPosition.x mouseScreenPosition.y

		::lightListerInstance.setStringValueForm.ShowModeless()
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------	

	fn DispatchContextMenu s e = --ShowTreeListMenu event
	(
		lightListerInstance.ContextMenu s e
	),

	fn ContextMenu s e = 
	(
		local HitInfo = treeListPanel.CalcHitInfo(e.Point)
		activeColumn = GetColumnIDFromX(HitInfo.MousePoint.x)

		e.Menu.Items.Clear()
		if (activeColumn < 2) then
		(
		)
		else
		(
			if ( IsPropertyColumn( activeColumn ) ) then (

				dataType = properties[ activeColumn - 1][3]
				case (dataType) of
				(
					"float": 
					(
						menuItemValueAll = dotNetObject "DevExpress.Utils.Menu.DXMenuItem" "Apply numerical value to all lights"
						e.Menu.Items.Add(menuItemValueAll)
						dotNet.AddEventHandler menuItemValueAll "Click" SetAllNumbers

						menuItemValueSelected = dotNetObject "DevExpress.Utils.Menu.DXMenuItem" "Apply numerical value to selected lights only"
						e.Menu.Items.Add(menuItemValueSelected)
						dotNet.AddEventHandler menuItemValueSelected "Click" SetSelectedNumbers
					)
				)
			)
			else
			(
				if lightList.Count > 0 do
				(
					local attrName = lightListerInstance.attrList[activeColumn - (1 + properties.Count)]					--attribute being edited
					dataType = GetAttrType "Gta LightPhoto" (getAttrIndex "Gta LightPhoto" attrName)		--data type of the attribute
					case (dataType) of
					(
						"bool": 
						(
							menuItemCheckAll = dotNetObject "DevExpress.Utils.Menu.DXMenuItem" "Check all lights"
							e.Menu.Items.Add(menuItemCheckAll)
							dotNet.AddEventHandler menuItemCheckAll "Click" CheckAll
							
							menuItemUnCheckAll = dotNetObject "DevExpress.Utils.Menu.DXMenuItem" "Uncheck all lights"
							e.Menu.Items.Add(menuItemUnCheckAll)
							dotNet.AddEventHandler menuItemUnCheckAll "Click" UnCheckAll
							
							menuItemCheckSelected = dotNetObject "DevExpress.Utils.Menu.DXMenuItem" "Check selected lights only"
							e.Menu.Items.Add(menuItemCheckSelected)
							dotNet.AddEventHandler menuItemCheckSelected "Click" CheckSelected
							
							menuItemUnCheckSelected = dotNetObject "DevExpress.Utils.Menu.DXMenuItem" "Uncheck selected lights only"
							e.Menu.Items.Add(menuItemUnCheckSelected)
							dotNet.AddEventHandler menuItemUnCheckSelected "Click" UnCheckSelected
						)
						
						"float": 
						(						
							menuItemValueAll = dotNetObject "DevExpress.Utils.Menu.DXMenuItem" "Apply numerical value to all lights"
							e.Menu.Items.Add(menuItemValueAll)
							dotNet.AddEventHandler menuItemValueAll "Click" SetAllNumbers

							menuItemValueSelected = dotNetObject "DevExpress.Utils.Menu.DXMenuItem" "Apply numerical value to selected lights only"
							e.Menu.Items.Add(menuItemValueSelected)
							dotNet.AddEventHandler menuItemValueSelected "Click" SetSelectedNumbers
						)
						
						"int": 
						(
							menuItemValueAll = dotNetObject "DevExpress.Utils.Menu.DXMenuItem" "Apply numerical value to all lights"
							e.Menu.Items.Add(menuItemValueAll)
							dotNet.AddEventHandler menuItemValueAll "Click" SetAllNumbers
							
							menuItemValueSelected = dotNetObject "DevExpress.Utils.Menu.DXMenuItem" "Apply numerical value to selected lights only"
							e.Menu.Items.Add(menuItemValueSelected)
							dotNet.AddEventHandler menuItemValueSelected "Click" SetSelectedNumbers
						)
						
						"string": 
						(
							menuItemValueAll = dotNetObject "DevExpress.Utils.Menu.DXMenuItem" "Apply string value to all lights"
							e.Menu.Items.Add(menuItemValueAll)
							dotNet.AddEventHandler menuItemValueAll "Click" SetAllStrings
							
							menuItemValueSelected = dotNetObject "DevExpress.Utils.Menu.DXMenuItem" "Apply string value to selected lights only"
							e.Menu.Items.Add(menuItemValueSelected)
							dotNet.AddEventHandler menuItemValueSelected "Click" SetSelectedStrings
						)
					)
				)
			)
		)
	),

	------------------------------------------------------------------------------------------------------------------------------------------
	--INITIAL UI SETUP
	------------------------------------------------------------------------------------------------------------------------------------------
	fn CreateSetNumberValuePopup =
	(
		setNumberValueTable = dotNetObject "TableLayoutPanel"
		setNumberValueTable.CellBorderStyle = CBS_None
		setNumberValueTable.Dock = DS_Fill
		setNumberValueTable.ColumnCount = 1
		--setNumberValueTable.ColumnStyles.add (RS_dotNetObject.columnStyleObject "percent" 100)
		--setNumberValueTable.add (dotNetObject "ColumnStyle" CS_Percent 100)
		setNumberValueTable.columnStyles.add (dotNetObject "ColumnStyle" (dotNetClass "System.Windows.Forms.SizeType").Percent 100)
		--setNumberValueTable.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 100)
		setNumberValueTable.RowCount = 3
		setNumberValueTable.RowStyles.Add (dotNetObject "RowStyle" (dotNetClass "System.Windows.Forms.SizeType").Percent 40)
		--setNumberValueTable.RowStyles.add (RS_dotNetObject.rowStyleObject "percent" 40)
		setNumberValueTable.RowStyles.Add (dotNetObject "RowStyle" (dotNetClass "System.Windows.Forms.SizeType").Percent 30)
		--setNumberValueTable.RowStyles.add (RS_dotNetObject.rowStyleObject "percent" 30)
		setNumberValueTable.RowStyles.Add (dotNetObject "RowStyle" (dotNetClass "System.Windows.Forms.SizeType").Percent 30)
		--setNumberValueTable.RowStyles.add (RS_dotNetObject.rowStyleObject "percent" 30)

 		valueField = dotNetObject "NumericUpDown"
 		valueField.Maximum = 9999
 		valueField.Minimum = -1
		if dataType == "float" then
		(
			valueField.DecimalPlaces = 2
		)
		else 
		(
			valueField.DecimalPlaces = 0
		)
		valueField.Increment = 1
		valueField.TextAlign = (dotNetClass "System.Windows.Forms.HorizontalAlignment").Center
		valueField.Dock = DS_Fill
		valueField.Font = Font_Calibri
		valueField.Value = 2--getattr lightList[1] (getattrindex "Gta Light" attrList[activeColumn - 1])
		setNumberValueTable.Controls.Add valueField 0 0
	
		cancelButton = dotNetObject "Button"
		cancelButton.Text = "Cancel"
		cancelButton.Dock = DS_Fill
 		cancelButton.Font = Font_Calibri
 		cancelButton.FlatStyle =  (dotNetClass "System.Windows.Forms.FlatStyle").Flat
 		dotNet.AddEventHandler cancelButton "Click" DispatchClosePopup
		setNumberValueTable.Controls.Add cancelButton 0 1

 		applyButton = dotNetObject "Button"
 		applyButton.Text = "Apply"
 		applyButton.Dock = DS_Fill
 		applyButton.Font = Font_Calibri
		applyButton.FlatStyle =  (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		dotNet.AddEventHandler applyButton "Click" DispatchClosePopup
		setNumberValueTable.Controls.Add applyButton 0 2

		setNumberValueForm = dotNetObject "maxCustomControls.maxForm"
		setNumberValueForm.Size = dotNetObject "System.Drawing.Size" 160 150
		setNumberValueForm.StartPosition = SP_Manual
		setNumberValueForm.Location = dotNetObject "System.Drawing.Point" 340 240		-- initial location only, moved to mouse position upon showing 
		setNumberValueForm.TopMost = true
		setNumberValueForm.FormBorderStyle = FBS_FixedToolWindow
		setNumberValueForm.Controls.Add setNumberValueTable		
	),
	fn CreateSetNumberValueAllPopup =
	(
		CreateSetNumberValuePopup()
		applyButton.Text = "Apply value to all lights"
		dotNet.AddEventHandler applyButton "Click" DispatchApplyValue
	),
	fn CreateSetNumberValueSelectedPopup =
	(
		CreateSetNumberValuePopup()
		applyButton.Text = "Apply value to selected lights"
		dotNet.AddEventHandler applyButton "Click" DispatchApplyToSelectedValue
	),
	fn CreateSetStringValuePopup =
	(
		setStringValueTable = dotNetObject "TableLayoutPanel"
		setStringValueTable.CellBorderStyle = CBS_None
		setStringValueTable.Dock = DS_Fill
		setStringValueTable.ColumnCount = 1
		setStringValueTable.ColumnStyles.add (RS_dotNetObject.columnStyleObject "percent" 100)
		setStringValueTable.RowCount = 3
		setStringValueTable.RowStyles.add (RS_dotNetObject.rowStyleObject "percent" 40)
		setStringValueTable.RowStyles.add (RS_dotNetObject.rowStyleObject "percent" 30)
		setStringValueTable.RowStyles.add (RS_dotNetObject.rowStyleObject "percent" 30)

 		stringField = dotNetObject "TextBox"
		stringField.TextAlign = (dotNetClass "System.Windows.Forms.HorizontalAlignment").Center
		stringField.Dock = DS_Fill
		stringField.Font = Font_Calibri
		stringField.Text = getattr lightList[1] (getattrindex "Gta LightPhoto" attrList[activeColumn - 1])
		setStringValueTable.Controls.Add stringField 0 0
		dotNet.AddEventHandler stringField "TextChanged" DispatchTest
		
		cancelButton = dotNetObject "Button"
		cancelButton.Text = "Cancel"
		cancelButton.Dock = DS_Fill
 		cancelButton.Font = Font_Calibri
 		cancelButton.FlatStyle =  (dotNetClass "System.Windows.Forms.FlatStyle").Flat
 		dotNet.AddEventHandler cancelButton "Click" DispatchClosePopup
		setStringValueTable.Controls.Add cancelButton 0 1

 		applyButton = dotNetObject "Button"
 		applyButton.Text = "Apply"
 		applyButton.Dock = DS_Fill
 		applyButton.Font = Font_Calibri
		applyButton.FlatStyle =  (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		setStringValueTable.Controls.Add applyButton 0 2

		setStringValueForm = dotNetObject "maxCustomControls.maxForm"
		setStringValueForm.Size = dotNetObject "System.Drawing.Size" 160 150
		setStringValueForm.StartPosition = SP_Manual
		setStringValueForm.Location = dotNetObject "System.Drawing.Point" 340 240		-- initial location only, moved to mouse position upon showing 
		setStringValueForm.TopMost = true
		setStringValueForm.FormBorderStyle = FBS_FixedToolWindow
		setStringValueForm.Controls.Add setStringValueTable		
	),
	fn CreateSetStringValueAllPopup =
	(
		CreateSetStringValuePopup()
		applyButton.Text = "Apply string to all lights"
		dotNet.AddEventHandler applyButton "Click" DispatchApplyValue
		dotNet.AddEventHandler applyButton "Click" DispatchClosePopup
	),
	fn CreateSetStringValueSelectedPopup =
	(
		CreateSetStringValuePopup()
		applyButton.Text = "Apply string to selected lights"
		dotNet.AddEventHandler applyButton "Click" DispatchApplyToSelectedValue
		dotNet.AddEventHandler applyButton "Click" DispatchClosePopup
	),
	
	fn CreateUI =
	(		
		-- form setup
		lightListerForm = dotNetObject "maxCustomControls.maxForm"
		lightListerForm.Size = dotNetObject "System.Drawing.Size" formWidth formHeight
		lightListerForm.Text = "Light Lister"
		lightListerForm.startPosition = SP_Manual
		lightListerForm.Location = dotNetObject "system.drawing.point" 0 120
		lightListerForm.FormBorderStyle = FBS_FixedToolWindow
		lightListerForm.MaximumSize = dotNetObject "System.Drawing.Size" 1600 1024
		lightListerForm.MinimumSize = dotNetObject "System.Drawing.Size" 512 10
		dotNet.AddEventHandler lightListerForm "Closing" DispatchSaveIniFile
		
		--table setup
		lightListerTable = dotNetObject "System.Windows.Forms.TableLayoutPanel"
		lightListerTable.backColor = RGB_BackroundGrey
		lightListerTable.dock = DS_fill
		lightListerTable.cellBorderStyle = (dotNetClass "System.Windows.Forms.TableLayoutPanelCellBorderStyle").single
		lightListerTable.columnCount = 1
		lightListerTable.columnStyles.add (dotNetObject "ColumnStyle" (dotNetClass "System.Windows.Forms.SizeType").Percent 100)   --  (RS_dotNetObject.columnStyleObject "percent" 100)
		lightListerTable.rowCount =2
		lightListerTable.rowStyles.add (dotNetObject "RowStyle" (dotNetClass "System.Windows.Forms.SizeType").Absolute buttonRowHeight) --(RS_dotNetObject.rowStyleObject "absolute" buttonRowHeight)
		lightListerTable.rowStyles.add (dotNetObject "RowStyle" (dotNetClass "System.Windows.Forms.SizeType").Percent 100) --(RS_dotNetObject.rowStyleObject "percent" 100)
		lightListerForm.controls.add lightListerTable
		
		------------------------------------------------------------------------------------------------------------------------------------------
		
		--button panel
		buttonPanel = dotNetObject "FlowLayoutPanel"
		buttonPanel.Dock = DS_Fill
		lightListerTable.Controls.Add buttonPanel 0 0
		
		checkbox1 = dotNetObject "checkbox"
		checkbox1.Text = "show active lights only"
		checkbox1.Width = 130
		checkbox1.Checked = showActiveLightsOnly
		checkbox1.Font = Font_Calibri
		buttonPanel.Controls.Add checkbox1
		dotNet.AddEventHandler checkbox1 "CheckedChanged" DispatchToggleActiveLights

		checkbox2 = dotNetObject "checkbox"
		checkbox2.Text = "show selected lights only"
		checkbox2.Width = 140
		checkbox2.Checked = showActiveLightsOnly
		checkbox2.Font = Font_Calibri
		buttonPanel.Controls.Add checkbox2
		dotNet.AddEventHandler checkbox2 "CheckedChanged" DispatchToggleSelectedLights
		
		infoPanel = dotNetObject "label"
		infoPanel.Width = 150
		infoPanel.Text = "test"
		infoPanel.TextAlign = TA_Center
		infoPanel.BackColor = RGB_BackroundGrey
		infoPanel.Height = buttonRowHeight - 6
		infoPanel.BorderStyle = infoPanel.BorderStyle.FixedSingle
		infoPanel.Font = Font_Calibri
		buttonPanel.Controls.Add infoPanel
		
		button1 = dotNetObject "button"
		button1.Width = buttonWidth
		button1.Text = "refresh"
		button1.Font = Font_Calibri
		button1.FlatStyle =  (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		buttonPanel.Controls.Add button1
		dotNet.AddEventHandler button1 "Click" DispatchRefresh
		
		button2 = dotNetObject "button"
		button2.Width = buttonWidth
		button2.Text = "attributes"
		button2.Font = Font_Calibri
		button2.FlatStyle =  (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		buttonPanel.Controls.Add button2
		dotNet.AddEventHandler button2 "Click" DispatchShowAttrEditor
		
		button3 = dotNetObject "button"
		button3.Width = buttonWidth
		button3.Text = "help"
		button3.Font = Font_Calibri
		button3.FlatStyle =  FS_Flat
		buttonPanel.Controls.Add button3
		dotNet.AddEventHandler button3 "Click" DispatchHelpWiki
		
		------------------------------------------------------------------------------------------------------------------------------------------
		
		--load  settings
		LoadSettingsFromConfigFile()

		------------------------------------------------------------------------------------------------------------------------------------------

		--xtra tree list
		treeListPanel = dotNetObject "DevExpress.XtraTreeList.TreeList"
		treeListPanel.Dock = DS_Fill
		treeListPanel.OptionsSelection.MultiSelect = true
		treeListPanel.OptionsView.ShowRoot = false
		treeListPanel.OptionsView.ShowIndicator = false
		treeListPanel.OptionsBehavior.Editable = true 						-- set to true on right click...
		treeListPanel.OptionsView.EnableAppearanceEvenRow = true	--colours the rows alternately
		treeListPanel.OptionsView.EnableAppearanceOddRow = true	--colours the rows alternately
		dotNet.AddEventHandler treeListPanel "CellValueChanged" DispatchEditLightAttr
		dotNet.AddEventHandler treeListPanel "DoubleClick" DispatchSelectLight
		dotNet.AddEventHandler treeListPanel "ShowTreeListMenu" DispatchContextMenu
		SetupTreeList()
		lightListerTable.Controls.Add treeListPanel 0 1
		
		------------------------------------------------------------------------------------------------------------------------------------------

		--setup attribute editor window (not initially shown)
		attrEditorForm = dotNetObject "maxCustomControls.maxForm"
		attrEditorForm.Size = dotNetObject "System.Drawing.Size" 200 (100 + allattrs.Count * 16)
		attrEditorForm.StartPosition = SP_Manual
		attrEditorForm.Location = dotNetObject "System.Drawing.Point" 640 32
		attrEditorForm.FormBorderStyle = FBS_FixedToolWindow
		attrEditorForm.Text = "Light Attributes Editor"
		attrEditorTable = dotNetObject "TableLayoutPanel"
		attrEditorTable.CellBorderStyle = CBS_None
		attrEditorTable.Dock = DS_Fill
		attrEditorTable.ColumnCount = 1
		attrEditorTable.ColumnStyles.Add  (dotNetObject "ColumnStyle" (dotNetClass "System.Windows.Forms.SizeType").Percent 100) --(RS_dotNetObject.columnStyleObject "percent" 100)
		attrEditorTable.RowCount = 4
		attrEditorTable.RowStyles.Add (dotNetObject "RowStyle" (dotNetClass "System.Windows.Forms.SizeType").Percent 100) --(RS_dotNetObject.rowStyleObject "percent" 100)
		attrEditorTable.RowStyles.Add (dotNetObject "RowStyle" (dotNetClass "System.Windows.Forms.SizeType").Absolute 32) --(RS_dotNetObject.rowStyleObject "absolute" 32)
		attrEditorTable.RowStyles.Add (dotNetObject "RowStyle" (dotNetClass "System.Windows.Forms.SizeType").Absolute 32) --RS_dotNetObject.rowStyleObject "absolute" 32)
		attrEditorTable.RowStyles.Add (dotNetObject "RowStyle" (dotNetClass "System.Windows.Forms.SizeType").Absolute 32) --(RS_dotNetObject.rowStyleObject "absolute" 32)
		attrEditorForm.Controls.Add attrEditorTable
		
		attrEditorList = dotNetObject "CheckedListBox"
		attrEditorList.Dock = DS_Fill
		attrEditorList.CheckOnClick = true
		attrEditorTable.Controls.Add attrEditorList 0 0
		
		attrEditorButton1 = dotNetObject "Button"
		attrEditorButton1.Text = "Reset Attributes"
		attrEditorButton1.Dock = DS_Fill
		attrEditorButton1.Font = Font_Calibri
		attrEditorButton1.FlatStyle = FS_Flat
		attrEditorTable.Controls.Add attrEditorButton1 0 1
		dotNet.AddEventHandler attrEditorbutton1 "Click" DispatchResetAttributes
		
		attrEditorbutton2 = dotNetObject "Button"
		attrEditorbutton2.Text = "Cancel"
		attrEditorbutton2.Dock = DS_Fill
		attrEditorbutton2.Font = Font_Calibri
		attrEditorbutton2.FlatStyle = FS_Flat
		attrEditorTable.Controls.Add attrEditorbutton2 0 2
		dotNet.AddEventHandler attrEditorbutton2 "Click" DispatchCloseAttrEditor
		
		attrEditorbutton3 = dotNetObject "Button"
		attrEditorbutton3.Text = "Apply"
		attrEditorbutton3.Dock = DS_Fill
		attrEditorbutton3.Font = Font_Calibri
		attrEditorbutton3.FlatStyle = FS_Flat
		attrEditorTable.Controls.Add attrEditorbutton3 0 3
		dotNet.AddEventHandler attrEditorbutton3 "Click" DispatchApplyAttributes
		
		------------------------------------------------------------------------------------------------------------------------------------------
		
		--[RG] Moved this to later in script because I was finding that checking this is checkbox would trigger an event 
		--handler which had some code which would error since the UI hadn't fully been intialised.
		checkbox1.checked = (RsSettingRead rsTheSettingGroup rsTheActiveListVaraible false) as BooleanClass
		
		
		--draw form
		UpdateTable()
		lightListerForm.showModeless()
		lightListerForm
	)
)

if lightListerInstance != undefined then
(
	lightListerInstance.lightListerForm.close()
)

lightListerInstance = LightListerStruct()
lightListerInstance.CreateUI()
