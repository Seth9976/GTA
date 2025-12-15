
-- Struct used to store oriented bounding box information
struct RSL_OBB
(
	size = [0,0,0], -- bounding box size
	matrix -- transformation matrix
)

struct RSL_MMPainterFill
(
	---------------------------------------------------------------------------------------------------------------------------------------
	-- Struct variables
	---------------------------------------------------------------------------------------------------------------------------------------
	
	currentMode = #paintBucket,
	currentOptions,
	formOpened = true,
	
	start = [0,0,0],
	end = [0,0,1],
	
	center = [0,0,0],
	innerRadius = 0,
	outerRadius = 40,
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- UI variables
	---------------------------------------------------------------------------------------------------------------------------------------
	fillOptionsForm,
	optionsTableLayout,
	paintBucketMode,gradientMode,radialMode,
	
	startXNumeric,startYNumeric,startZNumeric,pickStartButton,
	endXNumeric,endYNumeric,endZNumeric,pickEndButton,
	fromSelectionButton,invertButton,
	
	centerXNumeric,centerYNumeric,centerZNumeric,
	pickCenterButton,
	innerNumeric,outerNumeric,
	---------------------------------------------------------------------------------------------------------------------------------------
	--
	-- FUNCTIONS
	--
	---------------------------------------------------------------------------------------------------------------------------------------
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- calculateMaxMin() Calculates the maximum and minimum bounds of the parsed pos (array of vertex positions). Stores the
	-- results to the parsed &maximum &minimum point3 variables.
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn calculateMaxMin pos &maximum &minimum =
	(
		-- if any one of the pos axes is outside the bounds of &maximum or &minimum, set the relevant axis
		if pos.x > maximum.x then maximum.x = pos.x
		if pos.y > maximum.y then maximum.y = pos.y
		if pos.z > maximum.z then maximum.z = pos.z
		
		if pos.x < minimum.x then minimum.x = pos.x
		if pos.y < minimum.y then minimum.y = pos.y
		if pos.z < minimum.z then minimum.z = pos.z
	),

	---------------------------------------------------------------------------------------------------------------------------------------
	-- OBBFromAngle() Returns an RSL_OBB struct based on the parsed vertPositions and rotation.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn OBBFromAngle vertPositions rotation =
	(
		local maximum = [-999999999,-999999999,-999999999]
		local minimum = [999999999,999999999,999999999]
		
		-- get the bounds for the parsed vertPositions
		calculateMaxMin vertPositions maximum minimum
		
		-- calculate the size and transform for the RSL_OBB
		local size = (maximum - minimum)
		local center = ((maximum + minimum) * 0.5) * rotation
		local matrix = rotation as matrix3
		matrix.translation = center
		
		RSL_OBB size:size matrix:matrix
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findOBB() Calculates and returns the smallest RSL_OBB for the parsed opbject based on the parsed vertSelection
	-- which is used to gather the vertices, the parsed angleStep which is used to rotate the vertex positions by a minimum amount,
	-- the parsed maximumAngle which controls the total rotation and the parsed baseMatrix which is used as a starting point
	-- for the rotation.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findOBB object vertSelection angleStep maximumAngle baseMatrix =
	(
		-- get the vertex positions from the object based on the face selection.
		local vertPositions = for v in vertSelection collect v.pos
		
		-- create a starting RSL_OBB
		local firstOBB = OBBFromAngle vertPositions (eulerToQuat (eulerAngles 0 0 0))
		
		-- set the smallestOBB to the firstOBB and setup the smallest size based on the smallestOBB
		local smallestOBB = firstOBB
		local smallestSize = smallestOBB.size.x + smallestOBB.size.y + smallestOBB.size.z
		
		-- loop through each axis from the -maximumAngle to the maximumAngle by the angleStep
		for x = -maximumAngle to maximumAngle by angleStep do
		(
			for y = -maximumAngle to maximumAngle by angleStep do
			(
				for z = -maximumAngle to maximumAngle by angleStep do
				(
					-- setup the euler variable so that it contains the rotation from the parsed baseMatrix
					-- and assign it to the quatRotation variable as a quat
					local baseEuler = (baseMatrix as eulerAngles)
					local euler = eulerAngles x y z
					
					euler.x += baseEuler.x
					euler.y += baseEuler.y
					euler.z += baseEuler.z
					
					local quatRotation = eulerToQuat euler
					
					-- get the current vertex positions rotated by the quatRotation
					local currentVertPositions = (for pos in vertPositions collect (pos * (inverse quatRotation)))
					
					-- generate an RSL_OBB from the currentVertPositions & quatRotation and calculate the size
					local currentOBB = (OBBFromAngle currentVertPositions quatRotation)
					local currentSize = currentOBB.size.x + currentOBB.size.y + currentOBB.size.z
					
					-- if the size of the currentOBB is smaller than the smallestSize, we have a smaller RSL_OBB so we
					-- set the smallestOBB to the currentOBB and the smallestSize to the currentSize
					if currentSize < smallestSize then
					(
						smallestOBB = currentOBB
						smallestSize = currentSize
					)
				)
			)
		)
		
		smallestOBB
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- paintBucketFill()
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn paintBucketFill vert object channelData strength colour =
	(
		local currentColor = meshop.getMapVert object channelData.channel vert.index
		local finalColour = currentColor + (strength * ([colour,colour,colour] - currentColor))
		
		if channelData.r then currentColor.x = finalColour.x
		if channelData.g then currentColor.y = finalColour.y
		if channelData.b then currentColor.z = finalColour.z
		
		currentColor = RSL_Painter.clamp currentColor
		
		meshop.setMapVert object channelData.channel vert.index currentColor
		RSL_Painter.assignToDisplay vert.index
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getPointAlongGradient()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getPointAlongGradient pos =
	(
		local gradientVector = (RSL_Painter.theObject.pos + end) - (RSL_Painter.theObject.pos + start)
		local gradientLength = length gradientVector
		
		local posVector = pos - (RSL_Painter.theObject.pos + start)
		
		local product = (dot gradientVector posVector)
		
		local gradientPoint = product / (gradientLength * gradientLength)
		
		if gradientPoint > 1 then gradientPoint = 1.0
		if gradientPoint < 0 then gradientPoint = 0.0
		
		gradientPoint
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- gradientFill()
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn gradientFill vert object channelData strength colour =
	(
		local currentColor = meshop.getMapVert object channelData.channel vert.index
		
		local gradientPoint = 1 - (getPointAlongGradient vert.pos)
		local finalStrength = (strength * gradientPoint)
		local finalColour = currentColor + (finalStrength * ([colour,colour,colour] - currentColor))
		
		if channelData.r then currentColor.x = finalColour.x
		if channelData.g then currentColor.y = finalColour.y
		if channelData.b then currentColor.z = finalColour.z
		
		currentColor = RSL_Painter.clamp currentColor
		
		meshOp.setMapVert object channelData.channel vert.index currentColor
		RSL_Painter.assignToDisplay vert.index
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getPointInRadius()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getPointInRadius pos =
	(
		local pointDist = distance (RSL_Painter.theObject.pos + center) pos
		local fromInner = pointDist - (innerRadius * 0.5)
		local radialPoint = fromInner / ((outerRadius * 0.5) - (innerRadius * 0.5))
		
		if radialPoint > 1 then radialPoint = 1.0
		if radialPoint < 0 then radialPoint = 0.0
		
		radialPoint
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- radialFill()
	---------------------------------------------------------------------------------------------------------------------------------------
	mapped fn radialFill vert object channelData strength colour =
	(
		local currentColor = meshop.getMapVert object channelData.channel vert.index
		
		local radialPoint = 1 - (getPointInRadius vert.pos)
		local finalStrength = (strength * radialPoint)
		local finalColour = currentColor + (finalStrength * ([colour,colour,colour] - currentColor))
		
		if channelData.r then currentColor.x = finalColour.x
		if channelData.g then currentColor.y = finalColour.y
		if channelData.b then currentColor.z = finalColour.z
		
		currentColor = RSL_Painter.clamp currentColor
		
		meshOp.setMapVert object channelData.channel vert.index currentColor
		RSL_Painter.assignToDisplay vert.index
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- fill()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn fillChannel object selectedArray channelData strength colour =
	(
		manipulateMode = false
		
		case currentMode of
		(
			#paintBucket:
			(
				paintBucketFill selectedArray object channelData strength colour
			)
			#gradient:
			(
				gradientFill selectedArray object channelData strength colour
			)
			#radial:
			(
				radialFill selectedArray object channelData strength colour
			)
		)
		
		update object
		manipulateMode = true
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
	-- dispatchCenterChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchCenterChanged s e =
	(
		RSL_Painter.fill.centerChanged s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- centerChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn centerChanged s e =
	(
		local value = (RSL_Painter.decimalToFloat s)
		
		case s.name of
		(
			"centerXNumeric":(center.x = value)
			"centerYNumeric":(center.y = value)
			"centerZNumeric":(center.z = value)
		)
		
		manipulateMode = false
		manipulateMode = true
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchPickCenterClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchPickCenterClick s e =
	(
		RSL_Painter.fill.centerClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- centerClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn centerClick s e =
	(
		RSL_Painter.painterForm.enabled = false
		RSL_Painter.fill.fillOptionsForm.enabled = false
		
		local picked = pickPoint prompt:"Pick the Center for the Radial Fill..." snap:#3D
		
		if (classOf picked) == Point3 then
		(
			local pos = (picked - RSL_Painter.theObject.pos)
			center = pos
			
			centerXNumeric.value = pos.x
			centerYNumeric.value = pos.y
			centerZNumeric.value = pos.z
			
			manipulateMode = false
			manipulateMode = true
		)
		
		s.checked = false
		RSL_Painter.painterForm.enabled = true
		RSL_Painter.fill.fillOptionsForm.enabled = true
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchRadiusChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchRadiusChanged s e =
	(
		RSL_Painter.fill.radiusChanged s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- radiusChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn radiusChanged s e =
	(
		local value = (RSL_Painter.decimalToFloat s)
		
		case s.name of
		(
			"innerNumeric":
			(
				if value < outerRadius - 0.05 then
				(
					innerRadius = value
				)
				else
				(
					innerRadius = outerRadius - 0.05
					s.value = innerRadius
				)
			)
			"outerNumeric":
			(
				if value > innerRadius + 0.05 then
				(
					outerRadius = value
				)
				else
				(
					outerRadius = innerRadius + 0.05
					s.value = outerRadius
				)
			)
		)
		
		manipulateMode = false
		manipulateMode = true
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- gradientOptions()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn radialOptions =
	(
		centerLabel = RS_dotNetUI.Label "centerLabel" text:(" Center:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
		
		centerXNumeric = RS_dotNetUI.Numeric "centerXNumeric" value:center.x range:#(9999.0, -9999.0, 0.01, 2) dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler centerXNumeric "Enter" disableAccelerators 
		dotnet.addEventHandler centerXNumeric "ValueChanged" dispatchCenterChanged
		
		centerYNumeric = RS_dotNetUI.Numeric "centerYNumeric" value:center.y range:#(9999.0, -9999.0, 0.01, 2) dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler centerYNumeric "Enter" disableAccelerators 
		dotnet.addEventHandler centerYNumeric "ValueChanged" dispatchCenterChanged
		
		centerZNumeric = RS_dotNetUI.Numeric "centerZNumeric" value:center.z range:#(9999.0, -9999.0, 0.01, 2) dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler centerZNumeric "Enter" disableAccelerators 
		dotnet.addEventHandler centerZNumeric "ValueChanged" dispatchCenterChanged
		
		pickCenterButton = RS_dotNetUI.checkBox "pickCenterButton" text:("Pick Center") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill
		pickCenterButton.margin = (RS_dotNetObject.paddingObject 0)
		pickCenterButton.font = (dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 RS_dotNetPreset.f_Regular)
		dotnet.addEventHandler pickCenterButton "click" dispatchPickCenterClick
		
		innerLabel = RS_dotNetUI.Label "innerLabel" text:(" Inner Radius:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
		
		innerNumeric = RS_dotNetUI.Numeric "innerNumeric" value:innerRadius range:#(9999.0, 0, 0.01, 2) dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler innerNumeric "Enter" disableAccelerators 
		dotnet.addEventHandler innerNumeric "ValueChanged" dispatchRadiusChanged
		
		outerLabel = RS_dotNetUI.Label "outerLabel" text:(" Outer Radius:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
		
		outerNumeric = RS_dotNetUI.Numeric "outerNumeric" value:outerRadius range:#(9999.0, 0, 0.01, 2) dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler outerNumeric "Enter" disableAccelerators 
		dotnet.addEventHandler outerNumeric "ValueChanged" dispatchRadiusChanged
		
		radialTableLayout = RS_dotNetUI.tableLayout "radialTableLayout" collumns:#((dataPair type:"Percent" value:50) \
									,(dataPair type:"Absolute" value:50),(dataPair type:"Absolute" value:50),(dataPair type:"Absolute" value:50)) \
									rows:#((dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24) \
									,(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24)) dockStyle:RS_dotNetPreset.DS_Fill
		
		radialTableLayout.controls.add centerLabel 0 0
		radialTableLayout.controls.add centerXNumeric 1 0
		radialTableLayout.controls.add centerYNumeric 2 0
		radialTableLayout.controls.add centerZNumeric 3 0
		radialTableLayout.controls.add pickCenterButton 0 1
		
		radialTableLayout.controls.add innerLabel 0 2
		radialTableLayout.controls.add innerNumeric 2 2
		radialTableLayout.controls.add outerLabel 0 3
		radialTableLayout.controls.add outerNumeric 2 3
		
		radialTableLayout.setColumnSpan pickCenterButton 4
		radialTableLayout.setColumnSpan innerLabel 2
		radialTableLayout.setColumnSpan innerNumeric 2
		radialTableLayout.setColumnSpan outerLabel 2
		radialTableLayout.setColumnSpan outerNumeric 2
		
		radialTableLayout
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchStartChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchStartChanged s e =
	(
		RSL_Painter.fill.startChanged s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- startChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn startChanged s e =
	(
		local value = (RSL_Painter.decimalToFloat s)
		
		case s.name of
		(
			"startXNumeric":(start.x = value)
			"startYNumeric":(start.y = value)
			"startZNumeric":(start.z = value)
		)
		
		manipulateMode = false
		manipulateMode = true
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchPickStartClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchPickStartClick s e =
	(
		RSL_Painter.fill.pickStartClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- pickStartClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn pickStartClick s e =
	(
		RSL_Painter.painterForm.enabled = false
		RSL_Painter.fill.fillOptionsForm.enabled = false
		
		local picked = pickPoint prompt:"Pick the Starting Point for the Gradient..." snap:#3D
		
		if (classOf picked) == Point3 then
		(
			local pos = (picked - RSL_Painter.theObject.pos)
			start = pos
			
			startXNumeric.value = pos.x
			startYNumeric.value = pos.y
			startZNumeric.value = pos.z
			
			manipulateMode = false
			manipulateMode = true
		)
		
		s.checked = false
		RSL_Painter.painterForm.enabled = true
		RSL_Painter.fill.fillOptionsForm.enabled = true
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchEndChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchEndChanged s e =
	(
		RSL_Painter.fill.endChanged s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- endChanged()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn endChanged s e =
	(
		local value = (RSL_Painter.decimalToFloat s)
		
		case s.name of
		(
			"endXNumeric":(end.x = value)
			"endYNumeric":(end.y = value)
			"endZNumeric":(end.z = value)
		)
		
		manipulateMode = false
		manipulateMode = true
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchPickEndClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchPickEndClick s e =
	(
		RSL_Painter.fill.pickEndClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- pickEndClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn pickEndClick s e =
	(
		RSL_Painter.painterForm.enabled = false
		RSL_Painter.fill.fillOptionsForm.enabled = false
		
		local picked = pickPoint prompt:"Pick the Ending Point for the Gradient..." snap:#3D
		
		if (classOf picked) == Point3 then
		(
			local pos = (picked - RSL_Painter.theObject.pos)
			end = pos
			
			endXNumeric.value = pos.x
			endYNumeric.value = pos.y
			endZNumeric.value = pos.z
			
			manipulateMode = false
			manipulateMode = true
		)
		
		s.checked = false
		RSL_Painter.painterForm.enabled = true
		RSL_Painter.fill.fillOptionsForm.enabled = true
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchFromSelectionClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchFromSelectionClick s e =
	(
		RSL_Painter.fill.fromSelectionClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- fromSelectionClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn fromSelectionClick s e =
	(
		RSL_Painter.getSelectedArray()
		
		local bound = findOBB RSL_Painter.theObject RSL_Painter.selectedArray 10.0 90.0 (matrix3 1)
		bound = findOBB RSL_Painter.theObject RSL_Painter.selectedArray 2.0 10.0 bound.matrix
		bound = findOBB RSL_Painter.theObject RSL_Painter.selectedArray 0.5 2.0 bound.matrix
		
		local startPos = [0,0,0]
		local endPos = [0,0,0]
		local offset = bound.matrix.row4 - RSL_Painter.theObject.pos
		
		if bound.size.x > bound.size.y and bound.size.x > bound.size.z then
		(
			startPos.x -= bound.size.x * 0.5
			endPos.x += bound.size.x * 0.5
		)
		else
		(
			if bound.size.y > bound.size.x and bound.size.y > bound.size.z then
			(
				startPos.y -= bound.size.y * 0.5
				endPos.y += bound.size.y * 0.5
			)
			else
			(
				startPos.z -= bound.size.z * 0.5
				endPos.z += bound.size.z * 0.5
			)
		)
		
		startPos *= bound.matrix.rotationPart
		endPos *= bound.matrix.rotationPart
		
		start = startPos + offset
		end = endPos + offset
		
		startXNumeric.value = start.x
		startYNumeric.value = start.y
		startZNumeric.value = start.z
		
		endXNumeric.value = end.x
		endYNumeric.value = end.y
		endZNumeric.value = end.z
		
		manipulateMode = false
		manipulateMode = true
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchSwapClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchSwapClick s e =
	(
		RSL_Painter.fill.swapClick s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- swapClick()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn swapClick s e =
	(
		local startPos = start
		
		start = end
		end = startPos
		
		startXNumeric.value = start.x
		startYNumeric.value = start.y
		startZNumeric.value = start.z
		
		endXNumeric.value = end.x
		endYNumeric.value = end.y
		endZNumeric.value = end.z
		
		manipulateMode = false
		manipulateMode = true
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- gradientOptions()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn gradientOptions =
	(
		startLabel = RS_dotNetUI.Label "startLabel" text:(" Start:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
		
		startXNumeric = RS_dotNetUI.Numeric "startXNumeric" value:start.x range:#(9999.0, -9999.0, 0.01, 2) dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler startXNumeric "Enter" disableAccelerators 
		dotnet.addEventHandler startXNumeric "ValueChanged" dispatchStartChanged
		
		startYNumeric = RS_dotNetUI.Numeric "startYNumeric" value:start.y range:#(9999.0, -9999.0, 0.01, 2) dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler startYNumeric "Enter" disableAccelerators 
		dotnet.addEventHandler startYNumeric "ValueChanged" dispatchStartChanged
		
		startZNumeric = RS_dotNetUI.Numeric "startZNumeric" value:start.z range:#(9999.0, -9999.0, 0.01, 2) dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler startZNumeric "Enter" disableAccelerators 
		dotnet.addEventHandler startZNumeric "ValueChanged" dispatchStartChanged
		
		pickStartButton = RS_dotNetUI.checkBox "pickStartButton" text:("Pick Start") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill
		pickStartButton.margin = (RS_dotNetObject.paddingObject 0)
		pickStartButton.font = (dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 RS_dotNetPreset.f_Regular)
		dotnet.addEventHandler pickStartButton "click" dispatchPickStartClick
		
		endLabel = RS_dotNetUI.Label "endLabel" text:(" End:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
		
		endXNumeric = RS_dotNetUI.Numeric "endXNumeric" value:end.x range:#(9999.0, -9999.0, 0.01, 2) dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler endXNumeric "Enter" disableAccelerators 
		dotnet.addEventHandler endXNumeric "ValueChanged" dispatchEndChanged
		
		endYNumeric = RS_dotNetUI.Numeric "endYNumeric" value:end.y range:#(9999.0, -9999.0, 0.01, 2) dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler endYNumeric "Enter" disableAccelerators 
		dotnet.addEventHandler endYNumeric "ValueChanged" dispatchEndChanged
		
		endZNumeric = RS_dotNetUI.Numeric "endZNumeric" value:end.z range:#(9999.0, -9999.0, 0.01, 2) dockStyle:RS_dotNetPreset.DS_Fill \
								margin:(RS_dotNetObject.paddingObject 2)
		dotnet.addEventHandler endZNumeric "Enter" disableAccelerators 
		dotnet.addEventHandler endZNumeric "ValueChanged" dispatchEndChanged
		
		pickEndButton = RS_dotNetUI.checkBox "pickEndButton" text:("Pick End") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill
		pickEndButton.margin = (RS_dotNetObject.paddingObject 0)
		pickEndButton.font = (dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 RS_dotNetPreset.f_Regular)
		dotnet.addEventHandler pickEndButton "click" dispatchPickEndClick
		
		fromSelectionButton = RS_dotNetUI.Button "fromSelectionButton" text:("Align to Selection") dockStyle:RS_dotNetPreset.DS_Fill
		fromSelectionButton.font = (dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 RS_dotNetPreset.f_Regular)
		fromSelectionButton.margin = (RS_dotNetObject.paddingObject 0)
		dotnet.addEventHandler fromSelectionButton "click" dispatchFromSelectionClick
		
		invertButton = RS_dotNetUI.Button "invertButton" text:("Invert") dockStyle:RS_dotNetPreset.DS_Fill
		invertButton.font = (dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 RS_dotNetPreset.f_Regular)
		invertButton.margin = (RS_dotNetObject.paddingObject 0)
		dotnet.addEventHandler invertButton "click" dispatchSwapClick
		
		gradientTableLayout = RS_dotNetUI.tableLayout "gradientTableLayout" collumns:#((dataPair type:"Percent" value:50) \
									,(dataPair type:"Absolute" value:50),(dataPair type:"Absolute" value:50),(dataPair type:"Absolute" value:50)) \
									rows:#((dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24) \
									,(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24)) dockStyle:RS_dotNetPreset.DS_Fill
		
		gradientTableLayout.controls.add startLabel 0 0
		gradientTableLayout.controls.add startXNumeric 1 0
		gradientTableLayout.controls.add startYNumeric 2 0
		gradientTableLayout.controls.add startZNumeric 3 0
		gradientTableLayout.controls.add pickStartButton 0 1
		
		gradientTableLayout.controls.add endLabel 0 2
		gradientTableLayout.controls.add endXNumeric 1 2
		gradientTableLayout.controls.add endYNumeric 2 2
		gradientTableLayout.controls.add endZNumeric 3 2
		gradientTableLayout.controls.add pickEndButton 0 3
		
		gradientTableLayout.controls.add fromSelectionButton 0 4
		gradientTableLayout.controls.add invertButton 0 5
		
		gradientTableLayout.setColumnSpan pickStartButton 4
		gradientTableLayout.setColumnSpan pickEndButton 4
		gradientTableLayout.setColumnSpan fromSelectionButton 4
		gradientTableLayout.setColumnSpan invertButton 4
		
		gradientTableLayout
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- paintBucketOptions()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn paintBucketOptions =
	(
		startLabel = RS_dotNetUI.Label "startLabel" text:(" Start:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
		
		bucketTableLayout = RS_dotNetUI.tableLayout "bucketTableLayout" collumns:#((dataPair type:"Percent" value:50) \
									,(dataPair type:"Absolute" value:50),(dataPair type:"Absolute" value:50),(dataPair type:"Absolute" value:50)) \
									rows:#((dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24) \
									,(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24)) dockStyle:RS_dotNetPreset.DS_Fill
		
		bucketTableLayout.controls.add startLabel 0 0
		
		
		bucketTableLayout
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchOnFormClosing()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchOnFormClosing s e =
	(
		RSL_Painter.fill.formClosing s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- formClosing()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn formClosing s e =
	(
		manipulateMode = false
		RSL_Painter.fillOptionsButton.checked = false
		
		setINISetting RSL_Painter.INIfile "Fill" "Location" ([fillOptionsForm.location.x, fillOptionsForm.location.y] as string)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- dispatchFillTypeCheck()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn dispatchFillTypeCheck s e =
	(
		RSL_Painter.fill.fillTypeCheck s e
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- fillTypeCheck()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn fillTypeCheck s e =
	(
		s.checked = true
		
		case s.name of
		(
			"paintBucketMode":
			(
				gradientMode.checked = false
				radialMode.checked = false
				
				if currentOptions != undefined then currentOptions.dispose()
				
				fillOptionsForm.height = 64
			)
			"gradientMode":
			(
				paintBucketMode.checked = false
				radialMode.checked = false
				
				if currentMode != #gradient or formOpened then
				(
					if currentOptions != undefined then currentOptions.dispose()
					currentOptions = gradientOptions()
					
					optionsTableLayout.controls.add currentOptions 0 1
					optionsTableLayout.setColumnSpan currentOptions 3
					
					formOpened = false
				)
				
				fillOptionsForm.height = 208
			)
			"radialMode":
			(
				paintBucketMode.checked = false
				gradientMode.checked = false
				
				if currentMode != #radial or formOpened then
				(
					if currentOptions != undefined then currentOptions.dispose()
					currentOptions = radialOptions()
					
					optionsTableLayout.controls.add currentOptions 0 1
					optionsTableLayout.setColumnSpan currentOptions 3
					
					formOpened = false
				)
				
				fillOptionsForm.height = 160
			)
		)
		
		currentMode = s.tag.value
		
		manipulateMode = false
		manipulateMode = true
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- optionsDialog()
	---------------------------------------------------------------------------------------------------------------------------------------
	fn optionsDialog =
	(
		manipulateMode = true
		formOpened = true
		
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
		
		fillOptionsForm = RS_dotNetUI.form "fillOptionsForm" text:" Fill Options" size:[220, 64] borderStyle:RS_dotNetPreset.FB_FixedToolWindow
		fillOptionsForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		dotnet.addEventHandler fillOptionsForm "FormClosing" dispatchOnFormClosing
		dotnet.addEventHandler fillOptionsForm "Enter" disableAccelerators
		
		optionsTableLayout = RS_dotNetUI.tableLayout "optionsTableLayout" text:"optionsTableLayout" collumns:#((dataPair type:"Percent" value:50),(dataPair type:"Percent" value:50),(dataPair type:"Percent" value:50)) \
									rows:#((dataPair type:"Absolute" value:40),(dataPair type:"Absolute" value:0)) dockStyle:RS_dotNetPreset.DS_Fill
		
		paintBucketMode = RS_dotNetUI.checkBox "paintBucketMode" text:(toUpper "Paint Bucket") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill
		paintBucketMode.margin = (RS_dotNetObject.paddingObject 0)
		paintBucketMode.font = RS_dotNetPreset.FontSmall--(dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 RS_dotNetPreset.f_Regular)
		paintBucketMode.tag = dotNetMXSValue #paintBucket
		dotnet.addEventHandler paintBucketMode "click" dispatchFillTypeCheck
		
		gradientMode = RS_dotNetUI.checkBox "gradientMode" text:(toUpper "Gradient") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill
		gradientMode.margin = (RS_dotNetObject.paddingObject 0)
		gradientMode.font = RS_dotNetPreset.FontSmall--(dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 RS_dotNetPreset.f_Regular)
		gradientMode.tag = dotNetMXSValue #gradient
		dotnet.addEventHandler gradientMode "click" dispatchFillTypeCheck
		
		radialMode = RS_dotNetUI.checkBox "radialMode" text:(toUpper "Radial") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill
		radialMode.margin = (RS_dotNetObject.paddingObject 0)
		radialMode.font = RS_dotNetPreset.FontSmall--(dotNetObject "System.Drawing.Font" "Small Fonts" 8.0 RS_dotNetPreset.f_Regular)
		radialMode.tag = dotNetMXSValue #radial
		dotnet.addEventHandler radialMode "click" dispatchFillTypeCheck
		
		optionsTableLayout.controls.add paintBucketMode 0 0
		optionsTableLayout.controls.add gradientMode 1 0
		optionsTableLayout.controls.add radialMode 2 0
		
		fillOptionsForm.controls.add optionsTableLayout
		
		paintBucketMode.checked = currentMode == #paintBucket
		gradientMode.checked = currentMode == #gradient
		radialMode.checked = currentMode == #radial
		
		local mode
		
		if paintBucketMode.checked then
		(
			mode = paintBucketMode
		)
		else
		(
			if gradientMode.checked then
			(
				mode = gradientMode
			)
			else
			(
				mode = radialMode
			)
		)
		
		fillTypeCheck mode ""
		
		local INIlocation = getINISetting RSL_Painter.INIfile "Fill" "Location"
		
		if INIlocation.count > 0 then
		(
			local loc = readValue (INIlocation as stringStream)
			fillOptionsForm.location.x = loc.x
			fillOptionsForm.location.y = loc.y
		)
		else
		(
			fillOptionsForm.location.x = RSL_Painter.painterForm.location.x
			fillOptionsForm.location.y = RSL_Painter.painterForm.location.x
		)
		
		fillOptionsForm.show maxHwnd
	)
)