
global init_RSL_FragTuner

dotnet.loadAssembly (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\dll\\RGLExportHelpers.dll")

struct RS_Surface_Density
(
	MaterialName,
	density
)

struct RS_FragProp
(
	name,
	minMoveForce = -1.0,
	artAssetID = -1,
	attachBottomEnd	= 0, 
	estimatedCacheSize = 0,
	estimatedArticulatedCacheSize = 0, 
	cloneBoundPartsInCache = 0, 
	unbrokenCGOffset = [0, 0, 0],
	unbrokenElasticity = 0,
	buoyancyFactor = 1, 
	breakImpulseSourceTypeFlags = 65535,
	dampingLinearC = [0.02, 0.02, 0.02],
	dampingLinearV = [0.02, 0.02, 0.02],
	dampingLinearV2 = [0.0099999998, 0.0099999998, 0.0099999998],
	dampingAngularC = [0.02, 0.02, 0.02],
	dampingAngularV = [0.02, 0.02, 0.02],
	dampingAngularV2 = [0.0099999998, 0.0099999998, 0.0099999998],
	groups = #(),
	selfCollisionCount = 0
)

struct RS_Fragment
(
	object,
	name,
	strength = 500.0,
	forceTransmissionScaleUp = 0.25,
	forceTransmissionScaleDown = 0.25,
	jointStiffness = 0,
	minSoftAngle1	= -1, 
	maxSoftAngle1 = 1,
	maxSoftAngle2 = 1,
	maxSoftAngle3 = 1,
	rotationSpeed	= 0,
	rotationStrength = 0,
	restoringStrength	= 0,
	restoringMaxTorque = 0,
	latchStrength = 0,
	disappearsWhenDead = true,
	minDamageForce = 100.0,
	damageHealth = 1000.0,
	pristineMass = 1.0,
	damagedMass = 1.0,
	groups = #()
)

struct RSL_FragTuner
(
	helpLink = "https://mp.rockstargames.com/index.php/Scene_Cleaner",
	localConfigINI = (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\helpers\\FragTuner.ini"),
	tuneFilePath = project.common + "\\data\\fragments\\",
	materialsDatFile = project.common + "/data/materials/materials.dat",

	isFragIndex = getattrindex "Gta Object" "Is Fragment",
	dontExportIndex = getattrindex "Gta Object" "Dont Export",
	attrIndex = getattrindex "Gta Collision" "Coll Type",
	
	surfaceArray = #(),
	fragPropArray = #(),
	validChildrenArray = #(),
	
	currentFragProp,
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= dotNet control variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	FragTunerForm,mainTableLayout,pickProp,
	
	selectFragPropForm,FragPropListBox,
	
	masterPanel,masterTableLayout,
	--=-=-=-=-=-=-=-=-=-=-=-=-= preset colours =-=-=-=-=-=-=-=-=-=-=-=-=--
	controlColour = (dotNetClass "System.Drawing.Color").Gainsboro,
	controlColour_dark2 = (dotNetClass"System.Drawing.SystemColors").ControlDarkDark,
	controlColour_dark1 = (dotNetClass"System.Drawing.Color").Silver,
	
	warningColour = (dotNetClass"System.Drawing.Color").fromARGB 226 167 98,
	errorColour = (dotNetClass"System.Drawing.Color").fromARGB 226 98 98,
	
	mouseOverColour = (dotNetClass"System.Drawing.Color").fromARGB 223 193 159,
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= dotNet UI presets =-=-=-=-=-=-=-=-=-=-=-=-=--
	dockStyle = dotNetClass "System.Windows.Forms.DockStyle",
	formBorderStyle = dotNetClass "System.Windows.Forms.FormBorderStyle",
	columnStyle = dotNetClass "System.Windows.Forms.ColumnStyle",
	FlatStyle = dotNetClass "System.Windows.Forms.FlatStyle",
	sizeType = dotNetClass "System.Windows.Forms.SizeType",
	FontLarge = dotNetObject "System.Drawing.Font" "Trebuchet MS" 12 (dotNetClass "System.Drawing.FontStyle").bold,
	FontMedium = dotNetObject "System.Drawing.Font" "Trebuchet MS" 8.0 (dotNetClass "System.Drawing.FontStyle").bold,
	FontStandard = dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 (dotNetClass "System.Drawing.FontStyle").Regular,
	FontSmall = dotNetObject "System.Drawing.Font" "Small Fonts" 6.0 (dotNetClass "System.Drawing.FontStyle").Regular,	--Regular --Italic
	listViewFont = dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 (dotNetClass "System.Drawing.FontStyle").bold,
	decimalConverterClass = dotNetClass "RGLExportHelpers.DecimalConverter",
	
	fn loadProgress =
	(
		processForm = dotNetObject "MaxCustomControls.MaxForm"
		
		processForm.Size = dotNetObject "System.Drawing.Size" 256 52
		processForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").CenterScreen
		processForm.FormBorderStyle = (dotNetClass "System.Windows.Forms.FormBorderStyle").FixedToolWindow
		processForm.Name = "loadProgress"
		processForm.Text = "Collecting Names From Images"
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
			
			FragTunerForm.location.x = formPosition.x
			FragTunerForm.location.y = formPosition.y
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
		
		setINISetting localConfigINI "Main" "Position" ([FragTunerForm.location.x,FragTunerForm.location.y] as string)
	),
	
	fn readMaterialsDatFile =
	(
		local result = false
		
		if (getFiles materialsDatFile).count == 1 then
		(
			local dataStream = openFile materialsDatFile
			
			skipToNextLine dataStream
			
			while not (eof dataStream) do
			(
				local line = readLine dataStream
				
				if line[1] != "#" and line != "" then
				(
					local entry = filterString line "	"
					if entry[7] != undefined then (
					
						append surfaceArray (RS_Surface_Density MaterialName:entry[1] density:(entry[7] as number))
					)
				)
			)
			
			result = true
			
			close dataStream
		)
		
		result
	),
	
	fn readGroups object parentStruct dataStream =
	(
		print object.name
		seek dataStream 0
		
		local name = substituteString object.name "_frag_" ""
		local fragment = RS_Fragment object:object name:name
		local foundObject = skipToString dataStream ("group " + name + "	")
		
-- 		format "% : %\n" object.name foundObject
		
		if foundObject == ok then
		(
-- 			fragment = RS_Fragment object:object name:name
			
			local line = (readLine dataStream)
			local entry = #()
			local finished = false
			
			while not (eof dataStream) and not finished do
			(
				entry = filterString line "	 "
				
				if entry[1] == "group" then
				(
					finished = true
				)
				else
				(
					local propertyName = entry[1]
					local value
					
					if entry[2] == undefined then
					(
						value = true
					)
					else
					(
						if entry[2] == "all" then
						(
							value = (entry[3] as number)
						)
						else
						(
							value = (entry[2] as number)
						)
					)
					
					if (isProperty fragment propertyName) then
					(
						setProperty fragment propertyName value
					)
					else
					(
-- 							format "% is not a property of the RS_Fragment struct\n" propertyName
					)
					
					line = (readLine dataStream)
				)
			)
			
-- 			append parentStruct.groups fragment
		)
		
		append parentStruct.groups fragment
		
		for child in object.children where (getAttrClass child) == "Gta Object" and not (getAttr child dontExportIndex) do
		(
			if foundObject == ok then
			(
				readGroups child fragment dataStream
			)
			else
			(
				readGroups child parentStruct dataStream
			)
		)
	),
	
	fn readTuneFile prop =
	(
		local result = undefined
		local filename = (substituteString prop.name "_frag_" "")
		local tuneFile = (tuneFilePath + filename + ".tune")
		
		local missingProperties = #()
		
		if (getFiles tuneFile).count == 1 then
		(
			result = RS_FragProp name:filename
			
			local dataStream = openFile tuneFile
			
			skipToString dataStream "{"
			skipToNextLine dataStream
			
			local line = readLine dataStream
			
			local bracketCount = 1
			
			while not (eof dataStream) or line[1] != "}" do
			(
				local entry = filterString line "	 "
				
				if entry[2] == "{" or entry[3] == "{" then
				(
					bracketCount += 1
				)
				
				if entry[1] == "}" then
				(
					bracketCount -= 1
				)
				
				if bracketCount < 2 then
				(
					local propertyName = entry[1]
					local value
					
					if entry[2] == undefined then
					(
						value = true
					)
					else
					(
						if entry.count == 4 then
						(
							value = [entry[2] as float, entry[3] as float, entry[4] as float]
						)
						else
						(
							value = (entry[2] as number)
						)
					)
					
					if (isProperty result propertyName) then
					(
						setProperty result propertyName value
					)
					else
					(
						if propertyName != "}" then
						(
							append missingProperties propertyName
						)
					)
				)
				
				line = readLine dataStream
			)
			
			readGroups prop result dataStream
			
			close dataStream
		)
		
		if missingProperties.count > 0 then
		(
			for entry in missingProperties do
			(
				format "% is not a property of the RS_FragProp struct\n" entry
			)
		)
		
-- 		readStruct result
-- 		print result
		
		result
	),
	
	fn writeGroup propStruct dataStream tabCount =
	(
		for group in propStruct.groups do
		(
			local tabs = ""
			for i = 1 to tabCount - 1 do
			(
				tabs += "	"
			)
			
			format "%group %	{\n" tabs group.name to:dataStream
			
			format "%	strength	%\n" tabs group.strength to:dataStream
			format "%	forceTransmissionScaleUp	%\n" tabs group.forceTransmissionScaleUp to:dataStream
			format "%	forceTransmissionScaleDown	%\n" tabs group.forceTransmissionScaleDown to:dataStream
			format "%	jointStiffness	%\n" tabs group.jointStiffness to:dataStream
			format "%	minSoftAngle1	%\n" tabs group.minSoftAngle1 to:dataStream
			format "%	maxSoftAngle1	%\n" tabs group.maxSoftAngle1 to:dataStream
			format "%	maxSoftAngle2	%\n" tabs group.maxSoftAngle2 to:dataStream
			format "%	maxSoftAngle3	%\n" tabs group.maxSoftAngle3 to:dataStream
			format "%	rotationSpeed	%\n" tabs group.rotationSpeed to:dataStream
			format "%	rotationStrength	%\n" tabs group.rotationStrength to:dataStream
			format "%	restoringStrength	%\n" tabs group.restoringStrength to:dataStream
			format "%	restoringMaxTorque	%\n" tabs group.restoringMaxTorque to:dataStream
			format "%	latchStrength	%\n" tabs group.latchStrength to:dataStream
			
			if group.disappearsWhenDead then
			(
				format "%	disappearsWhenDead\n" tabs to:dataStream
			)
			format "%	minDamageForce	%\n" tabs group.minDamageForce to:dataStream
			format "%	damageHealth	%\n" tabs group.damageHealth to:dataStream
			format "%	child	{\n" tabs to:dataStream
			format "%		pristineMass all	%\n" tabs group.pristineMass to:dataStream
			format "%		damagedMass all	%\n" tabs group.damagedMass to:dataStream
			format "%	}\n" tabs to:dataStream
			
			writeGroup group dataStream (tabCount +1)
			
			format "%}\n" tabs to:dataStream
		)
	),
	
	fn writeTuneFile propStruct =
	(
		if propStruct == undefined then return false			
		
		local filename = (substituteString propStruct.name "_frag_" "")
		local tuneFile = (tuneFilePath + filename + ".tune")
		local okToContinue = true
		local dataStream
		local errorType = ""
		
		if (getFiles tuneFile).count > 0 then
		(
			okToContinue = not (getFileAttribute tuneFile #readOnly)
			
			if not okToContinue then
			(
				errorType = "the file is read only."
			)
			else
			(
				dataStream = openFile tuneFile mode:"w"
			)
		)
		else
		(
			okToContinue =queryBox (filename + ".tune does not exist. Do you want to create a new file?") title:"Warning..."
			
			if okToContinue then
			(
				dataStream = (createFile tuneFile)
				okToContinue = dataStream != undefined
				
				print okToContinue
			)
			
			if not okToContinue then
			(
				errorType = "the file could not be created."
			)
		)
		
		if okToContinue then
		(
			format "fragments\n{\n" to:dataStream
			format "	minMoveForce	%\n" propStruct.minMoveForce to:dataStream
			format "	artAssetID	%\n" propStruct.artAssetID to:dataStream
			format "	attachBottomEnd	%\n" propStruct.attachBottomEnd to:dataStream
			format "	estimatedCacheSize	%\n" propStruct.estimatedCacheSize to:dataStream
			format "	estimatedArticulatedCacheSize	%\n" propStruct.estimatedArticulatedCacheSize to:dataStream
			format "	cloneBoundPartsInCache	%\n" propStruct.cloneBoundPartsInCache to:dataStream
			format "	unbrokenCGOffset	% % %\n" propStruct.unbrokenCGOffset.x propStruct.unbrokenCGOffset.y propStruct.unbrokenCGOffset.z to:dataStream
			format "	unbrokenElasticity	%\n" propStruct.unbrokenElasticity to:dataStream
			format "	buoyancyFactor	%\n" propStruct.buoyancyFactor to:dataStream
			format "	breakImpulseSourceTypeFlags	%\n" propStruct.breakImpulseSourceTypeFlags to:dataStream
			format "	dampingLinearC	% % %\n" propStruct.dampingLinearC.x propStruct.dampingLinearC.y propStruct.dampingLinearC.z to:dataStream
			format "	dampingLinearV	% % %\n" propStruct.dampingLinearV.x propStruct.dampingLinearV.y propStruct.dampingLinearV.z to:dataStream
			format "	dampingLinearV2	% % %\n" propStruct.dampingLinearV2.x propStruct.dampingLinearV2.y propStruct.dampingLinearV2.z to:dataStream
			format "	dampingAngularC	% % %\n" propStruct.dampingAngularC.x propStruct.dampingAngularC.y propStruct.dampingAngularC.z to:dataStream
			format "	dampingAngularV	% % %\n" propStruct.dampingAngularV.x propStruct.dampingAngularV.y propStruct.dampingAngularV.z to:dataStream
			format "	dampingAngularV2	% % %\n" propStruct.dampingAngularV2.x propStruct.dampingAngularV2.y propStruct.dampingAngularV2.z to:dataStream
			
			if propStruct.groups.count > 0 then
			(
				writeGroup propStruct dataStream 2
			)
			
			format "	selfCollisionCount	%\n" propStruct.selfCollisionCount to:dataStream
			format "}\n" to:dataStream
			
			if dataStream != undefined then
			(
				close dataStream
			)
		)
		else
		(
			local errorString = "Failed to write "+ filename + ".tune because " + errorType
			messageBox errorString title:"Error..."
			format "%\n" errorString
		)
	),
	
	fn generatePropArray =
	(
		fragPropArray = for object in objects where (getAttrClass object) == "Gta Object" and (getAttr object isFragIndex) collect object
	),
	
	fn generateChildrenArray prop =
	(
		for child in prop.children where (getAttrClass child) == "Gta Object" and not (getAttr child dontExportIndex) do
		(
			append validChildrenArray child
			
			generateChildrenArray child
		)
	),
	
	fn initListView lv attributeDefinition header:undefined = -- initialises the dotNet list view and sets up the layout based on the items in the attributeDefinition array
	(
		lv.columns.Clear()
		
		if header == undefined then
		(
			lv.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Nonclickable --Nonclickable
		)
		else
		(
			lv.HeaderStyle = header
		)
		lv.view = (dotNetClass "System.Windows.Forms.View").Details
		lv.fullRowSelect = true
		lv.HideSelection = false
		
		for definition in attributeDefinition do
		(
			lv.columns.add definition (lv.width - 4)
		)
	),
	
	fn populateListView lv array = -- populates the dotNet list view using items from the surfaceTypes array
	(
		lv.Items.Clear()
		
		local listViewRange = #()
		local width1 = 0
		local width2 = 0
		local width3 = 0
		
		for i = 1 to array.count do
		(
			local name = array[i].name
			
			validChildrenArray = #()
			generateChildrenArray array[i]
			
			local children = validChildrenArray.count as string
			
			local listItem = dotNetObject "System.Windows.Forms.ListViewItem" name
			listItem.Tag = dotNetMXSValue array[i]
			
			local subItem = listItem.SubItems.add children
			
			append listViewRange listItem
			
			local nameWidth = (GetTextExtent name).x
			if nameWidth > width1 then width1 = nameWidth
		)
		
		lv.columns.Item[0].width = width1 + ((width1 as float) * 0.25)
		
		lv.columns.Item[1].width = 60 --(selectFragPropForm.width - lv.columns.Item[0].width) - 16
		
		lv.Items.AddRange listViewRange
	),
	
	fn createFragmentStruct object parent =
	(
		if (getAttrClass object) == "Gta Object" and not (getAttr object dontExportIndex) then
		(
			local fragment = (RS_Fragment object:object name:(substituteString object.name "_frag_" ""))
			append parent.groups fragment
			
			for child in object.children do
			(
				createFragmentStruct child fragment
			)
		)
	),
	
	fn createFragPropStruct prop =
	(
		local result = RS_FragProp name:(substituteString prop.name "_frag_" "")
		
		createFragmentStruct prop result
		
		result
	),
	
	fn getParentRow control =
	(
		if control.parent.name != "masterTableLayout" then
		(
			getParentRow control.parent
		)
		else
		(
			return (control.parent.getRow control)
		)
	),
	
	fn getChildGroupHeights parent &result =
	(
		for i = 0 to parent.controls.count - 1 do
		(
			local control = parent.Controls.Item[i]
			
			if control.name == "group" then
			(
				for j = 0 to control.controls.count - 1 do 
				(
					local subControl = control.controls.Item[j]
					
					if subControl.name == "groupControlsButton" then
					(
						append result subControl.Tag.Value[4]
					)
				)
				
				getChildGroupHeights control result
			)
		)
	),
	
	fn isHollow mesh =
	(
		((meshop.getOpenEdges mesh) as array).count > 0
	),

	fn getFacesByID object ID =
	(
		local result = #()
		
		for face in object.faces do
		(
			if (getFaceMatID object face.index) == ID then
			(
				append result face.index
			)
		)
		
		result
	),

	fn getRexBoundCollType collisionModel =
	(
		maxOps.CloneNodes collisionModel cloneType:#copy newNodes:&clonedCollision
		local mesh = clonedCollision[1]
		Col2Mesh mesh 
		local material = collisionModel.material
		local result = undefined
		
		case (classOf material) of
		(
			rexBoundMtl:
			(
				result = RexGetCollisionName material
			)
			multimaterial:
			(
				local IDArray = material.materialIDList
				local largestArea = 0
				local largestType = undefined
				
				for i = 1 to material.materialList.count do
				(
					local subMaterial = material.materialList[i]
					local ID = IDArray[i]
					local currentType = "DEFAULT"
					local currentArea = 0
					
					if (classOf subMaterial) == rexBoundMtl then
					(
						currentType = RexGetCollisionName subMaterial
					)
					
					currentArea = meshop.getFaceArea mesh (getFacesByID mesh ID)
					
					if currentArea > largestArea then
					(
						largestArea = currentArea
						largestType = currentType
					)
				)
				
				print "getRexBoundCollType() Needs fixing!!!!"
				result = undefined -- NEEDS FIXING!!
			)
		)
		
		try (delete mesh) catch()
		
		result
	),

	fn getStandardCollType object =
	(
		(getAttr object attrIndex)
	),

	fn volumeByClass collisionModel =
	(
		local result
		
		case (classOf collisionModel) of
		(
			default:
			(
				result = (abs (collisionModel.max.x - collisionModel.min.x)) * (abs (collisionModel.max.y - collisionModel.min.y)) * (abs (collisionModel.max.z - collisionModel.min.z))
			)
			Col_Box:
			(
				local width =  (collisionModel.width * 2)
				local length = (collisionModel.length * 2)
				local height = (collisionModel.height * 2)
				
				if width == 0 then
				(
					width = 0.01
				)
				if length == 0 then
				(
					length = 0.01
				)
				if height == 0 then
				(
					height = 0.01
				)
				
				result = width * length * height
			)
			Col_Sphere:
			(
				result = collisionModel.radius * collisionModel.radius * collisionModel.radius * pi * (4 / 3)
			)
			Col_Cylinder:
			(
				result = (collisionModel.length * pi) * (sqrt collisionModel.radius)
			)
			Col_Capsule:
			(
				result = (collisionModel.length * pi) * (sqrt collisionModel.radius)
			)
		)
		
		result
	),
	
	fn getMass type =
	(
		local result = undefined
		
		for entry in surfaceArray do
		(
			if entry.MaterialName == type then
			(
				result = entry.density
			)
		)
		
		result
	),
	
	fn massByCollision object =
	(
		local finalMass = 1.0
		
		for child in object.children where (getAttrClass child) == "Gta Collision" do
		(
			local volume = volumeByClass child
			local mass = undefined
			
			if child.material != undefined then
			(
				local type = getRexBoundCollType child
				
				mass = getMass type
			)
			
			if mass == undefined then
			(
				local type = getStandardCollType child
				
				mass = getMass type
			)
			
			if mass == undefined then
			(
				mass = 500
			)
			
			finalMass += volume * mass
		)
		
		finalMass
	),
	
	fn setMass prop name value =
	(
		for entry in prop.groups do
		(
			if name == entry.name then
			(
				entry.pristineMass = value
				entry.damagedMass = value
			)
			
			setMass entry name value
		)
	),
	
	fn setDead prop name value =
	(
		for entry in prop.groups do
		(
			if name == entry.name then
			(
				entry.disappearsWhenDead = value
			)
			
			setDead entry name value
		)
	),
	
	fn autoSetMass prop =
	(
		for entry in prop.groups do
		(
			local newMass = massByCollision entry.object
			
			entry.pristineMass = newMass
			entry.damagedMass = newMass
			
			autoSetMass entry
		)
	),
	
	
	
	
	
	
	
	
	
	fn dispatchOnRolloutButtonClicked s e =
	(
		init_RSL_FragTuner.RolloutButtonClicked s e
	),
	
	fn RolloutButtonClicked s e =
	(
		local rValues = s.Tag.Value
		local index = getParentRow s
		
		if rValues[3] then
		(
			rValues[1].Height = 24
			
			rValues[3] = false
		)
		else
		(
			rValues[1].Height += rValues[2]
			rValues[3] = true
		)
		
		s.Tag.Value = rValues
		
		local node = getNodeByName s.parent.name exact:true
		
		if node != undefined then
		(
			select node
		)
	),
	
	fn dispatchOnMassChanged s e =
	(
		init_RSL_FragTuner.MassChanged s e
	),
	
	fn MassChanged s e =
	(
		local decimal = (decimalConverterClass.Convert s "Value")
		
		setMass currentFragProp s.parent.parent.name decimal
	),
	
	fn dispatchDeadCheck s e =
	(
		init_RSL_FragTuner.DeadCheck s e
	),
	
	fn DeadCheck s e =
	(
		setDead currentFragProp s.parent.name s.checked
	),
	
	fn createGroupControl parent tableLayout =
	(
		for group in parent.groups do
		(
			groupTableLayout = dotNetObject "TableLayoutPanel"
			groupTableLayout.name = group.name
			groupTableLayout.ColumnCount = 1
			groupTableLayout.RowCount = 4
			groupTableLayout.Dock = dockStyle.Fill
			groupTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
			groupTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
-- 			groupTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 16)
-- 			groupTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 32)
			groupTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
			groupTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
			groupTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
			groupTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 			groupTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 			groupTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 			groupTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
			groupTableLayout.AutoSize = true
-- 			groupTableLayout.Tag = dotNetMXSValue group
			
			groupControlsButton = dotNetObject "Button"
			groupControlsButton.name = "groupControlsButton"
			groupControlsButton.Font = FontSmall
			groupControlsButton.Text = toUpper (group.name + "    Fragments " + ((group.groups.count + 1) as string))
			groupControlsButton.BackColor = controlColour
			groupControlsButton.FlatAppearance.MouseOverBackColor = mouseOverColour
			groupControlsButton.FlatAppearance.CheckedBackColor = warningColour
			groupControlsButton.Dock = dockStyle.fill
			groupControlsButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
			groupControlsButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
			groupControlsButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
			groupControlsButton.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
			groupControlsButton.Tag = dotNetMXSValue #(tableLayout.RowStyles.Item[tableLayout.rowCount - 1],48,true)
			
			dotnet.addEventHandler groupControlsButton "Click" dispatchOnRolloutButtonClicked
			
-- 			groupMassTableLayout = dotNetObject "TableLayoutPanel"
-- 			groupMassTableLayout.ColumnCount = 2
-- 			groupMassTableLayout.RowCount = 2
-- 			groupMassTableLayout.Dock = dockStyle.Fill
-- 			groupMassTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 			groupMassTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
-- 			groupMassTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 			groupMassTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 60)
-- 			groupMassTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 40)
-- 			
-- 			groupMassLabel = dotNetObject "Label"
-- 			groupMassLabel.name = "groupMassLabel"
-- 			groupMassLabel.text = toUpper " Group Mass"
-- 			groupMassLabel.Dock = dockStyle.Fill
-- 			groupMassLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
-- 			groupMassLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 			groupMassLabel.font = FontSmall
-- 			groupMassLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
-- 			
-- 			groupMassNumeric = dotNetObject "NumericUpDown"
-- 			groupMassNumeric.name = "groupMass"
-- 			groupMassNumeric.Dock = dockStyle.Fill
-- 			groupMassNumeric.autoSize = true
-- 			groupMassNumeric.BackColor = controlColour
-- 			groupMassNumeric.value = group.pristineMass
-- 			groupMassNumeric.DecimalPlaces = 3
-- 			groupMassNumeric.Maximum = 1000000.0
-- 			groupMassNumeric.Minimum = 0.0
-- 			groupMassNumeric.Increment = 0.001
-- 			groupMassNumeric.Enabled = false
-- 			
-- 			groupMassTableLayout.Controls.Add groupMassLabel 0 0
-- 			groupMassTableLayout.Controls.Add groupMassNumeric 1 0
			
			fragmentMassTableLayout = dotNetObject "TableLayoutPanel"
			fragmentMassTableLayout.ColumnCount = 2
			fragmentMassTableLayout.RowCount = 2
			fragmentMassTableLayout.Dock = dockStyle.Fill
			fragmentMassTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
			fragmentMassTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
			fragmentMassTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
			fragmentMassTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 60)
			fragmentMassTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 40)
			
			fragmentMassLabel = dotNetObject "Label"
			fragmentMassLabel.name = "fragmentMassLabel"
			fragmentMassLabel.text = toUpper " Fragment Mass"
			fragmentMassLabel.Dock = dockStyle.Fill
			fragmentMassLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
			fragmentMassLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
			fragmentMassLabel.font = FontSmall
			fragmentMassLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
			
			fragmentMassNumeric = dotNetObject "NumericUpDown"
			fragmentMassNumeric.name = "fragmentMass"
			fragmentMassNumeric.Dock = dockStyle.Fill
			fragmentMassNumeric.autoSize = true
			fragmentMassNumeric.BackColor = controlColour
			fragmentMassNumeric.DecimalPlaces = 3
			fragmentMassNumeric.Maximum = 1000000.0
			fragmentMassNumeric.Minimum = 0.0
			fragmentMassNumeric.Increment = 0.001
			fragmentMassNumeric.value = group.damagedMass
			
			dotnet.addEventHandler fragmentMassNumeric "Click" dispatchOnMassChanged
			dotnet.addEventHandler fragmentMassNumeric "Leave" dispatchOnMassChanged
			
			fragmentMassTableLayout.Controls.Add fragmentMassLabel 0 0
			fragmentMassTableLayout.Controls.Add fragmentMassNumeric 1 0
			
			deadCheckBox = dotNetObject "CheckBox"
			deadCheckBox.name = "deadCheckBox"
			deadCheckBox.text = toUpper "Disappears When Dead"
			deadCheckBox.Font = FontSmall
			deadCheckBox.Dock = dockStyle.Fill
			deadCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
			deadCheckBox.FlatAppearance.CheckedBackColor = warningColour
			deadCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
			deadCheckBox.Checked = group.disappearsWhenDead
			deadCheckBox.CheckAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleRight
			
			dotnet.addEventHandler deadCheckBox "click" dispatchDeadCheck
			
			groupTableLayout.Controls.Add groupControlsButton 0 0
			groupTableLayout.Controls.Add fragmentMassTableLayout 0 1
-- 			groupTableLayout.Controls.Add groupMassTableLayout 0 2
			groupTableLayout.Controls.Add deadCheckBox 0 2
			
			tableLayout.Controls.Add groupTableLayout 0 (tableLayout.rowCount - 1)
			
			tableLayout.RowCount += 1
			tableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 72)
			
			createGroupControl group tableLayout
		)
	),
	
	fn dispatchMoveForceChanged s e =
	(
		init_RSL_FragTuner.MoveForceChanged s e
	),
	
	fn MoveForceChanged s e =
	(
		local decimal = (decimalConverterClass.Convert s "Value")
		
		currentFragProp.minMoveForce = decimal
	),
	
	fn createTuneControls =
	(
		if masterPanel != undefined then
		(
			masterPanel.Dispose()
		)
		
		masterPanel = dotNetObject "Panel"
		masterPanel.Dock = dockStyle.Fill
		masterPanel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		masterPanel.BackColor = controlColour_dark1
		masterPanel.AutoSize = true
-- 		masterPanel.AutoScroll = true
		
		masterTableLayout = dotNetObject "TableLayoutPanel"
		masterTableLayout.name = "masterTableLayout"
		masterTableLayout.ColumnCount = 1
		masterTableLayout.RowCount = 2
		masterTableLayout.Dock = dockStyle.Fill
		masterTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		masterTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		masterTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		masterTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 72)
-- 		masterTableLayout.AutoSize = true
		masterTableLayout.AutoScroll = true
		
		minMoveForceTableLayout = dotNetObject "TableLayoutPanel"
		minMoveForceTableLayout.ColumnCount = 2
		minMoveForceTableLayout.RowCount = 2
		minMoveForceTableLayout.Dock = dockStyle.Fill
		minMoveForceTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		minMoveForceTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		minMoveForceTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		minMoveForceTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 60)
		minMoveForceTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 40)
		
		minMoveForceLabel = dotNetObject "Label"
		minMoveForceLabel.name = "minMoveForceLabel"
		minMoveForceLabel.text = toUpper " Minimum Move Force"
		minMoveForceLabel.Dock = dockStyle.Fill
		minMoveForceLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		minMoveForceLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		minMoveForceLabel.font = FontSmall
		minMoveForceLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		minMoveForceNumeric = dotNetObject "NumericUpDown"
		minMoveForceNumeric.name = "minMoveForce"
		minMoveForceNumeric.Dock = dockStyle.Fill
		minMoveForceNumeric.autoSize = true
		minMoveForceNumeric.BackColor = controlColour
		
		minMoveForceNumeric.DecimalPlaces = 3
		minMoveForceNumeric.Maximum = 10000.0
		minMoveForceNumeric.Minimum = -1.0
		minMoveForceNumeric.Increment = 0.001
		minMoveForceNumeric.value = (currentFragProp.minMoveForce as float)
		
		dotnet.addEventHandler minMoveForceNumeric "Click" dispatchMoveForceChanged
		dotnet.addEventHandler minMoveForceNumeric "Leave" dispatchMoveForceChanged
		
		minMoveForceTableLayout.Controls.Add minMoveForceLabel 0 0
		minMoveForceTableLayout.Controls.Add minMoveForceNumeric 1 0
		
-- 		CGOffsetTableLayout = dotNetObject "TableLayoutPanel"
-- 		CGOffsetTableLayout.ColumnCount = 1
-- 		CGOffsetTableLayout.RowCount = 7
-- 		CGOffsetTableLayout.Dock = dockStyle.Fill
-- 		CGOffsetTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 		CGOffsetTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
-- 		CGOffsetTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		CGOffsetTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		CGOffsetTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		CGOffsetTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		CGOffsetTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		CGOffsetTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		CGOffsetTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		CGOffsetTableLayout.AutoSize = true
-- 		
-- 		CGControlsButton = dotNetObject "Button"
-- 		CGControlsButton.name = "CGControlsButton"
-- 		CGControlsButton.Font = FontSmall
-- 		CGControlsButton.Text = toUpper "Root CG Offset"
-- 		CGControlsButton.BackColor = controlColour
-- 		CGControlsButton.FlatAppearance.MouseOverBackColor = mouseOverColour
-- 		CGControlsButton.FlatAppearance.CheckedBackColor = warningColour
-- 		CGControlsButton.Dock = dockStyle.fill
-- 		CGControlsButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
-- 		CGControlsButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
-- 		CGControlsButton.AutoSize = true
-- 		CGControlsButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
-- 		CGControlsButton.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
-- 		CGControlsButton.Tag = dotNetMXSValue [1,144]
-- 		
-- 		dotnet.addEventHandler CGControlsButton "Click" dispatchOnRolloutButtonClicked
-- 		
-- 		CGXTableLayout = dotNetObject "TableLayoutPanel"
-- 		CGXTableLayout.ColumnCount = 2
-- 		CGXTableLayout.RowCount = 2
-- 		CGXTableLayout.Dock = dockStyle.Fill
-- 		CGXTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 		CGXTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
-- 		CGXTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		CGXTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
-- 		CGXTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
-- 		CGXTableLayout.AutoSize = true
-- 		
-- 		CGXLabel = dotNetObject "Label"
-- 		CGXLabel.name = "CGXLabel"
-- 		CGXLabel.text = toUpper " Unbroken Offset X"
-- 		CGXLabel.autoSize = true
-- 		CGXLabel.Dock = dockStyle.Fill
-- 		CGXLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
-- 		CGXLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 		CGXLabel.font = FontSmall
-- 		CGXLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
-- 		
-- 		CGXNumeric = dotNetObject "NumericUpDown"
-- 		CGXNumeric.name = "unbrokenCGOffsetX"
-- 		CGXNumeric.Dock = dockStyle.Fill
-- 		CGXNumeric.autoSize = true
-- 		CGXNumeric.BackColor = controlColour
-- 		CGXNumeric.value = 0.0
-- 		CGXNumeric.DecimalPlaces = 3
-- 		CGXNumeric.Maximum = 100.0
-- 		CGXNumeric.Minimum = -100.0
-- 		CGXNumeric.Increment = 0.1
-- 		
-- 		CGXTableLayout.Controls.Add CGXLabel 0 0
-- 		CGXTableLayout.Controls.Add CGXNumeric 1 0
-- 		
-- 		CGYTableLayout = dotNetObject "TableLayoutPanel"
-- 		CGYTableLayout.ColumnCount = 2
-- 		CGYTableLayout.RowCount = 2
-- 		CGYTableLayout.Dock = dockStyle.Fill
-- 		CGYTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 		CGYTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
-- 		CGYTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		CGYTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
-- 		CGYTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
-- 		CGYTableLayout.AutoSize = true
-- 		
-- 		CGYLabel = dotNetObject "Label"
-- 		CGYLabel.name = "CGYLabel"
-- 		CGYLabel.text = toUpper " Unbroken Offset Y"
-- 		CGYLabel.autoSize = true
-- 		CGYLabel.Dock = dockStyle.Fill
-- 		CGYLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
-- 		CGYLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 		CGYLabel.font = FontSmall
-- 		CGYLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
-- 		
-- 		CGYNumeric = dotNetObject "NumericUpDown"
-- 		CGYNumeric.name = "unbrokenCGOffsetY"
-- 		CGYNumeric.Dock = dockStyle.Fill
-- 		CGYNumeric.autoSize = true
-- 		CGYNumeric.BackColor = controlColour
-- 		CGYNumeric.value = 0.0
-- 		CGYNumeric.DecimalPlaces = 3
-- 		CGYNumeric.Maximum = 100.0
-- 		CGYNumeric.Minimum = -100.0
-- 		CGYNumeric.Increment = 0.1
-- 		
-- 		CGYTableLayout.Controls.Add CGYLabel 0 0
-- 		CGYTableLayout.Controls.Add CGYNumeric 1 0
-- 		
-- 		CGZTableLayout = dotNetObject "TableLayoutPanel"
-- 		CGZTableLayout.ColumnCount = 2
-- 		CGZTableLayout.RowCount = 2
-- 		CGZTableLayout.Dock = dockStyle.Fill
-- 		CGZTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 		CGZTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
-- 		CGZTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		CGZTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
-- 		CGZTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
-- 		CGZTableLayout.AutoSize = true
-- 		
-- 		CGZLabel = dotNetObject "Label"
-- 		CGZLabel.name = "CGZLabel"
-- 		CGZLabel.text = toUpper " Unbroken Offset Z"
-- 		CGZLabel.autoSize = true
-- 		CGZLabel.Dock = dockStyle.Fill
-- 		CGZLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
-- 		CGZLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 		CGZLabel.font = FontSmall
-- 		CGZLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
-- 		
-- 		CGZNumeric = dotNetObject "NumericUpDown"
-- 		CGZNumeric.name = "unbrokenCGOffsetZ"
-- 		CGZNumeric.Dock = dockStyle.Fill
-- 		CGZNumeric.autoSize = true
-- 		CGZNumeric.BackColor = controlColour
-- 		CGZNumeric.value = 0.0
-- 		CGZNumeric.DecimalPlaces = 3
-- 		CGZNumeric.Maximum = 100.0
-- 		CGZNumeric.Minimum = -100.0
-- 		CGZNumeric.Increment = 0.1
-- 		
-- 		CGZTableLayout.Controls.Add CGZLabel 0 0
-- 		CGZTableLayout.Controls.Add CGZNumeric 1 0
-- 		
-- 		CGElastTableLayout = dotNetObject "TableLayoutPanel"
-- 		CGElastTableLayout.ColumnCount = 2
-- 		CGElastTableLayout.RowCount = 2
-- 		CGElastTableLayout.Dock = dockStyle.Fill
-- 		CGElastTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 		CGElastTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
-- 		CGElastTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		CGElastTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
-- 		CGElastTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
-- 		CGElastTableLayout.AutoSize = true
-- 		
-- 		CGElastLabel = dotNetObject "Label"
-- 		CGElastLabel.name = "CGElastLabel"
-- 		CGElastLabel.text = toUpper " Unbroken Elasticity"
-- 		CGElastLabel.autoSize = true
-- 		CGElastLabel.Dock = dockStyle.Fill
-- 		CGElastLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
-- 		CGElastLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 		CGElastLabel.font = FontSmall
-- 		CGElastLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
-- 		
-- 		CGElastNumeric = dotNetObject "NumericUpDown"
-- 		CGElastNumeric.name = "unbrokenElasticity"
-- 		CGElastNumeric.Dock = dockStyle.Fill
-- 		CGElastNumeric.autoSize = true
-- 		CGElastNumeric.BackColor = controlColour
-- 		CGElastNumeric.value = 0.0
-- 		CGElastNumeric.DecimalPlaces = 3
-- 		CGElastNumeric.Maximum = 100.0
-- 		CGElastNumeric.Minimum = -100.0
-- 		CGElastNumeric.Increment = 0.1
-- 		
-- 		CGElastTableLayout.Controls.Add CGElastLabel 0 0
-- 		CGElastTableLayout.Controls.Add CGElastNumeric 1 0
-- 		
-- 		CGBuoyTableLayout = dotNetObject "TableLayoutPanel"
-- 		CGBuoyTableLayout.ColumnCount = 2
-- 		CGBuoyTableLayout.RowCount = 2
-- 		CGBuoyTableLayout.Dock = dockStyle.Fill
-- 		CGBuoyTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 		CGBuoyTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
-- 		CGBuoyTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		CGBuoyTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
-- 		CGBuoyTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
-- 		CGBuoyTableLayout.AutoSize = true
-- 		
-- 		CGBuoyLabel = dotNetObject "Label"
-- 		CGBuoyLabel.name = "CGBuoyLabel"
-- 		CGBuoyLabel.text = toUpper " Buoyancy Factor"
-- 		CGBuoyLabel.autoSize = true
-- 		CGBuoyLabel.Dock = dockStyle.Fill
-- 		CGBuoyLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
-- 		CGBuoyLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 		CGBuoyLabel.font = FontSmall
-- 		CGBuoyLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
-- 		
-- 		CGBuoyNumeric = dotNetObject "NumericUpDown"
-- 		CGBuoyNumeric.name = "buoyancyFactor"
-- 		CGBuoyNumeric.Dock = dockStyle.Fill
-- 		CGBuoyNumeric.autoSize = true
-- 		CGBuoyNumeric.BackColor = controlColour
-- 		CGBuoyNumeric.value = 0.0
-- 		CGBuoyNumeric.DecimalPlaces = 3
-- 		CGBuoyNumeric.Maximum = 100.0
-- 		CGBuoyNumeric.Minimum = -100.0
-- 		CGBuoyNumeric.Increment = 0.1
-- 		
-- 		CGBuoyTableLayout.Controls.Add CGBuoyLabel 0 0
-- 		CGBuoyTableLayout.Controls.Add CGBuoyNumeric 1 0
-- 		
-- 		CGBISFTableLayout = dotNetObject "TableLayoutPanel"
-- 		CGBISFTableLayout.ColumnCount = 2
-- 		CGBISFTableLayout.RowCount = 2
-- 		CGBISFTableLayout.Dock = dockStyle.Fill
-- 		CGBISFTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 		CGBISFTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
-- 		CGBISFTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		CGBISFTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
-- 		CGBISFTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
-- 		CGBISFTableLayout.AutoSize = true
-- 		
-- 		CGBISFLabel = dotNetObject "Label"
-- 		CGBISFLabel.name = "CGBISFLabel"
-- 		CGBISFLabel.text = toUpper " BIS Flags"
-- 		CGBISFLabel.autoSize = true
-- 		CGBISFLabel.Dock = dockStyle.Fill
-- 		CGBISFLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
-- 		CGBISFLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 		CGBISFLabel.font = FontSmall
-- 		CGBISFLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
-- 		
-- 		CGBISFNumeric = dotNetObject "NumericUpDown"
-- 		CGBISFNumeric.name = "breakImpulseSourceTypeFlags"
-- 		CGBISFNumeric.Dock = dockStyle.Fill
-- 		CGBISFNumeric.autoSize = true
-- 		CGBISFNumeric.BackColor = controlColour
-- 		CGBISFNumeric.value = 0.0
-- 		CGBISFNumeric.DecimalPlaces = 3
-- 		CGBISFNumeric.Maximum = 100.0
-- 		CGBISFNumeric.Minimum = -100.0
-- 		CGBISFNumeric.Increment = 0.1
-- 		
-- 		CGBISFTableLayout.Controls.Add CGBISFLabel 0 0
-- 		CGBISFTableLayout.Controls.Add CGBISFNumeric 1 0		
-- 		
-- 		CGOffsetTableLayout.Controls.Add CGControlsButton 0 0
-- 		CGOffsetTableLayout.Controls.Add CGXTableLayout 0 1
-- 		CGOffsetTableLayout.Controls.Add CGYTableLayout 0 2
-- 		CGOffsetTableLayout.Controls.Add CGZTableLayout 0 3
-- 		CGOffsetTableLayout.Controls.Add CGElastTableLayout 0 4
-- 		CGOffsetTableLayout.Controls.Add CGBuoyTableLayout 0 5
-- 		CGOffsetTableLayout.Controls.Add CGBISFTableLayout 0 6
-- 		
-- 		DampingTableLayout = dotNetObject "TableLayoutPanel"
-- 		DampingTableLayout.ColumnCount = 1
-- 		DampingTableLayout.RowCount = 6
-- 		DampingTableLayout.Dock = dockStyle.Fill
-- 		DampingTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 		DampingTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
-- 		DampingTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		DampingTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		DampingTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		DampingTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		DampingTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		DampingTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
-- 		DampingTableLayout.AutoSize = true
-- 		
-- 		DampingButton = dotNetObject "Button"
-- 		DampingButton.name = "DampingButton"
-- 		DampingButton.Font = FontSmall
-- 		DampingButton.Text = toUpper "Damping"
-- 		DampingButton.BackColor = controlColour
-- 		DampingButton.FlatAppearance.MouseOverBackColor = mouseOverColour
-- 		DampingButton.FlatAppearance.CheckedBackColor = warningColour
-- 		DampingButton.Dock = dockStyle.fill
-- 		DampingButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
-- 		DampingButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
-- 		DampingButton.AutoSize = true
-- 		DampingButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
-- 		DampingButton.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
-- 		DampingButton.Tag = dotNetMXSValue [2,144]
-- 		
-- 		dotnet.addEventHandler DampingButton "Click" dispatchOnRolloutButtonClicked
-- 		
-- 		DampingTableLayout.controls.Add DampingButton 0 0
		
		masterTableLayout.controls.Add minMoveForceTableLayout 0 0
-- 		masterTableLayout.controls.Add CGOffsetTableLayout 0 1
-- 		masterTableLayout.controls.Add DampingTableLayout 0 2
		
		createGroupControl currentFragProp masterTableLayout
		
		masterPanel.Controls.Add masterTableLayout
		mainTableLayout.Controls.Add masterPanel 0 2
	),
	
	fn dispatchOnSelectFragPropFormClosing s e =
	(
		init_RSL_FragTuner.SelectFragPropFormClosing s e
	),
	
	fn SelectFragPropFormClosing s e =
	(
		FragTunerForm.enabled = true
		
		if currentFragProp == undefined then
		(
			if masterPanel != undefined then
			(
				masterPanel.Dispose()
				
				pickProp.Text = toUpper "Pick Fragment Prop..."
			)
		)
	),
	
	fn dispatchFragPropListViewClick s e =
	(
		init_RSL_FragTuner.FragPropListViewClick s e
	),
	
	fn FragPropListViewClick s e =
	(
		if s.selectedItems.Count == 1 then
		(
			select s.selectedItems.Item[0].Tag.Value
			
			validChildrenArray = #()
			generateChildrenArray s.selectedItems.Item[0].Tag.Value
			
			selectMore validChildrenArray
			
			max zoomext sel
		)
	),
	
	fn dispatchFragPropListViewDoubleClick s e =
	(
		init_RSL_FragTuner.FragPropListViewDoubleClick s e
	),
	
	fn FragPropListViewDoubleClick s e =
	(
		if s.SelectedItems.count == 1 then
		(
			pickProp.Text = toUpper s.SelectedItems.Item[0].text
			
			currentFragProp = readTuneFile s.SelectedItems.Item[0].Tag.Value
			
			if currentFragProp == undefined then
			(
				print ("Tune file not found for " + (substituteString s.SelectedItems.Item[0].Tag.Value.name "_frag_" ""))
				currentFragProp = createFragPropStruct s.SelectedItems.Item[0].Tag.Value
			)
			
-- 			writeTuneFile currentFragProp
			
			selectFragPropForm.Close()
			
			createTuneControls()
		)
	),
	
	fn createPropListForm =
	(
		FragTunerForm.enabled = false
		
		currentFragProp = undefined
		generatePropArray()
		
		selectFragPropForm = dotNetObject "MaxCustomControls.MaxForm"
		selectFragPropForm.Size = dotNetObject "System.Drawing.Size" 256 FragTunerForm.height
		selectFragPropForm.MinimumSize = dotNetObject "System.Drawing.Size" 256 FragTunerForm.height
		selectFragPropForm.FormBorderStyle = formBorderStyle.SizableToolWindow --FixedToolWindow --Sizable
		selectFragPropForm.Name = "selectFragPropForm"
		selectFragPropForm.Text = " Fragment Props..."
		selectFragPropForm.ShowInTaskbar = False
		selectFragPropForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		
		local xLoc = (FragTunerForm.location.x - selectFragPropForm.width)
		
		if xLoc < 0 then
		(
			xLoc = (FragTunerForm.location.x + FragTunerForm.width)
		)
		
		local yLoc = FragTunerForm.location.y
		
		if yLoc < 0 then
		(
			yLoc = 0
		)
		
		selectFragPropForm.location = dotNetObject "System.Drawing.Point" xLoc yLoc
		
		dotnet.addEventHandler selectFragPropForm "FormClosing" dispatchOnselectFragPropFormClosing
		
		FragPropListView = dotNetObject "ListView"
		FragPropListView.Dock = dockStyle.Fill
		FragPropListView.BackColor = controlColour_dark1
		FragPropListView.Font = FontMedium
		FragPropListView.MultiSelect = false
		
		initListView FragPropListView #("Name", "Children")
		populateListView FragPropListView fragPropArray
		
		dotnet.addEventHandler FragPropListView "SelectedIndexChanged" dispatchFragPropListViewClick
		dotnet.addEventHandler FragPropListView "DoubleClick" dispatchFragPropListViewDoubleClick
		
		selectFragPropForm.Controls.Add FragPropListView
		
		selectFragPropForm.ShowModeless()
		
		selectFragPropForm
	),
	
	fn dispatchOnFormClosing s e =
	(
		init_RSL_FragTuner.onFormClosing s e
	),
	
	fn onFormClosing s e =
	(
		try (selectFragPropForm.Close()) catch()
		writeLocalConfigINI()
	),
	
	fn dispatchOnHelpButtonClicked s e =
	(
		init_RSL_FragTuner.helpButtonClicked s e
	),
	
	fn helpButtonClicked s e =
	(
		shellLaunch helpLink ""
	),
	
	fn dispatchOnPickPropClicked s e =
	(
		init_RSL_FragTuner.pickPropClicked s e
	),
	
	fn pickPropClicked s e =
	(
		createPropListForm()
	),
	
	fn dispatchOnSetMassButtonClicked s e =
	(
		init_RSL_FragTuner.SetMassButtonClicked s e
	),
	
	fn SetMassButtonClicked s e =
	(
		if currentFragProp == undefined then
		(
			generatePropArray()
			
			for entry in fragPropArray do
			(
				currentFragProp = readTuneFile entry
				
				if currentFragProp == undefined then
				(
					format "Creating new struct for %\n" entry.name
					currentFragProp = createFragPropStruct entry
				)
				
				autoSetMass currentFragProp
				
				writeTuneFile currentFragProp
			)
		)
		else
		(
			autoSetMass currentFragProp
			
			createTuneControls()
		)
	),
	
	fn dispatchOnSaveTuneFileClicked s e =
	(
		init_RSL_FragTuner.SaveTuneFileClicked s e
	),
	
	fn SaveTuneFileClicked s e =
	(
		writeTuneFile currentFragProp
	),
	
	fn createForm = 
	(
		clearListener()
		
		FragTunerForm = dotNetObject "MaxCustomControls.MaxForm"
		FragTunerForm.Size = dotNetObject "System.Drawing.Size" 256 256
		FragTunerForm.MinimumSize = dotNetObject "System.Drawing.Size" 256 256
		FragTunerForm.FormBorderStyle = formBorderStyle.SizableToolWindow --FixedToolWindow --SizableToolWindow
		FragTunerForm.Name = "FragTunerForm"
		FragTunerForm.Text = (" R* Fragment Tuner")
		FragTunerForm.ShowInTaskbar = False
		FragTunerForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		
		dotnet.addEventHandler FragTunerForm "FormClosing" dispatchOnFormClosing
		
		mainTableLayout = dotNetObject "TableLayoutPanel"
		mainTableLayout.ColumnCount = 1
		mainTableLayout.RowCount = 4
		mainTableLayout.Dock = dockStyle.Fill
		mainTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		mainTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.percent 5)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.AutoSize = true
		
		helpButton = dotNetObject "Button"
		helpButton.name = "helpButton"
		helpButton.Font = FontSmall
		helpButton.Text = toUpper "Help"
		helpButton.BackColor = controlColour
		helpButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		helpButton.FlatAppearance.CheckedBackColor = warningColour
		helpButton.Dock = dockStyle.fill
		helpButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		helpButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		helpButton.AutoSize = true
		helpButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		helpButton.Tag = dotNetMXSValue objectStruct
		
		dotnet.addEventHandler helpButton "Click" dispatchOnHelpButtonClicked
		
		pickProp = dotNetObject "Button"
		pickProp.name = "pickProp"
		pickProp.Font = FontSmall
		pickProp.Text = toUpper "Pick Fragment Prop..."
		pickProp.BackColor = controlColour
		pickProp.FlatAppearance.MouseOverBackColor = mouseOverColour
		pickProp.FlatAppearance.CheckedBackColor = warningColour
		pickProp.Dock = dockStyle.fill
		pickProp.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		pickProp.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		pickProp.AutoSize = true
		pickProp.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		pickProp.Tag = dotNetMXSValue objectStruct
		
		dotnet.addEventHandler pickProp "Click" dispatchOnPickPropClicked
		
		SetMassButton = dotNetObject "Button"
		SetMassButton.name = "SetMassButton"
		SetMassButton.Font = FontSmall
		SetMassButton.Text = toUpper "Auto Set Mass"
		SetMassButton.BackColor = controlColour
		SetMassButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		SetMassButton.FlatAppearance.CheckedBackColor = warningColour
		SetMassButton.Dock = dockStyle.fill
		SetMassButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		SetMassButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		SetMassButton.AutoSize = true
		SetMassButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		SetMassButton.Tag = dotNetMXSValue objectStruct
		
		dotnet.addEventHandler SetMassButton "Click" dispatchOnSetMassButtonClicked
		
		saveTuneFile = dotNetObject "Button"
		saveTuneFile.name = "saveTuneFile"
		saveTuneFile.Font = FontSmall
		saveTuneFile.Text = toUpper "Save Tune File"
		saveTuneFile.BackColor = controlColour
		saveTuneFile.FlatAppearance.MouseOverBackColor = mouseOverColour
		saveTuneFile.FlatAppearance.CheckedBackColor = warningColour
		saveTuneFile.Dock = dockStyle.fill
		saveTuneFile.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		saveTuneFile.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		saveTuneFile.AutoSize = true
		saveTuneFile.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		saveTuneFile.Tag = dotNetMXSValue objectStruct
		
		dotnet.addEventHandler saveTuneFile "Click" dispatchOnSaveTuneFileClicked
		
		mainTableLayout.Controls.Add helpButton 0 0
		mainTableLayout.Controls.Add pickProp 0 1
		mainTableLayout.Controls.Add SetMassButton 0 3
		mainTableLayout.Controls.Add saveTuneFile 0 4
		
		FragTunerForm.Controls.Add mainTableLayout
		
		readLocalConfigINI()
		readMaterialsDatFile()
		
		FragTunerForm.ShowModeless()
		
		FragTunerForm
	)
)

if FragTuner_Form != undefined then
(
	FragTuner_Form.Close()
	
	try (selectFragPropForm.Close()) catch()
)

init_RSL_FragTuner = RSL_FragTuner()

FragTuner_Form = init_RSL_FragTuner.createForm()