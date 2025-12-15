global init_RSL_GrassPainter

dotnet.loadAssembly (scriptsPath + "pipeline\\helpers\\rockstar_london\\RGLExportHelpers.dll")

struct RSL_GrassPainter
(
	--=-=-=-=-=-=-=-=-=-=-=-=-= general variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	localConfigINI = scriptsPath + "Payne\\helpers\\GrassPainter.ini",
	guideCircle,
	microMoveArray = #("Vertical","Horizontal","Phase"),
	microMoveDataArray = #(#(0, "B"),#(0, "R"),#(0, "G")),
	microMoveToolButtonArray = #(),
	playerGroundArray = #("Player","Ground","AO"),
	playerGroundDataArray = #(#(9, "B"),#(9, "R"),#(-2, "RGB")),
	playerGroundToolButtonArray = #(),
	currentChannel,
	displayChannel = 10,
	theObject,
	theClass,
	guideCircle,guideLine,
	selectedArray = #(),
	vertexArray = #(),
	brushSize_float,brushStrength_float,
	abortPainting = false,
	paintCount = 0,
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= dotNet control variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	GrassPainter,initialiseButton,
	displayMovementButton,displayPlayerGroundButton,
	displayMovementToolStrip,displayPlayerToolStrip,
	microMoveToolStrip,playerGroundToolStrip,
	toolsToolStrip1,toolsToolStrip2,
	paintToolButton,randomToolButton,AOToolButton,fillToolButton,eraseToolButton,
	brushSize,brushStrength,
	selectedVertsCheckButton,selectedFacesCheckButton,statusLabel,
	
	processForm,progress1,
	
	AOForm,
	selectedCheckButton,centerCheckButton,keepCheckButton,twoSidedCheckButton,
	castRenderCheckButton,centerRenderCheckButton,
	
	randomForm,
	perVertCheckButton,perElementCheckButton,
	--=-=-=-=-=-=-=-=-=-=-=-=-= preset colours =-=-=-=-=-=-=-=-=-=-=-=-=--
	controlColour = (dotNetClass "System.Drawing.Color").fromARGB 64 64 64,
	controlColour_dark2 = (dotNetClass"System.Drawing.SystemColors").ControlDarkDark,
	controlColour_dark1 = (dotNetClass"System.Drawing.Color").Silver,
	
	warningColour = (dotNetClass"System.Drawing.Color").fromARGB 226 167 98,
	errorColour = (dotNetClass"System.Drawing.Color").fromARGB 226 98 98,
	
	mouseOverColour = (dotNetClass"System.Drawing.Color").fromARGB 100 100 100,
	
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
	decimalConverterClass = dotNetClass "RGLExportHelpers.DecimalConverter",
	
	fn loadProgress =
	(
		processForm = dotNetObject "MaxCustomControls.MaxForm"
		processForm.Size = dotNetObject "System.Drawing.Size" 138 20
		processForm.MinimumSize = dotNetObject "System.Drawing.Size" 139 20
		processForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").CenterScreen
		processForm.FormBorderStyle = (dotNetClass "System.Windows.Forms.FormBorderStyle").None--FixedToolWindow
		processForm.Name = "loadProgress"
		processForm.Text = "Collecting Textures"
		processForm.ShowInTaskbar = False
		processForm.UseWaitCursor = true
		processForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		
		processForm.Location = dotNetObject "System.Drawing.Point" (GrassPainter.location.x + 2) (GrassPainter.location.y + (GrassPainter.height - 21))
		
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
	
	fn findImage wildCard =
	(
		local result = undefined 
		
		for icon in Icons do
		(
			local match = matchPattern (filenameFromPath icon) pattern:("*" + wildCard + "*")
			
			if match then
			(
				result = icon
			)
		)
		result
	),
	
	fn assignBackGroundImage control file =
	(
		local exists = getFiles file
		if exists.count > 0 then
		(
			local imageClass = dotNetClass "System.Drawing.Image"
			local temp = imageClass.FromFile file
			
			control.BackGroundImage = (dotNetObject "System.Drawing.Bitmap" temp)
			
			temp.Dispose()
			temp = undefined
		)
	),
	
	fn assignImage control file =
	(
		if file != undefined then
		(
			local imageClass = dotNetClass "System.Drawing.Image"
			local temp = imageClass.FromFile file
			
			control.image = (dotNetObject "System.Drawing.Bitmap" temp)
			
			temp.Dispose()
			temp = undefined
		)
	),
	
	mapped fn assignToDisplayChannel mapVert =
	(
		local currentColor = meshop.getMapVert theObject currentChannel[1] mapVert
		local displayColour = [0,0,0]
		
		local R = matchPattern currentChannel[2] pattern:"*R*"
		local G = matchPattern currentChannel[2] pattern:"*G*"
		local B = matchPattern currentChannel[2] pattern:"*B*"
		
		if R then
		(
			displayColour.x = currentColor.x
		)
		if G then
		(
			displayColour.y = currentColor.y
		)
		if B then
		(
			displayColour.z = currentColor.z
		)
		
		displayColour = ((displayColour * 255) as color)
		
		try (meshop.setVertColor theObject displayChannel mapVert displayColour) catch()
	),
	
	fn showChannel channel =
	(
		local mapVertArray = for i = 1 to theObject.verts.count collect i
		local value = channel.tag.value
		
		currentChannel = value
		
		assignToDisplayChannel mapVertArray
		
		update theObject
	),
	
	fn setupControls enabled:false selectionChanged:false =
	(
		paintToolButton.enabled = false
		randomToolButton.enabled = false
		AOToolButton.enabled = false
		fillToolButton.enabled = false
		eraseToolButton.enabled = false

		displayMovementButton.enabled = enabled
		displayPlayerGroundButton.enabled = enabled
		
		for control in microMoveToolButtonArray do control.enabled = enabled
		for control in playerGroundToolButtonArray do control.enabled = enabled
		
		if selectionChanged then
		(
			for control in microMoveToolButtonArray do control.Checked = false
			for control in playerGroundToolButtonArray do control.Checked = false
		)
		
		if displayMovementButton.checked or displayPlayerGroundButton.checked then
		(
			paintToolButton.enabled = false
			randomToolButton.enabled = false
			AOToolButton.enabled = false
			
			fillToolButton.enabled = true
			eraseToolButton.enabled = true
			
			for control in microMoveToolButtonArray do
			(
				control.Checked = false
				control.enabled = true
			)
			for control in playerGroundToolButtonArray do
			(
				control.Checked = false
				control.enabled = true
			)
		)
		
		for control in microMoveToolButtonArray do
		(
			if control.Checked then
			(
				paintToolButton.enabled = true
				randomToolButton.enabled = true
				fillToolButton.enabled = true
				eraseToolButton.enabled = true
-- 				AOToolButton.enabled = true
			)
		)
		for control in playerGroundToolButtonArray do
		(
			if control.Checked then
			(
				paintToolButton.enabled = true
				randomToolButton.enabled = true
				fillToolButton.enabled = true
				eraseToolButton.enabled = true
-- 				AOToolButton.enabled = true
			)
		)
		
		if playerGroundToolButtonArray[playerGroundToolButtonArray.count].checked then
		(
			AOToolButton.enabled = true
		)
	),
	
	fn dispatchOnChannelButtonClick s e =
	(
		init_RSL_GrassPainter.onChannelButtonClick s e
	),
	
	fn onChannelButtonClick s e =
	(
		abortPainting = false	
		
		if theObject != undefined then
		(
			if s.Checked then
			(
				displayPlayerGroundButton.checked = false
				displayMovementButton.checked = false
				
				setUpControls enabled:true
				
				theObject.showVertexColors = true
				theObject.vertexColorType = #map_channel
				theObject.vertexColorMapChannel = 10
				
				showChannel s
			)
			else
			(
				abortPainting = true
				paintToolButton.Checked = false
				
				setUpControls enabled:true
				
				theObject.showVertexColors = false
			)
			update theObject
			
			for control in microMoveToolButtonArray where control.name != s.name do control.Checked = false
			for control in playerGroundToolButtonArray where control.name != s.name do control.Checked = false
		)
		else
		(
			s.Checked = false
		)
	),
	
	mapped fn createChannelButtons toolName toolArray dataArray &outArray =
	(
		local index = findItem toolArray toolName
		local value = dataArray[index]
		
		local control = dotNetObject "CheckBox"
		control.name = toolName
		control.text = toUpper toolName
		control.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		control.BackColor = controlColour
		control.FlatAppearance.MouseOverBackColor = mouseOverColour
		control.FlatAppearance.CheckedBackColor = warningColour
		control.Font = FontSmall
		control.Dock = dockStyle.Fill
		control.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		control.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		control.FlatAppearance.CheckedBackColor = warningColour
		control.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		control.tag = dotNetMXSValue value
		
		dotnet.addEventHandler control "Click" dispatchOnChannelButtonClick
		
		append outArray control
	),
	
	fn checkSelection =
	(
		local result = true
		
		if selection.count != 1 then
		(
			result = false
		)
		result
	),
	
	fn revert =
	(
		try (meshop.setMapSupport init_RSL_GrassPainter.theObject displayChannel false) catch()
		init_RSL_GrassPainter.theObject.showVertexColors = false
	),
	
	mapped fn paintItBlack mapVert channel =
	(
		meshop.setVertColor theObject.mesh channel mapVert black
	),
	
	fn createOptimisedMapVertArray array =
	(
		local result = #(#(),#())
		
		for i = 1 to array.count do
		(
			local mapVert = array[i]
			
			local index = findItem result[1] mapVert
			
			if index == 0 then
			(
				append result[1] mapVert
				append result[2] #(i)
			)
			else
			(
				append result[2][index] i
			)
		)
		result
	),
	
	fn condenseMapVerts channel =
	(
		local vColourArray = #()
		
		for i = 1 to theObject.verts.count do
		(
			local faceArray
			
-- 			if theClass == editable_mesh then
-- 			(
				faceArray = (meshOp.getFacesUsingVert theObject i) as array
-- 			)
-- 			else
-- 			(
-- 				faceArray = (polyOp.getFacesUsingVert theObject i) as array
-- 			)
			
			local mapVertArray = #()
			
			for f = 1 to faceArray.count do
			(
				local face = faceArray[f]
				
				local indexes
				
-- 				if theClass == editable_mesh then
-- 				(
					local facePoint3 = (getFace theObject face)
					
					indexes = for v = 1 to 3 collect facePoint3[v]
-- 				)
-- 				else
-- 				(
-- 					indexes = polyop.getFaceVerts theObject face
-- 				)
				
				local vertIndex = findItem indexes i
				
-- 				for v = 1 to indexes.count do
-- 				(
-- 					if indexes[v] == i then
-- 					(
-- 						vertIndex = v
-- 					)
-- 				)
				
				local mapVertIndex
				local mapVert
				
-- 				if theClass == editable_mesh then
-- 				(
					mapVertIndex = (meshop.getMapFace theObject channel face)[vertIndex]
					mapVert = (meshop.getMapVert theObject channel mapVertIndex)
-- 				)
-- 				else
-- 				(
-- 					mapVertIndex = (polyOp.getMapFace theObject channel face)[vertIndex]
-- 					mapVert = (polyOp.getMapVert theObject channel mapVertIndex)
-- 				)
				
				append mapVertArray mapVert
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
			
			append vColourArray newColour
		)
		
		local optimisedArray = createOptimisedMapVertArray vColourArray
		
-- 		if theClass == editable_mesh then
-- 		(
			meshop.defaultMapFaces theObject channel
-- 		)
-- 		else
-- 		(
-- 			polyOp.defaultMapFaces theObject channel
-- 		)
		
		for i = 1 to optimisedArray[1].count do
		(
			local colour = (optimisedArray[1][i] * 255) as color
			local mapVertArray = optimisedArray[2][i]
			
-- 			if theClass == editable_mesh then
-- 			(
				meshop.setVertColor theObject.mesh channel mapVertArray colour
-- 			)
-- 			else
-- 			(
-- 				polyOp.setVertColor theObject channel mapVertArray colour
-- 			)
		)
	),
	
	fn setupChannels =
	(
		local channelCount = (meshop.getNumMaps theObject)
		
		if channelCount < (displayChannel + 1) then
		(
			local mapNumber
			
			if displayChannel < 9 then
			(
				mapNumber = 10
			)
			else
			(
				mapNumber = displayChannel + 1
			)
			
			meshop.setNumMaps theObject mapNumber keep:true
		)
		
		local alphaChannelSupport = (meshop.getMapSupport theObject -2)
		local channel9support = (meshop.getMapSupport theObject 9)
		
		if not alphaChannelSupport then
		(
			meshop.setMapSupport theObject -2 true
			meshop.setNumMapVerts theObject -2 theObject.verts.count
			
			meshop.setVertColor theObject.mesh -2 (for i = 1 to (meshop.getNumMapVerts theObject -2) collect i) white
		)
		
		if not channel9support then
		(
			meshop.setNumMaps theObject mapNumber keep:true
			meshop.setMapSupport theObject 9 true
			meshop.setNumMapVerts theObject 9 theObject.verts.count
			
			local mapVertArray = for i = 1 to theObject.verts.count collect i
			
			meshop.setVertColor theObject.mesh 9 (for i = 1 to (meshop.getNumMapVerts theObject channel) collect i) black
-- 			paintItBlack mapVertArray 9
		)
		else
		(
			if (meshop.getNumMapVerts theObject 9) != theObject.verts.count then
			(
				condenseMapVerts 9
			)
		)
		
		meshop.setMapSupport theObject displayChannel true
		meshop.defaultMapFaces theObject displayChannel
-- 		meshop.setNumMapVerts theObject displayChannel theObject.verts.count
		
		if (getNumCPVVerts theObject) != theObject.verts.count then
		(
-- 			condenseMapVerts 0
			defaultVCFaces theObject
		)
		
		meshop.buildMapFaces theObject -2 keep:true
		meshop.buildMapFaces theObject 0 keep:true
		meshop.buildMapFaces theObject 9 keep:true
		
		update theObject
	),
	
	fn cb_GrassPainterSelectionChanged =
	(
		if theObject != undefined then revert ()
		
		try (init_RSL_GrassPainter.AOForm.Close()) catch()
		try (init_RSL_GrassPainter.randomForm.Close()) catch()
		
		displayMovementButton.checked = false
		displayPlayerGroundButton.checked = false
		
		if (checkSelection()) then
		(
			theObject = selection[1]
			theClass = classOf theObject
			
			if theClass == editable_mesh then
			(
				statusLabel.text = "  OBJECT: " + (toUpper theObject.name)
				initialiseButton.enabled = true
			)
			else
			(
				statusLabel.text = "  OBJECT: NON EDITABLE MESH" 
				initialiseButton.enabled = true
			)
		)
		else
		(
			if selection.count == 0 then
			(
				statusLabel.text = "  OBJECT: NONE"
				initialiseButton.enabled = false
			)
			else
			(
				statusLabel.text = "  OBJECT: MULTIPLE"
				initialiseButton.enabled = false
			)
			
			theObject = undefined
		)
		
		setupControls selectionChanged:true
	),
	
	fn getMapVert vert channel =
	(
		local face = ((meshOp.getFacesUsingVert theObject vert.index) as array)[1]
		
		local facePoint3 = (getFace theObject face)
		
		local indexes = for v = 1 to 3 collect facePoint3[v]
		
		local vertIndex = findItem indexes vert.index
		
		local mapVertIndex = (meshop.getMapFace theObject channel face)[vertIndex]
	),
	
	mapped fn collectVertex vertex pos normal =
	(
		local vertexDistance = distance vertex.pos pos
		
		if vertexDistance < brushSize_float then
		(
			local vertFaces = (meshOp.getFacesUsingVert theObject vertex.index) as array
			
			for face in vertFaces do
			(
-- 				in coordsys (inverse (viewport.GetTM())) faceNormal = getFaceNormal object face
				in coordsys (matrixFromNormal normal) faceNormal = getFaceNormal theObject face
				
				if faceNormal.z > 0 do
				(
					appendIfUnique vertexArray vertex
				)
			)
		)
	),
	
	mapped fn paintMapVerts vert pos erase =
	(
		local mapVert = (getMapVert vert currentChannel[1])
		local currentColor = meshop.getMapVert theObject currentChannel[1] mapVert
		
		local vertexDistance = distance vert.pos pos
		
		local value = (1 - ((vertexDistance / brushSize_float) * 1)) * brushStrength_float
		
		local R = matchPattern currentChannel[2] pattern:"*R*"
		local G = matchPattern currentChannel[2] pattern:"*G*"
		local B = matchPattern currentChannel[2] pattern:"*B*"
		
		if R then
		(
			if erase then
			(
				currentColor.x -= value
			)
			else
			(
				currentColor.x += value
			)
			if currentColor.x > 1 then currentColor.x = 1.0
			if currentColor.x < 0 then currentColor.x = 0.0
		)
		
		if G then
		(
			if erase then
			(
				currentColor.y -= value
			)
			else
			(
				currentColor.y += value
			)
			if currentColor.y > 1 then currentColor.y = 1.0
			if currentColor.y < 0 then currentColor.y = 0.0
		)
		
		if B then
		(
			if erase then
			(
				currentColor.z -= value
			)
			else
			(
				currentColor.z += value
			)
			if currentColor.z > 1 then currentColor.z = 1.0
			if currentColor.z < 0 then currentColor.z = 0.0
		)
		
		currentColor = ((currentColor * 255) as color)
		
		if currentChannel[1] == 0 then
		(
			setVertColor theObject mapVert currentColor
		)
		else
		(
			meshop.setVertColor theObject currentChannel[1] mapVert currentColor
		)
		update theObject
	),
	
	fn cb_mouseTrack msg ir obj faceNum shift ctrl alt =
	(
		if abortPainting then msg = #mouseAbort
		
		case msg of
		(
			#freeMove:
			(
				if ir != undefined then
				(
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
					guideCircle.pos = ir.pos + (ir.dir * 0.02)
					guideCircle.dir = ir.dir
					
					guideLine.pos =  ir.pos + (ir.dir * 0.02)
					guideLine.dir = ir.dir
					
					vertexArray = #()
					
					collectVertex selectedArray ir.pos ir.dir
					
					paintMapVerts vertexArray ir.pos shift
					assignToDisplayChannel (for v in vertexArray collect v.index)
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
					
					collectVertex selectedArray ir.pos ir.dir
					
					paintMapVerts vertexArray ir.pos shift
					assignToDisplayChannel (for v in vertexArray collect v.index)
				)
				#continue
			)
			#mouseAbort:
			(
				paintToolButton.checked = false
				AOToolButton.enabled = true
				randomToolButton.enabled = true
				fillToolButton.enabled = true
				eraseToolButton.enabled = true
				
				abortPainting = false
				
				try (delete guideCircle ; guideCircle = undefined ; delete guideLine ; guideLine = undefined) catch()
				
				#exit
			)
		)
	),
	
	fn timerRollout = 
	(
		try (destroyDialog RSL_timer) catch()
		
		rollout RSL_timer "R* Timer"
		(
			timer tmr_checkTools interval:200
			
			on tmr_checkTools tick do
			(
				if toolmode.commandmode != 3247 then
				(
					init_RSL_GrassPainter.paintToolButton.checked = false
					init_RSL_GrassPainter.randomToolButton.enabled = true
					init_RSL_GrassPainter.AOToolButton.enabled = true
					init_RSL_GrassPainter.fillToolButton.enabled = true
					init_RSL_GrassPainter.eraseToolButton.enabled = true
					
					init_RSL_GrassPainter.abortPainting = false
					
					try (delete init_RSL_GrassPainter.guideCircle ; init_RSL_GrassPainter.guideCircle = undefined ; delete init_RSL_GrassPainter.guideLine ; init_RSL_GrassPainter.guideLine = undefined) catch()
					
					destroyDialog RSL_timer
				)
			)
		)
		
		createDialog RSL_timer pos:[-256,0]
	),
	
	fn paintChannel =
	(
		try (delete guideCircle ; guideCircle = undefined) catch()
		
		guideCircle = circle radius:brushSize_float
		guideLine = line()
		
		addNewSpline guideLine
		addKnot guideLine 1 #corner #line [0,0,0]
		addKnot guideLine 1 #corner #line (guideLine.dir * brushSize_float)
		updateShape guideLine
		
		local R = matchPattern currentChannel[2] pattern:"*R*"
		local G = matchPattern currentChannel[2] pattern:"*G*"
		local B = matchPattern currentChannel[2] pattern:"*B*"
		
		local wireColour = color 0 0 0
		
		if R then
		(
			wireColour.r = 255
		)
		if G then
		(
			wireColour.g = 255
		)
		if B then
		(
			wireColour.b = 255
		)
		
-- 		guideCircle.wireColor = wireColour
-- 		guideLine.wireColor = wireColour
		
		guideCircle.wireColor = orange
		guideLine.wireColor = orange
		
		timerRollout()
		
		mouseTrack on:theObject trackCallback:init_RSL_GrassPainter.cb_mouseTrack
	),
	
	mapped fn fillChannel mapVert = 
	(
		local currentColor = meshop.getMapVert theObject currentChannel[1] mapVert
		
		local R = matchPattern currentChannel[2] pattern:"*R*"
		local G = matchPattern currentChannel[2] pattern:"*G*"
		local B = matchPattern currentChannel[2] pattern:"*B*"
		
		if R then
		(
			currentColor.x += brushStrength_float
			if currentColor.x > 1 then currentColor.x = 1.0
		)
		if G then
		(
			currentColor.y += brushStrength_float
			if currentColor.y > 1 then currentColor.y = 1.0
		)
		if B then
		(
			currentColor.z += brushStrength_float
			if currentColor.z > 1 then currentColor.z = 1.0
		)
		
		currentColor = ((currentColor * 255) as color)
		
		if currentChannel[1] == 0 then
		(
			setVertColor theObject mapVert currentColor
		)
		else
		(
			meshop.setVertColor theObject currentChannel[1] mapVert currentColor
		)
	),
	
	mapped fn randomChannel mapVert =
	(
		local currentColor = meshop.getMapVert theObject currentChannel[1] mapVert
		
		local R = matchPattern currentChannel[2] pattern:"*R*"
		local G = matchPattern currentChannel[2] pattern:"*G*"
		local B = matchPattern currentChannel[2] pattern:"*B*"
		
		local lower = 0.5 - (brushStrength_float * 0.5)
		local upper = 0.5 + (brushStrength_float * 0.5)
		
		if R then
		(
			currentColor.x = random lower upper
		)
		if G then
		(
			currentColor.y = random lower upper
		)
		if B then
		(
			currentColor.z = random lower upper
		)
		
		currentColor = ((currentColor * 255) as color)
		
		if currentChannel[1] == 0 then
		(
			setVertColor theObject mapVert currentColor
		)
		else
		(
			meshop.setVertColor theObject currentChannel[1] mapVert currentColor
		)
	),
	
	fn gatherElements =
	(
		local faceArray = for face in theObject.faces collect face.index
		
		if selectedVertsCheckButton.checked then
		(
			local vertArray = for vert in theObject.SelectedVerts collect vert.index
			faceArray = meshOp.getFacesUsingVert theObject vertArray
		)
		if selectedFacesCheckButton.Checked then
		(
			faceArray = for face in theObject.selectedFaces collect face.index
		)
		
		local elementArray = #()
		local processedArray = #()
		
		for face in faceArray do
		(
			local index = findItem processedArray face
			
			if index == 0 then
			(
				local faceElementArray = (meshop.getElementsUsingFace theObject face) as array
				
				append elementArray faceElementArray
				processedArray += faceElementArray
			)
		)
		
		elementArray
	),
	
	mapped fn randomVertFromElement mapVert randomValue =
	(
		local currentColor = meshop.getMapVert theObject currentChannel[1] mapVert
		
		local R = matchPattern currentChannel[2] pattern:"*R*"
		local G = matchPattern currentChannel[2] pattern:"*G*"
		local B = matchPattern currentChannel[2] pattern:"*B*"
		
		if R then
		(
			currentColor.x = randomValue
		)
		if G then
		(
			currentColor.y = randomValue
		)
		if B then
		(
			currentColor.z = randomValue
		)
		
		currentColor = ((currentColor * 255) as color)
		
		if currentChannel[1] == 0 then
		(
			setVertColor theObject mapVert currentColor
		)
		else
		(
			meshop.setVertColor theObject currentChannel[1] mapVert currentColor
		)
	),
	
	fn randomElements elementArray =
	(
		for element in elementArray do
		(
			local vertArray = (meshop.getVertsUsingFace theObject element) as array
			local mapVertArray = for index in vertArray collect (getMapVert theObject.verts[index] currentChannel[1])
			
			local lower = 0.5 - (brushStrength_float * 0.5)
			local upper = 0.5 + (brushStrength_float * 0.5)
			
			local randomValue = random lower upper
			
			randomVertFromElement mapVertArray randomValue
		)
	),
	
	fn genDirCluster rays rVal =
	(
		local cArr = #()
		local cPos = [0,0,0]
		step = (rays / 2)
		for i = 1 to step do
		(
			if i > 1 then rays -= (rays/step)
			if i == step then rays = 1
			for n = 1 to rays do
			(
				if step == 1 then
				(
					sC = (cos ((i/2 as float) * 90))
				)
				else
				(
					sC = (cos ((i/Step as float) * 90))
				)
				rNum = random -rVal rVal
				rC = ((n/rays as float) * 360) + rNum
				cPos[1] = (sin rC) * sC
				cPos[2] = (cos rC) * sC
				
				nPos = cPos * 1
				append cArr nPos
			)
			cPos[3] += 1/Step as float
		)
		cArr
	),
	
	fn getVertexNormal object vertex = -- function to get the average normal of the vert.
	(
		local out = [0,0,0]
		case (classof object) of
		(
			Editable_mesh:
			(
				local fArr = (meshOp.getFacesUsingVert object vertex) as array
				for f in fArr do
				(
					out += (getFaceNormal object f)
				)
				out = normalize (out / fArr.count)
			)
			Editable_Poly:
			(
				local fArr = (polyOp.getFacesUsingVert object vertex) as array
				for f in fArr do
				(
					out += (polyOp.getFaceNormal object f)
				)
				out = normalize (out / fArr.count)
			)
		)
		out
	),
	
	mapped fn castRay target pos transMaxtrix object array =
	(
		local dir = target * transMaxtrix
		
		local newRay = ray pos dir
		
		local rayHit = intersectRay object newRay
		
		if rayHit != undefined then
		(
			append array (distance pos rayHit.pos)
	-- 		append array "hit"
		)
		else
		(
			append array undefined
	-- 		append array "miss"
		)
	),

	mapped fn gatherHitAndDistance value &hit &dist =
	(
		if value != undefined then
		(
			hit += 1
			dist += value
		)
	),

	mapped fn generateAO vert object hitObject channel centerAndFurthest:undefined cluster:undefined centerNormal:false renderCenter:false =
	(
		progress1.value = (vert.index as float / object.verts.count * 100.0)
		processForm.text = ("processing map vert:" + vert.index as string)
		
		local vertColor = white
		
		if renderCenter then
		(
			local current = distance vert.pos centerAndFurthest[1]
			
			local value = current as float / centerAndFurthest[2] * 255
			
			if value > 255 then value = 255
			
			vertColor.value = value
		)
		else
		(
			if cluster == undefined then
			(
				cluster = genDirCluster 12 12
			)
			
			local hitArray = #()
			local vNormal = getVertexNormal object vert.index
			
			if centerNormal then
			(
				vNormal = normalize (vert.pos - centerAndFurthest[1])
			)
			
			local rPos = vert.pos + (vNormal * 0.001)
			local transMaxtrix = matrixFromNormal vNormal
			
			castRay cluster rPos transMaxtrix hitObject hitArray
			
			local hitCount = 0
			local totalDist = 0
			
			gatherHitAndDistance hitArray &hitCount &totalDist
		
			if hitCount != 0 then
			(
				vertColor.value = 255.0 - (255 / (hitArray.count as float) * hitCount)
			)
		)
		
		local mapVert = getMapVert vert channel
		
		case (classof object) of
		(
			Editable_mesh:
			(
				meshOp.setVertColor object channel mapVert vertColor
			)
			Editable_Poly:
			(
				polyop.setVertColor object channel mapVert vertColor
			)
		)
	),

	mapped fn eraseChannel mapVert =
	(
		local currentColor = meshop.getMapVert theObject currentChannel[1] mapVert
		
		local R = matchPattern currentChannel[2] pattern:"*R*"
		local G = matchPattern currentChannel[2] pattern:"*G*"
		local B = matchPattern currentChannel[2] pattern:"*B*"
		
		if R then
		(
			currentColor.x -= brushStrength_float
			if currentColor.x < 0 then currentColor.x = 0.0
		)
		if G then
		(
			currentColor.y -= brushStrength_float
			if currentColor.y < 0 then currentColor.y = 0.0
		)
		if B then
		(
			currentColor.z -= brushStrength_float
			if currentColor.z < 0 then currentColor.z = 0.0
		)
		
		currentColor = ((currentColor * 255) as color)
		
		if currentChannel[1] == 0 then
		(
			setVertColor theObject mapVert currentColor
		)
		else
		(
			meshop.setVertColor theObject currentChannel[1] mapVert currentColor
		)
	),
	
	fn gathercenterAndFurthest vArray =
	(
		local result = #()
		local center = [0,0,0]
		local dist = 0
		
		for vert in vArray do
		(
			center += vert.pos
		)
		center /= vArray.count
		
		for vert in vArray do
		(
			local diff = center - vert.pos
			local distSqr = dot diff diff
			
			if distSqr > dist then
			(
				dist = distSqr
				
			)
		)
		
		dist = sqrt dist
		
		result = #(center,dist)
	),




	
	
	
	
	
	
	
	
	
	
	
	
	fn dispatchOnFormClosing s e =
	(
		init_RSL_GrassPainter.onFormClosing s e
	),
	
	fn onFormClosing s e =
	(
		if theObject != undefined then revert ()
		
		try (init_RSL_GrassPainter.processForm.Close()) catch()
		try (init_RSL_GrassPainter.AOForm.Close()) catch()
		try (init_RSL_GrassPainter.randomForm.Close()) catch()
		
		callbacks.removeScripts id:#RSL_GrassPainter_callBacks
	),
	
	fn dispatchOnFormShown s e =
	(
		init_RSL_GrassPainter.onFormShown s e
	),
	
	fn onFormShown s e =
	(
		brushSize_float = (decimalConverterClass.Convert brushSize "Value") * 5
		brushStrength_float = (decimalConverterClass.Convert brushStrength "Value") / 100.0 * 1
		
		setupControls()
		
		if (checkSelection()) then
		(
			theObject = selection[1]
			theClass = (classOf theObject)
			
			if theClass == editable_mesh then
			(
				statusLabel.text = "  OBJECT: " + (toUpper theObject.name)
				
				initialiseButton.enabled = true
			)
			else
			(
				statusLabel.text = "  OBJECT: NON EDITABLE MESH" 
			)
		)
		else
		(
			if selection.count == 0 then
			(
				statusLabel.text = "  OBJECT: NONE" 
				initialiseButton.enabled = false
				
				setupControls()
			)
			else
			(
				statusLabel.text = "  OBJECT: MULTIPLE"
				initialiseButton.enabled = false
			)
		)
		callbacks.addScript #selectionSetChanged "init_RSL_GrassPainter.cb_GrassPainterSelectionChanged()" id:#RSL_GrassPainter_callBacks
	),
	
	fn dispatchOnInitialiseClicked s e =
	(
		init_RSL_GrassPainter.onInitialiseClicked s e
	),
	
	fn onInitialiseClicked s e =
	(
		if (checkSelection()) then
		(
			theObject = selection[1]
			theClass = classOf theObject
			
			if theClass == editable_mesh then
			(
				local okToContinue = queryBox ("This will potentially modify the vertex colours of " + theObject.name + ". Are you sure?") title:"Warning..."
				
				if okToContinue then
				(
					setupChannels()
					
					setupControls enabled:true
				)
				else
				(
					setupControls()
				)
			)
			else
			(
				local okToContinue = queryBox ("This will convert " + theObject.name + " to an editable mesh and \npotentially modify the vertex colours. Are you sure?") title:"Warning..."
				
				if okToContinue then
				(
					convertToMesh theObject
					
					setupChannels()
					
					setupControls  enabled:true
				)
				else
				(
					setupControls()
				)
			)
		)
		else
		(
			theObject = undefined
			
			setupControls()
		)
	),
	
	fn DispatchHelpWiki s e =
	(
		init_RSL_GrassPainter.HelpWiki s e
	),
	
	fn HelpWiki s e =
	(
		shellLaunch "https://devstar.rockstargames.com/wiki/index.php/Grass_Painter" ""
	),	
	
	fn dispatchOnDisplayButtonClick s e =
	(
		init_RSL_GrassPainter.onDisplayButtonClick s e
	),

	fn onDisplayButtonClick s e =
	(
		paintToolButton.checked = false
		abortPainting = true
		
		if theObject != undefined then
		(
			setupControls enabled:true
			
			if s.checked then
			(
				theObject.showVertexColors = true
				
				currentChannel = s.Tag.Value
				
				case s.name of
				(
					default:print s.name
					"displayMovement":
					(
						displayPlayerGroundButton.checked = false
						
						theObject.vertexColorType = #color
						update theObject
					)
					"displayPlayerGround":
					(
						displayMovementButton.checked = false
						
						theObject.vertexColorType = #map_channel
						theObject.vertexColorMapChannel = 9
						update theObject
					)
				)
			)
			else
			(
				theObject.showVertexColors = false
			)
		)
		else
		(
			s.checked = false
		)
	),
	
	fn dispatchOnPaintToolClick s e =
	(
		init_RSL_GrassPainter.onPaintToolClick s e
	),
	
	fn onPaintToolClick s e =
	(
		if theObject != undefined then
		(
			if s.Checked then
			(
				randomToolButton.enabled = false
				fillToolButton.enabled = false
				eraseToolButton.enabled = false
				
				selectedArray = (for vert in theObject.verts collect vert)
				
				if selectedVertsCheckButton.checked then
				(
					selectedArray = for vert in theObject.SelectedVerts collect vert
				)
				if selectedFacesCheckButton.Checked then
				(
					selectedArray = for index in ((meshOp.getVertsUsingFace theObject theObject.selectedFaces) as array) collect theObject.verts[index]
				)
				
				paintChannel()
			)
			else
			(
				randomToolButton.enabled = true
				fillToolButton.enabled = true
				eraseToolButton.enabled = true
				
				abortPainting = true
			)
		)
		else
		(
			s.Checked = false
		)
	),
	
	fn dispatchOnRandomFormClosing s e =
	(
		init_RSL_GrassPainter.randomFormClosing s e
	),
	
	fn randomFormClosing s e =
	(
		GrassPainter.enabled = true
	),
	
	fn dispatchRandomTypeClicked s e =
	(
		init_RSL_GrassPainter.randomTypeClicked s e
	),
	
	fn randomTypeClicked s e =
	(
		case s.name of
		(
			default:print s.name
			"perVertCheckButton":
			(
				perElementCheckButton.Checked = false
			)
			"perElementCheckButton":
			(
				perVertCheckButton.Checked = false
			)
		)
	),
	
	fn dispatchOnRandomClicked s e =
	(
		init_RSL_GrassPainter.randomClicked s e
	),
	
	fn randomClicked s e =
	(
		if theObject !=undefined then
		(
			if perVertCheckButton.Checked then
			(
				local mapVertArray = (for i = 1 to theObject.verts.count collect (getMapVert theObject.verts[i] currentChannel[1]))
				
				if selectedVertsCheckButton.checked then
				(
					mapVertArray = for vert in theObject.SelectedVerts collect (getMapVert vert currentChannel[1])
				)
				if selectedFacesCheckButton.Checked then
				(
					local vertArray = for index in ((meshOp.getVertsUsingFace theObject theObject.selectedFaces) as array) collect theObject.verts[index]
					mapVertArray = for vert in vertArray collect (getMapVert vert currentChannel[1])
				)
				
				randomChannel mapVertArray
				assignToDisplayChannel mapVertArray
				
				update theObject
			)
			if perElementCheckButton.Checked then
			(
				randomElements (gatherElements())
				
				local mapVertArray = (for i = 1 to theObject.verts.count collect (getMapVert theObject.verts[i] currentChannel[1]))
				assignToDisplayChannel mapVertArray
				
				update theObject
			)
			
			randomForm.Close()
		)
	),
	
	fn createRandomForm =
	(
		GrassPainter.enabled = false
		
		randomForm = dotNetObject "MaxCustomControls.MaxForm"
		randomForm.Size = dotNetObject "System.Drawing.Size" 144 108
		randomForm.MinimumSize = dotNetObject "System.Drawing.Size" 0 0
		randomForm.FormBorderStyle = formBorderStyle.FixedToolWindow --FixedToolWindow --Sizable
		randomForm.Name = "randomForm"
		randomForm.Text = " Randomizer"
		randomForm.ShowInTaskbar = False
		randomForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		
		local xLoc = (GrassPainter.location.x - randomForm.width)
		
		if xLoc < 0 then
		(
			xLoc = (GrassPainter.location.x + GrassPainter.width)
		)
		
		local yLoc = GrassPainter.location.y
		
		if yLoc < 0 then
		(
			yLoc = 0
		)
		
		randomForm.location = dotNetObject "System.Drawing.Point" xLoc yLoc
		
		dotnet.addEventHandler randomForm "FormClosing" dispatchOnRandomFormClosing
		
		randomTableLayout = dotNetObject "TableLayoutPanel"
		randomTableLayout.ColumnCount = 1
		randomTableLayout.RowCount = 3
		randomTableLayout.MinimumSize = dotNetObject "System.Drawing.Size" 0 0
		randomTableLayout.Dock = dockStyle.Fill
		randomTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		randomTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		randomTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		randomTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		
		randomTypeLabel = dotNetObject "Label"
		randomTypeLabel.name = "randomTypeLabel"
		randomTypeLabel.text = toUpper " Randomize Type"
		randomTypeLabel.autoSize = true
		randomTypeLabel.Dock = dockStyle.Fill
		randomTypeLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		randomTypeLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		randomTypeLabel.font = FontSmall
		randomTypeLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		randomTypeTableLayout = dotNetObject "TableLayoutPanel"
		randomTypeTableLayout.ColumnCount = 2
		randomTypeTableLayout.RowCount = 1
		randomTypeTableLayout.MinimumSize = dotNetObject "System.Drawing.Size" 0 0
		randomTypeTableLayout.Dock = dockStyle.Fill
		randomTypeTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		randomTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		randomTypeTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 68)
		randomTypeTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 68)
		randomTypeTableLayout.AutoSize = true
		randomTypeTableLayout.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		perVertCheckButton = dotNetObject "CheckBox"
		perVertCheckButton.name = "perVertCheckButton"
		perVertCheckButton.text = toUpper "Vertex"
		perVertCheckButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		perVertCheckButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		perVertCheckButton.FlatAppearance.CheckedBackColor = warningColour
		perVertCheckButton.Font = FontSmall
		perVertCheckButton.Dock = dockStyle.Fill
		perVertCheckButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		perVertCheckButton.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		perVertCheckButton.FlatAppearance.CheckedBackColor = warningColour
		perVertCheckButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		perVertCheckButton.Checked = true
		
		dotnet.addEventHandler perVertCheckButton "Click" dispatchRandomTypeClicked
		
		perElementCheckButton = dotNetObject "CheckBox"
		perElementCheckButton.name = "perElementCheckButton"
		perElementCheckButton.text = toUpper "Element"
		perElementCheckButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		perElementCheckButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		perElementCheckButton.FlatAppearance.CheckedBackColor = warningColour
		perElementCheckButton.Font = FontSmall
		perElementCheckButton.Dock = dockStyle.Fill
		perElementCheckButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		perElementCheckButton.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		perElementCheckButton.FlatAppearance.CheckedBackColor = warningColour
		perElementCheckButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler perElementCheckButton "Click" dispatchRandomTypeClicked
		
		randomTypeTableLayout.Controls.Add perVertCheckButton 0 0
		randomTypeTableLayout.Controls.Add perElementCheckButton 1 0
		
		generateRandomCheckButton = dotNetObject "Button"
		generateRandomCheckButton.name = "generateRandomCheckButton"
		generateRandomCheckButton.Font = FontSmall
		generateRandomCheckButton.Text = toUpper "Generate Random Values"
		generateRandomCheckButton.BackColor = controlColour
		generateRandomCheckButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		generateRandomCheckButton.FlatAppearance.CheckedBackColor = warningColour
		generateRandomCheckButton.Dock = dockStyle.fill
		generateRandomCheckButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		generateRandomCheckButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		generateRandomCheckButton.AutoSize = true
		generateRandomCheckButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler generateRandomCheckButton "Click" dispatchOnRandomClicked
		
		randomTableLayout.Controls.Add randomTypeLabel 0 0
		randomTableLayout.Controls.Add randomTypeTableLayout 0 1
		randomTableLayout.Controls.Add generateRandomCheckButton 0 2
		
		randomForm.Controls.Add randomTableLayout
		
		randomForm.ShowModeless()
	),

	fn dispatchOnRandomToolClick s e =
	(
		init_RSL_GrassPainter.onRandomToolClick s e
	),
	
	fn onRandomToolClick s e =
	(
		if theObject != undefined then
		(
			createRandomForm()
			
-- 			local mapVertArray = (for i = 1 to theObject.verts.count collect (getMapVert theObject.verts[i] currentChannel[1]))
-- 			
-- 			if selectedVertsCheckButton.checked then
-- 			(
-- 				mapVertArray = for vert in theObject.SelectedVerts collect (getMapVert vert currentChannel[1])
-- 			)
-- 			if selectedFacesCheckButton.Checked then
-- 			(
-- 				local vertArray = for index in ((meshOp.getVertsUsingFace theObject theObject.selectedFaces) as array) collect theObject.verts[index]
-- 				mapVertArray = for vert in vertArray collect (getMapVert vert currentChannel[1])
-- 			)
-- 			
-- 			randomChannel mapVertArray
-- 			assignToDisplayChannel mapVertArray
-- 			
-- 			update theObject
		)
	),
	
	fn dispatchOnAOFormClosing s e =
	(
		init_RSL_GrassPainter.AOFormClosing s e
	),
	
	fn AOFormClosing s e =
	(
		GrassPainter.enabled = true
	),
	
	fn dispatchOnAOClicked s e =
	(
		init_RSL_GrassPainter.AOClicked s e
	),
	
	fn dispatchAOSelectedCheck s e =
	(
		init_RSL_GrassPainter.AOSelectedCheck s e
	),
	
	fn AOSelectedCheck s e =
	(
		keepCheckButton.enabled = s.Checked
	),
	
	fn dispatchAORenderTypeClicked s e =
	(
		init_RSL_GrassPainter.AORenderTypeClicked s e
	),
	
	fn AORenderTypeClicked s e =
	(
		case s.name of
		(
			default:print s.name
			"castRenderCheckButton":
			(
				centerRenderCheckButton.Checked = false
				
				centerCheckButton.enabled = true
				twoSidedCheckButton.enabled = true
			)
			"centerRenderCheckButton":
			(
				castRenderCheckButton.Checked = false
				
				centerCheckButton.enabled = false
				twoSidedCheckButton.enabled = false
			)
		)
	),
	
	fn AOClicked s e =
	(
		AOForm.Close()
		loadProgress()
		
		local cluster = genDirCluster 8 0
		local selectedVertArray = for vert in theObject.verts collect vert
		
		if selectedCheckButton.Checked then
		(
			selectedVertArray = for vert in theObject.SelectedVerts collect vert
		)
		if selectedFacesCheckButton.Checked then
		(
			local vertIndexArray = (meshOp.getVertsUsingFace theObject theObject.selectedFaces) as array
			selectedVertArray = for index in vertIndexArray collect theObject.verts[index]
		)
		
		local centerAndFurthest = gatherCenterAndFurthest selectedVertArray
		
		if not keepCheckButton.Checked then
		(
			local mapVertArray = (for i = 1 to theObject.verts.count collect (getMapVert theObject.verts[i] currentChannel[1]))--.count
			
			meshop.setVertColor theObject currentChannel[1] mapVertArray white
		)
		
		local hitObject = theObject
		
		if twoSidedCheckButton.checked then
		(
			local hitObject = editable_mesh()
			hitObject.mesh = theObject.mesh
			hitObject.transform = theObject.transform
			
			local invertedObject = editable_mesh()
			invertedObject.mesh = theObject.mesh
			invertedObject.transform = theObject.transform
			
			meshop.flipNormals invertedObject invertedObject.faces
			
			attach hitObject invertedObject
		)
		
		generateAO selectedVertArray theObject hitObject currentChannel[1] centerAndFurthest:centerAndFurthest cluster:cluster centerNormal:centerCheckButton.Checked renderCenter:centerRenderCheckButton.Checked
		
		if twoSidedCheckButton.checked then
		(
			delete hitObject
		)
		
		local mapVertArray = for vert in theObject.verts collect (getMapVert vert currentChannel[1])
		assignToDisplayChannel mapVertArray
		
		update theObject
		
		processForm.Close()
	),
	
	fn createAOForm =
	(
		GrassPainter.enabled = false
		
		AOForm = dotNetObject "MaxCustomControls.MaxForm"
		AOForm.Size = dotNetObject "System.Drawing.Size" 144 206
		AOForm.MinimumSize = dotNetObject "System.Drawing.Size" 0 0
		AOForm.FormBorderStyle = formBorderStyle.FixedToolWindow --FixedToolWindow --Sizable
		AOForm.Name = "AOForm"
		AOForm.Text = " Ambient Occlusion"
		AOForm.ShowInTaskbar = False
		AOForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		
		local xLoc = (GrassPainter.location.x - AOForm.width)
		
		if xLoc < 0 then
		(
			xLoc = (GrassPainter.location.x + GrassPainter.width)
		)
		
		local yLoc = GrassPainter.location.y
		
		if yLoc < 0 then
		(
			yLoc = 0
		)
		
		AOForm.location = dotNetObject "System.Drawing.Point" xLoc yLoc
		
		dotnet.addEventHandler AOForm "FormClosing" dispatchOnAOFormClosing
		
		AOTableLayout = dotNetObject "TableLayoutPanel"
		AOTableLayout.ColumnCount = 1
		AOTableLayout.RowCount = 8
		AOTableLayout.MinimumSize = dotNetObject "System.Drawing.Size" 0 0
		AOTableLayout.Dock = dockStyle.Fill
		AOTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		AOTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		AOTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		AOTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		AOTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		AOTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		AOTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		AOTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		AOTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		
		selectedCheckButton = dotNetObject "CheckBox"
		selectedCheckButton.name = "selectedCheckButton"
		selectedCheckButton.text = toUpper "Selected Verts"
		selectedCheckButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
-- 		selectedCheckButton.BackColor = controlColour
-- 		selectedCheckButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		selectedCheckButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		selectedCheckButton.FlatAppearance.CheckedBackColor = warningColour
		selectedCheckButton.Font = FontSmall
		selectedCheckButton.Dock = dockStyle.Fill
-- 		selectedCheckButton.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		selectedCheckButton.FlatAppearance.CheckedBackColor = warningColour
		selectedCheckButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler selectedCheckButton "click" dispatchAOSelectedCheck
		
		centerCheckButton = dotNetObject "CheckBox"
		centerCheckButton.name = "centerCheckButton"
		centerCheckButton.text = toUpper "Center Normal"
		centerCheckButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
-- 		centerCheckButton.BackColor = controlColour
-- 		centerCheckButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		centerCheckButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		centerCheckButton.FlatAppearance.CheckedBackColor = warningColour
		centerCheckButton.Font = FontSmall
		centerCheckButton.Dock = dockStyle.Fill
-- 		centerCheckButton.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		centerCheckButton.FlatAppearance.CheckedBackColor = warningColour
		centerCheckButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
-- 		dotnet.addEventHandler centerCheckButton "click" dispatchModeCheck
		
		twoSidedCheckButton = dotNetObject "CheckBox"
		twoSidedCheckButton.name = "twoSidedCheckButton"
		twoSidedCheckButton.text = toUpper "Two Sided"
		twoSidedCheckButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
-- 		twoSidedCheckButton.BackColor = controlColour
-- 		twoSidedCheckButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		twoSidedCheckButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		twoSidedCheckButton.FlatAppearance.CheckedBackColor = warningColour
		twoSidedCheckButton.Font = FontSmall
		twoSidedCheckButton.Dock = dockStyle.Fill
-- 		twoSidedCheckButton.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		twoSidedCheckButton.FlatAppearance.CheckedBackColor = warningColour
		twoSidedCheckButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		keepCheckButton = dotNetObject "CheckBox"
		keepCheckButton.name = "keepCheckButton"
		keepCheckButton.text = toUpper "Keep Un-selected AO"
		keepCheckButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
-- 		keepCheckButton.BackColor = controlColour
-- 		keepCheckButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		keepCheckButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		keepCheckButton.FlatAppearance.CheckedBackColor = warningColour
		keepCheckButton.Font = FontSmall
		keepCheckButton.Dock = dockStyle.Fill
-- 		keepCheckButton.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		keepCheckButton.FlatAppearance.CheckedBackColor = warningColour
		keepCheckButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		keepCheckButton.Checked = true
		
		if selectedVertsCheckButton.checked or selectedFacesCheckButton.Checked then
		(
			keepCheckButton.enabled = true
		)
		else
		(
			keepCheckButton.enabled = false
		)
		
		renderTypeLabel = dotNetObject "Label"
		renderTypeLabel.name = "renderTypeLabel"
		renderTypeLabel.text = toUpper " Render Type"
		renderTypeLabel.autoSize = true
		renderTypeLabel.Dock = dockStyle.Fill
		renderTypeLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		renderTypeLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		renderTypeLabel.font = FontSmall
		renderTypeLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		renderOptionsLabel = dotNetObject "Label"
		renderOptionsLabel.name = "renderOptionsLabel"
		renderOptionsLabel.text = toUpper " Render Options"
		renderOptionsLabel.autoSize = true
		renderOptionsLabel.Dock = dockStyle.Fill
		renderOptionsLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		renderOptionsLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		renderOptionsLabel.font = FontSmall
		renderOptionsLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		AOTypeTableLayout = dotNetObject "TableLayoutPanel"
		AOTypeTableLayout.ColumnCount = 2
		AOTypeTableLayout.RowCount = 1
		AOTypeTableLayout.MinimumSize = dotNetObject "System.Drawing.Size" 0 0
		AOTypeTableLayout.Dock = dockStyle.Fill
		AOTypeTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		AOTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		AOTypeTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 68)
		AOTypeTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 68)
		AOTypeTableLayout.AutoSize = true
		AOTypeTableLayout.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		castRenderCheckButton = dotNetObject "CheckBox"
		castRenderCheckButton.name = "castRenderCheckButton"
		castRenderCheckButton.text = toUpper "Ray Cast"
		castRenderCheckButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		castRenderCheckButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		castRenderCheckButton.FlatAppearance.CheckedBackColor = warningColour
		castRenderCheckButton.Font = FontSmall
		castRenderCheckButton.Dock = dockStyle.Fill
		castRenderCheckButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		castRenderCheckButton.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		castRenderCheckButton.FlatAppearance.CheckedBackColor = warningColour
		castRenderCheckButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		castRenderCheckButton.Checked = true
		
		dotnet.addEventHandler castRenderCheckButton "Click" dispatchAORenderTypeClicked
		
		centerRenderCheckButton = dotNetObject "CheckBox"
		centerRenderCheckButton.name = "centerRenderCheckButton"
		centerRenderCheckButton.text = toUpper "Center"
		centerRenderCheckButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		centerRenderCheckButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		centerRenderCheckButton.FlatAppearance.CheckedBackColor = warningColour
		centerRenderCheckButton.Font = FontSmall
		centerRenderCheckButton.Dock = dockStyle.Fill
		centerRenderCheckButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		centerRenderCheckButton.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		centerRenderCheckButton.FlatAppearance.CheckedBackColor = warningColour
		centerRenderCheckButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler centerRenderCheckButton "Click" dispatchAORenderTypeClicked
		
		AOTypeTableLayout.Controls.Add castRenderCheckButton 0 0
		AOTypeTableLayout.Controls.Add centerRenderCheckButton 1 0
		
		generateAOButton = dotNetObject "Button"
		generateAOButton.name = "generateAOButton"
		generateAOButton.Font = FontSmall
		generateAOButton.Text = toUpper "Generate AO"
		generateAOButton.BackColor = controlColour
		generateAOButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		generateAOButton.FlatAppearance.CheckedBackColor = warningColour
		generateAOButton.Dock = dockStyle.fill
		generateAOButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		generateAOButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		generateAOButton.AutoSize = true
		generateAOButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler generateAOButton "Click" dispatchOnAOClicked
		
		AOTableLayout.Controls.Add renderTypeLabel 0 0
		AOTableLayout.Controls.Add AOTypeTableLayout 0 1
		AOTableLayout.Controls.Add renderOptionsLabel 0 2
-- 		AOTableLayout.Controls.Add selectedCheckButton 0 3
		AOTableLayout.Controls.Add keepCheckButton 0 3
		AOTableLayout.Controls.Add centerCheckButton 0 4
		AOTableLayout.Controls.Add twoSidedCheckButton 0 5
		AOTableLayout.Controls.Add generateAOButton 0 6
		
		AOForm.Controls.Add AOTableLayout
		
		AOForm.ShowModeless()
	),
	
	fn dispatchOnAOToolClick s e =
	(
		init_RSL_GrassPainter.AOToolClick s e
	),
	
	fn AOToolClick s e =
	(
		if theObject != undefined then
		(
			createAOForm()
		)
	),

	fn dispatchOnFillToolClick s e =
	(
		init_RSL_GrassPainter.onFillToolClick s e
	),
	
	fn onFillToolClick s e =
	(
		if theObject != undefined then
		(
			local mapVertArray = (for i = 1 to theObject.verts.count collect (getMapVert theObject.verts[i] currentChannel[1]))
			
			if selectedVertsCheckButton.checked then
			(
				mapVertArray = for vert in theObject.SelectedVerts collect (getMapVert vert currentChannel[1])
			)
			if selectedFacesCheckButton.Checked then
			(
				local vertArray = for index in ((meshOp.getVertsUsingFace theObject theObject.selectedFaces) as array) collect theObject.verts[index]
				mapVertArray = for vert in vertArray collect (getMapVert vert currentChannel[1])
			)
			
			fillChannel mapVertArray
			assignToDisplayChannel mapVertArray
			
			update theObject
		)
	),

	fn dispatchOnEraseToolClick s e =
	(
		init_RSL_GrassPainter.onEraseToolClick s e
	),
	
	fn onEraseToolClick s e =
	(
		if theObject != undefined then
		(
			local mapVertArray = (for i = 1 to theObject.verts.count collect (getMapVert theObject.verts[i] currentChannel[1]))
			
			if selectedVertsCheckButton.checked then
			(
				mapVertArray = for vert in theObject.SelectedVerts collect (getMapVert vert currentChannel[1])
			)
			if selectedFacesCheckButton.Checked then
			(
				local vertArray = for index in ((meshOp.getVertsUsingFace theObject theObject.selectedFaces) as array) collect theObject.verts[index]
				mapVertArray = for vert in vertArray collect (getMapVert vert currentChannel[1])
			)
			
			eraseChannel mapVertArray
			assignToDisplayChannel mapVertArray
			
			update theObject
		)
	),
	
	fn dispatchOnBrushSizeChanged s e =
	(
		init_RSL_GrassPainter.onBrushSizeChanged s e
	),
	
	fn onBrushSizeChanged s e =
	(
		brushSize_float = (decimalConverterClass.Convert s "Value") * 5
		
		try
		(
			guideCircle.radius = brushSize_float
			setKnotPoint guideLine 1 2 (guideLine.pos + (guideLine.dir * brushSize_float))
			updateShape guideLine
		)
		catch()
	),
	
	fn dispatchOnBrushStrengthChanged s e =
	(
		init_RSL_GrassPainter.onBrushStrengthChanged s e
	),
	
	fn onBrushStrengthChanged s e =
	(
		brushStrength_float = (decimalConverterClass.Convert s "Value") / 100.0 * 1
	),
	
	fn dispatchSelectedTypeClicked s e =
	(
		init_RSL_GrassPainter.selectedTypeClicked s e
	),
	
	fn selectedTypeClicked s e =
	(
		case s.name of
		(
			default:print s.name
			"selectedVertsCheckButton":
			(
				selectedFacesCheckButton.checked = false
			)
			"selectedFacesCheckButton":
			(
				selectedVertsCheckButton.checked = false
			)
		)
	),
	
	fn createForm =
	(
		clearListener()
		
		GrassPainter = dotNetObject "MaxCustomControls.MaxForm"
		GrassPainter.Size = dotNetObject "System.Drawing.Size" 250 498
		GrassPainter.MinimumSize = dotNetObject "System.Drawing.Size" 0 0
		GrassPainter.FormBorderStyle = formBorderStyle.FixedToolWindow --FixedToolWindow --Sizable
		GrassPainter.Name = "GrassPainter"
		GrassPainter.Text = " R* Painter"
		GrassPainter.ShowInTaskbar = False
		GrassPainter.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		
		dotnet.addEventHandler GrassPainter "FormClosing" dispatchOnFormClosing
		dotnet.addEventHandler GrassPainter "Shown" dispatchOnFormShown
		
		mainTableLayout = dotNetObject "TableLayoutPanel"
		mainTableLayout.ColumnCount = 1
		mainTableLayout.RowCount = 11
		mainTableLayout.MinimumSize = dotNetObject "System.Drawing.Size" 0 0
		mainTableLayout.Dock = dockStyle.Fill
		mainTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 		mainTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").Single
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 36)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 108)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 154)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
 --		mainTableLayout.autoSize = true

		helpButton = dotNetObject "Button"
		helpButton.name = "HelpButton"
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
		dotNet.AddEventHandler helpButton "Click" DispatchHelpWiki		
		
		initialiseButton = dotNetObject "Button"
		initialiseButton.name = "initialiseButton"
		initialiseButton.Font = FontSmall
		initialiseButton.Text = toUpper "Initialise"
		initialiseButton.BackColor = controlColour
		initialiseButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		initialiseButton.FlatAppearance.CheckedBackColor = warningColour
		initialiseButton.Dock = dockStyle.fill
		initialiseButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		initialiseButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		initialiseButton.AutoSize = true
		initialiseButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler initialiseButton "Click" dispatchOnInitialiseClicked
		
		displayLabel = dotNetObject "Label"
		displayLabel.name = "displayLabel"
		displayLabel.text = " DISPLAY"
		displayLabel.autoSize = true
		displayLabel.Dock = dockStyle.Fill
		displayLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		displayLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		displayLabel.font = FontSmall
		displayLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		displayTableLayout = dotNetObject "TableLayoutPanel"
		displayTableLayout.ColumnCount = 2
		displayTableLayout.RowCount = 1
		displayTableLayout.Dock = dockStyle.Fill
		displayTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		displayTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 68)
		displayTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 68)
		displayTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		displayTableLayout.AutoSize = true
		displayTableLayout.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		displayMovementButton = dotNetObject "CheckBox"
		displayMovementButton.name = "displayMovement"
		displayMovementButton.text = toUpper "Movement"
		displayMovementButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		displayMovementButton.BackColor = controlColour
		displayMovementButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		displayMovementButton.FlatAppearance.CheckedBackColor = warningColour
		displayMovementButton.Font = FontSmall
		displayMovementButton.Dock = dockStyle.Fill
		displayMovementButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		displayMovementButton.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		displayMovementButton.FlatAppearance.CheckedBackColor = warningColour
		displayMovementButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		displayMovementButton.tag = dotNetMXSValue #(0, "RGB")
		displayMovementButton.AutoSize = true
	
		dotnet.addEventHandler displayMovementButton "click" dispatchOnDisplayButtonClick
		
		displayPlayerGroundButton = dotNetObject "CheckBox"
		displayPlayerGroundButton.name = "displayPlayerGround"
		displayPlayerGroundButton.text = toUpper "Player Ground"
		displayPlayerGroundButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		displayPlayerGroundButton.BackColor = controlColour
		displayPlayerGroundButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		displayPlayerGroundButton.FlatAppearance.CheckedBackColor = warningColour
		displayPlayerGroundButton.Font = FontSmall
		displayPlayerGroundButton.Dock = dockStyle.Fill
		displayPlayerGroundButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		displayPlayerGroundButton.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		displayPlayerGroundButton.FlatAppearance.CheckedBackColor = warningColour
		displayPlayerGroundButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		displayPlayerGroundButton.tag = dotNetMXSValue #(9, "RB")
		
		dotnet.addEventHandler displayPlayerGroundButton "click" dispatchOnDisplayButtonClick
		
		displayTableLayout.Controls.Add displayMovementButton 0 0
		displayTableLayout.Controls.Add displayPlayerGroundButton 1 0
		
		channelsLabel = dotNetObject "Label"
		channelsLabel.name = "channelsLabel"
		channelsLabel.text = " CHANNELS"
		channelsLabel.autoSize = true
		channelsLabel.Dock = dockStyle.Fill
		channelsLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		channelsLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		channelsLabel.font = FontSmall
		channelsLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		channelsTableLayout = dotNetObject "TableLayoutPanel"
		channelsTableLayout.ColumnCount = 2
		channelsTableLayout.RowCount = 3
		channelsTableLayout.MinimumSize = dotNetObject "System.Drawing.Size" 0 0
		channelsTableLayout.Dock = dockStyle.Fill
		channelsTableLayout.autoSize = true
-- 		channelsTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").Single
		channelsTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		channelsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 68)
		channelsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 68)
		channelsTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 36)
		channelsTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 36)
		channelsTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 36)
		channelsTableLayout.AutoSize = true
		channelsTableLayout.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		createChannelButtons microMoveArray microMoveArray microMoveDataArray microMoveToolButtonArray
		for i = 0 to microMoveToolButtonArray.count - 1 do
		(
			local button = microMoveToolButtonArray[i + 1]
			
			channelsTableLayout.Controls.Add button 0 i
		)
		
		createChannelButtons playerGroundArray playerGroundArray playerGroundDataArray playerGroundToolButtonArray
		for i = 0 to playerGroundToolButtonArray.count - 1 do
		(
			local button = playerGroundToolButtonArray[i + 1]
			
			channelsTableLayout.Controls.Add button 1 i
		)
		
		toolsLabel = dotNetObject "Label"
		toolsLabel.name = "toolsLabel"
		toolsLabel.text = " TOOLS"
		toolsLabel.autoSize = true
		toolsLabel.Dock = dockStyle.Fill
		toolsLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		toolsLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		toolsLabel.font = FontSmall
		toolsLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		toolsTableLayout = dotNetObject "TableLayoutPanel"
		toolsTableLayout.ColumnCount = 2
		toolsTableLayout.RowCount = 5
		toolsTableLayout.MinimumSize = dotNetObject "System.Drawing.Size" 0 0
		toolsTableLayout.Dock = dockStyle.Fill
		toolsTableLayout.autoSize = true
		toolsTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
-- 		toolsTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").Single
		toolsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 68)
		toolsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 68)
		toolsTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 36)
		toolsTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 36)
		toolsTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 36)
		toolsTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		toolsTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		
		paintToolButton = dotNetObject "CheckBox"
		paintToolButton.name = "paintTool"
		paintToolButton.text = toUpper "Paint"
		paintToolButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		paintToolButton.BackColor = controlColour
		paintToolButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		paintToolButton.FlatAppearance.CheckedBackColor = warningColour
		paintToolButton.Font = FontSmall
		paintToolButton.Dock = dockStyle.Fill
		paintToolButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		paintToolButton.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		paintToolButton.FlatAppearance.CheckedBackColor = warningColour
		paintToolButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler paintToolButton "click" dispatchOnPaintToolClick
		
		randomToolButton = dotNetObject "Button"
		randomToolButton.name = "randomTool"
		randomToolButton.Font = FontSmall
		randomToolButton.Text = toUpper "Random"
		randomToolButton.BackColor = controlColour
		randomToolButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		randomToolButton.FlatAppearance.CheckedBackColor = warningColour
		randomToolButton.Dock = dockStyle.fill
		randomToolButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		randomToolButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		randomToolButton.AutoSize = true
		randomToolButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler randomToolButton "Click" dispatchOnRandomToolClick
		
		AOToolButton = dotNetObject "Button"
		AOToolButton.name = "AOTool"
		AOToolButton.Font = FontSmall
		AOToolButton.Text = toUpper "AO"
		AOToolButton.BackColor = controlColour
		AOToolButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		AOToolButton.FlatAppearance.CheckedBackColor = warningColour
		AOToolButton.Dock = dockStyle.fill
		AOToolButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		AOToolButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		AOToolButton.AutoSize = true
		AOToolButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler AOToolButton "Click" dispatchOnAOToolClick
		
		fillToolButton = dotNetObject "Button"
		fillToolButton.name = "fillTool"
		fillToolButton.Font = FontSmall
		fillToolButton.Text = toUpper "Fill"
		fillToolButton.BackColor = controlColour
		fillToolButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		fillToolButton.FlatAppearance.CheckedBackColor = warningColour
		fillToolButton.Dock = dockStyle.fill
		fillToolButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		fillToolButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		fillToolButton.AutoSize = true
		fillToolButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler fillToolButton "Click" dispatchOnFillToolClick
		
		eraseToolButton = dotNetObject "Button"
		eraseToolButton.name = "eraseTool"
		eraseToolButton.Font = FontSmall
		eraseToolButton.Text = toUpper "Erase"
		eraseToolButton.BackColor = controlColour
		eraseToolButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		eraseToolButton.FlatAppearance.CheckedBackColor = warningColour
		eraseToolButton.Dock = dockStyle.fill
		eraseToolButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		eraseToolButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		eraseToolButton.AutoSize = true
		eraseToolButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler eraseToolButton "Click" dispatchOnEraseToolClick
		
		brushSizeLabel = dotNetObject "Label"
		brushSizeLabel.name = "brushSizeLabel"
		brushSizeLabel.text = "  SIZE:"
		brushSizeLabel.autoSize = true
		brushSizeLabel.Dock = dockStyle.Fill
		brushSizeLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		brushSizeLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		brushSizeLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		brushSizeLabel.font = FontSmall
		
		brushSize = dotNetObject "NumericUpDown"
		brushSize.name = "brushSize"
		brushSize.autoSize = true
		brushSize.MinimumSize = dotNetObject "System.Drawing.Size" 0 0
		brushSize.Dock = dockStyle.Fill
		brushSize.BackColor = controlColour
		brushSize.value = 0.1
		brushSize.DecimalPlaces = 2
		brushSize.Maximum = 1000.0
		brushSize.Minimum = 0.01
		brushSize.Increment = 0.01
		
		dotnet.addEventHandler brushSize "ValueChanged" dispatchOnBrushSizeChanged
		
		brushSize_float = (decimalConverterClass.Convert brushSize "Value") * 5
		
		brushStrengthLabel = dotNetObject "Label"
		brushStrengthLabel.name = "brushStrengthLabel"
		brushStrengthLabel.text = "  STRENGTH:"
		brushStrengthLabel.autoSize = true
		brushStrengthLabel.Dock = dockStyle.Fill
		brushStrengthLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		brushStrengthLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		brushStrengthLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		brushStrengthLabel.font = FontSmall
		
		brushStrength = dotNetObject "NumericUpDown"
		brushStrength.name = "brushStrength"
		brushStrength.autoSize = true
		brushStrength.MinimumSize = dotNetObject "System.Drawing.Size" 0 0
		brushStrength.Dock = dockStyle.Fill
		brushStrength.BackColor = controlColour
		brushStrength.value = 25.0
		brushStrength.DecimalPlaces = 2
		brushStrength.Maximum = 100.0
		brushStrength.Minimum = 0.1
		brushStrength.Increment = 0.1
		
		dotnet.addEventHandler brushStrength "ValueChanged" dispatchOnBrushStrengthChanged
		
		toolsTableLayout.Controls.Add paintToolButton 0 0
		toolsTableLayout.Controls.Add randomToolButton 0 1
		toolsTableLayout.Controls.Add AOToolButton 1 2
		toolsTableLayout.Controls.Add fillToolButton 1 0
		toolsTableLayout.Controls.Add eraseToolButton 1 1
		
		toolsTableLayout.Controls.Add brushSizeLabel 0 3
		toolsTableLayout.Controls.Add brushSize 1 3
		toolsTableLayout.Controls.Add brushStrengthLabel 0 4
		toolsTableLayout.Controls.Add brushStrength 1 4
		
		selectedVertsCheckButton = dotNetObject "CheckBox"
		selectedVertsCheckButton.name = "selectedVertsCheckButton"
		selectedVertsCheckButton.text = toUpper "Selected Verts"
		selectedVertsCheckButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		selectedVertsCheckButton.CheckAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleRight
		selectedVertsCheckButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		selectedVertsCheckButton.FlatAppearance.CheckedBackColor = warningColour
		selectedVertsCheckButton.Font = FontSmall
		selectedVertsCheckButton.Dock = dockStyle.Fill
		selectedVertsCheckButton.FlatAppearance.CheckedBackColor = warningColour
		selectedVertsCheckButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler selectedVertsCheckButton "Click" dispatchSelectedTypeClicked
		
		selectedFacesCheckButton = dotNetObject "CheckBox"
		selectedFacesCheckButton.name = "selectedFacesCheckButton"
		selectedFacesCheckButton.text = toUpper "Selected Faces"
		selectedFacesCheckButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		selectedFacesCheckButton.CheckAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleRight
		selectedFacesCheckButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		selectedFacesCheckButton.FlatAppearance.CheckedBackColor = warningColour
		selectedFacesCheckButton.Font = FontSmall
		selectedFacesCheckButton.Dock = dockStyle.Fill
		selectedFacesCheckButton.FlatAppearance.CheckedBackColor = warningColour
		selectedFacesCheckButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler selectedFacesCheckButton "Click" dispatchSelectedTypeClicked
		
		statusLabel = dotNetObject "Label"
		statusLabel.name = "statusLabel"
		statusLabel.text = toUpper "  Object:"
-- 		statusLabel.autoSize = true
		statusLabel.Dock = dockStyle.Fill
		statusLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		statusLabel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		statusLabel.font = FontSmall
		statusLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		statusLabel.AutoEllipsis = true
		
		mainTableLayout.Controls.Add helpButton 0 0
 		mainTableLayout.Controls.Add initialiseButton 0 1
   		mainTableLayout.Controls.Add displayLabel 0 2
   		mainTableLayout.Controls.Add displayTableLayout 0 3
  		mainTableLayout.Controls.Add channelsLabel 0 4
  		mainTableLayout.Controls.Add channelsTableLayout 0 5
  		mainTableLayout.Controls.Add toolsLabel 0 6
  		mainTableLayout.Controls.Add toolsTableLayout 0 7
 		mainTableLayout.Controls.Add selectedVertsCheckButton 0 8
 		mainTableLayout.Controls.Add selectedFacesCheckButton 0 9
 		mainTableLayout.Controls.Add statusLabel 0 10
		
		GrassPainter.Controls.Add mainTableLayout
		
		GrassPainter.location.x = 100
		GrassPainter.location.y = 100
		
		GrassPainter.ShowModeless()
		
		GrassPainter
	)
)

if init_GrassPainter_form != undefined then
(
	init_GrassPainter_form.Close()
	try (init_RSL_GrassPainter.processForm.Close()) catch()
	try (init_RSL_GrassPainter.AOForm.Close()) catch()
	try (init_RSL_GrassPainter.randomForm.Close()) catch()
)

init_RSL_GrassPainter = RSL_GrassPainter()

init_GrassPainter_form = init_RSL_GrassPainter.createForm()