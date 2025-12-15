--MrSkeleton version 2.0
--Matt Rennie
--August 2013
--Tool to build skeletonns via marker nodes.
--Will also have functionality for creating expressions

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

filein "rockstar/export/settings.ms" -- This is fast

-- Figure out the project
theProjectRoot = RsConfigGetProjRootDir()
theProject = RSConfigGetProjectName()
theWildWest = RsConfigGetWildWestDir()

theProjectConfig = RsConfigGetProjBinConfigDir()

toolsRoot = RsConfigGetToolsRootDir()

filein (theWildWest + "script/3dsMax/_config_files/Wildwest_header.ms")

filein (theWildWest + "script/3dsMax/_common_functions/FN_RSTA_Perforce.ms")

filein (theWildWest + "script/3dsMax/_common_functions/FN_RSTA_Rigging.ms")

filein (theWildWest + "script/3dsMax/_common_functions/FN_RSTA_UI.ms")
filein (theWildWest + "script/3dsMax/Characters/Rigging/usefulScripts/removeEmptyScalarTargets.ms")	
filein (theWildWest + "script/3dsMax/Characters/Rigging/usefulScripts/RSTA_convertOldJoystickToNew.ms")
filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/expressionExport/mrExpression_Export.ms")
filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/expressionExport/mrExpression_Import.ms")
filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/expressionExport/mrExpression_CutPasteController.ms")
-- "X:/gta5/tools_ng/wildwest/script/3dsMax/Characters/Rigging/mrSkeleton_v2/expressionExport/expressionCeate_functions.ms"
-- filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/expressionExport/expressionCreate_functions.ms")

expressionCreate_UIWidth = 360
expressionCreate_UIHeight = 850

initChkHeight = 85 --used to make it easier to place the checkboxes vertically. This can go negative
initChkWidth = 0

textInputValue = undefined
textInput_UI = undefined
driverOrReceiver = undefined
index = undefined

global expressionPresetPath = rsMakeSafeSlashes (theProjectRoot + "art/CHANGEME/Prop/Expressions/")



-- global expSelection = "None"

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

fn RSTA_makeSafeSpaces str = 
(
	for c = str.count to 1 by -1 do
	(
		if str[c] == " " do
		(
			str[c] = "_"
		)
	)
	return str
)

fn RSTA_testPickedObjNameForSpace str = 
(
	validName = true
	for c = str.count to 1 by -1 do
	(
		if str[c] == " " do
		(
			validName = false
		)
	)
	return validName
)

fn RSTA_formatTextBoxB tb tb2 =
(
	tb.multiline = true
	tb.wordwrap = true
	tb.acceptsreturn = true
	tb.scrollbars = (dotnetclass "System.Windows.Forms.ScrollBars").vertical	
	tb.scrollbars = (dotnetclass "System.Windows.Forms.ScrollBars").horizontal
	
	tb2.multiline = true
	tb2.wordwrap = true
	tb2.acceptsreturn = true
	tb2.scrollbars = (dotnetclass "System.Windows.Forms.ScrollBars").vertical	
	tb2.scrollbars = (dotnetclass "System.Windows.Forms.ScrollBars").horizontal		
	
	tb.text = ::subRollNodePick.driverStringViewer
	tb2.text = ::subRollNodePick.driverStringExpr
)	

fn RSTA_buildHydraulicRam driver receiver =
(
	--ok we need to make 2 joints one for driver and one for receiver
	--link the joints to their respective parent
	--freeze their transforms and then add lookats
	--then set thier length to be:  half the distance between the driver and receiver
	
	--driver will be the cylinder parts
	--receiver will be the piston part
	
	local zaxis = [0,-1,0]
	
	local driverBone = BoneSys.createBone [0,0,0] [1,0,0] zaxis
	
	driverBone.transform = driver.transform
	driverBone.parent = driver
	driverBone.name = (driver.name+"_HydraulicCylinder")
	
	local receiverBone = BoneSys.createBone [0,0,0] [1,0,0] zaxis
	
	receiverBone.transform = receiver.transform
	receiverBone.parent = receiver	
	receiverBone.name = (receiver.name+"_HydraulicPiston")
	
	dist = distance driver receiver
	
	driverBone.length = dist / 2
	driverBone.width = driverBone.length / 6
	receiverBone.length = dist / 2
	receiverBone.width = receiverBone.length / 6
	
	select driverBone
	selectMore receiverBone
	
	RSTA_FreezeTransform()
	
	RSTA_createAimConstraint driverBone receiver receiver
	
	RSTA_createAimConstraint receiverBone driver driver
)

fn RSTA_enableExprText = 
(	
	local drvName = undefined
	local drvType = undefined
	local drvTypeExpr = undefined
	local drvAxis = undefined
	local rcvName = undefined
	local rcvType = undefined
	local rcvTypeExpr = undefined
	local rcvAxis = undefined
	
	::subRollNodePick.driverType = ::subRollNodePick.radDriverType.state
-- 	::subRollNodePick.driverAxis = ::subRollNodePick.radDriverAxis.state
	
	::subRollNodePick.receiverType = ::subRollNodePick.radReceiverType.state
-- 	::subRollNodePick.receiverAxis = ::subRollNodePick.radReceiverAxis.state	
	
-- 	if ::subRollNodePick.driverType == 1 then
-- 	(
-- 		--trans
-- 		drvType = "Translate"
-- 		drvTypeExpr = "Translate"

-- 		
-- 		format ("drvType set to Translate")
-- 	)
-- 	else
-- 	(
-- 		if ::subRollNodePick.driverType == 2 then
-- 		( --rot
-- 			drvType = "Rotate"
-- 			drvTypeExpr = "Rotation"
-- 			format ("drvType set to Rotation")
-- 		)
-- 		else
-- 		(
-- 			drvType = "Scale"
-- 			drvTypeExpr = "Scale"
-- 			format ("drvType set to Scale")
-- 		)
-- 	)
-- 	if ::subRollNodePick.driverAxis == 1 then
-- 	(
-- 		--trans
-- 		drvAxis = "X"
-- 	)
-- 	else
-- 	(
-- 		if ::subRollNodePick.driverAxis == 2 then
-- 		( --rot
-- 			drvAxis = "Y"
-- 		)
-- 		else
-- 		(
-- 			drvAxis = "Z"
-- 		)
-- 	)	

-- 	if ::subRollNodePick.radReceiverType.state == 1 then
-- 	(
-- 		--trans
-- 		rcvType = "Translate"
-- 		rcvTypeExpr = "Translate"
-- 	)
-- 	else
-- 	(
-- 		if ::subRollNodePick.radReceiverType.state == 2 then
-- 		( --rot
-- 			rcvType = "Rotate"
-- 			rcvTypeExpr = "Rotation"
-- 		)
-- 		else
-- 		(
-- 			rcvType = "Scale"
-- 			rcvTypeExpr = "Scale"
-- 		)
-- 	)
-- 	if ::subRollNodePick.radReceiverAxis.state == 1 then
-- 	(
-- 		--trans
-- 		rcvAxis = "X"
-- 	)
-- 	else
-- 	(
-- 		if ::subRollNodePick.radReceiverAxis.state == 2 then
-- 		( --rot
-- 			rcvAxis = "Y"
-- 		)
-- 		else
-- 		(
-- 			rcvAxis = "Z"
-- 		)
-- 	)		
	
	if ::subRollNodePick.radDriverType.state == 1 do
	(
		drvType = "Translate"
		drvTypeExpr = "Translate"
		drvAxis = "X"
		
		format ("Picked drv trans X\n")
	)
	if ::subRollNodePick.radDriverType.state == 2 do
	(
		drvType = "Translate"
		drvTypeExpr = "Translate"
		drvAxis = "Y"
		
		format ("Picked drv trans Y\n")
	)
	if ::subRollNodePick.radDriverType.state == 3 do
	(
		drvType = "Translate"
		drvTypeExpr = "Translate"
		drvAxis = "Z"
		format ("Picked drv trans Z\n")
	)
	if ::subRollNodePick.radDriverType.state == 4 do
	(
		drvType = "Rotate"
		drvTypeExpr = "Rotation"
		drvAxis = "X"
		format ("Picked drv rot X\n")
	)
	if ::subRollNodePick.radDriverType.state == 5 do
	(
		drvType = "Rotate"
		drvTypeExpr = "Rotation"
		drvAxis = "Y"
		format ("Picked drv rot Y\n")
	)
	if ::subRollNodePick.radDriverType.state == 6 do
	(
		drvType = "Rotate"
		drvTypeExpr = "Rotation"
		drvAxis = "Z"
		format ("Picked drv rot Z\n")
	)
	if ::subRollNodePick.radDriverType.state == 7 do
	(
		drvType = "Scale"
		drvTypeExpr = "Scale"
		drvAxis = "X"
		format ("Picked drv Scale X\n")
	)
	if ::subRollNodePick.radDriverType.state == 8 do
	(
		drvType = "Scale"
		drvTypeExpr = "Scale"
		drvAxis = "Y"
		format ("Picked drv Scale Y\n")
	)
	if ::subRollNodePick.radDriverType.state == 9 do
	(
		drvType = "Scale"
		drvTypeExpr = "Scale"
		drvAxis = "Z"
		format ("Picked drv Scale Z\n")
	)	

	if ::subRollNodePick.radReceiverType.state == 1 do
	(
		rcvType = "Translate"
		rcvTypeExpr = "Translate"
		rcvAxis = "X"
		format ("Picked rcv trans X\n")
	)
	if ::subRollNodePick.radReceiverType.state == 2 do
	(
		rcvType = "Translate"
		rcvTypeExpr = "Translate"
		rcvAxis = "Y"
		format ("Picked rcv trans Y\n")
	)
	if ::subRollNodePick.radReceiverType.state == 3 do
	(
		rcvType = "Translate"
		rcvTypeExpr = "Translate"
		rcvAxis = "Z"
		format ("Picked rcv trans Z\n")
	)
	if ::subRollNodePick.radReceiverType.state == 4 do
	(
		rcvType = "Rotate"
		rcvTypeExpr = "Rotation"
		rcvAxis = "X"
		format ("Picked rcv Rot X\n")
	)
	if ::subRollNodePick.radReceiverType.state == 5 do
	(
		rcvType = "Rotate"
		rcvTypeExpr = "Rotation"
		rcvAxis = "Y"
		format ("Picked rcv Rot Y\n")
	)
	if ::subRollNodePick.radReceiverType.state == 6 do
	(
		rcvType = "Rotate"
		rcvTypeExpr = "Rotation"
		rcvAxis = "Z"
		format ("Picked rcv Rot Z\n")
	)
	if ::subRollNodePick.radReceiverType.state == 7 do
	(
		rcvType = "Scale"
		rcvTypeExpr = "Scale"
		rcvAxis = "X"
		format ("Picked rcv Scale X\n")
	)
	if ::subRollNodePick.radReceiverType.state == 8 do
	(
		rcvType = "Scale"
		rcvTypeExpr = "Scale"
		rcvAxis = "Y"
		format ("Picked rcv Scale Y\n")
	)
	if ::subRollNodePick.radReceiverType.state == 9 do
	(
		rcvType = "Scale"
		rcvTypeExpr = "Scale"
		rcvAxis = "Z"
		format ("Picked rcv Scale Z\n")
	)	
	
	::subRollNodePick.driverAxis = drvAxis	
	::subRollNodePick.receiverAxis = rcvAxis	
	
	
	if ::subRollNodePick.driver == undefined then
	(
		drvName = "NoDriverPicked"
	)
	else
	(
		if (isValidNode ::subRollNodePick.driver ) then
		(
			drvName = ::subRollNodePick.driver.name
		)
		else
		(
			format ("Driver was invalid...\n")
			::subRollNodePick.driver = undefined
			drvName = "NoDriverPicked"
			RSTA_enableExprText()
		)
	)	
	if ::subRollNodePick.receiver == undefined then
	(
		rcvName = "NoReceiverPicked"
	)
	else
	(
		if (isValidNode ::subRollNodePick.receiver) then
		(
			rcvName = ::subRollNodePick.receiver.name
		)
		else
		(
			::subRollNodePick.receiver = undefined
			rcvName = "NoReceiverPicked"
			RSTA_enableExprText()
		)
	)
	
	
	::subRollNodePick.driverTypeString = drvType	
	::subRollNodePick.driverTypeExpr = drvTypeExpr
	::subRollNodePick.driverAxisString = drvAxis
	
	::subRollNodePick.receiverTypeString = rcvType	
	::subRollNodePick.receiverTypeExpr = rcvTypeExpr
	::subRollNodePick.receiverAxisString = rcvAxis	
		
	::subRollNodePick.txtDriverName.text = drvName
	::subRollNodePick.txtReceiverName.text = rcvName
	
	::subRollNodePick.driverStringViewer = ("When you "+drvType+" "+drvName+" in the "+drvAxis+" axis ")
	::subRollNodePick.driverStringExpr = (drvName+"_"+drvAxis+"_"+drvTypeExpr)
	
	::subRollNodePick.receiverStringViewer = ("you will "+rcvType+" "+rcvName+" in the "+rcvAxis+" axis")
	::subRollNodePick.receiverStringExpr = (rcvName+"_"+rcvAxis+"_"+rcvTypeExpr)

	if ::subRollNodePick.driver != undefined then
	(
		if ::subRollNodePick.driverAxis != undefined then
		(
			if subRollNodePick.receiver != undefined then
			(
-- 				if subRollNodePick.receiverAxis != undefined do
-- 				(
					::subRollExpressionType.ddlExpType.enabled = true
					
					if ::subRollExpressionType.expSelection != undefined then
					(
						::subRollExpressionText.txtFriendlyExpressionText.enabled = true
						::subRollExpressionText.btnCreateExpression.enabled = true
						::subRollExpressionText.txtRawExpressionText.enabled = true
					)
					else
					(
						::subRollExpressionText.txtFriendlyExpressionText.enabled = true
						::subRollExpressionText.btnCreateExpression.enabled = true
						
						::subRollExpressionText.txtRawExpressionText.enabled = true
					)
-- 				)
			)
			else
			(
				format "subRollNodePick.receiver == undefined\n"
			)
		)
		else
		(
			format "subRollNodePick.driverAxis == undefined\n"
		)
	)
	else
	(
		format ("subRollNodePick.driver == undefined\n")
	)
	
	::subRollExpressionText.txtFriendlyExpressionText.text = (::subRollNodePick.driverStringViewer + ::subRollNodePick.receiverStringViewer )
	::subRollExpressionText.txtRawExpressionText.text = (::subRollNodePick.driverStringExpr)--	+" "+ ::subRollNodePick.receiverStringExpr	)
	
	--hack to try and get the expressiojn text shit working properly when changing radio buttons after expression type set
	
	::subRollExpressionType.RSTA_updateSpinnerValue ::subRollExpressionType.expSelection 
)

fn RSTA_syncPresetFolder expressionPresetPath = 
(
	filesToSync =  getFilesRecursive expressionPresetPath "*.*"
		
	WWP4vSync filesToSync
	
-- 	pathDirs = getDirectories
)

fn RSTA_SaveExpressionFile driverNode receiverNode = 
(
	global missingDriverObjects = #() --used to store missing objects required in the expressions
	global exprXmlFile = undefined -- used to store the name of the file the expressions will be saved to
	global expressionObjects = #() --used to store which objects are epression driven
	global ancilliaryLookAtNodes = #() --used to store look at targets / up vector nodes
	global caDriverObjects = #()
	global final_expressionData = #()--used to store all expression data
	global final_springData = #()--used to store all spring data
	global final_lookAtData = #() --used to store all lookAtData
	global final_customAttrData = #() --used to store all custom attribute info
	global controllersToZero = #() --used to store all expression controllers. We use this to zero their weights on export and then set back to 100%
	
	local exprSaveFile = undefined
	if exprSaveFile == undefined then
	(
		local exprSaveFile = getSaveFileName caption:"ExpressionXML File" types:"XML Data (*.xml)|*.xml|All Files (*.*)|*.*|" filename:expressionPresetPath
	)	
	
	local initialSelection = selection as array
	select receiverNode
	
	RSTA_SaveExpressions exprSaveFile driverNode receiverNode  
	
	RSTA_addEditFileInPerforce exprSaveFile
	
	select initialSelection
)

fn RSTA_LoadExpressionFile preserveExistingExpressionsVal = 
(
	global missingDriverObjects = #() --used to store missing objects required in the expressions
	global exprXmlFile = undefined -- used to store the name of the file the expressions will be saved to
	global expressionObjects = #() --used to store which objects are epression driven
	global ancilliaryLookAtNodes = #() --used to store look at targets / up vector nodes
	global caDriverObjects = #()
	global final_expressionData = #()--used to store all expression data
	global final_springData = #()--used to store all spring data
	global final_lookAtData = #() --used to store all lookAtData
	global final_customAttrData = #() --used to store all custom attribute info
	global controllersToZero = #() --used to store all expression controllers. We use this to zero their weights on export and then set back to 100%		

	local forceDeleteSprings = false
	local preserveExistingBonesVal = true
	local loadAsThreeLateral = false
	
	global forcePresetPath = expressionPresetPath
	
	RSTA_LoadExpressions expressionPresetPath forceDeleteSprings preserveExistingExpressionsVal preserveExistingBonesVal loadAsThreeLateral	
)

fn RSTA_JoystickCreateBox = 
(
	if textInput_UI != undefined then destroyDialog textInput_UI
	
	rollout textInput_UI "Node Name" --this is the main rollout that contains all the tabs and sub rollouts.
	(
		local jstylePick = undefined
		editText txtFriendlyExpressionText "Name:" text:"" pos:[5,10] width: 180 height:25
		-- style (Square =1, Vertical=2, Horizontal=3)
		dropDownList ddlJsType "Joystick Type" pos:[5,(txtFriendlyExpressionText.height+12)] width:180 height:25 items:#("Square", "Vertical", "Horizontal")
		
		button btn_AcceptValue "OK" pos:[5,(ddlJsType.pos[2] + 30)] width:85
		button btn_Cancel "Cancel" pos:[(btn_AcceptValue.pos[1]+75 + 20),btn_AcceptValue.pos[2]] width:85
		
		on textInput_UI open do 
		(
			jStyle = 1
		)
		
		on textInput_UI.txtFriendlyExpressionText changed txt do
		(
			textInputValue = txt
		)
		
		on ddlJsType selected i do
		(		
			jstylePick = ddlJsType.items[i]
			jstyle = i 
			format "You selected '%'!\n" ddlJsType.items[i]
		)			
		
		on btn_AcceptValue pressed do 
		(
			textInputValue = txtFriendlyExpressionText.text
			format ("textInputValue: "+(textInputValue as string)+"\n")
			
			jsn = textInputValue
			jstyle = ddlJsType.selection			
			jPos = [0,0,0]			
			scaleIt = [1,1,1]
			
			if jsn != undefined do 
			(		
				format ("driverOrReceiver: "+(driverOrReceiver as string)+"\n")
				
				if driverOrReceiver == 1 then
				(
					local drv = RSTA_createJoystick jsn jstyle jpos scaleit
					::subRollNodePick.driver = drv
				
-- 					::subRollNodePick.driverName = jsn
					--subRollNodePick.driverP1 = subRollNodePick.driver.Name
					--subRollNodePick.driverP2 = "undefined"
					
-- 					::subRollExpressionText.txtFriendlyExpressionText.text = (subRollNodePick.driverP1+"_"+subRollNodePick.driverP2)
					RSTA_enableExprText()
					subRollNodePick.txtDriverName.text = jsn
				)
				else
				(
					subRollNodePick.receiver = RSTA_createJoystick jsn jstyle jpos scaleit
				
					subRollNodePick.txtReceiverName.text = subRollNodePick.receiver.name					
				)
				
				driverOrReceiver = undefined
				destroyDialog textInput_UI
			)
		)			
		
		on btn_Cancel pressed do 
		(
			textInputValue = undefined
			format ("textInputValue: "+(textInputValue as string)+"\n")
			driverOrReceiver = undefined
			destroyDialog textInput_UI
		)
		
		on textInput_UI close do 
		(
			return textInputValue
		)
	)
	createDialog textInput_UI width:200 height:120 style:#(#style_titlebar, #style_border, #style_sysmenu)
)

fn RSTA_freezeSpecificControl receiverTransType receiver = 
(
	if toLower(receiverTransType) == toLower("Position.controller") do
	(
		format ("Froze position on "+receiver.name+"\n")
		-- freeze position
		receiver.position.controller = Bezier_Position() 			
		receiver.position.controller = position_list() 			
		receiver.position.controller.available.controller = Position_XYZ() 	

		/* "Localization on" */  
				
		receiver.position.controller.setname 1 "Frozen Position" 	
		receiver.position.controller.setname 2 "Zero Pos XYZ" 			
		
		/* "Localization off" */  
		
		receiver.position.controller.SetActive 2 		

		-- position to zero
		receiver.Position.controller[2].x_Position = 0
		receiver.Position.controller[2].y_Position = 0
		receiver.Position.controller[2].z_Position = 0
	)
	if toLower(receiverTransType) == toLower("Rotation.controller") do
	(
		format ("Froze Rotation on "+receiver.name+"\n")
		-- freeze rotation		
		receiver.rotation.controller = Euler_Xyz() 		
		receiver.rotation.controller = Rotation_list() 			
		receiver.rotation.controller.available.controller = Euler_xyz() 		
		
		/* "Localization on" */  
	
		receiver.rotation.controller.setname 1 "Frozen Rotation" 		
		receiver.rotation.controller.setname 2 "Zero Euler XYZ" 		
	
		/* "Localization off" */  
		
		receiver.rotation.controller.SetActive 2 	
	)	
	if toLower(receiverTransType) == toLower("Scale.controller") do
	(
		format ("Froze Scale on "+receiver.name+"\n")
		-- freeze scale
		receiver.scale.controller = Bezier_Scale() 			
		receiver.scale.controller = scale_list() 			
		receiver.scale.controller.available.controller = ScaleXYZ() 	
				
		receiver.scale.controller.setname 1 "Frozen Scale" 	
		receiver.scale.controller.setname 2 "Zero Scale XYZ" 			
		
		receiver.scale.controller.SetActive 2 		

		-- scale to zero
		receiver.scale.controller[2].x_Scale = 100
		receiver.scale.controller[2].y_Scale = 100
		receiver.scale.controller[2].z_Scale = 100
	)			
)

fn RSTA_addLookAt_ExpressionCreate driver receiver preserveContVal=
(
	print ("Tring to add lookat to "+receiver.name+" with "+driver.name+"as target")
	
	if preserveContVal != true then
	(
		format "Not preserving controllers\n"
		
		local receiverTransType  = "Rotation.controller"
		RSTA_freezeSpecificControl receiverTransType receiver
	)
	else
	(
		format "Preserving controllers\n"
	)		
	
	local newLookat = receiver.rotation.controller.Available.controller = LookAt_Constraint ()
	newLookAt.appendTarget driver 50	
)

fn RSTA_addExpression_ExpressionCreate driver driverAxis receiver receiverAxis expressionText preserveContVal =
(				
	local newfcStr = undefined
	local driverTrans = undefined
	local driverAxisValue = undefined
	local receiverTrans = undefined
	local receiverTransValue = undefined
	local SVN = undefined
	local fjString = undefined
	local fjStr = undefined
		
	if (substring driverAxis 3 5) == "Trans" then
	(
		driverTransType = "position.controller"
	)
	else
	(
		if (substring driverAxis 3 3) == "Rot" then
		(
			driverTransType = "rotation.controller"
		)
		else
		(
			driverTransType = "scale.controller"
		)
	)
	
	if (substring receiverAxis 3 3) == "Rot" then
	(
		receiverTransType = "rotation.controller"
	)
	else
	(
		if (substring receiverAxis 3 3) == "Tra" then
		(
			receiverTransType = "position.controller"
		)
		else
		(
			receiverTransType = "scale.controller"
		)
	)
	
	if preserveContVal != true then
	(
		format "Not preserving controllers\n"
		
		format ("receiverTransType: "+receiverTransType+"\n")
		RSTA_freezeSpecificControl receiverTransType receiver
-- 		if toLower(receiverTransType) == toLower("Position.controller") do
-- 		(
-- 			-- freeze position
-- 			receiver.position.controller = Bezier_Position() 			
-- 			receiver.position.controller = position_list() 			
-- 			receiver.position.controller.available.controller = Position_XYZ() 	

-- 			/* "Localization on" */  
-- 					
-- 			receiver.position.controller.setname 1 "Frozen Position" 	
-- 			receiver.position.controller.setname 2 "Zero Pos XYZ" 			
-- 			
-- 			/* "Localization off" */  
-- 			
-- 			receiver.position.controller.SetActive 2 		

-- 			-- position to zero
-- 			receiver.Position.controller[2].x_Position = 0
-- 			receiver.Position.controller[2].y_Position = 0
-- 			receiver.Position.controller[2].z_Position = 0
-- 		)
-- 		if toLower(receiverTransType) == toLower("Rotation.controller") do
-- 		(
-- 			-- freeze rotation		
-- 			receiver.rotation.controller = Euler_Xyz() 		
-- 			receiver.rotation.controller = Rotation_list() 			
-- 			receiver.rotation.controller.available.controller = Euler_xyz() 		
-- 			
-- 			/* "Localization on" */  
-- 		
-- 			receiver.rotation.controller.setname 1 "Frozen Rotation" 		
-- 			receiver.rotation.controller.setname 2 "Zero Euler XYZ" 		
-- 		
-- 			/* "Localization off" */  
-- 			
-- 			receiver.rotation.controller.SetActive 2 	
-- 		)	
-- 		if toLower(receiverTransType) == toLower("Scale.controller") do
-- 		(
-- 			-- freeze scale
-- 			receiver.scale.controller = Bezier_Scale() 			
-- 			receiver.scale.controller = scale_list() 			
-- 			receiver.scale.controller.available.controller = ScaleXYZ() 	
-- 					
-- 			receiver.scale.controller.setname 1 "Frozen Scale" 	
-- 			receiver.scale.controller.setname 2 "Zero Scale XYZ" 			
-- 			
-- 			receiver.scale.controller.SetActive 2 		

-- 			-- scale to zero
-- 			receiver.scale.controller[2].x_Scale = 100
-- 			receiver.scale.controller[2].y_Scale = 100
-- 			receiver.scale.controller[2].z_Scale = 100
-- 		)				
	)
	else
	(
		format "Preserving controllers\n"
	)				
	
	driverTransValue = (substring driverAxis 1 1)
	receiverTransValue = (substring receiverAxis 1 1)

	if driverTransType == "rotation.controller" do
	(
		if (driver.rotation.controller as string) != "Controller:Euler_XYZ" then
		(				
			controllerNumberdriver = driver.rotation.controller.count
		)
		else
		(
			controllerNumberdriver = "notList"
		)
	)
	if driverTransType == "position.controller" do
	(
		if (driver.position.controller as string) != "Controller:Position_XYZ" then
		(
			controllerNumberdriver = driver.position.controller.count				
		)
		else
		(
			controllerNumberdriver = "notList"
		)
	)
	if driverTransType == "scale.controller" do
	(
		if (driver.scale.controller as string) != "Controller:ScaleXYZ" then
		(
			controllerNumberdriver = driver.scale.controller.count				
		)
		else
		(
			controllerNumberdriver = "notList"
		)
	)
	
	if receiverTransType == "rotation.controller" do
	(
		if (receiver.rotation.controller as string) != "Controller:Euler_XYZ" then
		(	
			receiver.rotation.controller.Available.controller = Euler_XYZ () --add a new euler controller onto the object so we can add a float expression
			controllerNumberReceiver = receiver.rotation.controller.count
		)
		else
		(
			controllerNumberReceiver = "notList"
		)
	)
	if receiverTransType == "position.controller" do
	(
		if (receiver.position.controller as string) != "Controller:Position_XYZ" then
		(
			receiver.position.controller.Available.controller = Position_XYZ () --add a new pos controller onto the object so we can add a float expression
			controllerNumberReceiver = receiver.position.controller.count				
		)
		else
		(
			controllerNumberReceiver = "notList"
		)
	)
	if receiverTransType == "scale.controller" do
	(
		if (receiver.scale.controller as string) != "Controller:ScaleXYZ" then
		(
			receiver.scale.controller.Available.controller = ScaleXYZ () --add a new pos controller onto the object so we can add a float expression
			controllerNumberReceiver = receiver.scale.controller.count				
		)
		else
		(
			controllerNumberReceiver = "notList"
		)
	)

	if controllerNumberReceiver != "notList" then
	(
		fcStr = ("$"+receiver.name+"."+receiverTransType+"["+(controllerNumberReceiver as string)+"].controller."+receiverTransValue+"_"+receiverTransType+" = Float_Expression ()")
			execute fcStr
		fcStr = ("$"+receiver.name+"."+receiverTransType+"["+(controllerNumberReceiver as string)+"].controller."+receiverTransValue+"_"+receiverTransType)
		newfcStr = execute fcStr
	)
	else
	(
		fcStr = ("$"+receiver.name+"."+receiverTransType+"."+receiverTransValue+"_"+receiverTransType+" = Float_Expression ()")
			execute fcStr
		fcStr = ("$"+receiver.name+"."+receiverTransType+"."+receiverTransValue+"_"+receiverTransType)
		newfcStr = execute fcStr
	)
				
	if controllerNumberDriver != "notList" then
	(				
		driverString = ("$"+driver.name+"."+driverTransType+"["+(controllerNumberDriver as string)+"].controller."+driverTransValue+"_"+driverTransType)
			driverStr = execute driverString
	)
	else
	(
		driverString = ("$"+driver.name+"."+driverTransType+"."+driverTransValue+"_"+driverTransType)
			driverStr = execute driverString
	)

	SVN = (driver.name+ "_"+driverAxis)
	format ("SVN: "+SVN+"\n")
	
	newfcStr.AddScalarTarget SVN driverStr --add scalar pointing to the translation of the joystick object

	newfcStr.SetExpression (ExpressionText)

	format ("Expression Created on "+receiver.name+"'s "+receiverTransValue+" "+receiverTransType+" driven by "+driver.name+"'s "+driverTransValue+" "+driverTransType+"\n")
)

fn RSTA_populateSpringDataArray = 
(
	struct springData (holderObj, transType, strengthX, strengthY, strengthZ, dampenX, dampenY, dampenZ, /**linkParams,**/ xLimitMin, yLimitMin, zLimitMin, xLimitMax, yLimitMax, zLimitMax, preserveXFormsOnFreeze, gravityX, gravityY, gravityZ, gravity_axisX, gravity_axisY, gravity_axisZ)
	
	local thisData = springData()

	local attrVal = undefined
	
	attrVal = ::subRollExpressionType.spinSprStrength.value
	setProperty thisData #strengthX attrVal
	attrVal = ::subRollExpressionType.spinSprStrength.value
	setProperty thisData #strengthY attrVal
	attrVal = ::subRollExpressionType.spinSprStrength.value
	setProperty thisData #strengthZ attrVal
	attrVal = ::subRollExpressionType.spinSprDampening.value
	setProperty thisData #dampenX attrVal
	attrVal = ::subRollExpressionType.spinSprDampening.value
	setProperty thisData #dampenY attrVal
	attrVal = ::subRollExpressionType.spinSprDampening.value
	setProperty thisData #dampenZ attrVal
-- 	attrVal = thisChildNode.getAttribute "value"
-- 	setProperty thisData #linkParams attrVal

	attrVal = ::subRollExpressionType.spinSprMinX.value
	setProperty thisData #xLimitMin attrVal

	attrVal = ::subRollExpressionType.spinSprMinY.value
	setProperty thisData #yLimitMin attrVal

	attrVal = ::subRollExpressionType.spinSprMinZ.value
	setProperty thisData #zLimitMin attrVal
	attrVal = ::subRollExpressionType.spinSprMaxX.value
	setProperty thisData #xLimitMax attrVal
	attrVal = ::subRollExpressionType.spinSprMaxY.value
	setProperty thisData #yLimitMax attrVal
	attrVal = ::subRollExpressionType.spinSprMaxZ.value
	setProperty thisData #zLimitMax attrVal
	
	attrVal = ::subRollExpressionType.chk_KeepXFormsOnFreeze.state
	setProperty thisData #preserveXFormsOnFreeze attrVal

	attrVal = ::subRollExpressionType.spinSprGravX.value
	setProperty thisData #gravityX attrVal

	attrVal = ::subRollExpressionType.spinSprGravY.value
	setProperty thisData #gravityY attrVal
	attrVal = ::subRollExpressionType.spinSprGravZ.value
	setProperty thisData #gravityZ attrVal
	attrVal = ::subRollExpressionType.spinGravAxisX.value
	setProperty thisData #gravity_axisX attrVal
	attrVal = ::subRollExpressionType.spinGravAxisY.value
	setProperty thisData #gravity_axisY attrVal
	attrVal = ::subRollExpressionType.spinGravAxisZ.value
	setProperty thisData #gravity_axisZ attrVal

-- 	append springDataArray thisData		
	
	return thisData
)


------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

fn RSTA_getUiPosFile = 
(
	--THIS HAS TO BE DECLARED FROM  WITHIN THIS SCRIPT 
	
	uiPosFile = ((getThisScriptFilename()))

	filePath = filterString uiPosFile "."
		
	uiPosFile = (filePath[1]+"_UIPOSFILE.TXT")
		
	return uiPosFile
)


------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

fn RSTA_expressionCreatorUI = 
(
	--HAD TO TURN THIS INTO A FUNCTION SO WE CAN RESET IT AFTER CREATION OF EXPRESSIONS.
	
	--//////////////////////////////////////////////////////////////////////////////////////////////
	--			UI
	--//////////////////////////////////////////////////////////////////////////////////////////////
	if expressionCreate_UI != undefined then destroyDialog expressionCreate_UI
		
	rollout expressionCreate_UI "Expression Create" --this is the main rollout that contains all the tabs and sub rollouts.
	(
		--//////////////////////////////////////////////////////////////////////////////
		-- 	VARIABLES
		--//////////////////////////////////////////////////////////////////////////////

		local tabRollouts = #(::rollCreate,::rollLoadPreset,::rollSavePreset,::rollMaintenance)
		
		local expressionSubRolls = #(::subRollNodePick,::subRollExpressionType, ::subRollExpressionText, ::subRollLoadPreset, ::subRollSavePreset)

		--//////////////////////////////////////////////////////////////////////////////
		-- 	CONTROLS
		--//////////////////////////////////////////////////////////////////////////////
		dotNetControl rsBannerPanel "Panel" pos:[0,0] height:32 width:expressionCreate_UI.width
		local banner = makeRsBanner dn_Panel:rsBannerPanel wiki:"ExpressionCreate" filename:(getThisScriptFilename())
		dotNetControl dnTabs "system.windows.forms.tabControl" width:expressionCreate_UI.width height:20 offset:[-12, 0]
		
		subRollout theSubRollout width:(expressionCreate_UI.width - 2) height:(expressionCreate_UI.Height - (dnTabs.height + rsBannerPanel.height))offset:[-12, 0]--pos:[-1, dnTabs.pos.y + 50]
			
		--//////////////////////////////////////////////////////////////////////////////
		-- 	FUNCTIONS
		--//////////////////////////////////////////////////////////////////////////////
		fn SetPage index = 
		(
			if index > tabRollouts.count do messageBox "invalid tab"
			
			for roll in theSubRollout.rollouts do
			(
				removeRollout roll
			)

			AddSubRollout theSubRollout tabRollouts[index] rolledup:false border:true
			
	-- 		format ("Index Currently = "+(index as string)+" during switch \n")
			
			if index == 1 do --ie rollNodePick
			(
				AddSubRollout theSubRollout expressionSubRolls[1] rolledup:false border:false
				AddSubRollout theSubRollout expressionSubRolls[2] rolledup:false border:false
				AddSubRollout theSubRollout expressionSubRolls[3] rolledup:false border:false
			)
			
			if index == 2 do -- ie rollLoadPreset
			(
				AddSubRollout theSubRollout expressionSubRolls[1] rolledup:false border:false
				AddSubRollout theSubRollout expressionSubRolls[4] rolledup:false border:false
			)
			
			if index == 3 do --ie rollSavePreset
			(
				AddSubRollout theSubRollout expressionSubRolls[1] rolledup:false border:false
				AddSubRollout theSubRollout expressionSubRolls[5] rolledup:false border:false
			)
			if index == 4 do --ie rollMaintenance
			(
			)
			
			if index != 1 then
			(
				subRollNodePick.btnCreateDriverJoystick.enabled = false
				subRollNodePick.btnCreateReceiverJoystick.enabled = false
			)
			else
			(
				subRollNodePick.btnCreateDriverJoystick.enabled = true
				subRollNodePick.btnCreateReceiverJoystick.enabled = true
			)		

		)

		--//////////////////////////////////////////////////////////////////////////////
		-- 	EVENTS
		--//////////////////////////////////////////////////////////////////////////////
		on dnTabs Click do
		(
				local tabNum = dnTabs.SelectedIndex + 1
	-- 			local tabName = tabRollouts[tabNum].name
				
				SetPage tabNum
		)
		
		on expressionCreate_UI open do
		(
			banner.setup()
			
			dnTabs.multiline = true --this lets us have multiple lines of tabs
			
			for tab in tabRollouts do dnTabs.tabPages.Add tab.title
			SetPage 1
			
			--now we need to find a previous saved position and apply that if found
			uiPosFile = RSTA_getUiPosFile() --get the dialogPos file
			dialogPos = RSTA_DialogPosLoad uiPosFile --get the position form the dialog pos file
			format ("Attempting to set dialog pos to "+(dialogPos as string)+"\n")
			SetDialogPos expressionCreate_UI dialogPos
		)
		
		on expressionCreate_UI close do 
		(
			gc light:true		
			if boneDebugTextBoxRollout_UI != undefined then destroyDialog boneDebugTextBoxRollout_UI
		)	
		
		on expressionCreate_UI moved position do 
		(
			uiPosFile = RSTA_getUiPosFile() --get the dialogPos file
			RSTA_DialogPosRec expressionCreate_UI uiPosFile
			
			if boneDebugTextBoxRollout_UI != undefined do 
			(
				boneDebugPositioner expressionCreate_UI boneDebugTextBoxRollout_UI
			)
		)
	)

	rollout rollCreate "Create"
	(
	)

	rollout rollLoadPreset "Load Preset"
	(
	)

	rollout rollSavePreset "Save Preset"
	(
	)

	rollout rollMaintenance "Maintenance"
	(
		--button btnConvertJoysticksToNewStyle "Convert Joysticks" pos:[5,5] width:(expressionCreate_UI.width - 20) height:45 tooltip:"Convert selected joystick to R* standard."
		button btnConvertJoysticksToNewStyle "Convert Joysticks" pos:[5,5] width:(rollMaintenance.width - 20) height:45 tooltip:"Convert selected joystick to R* standard."
		
		on btnConvertJoysticksToNewStyle pressed do 
		(
			RSTA_convertOldJoystickToNew obj
		)	
	)

	rollout subRollSavePreset "Saving"
	(
		button btnSaveExpression "Save Expression Preset" pos:[5,10] width:335 height:25
		
		on subRollLoadPreset open do 
		(
		)
			
		on btnSaveExpression pressed do
		(
			--first off need to ensure all objects have the known object flags added to them.
			objArray = selection as array
			RSTA_addKnownObjectTagsToJoysticks objArray
			
			local driverNode = subRollNodePick.driver
			if driverNode != undefined then
			(			
				local receiverNode = subRollNodePick.receiver
				
				if receiverNode != undefined then
				(	
					local oldDriverName = driverNode.name
					driverNode.name = "ExpressionDriverNode"				
					local oldReceiverName = receiverNode.name
					receiverNode.name = "ExpressionReceiverNode"
			
					format ("Saving expression from "+oldReceiverName+" driven by "+oldDriverName+"\n")
					RSTA_SaveExpressionFile driverNode receiverNode

					--now we rename the nodes back
					driverNode.name = oldDriverName
					receiverNode.name = oldReceiverName				
				)
				else
				(
					format "Receiver node == undefined.\n"
					messagebox ("Receiver node == undefined. Aborting.\n") beep:true title:"Warning!"				
				)
			)
			else
			(
				format "Driver node == undefined.\n"
				messagebox ("Driver node == undefined. Aborting.\n") beep:true title:"Warning!"
			)
			
		)
	)

	rollout subRollLoadPreset "Loading"
	(
		local chkPrsvState = true
		checkBox chkPreserveCont "Preserve Existing Expressions" pos:[5,10] tooltip:"Check to keep existing expressions" checked:true
		button btnloadExpression "Load Expression Preset" pos:[5,(chkPreserveCont.pos[2] + 20)] width:335 height:25
		
		on subRollLoadPreset open do 
		(
		)
		
		on chkPreserveCont changed theState do 
		(
			chkPrsvState = theState 
			format ("chkPrsvState set to "+(chkPrsvState as string)+"\n")
		)
		
		on btnloadExpression pressed do
		(
			local driverNode = subRollNodePick.driver
			if driverNode != undefined then
			(					
				local receiverNode = subRollNodePick.receiver
				
				if receiverNode != undefined then
				(	
					local oldDriverName = driverNode.name
					driverNode.name = "ExpressionDriverNode"
					local oldReceiverName = receiverNode.name
					receiverNode.name = "ExpressionReceiverNode"
				
					format ("Loading expression onto "+oldReceiverName+" driven by "+oldDriverName+"\n")
					RSTA_LoadExpressionFile chkPrsvState
					
					--now we rename the nodes back
					driverNode.name = oldDriverName
					receiverNode.name = oldReceiverName				
				)
				else
				(
					format "Receiver node == undefined.\n"
					messagebox ("Receiver node == undefined. Aborting.\n") beep:true title:"Warning!"				
				)
			)
			else
			(
				format "Driver node == undefined.\n"
				messagebox ("Driver node == undefined. Aborting.\n") beep:true title:"Warning!"
			)
		)
	)

	rollout subRollNodePick "Node Selection"
	(
		local driver = undefined
		local driverType = undefined
		local driverAxis = undefined
		local driverTypeString = undefined
		local driverTypeExpr = undefined
		local driverAxisString = undefined

		local driverStringViewer = ""
		local driverStringExpr = ""
		
		local receiver = undefined
		local receiverType = undefined
		local receiverAxis = undefined
		local receiverTypeString = undefined
		local receiverTypeExpr = undefined
		local receiverAxisString = undefined

		local receiverStringViewer = undefined
		local receiverStringExpr = undefined
		
		local expressionText = ""	
		local expressionTextExpr = ""
		
		groupbox grpDriver "Driver" pos:[5,5] width:165 height:200
		
		local radTypeArray = #("Translate", "Rotate", "Scale")
		local radAxisArray = #("X","Y","Z")
		
		button btnCreateDriverJoystick "Make Driver Joystick" pos:[10,23] width:150 height:25
		button btnDriverPickByName "Pick Driver by Name" pos:[10,(btnCreateDriverJoystick.pos[2] + 30)] width:150 height:25
		pickbutton btnDriverPickByHit "Pick Driver by Hit" pos:[10,(btnDriverPickByName.pos[2] +30)] width:150 height:25
		editText txtDriverName "" pos:[10,(btnDriverPickByHit.pos[2] + 28)] width:150 height:20 readOnly:true bold:false
		
-- 		radiobuttons radDriverType labels:radTypeArray pos:[(txtDriverName.pos[1]),(txtDriverName.pos[2] + 24)] columns:1
-- 		radiobuttons radDriverAxis labels:radAxisArray pos:[(radDriverType.pos[1]+ 100),(txtDriverName.pos[2] + 24)] columns:1

-- 		groupbox grpDriverSendAxis "" pos:[(txtDriverName.pos[1]),(txtDriverName.pos[2] + 24)] width:165 height:180

		local radAxes =#(
			"", --"tx",
			"", --"ty",
			"", --"tz",
			"", --"rx",
			"", --"ry",
			"", --"rz",
			"", --"sx",
			"", --"sy",
			""-- "sz"
			)
			
		label lblDrvAxisLabelsX "X" style_sunkenedge:false pos:[btnDriverPickByHit.pos[1]+89,btnDriverPickByHit.pos[2]+50] --10,20
		label lblDrvAxisLabelsY "Y" style_sunkenedge:false pos:[btnDriverPickByHit.pos[1]+112,btnDriverPickByHit.pos[2]+50] --10,20
		label lblDrvAxisLabelsZ "Z" style_sunkenedge:false pos:[btnDriverPickByHit.pos[1]+135,btnDriverPickByHit.pos[2]+50] --10,20


		label lblDrvAxisLabelsT "Translate" style_sunkenedge:false pos:[btnDriverPickByHit.pos[1]+5,btnDriverPickByHit.pos[2]+65] --[10,20]
		label lblDrvAxisLabelsR "Rotate" style_sunkenedge:false pos:[btnDriverPickByHit.pos[1]+5,btnDriverPickByHit.pos[2]+80] --[10,35]
		label lblDrvAxisLabelsS "Scale" style_sunkenedge:false pos:[btnDriverPickByHit.pos[1]+5,btnDriverPickByHit.pos[2]+95] --[10,50]
				
		radiobuttons radDriverType labels:radAxes columns:3 rows:3 pos:[btnDriverPickByHit.pos[1]+85,btnDriverPickByHit.pos[2]+65] --[60,20] 

		
		groupbox grpReceiver "Receiver" pos:[175,5] width:165 height:200
		button btnCreateReceiverJoystick "Make Receiver Joystick" pos:[180,23] width:150 height:25
		button btnReceiverPickByName "Pick Receiver by Name" pos:[180,(btnCreateReceiverJoystick.pos[2] + 30)] width:150 height:25
		pickbutton btnReceiverPickByHit "Pick Receiver by Hit" pos:[180,(btnReceiverPickByName.pos[2] + 30)] width:150 height:25
		editText txtReceiverName "" pos:[180,(btnReceiverPickByHit.pos[2] + 28)] width:150 height:20 readOnly:true bold:false

-- 		radiobuttons radReceiverType labels:radTypeArray pos:[(txtReceiverName.pos[1]),(txtReceiverName.pos[2] + 24)] columns:1
-- 		radiobuttons radReceiverAxis labels:radAxisArray pos:[(txtReceiverName.pos[1]+ 100),(txtReceiverName.pos[2] + 24)] columns:1

		label lblRcvAxisLabelsX "X" style_sunkenedge:false pos:[btnReceiverPickByHit.pos[1]+89,btnReceiverPickByHit.pos[2]+50] --10,20
		label lblRcvAxisLabelsY "Y" style_sunkenedge:false pos:[btnReceiverPickByHit.pos[1]+112,btnReceiverPickByHit.pos[2]+50] --10,20
		label lblRcvAxisLabelsZ "Z" style_sunkenedge:false pos:[btnReceiverPickByHit.pos[1]+135,btnReceiverPickByHit.pos[2]+50] --10,20


		label lblRcvAxisLabelsT "Translate" style_sunkenedge:false pos:[btnReceiverPickByHit.pos[1]+5,btnReceiverPickByHit.pos[2]+65] --[10,20]
		label lblRcvAxisLabelsR "Rotate" style_sunkenedge:false pos:[btnReceiverPickByHit.pos[1]+5,btnReceiverPickByHit.pos[2]+80] --[10,35]
		label lblRcvAxisLabelsS "Scale" style_sunkenedge:false pos:[btnReceiverPickByHit.pos[1]+5,btnReceiverPickByHit.pos[2]+95] --[10,50]
				
		radiobuttons radReceiverType labels:radAxes columns:3 rows:3 pos:[btnReceiverPickByHit.pos[1]+85,btnReceiverPickByHit.pos[2]+65] --[60,20] 

		on rollNodePick open do 
		(	
			RSTA_enableExprText()	
		)

		on radDriverType changed state do
		(
			format ("radDriverType: "+(state as string)+"\n")
			RSTA_enableExprText()	
		)

-- 		on radDriverAxis changed state do
-- 		(
-- 			format ("radDriverAxis: "+(state as string)+"\n")
-- 			RSTA_enableExprText()	
-- 		)

		on radReceiverType changed state do
		(
			RSTA_enableExprText()	
		)
		
-- 		on radReceiverAxis changed state do
-- 		(
-- 			RSTA_enableExprText()	
-- 		)
		
		
		on btnCreateDriverJoystick pressed do 
		(
			if textInput_UI != undefined then destroyDialog textInput_UI		
			
			textInputValue = undefined
			driverOrReceiver = 1
			format ("set driverOrReceiver to "+(driverOrReceiver as string)+"\n")
			RSTA_JoystickCreateBox()
			
			format ("Reset driverOrReceiver to "+(driverOrReceiver as string)+"\n")		
			textInputValue = undefined
		)
		
		on btnCreateReceiverJoystick pressed do 
		(
			if textInput_UI != undefined then destroyDialog textInput_UI		
			
			textInputValue = undefined
			
			driverOrReceiver = 2

			RSTA_JoystickCreateBox()
					
			textInputValue = undefined		
		)
		
		on btnDriverPickByName pressed do
		(
			selectedDriver = selectByName title:"Pick Driver object" showHidden:true
			driver = selectedDriver[1]
			
			isvalidName = RSTA_testPickedObjNameForSpace driver.name
			
			if isValidName == true then
			(
				format "You selected Driver:'%'!\n" driver.name
				
				RSTA_enableExprText()
				
				--now test if send / receiver are scale and if so ensure the controller is not a bezier scale
				if driverAxis != undefined do
				(
					if (substring driverAxis 3 5) == "Scale" do
					(
						if driver != undefined do
						(	
							if (driver.scale.controller as string) == "Controller:Bezier_Scale" then
							(
								format ("Warning please ensure "+subRollNodePick.driver.name+" has a frozen scale list.\n")
								messageBox ("Warning please ensure "+subRollNodePick.driver.name+" has a frozen scale list.") beep:true
							)										
						)
					)			
				)
			)
			else
			(
				driver = undefined
				::subRollNodePick.driver = undefined
				messagebox ("There is a space in the driver name. This is not supported. Please correct and try again")
				format ("There is a space in the driver name. This is not supported. Please correct and try again\n")
			)
		)
		
		on btnDriverPickByHit picked obj do
		( 			
			--see if the user did not cancel the picking...
			if obj != undefined do
			(
				driver = obj
				isvalidName = RSTA_testPickedObjNameForSpace driver.name
				
				if isValidName == true then
				(				
					format "You selected Driver:'%'!\n" driver.name
				

					RSTA_enableExprText()						
				)
				else
				(
					driver = undefined
					::subRollNodePick.driver = undefined
					messagebox ("There is a space in the driver name. This is not supported. Please correct and try again")
					format ("There is a space in the driver name. This is not supported. Please correct and try again\n")
				)				
			)
		)

		on btnReceiverPickByName pressed do
		(
			selectedReceiver = selectByName title:"Pick Receiver object" showHidden:true
			receiver = selectedReceiver[1]
			
			isvalidName = RSTA_testPickedObjNameForSpace receiver.name
			if isvalidName == true then
			(
				format "You selected receiver:'%'!\n" receiver
				RSTA_enableExprText()		
						
				--now test if send / receiver are scale and if so ensure the controller is not a bezier scale
				if receiverAxis != undefined do
				(
					if (substring receiverAxis 3 5) == "Scale" do
					(
						if receiver != undefined do
						(	
							if (receiver.scale.controller as string) == "Controller:Bezier_Scale" then
							(
								format ("Warning please ensure "+receiver.name+" has a frozen scale list.\n")
								messageBox ("Warning please ensure "+receiver.name+" has a frozen scale list.") beep:true
							)										
						)
					)			
				)	
			)
			else
			(
				receiver = undefined
				::subRollNodePick.receiver = undefined
				messagebox ("There is a space in the receiver name. This is not supported. Please correct and try again")				
				format ("There is a space in the receiver name. This is not supported. Please correct and try again\n")
			)
		)
		
		on btnReceiverPickByHit picked obj do
		( --see if the user did not cancel the picking...
			if obj != undefined do
			(
				receiver = obj

				isvalidName = RSTA_testPickedObjNameForSpace receiver.name
				if isvalidName == true then
				(				
					format "You selected Receiver:'%'!\n" receiver
					RSTA_enableExprText()			
					--now test if send / receiver are scale and if so ensure the controller is not a bezier scale
					if receiverAxis != undefined do
					(
						if receiverAxis == 3 do
						(
							if receiver != undefined do
							(	
								if (receiver.scale.controller as string) == "Controller:Bezier_Scale" then
								(
									format ("Warning please ensure "+receiver.name+" has a frozen scale list.\n")
									messageBox ("Warning please ensure "+receiver.name+" has a frozen scale list.") beep:true
								)
							)
						)			
					)
				)
				else
				(
					receiver = undefined
					::subRollNodePick.receiver = undefined
					messagebox ("There is a space in the receiver name. This is not supported. Please correct and try again")	
					format ("There is a space in the receiver name. This is not supported. Please correct and try again\n")					
				)				
			)
		)		
		
	)

	rollout subRollExpressionType "Expression Type"
	(
		local expSelection = "None"
		
		fn RSTA_updateSpinnerValue expSelection = 
		(
			if ((expSelection == "None") or (expSelection == undefined)) do
			(
				local drvName = "No Driver Picked"
				local drvAxis = " No Driver Axis Picked"
				local drvType = " No Driver Type Set"
				
				if ::subRollNodePick.driver != undefined then
				(
					drvName = ::subRollNodePick.driver.name 
				)
				if ::subRollNodePick.driverAxisString != undefined then
				(
					drvAxis = ::subRollNodePick.driverAxisString 
				)				
				if ::subRollNodePick.driverTypeExpr != undefined then
				(
					drvType = ::subRollNodePick.driverTypeExpr 
				)
				
				
-- 				local driverStr = (::subRollNodePick.driver.name+"_"+::subRollNodePick.driverAxisString+::subRollNodePick.driverTypeExpr)
				local driverStr = (drvName+"_"+drvAxis+drvType)
				
				::subRollNodePick.driverStringViewer = driverStr
				::subRollNodePick.driverStringExpr = driverStr 
-- 				
-- 				::subRollExpressionText.txtFriendlyExpressionText.text = ::subRollNodePick.driverStringViewer 
-- 				::subRollExpressionText.txtRawExpressionText.text = ::subRollNodePick.driverStringExpr
				
				local driverStr2 = "EXPRESSION TYPE IS SET TO NONE"
-- 				::subRollNodePick.driverStringViewer = driverStr 
-- 				::subRollNodePick.driverStringExpr = "N/A"
				
				::subRollExpressionText.txtFriendlyExpressionText.text = driverStr2
				::subRollExpressionText.txtRawExpressionText.text = "N/A"
			)
			if expSelection == "Clamp" do
			(
				::subRollNodePick.driverStringViewer = (subRollNodePick.receiver.name+"'s "+subRollNodePick.receiverAxisString+" "+subRollNodePick.receiverTypeString+" will be driven between a MINIMUM of "+(::subRollExpressionType.spinClampLwr.value as string)+" and a MAXIMUM of "+(::subRollExpressionType.spinClampUpr.value as string)+" when "+subRollNodePick.driver.name+" "+subRollNodePick.driverTypeString+"'s in the "+subRollNodePick.driverAxisString+" axis * "+(::subRollExpressionType.spinClampMult.value as string))
					
				
				local driverStr = (subRollNodePick.driver.name+"_"+subRollNodePick.driverAxisString+"_"+subRollNodePick.driverTypeExpr)
				local finalString = ("( min ( "+(::subRollExpressionType.spinClampUpr.value as string)+", ( max ( "+(::subRollExpressionType.spinClampLwr.value as string)+", ( "+driverStr+" * "+(::subRollExpressionType.spinClampMult.value as string)+" )))))")
				
				::subRollNodePick.driverStringExpr = finalString 
				
				::subRollExpressionText.txtFriendlyExpressionText.text = ::subRollNodePick.driverStringViewer 
				::subRollExpressionText.txtRawExpressionText.text = ::subRollNodePick.driverStringExpr
				
			)		
			if expSelection == "Multiply" do
			(
				::subRollNodePick.driverStringViewer = ("When you "+subRollNodePick.driverTypeString+" "+subRollNodePick.driver.name+" one unit in the "+subRollNodePick.driverAxisString+" axis you will "+subRollNodePick.receiverTypeString+" "+subRollNodePick.receiver.name+" in the "+subRollNodePick.receiverAxisString+ " * "+(::subRollExpressionType.spinMult.value as string))
				::subRollNodePick.driverStringExpr = (subRollNodePick.driver.name+"_"+subRollNodePick.driverAxisString+"_"+subRollNodePick.driverTypeExpr+" * "+(::subRollExpressionType.spinMult.value as string))
					
				::subRollExpressionText.txtFriendlyExpressionText.text = ::subRollNodePick.driverStringViewer 
				::subRollExpressionText.txtRawExpressionText.text = ::subRollNodePick.driverStringExpr
			)
			if expSelection == "Divide" do
			(
				::subRollNodePick.driverStringViewer = ("When you "+subRollNodePick.driverTypeString+" "+subRollNodePick.driver.name+" one unit in the "+subRollNodePick.driverAxisString+" axis you will "+subRollNodePick.receiverTypeString+" "+subRollNodePick.receiver.name+" in the "+subRollNodePick.receiverAxisString+ " / "+(::subRollExpressionType.spinDiv.value as string))
				::subRollNodePick.driverStringExpr = (subRollNodePick.driver.name+"_"+subRollNodePick.driverAxisString+"_"+subRollNodePick.driverTypeExpr+" * "+(::subRollExpressionType.spinDiv.value as string))
					
				::subRollExpressionText.txtFriendlyExpressionText.text = ::subRollNodePick.driverStringViewer 
				::subRollExpressionText.txtRawExpressionText.text = ::subRollNodePick.driverStringExpr
			)		
			if expSelection == "Rotate Increment" do
			(
				::subRollNodePick.driverStringViewer = ("When you "+subRollNodePick.driverTypeString+" "+subRollNodePick.driver.name+" one unit in the "+subRollNodePick.driverAxisString+" axis you will "+subRollNodePick.receiverTypeString+" "+subRollNodePick.receiver.name+" in the "+subRollNodePick.receiverAxisString+ " * "+(::subRollExpressionType.spinIncrem.value as string))
				::subRollNodePick.driverStringExpr = (subRollNodePick.driver.name+"_"+subRollNodePick.driverAxisString+"_"+subRollNodePick.driverTypeExpr+" * degToRad("+(::subRollExpressionType.spinIncrem.value as string)+")")
					
				::subRollExpressionText.txtFriendlyExpressionText.text = ::subRollNodePick.driverStringViewer 
				::subRollExpressionText.txtRawExpressionText.text = ::subRollNodePick.driverStringExpr
			)				
			
			if expSelection == "LookAt" do
			(
				::subRollExpressionText.txtFriendlyExpressionText.text = (subRollNodePick.receiver.name+" will look at "+subRollNodePick.driver.name+"\n")
				::subRollExpressionText.txtRawExpressionText.text = "N/A"
			)
			
			if expSelection == "Spring" do
			(	
				::subRollExpressionText.txtFriendlyExpressionText.text = (subRollNodePick.receiver.name+" will inherit spring motion from its parents motion in a "+subRollNodePick.receiverTypeString+" fashion.\n")
				::subRollExpressionText.txtRawExpressionText.text = "N/A"
			)
			
			if expSelection == "Hydraulic Ram" do
			(
				::subRollExpressionText.txtFriendlyExpressionText.text = (subRollNodePick.driver.name+" will be the root of the hydraulic Cylinder and "+subRollNodePick.receiver.name+" will be the root of the hydraulic Piston.\n")
				::subRollExpressionText.txtRawExpressionText.text = "N/A"				
			)
		)
		
		
		local ddlTypeArray = #(
			"None", 
			"Clamp", 
			"Multiply", 
			"Divide",
			"Rotate Increment",
			"LookAt",
			"Spring",
			"Hydraulic Ram"
			)
		
		dropDownList ddlExpType "" pos:[10,10] width:320 height:25 items:ddlTypeArray 
		spinner spinMult "Multiplier" pos:[45,(ddlExpType.pos[2] + 25)] width:80 value:1 range:[-1000,1000,1]
		spinner spinDiv "Divide" pos:[45,(ddlExpType.pos[2] + 25)] width:80 value:1 range:[-1000,1000,1]
		spinner spinIncrem "Degrees to rotate by" pos:[80,(ddlExpType.pos[2] + 25)] width:80 value:1 range:[-360,360,90]
		spinner spinClampUpr "Upper Clamp" pos:[60,(ddlExpType.pos[2] + 25)] width:80 value:1 range:[-1000,1000,1]
		spinner spinClampLwr "Lower Clamp" pos:[60,(ddlExpType.pos[2] + 45)] width:80 value:1 range:[-1000,1000,-1]
		spinner spinClampMult "     Multiplier" pos:[60,(ddlExpType.pos[2] + 65)] width:80 value:1 range:[-1000,1000,1]
			
		spinner spinSprStrength "Strength" pos:[60,(ddlExpType.pos[2] + 25)] width:80 value:1 range:[-1000,1000,100]
		spinner spinSprDampening "Dampening" pos:[200,(ddlExpType.pos[2] + 25)] width:80 value:1 range:[-1000,1000,100]
		spinner spinSprMinX "MinMotionX" pos:[60,(ddlExpType.pos[2] + 45)] width:80 value:1 range:[-1000,1000,-0.1]	
		spinner spinSprMaxX "MaxMotionX" pos:[200,(ddlExpType.pos[2] + 45)] width:80 value:1 range:[-1000,1000,0.1]	
		spinner spinSprMinY "MinMotionY" pos:[60,(ddlExpType.pos[2] + 65)] width:80 value:1 range:[-1000,1000,-0.1]	
		spinner spinSprMaxY "MaxMotionY" pos:[200,(ddlExpType.pos[2] + 65)] width:80 value:1 range:[-1000,1000,0.1]	
		spinner spinSprMinZ "MinMotionZ" pos:[60,(ddlExpType.pos[2] + 85)] width:80 value:1 range:[-1000,1000,-0.1]	
		spinner spinSprMaxZ "MaxMotionZ" pos:[200,(ddlExpType.pos[2] + 85)] width:80 value:1 range:[-1000,1000,0.1]	
		spinner spinSprGravX "GravityX" pos:[60,(ddlExpType.pos[2] + 105)] width:80 value:1 range:[-1000,1000,0.0]	
		spinner spinGravAxisX "Gravity Axis X" pos:[200,(ddlExpType.pos[2] + 105)] width:80 value:1 range:[-1000,1000,0.0]		
		spinner spinSprGravY "GravityY" pos:[60,(ddlExpType.pos[2] + 125)] width:80 value:1 range:[-1000,1000,-9.8]		
		spinner spinGravAxisY "Gravity Axis Y" pos:[200,(ddlExpType.pos[2] + 125)] width:80 value:1 range:[-1000,1000,-2.0]	
		spinner spinSprGravZ "GravityZ" pos:[60,(ddlExpType.pos[2] + 145)] width:80 value:1 range:[-1000,1000,0.0]	
		spinner spinGravAxisZ "Gravity Axis Z" pos:[200,(ddlExpType.pos[2] + 145)] width:80 value:1 range:[-1000,1000,0.0]	
		checkBox chk_KeepXFormsOnFreeze "Keep XForms on Freeze" pos:[10,(ddlExpType.pos[2] + 165)] checked:false
		
		on subRollExpressionType open do 
		(
			ddlExpType.enabled = false
			if subRollNodePick.driver != undefined do
			(
				if subRollNodePick.receiver != undefined do 		
				(
					subRollExpressionType.ddlExpType.enabled = true
				)				
			)
			
			spinMult.enabled = false
			spinMult.visible = false
			
			spinDiv.enabled = false 
			spinDiv.visible = false
			
			spinIncrem.enabled = false 
			spinIncrem.visible = false
			
			spinClampUpr.enabled = false
			spinClampUpr.visible = false
			spinClampLwr.enabled = false
			spinClampLwr.visible = false
			spinClampMult.enabled = false
			spinClampMult.visible = false
			
			spinSprStrength.enabled = false
			spinSprStrength.visible = false
			spinSprDampening.enabled = false
			spinSprDampening.visible = false
			spinSprMinX.enabled = false
			spinSprMinX.visible= false
			spinSprMaxX.enabled = false
			spinSprMaxX.visible = false
			spinSprMinY.enabled = false
			spinSprMinY.visible = false
			spinSprMaxY.enabled = false
			spinSprMaxY.visible = false
			spinSprMinZ.enabled = false
			spinSprMinZ.visible = false
			spinSprMaxZ.enabled = false
			spinSprMaxZ.visible = false
			spinSprGravX.enabled = false
			spinSprGravX.visible = false
			spinSprGravY.enabled = false
			spinSprGravY.visible = false
			spinSprGravZ.enabled = false
			spinSprGravZ.visible = false
			spinGravAxisX.enabled = false
			spinGravAxisX.visible = false
			spinGravAxisY.enabled = false
			spinGravAxisY.visible = false
			spinGravAxisZ.enabled = false
			spinGravAxisZ.visible = false
			chk_KeepXFormsOnFreeze.enabled = false
			chk_KeepXFormsOnFreeze.visible = false
			
			expSelection == "None"
			RSTA_updateSpinnerValue expSelection 
		)
		
		on ddlExpType selected i do
		(
			format "You selected '%'!\n" ddlExpType.items[i]
			expSelection = ddlExpType.items[i]
			
			subRollExpressionText.txtFriendlyExpressionText.enabled = false
			subRollExpressionText.txtRawExpressionText.enabled = false
			subRollExpressionText.btnCreateExpression.enabled = false
			if subRollNodePick.driver != undefined do
			(
				if subRollNodePick.receiver != undefined do 		
				(
					subRollExpressionText.txtFriendlyExpressionText.enabled = true
					subRollExpressionText.txtRawExpressionText.enabled = true
					subRollExpressionText.btnCreateExpression.enabled = true
				)				
			)			
			
			if expSelection == "None" do 
			(
				spinMult.enabled = false
				spinMult.visible = false
				
				spinDiv.enabled = false 
				spinDiv.visible = false		

				spinIncrem.enabled = false 
				spinIncrem.visible = false			
				
				spinClampUpr.enabled = false
				spinClampUpr.visible = false
				spinClampLwr.enabled = false
				spinClampLwr.visible = false
				spinClampMult.enabled = false
				spinClampMult.visible = false
				
				spinSprStrength.enabled = false
				spinSprStrength.visible = false
				spinSprDampening.enabled = false
				spinSprDampening.visible = false
				spinSprMinX.enabled = false
				spinSprMinX.visible= false
				spinSprMaxX.enabled = false
				spinSprMaxX.visible = false
				spinSprMinY.enabled = false
				spinSprMinY.visible = false
				spinSprMaxY.enabled = false
				spinSprMaxY.visible = false
				spinSprMinZ.enabled = false
				spinSprMinZ.visible = false
				spinSprMaxZ.enabled = false
				spinSprMaxZ.visible = false
				spinSprGravX.enabled = false
				spinSprGravX.visible = false
				spinSprGravY.enabled = false
				spinSprGravY.visible = false
				spinSprGravZ.enabled = false
				spinSprGravZ.visible = false
				spinGravAxisX.enabled = false
				spinGravAxisX.visible = false
				spinGravAxisY.enabled = false
				spinGravAxisY.visible = false
				spinGravAxisZ.enabled = false
				spinGravAxisZ.visible = false
				chk_KeepXFormsOnFreeze.enabled = false
				chk_KeepXFormsOnFreeze.visible = false			
				
				RSTA_updateSpinnerValue expSelection 
			)
			
			if expSelection == "LookAt" do
			(
				/**
				************************************************************************************************************************************************************
							NEED TO DO A TEST HERE TO ENSURE RECEIVER IS SET TO ROTATION AND ONLY ALLOW THIS AS OPTION IF IT IS
				************************************************************************************************************************************************************			
							
				**/			
				if ::subRollNodePick.receiverTypeString == "Rotate" then
				(
					spinMult.enabled = false
					spinMult.visible = false
					
					spinDiv.enabled = false 
					spinDiv.visible = false
					
					spinIncrem.enabled = false 
					spinIncrem.visible = false						
					
					spinClampUpr.enabled = false
					spinClampUpr.visible = false
					spinClampLwr.enabled = false
					spinClampLwr.visible = false
					spinClampMult.enabled = false
					spinClampMult.visible = false	

					spinSprStrength.enabled = false
					spinSprStrength.visible = false
					spinSprDampening.enabled = false
					spinSprDampening.visible = false
					spinSprMinX.enabled = false
					spinSprMinX.visible= false
					spinSprMaxX.enabled = false
					spinSprMaxX.visible = false
					spinSprMinY.enabled = false
					spinSprMinY.visible = false
					spinSprMaxY.enabled = false
					spinSprMaxY.visible = false
					spinSprMinZ.enabled = false
					spinSprMinZ.visible = false
					spinSprMaxZ.enabled = false
					spinSprMaxZ.visible = false
					spinSprGravX.enabled = false
					spinSprGravX.visible = false
					spinSprGravY.enabled = false
					spinSprGravY.visible = false
					spinSprGravZ.enabled = false
					spinSprGravZ.visible = false
					spinGravAxisX.enabled = false
					spinGravAxisX.visible = false
					spinGravAxisY.enabled = false
					spinGravAxisY.visible = false
					spinGravAxisZ.enabled = false
					spinGravAxisZ.visible = false
					chk_KeepXFormsOnFreeze.enabled = false
					chk_KeepXFormsOnFreeze.visible = false				
					
					RSTA_updateSpinnerValue expSelection 
					
	-- 				subRollExpressionText.txtFriendlyExpressionText.text = ("LookAt on "+subRollNodePick.receiver.name+" with "+subRollNodePick.driver.name+"as target")
				)
				else
				(
					format (expSelection+" only works in rotation mode. "+"Receiver node "+::subRollNodePick.receiver.name+" is not set to Rotation.\n")
					messagebox (expSelection+" only works in rotation mode. "+"Receiver node "+::subRollNodePick.receiver.name+" is not set to Rotation.") beep:true title:"WARNING!"
				)				
			)

			if expSelection == "Multiply" do
			(
				spinMult.enabled = true
				spinMult.visible = true
				
				spinDiv.enabled = false 
				spinDiv.visible = false		

				spinIncrem.enabled = false 
				spinIncrem.visible = false			
				
				spinClampUpr.enabled = false
				spinClampUpr.visible = false
				spinClampLwr.enabled = false
				spinClampLwr.visible = false
				spinClampMult.enabled = false
				spinClampMult.visible = false				

				spinSprStrength.enabled = false
				spinSprStrength.visible = false
				spinSprDampening.enabled = false
				spinSprDampening.visible = false
				spinSprMinX.enabled = false
				spinSprMinX.visible= false
				spinSprMaxX.enabled = false
				spinSprMaxX.visible = false
				spinSprMinY.enabled = false
				spinSprMinY.visible = false
				spinSprMaxY.enabled = false
				spinSprMaxY.visible = false
				spinSprMinZ.enabled = false
				spinSprMinZ.visible = false
				spinSprMaxZ.enabled = false
				spinSprMaxZ.visible = false
				spinSprGravX.enabled = false
				spinSprGravX.visible = false
				spinSprGravY.enabled = false
				spinSprGravY.visible = false
				spinSprGravZ.enabled = false
				spinSprGravZ.visible = false
				spinGravAxisX.enabled = false
				spinGravAxisX.visible = false
				spinGravAxisY.enabled = false
				spinGravAxisY.visible = false
				spinGravAxisZ.enabled = false
				spinGravAxisZ.visible = false
				chk_KeepXFormsOnFreeze.enabled = false
				chk_KeepXFormsOnFreeze.visible = false			

				RSTA_updateSpinnerValue expSelection 
			)

			if expSelection == "Divide" do
			(
				spinMult.enabled = false
				spinMult.visible = false
				
				spinDiv.enabled = true
				spinDiv.visible = true
				
				spinIncrem.enabled = false 
				spinIncrem.visible = false
				
				spinClampUpr.enabled = false
				spinClampUpr.visible = false
				spinClampLwr.enabled = false
				spinClampLwr.visible = false
				spinClampMult.enabled = false
				spinClampMult.visible = false				

				spinSprStrength.enabled = false
				spinSprStrength.visible = false
				spinSprDampening.enabled = false
				spinSprDampening.visible = false
				spinSprMinX.enabled = false
				spinSprMinX.visible= false
				spinSprMaxX.enabled = false
				spinSprMaxX.visible = false
				spinSprMinY.enabled = false
				spinSprMinY.visible = false
				spinSprMaxY.enabled = false
				spinSprMaxY.visible = false
				spinSprMinZ.enabled = false
				spinSprMinZ.visible = false
				spinSprMaxZ.enabled = false
				spinSprMaxZ.visible = false
				spinSprGravX.enabled = false
				spinSprGravX.visible = false
				spinSprGravY.enabled = false
				spinSprGravY.visible = false
				spinSprGravZ.enabled = false
				spinSprGravZ.visible = false
				spinGravAxisX.enabled = false
				spinGravAxisX.visible = false
				spinGravAxisY.enabled = false
				spinGravAxisY.visible = false
				spinGravAxisZ.enabled = false
				spinGravAxisZ.visible = false
				chk_KeepXFormsOnFreeze.enabled = false
				chk_KeepXFormsOnFreeze.visible = false			

				RSTA_updateSpinnerValue expSelection 
			)
			
			if expSelection == "Rotate Increment" do
			(
				/**
				************************************************************************************************************************************************************
							NEED TO DO A TEST HERE TO ENSURE RECEIVER IS SET TO ROTATION AND ONLY ALLOW THIS AS OPTION IF IT IS
				************************************************************************************************************************************************************			
							
				**/			
				if ::subRollNodePick.receiverTypeString == "Rotate" then
				(
					spinMult.enabled = false
					spinMult.visible = false
					
					spinDiv.enabled = false
					spinDiv.visible = false
					
					spinIncrem.enabled = true
					spinIncrem.visible = true			
					
					spinClampUpr.enabled = false
					spinClampUpr.visible = false
					spinClampLwr.enabled = false
					spinClampLwr.visible = false
					spinClampMult.enabled = false
					spinClampMult.visible = false

					spinSprStrength.enabled = false
					spinSprStrength.visible = false
					spinSprDampening.enabled = false
					spinSprDampening.visible = false
					spinSprMinX.enabled = false
					spinSprMinX.visible= false
					spinSprMaxX.enabled = false
					spinSprMaxX.visible = false
					spinSprMinY.enabled = false
					spinSprMinY.visible = false
					spinSprMaxY.enabled = false
					spinSprMaxY.visible = false
					spinSprMinZ.enabled = false
					spinSprMinZ.visible = false
					spinSprMaxZ.enabled = false
					spinSprMaxZ.visible = false
					spinSprGravX.enabled = false
					spinSprGravX.visible = false
					spinSprGravY.enabled = false
					spinSprGravY.visible = false
					spinSprGravZ.enabled = false
					spinSprGravZ.visible = false
					spinGravAxisX.enabled = false
					spinGravAxisX.visible = false
					spinGravAxisY.enabled = false
					spinGravAxisY.visible = false
					spinGravAxisZ.enabled = false
					spinGravAxisZ.visible = false	
					chk_KeepXFormsOnFreeze.enabled = false
					chk_KeepXFormsOnFreeze.visible = false

					RSTA_updateSpinnerValue expSelection 
				)
				else
				(
					format (expSelection+" only works in rotation mode. "+"Receiver node "+::subRollNodePick.receiver.name+" is not set to Rotation.\n")
					messagebox (expSelection+" only works in rotation mode. "+"Receiver node "+::subRollNodePick.receiver.name+" is not set to Rotation.") beep:true title:"WARNING!"
				)
				
			)		
			if expSelection == "Clamp" do
			(
				--( min ( 1.0, ( max ( 0.0, ( Point001_X * 4.0 )))))
				/**
				RECIVER AXIS TYPEmoves a minimum of LOWERCLAMP and a max of UPPERCLAMP driven by DRIVER TYPE's AXIS * MULTIPLIEr 
				**/
				spinMult.enabled = false
				spinMult.visible = false
				
				spinDiv.enabled = false 
				spinDiv.visible = false		

				spinIncrem.enabled = false 
				spinIncrem.visible = false			
				
				spinClampUpr.enabled = true
				spinClampUpr.visible = true
				spinClampLwr.enabled = true
				spinClampLwr.visible = true
				spinClampMult.enabled = true 
				spinClampMult.visible = true
				
				spinSprStrength.enabled = false
				spinSprStrength.visible = false
				spinSprDampening.enabled = false
				spinSprDampening.visible = false
				spinSprMinX.enabled = false
				spinSprMinX.visible= false
				spinSprMaxX.enabled = false
				spinSprMaxX.visible = false
				spinSprMinY.enabled = false
				spinSprMinY.visible = false
				spinSprMaxY.enabled = false
				spinSprMaxY.visible = false
				spinSprMinZ.enabled = false
				spinSprMinZ.visible = false
				spinSprMaxZ.enabled = false
				spinSprMaxZ.visible = false
				spinSprGravX.enabled = false
				spinSprGravX.visible = false
				spinSprGravY.enabled = false
				spinSprGravY.visible = false
				spinSprGravZ.enabled = false
				spinSprGravZ.visible = false
				spinGravAxisX.enabled = false
				spinGravAxisX.visible = false
				spinGravAxisY.enabled = false
				spinGravAxisY.visible = false
				spinGravAxisZ.enabled = false
				spinGravAxisZ.visible = false
				chk_KeepXFormsOnFreeze.enabled = false
				chk_KeepXFormsOnFreeze.visible = false

				RSTA_updateSpinnerValue expSelection 
			)
			
			if expSelection == "Spring" do
			(
				if ::subRollNodePick.radReceiverType.state < 7 then
				(												
					spinMult.enabled = false
					spinMult.visible = false
					
					spinDiv.enabled = false 
					spinDiv.visible = false		

					spinIncrem.enabled = false 
					spinIncrem.visible = false			
					
					spinClampUpr.enabled = false
					spinClampUpr.visible = false
					spinClampLwr.enabled = false
					spinClampLwr.visible = false
					spinClampMult.enabled = false 
					spinClampMult.visible = false
					
					spinSprStrength.enabled = true
					spinSprStrength.visible = true
					spinSprDampening.enabled = true
					spinSprDampening.visible = true
					spinSprMinX.enabled = true
					spinSprMinX.visible= true
					spinSprMaxX.enabled = true
					spinSprMaxX.visible = true
					spinSprMinY.enabled = true
					spinSprMinY.visible = true
					spinSprMaxY.enabled = true
					spinSprMaxY.visible = true
					spinSprMinZ.enabled = true
					spinSprMinZ.visible = true
					spinSprMaxZ.enabled = true
					spinSprMaxZ.visible = true
					spinSprGravX.enabled = true
					spinSprGravX.visible = true
					spinSprGravY.enabled = true
					spinSprGravY.visible = true
					spinSprGravZ.enabled = true
					spinSprGravZ.visible = true
					spinGravAxisX.enabled = true
					spinGravAxisX.visible = true
					spinGravAxisY.enabled = true
					spinGravAxisY.visible = true
					spinGravAxisZ.enabled = true
					spinGravAxisZ.visible = true	
					chk_KeepXFormsOnFreeze.enabled = true
					chk_KeepXFormsOnFreeze.visible = true

					RSTA_updateSpinnerValue expSelection 
				)
				else
				(
					messagebox ("Springs do not work for scale. "+subRollNodePick.receiver.name+" receiver is set to Scale.")
				)									
			)		

			if expSelection == "Hydraulic Ram" do
			(
				spinMult.enabled = false
				spinMult.visible = false
				
				spinDiv.enabled = false 
				spinDiv.visible = false		

				spinIncrem.enabled = false 
				spinIncrem.visible = false			
				
				spinClampUpr.enabled = false
				spinClampUpr.visible = false
				spinClampLwr.enabled = false
				spinClampLwr.visible = false
				spinClampMult.enabled = false 
				spinClampMult.visible = false
				
				spinSprStrength.enabled = false
				spinSprStrength.visible = false
				spinSprDampening.enabled = false
				spinSprDampening.visible = false
				spinSprMinX.enabled = false
				spinSprMinX.visible= false
				spinSprMaxX.enabled = false
				spinSprMaxX.visible = false
				spinSprMinY.enabled = false
				spinSprMinY.visible = false
				spinSprMaxY.enabled = false
				spinSprMaxY.visible = false
				spinSprMinZ.enabled = false
				spinSprMinZ.visible = false
				spinSprMaxZ.enabled = false
				spinSprMaxZ.visible = false
				spinSprGravX.enabled = false
				spinSprGravX.visible = false
				spinSprGravY.enabled = false
				spinSprGravY.visible = false
				spinSprGravZ.enabled = false
				spinSprGravZ.visible = false
				spinGravAxisX.enabled = false
				spinGravAxisX.visible = false
				spinGravAxisY.enabled = false
				spinGravAxisY.visible = false
				spinGravAxisZ.enabled = false
				spinGravAxisZ.visible = false
				chk_KeepXFormsOnFreeze.enabled = false
				chk_KeepXFormsOnFreeze.visible = false				
				
				RSTA_updateSpinnerValue expSelection 
			)
		)		

		on spinSprStrength changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)	
		on spinSprDampening changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)	
		on spinSprMinX changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)	
		on spinSprMaxX changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)	
		on spinSprMinY changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)	
		on spinSprMaxY changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)	
		on spinSprMinZ changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)	
		on spinSprMaxZ changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)	
		on spinSprGravX changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)	
		on spinSprGravY changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)	
		on spinSprGravZ changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)	
		on spinGravAxisX changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)	
		on spinGravAxisY changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)	
		on spinGravAxisZ changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)		
			
		---
		on spinDiv changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)	

		on spinIncrem changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)	
		
		on spinClampUpr changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)
		
		on spinClampLwr changed val do
		(	
			RSTA_updateSpinnerValue expSelection 
		)	

		on spinClampMult changed val do
		(
			RSTA_updateSpinnerValue expSelection 
		)
			
		on spinMult changed val do 
		(
			RSTA_updateSpinnerValue expSelection 
		)
		
	)

	rollout subRollExpressionText "Expression"
	(
		local preserveContState = undefined
		local realExpressionText = "undefined"
		local expressionText = ""
		
		label lblFriendlyExpr "Friendly Exprression:" style_sunkenedge:false pos:[5,5]
		dotnetcontrol txtFriendlyExpressionText "System.Windows.Forms.TextBox" pos:[lblFriendlyExpr.pos[1],(lblFriendlyExpr.pos[2] + 15)]width:335 height:80 align:#center
		label lblRawExpr "Raw Exprression:" style_sunkenedge:false pos:[5,(txtFriendlyExpressionText.pos[2]+80)]
		dotnetcontrol txtRawExpressionText "System.Windows.Forms.TextBox" pos:[lblRawExpr.pos[1],(lblRawExpr.pos[2]+15)]width:txtFriendlyExpressionText.width height:80 align:#center
				
		checkBox chkPreserveCont "Preserve Existing Expressions" pos:[5,(txtRawExpressionText.pos[2]+txtRawExpressionText.height+65)] tooltip:"Check to keep existing expressions" checked:false
		
		button btnCreateExpression "Create Expression" pos:[5,(chkPreserveCont.pos[2] + 20)] width: 330 height:45
		
		on subRollExpressionText close do
		(
		)
			
		on subRollExpressionText open do 
		(
	-- 		callbacks.addScript #selectionSetChanged "RSTA_formatTextBoxB subRollExpressionText.txtFriendlyExpressionText" id:#RSTA_FriendlyExpressionText
			RSTA_formatTextBoxB subRollExpressionText.txtFriendlyExpressionText	subRollExpressionText.txtRawExpressionText
			
	-- 		callbacks.addScript #selectionSetChanged "RSTA_formatTextBoxB subRollExpressionText.txtRawExpressionText" id:#RSTA_RawExpressionText
			RSTA_formatTextBoxB subRollExpressionText.txtFriendlyExpressionText	subRollExpressionText.txtRawExpressionText
			
			txtFriendlyExpressionText.enabled = false
			txtRawExpressionText.enabled = false
			btnCreateExpression.enabled = false
			
			expressionText = "undefined"
			if subRollNodePick.driver != undefined do
			(
				if subRollNodePick.receiver != undefined do 		
				(
					txtFriendlyExpressionText.enabled = true
					txtRawExpressionText.enabled = true
					btnCreateExpression.enabled = true
					realExpressionText = (subRollNodePick.driverString)
					expressionText = (subRollNodePick.driverStringExp+"_"+subRollNodePick.receiverStringExp)
				)				
			)		
			
			txtFriendlyExpressionText.text = expressionText
			
			preserveContState = chkPreserveCont.state
		)
		
		on chkPreserveCont changed state do
		(
			preserveContState = chkPreserveCont.state
			format ("Preserve Existing Expressions: "+(preserveContState as string)+"\n")
		)

		on txtFriendlyExpressionText changed txt do
		(
			expressionText = txt
		)	
		
		on btnCreateExpression pressed do
		(
-- 			local originalDriverName = ::subRollNodePick.driver.name
-- 			local originalReceiverName = ::subRollNodePick.receiver.name
-- 			
-- 			local newDriverName = RSTA_makeSafeSpaces ::subRollNodePick.driver.name
-- 			local newReceiverName = RSTA_makeSafeSpaces ::subRollNodePick.receiver.name
-- 			
-- 			::subRollNodePick.driver.name = newDriverName
-- 			::subRollNodePick.receiver.name = newReceiverName 
			
			if ::subRollExpressionType.expSelection == "LookAt" then
			(
				if (subRollNodePick.driver != undefined) then
				(
					if (subRollNodePick.receiver != undefined) then
					(
						RSTA_addLookAt_ExpressionCreate ::subRollNodePick.driver ::subRollNodePick.receiver preserveContState 
						::RSTA_expressionCreatorUI()
					)
					else
					(
						messagebox "Please ensure Receiver is picked" beep:true
					)
				)
				else
				(
					messagebox "Please ensure Driver is picked" beep:true
				)
			)
			else
			(
				if ::subRollExpressionType.expSelection == "Spring" then
				(
					if (subRollNodePick.driver != undefined) then
					(
						if (subRollNodePick.receiver != undefined) then
						(	
							local contType = undefined
							local receiverTransType  = undefined						
							
							if toLower(substring ::subRollNodePick.receiverTypeString 1 3) == "rot" then
							(
								contType = "rotation"
								format "Setting spring type to rotation\n"								
								receiverTransType = "rotation.controller"
							)
							else
							(
								if toLower(substring ::subRollNodePick.receiverTypeString 1 3) == "tra" then
								(
									receiverTransType = "position.controller"
									contType = "position"
									format "Setting spring type to position\n"									
								)
								else
								(
									receiverTransType = "scale.controller"
								)
							)							
							
							local receiver = subRollNodePick.receiver 
							if contType != undefined then
							(							
								--now we need to check if preserve control is true
								if subRollExpressionText.chkPreserveCont.state == true then
								( 
									--not quite sure how to handle this - do i assume its a list?
									if contType == "position" then
									(
										if classof receiver.position.controller == position_list then
										(
											local contCount = receiver.position.controller.count
											
											for cc = contCount to 2 by -1 do
											(
												local prsvCont = subRollExpressionText.chkPreserveCont.state
												local addNewCont = true
												local controllerToCopy = receiver.position.controller[cc].controller
												local controllerToPasteTo = receiver.position.controller.available.controller
												
												RSTA_CopyController prsvCont addNewCont controllerToCopy controllerToPasteTo 
											)
										)
										else
										(
											if classof receiver.position.controller == Position_XYZ then
											(
												local prsvCont = subRollExpressionText.chkPreserveCont.state
												local addNewCont = true
												local controllerToCopy = receiver.position.controller
												local controllerToPasteTo = receiver.position.controller
												
												RSTA_CopyController prsvCont addNewCont controllerToCopy controllerToPasteTo 												
											)
										)
									)
									else
									(
										if classof receiver.rotation.controller == rotation_list then
										(
											local contCount = receiver.rotation.controller.count
											
											for cc = contCount to 2 by -1 do
											(
												local prsvCont = subRollExpressionText.chkPreserveCont.state
												local addNewCont = true
												local controllerToCopy = receiver.rotation.controller[cc].controller
												local controllerToPasteTo = receiver.rotation.controller.available.controller
												
												RSTA_CopyController prsvCont addNewCont controllerToCopy controllerToPasteTo 
											)											
										)									
										else
										(
											if classof receiver.rotation.controller == Euler_XYZ then
											(												
												local prsvCont = subRollExpressionText.chkPreserveCont.state
												local addNewCont = true
												local controllerToCopy = receiver.rotation.controller
												local controllerToPasteTo = receiver.rotation.controller
												
												RSTA_CopyController prsvCont addNewCont controllerToCopy controllerToPasteTo 
											)												
										)
									)
								)
								else
								(
									--make it a list controller
									
									RSTA_freezeSpecificControl receiverTransType receiver 
								)
								
								local propertyData = RSTA_populateSpringDataArray()
								RSTA_buildSpring subRollNodePick.receiver contType propertyData 							
							)
							else
							(
								format ("Springs cannot be applied to scale.\n") 
								messagebox ("Springs cannot be applied to scale.") beep:true title:"WARNING!"
							)						
							
							::RSTA_expressionCreatorUI()
						)
						else
						(
							messagebox "Please ensure Receiver is picked" beep:true
						)
					)
					else
					(
						messagebox "Please ensure Driver is picked" beep:true
					)
				)
				else			
				(	
					if ::subRollExpressionType.expSelection == "Hydraulic Ram" then
					(
						if (subRollNodePick.driver != undefined) then
						(						
							if (subRollNodePick.receiver != undefined) then
							(
								RSTA_buildHydraulicRam ::subRollNodePick.driver ::subRollNodePick.receiver
							)
							else
							(
								messagebox "Please ensure Receiver is picked" beep:true
							)
						)
						else
						(
							messagebox "Please ensure Driver is picked" beep:true
						)						
						
					)
					else
					(
						if subRollNodePick.driver != undefined then
						(
							if subRollNodePick.driverAxis != undefined then
							(
								if subRollNodePick.receiver != undefined then
								(
									if subRollNodePick.receiverAxis != undefined then
									(
										if subRollNodePick.driver != subRollNodePick.receiver then
										(
											local driverNode = subRollNodePick.driver 
											local driverAxis = subRollNodePick.driverAxisString+"_"+subRollNodePick.driverTypeExpr
											local receiverNode = subRollNodePick.receiver
											local receiverAxis = subRollNodePick.receiverAxisString+"_"+subRollNodePick.receiverTypeExpr
											local expressionString = subRollExpressionText.txtRawExpressionText.text
											local preserveCnotroller = subRollExpressionText.chkPreserveCont.state
											
											RSTA_addExpression_ExpressionCreate driverNode driverAxis receiverNode receiverAxis expressionString preserveCnotroller
											::RSTA_expressionCreatorUI()
										)
										else
										(
											messageBox "WARNING! Cannot set driver to same as receiver..." beep:true
										)
									)
									else
									(
										messageBox "WARNING! Please pick a receiver Axis..." beep:true
									)
								)
								else
								(
									messageBox "WARNING! Please pick a receiver..." beep:true
								)
							)
							else
							(
								messageBox "WARNING! Please pick a driver Axis..." beep:true
							)
						)
						else
						(
							messageBox "WARNING! Please pick a driver..." beep:true
						)
					)
				)
			)
			
-- 			::subRollNodePick.driver.name = originalDriverName
-- 			::subRollNodePick.receiver.name = originalReceiverName 
		)	
	)

	createDialog expressionCreate_UI width:expressionCreate_UIWidth height:expressionCreate_UIHeight style:#(#style_titlebar, #style_border, #style_sysmenu)

	format ("Regenerating ui...\n")
)

RSTA_expressionCreatorUI()