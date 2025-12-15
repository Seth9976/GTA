
global init_RSL_SceneCleanerOps

struct RSL_dirtyObject
(
	object,
	name,
	options = #(),
	action = "DELETE",
	proxy = false,
	bones = #()
)

-- fileIn (scriptsPath + "Payne\\Utils\\RSL_ImageUtils.ms")
fileIn (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\Pipeline\\RSL_LevelConfig.ms")

struct RSL_SceneCleanerOps
(
	helpLink = "https://mp.rockstargames.com/index.php/Scene_Cleaner",
	localConfigINI = RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\helpers\\SceneCleaner.ini",
	
	indexNoIPL = getAttrIndex "Gta Object" "Dont Add To IPL",
	indexNoExport = getAttrIndex "Gta Object" "Dont Export",
	indexFragProxy = getAttrIndex "Gta Object" "Is FragProxy",
	
	validClasses = #(Constraint, Standing),
	
	dirtyFrags = #(),
	dirtyCollision = #(),
	dirtyClassObjects = #(),
	dirtyUnused = #(),
	dirtyLights = #(),
	
	distanceToLight = 9999999,
	nearestToLight,
	
	processCount = 0,
	
	cleanedCount = 0,
	ignoredCount = 0,
	
	namesInImages = #(),
	namesInIPLsAndIDEs = #(),
	unusedLayer = LayerManager.getLayerFromName "--=-=-= Unused Objects =-=-=--",
	
	collisionName = dotNetObject (dotNetClass "System.Text.RegularExpressions.Regex") ("(.+)-"),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= dotNet control variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	SceneCleanerForm,
	mainTableLayout,
	
	fragsCheckBox,collisionCheckBox,InvalidClassCheckBox,unusedCheckBox,lightCheckBox,
	
	fragReportLabel,collisionReportLabel,classReportLabel,unusedReportLabel,lightReportLabel,
	fragListTableLayout,collisionListTableLayout,classListTableLayout,unusedListTableLayout,lightListTableLayout,
	
	processForm,progress1,
	
	reportForm,
	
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
			
			SceneCleanerForm.location.x = formPosition.x
			SceneCleanerForm.location.y = formPosition.y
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
		
		setINISetting localConfigINI "Main" "Position" ([SceneCleanerForm.location.x,SceneCleanerForm.location.y] as string)
	),
	
	fn gatherNamesFromIpl ipl =
	(
		local result = #()
		local dataStream = openFile ipl
		
		skipToString dataStream "inst"
		skipToNextLine dataStream
		
		local line = readDelimitedString ((readLine dataStream) as stringStream) ","
		
		while line != "end" do
		(
			append result (toLower line)
			line = readDelimitedString ((readLine dataStream) as stringStream) ","
		)
		
		close dataStream
		result
	),
	
	fn gatherNamesFromIde ide =
	(
		local result = #()
		local dataStream = openFile ide
		
		skipToString dataStream "objs"
		skipToNextLine dataStream
		
		local line = readDelimitedString ((readLine dataStream) as stringStream) ","
		
		while line != "end" do
		(
			append result (toLower line)
			line = readDelimitedString ((readLine dataStream) as stringStream) ","
		)
		
		skipToString dataStream "mlo"
		skipToNextLine dataStream
		
		local isEnd = (readline dataStream) == "end"
		
		if not isEnd then
		(
			skipToNextLine dataStream
			
			local line = substituteString (readDelimitedString ((readLine dataStream) as stringStream) ",") "\t" ""
			
			while line != "mloroomstart" do
			(
				append result (toLower line)
				line = substituteString (readDelimitedString ((readLine dataStream) as stringStream) ",") "\t" ""
			)
		)
		
		close dataStream
		result
	),
	
	fn processIPL =
	(
		local levelPath = (project.independent +"\\levels\\" + levelConfig.level)
		
		local directoryArray = #(levelPath + "\\")
		
		directoryArray += getDirectories (levelPath + "\\*")
		
		local iplArray = #()
		local ideArray = #()
		local imgArray = #()
		
		for directory in directoryArray do
		(
			iplArray += getFiles (directory + "*.ipl")
			ideArray += getFiles ((project.independent +"\\levels\\" + levelConfig.level + "\\interiors\\") + "*.ide")
			imgArray += getFiles (directory + "*.img")
		)
		
		namesInIPLsAndIDEs = #()
		
		for ipl in iplArray do
		(
			namesInIPLsAndIDEs += gatherNamesFromIpl ipl
		)
		
		for ide in ideArray do
		(
			namesInIPLsAndIDEs += gatherNamesFromIde ide
		)
		
		local tempDirectory = ("c:\\tempIPL\\" + (pathConfig.stripPathToLeaf levelPath) + "\\")
		
		makeDir tempDirectory
		
		for image in imgArray do
		(
			HiddenDOSCommand ("del" + tempDirectory + "*.ipl") startpath:"c:\\"
			
			filename = "ragebuilder_0327.exe"
			arguments = (rsConfig.toolsbin + "\\bin\\script\\ExtractIPL.rbs -input " + image + " -output " + tempDirectory)
			
			HiddenDOSCommand (filename +" "+ arguments) startpath:(rsConfig.toolsbin + "\\bin\\")
			
			iplArray = (getFiles (tempDirectory + "*.ipl"))
			
			for ipl in iplArray do
			(
				namesInIPLsAndIDEs += gatherNamesFromIpl ipl
			)
		)
		
		namesInIPLsAndIDEs = makeUniqueArray namesInIPLsAndIDEs
	),
	
	fn checkFrag object =
	(
		local isFrag = matchPattern object.name pattern:"*_frag_"
		
		if isFrag then
		(
			local proxyName = substituteString object.name "_frag_" ""
			local proxy = getNodeByname proxyName exact:true
			
			if proxy != undefined then
			(
				local dontAddToIPL = getAttr proxy indexNoIPL
				local dontExport = getAttr proxy indexNoExport
				
				if not dontAddToIPL and not dontExport then
				(
					append dirtyFrags (RSL_dirtyObject object:object name:object.name)
				)
			)
		)
	),

	fn checkCollision object =
	(
		if object.parent == undefined then
		(
			append dirtyCollision (RSL_dirtyObject object:object name:object.name)
		)
	),
	
	fn checkClass object =
	(
		if (getAttrClass object) == undefined and (findItem validClasses (classOf object)) == 0  then
		(
			appendIfUnique dirtyClassObjects (RSL_dirtyObject object:object name:object.name)
		)
	),
	
	fn checkForSkinDependents object =
	(
		local result = false
		local dependents = refs.dependents object
		
		for item in dependents do
		(
			if classOf item == skin then
			(
				result = true
			)
		)
		
		result
	),
	
	fn checkUnused object =
	(
		local objectName = object.name
		if (classOf object) == XrefObject then
		(
			objectName = object.ObjectName
		)
		
		local lowDetail = matchPattern objectName pattern:"*_L"
		local fragProxy = (getNodeByName (objectName + "_frag_")) != undefined
		local isbone = checkForSkinDependents object
		
		if object.parent == undefined and (getAttrClass object) ==  "Gta Object" and not lowDetail and not fragProxy and not isbone then
		(
			local searchName = toLower (substituteString objectName "_frag_" "")
			local index = findItem namesInIPLsAndIDEs searchName
			
			local skinModifier
			for modifier in object.modifiers do
			(
				if classOf modifier == skin then
				(
					skinModifier = modifier
				)
			)
			
			local bones = #()
			
			if skinModifier != undefined then
			(
-- 				local boneCount = skinOps.GetNumberBones skinModifier
-- 				
-- 				select object
-- 				
-- 				for i = 1 to boneCount do
-- 				(
-- 					local boneName = skinOps.GetBoneName skinModifier i 0
-- 					local boneNode = getNodeByName boneName exact:true
-- 					
-- 					if boneNode != undefined then
-- 					(
-- 						appendIfUnique bones sceneObject
-- 					)
-- 				)
				
				for sceneObject in objects do
				(
					local dependents = refs.dependents sceneObject
					
					for item in dependents do
					(
						if item == skinModifier then
						(
							appendIfUnique bones sceneObject
						)
					)
				)
			)
			
			if index == 0 then
			(
				append dirtyUnused (RSL_dirtyObject object:object name:object.name proxy:true bones:bones)
			)
		)
	),
	
	fn checkLight light =
	(
		local lightParent = (light.parent == undefined)
		
		if lightParent then
		(
			append dirtyLights (RSL_dirtyObject object:light name:light.name)
		)
	),
	
	mapped fn processObjects object frag collision class unused lightCheck =
	(
		processCount += 1
		
		processForm.Text = "Processing: " + object.name
		progress1.Value = (100.0 * processCount/objects.count)
		
		if frag then
		(
			checkFrag object 
		)
		
		if collision and (getAttrClass object) == "Gta Collision" then
		(
			checkCollision object
		)
		
		if class then
		(
			checkClass object
		)
		
		if unused then
		(
			checkUnused object
		)
		
		if lightCheck and (superClassOf object) == light then
		(
			checkLight object
		)
	),
	
	mapped fn checkOption control text =
	(
		control.Checked = (control.Text == text)
	),
	
	fn gatherChildren object &array =
	(
		array += object.children
		
		for child in object.children do
		(
			gatherChildren child &array
		)
	),
	
	mapped fn nearestValidObjectToCollision object against &nearest =
	(
		if (getAttrClass object) == "Gta Object" and (classOf object) != XrefObject then
		(
			if (distance object.pos against.pos) < 0.1 then
			(
				nearest[1] = object
			)
		)
	),
	
	mapped fn nearestValidObjectToLight object light =
	(
		local isGta = (getAttrClass object) == "Gta Object"
		local notXref = (classOf object) != XrefObject
		
		if isGta and notXref then
		(
			if light.pos.x < object.max.x and light.pos.x > object.min.x \
				and light.pos.y < object.max.y and light.pos.y > object.min.y \
				and light.pos.z < object.max.z and light.pos.z > object.min.z then
			(
				local upRay = ray light.pos [0,0,1]
				local downRay = ray light.pos [0,0,-1]
				
				local leftRay = ray light.pos [1,0,0]
				local rightRay = ray light.pos [-1,0,0]
				
				local forwardRay = ray light.pos [0,1,0]
				local backwardRay = ray light.pos [0,-1,0]
				
				local rayArray = #(upRay,downRay,leftRay,rightRay,forwardRay,backwardRay)
				local nearestRayHit = 9999999999
				
				for ray in rayArray do
				(
					local hit = intersectRay object ray
					
					if hit != undefined then
					(
						local hitDistance = distance hit.pos light.pos
						
						if hitDistance < nearestRayHit then
						(
							nearestRayHit = hitDistance
						)
					)
				)
				
				if nearestRayHit == 9999999999 then
				(
					nearestRayHit = distance object.center light.center
				)
				
				if nearestRayHit < distanceToLight then
				(
					distanceToLight = nearestRayHit
					nearestToLight = object
				)
			)
		)
	),
	
	mapped fn cleanObject dirtyObject =
	(
		case dirtyObject.action of
		(
			default:
			(
				ignoredCount += 1
-- 				print dirtyObject.action
			)
			"IGNORE":
			(
				ignoredCount += 1
			)
			"DELETE":
			(
				if (isValidNode dirtyObject.object) then
				(
					cleanedCount += 1
					
					local deleteArray = #(dirtyObject.Object)
					gatherChildren dirtyObject.Object &deleteArray
					
					if dirtyObject.proxy then
					(
						local proxy = getNodeByName (substituteString dirtyObject.Object.name "_frag_" "")
						
						if proxy != undefined then
						(
							append deleteArray proxy
						)
					)
					
					if dirtyObject.bones.count > 0 then
					(
						deleteArray += dirtyObject.bones
					)
					
					try (delete deleteArray) catch()
				)
			)
			"FIX PROXY":
			(
				if (isValidNode dirtyObject.object) then
				(
					cleanedCount += 1
					
					local proxyName = substituteString dirtyObject.object.name "_frag_" ""
					local proxy = getNodeByname proxyName exact:true
					
					setAttr proxy indexNoIPL true
					setAttr proxy indexNoExport true
					setAttr proxy indexFragProxy true
				)
			)
			"REPARENT":
			(
				if (isValidNode dirtyObject.object) then
				(
					cleanedCount += 1
					
					if (superClassOf dirtyObject.object) == light then
					(
						distanceToLight = 9999999999
						nearestToLight = undefined
						
						nearestValidObjectToLight objects dirtyObject.object
						
						dirtyObject.object.parent = nearestToLight
					)
					else
					(
						local collisionParent = getNodeByName (collisionName.Match dirtyObject.Object.name).Groups.Item[1].Value exact:true
						local nearest = #(undefined)
						
						nearestValidObjectToCollision objects dirtyObject.Object &nearest 
						
						if collisionParent != undefined and nearest[1] == collisionParent then
						(
							dirtyObject.Object.Parent = collisionParent
						)
						else
						(
							if nearest[1] != undefined then
							(
								dirtyObject.Object.Parent = nearest[1]
							)
							else
							(
								try (delete dirtyObject.Object) catch()
							)
						)
					)
				)
			)
			"LAYER":
			(
				if (isValidNode dirtyObject.object) then
				(
					cleanedCount += 1
					
					local unusedArray = #(dirtyObject.Object)
					gatherChildren dirtyObject.Object &unusedArray
					
					if dirtyObject.proxy then
					(
						local proxy = getNodeByName (substituteString dirtyObject.Object.name "_frag_" "")
						
						if proxy != undefined then
						(
							append unusedArray proxy
						)
					)
					
					if dirtyObject.bones.count > 0 then
					(
						unusedArray += dirtyObject.bones
					)
					
					for object in unusedArray do
					(
						unusedLayer.addnode object
					)
				)
			)
		)
	),
	
	mapped fn nameToList name =
	(
		appendIfUnique namesInImages name[1]
	),
	
	fn findByName name array =
	(
		local result = 0
		
		for i = 1 to array.count do
		(
			local item  = array[i]
			local match = matchPattern item.name pattern:name
			
			if match then
			(
				result = i
			)
		)
		
		result
	),
	
	fn cleanSingleError tableLayout array =
	(
		local names = #()
		
		for i = 0 to tableLayout.RowCount - 1 do
		(
			local okToDelete = false
			local itemName = (tableLayout.GetControlFromPosition 0 i)
			
			if itemName != undefined then
			(
				local controlArray = #(itemName)
				
				for j = 1 to tableLayout.ColumnCount - 1 do
				(
					local checkControl = tableLayout.GetControlFromPosition j i
					append controlArray checkControl
					
					if checkControl.checked then
					(
						okToDelete = true
					)
				)
				
				if okToDelete then
				(
					append names (substituteString controlArray[1].text " " "")
					
					for item in controlArray do
					(
						tableLayout.Controls.Remove item
					)
					
					tableLayout.RowStyles.Item[i].height = 0
				)
			)
		)
		
		cleanObject array
		
		for name in names do
		(
			local index = (findByName name array)
			
			if index > 0 then
			(
				deleteItem array index
			)
		)
	),
	
	
	
	
	
	
	
	
	fn dispatchOnReportFormClosing s e =
	(
		init_RSL_SceneCleanerOps.reportFormClosing s e
	),
	
	fn reportFormClosing s e =
	(
		SceneCleanerForm.enabled = true
	),
	
	fn dispatchObjectLabelDoubleClicked s e =
	(
		init_RSL_SceneCleanerOps.objectLabelDoubleClicked s e
	),
	
	fn objectLabelDoubleClicked s e =
	(
		try
		(
			select s.Tag.Value.object
			max zoomext sel
		)
		catch()
	),
	
	fn dispatchOptionCheck s e =
	(
		init_RSL_SceneCleanerOps.fragOptionCheck s e
	),
	
	fn fragOptionCheck s e =
	(
		local dirtyObject = s.Tag.Value
		
		if s.checked then
		(
			dirtyObject.action = s.Text 
		)
		else
		(
			dirtyObject.action = "IGNORE"
		)
		
		for option in dirtyObject.options do
		(
			if option.Text != dirtyObject.action then
			(
				option.Checked = false
			)
		)
	),
	
	fn dispatchOnFragProxyOptionClicked s e =
	(
		init_RSL_SceneCleanerOps.fragProxyOptionClicked s e
	),
	
	fn fragProxyOptionClicked s e =
	(
		for dirtyObject in dirtyFrags do
		(
			dirtyObject.action = s.Text
			
			checkOption dirtyObject.Options s.Text
		)
	),
	
	fn dispatchOnCollisionOptionClicked s e =
	(
		init_RSL_SceneCleanerOps.collisionOptionClicked s e
	),
	
	fn collisionOptionClicked s e =
	(
		for dirtyObject in dirtyCollision do
		(
			dirtyObject.action = s.Text
			
			checkOption dirtyObject.Options s.Text
		)
	),
	
	fn dispatchOnClassOptionClicked s e =
	(
		init_RSL_SceneCleanerOps.classOptionClicked s e
	),
	
	fn classOptionClicked s e =
	(
		for dirtyObject in dirtyClassObjects do
		(
			dirtyObject.action = s.Text
			
			checkOption dirtyObject.Options s.Text
		)
	),
	
	fn dispatchOnUnusedOptionClicked s e =
	(
		init_RSL_SceneCleanerOps.unusedOptionClicked s e
	),
	
	fn unusedOptionClicked s e =
	(
		for dirtyObject in dirtyUnused do
		(
			dirtyObject.action = s.Text
			
			checkOption dirtyObject.Options s.Text
		)
	),
	
	fn dispatchOnLightOptionClicked s e =
	(
		init_RSL_SceneCleanerOps.lightOptionClicked s e
	),
	
	fn lightOptionClicked s e =
	(
		for dirtyObject in dirtyLights do
		(
			dirtyObject.action = s.Text
			
			checkOption dirtyObject.Options s.Text
		)
	),
	
	fn dispatchOnCleanSingleClicked s e =
	(
		init_RSL_SceneCleanerOps.cleanSingleClicked s e
	),
	
	fn cleanSingleClicked s e =
	(
		case s.name of
		(
			default:print s.name
			"cleanFragProxyButton":
			(
				cleanSingleError fragListTableLayout dirtyFrags
				
				fragReportLabel.text = toUpper (" Fragment Proxy Errors: " + dirtyFrags.count as string)
			)
			"cleanCollisionButton":
			(
				cleanSingleError collisionListTableLayout dirtyCollision
				
				collisionReportLabel.text = toUpper (" Collision Parent Errors: " + dirtyCollision.count as string)
			)
			"cleanClassButton":
			(
				cleanSingleError classListTableLayout dirtyClassObjects
				
				classReportLabel.text = toUpper (" Invalid Class Errors: " + dirtyClassObjects.count as string)
			)
			"cleanUnusedButton":
			(
				cleanSingleError unusedListTableLayout dirtyUnused
				
				unusedReportLabel.text = toUpper (" Unused Object Errors: " + dirtyUnused.count as string)
			)
			"cleanLightButton":
			(
				cleanSingleError lightListTableLayout dirtyLights
				
				lightReportLabel.text = toUpper (" Un-parented Light Errors: " + dirtyLights.count as string)
			)
		)
	),
	
	fn dispatchOnCleanClicked s e =
	(
		init_RSL_SceneCleanerOps.cleanClicked s e
	),
	
	fn cleanClicked s e =
	(
		cleanedCount = 0
		ignoredCount = 0
		
		cleanObject dirtyFrags
		cleanObject dirtyCollision
		cleanObject dirtyClassObjects
		
		if unusedLayer == undefined then
		(
			unusedLayer = layerManager.newLayer()
			unusedLayer.setname "--=-=-= Unused Objects =-=-=--"
		)
		
		cleanObject dirtyUnused
		cleanObject dirtyLights
		
		messageBox ("Cleaned: " + cleanedCount as string + " Ignored: " + ignoredCount as string) title:"Cleaning Complete..."
		
		reportForm.Close()
	),
	
	fn createReportForm =
	(
		SceneCleanerForm.enabled = false
		
		reportForm = dotNetObject "MaxCustomControls.MaxForm"
		reportForm.Size = dotNetObject "System.Drawing.Size" 512 26
		reportForm.MinimumSize = dotNetObject "System.Drawing.Size" 212 26
		reportForm.FormBorderStyle = formBorderStyle.SizableToolWindow --FixedToolWindow --SizableToolWindow
		reportForm.Name = "reportForm"
		reportForm.Text = (" Report")
		reportForm.ShowInTaskbar = False
		reportForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		
		local xLoc = (SceneCleanerForm.location.x - reportForm.width)
		
		if xLoc < 0 then
		(
			xLoc = (SceneCleanerForm.location.x + SceneCleanerForm.width)
		)
		
		local yLoc = SceneCleanerForm.location.y
		
		if yLoc < 0 then
		(
			yLoc = 0
		)
		
		reportForm.location = dotNetObject "System.Drawing.Point" xLoc yLoc
		
		dotnet.addEventHandler reportForm "FormClosing" dispatchOnReportFormClosing
		
		reportTableLayout = dotNetObject "TableLayoutPanel"
		reportTableLayout.ColumnCount = 3
		reportTableLayout.RowCount = 22
		reportTableLayout.Dock = dockStyle.Fill
		reportTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		reportTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		reportTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 18)
		reportTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 50)
		reportTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 18)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 0)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 0)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 0)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 0)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 0)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 0)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 0)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 0)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 0)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 0)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 0)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 0)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 0)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 0)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 0)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		reportTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 18)
		reportTableLayout.AutoSize = true
		reportTableLayout.AutoScroll = true
		
		fragReportLabel = dotNetObject "Label"
		fragReportLabel.name = "fragReportLabel"
		fragReportLabel.text = toUpper (" Fragment Proxy Errors: " + dirtyFrags.count as string)
		fragReportLabel.autoSize = true
		fragReportLabel.Dock = dockStyle.Fill
		fragReportLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		fragReportLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		fragReportLabel.font = FontSmall
		fragReportLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		fragReportLabel.AutoEllipsis = true
		
		fragReportPanel = dotNetObject "Panel"
		fragReportPanel.Dock = dockStyle.Fill
		fragReportPanel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		fragReportPanel.BackColor = controlColour_dark1
		fragReportPanel.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		fragReportPanel.AutoSize = true
		fragReportPanel.AutoScroll = true
		
		fragListTableLayout = dotNetObject "TableLayoutPanel"
		fragListTableLayout.ColumnCount = 3
		fragListTableLayout.RowCount = dirtyFrags.count + 1
		fragListTableLayout.Dock = dockStyle.Fill
		fragListTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		fragListTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		fragListTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		fragListTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 50)
		fragListTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 25)
		fragListTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 25)
		fragListTableLayout.AutoSize = true
		fragListTableLayout.AutoScroll = true
		
		fragReportPanel.Controls.Add fragListTableLayout
		
		fragOptionButtonsTableLayout = dotNetObject "TableLayoutPanel"
		fragOptionButtonsTableLayout.ColumnCount = 4
		fragOptionButtonsTableLayout.RowCount = 1
		fragOptionButtonsTableLayout.Dock = dockStyle.Fill
		fragOptionButtonsTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		fragOptionButtonsTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		fragOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 50)
		fragOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 16.6667)
		fragOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 16.6667)
		fragOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 16.6667)
		fragOptionButtonsTableLayout.AutoSize = true
		
		deleteFragButton = dotNetObject "Button"
		deleteFragButton.name = "deleteFragButton"
		deleteFragButton.Font = FontSmall
		deleteFragButton.Text = toUpper "Delete"
		deleteFragButton.BackColor = controlColour
		deleteFragButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		deleteFragButton.FlatAppearance.CheckedBackColor = warningColour
		deleteFragButton.Dock = dockStyle.fill
		deleteFragButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		deleteFragButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		deleteFragButton.AutoSize = true
		deleteFragButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler deleteFragButton "Click" dispatchOnFragProxyOptionClicked
		
		fixProxyButton = dotNetObject "Button"
		fixProxyButton.name = "fixProxyButton"
		fixProxyButton.Font = FontSmall
		fixProxyButton.Text = toUpper "Fix Proxy"
		fixProxyButton.BackColor = controlColour
		fixProxyButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		fixProxyButton.FlatAppearance.CheckedBackColor = warningColour
		fixProxyButton.Dock = dockStyle.fill
		fixProxyButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		fixProxyButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		fixProxyButton.AutoSize = true
		fixProxyButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler fixProxyButton "Click" dispatchOnFragProxyOptionClicked
		
		ignoreFragProxyButton = dotNetObject "Button"
		ignoreFragProxyButton.name = "ignoreFragProxyButton"
		ignoreFragProxyButton.Font = FontSmall
		ignoreFragProxyButton.Text = toUpper "Ignore"
		ignoreFragProxyButton.BackColor = controlColour
		ignoreFragProxyButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		ignoreFragProxyButton.FlatAppearance.CheckedBackColor = warningColour
		ignoreFragProxyButton.Dock = dockStyle.fill
		ignoreFragProxyButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		ignoreFragProxyButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		ignoreFragProxyButton.AutoSize = true
		ignoreFragProxyButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler ignoreFragProxyButton "Click" dispatchOnFragProxyOptionClicked
		
		fragOptionButtonsTableLayout.Controls.Add deleteFragButton 1 0
		fragOptionButtonsTableLayout.Controls.Add fixProxyButton 2 0
		fragOptionButtonsTableLayout.Controls.Add ignoreFragProxyButton 3 0
		
		reportTableLayout.Controls.Add fragReportLabel 1 0
		
		if dirtyFrags.count > 0 then
		(
			local height = dirtyFrags.count * 24
			
			if height > 256 then
			(
				height = 256
			)
			
			cleanFragProxyButton = dotNetObject "Button"
			cleanFragProxyButton.name = "cleanFragProxyButton"
			cleanFragProxyButton.Font = FontSmall
			cleanFragProxyButton.Text = toUpper "Clean Fragment Proxy Errors"
			cleanFragProxyButton.BackColor = controlColour
			cleanFragProxyButton.FlatAppearance.MouseOverBackColor = mouseOverColour
			cleanFragProxyButton.FlatAppearance.CheckedBackColor = warningColour
			cleanFragProxyButton.Dock = dockStyle.fill
			cleanFragProxyButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
			cleanFragProxyButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
			cleanFragProxyButton.AutoSize = true
			cleanFragProxyButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
			
			dotnet.addEventHandler cleanFragProxyButton "Click" dispatchOnCleanSingleClicked
			
			reportTableLayout.Controls.Add fragReportPanel 1 1
			reportTableLayout.Controls.Add fragOptionButtonsTableLayout 1 2
			reportTableLayout.Controls.Add cleanFragProxyButton 1 3
			
			reportTableLayout.RowStyles.Item[1].Height = height + 4
			reportTableLayout.RowStyles.Item[2].Height = 24
			reportTableLayout.RowStyles.Item[3].Height = 24
			
			for i = 1 to dirtyFrags.count do
			(
				local fragObject = dirtyFrags[i]
				fragObject.action = "DELETE"
				
				fragListTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
				
				dirtyFragNameLabel = dotNetObject "Label"
				dirtyFragNameLabel.name = ("dirtyFragNameLabel" + i as string)
				dirtyFragNameLabel.text = toUpper (" " + fragObject.object.name)
				dirtyFragNameLabel.autoSize = true
				dirtyFragNameLabel.Dock = dockStyle.Fill
				dirtyFragNameLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
				dirtyFragNameLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
				dirtyFragNameLabel.font = FontSmall
				dirtyFragNameLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
				dirtyFragNameLabel.AutoEllipsis = true
				dirtyFragNameLabel.Tag = dotNetMXSValue fragObject
				
				dotnet.addEventHandler dirtyFragNameLabel "DoubleClick" dispatchObjectLabelDoubleClicked
				
				deleteFragCheckBox = dotNetObject "CheckBox"
				deleteFragCheckBox.name = ("deleteFragCheckBox" + i as string)
				deleteFragCheckBox.text = toUpper "Delete"
				deleteFragCheckBox.Font = FontSmall
				deleteFragCheckBox.Dock = dockStyle.Fill
				deleteFragCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
				deleteFragCheckBox.FlatAppearance.CheckedBackColor = warningColour
				deleteFragCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
				deleteFragCheckBox.Checked = true
				
				dotnet.addEventHandler deleteFragCheckBox "click" dispatchOptionCheck
				
				fixProxyCheckBox = dotNetObject "CheckBox"
				fixProxyCheckBox.name = ("fixProxyCheckBox" + i as string)
				fixProxyCheckBox.text = toUpper "Fix Proxy"
				fixProxyCheckBox.Font = FontSmall
				fixProxyCheckBox.Dock = dockStyle.Fill
				fixProxyCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
				fixProxyCheckBox.FlatAppearance.CheckedBackColor = warningColour
				fixProxyCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
				fixProxyCheckBox.Checked = false
				
				dotnet.addEventHandler fixProxyCheckBox "click" dispatchOptionCheck
				
				deleteFragCheckBox.tag = dotNetMXSValue fragObject
				fixProxyCheckBox.tag = dotNetMXSValue fragObject
				
				fragObject.Options = #(deleteFragCheckBox,fixProxyCheckBox)
				
				fragListTableLayout.Controls.Add dirtyFragNameLabel 0 (i - 1)
				fragListTableLayout.Controls.Add deleteFragCheckBox 1 (i - 1)
				fragListTableLayout.Controls.Add fixProxyCheckBox 2 (i - 1)
			)
		)
		
		collisionReportLabel = dotNetObject "Label"
		collisionReportLabel.name = "collisionReportLabel"
		collisionReportLabel.text = toUpper (" Collision Parent Errors: " + dirtyCollision.count as string)
		collisionReportLabel.autoSize = true
		collisionReportLabel.Dock = dockStyle.Fill
		collisionReportLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		collisionReportLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		collisionReportLabel.font = FontSmall
		collisionReportLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		collisionReportLabel.AutoEllipsis = true
		
		collisionReportPanel = dotNetObject "Panel"
		collisionReportPanel.Dock = dockStyle.Fill
		collisionReportPanel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		collisionReportPanel.BackColor = controlColour_dark1
		collisionReportPanel.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		collisionReportPanel.AutoSize = true
		collisionReportPanel.AutoScroll = true
		
		collisionListTableLayout = dotNetObject "TableLayoutPanel"
		collisionListTableLayout.ColumnCount = 3
		collisionListTableLayout.RowCount = dirtyCollision.count + 1
		collisionListTableLayout.Dock = dockStyle.Fill
		collisionListTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		collisionListTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		collisionListTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		collisionListTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 50)
		collisionListTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 25)
		collisionListTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 25)
		collisionListTableLayout.AutoSize = true
		collisionListTableLayout.AutoScroll = true
		
		collisionReportPanel.Controls.Add collisionListTableLayout
		
		collisionOptionButtonsTableLayout = dotNetObject "TableLayoutPanel"
		collisionOptionButtonsTableLayout.ColumnCount = 4
		collisionOptionButtonsTableLayout.RowCount = 1
		collisionOptionButtonsTableLayout.Dock = dockStyle.Fill
		collisionOptionButtonsTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		collisionOptionButtonsTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		collisionOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 50)
		collisionOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 16.6667)
		collisionOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 16.6667)
		collisionOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 16.6667)
		collisionOptionButtonsTableLayout.AutoSize = true
		
		deleteCollisionButton = dotNetObject "Button"
		deleteCollisionButton.name = "deleteCollisionButton"
		deleteCollisionButton.Font = FontSmall
		deleteCollisionButton.Text = toUpper "Delete"
		deleteCollisionButton.BackColor = controlColour
		deleteCollisionButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		deleteCollisionButton.FlatAppearance.CheckedBackColor = warningColour
		deleteCollisionButton.Dock = dockStyle.fill
		deleteCollisionButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		deleteCollisionButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		deleteCollisionButton.AutoSize = true
		deleteCollisionButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler deleteCollisionButton "Click" dispatchOnCollisionOptionClicked
		
		reparentCollisionButton = dotNetObject "Button"
		reparentCollisionButton.name = "reparentCollisionButton"
		reparentCollisionButton.Font = FontSmall
		reparentCollisionButton.Text = toUpper "Reparent"
		reparentCollisionButton.BackColor = controlColour
		reparentCollisionButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		reparentCollisionButton.FlatAppearance.CheckedBackColor = warningColour
		reparentCollisionButton.Dock = dockStyle.fill
		reparentCollisionButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		reparentCollisionButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		reparentCollisionButton.AutoSize = true
		reparentCollisionButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler reparentCollisionButton "Click" dispatchOnCollisionOptionClicked
		
		ignoreCollisionButton = dotNetObject "Button"
		ignoreCollisionButton.name = "ignoreCollisionButton"
		ignoreCollisionButton.Font = FontSmall
		ignoreCollisionButton.Text = toUpper "Ignore"
		ignoreCollisionButton.BackColor = controlColour
		ignoreCollisionButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		ignoreCollisionButton.FlatAppearance.CheckedBackColor = warningColour
		ignoreCollisionButton.Dock = dockStyle.fill
		ignoreCollisionButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		ignoreCollisionButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		ignoreCollisionButton.AutoSize = true
		ignoreCollisionButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler ignoreCollisionButton "Click" dispatchOnCollisionOptionClicked
		
		collisionOptionButtonsTableLayout.Controls.Add deleteCollisionButton 1 0
		collisionOptionButtonsTableLayout.Controls.Add reparentCollisionButton 2 0
		collisionOptionButtonsTableLayout.Controls.Add ignoreCollisionButton 3 0
		
		reportTableLayout.Controls.Add collisionReportLabel 1 4
		
		if dirtyCollision.count > 0 then
		(
			local height = dirtyCollision.count * 24
			
			if height > 256 then
			(
				height = 256
			)
			
			cleanCollisionButton = dotNetObject "Button"
			cleanCollisionButton.name = "cleanCollisionButton"
			cleanCollisionButton.Font = FontSmall
			cleanCollisionButton.Text = toUpper "Clean Collision Parent Errors"
			cleanCollisionButton.BackColor = controlColour
			cleanCollisionButton.FlatAppearance.MouseOverBackColor = mouseOverColour
			cleanCollisionButton.FlatAppearance.CheckedBackColor = warningColour
			cleanCollisionButton.Dock = dockStyle.fill
			cleanCollisionButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
			cleanCollisionButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
			cleanCollisionButton.AutoSize = true
			cleanCollisionButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
			
			dotnet.addEventHandler cleanCollisionButton "Click" dispatchOnCleanSingleClicked
			
			reportTableLayout.Controls.Add collisionReportPanel 1 5
			reportTableLayout.Controls.Add collisionOptionButtonsTableLayout 1 6
			reportTableLayout.Controls.Add cleanCollisionButton 1 7
			
			reportTableLayout.RowStyles.Item[5].Height = height + 4
			reportTableLayout.RowStyles.Item[6].Height = 24
			reportTableLayout.RowStyles.Item[7].Height = 24
			
			for i = 1 to dirtyCollision.count do
			(
				local collisionObject = dirtyCollision[i]
				collisionObject.action = "DELETE"
				
				collisionListTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
				
				dirtyCollisionNameLabel = dotNetObject "Label"
				dirtyCollisionNameLabel.name = ("dirtyCollisionNameLabel" + i as string)
				dirtyCollisionNameLabel.text = toUpper (" " + collisionObject.object.name)
				dirtyCollisionNameLabel.autoSize = true
				dirtyCollisionNameLabel.Dock = dockStyle.Fill
				dirtyCollisionNameLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
				dirtyCollisionNameLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
				dirtyCollisionNameLabel.font = FontSmall
				dirtyCollisionNameLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
				dirtyCollisionNameLabel.AutoEllipsis = true
				dirtyCollisionNameLabel.Tag = dotNetMXSValue collisionObject
				
				dotnet.addEventHandler dirtyCollisionNameLabel "DoubleClick" dispatchObjectLabelDoubleClicked
				
				deleteCollisionCheckBox = dotNetObject "CheckBox"
				deleteCollisionCheckBox.name = ("deleteCollisionCheckBox" + i as string)
				deleteCollisionCheckBox.text = toUpper "Delete"
				deleteCollisionCheckBox.Font = FontSmall
				deleteCollisionCheckBox.Dock = dockStyle.Fill
				deleteCollisionCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
				deleteCollisionCheckBox.FlatAppearance.CheckedBackColor = warningColour
				deleteCollisionCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
				deleteCollisionCheckBox.Checked = true
				
				dotnet.addEventHandler deleteCollisionCheckBox "click" dispatchOptionCheck
				
				reparentCollisionCheckBox = dotNetObject "CheckBox"
				reparentCollisionCheckBox.name = ("reparentCollisionCheckBox" + i as string)
				reparentCollisionCheckBox.text = toUpper "Reparent"
				reparentCollisionCheckBox.Font = FontSmall
				reparentCollisionCheckBox.Dock = dockStyle.Fill
				reparentCollisionCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
				reparentCollisionCheckBox.FlatAppearance.CheckedBackColor = warningColour
				reparentCollisionCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
				reparentCollisionCheckBox.Checked = false
				
				dotnet.addEventHandler reparentCollisionCheckBox "click" dispatchOptionCheck
				
				deleteCollisionCheckBox.tag = dotNetMXSValue collisionObject
				reparentCollisionCheckBox.tag = dotNetMXSValue collisionObject
				
				collisionObject.Options = #(deleteCollisionCheckBox,reparentCollisionCheckBox)
				
				collisionListTableLayout.Controls.Add dirtyCollisionNameLabel 0 (i - 1)
				collisionListTableLayout.Controls.Add deleteCollisionCheckBox 1 (i - 1)
				collisionListTableLayout.Controls.Add reparentCollisionCheckBox 2 (i - 1)
			)
		)
		
		classReportLabel = dotNetObject "Label"
		classReportLabel.name = "classReportLabel"
		classReportLabel.text = toUpper (" Invalid Class Errors: " + dirtyClassObjects.count as string)
		classReportLabel.autoSize = true
		classReportLabel.Dock = dockStyle.Fill
		classReportLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		classReportLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		classReportLabel.font = FontSmall
		classReportLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		classReportLabel.AutoEllipsis = true
		
		classReportPanel = dotNetObject "Panel"
		classReportPanel.Dock = dockStyle.Fill
		classReportPanel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		classReportPanel.BackColor = controlColour_dark1
		classReportPanel.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		classReportPanel.AutoSize = true
		classReportPanel.AutoScroll = true
		
		classListTableLayout = dotNetObject "TableLayoutPanel"
		classListTableLayout.ColumnCount = 2
		classListTableLayout.RowCount = dirtyClassObjects.count + 1
		classListTableLayout.Dock = dockStyle.Fill
		classListTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		classListTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		classListTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		classListTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 50)
		classListTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 50)
		classListTableLayout.AutoSize = true
		classListTableLayout.AutoScroll = true
		
		classReportPanel.Controls.Add classListTableLayout
		
		classOptionButtonsTableLayout = dotNetObject "TableLayoutPanel"
		classOptionButtonsTableLayout.ColumnCount = 3
		classOptionButtonsTableLayout.RowCount = 1
		classOptionButtonsTableLayout.Dock = dockStyle.Fill
		classOptionButtonsTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		classOptionButtonsTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		classOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 50)
		classOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 25)
		classOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 25)
		classOptionButtonsTableLayout.AutoSize = true
		
		deleteClassButton = dotNetObject "Button"
		deleteClassButton.name = "deleteClassButton"
		deleteClassButton.Font = FontSmall
		deleteClassButton.Text = toUpper "Delete"
		deleteClassButton.BackColor = controlColour
		deleteClassButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		deleteClassButton.FlatAppearance.CheckedBackColor = warningColour
		deleteClassButton.Dock = dockStyle.fill
		deleteClassButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		deleteClassButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		deleteClassButton.AutoSize = true
		deleteClassButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler deleteClassButton "Click" dispatchOnClassOptionClicked
		
		ignoreClassButton = dotNetObject "Button"
		ignoreClassButton.name = "ignoreClassButton"
		ignoreClassButton.Font = FontSmall
		ignoreClassButton.Text = toUpper "Ignore"
		ignoreClassButton.BackColor = controlColour
		ignoreClassButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		ignoreClassButton.FlatAppearance.CheckedBackColor = warningColour
		ignoreClassButton.Dock = dockStyle.fill
		ignoreClassButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		ignoreClassButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		ignoreClassButton.AutoSize = true
		ignoreClassButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler ignoreClassButton "Click" dispatchOnClassOptionClicked
		
		classOptionButtonsTableLayout.Controls.Add deleteClassButton 1 0
		classOptionButtonsTableLayout.Controls.Add ignoreClassButton 2 0
		
		reportTableLayout.Controls.Add classReportLabel 1 8
		
		if dirtyClassObjects.count > 0 then
		(
			local height = dirtyClassObjects.count * 24
			
			if height > 256 then
			(
				height = 256
			)
			
			cleanClassButton = dotNetObject "Button"
			cleanClassButton.name = "cleanClassButton"
			cleanClassButton.Font = FontSmall
			cleanClassButton.Text = toUpper "Clean Invalid Class Errors"
			cleanClassButton.BackColor = controlColour
			cleanClassButton.FlatAppearance.MouseOverBackColor = mouseOverColour
			cleanClassButton.FlatAppearance.CheckedBackColor = warningColour
			cleanClassButton.Dock = dockStyle.fill
			cleanClassButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
			cleanClassButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
			cleanClassButton.AutoSize = true
			cleanClassButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
			
			dotnet.addEventHandler cleanClassButton "Click" dispatchOnCleanSingleClicked
			
			reportTableLayout.Controls.Add classReportPanel 1 9
			reportTableLayout.Controls.Add classOptionButtonsTableLayout 1 10
			reportTableLayout.Controls.Add cleanClassButton 1 11
			
			reportTableLayout.RowStyles.Item[9].Height = height + 4
			reportTableLayout.RowStyles.Item[10].Height = 24
			reportTableLayout.RowStyles.Item[11].Height = 24
			
			for i = 1 to dirtyClassObjects.count do
			(
				local classObject = dirtyClassObjects[i]
				classObject.action = "DELETE"
				
				classListTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
				
				dirtyClassObjectsNameLabel = dotNetObject "Label"
				dirtyClassObjectsNameLabel.name = ("dirtyClassObjectsNameLabel" + i as string)
				dirtyClassObjectsNameLabel.text = toUpper (" " + classObject.object.name)
				dirtyClassObjectsNameLabel.autoSize = true
				dirtyClassObjectsNameLabel.Dock = dockStyle.Fill
				dirtyClassObjectsNameLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
				dirtyClassObjectsNameLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
				dirtyClassObjectsNameLabel.font = FontSmall
				dirtyClassObjectsNameLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
				dirtyClassObjectsNameLabel.AutoEllipsis = true
				dirtyClassObjectsNameLabel.Tag = dotNetMXSValue classObject
				
				dotnet.addEventHandler dirtyClassObjectsNameLabel "DoubleClick" dispatchObjectLabelDoubleClicked
				
				deleteClassCheckBox = dotNetObject "CheckBox"
				deleteClassCheckBox.name = ("deleteClassCheckBox" + i as string)
				deleteClassCheckBox.text = toUpper "Delete"
				deleteClassCheckBox.Font = FontSmall
				deleteClassCheckBox.Dock = dockStyle.Fill
				deleteClassCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
				deleteClassCheckBox.FlatAppearance.CheckedBackColor = warningColour
				deleteClassCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
				deleteClassCheckBox.Checked = true
				
				dotnet.addEventHandler deleteClassCheckBox "click" dispatchOptionCheck
				
				deleteClassCheckBox.tag = dotNetMXSValue classObject
				
				classObject.Options = #(deleteClassCheckBox)
				
				classListTableLayout.Controls.Add dirtyClassObjectsNameLabel 0 (i - 1)
				classListTableLayout.Controls.Add deleteClassCheckBox 1 (i - 1)
			)
		)
		
		unusedReportLabel = dotNetObject "Label"
		unusedReportLabel.name = "unusedReportLabel"
		unusedReportLabel.text = toUpper (" Unused Object Errors: " + dirtyUnused.count as string)
		unusedReportLabel.autoSize = true
		unusedReportLabel.Dock = dockStyle.Fill
		unusedReportLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		unusedReportLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		unusedReportLabel.font = FontSmall
		unusedReportLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		unusedReportLabel.AutoEllipsis = true
		
		unusedReportPanel = dotNetObject "Panel"
		unusedReportPanel.Dock = dockStyle.Fill
		unusedReportPanel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		unusedReportPanel.BackColor = controlColour_dark1
		unusedReportPanel.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		unusedReportPanel.AutoSize = true
		unusedReportPanel.AutoScroll = true
		
		unusedListTableLayout = dotNetObject "TableLayoutPanel"
		unusedListTableLayout.ColumnCount = 3
		unusedListTableLayout.RowCount = dirtyUnused.count + 1
		unusedListTableLayout.Dock = dockStyle.Fill
		unusedListTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		unusedListTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		unusedListTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		unusedListTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 50)
		unusedListTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 25)
		unusedListTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 25)
		unusedListTableLayout.AutoSize = true
		unusedListTableLayout.AutoScroll = true
		
		unusedReportPanel.Controls.Add unusedListTableLayout
		
		unusedOptionButtonsTableLayout = dotNetObject "TableLayoutPanel"
		unusedOptionButtonsTableLayout.ColumnCount = 4
		unusedOptionButtonsTableLayout.RowCount = 1
		unusedOptionButtonsTableLayout.Dock = dockStyle.Fill
		unusedOptionButtonsTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		unusedOptionButtonsTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		unusedOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 50)
		unusedOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 16.6667)
		unusedOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 16.6667)
		unusedOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 16.6667)
		unusedOptionButtonsTableLayout.AutoSize = true
		
		deleteUnusedButton = dotNetObject "Button"
		deleteUnusedButton.name = "deleteUnusedButton"
		deleteUnusedButton.Font = FontSmall
		deleteUnusedButton.Text = toUpper "Delete"
		deleteUnusedButton.BackColor = controlColour
		deleteUnusedButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		deleteUnusedButton.FlatAppearance.CheckedBackColor = warningColour
		deleteUnusedButton.Dock = dockStyle.fill
		deleteUnusedButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		deleteUnusedButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		deleteUnusedButton.AutoSize = true
		deleteUnusedButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler deleteUnusedButton "Click" dispatchOnUnusedOptionClicked
		
		layerUnsuedButton = dotNetObject "Button"
		layerUnsuedButton.name = "layerUnsuedButton"
		layerUnsuedButton.Font = FontSmall
		layerUnsuedButton.Text = toUpper "Layer"
		layerUnsuedButton.BackColor = controlColour
		layerUnsuedButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		layerUnsuedButton.FlatAppearance.CheckedBackColor = warningColour
		layerUnsuedButton.Dock = dockStyle.fill
		layerUnsuedButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		layerUnsuedButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		layerUnsuedButton.AutoSize = true
		layerUnsuedButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler layerUnsuedButton "Click" dispatchOnUnusedOptionClicked
		
		ignoreUnsuedButton = dotNetObject "Button"
		ignoreUnsuedButton.name = "ignoreUnsuedButton"
		ignoreUnsuedButton.Font = FontSmall
		ignoreUnsuedButton.Text = toUpper "Ignore"
		ignoreUnsuedButton.BackColor = controlColour
		ignoreUnsuedButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		ignoreUnsuedButton.FlatAppearance.CheckedBackColor = warningColour
		ignoreUnsuedButton.Dock = dockStyle.fill
		ignoreUnsuedButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		ignoreUnsuedButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		ignoreUnsuedButton.AutoSize = true
		ignoreUnsuedButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler ignoreUnsuedButton "Click" dispatchOnUnusedOptionClicked
		
		unusedOptionButtonsTableLayout.Controls.Add deleteUnusedButton 1 0
		unusedOptionButtonsTableLayout.Controls.Add layerUnsuedButton 2 0
		unusedOptionButtonsTableLayout.Controls.Add ignoreUnsuedButton 3 0
		
		reportTableLayout.Controls.Add unusedReportLabel 1 12
		
		if dirtyUnused.count > 0 then
		(
			local height = dirtyUnused.count * 24
			
			if height > 256 then
			(
				height = 256
			)
			
			cleanUnusedButton = dotNetObject "Button"
			cleanUnusedButton.name = "cleanUnusedButton"
			cleanUnusedButton.Font = FontSmall
			cleanUnusedButton.Text = toUpper "Clean Unused Object Errors"
			cleanUnusedButton.BackColor = controlColour
			cleanUnusedButton.FlatAppearance.MouseOverBackColor = mouseOverColour
			cleanUnusedButton.FlatAppearance.CheckedBackColor = warningColour
			cleanUnusedButton.Dock = dockStyle.fill
			cleanUnusedButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
			cleanUnusedButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
			cleanUnusedButton.AutoSize = true
			cleanUnusedButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
			
			dotnet.addEventHandler cleanUnusedButton "Click" dispatchOnCleanSingleClicked
			
			reportTableLayout.Controls.Add unusedReportPanel 1 13
			reportTableLayout.Controls.Add unusedOptionButtonsTableLayout 1 14
			reportTableLayout.Controls.Add cleanUnusedButton 1 15
			
			reportTableLayout.RowStyles.Item[13].Height = height + 4
			reportTableLayout.RowStyles.Item[14].Height = 24
			reportTableLayout.RowStyles.Item[15].Height = 24
			
			for i = 1 to dirtyUnused.count do
			(
				local unusedObject = dirtyUnused[i]
				unusedObject.action = "DELETE"
				
				unusedListTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
				
				dirtyUnusedNameLabel = dotNetObject "Label"
				dirtyUnusedNameLabel.name = ("dirtyUnusedNameLabel" + i as string)
				dirtyUnusedNameLabel.text = toUpper (" " + unusedObject.object.name)
				dirtyUnusedNameLabel.autoSize = true
				dirtyUnusedNameLabel.Dock = dockStyle.Fill
				dirtyUnusedNameLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
				dirtyUnusedNameLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
				dirtyUnusedNameLabel.font = FontSmall
				dirtyUnusedNameLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
				dirtyUnusedNameLabel.AutoEllipsis = true
				dirtyUnusedNameLabel.Tag = dotNetMXSValue unusedObject
				
				dotnet.addEventHandler dirtyUnusedNameLabel "DoubleClick" dispatchObjectLabelDoubleClicked
				
				deleteUnusedCheckBox = dotNetObject "CheckBox"
				deleteUnusedCheckBox.name = ("deleteUnusedCheckBox" + i as string)
				deleteUnusedCheckBox.text = toUpper "Delete"
				deleteUnusedCheckBox.Font = FontSmall
				deleteUnusedCheckBox.Dock = dockStyle.Fill
				deleteUnusedCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
				deleteUnusedCheckBox.FlatAppearance.CheckedBackColor = warningColour
				deleteUnusedCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
				deleteUnusedCheckBox.Checked = true
				
				dotnet.addEventHandler deleteUnusedCheckBox "click" dispatchOptionCheck
				
				layerUnusedCheckBox = dotNetObject "CheckBox"
				layerUnusedCheckBox.name = ("layerUnusedCheckBox" + i as string)
				layerUnusedCheckBox.text = toUpper "Layer"
				layerUnusedCheckBox.Font = FontSmall
				layerUnusedCheckBox.Dock = dockStyle.Fill
				layerUnusedCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
				layerUnusedCheckBox.FlatAppearance.CheckedBackColor = warningColour
				layerUnusedCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
				layerUnusedCheckBox.Checked = false
				
				dotnet.addEventHandler layerUnusedCheckBox "click" dispatchOptionCheck
				
				deleteUnusedCheckBox.tag = dotNetMXSValue unusedObject
				layerUnusedCheckBox.tag = dotNetMXSValue unusedObject
				
				unusedObject.Options = #(deleteUnusedCheckBox,layerUnusedCheckBox)
				
				unusedListTableLayout.Controls.Add dirtyUnusedNameLabel 0 (i - 1)
				unusedListTableLayout.Controls.Add deleteUnusedCheckBox 1 (i - 1)
				unusedListTableLayout.Controls.Add layerUnusedCheckBox 2 (i - 1)
			)
		)
		
		lightReportLabel = dotNetObject "Label"
		lightReportLabel.name = "lightReportLabel"
		lightReportLabel.text = toUpper (" Un-parented Light Errors: " + dirtyLights.count as string)
		lightReportLabel.autoSize = true
		lightReportLabel.Dock = dockStyle.Fill
		lightReportLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		lightReportLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		lightReportLabel.font = FontSmall
		lightReportLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		lightReportLabel.AutoEllipsis = true
		
		lightReportPanel = dotNetObject "Panel"
		lightReportPanel.Dock = dockStyle.Fill
		lightReportPanel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").FixedSingle
		lightReportPanel.BackColor = controlColour_dark1
		lightReportPanel.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		lightReportPanel.AutoSize = true
		lightReportPanel.AutoScroll = true
		
		lightListTableLayout = dotNetObject "TableLayoutPanel"
		lightListTableLayout.ColumnCount = 3
		lightListTableLayout.RowCount = dirtyLights.count + 1
		lightListTableLayout.Dock = dockStyle.Fill
		lightListTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		lightListTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		lightListTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		lightListTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 50)
		lightListTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 25)
		lightListTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 25)
		lightListTableLayout.AutoSize = true
		lightListTableLayout.AutoScroll = true
		
		lightReportPanel.Controls.Add lightListTableLayout
		
		lightOptionButtonsTableLayout = dotNetObject "TableLayoutPanel"
		lightOptionButtonsTableLayout.ColumnCount = 4
		lightOptionButtonsTableLayout.RowCount = 1
		lightOptionButtonsTableLayout.Dock = dockStyle.Fill
		lightOptionButtonsTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		lightOptionButtonsTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		lightOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 50)
		lightOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 16.6667)
		lightOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 16.6667)
		lightOptionButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 16.6667)
		lightOptionButtonsTableLayout.AutoSize = true
		
		deleteLightButton = dotNetObject "Button"
		deleteLightButton.name = "deleteLightButton"
		deleteLightButton.Font = FontSmall
		deleteLightButton.Text = toUpper "Delete"
		deleteLightButton.BackColor = controlColour
		deleteLightButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		deleteLightButton.FlatAppearance.CheckedBackColor = warningColour
		deleteLightButton.Dock = dockStyle.fill
		deleteLightButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		deleteLightButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		deleteLightButton.AutoSize = true
		deleteLightButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler deleteLightButton "Click" dispatchOnLightOptionClicked
		
		reparentLightButton = dotNetObject "Button"
		reparentLightButton.name = "reparentLightButton"
		reparentLightButton.Font = FontSmall
		reparentLightButton.Text = toUpper "Reparent"
		reparentLightButton.BackColor = controlColour
		reparentLightButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		reparentLightButton.FlatAppearance.CheckedBackColor = warningColour
		reparentLightButton.Dock = dockStyle.fill
		reparentLightButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		reparentLightButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		reparentLightButton.AutoSize = true
		reparentLightButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler reparentLightButton "Click" dispatchOnLightOptionClicked
		
		ignoreLightButton = dotNetObject "Button"
		ignoreLightButton.name = "ignoreLightButton"
		ignoreLightButton.Font = FontSmall
		ignoreLightButton.Text = toUpper "Ignore"
		ignoreLightButton.BackColor = controlColour
		ignoreLightButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		ignoreLightButton.FlatAppearance.CheckedBackColor = warningColour
		ignoreLightButton.Dock = dockStyle.fill
		ignoreLightButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		ignoreLightButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		ignoreLightButton.AutoSize = true
		ignoreLightButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler ignoreLightButton "Click" dispatchOnLightOptionClicked
		
		lightOptionButtonsTableLayout.Controls.Add deleteLightButton 1 0
		lightOptionButtonsTableLayout.Controls.Add reparentLightButton 2 0
		lightOptionButtonsTableLayout.Controls.Add ignoreLightButton 3 0
		
		reportTableLayout.Controls.Add lightReportLabel 1 16
		
		if dirtyLights.count > 0 then
		(
			local height = dirtyLights.count * 24
			
			if height > 256 then
			(
				height = 256
			)
			
			cleanLightButton = dotNetObject "Button"
			cleanLightButton.name = "cleanLightButton"
			cleanLightButton.Font = FontSmall
			cleanLightButton.Text = toUpper "Clean Un-Parented Light Errors"
			cleanLightButton.BackColor = controlColour
			cleanLightButton.FlatAppearance.MouseOverBackColor = mouseOverColour
			cleanLightButton.FlatAppearance.CheckedBackColor = warningColour
			cleanLightButton.Dock = dockStyle.fill
			cleanLightButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
			cleanLightButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
			cleanLightButton.AutoSize = true
			cleanLightButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
			
			dotnet.addEventHandler cleanLightButton "Click" dispatchOnCleanSingleClicked
			
			reportTableLayout.Controls.Add lightReportPanel 1 17
			reportTableLayout.Controls.Add lightOptionButtonsTableLayout 1 18
			reportTableLayout.Controls.Add cleanLightButton 1 19
			
			reportTableLayout.RowStyles.Item[17].Height = height + 4
			reportTableLayout.RowStyles.Item[18].Height = 24
			reportTableLayout.RowStyles.Item[19].Height = 24
			
			for i = 1 to dirtyLights.count do
			(
				local lightObject = dirtyLights[i]
				lightObject.action = "DELETE"
				
				lightListTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
				
				dirtylightNameLabel = dotNetObject "Label"
				dirtylightNameLabel.name = ("dirtylightNameLabel" + i as string)
				dirtylightNameLabel.text = toUpper (" " + lightObject.object.name)
				dirtylightNameLabel.autoSize = true
				dirtylightNameLabel.Dock = dockStyle.Fill
				dirtylightNameLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
				dirtylightNameLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
				dirtylightNameLabel.font = FontSmall
				dirtylightNameLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
				dirtylightNameLabel.AutoEllipsis = true
				dirtylightNameLabel.Tag = dotNetMXSValue lightObject
				
				dotnet.addEventHandler dirtylightNameLabel "DoubleClick" dispatchObjectLabelDoubleClicked
				
				deleteLightCheckBox = dotNetObject "CheckBox"
				deleteLightCheckBox.name = ("deleteLightCheckBox" + i as string)
				deleteLightCheckBox.text = toUpper "Delete"
				deleteLightCheckBox.Font = FontSmall
				deleteLightCheckBox.Dock = dockStyle.Fill
				deleteLightCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
				deleteLightCheckBox.FlatAppearance.CheckedBackColor = warningColour
				deleteLightCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
				deleteLightCheckBox.Checked = true
				
				dotnet.addEventHandler deleteLightCheckBox "click" dispatchOptionCheck
				
				ReparentLightCheckBox = dotNetObject "CheckBox"
				ReparentLightCheckBox.name = ("ReparentLightCheckBox" + i as string)
				ReparentLightCheckBox.text = toUpper "Reparent"
				ReparentLightCheckBox.Font = FontSmall
				ReparentLightCheckBox.Dock = dockStyle.Fill
				ReparentLightCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
				ReparentLightCheckBox.FlatAppearance.CheckedBackColor = warningColour
				ReparentLightCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
				ReparentLightCheckBox.Checked = false
				
				dotnet.addEventHandler ReparentLightCheckBox "click" dispatchOptionCheck
				
				deleteLightCheckBox.tag = dotNetMXSValue lightObject
				ReparentLightCheckBox.tag = dotNetMXSValue lightObject
				
				lightObject.Options = #(deleteLightCheckBox,ReparentLightCheckBox)
				
				lightListTableLayout.Controls.Add dirtylightNameLabel 0 (i - 1)
				lightListTableLayout.Controls.Add deleteLightCheckBox 1 (i - 1)
				lightListTableLayout.Controls.Add ReparentLightCheckBox 2 (i - 1)
			)
		)
		
		cleanButton = dotNetObject "Button"
		cleanButton.name = "cleanButton"
		cleanButton.Font = FontSmall
		cleanButton.Text = toUpper "Clean Scene"
		cleanButton.BackColor = controlColour
		cleanButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		cleanButton.FlatAppearance.CheckedBackColor = warningColour
		cleanButton.Dock = dockStyle.fill
		cleanButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		cleanButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		cleanButton.AutoSize = true
		cleanButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		cleanButton.Tag = dotNetMXSValue objectStruct
		
		dotnet.addEventHandler cleanButton "Click" dispatchOnCleanClicked
		
		reportTableLayout.Controls.Add cleanButton 1 20
		
		local formHeight = reportForm.Height
		for i = 0 to reportTableLayout.RowStyles.Count - 1 do
		(
			formHeight += reportTableLayout.RowStyles.Item[i].height
		)
		
		if formHeight > sysInfo.desktopSize.y then
		(
			formHeight = sysInfo.desktopSize.y - 64
		)
		
		reportForm.height = formHeight
		
		reportForm.Controls.Add reportTableLayout
		
		reportForm.ShowModeless()
		
		reportForm
	),
	
	fn dispatchOnFormClosing s e =
	(
		init_RSL_SceneCleanerOps.onFormClosing s e
	),
	
	fn onFormClosing s e =
	(
		try (init_RSL_SceneCleanerOps.reportForm.Close()) catch()
		
		writeLocalConfigINI()
	),
	
	fn dispatchOnHelpButtonClicked s e =
	(
		init_RSL_SceneCleanerOps.helpButtonClicked s e
	),
	
	fn helpButtonClicked s e =
	(
		shellLaunch helpLink ""
	),
	
	fn dispatchOnProcessButtonClicked s e =
	(
		init_RSL_SceneCleanerOps.processButtonClicked s e
	),
	
	fn processButtonClicked s e =
	(
		dirtyFrags = #()
		dirtyCollision = #()
		dirtyClassObjects = #()
		dirtyUnused = #()
		dirtyLights = #()
		
		processCount = 0
		loadProgress()
		
		processForm.Text = "Backing up file"
		tempDir = project.root + "\\payne_Art\\maps\\" + levelConfig.level + "\\tempFiles\\"
		
		if (getDirectories tempDir).count == 0 then
		(
			makeDir tempDir
		)
		
		local backupFile = project.root + "\\payne_art\\maps\\" + levelConfig.level + "\\tempFiles\\" + (getFilenameFile maxFileName) + "_preClean.max"
		saveMaxFile backupFile useNewFile:false quiet:true
		
		if unusedCheckBox.Checked then
		(
			processForm.Text = "Collecting Names From IDEs and IPLs"
			
			processIPL()
		)
		
		processObjects objects fragsCheckBox.checked collisionCheckBox.checked InvalidClassCheckBox.Checked unusedCheckBox.Checked lightCheckBox.Checked
		
		processForm.Close()
		
		createReportForm()
	),
	
	fn createForm = 
	(
		clearListener()
		
		SceneCleanerForm = dotNetObject "MaxCustomControls.MaxForm"
		SceneCleanerForm.Size = dotNetObject "System.Drawing.Size" 212 (48 + 106 + 72)
		SceneCleanerForm.MinimumSize = dotNetObject "System.Drawing.Size" 212 26
		SceneCleanerForm.FormBorderStyle = formBorderStyle.FixedToolWindow --FixedToolWindow --SizableToolWindow
		SceneCleanerForm.Name = "SceneCleanerForm"
		SceneCleanerForm.Text = (" R* Scene Cleaner")
		SceneCleanerForm.ShowInTaskbar = False
		SceneCleanerForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		
		dotnet.addEventHandler SceneCleanerForm "FormClosing" dispatchOnFormClosing
		
		mainTableLayout = dotNetObject "TableLayoutPanel"
		mainTableLayout.ColumnCount = 1
		mainTableLayout.RowCount = 5
		mainTableLayout.Dock = dockStyle.Fill
		mainTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		mainTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 144)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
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
		
		checkTableLayout = dotNetObject "TableLayoutPanel"
		checkTableLayout.ColumnCount = 2
		checkTableLayout.RowCount = 5
		checkTableLayout.Dock = dockStyle.Fill
		checkTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		checkTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		checkTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 128)
		checkTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 60)
		checkTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		checkTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		checkTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		checkTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		checkTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		checkTableLayout.AutoSize = true
		
		fragsCheckBox = dotNetObject "CheckBox"
		fragsCheckBox.name = "fragsCheckBox"
		fragsCheckBox.text = toUpper "Fragment Proxies"
		fragsCheckBox.Font = FontSmall
		fragsCheckBox.Dock = dockStyle.Fill
		fragsCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
		fragsCheckBox.FlatAppearance.CheckedBackColor = warningColour
		fragsCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		fragsCheckBox.Checked = true
		
		collisionCheckBox = dotNetObject "CheckBox"
		collisionCheckBox.name = "collisionCheckBox"
		collisionCheckBox.text = toUpper "Collision Objects"
		collisionCheckBox.Font = FontSmall
		collisionCheckBox.Dock = dockStyle.Fill
		collisionCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
		collisionCheckBox.FlatAppearance.CheckedBackColor = warningColour
		collisionCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		collisionCheckBox.Checked = true
		
		InvalidClassCheckBox = dotNetObject "CheckBox"
		InvalidClassCheckBox.name = "InvalidClassCheckBox"
		InvalidClassCheckBox.text = toUpper "Invalid Class Objects"
		InvalidClassCheckBox.Font = FontSmall
		InvalidClassCheckBox.Dock = dockStyle.Fill
		InvalidClassCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
		InvalidClassCheckBox.FlatAppearance.CheckedBackColor = warningColour
		InvalidClassCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		InvalidClassCheckBox.Checked = true
		
		unusedCheckBox = dotNetObject "CheckBox"
		unusedCheckBox.name = "unusedCheckBox"
		unusedCheckBox.text = toUpper "Unused Objects"
		unusedCheckBox.Font = FontSmall
		unusedCheckBox.Dock = dockStyle.Fill
		unusedCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
		unusedCheckBox.FlatAppearance.CheckedBackColor = warningColour
		unusedCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		unusedCheckBox.Checked = true
		
		unusedCheckBox = dotNetObject "CheckBox"
		unusedCheckBox.name = "unusedCheckBox"
		unusedCheckBox.text = toUpper "Unused Objects"
		unusedCheckBox.Font = FontSmall
		unusedCheckBox.Dock = dockStyle.Fill
		unusedCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
		unusedCheckBox.FlatAppearance.CheckedBackColor = warningColour
		unusedCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		unusedCheckBox.Checked = true
		
		lightCheckBox = dotNetObject "CheckBox"
		lightCheckBox.name = "lightCheckBox"
		lightCheckBox.text = toUpper "Unparented Lights"
		lightCheckBox.Font = FontSmall
		lightCheckBox.Dock = dockStyle.Fill
		lightCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
		lightCheckBox.FlatAppearance.CheckedBackColor = warningColour
		lightCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		lightCheckBox.Checked = true
		
		checkTableLayout.Controls.Add fragsCheckBox 0 0
		checkTableLayout.Controls.Add collisionCheckBox 0 1
		checkTableLayout.Controls.Add InvalidClassCheckBox 0 2
		checkTableLayout.Controls.Add unusedCheckBox 0 3
		checkTableLayout.Controls.Add lightCheckBox 0 4
		
		checkGroup = dotNetObject "GroupBox"
		checkGroup.Text = "Checks"
		checkGroup.Dock = dockStyle.Fill
		checkGroup.AutoSize = true
		checkGroup.Controls.Add checkTableLayout
		
		processButton = dotNetObject "Button"
		processButton.name = "processButton"
		processButton.Font = FontSmall
		processButton.Text = toUpper "Process Scene"
		processButton.BackColor = controlColour
		processButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		processButton.FlatAppearance.CheckedBackColor = warningColour
		processButton.Dock = dockStyle.fill
		processButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		processButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		processButton.AutoSize = true
		processButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		processButton.Tag = dotNetMXSValue objectStruct
		
		dotnet.addEventHandler processButton "Click" dispatchOnProcessButtonClicked
		
		mainTableLayout.Controls.Add helpButton 0 0
		mainTableLayout.Controls.Add checkGroup 0 1
		mainTableLayout.Controls.Add processButton 0 2
		
		SceneCleanerForm.Controls.Add mainTableLayout
		
		readLocalConfigINI()
		
		SceneCleanerForm.ShowModeless()
		
		SceneCleanerForm
	)
)

if SceneCleaner_Form != undefined then
(
	SceneCleaner_Form.Close()
	try (init_RSL_SceneCleanerOps.reportForm.Close()) catch()
)

init_RSL_SceneCleanerOps = RSL_SceneCleanerOps()

SceneCleaner_Form = init_RSL_SceneCleanerOps.createForm()