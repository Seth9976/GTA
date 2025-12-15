filein "pipeline/util/drawablelod.ms"
filein "rockstar/util/scenebaker/nightLightUtils.ms"
filein "pipeline/util/radiosity.ms"

escapeEnable = true
	
--debugPrintVal = false

global RSL_SceneBaker

struct RsSkylight
(
	skyXform = matrix3 [1,0,0] [0, 1, 0] [0, 0, 1] [0,0,0],
	multiplier = 1.0,
	skyColour = [255, 247, 235],
	coverage = 1.0,
	raysPerSample = 20,
	shadows = true,
	rayBias = 0.005
)

struct RSL_SceneBakeOps
(
	---------------------------------------------------------------------------------------------------------------------------------------
	-- Struct variables
	---------------------------------------------------------------------------------------------------------------------------------------
	
	__DEBUG__ = false,
	
	settingsXml = RsConfigGetToolsDir() + "etc/config/generic/sceneBakeSettings.xml",
	localPresetsXml = RsConfigGetLocalAppDataDir() + "sceneBakeLocalPresets.xml",
	localPresetsXmlDoc = undefined,
	ExpClass = dotNetClass "System.Xml.XPath.XPathExpression",
	
	idxDontExport = getAttrIndex "Gta Object" "Dont Export", -- dont export attribute index
	
	lightTypeArray = #("omni", "freeSpot", "targetSpot", "freeDirect", "targetDirect"),
	vertexColorChannel = true,
	vertexIllumChannel = false,
	vertexAlphaChannel = false,
	collapseStackSetting = true,
	blackenColour = false,
	blackenIllum = false,
	desaturate = false,
	bakeType = #scene,
	sceneTypes = #(#exterior, #exteriornight, #interior, #interiorsun),
	sceneType,
	dontApplyRadAttrIndex = getattrindex "Gta Object" "Dont Apply Radiosity",
	
	presetsArray = #(),
	currentPreset,
	currentSettings,
	
	validObjectArray = #(),
	bakeObjectArray = #(),
	materialArray = #(),
	emissiveObjectArray = #(),
	aDecalMeshes = #(),
	lumScale = 1500,
	
	sky_Light,
	sky_Rig,
	sky_LightCfg = RsSkylight(),
	groundPlane,
	log_exposure,
	
	qualityDefault,
	refineDefault,
	directFilterDefault,
	filterDefault,
	
	exposureType = "Logarithmic",
	brightnessDefault,
	contrastDefault,
	midTonesDefault,
	physicalScaleDefault,
	
	usedLights = #(),
	unusedLights = #(),
	allLights = #(),
	lightLayers = #(),
	lightLayerMode = #add,
	
	abort = false,
	
	--display vars
	shadedType = #object,
	vcDisplay = #none,
	
	vpMod,
	radiosityComplete = true,
	nightLightName = "NightBake_",
	
	bakeOverlayChannel = 30,
	
	proxyInternalRefObjects = #(),
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- UI variables 	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	rsHwnd,
	structUIMap = #(),
	rsn_windowPos,
	sceneBakerRollout,
	advancedOptsOpen = false,
	
	shadedVC_Object, shadedVC_Material,
	presetNames=#(),
	
	interiorScene = false,
	exteriorScene = false,
	
	useSkyLight = true,
	skyLightColour,
	
	useEmissive = false,
	emissiveLister,
	emissiveMatsList,
	
	useSceneLights = false,
	
	indirectOnly = false,
	
	savePreset,

	fixEmissive,
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- 	
	-- FUNCTIONS 	
	-- 	
	--------------------------------------------------------------------------------------------------------------------------------------- 
	
	--/////////////////////////////////////////
	-- Delete any proxy object for RsInternalRefs if any exist
	--/////////////////////////////////////////
	fn deleteProxyInternalRefObjects = 
	(
		if proxyInternalRefObjects.count > 0 then
		(
			for obj in proxyInternalRefObjects do delete obj
		)
		
		return OK
	),
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	fn findBakeLightLayers =
	(
		local lightingLayers = #()
		
		local photoLights = for lamp in lights where (hasProperty lamp "distribution") collect lamp
		
		for l = 0 to (layermanager.count - 1) do
		(
			local thisLayer = layerManager.getLayer l
			local layerNodes = #()
			thisLayer.nodes &layerNodes
			
			for item in photoLights where (findItem layerNodes item) != 0 do appendifUnique lightingLayers thisLayer.name
		)
		
		return lightingLayers
	),
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	fn chooseLightsFromLayer =
	(
		--look for layers with bake valid lights in
		lightLayers = findBakeLightLayers()
		if lightLayers.count > 0 then
		(
			createDialog ::lightSelector_UI modal:true
			local mainRolloutPos = getDialogPos ::rsn_vertexBaker
			setDialogPos ::lightSelector_UI [(mainRolloutPos.x + 30), (mainRolloutPos.y + 100)]
			
			--now collect up the lights in that layer(s) and unhide them if necessary
			if (lightLayerMode == #replace) or (lightLayerMode == #clear) then
			(
				for lamp in lights where (hasProperty lamp "distribution") do lamp.isHidden = true	
			)
			
			if not (lightLayerMode == #clear) then
			(
				for layer in lightLayers do
				(
					local thisLayer = layerManager.getLayerFromName layer
					local layerNodes = #()
					thisLayer.nodes &layerNodes
					
					for obj in layerNodes where (isKindof obj Light) and (hasProperty obj "distribution") do
					(
						obj.isHidden = false
					)
				)
			)
		)
		
		for lamp in lights where (isKindOf lamp RageLight) do lamp.isHidden = true
	),
	
	--/////////////////////////////////////////
	-- Adjust what is displayed when
	-- a preset is changed
	-- checks for any interiors before proceeding
	-- otherwise just returns
	--/////////////////////////////////////////
	fn visibilityFilter preset =
	(
		--check the type of scene we're in, just proceed with interior scenes
		if (for obj in objects where (isKindOf obj GtaMloRoom) collect obj).count == 0 then return ok
		
		--analyse the preset values for what type of scene we're baking for
		for setting in preset.settings do
		(
			case setting.name of
			(
				--if scene lights is true then unhide any photometric lights in the chosen layers
				"useSceneLights":
				(
					if setting.value == true then
					(
						chooseLightsFromLayer()
					)
					else if (sceneType == #interiorsun) then
					(
						chooseLightsFromLayer()
					)
					else
					(
						for lamp in lights where (isKindOf lamp RageLight) or (hasProperty lamp "distribution") do lamp.isHidden = true
					)
					
					CompleteRedraw()
				)
				
				"vertexColorChannel":
				(
					if setting.value == true then
					(
						--print "Setting vertex colour visible"
						for obj in objects where (isKindOf obj GeometryClass) do 
						(
							obj.showVertexColors = on
							obj.vertexColorType = 0
						)
					)
					
					CompleteRedraw()
				)
				
				"vertexIllumChannel":
				(
					if setting.value == true then
					(
						--print "Setting vertex Illum visible"
						for obj in objects where (isKindOf obj GeometryClass) do
						(
							obj.vertexColorType = 1
							obj.showVertexColors = on
						)
					)
					
					CompleteRedraw()
				)
			)
		)
	),
	
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	-- processObjectMaterial() Creates a standard material for each rage shader on the object so that the radiosity solution
	-- gathers indirect lighting.
	--------------------------------------------------------------------------------------------------------------------------------------- 	
	mapped fn processObjectMaterial object =
	(
		fn setToMat mat ignoreEmissive:false = 
		(
			local baseColour = color 127 127 127
			local ignore = false
			local isTransparent = false
			
			if isKindOf mat Rage_Shader then 
			(
				local shaderName = (RstGetShaderName mat)
				
				for item in #("*alpha*", "*decal*", "*cutout*", "*glass*", "*water*") while not isTransparent do 
				(
					isTransparent = matchPattern shaderName pattern:item
				)
				
				if ignoreEmissive do 
				(
					ignore = ((findItem GtaEmissiveList (getFilenameFile shaderName)) != 0)
				)
			)
			
			return case of 
			(
				(mat == undefined):undefined
				--ignore:mat
				isTransparent:(StandardMaterial diffuse:baseColour opacity:0)
				default:(StandardMaterial diffuse:baseColour)
			)
		)
		
		case (classOf object.material) of
		(
			
			Rage_Shader:
			(
				--store the original material for later
				--append materialArray object.material
				append materialArray (DataPair handle:object.handle material:object.material)
				
				--see if it is an emissive shader
				local isEmissive = matchPattern (RstGetShaderName object.material) pattern:"*emissive*"
				
				--new standard material for baking with
				local newMaterial = setToMat object.material
				local advMaterial = newMaterial
				
				--Advanced lighting override if its emissive
				if isEmissive then
				(
					appendIfUnique emissiveObjectArray object
					
					if useEmissive then
					(
						advMaterial = Advanced_Lighting_Override baseMaterial:newMaterial luminanceScale:lumScale
					)
				)
				
				object.material = advMaterial
			)
			
			Multimaterial:
			(
				append materialArray (DataPair handle:object.handle material:object.material)
				object.material = copy object.material
					
				for i = 1 to object.material.materiallist.count do 
				(
					local subMat = object.material.materiallist[i]
					
					local newMat = setToMat subMat
					if (subMat != newMat) do 
					(
						object.material.materiallist[i] = newMat
					)
				)
			)
		)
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
		local result = for object in array where (GetAttrClass object) == "Gta Object" and
												(classOf object) != XRefObject and
												(classOf object) != RSrefObject and
												(classOf object) != RsInternalRef and
												(superClassOf object) != helper
												collect object
		
		--now add in any ref objects with bounds greater than 2mx2m
		for object in array where (classOf object) == RsRefObject or (classOf object) == RsInternalRef do
		(
			--check bounds size
			local bbox = nodeLocalBoundingBox object
			local bbDiffX = abs(bbox[1].x - bbox[2].x)
			local bbDiffY = abs(bbox[1].y - bbox[2].y)
			if (bbDiffX * bbDiffY) > 4.0 then append result object 	--append if area greater than 4m sq.
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getValidBakeObjects() returns an array of valid objects
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getValidBakeObjects array =
	(
		local result = #()
		local pass = false
		
		gRsUlog.init "Scenebaker mesh validation" appendToFile:false
		
		for object in array do
		(
			pass = false
			
			if (GetAttrClass object) == "Gta Object" then
			(
				pass = true
			)
			else
			(
				gRsUlog.LogWarning ("Non-Valid Object: " + object.name + " is not a Gta Object")
				continue
			)
			
			if (classOf object) != XRefObject then
			(
				pass = true
			)
			else
			(
				gRsUlog.LogWarning ("Non-Valid Object: " + object.name + " is an XRefObject Object")
				continue
			)
			
			if (classOf object) != RsRefObject then
			(
				pass = true
			)
			else
			(
				gRsUlog.LogWarning ("Non-Valid Object: " + object.name + " is an RsRef Object")
				continue
			)

			if (classOf object) != RsInternalRef then
			(
				pass = true
			)
			else
			(
				gRsUlog.LogWarning ("Non-Valid Object: " + object.name + " is an RsInternalRef Object")
				continue
			)

			if (classOf object) != RsContainerLodRef then
			(
				pass = true
			)
			else
			(
				gRsUlog.LogWarning ("Non-Valid Object: " + object.name + " is an RsContainerLodRef Object")
				continue
			)

			if (superClassOf object) != helper then 
			(
				pass = true 
			)
			else
			(
				gRsUlog.LogWarning ("Non-Valid Object: " + object.name + " is a helper Object")
				continue
			)
			
			if not object.isHidden then 
			(
				pass = true 
			)
			else
			(
				gRsUlog.LogWarning ("Non-Valid Object: " + object.name + " is an hidden Object")
				continue
			)
			
			if object.isGIReceiver then 
			(
				pass = true 
			)
			else
			(
				gRsUlog.LogWarning ("Non-Valid Object: " + object.name + " is not set to receive GI, check Advanced Lighting in properties!")
				continue
			)
			
			if object.renderable then 
			(
				pass = true 
			)
			else
			(
				gRsUlog.LogWarning ("Non-Valid Object: " + object.name + " is not set to be renderable, check properties!")
				continue
			)
			
			if classOf object.material == Rage_Shader then
			(
				if (matchPattern (RstGetShaderName object.material) pattern:"water*") == false then
				(
					pass = true
				)
			)
			
			if classOf object.material == MultiMaterial then --we're looking for river shader objects
			(
				local appliedMats = RsGetModelFaceIds object
				local anyWater = for mat in appliedMats
									where mat != undefined and object.material[mat] != undefined and classOf object.material[mat] == Rage_Shader
										collect (matchPattern (RstGetShaderName object.material[mat]) pattern:"water*")
				
				local waterTest = for shd in anyWater where shd == true collect shd
				if waterTest.count != 0 then
				(
					pass = false
					gRsUlog.LogWarning ("Non-Valid Object: " + object.name + " has a river shader assigned")
				)
			)
			
			if pass then append result object
		)
		--format "bake array: %\n" result
		gRsUlog.Validate()
		
		result
	),
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	fn leachGtaAttrs obj = 
	(
		local attrClass = GetAttrClass obj
		local attrCount = GetNumAttr attrClass
	
		attrs = for i = 1 to attrCount collect GetAttr obj i
		
		--return
		attrs
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- AOSetup() Sets up the scene, creates a skylight if needed, switches off all lights or un-chosen lights.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn AOSetup =
	(
		local mapChannel = if vertexColorChannel then 0 else if vertexIllumChannel then -1 else if vertexAlphaChannel then -2 else 0
		
		meshSetMapVert = meshop.setmapvert
		polySetMapVert = polyop.setmapvert
		
		--set any helpers to be excluded fomr the lighting solution, like collision objects, to speed up calculation
		for obj in $objects where superClassOf obj == helper do obj.isGIExcluded = true
			
		--set any ref objects to be occluders only
		for obj in validObjectArray where (classOf obj) == RSrefObject or (classOf obj) == RsContainerLodRef do
		(
			obj.isGIOccluder = true
			obj.isGIReceiver = false
		)
		
		for obj in validObjectArray where (classOf obj) == RsInternalRef do
		(
			obj.isGIExcluded = true
		)
			
		for obj in bakeObjectArray do obj.vertexColorsShaded = off
		
		--setup based on sceneType
		case sceneType of
		(
			#exterior:
			(
				--set any objects to be baked to have cast shadows on
				for obj in validObjectArray do obj.isGIOccluder = true
			)
			#exteriornight:
			(
				--Check we got lights to light with
				if (for light in $lights where matchpattern ((classOf light) as String) pattern:"Free_*" == true collect light).count == 0 do
				(
					MessageBox "There are no lights for a nightbake. Will flush with black and finish" title:"No Lights"
					
					for obj in bakeObjectArray where not (obj.isGIExcluded or (getAttr obj dontApplyRadAttrIndex)) do
					(
						RSL_SceneBaker.setRadOnObject obj "blackIllum"
					)
					
					--leave early
					sceneBakerRollout.txtProcess.text = "Standby"
					
					--enable the bake button again
					sceneBakerRollout.btn_doLighting.enabled = true
					sceneBakerRollout.btn_revertLighting.enabled = false
					sceneBakerRollout.prgProcess.value = 0
					
					return false
					
				)
				
				--set any objects to be baked to have cast shadows on
				for obj in validObjectArray do obj.isGIOccluder = true
					
				--Add the vertexpaint mod to the bake selection
				--sceneBakerRollout.txtProcess.text = "Setup: Apply Vertex Paint Mod.."
				--debugPrint "Setup: Apply Vertex Paint Mod.."
				
				
				--local radiosityOption = if indirectOnly then 3 else 1
				--local colorBy = 0
				--vpMod = vertexpaint name:"LightBake" mapchannel:mapChannel lightingModel:0 colorBy:colorBy radiosityOption:radiosityOption
				select bakeObjectArray
				--addModifier bakeObjectArray vpMod 
				
			)
			#interior:
			(
				
			)
		)
		
		--Process object materials for baking
		materialArray = #()
		emissiveObjectArray = #()
		sceneBakerRollout.txtProcess.text = "Setup: Process Materials.."
		processObjectMaterial validObjectArray
		
		--------------------------------------------
		--Setup lighting for rendering
		--------------------------------------------
		fn switchLightState light state:true noGI:false =
		(
			if not light.isHidden then
			(
				case (classOf light) of
				(
					IES_Sky:
					(
						light.on = state
						if state == false then
						(
							append unusedLights light
						)
						light.isGIExcluded = noGI
					)
					RageLight:
					(
						light.lightEnabled = state
						if state == false then
						(
							append unusedLights light
						)
						light.isGIExcluded = noGI
						if __DEBUG__ then format "ragelight GI: %\n" light.isGIExcluded
					)
					RageLightInstance:
					(
						light.lightEnabled = state
						if state == false then
						(
							append unusedLights light
						)
						light.isGIExcluded = noGI
						if __DEBUG__ then format "ragelightinstance GI: %\n" light.isGIExcluded
					)
					Free_Light:
					(
						light.on = state
						if state == false then
						(
							append unusedLights light
						)
						light.isGIExcluded = noGI
					)
					Free_Area:
					(
						light.on = state
						if state == false then
						(
							append unusedLights light
						)
						light.isGIExcluded = noGI
					)
					default:
					(
						light.enabled = state
						if state == false then
						(
							append unusedLights light
						)
						light.isGIExcluded = noGI
					)
				)
			)
			else
			(
				light.isGIExcluded = true
			)
		)
		
		-----------------
		--SkyLight
		-----------------
		fn createSkylight = 
		(
			--set the default grid
			activegrid = undefined
			
			--whats the active layer
			local currentLayer = LayerManager.current
			if not currentLayer.on then
			(
				local msg = ("The sun will be created on your current active layer is hidden,\n" + \
								"This will result in a failed bake, do you want to unhide the layer now?")
							
				if (queryBox msg) then
				(
					currentLayer.on = true
				)
			)
			
			--create daylight system
			dayLightSystem = DaylightSystemFactory2.Create skyClass:IES_Sky

			--find daylightassemblyhead
			--compassNode = 
			dayLightNode = (for o in $objects where classOf o == DaylightAssemblyHead collect o)[1]
			sky_Rig = dayLightNode
			--turn sun off
			dayLightNode.sun = undefined

			--set the location for correct sun orientation
			--Los Angeles lat/Long = 34.031, -118.144
			dayLightNode.controller[#Latitude].value = 34.031
			dayLightNode.controller[#Longitude].value = -118.144
			dayLightNode.controller[#Orbital_Scale].value = 1000
			--dayLightNode.controller[#sky_cover] = 0.0
			
			--setup sky values
			sky_Light = dayLightSystem.getSky()
			--sky_Light = Skylight()
			sky_Light.color = sky_LightCfg.skyColour as color		--based off skylight.dat for now
			sky_Light.multiplier = sky_LightCfg.multiplier
			sky_Light.sky_cover = sky_LightCfg.coverage
			sky_Light.castShadows = sky_LightCfg.shadows
			sky_Light.rays_per_sample = sky_LightCfg.raysPerSample
			sky_Light.ray_bias = sky_LightCfg.raybias
			sky_Light.on  = true
		)
		
		if useSkyLight then
		(
			--Create a sky light if none exists
			if sky_Rig == undefined then
			(
				createSkylight()
				if __DEBUG__ then format "skyColour: % multiplier: % sky_cover: % castShadows: % rays_per_sample: % ray_bias: %\n" skyColour sky_Light.multiplier sky_Light.sky_cover sky_Light.castShadows sky_Light.rays_per_sample sky_Light.ray_bias
			)
		)
		
		--if we are using a sky_light then turn off any other lights whilst we bake
		--filter on sceneType
		if __DEBUG__ then format "scenetype: %\n" sceneType
		case sceneType of
		(
			#exterior:
			(
				if useSkyLight then
				(
					for light in lights where classOf light != Targetobject do
					(
						if classOf light == IES_Sky then
						(
							switchLightState light state:true noGI:false
						)
						else
						(
							switchLightState light state:false noGI:true
						)
					)
				)
			)
			
			#exteriornight:
			(
				for light in lights where (classOf light != Targetobject) and (hasProperty light "distribution") do
				(
					light.isHidden = false
					
					case (classOf light) of
					(
						--Photometrics ON
						Free_Light: switchLightState light state:true noGI:false
						Free_Linear:switchLightState light state:true noGI:false
						Free_Area:switchLightState light state:true noGI:false
						Free_Disc:switchLightState light state:true noGI:false
						Free_Sphere:switchLightState light state:true noGI:false
						Free_Cylinder:switchLightState light state:true noGI:false
						
						
						
						--Any other type OFF
						default:switchLightState light state:false noGI:true
					)
				)
			)
			
			#interior:
			(
				if __DEBUG__ then format "Baking an Interior"
				
				for light in lights where classOf light != Targetobject do
				(
					case (classOf light) of
					(
						--Photometrics ON
						Free_Light:switchLightState light state:true noGI:false
						Free_Linear:switchLightState light state:true noGI:false
						Free_Area:switchLightState light state:true noGI:false
						Free_Disc:switchLightState light state:true noGI:false
						Free_Sphere:switchLightState light state:true noGI:false
						Free_Cylinder:switchLightState light state:true noGI:false
						
						--Any other type OFF
						default:switchLightState light state:false noGI:true
					)
				)
			)
			
			#interiorsun:
			(
				if useSkyLight then
				(
					for light in lights where classOf light != Targetobject do
					(
						--print (classof light)
						case (classof light) of
						(
							
							--ON
							IES_Sky:switchLightState light state:true noGI:false
							Free_Light: switchLightState light state:true noGI:false
							Free_Linear: switchLightState light state:true noGI:false
							Free_Area: switchLightState light state:true noGI:false
							Free_Disc: switchLightState light state:true noGI:false
							Free_Sphere: switchLightState light state:true noGI:false
							Free_Cylinder: switchLightState light state:true noGI:false
							
							--OFF
							RageLight:switchLightState light state:false noGI:true
							RageLightInstance:switchLightState light state:false noGI:true
							
							default:switchLightState light state:false noGI:true
							
						)
						
					)
				)
			)
		)
		
		-----------------
		--EXPOSURE
		-----------------
		exposure = Logarithmic_Exposure_Control()
		--modify based on setting
		case exposureType of
		(
			"Linear":
			(
				Print "LINEAR!"
				exposure = Linear_Exposure_Control()
				exposure.brightness = brightnessDefault
				exposure.contrast = contrastDefault
				exposure.physicalScale = physicalScaleDefault
				exposure.colorDifferentiation = desaturate
			)
			"Logarithmic":
			(
				exposure = Logarithmic_Exposure_Control()
				exposure.brightness = brightnessDefault
				exposure.contrast = contrastDefault
				exposure.midTones = midTonesDefault
				exposure.physicalScale = physicalScaleDefault
				exposure.colorDifferentiation = desaturate
				exposure.indirectOnly = indirectOnly
				exposure.exteriorDaylight = (useSkyLight == true)
			)
			default:
			(
				exposure = Logarithmic_Exposure_Control()
				exposure.brightness = brightnessDefault
				exposure.contrast = contrastDefault
				exposure.midTones = midTonesDefault
				exposure.physicalScale = physicalScaleDefault
				exposure.colorDifferentiation = desaturate
				exposure.indirectOnly = indirectOnly
				exposure.exteriorDaylight = (useSkyLight == true)
			)
		)
		exposure.active = true
		
		if __DEBUG__ then format "ExposureType: % \n" exposure
		if __DEBUG__ then format "exp- b: % c: % m: % p: % \n" brightnessDefault contrastDefault midTonesDefault physicalScaleDefault
		
		--set the exposure
		SceneExposureControl.exposureControl = exposure
		
		-----------------
		--RADIOSITY
		-----------------
		--if we have radiosity setup already then reset it
		if sceneRadiosity.radiosity != undefined then
		(
			sceneRadiosity.radiosity.Reset true false
		)
		
		sceneRadiosity.radiosity = undefined 
		sceneRadiosity.radiosity = Radiosity()
		if __DEBUG__ then format "rad- q: % r % df % f% \n" qualityDefault refineDefault directFilterDefault filterDefault
		sceneRadiosity.radiosity.radInitialQuality = qualityDefault
		sceneRadiosity.radiosity.radGlobalRefineSteps = refineDefault
		sceneRadiosity.radiosity.radDisplayInViewport  = true
		sceneRadiosity.radiosity.radFiltering = filterDefault
		sceneRadiosity.radiosity.radDirectFiltering = directFilterDefault
		
		
		case sceneType of
		(
			#exterior:
			(
				sceneRadiosity.radiosity.includeSkylight = true
				sceneRadiosity.radiosity.shootDirectLights = false
			)
			#exteriornight:
			(
				sceneRadiosity.radiosity.includeSkylight = false
				sceneRadiosity.radiosity.shootDirectLights = true
				if __DEBUG__ then format "Shoot Direct lights: % \n" sceneRadiosity.radiosity.shootDirectLights as string
				
			)
			#interior:
			(
				sceneRadiosity.radiosity.includeSkylight = false
				sceneRadiosity.radiosity.shootDirectLights = true
			)
			#interiorsun:
			(
				sceneRadiosity.radiosity.includeSkylight = true
				sceneRadiosity.radiosity.shootDirectLights = false
			)
		)
		
		
		select bakeObjectArray
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- calculateAO() Starts the radiosity solution
	---------------------------------------------------------------------------------------------------------------------------------------
	fn calculateAO =
	(
 		--break()
		SceneRadiosity.showPanel()
		abort = false
		sceneRadiosity.radiosity.Reset true false
		sceneRadiosity.radiosity.Start()
		--debugPrint "Calculating AO"
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- Assign radiosity through vertex paint mod
	---------------------------------------------------------------------------------------------------------------------------------------
	fn pressVPAssign = 
	(
		cui.commandPanelOpen = true
		setCommandPanelTaskMode #modify
		
		if getCommandPanelTaskMode() == #modify and iskindof (modpanel.getCurrentObject()) VertexPaint do
		(
			name = "Assign" 
			if (win = windows.getChildHWND #max "Command Panel") != undefined or (win = windows.getChildHWND 0 "Command Panel") != undefined do 
			(
				if (bt = windows.getChildHWND win[1] name) != undefined do UIAccessor.PressButton bt[1]
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	--restore the materials after a rad solution Created
	---------------------------------------------------------------------------------------------------------------------------------------
	fn restoreMaterials =
	(
		--Re-apply original materials
		for item in materialArray do
		(
			obj = maxOps.getNodeByHandle item.handle
			obj.material = item.material
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	--restore the lighting to its original state before the lighting solution was calculated
	---------------------------------------------------------------------------------------------------------------------------------------
	fn restoreLighting = 
	(
		--turn lights back on which were switched off during bake
		if unusedLights.count > 0 then
		(
			for light in unusedLights where (isValidNode light == true) do
			(
				case (classof light) of
				(
					RageLight:
					(
						light.lightenabled = true
						light.isGIExcluded = false
					)
					
					RageLightInstance:
					(
						light.lightenabled = true
						light.isGIExcluded = false
					)
					
					default:
					(
						light.on = true
						light.isGIExcluded = false
					)
				)
			)
			--reset array
			unusedLights = #()
		)
		
		--Night Lights
		for light in $lights where findstring light.name nightLightName != undefined do
		(
			--turn it off
			light.baseObject.enabled = false
			light.isGIExcluded = true
		)
		
		--debugPrint "delete the skylight"
		--delete the skylight that was created by the process
		if sky_Rig != undefined then 
		(
			try
			(
				delete sky_Rig
			)
			catch()
			sky_Rig = undefined
		)
		--print "redraw viewport"
		--completeredraw()
	
	),
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	fn setRadOnObject SrcMesh colourIllum =
	(
		--check the mesh has verts and faces
		if getnumfaces SrcMesh.mesh == 0 then return false
		
		--print ("Working : " + SrcMesh.name )
		newMesh = undefined
		
		Try(ConvertToMesh SrcMesh)Catch()
		
		if colourIllum == "colour" or colourIllum == "illumination" then
		(
			Try(newMesh = radiosityMeshOps.getRadiosityMesh SrcMesh)Catch()
		)
		else
		(
			newMesh = SrcMesh
		)
			
		if newMesh == undefined then (return 0)
			
		numCPVVerts = getNumCPVVerts(newMesh.mesh)
		numOldCPVVerts = getNumCPVVerts(SrcMesh.mesh)
		numOldIllumVerts = getNumIVCVerts(SrcMesh.mesh)
		
			
		if numOldCPVVerts == 0 then
		(
			--if we are just flushing with black and there is no rad solution then numCPVVerts will be 0, so set it to the number of mesh verts
			if numCPVVerts == 0 then numCPVVerts = (getNumVerts SrcMesh.mesh)
			setNumCPVVerts SrcMesh.mesh numCPVVerts
			buildVCFaces SrcMesh.mesh
		)
		
		newVertList = #()
		newFaceList = #()
		
		for i = 1 to newMesh.numfaces do
		(
			vertA = undefined
			vertB = undefined
			vertC = undefined

			faceColour = getVCFace newMesh i
			vertA = getVertColor newMesh faceColour[1]
			vertB = getVertColor newMesh faceColour[2]
			vertC = getVertColor newMesh faceColour[3]

			faceid = i - 1
				
			append newVertList vertA
			append newVertList vertB
			append newVertList vertC
			
			append newFaceList [faceid * 3 + 1,faceid * 3 + 2,faceid * 3 + 3]
		)
		------------------------------------------------------------------------
		if colourIllum == "colour" then
		(
			setNumCPVVerts SrcMesh.mesh (newMesh.numfaces * 3)
			buildVCFaces SrcMesh.mesh
				
			for i = 1 to SrcMesh.numfaces do
			(	
				setVCFace SrcMesh.mesh i newFaceList[i]
			)
				
			for i = 1 to newVertList.count do 
			(
				setVertColor SrcMesh.mesh i newVertList[i]
			)
				
			SrcMesh.vertexColorType = #color		
			SrcMesh.showVertexColors = true			
		)
		------------------------------------------------------------------------
		if colourIllum == "illumination" then	
		(
			setNumIVCVerts SrcMesh.mesh (newMesh.numfaces * 3)
			buildIVFaces SrcMesh.mesh
			
			for i = 1 to SrcMesh.numfaces do 
			(	
				setIVFace SrcMesh.mesh i newFaceList[i]
			)
				
			for i = 1 to newVertList.count do 
			(
				setIllumVertColor SrcMesh.mesh i newVertList[i]
			)
			
			SrcMesh.vertexColorType = #illum	
			SrcMesh.showVertexColors = true
		)
		------------------------------------------------------------------------
		if colourIllum == "blackColour" then
		(
			setNumCPVVerts SrcMesh.mesh (newMesh.numfaces * 3)
			buildVCFaces SrcMesh.mesh
				
			for i = 1 to SrcMesh.numfaces do
			(	
				setVCFace SrcMesh.mesh i newFaceList[i]
			)
				
			for i = 1 to newVertList.count do 
			(
				setVertColor SrcMesh.mesh i (color 0 0 0)
			)
				
			SrcMesh.vertexColorType = #color		
			SrcMesh.showVertexColors = true	
		)
		------------------------------------------------------------------------
		if colourIllum == "blackIllum" then
		(
			setNumIVCVerts SrcMesh.mesh (newMesh.numfaces * 3)
			buildIVFaces SrcMesh.mesh
				
			for i = 1 to SrcMesh.numfaces do
			(	
				setIVFace SrcMesh.mesh i newFaceList[i]
			)
				
			for i = 1 to newVertList.count do 
			(
				setIllumVertColor SrcMesh.mesh i (color 0 0 0)
			)
				
			SrcMesh.vertexColorType = #illum		
			SrcMesh.showVertexColors = true	
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- bakeRadiosity() bakes the radiosity solution
	---------------------------------------------------------------------------------------------------------------------------------------
	fn bakeRadiosityLighting =
	(
		--check for a complete radiosity solution
		if sceneRadiosity.radiosity != undefined and sceneRadiosity.radiosity.doesSolutionExist() == true then
		(
			
			if RSL_SceneBaker.bakeObjectArray.count > 0 then
			(
				case sceneType of
				(
					#exterior:
					(
						sceneBakerRollout.prgProcess.value = 0
						for m = 1 to RSL_SceneBaker.bakeObjectArray.count do
						(
							doRadiosityForObject RSL_SceneBaker.bakeObjectArray[m] true false
							sceneBakerRollout.prgProcess.value = 100.0 * m / RSL_SceneBaker.bakeObjectArray.count
						)
					)
					
					#exteriornight:
					(
						sceneBakerRollout.prgProcess.value = 0
						for m = 1 to RSL_SceneBaker.bakeObjectArray.count do
						(
							setRadOnObject RSL_SceneBaker.bakeObjectArray[m] "illumination"
							sceneBakerRollout.prgProcess.value = 100.0 * m / RSL_SceneBaker.bakeObjectArray.count
						)
					)
					
					#interior:
					(
						sceneBakerRollout.prgProcess.value = 0
						for m = 1 to RSL_SceneBaker.bakeObjectArray.count do
						(
							setRadOnObject RSL_SceneBaker.bakeObjectArray[m] "illumination"
							sceneBakerRollout.prgProcess.value = 100.0 * m / RSL_SceneBaker.bakeObjectArray.count
						)
					)
					
					#interiorsun:
					(
						sceneBakerRollout.prgProcess.value = 0
						for m = 1 to RSL_SceneBaker.bakeObjectArray.count do
						(
							doRadiosityForObject RSL_SceneBaker.bakeObjectArray[m] true false
							sceneBakerRollout.prgProcess.value = 100.0 * m / RSL_SceneBaker.bakeObjectArray.count
						)
					)
				)
				
				--reset the radiosity solution
				sceneRadiosity.radiosity.Reset true true
				
				--Process update
				sceneBakerRollout.txtProcess.text = "Standby"
				
				--enable the bake button again
				sceneBakerRollout.btn_doLighting.enabled = true
				sceneBakerRollout.prgProcess.value = 0
			)
		)
		else
		(
			sceneBakerRollout.txtProcess.text = "Standby"
			
			--enable the bake button again
			sceneBakerRollout.btn_doLighting.enabled = true
			sceneBakerRollout.prgProcess.value = 0
			
			messagebox "Radiosity solution does not exist" title:"Error"
			RSL_SceneBaker.AOPost()
			
			--remove any RsInternalRef proxies
			deleteProxyInternalRefObjects()
			
			return false
		)
	
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- AOPost()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn AOPost =
	(
		if collapseStackSetting == true then
		(
			collapseStack validObjectArray
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- endRadiosityLoop() event callback that exits out of the radiosity loop if it's still running
	---------------------------------------------------------------------------------------------------------------------------------------
	fn endRadiosityLoop =
	(
		abort = true
		sceneRadiosity.radiosity.Stop()
		--messagebox "User Cancel" title:"Cancel"
		sceneBakerRollout.txtProcess.text = "User Abort..."
		
		case sceneType of
		(
			"#exteriornight":
			(
				--remove the vertex paint mod
				deleteModifier bakeObjectArray vpMod	
			)
			
		)
		
		restoreMaterials()
		sceneBakerRollout.txtProcess.text = "Restore Materials.."
		restoreLighting()
		sceneBakerRollout.txtProcess.text = "Restore Lighting.."
		
		--remove any RsInternalRef proxies
		deleteProxyInternalRefObjects()
		
		--remove the lightbake mod
		--for obj in bakeObjectArray do deleteModifier obj 1
		
		--reset the radiosity solution
		sceneRadiosity.radiosity.Reset true false
		
		sceneBakerRollout.txtProcess.text = "Standby"
			
		--enable the bake button again
		sceneBakerRollout.prgProcess.value = 0
		sceneBakerRollout.btn_bakeLighting.enabled = false
		sceneBakerRollout.btn_revertLighting.enabled = false
		
	),
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	fn lightingFinished = 
	(	
		--restore the materials to the pre lighting condition
		sceneBakerRollout.txtProcess.text = "Restore Materials.."
		--debugPrint "Restore Materials.."
		
		RSL_SceneBaker.restoreMaterials()
		
		sceneBakerRollout.txtProcess.text = "Restore Lighting.."
		--debugPrint "Restore Lighting.."
		RSL_SceneBaker.restoreLighting()
		
		--remove any RsInternalRef proxies
		deleteProxyInternalRefObjects()
		
		sceneBakerRollout.prgProcess.value = 0
		
		--re-enable the lighting button
		sceneBakerRollout.btn_doLighting.enabled = true
		--disable the baking button
		sceneBakerRollout.btn_revertLighting.enabled = false
		sceneBakerRollout.btn_bakeLighting.enabled = false
		
		completeredraw()
	),
	
	--/////////////////////////////////////////
	-- Create proxy meshes for occlusion during bake lighting
	--/////////////////////////////////////////
	fn createProxyInternalRefs refObjList =
	(
		free proxyInternalRefObjects
		
		for iref in refObjList do
		(
			--copy the RsInternalRef
			maxOps.CloneNodes iref newNodes:&proxyMeshes
			local proxyMesh = proxyMeshes[1]
			convertTo proxyMesh PolyMeshObject
			proxyMesh.name = proxyMesh.name  + "_BAKEPROXY"
			
			--set lighting attrs
			proxyMesh.isGIExcluded = false
			proxyMesh.isGIReceiver = false
			proxyMesh.isGIOccluder  = true
			
			--add it to the list for deleting after lighting is done
			append proxyInternalRefObjects proxyMesh
		)
		
		return OK
	),
	
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	fn bakeProcessManager = 
	(
		max hold
		setWaitCursor()
		
		with undo off with redraw off
		--with redraw off
		(
			--Process update
			sceneBakerRollout.txtProcess.text = "Working.."
			--debugPrint "Working.."
			sceneBakerRollout.prgProcess.value = 10
			windows.processPostedMessages ()
			
			RSL_SceneBaker.validObjectArray = RSL_SceneBaker.getValidObjects (geometry as array)
			
			--Process the RsInternalRefs ito geomtry that can occlude, RsInternalRefs do not currently work this way so a workaround is needed.
			--These meshes need cleaning up afterwards
			RsInternalRefList = for obj in RSL_SceneBaker.validObjectArray where (isKindoF obj RsInternalRef) collect obj
			createProxyInternalRefs RsInternalRefList
			
			if sceneBakerRollout.ckb_selected.checked then	--selected only
			(
				RSL_SceneBaker.bakeObjectArray = RSL_SceneBaker.getValidBakeObjects (selection as array)
			)
			else	--all unhidden objects
			(
				RSL_SceneBaker.bakeObjectArray = RSL_SceneBaker.getValidBakeObjects (for geo in geometry where geo.isHidden == false collect geo)	
			)
			
			--Check for naything to light
			if  RSL_SceneBaker.bakeObjectArray.count == 0 then
			(
				sceneBakerRollout.txtProcess.text = "Standby"
				--enable the bake button again
				
				sceneBakerRollout.btn_doLighting.enabled = true
				sceneBakerRollout.prgProcess.value = 0
				messagebox "Nothing valid for lighting selected" title:"Error"
				sceneBakerRollout.btn_doLighting.enabled = true
				return false
			)
			
			if RSL_SceneBaker.validObjectArray.count > 0 and RSL_SceneBaker.bakeObjectArray.count > 0 then
			(
				--Process update
				sceneBakerRollout.txtProcess.text = "Setup.."
				--debugPrint "Setup.."
				windows.processPostedMessages ()
				
				--Nurse! prep the scene for lighting
				success = RSL_SceneBaker.AOSetup()
				
				if success == false then return false
				
				--Process update
				sceneBakerRollout.txtProcess.text = "Calculating solution.."
				--debugPrint "Calculating solution.."
				sceneBakerRollout.prgProcess.value = 30
				windows.processPostedMessages()
				
				--calculate the lighting
				RSL_SceneBaker.calculateAO()
			)
		)
		
		--hide any helper objects
		for h in $helpers do h.isHidden = true
		
		if RSL_SceneBaker.validObjectArray.count == 0 then
		(
			--enable the bake button again
			sceneBakerRollout.btn_doLighting.enabled = true
			
			messageBox "There are no valid objects in the scene.\n Valid objects are exportable poly/mesh objects that are not LOD objects" title:"Error..."
			--Process update
			sceneBakerRollout.txtProcess.text = "Error!"
			--debugPrint "Error!"
			
			sceneBakerRollout.txtProcess.text = "Standby"
			--debugPrint "Standby"
			
			--enable the bake button again
			sceneBakerRollout.btn_doLighting.enabled = true
			sceneBakerRollout.prgProcess.value = 0
			
			return false
		)
		else if RSL_SceneBaker.bakeObjectArray.count == 0 then
		(
			--enable the bake button again
			sceneBakerRollout.btn_doLighting.enabled = true
			
			messageBox "There are no bakeable objects in the selection/scene.\n Bakeable objects are exportable poly/mesh objects that are not LOD objects" title:"Error..."
			--Process update
			sceneBakerRollout.txtProcess.text = "Error!"
			--debugPrint "Error!"
			
			sceneBakerRollout.txtProcess.text = "Standby"
			--debugPrint "Standby"
		
			--enable the bake button again
			sceneBakerRollout.btn_doLighting.enabled = true
			sceneBakerRollout.prgProcess.value = 0
			
			return false
		)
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
			
			--get skyLight settings
			local attributeItter = navigator.Select(ExpClass.Compile ("sceneBaker/skylightSetting/@*"))
			
			while (attributeItter.MoveNext()) do
			(
				local name = attributeItter.current.name
				local value = readValue (attributeItter.current.value as stringStream)
				
				if __DEBUG__ then format "\t% = %\n" name value
				
				case name of
				(
					/*
					"skyXform":
									(
										bits = filterString value " "
										mx3 = matrix3 bits[1] bits[2] bits[3] bits[4]
										sky_LightCfg.skyXform = mx3
									)
					*/				
					"multiplier":(sky_LightCfg.multiplier = value as float)
					"skyColour":(sky_LightCfg.skyColour = value)
					"coverage":(sky_LightCfg.coverage = value as float)
					"shadows":(sky_LightCfg.shadows = value)
					"raysPerSample":(sky_LightCfg.raysPerSample = value as float)
					"rayBias":(sky_LightCfg.rayBias = value as float)
				)
			)
			
			
			XML = undefined
			dataStream.Dispose()
		)
		else
		(
			messageBox ("sceneBakeSettings.xml cannot be found.\n" + settingsXml) title:"Warning..."
		)
	),
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	fn createLocalPresets xmlFile =
	(
		if RsMakeSurePathExists (RsConfigGetLocalAppDataDir()) then
		(
			local newXML = createFile xmlFile
			
			format "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n<sceneBaker>\n\t<presets>\n\t</presets>\n</sceneBaker>" to:newXML
			
			flush newXML
			close newXML
		)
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
			
			--close the datastream
			dataStream.Dispose()
			
			--if its local then store the xml doc in memory incase we need to mine it for info without having to reload it again
			if localPresets then localPresetsXmlDoc = XML
			
			
			--Process the XML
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
					
					--Add the settings for the preset
					if name == "name" then
					(
						preset.name = attributeItter.current.value
					)
					else
					(
						--handle raw text
						if value == undefined then --probably raw text and needs to be read so
						(
							value = attributeItter.current.value
						)
						append preset.settings (dataPair name:name value:value)
						if __DEBUG__ then format "name: % value: % \n" name value
					)
					
					--set the struct properties 
					case name of
					(
						"sceneType":(sceneType = value)
						"useSkyLight":(useSkyLight = value)
						"useSceneLights":(useSceneLights = value)
						"useEmissive":(useEmissive = value)
						"vertexColorChannel":(vertexColorChannel = value)
						"vertexIllumChannel":(vertexIllumChannel = value)
						"vertexAlphaChannel":(vertexAlphaChannel = value)
						"collapseStackSetting":(collapseStackSetting = value)
						"blackenColour":(blackenColour = value)
						"blackenIllum":(blackenIllum = value)
						"desaturate":(desaturate = value)
						"qualityDefault":(qualityDefault = value)
						"refineDefault":(refineDefault = value)
						"brightnessDefault":(brightnessDefault = value)
						"contrastDefault":(contrastDefault = value)
						"midTonesDefault":(midTonesDefault = value)
						"physicalScaleDefault":(physicalScaleDefault = value)
						"directFilterDefault":(directFilterDefault = value)
						"filterDefault":(filterDefault = value)
						"indirectOnly":(indirectOnly = value)
						"exposureType":(exposureType = value)
					)
				)
				
				append presetsArray preset
				append presetNames preset.name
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
		--print structUIMap
		for entry in preset.settings do 
		(
			--print entry.name
			local presetVar = entry.name as name
			local presetValue = entry.value
			local property = getProperty RSL_SceneBaker presetVar
			
			if __DEBUG__ then format "var: % setting: % \n" presetVar presetValue
			
			--set the struct var
			try
			(
				setProperty RSL_SceneBaker presetVar presetValue
			)
			catch
			(
				print "couldnt set struct Var"
			)
					
			if (hasProperty RSL_SceneBaker presetVar) then
			(
				
				--modify ui control accordingly using var:ui lookup
				for item in structUIMap do
				(
					--set the ui setting
					if item.var == entry.name then
					(
						--print item.var
						--checkbox control
						case (classOf item.ui) of
						(
							CheckBoxControl:
							(
								setProperty item.ui "checked" presetValue
							)
							RadioControl:
							(
								if presetVar == #vertexColorChannel and presetValue == true then
								(
									try
									(
										setProperty item.ui "state" 1	--set to vertex colour
									)
									catch()
								)
								else if presetVar == #vertexIllumChannel and presetValue == true then
								(
									try
									(
										setProperty item.ui "state" 2	--set to vertex illum
									)
									catch()
								)
								else if presetVar == #vertexAlphaChannel and presetValue == true then
								(
									try
									(
										setProperty item.ui "state" 3	--set to vertex Alpha
									)
									catch()
								)
							)
							SpinnerControl:
							(
								setProperty item.ui "value" presetValue
							)
							
							ComboBoxControl:
							(
								try(setProperty item.ui "selected" presetValue as String)catch()
							)
							
						)--case
					)--if
				)--for
			)--if
		)--for
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- Delete the supplied local preset
	---------------------------------------------------------------------------------------------------------------------------------------
	fn deletePreset preset = 
	(
		if localPresetsXmlDoc != undefined then
		(
			local root = localPresetsXmlDoc.documentElement
			local presets = root.firstchild
			nodelist = presets.Selectnodes("preset[@name = \""+preset+"\"]")
			if nodelist.count != 0 then --delete it from the local presets file
			(
				--remove any matches
				for n = 0 to (nodelist.count-1) do
				(
					theNode = dotnetobject "System.Xml.XmlNode" (nodelist.item n)
					presets.RemoveChild theNode
				)
					
				--save the file back out
				localPresetsXmlDoc.save localPresetsXml
				
				--refresh the UI and internal arrays
				--clean out the arrays before restocking
				presetsArray = #()
				presetNames = #()
		
				RSL_SceneBaker.getDefaultSettings()
				RSL_SceneBaker.readPresets()
				RSL_SceneBaker.readPresets localPresets:true
				
				--populate presets dropdown
				sceneBakerRollout.ddm_presets.items = #()
				sceneBakerRollout.ddm_presets.items = RSL_SceneBaker.presetNames
				--set current setting to the first in the list
				pName = RSL_SceneBaker.presetNames[1]
				RSL_SceneBaker.currentPreset =  RSL_SceneBaker.getPresetByName pName
				RSL_SceneBaker.setPreset RSL_SceneBaker.currentPreset
				sceneBakerRollout.ddm_presets.selection = 1
			)
			else --not found
			(
				messageBox "This preset cannot be deleted, its special" title:"Error!"
			)
			local navigator = localPresetsXmlDoc.CreateNavigator()
			local presetItter = navigator.Select(ExpClass.Compile "sceneBaker/presets/*")
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getCurrentSettingsAsPreset() Gets the current settings as a preset dataPair
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getCurrentSettingsAsPreset =
	(
		local result = dataPair name:"" settings:#()
		
		append result.settings (dataPair name:"sceneType" value:sceneType)
		append result.settings (dataPair name:"useSkyLight" value:useSkyLight)
		append result.settings (dataPair name:"useSceneLights" value:useSceneLights)
		append result.settings (dataPair name:"useEmissive" value:useEmissive)
		append result.settings (dataPair name:"vertexColorChannel" value:vertexColorChannel)
		append result.settings (dataPair name:"vertexIllumChannel" value:vertexIllumChannel)
		append result.settings (dataPair name:"vertexAlphaChannel" value:vertexAlphaChannel)
		append result.settings (dataPair name:"collapseStackSetting" value:collapseStackSetting)
		append result.settings (dataPair name:"blackenColour" value:blackenColour)
		append result.settings (dataPair name:"blackenIllum" value:blackenIllum)
		append result.settings (dataPair name:"desaturate" value:desaturate)
		append result.settings (dataPair name:"qualityDefault" value:qualityDefault)
		append result.settings (dataPair name:"refineDefault" value:refineDefault)
		append result.settings (dataPair name:"directFilterDefault" value:directFilterDefault)
		append result.settings (dataPair name:"filterDefault" value:filterDefault)
		append result.settings (dataPair name:"brightnessDefault" value:brightnessDefault)
		append result.settings (dataPair name:"contrastDefault" value:contrastDefault)
		append result.settings (dataPair name:"midTonesDefault" value:midTonesDefault)
		append result.settings (dataPair name:"physicalScaleDefault" value:physicalScaleDefault)
		append result.settings (dataPair name:"indirectOnly" value:indirectOnly)
		append result.settings (dataPair name:"exposureType" value:exposureType)
		--append result.settings (dataPair name: value:)
		
		if __DEBUG__ then print result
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
	)
	
	
	
	
)	--////////////////////////////// END OF STRUCT /////////////////////////////////////////////////////////////////////////////////////////////////////////////


--Main
--Struct instance
RSL_SceneBaker = RSL_SceneBakeOps()

--///////////////////////////////////////////
--				UI
--//////////////////////////////////////////

filein "rockstar/util/scenebaker/rsn_scenebaker_Rollout_SavePresetDialog.ms"
filein "rockstar/util/scenebaker/rsn_scenebaker_Rollout_NightBakeOperations.ms"
filein "rockstar/util/scenebaker/rsn_scenebaker_Rollout_bakeOverlay.ms"
filein "rockstar/util/scenebaker/rsn_scenebaker_Rollout_AdvancedOptions.ms"
filein "rockstar/util/RSBanner.ms"

rollout lightSelector_UI "Light Selector"
(
	label lblMsg "Pick which lights to bake with:"
	multilistbox mlbLightLayers "Layers:" items:RSL_SceneBaker.lightLayers
	local choiceSet = false
	
	group ""
	(
		button btnReplace "Replace" width:60 across:2 offset:[0, -5]
		button btnAdd "Add" width:60 offset:[0, -5]
		button btnClear "Clear" width:120
	)
	
	fn setLightLayerData mode =
	(
		local listSel = mlbLightLayers.selection as Array
		
		RSL_SceneBaker.lightLayers = for idx in listSel collect mlbLightLayers.items[idx]
		RSL_SceneBaker.lightLayerMode = mode
		--print RSL_SceneBaker.lightLayers 
		
		choiceSet = true
		try( destroyDialog lightSelector_UI )catch()
	)
	on btnAdd pressed do
	(
		setLightLayerData #add
	)
	
	on btnReplace pressed do
	(
		setLightLayerData #replace
	)
	
	on btnClear pressed do
	(
		setLightLayerData #clear	
	)
	
	on lightSelector_UI close do
	(
		if not choiceSet then RSL_SceneBaker.lightLayers = #()
	)
)

try(DestroyDialog rsn_vertexBaker) catch()
rollout rsn_vertexBaker "Vertex Baker"
(		
	--Head
	--button btnLogo tooltip:"Feedback" border:false align:#left offset:[0, 2] images:#("RockStarNorthLogo.bmp", "RockStarNorthLogo_Mask.bmp", 1, 1, 1, 1, 1, false) across:2
	--button btnHelp tooltip:"Help?" border:false align:#right offset:[0, 2] images:#("HelpIcon_32.bmp", "HelpIcon_32a.bmp", 1, 1, 1, 1, 1, false)
	--groupbox grpHeader width:192 height:46 pos:[4, 0]
	local rsn_windowPos = [0, 0]
	
	dotNetControl rsBannerPanel "System.Windows.Forms.Panel" width:rsn_vertexBaker.width height:32 pos:[0,0]	-- .NET FORM TO HOLD THE IMAGES
	local banner = makeRsBanner dn_Panel:rsBannerPanel wiki:"Scene_Baker" versionName:"Doh Ray" versionNum:2.0 filename:(getThisScriptFilename()) -- INSTANCE THE STRUCT
	
	group "Display Vertex Channel"
	(
		button btn_vcc_none "N" width: 30 across:4 tooltip:"None"
		button btn_vcc_color "C" width: 30 tooltip:"Colour"
		button btn_vcc_illum "I" width: 30 tooltip:"Illumination"
		button btn_vcc_alpha "A" width: 30 tooltip:"Alpha"
		label lb_DispCol "Display Colour:" align:#left
		radiobuttons copy_type labels:#("Object", "Material")
	)

	
	group "NightBake Setup"
	(
		button btn_NightBakeSettings "NightBake Operations" width:170 height:20
	)
	
	group "Vertex Bake"
	(
		dropdownlist ddm_presets "" items:RSL_SceneBaker.presetNames width:150 across:2
		button btn_killPreset "-" width:20  align:#right
		button btn_advancedOpts "Advanced Options" width:170
		checkbox ckb_selected "Bake Selected Only" align:#center checked: true
		button btn_doLighting "Do Lighting" width:170 height:30
		button btn_revertLighting "Revert" width:170 height:20 enabled:false
		button btn_bakeLighting "Bake Result" width:170 height:30 enabled:false
		--button btn_bake "Bake To Vertex" width:170 height: 30
	)
	
	group "Process"
	(
		progressbar prgProcess value:0 color:green
		edittext txtProcess text:"Standby" readonly:true
	)
	
	subrollout bakeOverlay width:190 height:25 offset:[-8, 0] rolledup:false
	--subrollout nightBakeControl width:190 height:25 offset:[-8, 0] rolledup:false
	
	--//////////////////////
	--Events dear boy
	--//////////////////////
	
	------------------------------
	--on open
	------------------------------
	on rsn_vertexBaker open do
	(		
		if RSL_SceneBaker.__DEBUG__  == true then (openLog (RsConfigGetLogDir() + "ListenerLog_SceneBaker.txt"))
			
		--banner setup
		if gRsIsOutSource == false then
		(
			--sync the settings
			if gRsPerforce.connected() == false then gRsPerforce.connect()
			gRsPerforce.p4.run "sync" #(RSL_SceneBaker.settingsXml)
			banner.setup()
		)
		
		--create struct var-ui control mappings
		append RSL_SceneBaker.structUIMap (DataPair var:"sceneType" ui:vb_advancedOptions.ddl_sceneTypes)
		append RSL_SceneBaker.structUIMap (DataPair var:"useSkyLight" ui:vb_advancedOptions.ckb_skyLight)
		--append RSL_SceneBaker.structUIMap (DataPair var:"useSceneLights" ui:vb_advancedOptions.ckb_useSceneLights)
		append RSL_SceneBaker.structUIMap (DataPair var:"useEmissive" ui:vb_advancedOptions.ckb_emissive)
		append RSL_SceneBaker.structUIMap (DataPair var:"indirectOnly" ui:vb_advancedOptions.ckb_indirectOnly)
		append RSL_SceneBaker.structUIMap (DataPair var:"vertexColorChannel" ui:vb_advancedOptions.rbtn_channel)
		append RSL_SceneBaker.structUIMap (DataPair var:"vertexIllumChannel" ui:vb_advancedOptions.rbtn_channel)
		append RSL_SceneBaker.structUIMap (DataPair var:"vertexAlphaChannel" ui:vb_advancedOptions.rbtn_channel)
		append RSL_SceneBaker.structUIMap (DataPair var:"collapseStackSetting" ui:vb_advancedOptions.ckb_collapseStack)
		--append RSL_SceneBaker.structUIMap (DataPair var:"blackenColour" ui:vb_advancedOptions.ckb_blackColour)
		--append RSL_SceneBaker.structUIMap (DataPair var:"blackenIllum" ui:vb_advancedOptions.ckb_blackIllumination)
		append RSL_SceneBaker.structUIMap (DataPair var:"desaturate" ui:vb_advancedOptions.ckb_desaturate)
		append RSL_SceneBaker.structUIMap (DataPair var:"qualityDefault" ui:vb_advancedOptions.spnQuality)
		append RSL_SceneBaker.structUIMap (DataPair var:"refineDefault" ui:vb_advancedOptions.spnRefineAll)
		append RSL_SceneBaker.structUIMap (DataPair var:"directFilterDefault" ui:vb_advancedOptions.spnDirectLight)
		append RSL_SceneBaker.structUIMap (DataPair var:"filterDefault" ui:vb_advancedOptions.spnIndirectLight)
		append RSL_SceneBaker.structUIMap (DataPair var:"brightnessDefault" ui:vb_advancedOptions.spnBrightness)
		append RSL_SceneBaker.structUIMap (DataPair var:"contrastDefault" ui:vb_advancedOptions.spnContrast)
		append RSL_SceneBaker.structUIMap (DataPair var:"midTonesDefault" ui:vb_advancedOptions.spnMidTones)
		append RSL_SceneBaker.structUIMap (DataPair var:"physicalScaleDefault" ui:vb_advancedOptions.spnPhysicalScale)
		append RSL_SceneBaker.structUIMap (DataPair var:"exposureType" ui:vb_advancedOptions.lblExposureType)
		--append RSL_SceneBaker.structUIMap (DataPair var: ui:vb_advancedOptions.)
		
		
		RSL_SceneBaker.getDefaultSettings()
		RSL_SceneBaker.readPresets()
		RSL_SceneBaker.readPresets localPresets:true
		
		--populate presets dropdown
		ddm_presets.items = RSL_SceneBaker.presetNames
		--set current setting to the first in the list
		pName = RSL_SceneBaker.presetNames[1]
		
		RSL_SceneBaker.currentPreset =  RSL_SceneBaker.getPresetByName pName
		RSL_SceneBaker.setPreset RSL_SceneBaker.currentPreset
		
		--ui settings for struct properties
		if ckb_selected.checked == true then
		(
			RSL_SceneBaker.bakeType = #selected
		)
		else
		(
			RSL_SceneBaker.bakeType = #scene
		)
		
		sceneRadiosity.radiosity = undefined
		
		--set display option by current scene setting
		if displayColor.shaded == #Object then
		(
			copy_type.state = 1
		)
		else if displayColor.shaded == #Material then
		(
			copy_type.state = 2
		)
		
		--set light and colour channel visibility
		RSL_SceneBaker.visibilityFilter RSL_SceneBaker.currentPreset
		
		--initial rollout pos
		rsn_windowPos = GetDialogPos rsn_vertexBaker
		
	)
	
	------------------------------
	--on close
	------------------------------
	on rsn_vertexBaker close do
	(
		try
		(
			DestroyDialog vb_advancedOptions
			DestroyDialog vb_SavePresetDialog
		)
		catch()
		
		--callbacks.removeScripts id:#scenebaker
		callbacks.removeScripts id:#scenebaker
		
		if RSL_SceneBaker.__DEBUG__  == true then closeLog()
		
		gc light:true	
	)
	
	--------------------------------------
	--on resize (minimize)
	--------------------------------------
	on rsn_vertexBaker resized arg do
	(
		if arg == [0, 0] then --minimized
		(
			--check if the advanced or preset naming panel are open and get rid of them while minimized
			--if vb_advancedOptions.open then RSL_SceneBaker.advancedOptsOpen = true
			DestroyDialog vb_advancedOptions
			DestroyDialog vb_SavePresetDialog
		)
		
		else
		(
			if RSL_SceneBaker.advancedOptsOpen == true then
			(
				try(rsn_windowPos  = (GetDialogPos rsn_vertexBaker)) catch()
				CreateDialog vb_advancedOptions 250 510 style:#(#style_sysmenu, #style_toolwindow)
				rsn_windowPos = GetDialogPos rsn_vertexBaker
				SetDialogPos vb_advancedOptions [rsn_windowPos[1]+220,rsn_windowPos[2]]
			)
		)
	)
	
	--------------------------------
	--on NightBake Setup
	--------------------------------
	on btn_NightBakeSettings pressed do
	(
		try(DestroyDialog vb_NightBakeSetup) catch()
		createDialog vb_NightBakeSetup 200 220 style:#(#style_sysmenu, #style_toolwindow)
		SetDialogPos vb_NightBakeSetup [rsn_windowPos[1],rsn_windowPos[2]]
	)
	
	-------------------------------
	--preset changed
	-------------------------------
	on ddm_presets selected arg do
	(
		local pName = RSL_SceneBaker.presetNames[arg]
		local token = RSL_SceneBaker.getPresetByName pName
		--format "token %\n" token
		i = findItem RSL_SceneBaker.presetNames pName
		--print RSL_SceneBaker.presetNames[i]
		RSL_SceneBaker.setPreset token
		RSL_SceneBaker.currentPreset = token
		RSL_SceneBaker.visibilityFilter token
	)
	
	on btn_killPreset pressed do
	(
		--get highlighted preset and check against locally stored presets
		killCandidate = ddm_presets.selected
		RSL_SceneBaker.deletePreset killCandidate
	)
	
	-------------------------------
	--Advanced opts window
	-------------------------------
	on btn_advancedOpts pressed do 
	(
		--close if it its already open on button press
		if vb_advancedOptions.open then
		(
			try
			(
				DestroyDialog vb_advancedOptions
				RSL_SceneBaker.advancedOptsOpen = false
				return 0
			)
			catch()
		)
		
		--open the window
		RSL_SceneBaker.advancedOptsOpen = true
		--try(rsn_windowPos  = (GetDialogPos rsn_vertexBaker)) catch()
		try(DestroyDialog vb_advancedOptions) catch()
		createDialog vb_advancedOptions 250 535 style:#(#style_sysmenu, #style_toolwindow)
		SetDialogPos vb_advancedOptions [rsn_windowPos[1]+220,rsn_windowPos[2]]
			
		--set controls to current preset
		RSL_SceneBaker.setPreset RSL_SceneBaker.currentPreset
		--RSL_SceneBaker.setPreset token
	)
	
	-------------------------------
	--do the shake n bake
	-------------------------------
	on btn_doLighting pressed do
	(
		--check fro existing skylights and prompt to delete them
		oldSkyLights = #()
		for l in $lights do
		(
			case (classOf l) of
			(
				SkyLight: append oldSkyLights l
				IES_Sky: append oldSkyLights l
				IES_Sun: append oldSkyLights l
			)
		)
		
		fn deleteDaylightSys =
		(
			lightbits = #()
			for o in $objects where classOf o == DaylightAssemblyHead do
			(
				for kid in o.children do join lightbits kid
				append lightbits o.parent
				append lightbits o
			)
			--print lightbits
			for lb in lightbits where isValidNode lb == true do delete lb
		)
		
		if oldSkyLights.count != 0  then --prompt to delete
		(
			remove = queryBox "There seems to be old skylights in this scene.\nShall they be removed before continuing?" title:"Remove old sklights?"
			if remove then
			(
				print "removing"
				for l in oldSkyLights do
				(
					case (classOf l) of
					(
						SkyLight: delete l
						IES_Sky:
						(
							--print "IES_Sky"
							deleteDaylightSys()
						)
						
						IES_Sun:
						(
							--print "IES_Sun"
							deleteDaylightSys()
						)
						
					)
				)
			)
		)
		
		--trigger bake process
		btn_doLighting.enabled = false
		
		--btn_bakeLighting.enabled = true
		btn_revertLighting.enabled = true
		RSL_SceneBaker.bakeProcessManager()
		
	)
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	on btn_revertLighting pressed do
	(
		--debugPrint "RSL_SceneBaker.endRadiosityLoop() called..."
		RSL_SceneBaker.endRadiosityLoop()
		btn_doLighting.enabled = true
	)
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	on btn_bakeLighting pressed do
	(
		--debugPrint "RSL_SceneBaker.bakeRadiosityLighting() called.."
		RSL_SceneBaker.bakeRadiosityLighting()
		--debugPrint "RSL_SceneBaker.lightingFinished() called.."
		RSL_SceneBaker.lightingFinished()
		
		txtProcess.text = "Standby"
		
		--debugPrint "-----------------PROCESS END--------------------"
		if __DEBUG__ == true then closeLog()
	)
	
	--------------------------------------
	-- Bake Blending
	--------------------------------------
	
	
	--------------------------------------
	-- Vertex colour channel changes
	--------------------------------------
	on btn_vcc_none pressed do
	(
		for i in $selection do 
		(
			i.showVertexColors = off
		)
	)
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	on btn_vcc_color pressed do
	(
		for i in $selection where isKindOf i GeometryClass do 
		(
			i.showVertexColors = on
			i.vertexColorType = 0
			
		)
	)
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	on btn_vcc_illum pressed do
	(
		for i in $selection where isKindOf i GeometryClass do 
		(
			i.vertexColorType = 1
			i.showVertexColors = on
			
		)
	)
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	on btn_vcc_alpha pressed do
	(
		for i in $selection where isKindOf i GeometryClass do 
		(
			i.vertexColorType = 2
			i.showVertexColors = on
			
		)
	)
	
	--------------------------------------
	-- Model display mode
	--------------------------------------
	on copy_type changed arg do
	(
		if arg == 1 then
		(
			displayColor.shaded = #Object
			copy_type.state = 1
		)
		else if arg == 2 then
		(
			displayColor.shaded = #Material
			copy_type.state = 2
		)
	)
	
	-------------------------------------
	--Post Bake
	------------------------------------
	on btn_PostBake pressed do
	(
		createDialog PostBake 320 480
		addSubRollout PostBake.Roll VertRoll rolledup:false
		addSubRollout PostBake.Roll LightingRoll rolledup:false
	)
)

RSL_SceneBaker.rsn_windowPos=(GetDialogPos rsn_vertexBaker)
createDialog rsn_vertexBaker 200 480 style:#(#style_titlebar, #style_minimizebox, #style_sysmenu)

if RSL_SceneBaker.rsn_windowPos != [0,0] AND RSL_SceneBaker.rsn_windowPos != undefined do SetDialogPos rsn_vertexBaker RSL_SceneBaker.rsn_windowPos
RSL_SceneBaker.sceneBakerRollout = rsn_vertexBaker

callbacks.removeScripts id:#scenebaker
callbacks.addScript #radiosityProcessDone "rsn_vertexBaker.btn_bakeLighting.enabled=true;rsn_vertexBaker.prgProcess.value=60;rsn_vertexBaker.txtProcess.text=\"Ready to bake! \"" id:#scenebaker
callbacks.addScript #selectionSetChanged "vb_BakeOverlay.selectionChanged()"id:#scenebaker
addSubRollout rsn_vertexBaker.bakeOverlay vb_BakeOverlay rolledup:true
--addSubRollout rsn_vertexBaker.nightBakeControl vb_NightBakeSetup rolledup:true
