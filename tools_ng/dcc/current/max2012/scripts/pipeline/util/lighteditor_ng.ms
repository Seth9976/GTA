--Light Editor
--Kevin Weinberg ©2010 Rockstar San Diego
--Tool connects to the Remote Console, sending data into the game for real-time updating for lights.

filein "rockstar/export/settings.ms"
filein "pipeline/util/math.ms"

global lightEditorInstanceNG

struct LightAttributeWidgetMapNG
(
	private
	lightWidgetMap = #(
		#("1", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 00"),
		#("2", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 01"),
		#("3", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 02"),
		#("4", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 03"),
		#("5", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 04"),
		#("6", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 05"),
		#("7", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 06"),
		#("8", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 07"),
		#("9", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 08"),
		#("10", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 09"),
		#("11", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 10"),
		#("12", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 11"),
		#("13", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 12"),
		#("14", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 13"),
		#("15", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 14"),
		#("16", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 15"),
		#("17", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 16"),
		#("18", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 17"),
		#("19", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 18"),
		#("20", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 19"),
		#("21", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 20"),
		#("22", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 21"),
		#("23", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 22"),
		#("24", "_LiveEdit_/Lights Edit/Light Source/Hours light is on/Hour 23"),
		
		#("Cast Static Object Shadow", "_LiveEdit_/Lights Edit/Light Source/Flags/Cast Static Shadows"),
		#("Cast Dynamic Object Shadow", "_LiveEdit_/Lights Edit/Light Source/Flags/Cast Dynamic Shadows"),
		#("Calc From Sunlight", "_LiveEdit_/Lights Edit/Light Source/Flags/Calc From sun"),
		#("Volume Drawing", "_LiveEdit_/Lights Edit/Light Source/Flags/Draw volume"),
		#("No Specular", "_LiveEdit_/Lights Edit/Light Source/Flags/No specular"),
		#("Enable Buzzing", "_LiveEdit_/Lights Edit/Light Source/Effects/Buzzing"), 
		#("Force Buzzing", "_LiveEdit_/Lights Edit/Light Source/Effects/Forced Buzzing"), 
		#("Corona Only", "_LiveEdit_/Lights Edit/Light Source/Flags/Corona only"),

		#("Volume Intensity", "_LiveEdit_/Lights Edit/Light Source/Volume/Volume intensity"),
		#("Volume Size", "_LiveEdit_/Lights Edit/Light Source/Volume/Volume size scale"), 
		
		#("Light Fade Distance", "_LiveEdit_/Lights Edit/Light Source/Cutoff distances/Light"),
		#("Shadow Fade Distance", "_LiveEdit_/Lights Edit/Light Source/Cutoff distances/Shadow"),
		#("Specular Fade Distance", "_LiveEdit_/Lights Edit/Light Source/Cutoff distances/Specular"),
		#("Volume Fade Distance", "_LiveEdit_/Lights Edit/Light Source/Cutoff distances/Volumetric"),
		
		#("Corona size", "_LiveEdit_/Lights Edit/Light Source/Corona/Corona size"),
		#("Corona Intensity", "_LiveEdit_/Lights Edit/Light Source/Corona/Corona intensity"),
		#("Corona Z-Bias", "_LiveEdit_/Lights Edit/Light Source/Corona/Corona z bias"),
		
		#("Shadow Near Clip", "_LiveEdit_/Lights Edit/Light Source/Shadows/Shadow near clip")
	),	

	public
	fn GetWidgetName attribute = 
	(
		for index = 1 to lightWidgetMap.count do
		(
			attributeName = lightWidgetMap[index][1]
			widgetName = lightWidgetMap[index][2]
			if attribute == attributeName then
			(
				return widgetName
			)
		)
		
		return undefined
	)
)

struct LightAttributeValidationMapNG
(
	private
	lightValidationMap = #(
		#(lightEditorInstanceNG.LightFalloffMaxWidgetName, 0.01, 200),
		#(lightEditorInstanceNG.LightIntensityWidgetName, 0.0, 100.0)
	),
	
	public
	fn GetWidgetMinValue widgetName =
	(
		for widgetIndex = 1 to lightValidationMap.count do
		(
			if widgetName == lightValidationMap[widgetIndex][1] then
			(
				return lightValidationMap[widgetIndex][2]
			)
		)
		
		return undefined
	),
	
	fn GetWidgetMaxValue widgetName = 
	(
		for widgetIndex = 1 to lightValidationMap.count do
		(
			if widgetName == lightValidationMap[widgetIndex][1] then
			(
				return lightValidationMap[widgetIndex][3] --Corresponds to the maximum value
			)
		)
		
		return undefined
	),
	
	fn Validate widgetName widgetValue = 
	(
		if classof(widgetValue) == float then
		(
			local minValue = GetWidgetMinValue widgetName
			local maxValue = GetWidgetMaxValue widgetName
			if minValue == undefined and maxValue == undefined then
			(
				return true
			)
			
			if widgetValue < minValue or widgetValue > maxValue then
			(
				MessageBox ("Value " + widgetValue as string + " is invalid for the widget \"" + widgetName + "\".  The value must be between " + minValue as string + " and " + maxValue as string + ".  This value is ignored until changed to become valid.") 
				return false
			)
		)
		
		return true 
	)
)

struct LightEditorStructNG
(
	startingPosition_Manual =  (dotNetClass "System.Windows.Forms.FormStartPosition").Manual,
	dockStyle_Fill = (dotNetClass "System.Windows.Forms.DockStyle").Fill,
	formBorderStyle_FixedToolWindow = (dotNetClass "System.Windows.Forms.FormBorderStyle").FixedToolWindow,
	Font_Calibri = dotNetObject "System.Drawing.Font" "Calibri" 12,
	RGB_BackroundGrey = (dotNetClass "System.Drawing.Color").fromARGB 64 64 64,
	buttonActiveColour = (dotNetClass "System.Drawing.Color").fromARGB 192 127 0,
	DropDownList = (dotNetClass "System.Windows.Forms.ComboBoxStyle").DropDownList,
	windowClr = (colorMan.getColor #background) * 255,
	maxBackColor = (dotNetClass "System.Drawing.Color").FromArgb windowClr[1] windowClr[2] windowClr[3],
	lightSelectionStatus = undefined,
	successColour = (dotNetClass "System.Drawing.Color").fromARGB 0 255 0,
	errorColour = (dotNetClass "System.Drawing.Color").fromARGB 255 0 0,
	
	-- User Interface Controls
	mainForm,
	mainPanel,
	connectButton,
	displayComboBox,
	
	-- User Interface Settings
	formDefaultWidth = 150,
	formDefaultHeight = 360,
	
	maxWidth = formDefaultWidth,
	maxHeight = formDefaultHeight,
	
	minWidth = formDefaultWidth,
	minHeight = formDefaultHeight,
	
	defaultButtonWidth = 138,
	defaultButtonHeight = 25,
	
	defaultLinkLabelWidth = 30,
	defaultLinkLabelHeight = 15,
		
	--Limits for the Current Time Override text box.
	MinimumHour = 0.0,
	MaximumHour =24.0,
	
	--These values match the grcLightType enumeration in light.h.
	OmniLightEnumeration = "LIGHT_TYPE_POINT",
	DirectionalLightEnumeration = "LIGHT_TYPE_SPOT",
	SpotLightEnumeration = "LIGHT_TYPE_SPOT",
	CapsuleLightEnumeration = "LIGHT_TYPE_CAPSULE",
	
	FallbackFalloffExponent = 8.0,
	FallbackFalloffDistance = 10.0,
	
	--If any of the Light Editor widgets' names change, these strings must be updated.

	LightWidgetGroup 							= "_LiveEdit_/Lights Edit",
	CreateLightsWidgetName 				= "_LiveEdit_/Lights Edit/Create light editing widgets",
	EnableLightsWidgetName 				= "_LiveEdit_/Lights Edit/Enable light editing",
	FocusOnLightWidgetName 				= "_LiveEdit_/Lights Edit/Debug/Focus on current light",

	LightTypeWidgetName 					= "_LiveEdit_/Lights Edit/Light Source/Light type",
	LightColourWidgetName 					= "_LiveEdit_/Lights Edit/Light Source/Colour",
	LightIntensityWidgetName 				= "_LiveEdit_/Lights Edit/Light Source/Intensity",
	LightFalloffMaxWidgetName 			= "_LiveEdit_/Lights Edit/Light Source/Falloff distance",
	LightFalloffExponentWidgetName 	= "_LiveEdit_/Lights Edit/Light Source/Falloff exponent",

	PositionXWidgetName 					= "_LiveEdit_/Lights Edit/Light Source/Position - Direction - Tangent/Position X",
	PositionYWidgetName 					= "_LiveEdit_/Lights Edit/Light Source/Position - Direction - Tangent/Position Y",
	PositionZWidgetName 					= "_LiveEdit_/Lights Edit/Light Source/Position - Direction - Tangent/Position Z",
	
	DirectionXWidgetName 					= "_LiveEdit_/Lights Edit/Light Source/Position - Direction - Tangent/Direction X",
	DirectionYWidgetName 					= "_LiveEdit_/Lights Edit/Light Source/Position - Direction - Tangent/Direction Y",
	DirectionZWidgetName 					= "_LiveEdit_/Lights Edit/Light Source/Position - Direction - Tangent/Direction Z",
	
	TangentXWidgetName 					= "_LiveEdit_/Lights Edit/Light Source/Position - Direction - Tangent/Tangent X",
	TangentYWidgetName 					= "_LiveEdit_/Lights Edit/Light Source/Position - Direction - Tangent/Tangent Y",
	TangentZWidgetName 					= "_LiveEdit_/Lights Edit/Light Source/Position - Direction - Tangent/Tangent Z",
	
	LightConeInnerWidgetName 			= "_LiveEdit_/Lights Edit/Light Source/Spot/Cone inner",
	LightConeOuterWidgetName 			= "_LiveEdit_/Lights Edit/Light Source/Spot/Cone outer",
	
	CapsuleExtentWidgetName 			= "_LiveEdit_/Lights Edit/Light Source/Capsule/Capsule extent",
	
	ShadowBlurWidgetName				= "_LiveEdit_/Lights Edit/Light Source/Shadows/Shadow Blur",
		
	CullingPlaneEnableWidgetName 		= "_LiveEdit_/Lights Edit/Light Source/Culling plane/Enable",
	CullingPlaneXWidgetName 				= "_LiveEdit_/Lights Edit/Light Source/Culling plane/X",
	CullingPlaneYWidgetName 				= "_LiveEdit_/Lights Edit/Light Source/Culling plane/Y",
	CullingPlaneZWidgetName 				= "_LiveEdit_/Lights Edit/Light Source/Culling plane/Z",
	CullingPlaneDistanceWidgetName 	= "_LiveEdit_/Lights Edit/Light Source/Culling plane/Dist",
	
	VolumeOuterColourWidgetName		= "_LiveEdit_/Lights Edit/Light Source/Volume/Volume outer colour",
	VolumeIntensityWidgetName			= "_LiveEdit_/Lights Edit/Light Source/Volume/Volume outer intensity",
	VolumeExponentWidgetName			= "_LiveEdit_/Lights Edit/Light Source/Volume/Volume outer exponent",

	VolumeOuterColourSwitchWidgetName = "_LiveEdit_/Lights Edit/Light Source/Flags/Use volume outer colour",

	--Display Option Widgets
	LightShowMeshWidgetName 			= "_LiveEdit_/Lights Edit/Mesh display options/Show light mesh",
	LightHiResMeshWidgetName 			= "_LiveEdit_/Lights Edit/Mesh display options/Use hi-res light mesh",
	LightWireframeWidgetName 			= "_LiveEdit_/Lights Edit/Mesh display options/Wireframe",
	
	LightCostWidgetName						= "_LiveEdit_/Lights Edit/Light Cost/Show light cost",
	
	LightFlashinessName					= "_LiveEdit_/Lights Edit/Light Source/Effects/Flashiness",
	
	CreateTimeCycleWidgetName 		= "TimeCycle/Create Timecycle Widgets",
	TimeOverrideWidgetName 				= "TimeCycle/Game/Weather and Time Overrides/Override Time",
	CurrentTimeOverrideWidgetName 	= "TimeCycle/Game/Weather and Time Overrides/Curr Time",
	
	DisplayOptions 								= #( "Wireframe", "Hi-Res Wireframe", "Solid", "Hi-Res Solid", "None"), -- The order of these are dependent in the SelectedIndex of the corresponding drop down.
	HelpLinkURL 									= "https://devstar.rockstargames.com/wiki/index.php/Lights#Real-Time_Editing",
	
	flashinessValueMap = #(
		"FL_CONSTANT",
		"FL_RANDOM",
		"FL_RANDOM_OVERRIDE_IF_WET",
		"FL_ONCE_SECOND",
		"FL_TWICE_SECOND",
		"FL_FIVE_SECOND",
		"FL_RANDOM_FLASHINESS",
		"FL_OFF",
		"FL_UNUSED1",
		"FL_ALARM",
		"FL_ON_WHEN_RAINING",
		"FL_CYCLE_1",
		"FL_CYCLE_2",
		"FL_CYCLE_3",
		"FL_DISCO",
		"FL_CANDLE",
		"FL_PLANE",
		"FL_FIRE"
	),

	----
	CutsceneDebugLightsWidgetName = "Cut Scene Debug/Current Scene/Debug Display/Debug Display/Lights",
	CutsceneLightSelectionWidgetName = "Cut Scene Debug/Current Scene/Light Editing/Light Selector",
	
	CutsceneOverridePosition = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Override Position",
	CutsceneOverrideDirection = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Override Direction",
	CutsceneOverrideColour = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Override Color",
	CutsceneOverrideIntensity = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Override Intensity",
	CutsceneOverrideFalloff = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Override FallOff",
	CutsceneOverrideConeAngle = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Override ConeAngle",
	CutsceneOverrideInnerConeAngle = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Override Inner ConeAngle",
	CutsceneOverrideExpFalloff = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Override FallOff Exponent",
	
	CutsceneLightPosition = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Position",
	CutsceneLightDirection = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Direction",
	CutsceneLightColour = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Color",
	CutsceneLightIntensity = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Intensity",
	CutsceneLightFalloff = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/FallOff",
	CutsceneLightConeAngle = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/ConeAngle (degrees)",
	CutsceneLightInnerConeAngle = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Inner ConeAngle (degrees)",
	CutsceneLightExpFalloff = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Exponent FallOff",

	-- Attributes / Flags
	CutsceneLightOverrideLightFlags = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/Over write light flags",
	CutsceneLightVolumeIntensity = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Volume/Volume Intensity",
	CutsceneLightVolumeSizeScale = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Volume/Volume Size Scale ",
	CutsceneLightCoronaSize = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Corona/Corona Size",
	CutsceneLightCoronaIntensity = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Corona/Corona Intensity",
	CutsceneLightCoronaZBias = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Corona/Corona Z Bias",
	CutsceneLightCastStaticObjectShadow = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/Cast Static Object Shadow",
	CutsceneLightCastDynamicObjectShadow = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/Cast Dynamic Object Shadow",
	CutsceneLightEnableBuzzing = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/Enable Buzzing",
	CutsceneLightForceBuzzing = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/Force Buzzing",
	CutsceneLightCalcFromSun = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/Calculate From Sun",
	CutsceneLightReflector = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/Reflector",
	CutsceneLightDiffuser = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/Diffuser",
	CutsceneLightDontLightAlpha = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/Dont Light Alpha",
	CutsceneLightCalcByAmbient = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/Calc by Ambient",
	CutsceneLightDrawVolume = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/Draw Volume",
	CutsceneLightNoSpecular = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/No Specular",
	CutsceneLightCoronaOnly = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/Corona Only",
	CutsceneLightUseAsPedLight = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/Use As Ped Light",
	CutsceneLightUseIntensityAsMultiplier = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/Use Internsity As Multiplier",
	CutsceneLightInteriorAndExterior = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/Interior And Exterior",
	CutsceneLightRenderNotInReflection = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/Render not In Reflection",
	CutsceneLightRenderOnlyInReflection = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Light Flags/Render only In Reflection",
	CutsceneLightOverrideHourFlags = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Over write light time flags",
	CutsceneLightHour1 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 1",
	CutsceneLightHour2 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 2",
	CutsceneLightHour3 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 3",
	CutsceneLightHour4 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 4",
	CutsceneLightHour5 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 5",
	CutsceneLightHour6 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 6",
	CutsceneLightHour7 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 7",
	CutsceneLightHour8 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 8",
	CutsceneLightHour9 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 9",
	CutsceneLightHour10 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 10",
	CutsceneLightHour11 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 11",
	CutsceneLightHour12 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 12",
	CutsceneLightHour13 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 13",
	CutsceneLightHour14 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 14",
	CutsceneLightHour15 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 15",
	CutsceneLightHour16 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 16",
	CutsceneLightHour17 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 17",
	CutsceneLightHour18 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 18",
	CutsceneLightHour19 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 19",
	CutsceneLightHour20 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 20",
	CutsceneLightHour21 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 21",
	CutsceneLightHour22 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 22",
	CutsceneLightHour23 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 23",
	CutsceneLightHour24 = "Cut Scene Debug/Current Scene/Light Editing/Selected Light/Hour Flags/Hour 24",
	
	-- Internal Variables
	isConnected = false,
	selectedLight = undefined,
	prevLightType = undefined,

	connectionTimer = undefined, --Timer used to periodically verify that a connection has occurred.
	timerInterval = 5000, --Tick every 5,000 milliseconds 
	overrideTimeTextBox = undefined, 
	focusOnLightButton = undefined,
	lightCostButton = undefined,
	optionsPanel = undefined,
	displayComboBox = undefined,
	currentParent = undefined,
	lightStatusText = undefined,
	lightGuidMap = #(),
	disableChangeEvents = false,
	cutsceneModeCheckBox = undefined,
	
	foundGUID = 0,
	
	lightAttributeWidgetMap = undefined,
	lightAttributeValidationMap = undefined,
	
	costDisplay = #off,
	
	copyPropsButton,
	pastePropsButton,
	lightPropertyCopy = #(),

	
	--Helper Functions
	-- remote connection helpers
	
	fn SetSelectStatus guid =
	(
		if undefined==guid then
		(
			lightSelectionStatus.Text = "None"
			lightSelectionStatus.ForeColor = errorColour
		)
		else
		(
			lightSelectionStatus.Text = foundGUID as string
			lightSelectionStatus.ForeColor = successColour
		)
	),
	
	fn WriteWidget widgetName val = 
	(
		if lightAttributeValidationMap.Validate widgetName val then	
		(
			local valueType = classof val
			if valueType == Float then
			(
				RemoteConnection.WriteFloatWidget widgetName val
			)
			else if valueType == BooleanClass then
			(
				RemoteConnection.WriteBoolWidget widgetName val
			)
			else if valueType == Integer then
			(
				RemoteConnection.WriteIntWidget widgetName val
			)
			else if valueType == String then
			(
				RemoteConnection.WriteStringWidget widgetName val
			)
			else if valueType == point4 then
			(
				RemoteConnection.WriteVector4Widget widgetName val
			)
			else if valueType == point3 then
			(
				RemoteConnection.WriteVector3Widget widgetName val 
			)
		)
	),
	
	fn WriteAttribute attribute val = 
	(
		widgetName = lightAttributeWidgetMap.GetWidgetName attribute
		if widgetName != undefined then
		(
			WriteWidget widgetName val
		)
		else
		(
			--print ("Unable to find widget associated with attribute: " + attribute as string + ".")
		)
	),

	fn ToggleCutsceneModeWidgets = 
	(
		if ( cutsceneModeCheckBox.Checked == true ) then
		(			
			RemoteConnection.WriteBoolWidget CutsceneDebugLightsWidgetName true
			RemoteConnection.WriteBoolWidget CutsceneOverridePosition true
			RemoteConnection.WriteBoolWidget CutsceneOverrideDirection true
			RemoteConnection.WriteBoolWidget CutsceneOverrideColour true
			RemoteConnection.WriteBoolWidget CutsceneOverrideIntensity true
			RemoteConnection.WriteBoolWidget CutsceneOverrideFalloff true
			RemoteConnection.WriteBoolWidget CutsceneOverrideConeAngle true
			RemoteConnection.WriteBoolWidget CutsceneOverrideInnerConeAngle true
			RemoteConnection.WriteBoolWidget CutsceneOverrideExpFalloff true

		)
		else
		(
			RemoteConnection.WriteBoolWidget CutsceneDebugLightsWidgetName false
			RemoteConnection.WriteBoolWidget CutsceneOverridePosition false
			RemoteConnection.WriteBoolWidget CutsceneOverrideDirection false
			RemoteConnection.WriteBoolWidget CutsceneOverrideColour false
			RemoteConnection.WriteBoolWidget CutsceneOverrideIntensity false
			RemoteConnection.WriteBoolWidget CutsceneOverrideFalloff false
			RemoteConnection.WriteBoolWidget CutsceneOverrideConeAngle false
			RemoteConnection.WriteBoolWidget CutsceneOverrideInnerConeAngle false
			RemoteConnection.WriteBoolWidget CutsceneOverrideExpFalloff false
		)
	),

	fn AddLightToMap lightNode guid =
	(
		if lightNode == undefined or guid == undefined then
		(
			return false -- This shouldn't happen but the Light Editor appears to get into such a state.  Likely when debugging.
		)
		
		for index = 1 to lightGuidMap.count do
		(
			mappedLightNode = lightGuidMap[index][1]
			mappedLightGuid = lightGuidMap[index][2]
			
			if mappedLightNode != undefined then
			(
				print ("Node Name: " + mappedLightNode.name as string)
			)
				
			if mappedLightNode != undefined then
			(
				if mappedLightNode.name == lightNode.name and mappedLightGuid == guid then
				(
					return true
				)
				else if mappedLightNode.name == lightNode.name and mappedLightGuid != guid then
				(
					print ("AddLightToMap: Returned false.  This node is mapped to another GUID already.")
					return false
				)
				else if mappedLightNode.name != lightNode.name and mappedLightGuid == guid then
				(
					print ("AddLightToMap: Returned false.  This GUID is mapped to another node already.")
					return false
				)
			)
		)
		
		print ("Adding light " + lightNode.name + " with GUID " + guid as string)
		append lightGuidMap #(lightNode, guid)
		return true
	),
	
	fn GetLightGuidFromMap lightNode = 
	(
		for index = 1 to lightGuidMap.count do
		(
			mappedLightNode = lightGuidMap[index][1]
			mappedLightGuid = lightGuidMap[index][2]
			
			if mappedLightNode != undefined and lightNode.name == mappedLightNode.name then
			(
				return mappedLightGuid
			)
		)
		
		return 0
	),
	
	fn RemoveLightFromMap lightNode = 
	(
		for index = 1 to lightGuidMap.count do
		(
			mappedLightNode = lightGuidMap[index][1]
			mappedLightGuid = lightGuidMap[index][2]
			if mappedLightNode != undefined and lightNode.name == mappedLightNode.name then
			(
				deleteItem lightGuidMap index
				return true
			)
		)
		
		return false
	),
		
	fn DeleteHandlers = 
	(
		deleteAllChangeHandlers id:#remoteConsoleHandlers
	),
		
	fn NotifyRageLightCreated oldLight newLight = 
	(
		/*
		if isConnected == true then
		(
			lightGUID = GetLightGuidFromMap oldLight
			if lightGUID != 0 then
			(
				RemoveLightFromMap oldLight
				AddLightToMap newLight lightGUID
			
				disableChangeEvents = true
			)
		)*/
	),
	
	fn NotifyRageLightCreationComplete = 
	(
		disableChangeEvents = false
		
		--Ensure that we don't send erroneous data to the wrong light.
		foundGUID = 0
		prevLightType = undefined
		selectedLight = undefined

		DeleteHandlers()
	
		if isConnected == true then
		(
			RemoteConnection.SendCommand("le_edit 0")
		)
	),
	
	fn ClearLightGuidMap = 
	(
		lightGuidMap = #()
		print ("Clearing light guid map.")
	),
	
	-- light propertuy helpers

	fn GetLightType obj = 
	(
		case classof obj of 
		(
			RageLight:gRageLightTypes[obj.lightType]
			RageLightInstance:gRageLightTypes[obj.delegate.lightType]
			Default:obj.type
		)	
	),
	
	fn GetLightColour obj =
	(
		case classof obj of 
		(
			RageLight:obj.lightColour
			RageLightInstance:obj.delegate.lightColour
			Default:obj.rgb
		)	
	),
	
	fn GetLightIntensity obj = 
	(
		case classof obj of 
		(
			RageLight:obj.lightIntensity
			RageLightInstance:obj.delegate.lightIntensity
			Default:obj.multiplier
		)
	),
	
	fn GetLightHotspot obj = 
	(
		case classof obj of 
		(
			RageLight:obj.lightHotspot
			RageLightInstance:obj.delegate.lightHotspot
			Default:obj.hotspot
		)
	),

	fn GetLightFalloff obj = 
	(
		case classof obj of 
		(
			RageLight:obj.lightFalloff
			RageLightInstance:obj.delegate.lightFalloff
			Default:obj.falloff
		)
	),
	
	fn GetLightAttenEnd obj = 
	(
		case classof obj of 
		(
			RageLight:obj.lightAttenEnd
			RageLightInstance:obj.delegate.lightAttenEnd
			Default:obj.farAttenEnd
		)
	),
	
	fn GetLightEnabled obj = 
	(
		case classof obj of 
		(
			RageLight:obj.lightEnabled
			RageLightInstance:obj.delegate.lightEnabled
			Default:obj.enabled
		)
	),
	
	fn GetUseLightAttenEnd obj = 
	(
		case classof obj of 
		(
			RageLight:obj.delegate.useFarAtten
			RageLightInstance:obj.delegate.delegate.useFarAtten
			Default:obj.useFarAtten
		)
	),

	fn SendAttributes obj = 
	(
		if ( cutsceneModeCheckBox.Checked == true ) then
		(
			RemoteConnection.WriteBoolWidget CutsceneLightOverrideLightFlags true

			interiorExteriorIndex = getattrindex "Gta LightPhoto" "INT and EXT"
			interiorExterior = getattr obj interiorExteriorIndex
			RemoteConnection.WriteBoolWidget CutsceneLightInteriorAndExterior interiorExterior

			volumeIntensityIndex = getattrindex "Gta LightPhoto" "Volume Intensity"
			volumeIntensity = getattr obj volumeIntensityIndex
			RemoteConnection.WriteFloatWidget CutsceneLightVolumeIntensity volumeIntensity	
			
			volumeScaleIndex = getattrindex "Gta LightPhoto" "Volume Size"
			volumeScale = getattr obj volumeScaleIndex
			RemoteConnection.WriteFloatWidget CutsceneLightVolumeSizeScale volumeScale

			enableBuzzingIndex = getattrindex "Gta LightPhoto" "Enable Buzzing"
			enableBuzzing = getattr obj enableBuzzingIndex
			RemoteConnection.WriteBoolWidget CutsceneLightEnableBuzzing enableBuzzing

			forceBuzzingIndex = getattrindex "Gta LightPhoto" "Force Buzzing"
			forceBuzzing = getattr obj forceBuzzingIndex
			RemoteConnection.WriteBoolWidget CutsceneLightForceBuzzing forceBuzzing

			calcFromSunIndex = getattrindex "Gta LightPhoto" "Calc From Sunlight"
			calcFromSun = getattr obj calcFromSunIndex
			RemoteConnection.WriteBoolWidget CutsceneLightCalcFromSun calcFromSun
			
			reflectorIndex = getattrindex "Gta LightPhoto" "Reflector"
			reflector = getattr obj reflectorIndex
			RemoteConnection.WriteBoolWidget CutsceneLightReflector reflector
			
			diffuserIndex = getattrindex "Gta LightPhoto" "Diffuser"
			diffuser = getattr obj diffuserIndex
			RemoteConnection.WriteBoolWidget CutsceneLightDiffuser diffuser
			
			dontLightAlphaIndex = getattrindex "Gta LightPhoto" "Dont Light Alpha"
			dontLightAlpha = getattr obj dontLightAlphaIndex
			RemoteConnection.WriteBoolWidget CutsceneLightDontLightAlpha dontLightAlpha
			
			calcByAmbientIndex = getattrindex "Gta LightPhoto" "Add Ambient Light"
			calcByAmbient = getattr obj calcByAmbientIndex
			RemoteConnection.WriteBoolWidget CutsceneLightCalcByAmbient calcByAmbient

			volumeDrawingIndex = getattrindex "Gta LightPhoto" "Volume Drawing"
			volumeDrawing = getattr obj volumeDrawingIndex
			RemoteConnection.WriteBoolWidget CutsceneLightDrawVolume false
			RemoteConnection.WriteBoolWidget CutsceneLightDrawVolume volumeDrawing

			noSpecularIndex = getattrindex "Gta LightPhoto" "No Specular"
			noSpecular = getattr obj noSpecularIndex
			RemoteConnection.WriteBoolWidget CutsceneLightNoSpecular noSpecular

			coronaSizeIndex = getattrindex "Gta LightPhoto" "Corona size"
			coronaSize = getattr obj coronaSizeIndex
			RemoteConnection.WriteFloatWidget CutsceneLightCoronaSize coronaSize

			coronaIntensityIndex = getattrindex "Gta LightPhoto" "Corona Intensity"
			coronaIntensity = getattr obj coronaIntensityIndex
			RemoteConnection.WriteFloatWidget CutsceneLightCoronaIntensity coronaIntensity

			coronaZBiasIndex = getattrindex "Gta LightPhoto" "Corona Z-Bias"
			coronaZBias = getattr obj coronaZBiasIndex
			RemoteConnection.WriteFloatWidget CutsceneLightCoronaZBias coronaZBias

			castStaticObjectShadowIndex = getattrindex "Gta LightPhoto" "Cast Static Object Shadow"
			castStaticObjectShadow = getattr obj castStaticObjectShadowIndex
			RemoteConnection.WriteBoolWidget CutsceneLightCastStaticObjectShadow castStaticObjectShadow

			castDynamicObjectShadowIndex = getattrindex "Gta LightPhoto" "Cast Dynamic Object Shadow"
			castDynamicObjectShadow = getattr obj castDynamicObjectShadowIndex
			RemoteConnection.WriteBoolWidget CutsceneLightCastDynamicObjectShadow castDynamicObjectShadow

			coronaOnlyIndex = getattrindex "Gta LightPhoto" "Corona Only"
			coronaOnly = getattr obj coronaOnlyIndex
			RemoteConnection.WriteBoolWidget CutsceneLightCoronaOnly coronaOnly
			
			usePedLightIndex = getattrindex "Gta LightPhoto" "Use As Ped Light"
			usePedLight = getattr obj usePedLightIndex
			RemoteConnection.WriteBoolWidget CutsceneLightUseAsPedLight usePedLight
			
			useIntensityAsMultiplierIndex = getattrindex "Gta LightPhoto" "Use Intensity As Multiplier"
			useIntensityAsMultiplier = getattr obj useIntensityAsMultiplierIndex
			RemoteConnection.WriteBoolWidget CutsceneLightUseIntensityAsMultiplier useIntensityAsMultiplier

			renderInReflectionIndex = getattrindex "Gta LightPhoto" "Render In Reflection"
			renderInReflection = getattr obj renderInReflectionIndex
			case renderInReflection of
			(
				0: --Off
				(
					RemoteConnection.WriteBoolWidget CutsceneLightRenderNotInReflection false
					RemoteConnection.WriteBoolWidget CutsceneLightRenderOnlyInReflection false
				)
				1: --On
				(
					RemoteConnection.WriteBoolWidget CutsceneLightRenderNotInReflection true
					RemoteConnection.WriteBoolWidget CutsceneLightRenderOnlyInReflection false
				)
				2: --Only
				(
					RemoteConnection.WriteBoolWidget CutsceneLightRenderNotInReflection false
					RemoteConnection.WriteBoolWidget CutsceneLightRenderOnlyInReflection true
				)
			)

			RemoteConnection.WriteBoolWidget CutsceneLightOverrideHourFlags true
			
			hour1Index = getattrindex "Gta LightPhoto" "1"
			hour1 = getattr obj hour1Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour1 hour1

			hour2Index = getattrindex "Gta LightPhoto" "2"
			hour2 = getattr obj hour1Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour2 hour2

			hour3Index = getattrindex "Gta LightPhoto" "3"
			hour3 = getattr obj hour3Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour3 hour3

			hour4Index = getattrindex "Gta LightPhoto" "4"
			hour4 = getattr obj hour4Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour4 hour4

			hour5Index = getattrindex "Gta LightPhoto" "5"
			hour5 = getattr obj hour5Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour5 hour5
			
			hour6Index = getattrindex "Gta LightPhoto" "6"
			hour6 = getattr obj hour6Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour6 hour6

			hour7Index = getattrindex "Gta LightPhoto" "7"
			hour7 = getattr obj hour7Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour7 hour7

			hour8Index = getattrindex "Gta LightPhoto" "8"
			hour8 = getattr obj hour8Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour8 hour8

			hour9Index = getattrindex "Gta LightPhoto" "9"
			hour9 = getattr obj hour9Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour9 hour9

			hour10Index = getattrindex "Gta LightPhoto" "10"
			hour10 = getattr obj hour10Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour10 hour10

			hour11Index = getattrindex "Gta LightPhoto" "11"
			hour11 = getattr obj hour11Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour11 hour11

			hour12Index = getattrindex "Gta LightPhoto" "12"
			hour12 = getattr obj hour12Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour12 hour12

			hour13Index = getattrindex "Gta LightPhoto" "13"
			hour13 = getattr obj hour13Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour13 hour13

			hour14Index = getattrindex "Gta LightPhoto" "14"
			hour14 = getattr obj hour14Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour14 hour14

			hour15Index = getattrindex "Gta LightPhoto" "15"
			hour15 = getattr obj hour15Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour15 hour15

			hour16Index = getattrindex "Gta LightPhoto" "16"
			hour16 = getattr obj hour16Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour16 hour16

			hour17Index = getattrindex "Gta LightPhoto" "17"
			hour17 = getattr obj hour17Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour17 hour17

			hour18Index = getattrindex "Gta LightPhoto" "18"
			hour18 = getattr obj hour18Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour18 hour18

			hour19Index = getattrindex "Gta LightPhoto" "19"
			hour19 = getattr obj hour19Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour19 hour19

			hour20Index = getattrindex "Gta LightPhoto" "20"
			hour20 = getattr obj hour20Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour20 hour20

			hour21Index = getattrindex "Gta LightPhoto" "21"
			hour21 = getattr obj hour21Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour21 hour21

			hour22Index = getattrindex "Gta LightPhoto" "22"
			hour22 = getattr obj hour22Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour22 hour22

			hour23Index = getattrindex "Gta LightPhoto" "23"
			hour23 = getattr obj hour23Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour23 hour23

			hour24Index = getattrindex "Gta LightPhoto" "24"
			hour24 = getattr obj hour24Index
			RemoteConnection.WriteBoolWidget CutsceneLightHour24 hour24
		)
	),
	
	fn HasLightFalloffExponent obj =
	(
		local className = classof obj
		(className == RageLight) or (className == RageLightInstance)
	),
	
	fn GetLightFalloffExponent obj =
	(
		case classof obj of 
		(
			RageLight:obj.lightExpFalloff
			RageLightInstance:obj.delegate.lightExpFalloff
			Default:undefined
		)
	),
	
	fn GetCapsuleWidthFalloff obj =
	(
		case classof obj of 
		(
			RageLight:obj.lightWidthAttenEnd
			RageLightInstance:obj.delegate.lightWidthAttenEnd
			Default:0
		)
	),
	
	fn HasCullingPlane obj =
	(
		local className = classof obj
		(className == RageLight) or (className == RageLightInstance)
	),
	
	fn HasVolumeParams obj =
	(
		local className = classOf obj
		(className == RageLight) or (className == RageLightInstance)
	),
	
	fn GetUseCullingPlane obj =
	(
		case classof obj of 
		(
			RageLight:obj.lightUseCullPlane
			RageLightInstance:obj.delegate.lightUseCullPlane
			Default:undefined
		)
	),
	
	fn GetCullPlane obj =
	(
		case classof obj of 
		(
			RageLight:obj.lightCullPlane
			RageLightInstance:obj.delegate.lightCullPlane
			Default:undefined
		)
	),
	
	-- hierarchy helpers 
	fn IsPartOfFragment obj =
	(
		result = false
		
		while( obj.parent != undefined and result == false ) do
		(
			frag_suffix_index = findString obj.parent.name "_frag_"
			if( frag_suffix_index != undefined ) then
			(
				result = true
			)
			else
			(
				obj = obj.parent
			)
		)
		
		result
	),
	
	fn FindFragmentParent obj =
	(
		result = undefined
		
		while( obj.parent != undefined and result == undefined ) do
		(
			frag_suffix_index = findString obj.parent.name "_frag_"
			if( frag_suffix_index != undefined ) then
			(
				result = obj.parent
			)
			else
			(
				obj = obj.parent
			)
		)
		
		result
	),
	
	fn GetLocalTransform obj = 
	(
		local nodeTransform = obj.transform
		local currentParent = obj.parent
		local lastGtaObj = undefined
		while currentParent != undefined do
		(
			if ((getattrclass currentParent) == "Gta Object") then
			(
				lastGtaObj = currentParent
			)
			currentParent = currentParent.parent
		)
		if undefined!=lastGtaObj then
		(
			local parentTrans = lastGtaObj.transform
			nodeTransform *= (inverse parentTrans)
		)
		nodeTransform
	),
	
	-- Parameter Tweaking
	fn SendPositionData obj = 
	(
		--For some reason, the change event handler for positions send the data twice.
		--The first set of data is always the new position of the node.  The second set
		--of data is bogus and should be ignored...this is a dirty that prevents jittering
		--in-game when moving objects.

		--Send the position of the object.
		local positionVector = obj.position

		if ( cutsceneModeCheckBox.Checked == true ) then
		(	
			RemoteConnection.WriteVector3Widget CutsceneLightPosition positionVector
		)
		else
		(
			if obj.parent != undefined then
			(
				local nodeTransform = positionVector
				if isRsRef obj.parent then
				(
					nodeTransform = (::RsRefSlaveLights.findSlaveData obj).localTransform
				)
				else
				(
					--If there's a parent associated with the light, transmit in local coordinates.
					local parentInverseTransform = inverse obj.parent.transform
					nodeTransform = obj.transform * parentInverseTransform
				)
				positionVector = nodeTransform.pos
			)
			
			RemoteConnection.WriteFloatWidget PositionXWidgetName positionVector.x
			RemoteConnection.WriteFloatWidget PositionYWidgetName positionVector.y
			RemoteConnection.WriteFloatWidget PositionZWidgetName positionVector.z
		)
	),
	
	fn SendDirectionData obj = 
	(
		local directionVector = obj.dir

		if ( cutsceneModeCheckBox.Checked == true ) then
		(
			--directionVector = [0,0,-1] * obj.transform.rotation as matrix3
			--rot = obj.transform.rotation
			eulers = obj.transform.rotation as eulerAngles
			directionVector = [eulers.x, eulers.y, eulers.z]

			RemoteConnection.WriteVector3Widget CutsceneLightDirection directionVector
		)
		else
		(
			-- Send the rotation in parent space.
			-- Why [0,0,1] and * -1 ? Cause it works. ;)
			local nodeTransform = GetLocalTransform obj
			local rot = nodeTransform.rotation as matrix3
				
			directionVector = [0,0,-1] * rot
			-- toggle handedness
			directionVector = [directionVector.x, directionVector.y, directionVector.z]
			
			RemoteConnection.WriteFloatWidget DirectionXWidgetName directionVector.x
			RemoteConnection.WriteFloatWidget DirectionYWidgetName directionVector.y
			RemoteConnection.WriteFloatWidget DirectionZWidgetName directionVector.z
		)
	),
	
	fn SendTangentData obj = 
	(
		local nodeTransform = GetLocalTransform obj
		tangentVector = -nodeTransform[1]

		RemoteConnection.WriteFloatWidget TangentXWidgetName tangentVector.x
		RemoteConnection.WriteFloatWidget TangentYWidgetName tangentVector.y
		RemoteConnection.WriteFloatWidget TangentZWidgetName tangentVector.z
	),
	
	fn SendBasicLightData obj = 
	(
		--Send the Type of the light.  Only if it has changed.
		local lightType = GetLightType obj

		--if lightType != undefined and (prevLightType == undefined or prevLightType != lightType) then
		(
			prevLightType = lightType
			
			local gameLightType = undefined		
			if lightType == #freeSpot or lightType == #targetSpot then
			(
				gameLightType = spotLightEnumeration 
			)
			else if lightType == #omni then
			(
				gameLightType = omniLightEnumeration 
			)
			else if lightType == #freeDirect or lightType == #targetDirect then
			(
				gameLightType = directionalLightEnumeration
			)
			else if lightType == #capsule then
			(
				gameLightType = CapsuleLightEnumeration
			)
			else
			(
				gameLightType = getRageFroMaxLight  lightType
			)
			
			RemoteConnection.WriteStringWidget LightTypeWidgetName gameLightType
			RemoteConnection.SendSyncCommand()
		)
		
		--Send the Colour of the light.  Must be between 0.0 and 1.0
		local lightColour = GetLightColour obj

		if ( cutsceneModeCheckBox.Checked == true ) then
		(
			colourVector = Point3 (lightColour.r / 255) (lightColour.g / 255) (lightColour.b / 255)
			RemoteConnection.WriteVector3Widget CutsceneLightColour colourVector
		)
		else
		(
			lightColour =  lightColour / 255
			colourVector = point4 lightColour.r lightColour.g lightColour.b 1.0
			WriteWidget LightColourWidgetName colourVector
		)
		
		--Send the intensity of the light.  This is the equivalent of the "Multiplier" in 3D Studio Max.
		--Must be between 1.0f and 100.0f.
		local lightEnabled = GetLightEnabled obj
		if lightEnabled == true then
		(
			local lightMultiplier = GetLightIntensity obj

			if ( cutsceneModeCheckBox.Checked == true ) then
			(
				RemoteConnection.WriteFloatWidget CutsceneLightIntensity lightMultiplier
			)
			else 
			(
				WriteWidget LightIntensityWidgetName lightMultiplier
			)
		)
		else
		(
			if ( cutsceneModeCheckBox.Checked == true ) then
			(
				RemoteConnection.WriteFloatWidget CutsceneLightIntensity 0.0
			)
			else 
			(
				WriteWidget LightIntensityWidgetName 0.0
			)
		)
		
		local hasExponent = HasLightFalloffExponent obj
		if hasExponent == true then
		(
			local lightFalloffExponent = GetLightFalloffExponent obj

			if ( cutsceneModeCheckBox.Checked == true ) then
			(
				RemoteConnection.WriteFloatWidget CutsceneLightExpFalloff lightFalloffExponent
			)
			else
			(
				WriteWidget LightFalloffExponentWidgetName lightFalloffExponent
			)
		)
		else
		(
			WriteWidget LightFalloffExponentWidgetName FallbackFalloffExponent
		)
		
		local lightHasCullingPlane = HasCullingPlane obj
		if lightHasCullingPlane == true then
		(
			local useCullingPlane = GetUseCullingPlane obj
			local cullPlane = GetCullPlane obj
			local cullPlaneVec = [0,0,1]
			local nodeTransform = GetLocalTransform obj

			if undefined!=cullPlane then
			(
				cullPlaneVec = [cullPlane.x,cullPlane.y,cullPlane.z]
				cullPlaneVec *= nodeTransform.rotation
			)
			
			WriteWidget CullingPlaneEnableWidgetName useCullingPlane
			WriteWidget CullingPlaneXWidgetName cullPlaneVec.x
			WriteWidget CullingPlaneYWidgetName cullPlaneVec.y
			WriteWidget CullingPlaneZWidgetName cullPlaneVec.z
			WriteWidget CullingPlaneDistanceWidgetName cullPlane.w
		)
		
		--Send the volume Params
		if (HasVolumeParams obj) then
		(
			--use outer colour
			WriteWidget VolumeOuterColourSwitchWidgetName obj.lightUseOuterColour
			
			--outer colour
			local lightColour = obj.lightOuterColour
			lightColour =  lightColour / 255
			colourVector = point4 lightColour.r lightColour.g lightColour.b 1.0
			WriteWidget VolumeOuterColourWidgetName colourVector
			
			--Intensity
			WriteWidget VolumeIntensityWidgetName obj.lightOuterColourInten
			
			--Exponent
			WriteWidget VolumeExponentWidgetName obj.lightOuterColourExp
			
		)
		
	),
	
	fn SendDirectionalLightData obj = 
	(
		local lightType = GetLightType obj
		if ( lightType == #freeDirect or lightType == #targetDirect or lightType == #Capsule) then 
		(
			--Send the Falloff data in RAG.
			--The hotspot of a directional light corresponds to the "Cone Inner" parameter in RAG.
			-- NOTE:  The exporter divided the hotspot and falloff by two arbitrarily!
			local game_hotspot = (GetLightHotspot obj) / 2.0
			local game_falloff = (GetLightFalloff obj) / 2.0
			
			RemoteConnection.WriteFloatWidget LightConeInnerWidgetName game_hotspot 
			RemoteConnection.WriteFloatWidget LightConeOuterWidgetName game_falloff
			
			local useFarAtten = GetUseLightAttenEnd obj
			if useFarAtten == true then
			(
				--The Far Attenuation of a Spot Light corresponds to the falloff.
				local game_attenuation = (GetLightAttenEnd obj)
				if ( cutsceneModeCheckBox.Checked == true ) then
				(
					RemoteConnection.WriteFloatWidget CutsceneLightFalloff game_attenuation
				)
				else
				(
					WriteWidget LightFalloffMaxWidgetName game_attenuation
				)
			)
		)
	),
	
	fn SendSpotLightData obj =
	(
		local lightType = GetLightType obj
		if ( lightType == #freeSpot or lightType == #targetSpot) then 
		(
			--Send the Falloff data in RAG.
			--The hotspot of a spot light corresponds to the "Cone Inner" parameter in RAG.
			-- NOTE:  The exporter divided the hotspot and falloff by two arbitrarily!
			if ( cutsceneModeCheckBox.Checked == true ) then
			(
				local game_hotspot = GetLightHotspot obj
				local game_falloff = GetLightFalloff obj

				RemoteConnection.WriteFloatWidget CutsceneLightInnerConeAngle game_hotspot
				RemoteConnection.WriteFloatWidget CutsceneLightConeAngle game_falloff
			)
			else
			(
				local game_hotspot = (GetLightHotspot obj) / 2.0
				local game_falloff = (GetLightFalloff obj) / 2.0
				
				RemoteConnection.WriteFloatWidget LightConeInnerWidgetName game_hotspot
				RemoteConnection.WriteFloatWidget LightConeOuterWidgetName game_falloff
			)
			
			local useFarAtten = GetUseLightAttenEnd obj
			if useFarAtten == true then
			(
				--The Far Attenuation of a Spot Light corresponds to the falloff.
				local game_attenuation = (GetLightAttenEnd obj)
				if ( cutsceneModeCheckBox.Checked == true ) then
				(
					RemoteConnection.WriteFloatWidget CutsceneLightFalloff game_attenuation
				)
				else
				(
					WriteWidget LightFalloffMaxWidgetName game_attenuation
				)
			)
		)
	),
	
	fn SendOmniLightData obj =
	(
		local lightType = GetLightType obj
		if ( lightType == #omni) then 
		(
			local useFarAtten = GetUseLightAttenEnd obj
			if useFarAtten == true then 
			(
				--Send the Falloff data in RAG.
				-- The Far Attenuation/Attenuation End attribute in Max corresponds to the falloff attribute for Omni Lights.
				local game_falloff = (GetLightAttenEnd obj)

				if ( cutsceneModeCheckBox.Checked == true ) then
				(
					RemoteConnection.WriteFloatWidget CutsceneLightFalloff game_falloff
				)
				else
				(
					WriteWidget LightFalloffMaxWidgetName game_falloff
				)
			)
			else
			(
				if ( cutsceneModeCheckBox.Checked == false ) then
				(
					WriteWidget LightFalloffMaxWidgetName FallbackFalloffDistance
				)
			)
		)
	),
	
	fn SendCapsuleLightData obj =
	(
		local lightType = GetLightType obj
		
		if ( lightType == #Capsule) then 
		(
			local capsuleWidthFalloff = GetCapsuleWidthFalloff obj
			RemoteConnection.WriteFloatWidget CapsuleExtentWidgetName capsuleWidthFalloff
		)
	),
	
	fn UpdateShadowBlur =
	(
		local selectedLightClassName = GetAttrClass selectedLight
		local shadowBlurAttrIndex = GetAttrIndex selectedLightClassName "Shadow Blur"
		
		if (shadowBlurAttrIndex != undefined) then
		(
			local shadowBlurValue = GetAttr selectedLight shadowBlurAttrIndex
			local attrValue = GetAttr selectedLight shadowBlurAttrIndex
			
			WriteWidget ShadowBlurWidgetName ((attrValue as float * 255) as integer)
		)
	),
	
	fn UpdateFlashinessAttributes =
	(
		local selectedLightClassName = GetAttrClass selectedLight
		local strobeAttrIndex = GetAttrIndex selectedLightClassName "Strobe"
		local planeAttrIndex = GetAttrIndex selectedLightClassName "Plane"
		local isElectricAttrIndex = GetAttrIndex selectedLightClassName "Is Electric"
		local flashinessAttrIndex = GetAttrIndex selectedLightClassName "Flashiness"
			
		if (strobeAttrIndex != undefined and planeAttrIndex != undefined and isElectricAttrIndex != undefined and flashinessAttrIndex != undefined) then
		(
			local strobeValue = GetAttr selectedLight strobeAttrIndex
			local planeValue = GetAttr selectedLight planeAttrIndex
			local isElectricValue = GetAttr selectedLight isElectricAttrIndex
			local flashinessValue = GetAttr selectedLight flashinessAttrIndex
			
			if( strobeValue == true ) then
			(
				WriteWidget LightFlashinessName "FL_STROBE"
			)
			else if( planeValue == true ) then
			(
				WriteWidget LightFlashinessName "FL_PLANE"
			)
			else if( isElectricValue == true ) then
			(
				WriteWidget LightFlashinessName "FL_ELECTRIC"
			)
			else if( flashinessValue >= 0 and flashinessValue < flashinessValueMap.count ) then
			(
				WriteWidget LightFlashinessName flashinessValueMap[flashinessValue + 1]
			)
		)
	),

	fn OnSelectLightInMax = 
	(
		commandResult = RemoteConnection.SendCommand("le_selected")
		print commandResult
		if( commandResult != undefined ) then (

			node = getNodeByName commandResult

			if( node != undefined ) then (
				print ("Found parent object '" + commandResult + "'")

				if node.children.count > 0 then
				(
					for child in node.children do
					(
						objClass = classof child
						if objClass == RageLightInstance or 
							objClass == RageLight or 
							objClass == DirectionalLight or 
							objClass == TargetDirectionalLight or
							objClass == FreeSpot or 
							objClass == TargetSpot or
							objClass == OmniLight or
							objClass == TargetObject then
						(
							lightnode = undefined

							if objClass == TargetObject then
							(
								--Determine if the parent is a light. 
								targetObj = child

								targetedObj = targetObj.lookAt
								if targetedObj == undefined then continue

								targetedObjClass = classof targetedObj
								if targetedObjClass == TargetDirectionalLight or
									targetedObjClass == TargetSpot then
								(
									lightnode = getNodeByName targetedObj.name
								)
							)
							else
							(
								lightnode = getNodeByName child.name
							)

							if lightnode != undefined then 
							(
								print ("Selected first child light node: '" + lightnode.name + "'")
								select lightnode
								return true
							)
						)
					)
				)
			)
			else (
				print ("Unable to find parent node for selected object: '" + commandResult + "'")
			)
		)
	),
		
	fn UpdateAttributes = 
	(
		if isConnected == true and RemoteConnection.IsConnected() == true and selectedLight != undefined then
		(	
			if ( cutsceneModeCheckBox.Checked == true ) then
			(
				SendAttributes selectedLight
				SendAttributes selectedLight	-- need to run this twice, some weirdness seems to happen otherwise, stuff gets set off????		
			)
			else
			(
				lightClassName = GetAttrClass selectedLight
				numAttributes = GetNumAttr lightClassName  --This should be a "Gta LightPhoto" or a "Gta Light"
				
				for attributeIndex=1 to numAttributes do
				(
					dataType = GetAttrType lightClassName attributeIndex
					attrName = GetAttrName lightClassName attributeIndex
					attrValue = GetAttr selectedLight attributeIndex

--					format "%: %\n" attrName attrValue
					WriteAttribute attrName attrValue
				)
				
				UpdateShadowBlur()
				UpdateFlashinessAttributes() --These are special because the connection between Rage lights in max and the game has been broken
			)
			RemoteConnection.SendSyncCommand()
		)
	),
	
	fn UpdateInstances = 
	(
		if isConnected == false or RemoteConnection.IsConnected() == false then
		(
			exit
		)
		
		if selectedLight == undefined then
		(
			exit
		)
		
		local initialSelection = selectedLight
		
		local numInstances = InstanceMgr.GetInstances selectedLight &instances		
		for instanceIndex = 1 to numInstances do
		(
			--Switch to use this instance object.
			local currentInstance = instances[instanceIndex]
			select currentInstance  --This will trigger a light update.
		)		
		
		--Restore the initial selection.
		select initialSelection
	),
		
	fn SetLightStatus obj = 
	(
		if ( obj == undefined ) then
		(
			lightStatusText.Text = "Disabled"
		)
		else
		(
			--If the light's "On" flag is off then it is disabled.
			--If the light's intensity is 0, then it's disabled.
			--If the light's current hour time flag is off, then it is disabled.
			local enabled = GetLightEnabled obj
			local intensity = GetLightIntensity obj
		
			local hourValue = overrideTimeTextBox.Text as integer --These hour values are 0-based.
			local hourAttributeName = (hourValue+1)as string  --Attribute List is 1-based.
			local hourAttributeValue = true
			
			lightClassName = GetAttrClass obj
			numAttributes = GetNumAttr lightClassName 
			
			for attributeIndex=1 to numAttributes do
			(
				attrName = GetAttrName lightClassName attributeIndex
				attrValue = GetAttr obj attributeIndex
				
				if attrName == hourAttributeName then
				(
					hourAttributeValue = attrValue
					break
				)
			)
			
			if enabled == false or intensity == 0.0 or hourAttributeValue == false then
			(
				lightStatusText.Text = "Disabled"
			)
			else
			(
				lightStatusText.Text = "Enabled"
			)
		)
	),

	fn RemoveLight lightGUID =
	(
		if ( cutsceneModeCheckBox.Checked == true ) then
		(
			--Note the LightGUID is an actual node if you're in cutscene mode...
			if  lightGUID != undefined and lightGUID.parent != undefined then 
			(
				RemoteConnection.SendCommand("cs_removelight " + lightGUID.name + " " + lightGUID.parent.name)
				RemoteConnection.SendSyncCommand()
			)
		)
		else
		(
			if lightGUID != 0 then
			(
				local result = RemoteConnection.SendCommand("le_remove " + lightGUID as string)
				if result == -1 then
				(
					print("Remove Light Failed: Unable to remove light because it has no drawable index.");
					return false
				)
				else if result == -2 then 
				(
					print("Remove Light Failed: Unable to remove light because its drawable could not be found.")
					return false
				)
			
				RemoteConnection.SendSyncCommand()
				RemoteConnection.SendCommand("le_clear")
				ClearLightGuidMap()
			)
		)
		
		return true
	),
	
	fn SendParentData obj = 
	(
		if disableChangeEvents == true then
			return undefined
		
		if currentParent == undefined and obj.parent != undefined then
		(
			if ( cutsceneModeCheckBox.Checked == true ) then
			(
				--RemoteConnection.SendCommand("cs_addlight " + obj.name + " " + obj.parent.name)
				--RemoteConnection.SendSyncCommand()
			)
			else
			(
				-- Then we have a new parent and must evaluate that. 		
				local parentToWorldTransform = inverse obj.parent.transform
				local lightToParentTransform = obj.transform * parentToWorldTransform
				local positionVector = lightToParentTransform.pos	
				directionVector = -obj.dir
				local newLightFalloff = GetLightAttenEnd obj
				local newLightConeOuter = 0.0
				local lightType = GetLightType obj
				if ( lightType != #omni) then 
				(
					newLightConeOuter = (GetLightFalloff obj) / 2.0
				)
				addLightCommand = "le_add " + obj.parent.name as string + " " + positionVector.x as string + " " + positionVector.y as string + " " + positionVector.z as string + " " + 
											directionVector.x as string + " " + directionVector.y as string + " " + directionVector.z as string + " " + newLightFalloff as string + " " + newLightConeOuter as string
				RemoteConnection.SendCommand addLightCommand
				RemoteConnection.SendSyncCommand()
				
				--Clear the Max light mappings because light entities are regenerated after an add.
				ClearLightGuidMap()
			)
			
		)
		else if currentParent != undefined and obj.parent == undefined then
		(
			RemoveLightFromMap obj
			RemoveLight foundGUID
			
			--Clear the Max light mappings because light entities are regenerated after an remove.
			ClearLightGuidMap()
		)
		
		currentParent = obj.parent
	),
	
	fn ResetSelection = 
	(
		--Ensure that we don't send erroneous data to the wrong light.
		foundGUID = 0
		prevLightType = undefined
		selectedLight = undefined

		DeleteHandlers()
		SetLightStatus undefined
	
		if isConnected == true then
		(
			RemoteConnection.SendCommand("le_edit 0")
		)
	),
	
	fn OnNodeTransformChanged obj = 
	(
		if foundGUID != 0 then
		(
			SendPositionData obj
			SendDirectionData obj
			SendTangentData obj
		)
	),
	
	-- A light's target node has been changed.  Resend the object's direction data.
	fn OnNodeTargetTransformChanged obj =
	(		
		targetedObj = obj.lookAt
		if targetedObj != undefined then
		(
			SendDirectionData targetedObj
			SendTangentData targetedObj
		)
	),
	
	fn OnNodeParameterChanged obj = 
	(
		--Verify the parent data of this light.  If it has changed, the adding or removing of a light 
		--may occur and the foundGUID can change.
		SetLightStatus obj
		SendParentData obj
		
		if foundGUID != 0 then
		(
			SendBasicLightData obj			
			SendDirectionalLightData obj
			SendSpotLightData obj
			SendOmniLightData obj
			SendCapsuleLightData obj
		)
	),
	
	fn SelectLight lightObj  = 
	(
		selectedLight = lightObj 
		currentParent = selectedLight.parent
		
		--Verify that we can find a light that matches the criteria here.
		--A search by name and by position is created to find the light game-side.
		positionVector = selectedLight.position
		if selectedLight.parent == undefined then
		(
			ResetSelection()
			exit
		)

		if ( cutsceneModeCheckBox.Checked == true ) then
		(
			RemoteConnection.WriteStringWidget CutsceneLightSelectionWidgetName selectedLight.name
			RemoteConnection.SendSyncCommand()
			
			ToggleCutsceneModeWidgets()
			
			foundGUID = RemoteConnection.ReadStringWidget CutsceneLightSelectionWidgetName 
			if ( foundGUID != undefined ) then
			(
				print ("Found cutscene light: " + foundGUID as string)
				
				SetSelectStatus foundGUID
				RemoteConnection.SendSyncCommand()
				
				OnNodeTransformChanged selectedLight
				OnNodeParameterChanged selectedLight
				UpdateAttributes()
			)
			else
			(
				print ("Unable to find cutscene light " + lightObj.name as string)
				SetSelectStatus undefined
			)
		)
		else
		(
			local localCoordinates = false
			if( IsPartOfFragment selectedLight ) then
			(
				fragmentParent = FindFragmentParent selectedLight
				lightName = substituteString fragmentParent.name "_frag_" ""
					
				local parentInverseTransform = inverse fragmentParent.transform
				local nodeTransform = selectedLight.transform * parentInverseTransform
				positionVector = nodeTransform.pos
				localCoordinates = true
			)
			else
			(
				positionVector = undefined 
				
				if( classof selectedLight.parent == Dummy ) then
				(
					return true
				)
				
				local maps = for map in RsMapGetMapContainers doingExport:false collect map
				if ( maps.count > 0 ) then
				(
					mapContentNode = RsContentTree.GetContentNode (toLower maps[1].filename)
					if ( mapContentNode != undefined and 
						(	(RsContentTree.GetMapType mapContentNode) == "props" or 
							(RsContentTree.GetMapType mapContentNode) == "interior")) then
					(
						--If there's a parent associated with the light, transmit in local coordinates.
						local parentInverseTransform = inverse selectedLight.parent.transform
						local nodeTransform = selectedLight.transform * parentInverseTransform
						positionVector = nodeTransform.pos
						localCoordinates = true
					)
				)
				
				local lightHierRoot = selectedLight
				if selectedLight.parent != undefined then 
				(
					lightHierRoot = selectedLight.parent
					while not IsExportRootNode lightHierRoot and not IsExportRootParent lightHierRoot do
					(
						lightHierRoot = lightHierRoot.parent
					)
				)
				
				lightName = lightHierRoot.name
				if isRsRef lightHierRoot then
					lightName = lightHierRoot.objectName
				
				if ( positionVector == undefined ) then
				(	
					--If there's a parent associated with the light, transmit in local coordinates.
					local nodeTransform = selectedLight.transform
					positionVector = nodeTransform.pos
				)
			)
			
			if isConnected == true and RemoteConnection.IsConnected() then
			(
				foundGUID = 0
				-- See if the light's current GUID still exist in the game
				currentGUID = GetLightGuidFromMap lightObj
-- 				if currentGuid == 0 then
-- 				(
-- 					local lightGuid = dotnetobject "Guid" (getattrguid lightObj)
-- 					currentGuid = (lightGuid.toByteArray())[1]
-- 				)
				if currentGUID != 0 then
				(
					remoteCommand = "le_guid_exist " + currentGUID as string
					
					commandResult = RemoteConnection.SendCommand(remoteCommand)
					--print (remoteCommand + " >> " + commandResult) 
					
					if commandResult == undefined or (commandResult as integer) == 0 then
					(
						-- Either something went wrong, or the game doesn't know about the GUID anymore.
						-- Either way, clear the GUID from the map.
						print	("Removing outdated GUID")
						RemoveLightFromMap lightObj
					)
					else
					(
						foundGUID = currentGUID
					)
				)
				
				--Search for a valid light in-game.  Iterate if the light found has already been related to another light.
				exclusionList = ""

				local searchName = lightName as string
				if gRsProject != undefined then
				(
					searchName = gRsProject.AssetPrefix.MapPrefix + searchName;
				)
				
				while foundGUID == 0 do
				(
					RemoteConnection.SendSyncCommand()
					
					local exclListString = ""
					if exclusionList.count>0 then
						exclListString = " " + exclusionList
					
					if ( localCoordinates == false ) then
						remoteCommand = "le_search " + searchName as string + " " + positionVector.x as string + " " + positionVector.y as string + " " + positionVector.z as string + exclListString
					else
						remoteCommand = "le_search_local " + searchName as string + " " + positionVector.x as string + " " + positionVector.y as string + " " + positionVector.z as string + exclListString
					commandResult = RemoteConnection.SendCommand(remoteCommand)
					commandResult = RemoteConnection.SendCommand(remoteCommand)
					foundGUID = commandResult
					
					if foundGUID == undefined then
					(
						print("No light found (nothing returned)")
						exit
					)
					else
					(
						foundGUID = foundGUID as integer
						if foundGUID == 0 then
						(
							print("No light found")
							exit
						)
						if foundGUID == undefined then
						(
							print ("Error, le_search command returned: "  + commandResult as string)
							print ("Command = " + remoteCommand)
							exit
						)
						
						if AddLightToMap selectedLight foundGUID == false then
						(
							--Do not select the light because there has been a light in 3D Studio Max already mapped to it.
							--Add this GUID to the exclusion list and re-search.
							print ("Adding " + foundGUID as string + " to the exclusion list.")
							append exclusionList (foundGUID as string)
							append exclusionList ","
							foundGUID = 0
						)
					)
				)
				
				if foundGUID != undefined and foundGUID != 0 then 
				(
					print ("Found light with GUID: " + foundGUID as string + "!")
					SetSelectStatus foundGUID
					RemoteConnection.SendCommand("le_edit " + foundGUID as string)
					RemoteConnection.SendSyncCommand()
					
					OnNodeTransformChanged selectedLight
					OnNodeParameterChanged selectedLight
					UpdateAttributes()
				)
				else
				(
					print "No light in-game was found corresponding to the current selection."
					SetSelectStatus undefined
					ResetSelection()
				)
			)
		)
	),

	fn OnSelectionChange = 
	(		
		if $selection.count == 0 then
		(
			ResetSelection()
			return undefined
		)
		else if $selection.count > 1 then
		(
			ResetSelection()
			return undefined
		)
		else if $selection[1] == selectedLight then
		(
			return undefined
		)			
		
		for index = 1 to $selection.count do 
		(
			if $selection[index].isSelected == true then
			(
				objClass = classof $selection[index]
				if objClass == RageLightInstance or 
					objClass == RageLight or 
					objClass == DirectionalLight or 
					objClass == TargetDirectionalLight or
					objClass == FreeSpot or 
					objClass == TargetSpot or
					objClass == OmniLight then
				(				
					--Set this as the light to edit.							
					when transform $selection[index] change id:#remoteConsoleHandlers handleAt:#redrawViews obj do lightEditorInstanceNG.OnNodeTransformChanged obj
					when parameters $selection[index] changes id:#remoteConsoleHandlers handleAt:#redrawViews obj do lightEditorInstanceNG.OnNodeParameterChanged obj
					
					SelectLight $selection[index]
				)
				else if objClass == TargetObject then
				(
					--Determine if the parent is a light.  If so, add a change handler to this target to send the light's new direction data.
					targetObj = $selection[index]

					targetedObj = targetObj.lookAt
					if targetedObj == undefined then continue
						
					targetedObjClass = classof targetedObj
					if targetedObjClass == TargetDirectionalLight or
						targetedObjClass == TargetSpot then
					(
						-- Set this target object's transform to be tracked.
						when transform targetObj change id:#remoteConsoleHandlers handleAt:#redrawViews obj do lightEditorInstanceNG.OnNodeTargetTransformChanged obj
						
						-- Set the light object itself to be edited.
						SelectLight targetedObj
					)
				)
			)
		)
	),
	
	fn OnTick s e =
	(
		if RemoteConnection.IsConnected() == false then
		(
			--If connection has faltered, then notify the UI.
			lightEditorInstanceNG.OnDisconnect()
		)
	),

	fn ChangeCutsceneMode = 
	(
		ResetSelection()
		ToggleCutsceneModeWidgets()		
		ClearLightGuidMap()		
		OnSelectionChange()
	),
	
	fn ChangeTimeOverride = 
	(
		if isConnected == true then
		(
			hourValue = overrideTimeTextBox.Text as Float 

			-- Make the clock wrap around
			if hourValue == 24 then
			(
				overrideTimeTextBox.Text = "0"
				return 0
			)
			else if hourValue == -1 then
			(
				overrideTimeTextBox.Text = "23"
				return 0
			)
			
			if hourValue >= MinimumHour and hourValue < MaximumHour then
			(
				--Convert the user-specified value into minutes for the widget.
				minuteValue = (hourValue * 60) as Integer
				RemoteConnection.WriteIntWidget CurrentTimeOverrideWidgetName minuteValue
			)
			else
			(
				currentOverrideTime = RemoteConnection.ReadIntWidget CurrentTimeOverrideWidgetName
				--Convert this from minutes to hours.
				currentOverrideTime = currentOverrideTime / 60
				overrideTimeTextBox.Text = currentOverrideTime as string
				
				MessageBox("Current Hour must be between " + MinimumHour as string + " and " + MaximumHour as string + ".")
			)
			
			--Re-evaluate the light with the new time change.
			SetLightStatus selectedLight
		)
	),
	
	fn UpdateDisplayOptions = 
	(
		if isConnected == true then
		(
			--All of these indices map to the Display Options array.
			if displayComboBox.SelectedIndex == 0 then
			(
				--Wireframe.
				RemoteConnection.WriteBoolWidget LightShowMeshWidgetName true
				RemoteConnection.WriteBoolWidget LightHiResMeshWidgetName false
				RemoteConnection.WriteBoolWidget LightWireframeWidgetName true
			)
			else if displayComboBox.SelectedIndex == 1 then
			(
				--High Resolution Wireframe.
				RemoteConnection.WriteBoolWidget LightShowMeshWidgetName true
				RemoteConnection.WriteBoolWidget LightHiResMeshWidgetName true
				RemoteConnection.WriteBoolWidget LightWireframeWidgetName true
			)
			else if displayComboBox.SelectedIndex == 2 then
			(
				--Solid.
				RemoteConnection.WriteBoolWidget LightShowMeshWidgetName true
				RemoteConnection.WriteBoolWidget LightHiResMeshWidgetName false
				RemoteConnection.WriteBoolWidget LightWireframeWidgetName false
			)
			else if displayComboBox.SelectedIndex == 3 then
			(
				--High Resolution Solid.
				RemoteConnection.WriteBoolWidget LightShowMeshWidgetName true
				RemoteConnection.WriteBoolWidget LightHiResMeshWidgetName true
				RemoteConnection.WriteBoolWidget LightWireframeWidgetName false
			)
			else if displayComboBox.SelectedIndex == 4 then
			(
				--No Display.
				RemoteConnection.WriteBoolWidget LightShowMeshWidgetName false
				RemoteConnection.WriteBoolWidget LightHiResMeshWidgetName false
				RemoteConnection.WriteBoolWidget LightWireframeWidgetName false
			)
		)
	),
	
	fn FocusOnCurrentLight =
	(
		if isConnected == true then
		(
			RemoteConnection.SendCommand("widget \"" + FocusOnLightWidgetName + "\"");
		)
	),
	
	fn LightCostDisplay =
	(
		if costDisplay == #off then
		(
			RemoteConnection.WriteBoolWidget LightCostWidgetName true
			costDisplay = #on
			lightCostButton.BackColor = buttonActiveColour
		)
		else if costDisplay == #on then	--turn it off
		(
			RemoteConnection.WriteBoolWidget LightCostWidgetName false
			costDisplay = #off
			lightCostButton.BackColor = maxBackColor
			lightCostButton.FlatAppearance.BorderSize = 1
		)
	),
	
	fn OnFileOpened = 
	(
		ClearLightGuidMap()
		ResetSelection()
	),
	
	fn OnNodeCreated = 
	(
		-- Do nothing.  If the node is linked to a light, the OnNodeLinked event will fire.
	),
	
	fn OnNodeLinked = 
	(
		if isConnected == true and disableChangeEvents == false then
		(
			local linkedNode = callbacks.notificationParam()		

			objClass = GetAttrClass linkedNode
			if objClass == "Gta LightPhoto" or objClass == "Gta Light" then
			(	
				--Create the new light by re-sending the parent data.
				currentParent = undefined
				prevLightType = undefined
				SendParentData linkedNode
				
				-- Re-select the newly created light.
				selectedLight = undefined 
				OnSelectionChange()
				SetLightStatus linkedNode
			)	
		)
	),
	
	fn OnNodeUnlinked = 
	(
		print ("ON node Unlinked called.")
		if isConnected == true and disableChangeEvents == false then
		(
			local unlinkedNode = callbacks.notificationParam()

			objClass = GetAttrClass unlinkedNode
			if objClass == "Gta LightPhoto" or objClass == "Gta Light" then
			(				
			
				if ( cutsceneModeCheckBox.Checked == true ) then
				( 
					RemoveLight unlinkedNode
				)
				else
				(
					lightGUID = GetLightGuidFromMap unlinkedNode
					if lightGUID != 0 then
					(
						RemoveLightFromMap unlinkedNode
						RemoveLight lightGUID
					)
				)
							
				selectedLight = undefined
				if OnSelectionChange() != undefined then
				(
					SetLightStatus unlinkedNode
				)
			)
		)
	),
	
	--Note that this function is called from a global callback, not from a change handler.
	--This was Max's preferred way of handling deletes since this event occurs before the object 
	--itself has been changed by the actual delete procedure.  This arguments passed into here
	--should be entirely valid.
	fn OnNodeDeleted =
	(
		if isConnected == true and disableChangeEvents == false then
		(
			print ("OnNodeDeleted called.")
			local deletedObjects = callbacks.notificationParam()		
			for nodeIndex = 1 to deletedObjects.count do
			(
				lightGUID = GetLightGuidFromMap deletedObjects[nodeIndex]
				if lightGUID != 0 then
				(
					print ("OnNodeDeleted: " + lightGUID as string)
					RemoteConnection.SendCommand("le_remove " + lightGUID as string)
					ClearLightGuidMap()
				)
			)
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
			--Create the time cycle widgets if they haven't been created.
			RemoteConnection.SendCommand("widget \"" + CreateTimeCycleWidgetName + "\"");
			RemoteConnection.SendSyncCommand()
			
			--Acquire the current time in game.
			RemoteConnection.WriteBoolWidget TimeOverrideWidgetName true
			currentOverrideTime = RemoteConnection.ReadIntWidget CurrentTimeOverrideWidgetName
			--Convert this from minutes to hours.
			currentOverrideTime = currentOverrideTime / 60
			
			optionsPanel.Enabled = true
			overrideTimeTextBox.Text = currentOverrideTime as string
			
			--Create the lighting widgets if they haven't been already.
			RemoteConnection.SendCommand("widget \"" + CreateLightsWidgetName + "\"");
			RemoteConnection.SendSyncCommand()
			
			--Put a watch on the Light Widgets.
			RemoteConnection.SendCommand("getupdates \"" + LightWidgetGroup + "\" on");
			
			RemoteConnection.WriteBoolWidget EnableLightsWidgetName true
			RemoteConnection.SendSyncCommand()
			
			RemoteConnection.SendCommand("le_init");
			RemoteConnection.SendSyncCommand();
			
			isConnected = true
			selectedLight = undefined
			ClearLightGuidMap()
			OnSelectionChange()
			
			--Update the system with any user interface elements that may have been changed since the latest selection.
			UpdateDisplayOptions()
			
			--Create a periodic timer to ping the connection status in the assembly.
			connectionTimer = dotNetObject "System.Windows.Forms.Timer"
			dotnet.addEventHandler connectionTimer "tick" OnTick
			connectionTimer.Interval = timerInterval
			connectionTimer.Start()
			
			connectButton.Text = "Disconnect"			
		
		)
	),
	
	fn OnDisconnect =
	(
		if connectionTimer != undefined then
		(
			--Stop the ongoing timer.
			connectionTimer.Stop()
		)
		
		--Remove the watch on the Light Widgets.
		RemoteConnection.SendCommand("getupdates \"" + LightWidgetGroup + "\" off");
		
		RemoteConnection.SendCommand("le_shutdown");
		RemoteConnection.SendSyncCommand();
		
		-- Disconnect from current console.
		--Double-check the connection here in case some failsafe is calling OnDisconnected for good measure.
		--Otherwise, we'll spam the disconnected network protocol and go in an infinite loop.
		if isConnected == true and RemoteConnection.IsConnected() == true then 
		(
			-- Disable the time cycle override.
			RemoteConnection.WriteBoolWidget TimeOverrideWidgetName false
			
			-- Disable the light editing.
			RemoteConnection.WriteBoolWidget EnableLightsWidgetName false
		)
		
		RemoteConnection.Disconnect()			
		isConnected = false

		if connectButton != undefined then
		(
			connectButton.Text = "Connect" 
		)
		--This may not be desirable, depending on how robust the search-matching system is between Max
		--and the game.   Perhaps this is best broken out into a separate button to reset the mappings 
		--at the risk of convoluting the user interface.
		ClearLightGuidMap()
		ResetSelection()
		optionsPanel.Enabled = false
		SetSelectStatus undefined
	),
	
	fn OnFormClosing = 
	(
		lightEditorInstanceNG.DeleteHandlers()
		lightEditorInstanceNG.OnDisconnect()
		
		lightEditorInstanceNG.DestroyUI()
		
		callbacks.removeScripts id:#consoleSelectionChanged
		callbacks.removeScripts #selectedNodesPreDelete id:#consoleDelete
		callbacks.removeScripts #nodeCreated id:#consoleNodeCreated
		callbacks.removeScripts #nodeLinked id:#consoleNodeLinked
		callbacks.removeScripts #nodeUnlinked id:#consoleNodeUnlinked
		callbacks.removeScripts #filePreOpen id:#consoleFilePreOpen
	),
	
	fn OnConnectButtonClick s e =
	(
		if lightEditorInstanceNG.isConnected == false then
		(
			lightEditorInstanceNG.OnConnect()
		)
		else
		(
			lightEditorInstanceNG.OnDisconnect()
		)
	),
	
	fn OnHelpLinkClicked = 
	(
		shellLaunch "explorer.exe" lightEditorInstanceNG.HelpLinkURL 
	),

	fn OnCutsceneModeToggle = 
	(
		lightEditorInstanceNG.ChangeCutsceneMode()
	),
	
	fn OnTimeOverrideTextChanged = 
	(
		lightEditorInstanceNG.ChangeTimeOverride()
	),
	
	fn OnDisplayOptionsSelectedIndexChanged s e = 
	(
		lightEditorInstanceNG.UpdateDisplayOptions()
	),
	
	fn OnFocusOnLight = 
	(
		lightEditorInstanceNG.FocusOnCurrentLight()
	),
	
	fn OnLightCostPressed s e =
	(
		lightEditorInstanceNG.LightCostDisplay()
	),
	
	fn OnUpdateAttributesClick =
	(
		lightEditorInstanceNG.UpdateAttributes()
	),
	
	fn OnUpdateInstancesClick = 
	(
		lightEditorInstanceNG.UpdateInstances()
	),
	
	--////////////////////////////////////////////////////////////////////
	-- Copy the light properties to a temporary buffer
	--///////////////////////////////////////////////////////////////////
	fn OnCopyPropsButtonClick s e =
	(
		local fromLight = selection[1]
		if GetAttrClass fromLight != "Gta LightPhoto" then return false
		
		--just store a reference to the light and transfer the properties in the paste.
		lightEditorInstanceNG.lightPropertyCopy = fromLight
		lightEditorInstanceNG.pastePropsButton.Enabled = true
	),
	
	--////////////////////////////////////////////////////////////////////
	-- Copies the property and any sub properties between Source and Target
	-- Work around for [1022518] where we cannot copy the #RAGE_Light property directly
	-- so instead we copy each of the sub properties (recursively)
	--///////////////////////////////////////////////////////////////////
	fn CopyProperty Source Target PropertyName =
	(
		--Check target and source has the property
		if( HasProperty Source PropertyName and HasProperty Target PropertyName ) then
		(
			local SourceProperty = GetProperty Source PropertyName
			local TargetProperty = GetProperty Target PropertyName
			
			--Try and determine if we have any sub properties
			local HasSubProperties = false

			-- Don't check lightmaps for subproperties:
			if not (isKindOf SourceProperty textureMap) do 
			(
				try
				(
					HasSubProperties = (GetPropNames SourceProperty != undefined)
				) catch()
			)
				
			--Enumerate any sub properties
			if( HasSubProperties ) then
			(
				--If it does then copy each of the sub properties 
				for SubPropertyName in ( GetPropNames SourceProperty ) do
				(
					CopyProperty SourceProperty TargetProperty SubPropertyName
				)
			)
			--Otherwise just copy the property straight across
			else
			(
				if( SourceProperty != Undefined ) then
				(
					SetProperty Target PropertyName SourceProperty
				)
			)
		)		
	),
	
	--////////////////////////////////////////////////////////////////////
	-- Paste the light properties from the temporary buffer
	--///////////////////////////////////////////////////////////////////
	fn OnPastePropsButtonClick s e =
	(
		local toLight = selection[1]
		if GetAttrClass toLight != "Gta LightPhoto" then return false
		local fromLight = lightEditorInstanceNG.lightPropertyCopy
		local fromLightType = lightEditorInstanceNG.GetLightType fromLight
		local toLightType = lightEditorInstanceNG.GetLightType toLight
		
		--get properties of the source light
		local excluded = #(#lightType, #Omni_Light, #Free_Spot, #Target_Spot, #Free_Directional_Light, #Target_Directional_Light)
		
		--if its capsule to capsule then copy the capsule width, otherwise. skip it!
		if toLightType == #Capsule and fromLightType != #Capsule then
		(
			join excluded #(#lightWidthAttenEnd, #lightAttenEnd, #lightExpFalloff)
		)
		
		for prop in (getPropNames fromLight) where findItem excluded prop == 0 do
		(
			local val = getProperty fromLight prop
			lightEditorInstanceNG.CopyProperty fromLight toLight prop		
		)
		
		--copy the wirecolor
		setProperty toLight #wireColor (getProperty fromLight #wireColor)
	),

	fn CreateUI = 
	(
		sizeTypeAbsolute = (dotNetClass "System.Windows.Forms.SizeType").Absolute
		sizeTypePercent = (dotNetClass "System.Windows.Forms.SizeType").Percent
		
		mainForm = dotNetObject "maxCustomControls.maxForm"
		mainForm.Size = dotNetObject "System.Drawing.Size" formDefaultWidth formDefaultHeight
		mainForm.Text = "Light Editor - Next Gen"
		mainForm.startPosition = startingPosition_Manual
		mainForm.Location = dotNetObject "System.Drawing.Point" 100 120
		mainForm.FormBorderStyle = formBorderStyle_FixedToolWindow		--Is there a better alternative?
		mainForm.MaximumSize = dotNetObject "System.Drawing.Size" maxWidth maxHeight
		mainForm.MinimumSize = dotNetObject "System.Drawing.Size" minWidth minHeight
		dotNet.AddEventHandler mainForm "Closing" OnFormClosing
				
		-- Create elements of the base form.
		--Main Panel
		mainPanel = dotNetObject "TableLayoutPanel"
		mainPanel.Dock = dockStyle_Fill
		mainPanel.cellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		mainPanel.columnCount = 1
		mainPanel.columnStyles.Add (dotNetObject "ColumnStyle" sizeTypePercent 100)
		mainPanel.rowCount = 4
		mainPanel.RowStyles.Add (dotNetObject "RowStyle" sizeTypeAbsolute 40)	-- Help button
		mainPanel.RowStyles.Add (dotNetObject "RowStyle" sizeTypeAbsolute 30)	--Connect button
		mainPanel.RowStyles.Add (dotNetObject "RowStyle" sizeTypeAbsolute 205)	-- options panel
		mainPanel.RowStyles.Add (dotNetObject "RowStyle" sizeTypeAbsolute 50)	-- Light property transfer
		
		feedbackPanel = dotNetObject "System.Windows.Forms.Panel"
		feedbackPanel.Location = dotNetObject "System.Drawing.Point" 3 3
		feedbackPanel.Size = dotNetObject "System.Drawing.Size" formDefaultWidth 50
		feedbackPanel.SuspendLayout()
		
		helpLinkLabel = dotNetObject "System.Windows.Forms.LinkLabel"
		helpLinkLabel.Text = "Help"
		helpLinkLabel.Width = defaultLinkLabelWidth
		helpLinkLabel.Height = defaultLinkLabelHeight
		helpLinkLabel.Anchor = (dotnetclass "System.Windows.Forms.AnchorStyles").Right
		helpLinkLabel.Location = dotNetObject "System.Drawing.Point" 110 3
		dotNet.AddEventHandler helpLinkLabel "LinkClicked" OnHelpLinkClicked
		feedbackPanel.Controls.Add helpLinkLabel
		
		lightSelectionheader = dotNetObject "System.Windows.Forms.Label"
		lightSelectionheader.Text = "Found light:"
		lightSelectionheader.Width = 65
		lightSelectionheader.Height = defaultLinkLabelHeight
		lightSelectionheader.Location = dotNetObject "System.Drawing.Point" 3 (helpLinkLabel.Size.Height+5)
		feedbackPanel.Controls.Add lightSelectionheader
		
		lightSelectionStatus = dotNetObject "System.Windows.Forms.Label"
		lightSelectionStatus.Text = "None"
		lightSelectionStatus.Width = 50
		lightSelectionStatus.Height = defaultLinkLabelHeight
		lightSelectionStatus.Location = dotNetObject "System.Drawing.Point" 65 (helpLinkLabel.Size.Height+5)
		feedbackPanel.Controls.Add lightSelectionStatus
		
		mainPanel.Controls.Add feedbackPanel 0 0

		connectButton = dotNetObject "Button"
		connectButton.Width = defaultButtonWidth
		connectButton.Height = defaultButtonHeight
		connectButton.Text = "Connect"
		connectButton.Font = Font_Calibri
		connectButton.Location = dotNetObject "System.Drawing.Point" 3 (feedbackPanel.Size.Height+5)
		connectButton.FlatStyle =  connectButton.FlatStyle.System
		dotNet.AddEventHandler connectButton "Click" OnConnectButtonClick
		mainPanel.Controls.Add connectButton 1 0
		try( dotnet.setLifetimeControl connectButton #dotnet) catch()
		
		optionsPanel = dotNetObject "System.Windows.Forms.Panel"
		optionsPanel.Location = dotNetObject "System.Drawing.Point" 3 (helpLinkLabel.Location.Y+helpLinkLabel.Size.Height+5)
		optionsPanel.Size = dotNetObject "System.Drawing.Size" formDefaultWidth 250
		optionsPanel.SuspendLayout()

		cutsceneModeCheckBox = dotNetobject "System.Windows.Forms.Checkbox"
		cutsceneModeCheckBox.Text = "Cutscene Mode"
		cutsceneModeCheckBox.Checked = false
		cutsceneModeCheckBox.Size = dotNetObject "System.Drawing.Size" defaultButtonWidth 25
		cutsceneModeCheckBox.Location = dotNetObject "System.Drawing.Point" 3 0
		dotNet.AddEventHandler cutsceneModeCheckBox "CheckedChanged" OnCutsceneModeToggle
		try( dotnet.setLifetimeControl cutsceneModeCheckBox #dotnet) catch()
		
		optionsPanel.Controls.Add cutsceneModeCheckBox
		
		lightStatusLabel = dotNetObject "System.Windows.Forms.Label"
		lightStatusLabel.Text = "Light Status:" 
		lightStatusLabel.Size = dotNetObject "System.Drawing.Size" 75 25
		lightStatusLabel.Location = dotNetObject "System.Drawing.Point" 3 0
		
		lightStatusText = dotNetObject "System.Windows.Forms.Label"
		lightStatusText.Text = "Enabled" 
		lightStatusText.Size = dotNetObject "System.Drawing.Size" 75 25
		lightStatusText.Location = dotNetObject "System.Drawing.Point" (lightStatusLabel.Location.X+lightStatusLabel.Size.Width) 1
		
		optionsPanel.Controls.Add lightStatusLabel
		optionsPanel.Controls.Add lightStatusText

		overrideTimeLabel = dotNetObject "System.Windows.Forms.Label"
		overrideTimeLabel.Text = "Current Hour:" 
		overrideTimeLabel.Size = dotNetObject "System.Drawing.Size" 75 25
		overrideTimeLabel.Location = dotNetObject "System.Drawing.Point" 3 (lightStatusLabel.Location.Y+lightStatusLabel.Size.Height)
		
		overrideTimeTextBox = dotNetObject "System.Windows.Forms.NumericUpDown"
		overrideTimeTextBox.Increment = 1
		overrideTimeTextBox.Minimum = -1
		overrideTimeTextBox.Maximum = 24
		overrideTimeTextBox.Width = defaultButtonWidth - overrideTimeLabel.Width - 10
		overrideTimeTextBox.Height = overrideTimeLabel.Height
		overrideTimeTextBox.Location = dotNetObject "System.Drawing.Point" (overrideTimeLabel.Location.X+overrideTimeLabel.Size.Width) overrideTimeLabel.Location.Y
		overrideTimeTextBox.Text = ""
		dotNet.AddEventHandler overrideTimeTextBox "TextChanged" OnTimeOverrideTextChanged
		try( dotnet.setLifetimeControl overrideTimeTextBox #dotnet) catch()
		
		optionsPanel.Controls.Add overrideTimeLabel
		optionsPanel.Controls.Add overrideTimeTextBox
		
		displayOptionsLabel = dotNetObject "System.Windows.Forms.Label"
		displayOptionsLabel.Text = "Display:" 
		displayOptionsLabel.Size = dotNetObject "System.Drawing.Size" 47 20
		displayOptionsLabel.Location = dotNetObject "System.Drawing.Point" 3 (overrideTimeLabel.Location.Y+overrideTimeLabel.Height)
		
		displayComboBox = dotNetObject "System.Windows.Forms.ComboBox"
		displayComboBox.Width = defaultButtonWidth - displayOptionsLabel.Width - 2
		displayComboBox.Height = defaultButtonHeight
		displayComboBox.DropDownStyle = DropDownList;
		displayComboBox.Location = dotNetObject "System.Drawing.Point" (displayOptionsLabel.Location.X+displayOptionsLabel.Size.Width) (overrideTimeTextBox.Location.Y+overrideTimeTextBox.Size.Height+5)
		
		for displayIndex=1 to DisplayOptions.count do
		(
			displayComboBox.Items.Add(DisplayOptions[displayIndex])
		)
		
		displayComboBox.SelectedIndex = 0
		dotNet.AddEventHandler displayComboBox "SelectedIndexChanged" OnDisplayOptionsSelectedIndexChanged
		try( dotnet.setLifetimeControl displayComboBox #dotnet) catch()
		
		optionsPanel.Controls.Add displayOptionsLabel
		optionsPanel.Controls.Add displayComboBox
				
		focusOnLightButton = dotNetObject "System.Windows.Forms.Button"
		focusOnLightButton.Width = defaultButtonWidth
		focusOnLightButton.Height = defaultButtonHeight
		focusOnLightButton.Text = "Focus on Current Light"
		focusOnLightButton.Location = dotNetObject "System.Drawing.Point" 0 (displayComboBox.Location.Y+displayComboBox.Size.Height+2)
		focusOnLightButton.FlatStyle = focusOnLightButton.FlatStyle.Flat
		focusOnLightButton.FlatAppearance.BorderColor = (dotNetClass "System.Drawing.Color").Black
		dotNet.AddEventHandler focusOnLightButton "Click" OnFocusOnLight
		try( dotnet.setLifetimeControl focusOnLightButton #dotnet) catch()
		
		lightCostButton = dotNetObject "Button"
		lightCostButton.Width = defaultButtonWidth
		lightCostButton.Height = defaultButtonHeight
		lightCostButton.Text = "Toggle Light Cost"
		lightCostButton.Location = dotNetObject "System.Drawing.Point" 0 (focusOnLightButton.Location.Y+focusOnLightButton.Size.Height)
		lightCostButton.FlatStyle = lightCostButton.FlatStyle.Flat
		lightCostButton.FlatAppearance.BorderColor = (dotNetClass "System.Drawing.Color").Black
		--lightCostButton.FlatAppearance.BorderSize = 1
		dotNet.AddEventHandler lightCostButton "Click" OnLightCostPressed
		try( dotnet.setLifetimeControl lightCostButton #dotnet) catch()

		selectLightInMaxButton = dotNetObject "System.Windows.Forms.Button"
		selectLightInMaxButton.Width = defaultButtonWidth
		selectLightInMaxButton.Height = defaultButtonHeight
		selectLightInMaxButton.Text = "Select Light From Picker"
		selectLightInMaxButton.Location = dotNetObject "System.Drawing.Point" 0 (lightCostButton.Location.Y+lightCostButton.Size.Height)
		selectLightInMaxButton.FlatStyle = selectLightInMaxButton.FlatStyle.Flat
		selectLightInMaxButton.FlatAppearance.BorderColor = (dotNetClass "System.Drawing.Color").Black
		dotNet.AddEventHandler selectLightInMaxButton "Click" OnSelectLightInMax
		try( dotnet.setLifetimeControl selectLightInMaxButton #dotnet) catch()
		
		updateAttributesButton = dotNetObject "System.Windows.Forms.Button"
		updateAttributesButton.Width = defaultButtonWidth
		updateAttributesButton.Height = defaultButtonHeight
		updateAttributesButton.Text = "Update Attributes"
		updateAttributesButton.Location = dotNetObject "System.Drawing.Point" 0 (selectLightInMaxButton.Location.Y+selectLightInMaxButton.Size.Height)
		updateAttributesButton.FlatStyle = updateAttributesButton.FlatStyle.Flat
		updateAttributesButton.FlatAppearance.BorderColor = (dotNetClass "System.Drawing.Color").Black
		dotNet.AddEventHandler updateAttributesButton "Click" OnUpdateAttributesClick
		try( dotnet.setLifetimeControl updateAttributesButton #dotnet) catch()
		
		updateInstancesButton = dotNetObject "System.Windows.Forms.Button"
		updateInstancesButton.Width = defaultButtonWidth
		updateInstancesButton.Height = defaultButtonHeight
		updateInstancesButton.Text = "Update Instances"
		updateInstancesButton.Location = dotNetObject "System.Drawing.Point" 0 (updateAttributesButton.Location.Y+updateAttributesButton.Size.Height)
		updateInstancesButton.FlatStyle = updateInstancesButton.FlatStyle.Flat
		updateInstancesButton.FlatAppearance.BorderColor = (dotNetClass "System.Drawing.Color").Black
		dotNet.AddEventHandler updateInstancesButton "Click" OnUpdateInstancesClick
		try( dotnet.setLifetimeControl updateInstancesButton #dotnet) catch()
		
		optionsPanel.Controls.Add focusOnLightButton
		optionsPanel.Controls.Add lightCostButton
		optionsPanel.Controls.Add selectLightInMaxButton
		optionsPanel.Controls.Add updateAttributesButton
		optionsPanel.Controls.Add updateInstancesButton
		optionsPanel.Enabled = false --Disabled until connected
		
		--Light property buffer transfer (Copy, Paste, Restore)
		lightPropsGroup = dotNetObject "System.Windows.Forms.GroupBox"
		lightPropsGroup.Text = "Property Transfer"
		lightPropsGroup.FlatStyle = lightPropsGroup.FlatStyle.System
		
			lightPropsPanel = dotNetObject "System.Windows.Forms.FlowLayoutPanel"
			lightPropsPanel.Dock = dockStyle_Fill
			--lightPropsPanel.Margin = dotNetObject "Padding" 20
			
				copyPropsButton = dotNetObject "Button"
				copyPropsButton.size = dotNetObject "System.Drawing.Size" 35 25
				copyPropsButton.FlatStyle = copyPropsButton.FlatStyle.System
				copyPropsButton.text = "Copy"
				copyPropsButton.Margin = dotNetObject "Padding" 4
				dotNet.AddEventHandler copyPropsButton "Click" OnCopyPropsButtonClick
				
				pastePropsButton = dotNetObject "Button"
				pastePropsButton.size = dotNetObject "System.Drawing.Size" 35 25
				pastePropsButton.FlatStyle = pastePropsButton.FlatStyle.System
				pastePropsButton.text = "Paste"
				pastePropsButton.Margin = dotNetObject "Padding" 4
				pastePropsButton.Enabled = false
				dotNet.AddEventHandler pastePropsButton "Click" OnPastePropsButtonClick
			
			lightPropsPanel.Controls.Add copyPropsButton
			lightPropsPanel.Controls.Add pastePropsButton
			
			try( dotnet.setLifetimeControl copyPropsButton #dotnet) catch()
			try( dotnet.setLifetimeControl pastePropsButton #dotnet) catch()
			
			lightPropsGroup.controls.add lightPropsPanel
		
		mainPanel.Controls.Add optionsPanel 2 0
		mainPanel.Controls.Add lightPropsGroup 3 0
		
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
	)
)

lightEditorInstanceNG = LightEditorStructNG()
lightEditorInstanceNG.lightAttributeWidgetMap = LightAttributeWidgetMapNG()
lightEditorInstanceNG.lightAttributeValidationMap = LightAttributeValidationMapNG()