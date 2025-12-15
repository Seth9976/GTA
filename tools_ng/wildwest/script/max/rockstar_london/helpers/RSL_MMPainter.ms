---------------------------------------------------------------------------------------------------------------------------------------
-- RSL_MMPainter
-- By Paul Truss
-- Senior Technical Artist
-- Rockstar Games London
-- 12/01/2011
--
-- Tools for painting micro-movement props
---------------------------------------------------------------------------------------------------------------------------------------

-- dotNet class shortcuts script
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_dotNetClasses.ms")
-- dotNet UI functions script
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_dotNetUIOps.ms")

filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/helpers/RSL_MMPainterPreset.ms")
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/helpers/RSL_MMPainterFill.ms")
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/helpers/RSL_MMPainterRandom.ms")
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/helpers/RSL_MMPainterAO.ms")
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/helpers/RSL_MMPainterColorAdjust.ms")
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/helpers/RSL_MMPainterValue.ms")

struct RSL_VChannelInfo
(
	channel = 0,
	r = true,
	g = true,
	b = true
)

global RSL_Painter

struct RSL_MMPainter
(
	---------------------------------------------------------------------------------------------------------------------------------------
	-- Struct variables
	---------------------------------------------------------------------------------------------------------------------------------------
	
	INIfile = RsConfigGetWildWestDir() + "/script/max/rockstar_london/config/mmPainter.ini",
	helpLink = "https://mp.rockstargames.com/index.php/MicroMovement_Painter",
	
	preset = RSL_MMPainterPreset(),
	fill = RSL_MMPainterFill(),
	rand = RSL_MMPainterRandom(),
	AO = RSL_MMPainterAO(),
	adjust = RSL_MMPainterColorAdjust(),
	colourValue = RSL_MMPainterValue(),
	
	currentChannel,
	currentMode,
	
	mmChannel = 11,
	displayChannel = 20,
	
	theObject,
	selectedArray = #(),
	
	abortPainting = false,
	
	guideCircle,
	guideLine,
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- UI variables
	---------------------------------------------------------------------------------------------------------------------------------------
	painterForm,
	helpButton,
	initButton,initOptionsButton,
	channelTableLayout,
	mmCheckButton,redCheckButton,GreenCheckButton,BlueCheckButton,AOCheckButton,
	toolsTableLayout,
	mControl,
	paintCheckButton,fillButton,fillOptionsButton,randomButton,randomOptionsButton,eraseButton,
	adjustButton,AOButton,AOoptionsButton,
	sizeNumeric,strengthNumeric,valueButton,valuePickButton,
	---------------------------------------------------------------------------------------------------------------------------------------
	--
	-- FUNCTIONS
	--
	---------------------------------------------------------------------------------------------------------------------------------------
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findVC()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findVC array VC =
	(
		local result = 0
		
		for i = 1 to array.count do 
		(
			if array[i].VC == VC then
			(
				result = i
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- setMapVert()
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn setMapVert index object channel value =
	(
		meshOp.setMapVert object channel index value
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- setMapVerts()
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn setMapVerts data object channel =
	(
		setMapVert data.indexArray object channel data.VC
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createOptimisedMapVertArray()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createOptimisedMapVertArray array =
	(
		local result = #()
		
		for i = 1 to array.count do
		(
			local mapVert = array[i]
			
			local index = findVC result mapVert
			
			if index == 0 then
			(
				append result (DataPair VC:mapVert indexArray:#(i))
			)
			else
			(
				append result[index].indexArray i
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- condenseMapVerts()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn condenseMapVerts object channel =
	(
		local VCArray = #()
		
		for v in object.verts do 
		(
-- 			local faceArray = polyop.getFacesUsingVert object v.index
			local faceArray = meshOp.getFacesUsingVert object v.index
			local mapVertArray = #()
			
			for face in faceArray do 
			(
-- 				local indexArray = polyop.getFaceVerts object face
				local facePoint3 = (getFace object face)
				local indexArray = for v = 1 to 3 collect facePoint3[v]
				local vertIndex = findItem indexArray v.index
-- 				local mapVertIndex = (polyOp.getMapFace object channel face)[vertIndex]
				local mapVertIndex = (meshOp.getMapFace object channel face)[vertIndex]
-- 				append mapVertArray (polyOp.getMapVert object channel mapVertIndex)
				append mapVertArray (meshOp.getMapVert object channel mapVertIndex)
			)
			
			local newColour = [0,0,0]
			
			for colour in mapVertArray do
			(
				newColour += colour
			)
			
			newColour /= mapVertArray.count
			
			if newColour.x > 1 then newColour.x == 1
			if newColour.y > 1 then newColour.y == 1
			if newColour.z > 1 then newColour.z == 1
			
			append VCArray newColour
		)
		
		local optimisedVCArray = createOptimisedMapVertArray VCArray
		
-- 		polyOp.defaultMapFaces object channel
		meshOp.defaultMapFaces object channel
		setMapVerts optimisedVCArray object channel
		update object
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- setupTools()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn setupTools mode =
	(
		if mode.checked then
		(
			toolsTableLayout.enabled = true
			
			local mmEnabled = mode.name == "mmCheckButton"
			local channelEnabled = mode.name == "redCheckButton" or mode.name == "GreenCheckButton" or \
												mode.name == "BlueCheckButton" or mode.name == "AOCheckButton"
			local aoEnabled = mode.name == "AOCheckButton"
			
			channelTableLayout.enabled = not paintCheckButton.checked and not valuePickButton.checked
			
			paintCheckButton.enabled = channelEnabled and not aoEnabled and not valuePickButton.checked
			fillButton.enabled = (channelEnabled or mmEnabled) and not paintCheckButton.checked and not aoEnabled and not valuePickButton.checked
			fillOptionsButton.enabled = (channelEnabled or mmEnabled) and not paintCheckButton.checked and not aoEnabled and not valuePickButton.checked
			randomButton.enabled = channelEnabled and not paintCheckButton.checked and not aoEnabled and not valuePickButton.checked
			randomOptionsButton.enabled = (channelEnabled) and not paintCheckButton.checked and not aoEnabled and not valuePickButton.checked
			adjustButton.enabled = channelEnabled and not paintCheckButton.checked and not valuePickButton.checked
			AOButton.enabled = aoEnabled and not paintCheckButton.checked and not valuePickButton.checked
			AOoptionsButton.enabled = aoEnabled and not paintCheckButton.checked and not valuePickButton.checked
			valueButton.enabled = (channelEnabled or mmEnabled) and not aoEnabled and not valuePickButton.checked
			valuePickButton.enabled = channelEnabled and not aoEnabled and not paintCheckButton.checked
		)
		else
		(
			toolsTableLayout.enabled = false
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- revert()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn revert =
	(
		if isValidNode RSL_Painter.theObject then
		(
			flagForeground RSL_Painter.theObject false
			try
			(
				meshOp.setMapSupport RSL_Painter.theObject RSL_Painter.displayChannel false
				meshOp.setNumMaps RSL_Painter.theObject (mmChannel + 1) keep:true
				
				for i = 2 to 10 do 
				(
					meshOp.setMapSupport RSL_Painter.theObject i false
				)
			)
			catch()
		)
		
		if RSL_Painter.currentChannel != undefined then
		(
			RSL_Painter.theObject.vertexColorType = if RSL_Painter.currentChannel.channel > 0 then #map_channel else #color
			RSL_Painter.theObject.vertexColorMapChannel = RSL_Painter.currentChannel.channel
		)
		else
		(
			RSL_Painter.theObject.showVertexColors = false
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- cb_selectionChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn cb_selectionChanged =
	(
		try (preset.presetOptionsForm.close()) catch()
		try (fill.fillOptionsForm.close()) catch()
		try (rand.randomOptionsForm.close()) catch()
		try (AO.AOoptionsForm.close()) catch()
		try (adjust.colourAdjustForm.close()) catch()
		try (colourValue.valueForm.close()) catch()
		
		if (isValidNode theObject) then revert()
		
		if (selection as array).count == 1 then
		(
			theObject = selection[1]
			
			channelTableLayout.enabled = false
			toolsTableLayout.enabled = false
			
			mmCheckButton.checked = false
			redCheckButton.checked = false
			GreenCheckButton.checked = false
			BlueCheckButton.checked = false
			AOCheckButton.checked = false
			
			if (GetAttrClass theObject) == "Gta Object" and (classOf theObject) != XRefObject then
			(
				initButton.enabled = true
				initOptionsButton.enabled = true
				
				fill.start = [theObject.center.x,theObject.center.y,theObject.min.z] - theObject.pos
				fill.end = [theObject.center.x,theObject.center.y,theObject.max.z] - theObject.pos
				fill.center = theObject.center - theObject.pos
				fill.outerRadius = distance theObject.center theObject.max
				fill.innerRadius = fill.outerRadius * 0.5
				
				flagForeground theObject true
			)
			else
			(
				initButton.enabled = false
				initOptionsButton.enabled = false
				
				theObject = undefined
			)
		)
		else
		(
			initButton.enabled = false
			initOptionsButton.enabled = false
			channelTableLayout.enabled = false
			toolsTableLayout.enabled = false
			
			mmCheckButton.checked = false
			redCheckButton.checked = false
			GreenCheckButton.checked = false
			BlueCheckButton.checked = false
			AOCheckButton.checked = false
			
			theObject = undefined
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- initialiseObject()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn initialiseObject =
	(
		convertToMesh theObject
		
		local newMM = false
		local newAO = false
		
		if not (meshOp.getMapSupport theObject mmChannel) then
		(
			if (meshOp.getNumMaps theObject) < (displayChannel + 1) then
			(
				meshOp.setNumMaps theObject (displayChannel + 1) keep:true
			)
			
			meshOp.setMapSupport theObject mmChannel true
			
			newMM = true
		)
		else
		(
			if (meshOp.getNumMaps theObject) < (displayChannel + 1) then
			(
				meshOp.setNumMaps theObject (displayChannel + 1) keep:true
			)
		)
		
		if not (meshOp.getMapSupport theObject 0) then
		(
			meshOp.setMapSupport theObject 0 true
			
			newAO = true
		)
		
		meshOp.setMapSupport theObject displayChannel true
		
		if newMM then
		(
			setMapVerts (dataPair VC:[0,0,0] indexArray:(for i = 1 to (meshOp.getNumMapVerts theObject mmChannel) collect i)) theObject mmChannel 
			
			if preset.presetMM then
			(
				preset.assignMicroMovement()
			)
		)
		else
		(
			if preset.presetMM and (queryBox "Overwrite the current micro-movement values?" title:"Warning...") then
			(
				setMapVerts (dataPair VC:[0,0,0] indexArray:(for i = 1 to (meshOp.getNumMapVerts theObject mmChannel) collect i)) theObject mmChannel 
				
				preset.assignMicroMovement()
			)
			else
			(
				if (meshOp.getNumMapVerts theObject mmChannel) != theObject.verts.count then
				(
					condenseMapVerts theObject mmChannel
				)
			)
		)
		
		if newAO then
		(
			setMapVerts (dataPair VC:[1,1,1] indexArray:(for i = 1 to (meshOp.getNumMapVerts theObject 0) collect i)) theObject 0
			
			if preset.presetAO then
			(
				preset.assignAO()
			)
		)
		else
		(
			if preset.presetAO and (queryBox "Overwrite the current ambient occlusion values?" title:"Warning...") then
			(
				setMapVerts (dataPair VC:[1,1,1] indexArray:(for i = 1 to (meshOp.getNumMapVerts theObject 0) collect i)) theObject 0
				
				preset.assignAO()
			)
		)
		
		update theObject
		
		channelTableLayout.enabled = true
		initButton.enabled = false
		initOptionsButton.enabled = false
		try (preset.presetOptionsForm.close()) catch()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- assignToDisplay()
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn assignToDisplay mapVert =
	(
-- 		local currentColor = polyOp.getMapVert theObject currentChannel.channel mapVert
		local currentColor = meshOp.getMapVert theObject currentChannel.channel mapVert
		local displayColour = [0,0,0]
		
		if currentChannel.r then displayColour.x += currentColor.x
		if currentChannel.g then displayColour.y += currentColor.y
		if currentChannel.b then displayColour.z += currentColor.z
		
-- 		print (displayColour * 255)
		
-- 		polyop.setMapVert theObject displayChannel mapVert displayColour
		meshOp.setMapVert theObject displayChannel mapVert displayColour
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- setupDisplayChannel()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn setupDisplayChannel channelData =
	(
		local fCount = (meshOp.getNumMapFaces theObject channelData.channel)
		local vCount = (meshOp.getNumMapVerts theObject channelData.channel)
		
		meshop.defaultMapFaces theObject displayChannel
		meshOp.setNumMapVerts theObject displayChannel vCount
		
		for i = 1 to fCount do 
		(
			local mapFace = meshop.getMapFace theObject channelData.channel i
			meshop.setMapFace theObject displayChannel i mapFace
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- displayChannel()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn showChannel object state =
	(
		if state then
		(
			setupDisplayChannel currentChannel
			
			local mapVertArray = (for v = 1 to (meshOp.getNumMapVerts theObject displayChannel) collect v)
			
			assignToDisplay mapVertArray
			
			theObject.showVertexColors = true
			theObject.vertexColorType = #map_channel
			theObject.vertexColorMapChannel = displayChannel
		)
		else
		(
			theObject.showVertexColors = false
		)
		
		update theObject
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
	-- makeGuides()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn makeGuides =
	(
		try(delete guideCircle)catch()
		try(delete guideLine)catch()
		
		local size = (decimalToFloat sizeNumeric) * 0.5
		guideCircle = circle radius:size
		guideLine = line()
		
		addNewSpline guideLine
		addKnot guideLine 1 #corner #line [0,0,0]
		addKnot guideLine 1 #corner #line (guideLine.dir * size)
		updateShape guideLine
		
		guideCircle.wireColor = orange
		guideLine.wireColor = orange
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- timerRollout()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn timerRollout = 
	(
		try (destroyDialog RSL_PainterTimer) catch()
		
		rollout RSL_PainterTimer "R* Timer"
		(
			timer tmr_checkTools interval:200
			
			on tmr_checkTools tick do
			(
				if toolmode.commandmode != 3247 then
				(
					RSL_Painter.abortPainting = false
					
					RSL_Painter.paintCheckButton.checked = false
					RSL_Painter.valuePickButton.checked = false
					
					RSL_Painter.setupTools RSL_Painter.currentMode
					try(delete RSL_Painter.guideCircle ;delete RSL_Painter.guideLine ;)catch()
					
					destroyDialog RSL_PainterTimer
				)
			)
		)
		
		createDialog RSL_PainterTimer pos:[-256,0]
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- collectVertex()
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn collectVertex vertex pos normal &result =
	(
		local vertexDistance = distance vertex.pos pos
		
		if vertexDistance < ((decimalToFloat sizeNumeric) * 0.5) then
		(
-- 			local vertFaces = (polyOp.getFacesUsingVert theObject vertex.index) as array
			local vertFaces = (meshOp.getFacesUsingVert theObject vertex.index) as array
			
			for face in vertFaces do
			(
-- 				in coordsys (inverse (viewport.GetTM())) faceNormal = polyOp.getFaceNormal object face
-- 				in coordsys (matrixFromNormal normal) faceNormal = polyOp.getFaceNormal theObject face
				in coordsys (matrixFromNormal normal) faceNormal = getFaceNormal theObject face
				
				if faceNormal.z > 0 do
				(
					appendIfUnique result vertex
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- clamp()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn clamp colour =
	(
		local result = colour
		
		if result.x < 0 then result.x = 0
		if result.x > 1 then result.x = 1
		
		if result.y < 0 then result.y = 0
		if result.y > 1 then result.y = 1
		
		if result.z < 0 then result.z = 0
		if result.z > 1 then result.z = 1
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getVertexUsingMapVert()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getVertexUsingMapVert object channelData mapVert =
	(
		local fIndex = ((meshop.getMapFacesUsingMapVert object channelData.channel mapVert) as array)[1]
		local mapFace = (meshop.getMapVertsUsingMapFace object channelData.channel fIndex) as array
		local vIndex = findItem mapFace mapVert
		
		object.verts[(getFace object fIndex)[vIndex]]
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- paintVert()
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn paintVert vert pos =
	(
		local currentColor = meshOp.getMapVert theObject currentChannel.channel vert.index
		
		local vertexDistance = distance vert.pos pos
		local distanceValue = 1 - ((vertexDistance / ((decimalToFloat sizeNumeric) * 0.5)) * 1)
		local strength = distanceValue * ((decimalToFloat strengthNumeric) / 100.0)
		local colour = (colourValue.getColourValue()) / 255.0
		
-- 		local value = (1 - ((vertexDistance / ((decimalToFloat sizeNumeric) * 0.5)) * 1)) * ((decimalToFloat strengthNumeric) / 100.0)
		
		if strength > 0.0 then
		(
			local finalColour = currentColor + (strength * ([colour,colour,colour] - currentColor))
			
			if currentChannel.r then currentColor.x = finalColour.x
			if currentChannel.g then currentColor.y = finalColour.y
			if currentChannel.b then currentColor.z = finalColour.z
			
			currentColor = clamp currentColor
			
			meshOp.setMapVert theObject currentChannel.channel vert.index currentColor
			assignToDisplay vert.index
			
			update theObject
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- cb_paintMouseTrack()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn cb_paintMouseTrack msg ir obj faceNum shift ctrl alt =
	(
		if abortPainting then msg = #mouseAbort
		
		case msg of
		(
			#freeMove:
			(
				if ir != undefined then
				(
					if not (isValidNode guideCircle) then makeGuides()
					
					guideCircle.pos = ir.pos + (ir.dir * 0.02)
					guideCircle.dir = ir.dir
					
					guideLine.pos =  ir.pos + (ir.dir * 0.02)
					guideLine.dir = ir.dir
				)
				#continue
			)
			#mousePoint:
			(
				if ir != undefined then
				(
					if not (isValidNode guideCircle) then makeGuides()
					
					guideCircle.pos = ir.pos + (ir.dir * 0.02)
					guideCircle.dir = ir.dir
					
					guideLine.pos =  ir.pos + (ir.dir * 0.02)
					guideLine.dir = ir.dir
					
					vertexArray = #()
					
					collectVertex selectedArray ir.pos ir.dir &vertexArray
					
					paintVert vertexArray ir.pos
				)
				#continue
			)
			#mouseMove:
			(
				if ir != undefined then
				(
					guideCircle.pos = ir.pos + (ir.dir * 0.02)
					guideCircle.dir = ir.dir
					
					guideLine.pos =  ir.pos + (ir.dir * 0.02)
					guideLine.dir = ir.dir
					
					vertexArray = #()
					
					collectVertex selectedArray ir.pos ir.dir &vertexArray
					
					paintVert vertexArray ir.pos
				)
				#continue
			)
			#mouseAbort:
			(
				abortPainting = false
				
				paintCheckButton.checked = false
				setupTools currentMode
				
				try (delete guideCircle ; guideCircle = undefined ; delete guideLine ; guideLine = undefined) catch()
				
				#exit
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getSelectedArray()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getSelectedArray =
	(
		selectedArray = #()
		
		if subObjectLevel != undefined and subObjectLevel != 0 then
		(
			case subObjectLevel of
			(
				default:
				(
					local vArray = (meshOp.getVertsUsingFace theObject (for face in theObject.selectedFaces collect face.index)) as array
					selectedArray = for i in vArray collect theObject.verts[i]
				)
				1:
				(
					selectedArray = for v in theObject.selectedVerts collect v
				)
				2:
				(
					local vArray = (meshOp.getVertsUsingEdge theObject (for edge in theObject.selectedEdges collect edge.index)) as array
					selectedArray = for i in vArray collect theObject.verts[i]
				)
			)
		)
		else
		(
			selectedArray = for v in theObject.verts collect v
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- paintChannel()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn paintChannel =
	(
		channelTableLayout.enabled = false
		timerRollout()
		
		mouseTrack on:theObject trackCallback:RSL_Painter.cb_paintMouseTrack
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- setColourValue()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn setColourValue pos face object =
	(
		local bary = meshop.getBaryCoords object face pos
		local mapFace = meshop.getMapFace object currentChannel.channel face
		local mapVerts = for i = 1 to 3 collect (meshOp.getMapVert object currentChannel.channel mapFace[i])
		
		local colour = (bary.x * mapVerts[1]) + (bary.y * mapVerts[2]) + (bary.z * mapVerts[3])
		colour *= 255
		
		local finalColour = [0,0,0]
		
		if currentChannel.r then finalColour.x = int colour.x
		if currentChannel.g then finalColour.y = int colour.y
		if currentChannel.b then finalColour.z = int colour.z
		
		valueButton.backColor = RS_dotNetClass.colourClass.fromARGB 255 finalColour.x finalColour.y finalColour.z
		
		if colourValue.valueForm != undefined then
		(
			local value = 0
			
			if currentChannel.r then value = int colour.x
			if currentChannel.g then value = int colour.y
			if currentChannel.b then value = int colour.z
			
			colourValue.valueNumeric.value = value
			colourValue.valueBar.value = value
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- cb_pickMouseTrack()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn cb_pickMouseTrack msg ir obj faceNum shift ctrl alt =
	(
		if abortPainting then msg = #mouseAbort
		
		case msg of
		(
			#freeMove:
			(
				if ir != undefined then
				(
-- 					setColourValue ir.pos faceNum obj
				)
				#continue
			)
			#mousePoint:
			(
				if ir != undefined then
				(
					setColourValue ir.pos faceNum obj
				)
				#continue
			)
			#mouseMove:
			(
				if ir != undefined then
				(
					setColourValue ir.pos faceNum obj
				)
				#continue
			)
			#mouseAbort:
			(
				abortPainting = false
				
				valuePickButton.checked = false
				
				setupTools currentMode
				
				#exit
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- pickColourValue()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn pickColourValue =
	(
		channelTableLayout.enabled = false
		timerRollout()
		
		mouseTrack on:theObject trackCallback:RSL_Painter.cb_pickMouseTrack
	),
	
	
	
	
	
	
	
	
	---------------------------------------------------------------------------------------------------------------------------------------
	--
	-- UI FUNCTIONS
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
	-- dispatchOnFormClosing()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchOnFormClosing s e =
	(
		RSL_Painter.formClosing s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- formClosing()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn formClosing s e =
	(
		try (preset.presetOptionsForm.close()) catch()
		try (fill.fillOptionsForm.close()) catch()
		try (rand.randomOptionsForm.close()) catch(print (getCurrentException()))
		try (AO.AOoptionsForm.close()) catch()
		try (adjust.colourAdjustForm.close()) catch()
		try (colourValue.valueForm.close()) catch()
		
		if theObject != undefined then revert()
		
		callbacks.removeScripts id:#RSL_Painter_callBacks
		
		setINISetting INIfile "Main" "Location" ([painterForm.location.x, painterForm.location.y] as string)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchHelpPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchHelpPressed s e =
	(
		RSL_Painter.helpPressed s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- helpPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn helpPressed s e =
	(
		ShellLaunch helpLink ""
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchInitPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchInitPressed s e =
	(
		RSL_Painter.initPressed s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- initPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn initPressed s e =
	(
		initialiseObject()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchInitOptionsPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchInitOptionsPressed s e =
	(
		RSL_Painter.initOptionsPressed s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- initOptionsPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn initOptionsPressed s e =
	(
		if s.checked then
		(
			try (preset.presetOptionsForm.close()) catch()
			preset.optionsDialog()
		)
		else
		(
			preset.presetOptionsForm.close()
		)
		
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchChannelCheck()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchChannelCheck s e =
	(
		RSL_Painter.channelCheck s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- channelCheck()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn channelCheck s e =
	(
		currentMode = s
		
		if s.checked then
		(
			currentChannel = s.tag.value
			
			local colour = [0,0,0]
			
			if colourValue.valueNumeric != undefined then
			(
				if currentChannel.r then colour.x = colourValue.valueNumeric.value
				if currentChannel.g then colour.y = colourValue.valueNumeric.value
				if currentChannel.b then colour.z = colourValue.valueNumeric.value
			)
			else
			(
				if currentChannel.r then colour.x = 1.0
				if currentChannel.g then colour.y = 1.0
				if currentChannel.b then colour.z = 1.0
				
				colour *= 255
			)
			
			valueButton.backColor = RS_dotNetClass.colourClass.fromARGB 255 colour.x colour.y colour.z
			
			colourValue.setValueImage()
			
			case s.name of
			(
				"mmCheckButton":
				(
					redCheckButton.checked = false
					GreenCheckButton.checked = false
					BlueCheckButton.checked = false
					AOCheckButton.checked = false
				)
				"redCheckButton":
				(
					mmCheckButton.checked = false
					GreenCheckButton.checked = false
					BlueCheckButton.checked = false
					AOCheckButton.checked = false
				)
				"GreenCheckButton":
				(
					BlueCheckButton.checked = false
					redCheckButton.checked = false
					mmCheckButton.checked = false
					AOCheckButton.checked = false
				)
				"BlueCheckButton":
				(
					mmCheckButton.checked = false
					redCheckButton.checked = false
					GreenCheckButton.checked = false
					AOCheckButton.checked = false
				)
				"AOCheckButton":
				(
					mmCheckButton.checked = false
					redCheckButton.checked = false
					GreenCheckButton.checked = false
					BlueCheckButton.checked = false
				)
			)
		)
		else
		(
			currentChannel = undefined
		)
		
		setupTools s
		showChannel theObject s.checked
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchPaintCheck()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchPaintCheck s e =
	(
		RSL_Painter.paintCheck s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- paintCheck()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn paintCheck s e =
	(
		setupTools currentMode
		
		if s.checked then
		(
			getSelectedArray()
			
			paintChannel()
		)
		else
		(
			selectedArray = #()
			abortPainting = true
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchFillPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchFillPressed s e =
	(
		RSL_Painter.fillPressed s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- fillPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn fillPressed s e =
	(
		getSelectedArray()
		
		if selectedArray.count > 0 then
		(
			fill.fillChannel theObject selectedArray currentChannel ((decimalToFloat strengthNumeric) / 100.0) ((colourValue.getColourValue()) / 255.0)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchFillOptionsPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchFillOptionsPressed s e =
	(
		RSL_Painter.fillOptionsPressed s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- fillOptionsPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn fillOptionsPressed s e =
	(
		if s.checked then
		(
			try (fill.fillOptionsForm.close()) catch()
			fill.optionsDialog()
		)
		else
		(
			fill.fillOptionsForm.close()
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchRandomPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchRandomPressed s e =
	(
		RSL_Painter.randomPressed s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- randomPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn randomPressed s e =
	(
		getSelectedArray()
		
		if selectedArray.count > 0 then
		(
			rand.randomiseChannel theObject selectedArray currentChannel ((decimalToFloat strengthNumeric) / 100.0) ((colourValue.getColourValue()) / 255.0)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchRandomOptionsPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchRandomOptionsPressed s e =
	(
		RSL_Painter.randomOptionsPressed s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- randomOptionsPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn randomOptionsPressed s e =
	(
		if s.checked then
		(
			try (rand.randomOptionsForm.close()) catch()
			rand.optionsDialog()
		)
		else
		(
			rand.randomOptionsForm.close()
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchAdjustPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchAdjustPressed s e =
	(
		RSL_Painter.adjustPressed s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- adjustPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn adjustPressed s e =
	(
		try (preset.presetOptionsForm.enabled = false) catch()
		try (fill.fillOptionsForm.enabled = false) catch()
		try (rand.randomOptionsForm.enabled = false) catch()
		try (AO.AOoptionsForm.enabled = false) catch()
		try (colourValue.valueForm.enabled = false) catch()
		
		painterForm.enabled = false
		adjust.colorAdjustDialog()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchAOPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchAOPressed s e =
	(
		RSL_Painter.AOPressed s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- AOPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn AOPressed s e =
	(
		AO.AOChannel theObject currentChannel
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchAOoptionsPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchAOoptionsPressed s e =
	(
		RSL_Painter.AOoptionsPressed s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- AOoptionsPressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn AOoptionsPressed s e =
	(
		if s.checked then
		(
			try (AO.AOoptionsForm.close()) catch()
			AO.optionsDialog()
		)
		else
		(
			AO.AOoptionsForm.close()
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchSizeChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchSizeChanged s e =
	(
		RSL_Painter.sizeChanged s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- sizeChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn sizeChanged s e =
	(
		try
		(
			local size = (decimalToFloat s) * 0.5
			guideCircle.radius = size
			setKnotPoint guideLine 1 2 (guideLine.pos + (guideLine.dir * size))
			updateShape guideLine
		)
		catch()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchValuePressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchValuePressed s e =
	(
		RSL_Painter.valuePressed s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- valuePressed()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn valuePressed s e =
	(
		if colourValue.valueForm == undefined then
		(
			colourValue.optionsDialog()
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchValuePickCheck()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchValuePickCheck s e =
	(
		RSL_Painter.valuePickCheck s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- valuePickCheck()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn valuePickCheck s e =
	(
		setupTools currentMode
		
		if s.checked then
		(
			pickColourValue()
		)
		else
		(
			abortPainting = true
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createForm()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createForm =
	(
		clearListener()
		
		if manipulateMode then
		(
			manipulateMode = false
			manipulateMode = true
		)
		
		--In this case, we're going to use a standard form rather than the custom maxForm written for max. this is because I want to change the 
		-- form back colour which you can't do if you use the custom maxForm. For this to work, we need to set the parent of the form to be Max. 
		-- USING THIS TYPE OF FORM MEANS WE NEED TO DISSABLE ACCELERATORS WHEN WE FOCUS ON A CONTROL THAT TAKES
		-- KEY PRESSES SUCH AS SPINNERS AND TEXT BOXES
		
		--Get the max handle pointer.
		local maxHandlePointer=(Windows.GetMAXHWND())
		
		--Convert the HWND handle of Max to a dotNet system pointer
		local sysPointer = DotNetObject "System.IntPtr" maxHandlePointer
		
		--Create a dotNet wrapper containing the maxHWND
		local maxHwnd = DotNetObject "MaxCustomControls.Win32HandleWrapper" sysPointer
		
		painterForm = RS_dotNetUI.form "CollisionForm" text:" R* MM Paint" size:[144, 528] borderStyle:RS_dotNetPreset.FB_FixedToolWindow
		painterForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		dotnet.addEventHandler painterForm "FormClosing" dispatchOnFormClosing
		dotnet.addEventHandler painterForm "Enter" disableAccelerators
		
		helpButton = RS_dotNetUI.Button "helpButton" text:("Help") dockStyle:RS_dotNetPreset.DS_Fill
		helpButton.font = (dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 RS_dotNetPreset.f_Regular)
		dotnet.addEventHandler helpButton "click" dispatchHelpPressed
		
		initButton = RS_dotNetUI.Button "initButton" text:("Initialise") dockStyle:RS_dotNetPreset.DS_Fill
		initButton.font = (dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 RS_dotNetPreset.f_Regular)
		initButton.enabled = false
		dotnet.addEventHandler initButton "click" dispatchInitPressed
		
		initOptionsButton = RS_dotNetUI.checkBox "initOptionsButton" text:(toUpper"....") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill textAlign:RS_dotNetPreset.CA_BottomCenter
		initOptionsButton.font = RS_dotNetPreset.FontSmall
		initOptionsButton.margin = (RS_dotNetObject.paddingObject 0)
		dotnet.addEventHandler initOptionsButton "click" dispatchInitOptionsPressed
		
		initTableLayout = RS_dotNetUI.tableLayout "initTableLayout" text:"initTableLayout" collumns:#((dataPair type:"Percent" value:50)) \
									rows:#((dataPair type:"Absolute" value:32),(dataPair type:"Absolute" value:16)) \
									dockStyle:RS_dotNetPreset.DS_Fill
		
		initTableLayout.controls.add initButton 0 0
		initTableLayout.controls.add initOptionsButton 0 1
		
		channelLabel = RS_dotNetUI.Label "channelLabel" text:("Channels") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
		channelLabel.font = (dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 RS_dotNetPreset.f_Regular)
		
		mmCheckButton = RS_dotNetUI.checkBox "mmCheckButton" text:("Movement") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill
		mmCheckButton.margin = (RS_dotNetObject.paddingObject 0)
		mmCheckButton.font = (dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 RS_dotNetPreset.f_Regular)
		mmCheckButton.tag = dotNetMXSValue (RSL_VChannelInfo channel:mmChannel)
		dotnet.addEventHandler mmCheckButton "click" dispatchChannelCheck
		
		redCheckButton = RS_dotNetUI.checkBox "redCheckButton" text:(toUpper"Horizontal") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill textAlign:RS_dotNetPreset.CA_BottomCenter
		redCheckButton.font = RS_dotNetPreset.FontSmall
		redCheckButton.margin = (RS_dotNetObject.paddingObject 0)
		redCheckButton.tag = dotNetMXSValue (RSL_VChannelInfo channel:mmChannel b:false g:false)
		dotnet.addEventHandler redCheckButton "click" dispatchChannelCheck
		
		GreenCheckButton = RS_dotNetUI.checkBox "GreenCheckButton" text:(toUpper"Phase") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill textAlign:RS_dotNetPreset.CA_BottomCenter
		GreenCheckButton.font = RS_dotNetPreset.FontSmall
		GreenCheckButton.margin = (RS_dotNetObject.paddingObject 0)
		GreenCheckButton.tag = dotNetMXSValue (RSL_VChannelInfo channel:mmChannel r:false b:false)
		dotnet.addEventHandler GreenCheckButton "click" dispatchChannelCheck
		
		BlueCheckButton = RS_dotNetUI.checkBox "BlueCheckButton" text:(toUpper "Vertical") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill textAlign:RS_dotNetPreset.CA_BottomCenter
		BlueCheckButton.font = RS_dotNetPreset.FontSmall
		BlueCheckButton.margin = (RS_dotNetObject.paddingObject 0)
		BlueCheckButton.tag = dotNetMXSValue (RSL_VChannelInfo channel:mmChannel r:false g:false)
		dotnet.addEventHandler BlueCheckButton "click" dispatchChannelCheck
		
		AOCheckButton = RS_dotNetUI.checkBox "AOCheckButton" text:(toUpper"AO") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill textAlign:RS_dotNetPreset.CA_BottomCenter
		AOCheckButton.font = RS_dotNetPreset.FontSmall
		AOCheckButton.margin = (RS_dotNetObject.paddingObject 0)
		AOCheckButton.tag = dotNetMXSValue (RSL_VChannelInfo())
		dotnet.addEventHandler AOCheckButton "click" dispatchChannelCheck
		
		channelTableLayout = RS_dotNetUI.tableLayout "channelTableLayout" text:"channelTableLayout" collumns:#((dataPair type:"Percent" value:50),(dataPair type:"Percent" value:50)) \
									rows:#((dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:48),(dataPair type:"Absolute" value:48)) \
									dockStyle:RS_dotNetPreset.DS_Fill
		channelTableLayout.enabled = false
		
		channelTableLayout.controls.add mmCheckButton 0 0
		channelTableLayout.controls.add BlueCheckButton 0 1
		channelTableLayout.controls.add redCheckButton 1 1
		channelTableLayout.controls.add GreenCheckButton 0 2
		channelTableLayout.controls.add AOCheckButton 1 2
		
		channelTableLayout.setColumnSpan mmCheckButton 2
		
		toolsLabel = RS_dotNetUI.Label "toolsLabel" text:("Tools") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
		toolsLabel.font = (dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 RS_dotNetPreset.f_Regular)
		
		paintCheckButton = RS_dotNetUI.checkBox "paintCheckButton" text:(toUpper"Paint") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill textAlign:RS_dotNetPreset.CA_BottomCenter
		paintCheckButton.font = RS_dotNetPreset.FontSmall
		paintCheckButton.margin = (RS_dotNetObject.paddingObject 0)
		dotnet.addEventHandler paintCheckButton "click" dispatchPaintCheck
		
		fillButton = RS_dotNetUI.Button "fillButton" text:(toUpper"Fill") dockStyle:RS_dotNetPreset.DS_Fill textAlign:RS_dotNetPreset.CA_BottomCenter
		fillButton.font = RS_dotNetPreset.FontSmall
		fillButton.margin = (RS_dotNetObject.paddingObject 0)
		dotnet.addEventHandler fillButton "click" dispatchFillPressed
		
		fillOptionsButton = RS_dotNetUI.checkBox "fillOptionsButton" text:(toUpper"....") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill textAlign:RS_dotNetPreset.CA_BottomCenter
		fillOptionsButton.font = RS_dotNetPreset.FontSmall
		fillOptionsButton.margin = (RS_dotNetObject.paddingObject 0)
		dotnet.addEventHandler fillOptionsButton "click" dispatchFillOptionsPressed
		
		fillTableLayout = RS_dotNetUI.tableLayout "fillTableLayout" text:"fillTableLayout" collumns:#((dataPair type:"Percent" value:50)) \
									rows:#((dataPair type:"Absolute" value:32),(dataPair type:"Absolute" value:16)) \
									dockStyle:RS_dotNetPreset.DS_Fill
		
		fillTableLayout.controls.add fillButton 0 0
		fillTableLayout.controls.add fillOptionsButton 0 1
		
		randomButton = RS_dotNetUI.Button "randomButton" text:(toUpper"Randomise") dockStyle:RS_dotNetPreset.DS_Fill textAlign:RS_dotNetPreset.CA_BottomCenter
		randomButton.font = RS_dotNetPreset.FontSmall
		randomButton.margin = (RS_dotNetObject.paddingObject 0)
		dotnet.addEventHandler randomButton "click" dispatchRandomPressed
		
		randomOptionsButton = RS_dotNetUI.checkBox "randomOptionsButton" text:(toUpper"....") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill textAlign:RS_dotNetPreset.CA_BottomCenter
		randomOptionsButton.font = RS_dotNetPreset.FontSmall
		randomOptionsButton.margin = (RS_dotNetObject.paddingObject 0)
		dotnet.addEventHandler randomOptionsButton "click" dispatchRandomOptionsPressed
		
		randomTableLayout = RS_dotNetUI.tableLayout "randomTableLayout" text:"randomTableLayout" collumns:#((dataPair type:"Percent" value:50)) \
									rows:#((dataPair type:"Absolute" value:32),(dataPair type:"Absolute" value:16)) \
									dockStyle:RS_dotNetPreset.DS_Fill
		
		randomTableLayout.controls.add randomButton 0 0
		randomTableLayout.controls.add randomOptionsButton 0 1
		
		adjustButton = RS_dotNetUI.Button "adjustButton" text:(toUpper"Brightness / Contrast") dockStyle:RS_dotNetPreset.DS_Fill textAlign:RS_dotNetPreset.CA_BottomCenter
		adjustButton.font = RS_dotNetPreset.FontSmall
		adjustButton.margin = (RS_dotNetObject.paddingObject 0)
		dotnet.addEventHandler adjustButton "click" dispatchAdjustPressed
		
		AOButton = RS_dotNetUI.Button "AOButton" text:(toUpper"AO") dockStyle:RS_dotNetPreset.DS_Fill textAlign:RS_dotNetPreset.CA_BottomCenter
		AOButton.font = RS_dotNetPreset.FontSmall
		AOButton.margin = (RS_dotNetObject.paddingObject 0)
		dotnet.addEventHandler AOButton "click" dispatchAOPressed
		
		AOoptionsButton = RS_dotNetUI.checkBox "AOoptionsButton" text:(toUpper"....") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill textAlign:RS_dotNetPreset.CA_BottomCenter
		AOoptionsButton.font = RS_dotNetPreset.FontSmall
		AOoptionsButton.margin = (RS_dotNetObject.paddingObject 0)
		dotnet.addEventHandler AOoptionsButton "click" dispatchAOoptionsPressed
		
		AOTableLayout = RS_dotNetUI.tableLayout "AOTableLayout" text:"AOTableLayout" collumns:#((dataPair type:"Percent" value:50)) \
									rows:#((dataPair type:"Absolute" value:32),(dataPair type:"Absolute" value:16)) \
									dockStyle:RS_dotNetPreset.DS_Fill
		
		AOTableLayout.controls.add AOButton 0 0
		AOTableLayout.controls.add AOoptionsButton 0 1
		
		sizeLabel = RS_dotNetUI.Label "sizeLabel" text:("Size") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
		sizeLabel.font = (dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 RS_dotNetPreset.f_Regular)
		
		sizeNumeric = RS_dotNetUI.Numeric "sizeNumeric" value:0.10 range:#(100.0, 0.01, 0.01, 2) dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler sizeNumeric "Enter" disableAccelerators
		dotnet.addEventHandler sizeNumeric "ValueChanged" dispatchSizeChanged
		
		strengthLabel = RS_dotNetUI.Label "strengthLabel" text:("Strength") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
		strengthLabel.font = (dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 RS_dotNetPreset.f_Regular)
		
		strengthNumeric = RS_dotNetUI.Numeric "strengthNumeric" value:100.0 range:#(100.0, 0.1, 0.1, 1) dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler strengthNumeric "Enter" disableAccelerators
		
		valueLabel = RS_dotNetUI.Label "valueLabel" text:("Colour Value") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
		valueLabel.font = (dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 RS_dotNetPreset.f_Regular)
		
		valueButton = RS_dotNetUI.Button "valueButton" text:"" dockStyle:RS_dotNetPreset.DS_Fill textAlign:RS_dotNetPreset.CA_BottomCenter
		valueButton.FlatStyle = RS_dotNetPreset.FS_Flat
		valueButton.BackColor = RS_dotNetClass.colourClass.fromARGB 255 255 255
		dotnet.addEventHandler valueButton "click" dispatchValuePressed
		
		valuePickButton = RS_dotNetUI.checkBox "AOCheckButton" text:(toUpper"Pick") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill textAlign:RS_dotNetPreset.CA_BottomCenter
		valuePickButton.font = RS_dotNetPreset.FontSmall
		dotnet.addEventHandler valuePickButton "click" dispatchValuePickCheck
		
		toolsTableLayout = RS_dotNetUI.tableLayout "toolsTableLayout" text:"toolsTableLayout" collumns:#((dataPair type:"Percent" value:50),(dataPair type:"Percent" value:50)) \
									rows:#((dataPair type:"Absolute" value:48),(dataPair type:"Absolute" value:48),(dataPair type:"Absolute" value:48),(dataPair type:"Absolute" value:24) \
									,(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:48),(dataPair type:"Absolute" value:24)) \
									dockStyle:RS_dotNetPreset.DS_Fill
		toolsTableLayout.enabled = false
		
		toolsTableLayout.controls.add paintCheckButton 0 0
		toolsTableLayout.controls.add fillTableLayout 1 0
		toolsTableLayout.controls.add randomTableLayout 0 1
		toolsTableLayout.controls.add AOTableLayout 1 1
		toolsTableLayout.controls.add adjustButton 0 2
		toolsTableLayout.controls.add sizeLabel 0 3
		toolsTableLayout.controls.add sizeNumeric 1 3
		toolsTableLayout.controls.add strengthLabel 0 4
		toolsTableLayout.controls.add strengthNumeric 1 4
		toolsTableLayout.controls.add valueLabel 0 5
		toolsTableLayout.controls.add valueButton 1 5
		toolsTableLayout.controls.add valuePickButton 1 6
		
		toolsTableLayout.setColumnSpan adjustButton 2
		
		mainTableLayout = RS_dotNetUI.tableLayout "mainTableLayout" text:"mainTableLayout" collumns:#((dataPair type:"Percent" value:50)) \
									rows:#((dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:48),(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:(24 * 5)),(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:(24 * 5))) dockStyle:RS_dotNetPreset.DS_Fill
		
		mainTableLayout.controls.add helpButton 0 0
		mainTableLayout.controls.add initTableLayout 0 1
		mainTableLayout.controls.add channelLabel 0 2
		mainTableLayout.controls.add channelTableLayout 0 3
		mainTableLayout.controls.add toolsLabel 0 4
		mainTableLayout.controls.add toolsTableLayout 0 5
		
		painterForm.controls.add mainTableLayout
		
		callbacks.addScript #selectionSetChanged "RSL_Painter.cb_selectionChanged()" id:#RSL_Painter_callBacks
		cb_selectionChanged()
		
		local INIlocation = getINISetting INIfile "Main" "Location"
		
		if INIlocation.count > 0 then
		(
			local loc = readValue (INIlocation as stringStream)
			painterForm.location.x = loc.x
			painterForm.location.y = loc.y
		)
		
		painterForm.show maxHwnd
		
		valuePickButton.location.x = valueButton.size.Width - 16
		valuePickButton.location.y = valueButton.size.Height - 16
	)
)

if RSL_Painter != undefined then
(
	try
	(
		RSL_Painter.painterForm.close()
	)
	catch()
)

RSL_Painter = RSL_MMPainter()
RSL_Painter.createForm()