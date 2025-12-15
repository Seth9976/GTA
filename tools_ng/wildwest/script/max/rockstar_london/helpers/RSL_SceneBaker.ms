-- dotNet class shortcuts script 
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_dotNetClasses.ms") 
-- dotNet UI functions script 
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_dotNetUIOps.ms") 

filein "pipeline\\util\\drawablelod.ms"

global RSL_SceneBaker
-- global RSL_SceneBakerCallback
 
struct RSL_SceneBakeOps 
(
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- Struct variables 	
	---------------------------------------------------------------------------------------------------------------------------------------
	
	settingsXml = rsConfig.toolsroot + "/etc/content/sceneBakeSettings.xml",
	localPresetsXml = rsConfig.toolsroot + "/etc/content/sceneBakeLocalPresets.xml",
	ExpClass = dotNetClass "System.Xml.XPath.XPathExpression",
	
	idxDontExport = getAttrIndex "Gta Object" "Dont Export", -- dont export attribute index
	
	lightTypeArray = #("omni", "freeSpot", "targetSpot", "freeDirect", "targetDirect"),
	bakeType = #scene,
	sceneType = #exterior,
	
	presetsArray = #(),
	currentSettings,
	
	validObjectArray = #(),
	bakeObjectArray = #(),
	materialArray = #(),
	emissiveObjectArray = #(),
	
	sky_Light,
	groundPlane,
	log_exposure,
	
	qualityDefault = 80.0,
	refineDefault = 5,
	directFilterDefault = 0,
	filterDefault = 3,
	
	brightnessDefault = 88.5,
	contrastDefault = 75,
	midTonesDefault = 0.6,
	physicalScaleDefault = 1500,
	
	usedLights = #(),
	unusedLights = #(),
	allLights = #(),
	
	abort = false,
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- UI variables 	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	sceneBakerForm,
	mainTableLayout,
	
	helpButton,
	presetsCombo,
	
	advPanelExpander,advPanelHeaderLabel,
	lightingTable,
	
	interiorScene,exteriorScene,
	
	useSkyLight,
	skyLightColour,colourDialog = dotNetObject "ColorDialog",
	
	useEmissive,
	emissiveLister,
	emissiveMatsList,
	
	useSceneLights,
	lightLister,
	lightListerForm,sceneLightsList,
	
	indirectOnly,
	
	vertexColorChannel,vertexIllumChannel,
	bakeRed,bakeGreen,bakeBlue,
	
	savePreset,
	presetNamingForm,presetNameTextBox,okButton,cancelButton,
	
	bakePanelExpander,bakePanelHeaderLabel,
	bakeSceneRadio,bakeSelectedRadio,
	
	bake,
	fixEmissive,
	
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
	-- decimalToFloat() Converts the value of the parsed control from a dotNet decimal to a max script float
	---------------------------------------------------------------------------------------------------------------------------------------
	fn decimalToFloat control =
	(
		local dValue = getProperty control #value asDotNetObject:true
		local fValue = (dotNetClass "System.Decimal").ToSingle dValue
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getDefaultSettings() Gets the default bake settings based on the type e.g type = #exterior we get the exterior settings
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getDefaultSettings =
	(
		if (doesFileExist settingsXml) then
		(
			local dataStream = dotNetObject "System.IO.StreamReader" settingsXml
			local XML = dotNetObject "System.Xml.XmlDocument"
			XML.load dataStream
			
			local navigator = XML.CreateNavigator()
			local attributeItter = navigator.Select(ExpClass.Compile ("sceneBaker/radiositySettings/" + sceneType as string + "/@*"))
			
			format "% settings...\n" sceneType
			
			while (attributeItter.MoveNext()) do
			(
				local name = attributeItter.current.name
				local value = readValue (attributeItter.current.value as stringStream)
				
				format "\t% = %\n" name value
				
				case name of
				(
					"quality":(qualityDefault = value)
					"refine":(refineDefault = value)
					"brightness":(brightnessDefault = value)
					"contrast":(contrastDefault = value)
					"midTones":(midTonesDefault = value)
					"physicalScale":(physicalScaleDefault = value)
					"directFilter":(directFilterDefault = value)
					"filter":(filterDefault = value)
				)
			)
			
			format "\n"
			
			XML = undefined
			dataStream.Dispose()
		)
		else
		(
			messageBox ("sceneBakeSettings.xml cannot be found.\n" + settingsXml) title:"Warning..."
		)
	),
	
	
	fn createLocalPresets xmlFile =
	(
		local newXML = createFile xmlFile
		
		format "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n<sceneBaker>\n\t<presets>\n\t</presets>\n</sceneBaker>" to:newXML
		
		flush newXML
		close newXML
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- readPresets() Gets the presets from the parsed file which must be an XML file, either the main settingsXml or the local
	-- user XML
	---------------------------------------------------------------------------------------------------------------------------------------
	fn readPresets localPresets:false =
	(
		local xmlFile = settingsXml
		
		if localPresets then
		(
			xmlFile = localPresetsXml
			
			if not (doesFileExist xmlFile) then
			(
				createLocalPresets xmlFile
			)
		)
		
		if (doesFileExist xmlFile) then
		(
			local dataStream = dotNetObject "System.IO.StreamReader" xmlFile
			local XML = dotNetObject "System.Xml.XmlDocument"
			XML.load dataStream
			
			local navigator = XML.CreateNavigator()
			local presetItter = navigator.Select(ExpClass.Compile "sceneBaker/presets/*")
			
			while (presetItter.MoveNext()) do
			(
				local preset = dataPair name:"" settings:#()
				local attributeItter = presetItter.current.Select (ExpClass.Compile "@*")
				
				while (attributeItter.MoveNext()) do
				(
					local name = attributeItter.current.name
					local value = readValue (attributeItter.current.value as stringStream)
					
					if name == "name" then
					(
						preset.name = attributeItter.current.value
					)
					else
					(
						append preset.settings (dataPair name:name value:value)
					)
				)
				
				append presetsArray preset
			)
			
			XML = undefined
			dataStream.Dispose()
		)
		else
		(
			messageBox ("Presets file cannot be found.\n" + xmlFile) title:"Warning..."
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- indexOfLight() Gets the index of the parsed light in the sceneLightsList.items. Returns -1 if it cannot be found
	---------------------------------------------------------------------------------------------------------------------------------------
	fn indexOfLight light =
	(
		local result = -1
		
		for i = 0 to sceneLightsList.items.count - 1 while result == -1 do 
		(
			local item = sceneLightsList.items.item[i]
			
			if item.tag.value == light then
			(
				result = i
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- setupWhenConstruct() Sets up a when construct for the parsed light that updates the listview entry for the light when
	-- the user changes the light's enabled state or it's type.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn setupWhenConstruct light =
	(
		when parameters light changes id:#RSL_SceneBakerWhen handleAt:#redrawViews node do 
		(
			local index = RSL_SceneBaker.indexOfLight node
			
			if index > -1 then
			(
				local item = RSL_SceneBaker.sceneLightsList.items.item[index]
				
				local enabled = "Off"
				
				if (classOf node) == rageLight then
				(
					if node.lightEnabled then enabled = "On"
				)
				else
				(
					if node.enabled then enabled = "On"
				)
				
				item.subItems.item[1].text = enabled
				
				if (isProperty node #type) then
				(
					item.subItems.item[2].text = (node.type as string)
				)
				else
				(
					if (isProperty node #lightType) then
					(
						item.subItems.item[2].text = RSL_SceneBaker.lightTypeArray[node.lightType]
					)
				)
			)
		)
	),
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- addLightItem()Adds the parsed light/s to the listview.
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	mapped fn addLightItem light =
	(
		local checked = true
		if (classOf light) == DataPair then
		(
			checked = light.checked
			light = light.node
		)
		else
		(
			append allLights (dataPair node:light checked:true)
		)
		
		setupWhenConstruct light
		
		local newItem = dotNetObject "ListviewItem" light.name
		newItem.tag = dotNetMXSValue light
		newItem.Checked = checked
		
		local enabled = "Off"
		
		if (classOf light) == rageLight then
		(
			if light.lightEnabled then enabled = "On"
		)
		else
		(
			if light.enabled then enabled = "On"
		)
		
		newItem.subItems.add enabled
		
		if (isProperty light #type) then
		(
			newItem.subItems.add (light.type as string)
		)
		else
		(
			if (isProperty light #lightType) then
			(
				newItem.subItems.add lightTypeArray[light.lightType]
			)
		)
		
		sceneLightsList.items.add newItem
	),
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- processObjectMaterial() Creates a standard material for each rage shader on the object so that the radiosity solution
	-- gathers indirect lighting.
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	mapped fn processObjectMaterial object =
	(
		local baseColour = color 127 127 127
		local mixColour = white
		
		if not bakeRed.checked then --and vertexColorChannel.checked
		(
			baseColour.r = 0
			mixColour.r = 0
		)
		
		if not bakeGreen.checked then
		(
			baseColour.g = 0
			mixColour.g = 0
		)
		
		if not bakeBlue.checked then
		(
			baseColour.b = 0
			mixColour.b = 0
		)
		
		case (classOf object.material) of
		(
			Rage_Shader:
			(
				append materialArray object.material
				
				local isEmissive = matchPattern (RstGetShaderName object.material) pattern:"emissive*"
				
				local newMaterial = Standardmaterial diffuseColor:baseColour
				local advMaterial = newMaterial
				
				if isEmissive then
				(
					appendIfUnique emissiveObjectArray object
					
					if useEmissive.checked then
					(
						advMaterial = Advanced_Lighting_Override baseMaterial:newMaterial luminanceScale:2500.0
					)
				)
				
				local diffuseTexture = getSubTexmap object.material 1
				
				if diffuseTexture != undefined then
				(
					local mixMap = Mix color2:mixColour mask:diffuseTexture
					newMaterial.diffuseMap = mixMap
					
					if isEmissive then
					(
						newMaterial.selfIllumMap = mixMap
					)
				)
				
				object.material = advMaterial
			)
			Multimaterial:
			(
				append materialArray object.material
				
				local newMaterial = Multimaterial numSubs:object.material.numSubs
				newMaterial.materialIDList = object.material.materialIDList
				
				for i = 1 to object.material.materialList.count do 
				(
					local subMaterial = object.material.materialList[i]
					
					if (classOf subMaterial) == Rage_Shader then
					(
						local isEmissive = matchPattern (RstGetShaderName subMaterial) pattern:"emissive*"
						
						local newSubMaterial = Standardmaterial diffuseColor:baseColour
						local advSubMaterial = newSubMaterial
						
						if isEmissive then
						(
							appendIfUnique emissiveObjectArray object
							
							if useEmissive.checked then
							(
								advSubMaterial = Advanced_Lighting_Override baseMaterial:newSubMaterial luminanceScale:2500.0
							)
						)
						
						local diffuseTexture = getSubTexmap subMaterial 1
						
						if diffuseTexture != undefined then
						(
							local mixMap = Mix color2:mixColour mask:diffuseTexture
							newSubMaterial.diffuseMap = mixMap
							
							if isEmissive then
							(
								newSubMaterial.selfIllumMap = mixMap
							)
						)
						
						newMaterial.materialList[i] = advSubMaterial
					)
				)
				
				object.material = newMaterial
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getLowZ() Returns the lowest z value for all the geometry objects in the scene.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getLowZ =
	(
		local result = 0
		
		for object in geometry do 
		(
			if object.min.z < result then result = object.min.z
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findLight() Searches through the parsed array for the parsed light. Returns the index in the array if found or zero.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findLight array light =
	(
		local result = 0
		
		for i = 1 to array.count while result == 0 do
		(
			if array[i].node == light then
			(
				result = i
			)
		)			
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- isLODObject() checks to see if the parsed object is a LOD object or not. Returns true or false
	---------------------------------------------------------------------------------------------------------------------------------------
	fn isLODObject object =
	(
		local result = isValidNode (RsLodDrawable_GetHigherDetailModel object)
		local dependents = refs.dependents object
		
		for entry in dependents where not (isdeleted entry) while not result do
		(
			if (classOf entry) == LodAttributes then
			(
				result = true
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getValidObjects() returns an array of valid objects
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getValidObjects array =
	(
		local result = for object in array where (GetAttrClass object) == "Gta Object" and \
							(classOf object) != XRefObject and not (isLODObject object) collect object
		
		result
	),
 	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- AOSetup() Sets up the scene, creates a skylight if needed, switches off all lights or un-chosen lights.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn AOSetup =
	(
		materialArray = #()
		emissiveObjectArray = #()
		
		processObjectMaterial validObjectArray
		
		if useSceneLights.checked then
		(
			unusedLights = for light in lights where (findLight usedLights light) == 0 collect
			(
				if (classOf light) == RageLight then
				(
					dataPair node:light state:light.lightEnabled
				)
				else
				(
					dataPair node:light state:light.enabled
				)
			)
			
			for light in unusedLights do 
			(
				if (classOf light.node) == RageLight then
				(
					light.node.lightEnabled = false
				)
				else
				(
					light.node.enabled = false
				)
			)
			
			for light in usedLights where (isValidNode light.node) do 
			(
				local colour = white
				colour.value = light.colour.value
				
				if not bakeRed.checked then --and vertexColorChannel.checked 
				(
					colour.r = 0
				)
				
				if not bakeGreen.checked then
				(
					colour.g = 0
				)
				
				if not bakeBlue.checked then
				(
					colour.b = 0
				)
				
				if (classOf light.node) == RageLight then
				(
					light.node.lightColour = colour
				)
				else
				(
					light.node.rgb = colour
				)
			)
		)
		else
		(
			unusedLights = for light in lights collect
			(
				if (classOf light) == RageLight then
				(
					dataPair node:light state:light.lightEnabled
				)
				else
				(
					dataPair node:light state:light.enabled
				)
			)
			
			for light in unusedLights do 
			(
				if (classOf light.node) == RageLight then
				(
					light.node.lightEnabled = false
				)
				else
				(
					light.node.enabled = false
				)
			)
		)
		
		if true then
		(
-- 			groundPlane = plane width:5000 length:5000 pos:[0,0,getLowZ() - 1] wireColor:black
		)
		
		if useSkyLight.checked then
		(
			if sky_Light == undefined then
			(
				local skyColour = white --(color skyLightColour.backColor.r  skyLightColour.backColor.g skyLightColour.backColor.b)
				
				if not bakeRed.checked then --and vertexColorChannel.checked 
				(
					skyColour.r = 0
				)
				
				if not bakeGreen.checked then
				(
					skyColour.g = 0
				)
				
				if not bakeBlue.checked then
				(
					skyColour.b = 0
				)
				
				sky_Light = IES_Sky name:"RSL_SceneBakeOps.Sky_Light" color:skyColour
-- 				sky_Light = Skylight name:"RSL_SceneBakeOps.SkyLight" color:skyColour
				sky_Light.isHidden = true
			)
		)
		
		if sceneRadiosity.radiosity != undefined then
		(
			sceneRadiosity.radiosity.Reset true false
		)
		
		sceneRadiosity.radiosity = undefined 
		sceneRadiosity.radiosity = radiosity()
		
		sceneRadiosity.radiosity.radInitialQuality = qualityDefault
		sceneRadiosity.radiosity.radGlobalRefineSteps = refineDefault
		sceneRadiosity.radiosity.radDisplayInViewport  = false
		sceneRadiosity.radiosity.radFiltering = filterDefault
		sceneRadiosity.radiosity.radDirectFiltering = directFilterDefault
		
		log_exposure = Logarithmic_Exposure_Control()
		SceneExposureControl.exposureControl = log_exposure
		log_exposure.exteriorDaylight = (sceneType == #exterior)
		
		log_exposure.brightness = brightnessDefault
		log_exposure.contrast = contrastDefault
		log_exposure.midTones = midTonesDefault
		log_exposure.physicalScale = physicalScaleDefault
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- calculateAO() Starts the radiosity solution
	---------------------------------------------------------------------------------------------------------------------------------------
	fn calculateAO =
	(
-- 		SceneRadiosity.showPanel()
		
		abort = false
		
		sceneRadiosity.radiosity.Reset true false
		
		gc()
		
		sceneRadiosity.radiosity.Start()
		
		local count = 1.0
		local total = 2.0
		
		progressStart "Calculating Radiosity..."
		
		while not (sceneRadiosity.radiosity.doesSolutionExist()) and not abort do
		(
			progressUpdate (count / total * 100.0)
			count += 1
			total = count + 1
			sleep 1.0
		)
		
		progressEnd()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- pressVPAssign()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn pressVPAssign =
	(
		cui.commandPanelOpen = true
		setCommandPanelTaskMode #modify
		
		local assignRollHWND = windows.getChildHWND #max "Assign Vertex Colors"
		
		if assignRollHWND != undefined then 
		(
			local assignHWND = windows.getChildHWND (UIAccessor.GetParentWindow assignRollHWND[1]) "Assign"
			
			if assignHWND != undefined then
			(
				UIAccessor.PressButton assignHWND[1]
			)
		)
		else
		(
			local dialogHWND = UIAccessor.GetPopupDialogs()
			local commandHWND
			
			for HWND in dialogHWND do
			(
				if (UIAccessor.GetWindowText HWND) == "Command Panel" then
				(
					commandHWND = HWND
				)
			)
			
			if commandHWND != undefined then
			(
				local children = UIAccessor.GetChildWindows commandHWND
				local assignHWND
				
				for HWND in children do 
				(
					local name = (UIAccessor.GetWindowText HWND)
					
					if name == "Assign" then
					(
						assignHWND = HWND
					)
				)
				
				if assignHWND != undefined then
				(
	 				UIAccessor.PressButton assignHWND
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- setToWhite() sets all the parsed mapVerts to white
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn setToWhite mapVert object =
	(
		if polyop.getMapSupport object 0 then
		(
			polyop.setMapVert object 0 mapVert [1,1,1]
		)
		
		if polyop.getMapSupport object -1 then
		(
			polyop.setMapVert object -1 mapVert [1,1,1]
		)
	),
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- appendIfEmissive() Checks to see if the parsed object has any emissive materials and appeds it to the emissiveObjectArray
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	mapped fn appendIfEmissive object =
	(
		case (classOf object.material) of
		(
			Rage_Shader:
			(
				local isEmissive = matchPattern (RstGetShaderName object.material) pattern:"emissive*"
				
				if isEmissive then
				(
					appendIfUnique emissiveObjectArray object
				)
			)
			Multimaterial:
			(
				for i = 1 to object.material.materialList.count do 
				(
					local subMaterial = object.material.materialList[i]
					
					if (classOf subMaterial) == Rage_Shader then
					(
						local isEmissive = matchPattern (RstGetShaderName subMaterial) pattern:"emissive*"
						
						if isEmissive then
						(
							appendIfUnique emissiveObjectArray object
						)
					)
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- fixEmissiveFaces() sets all emissive faces in the parsed objects to white
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn fixEmissiveFaces object =
	(
		convertToPoly object
		
		case (classOf object.material) of
		(
			Rage_Shader:
			(
				if matchPattern (RstGetShaderName object.material) pattern:"emissive*" then
				(
					polyop.defaultMapFaces object 0
				)
			)
			multimaterial:
			(
				for i = 1 to object.material.materialList.count do 
				(
					local subMaterial = object.material.materialList[i]
					
					if (classOf subMaterial) == Rage_Shader and matchPattern (RstGetShaderName subMaterial) pattern:"emissive*" then
					(
						local ID = object.material.materialIDList[i]
						local faceArray = for f in object.faces where (polyop.getFaceMatID object f.index) == ID collect f.index
						local mapVertArray = #()
						
						for f in faceArray do 
						(
							join mapVertArray (polyop.getMapFace object 0 f)
						)
						
						setToWhite mapVertArray object
					)
				)
			)
		)
		
		update object
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- bakeRadiosity() bakes the radiosity solution
	---------------------------------------------------------------------------------------------------------------------------------------
	fn bakeRadiosity =
	(
		local mapChannel = if vertexColorChannel.checked then 0 else if vertexIllumChannel.checked then -1 else 0
		local colorBy = 0
		local radiosityOption = if indirectOnly.checked then 3 else 1
		
		select bakeObjectArray
		setCommandPanelTaskMode mode:#create
		local vpMod = vertexpaint mapchannel:mapChannel lightingModel:0 colorBy:colorBy radiosityOption:radiosityOption
		addModifier bakeObjectArray vpMod
		
		setCommandPanelTaskMode mode:#modify
		pressVPAssign()
		
-- 		convertToPoly objectArray
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- AOPost()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn AOPost =
	(
		for i = 1 to validObjectArray.count do 
		(
			validObjectArray[i].material = materialArray[i]
		)
		
		if (isValidNode sky_Light) then delete sky_Light
		if (isValidNode groundPlane) then delete groundPlane
		
		sky_Light = undefined
		groundPlane = undefined
		
		for light in unusedLights do 
		(
			if (classOf light.node) == RageLight then
			(
				light.node.lightEnabled = light.state
			)
			else
			(
				light.node.enabled = light.state
			)
		)
		
		for light in usedLights where (isValidNode light.node) do 
		(
			if (classOf light.node) == RageLight then
			(
				light.node.lightColour = light.colour
			)
			else
			(
				light.node.rgb = light.colour
			)
		)
		
		sceneRadiosity.radiosity.Reset true false
		sceneRadiosity.radiosity = undefined
		SceneExposureControl.exposureControl = undefined
		
		renderSceneDialog.close()
		
-- 		sceneLightsList.items.clear()
-- 		addLightItem lights
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- lightAdded() event callback that adds any created lights to the light listview
	---------------------------------------------------------------------------------------------------------------------------------------
	fn lightAdded =
	(
		local node = callbacks.notificationParam()
		
		if (superClassOf node) == light and node != sky_Light then
		(
			addLightItem node
			
			sceneLightsList.AutoResizeColumns (dotNetClass "ColumnHeaderAutoResizeStyle").HeaderSize
		)
	),
	
	
	fn indexOfMaterial material =
	(
		local result = -1
		
		for i = 0 to emissiveMatsList.items.count - 1 while result == -1 do 
		(
			local item = emissiveMatsList.items.item[i]
			
			if item.tag.value == material then
			(
				result = i
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getRageShaderFromObject() collects all the rage shaders assigned to the object
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getRageShadersFromObject object =
	(
		case (classOf object.material) of
		(
			Rage_Shader:
			(
				
			)
			multimaterial:
			(
				
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- materialAddedRemoved() event callback that adds/removes any emissive rage shaders from the emissiveMats listview
	---------------------------------------------------------------------------------------------------------------------------------------
	fn materialAddedRemoved event handleArray =
	(
		for handle in handleArray do
		(
			local node = GetAnimByHandle handle
			
			
			
			
			
			
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- lightRenamed() event callback that renames a light in the light listview when it gets renamed in the scene.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn lightRenamed =
	(
		local nameArray = callbacks.notificationParam()
		local node = nameArray[3]
		
		if (superClassOf node) == light then
		(
			local index = indexOfLight node
			
			if index > -1 then
			(
				sceneLightsList.items.item[index].text = nameArray[2]
				
				sceneLightsList.AutoResizeColumns (dotNetClass "ColumnHeaderAutoResizeStyle").HeaderSize
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- lightDeleted() event callback that deletes any deleted lights from the light listview
	---------------------------------------------------------------------------------------------------------------------------------------
	fn lightDeleted =
	(
		local nodeArray = callbacks.notificationParam()
		
		for node in nodeArray do 
		(
			if (superClassOf node) == light then
			(
				local index = indexOfLight node
				
				if index > -1 then
				(
					sceneLightsList.items.removeAt index
					
					sceneLightsList.AutoResizeColumns (dotNetClass "ColumnHeaderAutoResizeStyle").HeaderSize
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- endRadiosityLoop() event callback that exits out of the radiosity loop if it's still running
	---------------------------------------------------------------------------------------------------------------------------------------
	fn endRadiosityLoop =
	(
		abort = true
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getPreset() Returns the preset with the parsed name if it exists
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getPreset name =
	(
		local result
		
		for entry in presetsArray while result == undefined do 
		(
			if entry.name == name then
			(
				result = entry
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- setPreset() Sets up the advanced options based on the parsed preset
	---------------------------------------------------------------------------------------------------------------------------------------
	fn setPreset preset =
	(
		for entry in preset.settings do 
		(
			local property = getProperty RSL_SceneBaker (entry.name as name)
			
			if property != undefined then
			(
				property.checked = entry.value
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getCurrentSettingsAsPreset() Gets the current settings as a preset dataPair
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getCurrentSettingsAsPreset =
	(
		local result = dataPair name:"" settings:#()
		
		if interiorScene.checked then
		(
			append result.settings (dataPair name:"interiorScene" value:true)
		)
		else
		(
			append result.settings (dataPair name:"exteriorScene" value:true)
		)
		
		append result.settings (dataPair name:"useSkyLight" value:useSkyLight.checked)
		append result.settings (dataPair name:"useEmissive" value:useEmissive.checked)
		append result.settings (dataPair name:"useSceneLights" value:useSceneLights.checked)
		append result.settings (dataPair name:"indirectOnly" value:indirectOnly.checked)
		
		if vertexColorChannel.checked then
		(
			append result.settings (dataPair name:"vertexColorChannel" value:true)
		)
		else
		(
			append result.settings (dataPair name:"vertexIllumChannel" value:true)
		)
		
		append result.settings (dataPair name:"bakeRed" value:bakeRed.checked)
		append result.settings (dataPair name:"bakeGreen" value:bakeGreen.checked)
		append result.settings (dataPair name:"bakeBlue" value:bakeBlue.checked)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- comparePresets() Comapares the two parsed presets to see if they contain the same settings. Returns true if they do
	---------------------------------------------------------------------------------------------------------------------------------------
	fn comparePresets presetA presetB =
	(
		local result = true
		
		for setA in presetA.settings while result do 
		(
			local found = false
			
			for setB in presetB.settings while not found do
			(
				if (toLower setA.name) == (toLower setB.name) and setA.value == setB.value then
				(
					found = true
				)
			)
			
			if not found then
			(
				result = false
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findPreset() Searches the presetsArray to see if the parsed preset already exists. It ignores the preset name.
	-- Returns the index in the array if found
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findPreset preset =
	(
		local result = 0
		
		for i = 1 to presetsArray.count while result == 0 do 
		(
			local currentPreset = presetsArray[i]
			
			if (comparePresets currentPreset preset) then
			(
				result = i
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getPresetByName() Searches the presetsArray to see if a preset with the parsed name exists. Returns the preset if found
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getPresetByName name =
	(
		local result
		
		for entry in presetsArray while result == undefined do
		(
			if toLower entry.name == toLower name then
			(
				result = entry
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- saveAsLocalPreset() Saves the parsed preset to the local presets xml file
	---------------------------------------------------------------------------------------------------------------------------------------
	fn saveAsLocalPreset preset =
	(
		local dataStream = dotNetObject "System.IO.StreamReader" localPresetsXml
		local XML = dotNetObject "System.Xml.XmlDocument"
		XML.load dataStream
		dataStream.Dispose()
		
		local presetsNode = (XML.item["sceneBaker"]).item["presets"]
		
		local presetElement = XML.createElement "preset"
		local nameAttr = XML.createAttribute "name"
		nameAttr.value = preset.name
		presetElement.Attributes.Append nameAttr
		
		for entry in preset.settings do 
		(
			local settingAttr = XML.createAttribute entry.name
			settingAttr.value = (entry.value as string)
			
			presetElement.Attributes.Append settingAttr
		)
		
		presetsNode.AppendChild presetElement
		
		XML.save localPresetsXml
		XML = undefined
	),
	
 	
 	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- 	
	-- UI FUNCTIONS 	
	-- 	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
 	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- lightListerClosing() Oks and closes the preset naming dialog
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn OkPressed s e =
	(
		if (toLower presetNameTextBox.text) == "changeme" then
		(
			messageBox "You must change the name to something sensible." title:"Error..."
		)
		else
		(
			if (getPresetByName presetNameTextBox.text) == undefined then
			(
				currentSettings.name = presetNameTextBox.text
				s.TopLevelControl.DialogResult = (dotNetClass "System.Windows.Forms.DialogResult").Ok
			)
			else
			(
				messageBox ("A preset with that name already exists.") title:"Error..."
			)
		)
	),
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- CancelPressed() Cancels and closes the preset naming dialog
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn CancelPressed s e =
	(
		s.TopLevelControl.DialogResult = (dotNetClass "System.Windows.Forms.DialogResult").Cancel
	),
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- createPresetNamingDialog() Creates the preset naming dialog
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn createPresetNamingDialog =
	(
		--Get the max handle pointer. 	
		local maxHandlePointer=(Windows.GetMAXHWND())
	 	
		--Convert the HWND handle of Max to a dotNet system pointer
		local sysPointer = DotNetObject "System.IntPtr" maxHandlePointer
	 	
		--Create a dotNet wrapper containing the maxHWND
		local maxHwnd = DotNetObject "MaxCustomControls.Win32HandleWrapper" sysPointer
	 	
		presetNamingForm = RS_dotNetUI.form "presetNamingForm" text:" Name Local Preset" size:[200, 72] borderStyle:RS_dotNetPreset.FB_FixedToolWindow 	
		presetNamingForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").CenterScreen
		dotnet.addEventHandler presetNamingForm "Enter" disableAccelerators
		
		presetNameTextBox = RS_dotNetUI.textBox "presetNameTextBox" borderStyle:RS_dotNetPreset.BS_Fixed3D dockStyle:RS_dotNetPreset.DS_Fill
		presetNameTextBox.margin = (RS_dotNetObject.paddingObject 0)
		presetNameTextBox.MaxLength = 32
		presetNameTextBox.text = "CHANGEME"
-- 		dotnet.addEventHandler presetNameTextBox "TextChanged" dispatchPresetNameChangedClick
		dotnet.addEventHandler presetNameTextBox "Enter" disableAccelerators
		
		okButton = RS_dotNetUI.Button "okButton" text:"Ok" dockStyle:RS_dotNetPreset.DS_Fill \
						margin:(RS_dotNetObject.paddingObject 0)
		dotnet.addEventHandler okButton "click" OkPressed
		
		cancelButton = RS_dotNetUI.Button "cancelButton" text:"Cancel" dockStyle:RS_dotNetPreset.DS_Fill \
							margin:(RS_dotNetObject.paddingObject 0)
		dotnet.addEventHandler cancelButton "click" CancelPressed
		
		namingTable = RS_dotNetUI.tableLayout "namingTable" collumns:#((dataPair type:"Percent" value:50),(dataPair type:"Percent" value:50)) \
															rows:#((dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24)) \
															dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
		
		namingTable.controls.add presetNameTextBox 0 0
		namingTable.controls.add okButton 0 1
		namingTable.controls.add cancelButton 1 1
		
		namingTable.setColumnSpan presetNameTextBox 2
		
		presetNamingForm.controls.add namingTable
		
		presetNamingForm.showDialog maxHwnd
	),
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- dispatchOnLightListerClosing() Dispatches lightListerClosing() Called when the user closes the light lister form 	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchOnLightListerClosing s e =
	(
		RSL_SceneBaker.lightListerClosing s e 	
	),
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- lightListerClosing() Called when the light lister is closed
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn lightListerClosing s e =
	(
		lightListerForm = undefined
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- dispatchSceneLightsSelect() Dispatches sceneLightsSelect() Called when the user selects a light in the listview.
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchSceneLightsSelect s e =
	(
		RSL_SceneBaker.sceneLightsSelect s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- sceneLightsSelect() Selects the light in the viewport.
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn sceneLightsSelect s e =
	(
		if s.selectedItems.count == 1 then
		(
			local lightNode = s.selectedItems.item[0].tag.value
			
			select lightNode
			max zoomext sel
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- dispatchSceneLightChecked() Dispatches sceneLightChecked() Called when the user checks/un-checks a light in the listview.
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchSceneLightChecked s e =
	(
		RSL_SceneBaker.sceneLightChecked s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- sceneLightChecked() Adds/removes the checked/un-checked light from the usedLights array
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn sceneLightChecked s e =
	(
		for i = 0 to sceneLightsList.items.count - 1 do
		(
			local item = sceneLightsList.items.item[i]
			
			if item.tag != undefined then
			(
				local node = item.tag.value
				local index = findLight usedLights node
				local idxAll = findLight allLights node
				
				if idxAll > 0 then
				(
					allLights[idxAll].checked = item.checked
				)
				
				if item.checked then
				(
					if index == 0 then
					(
						if (classOf node) == RageLight then
						(
							append usedLights (dataPair node:node colour:node.lightColour)
						)
						else
						(
							append usedLights (dataPair node:node colour:node.rgb)
						)
					)
				)
				else
				(
					if index > 0 then
					(
						deleteItem usedLights index
					)
				)
			)
		)
	),
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- createLightLister() Creates the light lister dialog
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn  createLightLister =
	(
		--Get the max handle pointer. 	
		local maxHandlePointer=(Windows.GetMAXHWND())
	 	
		--Convert the HWND handle of Max to a dotNet system pointer
		local sysPointer = DotNetObject "System.IntPtr" maxHandlePointer
	 	
		--Create a dotNet wrapper containing the maxHWND
		local maxHwnd = DotNetObject "MaxCustomControls.Win32HandleWrapper" sysPointer
	 	
		lightListerForm = RS_dotNetUI.form "lightListerForm" text:" Light Lister" size:[200, 320] min:[200, 200] borderStyle:RS_dotNetPreset.FB_SizableToolWindow 	
		lightListerForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").CenterScreen
		dotnet.addEventHandler lightListerForm "FormClosing" dispatchOnLightListerClosing
		
		sceneLightsList = RS_dotNetUI.listView "sceneLightsList" dockStyle:RS_dotNetPreset.DS_Fill
		sceneLightsList.view = (dotNetClass "System.Windows.Forms.View").Details
		sceneLightsList.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None
		sceneLightsList.fullRowSelect = true
		sceneLightsList.HideSelection = false
		sceneLightsList.checkBoxes = true
		dotnet.addEventHandler sceneLightsList "SelectedIndexChanged" dispatchSceneLightsSelect
		dotnet.addEventHandler sceneLightsList "ItemChecked" dispatchSceneLightChecked
		
		sceneLightsList.columns.add "Light"
		sceneLightsList.columns.add "Class"
		sceneLightsList.columns.add "Type"
		
		if allLights.count == 0 then
		(
			addLightItem lights
		)
		else
		(
			addLightItem allLights
		)
		
		sceneLightsList.AutoResizeColumns (dotNetClass "ColumnHeaderAutoResizeStyle").HeaderSize
		
		lightListerForm.controls.add sceneLightsList
		
		lightListerForm.show maxHwnd
	),
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- dispatchOnFormClosing() Dispatches onFormClosing() Called when the user closes the form 	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchOnFormClosing s e = 	
	( 	
		RSL_SceneBaker.onFormClosing s e 	
	), 	
 	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- onFormClosing() Called when collision ops is closed 	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn onFormClosing s e = 	
	( 	
		callbacks.removeScripts id:#RSL_SceneBakerCallbacks
		deleteAllChangeHandlers id:#RSL_SceneBakerWhen
-- 		RSL_SceneBakerCallback.enabled = false
		RSL_SceneBakerCallback = undefined
		
		(dotnetclass "System.gc").ReRegisterForFinalize presetsCombo 
		presetsCombo.Dispose()
		
		gc() 	
	), 	
 	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- dispatchOnFormResize() Dispatches formResize() Called when the user resizes the form 	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchOnFormResize s e = 	
	( 	
		RSL_SceneBaker.formResize s e 	
	), 	
 	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- formResize() Resizes the scene lights listview if useSceneLights is checked.
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn formResize s e = 	
	( 	
-- 		format "w:% h:% pre:%\n" s.size.width s.size.height bake.height
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- dispatchPresetsComboSelect() Dispatches presetsComboSelect() Called when the user selects a preset
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchPresetsComboSelect s e =
	(
		RSL_SceneBaker.presetsComboSelect s e 	
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- presetsComboSelect() Sets up the advanced options based on the chosen preset
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn presetsComboSelect s e =
	(
		local preset = getPresetByName s.text
		
		if preset != undefined then
		(
			setPreset preset
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- dispatchSkyLightColourClick() Dispatches advPanelExpanderClick() Called when the user presses the advPanelExpander button
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchadvPanelExpanderClick s e =
	(
		RSL_SceneBaker.advPanelExpanderClick s e 	
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- advPanelExpanderClick() Expand/contracts the advanced options panel
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn advPanelExpanderClick s e =
	(
		if advPanelExpander.text == "+" then
		(
			sceneBakerForm.height += 312
			
			mainTableLayout.RowStyles.item[2].height = 336
			
			advPanelExpander.text = "-"
		)
		else
		(
			sceneBakerForm.height -= 312
			
			mainTableLayout.RowStyles.item[2].height = 24
			
			advPanelExpander.text = "+"
		)
	),
	
	-- dispatchBakePanelExpanderClick() Dispatches bakePanelExpanderClick() Called when the user presses the bakePanelExpander button
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchBakePanelExpanderClick s e =
	(
		RSL_SceneBaker.bakePanelExpanderClick s e 	
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- bakePanelExpanderClick() Expand/contracts the bake options panel
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn bakePanelExpanderClick s e =
	(
		if bakePanelExpander.text == "+" then
		(
			sceneBakerForm.height += 48
			
			mainTableLayout.RowStyles.item[3].height = 72
			
			bakePanelExpander.text = "-"
		)
		else
		(
			sceneBakerForm.height -= 48
			
			mainTableLayout.RowStyles.item[3].height = 24
			
			bakePanelExpander.text = "+"
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- dispatchSkyLightColourClick() Dispatches sceneTypeCheck() Called when the user presses one of the scene type radio buttons
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchSceneTypeCheck s e =
	(
		RSL_SceneBaker.sceneTypeCheck s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- sceneTypeCheck() Sets up the sceneType stuct variable
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn sceneTypeCheck s e =
	(
		if s.checked then
		(
			case s.name of
			(
				"interiorScene":(sceneType = #interior)
				"exteriorScene":(sceneType = #exterior)
			)
			
			getDefaultSettings()
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- dispatchSkyLightCheck() Dispatches skyLightClick() Called when the user checks or un-checks the useSkyLight
	-- check box.
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchSkyLightCheck s e =
	(
		RSL_SceneBaker.skyLightCheck s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- skyLightCheck() If un-checked, checks the useSceneLights check box
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn skyLightCheck s e =
	(
		if s.checked then
		(
			
		)
		else
		(
-- 			useSceneLights.checked = true
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- dispatchSkyLightColourClick() Dispatches skyLightColourClick() Called when the user presses the skyLightColour button
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchSkyLightColourClick s e =
	(
		RSL_SceneBaker.skyLightColourClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- skyLightColourClick() Opens the colourDialog so that the user can edit the skyLight colour.
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn skyLightColourClick s e =
	(
		colourDialog.Color = s.backColor
		
		if (colourDialog.ShowDialog()) == (dotNetClass "DialogResult").ok then
		(
			s.BackColor = colourDialog.Color
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- dispatchSkyLightColourClick() Dispatches emissiveListerClick() Called when the user presses the emissiveLister button
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchEmissiveListerClick s e =
	(
		RSL_SceneBaker.emissiveListerClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- emissiveListerClick() Opens the emissive materials list
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn emissiveListerClick s e =
	(
		if emissiveListerForm != undefined then
		(
			createEmissiveLister()
		)
		else
		(
			emissiveListerForm.select()
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- dispatchSkyLightColourClick() Dispatches lightListerClick() Called when the user presses the lightLister button
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchLightListerClick s e =
	(
		RSL_SceneBaker.lightListerClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- lightListerClick() Opens the scene lights list
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn lightListerClick s e =
	(
		if lightListerForm == undefined then
		(
			createLightLister()
		)
		else
		(
			lightListerForm.show()
		)
	),
 	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- dispatchUseEmissiveCheck() Dispatches useEmissiveCheck() Called when the user checks or un-checks the useEmissive
	-- check box.
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchUseEmissiveCheck s e =
	(
		RSL_SceneBaker.useEmissiveCheck s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- useEmissiveCheck() Enables/Disables the emissive materials listview and sets up the row so that the listview is visible/invisible
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn useEmissiveCheck s e =
	(
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- dispatchSceneLightsCheck() Dispatches sceneLightsClick() Called when the user checks or un-checks the useSceneLights
	-- check box. If un-checked, checks the useSkyLight check box
	--------------------------------------------------------------------------------------------------------------------------------------- 	
 	fn dispatchSceneLightsCheck s e =
	(
		RSL_SceneBaker.sceneLightsCheck s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- sceneLightsCheck() Enables/Disables the scene lights listview and sets up the row so that the listview is visible/invisible
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn sceneLightsCheck s e =
	(
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- dispatchMChannelCheck() Dispatches mChannelCheck() Called when the user checks/un-checks one of the channel radio buttons.
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchMChannelCheck s e =
	(
		RSL_SceneBaker.mChannelCheck s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- mChannelCheck() Enables/disables the colour channel check boxes
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn mChannelCheck s e =
	(
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- dispatchBakeTypeCheck() Dispatches bakeTypeCheck() Called when the user checks/un-checks one of the radio buttons.
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchBakeTypeCheck s e =
	(
		RSL_SceneBaker.bakeTypeCheck s e
	),
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- bakeTypeCheck() Sets up the bake type enum.	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn bakeTypeCheck s e =
	(
		if s.checked then
		(
			case s.name of
			(
				"bakeSceneRadio":(bakeType = #scene)
				"bakeSelectedRadio":(bakeType = #selected)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- dispatchbakeClick() Dispatches bakeColourChannelCheck() Called when the user checks one of the colour channel check
	-- buttons
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchBakeColourChannelCheck s e =
	(
		RSL_SceneBaker.bakeColourChannelCheck s e
	),
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- bakeColourChannelCheck() Starts the bake process.
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn bakeColourChannelCheck s e =
	(
		if not bakeRed.checked and not bakeGreen.checked and not bakeBlue.checked then
		(
			bakeRed.checked = true
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- dispatchSavePresetClick() Dispatches savePresetClick() Called when the user presses the savePreset button
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchSavePresetClick s e =
	(
		RSL_SceneBaker.savePresetClick s e
	),
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- savePresetClick() Saves the current settings as a local preset if a preset does not already exist. Opens a naming dialog
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn savePresetClick s e =
	(
		currentSettings = getCurrentSettingsAsPreset()
		local index = findPreset currentSettings
		
		if index == 0 then
		(
			if (createPresetNamingDialog()) == (dotNetClass "System.Windows.Forms.DialogResult").OK then
			(
				append presetsArray currentSettings
				presetsCombo.items.add currentSettings.name
				presetsCombo.SelectedIndex = (presetsArray.count - 1)
				saveAsLocalPreset currentSettings
			)
		)
		else
		(
			presetsCombo.SelectedIndex = (index - 1)
			
			messageBox ("The current settings are already saved as " + presetsArray[index].name) title:"Error..."
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- dispatchbakeClick() Dispatches bakeClick() Called when the user presses the bake button
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchbakeClick s e =
	(
		RSL_SceneBaker.bakeClick s e
	),
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- bakeClick() Starts the bake process.
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn bakeClick s e =
	(
		validObjectArray = getValidObjects (geometry as array) 
		
		case bakeType of
		(
			#scene:
			(
				bakeObjectArray = validObjectArray
			)
			#selected:
			(
				bakeObjectArray = getValidObjects (selection as array) --for object in (selection as array) where (GetAttrClass object) == "Gta Object" and (classOf object) != XRefObject and not (getAttr object idxDontExport) collect object
			)
		)
		
		if validObjectArray.count > 0 and bakeObjectArray.count > 0 then
		(
			AOSetup()
			calculateAO()
			
			if not abort then
			(
				bakeRadiosity()
			)
			
			AOPost()
		)
		else
		(
			if validObjectArray.count == 0 then
			(
				messageBox "There are no valid objects in the scene.\n Valid objects are exportable poly/mesh objects that are not LOD objects" title:"Error..."
			)
			else
			(
				if bakeObjectArray.count == 0 then
				(
					messageBox "There are no bakeable objects in the selection/scene.\n Bakeable objects are exportable poly/mesh objects that are not LOD objects" title:"Error..."
				)
			)
		)
		
		sceneBakerForm.enabled = true
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------  	
	-- dispatchFixEmissiveClick() Dispatches fixEmissiveClick() Called when the user presses the fixEmissive button
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn dispatchFixEmissiveClick s e =
	(
		RSL_SceneBaker.fixEmissiveClick s e
	),
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- fixEmissiveClick() Sets all emissive faces to white
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn fixEmissiveClick s e =
	(
		if (queryBox "This will collapse the stack on all objects with emissive materials. Do you want to continue?" title:"Warning...") then
		(
			emissiveObjectArray = #()
			
			appendIfEmissive geometry
			
			fixEmissiveFaces emissiveObjectArray
		)
	),
 	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- createForm() Creates the main form when the script is run 	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	fn createForm = 	
	(
		--Get the max handle pointer. 	
		local maxHandlePointer=(Windows.GetMAXHWND())
	 	
		--Convert the HWND handle of Max to a dotNet system pointer
		local sysPointer = DotNetObject "System.IntPtr" maxHandlePointer
	 	
		--Create a dotNet wrapper containing the maxHWND
		local maxHwnd = DotNetObject "MaxCustomControls.Win32HandleWrapper" sysPointer
	 	
		sceneBakerForm = RS_dotNetUI.form "sceneBakerForm" text:" R* Scene Baker" size:[200, 216] borderStyle:RS_dotNetPreset.FB_FixedToolWindow 	
		sceneBakerForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		dotnet.addEventHandler sceneBakerForm "FormClosing" dispatchOnFormClosing
		dotnet.addEventHandler sceneBakerForm "Enter" disableAccelerators
		dotnet.addEventHandler sceneBakerForm "Resize" dispatchOnFormResize
		
		helpButton = RS_dotNetUI.Button "helpButton" text:"Help" dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 0)
		
		presetsCombo = dotNetObject "ComboBox"
		presetsCombo.name = "presetsCombo"
		presetsCombo.dock = RS_dotNetPreset.DS_Fill
		presetsCombo.DropDownStyle = (dotNetClass "System.Windows.Forms.ComboBoxStyle").DropDownList
		(dotnetclass "System.gc").SuppressFinalize presetsCombo
		(Dotnetclass "System.gc").KeepAlive presetsCombo
		dotnet.addEventHandler presetsCombo "SelectedIndexChanged" dispatchPresetsComboSelect
		advPanelExpander = RS_dotNetUI.Label "advPanelExpander" text:"+" size:[16,16] textAlign:RS_dotNetPreset.CA_MiddleLeft \ --size:[16,16] 
												borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Left
		advPanelExpander.autoSize = false
		dotnet.addEventHandler advPanelExpander "Click" dispatchadvPanelExpanderClick
		
		advPanelHeaderLabel = RS_dotNetUI.Label "advPanelHeaderLabel" text:"Advanced Options" textAlign:RS_dotNetPreset.CA_MiddleCenter \
												borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill \
												margin:(RS_dotNetObject.paddingObject 1)
		advPanelHeaderLabel.autoSize = false
		dotnet.addEventHandler advPanelHeaderLabel "Click" dispatchadvPanelExpanderClick
		
		advPanelHeaderLabel.controls.add advPanelExpander
		
		advPanelHeaderPanel = RS_dotNetUI.Panel "advPanelHeaderPanel" dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 1)
		advPanelHeaderPanel.backColor = RS_dotNetPreset.controlColour_Light
		
		advPanelHeaderPanel.controls.add advPanelExpander
		advPanelHeaderPanel.controls.add advPanelHeaderLabel
		
		interiorScene = dotnetobject "RadioButton"
		interiorScene.name = "interiorScene"
		interiorScene.Text = "Interior"
		dotnet.addEventHandler interiorScene "CheckedChanged" dispatchSceneTypeCheck
		
		exteriorScene = dotnetobject "RadioButton"
		exteriorScene.name = "exteriorScene"
		exteriorScene.Text = "Exterior"
		exteriorScene.Checked = true
		dotnet.addEventHandler exteriorScene "CheckedChanged" dispatchSceneTypeCheck
		
		useSkyLight = RS_dotNetUI.checkBox "useSkyLight" text:"Sky Light" textAlign:RS_dotNetPreset.CA_MiddleLeft dockStyle:RS_dotNetPreset.DS_Fill --checkAlign:RS_dotNetPreset.CA_MiddleRight 
		useSkyLight.checked = true
		dotnet.addEventHandler useSkyLight "CheckedChanged" dispatchSkyLightCheck
		
		useEmissive = RS_dotNetUI.checkBox "useEmissive" text:"Emissive Materials" textAlign:RS_dotNetPreset.CA_MiddleLeft dockStyle:RS_dotNetPreset.DS_Fill --checkAlign:RS_dotNetPreset.CA_MiddleRight 
-- 		dotnet.addEventHandler useEmissive "CheckedChanged" dispatchUseEmissiveCheck
		
		emissiveLister = RS_dotNetUI.Button "emissiveLister" text:"Lister" dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 0)
-- 		dotnet.addEventHandler emissiveLister "Click" dispatchEmissiveListerClick
		
		skyLightColour = RS_dotNetUI.Button "skyLightColour" text:"" dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 0)
		skyLightColour.FlatStyle = RS_dotNetPreset.FS_Flat
		skyLightColour.backColor = RS_dotNetClass.colourClass.White --fromARGB 255 255 255
		dotnet.addEventHandler skyLightColour "Click" dispatchSkyLightColourClick
		
		colourDialog.FullOpen = true
		
		useSceneLights = RS_dotNetUI.checkBox "useSceneLights" text:"Scene Lights" textAlign:RS_dotNetPreset.CA_MiddleLeft dockStyle:RS_dotNetPreset.DS_Fill --checkAlign:RS_dotNetPreset.CA_MiddleRight 
-- 		dotnet.addEventHandler useSceneLights "CheckedChanged" dispatchSceneLightsCheck
		
		lightLister = RS_dotNetUI.Button "lightLister" text:"Lister" dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 0)
		dotnet.addEventHandler lightLister "Click" dispatchLightListerClick
		
		indirectOnly = RS_dotNetUI.checkBox "indirectOnly" text:"Indirect Light Only" textAlign:RS_dotNetPreset.CA_MiddleLeft dockStyle:RS_dotNetPreset.DS_Fill --checkAlign:RS_dotNetPreset.CA_MiddleRight 
		
		lightingTable = RS_dotNetUI.tableLayout "lightingTable" collumns:#((dataPair type:"Percent" value:75),(dataPair type:"Percent" value:25)) \
									rows:#((dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24) \
									,(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24)) \
									dockStyle:RS_dotNetPreset.DS_Fill
		
		lightingTable.controls.add interiorScene 0 0
		lightingTable.controls.add exteriorScene 0 1
		lightingTable.controls.add useSkyLight 0 2
		lightingTable.controls.add useEmissive 0 3
-- 		lightingTable.controls.add emissiveLister 1 3
		lightingTable.controls.add useSceneLights 0 4
		lightingTable.controls.add lightLister 1 4
		lightingTable.controls.add indirectOnly 0 5
-- 		lightingTable.controls.add sceneLightsList 0 5
		
-- 		lightingTable.setColumnSpan emissiveMatsList 2
-- 		lightingTable.setColumnSpan sceneLightsList 2
		
		lightingGroup = RS_dotNetUI.GroupBox "lightingGroup" text:"Lighting Options" dockStyle:RS_dotNetPreset.DS_Fill
		lightingGroup.controls.add lightingTable
		
		colourChannelLabel = RS_dotNetUI.Label "colourChannelLabel" text:" Colour Channels" textAlign:RS_dotNetPreset.CA_MiddleLeft \
												borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill
		
		vertexColorChannel = dotnetobject "RadioButton"
		vertexColorChannel.name = "vertexColorChannel"
		vertexColorChannel.Text = "AO/Natural (Vertex Colour)"
		vertexColorChannel.dock = RS_dotNetPreset.DS_Fill
		vertexColorChannel.Checked = true
		dotnet.addEventHandler vertexColorChannel "CheckedChanged" dispatchMChannelCheck
		
		vertexIllumChannel = dotnetobject "RadioButton"
		vertexIllumChannel.name = "vertexIllumChannel"
		vertexIllumChannel.Text = "Rim/Artificial (Vertex Illum)"
		vertexIllumChannel.dock = RS_dotNetPreset.DS_Fill
-- 		vertexIllumChannel.Checked = true
		dotnet.addEventHandler vertexIllumChannel "CheckedChanged" dispatchMChannelCheck
		
		bakeRed = RS_dotNetUI.checkBox "bakeRed" text:"Red" textAlign:RS_dotNetPreset.CA_MiddleLeft dockStyle:RS_dotNetPreset.DS_Fill
		bakeRed.checked = true
		dotnet.addEventHandler bakeRed "CheckedChanged" dispatchBakeColourChannelCheck
		
		bakeGreen = RS_dotNetUI.checkBox "bakeGreen" text:"Green" textAlign:RS_dotNetPreset.CA_MiddleLeft dockStyle:RS_dotNetPreset.DS_Fill
		bakeGreen.checked = true
		dotnet.addEventHandler bakeGreen "CheckedChanged" dispatchBakeColourChannelCheck
		
		bakeBlue = RS_dotNetUI.checkBox "bakeBlue" text:"Blue" textAlign:RS_dotNetPreset.CA_MiddleLeft dockStyle:RS_dotNetPreset.DS_Fill
		bakeBlue.checked = true
		dotnet.addEventHandler bakeBlue "CheckedChanged" dispatchBakeColourChannelCheck
		
		colourChannelTable = RS_dotNetUI.tableLayout "bakeTable" collumns:#((dataPair type:"Percent" value:50),(dataPair type:"Percent" value:50),(dataPair type:"Percent" value:50)) \
									rows:#((dataPair type:"Absolute" value:24)) \
									dockStyle:RS_dotNetPreset.DS_Fill
		
		colourChannelTable.controls.add bakeRed 0 0
		colourChannelTable.controls.add bakeGreen 1 0
		colourChannelTable.controls.add bakeBlue 2 0
		
		channelTable = RS_dotNetUI.tableLayout "channelTable" collumns:#((dataPair type:"Percent" value:50)) \
									rows:#((dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24) \
									,(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24)) \
									dockStyle:RS_dotNetPreset.DS_Fill
		
		channelTable.controls.add vertexColorChannel 0 0
		channelTable.controls.add vertexIllumChannel 0 1
		channelTable.controls.add colourChannelLabel 0 2
		channelTable.controls.add colourChannelTable 0 3
		
		channelGroup = RS_dotNetUI.GroupBox "channelGroup" text:"Channel Options" dockStyle:RS_dotNetPreset.DS_Fill
		
		channelGroup.controls.add channelTable
		
		savePreset = RS_dotNetUI.Button "savePreset" text:"Save as Preset" dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 0)
		dotnet.addEventHandler savePreset "Click" dispatchSavePresetClick
		
		advPanelTableLayout = RS_dotNetUI.tableLayout "mainTableLayout" collumns:#((dataPair type:"Percent" value:50)) \
									rows:#((dataPair type:"Absolute" value:20),(dataPair type:"Absolute" value:168),(dataPair type:"Absolute" value:120),(dataPair type:"Absolute" value:24)) \
									dockStyle:RS_dotNetPreset.DS_Fill
		
		advPanelTableLayout.controls.add advPanelHeaderPanel 0 0
		advPanelTableLayout.controls.add lightingGroup 0 1
		advPanelTableLayout.controls.add channelGroup 0 2
		advPanelTableLayout.controls.add savePreset 0 3
		
		advancedPanel = RS_dotNetUI.Panel "advancedPanel" dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 1)
		advancedPanel.controls.add advPanelTableLayout
		
		bakePanelExpander = RS_dotNetUI.Label "bakePanelExpander" text:"-" size:[16,16] textAlign:RS_dotNetPreset.CA_MiddleLeft \ --size:[16,16] 
												borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Left
		bakePanelExpander.autoSize = false
		dotnet.addEventHandler bakePanelExpander "Click" dispatchBakePanelExpanderClick
		
		bakePanelHeaderLabel = RS_dotNetUI.Label "bakePanelHeaderLabel" text:"Bake Options" textAlign:RS_dotNetPreset.CA_MiddleCenter \
												borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill \
												margin:(RS_dotNetObject.paddingObject 1)
		bakePanelHeaderLabel.autoSize = false
		dotnet.addEventHandler bakePanelHeaderLabel "Click" dispatchBakePanelExpanderClick
		
		bakePanelHeaderLabel.controls.add bakePanelExpander
		
		bakePanelHeaderPanel = RS_dotNetUI.Panel "bakePanelHeaderPanel" dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 1)
		bakePanelHeaderPanel.backColor = RS_dotNetPreset.controlColour_Light
		
		bakePanelHeaderPanel.controls.add bakePanelExpander
		bakePanelHeaderPanel.controls.add bakePanelHeaderLabel
		
		bakeSceneRadio = dotnetobject "RadioButton"
		bakeSceneRadio.name = "bakeSceneRadio"
		bakeSceneRadio.Text = "Bake Scene"
		bakeSceneRadio.Checked = true
		dotnet.addEventHandler bakeSceneRadio "CheckedChanged" dispatchBakeTypeCheck
		
		bakeSelectedRadio = dotnetobject "RadioButton"
		bakeSelectedRadio.name = "bakeSelectedRadio"
		bakeSelectedRadio.Text = "Bake Selected"
		bakeSelectedRadio.Checked = false
		dotnet.addEventHandler bakeSelectedRadio "CheckedChanged" dispatchBakeTypeCheck
		
		bakePanelTableLayout = RS_dotNetUI.tableLayout "bakePanelTableLayout" collumns:#((dataPair type:"Percent" value:50)) \
									rows:#((dataPair type:"Absolute" value:20),(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24)) \
									dockStyle:RS_dotNetPreset.DS_Fill
		
		bakePanelTableLayout.controls.add bakePanelHeaderPanel
		bakePanelTableLayout.controls.add bakeSceneRadio
		bakePanelTableLayout.controls.add bakeSelectedRadio
		
		bakePanel = RS_dotNetUI.Panel "advancedPanel" dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 1)
		bakePanel.controls.add bakePanelTableLayout
		
		bake = RS_dotNetUI.Button "bake" text:"Bake" dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 0)
		dotnet.addEventHandler bake "Click" dispatchbakeClick
		
		fixEmissive = RS_dotNetUI.Button "bake" text:"Fix Emissive Faces" dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 0)
		dotnet.addEventHandler fixEmissive "Click" dispatchFixEmissiveClick
		
		mainTableLayout = RS_dotNetUI.tableLayout "mainTableLayout" collumns:#((dataPair type:"Percent" value:50)) \
									rows:#((dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24) \
									,(dataPair type:"Absolute" value:72),(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24)) \
									dockStyle:RS_dotNetPreset.DS_Fill
		
		mainTableLayout.controls.add helpButton 0 0
		mainTableLayout.controls.add presetsCombo 0 1
		mainTableLayout.controls.add advancedPanel 0 2
-- 		mainTableLayout.controls.add lightingGroup 0 1
-- 		mainTableLayout.controls.add channelGroup 0 2
		mainTableLayout.controls.add bakePanel 0 3
		mainTableLayout.controls.add bake 0 4
		mainTableLayout.controls.add fixEmissive 0 5
		
		sceneBakerForm.controls.add mainTableLayout
		
		sceneBakerForm.show maxHwnd
		
		callbacks.addScript #sceneNodeAdded "RSL_SceneBaker.lightAdded()" id:#RSL_SceneBakerCallbacks
		callbacks.addScript #nodeNameSet "RSL_SceneBaker.lightRenamed()" id:#RSL_SceneBakerCallbacks
		callbacks.addScript #selectedNodesPreDelete "RSL_SceneBaker.lightDeleted()" id:#RSL_SceneBakerCallbacks
		callbacks.addScript #radiosityProcessStopped "RSL_SceneBaker.endRadiosityLoop()" id:#RSL_SceneBakerCallbacks
		
		getDefaultSettings()
		readPresets()
		readPresets localPresets:true
		
		presetsCombo.items.addRange (for entry in presetsArray collect entry.name)
		presetsCombo.text = presetsArray[1].name
		
		setPreset presetsArray[1]
	)
)
 
-- if the global struct instance is not undefined the form is probably open so we close it 
if RSL_SceneBaker != undefined then 
( 
	try 
	( 
		RSL_SceneBaker.sceneBakerForm.close() 
	) 
	catch()
	
	try
	(
		RSL_SceneBaker.lightListerForm.close()
	)
	catch()
) 
 
RSL_SceneBaker = RSL_SceneBakeOps() 
RSL_SceneBaker.createForm() 
 