
global init_RSL_MILOOps

dotnet.loadAssembly (RsConfigGetWildWestDir() + "script/max/Rockstar_London/dll/RGLExportHelpers.dll")

struct RSL_MILOOps
(
	helpLink = "https://mp.rockstargames.com/index.php/MILO_Operations",
	localConfigINI = (RsConfigGetWildWestDir() + "script/max/Rockstar_London/helpers\\MILOOps.ini"),
	currentTool,
	tickCount = 0,
	placeType,
	pointArray = #(),
	hideControlArray = #(),
	MILOhide = false,
	roomHide = false,
	portalHide = false,
	proxyHide = false,
	shellHide = false,
	geomHide = false,
	propsHide = false,
	LODsHide = false,
	collHide = false,
	displayPortalLinks = false,
	roomCenter = true,
	newPortal,
	drawCreation = false,
	modifyType = "modifyMILOType",
	modifyTypeControl,
	lastClass = Gta_MILO,
	objectSelection = #(),
	MILOArray = #(),
	MILORoomArray = #(),
	portalArray = #(),
	
	preIsolateArray = #(),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= dotNet control variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	MILOOpsForm,
	mainTableLayout,redrawTimer,
	createCheckButton,modifyCheckButton,displayCheckButton,
	
	MILOTextBox,MILORoomTextBox,PortalTextBox,
	MILORoomFromSelected,
	PortalPaddingNumeric,
	MILOCreate,MILORoomCreate,PortalCreate,
	PortalTraceCheckBox,PortalPlaceCheckBox,PortaVertexCheckBox,
	
	modifyMILOType,modifyRoomType,modifyPortalType,
	modifyTableLayout,modifyListView,
	
	MILOTypeAssignButton,
	MILOTypeStatusLabel,
	
	roomTypeIsolate,
	roomTypeClosestButton,roomTypeAssignButton,roomTypeCollisionButton,
	roomTypeStatusLabel,
	
	selectClear,selectRoomChildren,
	displayPropsDrawPortalLinks,
	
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
	
	fn readLocalConfigINI =
	(
		local INIFile = getFiles localConfigINI
		
		if INIFile.count > 0 then
		(
			local formPosition = readValue ((getINISetting localConfigINI "Main" "Position") as stringStream)
			
			MILOOpsForm.location.x = formPosition.x
			MILOOpsForm.location.y = formPosition.y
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
		
		setINISetting localConfigINI "Main" "Position" ([MILOOpsForm.location.x,MILOOpsForm.location.y] as string)
	),	
	
	fn assignImage control file =
	(
		if file != undefined then
		(
			local imageClass = dotNetClass "System.Drawing.Image"
			local temp = imageClass.FromFile file
			
			control.image = (dotNetObject "System.Drawing.Bitmap" temp)
			
			showProperties control.image
			
			temp.Dispose()
			temp = undefined
		)
	),
	
	fn assignBackGroundImage control file =
	(
		if file != undefined then
		(
			local imageClass = dotNetClass "System.Drawing.Image"
			local temp = imageClass.FromFile file
			
			control.BackGroundImage = (dotNetObject "System.Drawing.Bitmap" temp)
			
			temp.Dispose()
			temp = undefined
		)
	),
	
	fn getIconByName name =
	(
		local result = undefined
		
		local index = findItem iconArray (RsConfigGetWildWestDir() + "script/max/Rockstar_London/images/MILOOps_" + name + "Icon.png")
		
		if index != 0 then
		(
			result = iconArray[index]
		)
		else
		(
			result = defaultIcon
		)
		result
	),
	
	fn findMILO =
	(
		local result = undefined
		
		for object in objects where (classOf object) == Gta_MILO do
		(
			result = object
		)
		result
	),
	
	fn cb_place msg ir obj faceNum shift ctrl alt =
	(
		case msg of
		(
			#freeMove:
			(
				#continue
			)
			#mousePoint:
			(
				case placeType of
				(
					default:print placeType
					"MILO":
					(
						local newMILO = Gta_MILO pos:(mapScreenToCP mouse.pos)
						newMILO.name = uniqueName MILOTextBox.text
					)
					"MILO Room":
					(
						local newMILORoom = GtaMloRoom pos:(mapScreenToCP mouse.pos)
						newMILORoom.name = uniqueName MILORoomTextBox.text
						
						newMILORoom.parent = findMILO()
					)
				)
				#continue
			)
			#mouseMove:
			(
				#continue
			)
			#mouseAbort:
			(
				MILOArray =  for object in objects where (classOf object) == Gta_MILO collect object
				MILORoomArray = for object in objects where (classOf object) == GtaMloRoom collect object
				
				case placeType of
				(
					default:print placeType
					"MILO":
					(
						MILOCreate.checked = false
					)
					"MILO Room":
					(
						MILORoomCreate.checked = false
					)
				)
				#exit
			)
		)
	),
	
	fn createRoomFromSelection =
	(
		local okToContinue = true
		
		for object in selection do
		(
			local matchShell = matchPattern object.name pattern:"*_shell"
			local matchProxy = matchPattern object.name pattern:"*_milo_"
			
			local okToContinue = true
			
			if matchProxy or matchShell then
			(
				okToContinue = false
			)
			if (getAttrClass object) != "Gta Object" then
			(
				okToContinue = false
			)
		)
		
		if selection.count == 0 then okToContinue = false
		
		if okToContinue then
		(
			local newMILORoom = GtaMloRoom pos:selection.center
			newMILORoom.name = uniqueName MILORoomTextBox.text
			
			newMILORoom.parent = findMILO()
			
			for object in selection where (getAttrClass object) == "Gta Object" do
			(
				object.parent = newMILORoom
			)
			
			select newMILORoom
		)
		else
		(
			messageBox "There are invalid or no objects in the current selection." title:"Error..."
		)
	),
	
	fn setupSnaps =
	(
		if not snapMode.active then
		(
			snapMode.active = true
		)
		
		for i = 1 to snapmode.numOSnaps do
		(
			for j = 1 to (snapmode.getOSnapNumItems i) do
			(
				snapMode.setOSnapItemActive i j false
			)
		)
		
		snapMode.setOSnapItemActive 5 1 true
	),
	
	fn initListView lv layoutDefinition = -- initialises the dotNet list view and sets up the layout based on the items in the layoutDefinition array
	(
		lv.columns.Clear()
		lv.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None --Nonclickable
		lv.view = (dotNetClass "System.Windows.Forms.View").Details
		lv.fullRowSelect = true
		lv.HideSelection = false
		
		for definition in layoutDefinition do
		(
			lv.columns.add definition lv.width
		)
	),
	
	fn populateListView lv array = -- populates the dotNet list view using items from the surfaceTypes array
	(
		lv.Items.Clear()
		
		local listViewRange = #()
		local width = 0
		
		for i = 1 to array.count do
		(
			local name = array[i].name
			
			local listItem = dotNetObject "System.Windows.Forms.ListViewItem" name
			listItem.Tag = dotNetMXSValue array[i]
			
			append listViewRange listItem
			
			local textWidth = (GetTextExtent name).x
			if textWidth > width then width = textWidth
		)
		
		lv.columns.Item[0].width = lv.width - 8 --width + ((width as float) * 0.50)
		lv.Items.AddRange listViewRange
	),
	
	fn drawMarkers =
	(
		gw.setTransform (Matrix3 1)
		gw.setColor #line orange
		
		local tempArray = pointArray
		
		if snapMode.worldHitpoint != undefined then
		(
			tempArray += #(snapMode.worldHitpoint)
		)
		else
		(
			tempArray += #(mapScreenToCP mouse.pos)
		)
		
		try (gw.Polyline tempArray true) catch()
		
		for i = 1 to tempArray.count do
		(
			local hPoint = gw.hTransPoint tempArray[i]
			
			gw.htext hPoint (i as string) color:white
			gw.hMarker hPoint #plusSign color:yellow
		)
		
		gw.enlargeUpdateRect #whole
		gw.updateScreen()
	),
	
	fn cb_drawMarkers =
	(
		drawMarkers()
	),
	
	fn getCenterFromChildren parent =
	(
		local result = [0,0,0]
		
		for child in parent.children do
		(
			result += child.pos
		)
		
		result /= parent.children.count
	),
	
	fn drawPortalLinks portal =
	(
		gw.setTransform (Matrix3 1)
		
		gw.setColor #line (color 128 255 128)
		
		local textHpos = gw.hTransPoint (mapScreenToCP mouse.pos)
		
		if (classOf portal.LinkFirst) == GtaMloRoom then
		(
			local firstPos = portal.LinkFirst.pos
			
			if roomCenter then
			(
				firstPos = getCenterFromChildren portal.LinkFirst
			)
			
			gw.Polyline #(portal.pos,firstPos) false
			
			local midPoint = (portal.pos + firstPos) * 0.5
			
			local midDir = normalize (firstPos - portal.pos)
			
			local upDir = [0,0,1]
			local outNormal = normalize (cross midDir upDir)
			
			local arrowStart = (midPoint + (outNormal * 0.1)) - midDir * 0.25
			local arrowEnd = (midPoint - (outNormal * 0.1)) - midDir * 0.25
			
			gw.Polyline #(arrowStart,midPoint,arrowEnd) true
			
			local firstHpos = gw.hTransPoint (portal.pos + (normalize (firstPos - portal.pos )))
			
			gw.htext firstHpos ("First: " + portal.LinkFirst.name) color:white
			
			gw.hMarker firstHpos #diamond color:yellow
		)
		else
		(
			gw.setColor #line red
			local outerPos = portal.pos - (portal.dir * 2)
			
			gw.htext (gw.hTransPoint outerPos) ("First: ERROR") color:white
			gw.Polyline #(portal.pos,outerPos) false
			
			local midPoint = (portal.pos + outerPos) * 0.5
			
			local midDir = normalize (outerPos - portal.pos)
			
			local upDir = [0,0,1]
			local outNormal = normalize (cross midDir upDir)
			
			local arrowStart = (midPoint + (outNormal * 0.1)) - midDir * 0.25
			local arrowEnd = (midPoint - (outNormal * 0.1)) - midDir * 0.25
			
			gw.Polyline #(arrowStart,midPoint,arrowEnd) true
			
			gw.hMarker (gw.hTransPoint outerPos) #diamond color:yellow
		)
		
		if (classOf portal.LinkSecond) == GtaMloRoom then
		(
			local secondPos = portal.LinkSecond.pos
			
			if roomCenter then
			(
				secondPos = getCenterFromChildren portal.LinkSecond
			)
			
			gw.setColor #line (color 0 255 0) --blue --(color 255 255 0)
			
			gw.Polyline #(portal.pos,secondPos) false
			
			local midPoint = (portal.pos + secondPos) * 0.5
			
			local midDir = normalize (secondPos - portal.pos)
			
			local upDir = [0,0,1]
			local outNormal = normalize (cross midDir upDir)
			
			local arrowStart = (midPoint + (outNormal * 0.1)) - midDir * 0.25
			local arrowEnd = (midPoint - (outNormal * 0.1)) - midDir * 0.25
			
			gw.Polyline #(arrowStart,midPoint,arrowEnd) true
			
			local secondHpos = gw.hTransPoint (portal.pos + (normalize (secondPos - portal.pos )))
			
			gw.htext secondHpos ("Second: " + portal.LinkSecond.name) color:white
			
			gw.hMarker secondHpos #diamond color:yellow
		)
		else
		(
			local oneWay = getattr portal 1
			local MLOLink = getattr portal 2
			local mirror = getattr portal 6
			local text = "Second: Outside"
			
			gw.setColor #line orange
			
			if oneWay then
			(
				gw.setColor #line black
				text = "One Way"
			)
			if MLOLink then
			(
				gw.setColor #line (color 255 0 255)
				text = "MILO Link"
			)
			if mirror then
			(
				gw.setColor #line (color 0 255 255)
				text = "Mirror"
			)
			
			local outerPos = portal.pos + (portal.dir * 2)
			
			gw.Polyline #(portal.pos,outerPos) false
			gw.htext (gw.hTransPoint outerPos) text color:white
			
			local midPoint = (portal.pos + outerPos) * 0.5
			
			local midDir = normalize (outerPos - portal.pos)
			
			local upDir = [0,0,1]
			local outNormal = normalize (cross midDir upDir)
			
			local arrowStart = (midPoint + (outNormal * 0.1)) - midDir * 0.25
			local arrowEnd = (midPoint - (outNormal * 0.1)) - midDir * 0.25
			
			gw.Polyline #(arrowStart,midPoint,arrowEnd) true
			
			gw.hMarker (gw.hTransPoint outerPos) #diamond color:yellow
		)
		
		gw.enlargeUpdateRect #whole
		gw.updateScreen()
	),
	
	fn cb_drawLinks =
	(
		portalArray = for object in objects where (classOf object) == GtaMloPortal collect object
		
		for portal in portalArray do
		(
			drawPortalLinks portal
		)
	),
	
	fn drawFirstAndSecond portal links:false =
	(
		gw.setTransform (Matrix3 1)
		
		gw.hMarker (gw.hTransPoint (mapScreenToCP mouse.pos)) #plusSign color:yellow
		gw.setColor #line orange
		
		local textHpos = gw.hTransPoint (mapScreenToCP mouse.pos)
		
		if (classOf portal.LinkFirst) == GtaMloRoom then
		(
			local firstPos = portal.LinkFirst.pos
			
			if roomCenter then
			(
				firstPos = getCenterFromChildren portal.LinkFirst
			)
			
			gw.Polyline #(portal.pos,firstPos) false
			
			local midPoint = (portal.pos + firstPos) * 0.5
			
			local midDir = normalize (firstPos - portal.pos)
			
			local upDir = [0,0,1]
			local outNormal = normalize (cross midDir upDir)
			
			local arrowStart = (midPoint + (outNormal * 0.1)) - midDir * 0.25
			local arrowEnd = (midPoint - (outNormal * 0.1)) - midDir * 0.25
			
			gw.Polyline #(arrowStart,midPoint,arrowEnd) true
			
			local firstHpos = gw.hTransPoint (portal.pos + (normalize (firstPos - portal.pos )))
			
			gw.htext firstHpos ("First: " + portal.LinkFirst.name) color:white
			
			gw.hMarker textHpos #plusSign color:yellow
		)
		else
		(
			if portal.LinkFirst == undefined then
			(
				gw.htext textHpos ("First:") color:white
			)
			gw.setColor #line orange
			gw.Polyline #(portal.pos,(mapScreenToCP mouse.pos)) false
		)
		
		if (classOf portal.LinkSecond) == GtaMloRoom then
		(
			local secondPos = portal.LinkSecond.pos
			
			if roomCenter then
			(
				secondPos = getCenterFromChildren portal.LinkSecond
			)
			
			gw.setColor #line orange
			
			gw.Polyline #(portal.pos,secondPos) false
			
			local midPoint = (portal.pos + secondPos) * 0.5
			
			local midDir = normalize (secondPos - portal.pos)
			
			local upDir = [0,0,1]
			local outNormal = normalize (cross midDir upDir)
			
			local arrowStart = (midPoint + (outNormal * 0.1)) - midDir * 0.25
			local arrowEnd = (midPoint - (outNormal * 0.1)) - midDir * 0.25
			
			gw.Polyline #(arrowStart,midPoint,arrowEnd) true
			
			local secondHpos = gw.hTransPoint (portal.pos + (normalize (secondPos - portal.pos )))
				
			gw.htext secondHpos ("Second: " + portal.LinkSecond.name) color:white
			
			gw.hMarker textHpos #plusSign color:yellow
		)
		else
		(
			if (classOf portal.LinkFirst) == GtaMloRoom and portal.LinkSecond == undefined then
			(
				gw.htext textHpos ("Second:") color:white
			)
			gw.setColor #line orange
			gw.Polyline #(portal.pos,(mapScreenToCP mouse.pos)) false
		)
		
		gw.enlargeUpdateRect #whole
		gw.updateScreen()
	),
	
	fn cb_drawFirstAndSecond =
	(
		drawFirstAndSecond newPortal
	),
	
	fn pickPortalPoints =
	(
		max select none
		
		local okToContinue = true
		
		for i = 1 to 4 do
		(
			local newPoint
			
			if i == 1 then
			(
				newPoint = pickPoint snap:#3D
			)
			else
			(
				newPoint = pickPoint snap:#3D rubberBand:(pointArray[pointArray.count])
			)
			
			if newPoint == undefined or newPoint == #rightClick then
			(
				okToContinue = false
				exit
			)
			else
			(
				append pointArray newPoint
			)
		)
		okToContinue
	),
	
	mapped fn findMinMax pos &minimum &maximum =
	(
		if pos.x > maximum.x then maximum.x = pos.x
		if pos.y > maximum.y then maximum.y = pos.y
		if pos.z > maximum.z then maximum.z = pos.z
		
		if pos.x < minimum.x then minimum.x = pos.x
		if pos.y < minimum.y then minimum.y = pos.y
		if pos.z < minimum.z then minimum.z = pos.z
	),
	
	fn filterMILORoom object =
	(
		(getattrClass object) == "Gta MloRoom"
	),
	
	fn createPortal =
	(
		local center = [0,0,0]
		local minimum = [99999999999,99999999999,99999999999]
		local maximum = [-99999999999,-99999999999,-99999999999]
		
		findMinMax pointArray &minimum &maximum
		center = minimum + ((maximum - minimum) * 0.5)
		
		local averageNormal = [0,0,0]
		local longestEdgeLength = 0
		local longestEdgeDirection
		
		for i = 1 to pointArray.count do
		(
			local prev = pointArray[((mod (i + 2) pointArray.count) + 1)]
			local next = pointArray[((mod (i) pointArray.count) + 1)]
			local mid = pointArray[i]
			local prevToMid = mid - prev
			local prevToMidLength = length prevToMid
			local prevToMidDirection = prevToMid / prevToMidLength
			
			normal = cross (normalize (mid - next)) prevToMidDirection
			normal = normalize normal
			
			averageNormal += normal
			
			local edgeLength = prevToMidLength
			if edgeLength > longestEdgeLength then
			(
				longestEdgeLength = edgeLength
				longestEdgeDirection = prevToMidDirection
			)
		)
		
		averageNormal /= pointArray.count
		
		local rightVector = longestEdgeDirection --normalize( cross averageNormal refVector )
		local upVector = cross rightVector averageNormal
		
-- 		local spline = SplineShape pos:center wireColor:red
-- 		addNewSpline spline
-- 		addKnot spline 1 #corner #line center
-- 		addKnot spline 1 #corner #line (center + rightVector)
-- 		
-- 		local spline = SplineShape pos:center wireColor:blue
-- 		addNewSpline spline
-- 		addKnot spline 1 #corner #line center
-- 		addKnot spline 1 #corner #line (center + upVector)
		
		local newMatrix = (matrix3 rightVector upVector -averageNormal center)
		local scaleBy = [1,1,1] / newMatrix.scalePart
		
		newPortal = GtaMloPortal()
		newPortal.name = uniqueName PortalTextBox.text
		newPortal.transform = newMatrix
		newPortal.scale *= scaleBy
		newPortal.parent = findMILO()
		
		local worldToPortal = inverse newMatrix
		
		local portalWidth = 0;
		local portalLength = 0;
		
		for i = 1 to pointArray.count do
		(
			local pointInPortalSpace = pointArray[i] * worldToPortal
			local twoDistX = (abs pointInPortalSpace.x) * 2.0;
			local twoDistY = (abs pointInPortalSpace.y) * 2.0;
			
			if (portalWidth  < twoDistX) then portalWidth  = twoDistX
			if (portalLength < twoDistY) then portalLength = twoDistY
		)
		
		local decimal = (decimalConverterClass.Convert PortalPaddingNumeric "Value")
		
		newPortal.grid.length = portalLength + decimal
		newPortal.grid.width = portalWidth + decimal
		
		local okToContinue = queryBox "Select first and second MILO Rooms?" title:"Query..."
		
		if okToContinue then
		(
			for room in MILORoomArray do
			(
				if (isValidNode room) then
				(
					room.isHidden = false
				)
			)
			
			redrawTimer.enabled = true
			
			registerRedrawViewsCallback cb_drawFirstAndSecond
			
			drawCreation = true
			
			newPortal.LinkFirst = pickObject count:1 filter:filterMILORoom select:true
			sleep 0.025
			
			newPortal.LinkSecond = pickObject count:1 filter:filterMILORoom select:true
			sleep 0.025
			
			drawCreation = false
			
			unregisterRedrawViewsCallback cb_drawFirstAndSecond
			
			redrawTimer.enabled = false
		)
		
		if PortalTraceCheckBox.checked then
		(
			select newPortal
		)
		
		portalArray = for object in objects where (classOf object) == GtaMloPortal collect object
	),
	
	mapped fn hideShowBy object bool class:undefined rsClass:undefined prefix:undefined postfix:undefined shell:false geom:false props:false lod:false =
	(
		if class != undefined then
		(
			if (classOf object) == class then object.isHidden = bool
		)
		
		if rsClass != undefined then
		(
			if (getAttrClass object) == rsClass then object.isHidden = bool
		)
		
		if prefix != undefined then
		(
			local match = matchPattern object.name pattern:(prefix + "*")
			
			if match then object.isHidden = bool
		)
		
		if postfix != undefined then
		(
			local match = matchPattern object.name pattern:("*" + postfix)
			
			if match then object.isHidden = bool
		)
		
		if shell then
		(
			local matchShell = matchPattern object.name pattern:"*_shell*"
			local classMatch = getattrclass object == "Gta Object" 
			
			if matchShell and classMatch then
			(
				object.isHidden = bool
			)
		)
		
		if geom then
		(
			local matchProxy = matchPattern object.name pattern:"*_milo_"
			local matchShell = matchPattern object.name pattern:"*_shell*"
			local matchLOD = matchPattern object.name pattern:"*_lod"
			local matchSLOD = matchPattern object.name pattern:"*_slod"
			local xRef = classOf object == XrefObject
			
			if (getAttrClass object) == "Gta Object" and not matchProxy and not matchShell and not matchLOD and not matchSLOD and not xRef then
			(
				object.isHidden = bool
			)
		)
		
		if props then
		(
			local xRef = classOf object == XrefObject
			
			if xRef then
			(
				object.isHidden = bool
			)
		)
		
		if lod then
		(
			local matchLOD = matchPattern object.name pattern:"*_lod"
			local matchSLOD = matchPattern object.name pattern:"*_slod"
			
			if matchLOD or matchSLOD then
			(
				object.isHidden = bool
			)
		)
	),
	
	mapped fn switchCheckState control state:undefined =
	(
		case state of
		(
			true:control.checked = state
			false:control.checked = state
			undefined:control.checked = not control.checked
		)
	),
	
	mapped fn gatherBy object &array class:undefined rsClass:undefined prefix:undefined postfix:undefined =
	(
		if class != undefined then
		(
			if (classOf object) == class then
			(
				append array object
			)
		)
		
		if rsClass != undefined then
		(
			if (getAttrClass object) == rsClass then append array object
		)
		
		if prefix != undefined then
		(
			local match = matchPattern object.name pattern:(prefix + "*")
			
			if match then append array object
		)
		
		if postfix != undefined then
		(
			local match = matchPattern object.name pattern:("*" + postfix)
			local classMatch = getattrclass object == "Gta Object" 
			
			if match and classMatch then append array object
		)
	),
	
	fn getControlByName name array =
	(
		local result = undefined
		
		for item in array do
		(
			if item.name == name then result = item
		)
		
		result
	),
	
	mapped fn displayRoomObjects object room =
	(
		local childIndex = findItem room.children object
		local selectedIndex = findItem objectSelection object
		
		if object != room and childIndex == 0 and selectedIndex == 0 then
		(
			object.isHidden = true
		)
		else
		(
			object.isHidden = false
		)
	),
	
	fn selectListViewItem index =
	(
		for i = 0 to modifyListView.Items.Count - 1 do
		(
			local item = modifyListView.Items.Item[i]
			
			if i == (index - 1) then
			(
				item.Selected = true
			)
			else
			(
				item.Selected = false
			)
		)
	),
	
	fn checkClass object =
	(
		local result = (classOf object) == editable_mesh or (classOf object) == editable_poly
		
		result
	),
	
	fn checkSelection =
	(
		local result = true
		
		for object in objectSelection do
		(
			local matchShell = matchPattern object.name pattern:"*_shell"
			local matchProxy = matchPattern object.name pattern:"*_milo_"
			
			case lastClass of
			(
				default:print lastClass
				Gta_MILO:
				(
					if matchProxy or not matchShell and (classOf object) != GtaMloRoom and (classOf object) != GtaMloPortal then
					(
						result = false
					)
				)
				GtaMloRoom:
				(
					if matchProxy or matchShell then
					(
						result = false
					)
					if (getAttrClass object) != "Gta Object" and (classOf object) != Col_Mesh then
					(
						result = false
					)
				)
				GtaMloPortal:
				(
					result = true
				)
			)
		)
		
		result
	),
	
	fn setupUI =
	(
		if (checkSelection()) then
		(
			case lastClass of
			(
				default:print lastClass
				Gta_MILO:
				(
					MILOTypeAssignButton.enabled = true
					
					MILOTypeStatusLabel.Text = toUpper "Selection : Valid"
				)
				GtaMloRoom:
				(
					roomTypeClosestButton.enabled = true
					roomTypeAssignButton.enabled = true
					roomTypeCollisionButton.enabled = true
					
					roomTypeStatusLabel.Text = toUpper "Selection : Valid"
				)
				GtaMloPortal:
				(
				)
			)
		)
		else
		(
			case lastClass of
			(
				default:print lastClass
				Gta_MILO:
				(
					MILOTypeAssignButton.enabled = false
					
					MILOTypeStatusLabel.Text = toUpper "Selection : Invalid Object\s Selected"
				)
				GtaMloRoom:
				(
					roomTypeClosestButton.enabled = false
					roomTypeAssignButton.enabled = false
					roomTypeCollisionButton.enabled = false
					
					roomTypeStatusLabel.Text = toUpper "Selection : Invalid Object\s Selected"
				)
				GtaMloPortal:
				(
				)
			)
		)
		
		if objectSelection.count == 0 then
		(
			case lastClass of
			(
				default:print lastClass
				Gta_MILO:
				(
					MILOTypeAssignButton.enabled = false
					
					MILOTypeStatusLabel.Text = toUpper "Selection : None"
				)
				GtaMloRoom:
				(
					roomTypeClosestButton.enabled = false
					roomTypeAssignButton.enabled = false
					roomTypeCollisionButton.enabled = false
					
					roomTypeStatusLabel.Text = toUpper "Selection : None"
				)
				GtaMloPortal:
				(
					
				)
			)
		)
	),
	
	fn cb_RSL_MILOOpsSelectionChanged =
	(
		objectSelection = selection as array
		MILOArray =  for object in objects where (classOf object) == Gta_MILO collect object
		MILORoomArray = for object in objects where (classOf object) == GtaMloRoom collect object
		
		setupUI()
	),
	
	fn findClosestRoom =
	(
		local center = selection.center
		local nearDistance = 9999999
		local nearest
		
		for object in objects do
		(
			local currentDistance = (distance object.pos center)
			local parent = object.parent
			
			if currentDistance < nearDistance and (classOf parent) == GtaMloRoom then
			(
				nearDistance = currentDistance
				nearest = parent
			)
		)
		
		local index = findItem MILORoomArray nearest
		
		selectListViewItem index
		
		if index != 0 then
		(
			displayRoomObjects objects modifyListView.SelectedItems.Item[0].Tag.Value
			
			setupUI()
		)
		else
		(
			roomTypeClosestButton.enabled = false
			roomTypeAssignButton.enabled = false
			roomTypeCollisionButton.enabled = false
		)
	),
	
	fn IsMaterialIDUnequeToObject IDs SelObj=
	(
		ObjectList = refs.dependentnodes SelObj.Mat
		local SharedIDs=#()
			
		for ObjectItem in ObjectList do
		(
			if classof ObjectItem == col_mesh then
			(
				if ObjectItem != SelObj then
				(
					--ToggleMeshToCollision ObjectItem
					col2mesh ObjectItem
					Faces = ObjectItem.Faces
					for I = 1 to (Faces.count) do
					(
						for ID in IDs do
						(
							if (getFaceMatID ObjectItem I) == ID then
							(
								appendIfUnique SharedIDs ID
							)
						)
					)
				)
				else
				(
					messageBox "You have objects with this mateiral assigned that are not Colision Meshes, They may need converting back to Col_Mesh"
				)
				mesh2Col ObjectItem
				--ToggleMeshToCollision ObjectItem
			)
		)
		SharedIDs
	),

	-- Gets the Materil IDs used on the object

	fn GetMaterialsOnFaceSelection ObjectMaterial SelObj = 
	(
		SelectedFaces = SelObj.Faces 
		local MatIDsInSelection=#()
		
		for I = 1 to (SelectedFaces.count) do
		(	
			appendIfUnique MatIDsInSelection (getFaceMatID SelObj I)
		)	
		MatIDsInSelection
	),

	-- To set all faces of one ID to another ID - CurrentID is the Id that you want to change from and NewID is the ID you want to Change to
	-- Must be in face mode

	fn ChangeCurrentID SelObj CurrentID NewID =
	(
		col2mesh SelObj
		for I = 1 to (SelObj.Faces.count) do
		(
			if (getFaceMatID SelObj I) == CurrentID then
			(
				setFaceMatID SelObj I NewID
			)
		)
	),

	-- Main Function

	fn MatCheck SelObj MiloRoom =
	(
		MaterialClass = (classof SelObj.material) 
		
		if classof SelObj == Col_mesh then
		(
			col2mesh SelObj
		)
				
		if MaterialClass == Multimaterial then
		(
			local UsedMatIDs
			local SharedMatIDs
					
			ObjectMaterial = SelObj.material
			UsedMatIDs = GetMaterialsOnFaceSelection ObjectMaterial SelObj
			SharedMatIDs = IsMaterialIDUnequeToObject UsedMatIDs SelObj
			
			UsedMatIDs = sort(UsedMatIDs)
			
			print "+++++++++++++++++++++++++++++++"
			print "Used Material ID Numbers"
			print UsedMatIDs
			print "+++++++++++++++++++++++++++++++"
			print "Shared Material ID Numbers"
			print SharedMatIDs
			print "+++++++++++++++++++++++++++++++"
			
			CurrentIDCount = (SelObj.material.count)
		
			for ID in UsedMatIDs do
			(
				local SubMaterial = ObjectMaterial[ID]
				local NotUnequeID = false
				
				print "_+_+_++_+_+_+_+_+_+_+_+_+"
				print ID
				print "_+_+_++_+_+_+_+_+_+_+_+_+"
				
				--- To find if the current ID from UsedMatIDs is used only on this object.
				if (findItem SharedMatIDs ID) != 0 then
				(
					NotUnequeID = true
				)
				
				-- If its a RexBoundMtl then set the Milo Room. If the ID is not uneique to this object it will create a new material with a new ID
				if (classof SubMaterial) == RexBoundMtl then
				(
					print "====== Valid RexBound Material ======"
					print ("Setting " + SubMaterial.name + " to Milo Room " + MiloRoom.name)
					print "=============================="
					
					if NotUnequeID == true then
					(
						CopyMat = copy SubMaterial
						ObjectMaterial.count = (CurrentIDCount + 1)
						ObjectMaterial[(CurrentIDCount + 1)] = CopyMat
						RexSetRoomNode ObjectMaterial[(CurrentIDCount + 1)] MiloRoom
						ChangeCurrentID SelObj ID (CurrentIDCount + 1)
						CurrentIDCount += 1
					)
					else
					(
						RexSetRoomNode SubMaterial MiloRoom
					)
				)
				-- If its a valid material type as part of a Multisub object but is not a RexBoundMtl then it will offer the optiont to convert it over.
				else if (classof SubMaterial) != UndefinedClass and (classof SubMaterial) != RexBoundMtl then
				(
					print "====== Non Rex Bound ======"
					print ObjectMaterial[ID]
					print "========================"
					
					if queryBox ("This is a valid Material but is not a RexBoundMtl and is assigned to a collision Object.\n" + (ObjectMaterial[ID] as string) + "\nDo you Want to convert it to a RexBoundMtl and set the Milo Room?") beep:false then
					(
						print ("Converting " + (SubMaterial as string) + " To RexBoundMtl and setting Room " + (MiloRoom as string))
						
						if NotUnequeID == true then
						(
							CopyMat = copy SubMaterial
							ObjectMaterial.count = (CurrentIDCount + 1)
							ObjectMaterial[(CurrentIDCount + 1)] = CopyMat
							NewSubMaterial = (ObjectMaterial[(CurrentIDCount + 1)] = RexBoundMtl())
							RexSetRoomNode NewSubMaterial MiloRoom
							ChangeCurrentID SelObj ID (CurrentIDCount + 1)
							CurrentIDCount += 1	
						)
						else
						(
							NewSubMaterial = (ObjectMaterial[ID] = RexBoundMtl())
							RexSetRoomNode NewSubMaterial MiloRoom
						)
					)
				)
				-- An ID is on the object but has returned an unset material slot. Will offer to add a RexBoundMtl object into the empty slot
				else if (classof SubMaterial) == UndefinedClass then
				(
					print "====== Unnasigned Material Type ======"
					print ObjectMaterial[ID]
					print "================================"
					
					if queryBox ("This is not a valid ID but is assigned to a collision Object.\n" + (ObjectMaterial[ID] as string) + "\nDo you Want to Create a RexBoundMtl and set the Milo Room?") beep:false then
					(
						print ("Converting " + (SubMaterial as string) + " To RexBoundMtl and setting Room " + (MiloRoom as string))
							
						if NotUnequeID == true then
						(
							print "NON UNEQIE MAT"
							CopyMat = copy SubMaterial
							ObjectMaterial.count = (CurrentIDCount + 1)
							ObjectMaterial[(CurrentIDCount + 1)] = CopyMat
							NewSubMaterial = (ObjectMaterial[(CurrentIDCount + 1)] = RexBoundMtl())
							RexSetRoomNode NewSubMaterial MiloRoom
							ChangeCurrentID SelObj ID (CurrentIDCount + 1)
							CurrentIDCount += 1	
						)
						else
						(
							print "UNEQIE MAT"
							if ID > CurrentIDCount then
							(
								ObjectMaterial.count = (CurrentIDCount + 1)
								NewSubMaterial = (ObjectMaterial[(CurrentIDCount + 1)] = RexBoundMtl())
								RexSetRoomNode NewSubMaterial MiloRoom
								ChangeCurrentID SelObj ID (CurrentIDCount + 1)
								CurrentIDCount += 1
							)
							else
							(
								NewSubMaterial = (ObjectMaterial[ID] = RexBoundMtl())
								RexSetRoomNode NewSubMaterial MiloRoom
								CurrentIDCount += 1
							)
						)
					)
				)
			)
		)
		-- No Material has been found on this object for that ID, Will add a Muitli sub object material and then set ID 1 to a  RexBoundMtl.
		else if MaterialClass == UndefinedClass then
		(
			print  "Add Material and run material setup"
			if queryBox ("There is no Sub Object Material Applyed to this object.\n" + (SelObj.name as string) + "\nDo you want to create one?") beep:false then
			(
				SelObj.mat = Multimaterial()
				SelObj.mat.count = 1
				NewSubMaterial = SelObj.mat[1] = RexBoundMtl()
				RexSetRoomNode NewSubMaterial MiloRoom
				
				MatCheck SelObj MiloRoom
				
			)
		)
		
		mesh2col SelObj
	),
	
	fn recurseChildren object proxy count maximum &attachArray =
	(
		for child in object.children do
		(
			local class = classOf child
			
			case class of
			(
				default:recurseChildren child proxy count maximum &attachArray
				editable_mesh:
				(
					local addToPreview = true
					
					if getattrclass child == "Gta Object" then
					(
						idxMiloPreview = GetAttrIndex "Gta Object" "Milo Preview"
						addToPreview = GetAttr child idxMiloPreview
					)
					
					if addToPreview and count < maximum then
					(
						local newMesh = convertToMesh (copy child)
						newMesh.material = undefined
						
						append attachArray newMesh
						count += 1
					)
				)
				Editable_Poly:
				(
					local addToPreview = true
					
					if getattrclass child == "Gta Object" then
					(
						idxMiloPreview = GetAttrIndex "Gta Object" "Milo Preview"
						addToPreview = GetAttr child idxMiloPreview
					)
					
					if addToPreview and count < maximum then
					(
						local newMesh = convertToMesh (copy child)
						newMesh.material = undefined
						
						append attachArray newMesh
						count += 1
					)
				)
				GtaMloPortal:
				(
					newMarker = plane() 
					newMarker.length = 0.1
					newMarker.width = 0.1
					newMarker.lengthsegs = 2
					newMarker.widthsegs = 2
					convertToMesh newMarker
					newMarker.transform = child.transform
					
					append attachArray newMarker
				)
			)
		)
	),
	
	mapped fn attachToProxy object proxy =
	(
		resetXform object
		attach proxy object
	),
	
	fn generateProxy MILO =
	(
		local objectCount = 0
		local maximumCount = 400
		
		local oldProxy = getNodeByName (MILO.name + "_milo_") exact:true
		
		if oldProxy != undefined then
		(
			delete oldProxy
		)
		
		local newProxy = Editable_Mesh()
		newProxy.transform = MILO.transform
		newProxy.name = (MILO.name + "_milo_")
		newProxy.backFaceCull = true
		
		local IPLindex = getattrindex "Gta Object" "Dont Add To IPL"
		local exportIndex = getattrindex "Gta Object" "Dont Export"
		
		setAttr newProxy IPLindex true
		setAttr newProxy exportIndex true
		
		local attachArray = #()
		
		local currentMode = getCommandPanelTaskMode()
		setCommandPanelTaskMode #utility
		
		recurseChildren MILO newProxy objectCount maximumCount &attachArray
		attachToProxy attachArray newProxy
		
		mesh2milo newProxy
		
		setCommandPanelTaskMode currentMode
		
		select newProxy
	),
	
	mapped fn resetMILOTransform MILO =
	(
		local newTransform = transMatrix  [0,0,0]
		local childArray = for child in MILO.children collect child
		
		for child in childArray do
		(
			child.parent = undefined
		)
		
		MILO.transform = newTransform
		
		for child in childArray do
		(
			child.parent = MILO
		)
	),
	
	fn asssignLODs milo =
	(
		local LODArray = #()
		local SLODArray = #()
		
		for object in objects do
		(
			if (matchPattern object.name pattern:"*_LOD") then append LODArray object
			if (matchPattern object.name pattern:"*_SLOD") then append SLODArray object
		)
		
		if LODArray.count == 1 then
		(
			RsSceneLink.RemoveContainer LinkType_LOD milo
			RsSceneLink.AddContainer LinkType_LOD milo
			RsSceneLink.SetParent LinkType_LOD milo LODArray[1]
			
			if SLODArray.count == 1 then
			(
				RsSceneLink.RemoveContainer LinkType_LOD LODArray[1]
				RsSceneLink.AddContainer LinkType_LOD LODArray[1]
				RsSceneLink.SetParent LinkType_LOD LODArray[1] SLODArray[1]
				
				messageBox "LOD and SUPER LOD objects assigned." title:"Complete..."
			)
			else
			(
				if SLODArray.count > 1 then
				(
					messageBox "Too many SUPER LOD objects in the interior file. Only one can be assigned to the LOD." title:"Error..."
					
					select SLODArray
				)
				else
				(
					messageBox "LOD assigned but no SUPER LOD objects found." title:"Warning..."
				)
			)
		)
		else
		(
			if LODArray.count > 1 then
			(
				messageBox "Too many LOD objects in the interior file. Only one can be assigned to the MILO." title:"Error..."
				
				select LODArray
			)
			else
			(
				messageBox "No LOD objects found. Nothing has been assigned." title:"Warning..."
			)
		)
	),
	
	fn gatherChildren object &array =
	(
		for child in object.children do
		(
			append array child
			
			gatherChildren child &array 
		)
	),
	
	
	
	
	
	
	
	
	
	
	
	
	fn dispatchHideByChecked s e =
	(
		init_RSL_MILOOps.hideByChecked s e
	),
	
	fn hideByChecked s e =
	(
		local objectArray = objects as array
		
		case s.name of
		(
			default:print s.name
			"hideMILO":
			(
				MILOhide = s.checked
				hideShowBy objectArray s.Checked class:Gta_MILO
			)
			"hideRooms":
			(
				roomHide = s.checked
				hideShowBy objectArray s.Checked class:GtaMloRoom
			)
			"hidePortals":
			(
				portalHide = s.checked
				hideShowBy objectArray s.Checked class:GtaMloPortal
			)
			"hideProxy":
			(
				proxyHide = s.checked
				hideShowBy objectArray s.Checked postfix:"_milo_"
			)
			"hideShells":
			(
				shellHide = s.checked
				hideShowBy objectArray s.Checked shell:true
			)
			"hideGeometry":
			(
				geomHide = s.checked
				hideShowBy objectArray s.Checked geom:true
			)
			"hideProps":
			(
				propsHide = s.checked
				hideShowBy objectArray s.Checked props:true
			)
			"hideLODs":
			(
				propsHide = s.checked
				hideShowBy objectArray s.Checked lod:true
			)
			"hideCollision":
			(
				collHide = s.checked
				hideShowBy objectArray s.Checked rsClass:"Gta Collision"
			)
		)
	),
	
	fn dispatchHideButtonClick s e =
	(
		init_RSL_MILOOps.hideButtonClick s e
	),
	
	fn hideButtonClick s e =
	(
		case s.name of
		(
			default:print s.name
			"allButton":switchCheckState hideControlArray state:true
			"noneButton":switchCheckState hideControlArray state:false
			"invertButton":switchCheckState hideControlArray
		)
	),
	
	fn dispatchSelectButtonClick s e =
	(
		init_RSL_MILOOps.selectButtonClick s e
	),
	
	fn selectButtonClick s e =
	(
		local objectArray = objects as array
		local selectionArray = #()
		
		case s.name of
		(
			default:print s.name
			"selectMILOButton":gatherBy objectArray selectionArray class:Gta_MILO
			"selectMILORoomsButton":
			(
				gatherBy objectArray selectionArray class:GtaMloRoom
				
				if selectRoomChildren.Checked then
				(
					local childArray = #()
					
					for object in selectionArray do
					(
						for child in object.children do
						(
							append childArray child
						)
					)
					
					selectionArray += childArray
				)
			)
			"selectPortalsButton":gatherBy objectArray selectionArray class:GtaMloPortal
			"selectProxyButton":gatherBy objectArray selectionArray postfix:"_milo_"
			"selectShellsButton":gatherBy objectArray selectionArray postfix:"_shell"
		)
		
		if selectClear.Checked then
		(
			select selectionArray
		)
		else
		(
			select ((selection as array) + selectionArray)
		)
	),
	
	fn dispatchDisplayPropsChecked s e =
	(
		init_RSL_MILOOps.displayPropsChecked s e
	),
	
	fn displayPropsChecked s e =
	(
		displayPortalLinks = s.Checked
		
		case s.name of
		(
			default:print s.name
			"displayPropsDrawPortalLinks":
			(
				if s.Checked then
				(
					registerRedrawViewsCallback cb_drawLinks
					completeRedraw()
				)
				else
				(
					unRegisterRedrawViewsCallback cb_drawLinks
					completeRedraw()
				)
			)
			"displayPropsAverageCenter":
			(
				roomCenter = s.Checked
				completeRedraw()
			)
		)
	),
	
	fn displayControls =
	(
		displayTableLayout = dotNetObject "TableLayoutPanel"
		displayTableLayout.ColumnCount = 1
		displayTableLayout.RowCount = 3
		displayTableLayout.Dock = dockStyle.Fill
		displayTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		displayTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 238)
		displayTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 146)
		displayTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 100)
		displayTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		displayTableLayout.AutoSize = true
		
		hideTableLayout = dotNetObject "TableLayoutPanel"
		hideTableLayout.ColumnCount = 2
		hideTableLayout.RowCount = 9
		hideTableLayout.Dock = dockStyle.Fill
		hideTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		hideTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 80)
		hideTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 60)
		hideTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		hideTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		hideTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		hideTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		hideTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		hideTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		hideTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		hideTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		hideTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		hideTableLayout.AutoSize = true
		
		hideMILO = dotNetObject "CheckBox"
		hideMILO.name = "hideMILO"
		hideMILO.text = toUpper "MILO"
		hideMILO.Font = FontSmall
		hideMILO.Dock = dockStyle.Fill
		hideMILO.FlatAppearance.MouseOverBackColor = mouseOverColour
		hideMILO.FlatAppearance.CheckedBackColor = warningColour
		hideMILO.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler hideMILO "CheckedChanged" dispatchHideByChecked
		
		hideRooms = dotNetObject "CheckBox"
		hideRooms.name = "hideRooms"
		hideRooms.text = toUpper "MILO Rooms"
		hideRooms.Font = FontSmall
		hideRooms.Dock = dockStyle.Fill
		hideRooms.FlatAppearance.MouseOverBackColor = mouseOverColour
		hideRooms.FlatAppearance.CheckedBackColor = warningColour
		hideRooms.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler hideRooms "CheckedChanged" dispatchHideByChecked
		
		hidePortals = dotNetObject "CheckBox"
		hidePortals.name = "hidePortals"
		hidePortals.text = toUpper "Portals"
		hidePortals.Font = FontSmall
		hidePortals.Dock = dockStyle.Fill
		hidePortals.FlatAppearance.MouseOverBackColor = mouseOverColour
		hidePortals.FlatAppearance.CheckedBackColor = warningColour
		hidePortals.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler hidePortals "CheckedChanged" dispatchHideByChecked
		
		hideProxy = dotNetObject "CheckBox"
		hideProxy.name = "hideProxy"
		hideProxy.text = toUpper "Proxy"
		hideProxy.Font = FontSmall
		hideProxy.Dock = dockStyle.Fill
		hideProxy.FlatAppearance.MouseOverBackColor = mouseOverColour
		hideProxy.FlatAppearance.CheckedBackColor = warningColour
		hideProxy.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler hideProxy "CheckedChanged" dispatchHideByChecked
		
		hideShells = dotNetObject "CheckBox"
		hideShells.name = "hideShells"
		hideShells.text = toUpper "Shells"
		hideShells.Font = FontSmall
		hideShells.Dock = dockStyle.Fill
		hideShells.FlatAppearance.MouseOverBackColor = mouseOverColour
		hideShells.FlatAppearance.CheckedBackColor = warningColour
		hideShells.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler hideShells "CheckedChanged" dispatchHideByChecked
		
		hideGeometry = dotNetObject "CheckBox"
		hideGeometry.name = "hideGeometry"
		hideGeometry.text = toUpper "Geometry"
		hideGeometry.Font = FontSmall
		hideGeometry.Dock = dockStyle.Fill
		hideGeometry.FlatAppearance.MouseOverBackColor = mouseOverColour
		hideGeometry.FlatAppearance.CheckedBackColor = warningColour
		hideGeometry.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler hideGeometry "CheckedChanged" dispatchHideByChecked
		
		hideProps = dotNetObject "CheckBox"
		hideProps.name = "hideProps"
		hideProps.text = toUpper "Props"
		hideProps.Font = FontSmall
		hideProps.Dock = dockStyle.Fill
		hideProps.FlatAppearance.MouseOverBackColor = mouseOverColour
		hideProps.FlatAppearance.CheckedBackColor = warningColour
		hideProps.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler hideProps "CheckedChanged" dispatchHideByChecked
		
		hideLODs
		hideLODs = dotNetObject "CheckBox"
		hideLODs.name = "hideLODs"
		hideLODs.text = toUpper "LODs"
		hideLODs.Font = FontSmall
		hideLODs.Dock = dockStyle.Fill
		hideLODs.FlatAppearance.MouseOverBackColor = mouseOverColour
		hideLODs.FlatAppearance.CheckedBackColor = warningColour
		hideLODs.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler hideLODs "CheckedChanged" dispatchHideByChecked
		
		hideCollision = dotNetObject "CheckBox"
		hideCollision.name = "hideCollision"
		hideCollision.text = toUpper "Collision"
		hideCollision.Font = FontSmall
		hideCollision.Dock = dockStyle.Fill
		hideCollision.FlatAppearance.MouseOverBackColor = mouseOverColour
		hideCollision.FlatAppearance.CheckedBackColor = warningColour
		hideCollision.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler hideCollision "CheckedChanged" dispatchHideByChecked
		
		hideControlArray = #(hideMILO,hideRooms,hidePortals,hideProxy,hideShells,hideGeometry,hideProps,hideLODs,hideCollision)
		
		hideMILO.Checked = MILOhide
		hideRooms.Checked = roomHide
		hidePortals.Checked = portalHide
		hideProxy.Checked = proxyHide
		hideShells.Checked = shellHide
		hideGeometry.Checked = geomHide
		hideProps.Checked = propsHide
		hideLODs.Checked = LODsHide
		hideCollision.Checked = collHide
		
		allButton = dotNetObject "Button"
		allButton.name = "allButton"
		allButton.Font = FontSmall
		allButton.Text = toUpper "All"
		allButton.BackColor = controlColour
		allButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		allButton.FlatAppearance.CheckedBackColor = warningColour
		allButton.Dock = dockStyle.fill
		allButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		allButton.AutoSize = true
		allButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler allButton "Click" dispatchHideButtonClick
		
		noneButton = dotNetObject "Button"
		noneButton.name = "noneButton"
		noneButton.Font = FontSmall
		noneButton.Text = toUpper "None"
		noneButton.BackColor = controlColour
		noneButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		noneButton.FlatAppearance.CheckedBackColor = warningColour
		noneButton.Dock = dockStyle.fill
		noneButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		noneButton.AutoSize = true
		noneButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler noneButton "Click" dispatchHideButtonClick
		
		invertButton = dotNetObject "Button"
		invertButton.name = "invertButton"
		invertButton.Font = FontSmall
		invertButton.Text = toUpper "Invert"
		invertButton.BackColor = controlColour
		invertButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		invertButton.FlatAppearance.CheckedBackColor = warningColour
		invertButton.Dock = dockStyle.fill
		invertButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		invertButton.AutoSize = true
		invertButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler invertButton "Click" dispatchHideButtonClick
		
		hideTableLayout.Controls.Add hideMILO 0 0
		hideTableLayout.Controls.Add hideRooms 0 1
		hideTableLayout.Controls.Add hidePortals 0 2
		hideTableLayout.Controls.Add hideProxy 0 3
		hideTableLayout.Controls.Add hideShells 0 4
		hideTableLayout.Controls.Add hideGeometry 0 5
		hideTableLayout.Controls.Add hideProps 0 6
		hideTableLayout.Controls.Add hideLODs 0 7
		hideTableLayout.Controls.Add hideCollision 0 8
		hideTableLayout.Controls.Add allButton 1 0
		hideTableLayout.Controls.Add noneButton 1 1
		hideTableLayout.Controls.Add invertButton 1 2
		
		hideGroup = dotNetObject "GroupBox"
		hideGroup.Text = "Hide By Category"
		hideGroup.Dock = dockStyle.Fill
		hideGroup.AutoSize = true
		hideGroup.Controls.Add hideTableLayout
		
		selectTableLayout = dotNetObject "TableLayoutPanel"
		selectTableLayout.ColumnCount = 2
		selectTableLayout.RowCount = 6
		selectTableLayout.Dock = dockStyle.Fill
		selectTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		selectTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 80)
		selectTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 60)
		selectTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		selectTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		selectTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		selectTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		selectTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		selectTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		selectTableLayout.AutoSize = true
		
		selectMILOButton = dotNetObject "Button"
		selectMILOButton.name = "selectMILOButton"
		selectMILOButton.Font = FontSmall
		selectMILOButton.Text = toUpper "MILO"
		selectMILOButton.BackColor = controlColour
		selectMILOButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		selectMILOButton.FlatAppearance.CheckedBackColor = warningColour
		selectMILOButton.Dock = dockStyle.fill
		selectMILOButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		selectMILOButton.AutoSize = true
		selectMILOButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler selectMILOButton "Click" dispatchSelectButtonClick
		
		selectMILORoomsButton = dotNetObject "Button"
		selectMILORoomsButton.name = "selectMILORoomsButton"
		selectMILORoomsButton.Font = FontSmall
		selectMILORoomsButton.Text = toUpper "MILO Rooms"
		selectMILORoomsButton.BackColor = controlColour
		selectMILORoomsButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		selectMILORoomsButton.FlatAppearance.CheckedBackColor = warningColour
		selectMILORoomsButton.Dock = dockStyle.fill
		selectMILORoomsButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		selectMILORoomsButton.AutoSize = true
		selectMILORoomsButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler selectMILORoomsButton "Click" dispatchSelectButtonClick
		
		selectPortalsButton = dotNetObject "Button"
		selectPortalsButton.name = "selectPortalsButton"
		selectPortalsButton.Font = FontSmall
		selectPortalsButton.Text = toUpper "Portals"
		selectPortalsButton.BackColor = controlColour
		selectPortalsButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		selectPortalsButton.FlatAppearance.CheckedBackColor = warningColour
		selectPortalsButton.Dock = dockStyle.fill
		selectPortalsButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		selectPortalsButton.AutoSize = true
		selectPortalsButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler selectPortalsButton "Click" dispatchSelectButtonClick
		
		selectProxyButton = dotNetObject "Button"
		selectProxyButton.name = "selectProxyButton"
		selectProxyButton.Font = FontSmall
		selectProxyButton.Text = toUpper "Proxy"
		selectProxyButton.BackColor = controlColour
		selectProxyButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		selectProxyButton.FlatAppearance.CheckedBackColor = warningColour
		selectProxyButton.Dock = dockStyle.fill
		selectProxyButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		selectProxyButton.AutoSize = true
		selectProxyButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler selectProxyButton "Click" dispatchSelectButtonClick
		
		selectShellsButton = dotNetObject "Button"
		selectShellsButton.name = "selectShellsButton"
		selectShellsButton.Font = FontSmall
		selectShellsButton.Text = toUpper "Shells"
		selectShellsButton.BackColor = controlColour
		selectShellsButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		selectShellsButton.FlatAppearance.CheckedBackColor = warningColour
		selectShellsButton.Dock = dockStyle.fill
		selectShellsButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		selectShellsButton.AutoSize = true
		selectShellsButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler selectShellsButton "Click" dispatchSelectButtonClick
		
		selectClear = dotNetObject "CheckBox"
		selectClear.Size = dotNetObject "System.Drawing.Size" 32 20
		selectClear.name = "selectClear"
		selectClear.text = toUpper "Clear Select"
		selectClear.Font = FontSmall
		selectClear.Dock = dockStyle.Fill
		selectClear.FlatAppearance.MouseOverBackColor = mouseOverColour
		selectClear.FlatAppearance.CheckedBackColor = warningColour
		selectClear.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		selectClear.AutoSize = true
		selectClear.AutoEllipsis = true
		selectClear.Checked = true
		
		selectRoomChildren = dotNetObject "CheckBox"
		selectRoomChildren.Size = dotNetObject "System.Drawing.Size" 32 20
		selectRoomChildren.name = "selectRoomChildren"
		selectRoomChildren.text = toUpper "Children"
		selectRoomChildren.Font = FontSmall
		selectRoomChildren.Dock = dockStyle.Fill
		selectRoomChildren.FlatAppearance.MouseOverBackColor = mouseOverColour
		selectRoomChildren.FlatAppearance.CheckedBackColor = warningColour
		selectRoomChildren.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		selectRoomChildren.AutoSize = true
		selectRoomChildren.AutoEllipsis = true
		
		selectTableLayout.Controls.Add selectMILOButton 0 0
		selectTableLayout.Controls.Add selectMILORoomsButton 0 1
		selectTableLayout.Controls.Add selectPortalsButton 0 2
		selectTableLayout.Controls.Add selectProxyButton 0 3
		selectTableLayout.Controls.Add selectShellsButton 0 4
		selectTableLayout.Controls.Add selectClear 1 0
		selectTableLayout.Controls.Add selectRoomChildren 1 1
		
		selectGroup = dotNetObject "GroupBox"
		selectGroup.Text = "Select By Category"
		selectGroup.Dock = dockStyle.Fill
		selectGroup.AutoSize = true
		selectGroup.Controls.Add selectTableLayout
		
		displayPropsTableLayout = dotNetObject "TableLayoutPanel"
		displayPropsTableLayout.ColumnCount = 2
		displayPropsTableLayout.RowCount = 1
		displayPropsTableLayout.Dock = dockStyle.Fill
		displayPropsTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		displayPropsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 80)
		displayPropsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 60)
		displayPropsTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		displayPropsTableLayout.AutoSize = true
		displayPropsTableLayout.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		displayPropsDrawPortalLinks = dotNetObject "CheckBox"
		displayPropsDrawPortalLinks.Size = dotNetObject "System.Drawing.Size" 32 20
		displayPropsDrawPortalLinks.name = "displayPropsDrawPortalLinks"
		displayPropsDrawPortalLinks.text = toUpper "Portal Link"
		displayPropsDrawPortalLinks.Font = FontSmall
		displayPropsDrawPortalLinks.Dock = dockStyle.Fill
		displayPropsDrawPortalLinks.FlatAppearance.MouseOverBackColor = mouseOverColour
		displayPropsDrawPortalLinks.FlatAppearance.CheckedBackColor = warningColour
		displayPropsDrawPortalLinks.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		displayPropsDrawPortalLinks.AutoSize = true
		displayPropsDrawPortalLinks.AutoEllipsis = true
		displayPropsDrawPortalLinks.Checked = displayPortalLinks
		
		dotnet.addEventHandler displayPropsDrawPortalLinks "Click" dispatchDisplayPropsChecked
		
		displayPropsAverageCenter = dotNetObject "CheckBox"
		displayPropsAverageCenter.Size = dotNetObject "System.Drawing.Size" 32 20
		displayPropsAverageCenter.name = "displayPropsAverageCenter"
		displayPropsAverageCenter.text = toUpper "Room Center"
		displayPropsAverageCenter.Font = FontSmall
		displayPropsAverageCenter.Dock = dockStyle.Fill
		displayPropsAverageCenter.FlatAppearance.MouseOverBackColor = mouseOverColour
		displayPropsAverageCenter.FlatAppearance.CheckedBackColor = warningColour
		displayPropsAverageCenter.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		displayPropsAverageCenter.AutoSize = true
		displayPropsAverageCenter.AutoEllipsis = true
		displayPropsAverageCenter.Checked = true
		
		dotnet.addEventHandler displayPropsAverageCenter "Click" dispatchDisplayPropsChecked
		
		displayPropsTableLayout.Controls.Add displayPropsDrawPortalLinks 0 0
		displayPropsTableLayout.Controls.Add displayPropsAverageCenter 1 0
		
		displayGroup = dotNetObject "GroupBox"
		displayGroup.Text = "Display"
		displayGroup.Dock = dockStyle.Top
		displayGroup.AutoSize = true
		displayGroup.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		displayGroup.Controls.Add displayPropsTableLayout
		
		displayTableLayout.Controls.Add hideGroup 0 0
		displayTableLayout.Controls.Add selectGroup 0 1
		displayTableLayout.Controls.Add displayGroup 0 2
		
		displayTableLayout
	),
	
	fn dispatchPortalTypeScaleClick s e =
	(
		init_RSL_MILOOps.portalTypeScaleClick s e
	),
	
	fn portalTypeScaleClick s e =
	(
		for portal in portalArray do
		(
			local theScaleBy = [1,1,1] / portal.transform.scalePart
			
			portal.scale *= theScaleBy
		)
	),
	
	fn portalTypeControls =
	(
		portalTypeTableLayout = dotNetObject "TableLayoutPanel"
		portalTypeTableLayout.ColumnCount = 1
		portalTypeTableLayout.RowCount = 1
		portalTypeTableLayout.Dock = dockStyle.Fill
		portalTypeTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		portalTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		portalTypeTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		portalTypeTableLayout.AutoSize = true
		
		portalTypeScaleButton = dotNetObject "Button"
		portalTypeScaleButton.name = "portalTypeScaleButton"
		portalTypeScaleButton.Font = FontSmall
		portalTypeScaleButton.Text = toUpper "Fix Scaled Portals"
		portalTypeScaleButton.BackColor = controlColour
		portalTypeScaleButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		portalTypeScaleButton.FlatAppearance.CheckedBackColor = warningColour
		portalTypeScaleButton.Dock = dockStyle.fill
		portalTypeScaleButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		portalTypeScaleButton.AutoSize = true
		portalTypeScaleButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
-- 		portalTypeScaleButton.enabled = false
		
		dotnet.addEventHandler portalTypeScaleButton "Click" dispatchPortalTypeScaleClick
		
		portalTypeTableLayout.Controls.Add portalTypeScaleButton 0 0
		
		portalTypeTableLayout
	),
	
	fn dispatchRoomTypeLockClick s e =
	(
		init_RSL_MILOOps.RoomTypeLockClick s e
	),
	
	fn RoomTypeLockClick s e =
	(
		local reportString = ""
		
		for i = 0 to modifyListView.Items.Count - 1 do
		(
			local Room = modifyListView.Items.Item[i].Tag.Value
			
			case s.name of
			(
				default:print s.name
				"roomTypeLockButton":
				(
					local flagArray = (getTransformLockFlags Room) as array
					
					for i = 1 to 3 do
					(
						local index = findItem flagArray i
						
						if index == 0 then append flagArray i
					)
					
					sort flagArray
					
					setTransformLockFlags Room (flagArray as bitArray)
					
					reportString = "Locked "
				)
				"roomTypeUnlockButton":
				(
					local flagArray = (getTransformLockFlags Room) as array
					
					for i = 1 to 3 do
					(
						local index = findItem flagArray i
						
						if index != 0 then deleteItem flagArray index
					)
					
					setTransformLockFlags Room (flagArray as bitArray)
					
					reportString = "Un-locked "
				)
			)
		)
		
		reportString += (modifyListView.Items.Count as string + " Room\s")
		
		messageBox reportString title:"Complete..."
	),
	
	fn dispatchRoomTypeShellClick s e =
	(
		init_RSL_MILOOps.roomTypeShellClick s e
	),
	
	fn roomTypeShellClick s e =
	(
		local shellArray = #()
		
		for object in objects do
		(
			local matchShell = matchPattern object.name pattern:"*_shell*"
			local roomClass = ((classOf object.parent) == GtaMloRoom)
			
			if matchShell and roomClass then
			(
				object.parent = undefined
				
				append shellArray object
			)
		)
		
		if shellArray.count > 0 then
		(
			messageBox ("Found " + shellArray.count as string + " shell objects linked to MILO rooms. They have been un-linked and selected.") title:"Complete..."
			select shellArray
		)
		else
		(
			messageBox "No shell objects linked to MILO rooms found" title:"Complete..."
		)
	),
	
	fn dispatchRoomTypeClosestClick s e =
	(
		init_RSL_MILOOps.roomTypeClosestClick s e
	),
	
	fn roomTypeClosestClick s e =
	(
		findClosestRoom()
	),
	
	fn dispatchRoomTypeAssignClick s e =
	(
		init_RSL_MILOOps.roomTypeAssignClick s e
	),
	
	fn roomTypeAssignClick s e =
	(
		if modifyListView.SelectedItems.count > 0 then
		(
			local selectedItem = modifyListView.SelectedItems.Item[0]
			
			for object in objectSelection where (getAttrClass object) == "Gta Object" do
			(
				object.parent = selectedItem.Tag.Value
			)
			
			local oldSelection = deepCopy objectSelection
			
			select selectedItem.Tag.Value
			completeRedraw()
			sleep 0.25
			select oldSelection
			completeRedraw()
		)
		else
		(
			messageBox "Select a MILO Room from the list." title:"Error..."
		)
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------------------
	--									Select All  Collision from Room
	------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Select all the children collisions from the selected node
	fn selAllCollfromNode obj =
	(
		if classof obj == col_mesh then selectmore obj
		for eachobj in obj.children do selAllCollfromNode eachobj
	),
	-- Mapped Fucntion to get the roomID and check for passed in match from the RexBound material
	mapped fn getRoomIdfromRexBound list roomId colSel =
	(
		colname = RexGetRoomNode list
		if colname == roomId then append colSel list
	),
	
	fn dispatchroomTypeCollisionSelectClick s e =
	(
		obj = selection[1]
		local colSel = #()
		
		-- Get all the Rex boudn materails in the scene
		list = for m in getClassInstances RexBoundMtl collect m
			
		-- cal Mapped fucntion to get valid rexbound materials
		init_RSL_MILOOps.getRoomIdfromRexBound list obj colSel
		
		max select none
		
		-- Get the Room Collision
		for eachNode in colSel do selectmore (refs.dependentNodes eachNode)
		
		-- select all the children collsion from the room node
		init_RSL_MILOOps.selAllCollfromNode obj
	),
	------------------------------------------------------------------------------------------------------------------------------------------------------
	------------------------------------------------------------------------------------------------------------------------------------------------------
	
	fn dispatchRoomTypeCollisionClick s e =
	(
		init_RSL_MILOOps.roomTypeCollisionClick s e
	),
	
	fn roomTypeCollisionClick s e =
	(
		if modifyListView.SelectedItems.count > 0 then
		(
			local selectedItem = modifyListView.SelectedItems.Item[0]
			
			for object in objectSelection do
			(
				if (Classof object) == Col_Mesh then
				(
					MatCheck object selectedItem.Tag.Value
				)
				else
				(
					messagebox ("This object is not a Col_Mesh, Do you need to convert it back to Col_mesh? /n" + object.name as string)	
				)
			)
		)
		else
		(
			messageBox "Select a MILO Room from the list." title:"Error..."
		)
	),
	
	fn dispatchIsolateChanged s e =
	(
		init_RSL_MILOOps.IsolateChanged s e
	),
	
	fn IsolateChanged s e =
	(
		if s.Checked then	
		(
			preIsolateArray = for object in objects where not object.isHidden collect object
		)
		else
		(
			for object in objects do
			(
				object.isHidden = (findItem preIsolateArray object) == 0
			)
		)
	),
	
	fn roomTypeControls =
	(
		roomTypeTableLayout = dotNetObject "TableLayoutPanel"
		roomTypeTableLayout.ColumnCount = 1
		roomTypeTableLayout.RowCount = 8
		roomTypeTableLayout.Dock = dockStyle.Fill
		roomTypeTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		roomTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		roomTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		roomTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		roomTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		roomTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		roomTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		roomTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		roomTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		roomTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		roomTypeTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		roomTypeTableLayout.AutoSize = true
		
		roomTypeIsolate = dotNetObject "CheckBox"
		roomTypeIsolate.Size = dotNetObject "System.Drawing.Size" 34 20
		roomTypeIsolate.name = "roomTypeIsolate"
		roomTypeIsolate.text = toUpper "Isolate on select"
		roomTypeIsolate.Font = FontSmall
		roomTypeIsolate.Dock = dockStyle.Fill
		roomTypeIsolate.FlatAppearance.MouseOverBackColor = mouseOverColour
		roomTypeIsolate.FlatAppearance.CheckedBackColor = warningColour
		roomTypeIsolate.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		roomTypeIsolate.AutoSize = true
		roomTypeIsolate.AutoEllipsis = true
		roomTypeIsolate.Checked = false
		
		dotnet.addEventHandler roomTypeIsolate "CheckedChanged" dispatchIsolateChanged
		
		roomTypeLockButton = dotNetObject "Button"
		roomTypeLockButton.name = "roomTypeLockButton"
		roomTypeLockButton.Font = FontSmall
		roomTypeLockButton.Text = toUpper "Lock Rooms"
		roomTypeLockButton.BackColor = controlColour
		roomTypeLockButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		roomTypeLockButton.FlatAppearance.CheckedBackColor = warningColour
		roomTypeLockButton.Dock = dockStyle.fill
		roomTypeLockButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		roomTypeLockButton.AutoSize = true
		roomTypeLockButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler roomTypeLockButton "Click" dispatchRoomTypeLockClick
		
		roomTypeUnlockButton = dotNetObject "Button"
		roomTypeUnlockButton.name = "roomTypeUnlockButton"
		roomTypeUnlockButton.Font = FontSmall
		roomTypeUnlockButton.Text = toUpper "Unlock Rooms"
		roomTypeUnlockButton.BackColor = controlColour
		roomTypeUnlockButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		roomTypeUnlockButton.FlatAppearance.CheckedBackColor = warningColour
		roomTypeUnlockButton.Dock = dockStyle.fill
		roomTypeUnlockButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		roomTypeUnlockButton.AutoSize = true
		roomTypeUnlockButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler roomTypeUnlockButton "Click" dispatchRoomTypeLockClick
		
		roomTypeLockTableLayout = dotNetObject "TableLayoutPanel"
		roomTypeLockTableLayout.ColumnCount = 2
		roomTypeLockTableLayout.RowCount = 1
		roomTypeLockTableLayout.Dock = dockStyle.Fill
		roomTypeLockTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		roomTypeLockTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		roomTypeLockTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		roomTypeLockTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		roomTypeLockTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		roomTypeLockTableLayout.AutoSize = true
		roomTypeLockTableLayout.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		roomTypeLockTableLayout.Controls.Add roomTypeLockButton 0 0
		roomTypeLockTableLayout.Controls.Add roomTypeUnlockButton 1 0
		
		roomTypeShellButton = dotNetObject "Button"
		roomTypeShellButton.name = "roomTypeShellButton"
		roomTypeShellButton.Font = FontSmall
		roomTypeShellButton.Text = toUpper "Unlink Shell Objects"
		roomTypeShellButton.BackColor = controlColour
		roomTypeShellButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		roomTypeShellButton.FlatAppearance.CheckedBackColor = warningColour
		roomTypeShellButton.Dock = dockStyle.fill
		roomTypeShellButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		roomTypeShellButton.AutoSize = true
		roomTypeShellButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler roomTypeShellButton "Click" dispatchRoomTypeShellClick
		
		roomTypeClosestButton = dotNetObject "Button"
		roomTypeClosestButton.name = "roomTypeClosestButton"
		roomTypeClosestButton.Font = FontSmall
		roomTypeClosestButton.Text = toUpper "Select Closest Room"
		roomTypeClosestButton.BackColor = controlColour
		roomTypeClosestButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		roomTypeClosestButton.FlatAppearance.CheckedBackColor = warningColour
		roomTypeClosestButton.Dock = dockStyle.fill
		roomTypeClosestButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		roomTypeClosestButton.AutoSize = true
		roomTypeClosestButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler roomTypeClosestButton "Click" dispatchRoomTypeClosestClick
		
		roomTypeAssignButton = dotNetObject "Button"
		roomTypeAssignButton.name = "roomTypeAssignButton"
		roomTypeAssignButton.Font = FontSmall
		roomTypeAssignButton.Text = toUpper "Assign Selected Object / s"
		roomTypeAssignButton.BackColor = controlColour
		roomTypeAssignButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		roomTypeAssignButton.FlatAppearance.CheckedBackColor = warningColour
		roomTypeAssignButton.Dock = dockStyle.fill
		roomTypeAssignButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		roomTypeAssignButton.AutoSize = true
		roomTypeAssignButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler roomTypeAssignButton "Click" dispatchRoomTypeAssignClick
		
		roomTypeCollisionButton = dotNetObject "Button"
		roomTypeCollisionButton.name = "roomTypeCollisionButton"
		roomTypeCollisionButton.Font = FontSmall
		roomTypeCollisionButton.Text = toUpper "Assign Selected Collision"
		roomTypeCollisionButton.BackColor = controlColour
		roomTypeCollisionButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		roomTypeCollisionButton.FlatAppearance.CheckedBackColor = warningColour
		roomTypeCollisionButton.Dock = dockStyle.fill
		roomTypeCollisionButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		roomTypeCollisionButton.AutoSize = true
		roomTypeCollisionButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler roomTypeCollisionButton "Click" dispatchRoomTypeCollisionClick
		
		---------------------------------------------------------------------------------------------------------
		-- 								Select Collision Asigned to the Room Button
		---------------------------------------------------------------------------------------------------------
		roomTypeCollisionSelectButton = dotNetObject "Button"
		roomTypeCollisionSelectButton.name = "roomTypeCollisionSelectButton"
		roomTypeCollisionSelectButton.Font = FontSmall
		roomTypeCollisionSelectButton.Text = toUpper "Select Collision Assigned to Room"
		roomTypeCollisionSelectButton.BackColor = controlColour
		roomTypeCollisionSelectButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		roomTypeCollisionSelectButton.FlatAppearance.CheckedBackColor = warningColour
		roomTypeCollisionSelectButton.Dock = dockStyle.fill
		roomTypeCollisionSelectButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		roomTypeCollisionSelectButton.AutoSize = true
		roomTypeCollisionSelectButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler roomTypeCollisionSelectButton "Click" dispatchroomTypeCollisionSelectClick
		
		---------------------------------------------------------------------------------------------------------
		
		roomTypeStatusLabel = dotNetObject "Label"
		roomTypeStatusLabel.name = "roomTypeStatusLabel"
		roomTypeStatusLabel.text = toUpper "Selection:"
		roomTypeStatusLabel.autoSize = true
		roomTypeStatusLabel.Dock = dockStyle.Fill
		roomTypeStatusLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		roomTypeStatusLabel.font = FontSmall
		roomTypeStatusLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		roomTypeTableLayout.Controls.Add roomTypeIsolate 0 0
		roomTypeTableLayout.Controls.Add roomTypeLockTableLayout 0 1
		roomTypeTableLayout.Controls.Add roomTypeShellButton 0 2
		roomTypeTableLayout.Controls.Add roomTypeClosestButton 0 3
		roomTypeTableLayout.Controls.Add roomTypeAssignButton 0 4
		roomTypeTableLayout.Controls.Add roomTypeCollisionButton 0 5
		roomTypeTableLayout.Controls.Add roomTypeCollisionSelectButton 0 6
		roomTypeTableLayout.Controls.Add roomTypeStatusLabel 0 7
		
		setupUI()
		
		roomTypeTableLayout
	),
	
	fn dispatchMILOTypeLockClick s e =
	(
		init_RSL_MILOOps.MILOTypeLockClick s e
	),
	
	fn MILOTypeLockClick s e =
	(
		local reportString = ""
		
		for i = 0 to modifyListView.Items.Count - 1 do
		(
			local MILO = modifyListView.Items.Item[i].Tag.Value
			
			case s.name of
			(
				default:print s.name
				"MILOTypeLockButton":
				(
					local flagArray = (getTransformLockFlags MILO) as array
					
					for i = 1 to 3 do
					(
						local index = findItem flagArray i
						
						if index == 0 then append flagArray i
					)
					
					sort flagArray
					
					setTransformLockFlags MILO (flagArray as bitArray)
					
					reportString = "Locked "
				)
				"MILOTypeUnlockButton":
				(
					local flagArray = (getTransformLockFlags MILO) as array
					
					for i = 1 to 3 do
					(
						local index = findItem flagArray i
						
						if index != 0 then deleteItem flagArray index
					)
					
					setTransformLockFlags MILO (flagArray as bitArray)
					
					reportString = "Un-locked "
				)
			)
		)
		
		reportString += (modifyListView.Items.Count as string + " MILO\s")
		
		messageBox reportString title:"Complete..."
	),
	
	fn dispatchMILOTypeTransformClick s e =
	(
		init_RSL_MILOOps.MILOTypeTransformClick s e
	),
	
	fn MILOTypeTransformClick s e =
	(
		resetMILOTransform MILOArray
	),
	
	fn dispatchMILOTypePreviewClick s e =
	(
		init_RSL_MILOOps.MILOTypePreviewClick s e
	),
	
	fn MILOTypePreviewClick s e =
	(
		local index = getattrindex "Gta Object" "Milo Preview"
		
		for object in objects where (GetAttrClass object) == "Gta Object" do
		(
			local matchShell = matchPattern object.name pattern:"*_shell*"
			
			if matchShell then
			(
				setAttr object index true
			)
			else
			(
				setAttr object index false
			)
		)
	),
	
	fn dispatchMILOTypeProxyClick s e =
	(
		init_RSL_MILOOps.MILOTypeProxyClick s e
	),
	
	fn MILOTypeProxyClick s e =
	(
		if modifyListView.SelectedItems.count > 0 then
		(
			local selectedItem = modifyListView.SelectedItems.Item[0]
			
			generateProxy selectedItem.Tag.Value
		)
		else
		(
			messageBox "Select a MILO from the list." title:"Error..."
		)
	),
	
	fn dispatchMILOTypeAssignLODClick s e =
	(
		init_RSL_MILOOps.MILOTypeAssignLODClick s e
	),
	
	fn MILOTypeAssignLODClick s e =
	(
		if modifyListView.SelectedItems.count == 1 then
		(
			local selectedItem = modifyListView.SelectedItems.Item[0]
			
			asssignLODs selectedItem.Tag.Value
		)
		else
		(
			messageBox "Select a MILO from the list." title:"Error..."
		)
	),
	
	fn dispatchMILOTypeAssignClick s e =
	(
		init_RSL_MILOOps.MILOTypeAssignClick s e
	),
	
	fn MILOTypeAssignClick s e =
	(
		if modifyListView.SelectedItems.count > 0 then
		(
			local selectedItem = modifyListView.SelectedItems.Item[0]
			
			for object in objectSelection do
			(
				object.parent = selectedItem.Tag.Value
			)
			
			local oldSelection = deepCopy objectSelection
			
			select selectedItem.Tag.Value
			completeRedraw()
			sleep 0.25
			select oldSelection
			completeRedraw()
		)
		else
		(
			messageBox "Select a MILO from the list." title:"Error..."
		)
	),
	
	fn MILOTypeControls =
	(
		MILOTypeTableLayout = dotNetObject "TableLayoutPanel"
		MILOTypeTableLayout.ColumnCount = 1
		MILOTypeTableLayout.RowCount = 7
		MILOTypeTableLayout.Dock = dockStyle.Fill
		MILOTypeTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		MILOTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		MILOTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		MILOTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		MILOTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		MILOTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		MILOTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		MILOTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		MILOTypeTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		MILOTypeTableLayout.AutoSize = true
		
		MILOTypeLockButton = dotNetObject "Button"
		MILOTypeLockButton.name = "MILOTypeLockButton"
		MILOTypeLockButton.Font = FontSmall
		MILOTypeLockButton.Text = toUpper "Lock MILOs"
		MILOTypeLockButton.BackColor = controlColour
		MILOTypeLockButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		MILOTypeLockButton.FlatAppearance.CheckedBackColor = warningColour
		MILOTypeLockButton.Dock = dockStyle.fill
		MILOTypeLockButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		MILOTypeLockButton.AutoSize = true
		MILOTypeLockButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler MILOTypeLockButton "Click" dispatchMILOTypeLockClick
		
		MILOTypeUnlockButton = dotNetObject "Button"
		MILOTypeUnlockButton.name = "MILOTypeUnlockButton"
		MILOTypeUnlockButton.Font = FontSmall
		MILOTypeUnlockButton.Text = toUpper "Unlock MILOs"
		MILOTypeUnlockButton.BackColor = controlColour
		MILOTypeUnlockButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		MILOTypeUnlockButton.FlatAppearance.CheckedBackColor = warningColour
		MILOTypeUnlockButton.Dock = dockStyle.fill
		MILOTypeUnlockButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		MILOTypeUnlockButton.AutoSize = true
		MILOTypeUnlockButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler MILOTypeUnlockButton "Click" dispatchMILOTypeLockClick
		
		MILOTypeLockTableLayout = dotNetObject "TableLayoutPanel"
		MILOTypeLockTableLayout.ColumnCount = 2
		MILOTypeLockTableLayout.RowCount = 1
		MILOTypeLockTableLayout.Dock = dockStyle.Fill
		MILOTypeLockTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		MILOTypeLockTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		MILOTypeLockTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 50)
		MILOTypeLockTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		MILOTypeLockTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		MILOTypeLockTableLayout.AutoSize = true
		MILOTypeLockTableLayout.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		MILOTypeLockTableLayout.Controls.Add MILOTypeLockButton 0 0
		MILOTypeLockTableLayout.Controls.Add MILOTypeUnlockButton 1 0
		
		MILOTypeTransformButton = dotNetObject "Button"
		MILOTypeTransformButton.name = "MILOTypeTransformButton"
		MILOTypeTransformButton.Font = FontSmall
		MILOTypeTransformButton.Text = toUpper "Set Transform on MILOs"
		MILOTypeTransformButton.BackColor = controlColour
		MILOTypeTransformButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		MILOTypeTransformButton.FlatAppearance.CheckedBackColor = warningColour
		MILOTypeTransformButton.Dock = dockStyle.fill
		MILOTypeTransformButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		MILOTypeTransformButton.AutoSize = true
		MILOTypeTransformButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler MILOTypeTransformButton "Click" dispatchMILOTypeTransformClick
		
		MILOTypeShellPreviewButton = dotNetObject "Button"
		MILOTypeShellPreviewButton.name = "MILOTypeShellPreviewButton"
		MILOTypeShellPreviewButton.Font = FontSmall
		MILOTypeShellPreviewButton.Text = toUpper "Set Shell Only Preview"
		MILOTypeShellPreviewButton.BackColor = controlColour
		MILOTypeShellPreviewButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		MILOTypeShellPreviewButton.FlatAppearance.CheckedBackColor = warningColour
		MILOTypeShellPreviewButton.Dock = dockStyle.fill
		MILOTypeShellPreviewButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		MILOTypeShellPreviewButton.AutoSize = true
		MILOTypeShellPreviewButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler MILOTypeShellPreviewButton "Click" dispatchMILOTypePreviewClick
		
		MILOTypeProxyButton = dotNetObject "Button"
		MILOTypeProxyButton.name = "MILOTypeProxyButton"
		MILOTypeProxyButton.Font = FontSmall
		MILOTypeProxyButton.Text = toUpper "Generate Proxy"
		MILOTypeProxyButton.BackColor = controlColour
		MILOTypeProxyButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		MILOTypeProxyButton.FlatAppearance.CheckedBackColor = warningColour
		MILOTypeProxyButton.Dock = dockStyle.fill
		MILOTypeProxyButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		MILOTypeProxyButton.AutoSize = true
		MILOTypeProxyButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler MILOTypeProxyButton "Click" dispatchMILOTypeProxyClick
		
		MILOTypeAssignLODButton = dotNetObject "Button"
		MILOTypeAssignLODButton.name = "MILOTypeAssignLODButton"
		MILOTypeAssignLODButton.Font = FontSmall
		MILOTypeAssignLODButton.Text = toUpper "Assign LODS"
		MILOTypeAssignLODButton.BackColor = controlColour
		MILOTypeAssignLODButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		MILOTypeAssignLODButton.FlatAppearance.CheckedBackColor = warningColour
		MILOTypeAssignLODButton.Dock = dockStyle.fill
		MILOTypeAssignLODButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		MILOTypeAssignLODButton.AutoSize = true
		MILOTypeAssignLODButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler MILOTypeAssignLODButton "Click" dispatchMILOTypeAssignLODClick
		
		MILOTypeAssignButton = dotNetObject "Button"
		MILOTypeAssignButton.name = "MILOTypeAssignButton"
		MILOTypeAssignButton.Font = FontSmall
		MILOTypeAssignButton.Text = toUpper "Assign Selected Object\s"
		MILOTypeAssignButton.BackColor = controlColour
		MILOTypeAssignButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		MILOTypeAssignButton.FlatAppearance.CheckedBackColor = warningColour
		MILOTypeAssignButton.Dock = dockStyle.fill
		MILOTypeAssignButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		MILOTypeAssignButton.AutoSize = true
		MILOTypeAssignButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler MILOTypeAssignButton "Click" dispatchMILOTypeAssignClick
		
		MILOTypeStatusLabel = dotNetObject "Label"
		MILOTypeStatusLabel.name = "MILOTypeStatusLabel"
		MILOTypeStatusLabel.text = toUpper "Selection:"
		MILOTypeStatusLabel.autoSize = true
		MILOTypeStatusLabel.Dock = dockStyle.Fill
		MILOTypeStatusLabel.BorderStyle = (dotNetClass "System.Windows.Forms.BorderStyle").None
		MILOTypeStatusLabel.font = FontSmall
		MILOTypeStatusLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		MILOTypeTableLayout.Controls.Add MILOTypeLockTableLayout 0 0
		MILOTypeTableLayout.Controls.Add MILOTypeTransformButton 0 1
		MILOTypeTableLayout.Controls.Add MILOTypeShellPreviewButton 0 2
		MILOTypeTableLayout.Controls.Add MILOTypeProxyButton 0 3
		MILOTypeTableLayout.Controls.Add MILOTypeAssignLODButton 0 4
		MILOTypeTableLayout.Controls.Add MILOTypeAssignButton 0 5
		MILOTypeTableLayout.Controls.Add MILOTypeStatusLabel 0 6
		
		setupUI()
		
		MILOTypeTableLayout
	),
	
	fn dispatchModifyTypeClick s e =
	(
		init_RSL_MILOOps.modifyTypeClick s e
	),
	
	fn modifyTypeClick s e =
	(
		s.Checked = true
		modifyType = s.name
		
		MILOArray =  for object in objects where (classOf object) == Gta_MILO collect object
		MILORoomArray = for object in objects where (classOf object) == GtaMloRoom collect object
		portalArray = for object in objects where (classOf object) == GtaMloPortal collect object
		
		case s.name of
		(
			default:print s.name
			"modifyMILOType":
			(
				lastClass = Gta_MILO
				
				modifyRoomType.Checked = false
				modifyPortalType.Checked = false
				
				populateListView modifyListView MILOArray
				
				if modifyTypeControl != undefined then modifyTypeControl.Dispose()
				
				modifyTypeControl = MILOTypeControls()
				
				modifyTableLayout.Controls.Add modifyTypeControl 0 2
				
				modifyTableLayout.RowStyles.Item[2].height = 144
			)
			"modifyRoomType":
			(
				lastClass = GtaMloRoom
				
				modifyMILOType.Checked = false
				modifyPortalType.Checked = false
				
				populateListView modifyListView MILORoomArray
				
				if modifyTypeControl != undefined then modifyTypeControl.Dispose()
				
				modifyTypeControl = roomTypeControls()
				
				modifyTableLayout.Controls.Add modifyTypeControl 0 2
				
				modifyTableLayout.RowStyles.Item[2].height = 192
			)
			"modifyPortalType":
			(
				lastClass = GtaMloPortal
				
				modifyMILOType.Checked = false
				modifyRoomType.Checked = false
				
				populateListView modifyListView portalArray
				
				if modifyTypeControl != undefined then modifyTypeControl.Dispose()
				
				modifyTypeControl = portalTypeControls()
				
				modifyTableLayout.Controls.Add modifyTypeControl 0 2
				
				modifyTableLayout.RowStyles.Item[2].height = 24
			)
		)
	),
	
	fn dispatchModifyListViewClick s e =
	(
		init_RSL_MILOOps.modifyListViewClick s e
	),
	
	fn modifyListViewClick s e =
	(
		if modifyListView.SelectedItems.count > 0 then
		(
			local selectedItem = s.SelectedItems.Item[0]
			
			case modifyType of
			(
				default:print modifyType
				"modifyMILOType":()
				"modifyRoomType":
				(
					if roomTypeIsolate.Checked and selectedItem != undefined then
					(
						displayRoomObjects objects selectedItem.Tag.Value 
					)
					else
					(
						select selectedItem.Tag.Value 
					)
				)
				"modifyPortalType":()
			)
		)
	),
	
	fn dispatchModifyListViewDoubleClick s e =
	(
		init_RSL_MILOOps.modifyListViewDoubleClick s e
	),
	
	fn modifyListViewDoubleClick s e =
	(
		if modifyListView.SelectedItems.count > 0 then
		(
			local selectedItem = s.SelectedItems.Item[0]
			
			local childArray = #(selectedItem.Tag.Value)
			gatherChildren childArray[1] &childArray
			
			select childArray
		)
	),
	
	fn modifyControls =
	(
		modifyTableLayout = dotNetObject "TableLayoutPanel"
		modifyTableLayout.ColumnCount = 1
		modifyTableLayout.RowCount = 3
		modifyTableLayout.Dock = dockStyle.Fill
		modifyTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		modifyTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		modifyTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Percent 80)
		modifyTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 130)
		modifyTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		modifyTableLayout.AutoSize = true
		
		typeTableLayout = dotNetObject "TableLayoutPanel"
		typeTableLayout.ColumnCount = 3
		typeTableLayout.RowCount = 1
		typeTableLayout.Dock = dockStyle.Fill
		typeTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		typeTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 30)
		typeTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 30)
		typeTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 30)
		typeTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		typeTableLayout.AutoSize = true
		
		modifyMILOType = dotNetObject "CheckBox"
		modifyMILOType.name = "modifyMILOType"
		modifyMILOType.text = toUpper "MILO"
		modifyMILOType.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		modifyMILOType.BackColor = controlColour
		modifyMILOType.FlatAppearance.MouseOverBackColor = mouseOverColour
		modifyMILOType.FlatAppearance.CheckedBackColor = warningColour
		modifyMILOType.Font = FontSmall
		modifyMILOType.Dock = dockStyle.Fill
		modifyMILOType.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		modifyMILOType.FlatAppearance.CheckedBackColor = warningColour
		modifyMILOType.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		modifyMILOType.AutoSize = true
		
		dotnet.addEventHandler modifyMILOType "click" dispatchModifyTypeClick
		
		modifyRoomType = dotNetObject "CheckBox"
		modifyRoomType.name = "modifyRoomType"
		modifyRoomType.text = toUpper "Rooms"
		modifyRoomType.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		modifyRoomType.BackColor = controlColour
		modifyRoomType.FlatAppearance.MouseOverBackColor = mouseOverColour
		modifyRoomType.FlatAppearance.CheckedBackColor = warningColour
		modifyRoomType.Font = FontSmall
		modifyRoomType.Dock = dockStyle.Fill
		modifyRoomType.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		modifyRoomType.FlatAppearance.CheckedBackColor = warningColour
		modifyRoomType.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		modifyRoomType.AutoSize = true
		
		dotnet.addEventHandler modifyRoomType "click" dispatchModifyTypeClick
		
		modifyPortalType = dotNetObject "CheckBox"
		modifyPortalType.name = "modifyPortalType"
		modifyPortalType.text = toUpper "Portals"
		modifyPortalType.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		modifyPortalType.BackColor = controlColour
		modifyPortalType.FlatAppearance.MouseOverBackColor = mouseOverColour
		modifyPortalType.FlatAppearance.CheckedBackColor = warningColour
		modifyPortalType.Font = FontSmall
		modifyPortalType.Dock = dockStyle.Fill
		modifyPortalType.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		modifyPortalType.FlatAppearance.CheckedBackColor = warningColour
		modifyPortalType.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		modifyPortalType.AutoSize = true
		
		dotnet.addEventHandler modifyPortalType "click" dispatchModifyTypeClick
		
		typeTableLayout.Controls.Add modifyMILOType 0 0
		typeTableLayout.Controls.Add modifyRoomType 1 0
		typeTableLayout.Controls.Add modifyPortalType 2 0
		
		modifyListView = dotNetObject "ListView"
		modifyListView.Dock = dockStyle.Fill
		modifyListView.BackColor = controlColour_dark1
		modifyListView.Font = FontMedium
		modifyListView.MultiSelect = false
		
		dotnet.addEventHandler modifyListView "click" dispatchModifyListViewClick
		dotnet.addEventHandler modifyListView "DoubleClick" dispatchModifyListViewDoubleClick
		
		initListView modifyListView #("name")
		
		objectSelection = selection as array
		
		MILOArray =  for object in objects where (classOf object) == Gta_MILO collect object
		MILORoomArray = for object in objects where (classOf object) == GtaMloRoom collect object
		
		if modifyType == undefined then
		(
			modifyMILOType.Checked = true
			
			populateListView modifyListView MILOArray
		)
		else
		(
			local control = getControlByName modifyType #(modifyMILOType,modifyRoomType,modifyPortalType)
			control.Checked = true
			
			modifyTypeClick control ""
		)
		
		modifyTableLayout.Controls.Add typeTableLayout 0 0
		modifyTableLayout.Controls.Add modifyListView 0 1
		
		modifyTableLayout
	),
	
	fn dispatchRoomSelectedChecked s e =
	(
		init_RSL_MILOOps.roomSelectedChecked s e
	),
	
	fn roomSelectedChecked s e =
	(
		
	),
	
	fn dispatchCreateClick s e =
	(
		init_RSL_MILOOps.CreateClick s e
	),
	
	fn CreateClick s e =
	(
		case s.name of
		(
			default:print s.name
			"MILOCreate":
			(
				MILORoomCreate.checked = false
				PortalCreate.checked = false
				
				placeType = "MILO"
				
				local okToContinue = true
				local sceneMILO = findMILO()
				
				if sceneMILO != undefined then
				(
					okToContinue = queryBox ("There is already a MILO in the scene, " + sceneMILO.name + ". Are you sure you want to continue?") title:"Warning..."
				)
				
				if okToContinue then
				(
					mouseTrack trackCallback:cb_place
				)
				else
				(
					MILOCreate.checked = false
				)
			)
			"MILORoomCreate":
			(
				if MILORoomFromSelected.Checked then
				(
					createRoomFromSelection()
					
					MILORoomCreate.checked = false
				)
				else
				(
					MILOCreate.checked = false
					PortalCreate.checked = false
					
					placeType = "MILO Room"
					
					mouseTrack trackCallback:cb_place
				)
			)
			"PortalCreate":
			(
				MILOCreate.checked = false
				MILORoomCreate.checked = false
				
				if PortalTraceCheckBox.checked then
				(
					setupSnaps()
					
					registerRedrawViewsCallback cb_drawMarkers
					completeRedraw()
					
					pointArray = #()
					local okToContinue = pickPortalPoints()
					
					unRegisterRedrawViewsCallback cb_drawMarkers
					completeRedraw()
					
					if okToContinue then
					(
						createPortal()
					)
					
					PortalCreate.checked = false
				)
				if PortalPlaceCheckBox.checked then
				(
					local okToContinue = true
					
					while okToContinue do
					(
						local newPoint = pickPoint snap:#3D
						
						if newPoint != #rightClick and newPoint != #escape then
						(
							newPortal = GtaMloPortal pos:newPoint
							newPortal.name = uniqueName PortalTextBox.text
							newPortal.parent = findMILO()
							
							newPortal.grid.length = 2.5
							newPortal.grid.width = 1.25
							
							rotate newPortal (eulerangles 90 0 0)
							
							select newPortal
						)
						else
						(
							okToContinue = false
						)
					)
					
					PortalCreate.checked = false
				)
				if PortaVertexCheckBox.checked then
				(
					local theObject = selection[1]
					
					if theObject != undefined then
					(
						local okToContinue = (checkClass theObject) and theObject.SelectedVerts.Count == 4
						
						if okToContinue then
						(
							pointArray = for vert in theObject.SelectedVerts collect vert.pos
							
							createPortal()
						)
						else
						(
							messageBox "Selected object is not a valid class (editable_mesh or editable_poly) or the vertex selection is invalid.\nYou must have 4 verts selected." title:"Error..."
						)
					)
					else
					(
						messageBox "Nothing Selected." title:"Error..."
					)
					
					PortalCreate.checked = false
				)
			)
		)
	),
	
	fn dispatchLayersCreateClick s e =
	(
		init_RSL_MILOOps.layersCreateClick s e
	),
	
	fn layersCreateClick s e =
	(
		MILOArray =  for object in objects where (classOf object) == Gta_MILO collect object
		MILORoomArray = for object in objects where (classOf object) == GtaMloRoom collect object
		portalArray = for object in objects where (classOf object) == GtaMloPortal collect object
		
		local reportString = stringStream ""
		
		for MILO in MILOArray do
		(
			local layer = LayerManager.getLayerFromName ("MILO_" + MILO.name)
			
			if layer == undefined then
			(
				layer = LayerManager.newLayer()
				layer.setname ("MILO_" + MILO.name)
				
				format "Created % layer\n" ("MILO_" + MILO.name) to:reportString
			)
			
			for child in MILO.children do
			(
				layer.addnode child
			)
			
			format "Added % children to % layer\n" MILO.children.count ("MILO_" + MILO.name) to:reportString
		)
		
		for room in MILORoomArray do
		(
			local layer = LayerManager.getLayerFromName ("MILORoom_" + room.name)
			
			if layer == undefined then
			(
				layer = LayerManager.newLayer()
				layer.setname ("MILORoom_" + room.name)
				
				format "Created % layer\n" ("MILORoom_" + room.name) to:reportString
			)
			
			local propLayer LayerManager.getLayerFromName ("MILORoom_" + room.name + "_Props")
			local propCount = 0
			local geomCount = 0
			
			for child in room.children do
			(
				if (classOf child) == XrefObject then
				(
					if propLayer == undefined then
					(
						propLayer = LayerManager.newLayer()
						propLayer.setname ("MILORoom_" + room.name + "_Props")
						
						format "Created % layer\n" ("MILORoom_" + room.name + "_Props") to:reportString
					)
					
					propLayer.addnode child
					
					propCount += 1
				)
				else
				(
					layer.addnode child
					
					geomCount += 1
				)
			)
			
			format "Added % children to % layer\n" geomCount ("MILORoom_" + room.name) to:reportString
			
			if propCount > 0 then
			(
				format "Added % children to % layer\n" propCount ("MILORoom_" + room.name + "_Props") to:reportString
			)
		)
		
		local layer = LayerManager.getLayerFromName "Portals"
		
		if layer == undefined then
		(
			layer = LayerManager.newLayer()
			layer.setname "Portals"
			
			format "Created Portals layer\n" to:reportString
		)
		
		for portal in portalArray do
		(
			layer.addnode portal
		)
		
		format "Added % portals to Portals layer\n" portalArray.count to:reportString
		
		messageBox (reportString as string) title:"Complete..."
	),
	
	fn dispatchPortalCreateCheck s e =
	(
		init_RSL_MILOOps.portalCreateCheck s e
	),
	
	fn portalCreateCheck s e =
	(
		s.Checked = true
		
		case s.name of
		(
			default:print s.name
			"PortalTraceCheckBox":
			(
				PortalPlaceCheckBox.checked = false
				PortaVertexCheckBox.checked = false
			)
			"PortalPlaceCheckBox":
			(
				PortalTraceCheckBox.checked = false
				PortaVertexCheckBox.checked = false
			)
			"PortaVertexCheckBox":
			(
				PortalTraceCheckBox.checked = false
				PortalPlaceCheckBox.checked = false
			)
		)
	),
	
	fn createControls =
	(
		createTableLayout = dotNetObject "TableLayoutPanel"
		createTableLayout.ColumnCount = 1
		createTableLayout.RowCount = 3
		createTableLayout.Dock = dockStyle.Fill
		createTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		createTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 76)
		createTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 100)
		createTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 148)
		createTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None
		createTableLayout.AutoSize = true
		
		MILOPrefixLabel = dotNetObject "Label"
		MILOPrefixLabel.text = toUpper "Prefix"
		MILOPrefixLabel.Font = FontSmall
		MILOPrefixLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		MILOTextBox = dotNetObject "TextBox"
		MILOTextBox.Dock = dockStyle.Fill
		MILOTextBox.Text = "Gta MILO"
		MILOTextBox.BackColor = controlColour
		
		MILOPrefixTableLayout = dotNetObject "TableLayoutPanel"
		MILOPrefixTableLayout.ColumnCount = 2
		MILOPrefixTableLayout.RowCount = 1
		MILOPrefixTableLayout.Dock = dockStyle.Fill
		MILOPrefixTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		MILOPrefixTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 40)
		MILOPrefixTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 70)
		MILOPrefixTableLayout.AutoSize = true
		
		MILOPrefixTableLayout.Controls.Add MILOPrefixLabel 0 0
		MILOPrefixTableLayout.Controls.Add MILOTextBox 1 0
		
		MILOCreate = dotNetObject "CheckBox"
		MILOCreate.name = "MILOCreate"
		MILOCreate.text = toUpper "Create MILO"
		MILOCreate.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		MILOCreate.BackColor = controlColour
		MILOCreate.FlatAppearance.MouseOverBackColor = mouseOverColour
		MILOCreate.FlatAppearance.CheckedBackColor = warningColour
		MILOCreate.Font = FontSmall
		MILOCreate.Dock = dockStyle.Fill
		MILOCreate.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		MILOCreate.FlatAppearance.CheckedBackColor = warningColour
		MILOCreate.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler MILOCreate "click" dispatchCreateClick
		
		MILOTableLayout = dotNetObject "TableLayoutPanel"
		MILOTableLayout.ColumnCount = 1
		MILOTableLayout.RowCount = 2
		MILOTableLayout.Dock = dockStyle.Fill
		MILOTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		MILOTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		MILOTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		MILOTableLayout.AutoSize = true
		
		MILOTableLayout.Controls.Add MILOPrefixTableLayout 0 0
		MILOTableLayout.Controls.Add MILOCreate 0 1
		
		MILOgroup = dotNetObject "GroupBox"
		MILOgroup.Text = "MILOs"
		MILOgroup.Dock = dockStyle.Fill
		MILOgroup.AutoSize = true
		MILOgroup.Controls.Add MILOTableLayout
		
		MILORoomPrefixLabel = dotNetObject "Label"
		MILORoomPrefixLabel.text = toUpper "Prefix"
		MILORoomPrefixLabel.Font = FontSmall
		MILORoomPrefixLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		MILORoomTextBox = dotNetObject "TextBox"
		MILORoomTextBox.Dock = dockStyle.Fill
		MILORoomTextBox.Text = "GtaMloRoom"
		MILORoomTextBox.BackColor = controlColour
		
		MILORoomPrefixTableLayout = dotNetObject "TableLayoutPanel"
		MILORoomPrefixTableLayout.ColumnCount = 2
		MILORoomPrefixTableLayout.RowCount = 1
		MILORoomPrefixTableLayout.Dock = dockStyle.Fill
		MILORoomPrefixTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		MILORoomPrefixTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 40)
		MILORoomPrefixTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 70)
		MILORoomPrefixTableLayout.AutoSize = true
		
		MILORoomPrefixTableLayout.Controls.Add MILORoomPrefixLabel 0 0
		MILORoomPrefixTableLayout.Controls.Add MILORoomTextBox 1 0
		
		MILORoomFromSelected = dotNetObject "CheckBox"
		MILORoomFromSelected.name = "MILORoomFromSelected"
		MILORoomFromSelected.text = toUpper "Create From Selection"
		MILORoomFromSelected.Font = FontSmall
		MILORoomFromSelected.Dock = dockStyle.Fill
		MILORoomFromSelected.CheckAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleRight
		MILORoomFromSelected.FlatAppearance.MouseOverBackColor = mouseOverColour
		MILORoomFromSelected.FlatAppearance.CheckedBackColor = warningColour
		MILORoomFromSelected.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler MILORoomFromSelected "CheckedChanged" dispatchRoomSelectedChecked
		
		MILORoomCreate = dotNetObject "CheckBox"
		MILORoomCreate.name = "MILORoomCreate"
		MILORoomCreate.text = toUpper "Create MILO Room"
		MILORoomCreate.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		MILORoomCreate.BackColor = controlColour
		MILORoomCreate.FlatAppearance.MouseOverBackColor = mouseOverColour
		MILORoomCreate.FlatAppearance.CheckedBackColor = warningColour
		MILORoomCreate.Font = FontSmall
		MILORoomCreate.Dock = dockStyle.Fill
		MILORoomCreate.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		MILORoomCreate.FlatAppearance.CheckedBackColor = warningColour
		MILORoomCreate.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler MILORoomCreate "click" dispatchCreateClick
		
		MILORoomTableLayout = dotNetObject "TableLayoutPanel"
		MILORoomTableLayout.ColumnCount = 1
		MILORoomTableLayout.RowCount = 3
		MILORoomTableLayout.Dock = dockStyle.Fill
		MILORoomTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		MILORoomTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		MILORoomTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		MILORoomTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		MILORoomTableLayout.AutoSize = true
		
		MILORoomTableLayout.Controls.Add MILORoomPrefixTableLayout 0 0
		MILORoomTableLayout.Controls.Add MILORoomFromSelected 0 1
		MILORoomTableLayout.Controls.Add MILORoomCreate 0 2
		
		MILORoomgroup = dotNetObject "GroupBox"
		MILORoomgroup.Text = "MILORooms"
		MILORoomgroup.Dock = dockStyle.Fill
		MILORoomgroup.AutoSize = true
		MILORoomgroup.Controls.Add MILORoomTableLayout
		
		PortalPrefixLabel = dotNetObject "Label"
		PortalPrefixLabel.text = toUpper "Prefix"
		PortalPrefixLabel.Font = FontSmall
		PortalPrefixLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		PortalTextBox = dotNetObject "TextBox"
		PortalTextBox.Dock = dockStyle.Fill
		PortalTextBox.Text = "Gta MloPortal"
		PortalTextBox.BackColor = controlColour
		
		PortalPrefixTableLayout = dotNetObject "TableLayoutPanel"
		PortalPrefixTableLayout.ColumnCount = 2
		PortalPrefixTableLayout.RowCount = 1
		PortalPrefixTableLayout.Dock = dockStyle.Fill
		PortalPrefixTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		PortalPrefixTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 40)
		PortalPrefixTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 70)
		PortalPrefixTableLayout.AutoSize = true
		
		PortalPrefixTableLayout.Controls.Add PortalPrefixLabel 0 0
		PortalPrefixTableLayout.Controls.Add PortalTextBox 1 0
		
		PortalPaddingLabel = dotNetObject "Label"
		PortalPaddingLabel.text = toUpper "Edge Padding"
		PortalPaddingLabel.Font = FontSmall
		PortalPaddingLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		PortalPaddingNumeric = dotNetObject "NumericUpDown"
		PortalPaddingNumeric.name = "PortalPaddingNumeric"
		PortalPaddingNumeric.BackColor = controlColour
		PortalPaddingNumeric.autoSize = true
		PortalPaddingNumeric.MinimumSize = dotNetObject "System.Drawing.Size" 0 0
		PortalPaddingNumeric.Dock = dockStyle.Fill
		PortalPaddingNumeric.value = 0.25
		PortalPaddingNumeric.DecimalPlaces = 2
		PortalPaddingNumeric.Maximum = 100.0
		PortalPaddingNumeric.Minimum = 0.0
		PortalPaddingNumeric.Increment = 0.01
		PortalPaddingNumeric.AutoSize = true
		
		PortalPaddingTableLayout = dotNetObject "TableLayoutPanel"
		PortalPaddingTableLayout.ColumnCount = 2
		PortalPaddingTableLayout.RowCount = 1
		PortalPaddingTableLayout.Dock = dockStyle.Fill
		PortalPaddingTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		PortalPaddingTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 100)
		PortalPaddingTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Percent 70)
		PortalPaddingTableLayout.AutoSize = true
		
		PortalPaddingTableLayout.Controls.Add PortalPaddingLabel 0 0
		PortalPaddingTableLayout.Controls.Add PortalPaddingNumeric 1 0
		
		PortalCreationLabel = dotNetObject "Label"
		PortalCreationLabel.text = toUpper "Creation Method"
		PortalCreationLabel.Font = FontSmall
		PortalCreationLabel.TextAlign = (DotNetClass "System.Drawing.ContentAlignment").MiddleLeft
		
		PortalTraceCheckBox = dotNetObject "CheckBox"
		PortalTraceCheckBox.name = "PortalTraceCheckBox"
		PortalTraceCheckBox.text = toUpper "Trace"
		PortalTraceCheckBox.Font = FontSmall
		PortalTraceCheckBox.Dock = dockStyle.Fill
		PortalTraceCheckBox.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		PortalTraceCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
		PortalTraceCheckBox.FlatAppearance.CheckedBackColor = warningColour
		PortalTraceCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		PortalTraceCheckBox.checked = true
		PortalTraceCheckBox.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		PortalTraceCheckBox.AutoSize = true
		
		dotnet.addEventHandler PortalTraceCheckBox "click" dispatchPortalCreateCheck
		
		PortalPlaceCheckBox = dotNetObject "CheckBox"
		PortalPlaceCheckBox.name = "PortalPlaceCheckBox"
		PortalPlaceCheckBox.text = toUpper "Place"
		PortalPlaceCheckBox.Font = FontSmall
		PortalPlaceCheckBox.Dock = dockStyle.Fill
		PortalPlaceCheckBox.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		PortalPlaceCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
		PortalPlaceCheckBox.FlatAppearance.CheckedBackColor = warningColour
		PortalPlaceCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		PortalPlaceCheckBox.checked = false
		PortalPlaceCheckBox.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		PortalPlaceCheckBox.AutoSize = true
		
		dotnet.addEventHandler PortalPlaceCheckBox "click" dispatchPortalCreateCheck
		
		PortaVertexCheckBox = dotNetObject "CheckBox"
		PortaVertexCheckBox.name = "PortaVertexCheckBox"
		PortaVertexCheckBox.text = toUpper "Vertex"
		PortaVertexCheckBox.Font = FontSmall
		PortaVertexCheckBox.Dock = dockStyle.Fill
		PortaVertexCheckBox.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		PortaVertexCheckBox.FlatAppearance.MouseOverBackColor = mouseOverColour
		PortaVertexCheckBox.FlatAppearance.CheckedBackColor = warningColour
		PortaVertexCheckBox.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		PortaVertexCheckBox.checked = false
		PortaVertexCheckBox.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		PortaVertexCheckBox.AutoSize = true
		
		dotnet.addEventHandler PortaVertexCheckBox "click" dispatchPortalCreateCheck
		
		PortalCreationTypeTableLayout = dotNetObject "TableLayoutPanel"
		PortalCreationTypeTableLayout.ColumnCount = 3
		PortalCreationTypeTableLayout.RowCount = 1
		PortalCreationTypeTableLayout.Dock = dockStyle.Fill
		PortalCreationTypeTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		PortalCreationTypeTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 33)
		PortalCreationTypeTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 33)
		PortalCreationTypeTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 33)
		PortalCreationTypeTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		PortalCreationTypeTableLayout.AutoSize = true
		
		PortalCreationTypeTableLayout.Controls.Add PortalTraceCheckBox 0 0
		PortalCreationTypeTableLayout.Controls.Add PortalPlaceCheckBox 1 0
		PortalCreationTypeTableLayout.Controls.Add PortaVertexCheckBox 2 0
		
		PortalCreationTableLayout = dotNetObject "TableLayoutPanel"
		PortalCreationTableLayout.ColumnCount = 1
		PortalCreationTableLayout.RowCount = 2
		PortalCreationTableLayout.Dock = dockStyle.Fill
		PortalCreationTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		PortalCreationTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.percent 50)
		PortalCreationTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		PortalCreationTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		PortalCreationTableLayout.AutoSize = true
		
		PortalCreationTableLayout.Controls.Add PortalCreationLabel 0 0
		PortalCreationTableLayout.Controls.Add PortalCreationTypeTableLayout 0 1
		
		PortalCreate = dotNetObject "CheckBox"
		PortalCreate.name = "PortalCreate"
		PortalCreate.text = toUpper "Create Portal"
		PortalCreate.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		PortalCreate.BackColor = controlColour
		PortalCreate.FlatAppearance.MouseOverBackColor = mouseOverColour
		PortalCreate.Font = FontSmall
		PortalCreate.Dock = dockStyle.Fill
		PortalCreate.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		PortalCreate.FlatAppearance.CheckedBackColor = warningColour
		PortalCreate.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler PortalCreate "click" dispatchCreateClick
		
		PortalTableLayout = dotNetObject "TableLayoutPanel"
		PortalTableLayout.ColumnCount = 1
		PortalTableLayout.RowCount = 4
		PortalTableLayout.Dock = dockStyle.Fill
		PortalTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		PortalTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		PortalTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		PortalTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 48)
		PortalTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		PortalTableLayout.AutoSize = true
		
		PortalTableLayout.Controls.Add PortalPrefixTableLayout 0 0
		PortalTableLayout.Controls.Add PortalPaddingTableLayout 0 1
		PortalTableLayout.Controls.Add PortalCreationTableLayout 0 2
		PortalTableLayout.Controls.Add PortalCreate 0 3
		
		Portalgroup = dotNetObject "GroupBox"
		Portalgroup.Text = "Portals"
		Portalgroup.Dock = dockStyle.Fill
		Portalgroup.AutoSize = true
		Portalgroup.Controls.Add PortalTableLayout	
		
		LayersCreateButton = dotNetObject "Button"
		LayersCreateButton.name = "LayersCreateButton"
		LayersCreateButton.Font = FontSmall
		LayersCreateButton.Text = toUpper "Create Layers"
		LayersCreateButton.BackColor = controlColour
		LayersCreateButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		LayersCreateButton.FlatAppearance.CheckedBackColor = warningColour
		LayersCreateButton.Dock = dockStyle.fill
		LayersCreateButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		LayersCreateButton.AutoSize = true
		LayersCreateButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler LayersCreateButton "Click" dispatchLayersCreateClick
		
		LayersTableLayout = dotNetObject "TableLayoutPanel"
		LayersTableLayout.ColumnCount = 1
		LayersTableLayout.RowCount = 1
		LayersTableLayout.Dock = dockStyle.Fill
		LayersTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		LayersTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		LayersTableLayout.AutoSize = true
		
		LayersTableLayout.Controls.Add LayersCreateButton 0 0
		
		LayersGroup = dotNetObject "GroupBox"
		LayersGroup.Text = "Layers"
		LayersGroup.Dock = dockStyle.Fill
		LayersGroup.AutoSize = true
		LayersGroup.Controls.Add LayersTableLayout	
		
		createTableLayout.Controls.Add MILOgroup 0 0
		createTableLayout.Controls.Add MILORoomgroup 0 1
		createTableLayout.Controls.Add Portalgroup 0 2
		createTableLayout.Controls.Add LayersGroup 0 3
		
		createTableLayout
	),
	
	fn dispatchModeCheck s e =
	(
		init_RSL_MILOOps.modeCheck s e
	),
	
	fn modeCheck s e =
	(
		callbacks.removeScripts id:#RSL_MILOOps_callBacks
		
		if s.Checked then
		(
			case s.name of
			(
				default:
				(
					print s.name
				)
				"createCheckButton":
				(
					modifyCheckButton.checked = false
					displayCheckButton.checked = false
					
					if currentTool != undefined then currentTool.Dispose()
					currentTool = createControls()
					
					mainTableLayout.Controls.Add currentTool 0 2
					
					MILOOpsForm.Height = 458
				)
				"modifyCheckButton":
				(
					callbacks.addScript #selectionSetChanged "init_RSL_MILOOps.cb_RSL_MILOOpsSelectionChanged()" id:#RSL_MILOOps_callBacks
					
					createCheckButton.checked = false
					displayCheckButton.checked = false
					
					if currentTool != undefined then currentTool.Dispose()
					currentTool = modifyControls()
					
					mainTableLayout.Controls.Add currentTool 0 2
					
					MILOOpsForm.Height = 530
				)
				"displayCheckButton":
				(
					createCheckButton.checked = false
					modifyCheckButton.checked = false
					
					if currentTool != undefined then currentTool.Dispose()
					currentTool = displayControls()
					
					mainTableLayout.Controls.Add currentTool 0 2
					
					MILOOpsForm.Height = 515
				)
	-- 			"toolStripQuitButton":
	-- 			(
	-- 				MILOOpsForm.Close()
	-- 			)
			)
		)
		else
		(
			if currentTool != undefined then currentTool.Dispose()
			MILOOpsForm.Height = 82
		)
	),
	
	fn dispatchRedrawTimerTick s e =
	(
		init_RSL_MILOOps.redrawTimerTick s e
	),
	
	fn redrawTimerTick s e =
	(
		redrawViews()
	),
	
	fn dispatchOnFormClosing s e =
	(
		init_RSL_MILOOps.onFormClosing s e
	),
	
	fn onFormClosing s e =
	(
		redrawTimer.enabled = false
		
		callbacks.removeScripts id:#RSL_MILOOps_callBacks
		
		unregisterRedrawViewsCallback cb_drawFirstAndSecond
		unRegisterRedrawViewsCallback cb_drawMarkers
		unRegisterRedrawViewsCallback cb_drawLinks
		completeRedraw()
		
		writeLocalConfigINI()
	),
	
	fn dispatchOnFormResize s e =
	(
		init_RSL_MILOOps.formResize s e
	),
	
	fn formResize s e =
	(
		if modifyListView != undefined then
		(
			try
			(
				modifyListView.columns.Item[0].width = modifyListView.width - 8
			)
			catch()
		)
	),
	
	fn dispatchHelpButtonPressed s e =
	(
		init_RSL_MILOOps.helpButtonPressed s e
	),
	
	fn helpButtonPressed s e =
	(
		ShellLaunch helpLink ""
	),
	
	fn createForm = 
	(
		clearListener()
		
		MILOOpsForm = dotNetObject "MaxCustomControls.MaxForm"
		MILOOpsForm.Size = dotNetObject "System.Drawing.Size" 212 82
		MILOOpsForm.MinimumSize = dotNetObject "System.Drawing.Size" 212 82
		MILOOpsForm.FormBorderStyle = formBorderStyle.SizableToolWindow --FixedToolWindow --SizableToolWindow
		MILOOpsForm.Name = "MILOOpsForm"
		MILOOpsForm.Text = (" RS MILO Operations")
		MILOOpsForm.ShowInTaskbar = False
		MILOOpsForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		
		dotnet.addEventHandler MILOOpsForm "FormClosing" dispatchOnFormClosing
		dotnet.addEventHandler MILOOpsForm "Resize" dispatchOnFormResize
		
		mainTableLayout = dotNetObject "TableLayoutPanel"
		mainTableLayout.ColumnCount = 1
		mainTableLayout.RowCount = 3
		mainTableLayout.Dock = dockStyle.Fill
		mainTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 24)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.Absolute 32)
		mainTableLayout.RowStyles.add (dotNetObject "System.Windows.Forms.RowStyle" sizeType.percent 75)
		mainTableLayout.CellBorderStyle = (dotNetClass "TableLayoutPanelCellBorderStyle").None  --Single
		
		modeButtonsTableLayout = dotNetObject "TableLayoutPanel"
		modeButtonsTableLayout.ColumnCount = 3
		modeButtonsTableLayout.RowCount = 1
		modeButtonsTableLayout.Dock = dockStyle.Fill
		modeButtonsTableLayout.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		modeButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 64)
		modeButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 64)
		modeButtonsTableLayout.ColumnStyles.add (dotNetObject "System.Windows.Forms.ColumnStyle" sizeType.Absolute 64)
		modeButtonsTableLayout.AutoSize = true
		
		helpButton = dotNetObject "Button"
		helpButton.text = toUpper "Help"
		helpButton.Font = FontSmall
		helpButton.BackColor = controlColour
		helpButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		helpButton.FlatAppearance.CheckedBackColor = warningColour
		helpButton.Dock = dockStyle.fill
		helpButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		helpButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat
		helpButton.AutoSize = true
		helpButton.AutoSizeMode = (dotNetClass "System.Windows.Forms.AutoSizeMode").GrowAndShrink
		
		dotnet.addEventHandler helpButton "click" dispatchHelpButtonPressed
		
		createCheckButton = dotNetObject "CheckBox"
		createCheckButton.name = "createCheckButton"
		createCheckButton.text = toUpper "Create"
		createCheckButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		createCheckButton.BackColor = controlColour
-- 		createCheckButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		createCheckButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		createCheckButton.FlatAppearance.CheckedBackColor = warningColour
		createCheckButton.Font = FontSmall
		createCheckButton.Dock = dockStyle.Fill
		createCheckButton.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		createCheckButton.FlatAppearance.CheckedBackColor = warningColour
		createCheckButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler createCheckButton "click" dispatchModeCheck
		
		modifyCheckButton = dotNetObject "CheckBox"
		modifyCheckButton.name = "modifyCheckButton"
		modifyCheckButton.text = toUpper "Modify"
		modifyCheckButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		modifyCheckButton.BackColor = controlColour
-- 		modifyCheckButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		modifyCheckButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		modifyCheckButton.FlatAppearance.CheckedBackColor = warningColour
		modifyCheckButton.Font = FontSmall
		modifyCheckButton.Dock = dockStyle.Fill
		modifyCheckButton.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		modifyCheckButton.FlatAppearance.CheckedBackColor = warningColour
		modifyCheckButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler modifyCheckButton "click" dispatchModeCheck
		
		displayCheckButton = dotNetObject "CheckBox"
		displayCheckButton.name = "displayCheckButton"
		displayCheckButton.text = toUpper "Display"
		displayCheckButton.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
		displayCheckButton.BackColor = controlColour
-- 		displayCheckButton.Margin = dotNetObject "System.Windows.Forms.Padding" 1
		displayCheckButton.FlatAppearance.MouseOverBackColor = mouseOverColour
		displayCheckButton.FlatAppearance.CheckedBackColor = warningColour
		displayCheckButton.Font = FontSmall
		displayCheckButton.Dock = dockStyle.Fill
		displayCheckButton.Appearance = (dotNetClass "System.Windows.Forms.Appearance").Button
		displayCheckButton.FlatAppearance.CheckedBackColor = warningColour
		displayCheckButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Flat --System
		
		dotnet.addEventHandler displayCheckButton "click" dispatchModeCheck
		
		modeButtonsTableLayout.Controls.Add createCheckButton 0 0
		modeButtonsTableLayout.Controls.Add modifyCheckButton 1 0
		modeButtonsTableLayout.Controls.Add displayCheckButton 2 0
		
		redrawTimer = dotNetObject "Timer"
		redrawTimer.Interval = 66
		
		dotnet.addEventHandler redrawTimer "Tick" dispatchRedrawTimerTick
		
		mainTableLayout.Controls.Add helpButton 0 0
		mainTableLayout.Controls.Add modeButtonsTableLayout 0 1
		
		MILOOpsForm.Controls.Add mainTableLayout
		
		readLocalConfigINI()
		
		MILOOpsForm.ShowModeless()
		
		MILOOpsForm
	)
)

if MILOOps_Form != undefined then
(
	MILOOps_Form.Close()
)

init_RSL_MILOOps = RSL_MILOOps()

MILOOps_Form = init_RSL_MILOOps.createForm()